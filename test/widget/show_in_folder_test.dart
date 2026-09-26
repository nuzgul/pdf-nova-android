import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:paperly/core/ads/ad_provider.dart';
import 'package:paperly/core/ads/consent_service.dart';
import 'package:paperly/core/database/database.dart';
import 'package:paperly/core/design_system/design_system.dart';
import 'package:paperly/core/files/document_repository.dart';
import 'package:paperly/core/providers.dart';
import 'package:paperly/core/services/platform_bridge.dart';
import 'package:paperly/features/tools/tool_scaffold.dart';
import 'package:paperly/l10n/generated/app_localizations.dart';

class _Consent extends ConsentService {
  @override
  bool get canRequestAds => true;
  @override
  Future<void> gatherAndInitialize() async {}
}

/// The Android side as the app sees it: `publish` answers with where the file went (null = not published).
List<MethodCall> _android({required String? publishedAs}) {
  final calls = <MethodCall>[];
  PlatformBridge.debugAndroid = true;
  addTearDown(() => PlatformBridge.debugAndroid = null);
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('paperly/intent'), (call) async {
    calls.add(call);
    return switch (call.method) {
      'sdkInt' => 34,
      'publish' => publishedAs,
      'reveal' => true,
      _ => null,
    };
  });
  addTearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('paperly/intent'), null));
  return calls;
}

Future<void> _export(WidgetTester t) async {
  final dir = Directory.systemTemp.createTempSync('paperly_folder');
  addTearDown(() => dir.deleteSync(recursive: true));
  final db = PaperlyDatabase(NativeDatabase.memory());
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        documentRepositoryProvider.overrideWithValue(DocumentRepository(db, rootOverride: dir)),
        adProviderProvider.overrideWithValue(TestAdProvider()),
        consentServiceProvider.overrideWithValue(_Consent()),
        isPremiumProvider.overrideWithValue(true),
      ],
      child: MaterialApp(
        theme: buildPaperlyTheme(Brightness.light),
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ToolScaffold(
          toolId: 'sign',
          title: 'Sign PDF',
          actionLabel: 'Export',
          body: const SizedBox(),
          run: (p) async => const ToolOutput([
            ToolResultFile(name: 'contract signed.txt', sourceType: SourceType.signed, bytes: [104, 105]),
          ]),
        ),
      ),
    ),
  );
  await t.pump();
  await t.tap(find.text('Export'));
  for (var i = 0; i < 20 && find.text('Done').evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump();
  }
}

void main() {
  testWidgets('saved in the Paperly folder: "Show in folder" opens that folder, no redundant "Save to device"', (t) async {
    final calls = _android(publishedAs: 'Documents/Paperly/Signed/contract signed.txt');
    await _export(t);
    expect(find.textContaining('Saved to Documents/Paperly/Signed'), findsOneWidget);
    expect(find.text('Save to device'), findsNothing);
    await t.tap(find.text('Show in folder'));
    await t.pump();
    final reveal = calls.lastWhere((c) => c.method == 'reveal');
    expect(reveal.arguments, containsPair('shown', 'Documents/Paperly/Signed'));
    expect(reveal.arguments, containsPair('dir', 'Paperly/Signed'));
    expect(calls.where((c) => c.method == 'publish').single.arguments, containsPair('dir', 'Paperly/Signed'));
  });

  testWidgets('kept in the app only: "Save to device" stays', (t) async {
    _android(publishedAs: null);
    await _export(t);
    expect(find.text('Save to device'), findsOneWidget);
    expect(find.text('Show in folder'), findsNothing);
  });
}
