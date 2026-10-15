// Round 16 (owner, phone screenshot docs/round16/owner_screenshot_ocr_edit.jpg): editing OCR text on a scan must keep
// the scan's look in the EDITOR as well as in the saved file — "keep changing text format and style on file". Fixture:
// the owner's bank form (bold Times capitals "ORDRE DE VIREMENT" / "AMEN BANK" / "AGENCE DE MOHAMED V" on tinted paper)
// scanned softer than round 13's form (blur radius 2, grain, JPEG 70), once upright and once lying on its side with
// /Rotate 270 (a phone scan turned to read). The fake OCR engine returns line boxes like the owner's: "AMEN BANK"'s
// reaches into the letters of the title above and of the agency below. Every case is checked on the EXPORTED, reopened
// file and on the editor's preview pieces composed as the canvas draws them (renderTextEditPreview: the paper with the
// letters taken out, the letters shifted by the edit's delta). OCR16_CROPS=<dir> writes before / after / preview crops.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfColor, PdfPageFormat, PdfPageRotation;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/ocr/editable_ocr.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart' hide PdfPageRotation;

import 'ocr_edit_fixture.dart' show FakeOcrEngine;
import 'ocr_visual_edit_test.dart' show grain, inkIn, inkRows, lum;

const _ink = 0xFF2A2A2A, _paper = 0xFFF4F1EA;

Future<Uint8List> bankFormPdf() {
  final times = pw.Font.times(), bold = pw.Font.timesBold();
  pw.TextStyle st(double size, {bool b = false}) => pw.TextStyle(font: b ? bold : times, fontSize: size, color: const PdfColor.fromInt(_ink));
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [pw.Text('Tunis, le', style: st(11)), pw.Text('25/09/2026', style: st(11))]),
            pw.SizedBox(height: 30),
            pw.Center(child: pw.Text('ORDRE DE VIREMENT', style: st(16, b: true))),
            pw.SizedBox(height: 1),
            pw.Center(child: pw.Text('AMEN BANK', style: st(14, b: true))),
            pw.SizedBox(height: 1),
            pw.Center(child: pw.Text('AGENCE DE MOHAMED V', style: st(14, b: true))),
            pw.SizedBox(height: 24),
            pw.Text('Veuillez virer le montant suivant :', style: st(11)),
            pw.SizedBox(height: 4),
            pw.Container(height: .9, color: const PdfColor.fromInt(_ink)),
          ],
        ),
      ),
    );
  return doc.save();
}

/// [pdf] as a phone scanner gives it: 200 DPI on tinted paper, soft (blur radius 2), grainy, JPEG 70. [sideways]: the
/// picture lies on its side on a landscape page that is turned upright by /Rotate 270. [w] × [h]: the scan's pixels as
/// displayed.
Future<({Uint8List pdf, int w, int h})> softScanOf(Uint8List pdf, {bool sideways = false}) async {
  final src = await PdfDocument.openData(pdf);
  try {
    final page = src.pages.first;
    final r = await renderPageBgra(page, 200);
    final im = img.Image.fromBytes(width: r.width, height: r.height, bytes: r.bgra.buffer, order: img.ChannelOrder.bgra, numChannels: 4);
    var scan = img.gaussianBlur(im, radius: 2);
    final rnd = math.Random(5);
    for (final p in scan) {
      final n = (rnd.nextDouble() + rnd.nextDouble() + rnd.nextDouble() - 1.5) * 14;
      p
        ..r = (p.r * ((_paper >> 16) & 255) / 255 + n).clamp(0, 255)
        ..g = (p.g * ((_paper >> 8) & 255) / 255 + n).clamp(0, 255)
        ..b = (p.b * (_paper & 255) / 255 + n).clamp(0, 255);
    }
    if (sideways) scan = img.copyRotate(scan, angle: 90);
    final jpg = img.encodeJpg(scan, quality: 70);
    final out = pw.Document()
      ..addPage(
        pw.Page(
          pageFormat: sideways ? PdfPageFormat(page.height, page.width) : PdfPageFormat(page.width, page.height),
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(pw.MemoryImage(jpg), fit: pw.BoxFit.fill),
        ),
      );
    if (sideways) out.document.pdfPageList.pages.single.rotate = PdfPageRotation.rotate270;
    return (pdf: await out.save(), w: r.width, h: r.height);
  } finally {
    await src.dispose();
  }
}

/// A page rendered at exactly [w] × [h] px — the scan's own pixels when they are the scan's size, so the scan and a
/// patch drawn 1:1 on its grid come back as stored, without resampling (RGB).
Future<img.Image> renderPx(Uint8List pdf, int w, int h) async {
  final d = await PdfDocument.openData(pdf);
  try {
    final r = await d.pages.first.render(fullWidth: w.toDouble(), fullHeight: h.toDouble());
    final out = img.Image.fromBytes(width: r!.width, height: r.height, bytes: r.pixels.buffer, order: img.ChannelOrder.bgra, numChannels: 4);
    r.dispose();
    return out;
  } finally {
    await d.dispose();
  }
}

/// Mean |Δ luminance| between [a] and [b] over [box] (view points at [k] px / pt; [b] read [shift]ed), and how many
/// pixels differ by more than [big].
(double, int) diffIn(img.Image a, img.Image b, Rect box, double k, {double big = 24, Offset shift = Offset.zero, String? report}) {
  var sum = 0.0, n = 0, over = 0;
  for (var y = (box.top * k).floor(); y < (box.bottom * k).ceil(); y++) {
    for (var x = (box.left * k).floor(); x < (box.right * k).ceil(); x++) {
      final la = lum(a.getPixel(x, y)), lb = lum(b.getPixel(x + (shift.dx * k).round(), y + (shift.dy * k).round()));
      final d = (la - lb).abs();
      sum += d;
      n++;
      if (d > big) {
        over++;
        // ignore: avoid_print
        if (report != null) print('$report: px ($x, $y) = (${(x / k).toStringAsFixed(1)}, ${(y / k).toStringAsFixed(1)}) pt: ${la.round()} -> ${lb.round()}');
      }
    }
  }
  return (sum / n, over);
}

void main() {
  late Directory tmp;
  late Uint8List srcPdf;
  late List<({String text, Rect box})> tight; // the lines' true boxes (the source's text layer)
  late Map<String, Rect> ocrBox; // what the engine reports: like the owner's, overlapping
  final cropDir = Platform.environment['OCR16_CROPS'];
  const k = 200 / 72;

  Rect tightBox(String s) => tight.firstWhere((l) => l.text.startsWith(s)).box;

  var scanW = 0, scanH = 0;
  Future<img.Image> renderScan(Uint8List pdf) => renderPx(pdf, scanW, scanH);

  Future<(String, Uint8List, RecognizedPage)> scan(String name, {bool sideways = false}) async {
    final s = await softScanOf(srcPdf, sideways: sideways);
    final bytes = s.pdf;
    scanW = s.w;
    scanH = s.h;
    final path = '${tmp.path}/$name.pdf';
    File(path).writeAsBytesSync(bytes);
    final fake = FakeOcrEngine([for (final l in tight) (text: l.text, box: ocrBox[l.text]!)], dpi: 200, language: 'fr');
    final page = (await recognizeForEdit(path, const [0], service: OcrService(latin: fake, arabic: fake), language: OcrLanguage.fr, workDir: tmp, cache: EditableOcrCache(), dpi: 200))[0]!;
    return (path, bytes, page);
  }

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    await PdfFontPack.ready();
    tmp = Directory.systemTemp.createTempSync('ocr16');
    srcPdf = await bankFormPdf();
    final srcPath = '${tmp.path}/form.pdf';
    File(srcPath).writeAsBytesSync(srcPdf);
    tight = [for (final u in editableTextUnits(await readTextObjects(srcPath, 0), pageWidth: PdfPageFormat.a4.width)) (text: u.text.trim(), box: u.viewRect)];
    // Engine boxes as in the owner's screenshot: "AMEN BANK"'s box runs into the letters of the title and the agency.
    final ordre = tightBox('ORDRE'), amen = tightBox('AMEN'), agence = tightBox('AGENCE');
    ocrBox = {
      for (final l in tight) l.text: l.box,
      'ORDRE DE VIREMENT': Rect.fromLTRB(ordre.left - 1, ordre.top - 1, ordre.right + 1, ordre.bottom + 4),
      'AMEN BANK': Rect.fromLTRB(amen.left - 2, amen.top - 12, amen.right + 2, amen.bottom + 12),
      'AGENCE DE MOHAMED V': Rect.fromLTRB(agence.left - 1, agence.top - 10, agence.right + 1, agence.bottom + 2),
    };
    expect(ocrBox['AMEN BANK']!.top, lessThan(ordre.bottom - 3), reason: 'the AMEN box holds the bottom of the title\'s letters');
    expect(ocrBox['AMEN BANK']!.bottom, greaterThan(agence.top + 3), reason: 'and the top of the agency\'s');
    expect(ocrBox['AGENCE DE MOHAMED V']!.top, lessThan(amen.bottom - 2), reason: 'the agency box holds the bottom of "AMEN BANK"');
  });

  RecognizedLine line(RecognizedPage page, String startsWith) => page.lines.firstWhere((l) => l.text.startsWith(startsWith), orElse: () => throw StateError('${page.lines.map((l) => l.text)}'));
  TextObjectEdit edit(RecognizedLine l, {String? text, Offset delta = Offset.zero, bool deleted = false}) =>
      TextObjectEdit(page: 0, index: -(l.order + 1), original: l.box, originalText: l.text, style: const SourceTextStyle(), ocr: l, text: text, delta: delta, deleted: deleted);
  Rect titleBlock() => Rect.fromLTRB(tightBox('ORDRE').left - 12, tightBox('ORDRE').top - 12, tightBox('ORDRE').right + 12, tightBox('AGENCE').bottom + 12);
  // Plain paper under the agency line, for the grain reference.
  Rect paperPatch() => Rect.fromLTWH(tightBox('AGENCE').left, tightBox('AGENCE').bottom + 7, tightBox('AGENCE').width, 10);

  void crop(String name, img.Image im, Rect r) {
    if (cropDir == null) return;
    Directory(cropDir).createSync(recursive: true);
    final c = img.copyCrop(im, x: (r.left * k).round(), y: (r.top * k).round(), width: (r.width * k).round(), height: (r.height * k).round());
    File('$cropDir/$name.png').writeAsBytesSync(img.encodePng(c));
  }

  Future<(img.Image, img.Image)> export(String name, String scanPath, Uint8List scanBytes, List<TextObjectEdit> edits, Rect view) async {
    final pdf = await applyEdits(scanPath, edits);
    final out = '${tmp.path}/${name}_out.pdf'; // never over a scan of the same name (a later preview reads the scan)
    File(out).writeAsBytesSync(pdf);
    final before = await renderScan(scanBytes), after = await renderScan(File(out).readAsBytesSync());
    crop('${name}_before', before, view);
    crop('${name}_after', after, view);
    return (before, after);
  }

  void untouched(img.Image before, img.Image after, String name, {Rect? box}) {
    final (mean, big) = diffIn(before, after, (box ?? tightBox(name)).inflate(1), k, report: name);
    expect(mean, lessThan(1.5), reason: '$name untouched (mean |Δ| ${mean.toStringAsFixed(2)})');
    expect(big, 0, reason: '$name: no pixel changed visibly');
  }

  /// The editor's preview of [e] composed as PageEditCanvas draws it — the paper, then the letters shifted by the
  /// delta — on a page-sized canvas at the scan's grid, so the same [Rect] reads it and the exported page.
  Future<img.Image> composedPreview(String scanPath, TextObjectEdit e) async {
    final pv = (await renderTextEditPreview(scanPath, e))!;
    expect(pv.letters, isNotNull, reason: 'a recognised line previews as paper + letters');
    final rec = ui.PictureRecorder();
    final canvas = ui.Canvas(rec);
    final sx = pv.image.width / pv.rect.width, sy = pv.image.height / pv.rect.height;
    // Words changed in place show exactly what Save writes (round 17), as the canvas draws them.
    if (pv.still != null && e.delta == Offset.zero) {
      canvas.drawImage(pv.still!, Offset.zero, ui.Paint());
    } else {
      canvas.drawImage(pv.image, Offset.zero, ui.Paint());
      canvas.drawImage(pv.letters!, Offset(e.delta.dx * sx, e.delta.dy * sy), ui.Paint());
    }
    final im = await rec.endRecording().toImage(pv.image.width, pv.image.height);
    final rgba = (await im.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List();
    final page = img.Image(width: scanW, height: scanH);
    img.fill(page, color: img.ColorRgb8(255, 0, 255));
    final x0 = (pv.rect.left * scanW / PdfPageFormat.a4.width).round(), y0 = (pv.rect.top * scanH / PdfPageFormat.a4.height).round();
    for (var y = 0; y < im.height; y++) {
      for (var x = 0; x < im.width; x++) {
        final o = (y * im.width + x) * 4;
        if (x0 + x < page.width && y0 + y < page.height) page.setPixelRgb(x0 + x, y0 + y, rgba[o], rgba[o + 1], rgba[o + 2]);
      }
    }
    return page;
  }

  Future<void> previewMatches(String name, String scanPath, TextObjectEdit e, img.Image after, Rect box) async {
    final preview = await composedPreview(scanPath, e);
    crop('${name}_preview', preview, box.inflate(12));
    crop('${name}_export', after, box.inflate(12));
    final (mean, big) = diffIn(preview, after, box, k);
    expect(mean, lessThan(4), reason: '$name: editor preview vs export (mean |Δ| ${mean.toStringAsFixed(2)})');
    expect(big / (box.width * box.height * k * k), lessThan(.01), reason: '$name: editor preview vs export ($big px differ a lot)');
  }

  test('fixture: the style is read from the soft scan — bold serif capitals at their sizes; neighbours known', () async {
    final (_, _, page) = await scan('style');
    for (final x in page.lines) {
      // ignore: avoid_print
      print('OCR16 "${x.text}" size ${x.size.toStringAsFixed(2)} bold ${x.bold} serif ${x.serif} ink ${x.argb.toRadixString(16)} neighbours ${x.neighbours.length}');
    }
    for (final (name, size) in [('ORDRE', 16.0), ('AMEN', 14.0), ('AGENCE', 14.0)]) {
      final l = line(page, name);
      expect(l.bold, isTrue, reason: '$name is bold');
      expect(l.serif, isTrue, reason: '$name is serif');
      expect(l.size, closeTo(size, 2.5), reason: '$name size');
    }
    expect(line(page, 'AMEN').neighbours, hasLength(2), reason: 'its box touches the title and the agency');
    expect(line(page, 'AGENCE').neighbours, contains(line(page, 'AMEN').box));
    // The patch is made on the scan's own pixel grid, upright or turned.
    for (final sideways in [false, true]) {
      final (path, _, p) = sideways ? await scan('grid_sideways', sideways: true) : (await scan('grid'));
      final l = line(p, 'AMEN');
      final s = (await pdfiumRead(path, (e) => e.withPage(0, (q) => q.patchRecognized(l, delta: const Offset(3, 5)))))!;
      expect(s.w / s.region.width, closeTo(scanW / PdfPageFormat.a4.width, .002), reason: 'sideways $sideways: ${s.w} px over ${s.region.width} pt');
      expect(s.h / s.region.height, closeTo(scanH / PdfPageFormat.a4.height, .002));
      double offGrid(double px) => (px - px.round()).abs();
      expect(offGrid(s.region.left * scanW / PdfPageFormat.a4.width), lessThan(.01), reason: 'the region starts on a whole pixel');
      expect(offGrid(s.region.top * scanH / PdfPageFormat.a4.height), lessThan(.01));
      expect(offGrid(s.delta.dx * s.w / s.region.width), lessThan(.01), reason: 'the move is snapped to whole pixels');
    }
  });

  test('E (owner\'s line): "AGENCE …" retyped — neighbours pixel for pixel, the new words bold serif in the scan\'s ink and softness; the editor preview is the export', () async {
    final (path, bytes, page) = await scan('agency');
    final l = line(page, 'AGENCE');
    final e = edit(l, text: 'AGENCE DE TUNIS');
    final (before, after) = await export('agency', path, bytes, [e], titleBlock());
    untouched(before, after, 'ORDRE');
    untouched(before, after, 'AMEN');
    untouched(before, after, 'Veuillez');
    final objs = await readTextObjects('${tmp.path}/agency_out.pdf', 0);
    final neu = objs.singleWhere((o) => o.text.contains('TUNIS'));
    expect(objs.any((o) => o.text.contains('MOHAMED')), isFalse);
    final inkB = inkIn(before, tightBox('AGENCE'), k), inkA = inkIn(after, neu.viewRect, k);
    expect(inkA.length, greaterThan(200));
    double meanLum(List<img.Pixel> p) => p.fold(0.0, (s, e) => s + lum(e)) / p.length;
    expect(meanLum(inkA), closeTo(meanLum(inkB), 18), reason: 'the scan\'s ink tone');
    expect(inkRows(after, neu.viewRect, k), closeTo(inkRows(before, tightBox('AGENCE'), k), 3), reason: 'same capital height');
    expect(grain(after, Rect.fromLTRB(neu.viewRect.right + 2, l.box.top, l.box.right, l.box.bottom), k), greaterThan(grain(before, paperPatch(), k) * .4), reason: 'paper grain where the old words were');
    // Read back from the exported pixels, the new words are bold serif at the old size.
    final px = Rect.fromLTRB(neu.viewRect.left * k, neu.viewRect.top * k, neu.viewRect.right * k, neu.viewRect.bottom * k);
    final read = recognizedLines(OcrPage([OcrLine('AGENCE DE TUNIS', px, const [])], engine: 'fake', language: 'fr'), 1 / k, after.getBytes(order: img.ChannelOrder.bgra), after.width, after.height).single;
    expect((read.bold, read.serif), (true, true), reason: 'size ${read.size}');
    expect(read.size, closeTo(l.size, 2.5));
    await previewMatches('agency', path, e, after, l.box.inflate(4));
  });

  test('F: "AMEN BANK", whose box holds parts of both neighbours, retyped and moved — the neighbours\' letters never move or fade', () async {
    final (path, bytes, page) = await scan('amen');
    final l = line(page, 'AMEN');
    // Retyped.
    final e = edit(l, text: 'AMEN BANQUE');
    final (before, after) = await export('amen_retyped', path, bytes, [e], titleBlock());
    untouched(before, after, 'ORDRE');
    untouched(before, after, 'AGENCE');
    final neu = (await readTextObjects('${tmp.path}/amen_retyped_out.pdf', 0)).singleWhere((o) => o.text.contains('BANQUE'));
    expect(inkIn(after, neu.viewRect, k).length, greaterThan(150));
    await previewMatches('amen_retyped', path, e, after, l.box.inflate(4));
    // Moved down by two lines: the letters are the scanned ones, the old place is paper with grain.
    const d = Offset(0, 44);
    final m = edit(l, delta: d);
    final (_, moved) = await export('amen_moved', path, bytes, [m], titleBlock().expandToInclude(titleBlock().shift(d)));
    untouched(before, moved, 'ORDRE');
    untouched(before, moved, 'AGENCE');
    final (dm, _) = diffIn(before, moved, tightBox('AMEN'), k, shift: d);
    expect(dm, lessThan(6), reason: 'the moved letters are the scanned pixels (mean |Δ| ${dm.toStringAsFixed(2)})');
    expect(inkIn(moved, tightBox('AMEN'), k), hasLength(lessThan(8)), reason: 'no ghost where the line was');
    expect(grain(moved, tightBox('AMEN'), k), greaterThan(grain(before, paperPatch(), k) * .4));
    await previewMatches('amen_moved', path, m, moved, l.box.expandToInclude(l.box.shift(d)).inflate(3));
    // Deleted: the preview is the paper alone, nothing in the letters layer.
    final pv = (await renderTextEditPreview(path, edit(l, deleted: true)))!;
    final layer = (await pv.letters!.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List();
    expect(layer.where((b) => b != 0), isEmpty);
    final paper = await composedPreview(path, edit(l, deleted: true));
    crop('amen_deleted_preview', paper, titleBlock());
    expect(inkIn(paper, tightBox('AMEN'), k), hasLength(lessThan(8)));
    final titleIn = tightBox('ORDRE').intersect(l.box); // the part of the title inside the AMEN box
    expect(inkIn(paper, titleIn, k).length, closeTo(inkIn(before, titleIn, k).length, 10), reason: 'the title\'s letters inside the AMEN box stay');
  });

  test('G: a scan lying on its side (/Rotate 270) gets the same pixel patch — the moved letters are the scanned ones, no flat paper box', () async {
    final (path, bytes, page) = await scan('sideways', sideways: true);
    final (upright, _, _) = await scan('upright');
    expect(diffIn(await renderScan(bytes), await renderScan(File(upright).readAsBytesSync()), titleBlock(), k).$1, lessThan(6), reason: 'the turned page reads as the upright one (JPEG blocks aside)');
    final l = line(page, 'AMEN');
    const d = Offset(30, 44);
    final m = edit(l, delta: d);
    final (before, after) = await export('sideways_moved', path, bytes, [m], titleBlock().expandToInclude(titleBlock().shift(d)));
    untouched(before, after, 'ORDRE');
    untouched(before, after, 'AGENCE');
    final (dm, _) = diffIn(before, after, tightBox('AMEN'), k, shift: d);
    expect(dm, lessThan(6), reason: 'the moved letters are the scanned pixels (mean |Δ| ${dm.toStringAsFixed(2)})');
    expect(inkIn(after, tightBox('AMEN'), k), hasLength(lessThan(8)));
    expect(grain(after, tightBox('AMEN'), k), greaterThan(grain(before, paperPatch(), k) * .4), reason: 'grain, not a flat box');
    final text = await pdfiumRead('${tmp.path}/sideways_moved_out.pdf', (e) => e.withPage(0, (p) => [for (final o in p.textObjects()) (o.text, p.rectToView(o.bounds))]));
    final found = text.where((t) => t.$1.contains('AMEN')).single;
    expect(found.$2.left, closeTo(l.words.first.box.left + d.dx, 2), reason: 'its word, where it went');
    expect(found.$2.top, closeTo(l.box.top + d.dy, 2));
    final e = edit(l, text: 'AMEN BANQUE');
    final (_, retyped) = await export('sideways_retyped', path, bytes, [e], titleBlock());
    untouched(before, retyped, 'ORDRE');
    untouched(before, retyped, 'AGENCE');
    expect(inkIn(retyped, l.box, k).length, greaterThan(150));
    await previewMatches('sideways_retyped', path, e, retyped, l.box.inflate(4));
  });
}
