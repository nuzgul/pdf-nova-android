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
}
