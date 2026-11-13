// Round 22 acceptance: "when I edit one letter, only that letter changes" — measured on the EXPORTED file.
// Every scenario goes through the editor's own Save (applyEditsReport), then PDFium renders the original and the
// result at 144 and 300 dpi and they are compared pixel by pixel (fidelity_helpers.dart). Zero tolerance: a single
// pixel that differs outside the changed glyphs (locked edit) or outside the edited line from the change on (flowed
// edit), or on any other page, fails the scenario. Numbers and diff images: build/fidelity/.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show ImageByteFormat, Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/pdf/exact_text_edit.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show TextFit, TextOverrides;
import 'package:pdf_nova/core/pdf/sf_ops.dart' show protectPdf;
import 'package:pdf_nova/core/security/certificates.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import 'e2e_helpers.dart';
import 'fidelity_helpers.dart';

/// A package:pdf document (what PDF NOVA's own converters write): every word its own text object, a right-aligned and
/// a centred line, a paragraph and a table. [font]: an embedded subset (Type 0, Identity-H), else Helvetica.
Future<Uint8List> libraryDoc({pw.Font? font, bool objectStreams = false, int pages = 1}) async {
  final doc = pw.Document(version: objectStreams ? PdfVersion.pdf_1_5 : PdfVersion.pdf_1_4, compress: true);
  for (var n = 1; n <= pages; n++) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        theme: font == null ? null : pw.ThemeData.withFont(base: font, bold: font),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text('Long document for scrolling ${2020 + n}', style: const pw.TextStyle(fontSize: 14)),
            pw.SizedBox(height: 8),
            pw.Text('Right aligned total 1250 units', textAlign: pw.TextAlign.right),
            pw.SizedBox(height: 8),
            pw.Text('Centered title of section $n', textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 16, color: PdfColors.red800)),
            pw.SizedBox(height: 8),
            pw.Text(
              'The quarterly figures confirm steady growth across all regions, and the board expects the same '
              'trend during the coming months while costs remain under control.',
              style: const pw.TextStyle(fontSize: 11, lineSpacing: 2),
            ),
            pw.SizedBox(height: 10),
            pw.TableHelper.fromTextArray(
              data: [
                ['Item', 'Qty', 'Price'],
                ['Stapler', '14', '39.50'],
                ['Folders', '25', '12.75'],
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Container(height: 60, decoration: pw.BoxDecoration(color: PdfColors.amber100, border: pw.Border.all(color: PdfColors.indigo, width: 1.5))),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

typedef Scenario = (String name, String find, String replace, String mode, int page);

/// The designed invoice (fidelity_helpers.dart): what each edit is expected to be saved as.
const invoiceScenarios = <Scenario>[
  ('number', '2026-001', '2026-002', 'locked', 0),
  ('amount_cmyk', '1250.00', '1280.00', 'locked', 0),
  ('kerned_letter', 'Complete', 'Complate', 'locked', 0),
  ('spaced_tc_tw', 'TEXT 5', 'TEXT 6', 'locked', 0),
  ('bt_first_line', 'paragraph, 2026', 'paragraph, 2027', 'locked', 0),
  ('bt_second_line', 'Second', 'Sacond', 'locked', 0),
  ('bt_kerned_caps', 'WAVE', 'WAVY', 'locked', 0),
  ('table_cell', '45.00', '46.00', 'locked', 0),
  ('table_qty', '10', '12', 'locked', 0),
  ('table_total', '123.00', '128.00', 'locked', 0),
  ('rotated', 'label 45', 'label 46', 'locked', 0),
  ('condensed_tz', 'text 80', 'text 90', 'locked', 0),
  ('raised_ts', 'raised 3', 'raised 4', 'locked', 0),
  ('outlined_tr', 'Outline 7', 'Outline 8', 'locked', 0),
  ('clipped', 'value 42', 'value 43', 'locked', 0),
  ('transparent', 'transparent 50', 'transparent 60', 'locked', 0),
  ('quote_operator', 'two, 8', 'two, 9', 'locked', 0),
  ('dquote_operator', 'three', 'threa', 'locked', 0),
  ('width_within_tolerance', 'Paper', 'Pacer', 'locked', 0),
  ('page_2', 'ref 1001', 'ref 1002', 'locked', 1),
  ('page_3', 'Page 3', 'Page 8', 'locked', 2),
  ('insert_letter', 'Total', 'Totals', 'flowed', 0),
  ('delete_letter', 'Amount:', 'Amont:', 'flowed', 0),
  ('replace_word', 'Toner', 'Cartridge', 'flowed', 0),
  ('narrow_to_wide', 'First', 'Fimst', 'flowed', 0),
  ('grow_kerned_line', 'Project', 'Projects', 'flowed', 0),
  ('shorten_heading', 'Invoice Number', 'Invoice No', 'flowed', 0),
];

const libraryScenarios = <(String, String, String)>[
  ('letter', 'scrolling', 'scrollong'),
  ('digit', '2021', '2027'),
  ('right_digit', '1250', '1270'),
  ('right_grow', 'total', 'totals'),
  ('center_grow', 'title', 'titles'),
  ('paragraph_word', 'steady', 'stoady'),
  ('table_cell', '39.50', '39.90'),
];

const officeFiles = ['docx_text_styles', 'docx_table_image', 'docx_columns', 'docx_charts', 'xlsx_invoice', 'xlsx_grid', 'xlsx_print', 'pptx_agenda', 'pptx_launch', 'pptx_charts'];

void main() {
  late Uint8List inter;
  setUpAll(() async {
    await initEngines('exact_fidelity');
    inter = File('assets/fonts/Inter-Regular.ttf').readAsBytesSync();
  });
  tearDownAll(() async {
    writeFidelityReport('exact_edit');
    await disposeEngines();
  });

  void expectClean(Fidelity f, {String? mode}) {
    // ignore: avoid_print
    print('FIDELITY $f');
    if (mode != null) expect(f.how, mode, reason: '${f.name}: saved as ${f.how}${f.why == null ? '' : ' (${f.why})'}');
    expect(f.textOk, isTrue, reason: '${f.name}: the line reads as typed: ${f.textAfter}');
    expect(f.outside, 0, reason: '${f.name}: pixels changed outside the edit: $f (build/fidelity/${f.name}/diff.png)');
    expect(f.otherPagesDiffer, 0, reason: '${f.name}: another page changed');
  }

  group('baseline — what round 22 replaces', () {
    // The root cause, kept measurable: with the exact engine off, Save is PDFium's FPDFPage_GenerateContent, which
    // writes the whole page again (TJ kerning, the clip, the form's inherited state, CMYK … are lost).
    for (final (name, file) in [('invoice', null), ('word', 'test_assets/conversion/docx_text_styles.ref.pdf')]) {
      test('$name: one changed character, PDFium engine alone — pixels change all over the page', () async {
        if (file != null && !File(file).existsSync()) return markTestSkipped('test_assets/ not copied into this checkout');
        final pdf = file == null ? designedInvoice() : File(file).readAsBytesSync();
        final word = file == null ? '2026-001' : RegExp(r'[a-z]{5,}').firstMatch((await texts(pdf))[0])![0]!;
        exactEditsEnabled = false;
        try {
          final f = await editAndMeasure('baseline_$name', pdf, find: word, replace: file == null ? '2026-002' : word.substring(0, word.length - 1) + word[0]);
          // ignore: avoid_print
          print('FIDELITY $f');
          expect(f.how, 'regenerated');
          expect(f.diffs[144]!.any, greaterThan(1000), reason: 'outside the edited line');
        } finally {
          exactEditsEnabled = true;
        }
      });
    }
  });

  group('designed invoice', () {
    for (final (variant, flate, split) in [('plain', false, false), ('flate', true, false), ('split', true, true)]) {
      for (final (name, find, replace, mode, page) in invoiceScenarios) {
        test('$variant / $name: "$find" → "$replace" is $mode and changes nothing else', () async {
          final f = await editAndMeasure('inv_${variant}_$name', designedInvoice(flate: flate, split: split), page: page, find: find, replace: replace, images: variant == 'plain');
          expectClean(f, mode: mode);
          // An exact edit leaves the source's bytes alone but for the one stream it replaces.
          expect(f.sourceBytesChanged, inInclusiveRange(1, 2000), reason: '${f.name}: only the replaced stream is blanked');
        });
      }
    }

    test('the old words are gone from the file, not kept in an earlier revision', () async {
      final f = await editAndMeasure('inv_old_text_gone', designedInvoice(flate: true), find: '2026-001', replace: '2026-002', dpis: const [144], images: false);
      final streams = allStreams(f.edited);
      expect(streams, contains('2026-002'));
      expect(streams, isNot(contains('2026-001')), reason: 'the replaced content stream was blanked');
    });

    test('the content stream keeps every operator but the edited one', () async {
      final pdf = designedInvoice();
      final f = await editAndMeasure('inv_operators_kept', pdf, find: '45.00', replace: '46.00', dpis: const [144], images: false);
      final before = exactInspect(pdf, 0), after = exactInspect(f.edited, 0);
      expect(after.length, before.length);
      final changed = [
        for (var i = 0; i < before.length; i++)
          if (before[i].text != after[i].text || before[i].x != after[i].x || before[i].y != after[i].y || before[i].font != after[i].font) i,
      ];
      expect(changed, hasLength(1), reason: 'one text operator differs: $changed');
      expect(after[changed.single].text, '46.00');
    });
  });

  group('package:pdf documents (word-by-word objects)', () {
    for (final (variant, embedded, objStm) in [('helvetica', false, false), ('inter_subset', true, false), ('inter_objstm', true, true)]) {
      for (final (name, find, replace) in libraryScenarios) {
        test('$variant / $name: "$find" → "$replace" is exact', () async {
          final pdf = await libraryDoc(font: embedded ? pw.Font.ttf(inter.buffer.asByteData()) : null, objectStreams: objStm);
          final f = await editAndMeasure('lib_${variant}_$name', pdf, find: find, replace: replace, images: variant == 'inter_subset');
          expect(f.how, isNot('regenerated'), reason: '${f.name}: ${f.why}');
          expectClean(f);
        });
      }
    }

    test('a letter the embedded subset does not have is not faked: PDFium engine, same family', () async {
      final pdf = await libraryDoc(font: pw.Font.ttf(inter.buffer.asByteData()));
      final f = await editAndMeasure('lib_missing_glyph', pdf, find: 'scrolling', replace: 'scrollingz', dpis: const [144]);
      // ignore: avoid_print
      print('FIDELITY $f');
      expect(f.how, 'regenerated');
      expect(f.why, contains('no glyph'));
      expect(f.textOk, isTrue, reason: f.textAfter);
    });

    test('page 12 of 40: the other 39 pages render exactly as before', () async {
      final pdf = await libraryDoc(font: pw.Font.ttf(inter.buffer.asByteData()), pages: 40);
      final f = await editAndMeasure('lib_page12_of_40', pdf, page: 11, find: '2032', replace: '2033', dpis: const [144], images: false);
      expect(f.otherPagesChecked, 39);
      expect(f.how, isNot('regenerated'), reason: '${f.why}');
      expectClean(f);
    });
  });

  group('Microsoft Office exports (cross-reference streams, object streams, subset TrueType)', () {
    for (final name in officeFiles) {
      final file = File('test_assets/conversion/$name.ref.pdf');
      for (final kind in ['letter', 'digit', 'insert']) {
        test('$name / $kind', () async {
          if (!file.existsSync()) return markTestSkipped('test_assets/ not copied into this checkout');
          final pdf = file.readAsBytesSync();
          final text = (await texts(pdf))[0];
          final word = RegExp(r'[a-z]{5,}').firstMatch(text)?[0], number = RegExp(r'\d{2,}').firstMatch(text)?[0];
          final (find, replace) = switch (kind) {
            'letter' when word != null => (word, word.substring(0, word.length - 1) + (word[word.length - 1] == word[0] ? word[1] : word[0])),
            'digit' when number != null => (number, number.substring(0, number.length - 1) + (number[number.length - 1] == number[0] ? (number[0] == '1' ? '0' : '1') : number[0])),
            'insert' when word != null => (word, word + word[0]),
            _ => (null, null),
          };
          if (find == null) return markTestSkipped('$name has no ${kind == 'digit' ? 'number' : 'word'} on page 1');
          final Fidelity f;
          try {
            f = await editAndMeasure('office_${name}_$kind', pdf, find: find, replace: replace!, images: kind == 'letter');
          } on StateError catch (e) {
            return markTestSkipped('$e'.split(':').take(2).join(':')); // the word is cut across lines in the editor
          }
          // A character the embedded subset does not have is refused honestly (the PDFium engine writes the line and
          // names its font): no exactness is claimed for it.
          if (f.how == 'regenerated' && (f.why ?? '').contains('no glyph')) {
            // ignore: avoid_print
            print('FIDELITY $f');
            expect(f.textOk, isTrue, reason: f.textAfter);
            return;
          }
          expect(f.how, isNot('regenerated'), reason: '${f.name}: ${f.why}');
          expectClean(f);
        });
      }
    }
  });

  group('document integrity', () {
    test('links, annotations, metadata and page geometry survive an exact edit', () async {
      final pdf = withAnnotations(await reportPdf());
      final f = await editAndMeasure('integrity_report', pdf, find: 'MARKER1', replace: 'MARKER7', dpis: const [144]);
      expectClean(f);
      expect(f.how, isNot('regenerated'), reason: '${f.why}');
      expect((await links(f.edited)).map((l) => l.map((x) => '${x.url}${x.page}${x.rect}').toList()).toList(), (await links(pdf)).map((l) => l.map((x) => '${x.url}${x.page}${x.rect}').toList()).toList());
      expect(annotations(f.edited).map((p) => p.map((a) => '${a.type}${a.bounds}${a.text}').toList()).toList(), annotations(pdf).map((p) => p.map((a) => '${a.type}${a.bounds}${a.text}').toList()).toList());
      expect(await pageInfo(f.edited), await pageInfo(pdf));
      final a = sf.PdfDocument(inputBytes: pdf), b = sf.PdfDocument(inputBytes: f.edited);
      expect(b.documentInformation.title, a.documentInformation.title);
      expect(b.documentInformation.author, a.documentInformation.author);
      a.dispose();
      b.dispose();
    });

    test('form fields survive an exact edit', () async {
      final pdf = formPdf();
      final f = await editAndMeasure('integrity_form', pdf, find: 'Registration form', replace: 'Registration farm', dpis: const [144]);
      expectClean(f);
      List<String> fields(List<int> bytes) {
        final d = sf.PdfDocument(inputBytes: bytes);
        final out = [for (var i = 0; i < d.form.fields.count; i++) '${d.form.fields[i].runtimeType} ${d.form.fields[i].name}'];
        d.dispose();
        return out;
      }

      expect(fields(f.edited), fields(pdf));
      expect(fields(pdf), isNotEmpty);
    });

    test('a signed PDF: the signed bytes are left as they are and the save reports the signature', () async {
      final p12 = File('test/fixtures/test_signer_legacy.p12');
      if (!p12.existsSync()) return markTestSkipped('test/fixtures/*.p12 not copied into this checkout');
      final signed = await signPdfWithCertificate(designedInvoice(), p12.readAsBytesSync(), 'nova1234', reason: 'Approved', location: 'Tunis', at: DateTime.utc(2026, 10, 3, 9));
      final f = await editAndMeasure('integrity_signed', signed, find: '45.00', replace: '46.00', dpis: const [144]);
      // ignore: avoid_print
      print('FIDELITY $f');
      expect(f.signed, isTrue, reason: 'the editor is told, so it can warn before saving');
      expect(f.textOk, isTrue);
      if (f.how != 'regenerated') expect(f.sourceBytesChanged, 0, reason: 'the signed revision stays byte for byte (its signature still checks out for that revision)');
      // What Edit Text asks when it opens a document (the warning bar above the page).
      expect(await pdfIsSigned(save('signed_source.pdf', signed)), isTrue);
      expect(await pdfIsSigned(save('unsigned_source.pdf', designedInvoice())), isFalse);
    });

    test('the live preview of an exact edit is the saved page: same bytes, same renderer', () async {
      final pdf = designedInvoice();
      final src = save('preview.pdf', pdf);
      final u = editableTextUnits(await readTextObjects(src, 0), pageWidth: 612).firstWhere((x) => x.text.contains('Project status'));
      final edit = TextObjectEdit(page: 0, index: u.index, members: u.members, original: u.viewRect, originalText: u.text, style: u.style, text: u.text.replaceFirst('Complete', 'Completed'));
      final pv = (await renderTextEditPreview(src, edit, scale: 2))!;
      expect(pv.exact?.mode, ExactMode.flowed, reason: 'the preview says how Save will write it');
      final rgba = (await pv.image.toByteData(format: ImageByteFormat.rawRgba))!.buffer.asUint8List();
      final page = await render(await applyEdits(src, [edit]), dpi: 144);
      var differ = 0, n = 0;
      for (var y = 0; y < pv.image.height; y++) {
        for (var x = 0; x < pv.image.width; x++) {
          final px = (pv.rect.left * 2).round() + x, py = (pv.rect.top * 2).round() + y;
          if (px >= page.width || py >= page.height) continue;
          final o = (py * page.width + px) * 4, p = (y * pv.image.width + x) * 4;
          n++;
          if ((page.bgra[o + 2] - rgba[p]).abs() + (page.bgra[o + 1] - rgba[p + 1]).abs() + (page.bgra[o] - rgba[p + 2]).abs() > 60) differ++;
        }
      }
      expect(differ / n, lessThan(.01), reason: '$differ of $n preview pixels differ from the export');
    });

    test('an encrypted PDF is left to the PDFium engine, with its password', () async {
      final pdf = await protectPdf(designedInvoice(), userPassword: 'secret');
      final f = await editAndMeasure('integrity_encrypted', pdf, find: '45.00', replace: '46.00', dpis: const [144], password: 'secret', images: false);
      expect(f.how, 'regenerated');
      expect(f.why, 'encrypted');
      expect(f.textOk, isTrue, reason: f.textAfter);
    });

    test('edit, save, reopen, edit again — three times — stays exact; undoing the edits gives back the original pixels', () async {
      final original = designedInvoice(flate: true);
      var pdf = original;
      for (final (i, (find, replace)) in [('2026-001', '2026-002'), ('2026-002', '2026-003'), ('Complete', 'Complate')].indexed) {
        final f = await editAndMeasure('repeat_$i', pdf, find: find, replace: replace, dpis: const [144], images: false);
        expectClean(f, mode: 'locked');
        pdf = f.edited;
      }
      for (final (i, (find, replace)) in [('Complate', 'Complete'), ('2026-003', '2026-001')].indexed) {
        pdf = (await editAndMeasure('repeat_undo_$i', pdf, find: find, replace: replace, dpis: const [144], images: false)).edited;
      }
      final a = await render(original, dpi: 200), b = await render(pdf, dpi: 200);
      expect(pixelDiff(a.bgra, b.bgra, a.width, a.height, const []).any, 0, reason: 'typed back, the page is pixel for pixel the original');
      expect((await texts(pdf))[0], (await texts(original))[0]);
    });

    test('several lines on two pages in one save: all exact, every other pixel as before', () async {
      final pdf = designedInvoice(flate: true);
      final src = save('multi.pdf', pdf);
      final edits = <TextObjectEdit>[];
      for (final (page, find, replace) in [(0, '2026-001', '2026-009'), (0, '45.00', '47.00'), (0, 'Total', 'Totals'), (1, 'ref 1001', 'ref 1005')]) {
        final u = editableTextUnits(await readTextObjects(src, page), pageWidth: 612).firstWhere((x) => x.text.contains(find));
        edits.add(TextObjectEdit(page: page, index: u.index, members: u.members, original: u.viewRect, originalText: u.text, style: u.style, text: u.text.replaceFirst(find, replace)));
      }
      final r = await applyEditsReport(src, edits);
      expect(r.report.exact.keys, unorderedEquals(edits.map((e) => e.id)), reason: 'declined: ${r.report.declined}');
      expect(r.report.regenerated, isEmpty);
      final t = await texts(r.pdf);
      expect(t[0], allOf(contains('2026-009'), contains('47.00'), contains('Totals'), isNot(contains('2026-001'))));
      expect(t[1], contains('ref 1005'));
      final a = await render(pdf, page: 2, dpi: 144), b = await render(r.pdf, page: 2, dpi: 144);
      expect(pixelDiff(a.bgra, b.bgra, a.width, a.height, const []).any, 0, reason: 'page 3 was not touched');
    });

    test('an exact edit and new content on another page: only the page with new content is written again', () async {
      final pdf = designedInvoice();
      final src = save('mixed.pdf', pdf);
      final u = editableTextUnits(await readTextObjects(src, 0), pageWidth: 612).firstWhere((x) => x.text.contains('45.00'));
      final edit = TextObjectEdit(page: 0, index: u.index, members: u.members, original: u.viewRect, originalText: u.text, style: u.style, text: '46.00');
      final r = await applyEditsReport(src, [edit, TextItem(page: 1, box: const Rect.fromLTWH(72, 300, 200, 30), text: 'Added note')]);
      expect(r.report.exact.keys, [edit.id]);
      expect(r.report.regenerated, {1});
      final t = await texts(r.pdf);
      expect(t[0], contains('46.00'));
      expect(t[1], contains('Added note'));
      // Page 1 went through PDFium's save afterwards, but its content stream is still the exact engine's: the kerned
      // line and the clip are as in the original.
      final a = await render(pdf, dpi: 144), b = await render(r.pdf, dpi: 144);
      final box = (await pageChars(pdf, 0)).rects;
      expect(box, isNotEmpty);
      final cell = u.viewRect.inflate(2);
      final d = pixelDiff(a.bgra, b.bgra, a.width, a.height, [Rect.fromLTRB(cell.left * 2, cell.top * 2, cell.right * 2, cell.bottom * 2)]);
      expect(d.any, 0, reason: 'page 1 outside the edited cell: ${d.box}');
    });

    test('moved, restyled, deleted and Fit / Wrap edits are not exact candidates', () {
      TextObjectEdit e({String? text = 'b', Offset delta = Offset.zero, bool deleted = false}) =>
          TextObjectEdit(page: 0, index: 3, original: Rect.zero, originalText: 'a', style: const SourceTextStyle(), text: text, delta: delta, deleted: deleted);
      expect(exactCandidate(e()), isTrue);
      expect(exactCandidate(e(delta: const Offset(4, 0))), isFalse);
      expect(exactCandidate(e(deleted: true)), isFalse);
      expect(exactCandidate(e(text: null)), isFalse);
      expect(exactCandidate(e().copy(fit: TextFit.wrap)), isFalse);
      expect(exactCandidate(e().copy(overrides: const TextOverrides(bold: true))), isFalse);
      expect(exactCandidate(e(text: 'مرحبا')), isFalse);
    });
  });

  group('independent readers', () {
    late Fidelity f;
    setUpAll(() async {
      f = await editAndMeasure('readers', File('test_assets/conversion/xlsx_invoice.ref.pdf').existsSync() ? File('test_assets/conversion/xlsx_invoice.ref.pdf').readAsBytesSync() : designedInvoice(flate: true), find: 'Support', replace: 'Suppart', dpis: const [144], images: false);
    });

    test('Syncfusion parses the result and reads the new words', () {
      final t = sfTexts(f.edited).join(' ');
      expect(t, contains('Suppart'));
    });

    test('poppler (pdftotext) parses the result without a syntax error and reads the new words', () async {
      final exe = ['C:/Program Files/Git/ucrt64/bin/pdftotext.exe', 'pdftotext'].firstWhere((x) => x == 'pdftotext' || File(x).existsSync());
      final ProcessResult r;
      try {
        r = await Process.run(exe, ['-layout', f.editedPath, '-'], stdoutEncoding: utf8, stderrEncoding: utf8);
      } on ProcessException {
        return markTestSkipped('pdftotext is not installed');
      }
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect('${r.stderr}', isNot(contains('Syntax Error')));
      expect('${r.stdout}', contains('Suppart'));
    });

    test('pypdf parses the result (strict) and reads the new words', () async {
      final ProcessResult r;
      try {
        r = await Process.run('python', ['-c', 'import sys,pypdf; r=pypdf.PdfReader(sys.argv[1], strict=True); print(len(r.pages)); print(r.pages[0].extract_text())', f.editedPath], environment: const {'PYTHONUTF8': '1'}, stdoutEncoding: utf8, stderrEncoding: utf8);
      } on ProcessException {
        return markTestSkipped('python is not installed');
      }
      if ('${r.stderr}'.contains('No module named')) return markTestSkipped('pypdf is not installed');
      expect(r.exitCode, 0, reason: '${r.stderr}');
      expect('${r.stdout}', contains('Suppart'));
    });
  });

  group('large documents', () {
    for (final (file, page) in [('sample_100p', 49), ('sample_500p', 249)]) {
      test('$file: a digit on page ${page + 1} — exact, timed', () async {
        final src = File('test_assets/$file.pdf');
        if (!src.existsSync()) return markTestSkipped('test_assets/ not copied into this checkout');
        final pdf = src.readAsBytesSync();
        final text = (await texts(pdf))[page];
        final number = RegExp(r'\d+').firstMatch(text)![0]!;
        final f = await editAndMeasure('large_$file', pdf, page: page, find: number, replace: '${number.substring(0, number.length - 1)}${number.endsWith('7') ? '1' : '7'}', dpis: const [144], images: false);
        expect(f.how, isNot('regenerated'), reason: '${f.why}');
        expectClean(f);
        expect(f.saveMs, lessThan(4000), reason: 'saving one edit of a ${pdf.length ~/ 1024} KB file');
      });
    }
  });
}
