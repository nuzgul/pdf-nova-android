import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/security/app_lock.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/files/files_screen.dart';
import 'package:pdf_nova/features/files/quick_folders.dart';
import 'package:pdf_nova/features/home/home_screen.dart';
import 'package:pdf_nova/features/home/search_screen.dart';
import 'package:pdf_nova/features/settings/settings_screen.dart';
import 'package:pdf_nova/features/tools/tool_registry.dart';

import 'screen_harness.dart';

/// Library: a scan, a signed contract, a tax notice, a receipt; one user folder.
Future<void> _library(PdfNovaDatabase db, DocumentRepository repo) async {
  Future<void> doc(String name, SourceType type, {String? category}) async {
    final d = await repo.importFile((File('${Directory.systemTemp.createTempSync().path}/$name')..writeAsStringSync(name)), sourceType: type, dedupe: false);
    if (category != null) await repo.setCategory(d.id, category);
  }

  await doc('Scan 2026-09-20.txt', SourceType.scan);
  await doc('Lease contract.txt', SourceType.signed, category: 'contracts');
  await doc('Avis impot 2025.txt', SourceType.imported, category: 'tax');
  await doc('Carrefour ticket.txt', SourceType.scan, category: 'receipts');
  await repo.createFolder('Taxes 2025');
}

void main() {
  testWidgets('Home: search first, 2×2 quick actions Scan / Import PDF / Edit PDF / Tools Suite, no logo or greeting block', (t) async {
    await pumpScreen(t, const HomeScreen());
    expect(find.text('Search documents, tools, scans...'), findsOneWidget);
    for (final g in ['Good morning', 'Good afternoon', 'Good evening']) {
      expect(find.text(g), findsNothing);
    }
    final cards = t.widgetList<PdfNovaActionCard>(find.byType(PdfNovaActionCard)).toList();
    expect(cards.map((c) => c.title), ['Scan', 'Import PDF', 'Edit PDF', 'Tools Suite']);
    expect(cards.first.primary, isTrue, reason: 'Scan is the emphasised card');
    final utilities = allTools.where((x) => availabilityOf(x) == ToolAvailability.ready).length;
    expect(cards.last.subtitle, '$utilities utilities', reason: 'counted from the registry');
    Offset at(String title) => t.getTopLeft(find.widgetWithText(PdfNovaActionCard, title));
    expect(at('Scan').dy, at('Import PDF').dy);
    expect(at('Edit PDF').dy, at('Tools Suite').dy);
    expect(at('Edit PDF').dy, greaterThan(at('Scan').dy));
    expect(at('Import PDF').dx, greaterThan(at('Scan').dx));
    expect(find.text('Sign Document'), findsNothing);
    await closeScreen(t);
  });

  testWidgets('Home: Ask your PDF offers nine AI actions in one horizontal row', (t) async {
    await pumpScreen(t, const HomeScreen());
    final row = find.byType(PdfNovaHScroll).first;
    for (final a in ['Ask PDF', 'Summarize', 'Translate', 'Tasks & Deadlines', 'AI Study', 'Ask Across PDFs', 'Key risks', 'Find dates', 'Find amounts']) {
      expect(
        find.descendant(of: row, matching: find.text(a)),
        findsOneWidget,
        reason: a,
      );
    }
    await closeScreen(t);
  });

  testWidgets('Search looks through tools, folders (quick and mine), scans and documents', (t) async {
    await pumpScreen(t, const SearchScreen(), seed: _library, size: const Size(412, 2400));
    Future<void> query(String q) async {
      await t.enterText(find.byType(TextField), q);
      await t.pump(const Duration(milliseconds: 250));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump();
    }

    await query('tax');
    expect(find.widgetWithText(PdfNovaCard, 'Tax & Fiscal'), findsWidgets, reason: 'quick folder');
    expect(find.text('Taxes 2025'), findsOneWidget, reason: 'user folder');
    expect(find.text('Avis impot 2025.txt'), findsOneWidget, reason: 'document by its category');

    await query('scan');
    expect(find.text('SCANS'), findsOneWidget);
    expect(find.text('Carrefour ticket.txt'), findsOneWidget, reason: 'a scan found by what it is, not its name');

    await query('merge');
    expect(find.text('Merge PDFs'), findsOneWidget, reason: 'tools');
    await closeScreen(t);
  });

  testWidgets('Files: compact All files, quick folders with counts, New folder, View all', (t) async {
    await pumpScreen(t, const FilesScreen(), seed: _library, size: const Size(412, 900));
    final names = [for (final f in QuickFolder.values) f.name];
    expect(names, ['receipts', 'tax', 'contracts', 'scans', 'signed', 'converted']);
    for (final (label, count) in [('All files', '4 files'), ('Receipts', '1 file'), ('Tax & Fiscal', '1 file'), ('Contracts', '1 file')]) {
      final card = find.ancestor(of: find.text(label), matching: find.byType(PdfNovaCard)).first;
      expect(
        find.descendant(of: card, matching: find.text(count)),
        findsOneWidget,
        reason: label,
      );
    }
    expect(t.getSize(find.ancestor(of: find.text('All files'), matching: find.byType(PdfNovaCard)).first).width, lessThanOrEqualTo(120));
    await t.tap(find.text('View all'));
    await t.pumpAndSettle();
    expect(find.text('All folders'), findsOneWidget);
    expect(find.text('Taxes 2025'), findsWidgets);
    expect(find.widgetWithText(PdfNovaSecondaryButton, 'New folder'), findsOneWidget);
    await closeScreen(t);
  });

  testWidgets('Files: a quick folder is a view, not a copy — tapping Contracts lists only that document', (t) async {
    await pumpScreen(t, const FilesScreen(), seed: _library, size: const Size(412, 1400));
    await t.ensureVisible(find.text('Contracts').first); // it sits further along the folders carousel
    await t.pump();
    await t.tap(find.text('Contracts').first);
    for (var i = 0; i < 3; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await t.pump();
    }
    expect(find.text('Lease contract.txt'), findsOneWidget);
    expect(find.text('Scan 2026-09-20.txt'), findsNothing);
    await closeScreen(t);
  });

  testWidgets('Accent tint: choosing Emerald recolours the interface and is saved', (t) async {
    final db = await pumpScreen(t, const SettingsScreen(), size: const Size(412, 6000));
    expect(Theme.of(t.element(find.byType(SettingsScreen))).colorScheme.primary, PdfNovaAccent.crimson.light.brandStrong);
    await t.tap(find.bySemanticsLabel('Emerald'));
    await t.pump();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 400)); // the theme change animates
    expect(Theme.of(t.element(find.byType(SettingsScreen))).extension<PdfNovaColors>()!.brand, PdfNovaAccent.emerald.light.brand);
    final saved = await t.runAsync(() => SettingsRepository(db).load());
    expect(saved!.accent, PdfNovaAccent.emerald, reason: 'persisted for the next launch');
    expect(AppSettings.fromMap(saved.toMap()).accent, PdfNovaAccent.emerald);
    await closeScreen(t);
  });

  testWidgets('Biometric lock: unavailable devices get a disabled switch and the reason', (t) async {
    await pumpScreen(
      t,
      const SettingsScreen(),
      size: const Size(412, 6000),
      lock: FakeLock(supports: LockSupport.unavailable),
    );
    expect(find.text('Not available on this device'), findsOneWidget, reason: 'the reason, in one line (round 8 #20)');
    final sw = t.widget<StitchToggle>(
      find.descendant(
        of: find.ancestor(of: find.textContaining(RegExp(r'Biometric app\slock')), matching: find.byType(StitchRow)),
        matching: find.byType(StitchToggle),
      ),
    );
    expect(sw.onChanged, isNull);
    await closeScreen(t);
  });

  testWidgets('Biometric lock: turning it on first proves the unlock works', (t) async {
    final lock = FakeLock(passes: false);
    final db = await pumpScreen(t, const SettingsScreen(), size: const Size(412, 6000), lock: lock);
    final tile = find.ancestor(of: find.textContaining(RegExp(r'Biometric app\slock')), matching: find.byType(StitchRow));
    await t.tap(find.descendant(of: tile, matching: find.byType(StitchToggle)));
    await t.pump();
    expect(lock.prompts, 1);
    expect(
      t.widget<StitchToggle>(find.descendant(of: tile, matching: find.byType(StitchToggle))).value,
      isFalse,
      reason: 'failed check: stays off',
    );
    lock.passes = true;
    await t.tap(find.descendant(of: tile, matching: find.byType(StitchToggle)));
    await t.pump();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump();
    expect(t.widget<StitchToggle>(find.descendant(of: tile, matching: find.byType(StitchToggle))).value, isTrue);
    expect((await t.runAsync(() => SettingsRepository(db).load()))!.appLock, isTrue);
    await closeScreen(t);
  });
}
