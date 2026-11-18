import 'dart:typed_data';
import 'dart:ui';

import 'package:pdfrx/pdfrx.dart';

import '../errors/pdf_nova_failure.dart';
import 'pdf_ops.dart';

/// Rects are in *view points* (displayed page, top-left origin).
typedef RedactionMap = Map<int, List<Rect>>;

/// Every occurrence of [term] (case-insensitive) as view-point rects, one per text line fragment.
Future<RedactionMap> findTermRects(PdfDocument doc, String term) async {
  final out = <int, List<Rect>>{};
  if (term.trim().isEmpty) return out;
  for (final (i, page) in doc.pages.indexed) {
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

/// Every piece of personal data found in the text layer, as view-point rects. A span claimed by one kind (e.g. a
/// card number) isn't reported again as another (a phone number). Scanned pages need OCR first.
Future<List<PiiMatch>> findPii(PdfDocument doc) async {
  final out = <PiiMatch>[];
  for (final (i, page) in doc.pages.indexed) {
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

/// Redacted pages must carry no extractable text, and no [mustNotContain] term may survive anywhere.
Future<void> verifyRedaction(Uint8List pdf, List<int> redactedPages, List<String> mustNotContain) async {
  final d = await PdfDocument.openData(pdf);
  try {
    for (final (i, page) in d.pages.indexed) {
      final text = (await pageText(page)).toLowerCase();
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
