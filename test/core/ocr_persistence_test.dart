// Round 18 (owner: "OCR ONCE"): a page read once is never read again — not after leaving the editor, not after an app
// restart, not after scanning with OCR, not in a PDF saved from Edit Text. Host PDFium; the engine is a fake that
// counts its calls (0 = no recognition ran).
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ocr/editable_ocr.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/ocr/searchable_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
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
    await PdfFontPack.ready();
    tmp = Directory.systemTemp.createTempSync('ocr_once');
    OcrPageCache.diskDir = Directory('${tmp.path}/ocr_cache'); // as bootstrap sets it
    src = await sourcePdf();
    boxes = await sourceBoxes(src);
  });

  Future<String> scan(String name, {int paper = 0xFFFFFFFF}) async => (await File('${tmp.path}/$name.pdf').writeAsBytes(await imageOnlyPdf(src, paper: paper))).path;
  OcrService service(FakeOcrEngine f) => OcrService(latin: f, arabic: f);
  Future<RecognizedPage?> restore(String path, FakeOcrEngine f) => restoreRecognized(path, 0, service: service(f), cache: EditableOcrCache(), workDir: tmp, fallback: OcrLanguage.en);
  // The disk write follows the reading without being awaited.
  Future<void> settled() async {
    for (var i = 0; i < 50 && (!OcrPageCache.diskDir!.existsSync() || OcrPageCache.diskDir!.listSync().isEmpty); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 40));
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }

  List<String> latin(Iterable<String> texts) => [
    for (final t in texts)
      if (!isArabicText(t)) t,
  ];

  test('a reading survives a restart (new caches): restored in its language without the engine; a changed file is not', () async {
    final path = await scan('once');
    final first = FakeOcrEngine(boxes, dpi: ocrDpi);
    final read = (await recognizeForEdit(path, const [0], service: service(first), language: OcrLanguage.fr, workDir: tmp, cache: EditableOcrCache()))[0]!;
    expect(first.calls, 1);
    await settled();
    final again = FakeOcrEngine(boxes, dpi: ocrDpi);
    final back = await restore(path, again);
    expect(again.calls, 0, reason: 'no second OCR');
    expect(back, isNotNull);
    expect(back!.lines.map((l) => l.text), read.lines.map((l) => l.text));
    expect(back.lines.map((l) => l.words.length), read.lines.map((l) => l.words.length), reason: 'words kept (minimal edits need them)');
    expect(back.lines.first.box.left, closeTo(read.lines.first.box.left, .01));
    // The file is replaced by another scan: its old reading must not be used.
    File(path).writeAsBytesSync(await imageOnlyPdf(src, paper: 0xFFEFEFEF));
    final fresh = FakeOcrEngine(boxes, dpi: ocrDpi);
    expect(await restore(path, fresh), isNull, reason: 'stale reading dropped: the card offers OCR');
    expect(fresh.calls, 0);
  });

  test('scanner / Searchable PDF: the invisible OCR layer in the file makes the page editable without OCR', () async {
    final path = await scan('searchable');
    final reading = (await recognizeForEdit(path, const [0], service: service(FakeOcrEngine(boxes, dpi: 200)), language: OcrLanguage.en, workDir: tmp, cache: EditableOcrCache(), dpi: 200))[0]!;
    expect(reading.lines, isNotEmpty);
    // What the scanner / Searchable PDF writes: one invisible object per word.
    final ocr = await FakeOcrEngine(boxes, dpi: 200).recognize('');
    final out = '${tmp.path}/searchable_out.pdf';
    File(out).writeAsBytesSync(await applyTextLayer(path, [PageOcr(0, ocr, 72 / 200)]));
    final engine = FakeOcrEngine(const [], dpi: ocrDpi);
    final back = await restore(out, engine);
    expect(engine.calls, 0);
    expect(back, isNotNull);
    expect(latin(back!.lines.map((l) => l.text)), latin(reading.lines.map((l) => l.text)));
  });

  test('Save as new PDF carries the OCR layer: the saved file reopens with every line, the edited one with its new words', () async {
    final path = await scan('save');
    final page = (await recognizeForEdit(path, const [0], service: service(FakeOcrEngine(boxes, dpi: ocrDpi)), language: OcrLanguage.en, workDir: tmp, cache: EditableOcrCache()))[0]!;
    final target = page.lines[1];
    final others = [
      for (final l in page.lines)
        if (!identical(l, target)) l,
    ];
    final edit = TextObjectEdit(page: 0, index: -(target.order + 1), original: target.box, originalText: target.text, style: const SourceTextStyle(), ocr: target, text: 'The payment is due within 30 days.');
    final out = '${tmp.path}/save_out.pdf';
    File(out).writeAsBytesSync(await applyEdits(path, [edit], ocrLayer: {0: others}));
    final engine = FakeOcrEngine(const [], dpi: ocrDpi);
    final back = await restore(out, engine);
    expect(engine.calls, 0, reason: 'the saved PDF is editable without OCR');
    final texts = back!.lines.map((l) => l.text).toList();
    expect(texts, contains('The payment is due within 30 days.'));
    for (final t in latin(others.map((l) => l.text))) {
      expect(texts, contains(t));
    }
    expect(latin(texts), hasLength(latin(page.lines.map((l) => l.text)).length), reason: 'no line twice');
  });

  test('saving after "Run OCR again" replaces the old OCR layer of the file (phone: the old layer came back)', () async {
    final path = await scan('relayer');
    // The file carries an old, wrong reading as its layer (an older build's, say).
    final stale = OcrPage([for (final l in (await FakeOcrEngine(boxes, dpi: 200).recognize('')).lines) OcrLine('OLD ${l.text}', l.box, [OcrWord('OLD', l.box)])], engine: 'old', language: 'en');
    final layered = '${tmp.path}/relayer_old.pdf';
    File(layered).writeAsBytesSync(await applyTextLayer(path, [PageOcr(0, stale, 72 / 200)]));
    // The editor's newer reading of the page, saved with no visible change.
    final fresh = (await recognizeForEdit(layered, const [0], service: service(FakeOcrEngine(boxes, dpi: ocrDpi)), language: OcrLanguage.en, workDir: tmp, cache: EditableOcrCache(), force: true))[0]!;
    final out = '${tmp.path}/relayer_out.pdf';
    File(out).writeAsBytesSync(await applyEdits(layered, const [], ocrLayer: {0: fresh.lines}));
    final engine = FakeOcrEngine(const [], dpi: ocrDpi);
    final back = await restore(out, engine);
    expect(engine.calls, 0);
    final texts = back!.lines.map((l) => l.text).toList();
    expect(texts.where((t) => t.contains('OLD')), isEmpty, reason: 'the old layer is gone');
    expect(latin(texts), latin(fresh.lines.map((l) => l.text)));
  });

  test('a page never read restores nothing (the OCR card stays)', () async {
    final path = await scan('never');
    final engine = FakeOcrEngine(boxes, dpi: ocrDpi);
    expect(await restore(path, engine), isNull);
    expect(engine.calls, 0);
  });
}
