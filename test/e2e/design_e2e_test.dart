// End-to-end: Design tools (watermark, page numbers, header & footer, stamp, letterhead). Real input -> the engine
// call the screen makes with its spec -> file on disk -> reopened by PDFium (positions, pixels) and Syncfusion (text).
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/pdf/header_footer.dart';
import 'package:pdf_nova/core/pdf/letterhead_gen.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdf_tools.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart';
import 'package:pdf_nova/features/page_organizer/crop_screen.dart' show cropPdf;

import 'e2e_helpers.dart';

void main() {
  late String report;
  late Fonts fonts;
  const a4w = 595.28, a4h = 841.89;
  setUpAll(() async {
    await initEngines('design');
    report = save('report.pdf', await reportPdf(pages: 3));
    fonts = fontsFromFiles();
  });
  tearDownAll(disposeEngines);

  test('watermark: diagonal red CONFIDENTIAL on every page, behind-the-text look, original text intact', () async {
    const spec = DesignSpec(kind: DesignKind.watermark, text: 'CONFIDENTIAL', fontSize: 60, color: 0xFFDC2626, opacity: .3, angle: 45);
    final out = save('wm.pdf', await applyDesign(File(report).readAsBytesSync(), fonts, spec));
    final bytes = File(out).readAsBytesSync();
    final t = await texts(bytes);
    for (var i = 0; i < 3; i++) {
      expect(t[i], contains('CONFIDENTIAL'), reason: 'page ${i + 1}');
      expect(t[i], contains('MARKER${i + 1}'), reason: 'original text kept');
      expect(sfTexts(bytes)[i], contains('CONFIDENTIAL'));
    }
    final r = (await wordRect(bytes, 'CONFIDENTIAL'))!;
    expect(r.center.dx, closeTo(a4w / 2, 30), reason: 'centred: $r');
    expect(r.center.dy, closeTo(a4h / 2, 30));
    expect(r.width, closeTo(r.height, r.width * .35), reason: '45 degrees: the run spans as much height as width ($r)');
    // Light red pixels (30 % opacity) at the centre; the photo/text are still visible elsewhere.
    expect(await inkShare(bytes, Rect.fromCenter(center: r.center, width: 60, height: 60), color: 0xF5BEBE, tol: 70), greaterThan(.02));
  });

  test('a stamp mixing Arabic and Latin keeps its Latin letters (Noto Naskh has none)', () async {
    // Audit 2026-11-21: the whole string was drawn in Noto Naskh, so "example.com" vanished from the PDF.
    // Judged on the rendered page: the text layer keeps the characters even when no glyph is drawn.
    const spec = DesignSpec(kind: DesignKind.watermark, text: 'example.com • ١٨ نوفمبر', fontSize: 40, angle: 0, color: 0xFF000000, opacity: 1);
    final blank = pw.Document()..addPage(pw.Page(build: (_) => pw.SizedBox()));
    final out = await applyDesign(await blank.save(), fonts, spec);
    final r = (await wordRect(out, 'example'))!;
    expect(await inkShare(out, r.inflate(2), dark: 128), greaterThan(.05), reason: 'the Latin letters are drawn: $r');
  });

  test('watermark: tiled, logo picture, multiply underlay and a page range', () async {
    final tiled = await applyDesign(File(report).readAsBytesSync(), fonts, const DesignSpec(kind: DesignKind.watermark, text: 'DRAFT', tiled: true, fontSize: 30));
    expect(RegExp('DRAFT').allMatches((await texts(tiled))[0]).length, 6, reason: '2 x 3 grid');
    final logo = await applyDesign(File(report).readAsBytesSync(), fonts, DesignSpec(kind: DesignKind.watermark, image: pngBytes(200, 100, 0xFF2563EB), imageScale: .4));
    final logoPath = save('wm_logo.pdf', logo);
    expect(await imageCounts(logoPath), [2, 2, 2], reason: 'photo + logo on every page');
    expect(await inkShare(logo, Rect.fromCenter(center: const Offset(a4w / 2, a4h / 2), width: 40, height: 20), color: 0xBCCDF8, tol: 80), greaterThan(.5), reason: 'light blue logo at 25 %');
    // Audit 2026-11-21: a GIF / BMP / WEBP logo (the picker offers them) previewed, then failed on Apply.
    final gif = img.encodeGif(img.Image(width: 60, height: 30)..clear(img.ColorRgb8(37, 99, 235)));
    final gifLogo = save('wm_gif.pdf', await applyDesign(File(report).readAsBytesSync(), fonts, DesignSpec(kind: DesignKind.watermark, image: gif, imageScale: .4)));
    expect(await imageCounts(gifLogo), [2, 2, 2], reason: 'a GIF logo is drawn too');
    final ranged = await applyDesign(File(report).readAsBytesSync(), fonts, const DesignSpec(kind: DesignKind.watermark, text: 'COPY', pages: {1, 3}, underlay: true));
    final rt = await texts(ranged);
    expect([for (final p in rt) p.contains('COPY')], [true, false, true]);
    expect(allStreams(ranged), contains('/Multiply'), reason: 'underlay = multiply blend');
  });

  test('page numbers: "Page N of M" bottom centre, Roman from page 2, Times font, custom pattern', () async {
    final out = save(
      'numbers.pdf',
      await applyDesign(
        File(report).readAsBytesSync(),
        fonts,
        const DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.pageNOfTotal, position: MarkPosition.bottomCenter, fontSize: 11, color: 0xFF000000, opacity: 1),
      ),
    );
    final bytes = File(out).readAsBytesSync();
    final t = await texts(bytes);
    for (var i = 1; i <= 3; i++) {
      expect(t[i - 1], contains('Page $i of 3'));
    }
    final r = (await wordRect(bytes, 'Page 2 of 3', page: 1))!;
    expect(r.center.dx, closeTo(a4w / 2, 10));
    expect(r.bottom, greaterThan(a4h - 40), reason: 'bottom band: $r');
    final roman = await texts(
      await applyDesign(
        File(report).readAsBytesSync(),
        fonts,
        const DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.roman, startPage: 2, numberFont: NumberFont.times, position: MarkPosition.bottomRight),
      ),
    );
    expect(roman[0], isNot(matches(RegExp(r'\bI\b'))));
    expect(roman[1], contains('I'));
    expect(roman[2], contains('II'));
    final timesOut = await applyDesign(File(report).readAsBytesSync(), fonts, const DesignSpec(kind: DesignKind.pageNumbers, numberFont: NumberFont.times));
    expect(allStreams(timesOut), contains('Times-Roman'), reason: 'standard Times face, nothing embedded');
    final custom = await texts(
      await applyDesign(
        File(report).readAsBytesSync(),
        fonts,
        const DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.custom, customPattern: 'DOC-REF {n}/{total}', startNumber: 10),
      ),
    );
    expect(custom[2], contains('DOC-REF 12/12'));
  });

  test('page numbers and watermark on a page turned 90 degrees land upright in the displayed page', () async {
    final turned = save('turned.pdf', await reorganizePdf(report, const [PageSpec(1), PageSpec(2, quarterTurns: 1)]));
    final out = await applyDesign(
      File(turned).readAsBytesSync(),
      fonts,
      const DesignSpec(kind: DesignKind.pageNumbers, numberFormat: NumberFormatKind.custom, customPattern: 'Folio {n}', position: MarkPosition.bottomCenter, fontSize: 12),
    );
    final info = await pageInfo(out);
    expect(info[1].w, closeTo(a4h, 1), reason: 'displayed landscape');
    final r = (await wordRect(out, 'Folio 2', page: 1))!;
    expect(r.width, greaterThan(r.height), reason: 'upright text on the displayed page: $r');
    expect(r.center.dx, closeTo(a4h / 2, 15), reason: 'centred on the displayed width: $r');
    expect(r.bottom, greaterThan(a4w - 45), reason: 'at the displayed bottom: $r');
    final wm = await applyDesign(File(turned).readAsBytesSync(), fonts, const DesignSpec(kind: DesignKind.stamp, text: 'PAID', angle: 0, at: (.25, .25), fontSize: 20));
    final s = (await wordRect(wm, 'PAID', page: 1))!;
    expect(s.width, greaterThan(s.height), reason: 'upright stamp: $s');
    expect(s.center.dx, closeTo(a4h * .25, 10));
    expect(s.center.dy, closeTo(a4w * .25, 10));
  });

  test('page numbers on a cropped page (a middle area kept) stay centred inside the visible page', () async {
    final cropped = save('cropped_bottom.pdf', await cropPdf(report, const Rect.fromLTRB(.2, .3, .8, .9)));
    final out = await applyDesign(
      File(cropped).readAsBytesSync(),
      fonts,
      const DesignSpec(
        kind: DesignKind.pageNumbers,
        numberFormat: NumberFormatKind.custom,
        customPattern: 'Folio {n}',
        position: MarkPosition.bottomCenter,
        fontSize: 12,
        color: 0xFF000000,
        opacity: 1,
      ),
    );
    final info = await pageInfo(out);
    final r = await wordRect(out, 'Folio 1');
    expect(r, isNotNull);
    expect(r!.bottom, lessThan(info[0].h), reason: 'inside the visible page: $r in ${info[0]}');
    expect(r.bottom, greaterThan(info[0].h - 45), reason: 'at its bottom: $r in ${info[0]}');
    expect(r.center.dx, closeTo(info[0].w / 2, 10), reason: 'centred on the visible width');
    expect(await inkShare(out, r.inflate(1), dark: 160), greaterThan(.05), reason: 'visible (not clipped by the crop box)');
  });

  test('stamp: framed APPROVED where it was dragged (70 % across, 20 % down)', () async {
    final out = save(
      'stamp.pdf',
      await applyDesign(
        File(report).readAsBytesSync(),
        fonts,
        const DesignSpec(kind: DesignKind.stamp, text: 'APPROVED', fontSize: 28, color: 0xFF0E9F6E, opacity: 1, angle: 0, at: (.7, .2), pages: {1}),
      ),
    );
    final bytes = File(out).readAsBytesSync();
    final r = (await wordRect(bytes, 'APPROVED'))!;
    expect(r.center.dx, closeTo(a4w * .7, 8));
    expect(r.center.dy, closeTo(a4h * .2, 8));
    // The frame: green pixels just outside the word.
    expect(await inkShare(bytes, Rect.fromLTRB(r.left - 20, r.top - 20, r.right + 20, r.top - 6), color: 0x0E9F6E, tol: 60), greaterThan(.02));
    expect((await texts(bytes))[1], isNot(contains('APPROVED')), reason: 'page 1 only');
  });

  test('header & footer: three zones, tokens, logo, different first page, mirrored even pages', () async {
    final spec = HeaderFooterSpec(
      header: [
        const HfZone(content: HfContent.text, text: 'ACME Corp'),
        const HfZone(),
        HfZone(content: HfContent.image, image: pngBytes(120, 40, 0xFF0E9F6E)),
      ],
      footer: const [
        HfZone(content: HfContent.fileName),
        HfZone(content: HfContent.pageOfTotal),
        HfZone(content: HfContent.date),
      ],
      fileName: 'report.pdf',
      dateText: '03 Oct 2026',
      skipFirst: true,
      mirrorEven: true,
      divider: true,
    );
    final files = await loadHfFonts(spec);
    final out = save('hf.pdf', await applyHeaderFooter(File(report).readAsBytesSync(), fonts, spec, font: files.font, fallback: files.fallback));
    final bytes = File(out).readAsBytesSync();
    final t = sfTexts(bytes);
    expect(t[0], isNot(contains('ACME Corp')), reason: 'different first page');
    for (final w in ['ACME Corp', 'report.pdf', 'Page 3 of 3', '03 Oct 2026']) {
      expect(t[2], contains(w));
    }
    // Page 3 (odd): header text left, footer file name left, date right. Page 2 (even, mirrored): swapped.
    final head3 = (await wordRect(bytes, 'ACME', page: 2))!, head2 = (await wordRect(bytes, 'ACME', page: 1))!;
    expect(head3.left, lessThan(a4w / 3));
    expect(head3.top, lessThan(60));
    expect(head2.right, greaterThan(a4w * 2 / 3), reason: 'mirrored on the even page');
    final page3 = (await wordRect(bytes, 'Page 3 of 3', page: 2))!;
    expect(page3.center.dx, closeTo(a4w / 2, 15));
    expect(page3.bottom, greaterThan(a4h - 60));
    expect(await imageCounts(out), [1, 2, 2], reason: 'logo on pages 2 and 3');
  });

  test('header & footer on a page turned 90 degrees: header at the top of the displayed page', () async {
    final turned = save('turned_hf.pdf', await reorganizePdf(report, const [PageSpec(1, quarterTurns: 1)]));
    const spec = HeaderFooterSpec(
      header: [
        HfZone(content: HfContent.text, text: 'Top Left Header'),
        HfZone(),
        HfZone(),
      ],
    );
    final files = await loadHfFonts(spec);
    final out = await applyHeaderFooter(File(turned).readAsBytesSync(), fonts, spec, font: files.font, fallback: files.fallback);
    final r = (await wordRect(out, 'Top Left Header'))!;
    expect(r.width, greaterThan(r.height), reason: 'upright: $r');
    expect(r.top, lessThan(60), reason: 'top of the displayed page: $r');
    expect(r.left, lessThan(80));
  });

  test('letterhead: generated header behind page 1 only; a PDF letterhead and a picture behind every page', () async {
    final head = await generateLetterhead(LetterheadStyle.header, fonts, width: a4w, height: a4h, title: 'NOVA Industries', subtitle: 'Tunis, Tunisia');
    final out = save('lh.pdf', await addLetterhead(report, letterheadPdf: head, firstPageOnly: true));
    final bytes = File(out).readAsBytesSync();
    final t = await texts(bytes);
    expect(t[0], allOf(contains('NOVA Industries'), contains('MARKER1')));
    expect(t[1], isNot(contains('NOVA Industries')));
    // Behind the content: the report heading is still drawn on top (dark ink at the heading).
    final heading = (await wordRect(bytes, 'Section'))!;
    expect(await inkShare(bytes, heading, dark: 160), greaterThan(.05));
    final pic = await addLetterhead(report, imageBytes: pngBytes(595, 60, 0xFFFDE047));
    final pt = await texts(pic);
    expect(pt[2], contains('MARKER3'));
    expect(await imageCounts(save('lh_pic.pdf', pic)), [2, 2, 2]);
    // The frame preset is a double border with corner squares (no text): ink along the left edge of every page.
    final framed = await addLetterhead(
      report,
      letterheadPdf: await generateLetterhead(LetterheadStyle.frame, fonts, width: a4w, height: a4h, color: 0xFF3525CD),
    );
    expect(await inkShare(framed, const Rect.fromLTWH(16, 100, 4, 600), page: 2, dark: 245), greaterThan(.2));
    expect((await texts(framed))[2], contains('MARKER3'));

    // Audit 2026-11-21: on a page turned in Organize (/Rotate 90) the band was drawn along a side edge.
    final turned = save('turned.pdf', await reorganizePdf(report, const [PageSpec(1, quarterTurns: 1)]));
    final band = await addLetterhead(turned, imageBytes: pngBytes(842, 40, 0xFFDC2626));
    expect(await inkShare(band, const Rect.fromLTWH(20, 2, 800, 8), color: 0xDC2626, tol: 90), greaterThan(.8), reason: 'red across the displayed top');
    expect(await inkShare(band, const Rect.fromLTWH(2, 120, 8, 400), color: 0xDC2626, tol: 90), lessThan(.1), reason: 'not down the side');
    final lhTurned = await addLetterhead(turned, letterheadPdf: await generateLetterhead(LetterheadStyle.frame, fonts, width: a4h, height: a4w, color: 0xFF3525CD));
    expect(await inkShare(lhTurned, const Rect.fromLTWH(100, 16, 600, 4), dark: 245), greaterThan(.2), reason: 'the frame follows the displayed page');
  });
}
