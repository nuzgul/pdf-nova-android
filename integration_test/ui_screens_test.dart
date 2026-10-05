// Visual QA: renders flow screens on a device and writes PNGs to the app cache.
// Run: flutter test integration_test/ui_screens_test.dart -d <device>
// Pull: adb exec-out run-as com.pdfnova.app cat cache/qa/<name>.png > <name>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sf;

Future<List<int>> samplePdf() async {
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(48),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Service Agreement', style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 16),
          pw.Text('Section 14. Execution & Representation', style: const pw.TextStyle(fontSize: 15)),
          pw.SizedBox(height: 10),
          for (var i = 0; i < 6; i++)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Text(
                '14.$i Each party represents that it has full power and authority to enter into this Agreement. Contact: jane.doe@example.com, account 4417 1234 5678.',
                style: const pw.TextStyle(fontSize: 11),
              ),
            ),
          pw.Spacer(),
          pw.Text('Client signature: ______________________', style: const pw.TextStyle(fontSize: 12)),
        ],
      ),
    ),
  );
  return doc.save();
}

Future<List<int>> tablePdf() async {
  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(48),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Quarterly results', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            data: const [
              ['Region', 'Q1', 'Q2', 'Q3'],
              ['North', '1200', '1350', '1410'],
              ['South', '980', '1010', '1100'],
              ['West', '1500', '1490', '1620'],
            ],
          ),
        ],
      ),
    ),
  );
  return doc.save();
}

List<int> formPdf() {
  final d = sf.PdfDocument();
  final page = d.pages.add();
  page.graphics.drawString('Membership form', sf.PdfStandardFont(sf.PdfFontFamily.helvetica, 20), bounds: const Rect.fromLTWH(40, 20, 400, 30));
  d.form.fields.add(sf.PdfTextBoxField(page, 'Full name', const Rect.fromLTWH(40, 80, 300, 24)));
  d.form.fields.add(sf.PdfTextBoxField(page, 'Email', const Rect.fromLTWH(40, 120, 300, 24)));
  d.form.fields.add(sf.PdfCheckBoxField(page, 'I accept the terms', const Rect.fromLTWH(40, 160, 18, 18)));
  final combo = sf.PdfComboBoxField(page, 'Plan', const Rect.fromLTWH(40, 200, 200, 24), items: [sf.PdfListFieldItem('Basic', 'basic'), sf.PdfListFieldItem('Family', 'family')]);
  d.form.fields.add(combo);
  final bytes = d.saveSync();
  d.dispose();
  return bytes;
}

Future<void> settle(WidgetTester t, [int ms = 2500]) async {
  for (var i = 0; i < ms ~/ 250; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump();
  }
}

Future<void> shot(WidgetTester t, String name) async {
  final view = t.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  // The root layer already carries the device-pixel-ratio transform: capture physical bounds 1:1.
  final size = view.flutterView.physicalSize;
  await t.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = await Directory('${(await getTemporaryDirectory()).path}/qa').create(recursive: true);
    await File('${dir.path}/$name.png').writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
}

// QA variants: --dart-define=QA_LOCALE=ar  --dart-define=QA_DARK=true  --dart-define=QA_ONLY=home,tools
const _locale = String.fromEnvironment('QA_LOCALE');
const _dark = bool.fromEnvironment('QA_DARK');
const _only = String.fromEnvironment('QA_ONLY');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('editing flows render', (t) async {
    await t.runAsync(pdfrxFlutterInitialize);
    final db = PdfNovaDatabase(NativeDatabase.memory());
    final repo = DocumentRepository(db);
    final docs = await t.runAsync(
      () async => [
        await repo.saveBytes(await samplePdf(), 'Service Agreement.pdf', sourceType: SourceType.imported),
        await repo.saveBytes(formPdf(), 'Membership form.pdf', sourceType: SourceType.imported),
        await repo.saveBytes(await tablePdf(), 'Quarterly results.pdf', sourceType: SourceType.imported),
      ],
    );
    final agreement = docs![0], form = docs[1], table = docs[2];
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(AppSettings(onboardingDone: true, localeCode: _locale.isEmpty ? null : _locale, themeMode: _dark ? ThemeMode.dark : ThemeMode.light)),
        isPremiumProvider.overrideWithValue(true), // no consent/ad SDK during QA captures
      ],
    );
    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    await settle(t, 1500);
    final router = container.read(routerProvider);

    for (final (name, route) in [
      ('home', '/home'),
      ('files', '/files'),
      ('tools', '/tools'),
      ('settings', '/settings'),
      ('editor', '/editor?doc=${agreement.id}'),
      ('annotate', '/annotate?doc=${agreement.id}'),
      ('sign', '/sign?doc=${agreement.id}'),
      ('redact', '/redact?doc=${agreement.id}'),
      ('forms', '/forms?doc=${form.id}'),
      ('read_aloud', '/read-aloud?doc=${agreement.id}'),
      ('compare', '/compare?doc=${agreement.id}'),
      ('tables', '/tables?doc=${table.id}'),
      ('ai_ask', '/ai/ask?doc=${agreement.id}'),
      ('vault', '/vault?x=1'),
      ('certificates', '/certificates?x=1'),
      ('reading', '/viewer?doc=${agreement.id}&reading=1'),
      ('web', '/web-to-pdf?x=1'),
      ('translate', '/ai/translate?doc=${agreement.id}'),
    ]) {
      if (_only.isNotEmpty && !_only.split(',').contains(name)) continue;
      final shell = const {'/home', '/files', '/tools', '/settings'}.contains(route);
      if (shell) {
        router.go(route);
        await settle(t, 2500);
        await shot(t, '$name${_locale.isEmpty ? '' : '_$_locale'}${_dark ? '_dark' : ''}');
        continue;
      }
      router.push(route);
      await settle(t, 4000);
      if (name == 'ai_ask') {
        await t.enterText(find.byType(TextField).last, 'account number');
        await t.testTextInput.receiveAction(TextInputAction.send);
        await settle(t, 1500);
        await shot(t, 'ai_ask_result');
      }
      await shot(t, '$name${_locale.isEmpty ? '' : '_$_locale'}${_dark ? '_dark' : ''}');
      router.pop();
      await settle(t, 800);
    }
  });
}
