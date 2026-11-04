import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:http/http.dart' as http;

/// Firebase App Check: lets the PDF NOVA Worker tell a genuine install from a script (header `X-Firebase-AppCheck`,
/// checked by backend/worker/src/app_check.ts). The Play build attests with Play Integrity; QA and debug builds use
/// the debug provider, whose token must be listed in Firebase > App Check > Apps > ⋮ > Manage debug tokens.
abstract final class AppCheck {
  /// QA / debug builds: a fixed debug token (a UUID registered in the console) so reinstalls keep working. Empty = the
  /// SDK makes one per install and prints it to logcat ("Enter this debug secret into the allow list…").
  static const debugToken = String.fromEnvironment('PDFNOVA_APPCHECK_DEBUG_TOKEN');

  static bool _active = false;

  /// Called once Firebase is initialized (FirebaseSetup.init). Never throws.
  static Future<void> activate() async {
    try {
      final debug = appFlavor == 'qa' || !kReleaseMode;
      await FirebaseAppCheck.instance.activate(
        providerAndroid: debug ? AndroidDebugProvider(debugToken: debugToken.isEmpty ? null : debugToken) : const AndroidPlayIntegrityProvider(),
      );
      _active = true;
    } catch (e) {
      debugPrint('App Check activation failed: ${e.runtimeType}');
    }
  }

  /// The cached token (the SDK refreshes it), or null when there is none: no Firebase in this build, no Play services,
  /// offline, attestation refused. The request then goes without it and the Worker decides.
  static Future<String?> token() async {
    if (!_active) return null;
    try {
      return await FirebaseAppCheck.instance.getToken().timeout(const Duration(seconds: 5));
    } catch (_) {
      return null;
    }
  }
}

/// The http client of every PDF NOVA Worker call: adds the App Check token when there is one.
class WorkerClient extends http.BaseClient {
  WorkerClient({http.Client? inner, this.token = AppCheck.token}) : _inner = inner ?? http.Client();
  final http.Client _inner;
  final Future<String?> Function() token;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final t = await token();
    if (t != null && t.isNotEmpty) request.headers['X-Firebase-AppCheck'] = t;
    return _inner.send(request);
  }

  @override
  void close() => _inner.close();
}
