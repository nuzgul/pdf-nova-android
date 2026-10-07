// The viewer's password sheet with the host PDFium: a wrong password must come back as "incorrect" at once. With
// `passwordProvider: () => pw` pdfrx retried the wrong password forever (an endless "checking" spinner on Android).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/pdf/sf_ops.dart' show protectPdf;
import 'package:pdf_nova/features/viewer/password_sheet.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  final pdfium = File('build/native_assets/windows/pdfium.dll');
  late String path;
  setUpAll(() async {
    Pdfrx.pdfiumModulePath = pdfium.absolute.path;
    await pdfrxInitialize();
    final doc = pw.Document()..addPage(pw.Page(pageFormat: PdfPageFormat.a4, build: (_) => pw.Text('secret')));
    final dir = await Directory.systemTemp.createTemp('pwsheet');
    path = '${dir.path}/protected.pdf';
    await File(path).writeAsBytes(await protectPdf(await doc.save(), userPassword: 'right'));
  });

  testWidgets('a wrong password shows "incorrect" quickly; the right one closes the sheet with it', (t) async {
    String? result = '';
    await t.pumpWidget(
      MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(onPressed: () async => result = await askPdfPassword(context, path), child: const Text('open')),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();

    Future<void> submit(String text) async {
      await t.enterText(find.byType(TextField), text);
      await t.testTextInput.receiveAction(TextInputAction.done);
      // The open runs on PDFium's worker: give it real time, then let the sheet rebuild.
      for (var i = 0; i < 50 && find.byType(CircularProgressIndicator).evaluate().isNotEmpty || i == 0; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump();
      }
    }

    final sw = Stopwatch()..start();
    await submit('wrong');
    expect(find.text('That password is incorrect.'), findsOneWidget, reason: 'one attempt, no retry loop (${sw.elapsed})');
    expect(sw.elapsed, lessThan(const Duration(seconds: 5)));

    await submit('right');
    await t.pumpAndSettle();
    expect(result, 'right');
  }, skip: !File('build/native_assets/windows/pdfium.dll').existsSync());
}
