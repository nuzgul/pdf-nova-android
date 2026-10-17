// Round 20: the magic eraser's strokes become the page's EraseMask, which the scan pipeline fills with paper.
import 'dart:io';
import 'dart:ui' show Offset;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';
import 'package:pdf_nova/features/scan_review/magic_eraser.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

/// White page 400 × 600 with a dark "finger" blob and a printed line of "text" above it.
img.Image _page() {
  final im = img.Image(width: 400, height: 600);
  img.fill(im, color: img.ColorRgb8(245, 243, 238));
  img.fillRect(im, x1: 20, y1: 50, x2: 380, y2: 56, color: img.ColorRgb8(20, 20, 20)); // text line
  img.fillCircle(im, x: 130, y: 300, radius: 40, color: img.ColorRgb8(150, 110, 90)); // finger
  return im;
}

double _lum(img.Image im, int x0, int y0, int x1, int y1) {
  var s = 0.0, n = 0;
  for (var y = y0; y < y1; y++) {
    for (var x = x0; x < x1; x++) {
      final p = im.getPixel(x, y);
      s += .299 * p.r + .587 * p.g + .114 * p.b;
      n++;
    }
  }
  return s / n;
}

void main() {
  group('paintedMask', () {
    int cell(EraseMask m, double x, double y) => m.cells[(y * m.height).floor() * m.width + (x * m.width).floor()];

    test('a dab lands where it was painted, on the unturned page, for every turn', () {
      const shown = Offset(.1, .2);
      for (final (turns, page) in const [(0, Offset(.1, .2)), (1, Offset(.2, .9)), (2, Offset(.9, .8)), (3, Offset(.8, .1))]) {
        final m = paintedMask([(points: [shown], radius: .02)], turns, aspect: 1, longSide: 100);
        expect(cell(m, page.dx, page.dy), 1, reason: 'turns $turns');
        expect(m.cells.where((c) => c == 1).length, lessThan(30), reason: 'a small dab, turns $turns');
      }
    });

    test('a stroke is continuous between its points, and the grid follows the page aspect', () {
      final m = paintedMask([(points: [const Offset(.1, .5), const Offset(.9, .5)], radius: .01)], 0, aspect: .5, longSide: 200);
      expect((m.width, m.height), (100, 200));
      for (var x = .12; x < .88; x += .05) {
        expect(cell(m, x, .5), 1, reason: 'x $x');
      }
      expect(cell(m, .5, .1), 0);
    });

    test('an object removal already chosen stays (same grid)', () {
      final base = paintedMask([(points: [const Offset(.8, .8)], radius: .03)], 0, longSide: 50);
      final m = paintedMask([(points: [const Offset(.2, .2)], radius: .03)], 0, base: base);
      expect((m.width, m.height), (base.width, base.height));
      expect(cell(m, .8, .8), 1);
      expect(cell(m, .2, .2), 1);
    });
  });

  test('the painted blob becomes paper; the printed line is untouched', () {
    final strokes = <EraserStroke>[
      (points: [const Offset(130 / 400, 270 / 600), const Offset(130 / 400, 330 / 600)], radius: 45 / 400),
    ];
    final edit = const ScanEdit(filter: ScanFilter.original, sharpen: false, cleanup: false).withErase(paintedMask(strokes, 0, aspect: 400 / 600));
    final out = warpUpright(_page(), edit, 2000);
    expect(_lum(out, 110, 280, 150, 320), greaterThan(230), reason: 'finger filled with paper');
    expect(_lum(out, 30, 51, 370, 55), lessThan(60), reason: 'text kept');
  });

  test('turned page: strokes painted on the turned view hit the same blob', () {
    // Shown turned once clockwise: the blob at (130, 300) of 400 × 600 shows at (600 − 300, 130) of 600 × 400.
    final strokes = <EraserStroke>[
      (points: [const Offset(300 / 600, 130 / 400)], radius: 50 / 600),
    ];
    final edit = const ScanEdit(filter: ScanFilter.original, sharpen: false, cleanup: false, turns: 1).withErase(paintedMask(strokes, 1, aspect: 400 / 600));
    final out = warpUpright(_page(), edit, 2000);
    expect((out.width, out.height), (600, 400));
    expect(_lum(out, 280, 110, 320, 150), greaterThan(230));
  });

  testWidgets('eraser screen: paint, Erase returns the mask; nothing painted says so', (t) async {
    final dir = await t.runAsync(() => Directory.systemTemp.createTemp('eraser'));
    final path = '${dir!.path}/page.png';
    await t.runAsync(() => File(path).writeAsBytes(img.encodePng(_page())));
    ({EraseMask? mask})? result;
    await t.pumpWidget(
      MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (ctx) => TextButton(onPressed: () async => result = await showMagicEraser(ctx, imagePath: path, turns: 0), child: const Text('open')),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400)); // the route's transition
    // The image size is read off the UI thread.
    for (var i = 0; i < 20 && find.byKey(const Key('eraserCanvas')).evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump();
    }
    await t.tap(find.byKey(const Key('eraserApply')));
    await t.pump();
    expect(find.text('Paint over what you want to remove first.'), findsOneWidget);
    await t.drag(find.byKey(const Key('eraserCanvas')), const Offset(60, 0));
    await t.pump();
    await t.tap(find.byKey(const Key('eraserApply')));
    await t.pumpAndSettle();
    expect(result?.mask, isNotNull);
    expect(result!.mask!.cells.where((c) => c == 1), isNotEmpty);
    await t.runAsync(() => dir.delete(recursive: true));
  });
}
