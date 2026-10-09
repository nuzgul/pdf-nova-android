// Round 11 P0 (owner items 5, 7, 8, 9, 30): Edit Text verified on the EXPORTED file, never in the preview.
// Inputs: the Word / Excel / PowerPoint fixtures in test_assets/conversion (real ArialMT, Arial-BoldMT, Arial-
// BoldItalicMT, TimesNewRomanPS-ItalicMT, Calibri, Georgia-Bold, Cambria subsets, a justified paragraph set with Tw,
// a label / value table, two columns, Arabic in an ABCDEE+ArialMT subset) and a package:pdf page with embedded
// subsets of Liberation Sans under the name "ABCDEE+ArialMTNovaFont", Montserrat Italic, Lato Bold, Roboto, Noto
// Naskh, plus a hand-written page without any colour operator. Each case: open → select the run as Edit Text lists
// it → change its words (once with characters the subset has, once with characters it lacks) → save through
// applyEdits (what Save runs) → reopen the exported file → compare family, size, weight, slant, colour, baseline →
// the new words once (two independent readers), the old words gone, no double ink. R11_CROPS=1 writes before / after
// crops and a results table to docs/round11/text/.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/fonts/bundled_fonts.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

import 'e2e_helpers.dart';

const a4w = 595.28;
final crops = Platform.environment['R11_CROPS'] == '1';
final cropDir = Directory('docs/round11/text');
final rows = <String>[];

String hex(int argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

Future<List<TextUnit>> unitsOf(String path, {double pageWidth = a4w}) async => editableTextUnits(await readTextObjects(path, 0), pageWidth: pageWidth);

TextUnit unit(List<TextUnit> units, String startsWith) =>
    units.firstWhere((u) => u.text.trim().startsWith(startsWith), orElse: () => throw StateError('no "$startsWith" in ${units.map((u) => '"${u.text}"').toList()}'));

/// One edit, exported and reopened: the unit that now carries [marker] on the original's baseline.
Future<({String out, TextUnit after, List<TextUnit> all})> edit(String src, TextUnit u, String newText, String marker, {String name = 'edited', TextFit fit = TextFit.expand}) async {
  final bytes = await applyEdits(src, [TextObjectEdit(page: 0, index: u.index, members: u.members, original: u.viewRect, originalText: u.text, style: u.style, text: newText, fit: fit)]);
  final out = save('$name.pdf', bytes);
  final all = await unitsOf(out);
  final after = all.where((x) => x.text.contains(marker) && (x.viewRect.center.dy - u.viewRect.center.dy).abs() < u.viewRect.height).toList();
  expect(after, hasLength(1), reason: 'exactly one line carries "$marker" on the original baseline: ${after.map((x) => '"${x.text}"').toList()}');
  return (out: out, after: after.single, all: all);
}

Future<void> crop(String name, List<int> pdf, Rect box, {double dpi = 300}) async {
  if (!crops) return;
  final im = await render(pdf, dpi: dpi);
  final k = dpi / 72;
  final r = Rect.fromLTRB(box.left - 8, box.top - 8, math.max(box.right, box.left + 160) + 8, box.bottom + 8);
  final x0 = math.max(0, (r.left * k).floor()), y0 = math.max(0, (r.top * k).floor());
  final x1 = math.min(im.width, (r.right * k).ceil()), y1 = math.min(im.height, (r.bottom * k).ceil());
  final out = img.Image(width: x1 - x0, height: y1 - y0);
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      final o = (y * im.width + x) * 4;
      out.setPixelRgb(x - x0, y - y0, im.bgra[o + 2], im.bgra[o + 1], im.bgra[o]);
    }
  }
  cropDir.createSync(recursive: true);
  File('${cropDir.path}/$name.png').writeAsBytesSync(img.encodePng(out));
}

/// Share of changed pixels outside [box] between two renders of the same page (regeneration side effects).
Future<double> diffOutside(List<int> a, List<int> b, Rect box, {double dpi = 100}) async {
  final ra = await render(a, dpi: dpi), rb = await render(b, dpi: dpi);
  final k = dpi / 72, ex = box.inflate(3);
  var diff = 0, all = 0;
  for (var y = 0; y < math.min(ra.height, rb.height); y++) {
    for (var x = 0; x < math.min(ra.width, rb.width); x++) {
      if (ex.contains(Offset(x / k, y / k))) continue;
      final o = (y * ra.width + x) * 4;
      all++;
      if ((ra.bgra[o] - rb.bgra[o]).abs() + (ra.bgra[o + 1] - rb.bgra[o + 1]).abs() + (ra.bgra[o + 2] - rb.bgra[o + 2]).abs() > 48) diff++;
    }
  }
  return all == 0 ? 0 : diff / all;
}

/// The full check of one case (owner item 9): style kept, one occurrence, old words gone, no double ink, neighbours
/// untouched, crops written. [twins]: families accepted when the subset lacks a typed character.
Future<void> check(
  String caseName,
  String src,
  TextUnit u,
  String newText, {
  required String marker,
  required String oldWord,
  Set<String> twins = const {},
  bool expectExact = false,
  double sizeTol = .06,
  double baselineTol = .5,
}) async {
  final before = u.style.source!;
  final srcBytes = File(src).readAsBytesSync();
  final m = await measureText(src, 0, u.index, newText, members: u.members);
  final r = await edit(src, u, newText, marker, name: caseName);
  final after = r.after.style.source!;
  final outBytes = File(r.out).readAsBytesSync();
  final family = after.family;
  final accepted = {before.family, ...twins};
  expect(accepted, contains(family), reason: '$caseName: written in ${after.baseFont} → family "$family" (resolution ${m.resolution})');
  if (expectExact) expect([m.resolution.match, family], [FontMatch.exact, before.family], reason: '$caseName: the subset has every character, so the original program is re-set');
  expect(after.effectiveSize, closeTo(before.effectiveSize, sizeTol), reason: '$caseName size');
  expect(after.weight, before.weight, reason: '$caseName weight');
  expect(after.italic, before.italic, reason: '$caseName slant');
  expect(after.fillArgb, before.fillArgb, reason: '$caseName colour ${hex(before.fillArgb)} → ${hex(after.fillArgb)}');
  expect(after.baselineY, closeTo(before.baselineY, baselineTol), reason: '$caseName baseline');
  switch (u.style.align) {
    case LineAlign.left:
      expect(r.after.viewRect.left, closeTo(u.viewRect.left, 1.0), reason: '$caseName left edge');
    case LineAlign.center:
      expect(r.after.viewRect.center.dx, closeTo(u.viewRect.center.dx, 1.0), reason: '$caseName centre (centred line)');
    case LineAlign.right:
      expect(r.after.viewRect.right, closeTo(u.viewRect.right, 1.0), reason: '$caseName right edge');
  }
  // One result: both readers find the new words once and the old word nowhere.
  final pdfiumText = (await texts(outBytes))[0], sfText = sfTexts(outBytes)[0];
  expect(RegExp(RegExp.escape(marker)).allMatches(pdfiumText).length, 1, reason: '$caseName: "$marker" once (PDFium): ${pdfiumText.replaceAll('\n', ' | ')}');
  expect(sfText.contains(marker), isTrue, reason: '$caseName: "$marker" readable by Syncfusion too');
  final oldBefore = RegExp(RegExp.escape(oldWord)).allMatches((await texts(srcBytes))[0]).length;
  expect(RegExp(RegExp.escape(oldWord)).allMatches(pdfiumText).length, oldBefore - 1, reason: '$caseName: the old word "$oldWord" is gone from the edited line');
  expect(
    r.all.where((x) => x.text.contains(oldWord) && (x.viewRect.center.dy - u.viewRect.center.dy).abs() < u.viewRect.height && x.viewRect.left < u.viewRect.right && x.viewRect.right > u.viewRect.left),
    isEmpty,
    reason: '$caseName: no object with the old words where the line was',
  );
  // No double ink: the new line's box is not darker than a single line of text would be.
  final box = r.after.viewRect.expandToInclude(u.viewRect);
  final inkBefore = await inkShare(srcBytes, u.viewRect, dpi: 150, dark: 160), inkAfter = await inkShare(outBytes, r.after.viewRect, dpi: 150, dark: 160);
  expect(inkAfter, lessThan(math.max(inkBefore * 1.6, .02)), reason: '$caseName: ink share $inkBefore → $inkAfter (a duplicate would roughly double it)');
  expect(inkAfter, greaterThan(.005), reason: '$caseName: the new text is drawn');
  expect(await diffOutside(srcBytes, outBytes, box), lessThan(.003), reason: '$caseName: the rest of the page is untouched');
  await crop('${caseName}_before', srcBytes, u.viewRect);
  await crop('${caseName}_after', outBytes, box);
  rows.add('| $caseName | ${before.baseFont}${before.subset ? ' (subset)' : ''} | ${before.family} ${before.weight}${before.italic ? ' it' : ''} ${before.effectiveSize.toStringAsFixed(2)} pt ${hex(before.fillArgb)} | '
      '${m.resolution.label} ${m.resolution.familyUsed} | ${after.family} ${after.weight}${after.italic ? ' it' : ''} ${after.effectiveSize.toStringAsFixed(2)} pt ${hex(after.fillArgb)} | ${after.baseFont} | Δy ${(after.baselineY - before.baselineY).abs().toStringAsFixed(2)} |');
}

/// package:pdf page: Liberation Sans embedded under an Arial name with a subset prefix (as Word names it), Montserrat
/// Italic, Lato Bold, Roboto, Noto Naskh, several sizes and colours.
Future<Uint8List> embeddedPdf() async {
  final reg = BundledFonts.fromJson(File(bundledFontsManifest).readAsStringSync());
  Uint8List asset(String ps) => File(reg.fonts.firstWhere((f) => f.psName == ps).asset).readAsBytesSync();
  final arial = pw.Font.ttf(ByteData.sublistView(psRename(asset('LiberationSans'), 'ArialMT')));
  final mont = pw.Font.ttf(ByteData.sublistView(asset('Montserrat-Italic')));
  final lato = pw.Font.ttf(ByteData.sublistView(asset('Lato-Bold')));
  final roboto = pw.Font.ttf(ByteData.sublistView(asset('Roboto-Regular')));
  final naskh = pw.Font.ttf(ByteData.sublistView(File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytesSync()));
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Invoice Number: 3582', style: pw.TextStyle(font: arial, fontSize: 10.5)),
          pw.Text('Digits 0123456789 keep the subset complete', style: pw.TextStyle(font: arial, fontSize: 10.5)),
          pw.SizedBox(height: 8),
          pw.Text('Custom embedded italic', style: pw.TextStyle(font: mont, fontSize: 10.5, color: const PdfColor.fromInt(0xFF242424))),
          pw.SizedBox(height: 8),
          pw.Text('Small bold note', style: pw.TextStyle(font: lato, fontSize: 8.5, color: const PdfColor.fromInt(0xFF0E9F6E))),
          pw.SizedBox(height: 8),
          pw.Text('Big heading', style: pw.TextStyle(font: roboto, fontSize: 24, color: const PdfColor.fromInt(0xFF1D4ED8))),
          pw.SizedBox(height: 8),
          pw.Text('فاتورة رقم 4821', style: pw.TextStyle(font: naskh, fontSize: 14), textDirection: pw.TextDirection.rtl),
        ],
      ),
    ),
  );
  final bytes = await doc.save();
  // psRename pads the name to the old length (14: "LiberationSans" → "ArialMTNovaFon"); Word's subset tag, same byte length.
  final from = latin1.encode('/ArialMTNovaFon'), to = latin1.encode('/ABCDEE+ArialMT');
  expect(from.length, to.length);
  var n = 0;
  for (var i = 0; i + from.length <= bytes.length; i++) {
    var ok = true;
    for (var k = 0; k < from.length && ok; k++) {
      ok = bytes[i + k] == from[k];
    }
    if (ok) {
      bytes.setRange(i, i + to.length, to);
      n++;
    }
  }
  expect(n, greaterThan(0), reason: 'the BaseFont was renamed');
  return bytes;
}

/// Minimal page: Helvetica, no colour operator at all (the PDF default black), one line.
Uint8List rawPdf() {
  const content = 'BT /F1 12 Tf 1 0 0 1 72 700 Tm (Plain default line) Tj ET\n';
  final objs = [
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595.28 841.89] /Resources << /Font << /F1 4 0 R >> >> /Contents 5 0 R >>',
    '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>',
    '<< /Length ${content.length} >>\nstream\n$content\nendstream',
  ];
  final b = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (final (i, o) in objs.indexed) {
    offsets.add(b.length);
    b.write('${i + 1} 0 obj\n$o\nendobj\n');
  }
  final xref = b.length;
  b.write('xref\n0 ${objs.length + 1}\n0000000000 65535 f \n');
  for (final o in offsets) {
    b.write('${o.toString().padLeft(10, '0')} 00000 n \n');
  }
  b.write('trailer\n<< /Size ${objs.length + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n');
  return Uint8List.fromList(latin1.encode(b.toString()));
}

void main() {
  setUpAll(() => initEngines('r11_text'));
  tearDownAll(() async {
    if (crops) {
      cropDir.createSync(recursive: true);
      File('${cropDir.path}/RESULTS.md').writeAsStringSync(
        '# Round 11 Edit Text — exported-file results (test/e2e/edit_text_round11_test.dart)\n\n'
        '| case | PDF font | before (family weight size colour) | resolution | after | written as | baseline |\n|---|---|---|---|---|---|---|\n${rows.join('\n')}\n',
      );
    }
    await disposeEngines();
  });

  const styles = 'test_assets/conversion/docx_text_styles.ref.pdf';

  test('Word: Arial regular — characters the subset has are re-set in the original program (EXACT, in place)', () async {
    final u = unit(await unitsOf(styles), 'Arial 11 pt regular');
    expect([u.style.family, u.style.weight, u.style.italic, u.style.source!.embedded], ['Arial', 400, false, true]);
    expect(u.style.weight, 400, reason: 'Word writes StemV 40: PDFium calls it 200, the inspector must not say Light');
    await check('word_arial_regular_inside', styles, u, 'Arial 11 pt natural, ', marker: 'natural', oldWord: 'regular', expectExact: true);
  });

  test('Word: Arial regular — a character the subset lacks: the metric twin Liberation Sans, same size / weight / colour / baseline', () async {
    final u = unit(await unitsOf(styles), 'Arial 11 pt regular');
    await check('word_arial_regular_outside', styles, u, 'Arial 11 pt Zq normal, ', marker: 'Zq', oldWord: 'regular', twins: {'Liberation Sans'});
  });

  test('Word: Arial bold / bold italic red keep weight 700, slant and #C00000', () async {
    final units = await unitsOf(styles);
    final bold = units.where((u) => u.text.trim() == 'bold,' && u.style.fontName == 'Arial-BoldMT').single;
    expect([bold.style.weight, bold.style.bold], [700, true]);
    await check('word_arial_bold', styles, bold, 'bolder, ', marker: 'bolder', oldWord: 'bold,', twins: {'Liberation Sans'});
    final bi = units.where((u) => u.text.trim() == 'bold italic red.' && u.style.fontName == 'Arial-BoldItalicMT').single;
    expect([bi.style.weight, bi.style.italic, hex(bi.style.color)], [700, true, '#C00000']);
    await check('word_arial_bolditalic_red', styles, bi, 'bold italic blue.', marker: 'blue', oldWord: 'red.', twins: {'Liberation Sans'});
  });

  test('Word: Times New Roman regular (EXACT) and italic (Liberation Serif Italic when the subset lacks a letter)', () async {
    final units = await unitsOf(styles);
    final tnr = unit(units, 'Times New Roman 12 pt regular');
    expect([tnr.style.family, tnr.style.weight], ['Times New Roman', 400]);
    await check('word_times_regular_inside', styles, tnr, 'Times New Roman 12 pt normal, ', marker: 'normal', oldWord: 'regular', expectExact: true);
    final it = units.where((u) => u.text.trim() == 'italic,' && u.style.fontName == 'TimesNewRomanPS-ItalicMT').single;
    expect([it.style.italic, it.style.weight], [true, 400]);
    await check('word_times_italic', styles, it, 'italics, ', marker: 'italics', oldWord: 'italic,', twins: {'Liberation Serif'});
  });

  test('Word: Calibri 10 pt regular — EXACT inside the subset, Carlito outside; weight is Regular, not Light', () async {
    final u = unit(await unitsOf(styles), 'Calibri 10 pt regular');
    expect([u.style.family, u.style.weight, u.style.size], ['Calibri', 400, closeTo(9.96, .01)]);
    await check('word_calibri_inside', styles, u, 'Calibri 10 pt popular, ', marker: 'popular', oldWord: 'regular', expectExact: true);
    await check('word_calibri_outside', styles, u, 'Calibri 10 pt Z popular, ', marker: 'Z popular', oldWord: 'regular', twins: {'Carlito'});
  });

  test('Word: Georgia 13 pt and the Georgia-Bold 24 pt coloured title: Gelasio keeps size, weight and #1F3A68', () async {
    final units = await unitsOf(styles);
    final g = unit(units, 'Georgia 13 pt regular');
    expect([g.style.family, g.style.size], ['Georgia', closeTo(12.96, .01)]);
    await check('word_georgia_outside', styles, g, 'Georgia 13 pt Zq normal, ', marker: 'Zq', oldWord: 'regular', twins: {'Gelasio'});
    final title = unit(units, 'Quarterly report');
    expect([title.style.family, title.style.weight, title.style.size, hex(title.style.color)], ['Georgia', 700, 24.0, '#1F3A68']);
    await check('word_georgia_bold_title', styles, title, 'Quarterly summary 2026', marker: '2026', oldWord: 'report', twins: {'Gelasio'});
  });

  test('Word: Cambria header → Caladea (serif twin)', () async {
    final u = unit(await unitsOf(styles), 'PDF NOVA conversion fixture');
    expect(u.style.family, 'Cambria');
    await check('word_cambria_outside', styles, u, 'PDF NOVA conversion Zq', marker: 'Zq', oldWord: 'fixture', twins: {'Caladea'});
  });

  test('Word: a justified line (Tw from justification) keeps its words where they were, written per word, not per letter', () async {
    final src = styles;
    final units = await unitsOf(src);
    final u = unit(units, 'This paragraph is justified.');
    expect(u.style.source!.wordSpacing, greaterThan(.15), reason: 'Word justifies with Tw');
    final countBefore = (await readTextObjects(src, 0)).length;
    await check('word_justified', src, u, u.text.replaceFirst('brown fox', 'brown cat'), marker: 'brown cat', oldWord: 'fox jumps over the lazy dog. The', expectExact: true, baselineTol: .1);
    final out = await readTextObjects('${e2eDir.path}/word_justified.pdf', 0);
    final words = u.text.trim().split(' ').length;
    expect(out.length, lessThanOrEqualTo(countBefore + words + 40), reason: 'per word (${out.length} objects), not per glyph (${u.text.length} glyphs per justified line)');
    final line = out.where((o) => (o.viewRect.center.dy - u.viewRect.center.dy).abs() < u.viewRect.height).toList();
    expect(line.every((o) => o.text.trim().length > 1 || o.text.trim() == 'a'), isTrue, reason: 'words, not letters: ${line.map((o) => o.text).toList()}');
    expect(line.map((o) => o.text.trim()).join(' '), u.text.trim().replaceFirst('brown fox', 'brown cat'));
  });

  test('Excel invoice: a Calibri cell (EXACT), the white heading on the band keeps #FFFFFF, labels are separate units', () async {
    const src = 'test_assets/conversion/xlsx_invoice.ref.pdf';
    final units = await unitsOf(src);
    final cell = unit(units, 'Website maintenance');
    await check('excel_calibri_cell', src, cell, 'Hosting maintenance ', marker: 'Hosting maintenance', oldWord: 'Website', expectExact: true);
    final head = unit(units, 'INVOICE 2025-0042');
    expect([head.style.weight, hex(head.style.color), head.style.size], [700, '#FFFFFF', 18.0]);
    await check('excel_white_heading', src, head, 'INVOICE 2025-0044', marker: '0044', oldWord: '0042', expectExact: true);
    // Grouping (item 8): the table's labels sit on one baseline but are five units, not one.
    final labels = units.where((u) => u.style.weight == 700 && (u.viewRect.center.dy - unit(units, 'Item').viewRect.center.dy).abs() < 3).map((u) => u.text.trim()).toList();
    expect(labels, containsAll(['Item', 'Date', 'Qty', 'Unit price', 'Discount']));
    expect(labels.length, 5, reason: 'labels of separate columns are never merged: $labels');
  });

  test('Word two-column newsletter: no unit crosses the gutter; each line is one unit per column', () async {
    const src = 'test_assets/conversion/docx_columns.ref.pdf';
    final units = await unitsOf(src);
    final body = units.where((u) => u.style.family == 'Cambria').toList();
    expect(body.length, greaterThan(20));
    final gutter = (body.map((u) => u.viewRect.left).where((l) => l > 250).reduce(math.min) + body.map((u) => u.viewRect.right).where((r) => r < 350).reduce(math.max)) / 2;
    for (final u in body) {
      expect(u.viewRect.left < gutter && u.viewRect.right > gutter, isFalse, reason: '"${u.text}" spans both columns');
    }
    final u = unit(body, 'habitant morbi tristique');
    await check('word_columns_cambria', src, u, 'habitant morbi Zq tristique senectus et netus', marker: 'Zq', oldWord: 'habitant morbi tristique senectus et netus', twins: {'Caladea'});
  });

  test('PowerPoint: Arabic set in an ABCDEE+ArialMT subset — PDFium cannot re-shape it, so Noto Naskh (FALLBACK) keeps size and the right edge', () async {
    const src = 'test_assets/conversion/pptx_agenda.ref.pdf';
    final units = await unitsOf(src, pageWidth: 960);
    final u = units.firstWhere((u) => u.style.source!.subset && RegExp('[؀-ۿ]').hasMatch(u.text));
    expect(u.style.family, 'Arial');
    final m = await measureText(src, 0, u.index, 'جدول الأعمال', members: u.members);
    expect([m.resolution.match, m.resolution.familyUsed], [FontMatch.fallback, 'Noto Naskh Arabic']);
    // Engine limit (progress_text.md): PDFium's ToUnicode for the loaded Naskh drops the isolated waw of "جدول" from
    // extraction (the glyph is drawn), so the marker is the second word.
    final r = await edit(src, u, 'جدول الأعمال', 'الأعمال', name: 'pptx_arabic');
    expect(r.after.style.size, closeTo(u.style.size, .06));
    expect((r.after.viewRect.right - u.viewRect.right).abs(), lessThan(3), reason: 'RTL keeps its right edge');
    final srcBytes = File(src).readAsBytesSync(), outBytes = File(r.out).readAsBytesSync();
    final text = (await texts(outBytes))[0];
    expect(text.contains('العربية'), isFalse, reason: 'the old heading is gone');
    expect(await inkShare(outBytes, r.after.viewRect, dpi: 150, dark: 160), greaterThan(.01), reason: 'the new heading is drawn');
    await crop('pptx_arabic_before', srcBytes, u.viewRect);
    await crop('pptx_arabic_after', outBytes, r.after.viewRect.expandToInclude(u.viewRect));
    rows.add('| pptx_arabic_arial_subset | ${u.style.fontName} (subset) | Arial ${u.style.weight} ${u.style.size.toStringAsFixed(2)} pt | FALLBACK Noto Naskh Arabic (engine limit: no shaper) | Noto Naskh Arabic ${r.after.style.size.toStringAsFixed(2)} pt | ${r.after.style.fontName} | right edge kept |');
  });

  test('package:pdf page: "Invoice Number: 3582 → 4917" in a subset named ABCDEE+ArialMT is EXACT; custom embedded Montserrat / Lato / Roboto keep their family', () async {
    final src = save('embedded.pdf', await embeddedPdf());
    final units = await unitsOf(src);
    final inv = unit(units, 'Invoice Number: 3582');
    expect([inv.style.family, inv.style.source!.subset, inv.style.source!.embedded, inv.style.size], ['Arial', true, true, closeTo(10.5, .01)]);
    await check('pdf_arial_subset_invoice', src, inv, 'Invoice Number: 4917', marker: '4917', oldWord: '3582', expectExact: true, baselineTol: .1);
    // The subset has no space glyph (package:pdf sets words separately): the line is re-set per word in its own
    // font, never with glyph 0 (a box) for the spaces — the gap between the words stays blank.
    final outPath = '${e2eDir.path}/pdf_arial_subset_invoice.pdf';
    final line = (await readTextObjects(outPath, 0)).where((o) => (o.viewRect.center.dy - inv.viewRect.center.dy).abs() < inv.viewRect.height).toList()..sort((a, b) => a.viewRect.left.compareTo(b.viewRect.left));
    expect(line.map((o) => o.text.trim()).toList(), ['Invoice', 'Number:', '4917'], reason: 'one object per word, own font');
    expect(line.map((o) => o.style.fontName).toSet(), {'ArialMT'});
    final gapBox = Rect.fromLTRB(line[0].viewRect.right + .3, inv.viewRect.top, line[1].viewRect.left - .3, inv.viewRect.bottom);
    expect(gapBox.width, greaterThan(1.5), reason: 'a word gap as wide as the original space (${gapBox.width.toStringAsFixed(2)} pt)');
    expect(await inkShare(File(outPath).readAsBytesSync(), gapBox, dpi: 300, dark: 200), lessThan(.02), reason: 'no box drawn for the space');
    final orig = (await readTextObjects(src, 0)).where((o) => (o.viewRect.center.dy - inv.viewRect.center.dy).abs() < inv.viewRect.height).toList()..sort((a, b) => a.viewRect.left.compareTo(b.viewRect.left));
    expect(line[1].viewRect.left - line[0].viewRect.right, closeTo(orig[1].viewRect.left - orig[0].viewRect.right, .6), reason: 'the word gap the original had');
    await check('pdf_arial_subset_outside', src, inv, 'Invoice Number: Zq', marker: 'Zq', oldWord: '3582', twins: {'Liberation Sans'}, baselineTol: .1);
    final mont = unit(units, 'Custom embedded italic');
    expect([mont.style.family, mont.style.italic, hex(mont.style.color), mont.style.size], ['Montserrat', true, '#242424', closeTo(10.5, .01)]);
    await check('pdf_montserrat_italic', src, mont, 'Custom Zq italic', marker: 'Zq', oldWord: 'embedded', baselineTol: .1);
    final lato = unit(units, 'Small bold note');
    expect([lato.style.family, lato.style.weight, lato.style.size], ['Lato', 700, closeTo(8.5, .01)]);
    await check('pdf_lato_bold_8_5pt', src, lato, 'Small bold Zq', marker: 'Zq', oldWord: 'note', baselineTol: .1);
    final rob = unit(units, 'Big heading');
    expect([rob.style.family, rob.style.size, hex(rob.style.color)], ['Roboto', closeTo(24, .01), '#1D4ED8']);
    await check('pdf_roboto_24pt', src, rob, 'Big Zq heading', marker: 'Zq', oldWord: 'Big heading', baselineTol: .1);
  });

  test('package:pdf page: Arabic in Noto Naskh keeps Noto Naskh and its right edge', () async {
    final src = save('embedded2.pdf', await embeddedPdf());
    final u = unit(await unitsOf(src), '4821');
    expect(u.style.family, 'Noto Naskh Arabic');
    final r = await edit(src, u, '7777', '7777', name: 'pdf_naskh_digits');
    expect(r.after.style.family, 'Noto Naskh Arabic');
    expect(r.after.style.size, closeTo(u.style.size, .06));
    expect((r.after.viewRect.right - u.viewRect.right).abs(), lessThan(1.5));
    rows.add('| pdf_naskh_digits | ${u.style.fontName} | Noto Naskh Arabic ${u.style.size.toStringAsFixed(2)} pt | EXACT Noto Naskh Arabic | Noto Naskh Arabic ${r.after.style.size.toStringAsFixed(2)} pt | ${r.after.style.fontName} | right edge kept |');
  });

  test('a text object with no colour operator (PDF default black) is replaced in opaque black, not transparent', () async {
    final src = save('raw.pdf', rawPdf());
    final u = unit(await unitsOf(src), 'Plain default line');
    expect(u.style.source!.fillArgb >>> 24, 255, reason: 'opaque');
    expect(hex(u.style.color), '#000000');
    await check('raw_default_black', src, u, 'Plain default words', marker: 'words', oldWord: 'line', expectExact: true, baselineTol: .1);
  });

  test('Fit size is still available but no longer the default: Expand keeps the exact size', () async {
    final u = unit(await unitsOf(styles), 'Arial 11 pt regular');
    expect(TextObjectEdit(page: 0, index: u.index, original: u.viewRect, originalText: u.text, style: u.style).fit, TextFit.expand);
    final r = await edit(styles, u, 'Arial 11 pt regular, and a much longer continuation', 'continuation', name: 'expand');
    expect(r.after.style.size, closeTo(u.style.size, .06), reason: 'Expand: exact size');
    final f = await edit(styles, u, 'Arial 11 pt regular, and a much longer continuation', 'continuation', name: 'fit', fit: TextFit.fit);
    expect(f.after.style.size, lessThan(u.style.size), reason: 'Fit: scaled down to the box (floor 85 %)');
  });
}
