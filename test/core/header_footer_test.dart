import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/pdf/header_footer.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart' show Fonts;
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

import 'pdf_tools_sf_test.dart' show threePages;

final _logo = Uint8List.fromList(img.encodePng(img.Image(width: 60, height: 20)..clear(img.ColorRgb8(79, 70, 229))));

const _footer = [HfZone(content: HfContent.fileName), HfZone(content: HfContent.pageOfTotal), HfZone(content: HfContent.date)];

void main() {
  final header = [HfZone(content: HfContent.image, image: _logo), const HfZone(content: HfContent.text, text: 'CONFIDENTIAL'), const HfZone(content: HfContent.text, text: 'Project {total}')];

  test('three zones each: left, centre, right with resolved content', () {
    final s = HeaderFooterSpec(header: header, footer: _footer, fileName: 'plan.pdf', dateText: '25 Sep 2026');
    final d = hfDrawsFor(s, 2, 14);
    expect([for (final x in d.where((x) => x.header)) (x.zone, x.text ?? 'image')], [(0, 'image'), (1, 'CONFIDENTIAL'), (2, 'Project 14')]);
    expect([for (final x in d.where((x) => !x.header)) (x.zone, x.text)], [(0, 'plan.pdf'), (1, 'Page 2 of 14'), (2, '25 Sep 2026')]);
  });

  test('blank zones draw nothing; page number and total pages', () {
    const s = HeaderFooterSpec(
      footer: [
        HfZone(content: HfContent.pageNumber),
        HfZone(),
        HfZone(content: HfContent.totalPages),
      ],
    );
    expect([for (final x in hfDrawsFor(s, 3, 9)) (x.zone, x.text)], [(0, '3'), (2, '9')]);
    expect(const HeaderFooterSpec().isEmpty, isTrue);
    expect(
      const HeaderFooterSpec(
        header: [
          HfZone(content: HfContent.text, text: '  '),
          HfZone(),
          HfZone(content: HfContent.image),
        ],
      ).isEmpty,
      isTrue,
    );
  });

  test('different first page, page range and mirrored even pages', () {
    const s = HeaderFooterSpec(footer: _footer, skipFirst: true, mirrorEven: true, fileName: 'a.pdf', dateText: 'today', pages: {1, 2, 3});
    expect(hfDrawsFor(s, 1, 4), isEmpty, reason: 'nothing on the cover');
    expect(hfDrawsFor(s, 4, 4), isEmpty, reason: 'outside the range');
    expect(hfDrawsFor(s, 3, 4).firstWhere((d) => d.text == 'a.pdf').zone, 0);
    expect(hfDrawsFor(s, 2, 4).firstWhere((d) => d.text == 'a.pdf').zone, 2, reason: 'left and right swap on even pages');
  });

  test('bands sit inside the margins; zones align left, centre and right', () {
    const page = Size(600, 800);
    final top = hfBand(page, header: true, margin: 30, band: 20);
    final bottom = hfBand(page, header: false, margin: 30, band: 20);
    expect(top, const Rect.fromLTWH(30, 30, 540, 20));
    expect(bottom, const Rect.fromLTWH(30, 750, 540, 20));
    expect(hfPlace(top, 0, 100, 10).left, 30);
    expect(hfPlace(top, 1, 100, 10).center.dx, 300);
    expect(hfPlace(top, 2, 100, 10).right, 570);
    expect(hfPlace(top, 1, 100, 10).center.dy, top.center.dy);
  });

  test('export: header text, logo and "Page X of Y" land on the pages', () async {
    final fonts = Fonts(await File('assets/fonts/Inter-Regular.ttf').readAsBytes(), await File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytes());
    final src = await threePages();
    final out = await applyHeaderFooter(src, fonts, HeaderFooterSpec(header: header, footer: _footer, fileName: 'plan.pdf', dateText: '25 Sep 2026', skipFirst: true), password: null);
    final doc = sf.PdfDocument(inputBytes: out);
    final extractor = sf.PdfTextExtractor(doc);
    final p1 = extractor.extractText(startPageIndex: 0, endPageIndex: 0);
    final p2 = extractor.extractText(startPageIndex: 1, endPageIndex: 1);
    doc.dispose();
    expect(p1, isNot(contains('CONFIDENTIAL')), reason: 'different first page');
    for (final t in ['CONFIDENTIAL', 'Project 3', 'plan.pdf', 'Page 2 of 3', '25 Sep 2026']) {
      expect(p2, contains(t));
    }
    expect(RegExp('/Subtype\\s*/Image').allMatches(String.fromCharCodes(out)).length, greaterThan(RegExp('/Subtype\\s*/Image').allMatches(String.fromCharCodes(src)).length));
  });

  test('every font in the picker exports with its own font, in regular and bold, text still extractable', () async {
    final fonts = Fonts(await File('assets/fonts/Inter-Regular.ttf').readAsBytes(), await File('assets/fonts/NotoNaskhArabic-Regular.ttf').readAsBytes());
    final src = await threePages();
    const expected = {
      HfFont.sans: 'Inter',
      HfFont.arial: 'Arimo',
      HfFont.helvetica: 'Helvetica',
      HfFont.serif: 'Times',
      HfFont.georgia: 'Gelasio',
      HfFont.mono: 'Courier',
      HfFont.roboto: 'Roboto',
      HfFont.openSans: 'OpenSans',
      HfFont.lato: 'Lato',
      HfFont.montserrat: 'Montserrat',
    };
    expect(expected.keys.toSet(), HfFont.values.toSet());
    for (final f in HfFont.values) {
      for (final bold in [false, true]) {
        final files = hfFontFiles(f);
        final spec = HeaderFooterSpec(
          footer: const [
            HfZone(),
            HfZone(content: HfContent.text, text: 'Quarterly report'),
            HfZone(),
          ],
          font: f,
          bold: bold,
        );
        final out = await applyHeaderFooter(src, fonts, spec, font: files == null ? null : await File(bold ? files.$2 : files.$1).readAsBytes(), fallback: fonts.latin);
        final doc = sf.PdfDocument(inputBytes: out);
        final line = sf.PdfTextExtractor(doc).extractTextLines(startPageIndex: 0, endPageIndex: 0).firstWhere((l) => l.text.contains('Quarterly report'));
        expect(line.fontName.replaceAll(' ', ''), contains(expected[f]), reason: '$f bold=$bold');
        expect(line.fontStyle.contains(sf.PdfFontStyle.bold) || line.fontName.contains('Bold'), bold, reason: '$f bold=$bold (${line.fontName})');
        doc.dispose();
      }
    }
  });
}
