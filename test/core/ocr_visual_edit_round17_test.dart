// Round 17 (owner, phone screenshots docs/round17/): OCR-editing a packaging scan, "Aciclovir opalia" → "Aciclovir
// opaliaa" (one "a" added) retyped the WHOLE line in one generic style (the big upright "Aciclovir" and the small italic
// "opalia" alike) and erased the small "Aciclovir" printed under it, whose OCR box lay wholly inside the big line's box.
// Fixture like the screenshot: blue Helvetica-Bold 48 "Aciclovir" + Helvetica-BoldOblique 34 "opalia" on one line, a
// small Helvetica 11 "Aciclovir" under it inside that line's OCR box, "Dermic cream" lower; grey packaging, scanned
// soft (blur, grain, JPEG). Checked on the EXPORTED, reopened file: only the pixels the change needs differ.
// OCR17_CROPS=<dir> writes before / after / preview crops.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfColor, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/ocr/editable_ocr.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';

import 'ocr_edit_fixture.dart' show FakeOcrEngine;
import 'ocr_visual_edit_round16_test.dart' show diffIn, renderPx, softScanOf;
import 'ocr_visual_edit_test.dart' show inkIn, lum;

const _blue = 0xFF1D4E9E, _grey = 0xFFC8CBC6;
const _pageW = 420.0, _pageH = 200.0;

Future<Uint8List> packagingPdf() {
  pw.TextStyle st(pw.Font f, double size) => pw.TextStyle(font: f, fontSize: size, color: const PdfColor.fromInt(_blue));
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(_pageW, _pageH),
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Stack(
          children: [
            pw.Positioned.fill(child: pw.Container(color: const PdfColor.fromInt(_grey))),
            pw.Positioned(
              left: 14,
              top: 20,
              child: pw.RichText(
                text: pw.TextSpan(children: [pw.TextSpan(text: 'Aciclovir ', style: st(pw.Font.helveticaBold(), 48)), pw.TextSpan(text: 'opalia', style: st(pw.Font.helveticaBoldOblique(), 34))]),
              ),
            ),
            pw.Positioned(left: 16, top: 78, child: pw.Text('Aciclovir', style: st(pw.Font.helvetica(), 11))),
            pw.Positioned(left: 70, top: 140, child: pw.Text('Dermic cream', style: st(pw.Font.helvetica(), 18))),
          ],
        ),
      ),
    );
  return doc.save();
}

void main() {
  late Directory tmp;
  late Uint8List srcPdf;
  final words = <String, Rect>{}; // tight boxes (view points) from the source's text layer: 'Aciclovir', 'opalia', 'small', 'Dermic', 'cream'
  final cropDir = Platform.environment['OCR17_CROPS'];
  const k = 200 / 72;
  var scanW = 0, scanH = 0;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    await PdfFontPack.ready();
    tmp = Directory.systemTemp.createTempSync('ocr17');
    srcPdf = await packagingPdf();
    final srcPath = '${tmp.path}/pack.pdf';
    File(srcPath).writeAsBytesSync(srcPdf);
    // Tight word boxes: the ink of each word in a clean rendering (as a real engine's word boxes hug the letters).
    final clean = await renderPx(srcPdf, (_pageW * k).round(), (_pageH * k).round());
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

    final objs = await readTextObjects(srcPath, 0);
    Rect view(({int index, SourceTextStyle style, String text, Rect viewRect}) o) => o.viewRect;
    for (final o in objs) {
      // ignore: avoid_print
      print('OCR17 object "${o.text}" size ${o.style.size} ${view(o)}');
    }
    final big = objs.firstWhere((o) => o.text.contains('Aciclovir') && o.style.size > 30), small = objs.firstWhere((o) => o.text.contains('Aciclovir') && o.style.size < 20);
    final opalia = objs.firstWhere((o) => o.text.contains('opalia'));
    words['Aciclovir'] = inkBox(Rect.fromLTRB(view(big).left - 2, view(big).top, view(opalia).left - 4, view(big).bottom - 4));
    words['opalia'] = inkBox(Rect.fromLTRB(view(opalia).left - 2, view(big).top, view(opalia).right + 4, view(opalia).bottom));
    words['small'] = inkBox(view(small).inflate(1));
    words['Dermic'] = inkBox(view(objs.firstWhere((o) => o.text.contains('Dermic'))).inflate(1));
    words['cream'] = inkBox(view(objs.firstWhere((o) => o.text.contains('cream'))).inflate(1));
    words.forEach((n, r) => print('OCR17 word $n $r')); // ignore: avoid_print
  });

  Future<(String, Uint8List, RecognizedPage)> scan(String name) async {
    final s = await softScanOf(srcPdf);
    scanW = s.w;
    scanH = s.h;
    final path = '${tmp.path}/$name.pdf';
    File(path).writeAsBytesSync(s.pdf);
    final a = words['Aciclovir']!, o = words['opalia']!, sm = words['small']!;
    // The engine's boxes, like the screenshot: the big line's box runs down over the small text below it.
    final bigLine = Rect.fromLTRB(a.left - 2, a.top - 2, o.right + 2, sm.bottom + 1);
    final fake = FakeOcrEngine(
      [
        (text: 'Aciclovir opalia', box: bigLine),
        (text: 'Aciclovir', box: sm.inflate(1)),
        (text: 'Dermic cream', box: words['Dermic']!.expandToInclude(words['cream']!).inflate(1)),
      ],
      dpi: 200,
      language: 'en',
      words: {
        'Aciclovir opalia': [Rect.fromLTRB(a.left - 1, bigLine.top, a.right + 1, bigLine.bottom), Rect.fromLTRB(o.left - 1, bigLine.top, o.right + 1, bigLine.bottom)],
        'Dermic cream': [words['Dermic']!.inflate(1), words['cream']!.inflate(1)],
      },
    );
    final page = (await recognizeForEdit(path, const [0], service: OcrService(latin: fake, arabic: fake), language: OcrLanguage.en, workDir: tmp, cache: EditableOcrCache(), dpi: 200))[0]!;
    return (path, s.pdf, page);
  }

  RecognizedLine line(RecognizedPage p, String text) => p.lines.firstWhere((l) => l.text == text, orElse: () => throw StateError('${p.lines.map((l) => l.text)}'));
  TextObjectEdit edit(RecognizedLine l, {String? text, Offset delta = Offset.zero}) =>
      TextObjectEdit(page: 0, index: -(l.order + 1), original: l.box, originalText: l.text, style: const SourceTextStyle(), ocr: l, text: text, delta: delta);

  void crop(String name, img.Image im, Rect r) {
    if (cropDir == null) return;
    Directory(cropDir).createSync(recursive: true);
    final c = img.copyCrop(im, x: (r.left * k).round(), y: (r.top * k).round(), width: (r.width * k).round(), height: (r.height * k).round());
    File('$cropDir/$name.png').writeAsBytesSync(img.encodePng(c));
  }

  Future<(img.Image, img.Image, String)> export(String name, List<TextObjectEdit> edits) async {
    final (path, bytes, _) = await scan(name);
    final out = '${tmp.path}/${name}_out.pdf';
    File(out).writeAsBytesSync(await applyEdits(path, edits));
    final before = await renderPx(bytes, scanW, scanH), after = await renderPx(File(out).readAsBytesSync(), scanW, scanH);
    const all = Rect.fromLTWH(0, 0, _pageW, _pageH);
    crop('${name}_before', before, all);
    crop('${name}_after', after, all);
    return (before, after, out);
  }

  /// Pixels (lum) that changed by more than 24 levels outside [allowed] (view points).
  int changedOutside(img.Image a, img.Image b, List<Rect> allowed) {
    var n = 0;
    for (var y = 0; y < scanH; y++) {
      for (var x = 0; x < scanW; x++) {
        final v = Offset((x + .5) / k, (y + .5) / k);
        if (allowed.any((r) => r.contains(v))) continue;
        if ((lum(a.getPixel(x, y)) - lum(b.getPixel(x, y))).abs() > 24) n++;
      }
    }
    return n;
  }

  void untouched(img.Image before, img.Image after, String name) {
    final (mean, big) = diffIn(before, after, words[name]!.inflate(1), k);
    expect(mean, lessThan(1.5), reason: '$name untouched (mean |Δ| ${mean.toStringAsFixed(2)})');
    expect(big, 0, reason: '$name: no pixel changed visibly');
  }

  /// The scanned letters of word [name] keep their pixels (its ink; the paper in its box may take the soft edge of a
  /// letter added right after it, a slanted one under its slant).
  void inkKept(img.Image before, img.Image after, String name) {
    final r = words[name]!;
    var n = 0, over = 0;
    for (var y = (r.top * k).floor(); y < (r.bottom * k).ceil(); y++) {
      for (var x = (r.left * k).floor(); x < (r.right * k).ceil(); x++) {
        if (lum(before.getPixel(x, y)) >= 150) continue;
        n++;
        if ((lum(before.getPixel(x, y)) - lum(after.getPixel(x, y))).abs() > 24) over++;
      }
    }
    expect(n, greaterThan(100));
    expect(over, 0, reason: '$name: its scanned letters keep their pixels');
  }

  Future<String> textOf(String path) async {
    final d = await PdfDocument.openFile(path);
    try {
      return await pageText(d.pages.first);
    } finally {
      await d.dispose();
    }
  }

  /// The editor's pieces composed as PageEditCanvas draws them, on the scan's grid.
  Future<img.Image> preview(String path, TextObjectEdit e) async {
    final pv = (await renderTextEditPreview(path, e))!;
    final rec = ui.PictureRecorder();
    final canvas = ui.Canvas(rec)..drawImage(pv.image, Offset.zero, ui.Paint());
    if (pv.letters != null) canvas.drawImage(pv.letters!, Offset.zero, ui.Paint());
    final im = await rec.endRecording().toImage(pv.image.width, pv.image.height);
    final rgba = (await im.toByteData(format: ui.ImageByteFormat.rawRgba))!.buffer.asUint8List();
    final page = img.Image(width: scanW, height: scanH);
    final x0 = (pv.rect.left * scanW / _pageW).round(), y0 = (pv.rect.top * scanH / _pageH).round();
    for (var y = 0; y < im.height; y++) {
      for (var x = 0; x < im.width; x++) {
        final o = (y * im.width + x) * 4;
        if (x0 + x < scanW && y0 + y < scanH) page.setPixelRgb(x0 + x, y0 + y, rgba[o], rgba[o + 1], rgba[o + 2]);
      }
    }
    return page;
  }

  test('style: each word read from its own pixels — big upright "Aciclovir", small italic "opalia"; the nested line known', () async {
    final (_, _, page) = await scan('style');
    final l = line(page, 'Aciclovir opalia');
    for (final w in [l, ...l.words, ...page.lines.skip(1)]) {
      // ignore: avoid_print
      print('OCR17 "${w.text}" size ${w.size.toStringAsFixed(1)} bold ${w.bold} italic ${w.italic} serif ${w.serif} ink ${w.argb.toRadixString(16)}');
    }
    expect(l.words.map((w) => w.text), ['Aciclovir', 'opalia']);
    expect(l.words[0].italic, isFalse);
    expect(l.words[1].italic, isTrue, reason: 'opalia is oblique');
    expect(line(page, 'Aciclovir').italic, isFalse);
    expect(line(page, 'Dermic cream').italic, isFalse);
    expect(l.words[1].size, lessThan(l.words[0].size * .85), reason: 'opalia is smaller');
    expect(l.words[0].size, closeTo(48, 7));
    expect(l.words[1].size, closeTo(34, 6));
    expect(l.words[1].bold, isTrue);
    final ink = l.words[1].argb;
    expect(ink & 255, greaterThan(((ink >> 16) & 255) + 40), reason: 'the sampled ink is the scan\'s blue');
    expect(l.neighbours, contains(line(page, 'Aciclovir').box), reason: 'the small line inside its box is a neighbour');
  });

  test('THE BUG: "opalia" → "opaliaa" adds only the "a": Aciclovir, opalia and the small text below keep their pixels', () async {
    final (_, _, page) = await scan('append');
    final l = line(page, 'Aciclovir opalia');
    final (before, after, out) = await export('append', [edit(l, text: 'Aciclovir opaliaa')]);
    final o = words['opalia']!;
    final added = Rect.fromLTRB(o.right - 2, o.top - 2, o.right + 34 * .75, o.bottom + 2);
    crop('append_zoom_before', before, l.box.expandToInclude(added).inflate(6));
    crop('append_zoom_after', after, l.box.expandToInclude(added).inflate(6));
    for (final w in ['Aciclovir', 'small', 'Dermic', 'cream']) {
      untouched(before, after, w);
    }
    inkKept(before, after, 'opalia');
    expect(changedOutside(before, after, [added]), 0, reason: 'nothing changed beyond the added letter');
    // The added "a": in the scan's blue, as tall as the scanned "a" at the end of "opalia", on its baseline.
    final newInk = inkIn(after, Rect.fromLTRB(o.right + 1, o.top, added.right, o.bottom), k);
    expect(newInk.length, greaterThan(150), reason: 'the new letter is drawn');
    final dark = [...newInk]..sort((p, q) => lum(p).compareTo(lum(q)));
    final core = dark.take(dark.length ~/ 3).toList();
    final blue = core.map((p) => p.b - p.r).reduce((a, b) => a + b) / core.length;
    expect(blue, greaterThan(40), reason: 'blue, like the scan (b - r = ${blue.toStringAsFixed(0)})');
    (int, int) rows(img.Image im, Rect r) {
      var top = 1 << 30, bottom = -1;
      for (var y = (r.top * k).floor(); y < (r.bottom * k).ceil(); y++) {
        for (var x = (r.left * k).floor(); x < (r.right * k).ceil(); x++) {
          if (lum(im.getPixel(x, y)) < 110) {
            top = top < y ? top : y;
            bottom = bottom > y ? bottom : y;
          }
        }
      }
      return (top, bottom);
    }

    final old = rows(before, Rect.fromLTRB(o.right - 34 * .45, o.top, o.right, o.bottom));
    final now = rows(after, Rect.fromLTRB(o.right + 1, o.top, added.right, o.bottom));
    expect((now.$1 - old.$1).abs(), lessThanOrEqualTo(3), reason: 'same x-height top ($old vs $now)');
    expect((now.$2 - old.$2).abs(), lessThanOrEqualTo(2), reason: 'same baseline ($old vs $now)');
    expect(await textOf(out), contains('opaliaa'), reason: 'search finds the new word');
    // The editor shows what Save writes.
    final (path, _, p2) = await scan('append_pv');
    final pv = await preview(path, edit(line(p2, 'Aciclovir opalia'), text: 'Aciclovir opaliaa'));
    crop('append_preview', pv, l.box.inflate(6));
    final (mean, big) = diffIn(pv, after, l.box.expandToInclude(added), k);
    expect(mean, lessThan(3), reason: 'preview vs export (mean |Δ| ${mean.toStringAsFixed(2)})');
    expect(big / (l.box.width * l.box.height * k * k), lessThan(.01));
  });

  test('replace / delete one letter of "opalia": only that word redrawn, in its own small bold italic look', () async {
    final (_, _, page) = await scan('replace');
    final l = line(page, 'Aciclovir opalia');
    final o = words['opalia']!;
    for (final (name, text) in [('replace', 'Aciclovir opalio'), ('delete', 'Aciclovir opali')]) {
      final (before, after, _) = await export(name, [edit(l, text: text)]);
      for (final w in ['Aciclovir', 'small', 'Dermic', 'cream']) {
        untouched(before, after, w);
      }
      expect(changedOutside(before, after, [o.inflate(5)]), 0, reason: '$name: only the word changed');
      final word = text.split(' ').last;
      final read = recognizedLines(
        OcrPage([OcrLine(word, Rect.fromLTRB(o.left * k, o.top * k, o.right * k, o.bottom * k), const [])], engine: 'fake', language: 'en'),
        1 / k,
        after.getBytes(order: img.ChannelOrder.bgra),
        after.width,
        after.height,
      ).single;
      expect(read.italic, isTrue, reason: '$name: still italic');
      expect(read.bold, isTrue, reason: '$name: still bold');
      expect(read.size, closeTo(l.words[1].size, l.words[1].size * .15), reason: '$name: same size (${read.size} vs ${l.words[1].size})');
    }
  });

  test('a longer first word: "opalia" moves along as its scanned pixels; the small text stays', () async {
    final (_, _, page) = await scan('longer');
    final l = line(page, 'Aciclovir opalia');
    final (before, after, _) = await export('longer', [edit(l, text: 'Valaciclovir opalia')]);
    untouched(before, after, 'small');
    untouched(before, after, 'Dermic');
    final o = words['opalia']!;
    var best = (1e9, 0.0);
    for (var d = 10.0; d < 80; d += 1 / k) {
      final (mean, _) = diffIn(before, after, o.inflate(1), k, shift: Offset(d, 0));
      if (mean < best.$1) best = (mean, d);
    }
    expect(best.$1, lessThan(6), reason: 'opalia found moved by ${best.$2.toStringAsFixed(1)} pt, as scanned (mean |Δ| ${best.$1.toStringAsFixed(2)})');
  });

  test('move without edit, and an edit of the small nested line: the other line never damaged', () async {
    final (_, _, page) = await scan('move');
    final big = line(page, 'Aciclovir opalia'), small = line(page, 'Aciclovir');
    var (before, after, _) = await export('move', [edit(big, delta: const Offset(0, -10))]);
    untouched(before, after, 'small');
    untouched(before, after, 'Dermic');
    (before, after, _) = await export('small_edit', [edit(small, text: 'Aciclovir 5%')]);
    untouched(before, after, 'Aciclovir');
    untouched(before, after, 'opalia');
    final sm = words['small']!;
    expect(changedOutside(before, after, [Rect.fromLTRB(sm.left - 3, sm.top - 3, sm.right + 40, sm.bottom + 3)]), 0);
  });

  test('"cream" → "creamm" on a plain line: "Dermic" and "cream" keep their pixels', () async {
    final (_, _, page) = await scan('cream');
    final (before, after, _) = await export('cream', [edit(line(page, 'Dermic cream'), text: 'Dermic creamm')]);
    untouched(before, after, 'Dermic');
    inkKept(before, after, 'cream');
    final c = words['cream']!;
    expect(changedOutside(before, after, [Rect.fromLTRB(c.right - 2, c.top - 3, c.right + 18, c.bottom + 3)]), 0);
  });
}
