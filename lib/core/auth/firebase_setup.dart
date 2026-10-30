import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'app_check.dart';

/// Firebase (Authentication + App Check, app_check.dart) is configured purely from --dart-define values,
/// so no google-services.json ships and nothing breaks when they are absent:
/// the account UI then shows "Configuration required" and local tools are unaffected.
abstract final class FirebaseSetup {
  static const apiKey = String.fromEnvironment('PDFNOVA_FIREBASE_API_KEY');
  static const appId = String.fromEnvironment('PDFNOVA_FIREBASE_APP_ID');
  static const projectId = String.fromEnvironment('PDFNOVA_FIREBASE_PROJECT_ID');
  static const senderId = String.fromEnvironment('PDFNOVA_FIREBASE_SENDER_ID');
  /// Set only once Microsoft is enabled in Firebase > Authentication (an Entra app whose secret lives in the Firebase
  /// console, never in the APK). Off = the button says "Configuration required".
  static const microsoftSignIn = bool.fromEnvironment('PDFNOVA_MICROSOFT_SIGNIN');
  /// Meta app id + client token (public identifiers, also put in the Android manifest by the build; the App SECRET lives
  /// only in the Firebase console). Either missing = the Facebook button says "Configuration required".
  static const facebookAppId = String.fromEnvironment('PDFNOVA_FACEBOOK_APP_ID');
  static const facebookClientToken = String.fromEnvironment('PDFNOVA_FACEBOOK_CLIENT_TOKEN');
  static bool get facebookConfigured => facebookAppId.isNotEmpty && facebookClientToken.isNotEmpty;

  /// host:port of a local Firebase Auth emulator; honoured by debug/profile builds only.
  static const authEmulator = String.fromEnvironment('PDFNOVA_FIREBASE_AUTH_EMULATOR');

  static bool get configured => apiKey.isNotEmpty && appId.isNotEmpty && projectId.isNotEmpty && senderId.isNotEmpty;

  /// True once [init] connected Firebase. False = "Configuration required".
  static bool get ready => _ready;
  static bool _ready = false;
  @visibleForTesting
  static set debugReady(bool v) => _ready = v;

  /// True when this build talks to the Auth emulator (tests / QA only).
  static bool get usesEmulator => _ready && authEmulator.isNotEmpty && !kReleaseMode;

  /// Never throws; a failure leaves [ready] false.
  static Future<void> init() async {
    if (!configured || _ready) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(apiKey: apiKey, appId: appId, projectId: projectId, messagingSenderId: senderId, authDomain: '$projectId.firebaseapp.com'),
        );
      }
      await AppCheck.activate();
      if (authEmulator.isNotEmpty && !kReleaseMode) {
        final i = authEmulator.lastIndexOf(':');
        // The host as given: 10.0.2.2 on the Android emulator, 127.0.0.1 with `adb reverse` on a phone. FlutterFire's
        // default mapping turned 127.0.0.1 into 10.0.2.2, which a real phone can't reach (sign-up timed out).
        await FirebaseAuth.instance.useAuthEmulator(authEmulator.substring(0, i), int.parse(authEmulator.substring(i + 1)), automaticHostMapping: false);
      }
      _ready = true;
    } catch (e) {
      debugPrint('Firebase init failed: ${e.runtimeType}');
    }
  }
}
