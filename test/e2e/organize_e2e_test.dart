// End-to-end: Organize tools (merge, split, extract pages, organize, insert pages, remove blank pages, crop, resize,
// table of contents). Real input -> the engine call the screen makes with its options -> file on disk -> reopened by
// PDFium / Syncfusion -> page count, order, size, rotation, text, pictures and links verified.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/pdf/image_pdf.dart';
import 'package:pdf_nova/core/pdf/page_ranges.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdf_tools.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show pdfiumEditResult;
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/features/page_organizer/crop_screen.dart' show cropPdf;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';

import 'e2e_helpers.dart';

void main() {
  late String report3, report2, letter1, protected2;
  setUpAll(() async {
    await initEngines('organize');
    report3 = save('report3.pdf', await reportPdf(pages: 3));
    report2 = save('report2.pdf', await reportPdf(pages: 2, title: 'Annual Review'));
    letter1 = save('letter1.pdf', await reportPdf(pages: 1, format: PdfPageFormat.letter, title: 'Letter Memo'));
    protected2 = save('protected2.pdf', await protectPdf(File(report2).readAsBytesSync(), userPassword: 'open-me'));
  });
  tearDownAll(disposeEngines);

  test('merge: three files (one encrypted, one Letter) in order; text, pictures, link and sizes kept; output unencrypted', () async {
    final before = File(report3).readAsBytesSync();
    final out = save('merged.pdf', await mergePdfs([(path: report3, password: null), (path: protected2, password: 'open-me'), (path: letter1, password: null)]));
    final t = await texts(File(out).readAsBytesSync());
    expect(t, hasLength(6));
    for (final (i, want) in ['MARKER1', 'MARKER2', 'MARKER3', 'MARKER1', 'MARKER2', 'MARKER1'].indexed) {
      expect(t[i], contains(want), reason: 'page ${i + 1}');
    }
    expect(t[3], contains('Annual Review'), reason: 'the encrypted file follows the first one');
    expect(t[5], contains('Letter Memo'));
    expect(sfTexts(File(out).readAsBytesSync())[4], contains('Annual Review'), reason: 'Syncfusion reads the merged file without a password');
    final info = await pageInfo(File(out).readAsBytesSync());
    expect(info[0].w, closeTo(PdfPageFormat.a4.width, .5));
    expect(info[5].w, closeTo(PdfPageFormat.letter.width, .5), reason: 'the Letter page keeps its size');
    expect(await imageCounts(out), everyElement(1), reason: 'every page keeps its photo');
    final l = await links(File(out).readAsBytesSync());
    expect(l[0].single.url, 'https://example.com/pdfnova');
    expect(l[3].single.url, 'https://example.com/pdfnova', reason: 'the second file keeps its link too');
    expect(File(report3).readAsBytesSync(), before, reason: 'the original is never written');
  });

  test('split: ranges "1-2, 3" give two files; every page alone gives three; output pages carry their own text', () async {
    final groups = parsePageRanges('1-2, 3', 3);
    final parts = await splitPdf(report3, groups);
    expect(parts, hasLength(2));
    final a = await texts(File(save('split_a.pdf', parts[0])).readAsBytesSync());
    final b = await texts(File(save('split_b.pdf', parts[1])).readAsBytesSync());
    expect(a, hasLength(2));
    expect(a[1], contains('MARKER2'));
    expect(b.single, contains('MARKER3'));
    final each = await splitPdf(report3, [
      for (var i = 1; i <= 3; i++) [i],
    ]);
    for (final (i, bytes) in each.indexed) {
      expect((await texts(bytes)).single, contains('MARKER${i + 1}'));
    }
  });

  test('extract pages: pages 3 and 1 in that order, from an encrypted source', () async {
    final out = save('extract.pdf', await reorganizePdf(protected2, const [PageSpec(2), PageSpec(1)], password: 'open-me'));
    final t = await texts(File(out).readAsBytesSync());
    expect(t, hasLength(2));
    expect(t[0], contains('MARKER2'));
    expect(t[1], contains('MARKER1'));
  });

  test('organize: reorder, rotate, duplicate, delete, blank page and a page of another file', () async {
    final specs = [
      const PageSpec(3, quarterTurns: 1), // page 3 first, turned right
      const PageSpec(1),
      const PageSpec(1, quarterTurns: 2), // duplicate, upside down
      const PageSpec.blank((595.28, 841.89)),
      const PageSpec(2, source: 1), // page 2 of the added file
      // page 2 of the document is deleted (not listed)
    ];
    final out = save('organized.pdf', await reorganizePdf(report3, specs, extra: [(path: report2, password: null)]));
    final bytes = File(out).readAsBytesSync();
    final t = await texts(bytes);
    expect(t, hasLength(5));
    expect(t[0], contains('MARKER3'));
    expect(t[1], contains('MARKER1'));
    expect(t[2], contains('MARKER1'));
    expect(t[3].trim(), isEmpty, reason: 'blank page');
    expect(t[4], contains('Annual Review'));
    expect(
      t.join(),
      isNot(
        contains(
          'MARKER2 Revenue grew twelve percent compared with the previous quarter, driven by strong demand in the northern region. Operating costs stayed flat while the invoice backlog was reduced.\nThe board approved the budget for the next period. Contact finance@example.com for details.\nItem',
        ),
      ),
      reason: 'page 2 of the document was deleted',
    );
    final info = await pageInfo(bytes);
    expect(info.map((i) => i.rot), [1, 0, 2, 0, 0]);
    expect(info[0].w, closeTo(841.89, .5), reason: 'a page turned a quarter is displayed landscape');
    // The rotation is real: the heading of the rotated page runs down the page (taller than wide).
    final r = (await wordRect(bytes, 'Section', page: 0))!;
    expect(r.height, greaterThan(r.width));
  });

  test('insert pages: two ruled blank pages, page 2 of another PDF and a photo page after page 1, conformed to A4', () async {
    final jpg = save('photo.jpg', photoJpeg());
    final imagesPdf = save('insert_images.pdf', await imagesToPdf([ImageInput(jpg)], const ImagePdfOptions()));
    final out = save(
      'inserted.pdf',
      await insertPages(report3, 1, [
        const InsertBlank(2, style: BlankStyle.lined),
        InsertPdf(letter1, pages: const [1]),
        InsertPdf(imagesPdf),
      ]),
    );
    final t = await texts(File(out).readAsBytesSync());
    expect(t, hasLength(7));
    expect(t[0], contains('MARKER1'));
    expect(t[1].trim(), isEmpty);
    expect(t[2].trim(), isEmpty);
    expect(t[3], contains('Letter Memo'));
    expect(t[4].trim(), isEmpty, reason: 'the photo page has no text');
    expect(t[5], contains('MARKER2'));
    expect(await inkShare(File(out).readAsBytesSync(), const Rect.fromLTWH(0, 100, 595, 600), page: 1, dark: 245), greaterThan(.005), reason: 'ruled lines are drawn');
    // "Fit inserted pages to this document": the Letter page is scaled onto A4.
    final conformed = save('conformed.pdf', await resizePages(out, null, custom: (595.28, 841.89), pages: {3, 4}));
    final info = await pageInfo(File(conformed).readAsBytesSync());
    expect(info[3].w, closeTo(595.28, .5));
    expect(info[3].h, closeTo(841.89, .5));
    expect((await texts(File(conformed).readAsBytesSync()))[3], contains('Letter Memo'), reason: 'text still extractable after the resize');
    expect(await imageCounts(conformed), [1, 0, 0, 1, 1, 1, 1]);
  });

  test('remove blank pages: detection finds exactly the blank ones; removing them keeps the rest in order', () async {
    final withBlanks = save('with_blanks.pdf', await insertPages(report3, 2, [const InsertBlank(1)]));
    final withBlanks2 = save('with_blanks2.pdf', await insertPages(withBlanks, 4, [const InsertBlank(1)]));
    final blank = await findBlankPages(withBlanks2);
    expect(blank, [2, 4]);
    final out = save(
      'no_blanks.pdf',
      await reorganizePdf(withBlanks2, [
        for (var i = 0; i < 5; i++)
          if (!blank.contains(i)) PageSpec(i + 1),
      ]),
    );
    final t = await texts(File(out).readAsBytesSync());
    expect(t, hasLength(3));
    for (var i = 0; i < 3; i++) {
      expect(t[i], contains('MARKER${i + 1}'));
    }
  });

  test('crop: CropBox of every page to the top half; edits after cropping land where placed', () async {
    final out = save('cropped.pdf', await cropPdf(report3, const Rect.fromLTRB(0, 0, 1, .5)));
    final bytes = File(out).readAsBytesSync();
    final info = await pageInfo(bytes);
    expect(info, hasLength(3));
    for (final i in info) {
      expect(i.w, closeTo(595.28, 1));
      expect(i.h, closeTo(841.89 / 2, 1));
    }
    final t = await texts(bytes);
    expect(t[0], contains('MARKER1'), reason: 'the kept top half still has the paragraph');
    // Cropping hides, it does not delete: the hidden footer is still in the file (stated in the tool).
    expect(t.join(), contains('Page 3'));
    final edited = await applyEdits(out, [TextItem(page: 0, box: const Rect.fromLTWH(20, 30, 220, 20), text: 'ORIGINTEST', size: 14)]);
    final at = (await wordRect(edited, 'ORIGINTEST'))!;
    expect(at.left, closeTo(20, 4), reason: 'x relative to the visible (cropped) page');
    expect(at.bottom, closeTo(30 + 14 * .9, 5), reason: 'baseline relative to the visible page');
    // Current page only.
    final one = await pageInfo(await cropPdf(report3, const Rect.fromLTRB(.1, .1, .9, .9), pages: const [1]));
    expect(one[0].h, closeTo(841.89, 1));
    expect(one[1].h, closeTo(841.89 * .8, 1));
  });

  test('a CropBox reaching past the MediaBox: edits land where placed (origin of the box PDFium shows)', () async {
    // Audit 2026-11-21: the origin came from the raw CropBox (-50, -50) while the size was the visible box: 50 pt off.
    final wide = save('wide_crop.pdf', (await pdfiumEditResult(report3, (e) => e.withPage(0, (p) => p.setCropBox(const Rect.fromLTRB(-50, -50, 650, 900))))).pdf);
    final edited = await applyEdits(wide, [TextItem(page: 0, box: const Rect.fromLTWH(20, 30, 220, 20), text: 'WIDECROP', size: 14)]);
    final at = (await wordRect(edited, 'WIDECROP'))!;
    expect(at.left, closeTo(20, 4));
    expect(at.bottom, closeTo(30 + 14 * .9, 5));
  });

  test('resize pages: A4 -> Letter with margin, A5, and Legal; text and photo kept and inside the page', () async {
    for (final (f, w, h) in [(PaperFormat.letter, 612.0, 792.0), (PaperFormat.a5, 419.53, 595.28), (PaperFormat.legal, 612.0, 1008.0)]) {
      final out = save('resized_${f.name}.pdf', await resizePages(report3, f, marginPt: 18));
      final bytes = File(out).readAsBytesSync();
      final info = await pageInfo(bytes);
      expect(info.every((i) => (i.w - w).abs() < 1 && (i.h - h).abs() < 1), isTrue, reason: '$f: $info');
      final r = (await wordRect(bytes, 'MARKER1'))!;
      expect(r.left, greaterThanOrEqualTo(17));
      expect(r.right, lessThanOrEqualTo(w - 17));
      expect(await imageCounts(out), [1, 1, 1]);
    }
  });

  test('shared fonts and pictures stay shared: organize / merge / split / insert do not copy them per page (regression)', () async {
    final inter = pw.Font.ttf(File('assets/fonts/Inter-Regular.ttf').readAsBytesSync().buffer.asByteData());
    final logo = pw.MemoryImage(photoJpeg(w: 300, h: 100));
    final doc = pw.Document();
    for (var i = 1; i <= 30; i++) {
      doc.addPage(
        pw.Page(
          build: (_) => pw.Column(
            children: [
              pw.Image(logo, width: 120),
              pw.Text('Page $i of the handbook, the quick brown fox jumps over the lazy dog 0123456789', style: pw.TextStyle(font: inter)),
            ],
          ),
        ),
      );
    }
    final src = save('handbook.pdf', await doc.save());
    final size = File(src).lengthSync();
    final organized = await reorganizePdf(src, [for (var i = 30; i >= 1; i--) PageSpec(i, quarterTurns: i == 1 ? 1 : 0)]);
    expect(organized.length, lessThan(size * 1.3), reason: 'organize: $size -> ${organized.length} (was 15x before the fix)');
    final merged = await mergePdfs([(path: src, password: null), (path: report3, password: null)]);
    expect(merged.length, lessThan((size + File(report3).lengthSync()) * 1.3), reason: 'merge: ${merged.length}');
    final part = (await splitPdf(src, [
      [1, 2, 3, 4, 5],
    ])).single;
    expect(part.length, lessThan(size), reason: 'split 5 of 30 pages: ${part.length}');
    final ins = await insertPages(src, 15, [
      InsertPdf(src, pages: const [1, 2]),
    ]);
    expect(ins.length, lessThan(size * 2.3), reason: 'insert: ${ins.length}');
    // Content and order are right: reversed, the last page first; rotation adds to the page's own /Rotate.
    final t = await texts(organized);
    expect(t.first, contains('Page 30 of'));
    expect(t.last, contains('Page 1 of'));
    final again = await reorganizePdf(save('organized_once.pdf', organized), const [PageSpec(30, quarterTurns: 1)]);
    expect((await pageInfo(again)).single.rot, 2, reason: '90 + 90');
  });

  test('table of contents: nested entries written, read back by Syncfusion and PDFium with their pages', () async {
    final out = save('toc.pdf', await writeToc(File(report3).readAsBytesSync(), const [TocEntry('Introduction', 0, 0), TocEntry('Figures', 1, 1), TocEntry('Conclusion', 2, 0)]));
    final back = await readToc(File(out).readAsBytesSync());
    expect([for (final e in back.entries) (e.title, e.page, e.level)], [('Introduction', 0, 0), ('Figures', 1, 1), ('Conclusion', 2, 0)]);
    // Auto-detected headings from the text itself (the "Detect headings" button).
    final headings = await detectHeadings(report3);
    expect(headings.map((h) => h.page).toSet(), {0, 1, 2});
    expect(headings.first.title, contains('Section 1'));
    final bytes = File(out).readAsBytesSync();
    expect((await texts(bytes))[2], contains('MARKER3'), reason: 'content untouched');
    expect(Uint8List.fromList(bytes).length, greaterThan(1000));
  });
}
