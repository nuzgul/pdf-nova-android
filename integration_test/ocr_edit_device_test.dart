// Editable OCR on a device with the real engines (ML Kit, Tesseract, PDFium): an image-only scan opened in Edit PDF →
// Edit Text → "Make text editable with OCR" → a recognised line edited in the inspector → saved (patch + new text) →
// the saved PDF reopened with readTextObjects. English and Arabic go through the editor UI; French, Spanish, German
// and Italian through the same recogniser (recognizeForEdit) the editor uses. Prints what was recognised and written.
// Run: flutter test integration_test/ocr_edit_device_test.dart -d emulator-5554 --flavor prod
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/ocr/editable_ocr.dart';
import 'package:pdf_nova/core/ocr/ocr_service.dart';
import 'package:pdf_nova/core/pdf/pdfium_edit.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

import '../test/widget/screen_harness.dart';
import 'ocr_languages_test.dart' as langs;

// ignore: avoid_print
void report(String s) => print('[ocr-edit] $s');

String describe(RecognizedLine l) =>
    '"${l.text}" box=${l.box.left.toStringAsFixed(0)},${l.box.top.toStringAsFixed(0)} ${l.box.width.toStringAsFixed(0)}x${l.box.height.toStringAsFixed(0)} '
    'size=${l.size.toStringAsFixed(1)} bold=${l.bold} serif=${l.serif} rtl=${l.rtl} align=${l.align.name} ink=#${(l.argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')} '
    'paper=#${(l.paper & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

Future<void> waitFor(WidgetTester t, bool Function() done, {int tries = 600}) async {
  for (var i = 0; i < tries && !done(); i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await pdfrxFlutterInitialize();
    langs.tmp = await Directory('${(await getTemporaryDirectory()).path}/ocr_edit').create(recursive: true);
  });

  /// The editor flow on [sample]'s scan: recognise in [chip] language, replace [from] by [to] in the line holding it,
  /// save as the editor does, reopen.
  Future<void> editorFlow(WidgetTester t, langs.Sample sample, String chip, String from, String to) async {
    final scan = (await t.runAsync(() => langs.scanOf('edit_${sample.lang.name}', sample.lines, rtl: sample.rtl)))!;
    late String id, path;
    await pumpScreen(
      t,
      Builder(
        builder: (_) => EditorWorkspace(docId: id, mode: EditorMode.editor),
      ),
      seed: (db, repo) async {
        final d = await repo.saveBytes(File(scan).readAsBytesSync(), 'scan_${sample.lang.name}.pdf', sourceType: SourceType.imported);
        id = d.id;
        path = d.path;
      },
    );
    PageEditCanvas canvas() => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
    await waitFor(t, () => find.byKey(const Key('ocrEditCta')).evaluate().isNotEmpty, tries: 100);
    expect(find.byKey(const Key('ocrEditCta')), findsOneWidget, reason: 'image-only page: Edit Text offers OCR');
    final before = File(path).readAsBytesSync();

    await t.tap(find.byKey(const Key('ocrEditStart')));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text(chip));
    await t.pump();
    await t.ensureVisible(find.byKey(const Key('ocrEditRun')));
    await t.tap(find.byKey(const Key('ocrEditRun')));
    final sw = Stopwatch()..start();
    await waitFor(t, () => canvas().existingText.any((e) => e.ocr != null));
    report('${sample.lang.name}: recognised in ${sw.elapsedMilliseconds} ms');
    final lines = canvas().existingText;
    for (final e in lines) {
      report('${sample.lang.name}: ${describe(e.ocr!)}');
    }
    expect(lines, isNotEmpty);
    expect(File(path).readAsBytesSync(), before, reason: 'recognition writes nothing');

    final target = lines.firstWhere((e) => e.text.contains(from), orElse: () => lines.first);
    final newText = target.text.contains(from) ? target.text.replaceAll(from, to) : '${target.text} $to';
    final box = t.getRect(find.byType(PageEditCanvas));
    final page = canvas().doc.pages[0];
    final w = box.width < box.height * page.width / page.height ? box.width : box.height * page.width / page.height;
    final k = w / page.width;
    await t.tapAt(box.topLeft + Offset((box.width - w) / 2, (box.height - w * page.height / page.width) / 2) + target.viewRect.center * k);
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isNotEmpty, tries: 50);
    await t.pump(const Duration(seconds: 1));
    report('${sample.lang.name}: inspector ${(t.widget<Text>(find.descendant(of: find.byKey(const Key('detectedFont')), matching: find.byType(Text)))).data}');
    expect(find.byKey(const Key('ocrDetected')), findsOneWidget);
    await t.enterText(find.byType(TextField), newText);
    await t.pump(const Duration(milliseconds: 300));
    await waitFor(t, () => find.byKey(const Key('fontNote')).evaluate().isNotEmpty, tries: 100);
    report('${sample.lang.name}: font note ${t.widget<Text>(find.byKey(const Key('fontNote'))).data}');
    await t.ensureVisible(find.text('Apply'));
    await t.pump();
    await t.tap(find.text('Apply'));
    await waitFor(t, () => find.byKey(const Key('detectedFont')).evaluate().isEmpty, tries: 50);
    final edit = canvas().history.items.whereType<TextObjectEdit>().single;
    expect(edit.text, newText);

    // Save (what the editor's Save writes), reopen, read the text objects back.
    final saved = (await t.runAsync(() async {
      final out = '${langs.tmp.path}/edited_${sample.lang.name}.pdf';
      File(out).writeAsBytesSync(await applyEdits(path, canvas().history.items));
      return (out, await readTextObjects(out, 0), await pdfiumRead(out, (e) => e.withPage(0, (p) => p.imageBounds())));
    }))!;
    for (final o in saved.$2) {
      report('${sample.lang.name}: written "${o.text}" at ${o.viewRect} font=${o.style.fontName} size=${o.style.size.toStringAsFixed(1)} colour=#${(o.style.color & 0xFFFFFF).toRadixString(16)}');
    }
    String canon(String s) => s.replaceAll(RegExp('[ىی]'), 'ي').replaceAll(RegExp(r'\s'), '');
    // Only the edited line becomes text, one object per word since round 18 (59a6807: a saved line reopens word by word).
    final line = saved.$2.map((o) => o.viewRect).reduce((a, b) => a.expandToInclude(b));
    expect(canon(saved.$2.map((o) => o.text).join()), canon(newText));
    expect((line.center - target.viewRect.center).distance, lessThan(target.viewRect.height), reason: 'written where the line was');
    expect(saved.$3, hasLength(2), reason: 'the scan stays underneath, the edited region patch over it (round 17, ScanPatch.composed)');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  }

  testWidgets('English scan: Edit Text → OCR → edit a word → save → reopen', (t) async {
    await editorFlow(t, langs.samples.firstWhere((s) => s.lang == OcrLanguage.en), 'English', '4821', '9930');
  });

  testWidgets('Arabic scan: Edit Text → OCR → edit a word → save → reopen', (t) async {
    await editorFlow(t, langs.samples.firstWhere((s) => s.lang == OcrLanguage.ar), 'Arabic', '4821', '7777');
  });

  testWidgets('French, Spanish, German, Italian through the Edit Text recogniser', (t) async {
    for (final s in langs.samples.where((s) => const [OcrLanguage.fr, OcrLanguage.es, OcrLanguage.de, OcrLanguage.it].contains(s.lang))) {
      final res = (await t.runAsync(() async {
        final scan = await langs.scanOf('rec_${s.lang.name}', s.lines);
        return recognizeForEdit(scan, [0], service: OcrService(), language: s.lang, workDir: langs.tmp, cache: EditableOcrCache());
      }))!;
      final lines = res[0]?.lines ?? const <RecognizedLine>[];
      for (final l in lines) {
        report('${s.lang.name}: ${describe(l)}');
      }
      final text = lines.map((l) => l.text).join(' ').toLowerCase();
      final found = s.words.where((w) => text.contains(w.toLowerCase())).toList();
      report('${s.lang.name}: ${found.length}/${s.words.length} sample words recognised (${found.join(', ')})');
      expect(found.length, greaterThanOrEqualTo(4), reason: '${s.lang.name}: $text');
      // scanOf's 1654 px page is laid out by imagesToPdf at its own DPI: the 60 px text is 60 × page width / 1654 pt.
      final pageW = (await t.runAsync(() async {
        final d = await PdfDocument.openFile('${langs.tmp.path}/rec_${s.lang.name}.pdf');
        final w = d.pages.first.width;
        await d.dispose();
        return w;
      }))!;
      final want = 60 * pageW / 1654;
      report('${s.lang.name}: true size ${want.toStringAsFixed(1)} pt');
      expect(lines.every((l) => (l.size - want).abs() <= want * .15), isTrue, reason: '${s.lang.name}: sizes ${lines.map((l) => l.size.toStringAsFixed(1))} vs $want');
    }
  });
}
