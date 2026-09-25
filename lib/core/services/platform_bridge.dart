import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';

/// Android "Open with / Share to Paperly" and device storage stats (MainActivity.kt).
class PlatformBridge {
  PlatformBridge._() {
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'fileOpened' && call.arguments is String) _incoming.add(call.arguments as String);
    });
  }
  static final instance = PlatformBridge._();

  static const _ch = MethodChannel('paperly/intent');
  final _incoming = StreamController<String>.broadcast();

  /// Paths of files handed to Paperly while running (already copied into app cache by the native side).
  Stream<String> get incomingFiles => _incoming.stream;

  Future<String?> consumeInitialFile() async {
    if (!Platform.isAndroid) return null;
    try {
      return await _ch.invokeMethod<String>('consumeInitialFile');
    } on PlatformException {
      return null;
    }
  }

  Future<({int free, int total})?> storageInfo() async {
    if (!Platform.isAndroid) return null;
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
    if (!Platform.isAndroid) return 0;
    try {
      return _sdk ??= await _ch.invokeMethod<int>('sdkInt') ?? 0;
    } on PlatformException {
      return 0;
    }
  }

  /// Copies [path] into the user-visible storage: [dir] under Documents (Android 10+, MediaStore), or under the
  /// picked folder [tree]. Returns where it went as shown in file managers, e.g. "Documents/Paperly/PDF/a.pdf".
  Future<String?> publish(String path, String name, String mime, {required String dir, String? tree}) async {
    if (!Platform.isAndroid) return null;
    try {
      return await _ch.invokeMethod<String>('publish', {'path': path, 'name': name, 'mime': mime, 'dir': dir, 'tree': tree});
    } on PlatformException {
      return null;
    }
  }

  /// System folder picker. The permission is persisted, so the folder stays writable. Null when cancelled.
  Future<({String uri, String label})?> pickFolder() async {
    if (!Platform.isAndroid) return null;
    try {
      final m = await _ch.invokeMapMethod<String, String>('pickFolder');
      return m == null ? null : (uri: m['uri']!, label: m['label']!);
    } on PlatformException {
      return null;
    }
  }

  /// Whether a picked folder is still writable (the user can revoke it, or delete the folder).
  Future<bool> folderAccess(String tree) async {
    if (!Platform.isAndroid) return false;
    try {
      return await _ch.invokeMethod<bool>('folderAccess', {'tree': tree}) ?? false;
    } on PlatformException {
      return false;
    }
  }

  /// Moves the files Paperly saved under Documents/[from] to Documents/[to]. Returns how many moved.
  Future<int> migrateFolder(String from, String to) async {
    if (!Platform.isAndroid) return 0;
    try {
      return await _ch.invokeMethod<int>('migrateFolder', {'from': from, 'to': to}) ?? 0;
    } on PlatformException {
      return 0;
    }
  }
}
