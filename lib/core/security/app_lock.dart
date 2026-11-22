import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Whether the device can protect PDF NOVA, and if not, why.
enum LockSupport {
  /// Fingerprint / face enrolled (the screen lock PIN, pattern or password is offered as the fallback).
  biometrics,

  /// No biometrics enrolled, but a secure screen lock: PDF NOVA asks for it instead.
  deviceCredential,

  /// No biometric hardware and no secure screen lock.
  unavailable,

  /// Hardware exists but nothing is enrolled and there is no screen lock.
  notEnrolled,
}

/// The device's own authentication (Android BiometricPrompt through local_auth). PDF NOVA never sees or stores
/// biometric data: it only learns whether the user passed.
abstract class AppLockAuth {
  /// What the device offers. Throws when the platform could not answer: callers fail closed then (ask anyway).
  Future<LockSupport> support();
  Future<bool> authenticate(String reason);
}

class DeviceLockAuth implements AppLockAuth {
  final _auth = LocalAuthentication();

  @override
  Future<LockSupport> support() async {
    try {
      final supported = await _auth.isDeviceSupported(); // biometrics or a secure screen lock
      final hardware = await _auth.canCheckBiometrics;
      final enrolled = hardware ? await _auth.getAvailableBiometrics() : const <BiometricType>[];
      if (enrolled.isNotEmpty) return LockSupport.biometrics;
      if (supported) return LockSupport.deviceCredential;
      return hardware ? LockSupport.notEnrolled : LockSupport.unavailable;
    } on PlatformException {
      // Not "unavailable": that lets the app in without a check (audit 2026-11-21). The caller decides, closed.
      rethrow;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, biometricOnly: false, persistAcrossBackgrounding: true);
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
