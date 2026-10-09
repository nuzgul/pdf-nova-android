// Add Text font picker (round 11 #10, #12, #13): sections, search, real-weight row, Italic only with an italic face,
// a downloadable face fetched on selection (fixture "internet"), and the choice handed back already registered.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/fonts/font_library.dart';
import 'package:pdf_nova/features/pdf_editor/font_picker.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

import '../core/font_library_test.dart' show FileBundle, fixtureFetcher;

void main() {
  final manifest = File(fontLibraryManifest).readAsStringSync();

  testWidgets('sections, search, weights, italic, download on selection', (tester) async {
    final dir = await tester.runAsync(() => Directory.systemTemp.createTemp('font_picker'));
    final lib = FontLibrary(manifest: manifest, bundle: FileBundle(), storage: () async => dir!, fetch: fixtureFetcher(manifest));
    await tester.runAsync(lib.load);
    lib.setDocumentFonts(['ABCDEE+Arial-BoldMT']);
    final chosen = <FontChoice>[];
    await tester.binding.setSurfaceSize(const Size(900, 1000)); // wide enough for the whole weight row
    await tester.pumpWidget(
      MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FontPicker(library: lib, current: (family: 'Inter', weight: 400, italic: false), onChanged: chosen.add),
        ),
      ),
    );
    // The catalog future completed in the real zone: let its listeners run there, then build.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    expect(find.text('DOCUMENT FONTS'), findsOneWidget);
    expect(find.text('SANS SERIF'), findsOneWidget);
    expect(find.text('Liberation Sans'), findsWidgets, reason: 'Arial in the document → its compatible family');
    expect(find.text('Compatible with Arial / Helvetica (same widths)'), findsWidgets);
    // Inter: Light … ExtraBold, all real; Italic offered.
    for (final w in ['Light', 'Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      expect(find.widgetWithText(PdfNovaFilterChip, w), findsOneWidget, reason: w);
    }
    expect(find.widgetWithText(PdfNovaFilterChip, 'Italic'), findsOneWidget);

    // Search narrows the list.
    await tester.enterText(find.byType(TextField), 'mont');
    await tester.pump();
    expect(find.text('Montserrat'), findsOneWidget);
    expect(find.text('Lora'), findsNothing);
    expect(find.text('SERIF'), findsNothing);

    // Selecting loads and registers the bundled Regular face, then hands the choice back.
    await tester.runAsync(() async {
      await tester.tap(find.text('Montserrat'));
      for (var i = 0; i < 50 && chosen.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();
    expect(chosen.last, (family: 'Montserrat', weight: 400, italic: false));
    expect(lib.registeredFamily(lib.family('Montserrat')!.face()), isNotNull);

    // SemiBold is not bundled: downloaded (fixture), verified, cached, then applied.
    final semi = lib.family('Montserrat')!.face(weight: 600);
    expect(lib.isAvailable(semi), isFalse);
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(PdfNovaFilterChip, 'SemiBold'));
      for (var i = 0; i < 100 && chosen.length < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await tester.pump();
    expect(chosen.last, (family: 'Montserrat', weight: 600, italic: false));
    expect(lib.isAvailable(semi), isTrue);
    expect(File('${dir!.path}/cache/${semi.sha256}.ttf').existsSync(), isTrue);

    // A family without italic faces offers no Italic.
    await tester.enterText(find.byType(TextField), 'noto sans arabic');
    await tester.pump();
    expect(find.text('Noto Sans Arabic'), findsOneWidget);
    expect(lib.family('Noto Sans Arabic')!.hasItalic, isFalse);
    await tester.binding.setSurfaceSize(null);
  });
}
