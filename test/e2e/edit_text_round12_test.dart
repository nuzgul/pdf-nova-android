// Round 12 P0 (owner's screenshot): "Long document for scrolling" → "scrollingh". Only characters change, so the
// EXPORTED, reopened line must keep the original typography and match the unchanged "Line two of the page" below it
// (family, size, weight, slant, colour), on the same baseline, written once. Two plausible origins of the owner's
// 20-page test file: package:pdf's default font (Helvetica, not embedded) and an embedded subset (Inter).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart' show fontFamilyFor;

import 'e2e_helpers.dart';

Future<Uint8List> ownerPdf({pw.Font? font}) async {
  final doc = pw.Document();
  for (var i = 0; i < 20; i++) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: font == null ? null : pw.ThemeData.withFont(base: font),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Long document for scrolling'),
            pw.Text('Line two of the page'),
            pw.Text('Line three of the page'),
            pw.SizedBox(height: 30),
            pw.Container(
              width: 150,
              height: 120,
              decoration: pw.BoxDecoration(border: pw.Border.all(color: PdfColors.indigo)),
            ),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

Future<void> scrollingh(String name, Uint8List pdf) async {
  final src = save('$name.pdf', pdf);
  final units = editableTextUnits(await readTextObjects(src, 0), pageWidth: PdfPageFormat.a4.width);
  final u = units.firstWhere((x) => x.text.trim() == 'Long document for scrolling', orElse: () => throw StateError('units: ${units.map((x) => '"${x.text}"').toList()}'));
  final two = units.firstWhere((x) => x.text.trim() == 'Line two of the page');
  final edit = TextObjectEdit(page: 0, index: u.index, members: u.members, original: u.viewRect, originalText: u.text, style: u.style, text: 'Long document for scrollingh');
  final bytes = await applyEdits(src, [edit]);
  final out = save('${name}_edited.pdf', bytes);
  // Root cause evidence: the face the OLD Flutter preview used for this line (Inter for Helvetica = visibly larger).
  final m = await measureText(src, 0, u.index, edit.text!, members: u.members);
  // ignore: avoid_print
  print('$name: old Flutter preview family ${await previewFamilyFor(m.resolution) ?? 'generic class → ${fontFamilyFor(u.style.font)}'}');
  // The editor's preview is now PDFium's rendering of the edit: pixel-equal to the exported page in that box.
  final pv = (await renderTextEditPreview(src, edit, scale: 2))!;
  final rgba = (await pv.image.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List();
  final page = await render(File(out).readAsBytesSync(), dpi: 144);
  var diff = 0, n = 0;
  for (var y = 0; y < pv.image.height; y++) {
    for (var x = 0; x < pv.image.width; x++) {
      final px = (pv.rect.left * 2).round() + x, py = (pv.rect.top * 2).round() + y;
      if (px >= page.width || py >= page.height) continue;
      final o = (py * page.width + px) * 4, p = (y * pv.image.width + x) * 4;
      n++;
      // page: BGRA; preview: RGBA
      if ((page.bgra[o + 2] - rgba[p]).abs() + (page.bgra[o + 1] - rgba[p + 1]).abs() + (page.bgra[o] - rgba[p + 2]).abs() > 60) diff++;
    }
  }
  expect(diff / n, lessThan(.01), reason: '$name: the preview shows what the export draws ($diff of $n px differ)');
  final after = editableTextUnits(await readTextObjects(out, 0), pageWidth: PdfPageFormat.a4.width);
  final edited = after.where((x) => x.text.contains('scrollingh')).toList();
  expect(edited, hasLength(1), reason: '$name: one line carries the new words: ${after.map((x) => '"${x.text}"').toList()}');
  final e = edited.single.style.source!, b = u.style.source!, ref = two.style.source!;
  // ignore: avoid_print
  print(
    '$name: before ${b.baseFont} ${b.family} ${b.weight} ${b.effectiveSize.toStringAsFixed(2)} | after ${e.baseFont} ${e.family} ${e.weight} '
    '${e.effectiveSize.toStringAsFixed(2)} | line two ${ref.baseFont} ${ref.family} ${ref.weight} ${ref.effectiveSize.toStringAsFixed(2)} | text "${edited.single.text}"',
  );
  expect(e.family, ref.family, reason: '$name family (written as ${e.baseFont})');
  expect(e.effectiveSize, closeTo(ref.effectiveSize, .06), reason: '$name size');
  expect(e.weight, ref.weight, reason: '$name weight');
  expect(e.italic, ref.italic, reason: '$name slant');
  expect(e.fillArgb, ref.fillArgb, reason: '$name colour');
  expect(e.baselineY, closeTo(b.baselineY, .5), reason: '$name baseline');
  expect(edited.single.viewRect.left, closeTo(u.viewRect.left, 1), reason: '$name left edge');
  final text = (await texts(File(out).readAsBytesSync()))[0];
  expect(RegExp('scrollingh').allMatches(text).length, 1, reason: '$name: the new words once: $text');
  expect(RegExp(r'scrolling(?!h)').allMatches(text), isEmpty, reason: '$name: no old "scrolling" left behind: $text');
}

void main() {
  setUpAll(() => initEngines('r12_text'));
  tearDownAll(disposeEngines);

  test('owner case, package:pdf default font (Helvetica): scrolling → scrollingh keeps the original typography on export', () async {
    await scrollingh('r12_helvetica', await ownerPdf());
  });

  test('owner case, embedded subset (Inter): scrolling → scrollingh ("h" is not in the subset) keeps Inter, size, weight', () async {
    final inter = pw.Font.ttf(File('assets/fonts/Inter-Regular.ttf').readAsBytesSync().buffer.asByteData());
    await scrollingh('r12_inter', await ownerPdf(font: inter));
  });
}
