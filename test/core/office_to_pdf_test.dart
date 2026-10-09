// Office → PDF fidelity on the host engine: the fixtures in test_assets/conversion (authored with python-docx /
// openpyxl / PowerPoint COM by tool/conversion_qa, Office's own PDF exports sit next to them as .ref.pdf) are
// converted with the app's provider, then inspected with PDFium: page sizes, text runs (font face, size, colour,
// position), pixels of fills / backgrounds / pictures, table geometry, header / footer text, slide positions.
// Needs the host PDFium (build/native_assets/windows/pdfium.dll); skipped otherwise.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/conversion/conversion_provider.dart';
import 'package:pdf_nova/core/conversion/docx_read.dart';
import 'package:pdf_nova/core/conversion/office_layout.dart';
import 'package:pdf_nova/core/conversion/pptx_read.dart';
import 'package:pdf_nova/core/conversion/xlsx_read.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdfrx/pdfrx.dart';

const _fixtures = 'test_assets/conversion';

class _Run {
  const _Run(this.text, this.box, this.size, this.font, this.argb, this.bold, this.italic);
  final String text;
  final Rect box; // view points, origin top-left
  final double size;
  final String font;
  final int argb;
  final bool bold, italic;
  @override
  String toString() => '"$text" $font ${size.toStringAsFixed(1)}pt #${argb.toRadixString(16)} @${box.left.toStringAsFixed(1)},${box.top.toStringAsFixed(1)}';
}

class _Page {
  _Page(this.width, this.height, this.runs, this.images, this.bgra, this.pxW);
  final double width, height;
  final List<_Run> runs;
  final List<Rect> images;
  final Uint8List bgra; // 72 dpi raster
  final int pxW;

  /// (r, g, b) of the pixel at a point in pt (72 dpi raster).
  (int, int, int) pixel(double x, double y) {
    final i = (y.round() * pxW + x.round()) * 4;
    return (bgra[i + 2], bgra[i + 1], bgra[i]);
  }

  _Run run(String text) => runs.firstWhere((r) => r.text.contains(text), orElse: () => throw StateError('no run "$text" in ${runs.join('\n')}'));
  Iterable<_Run> runsWith(String text) => runs.where((r) => r.text.contains(text));
  bool has(String text) => runs.any((r) => r.text.contains(text));
}

Future<List<_Page>> _inspect(Uint8List pdf, Directory dir, String name) async {
  final f = File('${dir.path}/$name.pdf')..writeAsBytesSync(pdf);
  final runs = await pdfiumRead(
    f.path,
    (e) => [
      for (var i = 0; i < e.pageCount; i++)
        e.withPage(i, (pg) => ([for (final r in pg.textRuns()) (r.text, pg.rectToView(r.bounds), r.effectiveSize, r.fontName, r.argb, r.traits.bold, r.traits.italic)], pg.imageBounds())),
    ],
  );
  final doc = await PdfDocument.openFile(f.path);
  try {
    final out = <_Page>[];
    for (var i = 0; i < doc.pages.length; i++) {
      final page = doc.pages[i];
      final r = await renderPageBgra(page, 72);
      out.add(_Page(page.width, page.height, [for (final t in runs[i].$1) _Run(t.$1, t.$2, t.$3, t.$4, t.$5, t.$6, t.$7)], runs[i].$2, r.bgra, r.width));
    }
    return out;
  } finally {
    await doc.dispose();
  }
}

Matcher _near(num v, [num tol = 2]) => closeTo(v, tol);

Matcher _rgb(int argb, [int tol = 10]) => predicate<(int, int, int)>(
  (p) => (p.$1 - (argb >> 16 & 255)).abs() <= tol && (p.$2 - (argb >> 8 & 255)).abs() <= tol && (p.$3 - (argb & 255)).abs() <= tol,
  'is colour #${argb.toRadixString(16)}',
);

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  final skip = pdfium.existsSync() ? null : 'host PDFium not built';
  TestWidgetsFlutterBinding.ensureInitialized(); // rootBundle for the bundled fonts
  const provider = LocalOfficeConversionProvider();
  late Directory dir;

  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    dir = await Directory.systemTemp.createTemp('office2pdf');
  });

  Future<List<_Page>> convert(String fixture) async {
    final f = File('$_fixtures/$fixture');
    final pdf = await provider.convert(f, formatOf(fixture)!, DocFormat.pdf);
    if (Platform.environment['OFFICE2PDF_OUT'] != null) File('${Platform.environment['OFFICE2PDF_OUT']}/$fixture.pdf').writeAsBytesSync(pdf);
    return _inspect(pdf, dir, fixture);
  }

  group('readers', () {
    test('DOCX: sections, styles, numbering, header/footer fields, run formatting', () {
      final doc = readDocxLayout(File('$_fixtures/docx_text_styles.docx').readAsBytesSync());
      final sec = doc.sections.single;
      expect(sec.width, _near(595.3, .1));
      expect(sec.margins[0], _near(70.85, .1));
      expect(sec.header!.whereType<OfficePara>().single.text, 'PDF NOVA conversion fixture');
      expect(sec.footer!.whereType<OfficePara>().single.runs.map((r) => r.field), contains('PAGE'));
      final paras = sec.blocks.whereType<OfficePara>().toList();
      final title = paras.first.runs.single;
      expect([title.font, title.size, title.bold, title.color], ['Georgia', 24.0, true, 0xFF1F3A68]);
      expect(paras.first.align, OfficeAlign.center);
      final arial = paras[1].runs.toList();
      expect(arial.map((r) => (r.font, r.size, r.bold, r.italic)), [('Arial', 11.0, false, false), ('Arial', 11.0, true, false), ('Arial', 11.0, false, true), ('Arial', 11.0, true, true)]);
      expect(arial.last.color, 0xFFC00000);
      expect(paras.where((p) => p.marker == '•'), hasLength(3));
      expect(paras.where((p) => p.marker != null && p.marker != '•').map((p) => p.marker), ['1.', '2.', '3.']);
      expect(paras.firstWhere((p) => p.text.startsWith('Double')).lineMultiple, 2);
      final arabic = paras.firstWhere((p) => p.rtl);
      expect(
        [arabic.align, arabic.runs.first.size],
        [OfficeAlign.left, 11.0],
        reason: 'bidi jc="right" is logical (Word draws it at the left edge); w:rtl runs take the complex-script size (szCs 22)',
      );
      expect(sec.blocks.whereType<OfficePageBreak>(), hasLength(1));
      // Default font / size through docDefaults + theme.
      final body = paras.firstWhere((p) => p.text.startsWith('Paragraph 1'));
      expect([body.runs.first.font, body.runs.first.size], ['Cambria', 11.0], reason: 'docDefaults minorHAnsi → the template theme minor font (Cambria)');
    });

    test('DOCX: table grid, merged header, shading, picture size; columns and page sizes', () {
      final doc = readDocxLayout(File('$_fixtures/docx_table_image.docx').readAsBytesSync());
      final t = doc.sections.single.blocks.whereType<OfficeTable>().single;
      expect(t.colWidths, hasLength(4));
      expect(t.rows.first.cells.single.colSpan, 4);
      expect(t.rows.first.cells.single.fill, 0xFF2E74B5);
      expect(t.rows[1].cells.map((c) => c.fill), everyElement(0xFFDEEAF6));
      expect(t.rows[2].cells[1].blocks.whereType<OfficePara>().single.align, OfficeAlign.right);
      expect(t.rows[2].cells[0].borders.left, isNotNull, reason: 'Table Grid borders');
      final img = doc.sections.single.blocks.whereType<OfficePara>().expand((p) => p.inlines).whereType<OfficeImage>().single;
      expect(img.width, _near(288, .5)); // 4 in
      final cols = readDocxLayout(File('$_fixtures/docx_columns.docx').readAsBytesSync());
      expect(cols.sections.map((s) => (s.width.round(), s.height.round())), [(612, 792), (842, 595)]);
      expect(cols.sections.first.blocks.whereType<OfficeColumns>().single.count, 2);
    });

    test('XLSX: number formats, merges, widths, fills, page setup', () {
      final wb = readXlsxLayout(File('$_fixtures/xlsx_invoice.xlsx').readAsBytesSync());
      final s = wb.sheets.first;
      expect(s.name, 'Invoice');
      expect(s.merges.single.c1, 4);
      expect(s.colWidths.first, _near(colWidthPt(28), .01));
      expect(s.cells[3]![1]!.text, '14/03/2025');
      expect(s.cells[3]![3]!.text, '315.00 €');
      expect(s.cells[4]![4]!.text, '10%');
      expect(s.cells[0]![0]!.fill, 0xFF1F3A68);
      expect(s.cells[0]![0]!.run.color, 0xFFFFFFFF);
      expect(s.cells[8]![4]!.text, '', reason: 'formula without a cached value');
      expect(s.cells[2]![0]!.borders.bottom!.color, 0xFF999999);
      expect(wb.sheets.last.cells[2]![1]!.text, '1.5%');
      final grid = readXlsxLayout(File('$_fixtures/xlsx_grid.xlsx').readAsBytesSync()).sheets.single;
      expect(grid.pageWidth > grid.pageHeight, isTrue);
      expect(grid.cells[1]![1]!.text, matches(RegExp(r'^\d+\.\d$')));
      expect(grid.cells[14]![1]!.text, endsWith('%'));
    });

    test('Excel formats: dates, thousands, currency, percent, sections', () {
      expect(formatExcelNumber(45730, 'DD/MM/YYYY').$1, '14/03/2025');
      expect(formatExcelNumber(45730.5, 'd-mmm-yy h:mm AM/PM').$1, '14-Mar-25 12:00 PM');
      expect(formatExcelNumber(1234.5, '#,##0.00').$1, '1,234.50');
      expect(formatExcelNumber(-1234.5, '#,##0.00;[Red](#,##0.00)'), ('(1,234.50)', 0xFFFF0000));
      expect(formatExcelNumber(.1, '0%').$1, '10%');
      expect(formatExcelNumber(.015, '0.0%').$1, '1.5%');
      expect(formatExcelNumber(315, '#,##0.00 €').$1, '315.00 €');
      expect(formatExcelNumber(1234.5, r'[$€-x-fr-FR] #,##0.00').$1, '€ 1,234.50');
      expect(formatExcelNumber(89.09999999999999, 'General').$1, '89.1');
      expect(formatExcelNumber(7, 'General').$1, '7');
      expect(formatExcelNumber(0.5, '[h]:mm').$1, '12:00');
    });

    test("Excel print geometry: column widths and row heights as in Excel's own PDF (600 dpi)", () {
      // Measured with Excel 16 (ExportAsFixedFormat, A4 page set explicitly): Calibri 11 Normal font.
      expect([3, 5, 8.43, 10, 12, 16, 20, 28].map((c) => colWidthPt(c.toDouble())), [16.92, 28.2, 47.52, 56.4, 67.68, 90.24, 112.8, 157.92].map((w) => _near(w, .05)));
      expect(colWidthPt(28, fontSize: 10, digitEm: .55615), _near(154.59, .05), reason: 'Arial 10 Normal font');
      expect(colWidthPt(20, fontSize: 14), _near(141.6, .05), reason: 'Calibri 14 Normal font');
      expect(<double>[15, 18.75, 23.25, 30, 20.25].map(rowPrintPt), [14.52, 18.12, 22.44, 29.04, 19.56].map((h) => _near(h, .01)));
      final grid = readXlsxLayout(File('$_fixtures/xlsx_grid.xlsx').readAsBytesSync()).sheets.single;
      // Default width: 8 chars + 5 px → 61 px → 409 device px = 49.2 pt. Excel's own PDF of this fixture spaces its
      // default-width columns 49.06 pt apart (header word to header word); rounding up to 64 px gave 51.6 (5 % wide).
      expect(grid.colWidths.first, _near(49.2, .05));
    });

    test('PPTX: slide size, positions, backgrounds, fonts, bullets, table style', () {
      final deck = readPptxLayout(File('$_fixtures/pptx_launch.pptx').readAsBytesSync());
      expect([deck.width, deck.height], [720.0, 405.0]);
      expect(deck.slides, hasLength(2));
      final s1 = deck.slides.first;
      expect(s1.background!.color, 0xFF1F3A68);
      final title = s1.items.whereType<PptxShape>().first;
      expect([title.x, title.y, title.w], [60.0, 40.0, 700.0]);
      final tr = title.paras.single.runs.single;
      expect([tr.font, tr.size, tr.bold, tr.color], ['Georgia', 40.0, true, 0xFFFFFFFF]);
      final body = s1.items.whereType<PptxShape>().elementAt(1);
      expect(body.paras.map((p) => p.marker), ['•', '•', '•']);
      expect([body.paras.first.indentLeft, body.paras.first.hanging], [36.0, 36.0]);
      expect(s1.items.whereType<PptxPicture>().single.x, 520);
      final table = deck.slides.last.items.whereType<PptxTable>().single.table;
      expect(table.rows.first.cells.first.fill, 0xFF156082, reason: 'Medium Style 2 header in accent1');
      expect(table.rows.first.cells.first.blocks.whereType<OfficePara>().single.runs.single.color, 0xFFFFFFFF);
      expect(table.colWidths, [200.0, 200.0, 200.0]);
      final agenda = readPptxLayout(File('$_fixtures/pptx_agenda.pptx').readAsBytesSync());
      expect([agenda.width, agenda.height], [720.0, 540.0]);
      final shape = agenda.slides.first.items.whereType<PptxShape>().first;
      expect([shape.geom, shape.fill!.color, shape.line, shape.anchor], ['roundRect', 0xFF2E74B5, null, OfficeVAlign.center]);
      expect(agenda.slides.first.items.whereType<PptxShape>().last.paras.single.rtl, isTrue);
      expect(agenda.slides.last.background!.color, 0xFFDEEAF6);
    });

    test('DOCX notes, charts, SmartArt: footnote marks + notes, endnotes at the end, chart cache, diagram shapes', () {
      final doc = readDocxLayout(File('$_fixtures/docx_charts.docx').readAsBytesSync());
      final blocks = doc.sections.single.blocks;
      final body = blocks.whereType<OfficePara>().firstWhere((p) => p.text.startsWith('Revenue'));
      final marks = body.runs.where((r) => r.vertAlign == 1).toList();
      expect(marks.map((r) => r.text), ['1', '2', 'i'], reason: 'footnotes decimal, endnotes lowerRoman (Word defaults)');
      expect(marks.take(2).map((r) => (r.note!.whereType<OfficePara>().single.text)), ['1 Quarter ending 30 June, unaudited figures.', '2 The northern region includes two new stores.']);
      expect(marks.last.note, isNull, reason: 'endnotes are not page-bottom notes');
      expect(doc.footnoteSeparator.whereType<OfficePara>().single.noteSeparator, isTrue);
      final tail = blocks.whereType<OfficePara>().toList().reversed.take(2).toList();
      expect([tail[0].text, tail[1].noteSeparator], ['i See the annual report for the full breakdown.', isTrue], reason: 'endnote after its separator at the document end');
      final graphics = blocks.whereType<OfficePara>().expand((p) => p.inlines).whereType<OfficeGraphic>().toList();
      expect(graphics.map((g) => (g.width, g.height)), [(432.0, 252.0), (432.0, 252.0), (432.0, 252.0)]);
      final col = (graphics[0].items.single as PptxChart).chart;
      expect([col.kind, col.horizontal, col.grouping, col.title, col.legend], ['bar', false, 'clustered', 'Sales by region', 'b']);
      expect(col.categories, ['North', 'South', 'East', 'West']);
      expect(col.series.map((s) => s.name), ['2024', '2025']);
      expect(col.series.map((s) => s.values), [
        [120, 90, 60, 100],
        [150, 80, 110, 130],
      ]);
      expect(col.series.map((s) => s.color), [0xFF4472C4, 0xFFED7D31]);
      expect([col.gapWidth, col.overlap, col.gridColor, col.textColor], [219, -27, 0xFFD9D9D9, 0xFF595959]);
      final pie = (graphics[1].items.single as PptxChart).chart;
      expect(
        [pie.kind, pie.title, pie.series.single.values, pie.series.single.pointColors],
        [
          'pie',
          'Product mix',
          [45.0, 30.0, 25.0],
          [0xFF4472C4, 0xFFED7D31, 0xFFA5A5A5],
        ],
      );
      final smart = graphics[2].items.whereType<PptxShape>().toList();
      expect(smart.map((s) => s.paras.map((p) => p.text).join()), ['Plan the rollout', 'Train the teams', 'Measure the results']);
      expect([smart.first.geom, smart.first.fill!.color, smart.first.paras.single.runs.single.color, smart.first.textBox], ['roundRect', 0xFF4472C4, 0xFFFFFFFF, isNotNull]);
    });

    test('PPTX charts + SmartArt: line chart cache and colours, process shapes from the drawing part', () {
      final deck = readPptxLayout(File('$_fixtures/pptx_charts.pptx').readAsBytesSync());
      final line = deck.slides.first.items.whereType<PptxChart>().single;
      expect([line.x, line.y, line.w, line.h], [40.0, 80.0, 640.0, 300.0]);
      expect(
        [line.chart.kind, line.chart.title, line.chart.categories],
        [
          'line',
          'Users (thousands)',
          ['Jan', 'Feb', 'Mar', 'Apr', 'May'],
        ],
      );
      expect(line.chart.series.map((s) => (s.name, s.values.last, s.color, s.lineWidth)), [('Phone', 45.0, 0xFF156082, 2.25), ('Tablet', 15.0, 0xFFE97132, 2.25)]);
      final shapes = deck.slides.last.items.whereType<PptxShape>().toList();
      expect(shapes.where((s) => s.geom == 'roundRect').map((s) => s.paras.single.text), ['Capture', 'Enhance', 'Recognise', 'Export']);
      expect(shapes.where((s) => s.geom == 'rightArrow'), hasLength(3));
      expect(shapes.firstWhere((s) => s.geom == 'rightArrow').fill!.color, 0xFFAAB6C1, reason: 'accent1 156082 tint 60 % in linear RGB, as PowerPoint draws it');
      expect(shapes.firstWhere((s) => s.geom == 'roundRect').paras.single.runs.single.color, 0xFFFFFFFF, reason: 'the shape style fontRef (lt1) beats the presentation default text colour');
    });
  });

  group('rendered PDF (host PDFium)', () {
    test('DOCX text styles: page size, fonts, sizes, colours, alignment, spacing, lists, Arabic, header/footer', () async {
      final pages = await convert('docx_text_styles.docx');
      expect(pages, hasLength(2));
      expect([pages[0].width, pages[0].height], [_near(595.3, .5), _near(841.9, .5)]);
      final p1 = pages[0];
      final title = p1.run('Quarterly report');
      expect(title.font, contains('Gelasio'));
      expect([title.bold, title.size, title.argb], [true, _near(24, .3), 0xFF1F3A68]);
      expect(title.box.center.dx, _near(p1.width / 2, 4), reason: 'centred');
      final arial = p1.run('Arial 11 pt regular');
      expect([arial.font, arial.size, arial.argb], [contains('LiberationSans'), _near(11, .2), 0xFF000000]);
      expect(arial.box.left, _near(70.85, 1.5), reason: 'left margin 2.5 cm');
      expect(p1.runs.firstWhere((r) => r.text.startsWith('italic') && r.box.top == arial.box.top).font, contains('Italic'));
      expect(p1.runs.firstWhere((r) => r.text.startsWith('italic') && r.box.top == arial.box.top).font, isNot(contains('Helvetica')));
      final red = p1.runs.firstWhere((r) => r.text.startsWith('bold italic red') && r.box.top == arial.box.top);
      expect([red.argb, red.font], [0xFFC00000, contains('BoldItalic')]);
      expect(p1.run('Times New Roman 12 pt').font, contains('LiberationSerif'));
      expect(p1.run('Calibri 10 pt').font, contains('Carlito'));
      expect(p1.run('Georgia 13 pt').size, _near(13, .2));
      // Alignment.
      final right = p1.run('This paragraph is right');
      expect(right.box.right, _near(p1.width - 70.85, 3));
      final centred = p1.run('This paragraph is centred');
      expect(centred.box.center.dx, _near(p1.width / 2, 4));
      // Double line spacing: Arial 10 pt single pitch 11.5 → 23 pt between lines.
      final dbl = p1.runsWith('Double line spacing').map((r) => r.box.top).toSet().toList()..sort();
      expect(dbl.length, greaterThanOrEqualTo(2));
      expect(dbl[1] - dbl[0], _near(23, 1.5));
      // Lists.
      expect(p1.runsWith('•'), hasLength(3));
      final bullet = p1.runsWith('•').first, item = p1.run('First bullet item');
      expect(bullet.box.left, lessThan(item.box.left));
      expect(bullet.box.top, _near(item.box.top, 2));
      expect(['1.', '2.', '3.'].every(p1.has), isTrue);
      // Arabic: shaped (joined forms); bidi + jc="right" sits at the left margin (Word's PDF), full stop on the left.
      final arRuns = p1.runs.where((r) => RegExp(r'[؀-ۿ]').hasMatch(r.text)).toList();
      final ar = arRuns.first;
      expect(arRuns.map((r) => r.box.left).reduce((a, b) => a < b ? a : b), _near(70.85 + 3, 4));
      expect(arRuns.map((r) => r.box.right).reduce((a, b) => a > b ? a : b), lessThan(p1.width - 70.85 - 60), reason: 'left-aligned, clear of the right margin');
      expect(ar.size, _near(11, .3), reason: 'complex-script size, as in Word');
      final arWidth = arRuns.map((r) => r.box.right).reduce((a, b) => a > b ? a : b) - arRuns.map((r) => r.box.left).reduce((a, b) => a < b ? a : b);
      expect(arWidth, _near(307.6, 10), reason: "Word's Arial Arabic line is 307.6 pt wide (Noto Naskh set it ~337 pt)");
      // The embedded LTR word keeps one space on each side (Word: 3.96 / 3.69 pt), not glued to one neighbour.
      final pdfWord = p1.runs.firstWhere((r) => r.text.trim() == 'PDF' && (r.box.center.dy - ar.box.center.dy).abs() < 4);
      final leftGap = pdfWord.box.left - arRuns.where((r) => r.box.right <= pdfWord.box.left + .5).map((r) => r.box.right).reduce((a, b) => a > b ? a : b);
      final rightGap = arRuns.where((r) => r.box.left >= pdfWord.box.right - .5).map((r) => r.box.left).reduce((a, b) => a < b ? a : b) - pdfWord.box.right;
      expect([leftGap, rightGap], everyElement(inInclusiveRange(2, 5.5)), reason: 'spaces around PDF: $leftGap / $rightGap');
      // Header / footer on both pages.
      for (final (i, p) in pages.indexed) {
        final h = p.run('PDF NOVA conversion fixture');
        expect(h.box.top, lessThan(60));
        final f = p.run('Page ${i + 1}');
        expect(f.box.top, greaterThan(p.height - 60));
        expect(f.box.center.dx, _near(p.width / 2, 6), reason: 'centred footer');
      }
      expect(pages[1].has('Second page'), isTrue);
      expect(pages[1].run('Second page').font, contains('Gelasio-Bold'));
    }, skip: skip);

    test('DOCX table + picture: Letter page, merged shaded header, borders, right-aligned numbers, image, caption', () async {
      final p = (await convert('docx_table_image.docx')).single;
      expect([p.width, p.height], [_near(612, .5), _near(792, .5)]);
      final head = p.run('Fiscal year 2025');
      expect([head.argb, head.bold], [0xFFFFFFFF, true]);
      expect(p.pixel(head.box.left - 20, head.box.center.dy), _rgb(0xFF2E74B5), reason: 'merged header fill spans the row');
      expect(p.pixel(head.box.right + 20, head.box.center.dy), _rgb(0xFF2E74B5));
      final region = p.run('Region');
      expect(p.pixel(region.box.right + 12, region.box.center.dy), _rgb(0xFFDEEAF6));
      expect(region.bold, isTrue);
      final totals = ['2,550', '1,990', '3,030'].map(p.run).toList();
      expect(totals.map((r) => r.box.right).toSet().length, 1, reason: 'right-aligned column: same right edge (${totals.map((r) => r.box.right)})');
      expect(totals.map((r) => r.box.right).first, greaterThan(head.box.right), reason: 'inside the last column');
      // Grid lines: a dark pixel on the table's left border beside "North".
      final north = p.run('North');
      final borderX = north.box.left - 5.4 - 0.5;
      final border = p.pixel(borderX, north.box.center.dy);
      expect(border.$1 + border.$2 + border.$3, lessThan(400), reason: 'table border at x=$borderX: $border');
      expect(p.images, hasLength(1));
      final img = p.images.single;
      expect(img.width, _near(288, 2), reason: '4 in picture, not stretched');
      expect(img.center.dx, _near(p.width / 2, 3), reason: 'centred picture');
      expect(p.pixel(img.left + 5, img.top + 5), _rgb(0xFFEBF2FF, 12), reason: 'picture pixels');
      final cap = p.run('Figure 1');
      expect([cap.argb, cap.italic, cap.size], [0xFF595959, true, _near(9, .2)]);
      expect(cap.box.top, greaterThan(img.bottom));
      expect(p.run('Sales by region').argb, 0xFF2E74B5);
    }, skip: skip);

    test('DOCX columns: two text columns, then a landscape page', () async {
      final pages = await convert('docx_columns.docx');
      expect(pages, hasLength(2));
      expect([pages[0].width, pages[0].height], [_near(612, .5), _near(792, .5)]);
      expect([pages[1].width, pages[1].height], [_near(841.9, .5), _near(595.3, .5)]);
      final p1 = pages[0];
      expect(p1.run('Newsletter').font, contains('LiberationSerif-Bold'));
      expect(p1.run('Newsletter').size, _near(22, .3));
      final first = p1.run('Column text paragraph 1.');
      expect(first.box.left, _near(90, 2), reason: '1800 twips margin');
      final rightCol = p1.runsWith('Column text paragraph').where((r) => r.box.left > 300);
      expect(rightCol, isNotEmpty, reason: 'second column used');
      expect(rightCol.first.box.left, _near(90 + (432 - 36) / 2 + 36, 2));
      expect(p1.run('Column text paragraph 7.').box.left, greaterThan(300), reason: 'orphan control: paragraph 7 starts column 2 (Word)');
      expect(p1.run('Column text paragraph 1.').box.top, _near(p1.run('Column text paragraph 7.').box.top, 1), reason: 'no balancing before a next-page break');
      expect(pages[1].run('Landscape appendix').box.top, lessThan(120));
      expect(pages[1].has('A single wide paragraph'), isTrue);
    }, skip: skip);

    test('XLSX invoice: merged navy title, formats, header fills, borders, column widths, second sheet', () async {
      final pages = await convert('xlsx_invoice.xlsx');
      expect(pages, hasLength(2));
      final p = pages.first;
      expect(p.width, _near(595.3, .5), reason: 'A4 portrait (no orientation in the sheet)');
      final title = p.run('INVOICE 2025-0042');
      expect([title.argb, title.bold, title.size], [0xFFFFFFFF, true, _near(18, .3)]);
      final gridW = [28, 12, 8, 14, 10].map((c) => colWidthPt(c.toDouble())).fold(0.0, (a, b) => a + b);
      expect(title.box.center.dx, _near(54 + gridW / 2, 3), reason: 'centred across A1:E1 (0.75 in margin)');
      expect(p.pixel(title.box.left - 15, title.box.center.dy), _rgb(0xFF1F3A68));
      expect(p.pixel(54 + gridW - 10, title.box.center.dy), _rgb(0xFF1F3A68), reason: 'fill reaches column E');
      final item = p.run('Item'), date = p.run('Date');
      expect(date.box.left - item.box.left, _near(colWidthPt(28), 1.5), reason: 'column A is 28 characters wide');
      expect(p.pixel(item.box.right + 15, item.box.center.dy), _rgb(0xFFDEEAF6));
      expect(['14/03/2025', '315.00 €', '100.05 €', '10%', '25%', '0%', 'Total'].every(p.has), isTrue, reason: p.runs.join('\n'));
      expect(p.has('45730'), isFalse, reason: 'dates are not serials');
      final price = p.run('315.00 €'), price2 = p.run('100.05 €');
      expect(price.box.right, _near(price2.box.right, .5), reason: 'numbers right-aligned');
      // Cell border under the header row (999999, thin).
      final under = [for (var dy = 1.0; dy <= 6; dy++) p.pixel(item.box.left + 30, item.box.bottom + dy)];
      expect(under.map((px) => px.$1).reduce((a, b) => a < b ? a : b), lessThan(200), reason: 'border pixels below the header text $under');
      final notes = pages.last;
      expect(notes.run('Payment terms').font, contains('LiberationSans-Bold'));
      expect(notes.run('Payment terms').size, _near(14, .3));
      expect(['Pay within 30 days.', '1.5%'].every(notes.has), isTrue);
    }, skip: skip);

    test('XLSX grid: landscape, one-decimal numbers, coloured percentages, alternating fills', () async {
      final p = (await convert('xlsx_grid.xlsx')).single;
      expect([p.width, p.height], [_near(841.9, .5), _near(595.3, .5)]);
      expect(['Product', 'Jan', 'Dec', 'Growth'].every(p.has), isTrue);
      final numbers = p.runs.where((r) => RegExp(r'^\d').hasMatch(r.text) && !r.text.endsWith('%')).toList();
      expect(numbers.length, greaterThan(100));
      expect(numbers.every((r) => RegExp(r'^\d+\.\d$').hasMatch(r.text)), isTrue, reason: 'format 0.0: ${numbers.where((r) => !RegExp(r'^\d+\.\d$').hasMatch(r.text)).take(5)}');
      final growth = p.runs.where((r) => r.text.endsWith('%')).toList();
      expect(growth, hasLength(12));
      for (final g in growth) {
        expect(g.argb, g.text.startsWith('-') ? 0xFFC00000 : 0xFF008000, reason: g.toString());
      }
      expect(p.run('Growth').italic, isTrue);
      expect(p.run('Product A').font, contains('LiberationSans'));
      expect(p.run('Product A').size, _near(10, .2));
      final rowA = p.run('Product A'); // row 2 (even): F2F2F2 fill on the numbers
      final feb = p.run('Feb');
      // Probe left of the (left-aligned) "Feb" header, inside column C but clear of the right-aligned digits.
      expect(p.pixel(feb.box.left - 6, rowA.box.center.dy), _rgb(0xFFF2F2F2, 4));
      final rowB = p.run('Product B'); // row 3: no fill
      expect(p.pixel(feb.box.left - 6, rowB.box.center.dy), _rgb(0xFFFFFFFF, 2));
      expect(rowB.box.top - rowA.box.top, _near(14.52, .05), reason: "automatic row height: Calibri 11 → 20 px, printed at Excel's 600-dpi pitch (14.52 pt in Excel's own PDF)");
    }, skip: skip);

    test("XLSX print geometry: fit to one page wide at Excel's whole percentage, centred, Excel's column positions", () async {
      final s = readXlsxLayout(File('$_fixtures/xlsx_print.xlsx').readAsBytesSync()).sheets.single;
      expect([s.fitToWidth, s.fitToHeight, s.hCenter, s.margins.first, s.headerMargin], [1, 0, true, _near(50.4, .01), _near(21.6, .01)]);
      final p = (await convert('xlsx_print.xlsx')).single;
      expect([p.width, p.height], [_near(595.3, .5), _near(841.9, .5)]);
      final dept = p.run('Department'), change = p.run('Change');
      expect(dept.size, _near(11 * .68, .05), reason: 'fit to width: 69.04 % → 68 %, as Excel picks it');
      // Excel's own PDF of this sheet: Department at 54.84, Change at 500.02, rows 9.84 pt apart (82 device px).
      expect(dept.box.left, _near(54.84, 1.5));
      expect(change.box.left, _near(500.02, 1.5));
      expect(change.box.left - dept.box.left, _near(445.18, 1.5), reason: 'scaled column widths');
      expect(p.run('Research').box.top - p.run('Sales').box.top, _near(7 * 9.84, .7));
      expect(p.run('2,511').box.right, _near(349.39 + 17.25, 1.5), reason: 'right-aligned number');
    }, skip: skip);

    test('PPTX launch: 16:9 pages, navy background, positioned title, bullets, picture, table style, italic note', () async {
      final pages = await convert('pptx_launch.pptx');
      expect(pages, hasLength(2));
      expect([pages[0].width, pages[0].height], [_near(720, .2), _near(405, .2)]);
      final s1 = pages[0];
      expect(s1.pixel(10, 10), _rgb(0xFF1F3A68));
      expect(s1.pixel(700, 395), _rgb(0xFF1F3A68));
      final title = s1.run('Product launch 2025');
      expect([title.font, title.size, title.argb, title.bold], [contains('Gelasio-Bold'), _near(40, .5), 0xFFFFFFFF, true]);
      expect(title.box.left, _near(60 + 7.2, 2.5), reason: 'xfrm x + inset');
      expect(title.box.top, _near(40 + 3.6, 6), reason: 'xfrm y + inset');
      final bullets = s1.runsWith('•').toList();
      expect(bullets, hasLength(3));
      expect(bullets.first.box.left, _near(67.2, 2.5));
      final faster = s1.run('Faster scanning');
      expect([faster.font, faster.size, faster.argb], [contains('Carlito'), _near(24, .3), 0xFFE0E0E0]);
      expect(faster.box.left, _near(67.2 + 36, 2.5), reason: 'text at marL');
      expect(s1.images.single.left, _near(520, 1));
      expect(s1.images.single.width, _near(400, 1));
      expect(s1.pixel(530, 170), _rgb(0xFFEBF2FF, 12), reason: 'picture drawn');
      final s2 = pages[1];
      expect(s2.pixel(10, 10), _rgb(0xFFFFFFFF), reason: 'white slide');
      final figures = s2.run('Figures');
      expect([figures.argb, figures.size, figures.font], [0xFF2E74B5, _near(32, .5), contains('LiberationSans')]);
      final region = s2.run('Region');
      expect([region.argb, region.bold], [0xFFFFFFFF, true]);
      expect(s2.pixel(region.box.right + 30, region.box.center.dy), _rgb(0xFF156082), reason: 'header row in accent1');
      final north = s2.run('North');
      expect(north.box.left, _near(60 + 7.2, 2.5));
      expect(north.argb, 0xFF000000);
      final band = s2.pixel(north.box.right + 30, north.box.center.dy);
      expect(band.$1 + band.$2 + band.$3, lessThan(760), reason: 'banded row tint $band');
      final note = s2.run('Totals grow');
      expect([note.font, note.italic, note.size], [contains('LiberationSerif-Italic'), true, _near(20, .3)]);
    }, skip: skip);

    test('PPTX agenda: 4:3, rounded filled shape with centred text, Arabic right-aligned, tinted second slide', () async {
      final pages = await convert('pptx_agenda.pptx');
      expect(pages, hasLength(2));
      expect([pages[0].width, pages[0].height], [_near(720, .2), _near(540, .2)]);
      final s1 = pages[0];
      expect(s1.pixel(100, 85), _rgb(0xFF2E74B5), reason: 'rounded rectangle fill');
      expect(s1.pixel(42, 42), _rgb(0xFFFFFFFF), reason: 'corner is rounded');
      final agenda = s1.run('Agenda');
      expect([agenda.argb, agenda.bold, agenda.size], [0xFFFFFFFF, true, _near(36, .5)]);
      expect(agenda.box.center.dx, _near(40 + 320, 4), reason: 'centred in the shape');
      expect(agenda.box.center.dy, _near(40 + 45, 6), reason: 'anchored in the middle');
      expect(s1.runsWith('•'), hasLength(4));
      expect(s1.run('Welcome').font, contains('Carlito'));
      final ar = s1.runs.firstWhere((r) => RegExp(r'[؀-ۿ]').hasMatch(r.text));
      expect(ar.box.right, _near(60 + 600 - 7.2, 5), reason: 'right-aligned Arabic');
      expect(ar.size, _near(24, .5));
      expect(ar.box.width, _near(212.7, 6), reason: "PowerPoint's Arial Arabic title is 212.7 pt wide (Noto Naskh set it ~229 pt)");
      final s2 = pages[1];
      expect(s2.pixel(10, 10), _rgb(0xFFDEEAF6));
      final thanks = s2.run('Thank you');
      expect([thanks.font, thanks.size], [contains('Gelasio'), _near(44, .5)]);
      expect(thanks.box.center.dx, _near(360, 5));
      expect(s2.images.single.left, _near(200, 1));
      final foot = s2.run('PDF NOVA - fixture deck');
      expect([foot.argb, foot.size], [0xFF808080, _near(12, .3)]);
      expect(foot.box.top, greaterThan(470));
    }, skip: skip);

    test('DOCX notes + charts + SmartArt: superscript marks, notes at the page bottom, bars / slices where Word draws them', () async {
      final pages = await convert('docx_charts.docx');
      expect(pages, hasLength(2), reason: 'the SmartArt moves to page 2, as in Word');
      final p1 = pages.first;
      // Footnote marks: superscript (smaller, raised) after "quarter" / "north".
      final text = p1.run('Revenue grew');
      final mark = p1.runs.firstWhere((r) => r.text == '1' && (r.box.top - text.box.top).abs() < 6);
      expect([mark.size, mark.box.left], [_near(7.15, .3), _near(text.box.right, 1.5)]);
      expect(mark.box.bottom, lessThan(text.box.bottom - 2), reason: 'raised, not a subscript');
      // Notes at the bottom of page 1, under a 2 in rule, ending at the bottom margin (1417 twips).
      final n1 = p1.run('Quarter ending 30 June'), n2 = p1.run('The northern region');
      expect([n1.size, n2.size], [_near(10, .2), _near(10, .2)]);
      expect(n2.box.top - n1.box.top, _near(12.2, .5), reason: 'FootnoteText: Calibri 10, single');
      expect(n2.box.bottom, closeTo(p1.height - 70.85, 4), reason: 'notes end at the bottom margin (Word: 771.1 pt)');
      expect(n1.box.left, _near(76.3, 1.5), reason: 'after the note number (Word: 76.34)');
      final ruleY = [for (var y = n1.box.top - 14; y < n1.box.top; y++) y].where((y) => p1.pixel(140, y).$1 < 128).toList();
      expect(ruleY, isNotEmpty, reason: 'separator rule above the notes');
      expect(ruleY.first, _near(741.5, 2), reason: "Word's rule at 741.5 pt");
      expect(p1.pixel(230, ruleY.first), _rgb(0xFFFFFFFF), reason: 'the rule is 2 in long');
      // Column chart (Word: plot 99.3–491.9 × 159.8–328.7, bar width 22): bars of 120 (blue) and 150 (orange) at North.
      expect(p1.run('Sales by region').box.center.dx, _near(286.85, 3));
      expect(p1.pixel(134.4, 210), _rgb(0xFF4472C4), reason: '2024 North bar (120)');
      expect(p1.pixel(134.4, 194), _rgb(0xFFFFFFFF), reason: 'above the 120 bar');
      expect(p1.pixel(162.4, 178), _rgb(0xFFED7D31), reason: '2025 North bar (150)');
      expect(p1.pixel(162.4, 164), _rgb(0xFFFFFFFF), reason: 'above the 150 bar');
      expect(p1.pixel(331, 300), _rgb(0xFF4472C4), reason: '2024 East bar (60) reaches 300 pt');
      expect(p1.pixel(331, 250), _rgb(0xFFFFFFFF), reason: 'East 2024 is short');
      for (final (label, x, y) in [('160', 91.06, 159.8), ('0', 91.06, 328.7), ('North', 148.4, 340.4), ('West', 442.85, 340.4), ('2024', 276.3, 360.3)]) {
        final r = p1.runs.firstWhere((r) => r.text == label && r.size < 10 && (r.box.center.dy - y).abs() < 6, orElse: () => throw StateError('no axis label $label'));
        expect(label == '160' || label == '0' ? r.box.right : r.box.center.dx, _near(x, 2.5), reason: '$label (Word: $x)');
        expect(r.box.center.dy, _near(y, 3), reason: '$label row');
      }
      // Pie (Word: centre 286.9, 531.5, r 88.5): slices clockwise from 12 o'clock, 45 / 30 / 25 %.
      expect(p1.pixel(287 + 60, 531), _rgb(0xFF4472C4), reason: 'Scanner, 3 o’clock');
      expect(p1.pixel(287 - 40, 531 + 40), _rgb(0xFFED7D31), reason: 'Converter, bottom left');
      expect(p1.pixel(287 - 40, 531 - 40), _rgb(0xFFA5A5A5), reason: 'Editor, top left');
      expect(p1.pixel(287 + 95, 531), _rgb(0xFFFFFFFF), reason: 'outside the radius');
      // Page 2: SmartArt list (accent1 rounded boxes with white 48 pt text) and the endnote.
      final p2 = pages[1];
      final plan = p2.run('Plan the rollout'), train = p2.run('Train the teams'), measure = p2.run('Measure the results');
      expect([plan.argb, plan.size, train.argb, measure.argb], [0xFFFFFFFF, _near(48, .5), 0xFF000000, 0xFFFFFFFF]);
      expect(plan.box.top < train.box.top && train.box.top < measure.box.top, isTrue);
      expect(p2.pixel(80, 85), _rgb(0xFF4472C4), reason: 'box fill');
      expect(plan.box.left, _near(92.7, 4), reason: 'Word: 92.69');
      final end = p2.run('See the annual report');
      expect(end.box.top, greaterThan(measure.box.bottom), reason: 'endnote at the document end');
      expect(p2.runs.any((r) => r.text == 'i' && (r.box.top - end.box.top).abs() < 4), isTrue, reason: 'lowerRoman endnote number');
    }, skip: skip);

    test('PPTX line chart + SmartArt process; other chart types become a labelled placeholder', () async {
      final pages = await convert('pptx_charts.pptx');
      expect(pages, hasLength(2));
      final s1 = pages.first;
      double y(String v) => s1.runs.firstWhere((r) => r.text == v && r.box.left < 70).box.center.dy;
      double x(String c) => s1.run(c).box.center.dx;
      (int, int, int) near(double px, double py) {
        // The line pixel closest in colour to the series within ±3 pt vertically.
        return [for (var d = -3.0; d <= 3; d++) s1.pixel(px, py + d)].reduce((a, b) => (a.$1 + a.$2 + a.$3) < (b.$1 + b.$2 + b.$3) ? a : b);
      }

      final y0 = y('0'), y50 = y('50');
      expect(y0 - y50, _near(317.08 - 116.12, 6), reason: 'value axis 0–50 spans the plot height (PowerPoint: 201 pt)');
      expect(x('Mar'), _near(369.7, 3), reason: 'category centres (PowerPoint: Mar at 369.7)');
      expect(near(x('Mar'), y0 + (y50 - y0) * 31 / 50), _rgb(0xFF156082, 40), reason: 'Phone line through 31 at Mar');
      expect(near(x('Apr'), y0 + (y50 - y0) * 12 / 50), _rgb(0xFFE97132, 40), reason: 'Tablet line through 12 at Apr');
      expect(['Users (thousands)', 'Phone', 'Tablet'].every(s1.has), isTrue);
      final s2 = pages.last;
      for (final t in ['Capture', 'Enhance', 'Export']) {
        expect(s2.run(t).argb, 0xFFFFFFFF, reason: '$t in white (fontRef lt1)');
      }
      expect(s2.run('Capture').box.center.dx, _near((61.34 + 142.28) / 2, 4), reason: 'PowerPoint: Capture centred at 101.8');
      expect(s2.pixel(101.8, 195), _rgb(0xFF156082), reason: 'process box fill');
      expect(s2.pixel(188, 219), _rgb(0xFFAAB6C1, 12), reason: 'arrow between the boxes');
      // A chart type the renderer does not draw: never an empty frame.
      final src = ZipDecoder().decodeBytes(File('$_fixtures/pptx_charts.pptx').readAsBytesSync());
      final out = Archive();
      for (final f in src.files) {
        final data = f.name == 'ppt/charts/chart1.xml' ? Uint8List.fromList(String.fromCharCodes(f.content).replaceAll('c:lineChart>', 'c:radarChart>').codeUnits) : f.content;
        out.addFile(ArchiveFile(f.name, data.length, data));
      }
      final radar = File('${dir.path}/radar.pptx')..writeAsBytesSync(ZipEncoder().encode(out));
      final pdf = await provider.convert(radar, DocFormat.pptx, DocFormat.pdf);
      final r1 = (await _inspect(pdf, dir, 'radar')).first;
      expect(r1.has('Users (thousands) (radar chart)'), isTrue, reason: r1.runs.join('\n'));
      expect(r1.pixel(360, 230), _rgb(0xFFF2F2F2, 3), reason: 'placeholder box');
    }, skip: skip);
  });
}
