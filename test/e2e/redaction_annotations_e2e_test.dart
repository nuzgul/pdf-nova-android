// End-to-end: Redact must find and remove a term that lives OUTSIDE the page's text layer: a FreeText comment, a
// sticky-note comment, a form field value on the widget itself and one inherited from its parent field. Before
// 2026-11-18 the search and the verification only read the text layer, so these survived in the "redacted" file.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/pdf/redaction.dart';
import 'package:pdfrx/pdfrx.dart';

import 'e2e_helpers.dart';

void main() {
  late String src;
  setUpAll(() async {
    await initEngines('redact_annots');
    src = save('annots.pdf', _fixture());
  });
  tearDownAll(disposeEngines);

  // Where each term is: ALPHA page 1 text layer; BRAVO page 1 FreeText; CHARLIE page 2 text field /V; DELTA page 2
  // field value on the parent field (the widget is a kid); ECHO page 2 sticky note /Contents. Page 3 is untouched.
  const where = {'ALPHA': 0, 'BRAVO': 0, 'CHARLIE': 1, 'DELTA': 1, 'ECHO': 1};

  String everything(List<int> pdf) => '${latin1.decode(pdf, allowInvalid: true)}\n${allStreams(pdf)}'.toLowerCase();

  test('the fixture really carries every term (sanity)', () {
    final raw = everything(File(src).readAsBytesSync());
    for (final t in where.keys) {
      expect(raw, contains(t.toLowerCase()), reason: t);
    }
  });

  test('search finds every term, annotations and form values included, and redaction removes them all', () async {
    final d = await PdfDocument.openFile(src);
    final boxes = <int, List<Rect>>{};
    try {
      for (final MapEntry(key: t, value: page) in where.entries) {
        final found = await findTermRects(d, t);
        expect(found.keys, [page], reason: '$t is on page ${page + 1}');
        for (final e in found.entries) {
          (boxes[e.key] ??= []).addAll(e.value);
        }
      }
    } finally {
      await d.dispose();
    }
    final out = await redactPdf(src, boxes, mustNotContain: where.keys.toList(), dpi: 100);
    final raw = everything(out);
    for (final t in where.keys) {
      expect(raw, isNot(contains(t.toLowerCase())), reason: '$t is gone from the file bytes');
    }
    final t = await texts(out);
    expect(t.join(' ').toLowerCase(), isNot(contains('bravo')));
    expect(t[2], contains('Untouched'), reason: 'the page without a term keeps its text');
    // The FreeText was drawn on the page: its box is burned in black over it, not left readable in the picture.
    expect(await inkShare(out, const Rect.fromLTWH(72, 842 - 630, 228, 30).deflate(3), color: 0x000000, tol: 30), greaterThan(.9));
  });

  test('verification fails closed on a term left in a form value or a comment', () async {
    for (final t in ['CHARLIE', 'DELTA', 'ECHO', 'FOXTROT']) {
      await expectLater(
        redactPdf(
          src,
          {
            0: const [Rect.fromLTWH(72, 60, 300, 30)],
          },
          mustNotContain: [t],
          dpi: 72,
        ),
        throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.redactionVerificationFailed)),
        reason: '$t survives on page 2',
      );
    }
  });
}

/// A 3-page A4 PDF written by hand, so each term sits exactly where the test says (see `where`).
Uint8List _fixture() {
  String stream(String dict, String body) => '<< $dict /Length ${body.length} >>\nstream\n$body\nendstream';
  const font = '<< /Font << /F1 5 0 R /Helv 5 0 R >> >>';
  final objs = <int, String>{
    1: '<< /Type /Catalog /Pages 2 0 R /AcroForm << /Fields [9 0 R 14 0 R] /DA (/Helv 12 Tf 0 g) /DR $font >> >>',
    2: '<< /Type /Pages /Kids [3 0 R 4 0 R 17 0 R] /Count 3 >>',
    3: '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources $font /Contents 6 0 R /Annots [7 0 R] >>',
    4: '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources $font /Contents 10 0 R /Annots [9 0 R 15 0 R 11 0 R 19 0 R] >>',
    5: '<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>',
    6: stream('', 'BT /F1 14 Tf 72 760 Td (Public line ALPHA here) Tj ET'),
    7: '<< /Type /Annot /Subtype /FreeText /Rect [72 600 300 630] /P 3 0 R /F 4 /Contents (Note: BRAVO) /DA (/Helv 12 Tf 0 g) /AP << /N 12 0 R >> >>',
    9: '<< /Type /Annot /Subtype /Widget /FT /Tx /T (name) /V (CHARLIE) /Rect [72 700 300 724] /P 4 0 R /F 4 /DA (/Helv 12 Tf 0 g) /AP << /N 13 0 R >> >>',
    10: stream('', 'BT /F1 14 Tf 72 760 Td (Page two public text) Tj ET'),
    11: '<< /Type /Annot /Subtype /Text /Rect [400 700 420 720] /P 4 0 R /F 4 /Name /Comment /Contents (call ECHO) >>',
    12: stream('/Type /XObject /Subtype /Form /BBox [0 0 228 30] /Resources $font', 'BT /F1 12 Tf 2 10 Td (Note: BRAVO) Tj ET'),
    13: stream('/Type /XObject /Subtype /Form /BBox [0 0 228 24] /Resources $font', '/Tx BMC BT /Helv 12 Tf 2 6 Td (CHARLIE) Tj ET EMC'),
    14: '<< /FT /Tx /T (account) /V (DELTA) /DA (/Helv 12 Tf 0 g) /Kids [15 0 R] >>',
    15: '<< /Type /Annot /Subtype /Widget /Parent 14 0 R /Rect [72 500 300 524] /P 4 0 R /F 4 /AP << /N 16 0 R >> >>',
    16: stream('/Type /XObject /Subtype /Form /BBox [0 0 228 24] /Resources $font', '/Tx BMC BT /Helv 12 Tf 2 6 Td (DELTA) Tj ET EMC'),
    17: '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources $font /Contents 18 0 R >>',
    18: stream('', 'BT /F1 14 Tf 72 760 Td (Untouched page three) Tj ET'),
    // A stamp that only DRAWS its word (no /Contents): search can't see it, verification must (it flattens).
    19: '<< /Type /Annot /Subtype /Stamp /Rect [72 300 300 330] /P 4 0 R /F 4 /AP << /N 20 0 R >> >>',
    20: stream('/Type /XObject /Subtype /Form /BBox [0 0 228 30] /Resources $font', 'BT /F1 12 Tf 2 10 Td (FOXTROT) Tj ET'),
  };
  final b = StringBuffer('%PDF-1.7\n');
  final offsets = <int, int>{};
  final max = objs.keys.reduce((a, c) => a > c ? a : c);
  for (final MapEntry(key: n, value: body) in objs.entries) {
    offsets[n] = b.length;
    b.write('$n 0 obj\n$body\nendobj\n');
  }
  final xref = b.length;
  b.write('xref\n0 ${max + 1}\n0000000000 65535 f \n');
  for (var n = 1; n <= max; n++) {
    b.write(offsets.containsKey(n) ? '${offsets[n].toString().padLeft(10, '0')} 00000 n \n' : '0000000000 65535 f \n');
  }
  b.write('trailer\n<< /Size ${max + 1} /Root 1 0 R >>\nstartxref\n$xref\n%%EOF\n');
  return Uint8List.fromList(latin1.encode(b.toString()));
}
