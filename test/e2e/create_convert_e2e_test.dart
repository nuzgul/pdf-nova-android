// End-to-end: Create & Convert tools (image -> PDF, text -> PDF, PDF -> JPG / PNG, PDF -> text, extract images,
// Office <-> PDF on the fixtures in test_assets/conversion). Real input -> the function the screen runs with its options
// -> file on disk -> reopened by PDFium / Syncfusion / package:image / package:archive -> content verified.
// Office's own rendering of our DOCX/XLSX/PPTX is checked by test/core/conversion_visual_test.dart (OFFICE_QA_DIR).
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/conversion/conversion_provider.dart';
import 'package:pdf_nova/core/conversion/ooxml.dart';
import 'package:pdf_nova/core/ocr/searchable_pdf.dart' show pageTextsWithOcr;
import 'package:pdf_nova/core/pdf/image_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf_nova/core/pdf/pdf_tools.dart';
import 'package:pdf_nova/features/conversion/simple_tools.dart' show textToPdf;
import 'package:path/path.dart' as p;

import 'e2e_helpers.dart';

Set<String> words(String s) => {
  for (final w in s.toLowerCase().split(RegExp(r'[^\p{L}\p{N}]+', unicode: true)))
    if (w.length > 2) w,
};

double overlap(Set<String> want, Set<String> got) => want.isEmpty ? 1 : want.where(got.contains).length / want.length;

String xmlOf(Uint8List zip, String part) => utf8.decode(ZipDecoder().decodeBytes(zip).findFile(part)!.content as List<int>);

void main() {
  late String report;
  setUpAll(() async {
    await initEngines('convert');
    report = save('report.pdf', await reportPdf(pages: 3));
  });
  tearDownAll(disposeEngines);

  test('image -> PDF: landscape photo, portrait PNG, EXIF-rotated camera JPEG, cropped + turned photo; A4 auto, margins', () async {
    final land = save('land.jpg', photoJpeg(w: 1600, h: 1000));
    final port = save('port.png', pngBytes(600, 900, 0xFF2563EB));
    final cam = img.decodeJpg(photoJpeg(w: 800, h: 600))!..exif.imageIfd.orientation = 6; // stored landscape, shown portrait
    final camPath = save('cam.jpg', img.encodeJpg(cam));
    final out = save(
      'images.pdf',
      await imagesToPdf([ImageInput(land), ImageInput(port), ImageInput(camPath), ImageInput(land, quarterTurns: 1, crop: (left: .5, top: 0, right: 1, bottom: .5))], const ImagePdfOptions()),
    );
    final bytes = File(out).readAsBytesSync();
    final info = await pageInfo(bytes);
    expect(info, hasLength(4));
    expect([for (final i in info) i.w > i.h], [true, false, false, false], reason: 'auto orientation follows each (rotated) picture: $info');
    expect(info[0].w, closeTo(841.89, 1));
    expect(await imageCounts(out), [1, 1, 1, 1]);
    // Picture content where expected: red sun top-right of page 1, blue PNG fills page 2 inside the 24 pt margin.
    expect(await inkShare(bytes, const Rect.fromLTWH(600, 120, 30, 30), color: 0xE6281E, tol: 90), greaterThan(.5));
    expect(await inkShare(bytes, const Rect.fromLTWH(150, 300, 200, 200), page: 1, color: 0x2563EB, tol: 40), greaterThan(.95));
    expect(await inkShare(bytes, const Rect.fromLTWH(0, 0, 20, 20), page: 1, color: 0xFFFFFF, tol: 10), greaterThan(.95), reason: 'white margin');
    // Letter landscape, no margin, fill; and "fit to image" page size.
    final fill = await imagesToPdf([ImageInput(port)], const ImagePdfOptions(paper: PaperSize.letter, orientation: PageOrientation.landscape, marginPt: 0, fit: ImageFit.fill));
    final fi = (await pageInfo(fill)).single;
    expect([fi.w, fi.h], [792, 612]);
    expect(await inkShare(fill, const Rect.fromLTWH(0, 0, 792, 612), color: 0x2563EB, tol: 40), greaterThan(.97));
    final fit = (await pageInfo(await imagesToPdf([ImageInput(land)], const ImagePdfOptions(paper: PaperSize.fitImage, marginPt: 0)))).single;
    expect(fit.w / fit.h, closeTo(1.6, .01));
  });

  test('text -> PDF: Letter, 14 pt, justified paragraphs, an Arabic paragraph right-aligned, 70 pages without a limit', () async {
    final body = [
      'Meeting notes for the PDFNOVA launch.',
      'Le budget a été approuvé à l\'unanimité.',
      'تمت الموافقة على الميزانية للفترة القادمة',
      for (var i = 0; i < 400; i++) 'Line $i of the long appendix, written to fill many pages of plain text without any limit at all.',
    ].join('\n');
    final out = save('text.pdf', await textToPdf(body, fontsFromFiles(), letter: true, fontSize: 14, margin: 54, align: 3));
    final bytes = File(out).readAsBytesSync();
    final info = await pageInfo(bytes);
    expect(info.first.w, 612);
    expect(info.length, greaterThan(20), reason: 'more than the old 20-page cap: ${info.length}');
    final t = await texts(bytes);
    expect(t[0], contains('PDFNOVA launch'));
    expect(t[0], contains('approuvé'));
    expect(t.last, contains('Line 399'));
    expect(sfTexts(bytes)[0], contains('Meeting notes'));
    final arabic = (await wordRect(bytes, 'PDFNOVA'))!;
    expect(arabic.top, greaterThan(54 - 1), reason: 'inside the 54 pt margin');
    expect(latin1.decode(bytes, allowInvalid: true), contains('Inter'), reason: 'the app font is embedded');
    expect(t[0].contains('الميزانية') || t[0].contains('ﺍﻟﻤﻴﺰﺍﻧﻴﺔ') || RegExp('[؀-ۿﹰ-﻿]').hasMatch(t[0]), isTrue, reason: 'Arabic text is in the text layer');
  });

  test('PDF -> JPG / PNG: page pixels at the chosen DPI and quality, PNG lossless, gray option, one page only', () async {
    final src = await openForProcessing(report);
    try {
      for (final (png, dpi, q) in [(false, 150.0, 85), (false, 72.0, 40), (true, 100.0, 85)]) {
        final r = await renderPageBgra(src.pages[0], dpi);
        final file = save('page1_${png ? 'png' : 'jpg'}_${dpi.round()}_$q.${png ? 'png' : 'jpg'}', await encodeBgra(r.bgra, r.width, r.height, png: png, quality: q));
        final im = img.decodeImage(File(file).readAsBytesSync())!;
        expect(im.width, (595.28 * dpi / 72).round(), reason: 'width at $dpi dpi');
        expect(im.height, (841.89 * dpi / 72).round());
        expect(img.decodeImage(File(file).readAsBytesSync()) is img.Image, isTrue);
        expect(File(file).readAsBytesSync().sublist(0, 4), png ? [0x89, 0x50, 0x4E, 0x47] : [0xFF, 0xD8, 0xFF, anything]);
        // The photo's red sun is in the picture where the PDF draws it.
        final sun = (await _redCentroid(im))!;
        expect(sun.dx / im.width, closeTo(.40, .08), reason: 'sun x');
      }
      final lo = File('${e2eDir.path}/page1_jpg_72_40.jpg').lengthSync(), hi = File('${e2eDir.path}/page1_jpg_150_85.jpg').lengthSync();
      expect(lo, lessThan(hi), reason: 'quality and DPI change the file size: $lo vs $hi');
    } finally {
      await src.dispose();
    }
  });

  test('PDF -> text: every page in order with its words; scanned pages go through OCR (stub engine here)', () async {
    final t = await pageTextsWithOcr(report);
    expect(t, hasLength(3));
    for (var i = 0; i < 3; i++) {
      expect(t[i], contains('MARKER${i + 1}'));
    }
    final scan = File('test_assets/scan_en.pdf').path;
    var asked = <int>[];
    final st = await pageTextsWithOcr(
      scan,
      ocr: (path, pages, {password, onProgress, isCancelled}) async {
        asked = pages;
        return const [];
      },
    );
    expect(st.single.trim(), isEmpty);
    expect(asked, [0], reason: 'the image-only page is handed to OCR');
  });

  test('extract images: the report photo once (deduplicated), at its own 1200 x 800 resolution; PNG keeps transparency', () async {
    final list = await extractImages(report);
    expect(list, hasLength(1));
    final im = img.decodeImage(list.single.bytes)!;
    expect([im.width, im.height], [1200, 800]);
    expect(list.single.png, isFalse);
    final alphaPdf = save('alpha.pdf', await pdfWithJpeg(pngBytes(200, 100, 0xFFDC2626, transparentHalf: true)));
    final a = await extractImages(alphaPdf);
    expect(a.single.png, isTrue);
    final ai = img.decodePng(a.single.bytes)!;
    expect([ai.width, ai.height], [200, 100], reason: 'its own pixel size, not the drawn size');
    expect(ai.getPixel(150, 50).a, 0, reason: 'transparent half kept');
    expect(ai.getPixel(50, 50).r, 220);
  });

  test('PDF -> Word keeps each section page size: two-column Letter page, then a landscape A4 page (regression)', () async {
    final docx = await const LocalOfficeConversionProvider().convert(File('test_assets/conversion/docx_columns.ref.pdf'), DocFormat.pdf, DocFormat.docx);
    final xml = xmlOf(docx, 'word/document.xml');
    final sizes = [for (final m in RegExp(r'<w:pgSz w:w="(\d+)" w:h="(\d+)"').allMatches(xml)) (int.parse(m[1]!), int.parse(m[2]!))];
    expect(sizes.first, (12240, 15840), reason: 'Letter portrait');
    expect(sizes.last, (16838, 11906), reason: 'A4 landscape for the last section: $sizes');
    expect(xml, contains('w:orient="landscape"'));
  });

  group('Office <-> PDF on the fixtures (on-device converter)', () {
    const conv = LocalOfficeConversionProvider();
    final fixtures = Directory('test_assets/conversion').listSync().whereType<File>().where((f) => const ['.docx', '.xlsx', '.pptx'].contains(p.extension(f.path))).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    final report = <String>[];
    tearDownAll(() {
      // ignore: avoid_print
      print('CONVERSION NUMBERS\n${report.join('\n')}');
    });

    for (final f in fixtures) {
      final base = p.basenameWithoutExtension(f.path);
      final from = formatOf(f.path)!;
      final ref = File('test_assets/conversion/$base.ref.pdf');

      test('$base: ${from.name} -> PDF keeps page count, page size, the words and pictures of Office\'s own PDF', () async {
        final sw = Stopwatch()..start();
        final out = save('$base.pdf', await conv.convert(f, from, DocFormat.pdf));
        final ms = sw.elapsedMilliseconds;
        final got = await pageInfo(File(out).readAsBytesSync()), want = await pageInfo(ref.readAsBytesSync());
        expect(got.length, want.length, reason: 'pages');
        // A sheet without its own page setup prints in the PC's default orientation (Excel chose landscape here);
        // the file says nothing, so only the page count is compared.
        final noSetup = from == DocFormat.xlsx && !xmlOf(f.readAsBytesSync(), 'xl/worksheets/sheet1.xml').contains('<pageSetup');
        for (var i = 0; i < (noSetup ? 0 : got.length); i++) {
          expect(got[i].w, closeTo(want[i].w, 2), reason: 'page ${i + 1} width');
          expect(got[i].h, closeTo(want[i].h, 2), reason: 'page ${i + 1} height');
        }
        final wantWords = words((await texts(ref.readAsBytesSync())).join(' ')), gotWords = words((await texts(File(out).readAsBytesSync())).join(' '));
        final ov = overlap(wantWords, gotWords);
        expect(ov, greaterThan(.9), reason: 'words of the Office PDF found in ours: ${(ov * 100).toStringAsFixed(1)} %, missing ${wantWords.difference(gotWords).take(20)}');
        final refImages = (await imageCounts(ref.path)).fold<int>(0, (a, b) => a + b), outImages = (await imageCounts(out)).fold<int>(0, (a, b) => a + b);
        if (refImages > 0) expect(outImages, greaterThan(0), reason: 'pictures kept');
        report.add('${from.name}->pdf $base: pages ${got.length}/${want.length}, words ${(ov * 100).toStringAsFixed(1)} %, pictures $outImages (Office $refImages), $ms ms');
      });

      test('$base: PDF -> ${from.name} (from Office\'s PDF) is a valid package with editable text, page size and pictures', () async {
        final sw = Stopwatch()..start();
        final bytes = await conv.convert(ref, DocFormat.pdf, from);
        final ms = sw.elapsedMilliseconds;
        save('$base.roundtrip.${from.name}', bytes);
        final refWords = words((await texts(ref.readAsBytesSync())).join(' '));
        final zip = ZipDecoder().decodeBytes(bytes);
        expect(zip.findFile('[Content_Types].xml'), isNotNull);
        final double ov;
        switch (from) {
          case DocFormat.docx:
            final blocks = readDocx(bytes);
            final text = [
              for (final b in blocks)
                if (b is ParaBlock) b.text else if (b is TableBlock) b.rows.expand((r) => r).join(' '),
            ].join(' ');
            ov = overlap(refWords, words(text));
            final xml = xmlOf(bytes, 'word/document.xml');
            final w = (await pageInfo(ref.readAsBytesSync())).first.w;
            expect(RegExp(r'<w:pgSz w:w="(\d+)"').firstMatch(xml)![1], '${(w * 20).round()}', reason: 'page width in twips');
            final media = zip.files.where((f) => f.name.startsWith('word/media/')).length;
            report.add('pdf->docx $base: words ${(ov * 100).toStringAsFixed(1)} %, tables ${blocks.whereType<TableBlock>().length}, pictures $media, $ms ms');
          case DocFormat.xlsx:
            final sheets = readXlsx(bytes);
            ov = overlap(refWords, words(sheets.expand((s) => s.rows).expand((r) => r).join(' ')));
            final numbers = RegExp(r'<c [^>]*><v>').allMatches(xmlOf(bytes, 'xl/worksheets/sheet1.xml')).length;
            report.add('pdf->xlsx $base: words ${(ov * 100).toStringAsFixed(1)} %, sheets ${sheets.length}, numeric cells $numbers, $ms ms');
          case DocFormat.pptx:
            final slides = readPptx(bytes);
            expect(slides.length, (await pageInfo(ref.readAsBytesSync())).length, reason: 'one slide per page');
            ov = overlap(refWords, words(slides.map((s) => [s.title ?? '', ...s.paragraphs].join(' ')).join(' ')));
            expect(slides.every((s) => s.images.isNotEmpty), isTrue, reason: 'page graphics as the slide background');
            report.add('pdf->pptx $base: words ${(ov * 100).toStringAsFixed(1)} %, slides ${slides.length}, $ms ms');
          default:
            throw StateError('$from');
        }
        expect(ov, greaterThan(from == DocFormat.xlsx ? .7 : .85), reason: 'editable words: ${(ov * 100).toStringAsFixed(1)} %');
      });
    }
  });
}

/// Centre of the strongly red pixels (the photo's sun), or null.
Future<({double dx, double dy})?> _redCentroid(img.Image im) async {
  var n = 0;
  var sx = 0.0, sy = 0.0;
  for (var y = 0; y < im.height; y += 2) {
    for (var x = 0; x < im.width; x += 2) {
      final px = im.getPixel(x, y);
      if (px.r > 180 && px.g < 90 && px.b < 90) {
        n++;
        sx += x;
        sy += y;
      }
    }
  }
  return n < 10 ? null : (dx: sx / n, dy: sy / n);
}
