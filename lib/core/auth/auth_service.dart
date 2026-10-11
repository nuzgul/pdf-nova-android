import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart' hide GoogleIdentity;
import 'package:http/http.dart' as http;

import 'account_api.dart';
import 'firebase_setup.dart';
import 'google_identity.dart';

/// The signed-in PDF NOVA account (Firebase Authentication user).
@immutable
class AccountUser {
  const AccountUser({required this.uid, this.email, this.displayName, this.emailVerified = false, this.providers = const []});

  factory AccountUser.fromFirebase(User u) =>
      AccountUser(uid: u.uid, email: u.email, displayName: u.displayName, emailVerified: u.emailVerified, providers: [for (final p in u.providerData) p.providerId]);

  final String uid;
  final String? email;
  final String? displayName;
  final bool emailVerified;

  /// Firebase provider ids: "password", "google.com", "facebook.com", "microsoft.com", "apple.com".
  final List<String> providers;

  bool get hasPassword => providers.contains('password');

  /// Up to two letters for the avatar: from the name, else the e-mail.
  String get initials {
    final src = (displayName?.trim().isNotEmpty ?? false) ? displayName!.trim() : (email ?? '?');
    final words = src.split(RegExp(r'[\s._@-]+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    if (words.length == 1 || src == email) return words.first.characters.first.toUpperCase();
    return (words[0].characters.first + words[1].characters.first).toUpperCase();
  }
}

enum AuthErrorKind { wrongPassword, emailInUse, weakPassword, invalidEmail, network, cancelled, expired, notEnabled, differentProvider, tooManyRequests, configurationRequired, unknown }

sealed class AuthState {
  const AuthState();
}

class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

class AuthSigningIn extends AuthState {
  const AuthSigningIn();
}

class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.user);
  final AccountUser user;
}

/// Firebase is not configured in this build (missing dart-defines) or failed to start.
class AuthConfigurationRequired extends AuthState {
  const AuthConfigurationRequired();
}

/// The last sign-in / sign-up attempt failed; the user is signed out.
class AuthError extends AuthState {
  const AuthError(this.kind);
  final AuthErrorKind kind;
}

AuthErrorKind authErrorKindOf(Object e) {
  // The PDF NOVA server (account data deletion) or the network on the way to it.
  if (e is SocketException || e is TimeoutException || e is http.ClientException || e is HandshakeException) return AuthErrorKind.network;
  if (e is AccountApiException) {
    if (e.code == 'recent_login_required' || e.status == 401) return AuthErrorKind.expired;
    return e.status == 0 || e.status >= 500 ? AuthErrorKind.network : AuthErrorKind.unknown;
  }
  if (e is GoogleSignInException) {
    return switch (e.code) {
      GoogleSignInExceptionCode.canceled || GoogleSignInExceptionCode.interrupted => AuthErrorKind.cancelled,
      GoogleSignInExceptionCode.clientConfigurationError || GoogleSignInExceptionCode.providerConfigurationError => AuthErrorKind.configurationRequired,
      _ => AuthErrorKind.unknown,
    };
  }
  if (e is FirebaseAuthException) {
    return switch (e.code) {
      'wrong-password' || 'invalid-credential' || 'invalid-login-credentials' || 'user-not-found' => AuthErrorKind.wrongPassword,
      'email-already-in-use' || 'credential-already-in-use' => AuthErrorKind.emailInUse,
      'weak-password' => AuthErrorKind.weakPassword,
      'invalid-email' || 'missing-email' => AuthErrorKind.invalidEmail,
      'network-request-failed' => AuthErrorKind.network,
      'web-context-canceled' || 'web-context-cancelled' || 'canceled' || 'cancelled' || 'popup-closed-by-user' => AuthErrorKind.cancelled,
      'requires-recent-login' || 'user-token-expired' || 'invalid-user-token' || 'expired-action-code' => AuthErrorKind.expired,
      'operation-not-allowed' || 'admin-restricted-operation' => AuthErrorKind.notEnabled,
      'account-exists-with-different-credential' => AuthErrorKind.differentProvider,
      'too-many-requests' => AuthErrorKind.tooManyRequests,
      'invalid-api-key' || 'app-not-authorized' || 'unauthorized-domain' => AuthErrorKind.configurationRequired,
      _ => AuthErrorKind.unknown,
    };
  }
  return AuthErrorKind.unknown;
}

/// Optional PDF NOVA account. Every action returns null on success or the
/// [AuthErrorKind] that stopped it; nothing here ever stores a password —
/// the Firebase SDK keeps its own refresh token in app-private storage.
class AuthService extends Notifier<AuthState> with WidgetsBindingObserver {
  StreamSubscription<User?>? _sub;
  bool _leaving = false; // our own sign-out / delete (vs. the session ending by itself)

  /// The Firebase Auth instance (tests pass a fake).
  @visibleForTesting
  FirebaseAuth get firebaseAuth => FirebaseAuth.instance;
  FirebaseAuth get _auth => firebaseAuth;

  /// The Facebook Android SDK login (tests pass a fake). Firebase refuses `facebook.com` in its own browser flow on
  /// Android (Facebook TOS), so the SDK gets the access token and Firebase signs in with it.
  @visibleForTesting
  FacebookAuth get facebookAuth => FacebookAuth.instance;

  /// Whether a provider's flow can run in this build; the buttons are always shown, an unavailable one says
  /// "Configuration required" (docs/round9/OWNER_CLOUD_AUTH.md).
  bool get googleAvailable => FirebaseSetup.ready && GoogleIdentity.configured;
  bool get facebookAvailable => FirebaseSetup.ready && FirebaseSetup.facebookConfigured;
  bool get microsoftAvailable => FirebaseSetup.ready && FirebaseSetup.microsoftSignIn;

  @override
  AuthState build() {
    if (!FirebaseSetup.ready) return const AuthConfigurationRequired();
    // The verification link is opened in a browser while the app is away: back in the app → re-read the user.
    WidgetsBinding.instance.addObserver(this);
    ref.onDispose(() => WidgetsBinding.instance.removeObserver(this));
    _sub = _auth.userChanges().listen((u) {
      if (u != null) {
        state = AuthSignedIn(AccountUser.fromFirebase(u));
      } else if (state is AuthSignedIn) {
        // Ended without the user asking (refresh token revoked or expired, account disabled): say so.
        state = _leaving ? const AuthSignedOut() : const AuthError(AuthErrorKind.expired);
      }
    });
    ref.onDispose(() => _sub?.cancel());
    final u = _auth.currentUser;
    if (u == null) return const AuthSignedOut();
    final account = AccountUser.fromFirebase(u);
    // The kept session may predate the click on the link (verified while the app was closed).
    if (account.hasPassword && !account.emailVerified) unawaited(refreshVerification());
    return AuthSignedIn(account);
  }

  AccountUser? get user => switch (state) {
    AuthSignedIn(:final user) => user,
    _ => null,
  };

  /// Resumed with an unverified e-mail account: reload it, so Verified shows at once (no sign-out / sign-in).
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    final u = user;
    if (s == AppLifecycleState.resumed && u != null && u.hasPassword && !u.emailVerified) unawaited(refreshVerification());
  }

  /// Fresh Firebase ID token for the PDF NOVA backend (the SDK refreshes it when it is about to expire).
  Future<String?> idToken({bool forceRefresh = false}) async => FirebaseSetup.ready ? _auth.currentUser?.getIdToken(forceRefresh) : null;

  /// Runs a sign-in style action: signingIn → signedIn, or → error(kind) while signed out.
  Future<AuthErrorKind?> _signIn(Future<void> Function() op) async {
    if (!FirebaseSetup.ready) return AuthErrorKind.configurationRequired;
    state = const AuthSigningIn();
    try {
      await op();
      await _linkPending();
      _publishCurrent();
      return null;
    } catch (e) {
      // Same e-mail already on an account with another method: keep the new credential and link it once the user has
      // proved the account is theirs by signing in with that method (never merged on an e-mail string alone).
      if (e is FirebaseAuthException && e.code == 'account-exists-with-different-credential' && e.credential != null && e.email != null) {
        _pendingLink = (credential: e.credential!, email: e.email!.toLowerCase());
      }
      final kind = authErrorKindOf(e);
      final u = _auth.currentUser;
      state = u != null ? AuthSignedIn(AccountUser.fromFirebase(u)) : AuthError(kind);
      return kind;
    }
  }

  /// Runs an action on the signed-in account; failures leave the state alone.
  Future<AuthErrorKind?> _act(Future<void> Function() op) async {
    if (!FirebaseSetup.ready) return AuthErrorKind.configurationRequired;
    try {
      await op();
      return null;
    } catch (e) {
      return authErrorKindOf(e);
    }
  }

  Future<AuthErrorKind?> _leave(Future<void> Function() op) async {
    _leaving = true;
    try {
      return await _act(op);
    } finally {
      _leaving = false;
    }
  }

  void _publishCurrent() {
    final u = _auth.currentUser;
    state = u == null ? const AuthSignedOut() : AuthSignedIn(AccountUser.fromFirebase(u));
  }

  /// Back to plain signed-out after the user dismissed an error.
  void clearError() {
    if (state is AuthError) state = const AuthSignedOut();
  }

  Future<AuthErrorKind?> createAccount({required String email, required String password, String? displayName}) => _signIn(() async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
    final u = cred.user!;
    if (displayName != null && displayName.trim().isNotEmpty) await u.updateDisplayName(displayName.trim());
    await u.sendEmailVerification();
    _lastVerificationMail = DateTime.now();
    await u.reload();
  });

  Future<AuthErrorKind?> signIn({required String email, required String password}) => _signIn(() => _auth.signInWithEmailAndPassword(email: email.trim(), password: password));

  Future<AuthErrorKind?> sendPasswordReset(String email) => _act(() => _auth.sendPasswordResetEmail(email: email.trim()));

  DateTime? _lastVerificationMail;

  /// Seconds before another verification e-mail may be sent (0 = now): one e-mail per minute.
  int get resendVerificationWait {
    final last = _lastVerificationMail;
    if (last == null) return 0;
    final left = 60 - DateTime.now().difference(last).inSeconds;
    return left > 0 ? left : 0;
  }

  Future<AuthErrorKind?> resendVerification() => _act(() async {
    await _auth.currentUser?.sendEmailVerification();
    _lastVerificationMail = DateTime.now();
  });

  /// The verification link is opened in a browser, outside the app: re-read the user from Firebase and, once the
  /// address is verified, force a new ID token so the server sees email_verified too. No sign-out needed. Returns
  /// the new state; offline keeps the current one (the next resume tries again).
  Future<bool> refreshVerification() async {
    final u = _auth.currentUser;
    if (u == null) return false;
    try {
      await u.reload();
      final fresh = _auth.currentUser;
      if (fresh != null && fresh.emailVerified) await fresh.getIdToken(true);
    } catch (_) {
      return false;
    }
    _publishCurrent();
    return _auth.currentUser?.emailVerified ?? false;
  }

  /// Profile: the name shown on the account (and on the avatar initials).
  Future<AuthErrorKind?> updateDisplayName(String name) => _act(() async {
    final u = _auth.currentUser!;
    await u.updateDisplayName(name.trim().isEmpty ? null : name.trim());
    await u.reload();
    _publishCurrent();
  });

  Future<AuthErrorKind?> signInWithGoogle() => _signIn(() async => _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: await _googleIdToken())));

  /// Google sign-in from an already obtained Google ID token (the account picker
  /// result; also how tests drive the Auth emulator, which accepts unsigned tokens).
  Future<AuthErrorKind?> signInWithGoogleIdToken(String idToken) => _signIn(() => _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken)));

  /// Microsoft through Firebase's hosted OAuth flow (Custom Tab); the Azure client
  /// secret lives only in the Firebase console.
  Future<AuthErrorKind?> signInWithMicrosoft() => _signIn(() => _auth.signInWithProvider(_microsoft()));

  /// Facebook through the Facebook Android SDK (public_profile + email only), then Firebase with that access token;
  /// the Meta App secret lives only in the Firebase console.
  Future<AuthErrorKind?> signInWithFacebook() => _signIn(() async => _auth.signInWithCredential(FacebookAuthProvider.credential(await _facebookToken())));

  Future<String> _facebookToken() async {
    final r = await facebookAuth.login(permissions: const ['public_profile', 'email']);
    final token = r.accessToken?.tokenString;
    if (r.status == LoginStatus.success && token != null) return token;
    // Closed / backed out of Facebook: the same "Sign-in cancelled." as Google and Microsoft, nothing signed in.
    throw FirebaseAuthException(code: r.status == LoginStatus.cancelled ? 'cancelled' : 'facebook-login-failed', message: r.message);
  }

  ({AuthCredential credential, String email})? _pendingLink;

  /// The sign-in that just succeeded proved ownership of the account the pending credential collided with: link it,
  /// so the next time either method opens the same account. Only for the same, verified-by-provider e-mail.
  Future<void> _linkPending() async {
    final pending = _pendingLink, u = _auth.currentUser;
    if (pending == null || u == null) return;
    _pendingLink = null;
    if ((u.email ?? '').toLowerCase() != pending.email) return;
    try {
      await u.linkWithCredential(pending.credential);
      await u.reload();
    } on FirebaseAuthException catch (_) {
      // Already linked elsewhere or expired: the user stays signed in with the method that worked.
    }
  }

  MicrosoftAuthProvider _microsoft() => MicrosoftAuthProvider()..setCustomParameters({'prompt': 'select_account'});

  Future<String> _googleIdToken() async {
    await GoogleIdentity.instance.ensureInitialized();
    final account = await GoogleSignIn.instance.authenticate();
    final token = account.authentication.idToken;
    if (token == null) throw FirebaseAuthException(code: 'invalid-credential');
    return token;
  }

  Future<void> _reauthenticate(String? password) async {
    final u = _auth.currentUser!;
    final providers = [for (final p in u.providerData) p.providerId];
    if (providers.contains('password') && password != null) {
      await u.reauthenticateWithCredential(EmailAuthProvider.credential(email: u.email!, password: password));
    } else if (providers.contains('google.com')) {
      await u.reauthenticateWithCredential(GoogleAuthProvider.credential(idToken: await _googleIdToken()));
    } else if (providers.contains('facebook.com')) {
      await u.reauthenticateWithCredential(FacebookAuthProvider.credential(await _facebookToken()));
    } else if (providers.contains('microsoft.com')) {
      await u.reauthenticateWithProvider(_microsoft());
    } else {
      throw FirebaseAuthException(code: 'requires-recent-login');
    }
  }

  /// Changing the password also ends the sessions on the user's other devices
  /// (Firebase revokes refresh tokens on a password change).
  Future<AuthErrorKind?> changePassword({required String currentPassword, required String newPassword}) => _act(() async {
    await _reauthenticate(currentPassword);
    await _auth.currentUser!.updatePassword(newPassword);
  });

  Future<AuthErrorKind?> signOut() => _leave(() async {
    if (user?.providers.contains('google.com') ?? false) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    if (user?.providers.contains('facebook.com') ?? false) {
      try {
        await facebookAuth.logOut();
      } catch (_) {}
    }
    await _auth.signOut();
    state = const AuthSignedOut();
  });

  /// Deletes the Firebase account (re-authenticating first: with [password] for
  /// e-mail accounts, through the provider otherwise). [beforeDelete] runs with a
  /// valid session, e.g. to erase the account's server-side data.
  Future<AuthErrorKind?> deleteAccount({String? password, Future<void> Function()? beforeDelete}) => _leave(() async {
    await _reauthenticate(password);
    await beforeDelete?.call();
    await _auth.currentUser!.delete();
    state = const AuthSignedOut();
  });
}

final authServiceProvider = NotifierProvider<AuthService, AuthState>(AuthService.new);
