// Round 3 flows on a real Android device / emulator, inside the real app (router, settings, PDFium, the phone's
// TTS engine and media player). Screens are written to cache/qa as PNGs for visual checks.
// Run: flutter test integration_test/round3_device_test.dart -d <device> --flavor prod --no-uninstall
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/core/tts/audio_export.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

const _dark = bool.fromEnvironment('QA_DARK');

Future<List<int>> _doc(int pages) async {
  final doc = pw.Document();
  for (var n = 1; n <= pages; n++) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Chapter $n', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 12),
            for (var i = 0; i < 7; i++)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 8),
                child: pw.Text(
                  'Paragraph $i of page $n. PDF NOVA reads this text aloud with the voice of the phone, and the reading view reflows it into comfortable lines.',
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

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
    final dir = await Directory('${(await getTemporaryDirectory()).path}/qa').create(recursive: true);
    await File('${dir.path}/r3_$name${_dark ? '_dark' : ''}.png').writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
}

// ignore: avoid_print
void log(String s) => print('[r3] $s');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('round 3 flows', (t) async {
    await t.runAsync(pdfrxFlutterInitialize);
    final db = PdfNovaDatabase(NativeDatabase.memory());
    final repo = DocumentRepository(db);
    final docs = (await t.runAsync(
      () async => [await repo.saveBytes(await _doc(2), 'Two pages.pdf', sourceType: SourceType.imported), await repo.saveBytes(await _doc(6), 'Six pages.pdf', sourceType: SourceType.imported)],
    ))!;
    final two = docs[0], six = docs[1];
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(AppSettings(onboardingDone: true, localeCode: 'en', themeMode: _dark ? ThemeMode.dark : ThemeMode.light)),
        isPremiumProvider.overrideWithValue(false),
      ],
    );
    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    await settle(t, 1500);
    final router = container.read(routerProvider);
    Set<String> learned() => container.read(settingsProvider).learnedHints;
    const hint = 'Pinch with two fingers to zoom';

    // Home: CTA banner + background shapes; Tools: Edit & Markup first.
    router.go('/home');
    await settle(t, 2000);
    await t.scrollUntilVisible(find.byKey(const Key('homeCta')), 300, scrollable: find.byType(Scrollable).first);
    await settle(t, 600);
    expect(find.text('Explore Tools'), findsOneWidget);
    expect(find.text('Upgrade to Pro'), findsOneWidget);
    await shot(t, 'home_cta');
    router.go('/tools');
    await settle(t, 2000);
    expect(find.text('Edit & Markup'), findsWidgets);
    await shot(t, 'tools');
    router.go('/settings');
    await settle(t, 2000);
    await shot(t, 'settings');
    log('settings two-line titles: ${find.textContaining('\n').evaluate().map((e) => (e.widget as Text).data).toList()}');

    // A. Editor: compact page chip; per-tool pinch hint (Edit, then Whiteout).
    router.push('/editor?doc=${two.id}');
    await until(t, find.byType(PageEditCanvas));
    await settle(t, 1500);
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text(hint), findsOneWidget, reason: 'Edit teaches pinch the first time');
    await shot(t, 'editor');
    await t.tap(find.byKey(const ValueKey('page-nav-next'))); // the shared page canvas's side arrow (DocumentCanvas)
    await settle(t, 1000);
    expect(find.text('2 / 2'), findsOneWidget);
    final editorPage = t.getRect(find.byType(PageEditCanvas));
    await t.tapAt(editorPage.topLeft + Offset(editorPage.width * .5, editorPage.height * .92)); // blank foot of the page
    await settle(t, 1200);
    expect(find.text(hint), findsNothing, reason: 'touching the page fades the text');
    expect(find.byKey(const ValueKey('zoom-hint-dismiss')), findsOneWidget, reason: 'the small icon stays');
    await shot(t, 'editor_touched');
    await t.tap(find.byKey(const ValueKey('zoom-hint-dismiss')));
    await settle(t, 500);
    expect(find.byKey(const ValueKey('zoom-hint')), findsNothing);
    expect(learned(), contains('zoom:edit_text'));
    router.pop();
    await settle(t, 1000);
    if (find.text('Discard Changes').evaluate().isNotEmpty) {
      await t.tap(find.text('Discard Changes'));
      await settle(t, 800);
    }

    // B. Whiteout: its own pinch hint; Color · Copy · Delete under the mask, following it.
    router.push('/annotate?doc=${two.id}&tool=whiteout');
    await until(t, find.byType(PageEditCanvas));
    await settle(t, 1500);
    expect(find.text(hint), findsOneWidget, reason: 'Whiteout teaches it independently');
    final page = t.getRect(find.byType(PageEditCanvas));
    final start = page.topLeft + Offset(page.width * .2, page.height * .3);
    var g = await t.startGesture(start);
    await t.pump();
    for (var i = 0; i < 8; i++) {
      await g.moveBy(Offset(page.width * .06, 6));
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await settle(t, 800);
    final bar = find.byKey(const ValueKey('wo-selection-bar'));
    expect(bar, findsOneWidget);
    final before = t.getRect(bar);
    log('whiteout mask bottom≈${(start.dy + 48).toStringAsFixed(0)} bar=$before');
    await shot(t, 'whiteout_selected');
    g = await t.startGesture(start + Offset(page.width * .2, 24));
    await t.pump();
    for (var i = 0; i < 8; i++) {
      await g.moveBy(const Offset(0, 12));
      await t.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await settle(t, 800);
    final after = t.getRect(bar);
    log('whiteout bar after moving the mask 96 px: $after');
    expect(after.top - before.top, closeTo(96, 8));
    await t.tap(find.text('Copy'));
    await settle(t, 600);
    await shot(t, 'whiteout_copied');
    await t.tap(find.text('Color'));
    await settle(t, 800);
    await shot(t, 'whiteout_color_menu');
    await t.tap(find.textContaining('Black').last);
    await settle(t, 800);
    await t.tap(find.byTooltip('Delete')); // the mask's X corner (round 8 #6)
    await settle(t, 600);
    expect(bar, findsNothing);
    router.pop();
    await settle(t, 1000);
    if (find.text('Discard Changes').evaluate().isNotEmpty) {
      await t.tap(find.text('Discard Changes'));
      await settle(t, 800);
    }
    router.push('/editor?doc=${two.id}');
    await until(t, find.byType(PageEditCanvas));
    await settle(t, 1500);
    expect(find.text(hint), findsNothing, reason: 'Edit already learned it');
    router.pop();
    await settle(t, 1000);

    // C. Read Aloud: Page view by default, Live text nudged until tried; voices' metadata; multi-page MP3.
    final voices = await t.runAsync(() async => (await FlutterTts().getVoices) as List<dynamic>? ?? const []);
    final en = [
      for (final v in voices!)
        if (v is Map && '${v['locale']}'.startsWith('en')) v,
    ];
    log('en voices: ${en.length}; with gender: ${en.where((v) => voiceGender(v) != null).length}; sample: ${en.take(3).toList()}');
    router.push('/read-aloud?doc=${six.id}');
    await until(t, find.text('Live text view'));
    await settle(t, 1500);
    expect(find.text('PAGE VIEW'), findsOneWidget);
    expect((t.widget(find.byKey(const Key('liveTextNudge'))) as dynamic).active, isTrue);
    await shot(t, 'read_aloud_page_view');
    // Pressed directly: at the list's end it sits under the floating "more below" hint, which a tap would hit.
    t.widget<ButtonStyleButton>(find.ancestor(of: find.text('Live text view'), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton)).first).onPressed!();
    await settle(t, 800);
    expect(find.text('LIVE TEXT VIEW', skipOffstage: false), findsOneWidget);
    expect(learned(), contains('liveText'));
    final readList = find.ancestor(of: find.byKey(const Key('read-view')), matching: find.byType(Scrollable)).first; // Read Aloud's list
    await t.scrollUntilVisible(find.text('Change').first, 200, scrollable: readList, maxScrolls: 30); // the list builds lazily; two "Change" buttons
    await t.ensureVisible(find.text('Change').first);
    await t.tap(find.text('Change').first);
    await settle(t, 1500);
    log('voice sheet: Male/Female choice shown = ${find.byKey(const Key('voiceType')).evaluate().isNotEmpty}');
    await shot(t, 'voice_sheet');
    await t.tapAt(const Offset(20, 60));
    await settle(t, 800);

    await t.scrollUntilVisible(find.byKey(const Key('exportMp3')), 200, scrollable: readList, maxScrolls: 30);
    await t.ensureVisible(find.byKey(const Key('exportMp3')));
    await t.tap(find.byKey(const Key('exportMp3')));
    await settle(t, 1000);
    expect(find.text('Audio generation may take about a minute for longer documents.'), findsOneWidget);
    await t.tap(find.text('All pages'));
    await settle(t, 300);
    await shot(t, 'mp3_sheet');
    final sw = Stopwatch()..start();
    await t.tap(find.byKey(const Key('mp3Generate')));
    final seen = <String>{};
    final timeline = <String>[]; // "status @ seconds" to compare the estimate with the real time
    for (var i = 0; i < 600 && find.byKey(const Key('mp3Play')).evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
      await t.pump();
      for (final k in ['mp3Status', 'mp3Eta']) {
        final f = find.byKey(Key(k));
        if (f.evaluate().isNotEmpty && seen.add((t.widget<Text>(f).data)!)) timeline.add('${t.widget<Text>(f).data} @${(sw.elapsedMilliseconds / 1000).toStringAsFixed(0)}s');
      }
      if (i == 12) await shot(t, 'mp3_progress');
    }
    sw.stop();
    log('MP3 6 pages: ${sw.elapsedMilliseconds} ms; timeline: $timeline');
    expect(seen.any((s) => s.startsWith('Generating audio…') && s.contains('sections')), isTrue);
    expect(find.byKey(const Key('mp3Play')), findsOneWidget);
    await shot(t, 'mp3_ready');
    await t.tap(find.byKey(const Key('mp3Play')));
    await settle(t, 1500);
    final st = (await t.runAsync(AudioPreview.state))!;
    log('player: $st');
    expect(st['playing'], isTrue);
    expect((st['position'] as int) > 0, isTrue);
    await t.runAsync(AudioPreview.stop);
    await t.tapAt(const Offset(20, 60));
    await settle(t, 800);
    router.pop();
    await settle(t, 1000);

    // D. Translate: the swap button.
    router.push('/ai/translate?doc=${two.id}');
    await settle(t, 3000);
    await shot(t, 'translate');
    router.pop();
    await settle(t, 800);

    // E. Reading Mode → Original Page → back to the same reading session.
    router.push('/viewer?doc=${six.id}&reading=1');
    await until(t, find.text('Original Page'));
    await settle(t, 1500);
    final list = find.ancestor(of: find.text('Original Page'), matching: find.byType(Scrollable)).first;
    t.state<ScrollableState>(list).position.jumpTo(60);
    await t.pump();
    await shot(t, 'reading');
    await t.tap(find.text('Original Page'));
    await settle(t, 1500);
    expect(find.byKey(const Key('backToReading')), findsOneWidget);
    await shot(t, 'reading_original');
    await t.tap(find.byKey(const Key('backToReading')));
    await settle(t, 1000);
    expect(find.text('Original Page'), findsOneWidget);
    expect(t.state<ScrollableState>(find.ancestor(of: find.text('Original Page'), matching: find.byType(Scrollable)).first).position.pixels, 60);
    await t.tap(find.text('Original Page'));
    await settle(t, 1000);
    await t.binding.handlePopRoute(); // Android back
    await settle(t, 1000);
    expect(find.text('Original Page'), findsOneWidget, reason: 'back returns to reading mode, not out of the document');
    router.pop();
    await settle(t, 800);
  }, timeout: const Timeout(Duration(minutes: 12)));
}
