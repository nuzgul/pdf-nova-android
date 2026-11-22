// Round 22 — pixel-fidelity harness for Edit Text ("when I edit one letter, only that letter changes").
// A scenario = a PDF, a line found by its words and a replacement. The edit goes through the editor's own Save
// ([applyEdits]); the original and the exported file are rendered by PDFium at the same deterministic settings and
// compared pixel by pixel. Every pixel that differs outside the changed glyphs' boxes is an unintended change.
// Evidence (original / edited / diff PNG + numbers) is written under build/fidelity/.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect, Size;

import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show passwordOnce;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show LineAlign;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';

import 'e2e_helpers.dart';

/// A PDF written by hand, object by object: the fixtures need exact control of the content-stream operators
/// (TJ kerning, Tc / Tw, CMYK colour, several streams per page …), which no generator library gives.
class RawPdf {
  final _objs = <List<int>?>[];

  int reserve() {
    _objs.add(null);
    return _objs.length;
  }

  void set(int n, String body) => _objs[n - 1] = latin1.encode(body);

  int add(String body) {
    _objs.add(latin1.encode(body));
    return _objs.length;
  }

  /// A stream object; [flate] compresses [data]. [dict]: extra entries ("/Type /XObject …"), without << >>.
  int stream(List<int> data, {String dict = '', bool flate = false}) {
    final d = flate ? zlib.encode(data) : data;
    _objs.add([...latin1.encode('<< $dict /Length ${d.length}${flate ? ' /Filter /FlateDecode' : ''} >>\nstream\n'), ...d, ...latin1.encode('\nendstream')]);
    return _objs.length;
  }

  Uint8List build(int root, {String trailer = ''}) {
    final out = BytesBuilder();
    out.add(latin1.encode('%PDF-1.4\n%âãÏÓ\n'));
    final offsets = <int>[];
    for (final (i, o) in _objs.indexed) {
      offsets.add(out.length);
      out.add(latin1.encode('${i + 1} 0 obj\n'));
      out.add(o!);
      out.add(latin1.encode('\nendobj\n'));
    }
    final xref = out.length;
    out.add(latin1.encode('xref\n0 ${_objs.length + 1}\n0000000000 65535 f \n'));
    for (final o in offsets) {
      out.add(latin1.encode('${o.toString().padLeft(10, '0')} 00000 n \n'));
    }
    out.add(latin1.encode('trailer\n<< /Size ${_objs.length + 1} /Root $root 0 R $trailer >>\nstartxref\n$xref\n%%EOF\n'));
    return out.toBytes();
  }
}

/// The "designed invoice": a hand-written US-Letter document of [pages] pages whose first page carries every text
/// feature an edit must not disturb — a kerned TJ line, Tc / Tw spacing, CMYK and RGB colours, several lines in one BT
/// (Td / T*), a table with borders and a shaded header, rotated text, horizontal scaling, text rise, outlined text, a
/// clip, an image, text inside a form XObject and a semi-transparent line. Standard fonts (not embedded, WinAnsi).
/// [flate]: compressed streams; [split]: page 1's content as an array of three streams, cut between operators.
Uint8List designedInvoice({int pages = 3, bool flate = false, bool split = false}) {
  final p = RawPdf();
  final catalog = p.reserve(), tree = p.reserve();
  final f1 = p.add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>');
  final f2 = p.add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>');
  final f3 = p.add('<< /Type /Font /Subtype /Type1 /BaseFont /Times-Roman /Encoding /WinAnsiEncoding >>');
  final f4 = p.add('<< /Type /Font /Subtype /Type1 /BaseFont /Times-Italic /Encoding /WinAnsiEncoding >>');
  final gs = p.add('<< /Type /ExtGState /ca 0.5 /CA 0.5 >>');
  final pixels = <int>[for (var i = 0; i < 16 * 16; i++) ...[40 + i % 16 * 12, 90 + i ~/ 16 * 9, 200 - i % 16 * 6]];
  final image = p.stream(pixels, dict: '/Type /XObject /Subtype /Image /Width 16 /Height 16 /ColorSpace /DeviceRGB /BitsPerComponent 8', flate: flate);
  final form = p.stream(
    latin1.encode('BT /F1 9 Tf 0.3 g 0 0 Td (Stamp inside a form XObject 77) Tj ET 0 0.5 0 RG 0 -3 160 14 re S'),
    dict: '/Type /XObject /Subtype /Form /BBox [-2 -5 170 16] /Resources << /Font << /F1 $f1 0 R >> >>',
    flate: flate,
  );
  final res = '<< /Font << /F1 $f1 0 R /F2 $f2 0 R /F3 $f3 0 R /F4 $f4 0 R >> /ExtGState << /GS1 $gs 0 R >> /XObject << /Im1 $image 0 R /Fm1 $form 0 R >> >>';
  const parts = [
    // heading, blue, bold
    'BT /F2 20 Tf 0.1 0.2 0.6 rg 72 720 Td (Invoice Number: 2026-001) Tj ET\n'
        // kerned line (TJ array) and a letter- / word-spaced heading
        'BT /F1 11 Tf 0 g 72 690 Td [(Pro) -15 (ject) 20 ( status: ) -30 (Comp) 12 (lete)] TJ ET\n'
        'BT /F1 11 Tf 0.2 g 2 Tc 5 Tw 72 670 Td (SPACED HEADING TEXT 5) Tj 0 Tc 0 Tw ET\n'
        // CMYK red, serif
        'BT /F3 12 Tf 0 1 1 0 k 72 650 Td (Amount: 1250.00) Tj ET\n'
        // one BT, three lines, TL / T* and a TJ
        'BT /F1 10 Tf 0 g 14 TL 72 620 Td (First line of the paragraph, 2026) Tj T* (Second line of the paragraph) Tj T* [(Third) -250 (line, kerned W) 80 (A) 60 (V) 60 (E)] TJ ET\n',
    // table: shaded header, grid, cells
    '0.85 g 72 500 300 20 re f 0 G 0.5 w 72 440 300 80 re S 72 500 m 372 500 l S 72 480 m 372 480 l S 72 460 m 372 460 l S 222 440 m 222 520 l S 302 440 m 302 520 l S\n'
        'BT /F2 10 Tf 0 g 78 506 Td (Item) Tj 150 0 Td (Qty) Tj 80 0 Td (Amount) Tj ET\n'
        'BT /F1 10 Tf 78 486 Td (Paper) Tj 150 0 Td (10) Tj 80 0 Td (45.00) Tj ET\n'
        'BT /F1 10 Tf 78 466 Td (Toner) Tj 150 0 Td (2) Tj 80 0 Td (78.00) Tj ET\n'
        'BT /F2 10 Tf 78 446 Td (Total) Tj 230 0 Td (123.00) Tj ET\n'
        // rotated 45 degrees, italic
        'BT /F4 12 Tf 0.4 0 0.5 rg 0.7071 0.7071 -0.7071 0.7071 430 560 Tm (Rotated label 45) Tj ET\n',
    // condensed + raised, outlined, clipped, image, form, semi-transparent
    'BT /F1 12 Tf 0 g 80 Tz 72 400 Td (Condensed text 80) Tj 100 Tz 3 Ts ( raised 3) Tj 0 Ts ET\n'
        'BT /F2 18 Tf 1 Tr 0.5 w 0.8 0 0 RG 72 370 Td (Outline 7) Tj ET\n'
        'q 72 330 220 22 re W n BT /F1 12 Tf 0 Tr 0 g 76 336 Td (Clipped text value 42 runs past the clip edge) Tj ET Q\n'
        'q 64 0 0 64 420 380 cm /Im1 Do Q\n'
        'q 1 0 0 1 72 290 cm /Fm1 Do Q\n'
        'q /GS1 gs BT /F2 14 Tf 0 0.4 0.2 rg 72 250 Td (Half transparent 50) Tj ET Q\n'
        "BT /F3 11 Tf 0 g 13 TL 72 220 Td (Quote line one) Tj (Quote line two, 8) ' 1 0.5 (Quote line three) \" ET\n",
  ];
  final kids = <int>[];
  for (var n = 0; n < pages; n++) {
    final List<int> contents;
    if (n == 0) {
      contents = split ? [for (final s in parts) p.stream(latin1.encode(s), flate: flate)] : [p.stream(latin1.encode(parts.join()), flate: flate)];
    } else {
      contents = [
        p.stream(
          latin1.encode(
            'BT /F2 16 Tf 0 g 72 720 Td (Page ${n + 1} of the designed invoice) Tj ET\n'
            'BT /F1 11 Tf 72 690 Td [(Terms: payment within ) -20 (30) 15 ( days, ref ${1000 + n})] TJ ET\n'
            '0 0 1 RG 72 600 200 60 re S\n',
          ),
          flate: flate,
        ),
      ];
    }
    kids.add(p.add('<< /Type /Page /Parent $tree 0 R /MediaBox [0 0 612 792] /Resources $res /Contents ${contents.length == 1 ? '${contents.single} 0 R' : '[${contents.map((c) => '$c 0 R').join(' ')}]'} >>'));
  }
  p.set(tree, '<< /Type /Pages /Count $pages /Kids [${kids.map((k) => '$k 0 R').join(' ')}] >>');
  p.set(catalog, '<< /Type /Catalog /Pages $tree 0 R >>');
  return p.build(catalog);
}

class PixelDiff {
  PixelDiff(this.width, this.height, this.any, this.visible, this.box, this.insideAny);
  final int width, height;

  /// Pixels outside the allowed region that differ at all / by more than 24 on a channel (anti-aliasing excluded).
  final int any, visible;

  /// Bounding box (pixels) of the differences outside the allowed region; null when there are none.
  final Rect? box;

  /// Pixels inside the allowed region that differ (the intended change).
  final int insideAny;
}

/// Compares two BGRA renders of the same size; [allowed]: pixel rects where a change is intended.
PixelDiff pixelDiff(Uint8List a, Uint8List b, int w, int h, List<Rect> allowed, {img.Image? mark}) {
  var any = 0, visible = 0, inside = 0;
  var l = w, t = h, r = -1, btm = -1;
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final o = (y * w + x) * 4;
      final d = math.max((a[o] - b[o]).abs(), math.max((a[o + 1] - b[o + 1]).abs(), (a[o + 2] - b[o + 2]).abs()));
      if (d == 0) continue;
      if (allowed.any((q) => x >= q.left && x < q.right && y >= q.top && y < q.bottom)) {
        inside++;
        mark?.setPixelRgb(x, y, 0, 150, 0);
        continue;
      }
      any++;
      if (d > 24) visible++;
      mark?.setPixelRgb(x, y, 255, 0, 0);
      l = math.min(l, x);
      t = math.min(t, y);
      r = math.max(r, x);
      btm = math.max(btm, y);
    }
  }
  return PixelDiff(w, h, any, visible, r < 0 ? null : Rect.fromLTRB(l.toDouble(), t.toDouble(), r + 1.0, btm + 1.0), inside);
}

img.Image _toImage(Uint8List bgra, int w, int h, {bool faint = false}) {
  final im = img.Image(width: w, height: h);
  for (var i = 0, p = 0; i < w * h; i++, p += 4) {
    var r = bgra[p + 2], g = bgra[p + 1], b = bgra[p];
    if (faint) {
      final v = 200 + (r + g + b) ~/ 14;
      r = g = b = v;
    }
    im.setPixelRgb(i % w, i ~/ w, r, g, b);
  }
  return im;
}

/// The characters of [page] with their boxes (view points), through PDFium's text page.
Future<({String text, List<Rect> rects})> pageChars(List<int> pdf, int page, {String? password}) async {
  final d = await PdfDocument.openData(Uint8List.fromList(pdf), passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null);
  try {
    final p = d.pages[page];
    final t = await p.loadStructuredText();
    return (text: t.fullText, rects: [for (final r in t.charRects) r.toRect(page: p, scaledPageSize: Size(p.width, p.height))]);
  } finally {
    await d.dispose();
  }
}

/// The boxes of characters [a, b) of the occurrence of [needle] that lies in [within].
List<Rect> _boxesOf(({String text, List<Rect> rects}) pc, String needle, Rect within, int a, int b) {
  for (var i = pc.text.indexOf(needle); i >= 0; i = pc.text.indexOf(needle, i + 1)) {
    if (within.inflate(4).contains(pc.rects[i].center)) return [for (var k = i + a; k < i + b && k < pc.rects.length; k++) pc.rects[k]];
  }
  return const [];
}

class Fidelity {
  Fidelity(this.name);
  final String name;
  late String editedPath;
  late Uint8List edited;
  final diffs = <int, PixelDiff>{}; // dpi → edited page
  var otherPagesDiffer = 0, otherPagesChecked = 0;
  var textOk = false;
  var textAfter = '';
  var sizeBefore = 0, sizeAfter = 0;
  var saveMs = 0;

  /// How Save wrote the edit: locked / flowed (the exact engine), or regenerated (PDFium rewrote the page) and [why].
  var how = '';
  String? why;
  var growth = 0.0;
  var signed = false;

  /// Bytes of the original file that are not the same in the result (an exact edit only blanks the stream it replaced).
  var sourceBytesChanged = -1;

  Map<String, Object?> toJson() => {
    'name': name,
    'how': how,
    if (why != null) 'why': why,
    'growth': double.parse(growth.toStringAsFixed(3)),
    'textOk': textOk,
    'otherPagesDiffer': otherPagesDiffer,
    'otherPagesChecked': otherPagesChecked,
    'sizeBefore': sizeBefore,
    'sizeAfter': sizeAfter,
    'sourceBytesChanged': sourceBytesChanged,
    'saveMs': saveMs,
    for (final e in diffs.entries) 'dpi${e.key}': {'outsideAny': e.value.any, 'outsideVisible': e.value.visible, 'inside': e.value.insideAny, 'box': e.value.box?.toString()},
  };

  /// No pixel changed outside the allowed region at any resolution, no other page changed, and the text reads back.
  bool get clean => textOk && otherPagesDiffer == 0 && diffs.values.every((d) => d.any == 0);
  int get outside => diffs.values.fold(0, (s, d) => s + d.any);
  @override
  String toString() => jsonEncode(toJson());
}

final fidelityDir = Directory('build/fidelity');
final fidelityLog = <Fidelity>[];

/// Replaces [find] by [replace] in the line of [page] that holds it (the [occurrence]-th such line), through the
/// editor's Save, and measures what changed on the exported file. A change is allowed only in the boxes of the changed
/// characters — and, when the edit was flowed (the line changed width), in the edited line from the change on (the
/// whole line for a centred one). [allowLine]: the whole edited line may change (how a regenerated page is judged).
Future<Fidelity> editAndMeasure(
  String name,
  Uint8List pdf, {
  int page = 0,
  required String find,
  required String replace,
  List<int> dpis = const [144, 300],
  bool allowLine = false,
  String? password,
  bool images = true,
  int occurrence = 0,
}) async {
  final f = Fidelity(name)..sizeBefore = pdf.length;
  final src = save('$name.pdf', pdf);
  final infos = await pageInfo(pdf, password: password);
  final units = editableTextUnits(await readTextObjects(src, page, password: password), pageWidth: infos[page].w);
  final holders = units.where((x) => x.text.contains(find)).toList();
  if (holders.length <= occurrence) throw StateError('$name: no line holds "$find": ${units.map((x) => '"${x.text}"').toList()}');
  final u = holders[occurrence];
  final at = u.text.indexOf(find);
  final newText = u.text.replaceRange(at, at + find.length, replace);
  final edit = TextObjectEdit(page: page, index: u.index, members: u.members, original: u.viewRect, originalText: u.text, style: u.style, text: newText);
  final sw = Stopwatch()..start();
  final saved = await applyEditsReport(src, [edit], password: password);
  f.saveMs = sw.elapsedMilliseconds;
  f.edited = saved.pdf;
  final outcome = saved.report.exact[edit.id];
  f.how = outcome?.mode?.name ?? (saved.report.spliced.contains(page) ? 'spliced' : 'regenerated');
  f.why = saved.report.declined[edit.id];
  f.growth = outcome?.growth ?? 0;
  f.signed = saved.report.signed;
  f.sizeAfter = f.edited.length;
  f.editedPath = save('${name}_edited.pdf', f.edited);
  if (f.edited.length >= pdf.length) {
    f.sourceBytesChanged = 0;
    for (var i = 0; i < pdf.length; i++) {
      if (pdf[i] != f.edited[i]) f.sourceBytesChanged++;
    }
  }

  // The line reads as typed in the exported file, and the page holds nothing more or less than the change.
  final before = await pageChars(pdf, page, password: password), after = await pageChars(f.edited, page, password: password);
  String flat(String s) => s.replaceAll(RegExp(r'\s+'), '');
  f.textAfter = after.text;
  final unitsAfter = editableTextUnits(await readTextObjects(f.editedPath, page, password: password), pageWidth: infos[page].w);
  f.textOk = unitsAfter.any((x) => flat(x.text) == flat(newText)) && flat(after.text).length == flat(before.text).length + flat(replace).length - flat(find).length;

  // Where a change is allowed.
  final allowedView = <Rect>[];
  final (a, b) = _changeRange(find, replace);
  final was = _boxesOf(before, find, u.viewRect, a, math.max(b, a + 1));
  final lineAfter = u.viewRect.inflate(f.growth.abs() + 2);
  final now = _boxesOf(after, replace, lineAfter, a, math.max(a + 1, replace.length - (find.length - b)));
  allowedView.addAll([...was, ...now]);
  if (allowLine || f.how == 'regenerated' || f.how == 'spliced') {
    // The line is set again (in a substitute face when its own lacks a glyph): it may grow by what was added.
    final extra = math.max(0, replace.length - find.length) * u.style.size;
    allowedView.add(Rect.fromLTRB(lineAfter.left - extra, lineAfter.top, lineAfter.right + extra, lineAfter.bottom));
  } else if (f.how == 'flowed') {
    final changeLeft = [...was, ...now].map((r) => r.left).fold(u.viewRect.right, math.min), changeRight = [...was, ...now].map((r) => r.right).fold(u.viewRect.left, math.max);
    allowedView.add(switch (u.style.align) {
      LineAlign.left => Rect.fromLTRB(changeLeft - 1, lineAfter.top, lineAfter.right, lineAfter.bottom),
      LineAlign.right => Rect.fromLTRB(lineAfter.left, lineAfter.top, changeRight + 1, lineAfter.bottom),
      LineAlign.center => lineAfter,
    });
  }
  final out = Directory('${fidelityDir.path}/$name')..createSync(recursive: true);
  for (final dpi in dpis) {
    final o = await render(pdf, page: page, dpi: dpi.toDouble(), password: password), e = await render(f.edited, page: page, dpi: dpi.toDouble(), password: password);
    if (o.width != e.width || o.height != e.height) throw StateError('$name: page size changed');
    final k = dpi / 72;
    final allowed = [for (final r in allowedView) Rect.fromLTRB((r.left * k).floorToDouble() - 2, (r.top * k).floorToDouble() - 2, (r.right * k).ceilToDouble() + 2, (r.bottom * k).ceilToDouble() + 2)];
    final mark = images && dpi == dpis.first ? _toImage(e.bgra, e.width, e.height, faint: true) : null;
    f.diffs[dpi] = pixelDiff(o.bgra, e.bgra, o.width, o.height, allowed, mark: mark);
    if (mark != null) {
      File('${out.path}/original.png').writeAsBytesSync(img.encodePng(_toImage(o.bgra, o.width, o.height)));
      File('${out.path}/edited.png').writeAsBytesSync(img.encodePng(_toImage(e.bgra, e.width, e.height)));
      File('${out.path}/diff.png').writeAsBytesSync(img.encodePng(mark));
    }
  }
  // Every other page renders exactly as before (all of them up to 60 pages, else 16 spread over the document).
  final n = infos.length;
  final others = n <= 60 ? [for (var i = 0; i < n; i++) i] : {0, 1, page - 1, page + 1, n - 2, n - 1, for (var i = 0; i < 10; i++) i * n ~/ 10}.where((i) => i >= 0 && i < n).toList();
  for (final i in others) {
    if (i == page) continue;
    f.otherPagesChecked++;
    final o = await render(pdf, page: i, dpi: 96, password: password), e = await render(f.edited, page: i, dpi: 96, password: password);
    if (!_same(o.bgra, e.bgra)) f.otherPagesDiffer++;
  }
  File('${out.path}/result.json').writeAsStringSync(jsonEncode(f.toJson()));
  fidelityLog.add(f);
  return f;
}

/// Round 24: saves [items] (any editor edits) on [page] through the editor's Save and measures the exported page: a
/// change is allowed only inside [allowed] (view rects, points); every other page must render as before. [present]:
/// words the page must read afterwards; [gone]: words it must no longer read. [Fidelity.how]: "spliced" when the page
/// kept its own content stream (edited objects taken out, new ones appended), "regenerated" when PDFium wrote it again.
Future<Fidelity> itemsAndMeasure(String name, Uint8List pdf, List<EditItem> items, {int page = 0, required List<Rect> allowed, List<String> present = const [], List<String> gone = const [], List<int> dpis = const [144, 300]}) async {
  final f = Fidelity(name)..sizeBefore = pdf.length;
  final src = save('$name.pdf', pdf);
  final sw = Stopwatch()..start();
  final saved = await applyEditsReport(src, items);
  f.saveMs = sw.elapsedMilliseconds;
  f.edited = saved.pdf;
  f.how = saved.report.regenerated.contains(page) ? 'regenerated' : (saved.report.spliced.contains(page) ? 'spliced' : (saved.report.exact.isNotEmpty ? 'exact' : 'other'));
  f.why = saved.report.spliceDeclined[page];
  f.signed = saved.report.signed;
  f.sizeAfter = f.edited.length;
  f.editedPath = save('${name}_edited.pdf', f.edited);
  if (f.edited.length >= pdf.length) {
    f.sourceBytesChanged = 0;
    for (var i = 0; i < pdf.length; i++) {
      if (pdf[i] != f.edited[i]) f.sourceBytesChanged++;
    }
  }
  final before = (await pageChars(pdf, page)).text, after = (await pageChars(f.edited, page)).text;
  f.textAfter = after;
  String flat(String s) => s.replaceAll(RegExp(r'\s+'), '');
  f.textOk = present.every((w) => flat(after).contains(flat(w))) && gone.every((w) => flat(before).contains(flat(w)) && !flat(after).contains(flat(w)));
  final out = Directory('${fidelityDir.path}/$name')..createSync(recursive: true);
  for (final dpi in dpis) {
    final o = await render(pdf, page: page, dpi: dpi.toDouble()), e = await render(f.edited, page: page, dpi: dpi.toDouble());
    if (o.width != e.width || o.height != e.height) throw StateError('$name: page size changed');
    final k = dpi / 72;
    final px = [for (final r in allowed) Rect.fromLTRB((r.left * k).floorToDouble() - 2, (r.top * k).floorToDouble() - 2, (r.right * k).ceilToDouble() + 2, (r.bottom * k).ceilToDouble() + 2)];
    final mark = dpi == dpis.first ? _toImage(e.bgra, e.width, e.height, faint: true) : null;
    f.diffs[dpi] = pixelDiff(o.bgra, e.bgra, o.width, o.height, px, mark: mark);
    if (mark != null) {
      File('${out.path}/original.png').writeAsBytesSync(img.encodePng(_toImage(o.bgra, o.width, o.height)));
      File('${out.path}/edited.png').writeAsBytesSync(img.encodePng(_toImage(e.bgra, e.width, e.height)));
      File('${out.path}/diff.png').writeAsBytesSync(img.encodePng(mark));
    }
  }
  final n = (await pageInfo(pdf)).length;
  for (var i = 0; i < n && i < 60; i++) {
    if (i == page) continue;
    f.otherPagesChecked++;
    final o = await render(pdf, page: i, dpi: 96), e = await render(f.edited, page: i, dpi: 96);
    if (!_same(o.bgra, e.bgra)) f.otherPagesDiffer++;
  }
  File('${out.path}/result.json').writeAsStringSync(jsonEncode(f.toJson()));
  fidelityLog.add(f);
  return f;
}

bool _same(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

(int, int) _changeRange(String old, String text) {
  var p = 0;
  while (p < old.length && p < text.length && old.codeUnitAt(p) == text.codeUnitAt(p)) {
    p++;
  }
  var s = 0;
  while (s < old.length - p && s < text.length - p && old.codeUnitAt(old.length - 1 - s) == text.codeUnitAt(text.length - 1 - s)) {
    s++;
  }
  return (p, old.length - s);
}

/// Writes the run's table (build/fidelity/[suite].json + .md) for the round report.
void writeFidelityReport(String suite) {
  fidelityDir.createSync(recursive: true);
  File('${fidelityDir.path}/$suite.json').writeAsStringSync(const JsonEncoder.withIndent(' ').convert([for (final f in fidelityLog) f.toJson()]));
  final md = StringBuffer('| Scenario | Saved as | Text | Outside px (any / visible) @144 | @300 | Other pages changed | Bytes before → after | Save ms |\n|---|---|---|---|---|---|---|---|\n');
  for (final f in fidelityLog) {
    String d(int dpi) => f.diffs[dpi] == null ? '-' : '${f.diffs[dpi]!.any} / ${f.diffs[dpi]!.visible}';
    md.writeln('| ${f.name} | ${f.how} | ${f.textOk ? 'ok' : 'WRONG'} | ${d(144)} | ${d(300)} | ${f.otherPagesDiffer} | ${f.sizeBefore} → ${f.sizeAfter} | ${f.saveMs} |');
  }
  File('${fidelityDir.path}/$suite.md').writeAsStringSync(md.toString());
}
