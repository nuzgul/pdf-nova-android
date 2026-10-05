// Round 6 item 6: earlier UI requests that had no test yet. The Home call to action (explore tools, upgrade only for
// Free users) and the one shared surface (soft shadow + hairline border) separating cards, chips and bars from the
// background on Home, Files and Tools. The other item-6 requests are covered by r5_ui_test, round2_test,
// round3_test, screens_test, carousel_test, phase4_test (see r6 tool_status_perf.md).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/files/files_screen.dart';
import 'package:pdf_nova/features/home/home_screen.dart';
import 'package:pdf_nova/features/tools/tools_screen.dart';

import 'screen_harness.dart';

Future<void> _docs(_, DocumentRepository repo) async {
  for (final (name, type) in [('Lease contract.txt', SourceType.signed), ('Scan 2026-09-20.txt', SourceType.scan)]) {
    await repo.importFile(File('${Directory.systemTemp.createTempSync().path}/$name')..writeAsStringSync(name), sourceType: type, dedupe: false);
  }
}

/// The surface under [label]: the closest decorated box with a shadow.
BoxDecoration? _surfaceOf(WidgetTester t, Finder label) {
  for (RenderObject? o = t.renderObject(label.first); o != null; o = o.parent) {
    if (o is RenderDecoratedBox && o.decoration is BoxDecoration && ((o.decoration as BoxDecoration).boxShadow?.isNotEmpty ?? false)) return o.decoration as BoxDecoration;
  }
  return null;
}

void _expectSoftSurface(WidgetTester t, String label, {bool border = true}) {
  final d = _surfaceOf(t, find.text(label));
  expect(d, isNotNull, reason: '"$label" sits on a lifted surface');
  for (final s in d!.boxShadow!) {
    expect(s.color.a, lessThanOrEqualTo(.12), reason: '"$label": soft shadow, not a heavy one');
    expect(s.blurRadius, lessThanOrEqualTo(24), reason: '"$label": soft shadow, not a heavy one');
  }
  if (border) expect(d.border, isNotNull, reason: '"$label": hairline border for separation');
}

void main() {
  testWidgets('Home call to action: tool count, Explore Tools opens the Tools tab, Upgrade to Pro only for Free users', (t) async {
    for (final premium in [false, true]) {
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
          GoRoute(
            path: '/tools',
            builder: (_, _) => const Scaffold(body: Text('TOOLS TAB')),
          ),
          GoRoute(
            path: '/premium',
            builder: (_, _) => const Scaffold(body: Text('PREMIUM SCREEN')),
          ),
        ],
      );
      await pumpScreen(
        t,
        Router.withConfig(config: router),
        premium: premium,
        size: const Size(412, 2600),
      );
      final cta = find.byKey(const Key('homeCta'));
      expect(cta, findsOneWidget);
      expect(find.descendant(of: cta, matching: find.textContaining(RegExp(r'^Explore \d+\+ PDF tools$'))), findsOneWidget);
      expect(find.descendant(of: cta, matching: find.text('Upgrade to Pro')), premium ? findsNothing : findsOneWidget);
      // A brand gradient card, white primary action.
      final box = t.widget<Container>(cta).decoration! as BoxDecoration;
      expect(box.gradient, isA<LinearGradient>());
      if (!premium) {
        await t.tap(find.text('Upgrade to Pro'));
        await t.pumpAndSettle();
        expect(find.text('PREMIUM SCREEN'), findsOneWidget);
        router.go('/home');
        await t.pumpAndSettle();
      }
      await t.tap(find.text('Explore Tools'));
      await t.pumpAndSettle();
      expect(find.text('TOOLS TAB'), findsOneWidget);
      await closeScreen(t);
    }
  });

  testWidgets('one surface style: Home cards, chips and rows separate from the background with a soft shadow + hairline', (t) async {
    await pumpScreen(t, const HomeScreen(), seed: _docs, size: const Size(412, 2600));
    // (Scan is the emphasised primary card: red with its own bloom, tested in screens_test.)
    for (final label in ['Import PDF', 'Ask your PDF', 'Summarize', 'Lease contract.txt', 'PDF NOVA Library']) {
      _expectSoftSurface(t, label);
    }
    await closeScreen(t);
  });

  testWidgets('one surface style on Files (category bar, quick folders, documents) and Tools (tool cards)', (t) async {
    await pumpScreen(t, const FilesScreen(), seed: _docs, size: const Size(412, 2600));
    for (final label in ['Scans', 'All files', 'Lease contract.txt']) {
      _expectSoftSurface(t, label);
    }
    await closeScreen(t);
    await pumpScreen(t, const ToolsScreen(), size: const Size(412, 2600));
    _expectSoftSurface(t, 'PDF Reader');
    await closeScreen(t);
  });
}
