// Round 5 visual identity: red primary (contrast, default, saved accents), the ambient background motion guards,
// discovery-row auto-scroll and the red "More options below" control.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/compare/compare_screen.dart';
import 'package:pdf_nova/features/tools/workspace_ui.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
}

Widget _app(Widget child, {bool reduceMotion = false, Brightness brightness = Brightness.light}) => MaterialApp(
  theme: buildPdfNovaTheme(brightness),
  localizationsDelegates: const [AppLocalizations.delegate],
  home: MediaQuery(
    data: MediaQueryData(size: const Size(360, 640), disableAnimations: reduceMotion),
    child: Scaffold(body: child),
  ),
);

List<Widget> _chips(int n) => [for (var i = 0; i < n; i++) SizedBox(key: ValueKey(i), width: 100, height: 40, child: Text('Chip $i'))];

ScrollPosition _pos(WidgetTester t) => t.state<ScrollableState>(find.byType(Scrollable)).position;

FrameTiming _frame(int atMs, {required int buildMs}) {
  final us = atMs * 1000;
  return FrameTiming(
    vsyncStart: us,
    buildStart: us,
    buildFinish: us + buildMs * 1000,
    rasterStart: us + buildMs * 1000,
    rasterFinish: us + buildMs * 1000 + 4000,
    rasterFinishWallTime: us + buildMs * 1000 + 4000,
  );
}

extension on FrameTiming {
  FrameTiming copyRaster(int ms) {
    final v = timestampInMicroseconds(FramePhase.vsyncStart), b = timestampInMicroseconds(FramePhase.buildFinish);
    return FrameTiming(vsyncStart: v, buildStart: v, buildFinish: b, rasterStart: b, rasterFinish: b + ms * 1000, rasterFinishWallTime: b + ms * 1000);
  }
}

void main() {
  tearDown(AmbientMotion.debugReset);

  group('red primary', () {
    test('crimson is the default palette and theme primary', () {
      expect(PdfNovaAccent.values.first, PdfNovaAccent.crimson);
      expect(PdfNovaColors.light.brandStrong, PdfNovaAccent.crimson.light.brandStrong);
      expect(PdfNovaColors.dark.brand, PdfNovaAccent.crimson.dark.brand);
      final light = buildPdfNovaTheme(Brightness.light), dark = buildPdfNovaTheme(Brightness.dark);
      expect(light.colorScheme.primary, const Color(0xFFB3243A));
      expect(dark.colorScheme.primary, const Color(0xFFD0384C));
      final hsl = HSLColor.fromColor(light.colorScheme.primary);
      expect(hsl.hue < 10 || hsl.hue > 340, isTrue, reason: 'a red, hue ${hsl.hue}');
    });

    test('white on every filled primary passes WCAG AA (4.5:1); the red text accent too on cards', () {
      for (final a in PdfNovaAccent.values) {
        for (final (mode, set) in [('light', a.light), ('dark', a.dark)]) {
          expect(_contrast(Colors.white, set.brandStrong), greaterThanOrEqualTo(4.5), reason: '${a.name} $mode brandStrong');
        }
      }
      expect(_contrast(Colors.white, PdfNovaColors.light.brand), greaterThanOrEqualTo(4.5));
      expect(_contrast(PdfNovaColors.light.brand, PdfNovaColors.light.card), greaterThanOrEqualTo(4.5));
      expect(_contrast(PdfNovaColors.dark.brand, PdfNovaColors.dark.card), greaterThanOrEqualTo(4.5));
      expect(_contrast(Colors.white, PdfNovaColors.light.brandDeep), greaterThanOrEqualTo(4.5));
      expect(_contrast(Colors.white, PdfNovaColors.dark.brandDeep), greaterThanOrEqualTo(4.5));
      for (final set in [PdfNovaColors.light, PdfNovaColors.dark]) {
        expect(_contrast(Colors.white, set.errorStrong), greaterThanOrEqualTo(4.5), reason: 'destructive fills (buttons, Compare deleted count)');
      }
    });

    // Device QA round 8: "Permanently redact" was white on the dark error colour #FF8A80 (2.28:1).
    testWidgets('a destructive button (Permanently redact, Delete) keeps its white label at WCAG AA in both themes', (t) async {
      for (final a in PdfNovaAccent.values) {
        for (final b in Brightness.values) {
          await t.pumpWidget(
            MaterialApp(
              theme: buildPdfNovaTheme(b, accent: a),
              home: Scaffold(body: PdfNovaPrimaryButton(label: 'Permanently redact', destructive: true, onPressed: () {})),
            ),
          );
          final fill = (t.widget<AnimatedContainer>(find.descendant(of: find.byType(PdfNovaPrimaryButton), matching: find.byType(AnimatedContainer))).decoration! as BoxDecoration).color!;
          final label = t.widget<Text>(find.text('Permanently redact')).style!.color!;
          expect(_contrast(label, fill), greaterThanOrEqualTo(4.5), reason: '${a.name} ${b.name}: $label on $fill');
        }
      }
    });

    // Compare's "N Replaced" count was white on the brand text accent: dark #FF7A8A 2.5:1 (light emerald 3.8:1).
    testWidgets('Compare\'s "Replaced" count keeps its white label at WCAG AA in both themes', (t) async {
      await t.runAsync(() async {
        Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
        await pdfrxInitialize();
      });
      Future<List<int>> pdf(String text) => (pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text(text)))).save();
      final a = await t.runAsync(() => pdf('The fee is 100 euros')), b = await t.runAsync(() => pdf('The fee is 200 euros'));
      late String ida, idb;
      var theme = buildPdfNovaTheme(Brightness.light);
      late StateSetter setTheme;
      await pumpScreen(
        t,
        StatefulBuilder(
          builder: (_, set) {
            setTheme = set;
            return Theme(data: theme, child: CompareScreen(initialDocId: ida, otherDocId: idb));
          },
        ),
        size: const Size(412, 1400),
        seed: (db, repo) async {
          ida = (await repo.saveBytes(a!, 'v1.pdf', sourceType: SourceType.imported)).id;
          idb = (await repo.saveBytes(b!, 'v2.pdf', sourceType: SourceType.imported)).id;
        },
      );
      Future<void> idle(Finder until) async {
        for (var i = 0; i < 100 && until.evaluate().isEmpty; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
          await t.pump(const Duration(milliseconds: 60));
        }
      }

      final run = find.widgetWithText(PdfNovaPrimaryButton, 'Compare');
      await idle(find.text('v2.pdf'));
      await t.tap(run);
      final pill = find.text('1 Replaced');
      await idle(pill);
      expect(pill, findsOneWidget);
      for (final accent in PdfNovaAccent.values) {
        for (final mode in Brightness.values) {
          setTheme(() => theme = buildPdfNovaTheme(mode, accent: accent));
          await t.pump();
          final fill = (t.widget<Container>(find.ancestor(of: pill, matching: find.byType(Container)).first).decoration! as BoxDecoration).color!;
          final label = t.widget<Text>(pill).style!.color!;
          expect(_contrast(label, fill), greaterThanOrEqualTo(4.5), reason: '${accent.name} ${mode.name}: $label on $fill');
          // The hand-tuned presets keep their look; generated ones (round 12) may take brandStrong for AA.
          if (mode == Brightness.light && accent != PdfNovaAccent.emerald && accent.seed == null) expect(fill, accent.light.brand, reason: '${accent.name}: light look unchanged');
        }
      }
      await closeScreen(t);
      await t.pump(const Duration(seconds: 10));
    }, timeout: const Timeout(Duration(minutes: 2)));

    test('a saved accent is respected', () {
      for (final a in [PdfNovaAccent.indigo, PdfNovaAccent.emerald, PdfNovaAccent.rose]) {
        expect(buildPdfNovaTheme(Brightness.light, accent: a).colorScheme.primary, a.light.brandStrong);
        expect(buildPdfNovaTheme(Brightness.dark, accent: a).extension<PdfNovaColors>()!.brand, a.dark.brand);
      }
      expect(AppSettings.fromMap({'accent': 'violet'}).accent, PdfNovaAccent.violet);
      expect(AppSettings.fromMap(const AppSettings(accent: PdfNovaAccent.crimson).toMap()).accent, PdfNovaAccent.crimson);
    });
  });

  group('background motion', () {
    testWidgets('animates a few shapes by transform only, at low frequency', (t) async {
      AmbientMotion.debugForce = true;
      await t.pumpWidget(_app(const PdfNovaDecor(style: DecorStyle.home)));
      expect(AmbientMotion.activeCount, 1);
      Matrix4 transformOf(int i) => t.widgetList<Transform>(find.descendant(of: find.byType(PdfNovaDecor), matching: find.byType(Transform))).elementAt(i).transform;
      final moving = t.widgetList(find.descendant(of: find.byType(PdfNovaDecor), matching: find.byType(Transform))).length;
      expect(moving, inInclusiveRange(2, 3), reason: 'only two or three shapes move');
      final before = transformOf(0).clone();
      await t.pump(const Duration(seconds: 3));
      expect(transformOf(0), isNot(before), reason: 'the orbit turned');
      await t.pumpWidget(const SizedBox());
      expect(AmbientMotion.activeCount, 0, reason: 'disposed: the timer is gone');
    });

    testWidgets('reduced motion: static, no timer', (t) async {
      AmbientMotion.debugForce = true;
      await t.pumpWidget(_app(const PdfNovaDecor(style: DecorStyle.home), reduceMotion: true));
      await t.pump(const Duration(seconds: 2));
      expect(AmbientMotion.activeCount, 0);
      expect(t.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('jank (more than 10 % of frames over budget in 2 s) stops it for the session', (t) async {
      AmbientMotion.enabledByDefault = true;
      addTearDown(() => AmbientMotion.enabledByDefault = false);
      await t.pumpWidget(_app(const PdfNovaDecor(style: DecorStyle.tools)));
      expect(AmbientMotion.activeCount, 1);
      // A smooth 2 s: nothing happens.
      AmbientMotion.reportTimings([for (var i = 0; i <= 120; i++) _frame(i * 17, buildMs: 6)]);
      expect(AmbientMotion.allowed.value, isTrue);
      // Then 20 % of the frames over the 16.7 ms budget.
      AmbientMotion.reportTimings([for (var i = 0; i <= 60; i++) _frame(3000 + i * 34, buildMs: i % 5 == 0 ? 30 : 6)]);
      expect(AmbientMotion.allowed.value, isFalse);
      expect(AmbientMotion.offReason, 'jank');
      await t.pump();
      expect(AmbientMotion.activeCount, 0, reason: 'static from now on');
      await t.pumpWidget(_app(const PdfNovaDecor(style: DecorStyle.home)));
      expect(AmbientMotion.activeCount, 0, reason: 'stays static for the session');
    });

    testWidgets('a slow device (few frames, all over budget) also counts as jank', (t) async {
      AmbientMotion.enabledByDefault = true;
      addTearDown(() => AmbientMotion.enabledByDefault = false);
      await t.pumpWidget(_app(const PdfNovaDecor(style: DecorStyle.home)));
      // ~5 fps, every frame 200 ms to raster (a software-rendered emulator).
      AmbientMotion.reportTimings([for (var i = 0; i <= 11; i++) _frame(i * 200, buildMs: 1).copyRaster(200)]);
      expect(AmbientMotion.offReason, 'jank');
      await t.pump();
      expect(AmbientMotion.activeCount, 0);
    });

    testWidgets('forcing motion on later starts a decoration that is already on screen', (t) async {
      await t.pumpWidget(_app(const PdfNovaDecor(style: DecorStyle.home)));
      expect(AmbientMotion.activeCount, 0);
      AmbientMotion.debugForce = true;
      expect(AmbientMotion.activeCount, 1);
      AmbientMotion.debugForce = false;
      expect(AmbientMotion.activeCount, 0);
    });

    testWidgets('widget tests run static by default (pumpAndSettle-safe)', (t) async {
      await t.pumpWidget(_app(const PdfNovaDecor(style: DecorStyle.home)));
      expect(AmbientMotion.activeCount, 0);
      await t.pumpAndSettle();
    });
  });

  group('discovery auto-scroll', () {
    Widget row({bool auto = true}) => Center(
      child: PdfNovaHScroll(autoScroll: auto, peek: 0, children: _chips(30)),
    );

    testWidgets('steps a little after 4 s idle, pauses on a drag, resumes after 6 s, eases back at the end', (t) async {
      AmbientMotion.debugForce = true;
      await t.pumpWidget(_app(row()));
      await t.pump();
      expect(_pos(t).pixels, 0);
      await t.pump(const Duration(seconds: 3));
      expect(_pos(t).pixels, 0, reason: 'not before 4 s');
      await t.pump(const Duration(milliseconds: 1100));
      await t.pump(const Duration(milliseconds: 1000)); // the 900 ms step
      final step = _pos(t).pixels;
      expect(step, greaterThan(100));
      expect(step, lessThan(_pos(t).viewportDimension * .7), reason: 'a small step, never a full page');

      // A drag pauses it: no step 4 s later, one again after 6 s of quiet.
      await t.drag(find.byType(PdfNovaHScroll), const Offset(-40, 0));
      await t.pumpAndSettle();
      final afterDrag = _pos(t).pixels;
      await t.pump(const Duration(seconds: 4, milliseconds: 500));
      expect(_pos(t).pixels, afterDrag, reason: 'paused after the user touched it');
      await t.pump(const Duration(seconds: 2));
      await t.pump(const Duration(seconds: 1));
      expect(_pos(t).pixels, greaterThan(afterDrag), reason: 'resumed after 6 s idle');

      // Reaches the end, then glides back to the start.
      for (var i = 0; i < 20 && _pos(t).pixels < _pos(t).maxScrollExtent - 1; i++) {
        await t.pump(const Duration(seconds: 4));
        await t.pump(const Duration(seconds: 1));
      }
      expect(_pos(t).pixels, closeTo(_pos(t).maxScrollExtent, 1));
      await t.pump(const Duration(seconds: 4));
      await t.pump(const Duration(milliseconds: 700));
      final midway = _pos(t).pixels;
      expect(midway, inExclusiveRange(0, _pos(t).maxScrollExtent), reason: 'eases back, no jump');
      await t.pump(const Duration(seconds: 1));
      expect(_pos(t).pixels, 0);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('an arrow tap pauses it too', (t) async {
      AmbientMotion.debugForce = true;
      await t.pumpWidget(_app(row()));
      await t.pump(const Duration(seconds: 2));
      await t.tap(find.byKey(const ValueKey('hscroll-forward')));
      await t.pumpAndSettle();
      final at = _pos(t).pixels;
      await t.pump(const Duration(seconds: 5));
      expect(_pos(t).pixels, at, reason: 'the 4 s rhythm restarted as a 6 s pause');
      await t.pump(const Duration(seconds: 2));
      await t.pump(const Duration(seconds: 1)); // the step animates over the following frames
      expect(_pos(t).pixels, greaterThan(at));
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('off with reduced motion, and off unless the row opts in', (t) async {
      AmbientMotion.debugForce = true;
      await t.pumpWidget(_app(row(), reduceMotion: true));
      await t.pump(const Duration(seconds: 10));
      expect(_pos(t).pixels, 0);
      await t.pumpWidget(_app(row(auto: false)));
      await t.pump(const Duration(seconds: 10));
      expect(_pos(t).pixels, 0);
    });

    testWidgets('the scroll arrows are primary controls: red disc, white chevron', (t) async {
      await t.pumpWidget(_app(row(auto: false)));
      await t.pump();
      final disc = t.widget<Container>(find.descendant(of: find.byKey(const ValueKey('hscroll-forward')), matching: find.byType(Container)).first);
      expect((disc.decoration! as BoxDecoration).color, PdfNovaColors.light.brandStrong);
      expect(t.widget<Icon>(find.descendant(of: find.byKey(const ValueKey('hscroll-forward')), matching: find.byType(Icon))).color, Colors.white);
    });
  });

  testWidgets('"More options below" is a red floating control that folds into an arrow disc (no bounce)', (t) async {
    await t.pumpWidget(
      _app(
        MoreBelowHint(
          child: ListView(children: [for (var i = 0; i < 30; i++) SizedBox(height: 100, child: Text('row $i'))]),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 400));
    final control = t.widget<Material>(find.byKey(const ValueKey('more-below')));
    expect(control.color, PdfNovaColors.light.brandStrong);
    expect(find.text('More options below'), findsOneWidget);
    final wide = t.getSize(find.byKey(const ValueKey('more-below'))).width;
    // The cue plays and ends: no endless animation.
    await t.pump(const Duration(seconds: 4));
    expect(t.binding.hasScheduledFrame, isFalse);
    await t.tap(find.byKey(const ValueKey('more-below')));
    await t.pumpAndSettle();
    expect(find.text('More options below'), findsNothing);
    expect(t.getSize(find.byKey(const ValueKey('more-below'))), const Size(40, 40), reason: 'arrow-only disc');
    expect(wide, greaterThan(100));
  });
}
