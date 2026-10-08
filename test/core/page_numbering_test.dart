// Round 9 #7 / #8: PDF NOVA's page numbers are written in their own layer with the settings stored in the PDF, found
// again, taken out and replaced — never stacked — and numbers another app drew are recognised but left alone.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/pdf/page_numbering.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdfrx/pdfrx.dart';

import '../e2e/e2e_helpers.dart';

/// Every page's PDF NOVA labels ("N-n"), in reading order.
Future<List<List<String>>> labels(List<int> pdf) async => [for (final t in await texts(pdf)) RegExp(r'N-\d+').allMatches(t).map((m) => m[0]!).toList()];

void main() {
  late Fonts fonts;
  late String report;
  const a4w = 595.28, a4h = 841.89;
  setUpAll(() async {
    await initEngines('numbering');
    fonts = fontsFromFiles();
    report = save('report.pdf', await reportPdf(pages: 3));
  });
  tearDownAll(disposeEngines);

  DesignSpec spec({MarkPosition position = MarkPosition.bottomCenter, int start = 1, String? settings}) => DesignSpec(
    kind: DesignKind.pageNumbers,
    numberFormat: NumberFormatKind.custom,
    customPattern: 'N-{n}',
    position: position,
    startNumber: start,
    fontSize: 11,
    color: 0xFF000000,
    opacity: 1,
    numberingSettings: settings,
  );

  test('numbered once: found with its settings; renumbered: the old numbers are gone, one new number per page', () async {
    expect(await scanNumbering(report), (ours: false, settings: null), reason: 'a document PDF NOVA never numbered');
    expect(await stripNumbering(report), isNull);

    final first = save('numbered.pdf', await applyDesign(File(report).readAsBytesSync(), fonts, spec(settings: '{"position":"bottomCenter"}')));
    expect(await labels(File(first).readAsBytesSync()), [
      ['N-1'],
      ['N-2'],
      ['N-3'],
    ]);
    expect(await scanNumbering(first), (ours: true, settings: '{"position":"bottomCenter"}'));

    // Apply again (top right, from 5): the tool strips the old layer first, then draws the new one.
    final base = (await stripNumbering(first))!;
    final stripped = await texts(base);
    expect(stripped.every((t) => !t.contains('N-')), isTrue, reason: 'old numbers removed');
    for (var i = 1; i <= 3; i++) {
      expect(stripped[i - 1], contains('MARKER$i'), reason: 'the page itself untouched');
    }
    final again = await applyDesign(base, fonts, spec(position: MarkPosition.topRight, start: 5, settings: '{"position":"topRight"}'));
    expect(await labels(again), [
      ['N-5'],
      ['N-6'],
      ['N-7'],
    ], reason: 'exactly one number per page, the new values');
    final r = (await wordRect(again, 'N-6', page: 1))!;
    expect(r.right, greaterThan(a4w - 80), reason: 'top right: $r');
    expect(r.top, lessThan(80));
    final path = save('renumbered.pdf', again);
    expect(await scanNumbering(path), (ours: true, settings: '{"position":"topRight"}'), reason: 'the new settings replace the old');
  });

  test('without stored settings (another app dropped them) the layer still identifies the numbers: no duplicate', () async {
    final bare = save('bare.pdf', await applyDesign(File(report).readAsBytesSync(), fonts, spec()));
    expect(await scanNumbering(bare), (ours: true, settings: null));
    final once = await applyDesign((await stripNumbering(bare))!, fonts, spec(start: 2));
    final twice = await applyDesign((await stripNumbering(save('once.pdf', once)))!, fonts, spec(start: 3));
    expect(await labels(twice), [
      ['N-3'],
      ['N-4'],
      ['N-5'],
    ]);
    expect((await wordRect(twice, 'N-4', page: 1))!.bottom, greaterThan(a4h - 60), reason: 'bottom centre');
  });

  test('numbers another app drew are recognised (a hint only); plain pages are not', () async {
    Future<bool> check(Uint8List pdf) async {
      final d = await PdfDocument.openData(pdf);
      try {
        return await looksNumbered(d);
      } finally {
        await d.dispose();
      }
    }

    expect(await check(File(report).readAsBytesSync()), isTrue, reason: '"Page N" footers');
    final plain = pw.Document();
    for (var i = 1; i <= 3; i++) {
      plain.addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('Chapter $i, figure 12 shows 2026 results')));
    }
    expect(await check(await plain.save()), isFalse);
    final corner = pw.Document();
    for (var i = 1; i <= 2; i++) {
      corner.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.Column(
            children: [
              pw.Text('Body'),
              pw.Spacer(),
              pw.Align(alignment: pw.Alignment.bottomRight, child: pw.Text('${i + 9}')),
            ],
          ),
        ),
      );
    }
    expect(await check(await corner.save()), isTrue, reason: 'numbers 10, 11 counting with the pages');
  });
}
