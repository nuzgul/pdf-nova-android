import 'dart:ffi' as ffi;
import 'dart:typed_data';
import 'dart:ui';

import 'package:ffi/ffi.dart' show Arena, StringUtf8Pointer;
import 'package:pdfium_dart/pdfium_dart.dart' as pd;
import 'package:pdfrx/pdfrx.dart';

import '../errors/pdf_nova_failure.dart';
import 'pdf_ops.dart';
import 'pdfium_edit.dart' show PdfiumEditor, pdfiumReadOpen;

/// Rects are in *view points* (displayed page, top-left origin).
typedef RedactionMap = Map<int, List<Rect>>;

/// Every occurrence of [term] (case-insensitive) as view-point rects, one per text line fragment, plus the whole
/// rect of every annotation / form field whose text holds it (see [annotationTexts]): boxing it makes the page a
/// redacted one, which drops its annotations and burns the box over what they drew.
Future<RedactionMap> findTermRects(PdfDocument doc, String term) async {
  final out = <int, List<Rect>>{};
  if (term.trim().isEmpty) return out;
  final annots = await annotationTexts(doc);
  for (final (i, page) in doc.pages.indexed) {
    for (final a in annots[i]) {
      if (a.text.toLowerCase().contains(term.trim().toLowerCase())) out.putIfAbsent(i, () => []).add(a.rect.inflate(1.5));
    }
    final text = await page.loadStructuredText();
    final size = Size(page.width, page.height);
    await for (final m in text.allMatches(term.trim())) {
      for (final f in m.enumerateFragmentBoundingRects()) {
        out.putIfAbsent(i, () => []).add(f.bounds.toRect(page: page, scaledPageSize: size).inflate(1.5));
      }
    }
  }
  return out;
}

/// Personal data Redact can find on-device by pattern (no AI, no upload). Country-specific IDs other than the US
/// SSN aren't covered.
enum PiiKind { email, card, iban, ssn, phone }

typedef PiiMatch = ({PiiKind kind, int page, String text, List<Rect> rects});

final _pii = <PiiKind, RegExp>{
  PiiKind.email: RegExp(r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'),
  PiiKind.iban: RegExp(r'\b[A-Z]{2}\d{2}(?: ?[A-Z0-9]{4}){2,7}(?: ?[A-Z0-9]{1,3})?\b'),
  PiiKind.card: RegExp(r'(?<!\d)\d(?:[ -]?\d){12,18}(?!\d)'),
  PiiKind.ssn: RegExp(r'(?<!\d)\d{3}-\d{2}-\d{4}(?!\d)'),
  PiiKind.phone: RegExp(r'(?<![\w+])\+?\(?\d[\d ().-]{7,}\d(?!\d)'),
};

/// Whether [s] (as matched by the [kind] pattern) really looks like one: card numbers pass the Luhn check,
/// phone numbers have 9–15 digits.
bool piiValid(PiiKind kind, String s) {
  final digits = s.replaceAll(RegExp(r'\D'), '');
  return switch (kind) {
    PiiKind.card => digits.length >= 13 && digits.length <= 19 && _luhn(digits),
    PiiKind.phone => digits.length >= 9 && digits.length <= 15,
    _ => true,
  };
}

bool _luhn(String digits) {
  var sum = 0;
  for (var i = 0; i < digits.length; i++) {
    var d = digits.codeUnitAt(digits.length - 1 - i) - 48;
    if (i.isOdd) {
      d *= 2;
      if (d > 9) d -= 9;
    }
    sum += d;
  }
  return sum % 10 == 0;
}

/// Every piece of personal data found in the text layer, as view-point rects, and in annotations / form fields (the
/// annotation's whole rect). A span claimed by one kind (e.g. a card number) isn't reported again as another (a phone
/// number). Scanned pages need OCR first.
Future<List<PiiMatch>> findPii(PdfDocument doc) async {
  final out = <PiiMatch>[];
  final annots = await annotationTexts(doc);
  for (final (i, page) in doc.pages.indexed) {
    for (final a in annots[i]) {
      final taken = <(int, int)>[];
      for (final e in _pii.entries) {
        for (final m in e.value.allMatches(a.text)) {
          if (!piiValid(e.key, m[0]!) || taken.any((t) => m.start < t.$2 && t.$1 < m.end)) continue;
          taken.add((m.start, m.end));
          out.add((kind: e.key, page: i, text: m[0]!, rects: [a.rect.inflate(1.5)]));
        }
      }
    }
    final text = await page.loadStructuredText();
    final size = Size(page.width, page.height);
    final taken = <(int, int)>[];
    for (final e in _pii.entries) {
      await for (final m in text.allMatches(e.value)) {
        final s = text.fullText.substring(m.start, m.end);
        if (!piiValid(e.key, s) || taken.any((t) => m.start < t.$2 && t.$1 < m.end)) continue;
        taken.add((m.start, m.end));
        out.add((kind: e.key, page: i, text: s, rects: [for (final f in m.enumerateFragmentBoundingRects()) f.bounds.toRect(page: page, scaledPageSize: size).inflate(1.5)]));
      }
    }
  }
  return out;
}

/// True redaction: every page with a box is re-rendered to an image with the boxes burned in, and that
/// image replaces the page. The original page's text, vectors, images and annotations are not copied,
/// nor are document metadata, bookmarks or attachments. Other pages are copied unchanged.
/// The result is re-opened and verified before it is returned; failure throws
/// [FailureKind.redactionVerificationFailed] and nothing is saved.
/// [white]: the burned-in boxes are white instead of black; [color] (ARGB, alpha ignored) picks any other colour (the
/// content is removed either way).
Future<Uint8List> redactPdf(String path, RedactionMap boxes, {String? password, double dpi = 200, bool white = false, int? color, List<String> mustNotContain = const [], PageProgress? onProgress}) async {
  final pages = boxes.keys.where((k) => boxes[k]!.isNotEmpty).toList()..sort();
  if (pages.isEmpty) throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'no boxes');
  final src = await openForProcessing(path, password: password);
  PdfDocument? raster;
  try {
    final rasterPdf = await jpegPagesToPdf(pages.length, (n) async {
      final page = src.pages[pages[n]];
      final r = await renderPageBgra(page, dpi);
      // Boxes follow the pixels actually rendered (a very large page is rendered below [dpi]).
      final kx = r.width / page.width, ky = r.height / page.height;
      final black = [for (final b in boxes[pages[n]]!) (x: (b.left * kx).floor(), y: (b.top * ky).floor(), w: (b.width * kx).ceil() + 1, h: (b.height * ky).ceil() + 1)];
      return (jpeg: await encodeBgra(r.bgra, r.width, r.height, quality: 90, blackBoxes: black, boxColor: color != null ? color & 0xFFFFFF : (white ? 0xFFFFFF : 0x000000)), widthPt: page.width, heightPt: page.height);
    }, onProgress: onProgress);
    raster = await PdfDocument.openData(rasterPdf);
    final bytes = await assemblePdf([src, raster], [for (var i = 0; i < src.pages.length; i++) pages.contains(i) ? (source: 1, page: pages.indexOf(i), turns: 0) : (source: 0, page: i, turns: 0)]);
    await verifyRedaction(bytes, pages, mustNotContain);
    return bytes;
  } finally {
    await raster?.dispose();
    await src.dispose();
  }
}

/// Redacted pages must carry no extractable text, and no [mustNotContain] term may survive anywhere: not in the
/// text layer, not in an annotation or form field's text, not in what an annotation draws (pages are flattened in
/// this throwaway copy, so appearance streams join the text layer).
Future<void> verifyRedaction(Uint8List pdf, List<int> redactedPages, List<String> mustNotContain) async {
  final d = await PdfDocument.openData(pdf);
  try {
    final annots = await pdfiumReadOpen(d, _annotTextReader(Pdfrx.pdfiumModulePath, flatten: true));
    await d.reloadPages();
    for (final (i, page) in d.pages.indexed) {
      final text = [await pageText(page), for (final a in annots[i]) a.text].join('\n').toLowerCase();
      if (redactedPages.contains(i) && text.trim().isNotEmpty) {
        throw PdfNovaFailure(FailureKind.redactionVerificationFailed, detail: 'text on page ${i + 1}');
      }
      for (final t in mustNotContain) {
        if (t.trim().isNotEmpty && text.contains(t.trim().toLowerCase())) {
          throw PdfNovaFailure(FailureKind.redactionVerificationFailed, detail: 'term on page ${i + 1}');
        }
      }
    }
  } finally {
    await d.dispose();
  }
}

typedef AnnotText = ({String text, Rect rect});

/// Text that annotations and form fields carry outside the page's text layer, per page: each annotation's comment,
/// rich text, subject, author / field name and form value (inherited from its parent field too), with its view-point
/// rect. A text-layer search never sees it, yet it is in the file (and FreeText / fields draw it on the page).
Future<List<List<AnnotText>>> annotationTexts(PdfDocument doc) => pdfiumReadOpen(doc, _annotTextReader(Pdfrx.pdfiumModulePath));

/// Built here so the worker closure captures only the module path (PDFium runs on pdfrx's worker isolate).
/// [flatten]: then bake each page's annotations into its content (verification copies only).
List<List<AnnotText>> Function(PdfiumEditor) _annotTextReader(String? module, {bool flatten = false}) => (e) {
  final lib = pd.getPdfium(modulePath: module);
  final arena = Arena();
  // A form environment like pdfrx's own (no callbacks): it resolves a widget's value through its parent fields.
  final info = arena<pd.FPDF_FORMFILLINFO>()..ref.version = 1;
  final form = lib.FPDFDOC_InitFormFillEnvironment(e.doc, info);
  String wide(int Function(ffi.Pointer<ffi.UnsignedShort> buf, int len) get) {
    final n = get(ffi.nullptr, 0);
    if (n <= 2) return '';
    final buf = arena<ffi.UnsignedShort>(n ~/ 2);
    get(buf, n);
    return String.fromCharCodes(buf.cast<ffi.Uint16>().asTypedList(n ~/ 2 - 1));
  }

  final keys = [for (final k in const ['Contents', 'RC', 'Subj', 'T', 'V', 'DV']) k.toNativeUtf8(allocator: arena).cast<ffi.Char>()];
  final rect = arena<pd.FS_RECTF>();
  try {
    return [
      for (var i = 0; i < e.pageCount; i++)
        e.withPage(i, (p) {
          final out = <AnnotText>[];
          for (var k = 0; k < lib.FPDFPage_GetAnnotCount(p.handle); k++) {
            final a = lib.FPDFPage_GetAnnot(p.handle, k);
            if (a == ffi.nullptr) continue;
            try {
              final text = [
                for (final key in keys) wide((b, n) => lib.FPDFAnnot_GetStringValue(a, key, b, n)),
                if (form != ffi.nullptr) wide((b, n) => lib.FPDFAnnot_GetFormFieldValue(form, a, b, n)),
              ].where((s) => s.isNotEmpty).join('\n');
              if (text.isEmpty) continue;
              // No /Rect: a zero box still marks the page redacted, which drops the annotation.
              final r = lib.FPDFAnnot_GetRect(a, rect) != 0 ? p.rectToView(Rect.fromLTRB(rect.ref.left, rect.ref.top, rect.ref.right, rect.ref.bottom)) : Rect.zero;
              out.add((text: text, rect: r));
            } finally {
              lib.FPDFPage_CloseAnnot(a);
            }
          }
          if (flatten) lib.FPDFPage_Flatten(p.handle, pd.FLAT_NORMALDISPLAY);
          return out;
        }),
    ];
  } finally {
    if (form != ffi.nullptr) lib.FPDFDOC_ExitFormFillEnvironment(form);
    arena.releaseAll();
  }
};
