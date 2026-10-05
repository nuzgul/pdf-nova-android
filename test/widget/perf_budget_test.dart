// Round 6 perf budgets (items 15-23), measured headless: what work a background event costs on the main tabs.
// - Reading in the viewer saves the page position every few hundred ms; Home and Files stay mounted underneath
//   (StatefulShellRoute.indexedStack) and must not rebuild, re-query the library size or re-list folders for it.
// - The ambient background animates a few shapes by transform; the static shapes must not be re-recorded each tick.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/app/app_lock_gate.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/files/files_screen.dart';
import 'package:pdf_nova/features/home/home_screen.dart';

import 'screen_harness.dart';

late List<String> _ids;
late DocumentRepository _repo;

Future<void> _library(PdfNovaDatabase db, DocumentRepository repo) async {
  _ids = [];
  _repo = repo;
  for (var i = 0; i < 24; i++) {
    final f = File('${Directory.systemTemp.createTempSync().path}/Report ${i + 1}.txt')..writeAsStringSync('report $i');
    _ids.add((await repo.importFile(f, sourceType: i.isEven ? SourceType.imported : SourceType.scan, dedupe: false)).id);
  }
}

/// Elements rebuilt while [body] runs (debug-mode hook of the framework).
Future<int> _rebuilds(WidgetTester t, Future<void> Function() body) async {
  var n = 0;
  debugOnRebuildDirtyWidget = (_, _) => n++;
  try {
    await body();
  } finally {
    debugOnRebuildDirtyWidget = null;
  }
  return n;
}

void main() {
  testWidgets('reading position saves (viewer page turns) rebuild nothing on Home and Files', (t) async {
    await pumpScreen(t, const IndexedStack(children: [HomeScreen(), FilesScreen()]), seed: _library);
    final repo = _repo;
    final n = await _rebuilds(t, () async {
      for (var p = 2; p <= 11; p++) {
        await t.runAsync(() => repo.saveLastPage(_ids.first, p));
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 50));
    });
    // ignore: avoid_print
    print('perf: 10 page-position saves -> $n element rebuilds on Home + Files');
    expect(n, 0);
    // The position itself is stored.
    expect((await t.runAsync(() => repo.byId(_ids.first)))!.lastPage, 11);

    // Opening a document does change Home (Recent) and Files (recent order): measure what that costs.
    final opened = await _rebuilds(t, () async {
      await t.runAsync(() => repo.markOpened(_ids.last));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 50));
    });
    // ignore: avoid_print
    print('perf: opening a document -> $opened element rebuilds on Home + Files');
    await closeScreen(t);
  });

  testWidgets('the real app: a setting that is not part of the theme (night reading, a learned hint) rebuilds no screen', (t) async {
    final db = PdfNovaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await t.binding.setSurfaceSize(const Size(412, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, themeMode: ThemeMode.light)),
        adProviderProvider.overrideWithValue(TestAdProvider()),
        consentServiceProvider.overrideWithValue(FakeConsent()),
        isPremiumProvider.overrideWithValue(true),
        appLockAuthProvider.overrideWithValue(FakeLock()),
      ],
    );
    addTearDown(container.dispose);
    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    for (var i = 0; i < 30; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump(const Duration(milliseconds: 100)); // the opening animation ends, Home settles
    }
    expect(find.byType(HomeScreen), findsOneWidget);
    final ctl = container.read(settingsProvider.notifier);
    Future<int> change(AppSettings Function(AppSettings s) f) => _rebuilds(t, () async {
      await t.runAsync(() => ctl.update(f));
      await t.pump(const Duration(milliseconds: 50));
    });
    final night = await change((s) => s.copyWith(nightReading: true));
    final hint = await change((s) => s.copyWith(learnedHints: {...s.learnedHints, 'zoom:test'}));
    final accent = await change((s) => s.copyWith(accent: PdfNovaAccent.emerald));
    // ignore: avoid_print
    print('perf: settings change -> rebuilds: night reading $night, learned hint $hint, accent (theme) $accent');
    expect(night, lessThan(50));
    expect(hint, lessThan(50));
    expect(accent, greaterThan(200), reason: 'a theme change does recolour every screen');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('ambient background: only the moving shapes change while it animates', (t) async {
    AmbientMotion.debugForce = true;
    addTearDown(() => AmbientMotion.debugForce = null);
    await t.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(
      MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        home: const Scaffold(
          body: SizedBox.expand(child: PdfNovaDecor(style: DecorStyle.home)),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    // The static shapes: the CustomPaint with no Transform between it and the decoration.
    final decor = t.renderObject(find.byType(PdfNovaDecor));
    RenderRepaintBoundary? staticBoundary;
    void visit(RenderObject o) {
      if (o is RenderCustomPaint) {
        var moving = false;
        RenderRepaintBoundary? nearest;
        for (RenderObject? a = o.parent; a != null && a != decor.parent; a = a.parent) {
          if (a is RenderTransform) moving = true;
          if (nearest == null && a is RenderRepaintBoundary) nearest = a;
        }
        if (!moving) staticBoundary = nearest;
      }
      o.visitChildren(visit);
    }

    visit(decor);
    expect(staticBoundary, isNotNull);
    // A re-recorded picture is a new PictureLayer; a reused layer keeps its identity.
    PictureLayer? picture(Layer? l) {
      if (l is PictureLayer) return l;
      for (var c = l is ContainerLayer ? l.firstChild : null; c != null; c = c.nextSibling) {
        final p = picture(c);
        if (p != null) return p;
      }
      return null;
    }

    final seen = <PictureLayer>{picture(staticBoundary!.debugLayer)!};
    for (var i = 0; i < 20; i++) {
      await t.pump(const Duration(milliseconds: 50)); // one motion tick each
      seen.add(picture(staticBoundary!.debugLayer)!);
    }
    final repaints = seen.length - 1;
    // ignore: avoid_print
    print('perf: 1 s of ambient motion -> static background layer painted $repaints times');
    expect(repaints, 0);
    await t.pumpWidget(const SizedBox());
  });
}
