import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter/services.dart' show rootBundle;

import '../../core/pdf/pdf_fonts.dart' show FontMatch;
import '../../core/pdf/pdfium_edit.dart';
import '../pdf_editor/edit_items.dart';

/// "Preserve exact layout" (round 20): a PDF translated in place. Each paragraph is read as Edit Text sees it (visible
/// text, words drawn one by one joined into their line, lines into paragraphs: [editableTextUnits] + [paragraphsOf]),
/// translated as a whole, and written back where it was with the Edit Text engine ([PdfiumPage.editText]: the original
/// face or its closest bundled twin, size, colour, alignment), wrapped in the paragraph's width. A longer translation
/// takes the free room below the paragraph (at most 3 lines) and is then made up to 25 % smaller; a single line takes
/// the free room on its line. Pictures, drawings, links and form fields stay. Scanned pages (no text objects) and text
/// that can't be written in any face stay as they were.
// ponytail: text inside form XObjects and annotations is not translated; add when a real file needs it.

/// One block written as a whole: a paragraph, or a single line.
typedef LayoutBlock = ({
  int page,
  int lead, // the object the translation is written at (its first line's lead)
  List<int> members, // the other objects of that first line (words drawn one by one)
  List<int> rest, // every object of the following lines, removed once the translation is written
  String text,
  double size, // effective size of the first line (points)
  double width, // width the text may take (view points)
  int lines, // lines it may take
  double? pitch, // the paragraph's line distance
  LineAlign align,
  bool wrap, // a paragraph wraps in [width]; a single line keeps one line
});

final _letter = RegExp(r'\p{L}', unicode: true);
final _lower = RegExp(r'^\p{Ll}', unicode: true);

/// The blocks of one page ([objs] as [pageTextObjects] reads them, page [viewW] × [viewH] view points), top to bottom.
/// Text without a letter (numbers, bullets, rules drawn as text) is left as it is.
List<LayoutBlock> layoutBlocks(int page, List<TextObj> objs, double viewW, double viewH) {
  final units = editableTextUnits(objs, pageWidth: viewW);
  final paras = paragraphsOf(units);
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
    if (g.length > 1) {
      // Free room below the paragraph, down to the next text it overlaps or the page's bottom margin.
      final below = [for (final r in others) if (r.top >= box.bottom - 1 && r.left < box.right && r.right > box.left) r.top];
      final floor = math.min(below.isEmpty ? viewH - 36 : below.reduce(math.min), viewH - 36);
      final step = pitch ?? size * 1.2;
      final extra = step <= 0 ? 0 : ((floor - box.bottom - 2) / step).floor().clamp(0, 3);
      out.add((
        page: page,
        lead: first.index,
        members: first.members,
        rest: [for (final u in g.skip(1)) ...[u.index, ...u.members]],
        text: text,
        size: size,
        width: box.width,
        lines: g.length + extra,
        pitch: pitch,
        align: first.style.align,
        wrap: true,
      ));
    } else {
      out.add((page: page, lead: first.index, members: first.members, rest: const [], text: text, size: size, width: _lineRoom(box, first.style.align, others, viewW), lines: 1, pitch: pitch, align: first.style.align, wrap: false));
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
        final natural = p.measureText(b.lead, text, members: b.members);
        if (natural.resolution.match == FontMatch.failed) continue;
        final k = fitScale(natural.width, b.width, b.lines, wrap: b.wrap);
        final align = rtl && b.wrap && b.align == LineAlign.left ? LineAlign.right : b.align;
        final edit = p.editText(
          b.lead,
          text,
          fit: b.wrap ? TextFit.wrap : TextFit.expand,
          overrides: k < 1 ? TextOverrides(size: b.size * k) : null,
          maxWidth: b.wrap ? b.width : null,
          linePitch: b.pitch == null ? null : b.pitch! * k,
          members: b.members,
          align: align,
        );
        if (!edit.ok) continue;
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

/// Size factor (0.75–1) for a text [natural] view points wide on one line, to fit [lines] lines of [width] (a
/// paragraph, wrapped word by word: 4 % slack for the line ends) or one line of [width].
double fitScale(double natural, double width, int lines, {required bool wrap}) {
  if (natural <= 0 || width <= 0) return 1;
  if (!wrap) return (width / natural).clamp(.75, 1.0).toDouble();
  for (final k in const [1.0, .93, .86, .8, .75]) {
    if ((natural * k * 1.04 / width).ceil() <= lines) return k;
  }
  return .75;
}
