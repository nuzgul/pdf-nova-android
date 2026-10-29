import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter/services.dart' show rootBundle;

import '../../core/pdf/pdf_fonts.dart' show FontMatch;
import '../../core/pdf/pdfium_edit.dart';
import '../pdf_editor/edit_items.dart';

/// "Preserve exact layout" (round 20): a PDF translated in place. The page is read as Edit Text sees it (visible text,
/// words drawn one by one joined into their line: [editableTextUnits]); pieces of one line in another look (a bold
/// word, a link's colour) join that line ([_visualLines]), lines join paragraphs ([paragraphsOf]). Each paragraph is
/// translated as a whole and written back where it was with the Edit Text engine ([PdfiumPage.editText]: the original
/// face or its closest bundled twin, in the paragraph's main look — size, colour, weight, slant — its alignment and line
/// distance), wrapped in the paragraph's width. A longer translation takes the free room below the paragraph (at most
/// 3 lines), then is made just as much smaller as it must (checked on the real wrap, at most 28 % smaller); a single
/// line takes the free room on its line. Pictures, drawings, links and form fields stay. Scanned pages (no text
/// objects) and text that can't be written in any face stay as they were.
// ponytail: justified paragraphs come back left-aligned (PDFium drops word spacing on save); text inside form XObjects
// and annotations is not translated; table cells of more than 3 words stacked in a column can still join (rows are
// found only from short cells with text beside them, not from the table's rules). Add when a real file needs it.

/// One block written as a whole: a paragraph, or a single line.
typedef LayoutBlock = ({
  int page,
  int lead, // the object the translation is written at (its first line's lead)
  List<int> members, // the other objects of the lead's own line unit (words drawn one by one)
  List<int> rest, // every other object of the block, removed once the translation is written
  String text,
  double size, // effective size of the lead (points)
  TextOverrides look, // the block's main look where it differs from the lead's (size, colour, weight, slant)
  double width, // width the text may take (view points)
  int lines, // lines it may take
  double? pitch, // the paragraph's line distance
  LineAlign align,
  bool wrap, // a paragraph wraps in [width]; a single line keeps one line
});

final _letter = RegExp(r'\p{L}', unicode: true);
final _lower = RegExp(r'^\p{Ll}', unicode: true);

int _letters(String t) => _letter.allMatches(t).length;

/// A visual line: its unit (led by the leftmost piece with letters, text and box of the whole line), the objects of
/// its other pieces, and each piece's look with its number of letters.
typedef _Line = ({TextUnit unit, List<int> extra, List<(SourceTextStyle, int)> looks});

/// Pieces on one baseline next to each other (at most 1.2 em apart) become one line: a bold word or a link inside a
/// sentence is translated with it, not alone on top of it. Pieces without letters before the first word (a bullet,
/// "1.") stay apart, untouched. Text not running left to right stays as it is.
List<_Line> _visualLines(List<TextUnit> units) {
  final flowing = [for (final u in units) if (u.style.baseline != null) u]..sort((a, b) => a.viewRect.left.compareTo(b.viewRect.left));
  final rows = <List<TextUnit>>[];
  for (final u in flowing) {
    final row = rows.where((r) {
      final last = r.last, s = math.max(last.style.size, u.style.size), gap = u.viewRect.left - last.viewRect.right;
      return (last.style.baseline!.dy - u.style.baseline!.dy).abs() <= s * .25 && gap >= -s * .3 && gap <= s * 1.2;
    }).firstOrNull;
    row == null ? rows.add([u]) : row.add(u);
  }
  _Line single(TextUnit u) => (unit: u, extra: const <int>[], looks: [(u.style, _letters(u.text))]);
  final out = <_Line>[for (final u in units) if (u.style.baseline == null) single(u)];
  for (final row in rows) {
    final start = row.indexWhere((u) => _letter.hasMatch(u.text));
    for (final u in row.take(start < 0 ? row.length : start)) {
      out.add(single(u));
    }
    if (start < 0) continue;
    final pieces = row.sublist(start);
    if (pieces.length == 1) {
      out.add(single(pieces.first));
      continue;
    }
    final lead = pieces.first;
    final text = StringBuffer(lead.text.trim());
    for (var i = 1; i < pieces.length; i++) {
      // A space where the pieces are a word apart; none before punctuation set tight against the word.
      if (pieces[i].viewRect.left - pieces[i - 1].viewRect.right > pieces[i].style.size * .12) text.write(' ');
      text.write(pieces[i].text.trim());
    }
    out.add((
      unit: (index: lead.index, members: lead.members, text: text.toString(), viewRect: pieces.map((u) => u.viewRect).reduce((a, b) => a.expandToInclude(b)), style: lead.style),
      extra: [for (final u in pieces.skip(1)) ...[u.index, ...u.members]],
      looks: [for (final u in pieces) (u.style, _letters(u.text))],
    ));
  }
  return out;
}

/// The look most of [looks]' letters have, as overrides of [lead] (null fields: the lead's own).
TextOverrides _mainLook(SourceTextStyle lead, Iterable<(SourceTextStyle, int)> looks) {
  final count = <String, int>{};
  final byKey = <String, SourceTextStyle>{};
  for (final (st, n) in looks) {
    final k = '${st.size.toStringAsFixed(1)}|${st.color}|${st.bold}|${st.italic}';
    count[k] = (count[k] ?? 0) + n;
    byKey[k] = st;
  }
  final main = byKey[count.entries.reduce((a, b) => b.value > a.value ? b : a).key]!;
  return TextOverrides(
    size: (main.size - lead.size).abs() > lead.size * .03 ? main.size : null,
    argb: main.color != lead.color ? main.color : null,
    bold: main.bold != lead.bold ? main.bold : null,
    italic: main.italic != lead.italic ? main.italic : null,
  );
}

/// The blocks of one page ([objs] as [pageTextObjects] reads them, page [viewW] × [viewH] view points), top to bottom.
/// Text without a letter (numbers, bullets, rules drawn as text) is left as it is.
List<LayoutBlock> layoutBlocks(int page, List<TextObj> objs, double viewW, double viewH) {
  final lines = _visualLines(editableTextUnits(objs, pageWidth: viewW));
  final byLead = {for (final l in lines) l.unit.index: l};
  // Alignment and line distance of each line's paragraph, on the joined lines.
  final units = withParagraphStyle([for (final l in lines) l.unit], pageWidth: viewW);
  // A line in another colour or weight starts a new block (a table's white header band over a cell, a bold heading
  // over its text): the translation is written in one look.
  String lookOf(TextUnit u) {
    final (st, _) = byLead[u.index]!.looks.reduce((a, b) => b.$2 > a.$2 ? b : a);
    return '${st.color}|${st.bold}';
  }

  // A short line with other text on its row (at most 3 words) is a table cell: cells stacked in a column are rows, not
  // a wrapped paragraph ("North / South / East" must not become one "Nord-Sud-Est" on the first row).
  final all = [for (final u in units) u.viewRect];
  bool cell(TextUnit u) {
    final r = u.viewRect;
    return u.text.trim().split(RegExp(r'\s+')).length <= 3 &&
        all.any((o) => (o.center.dy - r.center.dy).abs() < r.height / 2 && (o.left >= r.right || o.right <= r.left));
  }

  final paras = <List<TextUnit>>[];
  for (final p in paragraphsOf(units)) {
    var start = 0;
    for (var i = 1; i <= p.length; i++) {
      if (i == p.length || lookOf(p[i - 1]) != lookOf(p[i]) || (cell(p[i - 1]) && cell(p[i]))) {
        paras.add(p.sublist(start, i));
        start = i;
      }
    }
  }
  final inPara = {for (final p in paras) for (final u in p) u.index};
  final groups = [...paras, for (final u in units) if (!inPara.contains(u.index)) [u]]..sort((a, b) => a.first.viewRect.top.compareTo(b.first.viewRect.top));
  final boxes = [for (final u in units) u.viewRect];
  final out = <LayoutBlock>[];
  for (final g in groups) {
    final text = _joinLines([for (final u in g) u.text]);
    if (!_letter.hasMatch(text)) continue;
    final first = g.first, box = g.map((u) => u.viewRect).reduce((a, b) => a.expandToInclude(b));
    final own = {for (final u in g) u.viewRect};
    final others = [for (final r in boxes) if (!own.contains(r)) r];
    final size = first.style.size, pitch = first.style.linePitch;
    final look = _mainLook(first.style, [for (final u in g) ...byLead[u.index]!.looks]);
    final rest = [...byLead[first.index]!.extra, for (final u in g.skip(1)) ...[u.index, ...u.members, ...byLead[u.index]!.extra]];
    if (g.length > 1) {
      // Free room below the paragraph, down to the next text it overlaps or the page's bottom margin.
      final below = [for (final r in others) if (r.top >= box.bottom - 1 && r.left < box.right && r.right > box.left) r.top];
      final floor = math.min(below.isEmpty ? viewH - 36 : below.reduce(math.min), viewH - 36);
      final step = pitch ?? size * 1.2;
      final extra = step <= 0 ? 0 : ((floor - box.bottom - 2) / step).floor().clamp(0, 3);
      out.add((page: page, lead: first.index, members: first.members, rest: rest, text: text, size: size, look: look, width: box.width, lines: g.length + extra, pitch: pitch, align: first.style.align, wrap: true));
    } else {
      out.add((
        page: page,
        lead: first.index,
        members: first.members,
        rest: rest,
        text: text,
        size: size,
        look: look,
        width: _lineRoom(box, first.style.align, others, viewW),
        lines: 1,
        pitch: pitch,
        align: first.style.align,
        wrap: false,
      ));
    }
  }
  return out;
}

/// The lines of a paragraph as one text: a word hyphenated at a line's end is joined again.
String _joinLines(List<String> lines) {
  final b = StringBuffer();
  for (final raw in lines) {
    final l = raw.trim();
    if (l.isEmpty) continue;
    final s = b.toString();
    if (s.length > 1 && s.endsWith('-') && _letter.hasMatch(s[s.length - 2]) && _lower.hasMatch(l)) {
      b
        ..clear()
        ..write(s.substring(0, s.length - 1))
        ..write(l);
    } else {
      if (b.isNotEmpty) b.write(' ');
      b.write(l);
    }
  }
  return b.toString();
}

/// Width a single line may take: up to the next text on its line or the page's side margin (18 pt), on the side its
/// alignment grows to; a centred line grows evenly on both sides.
double _lineRoom(Rect box, LineAlign align, List<Rect> others, double viewW) {
  const margin = 18.0;
  final sameLine = [for (final r in others) if ((r.center.dy - box.center.dy).abs() < box.height / 2) r];
  final rightLimit = math.min(viewW - margin, [for (final r in sameLine) if (r.left >= box.right - 1) r.left - 4].fold(double.infinity, math.min));
  final leftLimit = math.max(margin, [for (final r in sameLine) if (r.right <= box.left + 1) r.right + 4].fold(double.negativeInfinity, math.max));
  final room = switch (align) {
    LineAlign.left => rightLimit - box.left,
    LineAlign.right => box.right - leftLimit,
    LineAlign.center => box.width + 2 * math.max(0.0, math.min(box.left - leftLimit, rightLimit - box.right)),
  };
  return math.max(box.width, room);
}

/// The blocks of [pages] (0-based) of the PDF at [path], and how many of those pages have no text to translate (scans).
Future<({List<LayoutBlock> blocks, int textless})> readLayoutBlocks(String path, List<int> pages, {String? password}) async {
  final read = await pdfiumRead(path, _reader(pages), password: password);
  final blocks = <LayoutBlock>[];
  var textless = 0;
  for (final r in read) {
    final b = layoutBlocks(r.page, r.objs, r.w, r.h);
    if (b.isEmpty) textless++;
    blocks.addAll(b);
  }
  return (blocks: blocks, textless: textless);
}

// Built here, at top level: the closure runs on PDFium's worker and may capture plain data only.
List<({int page, double w, double h, List<TextObj> objs})> Function(PdfiumEditor) _reader(List<int> pages) => (e) => [
  for (final i in pages)
    if (i >= 0 && i < e.pageCount) e.withPage(i, (p) => (page: i, w: p.viewWidth, h: p.viewHeight, objs: pageTextObjects(p))),
];

/// The PDF at [path] with each block of [blocks] replaced by [texts] (same order), written in place. [rtl]: the
/// translation reads right to left (Arabic): a paragraph that hung from its left edge hangs from its right one.
/// Returns the new PDF and how many blocks were written (the others could not be: kept in the original language).
Future<({Uint8List pdf, int written})> writeTranslatedLayout(String path, List<LayoutBlock> blocks, List<String> texts, {bool rtl = false, String? password}) async {
  Future<Uint8List> load(String a) async => (await rootBundle.load(a)).buffer.asUint8List();
  final fallback = (await load('assets/fonts/Inter-Regular.ttf'), await load('assets/fonts/Inter-Bold.ttf'), await load('assets/fonts/NotoNaskhArabic-Regular.ttf'));
  final byPage = <int, List<(LayoutBlock, String)>>{};
  for (var i = 0; i < blocks.length && i < texts.length; i++) {
    if (texts[i].trim().isNotEmpty && texts[i].trim() != blocks[i].text) (byPage[blocks[i].page] ??= []).add((blocks[i], texts[i].trim()));
  }
  final r = await pdfiumEditResult(path, _writer(byPage, rtl, fallback), password: password);
  return (pdf: r.pdf, written: r.result);
}

int Function(PdfiumEditor) _writer(Map<int, List<(LayoutBlock, String)>> byPage, bool rtl, (Uint8List, Uint8List, Uint8List) fallback) => (e) {
  e
    ..latinFontBytes = fallback.$1
    ..latinBoldFontBytes = fallback.$2
    ..arabicFontBytes = fallback.$3;
  var written = 0;
  for (final MapEntry(key: page, value: list) in byPage.entries) {
    if (page >= e.pageCount) continue;
    e.withPage(page, (p) {
      // Twins (the same words drawn again in place: fake bold, a shadow) go with the text they double, as in Edit Text.
      final all = [for (final t in p.textObjects()) (index: t.index, text: t.text, bounds: t.bounds)];
      final mine = {for (final (b, _) in list) ...[b.lead, ...b.members, ...b.rest]};
      List<int> twinsOf(int i) {
        final self = all.where((t) => t.index == i).firstOrNull;
        return self == null ? const [] : [for (final t in textTwinsOf(self, all)) if (!mine.contains(t)) t];
      }

      final remove = <int>{};
      for (final (b, text) in list) {
        final edit = _write(p, b, text, rtl);
        if (edit == null) continue;
        written++;
        remove.addAll([...b.members, ...b.rest, for (final i in [b.lead, ...b.members, ...b.rest]) ...twinsOf(i), if (edit.appended) b.lead]);
      }
      for (final i in remove.toList()..sort((a, b) => b.compareTo(a))) {
        p.removeObject(i);
      }
    });
  }
  return written;
};

/// Writes [text] for block [b] on page [p] in the block's main look, as large as fits: a paragraph is wrapped for real
/// at the estimated size ([fitScale]) and, while it takes more than its lines, undone and written 3 % smaller (down to
/// 72 %). Null when no face can write it (the page is unchanged).
TextEdit? _write(PdfiumPage p, LayoutBlock b, String text, bool rtl) {
  final base = b.look.size ?? b.size;
  TextOverrides at(double k) => TextOverrides(size: k == 1 && b.look.size == null ? null : base * k, argb: b.look.argb, bold: b.look.bold, italic: b.look.italic);
  final natural = p.measureText(b.lead, text, members: b.members, overrides: at(1));
  if (natural.resolution.match == FontMatch.failed) return null;
  final align = rtl && b.wrap && b.align == LineAlign.left ? LineAlign.right : b.align;
  final pitch = b.pitch == null ? null : b.pitch! * base / b.size;
  var k = fitScale(natural.width, b.width, b.lines, wrap: b.wrap);
  while (true) {
    final before = p.objectCount;
    final edit = p.editText(
      b.lead,
      text,
      fit: b.wrap ? TextFit.wrap : TextFit.expand,
      overrides: at(k),
      maxWidth: b.wrap ? b.width : null,
      linePitch: pitch == null ? null : pitch * k,
      members: b.members,
      align: align,
    );
    if (!edit.ok) return null;
    if (!b.wrap || !edit.appended || edit.lines <= b.lines || k <= .72) return edit;
    for (var i = p.objectCount - 1; i >= before; i--) {
      p.removeObject(i); // one more step smaller
    }
    k = math.max(.72, k - .03);
  }
}

/// Size factor (0.72–1) for a text [natural] view points wide on one line, to fit [lines] lines of [width] (a
/// paragraph, wrapped word by word: 4 % slack for the line ends; [_write] checks the real wrap) or one line of [width].
double fitScale(double natural, double width, int lines, {required bool wrap}) {
  if (natural <= 0 || width <= 0) return 1;
  final room = wrap ? lines * width / (natural * 1.04) : width / natural;
  return room.clamp(.72, 1.0).toDouble();
}
