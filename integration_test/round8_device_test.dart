// Round 8 end-to-end QA on a device / emulator, inside the real app (router, ToolScaffold save path, Android PDFium,
// fonts, the real library on disk): every flow is driven through the screens the way a user does it, and every file
// it produces is reopened and checked (PDFium for PDFs, the app's own OOXML reader for Word). Screens go to qa/r8_*.png
// (Directory.systemTemp = the app's code_cache), with a _dark suffix under --dart-define=QA_DARK=true.
//
// Inputs pushed by the runner into <files>/qa_in (survives the reinstall): the Word / Excel fixtures and Word's own
// PDF of docx_text_styles / docx_columns from test_assets/conversion (see docs/round8/PROGRESS.md "W" for the command).
// Run: flutter test integration_test/round8_device_test.dart -d emulator-5554 --flavor prod --no-uninstall
// Quick actions: grant POST_NOTIFICATIONS first; the "quick actions" test waits up to 120 s for a tap on the
// notification's Sign button (the runner taps it with uiautomator).
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/conversion/ooxml.dart' show ParaBlock, TableBlock, readDocx;
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show pageText, renderPageBgra;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show pdfiumRead;
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf_nova/features/pdf_tools/box_editor.dart';
import 'package:pdf_nova/features/sign/sign_screen.dart';
import 'package:pdfrx/pdfrx.dart';

const _dark = bool.fromEnvironment('QA_DARK');

// ignore: avoid_print
void log(String s) => print('[r8] $s');

Future<void> settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 250; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump();
  }
}

Future<void> until(WidgetTester t, Finder f, {int seconds = 20}) async {
  for (var i = 0; i < seconds * 4 && f.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump();
  }
}

Future<void> shot(WidgetTester t, String name) async {
  final view = t.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final size = view.flutterView.physicalSize;
  await t.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = await Directory('${Directory.systemTemp.path}/qa').create(recursive: true);
    await File('${dir.path}/r8_$name${_dark ? '_dark' : ''}.png').writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
}

/// The real app over an in-memory library; Pro so no ad or credit gate stands between a flow and its file.
Future<({ProviderContainer container, DocumentRepository repo})> app(WidgetTester t) async {
  final db = PdfNovaDatabase(NativeDatabase.memory());
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(AppSettings(onboardingDone: true, themeMode: _dark ? ThemeMode.dark : ThemeMode.light)),
      isPremiumProvider.overrideWithValue(true),
    ],
  );
  await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
  await settle(t, 1500);
  return (container: container, repo: container.read(documentRepositoryProvider));
}

Future<void> close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await settle(t, 1000);
}

Future<Document> seed(WidgetTester t, DocumentRepository repo, List<int> bytes, String name) async => (await t.runAsync(() => repo.saveBytes(bytes, name, sourceType: SourceType.imported)))!;

Future<List<int>> fixture(String name) async => File('${(await getApplicationSupportDirectory()).path}/qa_in/$name').readAsBytes();

/// Runs the tool's primary action and waits for the success screen; returns the newest library document.
Future<Document> runAndSave(WidgetTester t, ProviderContainer c, Finder action, {int seconds = 120, Future<void> Function()? confirm}) async {
  await t.ensureVisible(action);
  await t.pump();
  await t.tap(action);
  await settle(t, 500);
  if (confirm != null) await confirm();
  await until(t, find.text('Done'), seconds: seconds);
  expect(find.text('Done'), findsWidgets, reason: 'the tool finished and saved');
  return (await t.runAsync(() => c.read(documentRepositoryProvider).watch().first))!.first;
}

/// Edit PDF's focused mode (an object being edited) hides the Save bar: Done there brings it back.
Future<void> leaveFocus(WidgetTester t) async {
  if (find.byKey(const Key('focusDone')).evaluate().isNotEmpty) {
    await t.tap(find.byKey(const Key('focusDone')));
    await settle(t, 800);
  }
}

Future<List<String>> pagesText(String path) async {
  final d = await PdfDocument.openFile(path);
  try {
    return [for (final p in d.pages) await pageText(p)];
  } finally {
    await d.dispose();
  }
}

Set<String> words(String s) => {for (final m in RegExp(r'[\p{L}\p{N}]{3,}', unicode: true).allMatches(s.toLowerCase())) m[0]!};
double recall(String truth, String got) {
  final a = words(truth), b = words(got);
  return a.isEmpty ? 0 : a.where(b.contains).length / a.length;
}

int count(String hay, String needle) => needle.allMatches(hay).length;

/// The page is fitted (contain) in the canvas, then zoomed / panned by the canvas viewport.
Offset onCanvas(WidgetTester t, Offset view) {
  final canvas = t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
  final page = canvas.doc.pages[canvas.pageIndex];
  final box = t.getRect(find.byType(PageEditCanvas));
  final w = math.min(box.width, box.height * page.width / page.height), k = w / page.width;
  final fitted = Offset((box.width - w) / 2, (box.height - w * page.height / page.width) / 2) + view * k;
  return box.topLeft + MatrixUtils.transformPoint(canvas.viewport?.value ?? Matrix4.identity(), fitted);
}

/// Two fingers [from] px either side of [centre] spread to [to] px while their middle glides to [end] (a pinch that
/// also brings that spot to [end]).
Future<void> pinch(WidgetTester t, Offset centre, double from, double to, {Offset? end}) async {
  final a = await t.startGesture(centre - Offset(from, 0), pointer: 71);
  final b = await t.startGesture(centre + Offset(from, 0), pointer: 72);
  for (var i = 1; i <= 12; i++) {
    final d = from + (to - from) * i / 12, c = Offset.lerp(centre, end ?? centre, i / 12)!;
    await a.moveTo(c - Offset(d, 0));
    await b.moveTo(c + Offset(d, 0));
    await t.pump(const Duration(milliseconds: 16));
  }
  await a.up();
  await b.up();
  await settle(t, 750);
}

/// Share of dark pixels (luma < 80) in [r] (page points, top-down) of page [index], rendered at 72 dpi.
Future<double> darkShare(String path, int index, Rect r) async {
  final d = await PdfDocument.openFile(path);
  try {
    final img = await renderPageBgra(d.pages[index], 72);
    var dark = 0, all = 0;
    for (var y = r.top.floor().clamp(0, img.height - 1); y < r.bottom.ceil().clamp(0, img.height); y++) {
      for (var x = r.left.floor().clamp(0, img.width - 1); x < r.right.ceil().clamp(0, img.width); x++) {
        final o = (y * img.width + x) * 4;
        if (0.114 * img.bgra[o] + 0.587 * img.bgra[o + 1] + 0.299 * img.bgra[o + 2] < 80) dark++;
        all++;
      }
    }
    return all == 0 ? 0 : dark / all;
  } finally {
    await d.dispose();
  }
}

Future<List<int>> textPdf(List<String> lines, {int pages = 1, pw.Font? font, bool rtl = false}) {
  final doc = pw.Document();
  for (var n = 1; n <= pages; n++) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (_) => pw.Column(
          crossAxisAlignment: rtl ? pw.CrossAxisAlignment.end : pw.CrossAxisAlignment.start,
          children: [
            for (final l in lines)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 18),
                child: pw.Text(l.replaceAll('{n}', '$n'), textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr, style: pw.TextStyle(font: font, fontSize: 16)),
              ),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

/// Edit Text on [doc]: taps the line holding [from], types [to] in the inspector, Apply, Save as new PDF; returns the
/// saved document and the line's original style.
Future<(Document, ExistingText)> editLine(WidgetTester t, ProviderContainer c, Document doc, String from, String to, String shotName) async {
  final router = c.read(routerProvider);
  router.push('/editor?doc=${doc.id}');
  await until(t, find.byType(PageEditCanvas));
  PageEditCanvas canvas() => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
  for (var i = 0; i < 80 && canvas().existingText.isEmpty; i++) {
    await settle(t, 250);
  }
  await settle(t, 1000);
  final lines = canvas().existingText;
  log('edit: ${lines.length} editable boxes on page 1: ${lines.take(12).map((e) => '"${e.text}"').join(', ')}');
  final target = lines.firstWhere((e) => e.text.contains(from));
  log('edit: target "${target.text}" ${target.viewRect} font ${target.style.fontName} ${target.style.size.toStringAsFixed(1)} pt bold ${target.style.bold} italic ${target.style.italic} colour #${(target.style.color & 0xFFFFFF).toRadixString(16)}');
  await shot(t, '${shotName}_open');
  await t.tapAt(onCanvas(t, target.viewRect.center));
  await until(t, find.byKey(const Key('textInspector')), seconds: 10);
  expect(find.byKey(const Key('textInspector')), findsOneWidget, reason: 'tapping the line opens the compact inspector');
  await settle(t, 800);
  final field = find.descendant(of: find.byKey(const Key('textInspector')), matching: find.byType(TextField));
  final newText = target.text.replaceAll(from, to);
  await t.enterText(field.first, newText);
  await settle(t, 800);
  await shot(t, '${shotName}_inspector');
  final apply = find.descendant(of: find.byKey(const Key('textInspector')), matching: find.text('Apply'));
  await t.ensureVisible(apply);
  await t.pump();
  await t.tap(apply);
  await settle(t, 1200);
  // The preview: the changed line is hidden where it was and drawn once (#42).
  final covers = t.widgetList<ColoredBox>(find.descendant(of: find.byType(PageEditCanvas), matching: find.byType(ColoredBox))).where((b) => b.color.a == 1).length;
  final shown = find.descendant(of: find.byType(PageEditCanvas), matching: find.text(newText)).evaluate().length;
  log('edit preview: $covers opaque cover(s), new line drawn $shown time(s)');
  expect(shown, 1, reason: 'the new line is drawn once in the preview');
  await shot(t, '${shotName}_preview');
  await leaveFocus(t);
  final saved = await runAndSave(t, c, find.text('Save as new PDF'));
  await shot(t, '${shotName}_saved');
  return (saved, target);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await pdfrxFlutterInitialize();
  });

  testWidgets('main tabs + Settings (round 8 screens)', (t) async {
    final a = await app(t);
    final router = a.container.read(routerProvider);
    for (var i = 0; i < 18; i++) {
      await seed(t, a.repo, await textPdf(['Recent document $i']), 'Recent $i.pdf');
    }
    for (final (route, name) in [('/home', 'home'), ('/files', 'files'), ('/tools', 'tools'), ('/settings', 'settings')]) {
      router.go(route);
      await settle(t, 2500);
      await shot(t, name);
    }
    router.go('/files');
    await settle(t, 2000);
    final down = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
    await t.scrollUntilVisible(find.text('Show more'), 400, scrollable: down);
    await settle(t, 800);
    await shot(t, 'files_recent');
    expect(find.text('Show more'), findsOneWidget, reason: 'Recent: 5 first, then Show more (#15)');
    await t.tap(find.text('Show more'));
    await settle(t, 1000);
    await shot(t, 'files_recent_more');
    expect(find.text('SharePoint'), findsNothing, reason: 'no SharePoint on mobile (#16)');
    await close(t);
  });

  testWidgets('Edit PDF: native text in a Word-made PDF replaced once, style kept, reopened', (t) async {
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => fixture('docx_text_styles.ref.pdf')))!, 'Report.pdf');
    final before = (await t.runAsync(() => pagesText(doc.path)))!;
    final (saved, target) = await editLine(t, a.container, doc, 'Quarterly report', 'Annual summary 2026', 'edit_native');
    final after = (await t.runAsync(() => pagesText(saved.path)))!;
    log('edit native: page 1 before "${before[0].replaceAll('\n', ' | ').substring(0, math.min(160, before[0].length))}"');
    log('edit native: page 1 after  "${after[0].replaceAll('\n', ' | ').substring(0, math.min(160, after[0].length))}"');
    expect(count(after[0], 'Annual summary 2026'), 1, reason: 'the new text once');
    expect(after[0].contains('Quarterly'), isFalse, reason: 'the old words are gone (no duplicate)');
    expect(after.length, before.length);
    expect(after[1], before[1], reason: 'page 2 untouched');
    final objs = (await t.runAsync(() => readTextObjects(saved.path, 0)))!;
    final edited = objs.firstWhere((o) => o.text.contains('Annual summary'));
    log('edit native: written "${edited.text}" font ${edited.style.fontName} ${edited.style.size.toStringAsFixed(1)} pt bold ${edited.style.bold} colour #${(edited.style.color & 0xFFFFFF).toRadixString(16)} at ${edited.viewRect} (was ${target.viewRect})');
    // The inspector's default Fit: a longer text first shrinks (to 85 % at most), then grows around its alignment.
    expect(edited.style.size, inInclusiveRange(target.style.size * .85 - .05, target.style.size + .05), reason: 'size kept or fitted');
    expect(edited.style.bold, target.style.bold, reason: 'weight kept');
    expect(edited.style.italic, target.style.italic, reason: 'slant kept');
    expect(edited.style.color & 0xFFFFFF, target.style.color & 0xFFFFFF, reason: 'colour kept');
    expect(edited.style.source?.family, anyOf(target.style.source?.family, 'Gelasio'), reason: 'Georgia, or its metric twin Gelasio when the new letters are not in the embedded subset: ${edited.style.fontName}');
    expect((edited.viewRect.center.dx - target.viewRect.center.dx).abs(), lessThan(1.5), reason: 'a centred heading keeps its centre');
    expect(edited.style.source!.baselineY, closeTo(target.style.source!.baselineY, .5), reason: 'same baseline');
    await close(t);
  });

  testWidgets('Edit PDF: Arabic native text replaced, reopened', (t) async {
    final a = await app(t);
    final naskh = pw.Font.ttf((await t.runAsync(() => rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf')))!);
    final bytes = (await t.runAsync(() => textPdf(['فاتورة رقم 4821', 'المبلغ الإجمالي 350 دينار'], font: naskh, rtl: true)))!;
    final doc = await seed(t, a.repo, bytes, 'Arabic.pdf');
    final (saved, target) = await editLine(t, a.container, doc, '4821', '7777', 'edit_arabic');
    final after = (await t.runAsync(() => pagesText(saved.path)))!;
    final objs = (await t.runAsync(() => readTextObjects(saved.path, 0)))!;
    log('edit arabic: text "${after[0].replaceAll('\n', ' | ')}"; objects ${objs.map((o) => '"${o.text}" ${o.style.fontName}').join(', ')}');
    expect(after[0].contains('7777'), isTrue, reason: 'the new number is in the text layer');
    expect(after[0].contains('4821'), isFalse, reason: 'the old number is gone');
    expect(RegExp('[؀-ۿ]').allMatches(after[0]).length, greaterThan(15), reason: 'the Arabic words stay text');
    final edited = objs.firstWhere((o) => o.text.contains('7777'));
    expect((edited.viewRect.right - target.viewRect.right).abs(), lessThan(3), reason: 'RTL line keeps its right edge');
    expect(edited.style.source?.family, 'Noto Naskh Arabic', reason: 'the line\u2019s own family, not a Latin substitute');
    await close(t);
  });

  testWidgets('Sign: draw, place, Apply & save, reopened with the signature on the page', (t) async {
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => textPdf(['Service contract', 'Signed by the client:'])))!, 'Contract.pdf');
    a.container.read(routerProvider).push('/sign?doc=${doc.id}');
    await until(t, find.text('Draw'));
    await settle(t, 1500);
    await shot(t, 'sign_open');
    await t.tap(find.text('Draw'));
    await settle(t, 1000);
    final pad = t.getRect(find.byKey(const Key('sign-pad')));
    for (final (from, by) in [(const Offset(.15, .6), const Offset(.25, -.3)), (const Offset(.4, .35), const Offset(.2, .35)), (const Offset(.6, .65), const Offset(.25, -.25))]) {
      await t.dragFrom(pad.topLeft + Offset(pad.width * from.dx, pad.height * from.dy), Offset(pad.width * by.dx, pad.height * by.dy));
      await t.pump(const Duration(milliseconds: 100));
    }
    await settle(t, 600);
    await shot(t, 'sign_drawn');
    await t.tap(find.text('Place on page'));
    await settle(t, 1500);
    final items = t.widget<PageEditCanvas>(find.byType(PageEditCanvas)).history.items;
    final sig = items.whereType<ImageItem>().single;
    log('sign: placed ${sig.isSignature ? 'signature' : 'picture'} at ${sig.box} (view points)');
    expect(find.text('Apply & save'), findsOneWidget, reason: 'Apply appears once a signature is placed');
    await shot(t, 'sign_placed');
    final saved = await runAndSave(t, a.container, find.text('Apply & save'));
    await shot(t, 'sign_saved');
    final share = (await t.runAsync(() => darkShare(saved.path, 0, sig.box)))!;
    final before = (await t.runAsync(() => darkShare(doc.path, 0, sig.box)))!;
    final pics = (await t.runAsync(() => pdfiumRead(saved.path, (e) => e.withPage(0, (p) => p.placedImages().length))))!;
    log('sign: reopened: ink in the signature box ${(share * 100).toStringAsFixed(1)} % (before ${(before * 100).toStringAsFixed(1)} %), placed images $pics; text "${(await t.runAsync(() => pagesText(saved.path)))!.first.replaceAll('\n', ' | ')}"');
    expect(share, greaterThan(before + .01), reason: 'the signature is drawn where it was placed');
    await close(t);
  });

  testWidgets('Redact: mark a line, confirm, the saved PDF has no trace of it', (t) async {
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => textPdf(['IBAN TN59 0809 1234 5678 9012', 'Keep this line visible', 'Customer reference 77-ALPHA'], pages: 2)))!, 'Bank.pdf');
    a.container.read(routerProvider).push('/redact?doc=${doc.id}');
    await until(t, find.byType(PageBoxEditor));
    await settle(t, 2000);
    expect(find.text('0 areas'), findsOneWidget);
    await shot(t, 'redact_open');
    final r = t.getRect(find.byType(PageBoxEditor));
    // The first line sits 48–68 pt from the top of an 842 pt page.
    await t.dragFrom(r.topLeft + Offset(r.width * .04, r.height * 40 / 842), Offset(r.width * .9, r.height * 36 / 842));
    await settle(t, 800);
    expect(find.text('1 area'), findsOneWidget);
    await shot(t, 'redact_marked');
    final saved = await runAndSave(
      t,
      a.container,
      find.textContaining('Apply'),
      confirm: () async {
        await until(t, find.text('Permanently redact'), seconds: 5);
        await shot(t, 'redact_confirm');
        await t.tap(find.text('Permanently redact'));
        await settle(t, 500);
      },
    );
    await shot(t, 'redact_saved');
    final pages = (await t.runAsync(() => pagesText(saved.path)))!;
    final objs = (await t.runAsync(() => readTextObjects(saved.path, 0)))!;
    final raw = (await t.runAsync(() => File(saved.path).readAsBytes()))!;
    final dark = (await t.runAsync(() => darkShare(saved.path, 0, const Rect.fromLTWH(60, 50, 200, 14))))!;
    final kept = (await t.runAsync(() => darkShare(saved.path, 0, const Rect.fromLTWH(48, 86, 180, 18))))!;
    log('redact: page 1 text "${pages[0].replaceAll('\n', ' | ')}", objects ${objs.map((o) => o.text).toList()}; black over the line ${(dark * 100).toStringAsFixed(0)} %, ink of the next line ${(kept * 100).toStringAsFixed(1)} %; page 2 text "${pages[1].replaceAll('\n', ' | ')}"');
    expect(pages[0].contains('TN59'), isFalse, reason: 'not extractable / searchable');
    expect(objs, isEmpty, reason: 'the marked page is a picture now: no text object left (documented)');
    expect(String.fromCharCodes(raw).contains('TN59'), isFalse, reason: 'not in the file bytes');
    expect(pages[1].contains('TN59') && pages[1].contains('Keep this line visible'), isTrue, reason: 'an unmarked page stays text');
    expect(dark, greaterThan(.9), reason: 'a black box where the line was');
    expect(kept, greaterThan(.02), reason: 'the unmarked line is still drawn');
    await close(t);
  });

  testWidgets('PDF → Word: Word-made PDF converted, .docx reopened', (t) async {
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => fixture('docx_columns.ref.pdf')))!, 'Newsletter.pdf');
    final truth = (await t.runAsync(() => pagesText(doc.path)))!.join('\n');
    a.container.read(routerProvider).push('/convert?dir=from_pdf&doc=${doc.id}');
    await until(t, find.text('Convert to Word (.docx)'));
    await settle(t, 1500);
    await shot(t, 'pdf_to_word');
    final sw = Stopwatch()..start();
    final saved = await runAndSave(t, a.container, find.text('Convert to Word (.docx)'));
    await shot(t, 'pdf_to_word_saved');
    final blocks = readDocx(Uint8List.fromList((await t.runAsync(() => File(saved.path).readAsBytes()))!));
    final text = blocks.map((b) => switch (b) { ParaBlock() => b.runs.map((r) => r.text).join(), TableBlock() => b.rows.expand((r) => r).join(' '), _ => '' }).join('\n');
    final rc = recall(truth, text);
    log('pdf->word: ${saved.displayName} ${saved.sizeBytes} B in ${sw.elapsedMilliseconds} ms, ${blocks.length} blocks, words kept ${(rc * 100).toStringAsFixed(1)} %');
    expect(saved.displayName.toLowerCase(), endsWith('.docx'));
    expect(rc, greaterThan(.9), reason: 'editable text kept');
    await close(t);
  });

  // Truth = the words of Word's / Excel's own PDF of the same file (test_assets/conversion/*.ref.pdf).
  for (final (input, route, label) in [('docx_text_styles.docx', '/convert', 'Word'), ('xlsx_invoice.xlsx', '/convert?kind=excel', 'Excel')]) {
    testWidgets('$label → PDF: ${input.split('.').first} converted on the phone, PDF reopened', (t) async {
      final a = await app(t);
      final bytes = (await t.runAsync(() => fixture(input)))!;
      final doc = await seed(t, a.repo, bytes, input);
      final refPath = '${(await t.runAsync(getApplicationSupportDirectory))!.path}/qa_in/${input.split('.').first}.ref.pdf';
      final truth = (await t.runAsync(() => pagesText(refPath)))!.join('\n');
      a.container.read(routerProvider).push('$route${route.contains('?') ? '&' : '?'}doc=${doc.id}');
      await until(t, find.text('Convert'));
      await settle(t, 1500);
      await shot(t, '${label.toLowerCase()}_to_pdf');
      final sw = Stopwatch()..start();
      final saved = await runAndSave(t, a.container, find.text('Convert').last);
      await shot(t, '${label.toLowerCase()}_to_pdf_saved');
      final pages = (await t.runAsync(() => pagesText(saved.path)))!;
      final rc = recall(truth, pages.join('\n'));
      final missing = words(truth).difference(words(pages.join('\n')));
      log('${label.toLowerCase()}->pdf: ${saved.displayName} ${saved.sizeBytes} B in ${sw.elapsedMilliseconds} ms, ${pages.length} page(s), words of the $label app\u2019s own PDF found ${(rc * 100).toStringAsFixed(1)} %, missing ${missing.take(20).toList()}');
      expect(saved.displayName.toLowerCase(), endsWith('.pdf'));
      expect(rc, greaterThan(.85), reason: 'the content is real text in the PDF');
      await close(t);
    });
  }

  testWidgets('Header & Footer: header text + default footer on every page, reopened', (t) async {
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => textPdf(['Chapter {n}', 'Body text of page {n}.'], pages: 3)))!, 'Handbook.pdf');
    a.container.read(routerProvider).push('/design?type=header_footer&doc=${doc.id}');
    await until(t, find.byKey(const ValueKey('hf-zone-header-1')));
    await settle(t, 2000);
    await shot(t, 'hf_open');
    await t.tap(find.byKey(const ValueKey('hf-zone-header-1')));
    await settle(t, 1200);
    final dropdown = find.byWidgetPredicate((w) => w is PopupMenuButton).first;
    await t.ensureVisible(dropdown);
    await t.pump();
    await t.tap(dropdown);
    await settle(t, 800);
    await t.tap(find.text('Text').last);
    await settle(t, 800);
    final field = find.widgetWithText(TextField, 'Enter header text');
    await t.ensureVisible(field);
    await t.enterText(field, 'QA HEADER R8');
    await settle(t, 1200);
    FocusManager.instance.primaryFocus?.unfocus();
    await settle(t, 800);
    await shot(t, 'hf_set');
    final saved = await runAndSave(t, a.container, find.text('Apply to 3 pages'));
    await shot(t, 'hf_saved');
    final pages = (await t.runAsync(() => pagesText(saved.path)))!;
    for (final (i, p) in pages.indexed) {
      log('hf: page ${i + 1} "${p.replaceAll('\n', ' | ')}"');
      expect(p.contains('QA HEADER R8'), isTrue, reason: 'header on page ${i + 1}');
      expect(p.contains('${i + 1}') && p.contains('3'), isTrue, reason: 'page X of 3 in the footer');
      expect(p.contains('Handbook'), isTrue, reason: 'file name in the footer');
    }
    await close(t);
  });

  testWidgets('Object controls: move / resize / delete at 1x and pinch-zoomed give the same page result, reopened', (t) async {
    final a = await app(t);
    final doc = await seed(t, a.repo, (await t.runAsync(() => textPdf(['Object controls page'])))!, 'Objects.pdf');
    final router = a.container.read(routerProvider);
    router.push('/editor?doc=${doc.id}');
    await until(t, find.byType(PageEditCanvas));
    await settle(t, 2000);
    PageEditCanvas canvas() => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
    T item<T extends EditItem>(String id) => canvas().history.items.firstWhere((i) => i.id == id) as T;

    Future<TextItem> addText(String text, Offset at) async {
      await leaveFocus(t);
      await t.tap(find.byTooltip('Add text'));
      await settle(t, 800);
      await t.tapAt(onCanvas(t, at));
      await settle(t, 800);
      if (find.byType(TextField).evaluate().isEmpty) {
        await t.tapAt(onCanvas(t, at)); // the first tap only deselected the previous object
        await settle(t, 800);
      }
      await t.enterText(find.byType(TextField).last, text);
      await t.tap(find.text('Done').last);
      await settle(t, 1000);
      return canvas().history.items.whereType<TextItem>().firstWhere((i) => i.text == text);
    }

    Future<void> drag(Offset fromView, Offset byView) async {
      final from = onCanvas(t, fromView);
      await t.dragFrom(from, onCanvas(t, fromView + byView) - from);
      await settle(t, 600);
    }

    // Selecting an object puts Edit PDF in focus: it zooms to the object by itself (text at ~22 px). Level 1 = that
    // zoom, level 2 = pinched about 2x further with the object brought to the middle of the canvas.
    final results = <String, Size>{};
    double scale() => canvas().viewport!.value.getMaxScaleOnAxis();
    for (final (zoomed, text, at) in [(false, 'Zoom A', const Offset(120, 300)), (true, 'Zoom B', const Offset(120, 520))]) {
      final level = zoomed ? 'pinched' : 'focus';
      var it = await addText(text, at);
      if (canvas().selectedId != it.id) {
        await t.tapAt(onCanvas(t, it.box.center));
        await settle(t, 600);
      }
      final before = scale();
      if (zoomed) {
        await pinch(t, onCanvas(t, it.box.center), 40, 80, end: t.getRect(find.byType(PageEditCanvas)).center);
        expect(scale(), greaterThan(before * 1.5), reason: 'the pinch zoomed in');
      }
      log('objects $level: viewport scale ${scale().toStringAsFixed(2)} (before the pinch ${before.toStringAsFixed(2)}), resize handle at ${t.getCenter(find.byKey(const Key('object-resize')))} in ${t.getRect(find.byType(PageEditCanvas))}');
      expect(find.byKey(const Key('object-resize')), findsOneWidget, reason: 'handles at $level');
      expect(t.getSize(find.byKey(const Key('object-delete'))), const Size(48, 48), reason: '48 dp target at $level');
      await shot(t, 'objects_$level');
      // Resize from the handle itself, where a finger takes it, by 60 x 12 page points; then move from the body.
      final start = it.box;
      final handle = t.getCenter(find.byKey(const Key('object-resize')));
      await t.dragFrom(handle, onCanvas(t, start.bottomRight + const Offset(60, 12)) - onCanvas(t, start.bottomRight));
      await settle(t, 600);
      it = item<TextItem>(it.id);
      log('objects $level: resized $start -> ${it.box}, font ${it.size.toStringAsFixed(1)} pt');
      expect((it.box.topLeft - start.topLeft).distance, lessThan(.01), reason: 'the opposite corner stays at $level');
      results[level] = it.box.size;
      final sized = it.box;
      await drag(it.box.center, const Offset(40, 30));
      it = item<TextItem>(it.id);
      log('objects $level: moved $sized -> ${it.box}');
      expect((it.box.topLeft - sized.topLeft - const Offset(40, 30)).distance, lessThan(1.5), reason: 'moved 40, 30 pt at $level');
      if (zoomed) {
        // Both fingers on the selected text (both on the screen): the page zooms out, the text stays.
        final s0 = scale(), body = it.box, c = onCanvas(t, Offset(it.box.left + 25, it.box.center.dy)), canvasBox = t.getRect(find.byType(PageEditCanvas));
        expect(canvasBox.contains(c + const Offset(30, 0)) && canvasBox.contains(c - const Offset(30, 0)), isTrue, reason: 'both fingers land on the canvas');
        await pinch(t, c, 30, 15);
        log('objects pinched: pinch over the selected text: scale ${s0.toStringAsFixed(2)} -> ${scale().toStringAsFixed(2)}, text $body -> ${item<TextItem>(it.id).box}');
        expect(scale(), lessThan(s0), reason: 'the pinch zoomed out');
        expect((item<TextItem>(it.id).box.topLeft - body.topLeft).distance, lessThan(.01), reason: 'two fingers never drag the object');
      }
    }
    log('objects: sizes after the same resize: focus zoom ${results['focus']} vs pinched ${results['pinched']}');
    expect((results['focus']!.width - results['pinched']!.width).abs(), lessThan(1.5), reason: 'same page result at both zoom levels');
    expect((results['focus']!.height - results['pinched']!.height).abs(), lessThan(1.5));
    expect(results['focus']!.width, greaterThan(100), reason: 'grown by the drag');

    // The X on a third object deletes it (zoomed).
    final gone = await addText('Delete me', const Offset(300, 700));
    if (canvas().selectedId != gone.id) {
      await t.tapAt(onCanvas(t, gone.box.center));
      await settle(t, 600);
    }
    await pinch(t, onCanvas(t, gone.box.center), 40, 80, end: t.getRect(find.byType(PageEditCanvas)).center);
    await t.tap(find.byKey(const Key('object-delete')));
    await settle(t, 800);
    expect(canvas().history.items.whereType<TextItem>().where((i) => i.text == 'Delete me'), isEmpty, reason: 'the X deleted it');
    await leaveFocus(t);
    log('objects before save: ${canvas().history.items.whereType<TextItem>().map((i) => '"${i.text}" ${i.box} ${i.size} pt ${i.align.name} rotation ${i.rotation}').join('; ')}');
    final saved = await runAndSave(t, a.container, find.text('Save as new PDF'));
    final objs = (await t.runAsync(() => readTextObjects(saved.path, 0)))!;
    final za = objs.firstWhere((o) => o.text.contains('Zoom A')), zb = objs.firstWhere((o) => o.text.contains('Zoom B'));
    log('objects reopened: "${za.text}" ${za.style.size.toStringAsFixed(1)} pt at ${za.viewRect}; "${zb.text}" ${zb.style.size.toStringAsFixed(1)} pt at ${zb.viewRect}; others ${objs.map((o) => o.text).toList()}');
    expect((za.style.size - zb.style.size).abs(), lessThan(.5), reason: 'same font size from the same resize at 1x and 2.5x');
    expect(objs.any((o) => o.text.contains('Delete me')), isFalse);
    await close(t);
  });

  testWidgets('quick actions: Settings switch posts the notification, its Sign button opens Sign', (t) async {
    final a = await app(t);
    await seed(t, a.repo, (await t.runAsync(() => textPdf(['Quick action contract'])))!, 'Quick.pdf');
    final router = a.container.read(routerProvider);
    router.go('/settings');
    await settle(t, 2000);
    final toggle = find.byKey(const Key('quickActionsToggle'));
    await t.scrollUntilVisible(toggle, 300, scrollable: find.descendant(of: find.byType(ListView).first, matching: find.byType(Scrollable)).first);
    await settle(t, 500);
    await t.tap(toggle);
    await settle(t, 2000);
    expect(a.container.read(settingsProvider).quickActions, isTrue, reason: 'on (permission granted by the runner)');
    await shot(t, 'quick_actions_on');
    log('QUICK ACTIONS ON: waiting for a tap on the notification');
    for (var i = 0; i < 480 && find.text('Choose a document').evaluate().isEmpty; i++) {
      await settle(t, 250);
    }
    expect(find.text('Choose a document'), findsOneWidget, reason: 'Sign from the notification asks for a document');
    final entry = find.descendant(of: find.byType(BottomSheet), matching: find.textContaining('Quick'));
    await until(t, entry, seconds: 10);
    await settle(t, 1000);
    await shot(t, 'quick_actions_picker');
    await t.tap(entry.first);
    await until(t, find.byType(SignScreen), seconds: 15);
    expect(find.byType(SignScreen), findsOneWidget, reason: 'the notification opened Sign');
    log('QUICK ACTIONS: Sign opened from the notification');
    await settle(t, 1500);
    await shot(t, 'quick_actions_sign');
    await settle(t, 15000); // the runner taps the notification's X meanwhile (the app must still run)
    await close(t);
  }, timeout: const Timeout(Duration(minutes: 4)));
}
