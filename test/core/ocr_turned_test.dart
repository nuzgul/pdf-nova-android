// Round 18 (owner screenshots docs/round18/: packaging photographed sideways, text reading down the page): added
// letters came out upright beside the turned words. Fixture: round 17's packaging ("Aciclovir opalia" big upright +
// small italic, a small "Aciclovir" nested under it, "Dermic cream"), scanned soft, then the picture turned a quarter
// turn on an upright page — the text reads downwards, as in the owner's photos. Each edit is exported and reopened; the
// rendered page is turned back and checked as round 17 checks the upright one: the added letters follow the line.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/ocr/editable_ocr.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/ocr/searchable_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';

import 'ocr_edit_fixture.dart' show FakeOcrEngine;
import 'ocr_visual_edit_round16_test.dart' show renderPx, softScanOf;
import 'ocr_visual_edit_round17_test.dart' show packagingPdf;
import 'ocr_visual_edit_test.dart' show lum;

void main() {
  late Directory tmp;
  late Uint8List turnedPdf, turnedPng;
  final upright = <String, Rect>{}; // word boxes in the upright layout (view points)
  final cropDir = Platform.environment['OCR18_CROPS'];
  const k = 200 / 72, pw0 = 420.0, ph0 = 200.0; // the upright page; turned, the page is ph0 × pw0
  var sw = 0, sh = 0; // the scan's upright pixels

  // Upright layout → the turned page (picture turned a quarter turn clockwise): (x, y) → (ph0 - y, x).
  Rect turn(Rect r) => Rect.fromLTRB(ph0 - r.bottom, r.left, ph0 - r.top, r.right);

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    await PdfFontPack.ready();
    tmp = Directory.systemTemp.createTempSync('ocr18t');
    final src = await packagingPdf();
    final clean = await renderPx(src, (pw0 * k).round(), (ph0 * k).round());
    Rect inkBox(Rect around) {
      var l = 1e9, t = 1e9, r = -1.0, b = -1.0;
      for (var y = (around.top * k).floor(); y < (around.bottom * k).ceil(); y++) {
        for (var x = (around.left * k).floor(); x < (around.right * k).ceil(); x++) {
          if (lum(clean.getPixel(x, y)) > 150) continue;
          l = l < x ? l : x.toDouble();
          t = t < y ? t : y.toDouble();
          r = r > x + 1 ? r : x + 1.0;
          b = b > y + 1 ? b : y + 1.0;
        }
      }
      return Rect.fromLTRB(l / k, t / k, r / k, b / k);
    }

    // The same words as round 17 (Helvetica-Bold 48 / BoldOblique 34 at (14, 20), Helvetica 11 at (16, 78), …).
    upright['Aciclovir'] = inkBox(const Rect.fromLTRB(14, 28, 217, 66));
    upright['opalia'] = inkBox(const Rect.fromLTRB(231, 28, 333, 76));
    upright['small'] = inkBox(const Rect.fromLTRB(15, 79, 58, 90));
    // Scan it upright, then turn the picture onto an upright portrait page.
    final s = await softScanOf(src);
    sw = s.w;
    sh = s.h;
    final page = await renderPx(s.pdf, sw, sh);
    final turnedImg = img.copyRotate(page, angle: 90);
    turnedPng = img.encodePng(turnedImg);
    final doc = pw.Document()
      ..addPage(pw.Page(pageFormat: const PdfPageFormat(ph0, pw0), margin: pw.EdgeInsets.zero, build: (_) => pw.Image(pw.MemoryImage(turnedPng), fit: pw.BoxFit.fill)));
    turnedPdf = await doc.save();
  });

  FakeOcrEngine engine() {
    final a = upright['Aciclovir']!, o = upright['opalia']!, sm = upright['small']!;
    final big = Rect.fromLTRB(a.left - 2, a.top - 2, o.right + 2, sm.bottom + 1);
    return FakeOcrEngine(
      [(text: 'Aciclovir opalia', box: turn(big)), (text: 'Aciclovir', box: turn(sm.inflate(1)))],
      dpi: 200,
      words: {
        'Aciclovir opalia': [turn(Rect.fromLTRB(a.left - 1, big.top, a.right + 1, big.bottom)), turn(Rect.fromLTRB(o.left - 1, big.top, o.right + 1, big.bottom))],
      },
      turns: const {'Aciclovir opalia': 1, 'Aciclovir': 1},
    );
  }

  Future<(String, RecognizedPage)> scan(String name) async {
    final path = '${tmp.path}/$name.pdf';
    File(path).writeAsBytesSync(turnedPdf);
    final fake = engine();
    final page = (await recognizeForEdit(path, const [0], service: OcrService(latin: fake, arabic: fake), language: OcrLanguage.en, workDir: tmp, cache: EditableOcrCache(), dpi: 200))[0]!;
    return (path, page);
  }

  // The rendered turned page, turned back upright (the frame the text reads in).
  Future<img.Image> uprightOf(Uint8List pdf) async => img.copyRotate(await renderPx(pdf, sh, sw), angle: -90);

  int changedOutside(img.Image a, img.Image b, List<Rect> allowed) {
    var n = 0;
    for (var y = 0; y < a.height; y++) {
      for (var x = 0; x < a.width; x++) {
        if (allowed.any((r) => r.contains(Offset((x + .5) / k, (y + .5) / k)))) continue;
        if ((lum(a.getPixel(x, y)) - lum(b.getPixel(x, y))).abs() > 24) n++;
      }
    }
    return n;
  }

  test('a sideways line is read in its own frame: words, sizes and the italic word as upright', () async {
    final (_, page) = await scan('style');
    final l = page.lines.firstWhere((l) => l.text == 'Aciclovir opalia');
    // ignore: avoid_print
    print('OCR18T turns ${l.turns} size ${l.size.toStringAsFixed(1)} words ${[for (final w in l.words) '${w.text} ${w.size.toStringAsFixed(1)} italic ${w.italic}']}');
    expect(l.turns, 1);
    expect(l.words.map((w) => w.text), ['Aciclovir', 'opalia']);
    expect(l.words[0].size, closeTo(48, 7));
    expect(l.words[1].italic, isTrue);
    expect(l.words[1].size, lessThan(l.words[0].size * .85));
  });

  test('scanner / Searchable PDF of a sideways page: reopened, its lines are sideways again, without OCR', () async {
    final path = '${tmp.path}/layer.pdf';
    File(path).writeAsBytesSync(turnedPdf);
    final out = '${tmp.path}/layer_out.pdf';
    File(out).writeAsBytesSync(await applyTextLayer(path, [PageOcr(0, await engine().recognize(''), 72 / 200)]));
    final counting = FakeOcrEngine(const [], dpi: 200);
    final back = await restoreRecognized(out, 0, service: OcrService(latin: counting, arabic: counting), cache: EditableOcrCache(), workDir: tmp, fallback: OcrLanguage.en);
    expect(counting.calls, 0);
    final l = back!.lines.firstWhere((l) => l.text == 'Aciclovir opalia', orElse: () => throw StateError('${back.lines.map((l) => '${l.text}/${l.turns}')}'));
    expect(l.turns, 1, reason: 'the layer reads down the page, so does the line');
    expect(l.words.map((w) => w.text), ['Aciclovir', 'opalia']);
    expect(l.words[1].italic, isTrue, reason: 'style read in the frame of the line');
  });

  for (final (name, text) in [('append', 'Aciclovir opaliaa'), ('replace', 'Aciclovir opalio')]) {
    test('sideways "$text": the new letters run down the line like the scanned ones; nothing else changes', () async {
      final (path, page) = await scan(name);
      final l = page.lines.firstWhere((l) => l.text == 'Aciclovir opalia');
      final e = TextObjectEdit(page: 0, index: -(l.order + 1), original: l.box, originalText: l.text, style: const SourceTextStyle(), ocr: l, text: text);
      final out = '${tmp.path}/${name}_out.pdf';
      File(out).writeAsBytesSync(await applyEdits(path, [e]));
      final before = await uprightOf(turnedPdf), after = await uprightOf(File(out).readAsBytesSync());
      if (cropDir != null) {
        Directory(cropDir).createSync(recursive: true);
        File('$cropDir/turned_${name}_after.png').writeAsBytesSync(img.encodePng(after));
      }
      final o = upright['opalia']!;
      final allowed = name == 'append' ? Rect.fromLTRB(o.right - 2, o.top - 4, o.right + 34 * .9, o.bottom + 4) : o.inflate(6);
      expect(changedOutside(before, after, [allowed]), 0, reason: 'only the changed letters, turned back upright');
      // The new ink lies in the line's band, upright in the frame: as tall as the scanned x-height, on its baseline.
      (int, int) rows(img.Image im, Rect r) {
        var top = 1 << 30, bottom = -1;
        for (var y = (r.top * k).floor(); y < (r.bottom * k).ceil(); y++) {
          var n = 0;
          for (var x = (r.left * k).floor(); x < (r.right * k).ceil(); x++) {
            if (lum(im.getPixel(x, y)) < 110) n++;
          }
          if (n >= 4) {
            top = top < y ? top : y;
            bottom = bottom > y ? bottom : y;
          }
        }
        return (top, bottom);
      }

      final was = rows(before, Rect.fromLTRB(o.right - 34 * .22, o.top, o.right, o.bottom));
      final now = name == 'append' ? rows(after, Rect.fromLTRB(o.right + 1, o.top, allowed.right, o.bottom)) : rows(after, Rect.fromLTRB(o.right - 34 * .3, o.top, o.right + 4, o.bottom));
      expect((now.$1 - was.$1).abs(), lessThanOrEqualTo(3), reason: 'x-height ($was vs $now): the letters are upright in the line, not lying across it');
      expect((now.$2 - was.$2).abs(), lessThanOrEqualTo(3), reason: 'baseline ($was vs $now)');
      final texts = await pdfiumRead(out, (e) => e.withPage(0, (p) => [for (final t in p.textObjects()) t.text]));
      expect(texts.join(' '), contains(text.split(' ').last), reason: 'search layer');
      final counting = FakeOcrEngine(const [], dpi: 200);
      final back = await restoreRecognized(out, 0, service: OcrService(latin: counting, arabic: counting), cache: EditableOcrCache(), workDir: tmp, fallback: OcrLanguage.en);
      expect(counting.calls, 0);
      final r = back!.lines.firstWhere((x) => x.text == text, orElse: () => throw StateError('${back.lines.map((x) => '${x.text}/${x.turns}')}'));
      expect(r.turns, 1);
      expect(r.words.map((w) => w.text), text.split(' '), reason: 'reopened, the edited line keeps its words');
    });
  }
}
