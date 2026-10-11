// Round 13 (owner): editing OCR text on a scan must keep the scanned page's look. Fixture: a French transfer form like
// the owner's screenshot (a bordered table, a ruled line, Times text in faded grey on tinted paper) rendered at 200 DPI,
// blurred, noised and saved as an image-only JPEG — no text layer. A fake OCR engine returns the true lines; the style
// comes from the pixels (recognizedLines). Every case is checked on the EXPORTED, reopened file: A move only (the
// moved letters are the scanned ones), B one word changed (ink colour, size, softness, grain), C an edit inside a table
// cell (borders kept), D search finds the new words, not the old ones. OCR13_CROPS=<dir> writes before / after crops.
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
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdfrx/pdfrx.dart';

import 'ocr_edit_fixture.dart' show FakeOcrEngine;

const _ink = 0xFF3A3A3A, _border = 0xFF202020, _paper = 0xFFF2EEE4;

Future<Uint8List> formPdf() {
  final times = pw.Font.times(), bold = pw.Font.timesBold();
  pw.TextStyle st(double size, {bool b = false}) => pw.TextStyle(font: b ? bold : times, fontSize: size, color: const PdfColor.fromInt(_ink));
  pw.Widget cell(List<pw.Widget> c) => pw.Padding(
    padding: const pw.EdgeInsets.fromLTRB(10, 8, 10, 8),
    child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: c),
  );
  final doc = pw.Document()
    ..addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Par le debit de notre compte indique ci-dessus, veuillez virer :', style: st(11)),
            pw.SizedBox(height: 14),
            pw.Table(
              border: pw.TableBorder.all(width: 1.2, color: const PdfColor.fromInt(_border)),
              children: [
                pw.TableRow(
                  children: [
                    cell([pw.Text('BENEFICIAIRE', style: st(12, b: true))]),
                    cell([pw.Text('BANQUE', style: st(12, b: true))]),
                  ],
                ),
                pw.TableRow(
                  children: [
                    cell([pw.Text('RECETTE DES FINANCES AL', style: st(12)), pw.SizedBox(height: 4), pw.Text('BOUHAIRA', style: st(13, b: true))]),
                    cell([pw.Text('STB AGENCE TUNIS', style: st(12))]),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 26),
            pw.Text('Objet du virement : Reglement facture 2026', style: st(12)),
            pw.SizedBox(height: 3),
            pw.Container(height: .9, color: const PdfColor.fromInt(_ink)),
          ],
        ),
      ),
    );
  return doc.save();
}

/// [pdf] as a scanner would give it: rendered at 200 DPI on tinted paper, slightly blurred, with grain, JPEG.
Future<Uint8List> scanOf(Uint8List pdf) async {
  final src = await PdfDocument.openData(pdf);
  try {
    final page = src.pages.first;
    final r = await renderPageBgra(page, 200);
    final im = img.Image.fromBytes(width: r.width, height: r.height, bytes: r.bgra.buffer, order: img.ChannelOrder.bgra, numChannels: 4);
    final blurred = img.gaussianBlur(im, radius: 1);
    final rnd = math.Random(3);
    for (final p in blurred) {
      final n = (rnd.nextDouble() + rnd.nextDouble() + rnd.nextDouble() - 1.5) * 12;
      p
        ..r = (p.r * ((_paper >> 16) & 255) / 255 + n).clamp(0, 255)
        ..g = (p.g * ((_paper >> 8) & 255) / 255 + n).clamp(0, 255)
        ..b = (p.b * (_paper & 255) / 255 + n).clamp(0, 255);
    }
    final jpg = img.encodeJpg(blurred, quality: 85);
    final out = pw.Document()
      ..addPage(
        pw.Page(
          pageFormat: PdfPageFormat(page.width, page.height),
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(pw.MemoryImage(jpg), fit: pw.BoxFit.fill),
        ),
      );
    return await out.save();
  } finally {
    await src.dispose();
  }
}

/// A page rendered at [k] px per point, as an image (RGB).
Future<img.Image> renderAt(Uint8List pdf, double k) async {
  final d = await PdfDocument.openData(pdf);
  try {
    final p = d.pages.first;
    final r = await p.render(fullWidth: p.width * k, fullHeight: p.height * k);
    final out = img.Image.fromBytes(width: r!.width, height: r.height, bytes: r.pixels.buffer, order: img.ChannelOrder.bgra, numChannels: 4);
    r.dispose();
    return out;
  } finally {
    await d.dispose();
  }
}

double lum(img.Pixel p) => .299 * p.r + .587 * p.g + .114 * p.b;

/// Pixels of [box] (view points) that are clearly ink.
List<img.Pixel> inkIn(img.Image im, Rect box, double k, {double below = 150}) => [
  for (var y = (box.top * k).floor(); y < (box.bottom * k).ceil(); y++)
    for (var x = (box.left * k).floor(); x < (box.right * k).ceil(); x++)
      if (lum(im.getPixel(x, y)) < below) im.getPixel(x, y),
];

/// Rows of [box] holding ink (the letters' height), in pixels.
int inkRows(img.Image im, Rect box, double k) {
  var rows = 0;
  for (var y = (box.top * k).floor(); y < (box.bottom * k).ceil(); y++) {
    var n = 0;
    for (var x = (box.left * k).floor(); x < (box.right * k).ceil(); x++) {
      if (lum(im.getPixel(x, y)) < 150) n++;
    }
    if (n >= 2) rows++;
  }
  return rows;
}

/// Standard deviation of the paper pixels of [box]: the scan's grain. A pixel counts when its whole 5 × 5
/// neighbourhood is paper (lum ≥ 180), so the soft edges of letters are not taken for grain.
double grain(img.Image im, Rect box, double k) {
  bool paper(int x, int y) {
    for (var dy = -2; dy <= 2; dy++) {
      for (var dx = -2; dx <= 2; dx++) {
        if (lum(im.getPixel(x + dx, y + dy)) < 180) return false;
      }
    }
    return true;
  }

  final v = [
    for (var y = (box.top * k).floor(); y < (box.bottom * k).ceil(); y++)
      for (var x = (box.left * k).floor(); x < (box.right * k).ceil(); x++)
        if (paper(x, y)) lum(im.getPixel(x, y)),
  ];
  final m = v.fold(0.0, (s, e) => s + e) / v.length;
  return math.sqrt(v.fold(0.0, (s, e) => s + (e - m) * (e - m)) / v.length);
}

void main() {
  late Directory tmp;
  late String scanPath;
  late Uint8List scanBytes;
  late RecognizedPage page;
  final cropDir = Platform.environment['OCR13_CROPS'];
  const k = 200 / 72;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    await PdfFontPack.ready();
    tmp = Directory.systemTemp.createTempSync('ocr13');
    final src = await formPdf();
    final srcPath = '${tmp.path}/form.pdf';
    File(srcPath).writeAsBytesSync(src);
    final lines = [for (final u in editableTextUnits(await readTextObjects(srcPath, 0), pageWidth: PdfPageFormat.a4.width)) (text: u.text.trim(), box: u.viewRect)];
    scanBytes = await scanOf(src);
    scanPath = '${tmp.path}/scan.pdf';
    File(scanPath).writeAsBytesSync(scanBytes);
    final fake = FakeOcrEngine(lines, dpi: 200, language: 'fr');
    page = (await recognizeForEdit(
      scanPath,
      const [0],
      service: OcrService(latin: fake, arabic: fake),
      language: OcrLanguage.fr,
      workDir: tmp,
      cache: EditableOcrCache(),
      dpi: 200,
    ))[0]!;
  });

  RecognizedLine line(String startsWith) => page.lines.firstWhere((l) => l.text.startsWith(startsWith), orElse: () => throw StateError('${page.lines.map((l) => l.text)}'));
  TextObjectEdit edit(RecognizedLine l, {String? text, Offset delta = Offset.zero}) =>
      TextObjectEdit(page: 0, index: -(l.order + 1), original: l.box, originalText: l.text, style: const SourceTextStyle(), ocr: l, text: text, delta: delta);

  Future<(img.Image before, img.Image after, Uint8List pdf)> export(String name, List<TextObjectEdit> edits, Rect crop) async {
    final pdf = await applyEdits(scanPath, edits);
    final out = '${tmp.path}/$name.pdf';
    File(out).writeAsBytesSync(pdf);
    final before = await renderAt(scanBytes, k), after = await renderAt(File(out).readAsBytesSync(), k);
    if (cropDir != null) {
      Directory(cropDir).createSync(recursive: true);
      img.Image c(img.Image im) => img.copyCrop(im, x: (crop.left * k).round(), y: (crop.top * k).round(), width: (crop.width * k).round(), height: (crop.height * k).round());
      File('$cropDir/${name}_before.png').writeAsBytesSync(img.encodePng(c(before)));
      File('$cropDir/${name}_after.png').writeAsBytesSync(img.encodePng(c(after)));
    }
    return (before, after, pdf);
  }

  test('the style is read from the pixels: serif, size from the x-height, faded ink, tinted paper', () {
    for (final x in page.lines) {
      // ignore: avoid_print
      print('OCR13 "${x.text}" size ${x.size.toStringAsFixed(2)} bold ${x.bold} serif ${x.serif} ink ${x.argb.toRadixString(16)} box ${x.box}');
    }
    final l = line('Objet');
    expect(l.serif, isTrue, reason: 'Times is told from its stroke contrast');
    expect(l.size, closeTo(12, 1.5));
    expect((l.argb >> 16) & 255, inInclusiveRange(0x20, 0x70), reason: 'faded grey ink, not pure black: ${l.argb.toRadixString(16)}');
    expect((l.paper >> 16) & 255, greaterThan(0xD8));
    // Capitals: the size is the cap height's, not stretched by a Q's tail nor shrunk to the bars of E / F / T.
    expect(line('BANQUE').size, closeTo(12, 1));
    expect(line('RECETTE').size, closeTo(12, 1));
    expect(line('BOUHAIRA').size, closeTo(13, 1));
    expect(line('RECETTE').bold, isFalse);
  });

  test('a patch is made on the scan\'s own pixel grid: rendered there, the page gives back the scan\'s pixels', () async {
    final (px, scan) = await pdfiumRead(
      scanPath,
      (e) => e.withPage(0, (p) {
        final s = p.placedImages().single;
        final kx = s.w / s.box.width, ky = s.h / s.box.height; // 1654 × 2340 px on 595.3 × 841.9 pt: not quite square
        return (p.renderView(Rect.fromLTWH(123 / kx, 457 / ky, 80 / kx, 40 / ky), kx, scaleY: ky, exact: true), s);
      }),
    );
    expect((px.w, px.h), (80, 40));
    var diff = 0;
    for (var y = 0; y < 40; y++) {
      for (var x = 0; x < 80; x++) {
        for (var c = 0; c < 3; c++) {
          diff += (px.bgra[(y * 80 + x) * 4 + c] - scan.bgra[((457 + y) * scan.w + 123 + x) * 4 + c]).abs();
        }
      }
    }
    expect(diff / (80 * 40 * 3), lessThan(.5), reason: 'a half-pixel shift or a resampling would blur every edge');
  });

  test('A: moving a line only moves its scanned letters — same pixels at the new place, paper where it was', () async {
    final l = line('BOUHAIRA');
    const d = Offset(24, 0);
    final (before, after, pdf) = await export('move', [edit(l, delta: d)], l.box.expandToInclude(l.box.shift(d)).inflate(14));
    // The moved letters are the scanned ones: pixel by pixel (lum) close to the originals.
    var diff = 0.0, n = 0;
    for (var y = (l.box.top * k).floor(); y < (l.box.bottom * k).ceil(); y++) {
      for (var x = (l.box.left * k).floor(); x < (l.box.right * k).ceil(); x++) {
        final a = lum(before.getPixel(x, y));
        if (a > 160) continue; // ink pixels of the original
        diff += (a - lum(after.getPixel(x + (d.dx * k).round(), y + (d.dy * k).round()))).abs();
        n++;
      }
    }
    expect(n, greaterThan(100));
    expect(diff / n, lessThan(20), reason: 'mean |Δlum| over the moved ink ${(diff / n).toStringAsFixed(1)}');
    // The old place (the part the letters left) is paper again, with grain, not a flat patch.
    final vacated = Rect.fromLTRB(l.box.left, l.box.top, l.box.left + d.dx - 2, l.box.bottom);
    expect(inkIn(after, vacated, k), hasLength(lessThan(8)), reason: 'no ghost of the old letters');
    expect(grain(after, vacated, k), greaterThan(grain(before, line('RECETTE').box, k) * .4));
    // The search layer follows the line.
    final text = (await pdfiumRead('${tmp.path}/move.pdf', (e) => e.withPage(0, (p) => p.textObjects().map((o) => (o.text, p.rectToView(o.bounds))).toList())));
    final found = text.where((t) => t.$1.contains('BOUHAIRA')).toList();
    expect(found, hasLength(1));
    expect(found.single.$2.left, closeTo(l.box.left + d.dx, 2));
    expect(pdf, isNotEmpty);
  });

  test('B + D: one word changed — sampled faded ink, same letter height, scan softness and grain; search finds the new word only', () async {
    final l = line('Objet');
    final (before, after, pdf) = await export('word', [edit(l, text: l.text.replaceFirst('Reglement', 'Paiement'))], l.box.inflate(12));
    final inkB = inkIn(before, l.box, k), inkA = inkIn(after, l.box, k);
    double meanLum(List<img.Pixel> p) => p.fold(0.0, (s, e) => s + lum(e)) / p.length;
    expect(meanLum(inkA), closeTo(meanLum(inkB), 18), reason: 'ink as dark as the scan, not pure black');
    expect(inkRows(after, l.box, k), closeTo(inkRows(before, l.box, k), 3), reason: 'same letter height');
    expect(grain(after, l.box, k), greaterThan(grain(before, l.box, k) * .5), reason: 'the paper behind the new words keeps its grain');
    // The ruled line under the words is untouched.
    final ruleY = l.box.bottom + 4;
    var dark = 0;
    for (var x = (l.box.left * k).round(); x < (l.box.right * k).round(); x++) {
      for (var dy = -3; dy <= 3; dy++) {
        if (lum(after.getPixel(x, (ruleY * k).round() + dy)) < 150) {
          dark++;
          break;
        }
      }
    }
    expect(dark, greaterThan((l.box.width * k * .95).round()), reason: 'the rule under the line stays continuous');
    File('${tmp.path}/word_check.pdf').writeAsBytesSync(pdf);
    final words = await pdfiumRead('${tmp.path}/word_check.pdf', (e) => e.withPage(0, (p) => p.textObjects().map((o) => o.text).join(' ')));
    expect(words, contains('Paiement'));
    expect(words, isNot(contains('Reglement')));
  });

  test('C: an edit inside a table cell keeps every cell border', () async {
    final l = line('RECETTE');
    final (before, after, _) = await export('cell', [edit(l, text: 'RECETTE DES FINANCES ALGER')], l.box.inflate(16));
    // Each border pixel column / row near the line that was dark before is still dark.
    var lost = 0, borders = 0;
    final area = l.box.inflate(14);
    for (var y = (area.top * k).round(); y < (area.bottom * k).round(); y++) {
      for (var x = (area.left * k).round(); x < (area.right * k).round(); x++) {
        if (l.box.inflate(1).contains(Offset(x / k, y / k))) continue; // the line's own letters may change
        if (lum(before.getPixel(x, y)) < 120) {
          borders++;
          if (lum(after.getPixel(x, y)) > 150) lost++;
        }
      }
    }
    expect(borders, greaterThan(50), reason: 'the fixture has borders around the cell text');
    expect(lost / borders, lessThan(.02), reason: '$lost of $borders border pixels lost');
  });
}
