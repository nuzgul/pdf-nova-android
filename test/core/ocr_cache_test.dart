// One recognition per page (round 6, item 18) and AI extraction once per document version (item 19), host PDFium:
// a scanned page is read by a counting fake engine once, then reused by Searchable PDF, OCR Text, Edit Text's OCR
// fallback, the AI / Read Aloud / conversion text path and search; another language, a sharper reading or an edited
// file is read again. The AI corpus (page texts, passages, BM25 index) is built once per document version.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ai/doc_index.dart';
import 'package:pdf_nova/core/ocr/editable_ocr.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/ocr/searchable_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import 'ocr_edit_fixture.dart';

void main() {
  late Directory tmp;
  late Uint8List src;
  late List<({String text, Rect box})> boxes;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    tmp = Directory.systemTemp.createTempSync('ocr_cache');
    src = await sourcePdf();
    boxes = await sourceBoxes(src);
  });

  tearDownAll(() => tmp.deleteSync(recursive: true));

  test('a scanned page is recognised once and reused by every OCR consumer; language, DPI and edits invalidate', () async {
    final path = (await File('${tmp.path}/scan.pdf').writeAsBytes(await imageOnlyPdf(src))).path;
    final fake = FakeOcrEngine(boxes, dpi: 300);
    final service = OcrService(latin: fake, arabic: fake);
    Future<List<PageOcr>> scanOcr(String p, List<int> pages, {String? password, void Function(int, int)? onProgress, bool Function()? isCancelled}) async =>
        (await ocrPdf(p, service: service, language: OcrLanguage.en, workDir: tmp, onlyPages: pages, skipPagesWithText: false)).pages;

    // 1. Searchable PDF (OCR tool, contrast clean-up on): the only recognition.
    final r = await ocrPdf(path, service: service, language: OcrLanguage.en, workDir: tmp, enhance: true);
    final out = await applyTextLayer(path, r.pages);
    await verifySearchable(out, r.pages);
    final doc = await PdfDocument.openData(out);
    expect(await pageText(doc.pages.first), contains('accounting'), reason: 'the searchable output carries the words');
    await doc.dispose();
    expect(fake.calls, 1);

    // 2. OCR Text on the same file.
    final t = await ocrPdf(path, service: service, language: OcrLanguage.en, workDir: tmp, skipPagesWithText: false, enhance: true);
    expect(t.pages.single.ocr.text, contains('Quarterly Report'));
    expect(fake.calls, 1, reason: 'OCR Text reused the reading');

    // 3. Edit Text → "Make text editable with OCR" at 150 DPI: the 300 DPI reading, its boxes moved to that rendering,
    // gives the same editable lines as recognising the 150 DPI rendering directly.
    final edit = (await recognizeForEdit(path, [0], service: service, language: OcrLanguage.en, workDir: tmp, cache: EditableOcrCache(), dpi: 150))[0]!;
    expect(fake.calls, 1, reason: 'Edit Text reused the reading');
    final f150 = FakeOcrEngine(boxes, dpi: 150);
    final direct = (await recognizeForEdit(
      path,
      [0],
      service: OcrService(latin: f150, arabic: f150),
      language: OcrLanguage.en,
      workDir: tmp,
      cache: EditableOcrCache(),
      dpi: 150,
    ))[0]!;
    expect(edit.lines.map((l) => l.text), direct.lines.map((l) => l.text));
    for (final (i, l) in edit.lines.indexed) {
      final d = direct.lines[i];
      expect((l.box.left - d.box.left).abs() + (l.box.top - d.box.top).abs() + (l.box.right - d.box.right).abs() + (l.box.bottom - d.box.bottom).abs(), lessThan(.5), reason: l.text);
      expect(l.size, closeTo(d.size, .01));
    }

    // 4. AI / Read Aloud / PDF → Word text of the scan, then search over it.
    final texts = await pageTextsWithOcr(path, ocr: scanOcr);
    expect(texts.single, contains('Please contact our accounting team.'));
    expect(fake.calls, 1, reason: 'AI extraction reused the reading');
    final hits = AiCorpus(['scan.pdf'], [texts]).index.search('accounting');
    expect(hits.first.passage.page, 0);
    expect(service.cache.hits, 3);
    expect(service.cache.misses, 1);

    // Another language, or a sharper reading than the cached one, is recognised.
    await ocrPdf(path, service: service, language: OcrLanguage.fr, workDir: tmp, skipPagesWithText: false);
    expect(fake.calls, 2);
    await ocrPdf(path, service: service, language: OcrLanguage.en, workDir: tmp, skipPagesWithText: false, dpi: 400);
    expect(fake.calls, 3);

    // The file is edited (a different scan saved over it): new content hash, read again, then reused in turn.
    await File(path).writeAsBytes(await imageOnlyPdf(src, paper: 0xFFF1E7CF));
    await pageTextsWithOcr(path, ocr: scanOcr);
    expect(fake.calls, 4, reason: 'an edited document is never served a stale reading');
    await recognizeForEdit(path, [0], service: service, language: OcrLanguage.en, workDir: tmp, cache: EditableOcrCache(), dpi: 300);
    expect(fake.calls, 4);
  });

  test('AI: page texts, passages and the BM25 index are built once per document version', () async {
    final cache = CorpusCache();
    var reads = 0;
    Future<List<String>> read() async {
      reads++;
      return ['Service agreement between Acme and Globex.', 'The total of 1,200 EUR is due on 12 March 2027.'];
    }

    final a = await cache.texts('a.pdf|100|1', read);
    final again = await cache.texts('a.pdf|100|1', read);
    expect(reads, 1);
    expect(identical(a, again), isTrue);
    final c1 = cache.corpus(['a.pdf|100|1'], ['a.pdf'], [a]);
    final c2 = cache.corpus(['a.pdf|100|1'], ['a.pdf'], [again]);
    expect(identical(c1, c2), isTrue, reason: 'passages and index reused');
    expect(cache.indexed, 1);
    expect(c1.index.search('total due').first.passage.page, 1);

    // A new version of the document (size / modification time in the key) is read and indexed again.
    final b = await cache.texts('a.pdf|120|2', read);
    cache.corpus(['a.pdf|120|2'], ['a.pdf'], [b]);
    expect(reads, 2);
    expect(cache.indexed, 2);

    // A real 120-page PDF: extraction + passages + index the first time, nothing the second time.
    final big = pw.Document();
    for (var i = 1; i <= 120; i++) {
      big.addPage(pw.Page(build: (_) => pw.Text('Section $i. ${'The supplier delivers the goods described in schedule $i and invoices them monthly. ' * 12}')));
    }
    final path = (await File('${tmp.path}/big.pdf').writeAsBytes(await big.save())).path;
    final sw = Stopwatch()..start();
    final t1 = await cache.texts('big', () => pageTextsWithOcr(path));
    final b1 = cache.corpus(['big'], ['big.pdf'], [t1]);
    final first = sw.elapsedMilliseconds;
    sw.reset();
    final b2 = cache.corpus(['big'], ['big.pdf'], [await cache.texts('big', () => pageTextsWithOcr(path))]);
    final second = sw.elapsedMilliseconds;
    // ignore: avoid_print
    print('AI corpus of a 120-page PDF (${b1.passages.length} passages): first $first ms, again $second ms');
    expect(identical(b1, b2), isTrue);
    expect(second, lessThan(20));
    expect(cache.reads, 3);

    // Bounded: the least recently used document version is dropped first.
    for (var i = 0; i < 12; i++) {
      await cache.texts('d$i', read);
    }
    await cache.texts('a.pdf|100|1', read);
    expect(reads, 15, reason: 'a.pdf v1 was evicted after 12 newer versions');
  });
}
