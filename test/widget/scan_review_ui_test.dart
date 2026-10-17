// Scan review and Save scan, the compact round-8 layout (owner, round 8 #22 #23 #24 #25 #32): header
// [‹ Retake] [1 / 1] [Done · 1] on one line, Crop / Rotate / Clean Up / Delete as icons only (name in the tooltip and
// for screen readers, 48 dp targets), smaller Smart Filters in one horizontal row, the "Pinch or double tap… Hold
// to see…" hint floating over the page (no layout room) and fading at the first touch, and "Make searchable (OCR)"
// off by default when the scan is saved.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/scanner/scan_processing.dart';
import 'package:pdf_nova/core/scanner/scan_quality.dart';
import 'package:pdf_nova/features/scan_review/scan_export_screen.dart';
import 'package:pdf_nova/features/scan_review/scan_review_screen.dart';
import 'package:pdf_nova/features/scanner/scan_session.dart';

import 'screen_harness.dart';

class _OnePage extends ScanSessionNotifier {
  _OnePage(this.path);
  final String path;
  @override
  ScanSession build() => ScanSession(
    pages: [ScanPage(id: 'page-0001', photoPath: path, edit: const ScanEdit(filter: ScanFilter.document))],
  );
}

Future<void> _pump(WidgetTester t, Widget screen) async {
  final dir = Directory.systemTemp.createTempSync('scan_review_ui');
  addTearDown(() {
    try {
      dir.deleteSync(recursive: true);
    } on FileSystemException {
      // the preview may still hold the photo open (Windows)
    }
  });
  final photo = File('${dir.path}/photo.png')..writeAsBytesSync(img.encodePng(img.Image(width: 300, height: 420)..clear(img.ColorRgb8(235, 235, 230))));
  await loadRealFonts();
  await pumpScreen(
    t,
    screen,
    size: const Size(412, 915),
    overrides: [
      scanSessionProvider.overrideWith(() => _OnePage(photo.path)),
      scanPreviewProvider.overrideWith((ref, a) async => a.$1),
      scanQualityProvider.overrideWith((ref, a) async => ScanQuality.fine),
    ],
  );
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('review: one-line header, icon-only tools, small horizontal filters, floating hint gone at the first touch', (t) async {
    await _pump(t, const ScanReviewScreen());

    // #22 [‹ Retake] [1 / 1] [Done · 1], one compact line.
    final retake = find.byKey(const Key('scan-retake'));
    final count = find.byKey(const Key('scan-page-count'));
    final done = find.text('Done · 1');
    expect(retake, findsOneWidget);
    expect(t.widget<Text>(count).data, '1 / 1');
    expect(done, findsOneWidget);
    final row = [t.getRect(retake), t.getRect(count), t.getRect(find.ancestor(of: done, matching: find.byType(FilledButton)))];
    for (final r in row) {
      expect((r.center.dy - row[1].center.dy).abs(), lessThan(4), reason: 'one row: $row');
      expect(r.height, lessThanOrEqualTo(48), reason: 'compact header item $r');
    }
    expect(t.getSize(count).height, lessThan(30), reason: 'the page count stays on one line');
    expect(row[0].right <= row[1].left + .5 && row[1].right <= row[2].left + .5, isTrue, reason: 'Retake · count · Done, in that order: $row');

    // #23 icon-only tools: the name is the tooltip and the screen-reader label, never a permanent text label.
    for (final name in ['Crop', 'Rotate', 'Clean Up', 'Magic eraser', 'Delete']) {
      final tip = find.byTooltip(name);
      expect(tip, findsOneWidget, reason: '$name has a tooltip');
      expect(find.descendant(of: tip, matching: find.text(name)), findsNothing, reason: '$name: no text label under the icon');
      final s = t.getSize(find.ancestor(of: tip, matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == name)).first);
      expect(s.width >= 48 && s.height >= 48, isTrue, reason: '$name: 48 dp target ($s)');
    }

    // #24 Smart Filters: one horizontal row of small tiles.
    final filters = find.ancestor(of: find.text('Original'), matching: find.byWidgetPredicate((w) => w is ListView && w.scrollDirection == Axis.horizontal));
    expect(filters, findsOneWidget, reason: 'filters scroll sideways');
    expect(t.getSize(filters).height, lessThanOrEqualTo(80), reason: 'a low filter row');
    for (final name in ['Original', 'Auto', 'Document']) {
      final tile = find.ancestor(of: find.text(name), matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == name)).first;
      expect(t.getSize(tile).width, lessThanOrEqualTo(72), reason: '$name tile is small');
    }

    // #25 the hint floats over the page (a Positioned in the page's Stack: no room of its own) and fades at the first touch.
    final hint = find.byKey(const Key('scan-gesture-hint'));
    expect(hint, findsOneWidget);
    expect(find.ancestor(of: hint, matching: find.byType(Positioned)), findsWidgets, reason: 'floating, no layout height');
    expect(find.textContaining('Pinch or double tap'), findsOneWidget);
    double opacity() => t.widget<AnimatedOpacity>(find.ancestor(of: hint, matching: find.byType(AnimatedOpacity)).first).opacity;
    expect(opacity(), 1);
    await t.tapAt(t.getCenter(find.byType(InteractiveViewer)));
    await t.pump(const Duration(milliseconds: 600));
    expect(opacity(), 0, reason: 'the hint collapses after the first touch');
    await closeScreen(t);
  });

  testWidgets('dark theme: every Smart Filter icon stands out from its tile (B&W Doc was near-black on dark)', (t) async {
    await _pump(t, Theme(data: buildPdfNovaTheme(Brightness.dark), child: const ScanReviewScreen()));
    final canvas = buildPdfNovaTheme(Brightness.dark).extension<PdfNovaColors>()!.canvas;
    double contrast(Color a, Color b) {
      final (x, y) = (a.computeLuminance(), b.computeLuminance());
      return (math.max(x, y) + .05) / (math.min(x, y) + .05);
    }

    final strip = find.ancestor(of: find.text('Original'), matching: find.byType(Scrollable)).first;
    for (final name in ['Original', 'Auto', 'Document', 'Color', 'Object', 'B&W Doc', 'Grayscale']) {
      await t.scrollUntilVisible(find.text(name), 60, scrollable: strip);
      final tile = find.ancestor(of: find.text(name), matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == name)).first;
      final icon = t.widget<Icon>(find.descendant(of: tile, matching: find.byType(Icon)));
      final box = t.widget<AnimatedContainer>(find.descendant(of: tile, matching: find.byType(AnimatedContainer)));
      final fill = Color.alphaBlend((box.decoration! as BoxDecoration).color!, canvas);
      expect(contrast(icon.color!, fill), greaterThanOrEqualTo(3), reason: '$name icon ${icon.color} on its tile $fill');
    }
    await closeScreen(t);
  });

  testWidgets('Save scan: "Make searchable (OCR)" is off by default (#32)', (t) async {
    await _pump(t, const ScanExportScreen());
    final ocr = find.widgetWithText(SwitchListTile, 'Make searchable (OCR)');
    expect(ocr, findsOneWidget);
    expect(t.widget<SwitchListTile>(ocr).value, isFalse, reason: 'OCR is opt-in after a scan');
    await closeScreen(t);
  });
}
