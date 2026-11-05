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
//
// Coverage flows (the end of main(), docs/round8/qa/COVERAGE.md): every check is a soft check (Soft): a failure is
// recorded and the flow goes on while the next step can still run; each flow ends with its failed checks and the
// steps it did not reach. Runner: docs/round8/qa/run_r8_coverage.sh (camera permission, closes Google's full-screen
// test ads, sends the open-with intents); My designs needs the QA flavor (FLAVOR=qa). Which flows to run at all:
// python tool/affected_tests.py --flows (never rerun a confirmed, unaffected flow).
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:camera/camera.dart' show CameraPreview;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart' show AdWidget, NativeTemplateStyle;
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' as pdfc show PdfColor, PdfColors;
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/ads/rewards.dart' show RewardKind;
import 'package:pdf_nova/core/ai/ai_models.dart';
import 'package:pdf_nova/core/ai/ai_service.dart' show AiProvider;
import 'package:pdf_nova/core/ai/doc_index.dart' show AiCorpus;
import 'package:pdf_nova/core/conversion/ooxml.dart' show ParaBlock, TableBlock, readDocx;
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/pdf/image_pdf.dart';
import 'package:pdf_nova/core/pdf/pdf_ops.dart' show pageText, renderPageBgra;
import 'package:pdf_nova/core/pdf/pdfium_edit.dart' show pdfiumRead;
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/ai/ai_assistant_screen.dart' show cloudAiProvider;
import 'package:pdf_nova/features/pdf_editor/edit_items.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf_nova/features/pdf_tools/box_editor.dart';
import 'package:pdf_nova/features/read_aloud/read_aloud_screen.dart';
import 'package:pdf_nova/features/scan_review/crop_editor.dart';
import 'package:pdf_nova/features/scan_review/scan_review_screen.dart';
import 'package:pdf_nova/features/sign/sign_screen.dart';
import 'package:pdf_nova/features/templates/my_designs.dart';
import 'package:pdfrx/pdfrx.dart';

import 'large_pdf_fixture.dart' show buildLargePdf, largePdfPages;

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
      initialSettingsProvider.overrideWithValue(AppSettings(onboardingDone: true, localeCode: 'en', themeMode: _dark ? ThemeMode.dark : ThemeMode.light)),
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

/// Since round 9 a design tool's apply button shows only after a real change (owner #6 / #34): make one.
Future<void> pickDesignChange(WidgetTester t, Finder change, {int seconds = 20}) async {
  await until(t, change, seconds: seconds); // the tool's screen is up (the 150-page document takes a while)
  // Built is not enough: in the lazily built settings list the control may sit below the fold. Scroll until it can
  // really be touched, then tap it at once (a further ensureVisible re-laid the panel out and the chip went offstage).
  final lists = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
  await t.scrollUntilVisible(change.hitTestable(), 150, scrollable: lists.last, maxScrolls: 40);
  await t.tap(change.hitTestable().first);
  await settle(t, 600);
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

// ---- Coverage flows (round 8 QA, docs/round8/qa/COVERAGE.md): soft checks, each flow from a fresh app ----------

/// Soft checks (round 8 QA rule): a failed check is recorded and the flow goes on wherever the next step can still
/// run; a step that throws (a missing button, a timeout) is recorded and the steps that need it are "not reached".
/// The flow fails once at its end, listing every failed check and every step not reached.
class Soft {
  Soft(this.flow);
  final String flow;
  final failed = <String>[];
  final notReached = <String>[];

  /// Records [what] when [ok] is false; returns [ok].
  bool check(bool ok, String what) {
    if (!ok) {
      failed.add(what);
      log('CHECK FAILED [$flow] $what');
    }
    return ok;
  }

  /// Runs one step; false when it threw (recorded) or when a step it [needs] did not work (then: not reached).
  Future<bool> step(String name, Future<void> Function() body, {bool needs = true}) async {
    if (!needs) {
      notReached.add(name);
      log('NOT REACHED [$flow] $name');
      return false;
    }
    try {
      await body();
      return true;
    } catch (e) {
      failed.add('$name: ${'$e'.split('\n').where((l) => l.trim().isNotEmpty).take(4).join(' ')}');
      log('STEP FAILED [$flow] $name: $e');
      return false;
    }
  }

  /// Ends the flow: unmounts the app, then fails with the list when anything went wrong.
  Future<void> finish(WidgetTester t) async {
    log('RESULT [$flow] ${failed.length} failed check(s), ${notReached.length} step(s) not reached');
    await close(t);
    if (failed.isNotEmpty || notReached.isNotEmpty) {
      fail(['$flow:', for (final f in failed) '  FAILED $f', for (final n in notReached) '  NOT REACHED $n'].join('\n'));
    }
  }
}

/// The real app with another plan than [app]'s Pro: [pro] null = the build's own gate (the QA flavor is Pro by
/// itself), false = Free; [overrides] replace providers (a counted ad provider, a recording AI backend).
Future<({ProviderContainer container, DocumentRepository repo})> appAs(WidgetTester t, {bool? pro, AppSettings? settings, List overrides = const []}) async {
  final db = PdfNovaDatabase(NativeDatabase.memory());
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(settings ?? AppSettings(onboardingDone: true, localeCode: 'en', themeMode: _dark ? ThemeMode.dark : ThemeMode.light)),
      if (pro != null) isPremiumProvider.overrideWithValue(pro),
      ...overrides,
    ],
  );
  await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
  await settle(t, 1500);
  return (container: container, repo: container.read(documentRepositoryProvider));
}

/// An image-only page (a "scan"): [lines] drawn at 200 DPI on white, no text layer. Call inside runAsync.
Future<List<int>> scanPdf(List<String> lines) async {
  const w = 1654, h = 2339;
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec)..drawRect(const Rect.fromLTWH(0, 0, 1654, 2339), Paint()..color = Colors.white);
  var y = 180.0;
  for (final line in lines) {
    final tp = TextPainter(
      text: TextSpan(text: line, style: const TextStyle(fontFamily: 'Inter', fontSize: 60, color: Color(0xFF111111), height: 1.3)),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: w - 280.0);
    tp.paint(canvas, Offset(140, y));
    y += tp.height + 40;
  }
  final image = await rec.endRecording().toImage(w, h);
  final png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  image.dispose();
  final dir = await Directory('${Directory.systemTemp.path}/qa_scan').create(recursive: true);
  final file = await File('${dir.path}/scan_${lines.first.length}_${lines.length}.png').writeAsBytes(png);
  return imagesToPdf([ImageInput(file.path)], const ImagePdfOptions(marginPt: 0, paper: PaperSize.fitImage, jpegQuality: 90));
}

/// Page 1 of [path] through PDFium's characters (text inside form XObjects too), in view points: the box of
/// [header] and the top of every other visible character; null when absent.
Future<(Rect?, double?)> underHeader(String path, String header) async {
  final d = await PdfDocument.openFile(path);
  try {
    final p = d.pages.first;
    final text = await p.loadStructuredText();
    final at = text.fullText.indexOf(header);
    Rect? band;
    double? top;
    for (var i = 0; i < text.fullText.length && i < text.charRects.length; i++) {
      if (text.fullText[i].trim().isEmpty || text.charRects[i].isEmpty) continue;
      final r = text.charRects[i].toRect(page: p, scaledPageSize: Size(p.width, p.height));
      if (at >= 0 && i >= at && i < at + header.length) {
        band = band?.expandToInclude(r) ?? r;
      } else {
        top = math.min(top ?? r.top, r.top);
      }
    }
    return (band, top);
  } finally {
    await d.dispose();
  }
}

/// A one-page letterhead: a coloured band with the company name at the top, the rest of the page blank.
Future<List<int>> letterheadPdf() {
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.Column(
        children: [
          pw.Container(
            height: 90,
            color: const pdfc.PdfColor.fromInt(0xFF3525CD),
            padding: const pw.EdgeInsets.all(28),
            alignment: pw.Alignment.centerLeft,
            child: pw.Text('R8 ACME Studio', style: const pw.TextStyle(fontSize: 24, color: pdfc.PdfColors.white)),
          ),
        ],
      ),
    ),
  );
  return doc.save();
}

/// The app's real ad provider (Google's official test ad units in a debug build), counted for the checks. Every
/// full-screen ad is logged ("FULL-SCREEN AD"): the runner closes it on the device.
class CountingAds implements AdProvider {
  CountingAds(this.real);
  final AdProvider real;
  final rewarded = <String>[];
  var interstitials = 0, slotLoads = 0;

  /// Full-screen ads asked for and not closed yet (an interstitial is counted only once it closes).
  var open = 0;

  @override
  Future<RewardOutcome> showRewarded({RewardKind kind = RewardKind.documents, SsvOptions? ssv}) async {
    log('FULL-SCREEN AD: rewarded requested');
    open++;
    try {
      final o = await real.showRewarded(kind: kind, ssv: ssv);
      rewarded.add(o is RewardUnavailable ? 'unavailable (${o.reason})' : '${o.runtimeType}');
      log('rewarded ad -> ${rewarded.last}');
      return o;
    } finally {
      open--;
    }
  }

  @override
  Future<bool> showInterstitial({bool ocr = false}) async {
    open++;
    try {
      final shown = await real.showInterstitial(ocr: ocr);
      if (shown) interstitials++;
      log('interstitial at a safe transition: ${shown ? 'shown' : 'none ready'}');
      return shown;
    } finally {
      open--;
    }
  }

  @override
  Future<void> preload() => real.preload();

  @override
  Future<void> preloadRewarded(RewardKind kind) => real.preloadRewarded(kind);

  @override
  Future<SlotAd?> loadSlotAd(NativeTemplateStyle style, {bool panel = false}) {
    slotLoads++;
    return real.loadSlotAd(style, panel: panel);
  }
}

/// How long a flow waits for a full-screen test ad to go: run_r8_coverage.sh's closer taps its close button (else
/// BACK) once it has been on screen 36 s (past a rewarded ad's countdown); test/tool/qa_runner_test.dart keeps the two
/// in step.
const fullScreenAdSeconds = 60;

/// Waits until every full-screen ad [ads] handed out is closed, at most [fullScreenAdSeconds] (device round 2: a fixed
/// 20 s checked the interstitial while it was still up, and the next rewarded ad got RewardBusy behind it).
Future<void> untilAdsClosed(WidgetTester t, CountingAds ads) async {
  await settle(t, 2000); // Done -> the coordinator asks for its interstitial
  for (var i = 0; i < fullScreenAdSeconds * 4 && ads.open > 0; i++) {
    await settle(t, 250);
  }
}

/// The cloud AI as the ads flow sees it: no network; records what the free AI gate lets through.
class RecordingAi implements AiProvider {
  final calls = <String>[];
  @override
  String get label => 'QA recorder';
  @override
  bool get isCloud => true;
  @override
  Future<DocumentSummary> summarize(AiCorpus corpus, {int doc = 0, required String locale}) async {
    calls.add('summarize');
    return const DocumentSummary(type: DocType.generic, fields: [], overview: 'R8 recorded summary.', generated: true, pageCount: 1);
  }

  @override
  dynamic noSuchMethod(Invocation i) {
    calls.add('${i.memberName}');
    throw UnimplementedError('${i.memberName}');
  }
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

  // ---- Coverage flows: soft checks (Soft), each from a fresh app; see docs/round8/qa/COVERAGE.md ----------------

  testWidgets('camera scan: capture, compact review, OCR off by default, saved PDF reopened', (t) async {
    final s = Soft('camera scan');
    final a = await app(t);
    final router = a.container.read(routerProvider);
    final opened = await s.step('open the camera (the runner grants CAMERA)', () async {
      router.push('/scanner');
      await until(t, find.byType(CameraPreview), seconds: 20);
      expect(find.byType(CameraPreview), findsOneWidget, reason: 'camera preview');
      await settle(t, 4000);
      await shot(t, 'scan_camera');
    });
    final captured = await s.step('capture by hand, accept the crop', () async {
      await t.tap(find.bySemanticsLabel('Capture page'));
      await until(t, find.byType(CropEditor), seconds: 40);
      expect(find.byType(CropEditor), findsOneWidget, reason: 'the photo was taken');
      await settle(t, 1500);
      await shot(t, 'scan_crop');
      await t.tap(find.text('Apply'));
      await until(t, find.byType(ScanReviewScreen), seconds: 20);
      expect(find.byType(ScanReviewScreen), findsOneWidget);
      await settle(t, 6000); // the processed preview is made in the background
      await shot(t, 'scan_review');
    }, needs: opened);
    await s.step('review: one-line header, icon tools, small filter row, hint gone at the first touch (#22-#25)', () async {
      s.check(t.widget<Text>(find.byKey(const Key('scan-page-count'))).data == '1 / 1', 'page count "1 / 1"');
      s.check(find.text('Done · 1').evaluate().length == 1, '"Done · 1" in the header');
      final retake = t.getRect(find.byKey(const Key('scan-retake'))), count = t.getRect(find.byKey(const Key('scan-page-count')));
      s.check((retake.center.dy - count.center.dy).abs() < 4 && retake.height <= 48, 'Retake · 1 / 1 · Done on one compact line');
      for (final name in ['Crop', 'Rotate', 'Clean Up', 'Delete']) {
        s.check(find.byTooltip(name).evaluate().length == 1, '$name: an icon with a tooltip');
        s.check(find.descendant(of: find.byTooltip(name), matching: find.text(name)).evaluate().isEmpty, '$name: no permanent text label');
      }
      final filters = find.ancestor(of: find.text('Original'), matching: find.byWidgetPredicate((w) => w is ListView && w.scrollDirection == Axis.horizontal));
      s.check(filters.evaluate().length == 1 && t.getSize(filters).height <= 80, 'Smart Filters: one low horizontal row');
      final hint = find.byKey(const Key('scan-gesture-hint'));
      s.check(hint.evaluate().length == 1, 'the pinch / hold hint floats over the page');
      await t.tapAt(t.getCenter(find.byType(InteractiveViewer).first));
      await settle(t, 800);
      final fade = find.ancestor(of: hint, matching: find.byType(AnimatedOpacity));
      s.check(fade.evaluate().isNotEmpty && t.widget<AnimatedOpacity>(fade.first).opacity == 0, 'the hint fades after the first touch');
      await shot(t, 'scan_review_touched');
    }, needs: captured);
    late Document saved;
    final exported = await s.step('Save scan: OCR off by default (#32), Export as PDF', () async {
      await t.tap(find.text('Done · 1'));
      await until(t, find.widgetWithText(SwitchListTile, 'Make searchable (OCR)'), seconds: 10);
      await settle(t, 1000);
      s.check(!t.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Make searchable (OCR)')).value, 'OCR is off by default after a scan');
      await shot(t, 'scan_export');
      saved = await runAndSave(t, a.container, find.text('Export as PDF').last);
      await shot(t, 'scan_saved');
    }, needs: captured);
    await s.step('the saved PDF reopens: one page, no text layer', () async {
      final pages = (await t.runAsync(() => pagesText(saved.path)))!;
      log('camera scan: ${saved.displayName} ${saved.sizeBytes} B, ${pages.length} page(s), text "${pages.join().trim()}"');
      s.check(saved.displayName.toLowerCase().endsWith('.pdf'), 'a PDF');
      s.check(pages.length == 1, 'one page (${pages.length})');
      s.check(pages.join().trim().isEmpty, 'no OCR text layer unless asked for');
    }, needs: exported);
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('ads (Free, Google test ad units): slot on Home / Files / Tools, interstitial after 15 s, AI two rewarded ads, rewarded document reset', (t) async {
    final s = Soft('ads');
    late CountingAds ads;
    final ai = RecordingAi();
    final a = await appAs(
      t,
      pro: false,
      settings: AppSettings(onboardingDone: true, aiConsent: true, localeCode: 'en', themeMode: _dark ? ThemeMode.dark : ThemeMode.light),
      overrides: [
        adProviderProvider.overrideWith((ref) {
          final consent = ref.watch(consentServiceProvider);
          return ads = CountingAds(AdMobProvider(canRequestAds: () => consent.canRequestAds));
        }),
        cloudAiProvider.overrideWithValue(ai),
      ],
    );
    final started = DateTime.now();
    final router = a.container.read(routerProvider);
    final credits = a.container.read(creditRepositoryProvider);
    final doc = await seed(t, a.repo, (await t.runAsync(() => textPdf(['Invoice total 120 EUR, due on 12 March 2026.'])))!, 'Ads.pdf');
    final slot = find.byKey(const Key('ad-slot'));
    final slotShown = await s.step('Free: a native test ad in the reserved slot on Home (#64)', () async {
      router.go('/home');
      await until(t, slot, seconds: 60);
      log('ads: consent allows requests ${a.container.read(consentServiceProvider).canRequestAds}, slot loads ${ads.slotLoads}');
      expect(slot, findsOneWidget, reason: 'a Google test native ad fills the slot');
      s.check((t.getSize(slot).height - 104).abs() < .5, 'the slot is 104 dp tall (${t.getSize(slot).height})');
      s.check(find.descendant(of: slot, matching: find.byType(AdWidget)).evaluate().isNotEmpty, "Google's own ad view, no placeholder");
      await shot(t, 'ads_home');
    });
    await s.step('the same ad on Files and Tools, above the tab bar; none on Settings', () async {
      final loadsBefore = ads.slotLoads;
      for (final (route, name) in [('/files', 'files'), ('/tools', 'tools')]) {
        router.go(route);
        await settle(t, 2500);
        if (s.check(slot.evaluate().length == 1, 'slot on $name')) {
          s.check(t.getRect(slot).bottom <= t.getRect(find.byType(BackdropFilter).last).top + .5, 'the slot sits above the tab bar on $name');
        }
        await shot(t, 'ads_$name');
      }
      router.go('/settings');
      await settle(t, 1500);
      s.check(slot.evaluate().isEmpty, 'no slot on Settings');
      s.check(ads.slotLoads == loadsBefore, 'the same slot ad across tabs ($loadsBefore -> ${ads.slotLoads} loads)');
      router.go('/home');
      await settle(t, 1000);
    }, needs: slotShown);
    await s.step('after 15 s of use a saved export uses one free document and Done shows an interstitial (#65)', () async {
      final wait = 16 - DateTime.now().difference(started).inSeconds;
      if (wait > 0) await settle(t, wait * 1000);
      final before = (await t.runAsync(credits.read))!.credits;
      router.push('/design?type=watermark&doc=${doc.id}');
      await pickDesignChange(t, find.text('DRAFT'));
      await until(t, find.text('Apply watermark'));
      await settle(t, 1500);
      await runAndSave(t, a.container, find.text('Apply watermark'));
      final after = (await t.runAsync(credits.read))!.credits;
      s.check(after == before - 1, 'one free document used ($before -> $after)');
      log('FULL-SCREEN AD: an interstitial may follow Done');
      await t.tap(find.text('Done').last);
      await untilAdsClosed(t, ads); // the runner closes the full-screen ad meanwhile
      s.check(ads.interstitials >= 1, 'an interstitial at the first safe transition after 15 s (${ads.interstitials})');
      router.go('/home');
      await settle(t, 1500);
    });
    await s.step('free AI: Ad 1 / 2 and Ad 2 / 2 (real rewarded test ads), then exactly one request (#66)', () async {
      router.push('/ai/summary?doc=${doc.id}');
      await until(t, find.text('Ad 1 of 2'), seconds: 30);
      expect(find.text('Ad 1 of 2'), findsOneWidget, reason: 'opening Summarize asks for the first ad');
      // The sheet slides in: tap "Watch ad" once it is where a finger can reach it (it was tapped off screen).
      final watch = find.text('Watch ad').hitTestable();
      await until(t, watch, seconds: 10);
      await shot(t, 'ads_ai_gate');
      await t.tap(watch);
      await until(t, find.text('Ad 2 of 2'), seconds: 150);
      expect(find.text('Ad 2 of 2'), findsOneWidget, reason: 'the first ad was earned (${ads.rewarded})');
      expect(ai.calls, isEmpty, reason: 'nothing sent after one ad');
      await until(t, watch, seconds: 10);
      await t.tap(watch);
      await until(t, find.text('R8 recorded summary.'), seconds: 150);
      s.check(find.text('R8 recorded summary.').evaluate().isNotEmpty, 'the summary after the second ad (${ads.rewarded})');
      s.check(ai.calls.length == 1 && ai.calls.single == 'summarize', 'exactly one AI request (${ai.calls})');
      await shot(t, 'ads_ai_done');
      router.go('/home');
      await settle(t, 1500);
    });
    await s.step('no free document left: a rewarded ad resets the allowance to 3 and the export goes on (#65)', () async {
      while ((await t.runAsync(credits.read))!.credits > 0) {
        await t.runAsync(() => credits.recordSuccessfulExport(premium: false));
      }
      router.push('/design?type=watermark&doc=${doc.id}');
      await pickDesignChange(t, find.text('DRAFT'));
      await until(t, find.text('Apply watermark'));
      await settle(t, 1500);
      await t.tap(find.text('Apply watermark'));
      await until(t, find.text('Watch ad • unlock 3'), seconds: 15);
      expect(find.text('Watch ad • unlock 3'), findsOneWidget, reason: 'the reward offer');
      await shot(t, 'ads_reward_offer');
      await t.tap(find.text('Watch ad • unlock 3'));
      await until(t, find.text('Continue'), seconds: 150);
      expect(find.text('Continue'), findsOneWidget, reason: 'reward granted (${ads.rewarded})');
      await t.tap(find.text('Continue'));
      await until(t, find.text('Done'), seconds: 90);
      expect(find.text('Done'), findsWidgets, reason: 'the export went on and saved');
      final left = (await t.runAsync(credits.read))!.credits;
      s.check(left == 2, 'reset to 3, then one used: $left left');
    });
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 14)));

  testWidgets('open with: a PDF from another app is imported and opened; a URI of PDF NOVA’s own provider is refused', (t) async {
    final s = Soft('open with');
    final a = await app(t);
    final cache = (await t.runAsync(getTemporaryDirectory))!;
    final support = (await t.runAsync(getApplicationSupportDirectory))!;
    await t.runAsync(() async {
      // What another app could point PDF NOVA at: a file inside its own (non-exported) share provider (#67).
      final dir = await Directory('${cache.path}/share_plus').create(recursive: true);
      await File('${dir.path}/r8_probe.pdf').writeAsBytes(await textPdf(['OWN PROVIDER PROBE']));
    });
    log('OPEN WITH READY: waiting for the runner’s two VIEW intents');
    Document? got;
    final arrived = await s.step('the shared PDF (MediaStore URI) is imported and opens in the viewer', () async {
      for (var i = 0; i < 600 && got == null; i++) {
        await settle(t, 250);
        got = (await t.runAsync(() => a.repo.watch().first))!.where((d) => d.displayName.toLowerCase().contains('r8_openwith')).firstOrNull;
      }
      expect(got, isNotNull, reason: 'imported into the library');
      await settle(t, 3000);
      s.check(find.byType(PdfViewer).evaluate().isNotEmpty, 'opened in the viewer');
      await shot(t, 'open_with_viewer');
    });
    await s.step('the library copy is the shared file (the runner pushed the same PDF into qa_in)', () async {
      final truth = (await t.runAsync(() => pagesText('${support.path}/qa_in/docx_columns.ref.pdf')))!.join('\n');
      final text = (await t.runAsync(() => pagesText(got!.path)))!.join('\n');
      s.check(recall(truth, text) > .95, 'same words as the shared PDF (${(recall(truth, text) * 100).round()} %)');
    }, needs: arrived);
    await s.step('PDF NOVA’s own provider URI was refused: nothing copied, nothing opened (#67)', () async {
      await settle(t, 2000);
      final docs = (await t.runAsync(() => a.repo.watch().first))!;
      s.check(!docs.any((d) => d.displayName.toLowerCase().contains('r8_probe')), 'no r8_probe in the library (${docs.map((d) => d.displayName).toList()})');
      final incoming = Directory('${cache.path}/incoming');
      s.check(!(incoming.existsSync() && incoming.listSync(recursive: true).any((f) => f.path.contains('r8_probe'))), 'not copied into cache/incoming');
    });
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 4)));

  testWidgets('150-page PDF: viewer, page jump, Page Numbers on every page, reopened', (t) async {
    final s = Soft('150 pages');
    final a = await app(t);
    final sw = Stopwatch()..start();
    final bytes = (await t.runAsync(buildLargePdf))!;
    final doc = await seed(t, a.repo, bytes, 'Large handbook.pdf');
    log('150 pages: fixture ${bytes.length} B built and saved in ${sw.elapsedMilliseconds} ms, ${doc.pageCount} pages');
    s.check(doc.pageCount == largePdfPages, 'page count ${doc.pageCount}');
    final router = a.container.read(routerProvider);
    String chip(int n) => '$n / $largePdfPages';
    final opened = await s.step('the viewer opens it (#68)', () async {
      sw.reset();
      router.push('/viewer?doc=${doc.id}');
      await until(t, find.text(chip(1)), seconds: 30);
      expect(find.text(chip(1)), findsOneWidget, reason: 'the page chip says 1 / 150');
      log('150 pages: viewer ready in ${sw.elapsedMilliseconds} ms');
      s.check(sw.elapsedMilliseconds < 5000, 'ready in under 5 s (${sw.elapsedMilliseconds} ms)');
      await settle(t, 1500);
      await shot(t, 'large_viewer');
    });
    await s.step('the page navigator jumps to page 150', () async {
      await t.tap(find.text(chip(1)));
      await settle(t, 600);
      final field = t.widget<TextField>(find.byType(TextField).last);
      field.controller!.text = '$largePdfPages';
      field.onSubmitted!('$largePdfPages');
      await until(t, find.text(chip(largePdfPages)), seconds: 20);
      expect(find.text(chip(largePdfPages)), findsOneWidget);
      await settle(t, 1500);
      await shot(t, 'large_page_150');
    }, needs: opened);
    late Document numbered;
    final applied = await s.step('Page Numbers on all 150 pages, the navigator floating in the preview', () async {
      router.go('/home');
      await settle(t, 1000);
      router.push('/design?type=page_numbers&doc=${doc.id}');
      await pickDesignChange(t, find.byKey(const ValueKey('pn-pos-BR')), seconds: 30);
      await until(t, find.text('Apply numbers'), seconds: 30);
      await settle(t, 2000);
      // The page navigator is now the preview's own page counter with side arrows (DocumentCanvas).
      s.check(find.descendant(of: find.byKey(const ValueKey('page-preview')), matching: find.byKey(const ValueKey('page-counter'))).evaluate().length == 1, 'page counter in the preview');
      await shot(t, 'large_page_numbers');
      sw.reset();
      numbered = await runAndSave(t, a.container, find.text('Apply numbers'), seconds: 600);
      log('150 pages: numbered and saved in ${sw.elapsedMilliseconds} ms');
    });
    await s.step('reopened: 150 pages, each with its number', () async {
      final before = (await t.runAsync(() => pagesText(doc.path)))!;
      final after = (await t.runAsync(() => pagesText(numbered.path)))!;
      s.check(after.length == largePdfPages, '${after.length} pages');
      for (final n in [1, 2, 75, 149, 150]) {
        if (n <= after.length) s.check(count(after[n - 1], '$n') > count(before[n - 1], '$n'), 'page $n carries its number');
      }
    }, needs: applied);
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 15)));

  testWidgets('Read Aloud: OCR Text on a scanned page joins the session, nothing saved', (t) async {
    final s = Soft('read aloud ocr');
    final a = await app(t);
    const lines = ['Quarterly maintenance report', 'The north building passed every safety inspection.', 'Replace the lobby lights before winter.'];
    final doc = await seed(t, a.repo, (await t.runAsync(() => scanPdf(lines)))!, 'Scanned report.pdf');
    final before = (await t.runAsync(() => a.repo.watch().first))!.length;
    final offered = await s.step('no text layer: Read Aloud offers OCR Text right there (#34)', () async {
      a.container.read(routerProvider).push('/read-aloud?doc=${doc.id}');
      await until(t, find.byKey(const Key('read-ocr-here')), seconds: 30);
      expect(find.byKey(const Key('read-ocr-here')), findsOneWidget);
      await shot(t, 'read_ocr_offer');
    });
    final read = await s.step('OCR Text recognises the page on the phone', () async {
      await t.tap(find.byKey(const Key('read-ocr-here')));
      // read-view is there in page mode before OCR ends: wait for the OCR offer to give way to the text.
      for (var i = 0; i < 480 && (find.byKey(const Key('read-ocr-here')).evaluate().isNotEmpty || find.byKey(const Key('read-view')).evaluate().isEmpty); i++) {
        await settle(t, 250);
      }
      expect(find.byKey(const Key('read-view')), findsOneWidget, reason: 'the text joined the session');
    }, needs: offered);
    await s.step('Live text view shows the recognised words; still in Read Aloud; nothing saved', () async {
      if (find.text('Live text view').evaluate().isNotEmpty) {
        // Pressed directly: at the list's end it sits under the floating "more below" hint, which a tap would hit.
        t.widget<ButtonStyleButton>(find.ancestor(of: find.text('Live text view'), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)).first).onPressed!();
      }
      await settle(t, 1500);
      final shown = find.descendant(of: find.byKey(const Key('read-view')), matching: find.byType(RichText)).evaluate().map((e) => (e.widget as RichText).text.toPlainText()).join(' ');
      final rc = recall(lines.join(' '), shown);
      log('read aloud ocr: live text "${shown.substring(0, math.min(200, shown.length))}", words found ${(rc * 100).round()} %');
      s.check(rc >= .6, 'the OCR text is in the session (${(rc * 100).round()} % of the words)');
      s.check(find.byType(ReadAloudScreen).evaluate().isNotEmpty, 'stayed in Read Aloud');
      final after = (await t.runAsync(() => a.repo.watch().first))!.length;
      s.check(after == before, 'nothing saved ($before -> $after documents)');
      await shot(t, 'read_ocr_live');
    }, needs: read);
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('Edit PDF: an OCR line on a scan replaced once, the rest of the scan untouched, reopened', (t) async {
    final s = Soft('edit ocr');
    final a = await app(t);
    const lines = ['Invoice number 4821', 'The payment is due within thirty days of delivery.'];
    final doc = await seed(t, a.repo, (await t.runAsync(() => scanPdf(lines)))!, 'Scanned invoice.pdf');
    PageEditCanvas canvas() => t.widget<PageEditCanvas>(find.byType(PageEditCanvas));
    final offered = await s.step('Edit Text on a scan offers OCR', () async {
      a.container.read(routerProvider).push('/editor?doc=${doc.id}');
      await until(t, find.byKey(const Key('ocrEditCta')), seconds: 30);
      expect(find.byKey(const Key('ocrEditCta')), findsOneWidget);
      await shot(t, 'edit_ocr_offer');
    });
    late ExistingText target;
    final recognised = await s.step('make the text editable with OCR (English)', () async {
      await t.tap(find.byKey(const Key('ocrEditStart')));
      await settle(t, 1000);
      if (find.text('English').evaluate().isNotEmpty) await t.tap(find.text('English').last);
      await settle(t, 300);
      await t.ensureVisible(find.byKey(const Key('ocrEditRun')));
      await t.tap(find.byKey(const Key('ocrEditRun')));
      for (var i = 0; i < 480 && !canvas().existingText.any((e) => e.ocr != null); i++) {
        await settle(t, 250);
      }
      final found = canvas().existingText;
      log('edit ocr: ${found.length} line(s): ${found.map((e) => '"${e.text}"').join(', ')}');
      target = found.firstWhere((e) => e.text.contains('4821'));
      await shot(t, 'edit_ocr_lines');
    }, needs: offered);
    late Document saved;
    final edited = await s.step('edit the line in the inspector, Save as new PDF (#42)', () async {
      await t.tapAt(onCanvas(t, target.viewRect.center));
      await until(t, find.byKey(const Key('textInspector')), seconds: 10);
      expect(find.byKey(const Key('textInspector')), findsOneWidget);
      s.check(find.byKey(const Key('ocrDetected')).evaluate().isNotEmpty, 'the inspector says the line was recognised');
      // The inspector opens before its fields are built: wait for its text field.
      final field = find.descendant(of: find.byKey(const Key('textInspector')), matching: find.byType(TextField));
      await until(t, field, seconds: 15);
      await t.enterText(field.first, target.text.replaceAll('4821', '9930'));
      await settle(t, 800);
      final apply = find.descendant(of: find.byKey(const Key('textInspector')), matching: find.text('Apply'));
      await t.ensureVisible(apply);
      await t.pump();
      await t.tap(apply);
      await settle(t, 1200);
      await shot(t, 'edit_ocr_preview');
      await leaveFocus(t);
      saved = await runAndSave(t, a.container, find.text('Save as new PDF'));
    }, needs: recognised);
    await s.step('reopened: the new number once, the old one gone, the scan kept under it', () async {
      final text = (await t.runAsync(() => pagesText(saved.path)))!.join('\n');
      final objs = (await t.runAsync(() => readTextObjects(saved.path, 0)))!;
      final images = (await t.runAsync(() => pdfiumRead(saved.path, (e) => e.withPage(0, (p) => p.placedImages().length))))!;
      log('edit ocr: reopened text "${text.replaceAll('\n', ' | ')}", text objects ${objs.map((o) => '"${o.text}" ${o.viewRect}').toList()}, images $images');
      s.check(count(text, '9930') == 1, 'the new number once');
      s.check(!text.contains('4821'), 'the old number is not in the text layer');
      s.check(objs.where((o) => o.text.contains('9930')).length == 1 && !objs.any((o) => o.text.contains('4821')), 'the edited word once in the search layer, the old one gone');
      s.check(images >= 1, 'the scan image stays underneath');
      // Only the edited line is patched: the second line's ink is the same before and after.
      final box = target.viewRect;
      final below = Rect.fromLTWH(box.left, box.bottom + box.height * .8, box.width * 2, box.height * 1.4);
      final inkBefore = (await t.runAsync(() => darkShare(doc.path, 0, below)))!, inkAfter = (await t.runAsync(() => darkShare(saved.path, 0, below)))!;
      log('edit ocr: ink of the next line ${(inkBefore * 100).toStringAsFixed(1)} % -> ${(inkAfter * 100).toStringAsFixed(1)} %');
      s.check(inkBefore > .01 && (inkAfter - inkBefore).abs() < .01, 'the rest of the scan is untouched');
    }, needs: edited);
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 6)));

  testWidgets('My designs (Pro on the QA flavor): import a PDF letterhead, make a letter on it, reopened', (t) async {
    final s = Soft('my designs');
    final a = await appAs(t); // the build's own Pro gate: only the QA flavor is Pro by itself (runner: FLAVOR=qa)
    final pro = s.check(a.container.read(isPremiumProvider), 'Pro is on: run this flow on the QA flavor (FLAVOR=qa)');
    final store = a.container.read(myDesignStoreProvider);
    MyDesign? design;
    final imported = await s.step('import a PDF letterhead into My designs (#63)', () async {
      final file = (await t.runAsync(() async => File('${Directory.systemTemp.path}/r8_letterhead.pdf').writeAsBytes(await letterheadPdf())))!;
      design = (await t.runAsync(() => store.import(file, 'R8 letterhead')))!;
      log('my designs: imported "${design!.name}", text area top ${design!.top} bottom ${design!.bottom}');
      s.check(design!.top > 60, 'the header band is measured: text starts under it (${design!.top})');
    }, needs: pro);
    late Document letter;
    final made = await s.step('My designs → the design → Letter → Export PDF', () async {
      a.container.invalidate(myDesignsProvider);
      a.container.read(routerProvider).push('/create/designs');
      await until(t, find.text('R8 letterhead'), seconds: 20);
      await settle(t, 1500);
      await shot(t, 'my_designs_list');
      await t.tap(find.text('R8 letterhead').first);
      await until(t, find.text('Create a document on this design'), seconds: 10);
      await settle(t, 800);
      await t.tap(find.text('Letter').last);
      await until(t, find.text('Export PDF'), seconds: 20);
      await settle(t, 2000);
      await shot(t, 'my_designs_editor');
      letter = await runAndSave(t, a.container, find.text('Export PDF'));
    }, needs: imported);
    await s.step('reopened: the design behind, the letter text under its header', () async {
      final text = (await t.runAsync(() => pagesText(letter.path)))!.join('\n');
      log('my designs: letter text "${text.replaceAll('\n', ' | ').substring(0, math.min(200, text.length))}"');
      s.check(text.contains('R8 ACME Studio'), 'the design is on the page');
      s.check(text.contains('Alex Morgan'), 'the letter fields are text');
      // PDFium's characters, form XObjects included (the design is drawn as one): the letterhead's own text, and
      // the top of everything else on the page (the letter), which must start under it.
      final (brand, letterTop) = (await t.runAsync(() => underHeader(letter.path, 'R8 ACME Studio')))!;
      s.check(brand != null && letterTop != null && letterTop > brand.bottom + 10, 'the letter starts under the letterhead ($brand / letter top $letterTop)');
    }, needs: made);
    if (design != null) await t.runAsync(() => store.delete(design!)); // leave no QA design behind
    await s.finish(t);
  }, timeout: const Timeout(Duration(minutes: 4)));
}
