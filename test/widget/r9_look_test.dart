// Round 9 #30 #31 #36: the richer background, its motion budget and what it costs.
// - Main tabs: one ring turns and one pair of lines drifts; only their transforms change, nothing is recorded again and
//   the screen content above is never repainted.
// - Tool / editor screens (DecorStyle.workflow): no timer, no scheduled frame, no moving layer, and quieter than the tabs.
// - Reduced motion, a hidden route (TickerMode) and the session guards stop it; text contrast over it stays AA.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';

/// A foreground that counts how often it is painted (it stands for the screen's content above the background).
class _Probe extends CustomPainter {
  static int paints = 0;
  @override
  void paint(Canvas canvas, Size size) => paints++;
  @override
  bool shouldRepaint(_Probe old) => false;
}

Widget _host(Widget decor, {bool reduceMotion = false, Brightness brightness = Brightness.light, bool probe = false}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: buildPdfNovaTheme(brightness),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: child!,
  ),
  home: Scaffold(
    body: Stack(
      children: [
        Positioned.fill(child: decor),
        if (probe) Positioned.fill(child: CustomPaint(painter: _Probe())),
      ],
    ),
  ),
);

Finder _transforms() => find.descendant(of: find.byType(PdfNovaDecor), matching: find.byType(Transform));

void _reset() {
  PdfNovaDecor.debugStaticPaints = PdfNovaDecor.debugMovingPaints = _Probe.paints = 0;
}

/// Pixels of [style] over its canvas (412 x 915) as relative luminances.
Future<(List<double>, double)> _luminances(WidgetTester t, DecorStyle style, Brightness b) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(412, 915);
  addTearDown(t.view.reset);
  final key = GlobalKey();
  late Color canvas;
  await t.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildPdfNovaTheme(b),
      home: RepaintBoundary(
        key: key,
        child: Builder(
          builder: (context) {
            canvas = context.pc.canvas;
            return ColoredBox(
              color: canvas,
              child: PdfNovaDecor(style: style),
            );
          },
        ),
      ),
    ),
  );
  await t.pump(const Duration(milliseconds: 50));
  final image = await t.runAsync(() => (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage());
  final data = (await t.runAsync(() => image!.toByteData(format: ui.ImageByteFormat.rawRgba)))!;
  final lum = <double>[];
  for (var i = 0; i < data.lengthInBytes; i += 4) {
    lum.add(Color.fromARGB(255, data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2)).computeLuminance());
  }
  return (lum, canvas.computeLuminance());
}

double _contrast(double a, double b) => (a > b ? a + .05 : b + .05) / (a > b ? b + .05 : a + .05);

void main() {
  tearDown(AmbientMotion.debugReset);

  testWidgets('main tab background: one ring turns and one pair of lines drifts, nothing is recorded again, the content above never repaints', (t) async {
    AmbientMotion.debugForce = true;
    await t.binding.setSurfaceSize(const Size(412, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    _reset();
    await t.pumpWidget(_host(const PdfNovaDecor(style: DecorStyle.home), probe: true));
    await t.pump(const Duration(milliseconds: 100));
    expect(AmbientMotion.activeCount, 1);
    expect(_transforms(), findsNWidgets(2), reason: 'a ring and a pair of lines');
    expect((PdfNovaDecor.debugStaticPaints, PdfNovaDecor.debugMovingPaints, _Probe.paints), (1, 2, 1), reason: 'first frame: the static layer once, each moving layer once');
    final before = [for (final w in t.widgetList<Transform>(_transforms())) w.transform.clone()];

    const seconds = 8;
    final frames = Stopwatch()..start();
    for (var i = 0; i < seconds * 20; i++) {
      await t.pump(const Duration(milliseconds: 50)); // one motion tick each
    }
    final perFrame = frames.elapsedMicroseconds / (seconds * 20);
    final after = [for (final w in t.widgetList<Transform>(_transforms())) w.transform];
    expect(after[0], isNot(before[0]), reason: 'the ring turned');
    expect(after[1], isNot(before[1]), reason: 'the lines drifted');
    // ignore: avoid_print
    print(
      'perf: $seconds s of main-tab motion -> static layer painted ${PdfNovaDecor.debugStaticPaints}x, moving layers ${PdfNovaDecor.debugMovingPaints}x, '
      'content above ${_Probe.paints}x; host build+paint per tick ${perFrame.toStringAsFixed(0)} us',
    );
    expect(PdfNovaDecor.debugStaticPaints, 1, reason: 'the static picture is cached');
    expect(PdfNovaDecor.debugMovingPaints, 2, reason: 'moving pictures are cached too: only their transforms change');
    expect(_Probe.paints, 1, reason: 'the foreground is never repainted by the background');

    // The probe does detect a repaint (so the 1 above means something).
    t.renderObject<RenderCustomPaint>(find.byWidgetPredicate((w) => w is CustomPaint && w.painter is _Probe)).markNeedsPaint();
    await t.pump(const Duration(milliseconds: 50));
    expect(_Probe.paints, 2);
    expect(PdfNovaDecor.debugStaticPaints, 1, reason: 'and a repaint of the content does not re-record the background');
    await t.pumpWidget(const SizedBox());
    expect(AmbientMotion.activeCount, 0);
  });

  testWidgets('tool / editor background (workflow): no timer, no moving layer, no scheduled frame', (t) async {
    AmbientMotion.debugForce = true; // even when motion is forced on
    await t.binding.setSurfaceSize(const Size(412, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    _reset();
    await t.pumpWidget(_host(const PdfNovaBackdrop(style: DecorStyle.workflow, child: SizedBox.expand())));
    await t.pumpAndSettle();
    expect(AmbientMotion.activeCount, 0);
    expect(_transforms(), findsNothing);
    await t.pump(const Duration(seconds: 3));
    expect(t.binding.hasScheduledFrame, isFalse, reason: 'a static background schedules no frames');
    expect((PdfNovaDecor.debugStaticPaints, PdfNovaDecor.debugMovingPaints), (1, 0));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('which styles move: the main tabs a little, the quiet ones never', (t) async {
    AmbientMotion.debugForce = true;
    await t.binding.setSurfaceSize(const Size(412, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    const moving = {DecorStyle.home: 2, DecorStyle.tools: 2, DecorStyle.files: 1, DecorStyle.settings: 1, DecorStyle.workflow: 0, DecorStyle.banner: 0};
    expect(moving.keys.toSet(), DecorStyle.values.toSet(), reason: 'every style is listed');
    for (final MapEntry(key: style, value: n) in moving.entries) {
      await t.pumpWidget(_host(PdfNovaDecor(key: ValueKey(style), style: style)));
      await t.pump(const Duration(milliseconds: 100));
      expect(_transforms(), findsNWidgets(n), reason: '$style');
      expect(AmbientMotion.activeCount, n == 0 ? 0 : 1, reason: '$style');
    }
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('reduced motion: static, no timer, no frames', (t) async {
    AmbientMotion.debugForce = true;
    await t.binding.setSurfaceSize(const Size(412, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(_host(const PdfNovaDecor(style: DecorStyle.home), reduceMotion: true));
    final before = [for (final w in t.widgetList<Transform>(_transforms())) w.transform.clone()];
    await t.pump(const Duration(seconds: 3));
    expect(AmbientMotion.activeCount, 0);
    expect(t.binding.hasScheduledFrame, isFalse);
    expect([for (final w in t.widgetList<Transform>(_transforms())) w.transform], before);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a route that is not visible (TickerMode off) stops it and a visible one resumes it', (t) async {
    AmbientMotion.debugForce = true;
    await t.binding.setSurfaceSize(const Size(412, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    Widget tab(bool visible) => _host(
      TickerMode(
        enabled: visible,
        child: const PdfNovaDecor(style: DecorStyle.home),
      ),
    );
    await t.pumpWidget(tab(true));
    expect(AmbientMotion.activeCount, 1);
    await t.pumpWidget(tab(false));
    expect(AmbientMotion.activeCount, 0, reason: 'covered by another route / another tab');
    await t.pump(const Duration(seconds: 2));
    expect(t.binding.hasScheduledFrame, isFalse);
    await t.pumpWidget(tab(true));
    expect(AmbientMotion.activeCount, 1);
    await t.pumpWidget(const SizedBox());
    expect(AmbientMotion.activeCount, 0);
  });

  group('look', () {
    // Worst 0.5 % of the pixels (darkest on light, lightest on dark): the text colours keep their contrast there (the
    // busiest pixels are the soft glows, unchanged from before: old and new renders measured within 0.2:1), and the
    // background never costs more than a quarter of the contrast the plain canvas gives.
    for (final b in Brightness.values) {
      testWidgets('$b: text stays readable over every background', (t) async {
        final c = buildPdfNovaTheme(b).extension<PdfNovaColors>()!;
        for (final style in DecorStyle.values.where((s) => s != DecorStyle.banner)) {
          final (lum, canvas) = await _luminances(t, style, b);
          lum.sort();
          final worst = b == Brightness.light ? lum[(lum.length * .005).floor()] : lum[(lum.length * .995).floor()];
          for (final text in [c.textPrimary, c.textSecondary]) {
            final ratio = _contrast(text.computeLuminance(), worst), plain = _contrast(text.computeLuminance(), canvas);
            expect(ratio, greaterThanOrEqualTo(text == c.textPrimary ? 7 : 4.5), reason: '$style $b: ${ratio.toStringAsFixed(2)}:1 over the busiest 0.5 % of the pixels');
            expect(ratio, greaterThan(plain * .75), reason: '$style $b: ${ratio.toStringAsFixed(2)}:1 vs ${plain.toStringAsFixed(2)}:1 on the plain canvas');
          }
        }
      });

      testWidgets('$b: tool backgrounds are quieter than the main tabs', (t) async {
        final share = <DecorStyle, double>{};
        for (final style in [DecorStyle.home, DecorStyle.tools, DecorStyle.files, DecorStyle.settings, DecorStyle.workflow]) {
          final (lum, canvas) = await _luminances(t, style, b);
          share[style] = lum.where((l) => (l - canvas).abs() > .004).length / lum.length; // pixels that differ from the plain canvas
        }
        // ignore: avoid_print
        print('look ($b): share of pixels touched by the background -> ${share.map((k, v) => MapEntry(k.name, '${(v * 100).toStringAsFixed(1)} %'))}');
        for (final tab in [DecorStyle.home, DecorStyle.tools]) {
          expect(share[DecorStyle.workflow]!, lessThan(share[tab]!), reason: 'workflow vs $tab');
        }
        expect(share[DecorStyle.workflow]!, lessThan(.2), reason: 'the tool background stays calm');
      });
    }
  });

  testWidgets('cost on the host: raster time of one background picture, per style', (t) async {
    t.view.devicePixelRatio = 2.625;
    t.view.physicalSize = const Size(412 * 2.625, 915 * 2.625);
    addTearDown(t.view.reset);
    final key = GlobalKey();
    final times = <String, String>{};
    for (final style in [DecorStyle.home, DecorStyle.tools, DecorStyle.files, DecorStyle.settings, DecorStyle.workflow]) {
      await t.pumpWidget(
        MaterialApp(
          theme: buildPdfNovaTheme(Brightness.dark),
          home: RepaintBoundary(
            key: key,
            child: PdfNovaDecor(style: style),
          ),
        ),
      );
      await t.pump(const Duration(milliseconds: 50));
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final sw = Stopwatch()..start();
      await t.runAsync(() async {
        for (var i = 0; i < 5; i++) {
          (await boundary.toImage(pixelRatio: 2.625)).dispose();
        }
      });
      times[style.name] = '${(sw.elapsedMicroseconds / 5000).toStringAsFixed(1)} ms';
    }
    // ignore: avoid_print
    print('perf: host raster of a full-screen background picture (software, includes the readback) -> $times');
    await t.pumpWidget(const SizedBox());
  });
}
