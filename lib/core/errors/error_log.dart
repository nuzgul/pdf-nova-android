import 'dart:io';

/// The last uncaught errors of release builds, kept on the device only (no crash SDK by policy): their type and the
/// first stack lines (release traces are build-id + offsets, read with `flutter symbolize` and the archived symbols),
/// never a message, a path or document text. Support e-mails append them, where the user sees them before sending.
class ErrorLog {
  ErrorLog._();

  /// Set at start-up (app support folder); null = not recording (tests, start-up failure).
  static File? file;
  static const _keepBytes = 16 * 1024;

  static void record(Object error, StackTrace? stack) {
    final f = file;
    if (f == null) return;
    try {
      final frames = (stack?.toString() ?? '').split('\n').where((l) => l.trim().isNotEmpty).take(6).join('\n  ');
      f.writeAsStringSync('${DateTime.now().toUtc().toIso8601String()} ${error.runtimeType}\n  $frames\n', mode: FileMode.append, flush: true);
      if (f.lengthSync() > _keepBytes * 2) {
        final s = f.readAsStringSync();
        f.writeAsStringSync(s.substring(s.length - _keepBytes));
      }
    } on Object {
      // never let the error log itself throw from an error handler
    }
  }

  /// The most recent entries for a support e-mail, or null when nothing was recorded.
  static Future<String?> recent({int maxChars = 3000}) async {
    final f = file;
    if (f == null || !await f.exists()) return null;
    final s = (await f.readAsString()).trim();
    if (s.isEmpty) return null;
    return s.length > maxChars ? s.substring(s.length - maxChars) : s;
  }
}
