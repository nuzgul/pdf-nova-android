// End-to-end: Optimize tools (compress light / balanced / maximum, flatten, repair, grayscale & B&W, PDF/A).
// Real input -> the function the screen runs with its options -> file on disk -> reopened by PDFium / Syncfusion.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/pdf/image_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_tools.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/core/settings/app_settings.dart' show CompressionLevel;
import 'package:pdf_nova/features/compression/compress_screen.dart' show compressPdf;
import 'package:pdf_nova/features/conversion/simple_tools.dart' show RepairMode, diagnosePdf, repairPdf;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import 'e2e_helpers.dart';

void main() {
  late String report, loose;
  setUpAll(() async {
    await initEngines('optimize');
    report = save('report.pdf', await reportPdf(pages: 4));
    loose = save('loose.pdf', await reportPdf(pages: 4, compress: false)); // uncompressed streams, as many old exporters write
  });
  tearDownAll(disposeEngines);

  test('compress Light: lossless re-save of an uncompressed file is smaller; text, photo, link and metadata choice kept', () async {
    final before = File(loose).lengthSync();
    final out = save('light.pdf', await compressPdf(loose, CompressionLevel.light, stripMetadata: true));
    final bytes = File(out).readAsBytesSync();
    expect(bytes.length, lessThan(before * .95), reason: '$before -> ${bytes.length}');
    final t = await texts(bytes);
    expect(t, hasLength(4));
    expect(t[3], contains('MARKER4'));
    expect(sfTexts(bytes)[0], contains('MARKER1'));
    expect(await imageCounts(out), [1, 1, 1, 1]);
    expect((await links(bytes))[0].single.url, 'https://example.com/pdfnova');
    final meta = await readMetadata(bytes);
    expect(meta.fields['author'], isNull, reason: 'Remove metadata on: author stripped (${meta.fields})');
    expect(meta.fields['title'], 'Quarterly Report', reason: 'the title is kept');
  });

  test('compress Light keeps file attachments (Factur-X invoice XML): the page-only rebuild is not used', () async {
    // Audit 2026-11-21: the rebuild dropped the catalog, so the attachment vanished and the file got smaller because
    // of it, which made Light pick the rebuild.
    final d = sf.PdfDocument(inputBytes: File(loose).readAsBytesSync());
    d.attachments.add(sf.PdfAttachment('factur-x.xml', utf8.encode('<Invoice>${'x' * 4000}</Invoice>'), description: 'Invoice data', mimeType: 'text/xml'));
    final withXml = save('with_xml.pdf', Uint8List.fromList(await d.save()));
    d.dispose();
    Uint8List out;
    try {
      out = await compressPdf(withXml, CompressionLevel.light);
    } on PdfNovaFailure catch (f) {
      expect(f.kind, FailureKind.notSmaller, reason: 'no smaller copy without losing data: the original is kept');
      return;
    }
    final back = sf.PdfDocument(inputBytes: out);
    expect(back.attachments.count, 1, reason: 'the invoice XML is still attached');
    back.dispose();
  });

  test('compress Light on an already optimised file: "not smaller" is reported instead of a bigger copy', () async {
    final tight = save('tight.pdf', await compressPdf(loose, CompressionLevel.light));
    await expectLater(compressPdf(tight, CompressionLevel.light), throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.notSmaller)));
  });

  test('compress Balanced and Maximum: a 300 dpi scan gets smaller, same page count and sizes, pages still look like the original', () async {
    // Three phone-scan pages (300 dpi A4 photos, JPEG q95): what the raster levels are made for.
    final scans = [for (var i = 0; i < 3; i++) save('scan$i.jpg', photoJpeg(w: 2480, h: 3508, quality: 95))];
    final photoHeavy = save('photos.pdf', await imagesToPdf([for (final s in scans) ImageInput(s)], const ImagePdfOptions(marginPt: 0, jpegQuality: 95, maxLongEdgePx: 4000)));
    final before = File(photoHeavy).lengthSync();
    var lastSize = before;
    for (final level in [CompressionLevel.balanced, CompressionLevel.maximum]) {
      final progress = <(int, int)>[];
      final out = save('${level.name}.pdf', await compressPdf(photoHeavy, level, onProgress: (d, t) => progress.add((d, t))));
      final bytes = File(out).readAsBytesSync();
      expect(bytes.length, lessThan(lastSize), reason: '$level: $lastSize -> ${bytes.length}');
      lastSize = bytes.length;
      final info = await pageInfo(bytes);
      expect(info, hasLength(3));
      expect(info.first.w, closeTo(595.28, .5));
      expect(progress.last, (3, 3), reason: 'real page progress');
      // The picture is still there: the red sun at the top right, the green hill at the bottom.
      expect(await inkShare(bytes, const Rect.fromLTWH(420, 180, 40, 40), color: 0xE6281E, tol: 90), greaterThan(.5));
      expect(await inkShare(bytes, const Rect.fromLTWH(100, 780, 300, 40), color: 0x147832, tol: 90), greaterThan(.5));
    }
  });

  test('compress Balanced on a text document: the raster copy would be bigger, so "not smaller" keeps the original', () async {
    await expectLater(compressPdf(report, CompressionLevel.balanced), throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.notSmaller)));
  });

  test('compress Balanced on a long text document: "not smaller" is known before every page is rasterised', () async {
    final long = save('long_report.pdf', await reportPdf(pages: 30));
    var last = 0;
    await expectLater(
      compressPdf(long, CompressionLevel.balanced, onProgress: (d, t) => last = d),
      throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.notSmaller)),
    );
    expect(last, lessThan(15), reason: 'stopped at page $last of 30');
  });

  test('compress: cancel between pages stops the work', () async {
    var calls = 0;
    await expectLater(
      compressPdf(
        report,
        CompressionLevel.balanced,
        onProgress: (d, t) {
          if (++calls == 2) throw const PdfNovaFailure(FailureKind.cancelled);
        },
      ),
      throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.cancelled)),
    );
  });

  test('flatten: form values and annotations become page content; no fields or annotations remain', () async {
    final filled = save('filled.pdf', await fillFormFields(formPdf(), {0: 'Alice Example', 1: true}));
    final withNotes = save('annotated_form0.pdf', withAnnotations(File(filled).readAsBytesSync()));
    // Plus a pen stroke made in PDF NOVA's Annotate (an ink annotation, a type Syncfusion can't flatten).
    final annotated = save(
      'annotated_form.pdf',
      await applyEdits(withNotes, [
        InkItem(
          page: 0,
          strokes: const [
            [Offset(300, 300), Offset(400, 350)],
          ],
          color: 0xFF3525CD,
          width: 4,
        ),
      ]),
    );
    expect(annotations(File(annotated).readAsBytesSync())[0].length, greaterThanOrEqualTo(2));
    final out = save('flat.pdf', await flattenPdf(File(annotated).readAsBytesSync()));
    final bytes = File(out).readAsBytesSync();
    expect(await readFormFields(bytes), isEmpty, reason: 'no fillable field left');
    final left = annotations(bytes)[0].where((a) => !a.type.contains('Widget')).toList();
    expect(left, isEmpty, reason: '$left');
    expect((await texts(bytes)).single, contains('Alice Example'), reason: 'the typed value is now page text');
    // The highlight is burned in: yellow pixels where it was.
    expect(await inkShare(bytes, const Rect.fromLTWH(60, 60, 200, 14), color: 0xFFE600, tol: 90), greaterThan(.2));
    // Limitation (stated in the status): Syncfusion's flattening has no ink type, so an ink annotation already in the
    // file stays an annotation; it is still shown and nothing is lost. (Annotate → Flatten on save writes its own
    // strokes as page content: test/e2e/editor_e2e_test.dart.)
    expect(await inkShare(bytes, const Rect.fromLTWH(345, 320, 10, 10), color: 0x3525CD, tol: 90), greaterThan(.1), reason: 'the pen stroke is still shown');
  });

  test('repair: a damaged file (no xref, cut trailer) is diagnosed, rebuilt with text, and as page images', () async {
    final good = File(report).readAsBytesSync();
    final s = latin1.decode(good);
    final damaged = save('damaged.pdf', latin1.encode(s.substring(0, s.lastIndexOf('xref'))));
    final d = await diagnosePdf(damaged, null);
    expect(d.header, isTrue);
    expect(d.eof, isFalse, reason: 'end marker missing');
    expect(d.pages, 4, reason: 'PDFium still finds the pages');
    final rebuilt = save('rebuilt.pdf', await repairPdf(damaged, RepairMode.rebuild, bookmarks: true));
    final rb = File(rebuilt).readAsBytesSync();
    expect((await texts(rb))[2], contains('MARKER3'));
    expect(sfTexts(rb)[2], contains('MARKER3'), reason: 'the strict Syncfusion parser reads the repaired file');
    expect((await readToc(rb)).entries.map((e) => e.page), containsAll([0, 1, 2, 3]), reason: 'bookmarks from the headings');
    final verify = await diagnosePdf(rebuilt, null);
    expect([verify.eof, verify.sfReadable, verify.pages], [true, true, 4]);
    final progress = <int>[];
    final raster = await repairPdf(damaged, RepairMode.raster, onProgress: (a, b) => progress.add(a));
    expect(await pageInfo(raster), hasLength(4));
    expect(progress, [1, 2, 3, 4]);
    final textOnly = await repairPdf(damaged, RepairMode.text, stripMeta: true);
    expect((await texts(textOnly)).join(' '), allOf(contains('MARKER1'), contains('MARKER4')));
  });

  test('repair text-only of a 60-page document: no 20-page limit', () async {
    final long = save('long.pdf', await reportPdf(pages: 60));
    final out = await repairPdf(long, RepairMode.text);
    final t = await texts(out);
    expect(t.length, greaterThan(20));
    expect(t.join(' '), contains('MARKER60'));
  });

  test('grayscale and B&W: every pixel neutral, text layer re-applied (searchable), page sizes kept; one page only', () async {
    for (final spec in [const RecolorSpec(), const RecolorSpec(mode: RecolorMode.bw), const RecolorSpec(mode: RecolorMode.auto, contrast: .2)]) {
      final out = save('recolor_${spec.mode.name}.pdf', await recolorPdf(report, spec: spec, workDir: e2eDir, dpi: 100));
      final bytes = File(out).readAsBytesSync();
      expect((await texts(bytes))[1], contains('MARKER2'), reason: '${spec.mode}: searchable');
      final im = await render(bytes, page: 0, dpi: 40);
      var colour = 0;
      for (var i = 0; i < im.bgra.length; i += 4) {
        if ((im.bgra[i] - im.bgra[i + 2]).abs() > 10 || (im.bgra[i + 1] - im.bgra[i + 2]).abs() > 10) colour++;
      }
      expect(colour, 0, reason: '${spec.mode}: no colour left');
      expect((await pageInfo(bytes)).first.w, closeTo(595.28, .5));
    }
    final part = await recolorPdf(report, pages: {1}, workDir: e2eDir, dpi: 80);
    final p1 = await render(part, page: 0, dpi: 30), p2 = await render(part, page: 1, dpi: 30);
    bool coloured(Uint8List bgra) {
      for (var i = 0; i < bgra.length; i += 4) {
        if ((bgra[i] - bgra[i + 2]).abs() > 30) return true;
      }
      return false;
    }

    expect(coloured(p1.bgra), isTrue, reason: 'page 1 untouched (colour photo)');
    expect(coloured(p2.bgra), isFalse, reason: 'page 2 converted');
    expect((await texts(part))[0], contains('MARKER1'));
  });

  test('PDF/A: archive copy identified as PDF/A-2b, same pages, words searchable through both readers', () async {
    final out = save('pdfa.pdf', await archiveCopy(report, dpi: 100, title: 'Quarterly'));
    final bytes = File(out).readAsBytesSync();
    final raw = latin1.decode(bytes, allowInvalid: true);
    expect(raw, contains('pdfaid:part'));
    expect(raw, anyOf(contains('<pdfaid:part>2</pdfaid:part>'), contains('pdfaid:part="2"')));
    expect(raw, contains('/OutputIntents'));
    final t = await texts(bytes);
    expect(t, hasLength(4));
    expect(t[3], contains('MARKER4'));
    expect(sfTexts(bytes)[3], contains('MARKER4'));
    expect(await pageInfo(bytes), everyElement(predicate<({double w, double h, int rot})>((i) => (i.w - 595.28).abs() < 1)));
  });
}
