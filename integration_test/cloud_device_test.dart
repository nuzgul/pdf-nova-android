// Cloud drives on a real Android device / emulator, with the real drive clients of the build (dart-defines).
//
// 1. No client IDs (plain build): every drive says "Configuration required"; nothing opens.
//      flutter test integration_test/cloud_device_test.dart -d <device> --flavor prod
// 2. A fake Dropbox app key: Connect opens the real Dropbox authorize page (Custom Tab). The host captures the page
//    (screenshot + Chrome DevTools /json URL) and presses Back; the app must return to "Connect" (no fake success).
//      flutter test integration_test/cloud_device_test.dart -d <device> --flavor prod --dart-define=PDFNOVA_DROPBOX_APP_KEY=fakeappkey123
//
// No real login, browse, import or upload is possible without registered client IDs (docs/CLOUD_STORAGE.md).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/core/cloud/cloud_drives.dart';
import 'package:pdf_nova/core/design_system/theme.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/features/files/cloud_storage_screen.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

Future<void> settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 250; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump();
  }
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> open(WidgetTester t) async {
    final c = ProviderContainer(overrides: [isPremiumProvider.overrideWithValue(true)]);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildPdfNovaTheme(Brightness.light),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CloudStorageScreen(),
        ),
      ),
    );
    await settle(t);
    return c;
  }

  testWidgets('cloud storage with this build\'s client IDs', (t) async {
    final c = await open(t);
    await binding.convertFlutterSurfaceToImage();
    await t.pump();
    final configured = {for (final d in CloudDrive.values) d: c.read(cloudClientsProvider)[d]!.configured};
    debugPrint('CLOUD_CONFIGURED $configured');
    for (final d in CloudDrive.values) {
      final link = c.read(cloudLinksProvider)[d]!;
      expect(link.phase, configured[d]! ? CloudPhase.disconnected : CloudPhase.configurationRequired, reason: d.name);
    }
    expect(find.text('Configuration required'), findsNWidgets(configured.values.where((v) => !v).length));
    await binding.takeScreenshot('cloud_states');

    await settle(t, 4000); // time for the host to screencap the states before the browser opens
    if (!configured[CloudDrive.dropbox]!) return;
    // Real Dropbox authorize page in a Custom Tab; the host captures it and presses Back.
    await t.tap(find.byKey(const Key('cloudConnect_dropbox')));
    await t.pump();
    expect(c.read(cloudLinksProvider)[CloudDrive.dropbox]!.phase, CloudPhase.connecting);
    debugPrint('CLOUD_AUTHORIZE_OPEN');
    for (var i = 0; i < 240 && c.read(cloudLinksProvider)[CloudDrive.dropbox]!.phase == CloudPhase.connecting; i++) {
      await settle(t, 500);
    }
    final after = c.read(cloudLinksProvider)[CloudDrive.dropbox]!;
    debugPrint('CLOUD_AFTER_BACK ${after.phase}');
    expect(after.phase, isNot(CloudPhase.connected)); // never a fake success
    expect(after.phase, CloudPhase.disconnected); // the user closed the page = cancelled
  });
}
