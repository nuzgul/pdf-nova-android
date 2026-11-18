import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../l10n/generated/app_localizations.dart';

/// Android "Open with / Share to PDF NOVA", the quick-actions notification and device storage stats (MainActivity.kt,
/// QuickActions.kt).
class PlatformBridge {
  PlatformBridge._() {
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'fileOpened' && call.arguments is String) _incoming.add(call.arguments as String);
      if (call.method == 'toolOpened' && quickActionTools.contains(call.arguments)) _quickActions.add(call.arguments as String);
    });
  }
  static final instance = PlatformBridge._();

  /// Tests: act as on Android, so calls reach a mocked 'pdfnova/intent' channel.
  @visibleForTesting
  static bool? debugAndroid;
  static bool get _android => debugAndroid ?? Platform.isAndroid;

  static const _ch = MethodChannel('pdfnova/intent');
  final _incoming = StreamController<String>.broadcast();

  /// Paths of files handed to PDF NOVA while running (already copied into app cache by the native side).
  Stream<String> get incomingFiles => _incoming.stream;

  /// Tools the quick-actions notification opens: Scan, Edit PDF, Sign PDF, Ask AI (QuickActions.kt allows the same ids).
  static const quickActionTools = ['scan', 'edit_text', 'sign', 'ask_pdf'];
  final _quickActions = StreamController<String>.broadcast();

  /// Quick-actions notification taps while PDF NOVA runs: the id of the tool to open.
  Stream<String> get quickActionTaps => _quickActions.stream;

  /// The quick action that started PDF NOVA (once), or null.
  Future<String?> consumeQuickAction() async {
    if (!_android) return null;
    try {
      final tool = await _ch.invokeMethod<String>('consumeQuickAction');
      return quickActionTools.contains(tool) ? tool : null;
    } on PlatformException {
      return null;
    }
  }

  /// Shows the quick-actions notification with [l]'s labels, or removes it (null). Android keeps the labels so the
  /// notification comes back after a reboot while it is on.
  Future<void> setQuickActions(AppLocalizations? l) async {
    if (!_android) return;
    final labels = l == null
        ? null
        : {'title': l.appName, 'channel': l.homeQuickActions, 'close': l.commonClose, 'scan': l.qaScan, 'edit_text': l.qaEdit, 'sign': l.qaSign, 'ask_pdf': l.viewerAskAi};
    try {
      await _ch.invokeMethod<void>('quickActions', labels);
    } on Exception {
      // no handler (tests, older host): nothing to show or remove
    }
  }

  /// Copies a secret (the vault code) marked sensitive, so Android 13+ doesn't show it in the copy preview; plain
  /// clipboard elsewhere.
  Future<void> copySensitive(String text) async {
    if (_android) {
      try {
        return await _ch.invokeMethod<void>('copySensitive', text);
      } on Exception {
        // no handler (tests, older host): plain copy below
      }
    }
    await Clipboard.setData(ClipboardData(text: text));
  }

  /// Business card → the contacts app's "new contact" form, filled in from [contact] (ContactCard.toContactFields);
  /// the user reviews and saves it there, so no contacts permission is needed. False: no contacts app answered.
  Future<bool> addContact(Map<String, Object> contact) async {
    if (!_android) return false;
    try {
      return await _ch.invokeMethod<bool>('addContact', contact) ?? false;
    } on Exception {
      return false;
    }
  }

  /// App lock on: Android 13+ keeps PDF NOVA's snapshot out of the recent-apps screen (the lock gate's own cover may
  /// be drawn after the system took it); off: the normal snapshot again.
  Future<void> hideInRecents(bool on) async {
    if (!_android) return;
    try {
      await _ch.invokeMethod<void>('hideInRecents', on);
    } on Exception {
      // no handler (tests, older host)
    }
  }

  /// Whether PDF NOVA may post notifications right now, without asking (Android 13+ permission, or blocked in the system
  /// settings). True off Android: nothing to block.
  Future<bool> notificationsAllowed() async {
    if (!_android) return true;
    try {
      return (await Permission.notification.status).isGranted;
    } on Exception {
      return false;
    }
  }

  /// Android 13+ asks for the notification permission (once after onboarding for the default-on quick actions, and
  /// when the user turns them on again); older versions answer whether notifications are allowed. True when PDF NOVA may
  /// post them.
  Future<bool> requestNotifications() async {
    if (!_android) return false;
    try {
      return (await Permission.notification.request()).isGranted;
    } on Exception {
      return false;
    }
  }

  Future<String?> consumeInitialFile() async {
    if (!_android) return null;
    try {
      return await _ch.invokeMethod<String>('consumeInitialFile');
    } on PlatformException {
      return null;
    }
  }

  /// Android 12+ draws its splash before Flutter runs: give it the in-app theme (0 system, 1 light, 2 dark).
  Future<void> setSplashNightMode(int mode) async {
    if (!_android) return;
    try {
      await _ch.invokeMethod<void>('splashNightMode', mode);
    } on Exception {
      // no handler (tests, older host): the splash keeps following the system theme
    }
  }

  Future<({int free, int total})?> storageInfo() async {
    if (!_android) return null;
    try {
      final m = await _ch.invokeMapMethod<String, int>('storageInfo');
      if (m == null) return null;
      return (free: m['free'] ?? 0, total: m['total'] ?? 0);
    } on PlatformException {
      return null;
    }
  }

  int? _sdk;

  /// Android API level (0 elsewhere).
  Future<int> sdkInt() async {
    if (!_android) return 0;
    try {
      return _sdk ??= await _ch.invokeMethod<int>('sdkInt') ?? 0;
    } on PlatformException {
      return 0;
    }
  }

  /// The installed build as Android reports it (versionName, versionCode) and the device model; null off Android.
  Future<({String name, int code, String device})?> appVersion() async {
    if (!_android) return null;
    try {
      final m = await _ch.invokeMapMethod<String, Object>('appVersion');
      if (m == null) return null;
      return (name: '${m['name'] ?? ''}', code: (m['code'] as num?)?.toInt() ?? 0, device: '${m['device'] ?? ''}');
    } on PlatformException {
      return null;
    }
  }

  /// Copies [path] into the user-visible storage: [dir] under Documents (Android 10+, MediaStore), or under the
  /// picked folder [tree]. Returns where it went as shown in file managers, e.g. "Documents/PDF NOVA/PDF/a.pdf".
  Future<String?> publish(String path, String name, String mime, {required String dir, String? tree}) async {
    if (!_android) return null;
    try {
      return await _ch.invokeMethod<String>('publish', {'path': path, 'name': name, 'mime': mime, 'dir': dir, 'tree': tree});
    } on PlatformException {
      return null;
    }
  }

  /// System folder picker. The permission is persisted, so the folder stays writable. Null when cancelled.
  Future<({String uri, String label})?> pickFolder() async {
    if (!_android) return null;
    try {
      final m = await _ch.invokeMapMethod<String, String>('pickFolder');
      return m == null ? null : (uri: m['uri']!, label: m['label']!);
    } on PlatformException {
      return null;
    }
  }

  /// System "Save as" for [path]: Android streams the copy from the file (never whole in memory). The new document's
  /// uri, or null when the user cancelled; throws [PlatformException] when the copy failed. Off Android: unsupported.
  Future<String?> saveAs(String path, String name, String mime) {
    if (!_android) throw UnsupportedError('saveAs');
    return _ch.invokeMethod<String>('saveAs', {'path': path, 'name': name, 'mime': mime});
  }

  /// Whether a picked folder is still writable (the user can revoke it, or delete the folder).
  Future<bool> folderAccess(String tree) async {
    if (!_android) return false;
    try {
      return await _ch.invokeMethod<bool>('folderAccess', {'tree': tree}) ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Opens the system file manager on a folder PDF NOVA saved to: [shown] ("Documents/PDF NOVA/PDF"), or [dir] inside
  /// the picked folder [tree]. False when no file manager on the phone can open a folder.
  Future<bool> revealFolder({required String shown, required String dir, String? tree}) async {
    if (!_android) return false;
    try {
      return await _ch.invokeMethod<bool>('reveal', {'shown': shown, 'dir': dir, 'tree': tree}) ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Moves the files PDF NOVA saved under Documents/[from] to Documents/[to]. Returns how many moved.
  Future<int> migrateFolder(String from, String to) async {
    if (!_android) return 0;
    try {
      return await _ch.invokeMethod<int>('migrateFolder', {'from': from, 'to': to}) ?? 0;
    } on PlatformException {
      return 0;
    }
  }
}
