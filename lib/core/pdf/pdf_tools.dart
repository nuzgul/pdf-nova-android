import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Rect, Size;

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';
import 'package:uuid/uuid.dart';

import '../errors/paperly_failure.dart';
import '../ocr/ocr_service.dart';
import '../ocr/searchable_pdf.dart';
import 'pdf_ops.dart';
import 'pdfium_edit.dart';
import 'sf_ops.dart';
import 'table_extract.dart';

// ---------------------------------------------------------------------------------------------------------------
// Insert pages

/// What to insert: blank pages the size of their neighbour, or pages of another PDF.
sealed class InsertItem {
  const InsertItem();
}

class InsertBlank extends InsertItem {
  const InsertBlank(this.count);
  final int count;
}

class InsertPdf extends InsertItem {
  const InsertPdf(this.path, {this.password, this.pages});
  final String path;
  final String? password;
  final List<int>? pages; // 1-based; null = all
}

/// A copy of [path] with [items] inserted after page [after] (0 = before the first page). Originals are only read.
Future<Uint8List> insertPages(String path, int after, List<InsertItem> items, {String? password}) async {
  final target = await openForProcessing(path, password: password);
  final sources = <PdfDocument>[];
  final out = await PdfDocument.createNew(sourceName: 'insert');
  try {
    final at = after.clamp(0, target.pages.length);
    final inserted = <PdfPage>[];
    for (final item in items) {
      switch (item) {
        case InsertBlank(:final count):
          if (count <= 0) continue;
          final like = target.pages[(at - 1).clamp(0, target.pages.length - 1)];
          final blank = await PdfDocument.openData(await blankPdf(like.width, like.height, count), sourceName: 'blank');
          sources.add(blank);
          inserted.addAll(blank.pages);
        case InsertPdf(:final path, :final password, :final pages):
          final src = await openForProcessing(path, password: password);
          sources.add(src);
          inserted.addAll(pages == null ? src.pages : [for (final n in pages) src.pages[n - 1]]);
      }
    }
    out.pages = [...target.pages.take(at), ...inserted, ...target.pages.skip(at)];
    return await out.encodePdf(removeSecurity: true);
  } finally {
    await out.dispose();
    await target.dispose();
    for (final s in sources) {
      await s.dispose();
    }
  }
}

/// [count] empty pages of [w]×[h] points.
Future<Uint8List> blankPdf(double w, double h, int count) {
  final d = pw.Document();
  for (var i = 0; i < count; i++) {
    d.addPage(pw.Page(pageFormat: PdfPageFormat(w, h), build: (_) => pw.SizedBox()));
  }
  return d.save();
}

// ---------------------------------------------------------------------------------------------------------------
// Blank pages

/// Pages (0-based) that are blank: no text, a light page, and almost no ink. Rendered small (40 DPI); a pixel is
/// ink when it is clearly darker than the paper, so scanner noise, specks and faint show-through don't count.
Future<List<int>> findBlankPages(String path, {String? password, PageProgress? onProgress}) async {
  final doc = await openForProcessing(path, password: password);
  try {
    final blank = <int>[];
    for (final (i, page) in doc.pages.indexed) {
      onProgress?.call(i, doc.pages.length);
      if ((await pageText(page)).trim().length > 2) continue;
      final r = await renderPageBgra(page, 40);
      if (await _blankInIsolate(r.bgra, r.width, r.height)) blank.add(i);
    }
    onProgress?.call(doc.pages.length, doc.pages.length);
    return blank;
  } finally {
    await doc.dispose();
  }
}

// Isolate entry points are top-level on purpose: a closure written inside a function that holds an open
// PdfDocument would capture it, and it can't be sent to an isolate.
Future<bool> _blankInIsolate(Uint8List bgra, int w, int h) => Isolate.run(() => isBlankBgra(bgra, w, h));

Future<Uint8List> _recolorInIsolate(Uint8List bgra, int w, int h, bool bw) => Isolate.run(() => _recolor(bgra, w, h, bw));

/// A processed scan page (JPEG) that is blank ([isBlankBgra] on a small copy): the back of a one-sided sheet.
Future<bool> isBlankJpeg(Uint8List jpeg) => Isolate.run(() {
  final im = img.decodeJpg(jpeg);
  if (im == null) return false;
  final small = img.copyResize(im, width: 200, interpolation: img.Interpolation.average).convert(numChannels: 4);
  return isBlankBgra(Uint8List.fromList(small.getBytes(order: img.ChannelOrder.bgra)), small.width, small.height);
});

/// Blank-page test on a small rendering (pure; unit tested): the paper (90th percentile) must be light and fewer
/// than 0.15 % of pixels may be ink (60 levels darker than the paper).
bool isBlankBgra(Uint8List bgra, int w, int h) {
  final n = w * h;
  if (n == 0) return true;
  final lum = Uint8List(n);
  final hist = List<int>.filled(256, 0);
  for (var i = 0; i < n; i++) {
    final v = (bgra[i * 4 + 2] * 299 + bgra[i * 4 + 1] * 587 + bgra[i * 4] * 114) ~/ 1000;
    lum[i] = v;
    hist[v]++;
  }
  var acc = 0, paper = 255;
  for (var v = 0; v < 256; v++) {
    acc += hist[v];
    if (acc >= n * .9) {
      paper = v;
      break;
    }
  }
  if (paper < 150) return false; // a dark or coloured page is content
  var ink = 0;
  for (final v in lum) {
    if (v < paper - 60) ink++;
  }
  return ink < n * .0015;
}

// ---------------------------------------------------------------------------------------------------------------
// Grayscale / black & white

/// Every page re-drawn in gray (or black & white for the smallest files) at [dpi]; the text layer is kept
/// invisible on top, so the result stays searchable and selectable.
Future<Uint8List> recolorPdf(
  String path, {
  required bool blackAndWhite,
  required Directory workDir,
  String? password,
  int dpi = 200,
  PageProgress? onProgress,
}) async {
  final doc = await openForProcessing(path, password: password);
  final layers = <PageOcr>[];
  Uint8List images;
  try {
    final n = doc.pages.length;
    images = await jpegPagesToPdf(n, (i) async {
      onProgress?.call(i, n);
      final page = doc.pages[i];
      final r = await renderPageBgra(page, dpi.toDouble());
      final jpeg = await _recolorInIsolate(r.bgra, r.width, r.height, blackAndWhite);
      final words = await _pageWords(page);
      if (words.isNotEmpty) layers.add(_layerOf(i, words));
      return (jpeg: jpeg, widthPt: page.width, heightPt: page.height);
    });
  } finally {
    await doc.dispose();
  }
  if (layers.isEmpty) return images;
  // Put the words back as an invisible layer (the same one searchable-PDF export uses).
  final tmp = File(p.join(workDir.path, 'recolor_${const Uuid().v4()}.pdf'));
  await tmp.writeAsBytes(images);
  try {
    return await applyTextLayer(tmp.path, layers);
  } finally {
    await tmp.delete();
  }
}

Uint8List _recolor(Uint8List bgra, int w, int h, bool bw) {
  final g = img.Image(width: w, height: h, numChannels: 1);
  final bytes = g.getBytes(order: img.ChannelOrder.red);
  final n = w * h;
  for (var i = 0; i < n; i++) {
    bytes[i] = (bgra[i * 4 + 2] * 299 + bgra[i * 4 + 1] * 587 + bgra[i * 4] * 114) ~/ 1000;
  }
  if (bw) {
    // Mean-based adaptive threshold (window ≈ 1/24 of the width): faint text survives, backgrounds go white.
    final integral = Uint32List((w + 1) * (h + 1));
    for (var y = 0; y < h; y++) {
      var row = 0;
      for (var x = 0; x < w; x++) {
        row += bytes[y * w + x];
        integral[(y + 1) * (w + 1) + x + 1] = integral[y * (w + 1) + x + 1] + row;
      }
    }
    final r = math.max(4, w ~/ 48);
    final out = Uint8List(n);
    for (var y = 0; y < h; y++) {
      final y0 = math.max(0, y - r), y1 = math.min(h - 1, y + r);
      for (var x = 0; x < w; x++) {
        final x0 = math.max(0, x - r), x1 = math.min(w - 1, x + r);
        final count = (x1 - x0 + 1) * (y1 - y0 + 1);
        final sum = integral[(y1 + 1) * (w + 1) + x1 + 1] - integral[y0 * (w + 1) + x1 + 1] - integral[(y1 + 1) * (w + 1) + x0] + integral[y0 * (w + 1) + x0];
        out[y * w + x] = bytes[y * w + x] * count < sum * .88 && bytes[y * w + x] < 200 ? 0 : 255;
      }
    }
    bytes.setAll(0, out);
  }
  // An ordinary RGB JPEG with equal channels (a one-channel JPEG from the image package isn't embedded reliably
  // by the PDF writer); the colour channels compress to almost nothing.
  return img.encodeJpg(g.convert(numChannels: 3), quality: bw ? 90 : 82);
}

Future<List<PositionedWord>> _pageWords(PdfPage page) async {
  final text = await page.loadStructuredText();
  final size = Size(page.width, page.height);
  return wordsFromChars(text.fullText, [for (final r in text.charRects) r.isEmpty ? Rect.zero : r.toRect(page: page, scaledPageSize: size)]);
}

/// Words (view points) as a text layer for [applyTextLayer].
PageOcr _layerOf(int page, List<PositionedWord> words) => PageOcr(
  page,
  OcrPage(
    [
      for (final w in words) OcrLine(w.text, w.box, [OcrWord(w.text, w.box)], rtl: isArabicText(w.text)),
    ],
    engine: 'text',
    language: '',
  ),
  1,
);

// ---------------------------------------------------------------------------------------------------------------
// Resize pages

enum PaperFormat {
  a4(595.28, 841.89),
  letter(612, 792),
  legal(612, 1008),
  a5(419.53, 595.28),
  a3(841.89, 1190.55);

  const PaperFormat(this.width, this.height);
  final double width, height;
}

/// Every page becomes [format] (orientation follows each page); content scaled to fit inside [marginPt], centred.
Future<Uint8List> resizePages(String path, PaperFormat format, {double marginPt = 0, String? password}) {
  final (w, h, m) = (format.width, format.height, marginPt);
  return pdfiumEdit(path, (e) {
    for (var i = 0; i < e.pageCount; i++) {
      e.withPage(i, (page) => page.fitInto(w, h, m));
    }
  }, password: password);
}

// ---------------------------------------------------------------------------------------------------------------
// Extract images

/// Every picture in the PDF at its own resolution: PNG when it has transparency, else JPEG. Identical pictures
/// (a logo on every page) are returned once.
Future<List<({Uint8List bytes, bool png, int page})>> extractImages(String path, {String? password}) async {
  final raw = await pdfiumRead(path, (e) {
    final out = <({int page, Uint8List bgra, int w, int h})>[];
    for (var i = 0; i < e.pageCount; i++) {
      for (final im in e.withPage(i, (page) => page.images())) {
        out.add((page: i, bgra: im.bgra, w: im.w, h: im.h));
      }
    }
    return out;
  }, password: password);
  return Isolate.run(() {
    final seen = <int>{};
    final out = <({Uint8List bytes, bool png, int page})>[];
    for (final r in raw) {
      final step = math.max(1, r.bgra.length ~/ 4096);
      final key = Object.hash(r.w, r.h, Object.hashAll([for (var i = 0; i < r.bgra.length; i += step) r.bgra[i]]));
      if (!seen.add(key)) continue;
      var alpha = false;
      for (var i = 3; i < r.bgra.length; i += 4) {
        if (r.bgra[i] < 255) {
          alpha = true;
          break;
        }
      }
      final im = img.Image.fromBytes(width: r.w, height: r.h, bytes: r.bgra.buffer, numChannels: 4, order: img.ChannelOrder.bgra);
      out.add((bytes: alpha ? img.encodePng(im) : img.encodeJpg(im, quality: 92), png: alpha, page: r.page));
    }
    return out;
  });
}

// ---------------------------------------------------------------------------------------------------------------
// Letterhead / background

/// Puts a letterhead *behind* the content: the first page of [letterheadPdf], or a picture ([imageBytes], PNG/JPEG),
/// on every page or only the first.
Future<Uint8List> addLetterhead(
  String path, {
  Uint8List? letterheadPdf,
  String? letterheadPassword,
  Uint8List? imageBytes,
  bool firstPageOnly = false,
  String? password,
}) async {
  ({Uint8List bgra, int w, int h})? picture;
  if (imageBytes != null) {
    picture = await Isolate.run(() {
      final im = img.decodeImage(imageBytes);
      if (im == null) throw const PaperlyFailure(FailureKind.unsupportedFile);
      final rgba = im.convert(numChannels: 4, format: img.Format.uint8);
      return (bgra: Uint8List.fromList(rgba.getBytes(order: img.ChannelOrder.bgra)), w: rgba.width, h: rgba.height);
    });
  }
  final pdf = letterheadPdf, pw0 = letterheadPassword, pic = picture, first = firstPageOnly;
  return pdfiumEdit(path, (e) {
    final template = pdf == null ? null : e.pageTemplate(pdf, password: pw0);
    if (pdf != null && template == null) throw const PaperlyFailure(FailureKind.corruptPdf, detail: 'letterhead');
    for (var i = 0; i < (first ? 1 : e.pageCount); i++) {
      e.withPage(i, (page) => template != null ? page.insertTemplateBehind(template) : page.insertImageBehind(pic!.bgra, pic.w, pic.h));
    }
  }, password: password);
}

// ---------------------------------------------------------------------------------------------------------------
// Find and replace

/// Where [find] occurs: in the page text (what a reader sees) and inside single text runs (what can be rewritten).
/// A match split across runs (styling or spacing changes mid-word) is found but can't be replaced safely.
Future<({int found, int replaceable, List<int> pages})> findMatches(String path, String find, {bool matchCase = true, String? password}) async {
  if (find.isEmpty) return (found: 0, replaceable: 0, pages: const <int>[]);
  final re = RegExp(RegExp.escape(find), caseSensitive: matchCase);
  final doc = await openForProcessing(path, password: password);
  var found = 0;
  final pages = <int>[];
  try {
    for (final (i, page) in doc.pages.indexed) {
      final n = re.allMatches(await pageText(page)).length;
      found += n;
      if (n > 0) pages.add(i);
    }
  } finally {
    await doc.dispose();
  }
  final pattern = re.pattern, cs = matchCase;
  final replaceable = await pdfiumRead(path, (e) {
    final r = RegExp(pattern, caseSensitive: cs);
    var count = 0;
    for (var i = 0; i < e.pageCount; i++) {
      count += e.withPage(i, (page) => page.textObjects().fold(0, (s, o) => s + r.allMatches(o.text).length));
    }
    return count;
  }, password: password);
  return (found: found, replaceable: replaceable, pages: pages);
}

/// Replaces [find] with [replace] in every text run that contains it, keeping each run's font, size and colour
/// (the editor's text replacement, including its font fallback).
Future<Uint8List> replaceText(String path, String find, String replace, {bool matchCase = true, String? password}) async {
  final pattern = RegExp.escape(find), cs = matchCase, with0 = replace;
  // Fallback fonts for runs whose own (subset) font lacks the new characters, as in the editor.
  final latin = (await rootBundle.load('assets/fonts/Inter-Regular.ttf')).buffer.asUint8List();
  final latinBold = (await rootBundle.load('assets/fonts/Inter-Bold.ttf')).buffer.asUint8List();
  final arabic = (await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf')).buffer.asUint8List();
  return pdfiumEdit(path, (e) {
    e
      ..latinFontBytes = latin
      ..latinBoldFontBytes = latinBold
      ..arabicFontBytes = arabic;
    final r = RegExp(pattern, caseSensitive: cs);
    for (var i = 0; i < e.pageCount; i++) {
      e.withPage(i, (page) {
        // A run whose font can't draw the new text is re-created (appended) in a fallback font; the old one is
        // removed afterwards, highest index first, so the indices stay valid (as in the editor).
        final old = <int>[];
        final objs = page.textObjects();
        for (final o in objs) {
          if (!r.hasMatch(o.text)) continue;
          final text = o.text.replaceAll(r, with0);
          final was = page.objectBounds(o.index);
          final appended = page.replaceText(o.index, text);
          if (appended) old.add(o.index);
          if (!_rtl.hasMatch(text)) {
            final now = page.objectBounds(appended ? page.objectCount - 1 : o.index);
            _closeUp(page, objs, was, now.right - was.right, o.effectiveSize, {o.index, ...old});
          }
        }
        for (final index in old.reversed) {
          page.removeObject(index);
        }
      });
    }
  }, password: password);
}

final _rtl = RegExp(r'[֐-ࣿיִ-﷿ﹰ-﻿]');

/// Text is placed at fixed positions, so a shorter or longer word would leave a gap or overlap the rest of the line:
/// the runs that follow the rewritten one on the same line move by its change in width ("Quarterly Report" →
/// "Annual Report"). It stops at a gap wider than a few spaces, so the next table column stays where it is.
// ponytail: assumes unrotated left-to-right lines; rotated text only gets the replacement, no close-up.
void _closeUp(PdfiumPage page, List<PdfTextObject> objs, Rect was, double dx, double size, Set<int> skip) {
  if (dx.abs() < .5) return;
  final line = [
    for (final o in objs)
      if (!skip.contains(o.index)) (o.index, page.objectBounds(o.index)),
  ].where((x) => (x.$2.center.dy - was.center.dy).abs() < was.height.abs() / 2 && x.$2.left >= was.right - 1).toList()
    ..sort((a, b) => a.$2.left.compareTo(b.$2.left));
  var edge = was.right;
  for (final (index, b) in line) {
    if (b.left - edge > size * 1.5) break;
    page.moveObject(index, dx, 0);
    edge = b.right;
  }
}

// ---------------------------------------------------------------------------------------------------------------
// PDF/A archive copy

/// PDF/A-2b copy of [path] (see [buildPdfA]): each page rendered at [dpi] with its words invisibly on top.
Future<Uint8List> archiveCopy(String path, {String? password, String title = '', int dpi = 200, PageProgress? onProgress}) async {
  final doc = await openForProcessing(path, password: password);
  final pages = <ArchivePage>[];
  try {
    for (final (i, page) in doc.pages.indexed) {
      onProgress?.call(i, doc.pages.length);
      final r = await renderPageBgra(page, dpi.toDouble());
      final jpeg = await encodeBgra(r.bgra, r.width, r.height, quality: 88);
      final words = await _pageWords(page);
      pages.add(ArchivePage(page.width, page.height, jpeg, [for (final w in words) (text: w.text, box: w.box)]));
    }
  } finally {
    await doc.dispose();
  }
  return buildPdfA(pages, await Fonts.load(), title: title);
}
