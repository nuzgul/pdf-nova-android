import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/features/files/document_actions.dart';
import 'package:pdf_nova/features/files/files_screen.dart';

import 'screen_harness.dart';

Future<void> _idle(WidgetTester t, [int n = 12]) async {
  for (var i = 0; i < n; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await t.pump(const Duration(milliseconds: 60));
  }
}

void main() {
  testWidgets('Files: filters switch, New folder creates a folder, View all lists every folder, Add Document offers its sources', (t) async {
    final db = await pumpScreen(
      t,
      const FilesScreen(),
      size: const Size(412, 2400),
      seed: (db, repo) async {
        await repo.saveBytes(const [104, 105], 'Scanned note.txt', sourceType: SourceType.scan);
        await repo.saveBytes(const [104, 105], 'Converted.txt', sourceType: SourceType.converted);
      },
    );
    await _idle(t);
    // Filter chips: Scans shows the scanned file only.
    await t.tap(find.widgetWithText(PdfNovaFilterChip, 'Scans').first);
    await pumpUntil(t, () => find.text('Scanned note.txt').evaluate().isNotEmpty);
    await _idle(t);
    expect(find.text('Scanned note.txt'), findsWidgets);
    expect(find.text('Converted.txt'), findsNothing);
    await t.tap(find.widgetWithText(PdfNovaFilterChip, 'All').first);
    await pumpUntil(t, () => find.text('Converted.txt').evaluate().isNotEmpty);
    await _idle(t);
    expect(find.text('Converted.txt'), findsWidgets);

    // New folder (quick folders row) → name → saved in the library.
    await t.ensureVisible(find.text('New folder').first);
    await t.tap(find.text('New folder').first);
    await _idle(t, 6);
    await t.enterText(find.byType(TextField).last, 'Invoices 2026');
    await t.tap(find.widgetWithText(PdfNovaPrimaryButton, 'Save'));
    await _idle(t);
    final folders = await t.runAsync(() => db.select(db.folders).get());
    expect(folders!.map((f) => f.name), contains('Invoices 2026'));

    // View all: every folder, with counts.
    await t.ensureVisible(find.text('View all'));
    await t.tap(find.text('View all'));
    await pumpUntil(t, () => find.text('All folders').evaluate().isNotEmpty);
    await _idle(t, 6);
    expect(find.text('All folders'), findsWidgets);
    expect(find.text('Invoices 2026'), findsWidgets);
    await t.tapAt(const Offset(10, 10)); // closes the sheet
    await _idle(t, 6);

    // Add Document: real sources only.
    await t.tap(find.text('Add Document'));
    await pumpUntil(t, () => find.text('Import from device').evaluate().isNotEmpty);
    await _idle(t, 6);
    expect(find.text('Import from device'), findsOneWidget);
    expect(find.text('Scan to PDF'), findsWidgets);
    await closeScreen(t);
  });

  testWidgets('Files recent: 5 documents first, Show more adds 10 at a time', (t) async {
    await pumpScreen(
      t,
      const FilesScreen(),
      size: const Size(412, 6000),
      seed: (db, repo) async {
        for (var i = 1; i <= 17; i++) {
          await repo.saveBytes(const [104, 105], 'Doc $i.txt', sourceType: SourceType.converted);
        }
      },
    );
    await _idle(t);
    expect(find.byType(DocumentListRow), findsNWidgets(5));
    await t.tap(find.byKey(const Key('files-show-more')));
    await _idle(t);
    expect(find.byType(DocumentListRow), findsNWidgets(15));
    await t.tap(find.byKey(const Key('files-show-more')));
    await _idle(t);
    expect(find.byType(DocumentListRow), findsNWidgets(17));
    expect(find.byKey(const Key('files-show-more')), findsNothing, reason: 'everything is shown');
    await closeScreen(t);
  });
}
