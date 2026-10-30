// Optional PDF NOVA account on a real Android device / emulator, inside the real app (router, profile sheet, account
// screens, firebase_auth's Android SDK) against the Firebase Auth EMULATOR — no real Firebase project or credentials.
//
// Host:  cd <dir with firebase.json: {"emulators":{"auth":{"host":"0.0.0.0","port":9099},"singleProjectMode":true}}>
//        firebase emulators:start --only auth --project demo-pdfnova
// Run:   flutter test integration_test/account_device_test.dart -d emulator-5554 --flavor prod
//          --dart-define=PDFNOVA_FIREBASE_API_KEY=demo-key --dart-define=PDFNOVA_FIREBASE_APP_ID=1:1234567890:android:abcdef0123456789
//          --dart-define=PDFNOVA_FIREBASE_PROJECT_ID=demo-pdfnova --dart-define=PDFNOVA_FIREBASE_SENDER_ID=1234567890
//          --dart-define=PDFNOVA_FIREBASE_AUTH_EMULATOR=10.0.2.2:9099
//
// Covers: create account (+ verification e-mail) → sign out → sign in → wrong password → password reset e-mail (read
// back from the emulator's oobCodes) → Google credential sign-in (an unsigned Google ID token, which only the emulator
// accepts: the native Google account picker is NOT exercised) → [Microsoft provider flow, opt-in: ACCT_TRY_MICROSOFT]
// → sign out → a local tool opens signed out. With a local Worker (round 6, docs/ACCOUNTS.md → "Testing without real
// credentials"): the server verifies the account → edit the profile name → Vault Sync on the account (the real screen,
// Android Keystore) with a second simulated device reading the PDF back (PDFium) → delete the account through the UI
// (re-auth, server rows, Firebase user, local vault keys; documents kept) → an account is left signed in for the
// restart check:  second run with --dart-define=ACCT_RESTORE_CHECK=true (and --no-uninstall on both runs).
//   Worker: cd backend/worker && npx wrangler dev --local --port 8787 --var FIREBASE_PROJECT_ID:demo-pdfnova
//           --var FIREBASE_AUTH_EMULATOR_HOST:127.0.0.1:9099      App: --dart-define=PDFNOVA_API_BASE_URL=http://10.0.2.2:8787
// Screens go to <cache>/qa/acct_*.png.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show OffsetLayer;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:crypto/crypto.dart' as hash;
import 'package:pdf_nova/core/auth/account_api.dart';
import 'package:pdf_nova/core/auth/auth_service.dart';
import 'package:pdf_nova/core/auth/firebase_setup.dart';
import 'package:pdf_nova/core/config/app_config.dart';
import 'package:pdf_nova/core/design_system/design_system.dart' show PdfNovaPrimaryButton;
import 'package:pdf_nova/core/vault/vault_library.dart';
import 'package:pdf_nova/core/vault/vault_sync.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/decor.dart' show AmbientMotion;
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/account/account_screens.dart';
import 'package:pdf_nova/features/split/split_screen.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';

// ignore: avoid_print
void log(String s) => print('[acct] $s');

String get _emu => 'http://${FirebaseSetup.authEmulator}';

Future<void> settle(WidgetTester t, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 250; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump();
  }
}

Future<void> until(WidgetTester t, bool Function() done, {int seconds = 30}) async {
  for (var i = 0; i < seconds * 4 && !done(); i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await t.pump();
  }
}

Future<void> shot(WidgetTester t, String name) async {
  final view = t.binding.renderViews.first;
  final layer = view.debugLayer! as OffsetLayer;
  final size = view.flutterView.physicalSize;
  await t.runAsync(() async {
    final image = await layer.toImage(Offset.zero & size);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    final dir = await Directory('${(await getTemporaryDirectory()).path}/qa').create(recursive: true);
    await File('${dir.path}/acct_$name.png').writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
}

/// The e-mails the emulator "sent" (verify / reset), newest last.
Future<List<Map<String, dynamic>>> oobCodes(WidgetTester t) async {
  final r = await t.runAsync(() => http.get(Uri.parse('$_emu/emulator/v1/projects/${FirebaseSetup.projectId}/oobCodes')));
  return [for (final c in (jsonDecode(r!.body)['oobCodes'] as List)) (c as Map).cast<String, dynamic>()];
}

/// An unsigned Google ID token: the Auth emulator accepts it, production Firebase never would.
String fakeGoogleIdToken(String sub, String email) {
  String b64(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${b64({'alg': 'none', 'typ': 'JWT'})}.${b64({'sub': sub, 'email': email, 'email_verified': true, 'name': 'Grace Hopper'})}.';
}

/// Second run of this file (after an app restart): only the session-restore check.
const _restoreCheck = bool.fromEnvironment('ACCT_RESTORE_CHECK');

Future<File> _restoreFile() async => File(p.join((await getApplicationSupportDirectory()).path, 'acct_restore_uid.txt'));

/// The library of a simulated second device (a folder).
class _DirLibrary implements VaultLibrary {
  _DirLibrary(this.root);
  final Directory root;
  final docs = <String, LocalDoc>{};
  var _n = 0;
  @override
  Future<List<LocalDoc>> all() async => docs.values.toList();
  @override
  Future<LocalDoc?> byId(String id) async => docs[id];
  @override
  Future<LocalDoc> add(File content, Map<String, Object?> meta) async {
    final id = 'doc${_n++}';
    final f = await content.copy(p.join(root.path, '$id-${meta['n']}'));
    await content.delete();
    return docs[id] = LocalDoc(id: id, path: f.path, name: meta['n'] as String);
  }

  @override
  Future<void> replaceContent(String id, File content) async => content.copy(docs[id]!.path);
  @override
  Future<LocalDoc> applyMeta(String id, Map<String, Object?> meta) async => docs[id] = LocalDoc(id: id, path: docs[id]!.path, name: meta['n'] as String);
  @override
  Future<void> rename(String id, String name) async => docs[id] = LocalDoc(id: id, path: docs[id]!.path, name: name);
  @override
  Future<void> delete(String id) async => docs.remove(id);
  @override
  Future<Directory> tempDir() async => root;
}

/// The second device's own key storage (the app's Keystore alias belongs to the first one).
class _XorWrapper implements KeyWrapper {
  @override
  Future<Uint8List> wrap(Uint8List secret) async => Uint8List.fromList([for (final b in secret) b ^ 0x5a]);
  @override
  Future<Uint8List> unwrap(Uint8List wrapped) async => Uint8List.fromList([for (final b in wrapped) b ^ 0x5a]);
  @override
  Future<void> forget() async {}
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('account flows against the Firebase Auth emulator', skip: _restoreCheck, (t) async {
    await t.runAsync(pdfrxFlutterInitialize);
    // Not about carousels: keep ambient motion (incl. carousel auto-scroll) still so it cannot interfere.
    AmbientMotion.debugForce = false;
    addTearDown(() => AmbientMotion.debugForce = null);
    await t.runAsync(FirebaseSetup.init);
    expect(FirebaseSetup.ready, isTrue, reason: 'pass the PDFNOVA_FIREBASE_* dart-defines');
    expect(FirebaseSetup.usesEmulator, isTrue, reason: 'pass PDFNOVA_FIREBASE_AUTH_EMULATOR (never a real project here)');
    await t.runAsync(() => http.delete(Uri.parse('$_emu/emulator/v1/projects/${FirebaseSetup.projectId}/accounts')));
    await t.runAsync(() => FirebaseAuth.instance.signOut());

    final db = PdfNovaDatabase(NativeDatabase.memory());
    final repo = DocumentRepository(db);
    final pdf = pw.Document()..addPage(pw.Page(build: (_) => pw.Text('Local tool, no account')));
    final doc = (await t.runAsync(() async => repo.saveBytes(await pdf.save(), 'Local.pdf', sourceType: SourceType.imported)))!;
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db), initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, localeCode: 'en')), isPremiumProvider.overrideWithValue(false)],
    );
    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    await settle(t, 2500);
    final router = container.read(routerProvider);
    final auth = container.read(authServiceProvider.notifier);
    AuthState state() => container.read(authServiceProvider);
    expect(state(), isA<AuthSignedOut>());

    // 1. Signed-out sheet from the top-bar profile button.
    router.go('/home');
    await settle(t, 1500);
    await t.tap(find.byTooltip('Your PDF NOVA').first);
    await settle(t, 1200);
    expect(find.byKey(const Key('account-sign-in')), findsOneWidget);
    expect(find.byKey(const Key('account-create')), findsOneWidget);
    expect(find.text('Continue without account'), findsOneWidget);
    await shot(t, '1_signed_out_sheet');

    // 2. Create account (through the screens) → signed in, verification e-mail sent.
    final email = 'ada${DateTime.now().millisecondsSinceEpoch}@example.com';
    const password = 'Correct-horse-9';
    await t.tap(find.byKey(const Key('account-create')));
    await settle(t, 1200);
    expect(find.byType(AccountAuthScreen), findsOneWidget);
    await t.tap(find.byKey(const Key('account-continue-email'))); // the e-mail form opens behind its button
    await settle(t, 800);
    await t.enterText(find.byKey(const Key('account-name')), 'Ada Lovelace');
    await t.enterText(find.byKey(const Key('account-email')), email);
    await t.enterText(find.byKey(const Key('account-password')), password);
    await shot(t, '2_create_form');
    await t.tap(find.byKey(const Key('account-submit')));
    await until(t, () => state() is AuthSignedIn && find.byType(AccountAuthScreen).evaluate().isEmpty);
    if (state() case AuthError(:final kind)) log('CREATE failed: $kind');
    expect(state(), isA<AuthSignedIn>());
    final created = (state() as AuthSignedIn).user;
    log('CREATED uid=${created.uid} email=${created.email} name=${created.displayName} providers=${created.providers}');
    expect(created.email, email);
    expect(created.providers, contains('password'));
    final verify = (await oobCodes(t)).where((c) => c['email'] == email && c['requestType'] == 'VERIFY_EMAIL');
    log('VERIFY_EMAIL codes for $email: ${verify.length}');
    expect(verify, isNotEmpty);

    // 3. Signed-in sheet → Sign out.
    await t.tap(find.byTooltip('Your PDF NOVA').first);
    await settle(t, 1200);
    expect(find.text(email), findsOneWidget);
    expect(find.text('AL'), findsOneWidget);
    for (final k in ['account-subscription', 'account-cloud', 'account-sync', 'account-security', 'account-sign-out']) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
    await shot(t, '3_signed_in_sheet');
    await t.ensureVisible(find.byKey(const Key('account-sign-out')));
    await t.tap(find.byKey(const Key('account-sign-out')));
    await until(t, () => state() is AuthSignedOut);
    expect(state(), isA<AuthSignedOut>());
    expect(FirebaseAuth.instance.currentUser, isNull);
    await settle(t, 600);
    expect(find.byKey(const Key('account-sign-in')), findsOneWidget);
    await t.tap(find.byKey(const Key('account-continue-without')));
    await settle(t, 800);

    // 4. Sign in: wrong password first, then the right one.
    router.push('/account/sign-in');
    await settle(t, 1200);
    await t.tap(find.byKey(const Key('account-continue-email'))); // the e-mail form opens behind its button
    await settle(t, 800);
    await t.enterText(find.byKey(const Key('account-email')), email);
    await t.enterText(find.byKey(const Key('account-password')), 'wrong-password');
    await t.tap(find.byKey(const Key('account-submit')));
    await until(t, () => find.byKey(const Key('account-error')).evaluate().isNotEmpty);
    expect(find.text('Wrong e-mail or password.'), findsOneWidget);
    expect(state(), isA<AuthError>());
    await shot(t, '4_wrong_password');

    // 5. Password reset e-mail from the same screen.
    final resetsBefore = (await oobCodes(t)).where((c) => c['email'] == email && c['requestType'] == 'PASSWORD_RESET').length;
    await t.tap(find.byKey(const Key('account-forgot')));
    await settle(t, 2500);
    final resets = (await oobCodes(t)).where((c) => c['email'] == email && c['requestType'] == 'PASSWORD_RESET').length;
    log('PASSWORD_RESET codes for $email: $resetsBefore -> $resets');
    expect(resets, resetsBefore + 1);
    await shot(t, '5_reset_sent');

    // The error and the reset note push the form down: scroll the lazily built list to the button first.
    await t.scrollUntilVisible(find.byKey(const Key('account-submit')), 150, scrollable: find.byType(Scrollable).first, maxScrolls: 20);
    await t.enterText(find.byKey(const Key('account-password')), password);
    await t.ensureVisible(find.byKey(const Key('account-submit')));
    // The "reset e-mail sent" note sits over the bottom of the screen for a few seconds: let it go first.
    for (var i = 0; i < 40 && find.byType(SnackBar).evaluate().isNotEmpty; i++) {
      await settle(t, 250);
    }
    await t.tap(find.byKey(const Key('account-submit')));
    await until(t, () => state() is AuthSignedIn && find.byType(AccountAuthScreen).evaluate().isEmpty);
    if (state() case AuthError(:final kind)) log('SIGN-IN failed: $kind');
    expect(state(), isA<AuthSignedIn>());
    expect((state() as AuthSignedIn).user.uid, created.uid);
    log('SIGNED_IN again uid=${created.uid}');
    final idToken = await t.runAsync(() => auth.idToken());
    expect(idToken, isNotNull); // never logged
    await t.runAsync(auth.signOut);
    expect(state(), isA<AuthSignedOut>());

    // 6. Google: Firebase credential sign-in with an emulator-only unsigned Google ID token (no account picker).
    final googleErr = await t.runAsync(() => auth.signInWithGoogleIdToken(fakeGoogleIdToken('google-sub-123', 'grace@example.com')));
    await settle(t, 500);
    log('GOOGLE err=$googleErr state=${state().runtimeType} providers=${state() is AuthSignedIn ? (state() as AuthSignedIn).user.providers : '-'}');
    expect(googleErr, isNull);
    expect((state() as AuthSignedIn).user.providers, contains('google.com'));
    expect((state() as AuthSignedIn).user.email, 'grace@example.com');
    await t.tap(find.byTooltip('Your PDF NOVA').first);
    await settle(t, 1200);
    await shot(t, '6_google_signed_in_sheet');
    expect(find.text('grace@example.com'), findsOneWidget);
    Navigator.of(t.element(find.byKey(const Key('account-profile')))).pop();
    await settle(t, 600);
    await t.runAsync(auth.signOut);

    // 7. Microsoft: the app's real path (signInWithProvider → hosted OAuth in a Custom Tab). Opt-in only
    // (--dart-define=ACCT_TRY_MICROSOFT=true): on the emulator it opens Chrome's first-run (Terms) screen, which this
    // test does not accept, so the flow never returns — Microsoft must be verified with a real Firebase project.
    if (const bool.fromEnvironment('ACCT_TRY_MICROSOFT')) {
      final msFuture = auth.signInWithMicrosoft();
      AuthErrorKind? msErr;
      var msDone = false;
      msFuture.then((e) {
        msErr = e;
        msDone = true;
      });
      await until(t, () => msDone, seconds: 60);
      log('MICROSOFT done=$msDone err=$msErr state=${state().runtimeType}');
      if (state() is AuthSignedIn) log('MICROSOFT providers=${(state() as AuthSignedIn).user.providers}');
      await t.runAsync(auth.signOut);
      expect(state(), isA<AuthSignedOut>());
    }

    // 8. A local tool opens and works signed out (no login screen anywhere).
    router.push('/split?doc=${doc.id}');
    await until(t, () => find.byType(SplitScreen).evaluate().isNotEmpty);
    await settle(t, 2000);
    expect(find.byType(SplitScreen), findsOneWidget);
    expect(find.byType(AccountAuthScreen), findsNothing);
    expect(state(), isA<AuthSignedOut>());
    await shot(t, '8_split_signed_out');
    log('LOCAL_TOOL split opened signed out');

    if (AppConfig.aiBaseUrl.isEmpty) {
      log('SKIP 9-13: no PDFNOVA_API_BASE_URL (local Worker) in this run');
      return;
    }

    // 9. Signed in again: the PDF NOVA server (local Worker) verifies the Firebase ID token.
    expect(await t.runAsync(() => auth.signIn(email: email, password: password)), isNull);
    final remote = (await t.runAsync(() => container.read(accountApiProvider).me()))!;
    log('SERVER_ME uid=${remote.uid} pro=${remote.serverPro} status=${remote.entitlementStatus}');
    expect(remote.uid, created.uid);
    expect(remote.serverPro, isFalse, reason: 'no Play purchase verified for this account');

    // 10. Profile: edit the name on the Security screen.
    router.push('/account/security');
    await settle(t, 1500);
    await t.tap(find.byKey(const Key('account-edit-name')));
    await settle(t, 800);
    await t.enterText(find.byKey(const Key('account-name-field')), 'Ada King');
    await t.tap(find.byKey(const Key('account-name-save')));
    await until(t, () => state() is AuthSignedIn && (state() as AuthSignedIn).user.displayName == 'Ada King');
    expect((state() as AuthSignedIn).user.displayName, 'Ada King');
    await t.runAsync(() => FirebaseAuth.instance.currentUser!.reload());
    expect(FirebaseAuth.instance.currentUser!.displayName, 'Ada King', reason: 'stored in Firebase, not only on screen');
    await shot(t, '10_name_edited');
    // Change the password (re-authentication with the current one first).
    const newPassword = 'Battery-staple-7';
    await settle(t, 3000); // the snack bar goes away
    await t.tap(find.byKey(const Key('account-change-password')));
    await settle(t, 800);
    await t.enterText(find.byKey(const Key('account-current-password')), password);
    await t.enterText(find.byKey(const Key('account-new-password')), newPassword);
    await t.tap(find.byKey(const Key('account-change-password-confirm')));
    await until(t, () => find.text('Password changed.').evaluate().isNotEmpty || find.textContaining('Password changed').evaluate().isNotEmpty);
    expect(find.textContaining('Password changed'), findsOneWidget);
    log('PASSWORD changed');

    // 11. Vault Sync on this account, through the real screen (Android Keystore wraps the keys).
    router.push('/vault');
    await settle(t, 2000);
    expect(find.byKey(const Key('vaultSignIn')), findsNothing, reason: 'signed in: set-up is offered');
    await t.tap(find.byKey(const Key('vaultCreate')));
    await until(t, () => find.byKey(const Key('vaultCode')).evaluate().isNotEmpty);
    await settle(t, 1000);
    await t.ensureVisible(find.text('I saved my vault code'));
    await t.tap(find.text('I saved my vault code'));
    await settle(t, 400);
    await t.tap(find.widgetWithText(PdfNovaPrimaryButton, 'Done'));
    final vault = container.read(vaultSyncProvider);
    await until(t, () => vault.status.value.phase == VaultPhase.idle && vault.status.value.lastSync != null, seconds: 90);
    expect(vault.status.value.phase, VaultPhase.idle, reason: '${vault.status.value.error}');
    await settle(t, 1500);
    expect(find.textContaining('1 document ·'), findsOneWidget, reason: 'usage line, singular');
    await shot(t, '11_vault_up_to_date');
    log('VAULT up to date: synced=${vault.status.value.synced}');
    final code = vault.vaultCode!; // never logged

    // A second device of the same account joins with the code and reads the document back.
    final dev2Root = await Directory(p.join((await getApplicationSupportDirectory()).path, 'acct_dev2_${DateTime.now().millisecondsSinceEpoch}')).create(recursive: true);
    final lib2 = _DirLibrary(await Directory(p.join(dev2Root.path, 'lib')).create());
    final accountToken = await t.runAsync(() => auth.idToken());
    final dev2 = VaultSync(
      dir: Directory(p.join(dev2Root.path, 'state')),
      library: lib2,
      wrapper: _XorWrapper(),
      baseUrl: AppConfig.aiBaseUrl,
      accountToken: ({bool force = false}) async => accountToken,
    );
    await t.runAsync(() => dev2.join(code, 'Second device'));
    await t.runAsync(dev2.sync);
    expect(dev2.status.value.phase, VaultPhase.idle, reason: '${dev2.status.value.error}');
    final got = lib2.docs.values.firstWhere((d) => d.name == 'Local.pdf');
    final original = (await t.runAsync(() => File(doc.path).readAsBytes()))!;
    final copy = (await t.runAsync(() => File(got.path).readAsBytes()))!;
    expect(hash.sha256.convert(copy), hash.sha256.convert(original), reason: 'decrypted on device 2, byte for byte');
    final reopened = (await t.runAsync(() => PdfDocument.openFile(got.path)))!;
    final text = await t.runAsync(() => reopened.pages.first.loadText());
    log('VAULT device2 got Local.pdf (${copy.length} bytes) pages=${reopened.pages.length} text="${text?.fullText.trim()}"');
    expect(text?.fullText, contains('Local tool, no account'));
    await t.runAsync(reopened.dispose);

    // 12. Delete the account through the UI: re-auth with the password, server rows, Firebase user, local vault keys.
    router.go('/home');
    await settle(t, 800);
    router.push('/account/security');
    await settle(t, 1500);
    await t.tap(find.byKey(const Key('account-delete')));
    await settle(t, 1000);
    expect(find.textContaining('Your documents stay on this device'), findsOneWidget);
    await shot(t, '12_delete_confirm');
    await t.enterText(find.byKey(const Key('account-delete-password')), newPassword);
    await t.tap(find.byKey(const Key('account-delete-confirm')));
    await until(t, () => state() is AuthSignedOut, seconds: 40);
    expect(state(), isA<AuthSignedOut>());
    log('DELETED uid=${created.uid}');
    expect(vault.configured, isFalse, reason: 'the vault keys and session left this device');
    expect(await t.runAsync(() => File(doc.path).exists()), isTrue, reason: 'documents are never deleted');
    // The Firebase user is gone: its password no longer signs in.
    expect(await t.runAsync(() => auth.signIn(email: email, password: newPassword)), AuthErrorKind.wrongPassword);
    // The server rows are gone: the other device of the account is removed from the (deleted) vault.
    await t.runAsync(() async => lib2.add(await File(p.join(dev2Root.path, 'n.pdf')).writeAsBytes(original), {'n': 'New.pdf'}));
    await t.runAsync(dev2.sync);
    log('DEVICE2 after deletion: ${dev2.status.value.phase}');
    expect(dev2.status.value.phase, VaultPhase.removed);
    expect(lib2.docs.length, 2, reason: 'device 2 keeps its files too');
    dev2.dispose();

    // 13. Leave an account signed in for the restart check (second run, ACCT_RESTORE_CHECK=true).
    final restoreEmail = 'restore${DateTime.now().millisecondsSinceEpoch}@example.com';
    expect(await t.runAsync(() => auth.createAccount(email: restoreEmail, password: password, displayName: 'Restore Me')), isNull);
    final uid = (state() as AuthSignedIn).user.uid;
    await t.runAsync(() async => (await _restoreFile()).writeAsString(uid));
    log('RESTORE_PREPARED uid=$uid (signed in; restart the app and run with ACCT_RESTORE_CHECK=true)');
  });

  testWidgets('session restore after an app restart (secure: Firebase refresh token in app-private storage)', skip: !_restoreCheck, (t) async {
    await t.runAsync(pdfrxFlutterInitialize);
    AmbientMotion.debugForce = false;
    addTearDown(() => AmbientMotion.debugForce = null);
    final f = (await t.runAsync(_restoreFile))!;
    expect(await t.runAsync(f.exists), isTrue, reason: 'run the main test first: it leaves an account signed in');
    final uid = (await t.runAsync(f.readAsString))!;
    await t.runAsync(FirebaseSetup.init);
    expect(FirebaseSetup.usesEmulator, isTrue);
    final db = PdfNovaDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db), initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, localeCode: 'en')), isPremiumProvider.overrideWithValue(false)],
    );
    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    AuthState state() => container.read(authServiceProvider);
    await until(t, () => state() is AuthSignedIn, seconds: 20);
    expect(state(), isA<AuthSignedIn>(), reason: 'the session survived the restart');
    expect((state() as AuthSignedIn).user.uid, uid);
    log('RESTORED uid=$uid name=${(state() as AuthSignedIn).user.displayName}');
    final router = container.read(routerProvider);
    router.go('/home');
    await settle(t, 1500);
    await t.tap(find.byTooltip('Your PDF NOVA').first);
    await settle(t, 1200);
    expect(find.text('Restore Me'), findsOneWidget);
    await shot(t, '14_restored_sheet');
    // The restored session is usable: a fresh ID token, accepted by the server.
    if (AppConfig.aiBaseUrl.isNotEmpty) {
      final me = (await t.runAsync(() => container.read(accountApiProvider).me()))!;
      expect(me.uid, uid);
      log('RESTORED server uid=${me.uid}');
    }
    final auth = container.read(authServiceProvider.notifier);
    await t.runAsync(auth.signOut);
    expect(state(), isA<AuthSignedOut>());
    await t.runAsync(f.delete);
  });
}
