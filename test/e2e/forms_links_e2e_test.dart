// End-to-end: Fill forms, Create form, Add links, Find & replace, Compare, Extract tables. Real input -> the engine call
// the screen makes -> file on disk -> reopened by PDFium (text, links) / Syncfusion (fields, annotations) /
// package:archive (XLSX) -> verified.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect, Size;

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/conversion/ooxml.dart' show Sheet, readXlsx, writeXlsx;
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show PageSpec, reorganizePdf;
import 'package:pdf_nova/core/pdf/pdf_tools.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/core/pdf/table_extract.dart';
import 'package:pdf_nova/core/pdf/text_diff.dart';
import 'package:pdf_nova/features/tables/tables_screen.dart' show csvBytes;
import 'package:pdfrx/pdfrx.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import 'e2e_helpers.dart';

void main() {
  late String report;
  setUpAll(() async {
    await initEngines('forms');
    report = save('report.pdf', await reportPdf(pages: 3));
  });
  tearDownAll(disposeEngines);

  test('fill forms: text, checkbox, radio, combo and multi-select list filled; values read back by Syncfusion and drawn by PDFium', () async {
    final form = save('form.pdf', formPdf());
    final fields = await readFormFields(File(form).readAsBytesSync());
    expect(fields.map((f) => f.kind), [FormFieldKind.text, FormFieldKind.checkbox, FormFieldKind.radio, FormFieldKind.combo, FormFieldKind.list]);
    final out = save(
      'filled.pdf',
      await fillFormFields(File(form).readAsBytesSync(), {
        0: 'Alice Example',
        1: true,
        2: 1,
        3: 1,
        4: [0, 2],
      }),
    );
    final bytes = File(out).readAsBytesSync();
    final back = await readFormFields(bytes);
    expect(back[0].text, 'Alice Example');
    expect(back[1].checked, isTrue);
    expect(back[2].selected, [1]);
    expect(back[3].options[back[3].selected.single], 'Tunisia');
    expect(back[4].selected, [0, 2]);
    // The appearance streams were regenerated: PDFium (another engine) draws the typed name inside the field.
    expect(await inkShare(bytes, const Rect.fromLTWH(42, 82, 200, 18), dark: 150), greaterThan(.02));
    // Flatten on save: the value becomes page text, no field remains.
    final flat = await fillFormFields(File(form).readAsBytesSync(), {0: 'Bob Flat'}, flatten: true);
    expect(await readFormFields(flat), isEmpty);
    expect((await texts(flat)).single, contains('Bob Flat'));
  });

  test('create form: text, multi-line, checkbox, dropdown and signature fields where drawn; then filled like any form', () async {
    final out = save(
      'created.pdf',
      await addFormFields(File(report).readAsBytesSync(), const [
        NewField(0, Rect.fromLTWH(56, 700, 200, 20), NewFieldKind.text, 'name'),
        NewField(0, Rect.fromLTWH(56, 730, 300, 50), NewFieldKind.multiline, 'notes'),
        NewField(1, Rect.fromLTWH(56, 700, 14, 14), NewFieldKind.checkbox, 'ok'),
        NewField(1, Rect.fromLTWH(100, 700, 120, 20), NewFieldKind.dropdown, 'size', options: ['S', 'M', 'L']),
        NewField(2, Rect.fromLTWH(300, 700, 200, 50), NewFieldKind.signature, 'sign_here'),
      ]),
    );
    final bytes = File(out).readAsBytesSync();
    final d = sf.PdfDocument(inputBytes: bytes);
    final all = [for (var i = 0; i < d.form.fields.count; i++) d.form.fields[i]];
    expect(all.map((f) => f.name), ['name', 'notes', 'ok', 'size', 'sign_here']);
    expect([for (final f in all) d.pages.indexOf(f.page!)], [0, 0, 1, 1, 2]);
    expect(all[0].bounds.left, closeTo(56, .5));
    expect(all[0].bounds.top, closeTo(700, .5));
    expect((all[1] as sf.PdfTextBoxField).multiline, isTrue);
    expect(all[4], isA<sf.PdfSignatureField>());
    d.dispose();
    final filled = await fillFormFields(bytes, {0: 'Created then filled', 2: true, 3: 2});
    final back = await readFormFields(filled);
    expect(back.firstWhere((f) => f.name == 'name').text, 'Created then filled');
    expect(back.firstWhere((f) => f.name == 'size').selected, [2]);
    expect((await texts(filled))[0], contains('MARKER1'), reason: 'page content untouched');
  });

  test('add links on a page turned in Organize: the link is where it was drawn on the displayed page', () async {
    // Audit 2026-11-21: Syncfusion got displayed-page rectangles on a /Rotate 90 page, so links landed elsewhere.
    final turned = await reorganizePdf(report, const [PageSpec(1, quarterTurns: 1)]);
    final out = await editLinks(turned, add: const [NewLink(0, Rect.fromLTWH(100, 60, 160, 20), uri: 'https://turned.example')]);
    final web = (await links(out))[0].firstWhere((x) => x.url == 'https://turned.example');
    expect(web.rect.left, closeTo(100, 2), reason: '${web.rect}');
    expect(web.rect.top, closeTo(60, 2));
    expect(web.rect.width, closeTo(160, 2));
    final moved = await editLinks(out, remove: const [(0, Rect.fromLTWH(100, 60, 160, 20))], add: const [NewLink(0, Rect.fromLTWH(100, 300, 160, 20), uri: 'https://turned.example')]);
    expect((await links(moved))[0].where((x) => x.url == 'https://turned.example'), hasLength(1), reason: 'the old one removed, not duplicated');
  });

  test('add links: web, e-mail, phone and go-to-page links, visible underline; an existing link moved; a highlight', () async {
    final out = save(
      'links.pdf',
      await editLinks(
        File(report).readAsBytesSync(),
        add: const [
          NewLink(0, Rect.fromLTWH(56, 120, 120, 14), uri: 'https://pdfnova.example/docs'),
          NewLink(0, Rect.fromLTWH(56, 140, 120, 14), uri: 'mailto:finance@example.com'),
          NewLink(1, Rect.fromLTWH(56, 120, 120, 14), uri: 'tel:+21671000000'),
          NewLink(0, Rect.fromLTWH(56, 160, 120, 14), toPage: 2),
        ],
        highlights: const [(2, Rect.fromLTWH(56, 56, 200, 22))],
        look: LinkLook.underline,
      ),
    );
    final bytes = File(out).readAsBytesSync();
    final l = await links(bytes);
    expect(l[0].map((x) => x.url).whereType<String>(), containsAll(['https://example.com/pdfnova', 'https://pdfnova.example/docs', 'mailto:finance@example.com']));
    expect(l[1].single.url, 'tel:+21671000000');
    expect(l[0].firstWhere((x) => x.page != null).page, 3, reason: 'jump to page 3 (1-based)');
    final web = l[0].firstWhere((x) => x.url == 'https://pdfnova.example/docs');
    expect(web.rect.left, closeTo(56, 1));
    expect(web.rect.top, closeTo(120, 1));
    expect(annotations(bytes)[2].map((a) => a.type), contains('PdfTextMarkupAnnotation'));
    // Edit an existing link: the report's own link is removed and re-added at a new place with a new target.
    final orig = l[0].firstWhere((x) => x.url == 'https://example.com/pdfnova');
    final moved = await editLinks(
      bytes,
      remove: [(0, orig.rect)],
      add: const [NewLink(0, Rect.fromLTWH(300, 300, 100, 14), uri: 'https://moved.example')],
    );
    final ml = await links(moved);
    expect(ml[0].map((x) => x.url), isNot(contains('https://example.com/pdfnova')));
    expect(ml[0].firstWhere((x) => x.url == 'https://moved.example').rect.left, closeTo(300, 1));
  });

  test('find & replace: counts, whole word, match case, regex, case adaptation, one occurrence only, comments', () async {
    final m = await findMatches(report, 'revenue', matchCase: false);
    expect(m.found, 3);
    expect(m.replaceable, 3);
    final out = save('replaced.pdf', await replaceText(report, 'revenue', 'income', matchCase: false, caseMode: ReplaceCase.matchOriginal));
    final t = await texts(File(out).readAsBytesSync());
    expect(t.every((p) => p.contains('Income grew') && !p.toLowerCase().contains('revenue')), isTrue, reason: 'Revenue -> Income (capital kept): $t');
    expect(sfTexts(File(out).readAsBytesSync())[2], contains('Income grew'));
    // Whole word: "Page" in the footers, but not inside other words; regex for the amounts.
    expect((await findMatches(report, 'Pag', wholeWord: true)).found, 0);
    final amounts = await findMatches(report, r'\d+\.\d\d', regex: true);
    expect(amounts.found, 9, reason: '3 amounts x 3 pages');
    // Only the occurrence the user is looking at (page 2).
    final r = (await wordRect(File(report).readAsBytesSync(), 'Revenue', page: 1))!;
    final one = await texts(await replaceText(report, 'Revenue', 'Sales', only: (page: 1, rect: r)));
    expect([for (final p in one) p.contains('Sales grew')], [false, true, false]);
    // Comments: a sticky note's text is replaced too.
    final annotated = withAnnotations(File(report).readAsBytesSync());
    final c = await commentMatches(annotated, 'verified', replace: (_) => 'checked');
    expect(c.count, 1);
    expect(annotations(c.bytes!)[0].map((a) => a.text).join(' '), contains('totals checked'));
  });

  test('compare: two versions of a contract give the real word changes per page', () async {
    Future<Uint8List> contract(String term, String amount) {
      final d = pw.Document()
        ..addPage(pw.Page(build: (_) => pw.Text('Service agreement. The term is $term months and the fee is $amount euros per month. Either party may terminate.')))
        ..addPage(pw.Page(build: (_) => pw.Text('Signatures of both parties.')));
      return d.save();
    }

    final a = await texts(await contract('12', '400')), b = await texts(await contract('24', '450'));
    final parts = diffWords(normalizeForDiff(a[0], ignoreFormatting: true), normalizeForDiff(b[0], ignoreFormatting: true));
    final segs = diffSegments(parts).where((s) => s.kind != ChangeKind.same).toList();
    expect([for (final s in segs) (s.kind, s.before.trim(), s.after.trim())], [(ChangeKind.replaced, '12', '24'), (ChangeKind.replaced, '400', '450')]);
    expect(changeCount(diffWords(normalizeForDiff(a[1], ignoreFormatting: true), normalizeForDiff(b[1], ignoreFormatting: true))), 0);
  });

  test('extract tables: the amounts table of every page, exported as XLSX (cells read back) and CSV', () async {
    final d = await PdfDocument.openFile(report);
    final found = <List<List<String>>>[];
    try {
      for (final page in d.pages) {
        final text = await page.loadStructuredText();
        final size = Size(page.width, page.height);
        final words = wordsFromChars(text.fullText, [for (final r in text.charRects) r.isEmpty ? Rect.zero : r.toRect(page: page, scaledPageSize: size)]);
        found.addAll(extractTablesWithBounds(words).map((t) => t.rows));
      }
    } finally {
      await d.dispose();
    }
    final amounts = found.where((t) => t.first.join(' ').contains('Qty')).toList();
    expect(amounts, hasLength(3), reason: 'one per page: $found');
    expect(amounts.first, [
      ['Item', 'Qty', 'Amount'],
      ['Paper', '10', '45.00'],
      ['Toner', '2', '78.00'],
      ['Total', '', '123.00'],
    ]);
    final xlsx = save('tables.xlsx', writeXlsx([for (final (i, t) in amounts.indexed) Sheet('Page ${i + 1}', t)]));
    expect(ZipDecoder().decodeBytes(File(xlsx).readAsBytesSync()).findFile('xl/workbook.xml'), isNotNull);
    final sheets = readXlsx(File(xlsx).readAsBytesSync());
    expect(sheets, hasLength(3));
    expect(sheets[2].rows[2], ['Toner', '2', '78.00']);
    final csv = utf8.decode(File(save('table.csv', csvBytes(amounts.first))).readAsBytesSync().sublist(3)); // after the BOM Excel needs
    expect(csv.split('\r\n').take(4), ['Item,Qty,Amount', 'Paper,10,45.00', 'Toner,2,78.00', 'Total,,123.00']);
  });
}
