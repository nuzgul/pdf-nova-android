// Shared by the Editable OCR tests: an image-only "scan" made by rendering a text PDF to a bitmap and embedding it,
// and a fake OCR engine that returns the source PDF's own lines (true text, true boxes) for that scan.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf/pdf.dart' show PdfColor, PdfPageFormat;
import 'package:image/image.dart' as img;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

/// A line of the source page: its words in one style.
typedef SourceLine = ({String text, double size, bool bold, bool serif, int argb, bool arabic});

const sourceLines = <SourceLine>[
  (text: 'Quarterly Report', size: 22, bold: true, serif: false, argb: 0xFF1E3A8A, arabic: false),
  (text: 'The payment is due within thirty days.', size: 12, bold: false, serif: false, argb: 0xFF111111, arabic: false),
  (text: 'Please contact our accounting team.', size: 12, bold: false, serif: false, argb: 0xFF111111, arabic: false),
  (text: 'Signed in the presence of witnesses', size: 14, bold: false, serif: true, argb: 0xFF111111, arabic: false),
  (text: 'يرجى الاتصال بقسم المحاسبة', size: 18, bold: false, serif: false, argb: 0xFF111111, arabic: true),
];

/// The text PDF: [lines] down an A4 page, left-aligned at 60 pt (Arabic right-aligned).
Future<Uint8List> sourcePdf({List<SourceLine> lines = sourceLines, int pages = 1}) async {
  final naskh = pw.Font.ttf(File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytesSync().buffer.asByteData());
  final doc = pw.Document();
  for (var n = 0; n < pages; n++) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(60, 70, 60, 60),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            for (final l in lines)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 18),
                child: pw.Text(
                  l.text,
                  textDirection: l.arabic ? pw.TextDirection.rtl : pw.TextDirection.ltr,
                  textAlign: l.arabic ? pw.TextAlign.right : pw.TextAlign.left,
                  style: pw.TextStyle(
                    font: l.arabic ? naskh : (l.serif ? (l.bold ? pw.Font.timesBold() : pw.Font.times()) : (l.bold ? pw.Font.helveticaBold() : pw.Font.helvetica())),
                    fontSize: l.size,
                    color: PdfColor.fromInt(l.argb),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

/// Each line of [lines] as it sits on page [page] of [pdf]: text and view-point box (from PDFium's text layer).
Future<List<({String text, Rect box})>> sourceBoxes(Uint8List pdf, {List<SourceLine> lines = sourceLines, int page = 0}) async {
  final doc = await PdfDocument.openData(pdf);
  try {
    final p = doc.pages[page];
    final t = (await p.loadText())!;
    final out = <({String text, Rect box})>[];
    var from = 0;
    for (final l in lines) {
      final rects = <Rect>[];
      if (l.arabic) {
        // PDFium hands Arabic back in its own order and forms: take the characters of the Arabic line's row.
        for (var i = 0; i < t.charRects.length; i++) {
          final ch = t.fullText[i];
          if (isArabicText(ch) || RegExp('[0-9]').hasMatch(ch)) rects.add(t.charRects[i].toRect(page: p)); // its numbers too
        }
      } else {
        final at = t.fullText.indexOf(l.text, from);
        if (at < 0) throw StateError('"${l.text}" not in ${t.fullText}');
        from = at + l.text.length;
        for (var i = at; i < at + l.text.length; i++) {
          if (l.text[i - at] != ' ') rects.add(t.charRects[i].toRect(page: p));
        }
      }
      out.add((text: l.text, box: rects.reduce((a, b) => a.expandToInclude(b))));
    }
    return out;
  } finally {
    await doc.dispose();
  }
}

/// [pdf] rendered at [dpi] and embedded as one image per page: no text layer at all. [paper] tints the white paper
/// (multiplied in, so the ink stays dark), like a yellowed or grey scan.
Future<Uint8List> imageOnlyPdf(Uint8List pdf, {double dpi = 200, int paper = 0xFFFFFFFF}) async {
  final src = await PdfDocument.openData(pdf);
  final out = pw.Document();
  try {
    for (final page in src.pages) {
      final r = await renderPageBgra(page, dpi);
      if (paper != 0xFFFFFFFF) {
        final pr = (paper >> 16) & 0xFF, pg = (paper >> 8) & 0xFF, pb = paper & 0xFF;
        for (var o = 0; o < r.bgra.length; o += 4) {
          r.bgra[o] = r.bgra[o] * pb ~/ 255;
          r.bgra[o + 1] = r.bgra[o + 1] * pg ~/ 255;
          r.bgra[o + 2] = r.bgra[o + 2] * pr ~/ 255;
        }
      }
      final jpg = await encodeBgra(r.bgra, r.width, r.height, quality: 95);
      out.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(page.width, page.height),
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(pw.MemoryImage(jpg), fit: pw.BoxFit.fill),
        ),
      );
    }
  } finally {
    await src.dispose();
  }
  return out.save();
}

/// Fake OCR engine: whatever image it is given, it "reads" [lines] (view-point boxes) at [dpi] — the DPI the editor
/// renders the page at — one word per space-separated token. Word boxes as a real engine gives them: [words] when the
/// test knows them (view points), else the ink runs across the middle of the line box in the image, split at the
/// widest gaps (round 17: an edit redraws only the words it changes, so even splits would cut letters); boxes split
/// evenly only when the ink doesn't show the words. Counts its calls.
class FakeOcrEngine implements OcrEngine {
  FakeOcrEngine(this.lines, {this.dpi = 150, this.language = 'en', this.delay = Duration.zero, this.words = const {}, this.turns = const {}});
  final List<({String text, Rect box})> lines;
  final Map<String, List<Rect>> words;
  final Map<String, int> turns; // lines printed sideways (OcrLine.turns)
  final double dpi;
  final String language;
  Duration delay;
  int calls = 0;

  @override
  Future<OcrPage> recognize(String imagePath) async {
    calls++;
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    final k = dpi / 72;
    Rect px(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
    final image = File(imagePath).existsSync() ? img.decodeImage(File(imagePath).readAsBytesSync()) : null;
    // The words' ink runs across the middle of the line box: columns with ink (darker than halfway from the box's ink
    // to its paper, so a soft photocopy counts), split at the n - 1 widest gaps.
    List<Rect>? inkWords(Rect box, int n) {
      if (image == null) return null;
      final b = px(box);
      final x0 = b.left.floor().clamp(0, image.width - 1), x1 = b.right.ceil().clamp(x0 + 1, image.width);
      final y0 = (b.top + b.height * .3).floor().clamp(0, image.height - 1), y1 = (b.bottom - b.height * .3).ceil().clamp(y0 + 1, image.height);
      double lumAt(int x, int y) {
        final p = image.getPixel(x, y);
        return .299 * p.r + .587 * p.g + .114 * p.b;
      }

      final all = [
        for (var y = y0; y < y1; y++)
          for (var x = x0; x < x1; x++) lumAt(x, y),
      ]..sort();
      // Light letters on a dark ground (most of the band dark): ink is what is lighter.
      final lo = all[(all.length * .03).floor()], hi = all[(all.length * .97).floor()];
      final inverted = all[all.length ~/ 2] < (lo + hi) / 2;
      final thr = inverted ? (all[(all.length * .2).floor()] + hi) / 2 : (lo + all[(all.length * .8).floor()]) / 2;
      final ink = [
        for (var x = x0; x < x1; x++) [for (var y = y0; y < y1; y++) lumAt(x, y)].any((v) => inverted ? v > thr : v < thr),
      ];
      final runs = <(int, int)>[];
      for (var x = 0; x < ink.length; x++) {
        if (!ink[x]) continue;
        if (runs.isNotEmpty && runs.last.$2 == x) {
          runs.last = (runs.last.$1, x + 1);
        } else {
          runs.add((x, x + 1));
        }
      }
      if (runs.length < n) return null;
      final gaps = [for (var i = 1; i < runs.length; i++) (runs[i].$1 - runs[i - 1].$2, i)]..sort((a, c) => c.$1.compareTo(a.$1));
      if (n > 1 && runs.length > n && gaps[n - 2].$1 < gaps[n - 1].$1 + 2) return null; // no clear word gaps
      final cuts = ([for (final g in gaps.take(n - 1)) g.$2]..sort());
      final out = <Rect>[];
      var from = 0;
      for (final c in [...cuts, runs.length]) {
        out.add(Rect.fromLTRB((x0 + runs[from].$1) / k, box.top, (x0 + runs[c - 1].$2) / k, box.bottom));
        from = c;
      }
      return out;
    }

    return OcrPage(
      [
        for (final l in lines)
          () {
            final words = l.text.split(' ');
            final w = l.box.width / words.length;
            final boxes = this.words[l.text] ?? inkWords(l.box, words.length) ?? [for (var i = 0; i < words.length; i++) Rect.fromLTWH(l.box.left + i * w, l.box.top, w, l.box.height)];
            return OcrLine(
              l.text,
              px(l.box),
              [for (final (i, t) in words.indexed) OcrWord(t, px(boxes[i]))],
              rtl: isArabicText(l.text),
              confidence: .95,
              turns: turns[l.text] ?? 0,
            );
          }(),
      ],
      engine: 'fake',
      language: language,
    );
  }
}
