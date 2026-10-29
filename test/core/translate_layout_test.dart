// Round 20: "Preserve exact layout" — paragraphs read as Edit Text sees them, written back translated in place.
// Needs the host PDFium (build/native_assets/windows/pdfium.dll); skipped otherwise.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/ai/translate_layout.dart';
import 'package:pdfrx/pdfrx.dart';

const _para =
    'The supplier delivers the goods described in the schedule and invoices them every month. Payment is due within thirty days of the invoice date, by bank transfer to the account named on the invoice.';
const _paraFr =
    "Le fournisseur livre les marchandises décrites dans l'annexe et les facture chaque mois. Le paiement est dû dans les trente jours suivant la date de la facture, par virement bancaire sur le compte indiqué sur la facture.";

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  final skip = pdfium.existsSync() ? null : 'host PDFium not built';
  TestWidgetsFlutterBinding.ensureInitialized(); // rootBundle for the fallback fonts
  late Directory tmp;
  late String src;

  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    tmp = await Directory.systemTemp.createTemp('tlayout');
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Stack(
          children: [
            pw.Positioned(left: 60, top: 40, child: pw.Text('Annual report', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold))),
            pw.Positioned(left: 60, top: 100, child: pw.SizedBox(width: 300, child: pw.Text(_para, style: const pw.TextStyle(fontSize: 11)))),
            pw.Positioned(left: 60, top: 400, child: pw.Text('2026', style: const pw.TextStyle(fontSize: 11))),
            // A table's white header band right over a cell (build 5 on a phone): two blocks, not one paragraph.
            pw.Positioned(
              left: 60,
              top: 600,
              child: pw.Container(
                color: PdfColors.blue800,
                child: pw.Text('Fiscal year', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
              ),
            ),
            pw.Positioned(left: 64, top: 614, child: pw.Text('Quarter', style: const pw.TextStyle(fontSize: 11))),
            // A table column (build 6 on a phone: "North / South / East" became one "Nord-Sud-Est" on the first row).
            for (final (i, (name, n)) in const [('North', '1,200'), ('South', '980'), ('East', '1,430')].indexed) ...[
              pw.Positioned(left: 60, top: 660 + 16.0 * i, child: pw.Text(name, style: const pw.TextStyle(fontSize: 11))),
              pw.Positioned(left: 200, top: 660 + 16.0 * i, child: pw.Text(n, style: const pw.TextStyle(fontSize: 11))),
            ],
            // A line with a bold word inside: one sentence, translated as one.
            pw.Positioned(
              left: 60,
              top: 500,
              child: pw.RichText(
                text: pw.TextSpan(
                  style: const pw.TextStyle(fontSize: 11),
                  children: [
                    const pw.TextSpan(text: 'Please sign '),
                    pw.TextSpan(text: 'before', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    const pw.TextSpan(text: ' the end of the month.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    src = '${tmp.path}/src.pdf';
    File(src).writeAsBytesSync(await doc.save());
  });
  tearDownAll(() => tmp.delete(recursive: true));

  Future<List<(String, Rect)>> runs(String path) => pdfiumRead(path, (e) => e.withPage(0, (p) => [for (final r in p.textRuns()) (r.text, p.rectToView(r.bounds))]));

  test('blocks: the title alone, the paragraph as one text, numbers left as they are', () async {
    final read = await readLayoutBlocks(src, [0]);
    expect(read.textless, 0);
    expect(read.blocks.map((b) => b.text), ['Annual report', _para, 'Please sign before the end of the month.', 'Fiscal year', 'Quarter', 'North', 'South', 'East']);
    expect(read.blocks[2].look.bold, isNull, reason: 'the line is mostly regular: written regular');
    final para = read.blocks[1];
    expect(para.wrap, isTrue);
    expect(para.lines, greaterThanOrEqualTo(3)); // its own lines (plus the free room below)
    expect(para.width, closeTo(300, 12));
    expect(read.blocks[0].wrap, isFalse);
    expect(read.blocks[0].width, greaterThan(150)); // the title may grow to the right
  }, skip: skip);

  test('written back in place: translated words where the originals were, inside the page', () async {
    final read = await readLayoutBlocks(src, [0]);
    final out = await writeTranslatedLayout(src, read.blocks, ['Rapport annuel de la société', _paraFr, 'Veuillez signer avant la fin du mois.']);
    expect(out.written, 3);
    final path = '${tmp.path}/fr.pdf';
    File(path).writeAsBytesSync(out.pdf);
    final after = await runs(path);
    final all = after.map((r) => r.$1).join(' ');
    expect(all, allOf(contains('Rapport annuel'), contains('fournisseur'), contains('2026')));
    expect(all, isNot(anyOf(contains('Annual'), contains('supplier'), contains('Payment'), contains('before'), contains('Please'))));
    expect(all, contains('Veuillez signer avant la fin du mois.'));
    for (final (t, r) in after) {
      expect(r.right, lessThanOrEqualTo(PdfPageFormat.a4.width - 10), reason: '"$t" runs off the page');
    }
    // The paragraph starts where it did and stays in its column.
    final first = after.firstWhere((r) => r.$1.contains('fournisseur')).$2;
    expect(first.top, closeTo(100, 12));
    expect(first.left, closeTo(60, 3));
    final body = after.where((r) => r.$2.top > 90 && r.$2.top < 300).map((r) => r.$2);
    expect(body.map((r) => r.right).reduce((a, b) => a > b ? a : b), lessThanOrEqualTo(60 + 300 + 4));
    expect(after.firstWhere((r) => r.$1 == '2026').$2.top, closeTo(400, 6)); // what follows doesn't move
  }, skip: skip);

  test('into Arabic: written in an Arabic face, the paragraph hanging from its right edge', () async {
    final read = await readLayoutBlocks(src, [0]);
    final out = await writeTranslatedLayout(src, read.blocks.take(2).toList(), ['التقرير السنوي', 'يسلم المورد البضائع الموصوفة في الجدول ويصدر فواتيرها كل شهر. يستحق الدفع خلال ثلاثين يوما من تاريخ الفاتورة.'], rtl: true);
    expect(out.written, 2);
    final path = '${tmp.path}/ar.pdf';
    File(path).writeAsBytesSync(out.pdf);
    final after = await runs(path);
    final arabic = after.where((r) => RegExp('[؀-ۿﭐ-﷿ﹰ-﻿]').hasMatch(r.$1)).toList();
    expect(arabic, isNotEmpty);
    expect(after.map((r) => r.$1).join(' '), isNot(contains('supplier')));
    // Each line's right end (a line can be several runs) on the paragraph's first line's right edge.
    final ends = <int, double>{};
    for (final (_, r) in arabic.where((r) => r.$2.top > 90 && r.$2.top < 300)) {
      ends[r.top.round()] = math.max(ends[r.top.round()] ?? 0, r.right);
    }
    expect(ends.length, greaterThanOrEqualTo(2));
    expect(ends.values.reduce(math.max) - ends.values.reduce(math.min), lessThan(2));
    expect(ends.values.first, greaterThan(320));
  }, skip: skip);

  test('a much longer translation stays in its lines and room, made just small enough', () async {
    final read = await readLayoutBlocks(src, [0]);
    final para = read.blocks[1];
    final out = await writeTranslatedLayout(src, [para], ['$_paraFr $_paraFr']);
    expect(out.written, 1);
    final path = '${tmp.path}/long.pdf';
    File(path).writeAsBytesSync(out.pdf);
    final sizes = await pdfiumRead(path, (e) => e.withPage(0, (p) => [for (final r in p.textRuns()) if (r.text.contains('fournisseur') || r.text.contains('facture')) (p.rectToView(r.bounds), r.effectiveSize)]));
    expect(sizes, isNotEmpty);
    final lines = {for (final (r, _) in sizes) r.top.round()}.length;
    expect(lines, lessThanOrEqualTo(para.lines));
    for (final (r, size) in sizes) {
      expect(size, inInclusiveRange(11 * .72 - .05, 11 * .97), reason: 'smaller, not tiny');
      expect(r.right, lessThanOrEqualTo(60 + 300 + 4));
      expect(r.bottom, lessThan(400), reason: 'never over the text below');
    }
  }, skip: skip);

  test('a blank translation keeps the original text', () async {
    final read = await readLayoutBlocks(src, [0]);
    final out = await writeTranslatedLayout(src, read.blocks, ['', _paraFr]);
    expect(out.written, 1);
    final path = '${tmp.path}/half.pdf';
    File(path).writeAsBytesSync(out.pdf);
    expect((await runs(path)).map((r) => r.$1).join(' '), contains('Annual report'));
  }, skip: skip);

  test('fitScale: a paragraph shrinks only as far as it must, never under 72 %', () {
    expect(fitScale(800, 300, 3, wrap: true), 1.0); // 2.8 lines
    expect(fitScale(1000, 300, 3, wrap: true), closeTo(.865, .001)); // 900 / 1040
    expect(fitScale(3000, 300, 3, wrap: true), .72); // can't fit: smallest allowed
    expect(fitScale(200, 300, 1, wrap: false), 1.0);
    expect(fitScale(330, 300, 1, wrap: false), closeTo(.909, .001));
    expect(fitScale(900, 300, 1, wrap: false), .72);
  });
}
