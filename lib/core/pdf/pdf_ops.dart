import 'dart:convert' show latin1;
import 'dart:ffi' as ffi;
import 'dart:io' show Platform, RawZLibFilter;
import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:ffi/ffi.dart' show using;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:image/image.dart' as img;
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfium_dart/pdfium_dart.dart' as pd;
import 'package:pdfrx/pdfrx.dart';

import '../errors/pdf_nova_failure.dart';

typedef PageProgress = void Function(int done, int total);

/// A pdfrx password provider that answers [password] once. pdfrx asks again after a wrong password and only stops
/// when the provider returns null, so `() => password` retried a wrong password forever (an endless spinner on
/// Android, where PDFium reports FPDF_ERR_PASSWORD every time). Use a new one per open.
PdfPasswordProvider? passwordOnce(String? password) {
  if (password == null) return null;
  var asked = false;
  return () {
    if (asked) return null;
    asked = true;
    return password;
  };
}

/// Largest inflated size accepted for one Flate stream (other than an image's) of a PDF entering the library.
const maxPdfStreamBytes = 160 << 20;

/// Files up to this size are checked by [checkPdfStreams] (a decompression bomb is small by nature).
// ponytail: a bomb padded past 64 MB is not checked; stream the file through the scan if that ever matters.
const pdfStreamCheckMaxFile = 64 << 20;

/// Throws [FailureKind.corruptPdf] when a Flate-compressed stream of [bytes] inflates past [limit]. PDFium inflates a
/// page's content stream whole when it loads the page, so a few hundred KB crafted to inflate to gigabytes took
/// 390 MB+ (a phone kills the app: round 23 fuzz corpus, "deflate bomb"). Image streams are skipped: PDFium decodes
/// them only up to the image's own dimensions. Streams go through a native zlib filter and are counted, never kept.
void checkPdfStreams(Uint8List bytes, {int limit = maxPdfStreamBytes}) {
  const s = 0x73, t = 0x74, r = 0x72, e = 0x65, a = 0x61, m = 0x6d;
  bool streamAt(int i) => bytes[i] == s && bytes[i + 1] == t && bytes[i + 2] == r && bytes[i + 3] == e && bytes[i + 4] == a && bytes[i + 5] == m;
  final end = bytes.length - 7;
  for (var i = 3; i < end; i++) {
    if (!streamAt(i)) continue;
    if (bytes[i - 3] == 0x65 && bytes[i - 2] == 0x6e && bytes[i - 1] == 0x64) continue; // "endstream"
    var start = i + 6;
    if (bytes[start] == 0x0d) start++;
    if (bytes[start] != 0x0a) continue; // "stream" must end its line
    start++;
    final head = latin1.decode(bytes.sublist(i < 2048 ? 0 : i - 2048, i));
    final dict = head.substring(head.lastIndexOf(' obj') < 0 ? 0 : head.lastIndexOf(' obj'));
    // Attachments too (a large CSV or log attached to a valid PDF was refused as corrupt, audit 2026-11-21).
    if (!dict.contains('/FlateDecode') || dict.contains('/Image') || dict.contains('/EmbeddedFile')) continue;
    var stop = start;
    while (stop < end && !(streamAt(stop) && bytes[stop - 3] == 0x65 && bytes[stop - 2] == 0x6e && bytes[stop - 1] == 0x64)) {
      stop++;
    }
    final filter = RawZLibFilter.inflateFilter();
    var out = 0;
    try {
      for (var at = start; at < stop; at += 1 << 16) {
        filter.process(bytes, at, at + (1 << 16) > stop ? stop : at + (1 << 16));
        for (List<int>? o; (o = filter.processed(flush: false)) != null;) {
          out += o!.length;
          if (out > limit) throw const PdfNovaFailure(FailureKind.corruptPdf, detail: 'stream inflates past the limit');
        }
      }
    } on PdfNovaFailure {
      rethrow;
    } catch (_) {
      // Damaged data: PDFium copes with (or refuses) it on its own.
    }
    i = stop;
  }
}

/// Opens a PDF for processing; maps password/corruption errors to typed failures.
Future<PdfDocument> openForProcessing(String path, {String? password}) async {
  try {
    return await PdfDocument.openFile(path, passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null, useProgressiveLoading: false);
  } on PdfPasswordException {
    throw PdfNovaFailure(password == null ? FailureKind.encryptedPdf : FailureKind.incorrectPassword);
  } catch (e) {
    throw PdfNovaFailure(FailureKind.corruptPdf, detail: e.runtimeType.toString());
  }
}

/// Page reference for reorganisation: which source page (1-based) and how much to rotate it.
class PageSpec {
  const PageSpec(this.page, {this.quarterTurns = 0, this.source = 0}) : blank = null;

  /// An empty page of [blank] (width, height) points.
  const PageSpec.blank((double, double) this.blank, {this.quarterTurns = 0}) : page = 0, source = 0;
  final int page;
  final int quarterTurns; // clockwise, additive to the page's current rotation
  final int source; // 0 = the document itself, n = extra source n - 1 (Organize → Add files)
  final (double, double)? blank;
}

/// One page of the output: page [page] (0-based) of source [source], turned [turns] quarter turns clockwise more.
typedef AssembledPage = ({int source, int page, int turns});

/// A new PDF made of [pages] of the open [sources] (encryption removed). PDFium shares the fonts, pictures and other
/// resources between pages it imports in ONE call, while page-by-page imports (pdfrx `document.pages = [...]`) copy
/// them for every page: a 41 KB, 30-page file with one embedded font and a logo came out of Organize at 640 KB.
/// So every source is imported in a single call (its pages in output order, duplicates included), then the pages
/// are moved into the output order and turned.
Future<Uint8List> assemblePdf(List<PdfDocument> sources, List<AssembledPage> pages) async {
  if (pages.isEmpty) throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'no pages');
  final out = await PdfDocument.createNew(sourceName: 'assemble');
  try {
    final dest = await out.useNativeDocumentHandle((h) => h);
    final handles = [for (final s in sources) await s.useNativeDocumentHandle((h) => h)];
    final ok = await PdfrxEntryFunctions.instance.compute(_assembleOnWorker, (
      module: Pdfrx.pdfiumModulePath,
      dest: dest,
      sources: handles,
      pages: [for (final p in pages) (p.source, p.page, p.turns)],
    ));
    if (!ok) throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'page import');
    await out.reloadPages();
    return await out.encodePdf(removeSecurity: true);
  } finally {
    await out.dispose();
  }
}

bool _assembleOnWorker(({String? module, int dest, List<int> sources, List<(int, int, int)> pages}) m) {
  final lib = pd.getPdfium(modulePath: m.module);
  final dest = pd.FPDF_DOCUMENT.fromAddress(m.dest);
  return using((arena) {
    // 1. One import per source, appended at the end: order[j] = output index of the page now at j.
    final order = <int>[];
    final bySource = <int, List<int>>{};
    for (final (i, p) in m.pages.indexed) {
      (bySource[p.$1] ??= []).add(i);
    }
    for (final MapEntry(key: s, value: outs) in bySource.entries) {
      final idx = arena<ffi.Int>(outs.length);
      for (final (k, o) in outs.indexed) {
        idx[k] = m.pages[o].$2;
      }
      if (lib.FPDF_ImportPagesByIndex(dest, pd.FPDF_DOCUMENT.fromAddress(m.sources[s]), idx, outs.length, lib.FPDF_GetPageCount(dest)) == 0) return false;
      order.addAll(outs);
    }
    // 2. Move each page to its output index.
    final one = arena<ffi.Int>(1);
    for (var i = 0; i < order.length; i++) {
      final j = order.indexOf(i);
      if (j == i) continue;
      one.value = j;
      if (lib.FPDF_MovePages(dest, one, 1, i) == 0) return false;
      order.insert(i, order.removeAt(j));
    }
    // 3. Turn (additive to the page's own /Rotate).
    for (final (i, p) in m.pages.indexed) {
      if (p.$3 % 4 == 0) continue;
      final page = lib.FPDF_LoadPage(dest, i);
      if (page == ffi.nullptr) return false;
      lib.FPDFPage_SetRotation(page, (lib.FPDFPage_GetRotation(page) + p.$3) % 4);
      lib.FPDF_ClosePage(page);
    }
    return true;
  });
}

/// Merge whole documents in order. Originals are only read.
Future<Uint8List> mergePdfs(List<({String path, String? password})> inputs, {PageProgress? onProgress}) async {
  final sources = <PdfDocument>[];
  try {
    final pages = <AssembledPage>[];
    for (final (i, input) in inputs.indexed) {
      final src = await openForProcessing(input.path, password: input.password);
      sources.add(src);
      pages.addAll([for (var k = 0; k < src.pages.length; k++) (source: i, page: k, turns: 0)]);
      onProgress?.call(i + 1, inputs.length);
    }
    return await assemblePdf(sources, pages);
  } finally {
    for (final s in sources) {
      await s.dispose();
    }
  }
}

/// Blank page paper: plain, ruled lines or a 5 mm grid.
enum BlankStyle { plain, lined, grid }

/// [count] empty pages of [w]×[h] points.
Future<Uint8List> blankPdf(double w, double h, int count, {BlankStyle style = BlankStyle.plain}) {
  final d = pw.Document();
  for (var i = 0; i < count; i++) {
    d.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(w, h),
        margin: pw.EdgeInsets.zero,
        build: (_) => switch (style) {
          BlankStyle.plain => pw.SizedBox(),
          BlankStyle.lined => pw.GridPaper.collegeRuled(child: pw.SizedBox()),
          BlankStyle.grid => pw.GridPaper.millimeter(child: pw.SizedBox()),
        },
      ),
    );
  }
  return d.save();
}

/// New document from [specs] (reorder / rotate / delete = omit / duplicate = repeat), optionally with pages of
/// [extra] documents and blank pages mixed in. Originals are only read.
Future<Uint8List> reorganizePdf(String path, List<PageSpec> specs, {String? password, List<({String path, String? password})> extra = const []}) async {
  if (specs.isEmpty) throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'no pages');
  final docs = <PdfDocument>[];
  try {
    docs.add(await openForProcessing(path, password: password));
    for (final e in extra) {
      docs.add(await openForProcessing(e.path, password: e.password));
    }
    final pages = <AssembledPage>[];
    for (final s in specs) {
      if (s.blank case (final w, final h)) {
        docs.add(await PdfDocument.openData(await blankPdf(w, h, 1), sourceName: 'blank'));
        pages.add((source: docs.length - 1, page: 0, turns: s.quarterTurns));
      } else {
        pages.add((source: s.source, page: s.page - 1, turns: s.quarterTurns));
      }
    }
    return await assemblePdf(docs, pages);
  } finally {
    for (final d in docs) {
      await d.dispose();
    }
  }
}

/// One output per group (split by ranges / every N / every page).
Future<List<Uint8List>> splitPdf(String path, List<List<int>> groups, {String? password, PageProgress? onProgress}) async {
  final src = await openForProcessing(path, password: password);
  try {
    final results = <Uint8List>[];
    for (final (i, g) in groups.indexed) {
      results.add(await assemblePdf([src], [for (final p in g) (source: 0, page: p - 1, turns: 0)]));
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
    // Unlock: the opened file saved again without its security handler keeps its catalog (form fields, bookmarks,
    // attachments, layers); the page-only rebuild below dropped them (audit 2026-11-21).
    if (removeSecurity) return await src.encodePdf(removeSecurity: true);
    // Assemble into a fresh document so the output doesn't carry the damaged structure over (always unencrypted).
    return await assemblePdf([src], [for (var k = 0; k < src.pages.length; k++) (source: 0, page: k, turns: 0)]);
  } finally {
    await src.dispose();
  }
}

/// Renders a page to raw BGRA at [dpi]. Caller disposes nothing; pixels are copied out.
Future<({Uint8List bgra, int width, int height})> renderPageBgra(PdfPage page, double dpi) async {
  // One scale for both axes, capped so the longest side is ≤ 8000 px: clamping each side on its own squashed big
  // pages (A0 at 200 dpi) and put redaction boxes, which callers map with the page's scale, off the text.
  final longest = page.width > page.height ? page.width : page.height;
  final scale = longest * dpi / 72 > 8000 ? 8000 / longest : dpi / 72;
  final w = (page.width * scale).round().clamp(1, 8000);
  final h = (page.height * scale).round().clamp(1, 8000);
  final image = await page.render(fullWidth: w.toDouble(), fullHeight: h.toDouble(), backgroundColor: 0xffffffff, annotationRenderingMode: PdfAnnotationRenderingMode.annotationAndForms);
  if (image == null) throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'render');
  try {
    return (bgra: Uint8List.fromList(image.pixels), width: image.width, height: image.height);
  } finally {
    image.dispose();
  }
}

/// BGRA → JPEG/PNG off the main isolate. A JPEG is encoded by Android (libjpeg-turbo, ScanImages.encodeJpeg) when it
/// can be: the Dart encoder took 1.5 s for one 300 dpi page on the host and several on a phone — most of an OCR'd
/// page's time (round 23 baseline: ~10 s a page on the Redmi Note 13).
Future<Uint8List> encodeBgra(Uint8List bgra, int width, int height, {bool png = false, int quality = 85, List<({int x, int y, int w, int h})> blackBoxes = const [], int boxColor = 0x000000}) async {
  if (!png && blackBoxes.isEmpty) {
    final native = await encodeJpegNative(bgra, width, height, quality: quality);
    if (native != null) return native;
  }
  return Isolate.run(() {
    final im = img.Image.fromBytes(width: width, height: height, bytes: bgra.buffer, order: img.ChannelOrder.bgra, numChannels: 4);
    for (final b in blackBoxes) {
      img.fillRect(im, x1: b.x, y1: b.y, x2: b.x + b.w, y2: b.y + b.h, color: img.ColorRgb8(boxColor >> 16 & 0xFF, boxColor >> 8 & 0xFF, boxColor & 0xFF));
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

/// [bgra] (opaque; alpha ignored, as the Dart encoder does) as a JPEG encoded by Android; null off Android or when the
/// native encoder fails (the caller encodes in Dart).
Future<Uint8List?> encodeJpegNative(Uint8List bgra, int width, int height, {int quality = 85}) async {
  if (kIsWeb || !Platform.isAndroid) return null;
  try {
    return await const MethodChannel('pdfnova/intent').invokeMethod<Uint8List>('encodeJpeg', {'bgra': bgra, 'width': width, 'height': height, 'quality': quality});
  } on Object {
    return null;
  }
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

/// Where page [index]'s content is: the box around pixels clearly darker than the paper, as fractions of the
/// displayed page (top-left origin), ignoring a 1 % border (scanner edges); null for an empty page.
Future<Rect?> contentBoundsOf(String path, int index, {String? password}) async {
  final doc = await openForProcessing(path, password: password);
  try {
    final r = await renderPageBgra(doc.pages[index.clamp(0, doc.pages.length - 1)], 50);
    final (bgra, w, h) = (r.bgra, r.width, r.height);
    return await Isolate.run(() => contentBounds(bgra, w, h));
  } finally {
    await doc.dispose();
  }
}

/// See [contentBoundsOf] (pure; unit tested).
Rect? contentBounds(Uint8List bgra, int w, int h) {
  final bx = (w * .01).ceil(), by = (h * .01).ceil();
  var minX = w, minY = h, maxX = -1, maxY = -1;
  for (var y = by; y < h - by; y++) {
    for (var x = bx; x < w - bx; x++) {
      final i = (y * w + x) * 4;
      if ((bgra[i + 2] * 299 + bgra[i + 1] * 587 + bgra[i] * 114) ~/ 1000 < 170) {
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }
  }
  if (maxX < 0) return null;
  return Rect.fromLTRB(minX / w, minY / h, (maxX + 1) / w, (maxY + 1) / h);
}

/// Full text of a page (for OCR checks, search verification, compare, AI context).
Future<String> pageText(PdfPage page) async => (await page.loadText())?.fullText ?? '';
