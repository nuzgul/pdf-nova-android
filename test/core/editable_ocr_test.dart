// Editable OCR (Edit Text → Make text editable with OCR), host PDFium (build/native_assets/windows/pdfium.dll): a text
// page rendered to an image-only scan, "recognised" by a fake engine that returns the source's true lines and boxes;
// the style estimated from the pixels, the edit written into the scan (letters taken out, paper grown back, the new
// words drawn in the line's style) with an invisible search layer.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Offset, Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/ocr/editable_ocr.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/pdf/pdf_fonts.dart' show PdfFontPack;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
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
    tmp = Directory.systemTemp.createTempSync('editable_ocr');
    src = await sourcePdf();
    boxes = await sourceBoxes(src);
  });

  Future<String> scan(String name, {int paper = 0xFFFFFFFF, Uint8List? from}) async => (await File('${tmp.path}/$name.pdf').writeAsBytes(await imageOnlyPdf(from ?? src, paper: paper))).path;

  Future<Map<int, RecognizedPage>> recognise(
    String path,
    FakeOcrEngine fake,
    EditableOcrCache cache, {
    List<int> pages = const [0],
    bool Function()? isCancelled,
    void Function(int, int, int)? onProgress,
  }) => recognizeForEdit(
    path,
    pages,
    service: OcrService(latin: fake, arabic: fake),
    language: OcrLanguage.en,
    workDir: tmp,
    cache: cache,
    dpi: fake.dpi,
    isCancelled: isCancelled,
    onProgress: onProgress,
  );

  for (final dpi in [150.0, 300.0]) {
    test('recognised lines keep boxes, order and an estimated style close to the source (read at $dpi DPI)', () async {
      final path = await scan('plain');
      final fake = FakeOcrEngine(boxes, dpi: dpi);
      final page = (await recognise(path, fake, EditableOcrCache()))[0]!;
      final lines = page.lines;
      for (final l in lines) {
        // ignore: avoid_print
        print(
          '${l.text}: size ${l.size.toStringAsFixed(1)} bold ${l.bold} serif ${l.serif} ink ${l.argb.toRadixString(16)} paper ${l.paper.toRadixString(16)} base ${l.baseline.toStringAsFixed(1)} box ${l.box} ${l.align}',
        );
      }
      expect(lines.map((l) => l.text), sourceLines.map((l) => l.text), reason: 'one editable object per line, in reading order');
      expect(lines.map((l) => l.order), [0, 1, 2, 3, 4]);
      for (final (i, l) in lines.indexed) {
        final s = sourceLines[i];
        expect(l.box.left, closeTo(boxes[i].box.left, .5), reason: '${s.text}: box kept');
        expect(l.box.bottom, closeTo(boxes[i].box.bottom, .5));
        expect(l.size, closeTo(s.size, s.size * .12), reason: '${s.text}: size from x-height');
        expect(l.bold, s.bold, reason: '${s.text}: weight');
        if (!s.arabic) expect(l.serif, s.serif, reason: '${s.text}: serif guess');
        expect(l.rtl, s.arabic);
        expect(l.paper, 0xFFFFFFFF);
        for (final sh in [16, 8, 0]) {
          expect(((l.argb >> sh) & 0xFF) - ((s.argb >> sh) & 0xFF), inInclusiveRange(-40, 40), reason: '${s.text}: ink colour');
        }
      }
      expect(lines.last.align, LineAlign.right, reason: 'Arabic anchors right');
      expect(lines.first.align, LineAlign.left);
    });
  }

  test('tinted paper is sampled around each line, not assumed white', () async {
    final path = await scan('tinted', paper: 0xFFF1E7CF);
    final page = (await recognise(path, FakeOcrEngine(boxes), EditableOcrCache()))[0]!;
    for (final l in page.lines) {
      for (final (sh, want) in [(16, 0xF1), (8, 0xE7), (0, 0xCF)]) {
        expect(((l.paper >> sh) & 0xFF) - want, inInclusiveRange(-6, 6), reason: '${l.text}: paper ${l.paper.toRadixString(16)}');
      }
    }
  });

  test('a page is recognised once per session (cache), pages with text are skipped, cancel stops between pages', () async {
    final path = await scan('cache');
    final fake = FakeOcrEngine(boxes);
    final cache = EditableOcrCache();
    await recognise(path, fake, cache);
    await recognise(path, fake, cache);
    expect(fake.calls, 1, reason: 'second run read from the cache');
    expect(cache.hits, 1);
    expect(cache.languageOf(path), OcrLanguage.en);

    // The text source itself has text on its page: nothing to recognise.
    final textPath = (await File('${tmp.path}/text.pdf').writeAsBytes(src)).path;
    expect(await recognise(textPath, fake, EditableOcrCache()), isEmpty);
    expect(fake.calls, 1);

    // Three scanned pages; cancelled after the first one is read.
    final three = await scan('three', from: await sourcePdf(pages: 3));
    final progress = <(int, int, int)>[];
    var cancel = false;
    final f3 = FakeOcrEngine(boxes);
    await expectLater(
      recognise(
        three,
        f3,
        EditableOcrCache(),
        pages: [0, 1, 2],
        onProgress: (d, t, p) {
          progress.add((d, t, p));
          if (d == 1) cancel = true;
        },
        isCancelled: () => cancel,
      ),
      throwsA(isA<PdfNovaFailure>().having((f) => f.kind, 'kind', FailureKind.cancelled)),
    );
    expect(f3.calls, 2, reason: 'the page being read when Cancel came is finished, then dropped');
    expect(progress, [(0, 3, 0), (1, 3, 1)]);

    // Scope: only the chosen pages are read.
    final f4 = FakeOcrEngine(boxes);
    final res = await recognise(three, f4, EditableOcrCache(), pages: [1, 2]);
    expect(res.keys, [1, 2]);
    expect(f4.calls, 2);
  });

  /// The page of [path] rendered at 2 px per point: the RGB colour at a view point.
  Future<int Function(Offset)> pixels(String path) async {
    final d = await PdfDocument.openData(File(path).readAsBytesSync());
    final img = await d.pages.first.render(fullWidth: d.pages.first.width * 2, fullHeight: d.pages.first.height * 2);
    final px = Uint8List.fromList(img!.pixels), w = img.width; // BGRA
    img.dispose();
    await d.dispose();
    return (v) {
      final o = ((v.dy * 2).round() * w + (v.dx * 2).round()) * 4;
      return (px[o + 2] << 16) | (px[o + 1] << 8) | px[o];
    };
  }

  /// Colours of the clearly dark (ink) pixels of [box].
  List<int> inkIn(int Function(Offset) at, Rect box) => [
    for (var y = box.top; y < box.bottom; y += .5)
      for (var x = box.left; x < box.right; x += .5)
        if (((at(Offset(x, y)) >> 8) & 0xFF) < 120) at(Offset(x, y)),
  ];

  test('editing a recognised line: the scan patched in place, the new words searchable; other lines untouched', () async {
    final path = await scan('edit', paper: 0xFFF1E7CF);
    final page = (await recognise(path, FakeOcrEngine(boxes), EditableOcrCache()))[0]!;
    final target = page.lines[1], arabic = page.lines[4];
    TextObjectEdit edit(RecognizedLine l, String? text, {Offset delta = Offset.zero, bool deleted = false}) =>
        TextObjectEdit(page: 0, index: -(l.order + 1), original: l.box, originalText: l.text, style: const SourceTextStyle(), ocr: l, text: text, delta: delta, deleted: deleted);
    final out = '${tmp.path}/edited.pdf';
    File(out).writeAsBytesSync(await applyEdits(path, [edit(target, 'The payment is due within 30 days.'), edit(arabic, 'يرجى الاتصال بنا')]));
    final objs = await readTextObjects(out, 0);
    // PDFium reads the yeh of shaped Arabic back as Farsi yeh (see PdfiumPage._canon).
    String yeh(String s) => s.trim().replaceAll(RegExp('[ىی]'), 'ي');
    expect(objs.map((o) => yeh(o.text)).toList()..sort(), [for (final t in ['The payment is due within 30 days.', 'يرجى الاتصال بنا']) ...t.split(' ').map(yeh)]..sort(), reason: 'only the edited lines get a search layer, word by word');
    expect(objs.every((o) => o.style.source?.renderMode == 3), isTrue, reason: 'the words shown are pixels; the text under them is invisible');
    final neu = objs.firstWhere((o) => o.text.trim() == 'The');
    expect(neu.viewRect.left, closeTo(target.box.left, 1.5));
    expect(neu.viewRect.center.dy, closeTo(target.box.center.dy, target.box.height * .35));
    final ar = objs.firstWhere((o) => yeh(o.text) == yeh('يرجى'));
    expect(ar.viewRect.right, closeTo(arabic.box.right, 2), reason: 'Arabic anchored right, its first word rightmost');
    // The scan is still the page's picture; each edited line is one patch over it, about the line's size.
    final images = await pdfiumRead(out, (e) => e.withPage(0, (p) => p.imageBounds()));
    expect(images.where((r) => r.width > 590), hasLength(1));
    final patches = images.where((r) => r.width <= 590).toList();
    expect(patches, hasLength(2));
    for (final r in patches) {
      expect(r.height, lessThan(target.box.height * 4));
    }
    final at = await pixels(out);
    // Inside the old line but past the new end (round 17: only "thirty" is redrawn; "days." moves left as scanned):
    // the scan's paper, not the old ink.
    final c = at(Offset(target.box.right - 3, target.box.center.dy));
    expect(((c >> 16) & 0xFF) - 0xF1, inInclusiveRange(-10, 10), reason: 'paper grown back ${c.toRadixString(16)}');
    expect((c & 0xFF) - 0xCF, inInclusiveRange(-10, 10));
    expect(inkIn(at, neu.viewRect).length, greaterThan(40), reason: 'the new words are drawn');
    // Another recognised line still shows its scanned ink.
    expect(inkIn(at, page.lines[2].box).length, greaterThan(40), reason: 'untouched recognised lines are left as scanned');
  });

  test('a recognised line retyped with characters no face can write: Save refuses instead of dropping the edit', () async {
    // Audit 2026-11-21: only native lines were refused (F10); for a recognised line Save reported success, wrote
    // nothing and the line left the search layer.
    final path = await scan('unwritable', paper: 0xFFF1E7CF);
    final page = (await recognise(path, FakeOcrEngine(boxes), EditableOcrCache()))[0]!;
    final l = page.lines[1];
    TextObjectEdit edit(String? text) => TextObjectEdit(page: 0, index: -(l.order + 1), original: l.box, originalText: l.text, style: const SourceTextStyle(), ocr: l, text: text);
    await expectLater(applyEdits(path, [edit('\u{13000}\u{13001}')]), throwsA(isA<PdfNovaFailure>()), reason: 'Egyptian hieroglyphs are in no bundled face');
    // An inspector closed without a change is not a failed edit.
    await applyEdits(path, [edit(null)]);
  });

  test('an edited Arabic line reads back whole from its search layer (phone, 2026-10-29: و and م were lost)', () async {
    const lines = <SourceLine>[(text: 'فاتورة رقم 4821', size: 18, bold: false, serif: false, argb: 0xFF111111, arabic: true)];
    final pdf = await sourcePdf(lines: lines);
    final path = await scan('invoice_ar', from: pdf);
    final l = (await recognise(path, FakeOcrEngine(await sourceBoxes(pdf, lines: lines)), EditableOcrCache()))[0]!.lines.single;
    final out = '${tmp.path}/invoice_ar_out.pdf';
    const typed = 'فاتورة رقم 7777';
    File(out).writeAsBytesSync(
      await applyEdits(path, [TextObjectEdit(page: 0, index: -(l.order + 1), original: l.box, originalText: l.text, style: const SourceTextStyle(), ocr: l, text: typed)]),
    );
    final objs = await readTextObjects(out, 0);
    expect(objs.map((o) => o.text.trim()).toSet(), typed.split(' ').toSet(), reason: 'one invisible object per word, every letter extracted');
  });

  test('moving and deleting a recognised line; nothing changed writes nothing', () async {
    final path = await scan('move');
    final page = (await recognise(path, FakeOcrEngine(boxes), EditableOcrCache()))[0]!;
    final l = page.lines[0], gone = page.lines[2];
    final before = await pixels(path);
    final out = await pdfiumEditResult(
      path,
      (e) => e.withPage(0, (p) => [p.applyRecognized(l, delta: const Offset(0, 300)).ok, p.applyRecognized(gone, delete: true).ok, p.applyRecognized(page.lines[3]).ok]),
    );
    expect(out.result, [true, false, false]);
    final f = '${tmp.path}/moved.pdf';
    File(f).writeAsBytesSync(out.pdf);
    final objs = await readTextObjects(f, 0);
    expect(objs.map((o) => o.text.trim()).join(' '), 'Quarterly Report', reason: 'the moved line is searchable at its new place, word by word; the deleted one is gone');
    expect(objs.first.viewRect.top, closeTo(l.box.top + 300, 6));
    final at = await pixels(f);
    expect(inkIn(at, l.box), isEmpty, reason: 'paper where the heading was');
    expect(inkIn(at, gone.box), isEmpty, reason: 'the deleted line is taken out');
    final moved = inkIn(at, l.box.shift(const Offset(0, 300))), was = inkIn(before, l.box);
    expect(moved.length, closeTo(was.length, was.length * .1), reason: 'the same letters, moved');
    final blue = moved.where((c) => (c & 0xFF) > ((c >> 16) & 0xFF) + 20).length;
    expect(blue, greaterThan(moved.length * .6), reason: 'still the blue ink of the heading');
  });
}
