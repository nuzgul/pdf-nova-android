import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/pdf_editor/editor_workspace.dart';
import 'package:pdf_nova/features/pdf_editor/page_edit_canvas.dart';
import 'package:pdf_nova/features/pdf_editor/whiteout_screen.dart';
import 'package:pdf_nova/features/read_aloud/read_aloud_screen.dart';
import 'package:pdf_nova/features/tools/tools_screen.dart';
import 'package:pdf_nova/features/tools/workspace_ui.dart';
import 'package:pdf_nova/features/viewer/pdf_viewer_screen.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

/// Lets async work (PDF loading, settings writes) and frames run; stops early once [until] is found.
Future<void> _idle(WidgetTester t, {int rounds = 12, Finder? until}) async {
  if (until != null) {
    await pumpUntil(t, () => until.evaluate().isNotEmpty);
    return;
  }
  for (var i = 0; i < rounds; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

AppSettings _settings(WidgetTester t, Finder inside) => ProviderScope.containerOf(t.element(inside), listen: false).read(settingsProvider);

Widget _app(Widget child) => MaterialApp(
  theme: buildPdfNovaTheme(Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: child),
);

void main() {
  late List<int> twoPages;

  setUpAll(() async {
    Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
    await pdfrxInitialize();
    final pdf = pw.Document();
    for (final n in [1, 2]) {
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [for (var i = 0; i < 12; i++) pw.Paragraph(text: 'Page $n paragraph $i. This sentence is long enough to be read aloud and reflowed in reading mode.')],
          ),
        ),
      );
    }
    twoPages = await pdf.save();
  });

  testWidgets('Tools list: Edit & Markup is the first category, the others follow', (t) async {
    await pumpScreen(t, const ToolsScreen(), size: const Size(412, 8000));
    await _idle(t, rounds: 4);
    final headers = t.widgetList<PdfNovaSectionHeader>(find.byType(PdfNovaSectionHeader)).map((h) => h.title).toList();
    expect(headers.first, 'Edit & Markup');
    expect(headers.length, greaterThan(3), reason: 'the other categories stay');
    await closeScreen(t);
  });

  testWidgets('Settings titles: past two words a long title breaks after the second word, never word by word', (t) async {
    await loadRealFonts();
    const style = TextStyle(fontFamily: 'Inter', fontSize: 16, fontWeight: FontWeight.w600);
    String at(String s, double w) => StitchRow.balancedTitle(s, style, w, TextScaler.noScaling, TextDirection.ltr);
    expect(at('Default viewer mode', 120), 'Default viewer\nmode');
    expect(at('Default viewer mode', 400), 'Default viewer mode', reason: 'fits on one line');
    expect(at('Theme color', 60), 'Theme color', reason: 'two words wrap naturally');

    await t.pumpWidget(
      _app(
        const SizedBox(
          width: 300,
          child: StitchRow(icon: Icons.view_agenda_outlined, title: 'Default viewer mode', trailing: StitchValue('Continuous scroll')),
        ),
      ),
    );
    expect(find.text('Default viewer\nmode'), findsOneWidget);
    expect(midWordBreaks(t), isEmpty);
    // The value keeps its place on the right.
    expect(t.getTopRight(find.text('Continuous scroll')).dx, greaterThan(t.getTopRight(find.text('Default viewer\nmode')).dx));
  });

  testWidgets('page navigator: a compact "1 / 2" chip; an arrow is disabled at either end', (t) async {
    var page = 0;
    await t.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, set) => EditorPageBar(page: page, count: 2, onPage: (v) => set(() => page = v)),
        ),
      ),
    );
    bool shown(String tip) => t.widget<IconButton>(find.ancestor(of: find.byTooltip(tip), matching: find.byType(IconButton))).onPressed != null;
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('Page 1 of 2'), findsNothing);
    expect(shown('Previous page'), isFalse);
    expect(shown('Next page'), isTrue);
    expect(t.getSize(find.byKey(const ValueKey('page-navigator-chip'))).height, lessThanOrEqualTo(46), reason: 'the chip as drawn');
    for (final tip in ['Previous page', 'Next page']) {
      final s = t.getSize(find.ancestor(of: find.byTooltip(tip), matching: find.byType(IconButton)));
      expect(s.width >= 48 && s.height >= 48, isTrue, reason: '$tip: 48 dp target (round 8 #69), was 40');
    }
    await t.tap(find.byTooltip('Next page'));
    await t.pump();
    expect(find.text('2 / 2'), findsOneWidget);
    expect(shown('Next page'), isFalse);
    expect(shown('Previous page'), isTrue);
  });

  testWidgets('editor: the page navigation floats on the page sides (no row under it) and the page takes nearly the full width', (t) async {
    late String id;
    await pumpScreen(
      t,
      Builder(
        builder: (_) => EditorWorkspace(docId: id, mode: EditorMode.editor),
      ),
      seed: (db, repo) async => id = (await repo.saveBytes(twoPages, 'two.pdf', sourceType: SourceType.imported)).id,
    );
    await _idle(t, rounds: 20, until: find.byType(PageEditCanvas));
    await _idle(t, rounds: 3);
    // Round 9 #3 / #4: the old navigator row is gone; ‹ 1 | 2 › float on the page's sides, "1 / 2" in its corner.
    expect(find.byKey(const ValueKey('page-navigator')), findsNothing);
    expect(find.text('1 / 2'), findsOneWidget);
    final canvas = t.getRect(find.byType(PageEditCanvas));
    expect(canvas.width, greaterThanOrEqualTo(344), reason: '360 wide screen, 6 px each side');
    final next = t.getRect(find.byKey(const ValueKey('page-nav-next')));
    expect(next.top, greaterThan(canvas.top), reason: 'on the page, not under it');
    expect(next.bottom, lessThan(canvas.bottom));
    await t.tap(find.byKey(const ValueKey('page-nav-next')));
    await pumpUntil(t, () => find.text('2 / 2').evaluate().isNotEmpty);
    await _idle(t, rounds: 3);
    expect(find.text('2 / 2'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('pinch hint: taught once per tool; touching the page shrinks it to a faint icon that a tap removes', (t) async {
    var tool = 'edit_text';
    var touched = false;
    late StateSetter rebuild;
    await pumpScreen(
      t,
      Material(
        child: StatefulBuilder(
          builder: (context, set) {
            rebuild = set;
            return ToolIdScope(
              toolId: tool,
              child: Center(
                child: PinchZoomHint(key: ValueKey(tool), dismissed: touched),
              ),
            );
          },
        ),
      ),
    );
    expect(find.text('Pinch with two fingers to zoom'), findsOneWidget);
    rebuild(() => touched = true);
    await _idle(t, rounds: 3);
    expect(find.text('Pinch with two fingers to zoom'), findsNothing, reason: 'the text fades once the user touches the page');
    expect(find.byKey(const ValueKey('zoom-hint-dismiss')), findsOneWidget, reason: 'a small faint icon stays');
    expect(_settings(t, find.byType(Material).first).learnedHints, contains('zoom:edit_text'));
    await t.tap(find.byKey(const ValueKey('zoom-hint-dismiss')));
    await t.pump();
    expect(find.byKey(const ValueKey('zoom-hint')), findsNothing);

    // Another tool still teaches it; the learned one does not.
    rebuild(() {
      tool = 'whiteout';
      touched = false;
    });
    await t.pump();
    expect(find.text('Pinch with two fingers to zoom'), findsOneWidget);
    rebuild(() => tool = 'edit_text');
    await t.pump();
    expect(find.byKey(const ValueKey('zoom-hint')), findsNothing);
    await closeScreen(t);
  });

  testWidgets('"More options below": a tap scrolls to the hidden options and leaves a small arrow; learned per tool', (t) async {
    var key = 'watermark';
    late StateSetter rebuild;
    await pumpScreen(
      t,
      Material(
        child: StatefulBuilder(
          builder: (context, set) {
            rebuild = set;
            return MoreBelowHint(
              key: ValueKey(key),
              hintKey: key,
              child: ListView(children: [for (var i = 0; i < 40; i++) SizedBox(height: 100, child: Text('row $i'))]),
            );
          },
        ),
      ),
    );
    await pumpUntil(t, () => find.text('More options below').evaluate().isNotEmpty);
    await _idle(t, rounds: 3);
    expect(find.text('More options below'), findsOneWidget);
    double offset() => t.state<ScrollableState>(find.byType(Scrollable)).position.pixels;
    await t.tap(find.byKey(const ValueKey('more-below')));
    await _idle(t, rounds: 10);
    expect(offset(), greaterThan(300), reason: 'scrolled to reveal what was below');
    expect(find.text('More options below'), findsNothing, reason: 'the text is gone for good');
    expect(find.byKey(const ValueKey('more-below')), findsOneWidget, reason: 'the small arrow stays');
    final before = offset();
    await t.tap(find.byKey(const ValueKey('more-below')));
    await _idle(t, rounds: 10);
    expect(offset(), greaterThan(before), reason: 'the arrow scrolls on to the next hidden part');
    expect(_settings(t, find.byType(ListView)).learnedHints, contains('more:watermark'));

    // At the bottom the arrow leaves.
    await t.drag(find.byType(ListView), const Offset(0, -6000));
    await _idle(t, rounds: 6);
    final opacity = t.widget<AnimatedOpacity>(find.ancestor(of: find.byKey(const ValueKey('more-below')), matching: find.byType(AnimatedOpacity)).first);
    expect(opacity.opacity, 0);

    // The same tool shows only the arrow next time; another tool still shows the text.
    rebuild(() => key = 'crop_pages');
    await pumpUntil(t, () => find.text('More options below').evaluate().isNotEmpty);
    await _idle(t, rounds: 3);
    expect(find.text('More options below'), findsOneWidget);
    rebuild(() => key = 'watermark');
    await _idle(t, rounds: 3);
    expect(find.text('More options below'), findsNothing);
    expect(find.byKey(const ValueKey('more-below')), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('Whiteout: Color · Copy sit right under the selected mask and follow it; its X corner deletes it', (t) async {
    late String id;
    await pumpScreen(
      t,
      Builder(builder: (_) => WhiteoutScreen(docId: id)),
      size: const Size(412, 1400),
      seed: (db, repo) async => id = (await repo.saveBytes(twoPages, 'two.pdf', sourceType: SourceType.imported)).id,
    );
    await _idle(t, rounds: 20, until: find.byType(PageEditCanvas));
    await _idle(t, rounds: 3);
    final bar = find.byKey(const ValueKey('wo-selection-bar'));
    expect(bar, findsNothing);
    // Round 9 #2: the canvas fills the preview and the A4 page is fitted, centred, inside it.
    Rect fitted() {
      final box = t.getRect(find.byType(PageEditCanvas));
      final w = box.width / box.height > PdfPageFormat.a4.width / PdfPageFormat.a4.height ? box.height * PdfPageFormat.a4.width / PdfPageFormat.a4.height : box.width;
      return Rect.fromCenter(center: box.center, width: w, height: w * PdfPageFormat.a4.height / PdfPageFormat.a4.width);
    }

    final page = fitted();
    final start = page.topLeft + Offset(page.width * .25, page.height * .3);
    await t.dragFrom(start, Offset(page.width * .4, 40));
    await _idle(t, rounds: 4);
    expect(bar, findsOneWidget, reason: 'the new mask is selected and shows its controls');
    expect(find.text('Color'), findsOneWidget);
    expect(find.text('Copy'), findsOneWidget);
    // The X corner on the page (the masks list under the page has its own delete buttons).
    final x = find.descendant(of: find.byType(PageEditCanvas), matching: find.byTooltip('Delete'));
    expect(x, findsOneWidget, reason: 'delete is the mask\'s X corner');
    final first = t.getRect(bar);
    // Apply slides in with the first mask and the page area shrinks a little: measure the mask where it is now.
    final now = fitted();
    final k = now.height / page.height;
    final maskBottom = now.top + (page.height * .3 + 40) * k;
    expect(first.top, greaterThan(maskBottom - 2), reason: 'under the mask');
    expect(first.top, lessThan(maskBottom + 40), reason: 'right under it');

    // Moving the mask moves its controls (a real finger: frames run between the moves).
    final g = await t.startGesture(now.topLeft + Offset(page.width * .45 * k, (page.height * .3 + 20) * k));
    await t.pump();
    for (var i = 0; i < 6; i++) {
      await g.moveBy(const Offset(0, 20));
      await t.pump();
    }
    await g.up();
    await _idle(t, rounds: 4);
    expect(t.getRect(bar).top, closeTo(first.top + 120, 6));

    // Copy and the X act on the selected mask.
    await t.tap(find.text('Copy'));
    await pumpUntil(t, () => find.textContaining('Active masks on page (2)', skipOffstage: false).evaluate().isNotEmpty);
    await _idle(t, rounds: 3);
    expect(find.textContaining('Active masks on page (2)', skipOffstage: false), findsOneWidget); // in the settings under the page
    await t.tap(x);
    await pumpUntil(t, () => find.textContaining('Active masks on page (1)', skipOffstage: false).evaluate().isNotEmpty);
    await _idle(t, rounds: 3);
    expect(find.textContaining('Active masks on page (1)', skipOffstage: false), findsOneWidget); // in the settings under the page
    expect(bar, findsNothing, reason: 'nothing selected: no contextual controls');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 2));
  });

  group('Read Aloud', () {
    final channel = const MethodChannel('flutter_tts');
    var voices = <Map<String, String>>[];
    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        return switch (call.method) {
          'getVoices' => voices,
          'getLanguages' => ['en-US'],
          'isLanguageAvailable' => true,
          _ => 1,
        };
      });
    });
    tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

    Future<String> open(WidgetTester t, {AppSettings settings = const AppSettings(onboardingDone: true)}) async {
      late String id;
      await pumpScreen(
        t,
        Builder(builder: (_) => ReadAloudScreen(docId: id)),
        size: const Size(412, 2600),
        settings: settings,
        seed: (db, repo) async => id = (await repo.saveBytes(twoPages, 'two.pdf', sourceType: SourceType.imported)).id,
      );
      await _idle(t, rounds: 30, until: find.text('Live text view'));
      return id;
    }

    bool nudging(WidgetTester t) => (t.widget(find.byKey(const Key('liveTextNudge'))) as dynamic).active as bool;

    testWidgets('opens on Page view; Live text view is nudged until it is tried once (remembered)', (t) async {
      voices = [];
      await open(t);
      expect(find.text('PAGE VIEW'), findsOneWidget, reason: 'Page view is the default');
      expect(nudging(t), isTrue);
      await t.tap(find.text('Live text view'));
      await pumpUntil(t, () => find.text('LIVE TEXT VIEW').evaluate().isNotEmpty);
      await _idle(t, rounds: 3);
      expect(find.text('LIVE TEXT VIEW'), findsOneWidget);
      expect(nudging(t), isFalse);
      expect(_settings(t, find.byType(ReadAloudScreen)).learnedHints, contains('liveText'));
      await t.tap(find.text('Page view'));
      await _idle(t, rounds: 2);
      expect(nudging(t), isFalse, reason: 'tried once: no more nudging');
      await t.pumpWidget(const SizedBox());
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));

      await open(t, settings: const AppSettings(onboardingDone: true, learnedHints: {'liveText'}));
      expect(nudging(t), isFalse, reason: 'remembered across sessions');
      await t.pumpWidget(const SizedBox());
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await t.pump(const Duration(seconds: 2));
    });

    testWidgets('voice type: Male / Female / System only when the engine says which voice is which', (t) async {
      voices = [
        {'name': 'en-us-x-aaa', 'locale': 'en-US', 'gender': 'female'},
        {'name': 'en-us-x-bbb', 'locale': 'en-US', 'gender': 'male'},
      ];
      await open(t);
      await t.tap(find.widgetWithText(StitchSmallButton, 'Change').first);
      await pumpUntil(t, () => find.byKey(const Key('voiceType')).evaluate().isNotEmpty);
      await _idle(t, rounds: 6);
      expect(find.byKey(const Key('voiceType')), findsOneWidget);
      expect(find.text('System (Auto)'), findsOneWidget);
      await t.tap(find.text('Male').first);
      await pumpUntil(t, () => find.text('en-us-x-bbb').evaluate().isNotEmpty);
      await _idle(t, rounds: 3);
      expect(find.text('en-us-x-bbb'), findsOneWidget);
      expect(find.text('en-us-x-aaa'), findsNothing);
      expect(_settings(t, find.byType(ReadAloudScreen)).ttsVoiceType, 'male');
      await t.tapAt(const Offset(10, 10));
      await _idle(t, rounds: 3);
      await t.pumpWidget(const SizedBox());
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));

      // No gender in the metadata: no Male / Female labels are invented.
      voices = [
        {'name': 'en-us-x-ccc', 'locale': 'en-US'},
      ];
      await open(t);
      await t.tap(find.widgetWithText(StitchSmallButton, 'Change').first);
      await pumpUntil(t, () => find.text('en-us-x-ccc').evaluate().isNotEmpty);
      await _idle(t, rounds: 6);
      expect(find.text('en-us-x-ccc'), findsOneWidget);
      expect(find.byKey(const Key('voiceType')), findsNothing);
      expect(find.text('Male'), findsNothing);
      await t.tapAt(const Offset(10, 10));
      await _idle(t, rounds: 3);
      await t.pumpWidget(const SizedBox());
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await t.pump(const Duration(seconds: 2));
    });
  });

  testWidgets('Reading Mode → Original Page → back returns to the same reading view (page, scroll, preferences)', (t) async {
    late String id;
    await pumpScreen(
      t,
      Builder(builder: (_) => PdfViewerScreen(docId: id, readingMode: true)),
      size: const Size(412, 1200),
      seed: (db, repo) async => id = (await repo.saveBytes(twoPages, 'two.pdf', sourceType: SourceType.imported)).id,
    );
    await _idle(t, rounds: 40, until: find.text('Original Page'));
    expect(find.text('Original Page'), findsOneWidget);
    final list = find.ancestor(of: find.text('Original Page'), matching: find.byType(Scrollable)).first;
    t.state<ScrollableState>(list).position.jumpTo(30);
    await t.pump();
    await t.tap(find.text('Original Page'));
    await _idle(t, rounds: 4);
    expect(find.text('Original Page'), findsNothing, reason: 'the original page is shown');
    expect(find.byKey(const Key('backToReading')), findsOneWidget);

    await t.tap(find.byKey(const Key('backToReading')));
    await pumpUntil(t, () => find.text('Original Page').evaluate().isNotEmpty);
    await _idle(t, rounds: 4);
    expect(find.text('Original Page'), findsOneWidget);
    expect(find.byKey(const Key('backToReading')), findsNothing);
    expect(
      t.state<ScrollableState>(find.ancestor(of: find.text('Original Page'), matching: find.byType(Scrollable)).first).position.pixels,
      30,
      reason: 'same scroll position',
    );

    // The system back from the original page also returns to reading mode instead of leaving the document.
    await t.tap(find.text('Original Page'));
    await _idle(t, rounds: 4);
    await t.state<NavigatorState>(find.byType(Navigator).first).maybePop();
    await pumpUntil(t, () => find.text('Original Page').evaluate().isNotEmpty);
    await _idle(t, rounds: 4);
    expect(find.text('Original Page'), findsOneWidget);
    expect(find.byType(PdfViewerScreen), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 2));
  });
}
