// Cloud drive states in the UI (SPEC 21) with fake drive clients: Configuration required, Connect, Connecting…,
// Connected · account, Syncing…, Authentication expired, Connection failed, Offline — and the browser screen.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/cloud/cloud_drives.dart';
import 'package:pdf_nova/features/cloud/cloud_browser_screen.dart';
import 'package:pdf_nova/features/files/cloud_storage_screen.dart';

import 'screen_harness.dart';

class FakeDrive implements CloudDriveClient {
  FakeDrive(this.drive, {this.configured = true, this.stored});
  @override
  final CloudDrive drive;
  @override
  final bool configured;
  String? stored;
  Completer<String>? pending;
  Object? error;
  CloudPage page = const CloudPage([]);
  final listed = <String?>[];

  @override
  Future<String?> account() async => stored;
  @override
  Future<String> connect() async {
    if (error != null) throw error!;
    pending = Completer<String>();
    return stored = await pending!.future;
  }

  @override
  Future<void> disconnect() async => stored = null;
  @override
  Future<CloudPage> list(String? folderId, {String? cursor}) async {
    listed.add(folderId);
    return page;
  }

  @override
  Future<CloudPage> search(String query, {String? folderId}) async => page;
  @override
  bool canUploadTo(String? folderId) => true;
  @override
  Future<File> download(CloudEntry entry, Directory into, {CloudProgress? onProgress, CloudCancel? cancel}) => throw UnimplementedError();
  @override
  Future<CloudEntry> upload(File local, {String? folderId, required String name, CloudConflict conflict = CloudConflict.fail, CloudProgress? onProgress, CloudCancel? cancel}) =>
      throw UnimplementedError();
}

Map<CloudDrive, FakeDrive> drives({Set<CloudDrive> configured = const {}, Map<CloudDrive, String> stored = const {}}) => {
  for (final d in CloudDrive.values) d: FakeDrive(d, configured: configured.contains(d), stored: stored[d]),
};

void main() {
  Future<ProviderContainer> pump(WidgetTester t, Widget screen, Map<CloudDrive, FakeDrive> fakes, {bool premium = true}) async {
    await pumpScreen(t, screen, premium: premium, overrides: [cloudClientsProvider.overrideWithValue(fakes)]);
    await t.pumpAndSettle();
    return ProviderScope.containerOf(t.element(find.byWidget(screen)));
  }

  testWidgets('no client IDs → every drive says Configuration required, nothing connects', (t) async {
    final c = await pump(t, const CloudStorageScreen(), drives());
    expect(find.text('Configuration required'), findsNWidgets(3));
    expect(find.text('SharePoint'), findsNothing, reason: 'not offered on mobile');
    expect(find.textContaining('Not available'), findsNothing);
    expect(c.read(cloudDriveProvidersProvider), isEmpty);
    // A short status only: no dead-end dialog, no technical paragraph for the user.
    expect(find.text('Learn more'), findsNothing);
    expect(find.textContaining('sign-in set up'), findsNothing);
  });

  testWidgets('Files cards show the same state', (t) async {
    await pump(t, const Scaffold(body: SingleChildScrollView(child: CloudDrivesSection())), drives(configured: {CloudDrive.dropbox}));
    expect(find.text('Configuration required'), findsNWidgets(2));
    expect(find.text('Connect'), findsOneWidget);
  });

  testWidgets('Connect → Connecting… → Connected · account; Disconnect', (t) async {
    final fakes = drives(configured: {CloudDrive.dropbox});
    final c = await pump(t, const CloudStorageScreen(), fakes);
    await t.tap(find.byKey(const Key('cloudConnect_dropbox')));
    await t.pump();
    expect(find.text('Connecting…'), findsOneWidget);
    fakes[CloudDrive.dropbox]!.pending!.complete('ana@example.com');
    await t.pumpAndSettle();
    expect(find.text('Connected · ana@example.com'), findsOneWidget);
    expect(c.read(cloudDriveProvidersProvider).keys, [CloudDrive.dropbox]);
    await t.tap(find.byKey(const Key('cloudDisconnect_dropbox')));
    await t.pumpAndSettle();
    await t.tap(find.text('Disconnect').last);
    await t.pumpAndSettle();
    expect(fakes[CloudDrive.dropbox]!.stored, isNull);
    expect(find.byKey(const Key('cloudConnect_dropbox')), findsOneWidget);
    expect(c.read(cloudDriveProvidersProvider), isEmpty);
  });

  testWidgets('a stored grant is restored as Connected', (t) async {
    await pump(t, const CloudStorageScreen(), drives(configured: {CloudDrive.oneDrive}, stored: {CloudDrive.oneDrive: 'ana@contoso.com'}));
    expect(find.text('Connected · ana@contoso.com'), findsOneWidget);
    expect(find.byKey(const Key('cloudBrowse_oneDrive')), findsOneWidget);
  });

  for (final (kind, label, button) in [
    (CloudErrorKind.authExpired, 'Authentication expired', 'Reconnect'),
    (CloudErrorKind.unknown, 'Connection failed', 'Try again'),
    (CloudErrorKind.offline, 'Offline', 'Try again'),
  ]) {
    testWidgets('connect error ${kind.name} → $label', (t) async {
      final fakes = drives(configured: {CloudDrive.googleDrive});
      fakes[CloudDrive.googleDrive]!.error = CloudException(kind);
      await pump(t, const CloudStorageScreen(), fakes);
      await t.tap(find.byKey(const Key('cloudConnect_googleDrive')));
      await t.pumpAndSettle();
      expect(find.text(label), findsOneWidget);
      expect(find.widgetWithText(FilledButton, button), findsOneWidget);
    });
  }

  testWidgets('a cancelled sign-in goes back to Connect without an error', (t) async {
    final fakes = drives(configured: {CloudDrive.dropbox});
    fakes[CloudDrive.dropbox]!.error = const CloudException(CloudErrorKind.cancelled);
    await pump(t, const CloudStorageScreen(), fakes);
    await t.tap(find.byKey(const Key('cloudConnect_dropbox')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('cloudConnect_dropbox')), findsOneWidget);
  });

  testWidgets('Syncing… while a transfer runs; auth expiry during it → Authentication expired', (t) async {
    final fakes = drives(configured: {CloudDrive.dropbox}, stored: {CloudDrive.dropbox: 'ana@example.com'});
    final c = await pump(t, const CloudStorageScreen(), fakes);
    final gate = Completer<void>();
    final run = c.read(cloudLinksProvider.notifier).run(CloudDrive.dropbox, (_) => gate.future, syncing: true);
    await t.pump();
    expect(find.text('Syncing…'), findsOneWidget);
    gate.complete();
    await run;
    await t.pumpAndSettle();
    expect(find.text('Connected · ana@example.com'), findsOneWidget);
    await expectLater(c.read(cloudLinksProvider.notifier).run(CloudDrive.dropbox, (_) async => throw const CloudException(CloudErrorKind.authExpired)), throwsA(isA<CloudException>()));
    await t.pumpAndSettle();
    expect(find.text('Authentication expired'), findsOneWidget);
    expect(find.byKey(const Key('cloudReconnect_dropbox')), findsOneWidget);
  });

  testWidgets('cloud drives are free: a free user gets the real connection states, no Pro offer', (t) async {
    await pump(t, const CloudStorageScreen(), drives(configured: {CloudDrive.dropbox}), premium: false);
    expect(find.byKey(const Key('cloudConnect_dropbox')), findsOneWidget);
    expect(find.text('Configuration required'), findsNWidgets(2));
    expect(find.byIcon(Icons.workspace_premium_outlined), findsNothing);
  });

  testWidgets('browser: folders and supported files, filter, breadcrumbs, Save here', (t) async {
    final fakes = drives(configured: {CloudDrive.dropbox}, stored: {CloudDrive.dropbox: 'ana@example.com'});
    fakes[CloudDrive.dropbox]!.page = CloudPage([
      const CloudEntry(id: '/Invoices', name: 'Invoices', folder: true),
      CloudEntry(id: '/a.pdf', name: 'a.pdf', size: 2048, modified: DateTime(2026, 9, 1)),
      const CloudEntry(id: '/b.zip', name: 'b.zip', size: 10),
    ]);
    CloudFolderPick? picked;
    await pump(
      t,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async =>
                  picked = await Navigator.of(context).push<CloudFolderPick>(MaterialPageRoute(builder: (_) => const CloudBrowserScreen(drive: CloudDrive.dropbox, pickFolder: true))),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      fakes,
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.text('Invoices'), findsWidgets);
    expect(find.text('a.pdf'), findsOneWidget);
    expect(find.text('b.zip'), findsNothing);
    await t.tap(find.byKey(const Key('cloudSupportedOnly')));
    await t.pumpAndSettle();
    expect(find.text('b.zip'), findsOneWidget);
    await t.tap(find.text('Invoices').last);
    await t.pumpAndSettle();
    expect(fakes[CloudDrive.dropbox]!.listed, [null, '/Invoices']);
    await t.tap(find.byKey(const Key('cloudSaveHere')));
    await t.pumpAndSettle();
    expect(picked?.folderId, '/Invoices');
  });
}
