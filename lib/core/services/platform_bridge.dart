import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Android "Open with / Share to PDF NOVA" and device storage stats (MainActivity.kt).
class PlatformBridge {
  PlatformBridge._() {
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'fileOpened' && call.arguments is String) _incoming.add(call.arguments as String);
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

  /// The installed build as Android reports it (versionName, versionCode); null off Android.
  Future<({String name, int code})?> appVersion() async {
    if (!_android) return null;
    try {
      final m = await _ch.invokeMapMethod<String, Object>('appVersion');
      if (m == null) return null;
      return (name: '${m['name'] ?? ''}', code: (m['code'] as num?)?.toInt() ?? 0);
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
