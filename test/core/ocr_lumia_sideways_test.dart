// Round 19 (owner screenshot: "Nokia Lumia 610" printed white on the blue box, photographed so the text reads UP the
// page, a white warning sticker right after "610"): "610" → "6100" drew no visible 0. Fixture: white Helvetica-Bold
// "Lumia" and "610" (two OCR lines, as ML Kit reads the box) on blue, a white sticker with dark text just after "610",
// scanned soft, then the picture turned a quarter turn counter-clockwise onto a portrait page (turns = 3). The export is
// reopened, turned back upright and the new 0 compared with the scanned 0. OCR19_CROPS=<dir> writes crops.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfColor, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/ocr/editable_ocr.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';

import 'ocr_edit_fixture.dart' show FakeOcrEngine;
import 'ocr_visual_edit_round16_test.dart' show renderPx, softScanOf;
import 'ocr_visual_edit_test.dart' show lum;

const _blue = 0xFF1F4FB5, _white = 0xFFFFFFFF, _dark = 0xFF222222;
const pw0 = 420.0, ph0 = 200.0, k = 200 / 72;

/// Upright layout (the frame the text reads in). [stickerGap]: room between "610" and the sticker, in points.
Future<Uint8List> lumiaSidewaysSource(double stickerGap) {
  pw.TextStyle st(double size, int c, {bool bold = false}) => pw.TextStyle(font: bold ? pw.Font.helveticaBold() : pw.Font.helvetica(), fontSize: size, color: PdfColor.fromInt(c));
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(pw0, ph0),
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Stack(
          children: [
            pw.Positioned.fill(child: pw.Container(color: const PdfColor.fromInt(_blue))),
            pw.Positioned(left: 16, top: 60, child: pw.Text('Lumia', style: st(52, _white, bold: true))),
            pw.Positioned(left: 190, top: 60, child: pw.Text('610', style: st(52, _white, bold: true))),
            pw.Positioned(
              left: 190 + 87 + stickerGap,
              top: 40,
              child: pw.Container(
                width: 120,
                height: 100,
                color: const PdfColor.fromInt(_white),
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text('A pleine puissance', style: st(9, _dark)),
              ),
            ),
          ],
        ),
      ),
    );
  return doc.save();
}

void main() {
  late Directory tmp;
  final cropDir = Platform.environment['OCR19_CROPS'];

  // Upright layout → the turned page (picture turned a quarter turn counter-clockwise): (x, y) → (y, pw0 - x).
  Rect turn(Rect r) => Rect.fromLTRB(r.top, pw0 - r.right, r.bottom, pw0 - r.left);

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    await PdfFontPack.ready();
    tmp = Directory.systemTemp.createTempSync('ocr19');
  });

  /// Light-ink box of the upright clean source inside [around] (points).
  Rect inkBox(img.Image clean, Rect around) {
    var l = 1e9, t = 1e9, r = -1.0, b = -1.0;
    for (var y = (around.top * k).floor(); y < (around.bottom * k).ceil(); y++) {
      for (var x = (around.left * k).floor(); x < (around.right * k).ceil(); x++) {
        if (lum(clean.getPixel(x, y)) < 200) continue;
        l = math.min(l, x.toDouble());
        t = math.min(t, y.toDouble());
        r = math.max(r, x + 1.0);
        b = math.max(b, y + 1.0);
      }
    }
    return Rect.fromLTRB(l / k, t / k, r / k, b / k);
  }

  /// Normalised correlation of two same-size luminance crops.
  double ncc(img.Image a, img.Image b) {
    final n = a.width * a.height;
    double ma = 0, mb = 0;
    for (var y = 0; y < a.height; y++) {
      for (var x = 0; x < a.width; x++) {
        ma += lum(a.getPixel(x, y));
        mb += lum(b.getPixel(x, y));
      }
    }
    ma /= n;
    mb /= n;
    double sab = 0, saa = 0, sbb = 0;
    for (var y = 0; y < a.height; y++) {
      for (var x = 0; x < a.width; x++) {
        final da = lum(a.getPixel(x, y)) - ma, db = lum(b.getPixel(x, y)) - mb;
        sab += da * db;
        saa += da * da;
        sbb += db * db;
      }
    }
    return sab / math.sqrt(saa * sbb + 1e-9);
  }

  img.Image crop(img.Image im, Rect r) => img.copyCrop(im, x: (r.left * k).round(), y: (r.top * k).round(), width: (r.width * k).round(), height: (r.height * k).round());

  for (final (name, gap) in [('room', 60.0), ('sticker', 8.0)]) {
    test('sideways white-on-blue "610" → "6100" ($name after it): the new 0 is visible and looks like the scanned 0', () async {
      final src = await lumiaSidewaysSource(gap);
      final clean = await renderPx(src, (pw0 * k).round(), (ph0 * k).round());
      final lumia = inkBox(clean, const Rect.fromLTRB(10, 50, 180, 130)), six10 = inkBox(clean, const Rect.fromLTRB(185, 50, 190 + 87 + 2, 130));
      // Scan it upright, then turn the picture counter-clockwise onto a portrait page: the text reads upwards.
      final s = await softScanOf(src);
      final page = await renderPx(s.pdf, s.w, s.h);
      final turnedPng = img.encodePng(img.copyRotate(page, angle: -90));
      final turnedPdf =
          await (pw.Document()..addPage(
                pw.Page(
                  pageFormat: const PdfPageFormat(ph0, pw0),
                  margin: pw.EdgeInsets.zero,
                  build: (_) => pw.Image(pw.MemoryImage(turnedPng), fit: pw.BoxFit.fill),
                ),
              ))
              .save();
      final path = '${tmp.path}/$name.pdf';
      File(path).writeAsBytesSync(turnedPdf);
      final fake = FakeOcrEngine([(text: 'Lumia', box: turn(lumia.inflate(2))), (text: '610', box: turn(six10.inflate(2)))], dpi: 200, turns: const {'Lumia': 3, '610': 3});
      final rec = (await recognizeForEdit(
        path,
        const [0],
        service: OcrService(latin: fake, arabic: fake),
        language: OcrLanguage.en,
        workDir: tmp,
        cache: EditableOcrCache(),
        dpi: 200,
      ))[0]!;
      final l = rec.lines.firstWhere((l) => l.text == '610', orElse: () => throw StateError('${rec.lines.map((l) => l.text)}'));
      // ignore: avoid_print
      print(
        'OCR19 $name: bold ${l.bold} serif ${l.serif} words ${l.words.map((w) => '${w.text} b${w.bold} ${w.size.toStringAsFixed(1)}')} turns ${l.turns} inverted ${l.inverted} size ${l.size.toStringAsFixed(1)} box ${l.box}',
      );
      expect(l.turns, 3);
      expect(l.inverted, isTrue);

      final e = TextObjectEdit(page: 0, index: -(l.order + 1), original: l.box, originalText: l.text, style: const SourceTextStyle(), ocr: l, text: '6100');
      final out = '${tmp.path}/${name}_out.pdf';
      File(out).writeAsBytesSync(await applyEdits(path, [e]));
      // Turned back upright (clockwise), the frame the text reads in.
      Future<img.Image> upright(Uint8List pdf) async => img.copyRotate(await renderPx(pdf, s.h, s.w), angle: 90);
      final before = await upright(turnedPdf), after = await upright(File(out).readAsBytesSync());
      if (cropDir != null) {
        Directory(cropDir).createSync(recursive: true);
        File('$cropDir/lumia_${name}_before.png').writeAsBytesSync(img.encodePng(before));
        File('$cropDir/lumia_${name}_after.png').writeAsBytesSync(img.encodePng(after));
      }
      // The scanned last 0 of "610" and where the new 0 should be: right after it on the same baseline.
      final digit = six10.width / 3, adv = digit * 1.0;
      // The editor's outline is re-fitted to the longer words (round 19 phone test): reading up, the box grows upward.
      final pv = (await renderTextEditPreview(path, e))!;
      expect(pv.target!.height, greaterThan(l.box.height + digit * .6), reason: 'outline ${pv.target} vs scanned ${l.box}');
      expect(pv.target!.top, lessThan(l.box.top - digit * .6));
      final old0 = Rect.fromLTRB(six10.right - digit, six10.top - 1, six10.right + 1, six10.bottom + 1);
      final want = old0.shift(Offset(adv + 1, 0));
      double best = -1;
      var at = 0.0;
      for (var dx = -digit * .3; dx <= digit * .3; dx += 1 / k) {
        final c = ncc(crop(before, old0), crop(after, want.shift(Offset(dx, 0))));
        if (c > best) (best, at) = (c, dx);
      }
      // ignore: avoid_print
      print('OCR19 $name: new 0 vs scanned 0 correlation ${best.toStringAsFixed(2)} at dx ${at.toStringAsFixed(1)} pt');
      expect(best, greaterThan(.6), reason: 'a visible 0 like the scanned one (same size, upright in the line, white on blue)');
      // The digits already there are untouched.
      expect(ncc(crop(before, six10.inflate(1)), crop(after, six10.inflate(1))), greaterThan(.97), reason: '"610" keeps its scanned pixels');
      final back = await restoreRecognized(
        out,
        0,
        service: OcrService(latin: fake, arabic: fake),
        cache: EditableOcrCache(),
        workDir: tmp,
        fallback: OcrLanguage.en,
      );
      final r = back!.lines.firstWhere((x) => x.text == '6100', orElse: () => throw StateError('${back.lines.map((x) => '${x.text}/${x.turns}')}'));
      expect(r.turns, 3, reason: 'reopened, the line still reads up the page');
    });
  }
}
