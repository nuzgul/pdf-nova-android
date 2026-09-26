import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import '../errors/paperly_failure.dart';

typedef PageProgress = void Function(int done, int total);

/// Opens a PDF for processing; maps password/corruption errors to typed failures.
Future<PdfDocument> openForProcessing(String path, {String? password}) async {
  try {
    return await PdfDocument.openFile(path, passwordProvider: password == null ? null : () => password, firstAttemptByEmptyPassword: password == null, useProgressiveLoading: false);
  } on PdfPasswordException {
    throw PaperlyFailure(password == null ? FailureKind.encryptedPdf : FailureKind.incorrectPassword);
  } catch (e) {
    throw PaperlyFailure(FailureKind.corruptPdf, detail: e.runtimeType.toString());
  }
}

/// Page reference for reorganisation: which source page (1-based) and how much to rotate it.
class PageSpec {
  const PageSpec(this.page, {this.quarterTurns = 0});
  final int page;
  final int quarterTurns; // clockwise, additive to the page's current rotation
}

PdfPage _rotate(PdfPage p, int quarterTurns) {
  final q = quarterTurns % 4;
  return q == 0 ? p : p.rotatedBy(PdfPageRotation.values[q]);
}

/// Merge whole documents in order. Originals are only read.
Future<Uint8List> mergePdfs(List<({String path, String? password})> inputs, {PageProgress? onProgress}) async {
  final sources = <PdfDocument>[];
  final out = await PdfDocument.createNew(sourceName: 'merge');
  try {
    var i = 0;
    for (final input in inputs) {
      final src = await openForProcessing(input.path, password: input.password);
      sources.add(src);
      out.pages = [...out.pages, ...src.pages];
      onProgress?.call(++i, inputs.length);
    }
    return await out.encodePdf(removeSecurity: true);
  } finally {
    await out.dispose();
    for (final s in sources) {
      await s.dispose();
    }
  }
}

/// New document from [specs] (reorder / rotate / delete = omit / duplicate = repeat).
Future<Uint8List> reorganizePdf(String path, List<PageSpec> specs, {String? password}) async {
  if (specs.isEmpty) throw const PaperlyFailure(FailureKind.processingFailed, detail: 'no pages');
  final src = await openForProcessing(path, password: password);
  final out = await PdfDocument.createNew(sourceName: 'reorganize');
  try {
    out.pages = [for (final s in specs) _rotate(src.pages[s.page - 1], s.quarterTurns)];
    return await out.encodePdf(removeSecurity: true);
  } finally {
    await out.dispose();
    await src.dispose();
  }
}

/// One output per group (split by ranges / every N / every page).
Future<List<Uint8List>> splitPdf(String path, List<List<int>> groups, {String? password, PageProgress? onProgress}) async {
  final src = await openForProcessing(path, password: password);
  try {
    final results = <Uint8List>[];
    for (final (i, g) in groups.indexed) {
      final out = await PdfDocument.createNew(sourceName: 'split_$i');
      try {
        out.pages = [for (final p in g) src.pages[p - 1]];
        results.add(await out.encodePdf(removeSecurity: true));
      } finally {
        await out.dispose();
      }
      onProgress?.call(i + 1, groups.length);
    }
    return results;
  } finally {
    await src.dispose();
  }
}

/// Re-save through PDFium: rebuilds xref/object streams, which repairs many damaged files.
Future<Uint8List> resavePdf(String path, {String? password, bool removeSecurity = false}) async {
  final src = await openForProcessing(path, password: password);
  try {
    // Assemble into a fresh document so the output doesn't carry the damaged structure over.
    final out = await PdfDocument.createNew(sourceName: 'resave');
    try {
      out.pages = src.pages;
      return await out.encodePdf(removeSecurity: removeSecurity);
    } finally {
      await out.dispose();
    }
  } finally {
    await src.dispose();
  }
}

/// Renders a page to raw BGRA at [dpi]. Caller disposes nothing; pixels are copied out.
Future<({Uint8List bgra, int width, int height})> renderPageBgra(PdfPage page, double dpi) async {
  final scale = dpi / 72;
  final w = (page.width * scale).round().clamp(1, 8000);
  final h = (page.height * scale).round().clamp(1, 8000);
  final image = await page.render(fullWidth: w.toDouble(), fullHeight: h.toDouble(), backgroundColor: 0xffffffff, annotationRenderingMode: PdfAnnotationRenderingMode.annotationAndForms);
  if (image == null) throw const PaperlyFailure(FailureKind.processingFailed, detail: 'render');
  try {
    return (bgra: Uint8List.fromList(image.pixels), width: image.width, height: image.height);
  } finally {
    image.dispose();
  }
}

/// BGRA → JPEG/PNG off the main isolate.
Future<Uint8List> encodeBgra(Uint8List bgra, int width, int height, {bool png = false, int quality = 85, List<({int x, int y, int w, int h})> blackBoxes = const []}) {
  return Isolate.run(() {
    final im = img.Image.fromBytes(width: width, height: height, bytes: bgra.buffer, order: img.ChannelOrder.bgra, numChannels: 4);
    for (final b in blackBoxes) {
      img.fillRect(im, x1: b.x, y1: b.y, x2: b.x + b.w, y2: b.y + b.h, color: img.ColorRgb8(0, 0, 0));
    }
    // A PNG keeps real transparency (a signature over text); everything else is flattened.
    var clear = false;
    if (png) {
      for (var i = 3; i < bgra.length && !clear; i += 4) {
        clear = bgra[i] < 255;
      }
    }
    if (clear) return img.encodePng(im, level: 6);
    final flat = im.convert(numChannels: 3);
    return png ? img.encodePng(flat, level: 6) : img.encodeJpg(flat, quality: quality);
  });
}

/// Builds a PDF where each page is a JPEG at the given page size (points).
/// Uses the pure-Dart `pdf` writer in a background isolate — importing pages from pdfrx's
/// createFromJpegData documents crashes PDFium (FPDF_ImportPagesByIndex null deref).
Future<Uint8List> jpegPagesToPdf(int count, Future<({Uint8List jpeg, double widthPt, double heightPt})> Function(int index) pageAt, {PageProgress? onProgress}) async {
  final pages = <({Uint8List jpeg, double widthPt, double heightPt})>[];
  for (var i = 0; i < count; i++) {
    pages.add(await pageAt(i));
    onProgress?.call(i + 1, count);
  }
  return Isolate.run(() async {
    final doc = pw.Document(compress: true);
    for (final pg in pages) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat(pg.widthPt, pg.heightPt),
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Image(pw.MemoryImage(pg.jpeg), fit: pw.BoxFit.fill),
        ),
      );
    }
    return doc.save();
  });
}

/// Full text of a page (for OCR checks, search verification, compare, AI context).
Future<String> pageText(PdfPage page) async => (await page.loadText())?.fullText ?? '';
