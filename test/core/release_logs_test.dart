// Round 8 #67: release builds must not log document content, paths or tokens. quietReleaseLogs() (bootstrap, release
// only) silences debugPrint, which PDF NOVA, the plugins and FlutterError's error dump all print through.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/app/bootstrap.dart';

void main() {
  test('release logging: no debugPrint / FlutterError output, uncaught errors by type only', () {
    final printed = <String>[];
    final (print0, onError0) = (debugPrint, PlatformDispatcher.instance.onError);
    addTearDown(() {
      debugPrint = print0;
      PlatformDispatcher.instance.onError = onError0;
    });

    runZoned(() {
      quietReleaseLogs();
      debugPrint('[scan] stage images: /data/user/0/com.pdfnova.app/cache/work/scan/secret');
      FlutterError.presentError(FlutterErrorDetails(exception: Exception('page text: secret')));
      expect(PlatformDispatcher.instance.onError!(StateError('token secret in /data/secret.pdf'), StackTrace.empty), isTrue);
    }, zoneSpecification: ZoneSpecification(print: (_, _, _, line) => printed.add(line)));

    expect(printed, ['[error] uncaught StateError']);
  });
}
