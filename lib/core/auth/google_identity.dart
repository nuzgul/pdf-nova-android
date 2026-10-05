import 'package:google_sign_in/google_sign_in.dart';

/// The one place that initialises Google Sign-In (google_sign_in 7: [GoogleSignIn.initialize] may run only once per
/// process). Shared by the optional PDF NOVA account (Firebase "Sign in with Google") and Google Drive.
///
/// [serverClientId] is the OAuth **Web** client ID of the Google Cloud / Firebase project (public, not a secret): on
/// Android Credential Manager needs it to issue an ID token for Firebase. The Android OAuth clients themselves are matched
/// by package name + signing SHA-1, nothing to pass. Empty → Google sign-in is "Configuration required".
class GoogleIdentity {
  GoogleIdentity._();
  static final instance = GoogleIdentity._();

  static const serverClientId = String.fromEnvironment('PDFNOVA_GOOGLE_SERVER_CLIENT_ID');
  static bool get configured => serverClientId.isNotEmpty;

  Future<void>? _init;

  /// Initialises Google Sign-In once; later calls return the same future.
  Future<void> ensureInitialized() => _init ??= GoogleSignIn.instance.initialize(serverClientId: configured ? serverClientId : null);

  GoogleSignIn get signIn => GoogleSignIn.instance;
}
