// Round 18 (owner screenshot docs/round18/owner_shot2_lumia.webp): editing the white "Lumia 610" printed on a blue
// box turned the blue into a grey speckled block and drew the new words in black — the patch assumed dark ink on light
// paper. Fixture: white Helvetica-Bold on blue packaging with small white text near it and a white label with dark text,
// scanned soft. Checked on the exported, reopened file. OCR18_CROPS=<dir> writes crops.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfColor, PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/ocr/editable_ocr.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';

import 'ocr_edit_fixture.dart' show FakeOcrEngine;
import 'ocr_visual_edit_round16_test.dart' show renderPx, softScanOf;
import 'ocr_visual_edit_test.dart' show lum;

const _blue = 0xFF1F4FB5, _white = 0xFFFFFFFF, _dark = 0xFF222222;

Future<Uint8List> lumiaPdf() {
  pw.TextStyle st(double size, int c, {bool bold = false}) => pw.TextStyle(font: bold ? pw.Font.helveticaBold() : pw.Font.helvetica(), fontSize: size, color: PdfColor.fromInt(c));
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(420, 220),
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Stack(
          children: [
            pw.Positioned.fill(child: pw.Container(color: const PdfColor.fromInt(_blue))),
            pw.Positioned(left: 20, top: 30, child: pw.Text('Lumia 610', style: st(52, _white, bold: true))),
            pw.Positioned(left: 24, top: 98, child: pw.Text('Microsoft Mobile', style: st(12, _white))),
            pw.Positioned(
              left: 250,
              top: 140,
              child: pw.Container(color: const PdfColor.fromInt(_white), padding: const pw.EdgeInsets.all(6), child: pw.Text('En panne ?', style: st(14, _dark))),
            ),
          ],
        ),
      ),
    );
  return doc.save();
}

void main() {
  late Directory tmp;
  late Uint8List src;
  late List<({String text, Rect box})> lines;
  final words = <String, List<Rect>>{}; // true word boxes (an engine's), from the clean source
  final cropDir = Platform.environment['OCR18_CROPS'];
  const k = 200 / 72;
  var scanW = 0, scanH = 0;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    await PdfFontPack.ready();
    tmp = Directory.systemTemp.createTempSync('ocr18');
    src = await lumiaPdf();
    final path = '${tmp.path}/src.pdf';
    File(path).writeAsBytesSync(src);
    lines = [for (final u in editableTextUnits(await readTextObjects(path, 0))) (text: u.text.trim(), box: u.viewRect.inflate(1))];
    // Word boxes: the letters' columns over the line's full height on the clean page (white or dark letters alike),
    // split at the widest gaps.
    final clean = await renderPx(src, (420 * k).round(), (220 * k).round());
    for (final l in lines) {
      final n = l.text.split(' ').length;
      final x0 = (l.box.left * k).floor(), x1 = (l.box.right * k).ceil(), y0 = (l.box.top * k).floor(), y1 = (l.box.bottom * k).ceil();
      final bg = clean.getPixel(x0, y0);
      final cols = [for (var x = x0; x < x1; x++) [for (var y = y0; y < y1; y++) clean.getPixel(x, y)].any((q) => (lum(q) - lum(bg)).abs() > 60)];
      final runs = <(int, int)>[];
      for (var i = 0; i < cols.length; i++) {
        if (!cols[i]) continue;
        runs.isNotEmpty && runs.last.$2 == i ? runs.last = (runs.last.$1, i + 1) : runs.add((i, i + 1));
      }
      final cuts = ([for (var i = 1; i < runs.length; i++) (runs[i].$1 - runs[i - 1].$2, i)]..sort((a, b) => b.$1.compareTo(a.$1))).take(n - 1).map((g) => g.$2).toList()..sort();
      var from = 0;
      words[l.text] = [
        for (final c in [...cuts, runs.length]) Rect.fromLTRB((x0 + runs[from].$1) / k, l.box.top, (x0 + runs[(from = c) - 1].$2) / k, l.box.bottom),
      ];
    }
  });

  Future<(String, Uint8List, RecognizedPage)> scan(String name) async {
    final s = await softScanOf(src);
    scanW = s.w;
    scanH = s.h;
    final path = '${tmp.path}/$name.pdf';
    File(path).writeAsBytesSync(s.pdf);
    final fake = FakeOcrEngine(lines, dpi: 200, language: 'en', words: words);
    final page = (await recognizeForEdit(path, const [0], service: OcrService(latin: fake, arabic: fake), language: OcrLanguage.en, workDir: tmp, cache: EditableOcrCache(), dpi: 200))[0]!;
    return (path, s.pdf, page);
  }

  RecognizedLine line(RecognizedPage p, String t) => p.lines.firstWhere((l) => l.text == t, orElse: () => throw StateError('${p.lines.map((l) => l.text)}'));

  Future<(img.Image, img.Image)> export(String name, String path, Uint8List bytes, RecognizedLine l, String text) async {
    final out = '${tmp.path}/${name}_out.pdf';
    final e = TextObjectEdit(page: 0, index: -(l.order + 1), original: l.box, originalText: l.text, style: const SourceTextStyle(), ocr: l, text: text);
    File(out).writeAsBytesSync(await applyEdits(path, [e]));
    final before = await renderPx(bytes, scanW, scanH), after = await renderPx(File(out).readAsBytesSync(), scanW, scanH);
    if (cropDir != null) {
      Directory(cropDir).createSync(recursive: true);
      File('$cropDir/${name}_before.png').writeAsBytesSync(img.encodePng(before));
      File('$cropDir/${name}_after.png').writeAsBytesSync(img.encodePng(after));
    }
    return (before, after);
  }

  int changedOutside(img.Image a, img.Image b, Rect allowed) {
    var n = 0;
    for (var y = 0; y < scanH; y++) {
      for (var x = 0; x < scanW; x++) {
        if (allowed.contains(Offset((x + .5) / k, (y + .5) / k))) continue;
        if ((lum(a.getPixel(x, y)) - lum(b.getPixel(x, y))).abs() > 24) n++;
      }
    }
    return n;
  }

  /// Blue ground pixels and light letter pixels in [r] (view points).
  (int, int) blueAndLight(img.Image im, Rect r) {
    var blue = 0, light = 0;
    for (var y = (r.top * k).floor(); y < (r.bottom * k).ceil(); y++) {
      for (var x = (r.left * k).floor(); x < (r.right * k).ceil(); x++) {
        final p = im.getPixel(x, y);
        if (p.b - p.r > 60 && lum(p) < 140) blue++;
        if (lum(p) > 200) light++;
      }
    }
    return (blue, light);
  }

  test('style: the white letters on blue are read as light ink on a dark ground; the dark label text is not', () async {
    final (_, _, page) = await scan('style');
    final l = line(page, 'Lumia 610');
    // ignore: avoid_print
    print('OCR18 lumia inverted ${l.inverted} ink ${l.argb.toRadixString(16)} paper ${l.paper.toRadixString(16)} size ${l.size.toStringAsFixed(1)} words ${l.words.map((w) => w.text)}');
    expect(l.inverted, isTrue);
    expect(.299 * ((l.argb >> 16) & 255) + .587 * ((l.argb >> 8) & 255) + .114 * (l.argb & 255), greaterThan(170), reason: 'light ink');
    expect(l.paper & 255, greaterThan(((l.paper >> 16) & 255) + 40), reason: 'blue ground');
    expect(l.size, closeTo(52, 8));
    expect(line(page, 'En panne ?').inverted, isFalse);
  });

  for (final (name, text) in [('replace', 'Lumia 620'), ('append', 'Lumia 610s')]) {
    test('"Lumia 610" → "$text": the blue stays blue, the new letters are white, nothing else changes', () async {
      final (path, bytes, page) = await scan(name);
      final l = line(page, 'Lumia 610');
      final w = l.words.last.box;
      final zone = Rect.fromLTRB((l.words.first.box.right + w.left) / 2, l.box.top - l.size * .45, w.right + l.size * 1.2, l.box.bottom + l.size * .45);
      final (before, after) = await export(name, path, bytes, l, text);
      expect(changedOutside(before, after, zone), 0, reason: 'only the changed word\'s area');
      final (blue0, _) = blueAndLight(before, zone);
      final (blue1, light1) = blueAndLight(after, zone);
      expect(blue1, greaterThan(blue0 * .85), reason: 'the ground stays blue ($blue0 → $blue1 blue pixels): no grey block');
      expect(light1, greaterThan(300), reason: 'white letters drawn');
      // No dark (black) new letters.
      var black = 0;
      for (var y = (zone.top * k).floor(); y < (zone.bottom * k).ceil(); y++) {
        for (var x = (zone.left * k).floor(); x < (zone.right * k).ceil(); x++) {
          final p = after.getPixel(x, y);
          if (lum(p) < 60 && (p.b - p.r).abs() < 30) black++;
        }
      }
      expect(black, lessThan(20), reason: 'no black letters');
    });
  }
}
