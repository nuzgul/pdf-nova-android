import 'dart:ffi' as ffi;
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:pdfium_dart/pdfium_dart.dart' as pd;
import 'package:pdfrx/pdfrx.dart';

import 'pdfium_edit.dart';
import 'sf_ops.dart' show numbersInfoKey, numbersLayerName;

// Finding and removing PDF NOVA's page numbers ([numbersLayerName]) with PDFium; applyDesign writes them.

/// What [scanNumbering] found: PDF NOVA numbering ([ours]: drawn on one of the scanned pages, or its settings stored)
/// and the [settings] JSON stored with it (null when another app dropped the entry; the layer still identifies it).
typedef NumberingScan = ({bool ours, String? settings});

/// Looks for PDF NOVA numbering: the stored settings and the numbers layer on the first [maxPages] pages.
Future<NumberingScan> scanNumbering(String path, {String? password, int maxPages = 12}) => pdfiumRead(path, _scanner(Pdfrx.pdfiumModulePath, maxPages), password: password);

/// [path] without PDF NOVA's page numbers (every page; nothing else changes), or null when it has none.
Future<Uint8List?> stripNumbering(String path, {String? password}) async {
  final scan = await scanNumbering(path, password: password, maxPages: 1 << 30);
  if (!scan.ours) return null;
  final r = await pdfiumEditResult(path, _stripper(Pdfrx.pdfiumModulePath), password: password);
  return r.result == 0 ? null : r.pdf;
}

// The worker closures are built here so they capture plain values only (they run on PDFium's isolate).
NumberingScan Function(PdfiumEditor) _scanner(String? module, int maxPages) => (e) {
  final lib = pd.getPdfium(modulePath: module);
  final settings = _infoText(lib, e.doc, numbersInfoKey);
  final n = lib.FPDF_GetPageCount(e.doc);
  var drawn = false;
  for (var i = 0; i < n && i < maxPages && !drawn; i++) {
    drawn = e.withPage(i, (p) => _ours(lib, p).isNotEmpty);
  }
  return (ours: drawn || settings != null, settings: settings);
};

int Function(PdfiumEditor) _stripper(String? module) => (e) {
  final lib = pd.getPdfium(modulePath: module);
  var removed = 0;
  for (var i = 0; i < lib.FPDF_GetPageCount(e.doc); i++) {
    removed += e.withPage(i, (p) {
      final found = _ours(lib, p);
      for (final k in found.reversed) {
        p.removeObject(k); // marks the page for regeneration
      }
      return found.length;
    });
  }
  return removed;
};

/// Indexes of the objects of [p] inside the numbers layer: an /OC marked-content sequence whose optional content group
/// is named [numbersLayerName].
List<int> _ours(pd.PDFium lib, PdfiumPage p) => using((a) {
  final key = 'Name'.toNativeUtf8(allocator: a).cast<ffi.Char>();
  final buf = a<ffi.UnsignedShort>(64), len = a<ffi.UnsignedLong>();
  final out = <int>[];
  for (var i = 0; i < p.objectCount; i++) {
    final obj = lib.FPDFPage_GetObject(p.handle, i);
    for (var m = 0; m < lib.FPDFPageObj_CountMarks(obj); m++) {
      final mark = lib.FPDFPageObj_GetMark(obj, m);
      if (lib.FPDFPageObjMark_GetParamStringValue(mark, key, buf, 128, len) != 0 && len.value <= 128 && _utf16(buf, len.value) == numbersLayerName) {
        out.add(i);
        break;
      }
    }
  }
  return out;
});

/// The document-information entry [tag] (null when absent or empty).
String? _infoText(pd.PDFium lib, pd.FPDF_DOCUMENT doc, String tag) => using((a) {
  final t = tag.toNativeUtf8(allocator: a).cast<ffi.Char>();
  final size = lib.FPDF_GetMetaText(doc, t, ffi.nullptr, 0);
  if (size <= 2) return null;
  final buf = a<ffi.UnsignedShort>(size ~/ 2);
  lib.FPDF_GetMetaText(doc, t, buf.cast(), size);
  return _utf16(buf, size);
});

/// UTF-16LE [bytes] (with PDFium's terminating NUL) as a string.
String _utf16(ffi.Pointer<ffi.UnsignedShort> buf, int bytes) => bytes < 2 ? '' : String.fromCharCodes(buf.cast<ffi.Uint16>().asTypedList(bytes ~/ 2 - 1));

/// Whether [doc] seems to carry page numbers of its own — not PDF NOVA's (owner, round 9 #8): on most of its first
/// pages (up to 5) a short number in the top or bottom 12 % of the page counts up with the pages. Only a hint for the
/// tool's notice: nothing is ever removed from such a document.
Future<bool> looksNumbered(PdfDocument doc) async {
  final pages = doc.pages.take(5).toList();
  final offsets = <int, int>{}; // number − page number → pages showing it
  final number = RegExp(r'(?<![\d.,:/])\d{1,4}(?![\d.,:%])'); // "3", "- 3 -", "Page 3", "3 / 9"; not 1.5, 12:30, 40 %
  for (final page in pages) {
    final p = await page.ensureLoaded(); // a viewer's document loads its pages progressively
    final t = await p.loadStructuredText();
    final found = <int>{};
    for (final f in t.fragments) {
      final r = f.bounds.toRect(page: p);
      if (r.center.dy > p.height * .12 && r.center.dy < p.height * .88) continue;
      if (f.text.trim().length > 24) continue; // a line of body text, not a page label
      for (final m in number.allMatches(f.text)) {
        found.add(int.parse(m[0]!) - p.pageNumber);
      }
    }
    for (final o in found) {
      offsets[o] = (offsets[o] ?? 0) + 1;
    }
  }
  final best = offsets.values.fold(0, (a, b) => a > b ? a : b);
  return best > 0 && best >= (pages.length == 1 ? 1 : (pages.length * .6).ceil().clamp(2, 5));
}
