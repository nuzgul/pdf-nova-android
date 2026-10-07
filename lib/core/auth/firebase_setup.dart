import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase (Authentication only) is configured purely from --dart-define values,
/// so no google-services.json ships and nothing breaks when they are absent:
/// the account UI then shows "Configuration required" and local tools are unaffected.
abstract final class FirebaseSetup {
  static const apiKey = String.fromEnvironment('PDFNOVA_FIREBASE_API_KEY');
  static const appId = String.fromEnvironment('PDFNOVA_FIREBASE_APP_ID');
  static const projectId = String.fromEnvironment('PDFNOVA_FIREBASE_PROJECT_ID');
  static const senderId = String.fromEnvironment('PDFNOVA_FIREBASE_SENDER_ID');
  /// Set only once the provider is enabled in Firebase > Authentication (Microsoft needs an Entra app, Facebook a Meta
  /// app; their secrets live in the Firebase console, never in the APK). Off = no button, never a button that can't work.
  static const microsoftSignIn = bool.fromEnvironment('PDFNOVA_MICROSOFT_SIGNIN');
  static const facebookSignIn = bool.fromEnvironment('PDFNOVA_FACEBOOK_SIGNIN');

  /// host:port of a local Firebase Auth emulator; honoured by debug/profile builds only.
  static const authEmulator = String.fromEnvironment('PDFNOVA_FIREBASE_AUTH_EMULATOR');

  static bool get configured => apiKey.isNotEmpty && appId.isNotEmpty && projectId.isNotEmpty && senderId.isNotEmpty;

  /// True once [init] connected Firebase. False = "Configuration required".
  static bool get ready => _ready;
  static bool _ready = false;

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
      if (authEmulator.isNotEmpty && !kReleaseMode) {
        final i = authEmulator.lastIndexOf(':');
        await FirebaseAuth.instance.useAuthEmulator(authEmulator.substring(0, i), int.parse(authEmulator.substring(i + 1)));
      }
      _ready = true;
    } catch (e) {
      debugPrint('Firebase init failed: ${e.runtimeType}');
    }
  }
}
