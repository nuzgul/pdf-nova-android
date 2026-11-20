// premium-ui skill round (docs/ui-premium/PLAN.md): opaque bar fill, pressed layer on dark, 48 dp chip hit box,
// favourite star contrast, two-line row meta, delayed list skeleton.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';

Widget _app(Widget child, {Brightness b = Brightness.light}) => MaterialApp(
  theme: buildPdfNovaTheme(b),
  home: Scaffold(body: Center(child: child)),
);

double _ratio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + .05) / (math.min(la, lb) + .05);
}

void main() {
  test('bars that content scrolls under are 98 % opaque in both themes', () {
    for (final c in [PdfNovaColors.light, PdfNovaColors.dark]) {
      expect(c.barFill.a, closeTo(.98, .002));
    }
  });

  test('the favourite star reaches 3:1 on the card in both themes', () {
    for (final c in [PdfNovaColors.light, PdfNovaColors.dark]) {
      expect(_ratio(c.premium, c.card), greaterThanOrEqualTo(3));
    }
  });

  for (final b in Brightness.values) {
    testWidgets('pressed layer is the text colour at 8 % ($b): darkens on light, lifts on dark', (t) async {
      await t.pumpWidget(_app(PdfNovaPrimaryButton(label: 'Go', expand: false, onPressed: () {}), b: b));
      final g = await t.startGesture(t.getCenter(find.text('Go')));
      await t.pump(const Duration(milliseconds: 200));
      final layer = t
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((d) => (d.decoration as BoxDecoration).color)
          .firstWhere((col) => col != null && (col.a - .08).abs() < .01)!;
      final ink = b == Brightness.light ? PdfNovaColors.light.textPrimary : PdfNovaColors.dark.textPrimary;
      expect(layer.withValues(alpha: 1), ink);
      await g.up();
      await t.pumpAndSettle();
    });
  }

  testWidgets('a filter chip answers in a 48 dp box while its pill stays 40 dp', (t) async {
    var taps = 0;
    await t.pumpWidget(_app(Wrap(children: [PdfNovaFilterChip(label: 'Scans', selected: false, onTap: () => taps++)])));
    final box = t.getRect(find.byType(GestureDetector).first);
    final pill = t.getRect(find.byType(AnimatedContainer));
    expect(box.height, greaterThanOrEqualTo(48));
    expect(pill.height, 40);
    await t.tapAt(Offset(pill.center.dx, pill.top - 2)); // just above the visible pill
    await t.tapAt(pill.center);
    expect(taps, 2);
  });

  testWidgets('document row meta can use two lines, so the date is not cut', (t) async {
    await t.pumpWidget(_app(SizedBox(width: 390, child: PdfNovaDocumentRow(title: 'Scan.pdf', meta: '2 pages • 3.2 KB • il y a 3 heures', thumbnail: const SizedBox(), onFavorite: () {}, onMore: () {}))));
    expect(t.widget<Text>(find.textContaining('3.2 KB')).maxLines, 2);
  });

  testWidgets('list skeleton: nothing for 300 ms, then placeholder rows', (t) async {
    await t.pumpWidget(_app(const PdfNovaListSkeleton()));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('listSkeleton')), findsNothing);
    await t.pump(const Duration(milliseconds: 250));
    expect(find.byKey(const Key('listSkeleton')), findsOneWidget);
  });

  test('B3: the reading view accent on dark paper is the user accent made readable (4.5:1 on every panel)', () {
    const panels = [Color(0xFF181B23), Color(0xFF242833), Color(0xFF2B303C), Color(0xFF353B48)];
    for (final accent in [PdfNovaColors.light.brand, PdfNovaColors.dark.brand, PdfNovaAccent.emerald.light.brand]) {
      final ink = PdfNovaColors.readable(accent, panels);
      for (final p in panels) {
        expect(_ratio(ink, p), greaterThanOrEqualTo(4.5));
      }
      expect((HSLColor.fromColor(ink).hue - HSLColor.fromColor(accent).hue).abs(), lessThan(1), reason: 'same hue, only lighter');
    }
  });

  test('B4: no interface text under 11 px (PDF template output excluded: document content)', () {
    expect(PType.micro.fontSize, greaterThanOrEqualTo(11));
    final small = RegExp(r'fontSize: (9|9\.5|10)\b');
    final hits = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && !f.path.contains('template_pdf') && !f.path.contains('generated'))
          for (final (i, line) in f.readAsLinesSync().indexed)
            if (small.hasMatch(line)) '${f.path}:${i + 1}',
    ];
    expect(hits, isEmpty);
  });

  testWidgets('B5: a selected filter chip has no red glow', (t) async {
    await t.pumpWidget(_app(PdfNovaFilterChip(label: 'All', selected: true, onTap: () {})));
    final d = t.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration! as BoxDecoration;
    final brand = PdfNovaColors.light.brand;
    expect(d.boxShadow!.where((s) => s.color.withValues(alpha: 1) == brand), isEmpty);
  });

  for (final b in Brightness.values) {
    testWidgets('B6: an off switch has a 3:1 edge on the card and a 48 dp touch box ($b)', (t) async {
      await t.pumpWidget(_app(StitchToggle(value: false, onChanged: (_) {}), b: b));
      final c = b == Brightness.light ? PdfNovaColors.light : PdfNovaColors.dark;
      final track = t.widget<AnimatedContainer>(find.byType(AnimatedContainer)).decoration! as BoxDecoration;
      expect(_ratio((track.border! as Border).top.color, c.card), greaterThanOrEqualTo(3));
      expect(t.getSize(find.byType(GestureDetector)).height, greaterThanOrEqualTo(48));
      final knob = t.getSize(find.descendant(of: find.byType(AnimatedAlign), matching: find.byType(Container)).first);
      expect(knob, const Size(20, 20), reason: 'the edge does not shrink the knob');
    });
  }

  for (final b in Brightness.values) {
    testWidgets('solid tags keep a readable label in every tone ($b)', (t) async {
      await t.pumpWidget(_app(Column(children: [for (final tone in TagTone.values) PdfNovaTag(tone.name, tone: tone, solid: true)]), b: b));
      for (final tone in TagTone.values) {
        final box = t.widget<Container>(find.ancestor(of: find.text(tone.name), matching: find.byType(Container)).first);
        final fill = (box.decoration! as BoxDecoration).color!;
        final label = t.widget<Text>(find.text(tone.name)).style!.color!;
        expect(_ratio(label, fill), greaterThanOrEqualTo(4.5), reason: '${tone.name} on $b');
      }
    });
  }

  testWidgets('list skeleton removed before 300 ms leaves no timer behind', (t) async {
    await t.pumpWidget(_app(const PdfNovaListSkeleton()));
    await t.pump(const Duration(milliseconds: 100));
    await t.pumpWidget(_app(const SizedBox()));
    await t.pump(const Duration(milliseconds: 400));
  });
}
