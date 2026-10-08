import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:pdfrx/pdfrx.dart';

import '../errors/pdf_nova_failure.dart';
import '../ocr/searchable_pdf.dart';
import '../pdf/pdf_ops.dart';
import '../pdf/pdfium_edit.dart';
import 'ooxml.dart';
import 'pdf_layout.dart';

typedef _RawText = (String text, Rect box, double size, bool bold, bool italic, String font, int argb, double charSpacing);
typedef _RawPage = ({List<_RawText> texts, List<({Rect box, Uint8List bgra, int w, int h})> images, List<LayoutShape> shapes});

/// Text objects (and pictures) of pages [from]..[to) of the open [pdf] (not reopened per batch). Top-level so the
/// PDFium closure captures only plain values.
Future<List<_RawPage>> _readPages(PdfDocument pdf, int from, int to, bool images) => pdfiumReadOpen(
  pdf,
  (e) => [
    for (var i = from; i < to; i++)
      e.withPage(
        i,
        (p) => (
          // Weight and slant: the font's traits, or its name when the descriptor's flags miss them.
          texts: [
            for (final o in p.textRuns())
              (
                o.text,
                p.rectToView(o.bounds),
                o.effectiveSize,
                o.traits.bold || styleFromName(o.fontName).bold,
                o.traits.italic || styleFromName(o.fontName).italic,
                officeFont(o.fontName, o.traits.family),
                o.argb,
                o.charSpacing,
              ),
          ],
          images: images ? p.placedImages() : const <({Rect box, Uint8List bgra, int w, int h})>[],
          shapes: images ? p.vectorShapes().shapes : const <LayoutShape>[],
        ),
      ),
  ],
);

void _stripAllText(PdfiumEditor e) {
  for (var i = 0; i < e.pageCount; i++) {
    e.withPage(i, (p) => p.removeAllText());
  }
}

/// A PDF's layout, page by page. Scanned pages are read with [ocr] (their words become plain text pieces).
class PdfLayout {
  const PdfLayout(this.pages, this.scanned, {this.header = const [], this.footer = const [], this.headerDistance = 24, this.footerDistance = 24});
  final List<LayoutPage> pages;
  final Set<int> scanned; // pages that are pictures of text
  final List<LayoutParagraph> header, footer;
  final double headerDistance, footerDistance;
}

/// [withImages]: read the pictures and shapes; [pagePictures]: a page with no readable text and no picture becomes a
/// picture of itself (off for PowerPoint, which draws every page itself).
Future<PdfLayout> readPdfLayout(File file, {String? password, ScanOcr? ocr, bool withImages = true, bool pagePictures = true, void Function(int done, int total)? onProgress}) async {
  final pdf = await openForProcessing(file.path, password: password);
  try {
    final n = pdf.pages.length;
    final raw = <_RawPage>[];
    for (var i = 0; i < n; i += 8) {
      raw.addAll(await _readPages(pdf, i, math.min(n, i + 8), withImages));
      onProgress?.call(math.min(n, i + 8), n);
    }
    final pieces = <List<TextPiece>>[
      for (final p in raw)
        [for (final (text, box, size, bold, italic, font, argb, cs) in p.texts) TextPiece(text, box, size: size, bold: bold, italic: italic, font: font, argb: argb, charSpacing: cs)],
    ];
    final scanned = {
      for (var i = 0; i < n; i++)
        if (lacksText(pieces[i].map((t) => t.text).join())) i,
    };
    if (ocr != null && scanned.isNotEmpty) {
      for (final po in await ocr(file.path, scanned.toList()..sort(), password: password, onProgress: onProgress)) {
        if (!po.ocr.isEmpty) pieces[po.pageIndex] = [for (final w in po.words) TextPiece('${w.text} ', w.box, size: math.max(6, w.box.height * .8))];
      }
    }
    final sizes = [for (final page in pdf.pages) (width: page.width, height: page.height)];
    // The layout runs page by page with a pause for the UI between pages: in one go, a 150-page text document
    // froze the UI isolate 283 ms on the host (round 8 #68).
    final grouped = <({double height, List<LayoutLine> lines})>[];
    for (var i = 0; i < n; i++) {
      grouped.add((height: sizes[i].height, lines: groupLines(pieces[i])));
      if (i % 8 == 7) await _letUiRun();
    }
    final running = runningKeys(grouped);
    final pages = <LayoutPage>[];
    for (var i = 0; i < n; i++) {
      await _letUiRun();
      final (:width, :height) = sizes[i];
      final hasText = pieces[i].isNotEmpty;
      final images = <LayoutImage>[];
      for (final im in raw[i].images.take(24)) {
        // A picture covering the whole page behind text is a background: it stays behind the text, in place.
        final background = hasText && im.box.width * im.box.height > width * height * .8;
        final png = await encodeBgra(im.bgra, im.w, im.h, png: true);
        images.add(LayoutImage(im.box, png, im.w, im.h, floating: background));
      }
      if (withImages && pagePictures && !hasText && images.isEmpty) {
        // Nothing readable: keep the page as a picture so the Word page isn't blank.
        final r = await renderPageBgra(pdf.pages[i], 150);
        images.add(LayoutImage(Rect.fromLTWH(0, 0, width, height), await encodeBgra(r.bgra, r.width, r.height, png: true), r.width, r.height));
      }
      pages.add(layoutPage(width, height, pieces[i], images: images, running: running, shapes: raw[i].shapes));
    }
    // Header/footer: the repeated lines as they appear on the first page that has them.
    final header = <LayoutParagraph>[], footer = <LayoutParagraph>[];
    var headerDistance = 24.0, footerDistance = 24.0;
    for (var i = 0; i < n && (header.isEmpty || footer.isEmpty); i++) {
      final lines = [
        for (final l in pages[i].lines)
          if (running.contains(runningKey(l, sizes[i].height))) l,
      ];
      final top = lines.where((l) => runningKey(l, sizes[i].height)!.startsWith('H')).toList();
      final bottom = lines.where((l) => runningKey(l, sizes[i].height)!.startsWith('F')).toList();
      if (header.isEmpty && top.isNotEmpty) {
        header.addAll([for (final l in top) runningParagraph(l, i + 1, n, sizes[i].width)]);
        headerDistance = top.first.box.top;
      }
      if (footer.isEmpty && bottom.isNotEmpty) {
        footer.addAll([for (final l in bottom) runningParagraph(l, i + 1, n, sizes[i].width)]);
        footerDistance = sizes[i].height - bottom.last.box.bottom;
      }
    }
    return PdfLayout(pages, scanned, header: header, footer: footer, headerDistance: headerDistance, footerDistance: footerDistance);
  } finally {
    await pdf.dispose();
  }
}

/// Lets the event loop draw a frame (and handle Cancel) between chunks of layout work.
Future<void> _letUiRun() => Future<void>.delayed(Duration.zero);

/// PDF → editable DOCX with the recovered layout.
Future<Uint8List> pdfToDocx(File file, {String? password, ScanOcr? ocr, void Function(int, int)? onProgress, String title = ''}) async {
  final layout = await readPdfLayout(file, password: password, ocr: ocr, onProgress: onProgress);
  if (layout.pages.every((p) => p.blocks.isEmpty)) throw const PdfNovaFailure(FailureKind.noTextFound);
  return _docxOffUi(layout, title);
}

// The OOXML packages are built in an isolate: on the UI isolate a 150-page Word file blocked it 648 ms in one go on
// the host (the progress froze at the end), several seconds on a phone (round 8 #68). Top-level so the closures
// capture only the layout, not the caller's OCR / progress callbacks.
Future<Uint8List> _docxOffUi(PdfLayout layout, String title) => Isolate.run(
  () => writeLayoutDocx(
    layout.pages,
    header: layout.header,
    footer: layout.footer,
    headerDistance: layout.headerDistance.clamp(9.0, 72.0),
    footerDistance: layout.footerDistance.clamp(9.0, 72.0),
    title: title,
  ),
);

/// [writeLayoutXlsx] off the UI isolate.
Future<Uint8List> writeLayoutXlsxOffUi(List<LayoutPage> pages) => Isolate.run(() => writeLayoutXlsx(pages));

Future<Uint8List> _pptxOffUi(List<PptxSlide> slides) => Isolate.run(() => writeLayoutPptx(slides));

/// PDF → PPTX: each page's graphics as the slide background (text removed from it), its rectangles, rules and
/// pictures as editable shapes over it, its text as editable boxes. Scanned pages are read with [ocr] (their text
/// in boxes over the picture); without it they stay pictures.
Future<Uint8List> pdfToPptx(File file, {String? password, ScanOcr? ocr, void Function(int, int)? onProgress}) async {
  final layout = await readPdfLayout(file, password: password, ocr: ocr, pagePictures: false, onProgress: onProgress);
  final stripped = await pdfiumEdit(file.path, _stripAllText, password: password, removeSecurity: true);
  final pdf = await PdfDocument.openData(stripped);
  try {
    final slides = <PptxSlide>[];
    for (final (i, page) in layout.pages.indexed) {
      final r = await renderPageBgra(pdf.pages[i], 144);
      slides.add(PptxSlide(page, await encodeBgra(r.bgra, r.width, r.height, quality: 85), scanned: layout.scanned.contains(i)));
      onProgress?.call(i + 1, layout.pages.length);
    }
    return await _pptxOffUi(slides);
  } finally {
    await pdf.dispose();
  }
}
