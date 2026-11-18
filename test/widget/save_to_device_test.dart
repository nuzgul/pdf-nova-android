// "Save to device" hands the native side the file's PATH (streamed copy), never the whole file's bytes (up to 512 MiB).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/services/platform_bridge.dart';
import 'package:pdf_nova/features/files/document_actions.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

void main() {
  const ch = MethodChannel('pdfnova/intent');

  testWidgets('Save to device sends the path, not the bytes; a saved copy shows the snack', (t) async {
    final calls = <MethodCall>[];
    PlatformBridge.debugAndroid = true;
    addTearDown(() => PlatformBridge.debugAndroid = null);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(ch, (c) async {
      calls.add(c);
      return c.method == 'saveAs' ? 'content://docs/1' : null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(ch, null));
    final path = '${Directory.systemTemp.path}${Platform.pathSeparator}report.pdf';
    late BuildContext ctx;
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Builder(builder: (c) {
        ctx = c;
        return const SizedBox.expand();
      })),
    ));
    await saveCopyToDevice(ctx, path);
    await t.pump();
    final save = calls.singleWhere((c) => c.method == 'saveAs');
    expect(save.arguments, {'path': path, 'name': 'report.pdf', 'mime': 'application/pdf'});
    expect(find.text(AppLocalizations.of(ctx).commonSavedToDevice), findsOneWidget);
  });
}
