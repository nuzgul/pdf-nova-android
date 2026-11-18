import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

import '../core/auth/firebase_setup.dart';
import '../core/config/app_config.dart';
import '../core/credits/credit_repository.dart';
import '../core/database/database.dart';
import '../core/design_system/design_system.dart';
import '../core/errors/error_log.dart';
import '../core/files/document_repository.dart';
import '../core/files/temporary_file_manager.dart';
import '../core/ocr/ocr_service.dart' show OcrPageCache;
import '../core/providers.dart';
import '../core/settings/app_settings.dart';
import '../l10n/generated/app_localizations.dart';
import 'app.dart';

/// `--dart-define=PDFNOVA_STARTUP_TRACE=true`: prints how long each start-up step took (round 23 cold-start work).
const _startupTrace = bool.fromEnvironment('PDFNOVA_STARTUP_TRACE');
final _startup = Stopwatch()..start();

Future<T> _step<T>(String name, Future<T> f) async {
  if (!_startupTrace) return f;
  final t0 = _startup.elapsedMilliseconds;
  final r = await f;
  print('[startup] $name $t0→${_startup.elapsedMilliseconds} ms'); // ignore: avoid_print
  return r;
}

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final PdfNovaDatabase db;
  final AppSettings settings;
  try {
    // OCR readings kept across sessions (round 18): a page read once is never read again.
    final support = (await getApplicationSupportDirectory()).path;
    OcrPageCache.diskDir = Directory(p.join(support, 'ocr_cache'));
    if (kReleaseMode) ErrorLog.file = File(p.join(support, 'errors.log'));

    // Independent start-up work runs side by side (PDFium, the database isolate, Firebase), not one after the other.
    db = PdfNovaDatabase();
    // PDFium starts now but the first frame does not wait for it (~170 ms on a mid-range phone, the longest step):
    // pdfrx's engine initialises itself on first use too (every open awaits its synchronised init), and nothing on
    // the first frame opens a PDF (round 23 cold start).
    unawaited(_step('pdfium', pdfrxFlutterInitialize()).catchError((Object e) => print('[error] pdfium init ${e.runtimeType}'))); // ignore: avoid_print
    final started = await (
      _step('settings', SettingsRepository(db).load()),
      _step('credits', CreditRepository(db).ensureInitialized()),
      _step('firebase', FirebaseSetup.init()), // optional account; no-op (→ "Configuration required") without the PDFNOVA_FIREBASE_* defines
    ).wait;
    settings = started.$1;
  } catch (e) {
    // Storage or the database unusable (e.g. a full disk): say so with a way out, instead of hanging on the splash.
    print('[error] start failed ${e.runtimeType}'); // ignore: avoid_print
    runApp(const _StartFailedApp());
    return;
  }
  // A save or import cut short by a kill left a .part file in the library (round 23 QA).
  unawaited(DocumentRepository(db).removeInterruptedWrites().catchError((_) => 0));
  if (settings.autoPurgeTemp) {
    unawaited(DocumentRepository(db).clearTemporaryFiles(olderThan: TemporaryFileManager.retention).catchError((_) => 0));
  }

  // Bundled assets that aren't Dart packages still need their notices on the licenses page.
  LicenseRegistry.addLicense(() async* {
    final ofl = await rootBundle.loadString('assets/fonts/Inter-OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Inter (font)'], ofl);
    yield LicenseEntryWithLineBreaks(const ['Noto Naskh Arabic, Noto Sans Arabic (fonts)'], 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/arabic)\n\n$ofl');
    yield LicenseEntryWithLineBreaks(const ['Arimo, Gelasio, Open Sans, Lato, Montserrat, Roboto (fonts)'], await rootBundle.loadString('assets/fonts/hf/LICENSES.txt'));
    yield LicenseEntryWithLineBreaks(const [
      'Liberation Sans, Liberation Serif, Liberation Mono, Carlito, Caladea, Gelasio, Roboto, Open Sans, Montserrat, Lato, Inter (fonts)',
    ], await rootBundle.loadString('assets/fonts/nova/LICENSES.txt'));
    yield LicenseEntryWithLineBreaks(const ['OpenDyslexic (font)'], await rootBundle.loadString('assets/fonts/OpenDyslexic-OFL.txt'));
    // Add Text font library (40 families: bundled or downloaded on first use; licence per family + OFL / UFL texts).
    yield LicenseEntryWithLineBreaks(const [
      'Font library: Inter, Roboto, Open Sans, Lato, Montserrat, Poppins, Nunito, Source Sans 3, Work Sans, Noto, Ubuntu, Raleway, Lora, Merriweather … (fonts)',
    ], await rootBundle.loadString('assets/fonts/library/LICENSES.txt'));
    // Native SDKs in the APK that the Dart package notices don't cover.
    yield const LicenseEntryWithLineBreaks(
      ['PDFium'],
      'Copyright 2014 The PDFium Authors. Licensed under the BSD 3-Clause License, with third-party parts under their own licences (Apache-2.0, FreeType, libjpeg, zlib, …): https://pdfium.googlesource.com/pdfium/+/main/LICENSE',
    );
    yield const LicenseEntryWithLineBreaks(
      ['Google ML Kit (text recognition, translation, document scanner)'],
      'Use of ML Kit is subject to the Google APIs Terms of Service and the ML Kit Terms: https://developers.google.com/ml-kit/terms',
    );
    yield const LicenseEntryWithLineBreaks(
      ['Facebook Android SDK (login)'],
      'Copyright (c) Meta Platforms, Inc. and affiliates. Facebook Platform License: https://github.com/facebook/facebook-android-sdk/blob/main/LICENSE.txt',
    );
    yield const LicenseEntryWithLineBreaks(
      ['Tesseract OCR, Tesseract4Android, tessdata_fast'],
      'Copyright Google Inc., Robert Theis and contributors.\n\nLicensed under the Apache License, Version 2.0 (the "License"); you may not use this file except in compliance with the License. You may obtain a copy of the License at http://www.apache.org/licenses/LICENSE-2.0\n\nUnless required by applicable law or agreed to in writing, software distributed under the License is distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.',
    );
  });

  // Release builds: report errors without document content (FlutterError details never include file data); with
  // debugPrint silenced the error type is all that reaches logcat.
  FlutterError.onError = (details) {
    if (kReleaseMode) {
      print('[error] flutter ${details.exception.runtimeType}'); // ignore: avoid_print
      ErrorLog.record(details.exception, details.stack);
    }
    FlutterError.presentError(details);
  };
  if (kReleaseMode) {
    quietReleaseLogs();
    // A widget that fails to build shows a quiet placeholder instead of Flutter's grey error box.
    ErrorWidget.builder = (_) => const Center(child: Icon(Icons.error_outline_rounded, color: Color(0xFF9CA3AF)));
  }

  runApp(ProviderScope(overrides: [databaseProvider.overrideWithValue(db), initialSettingsProvider.overrideWithValue(settings)], child: const PdfNovaApp()));
  if (_startupTrace) {
    print('[startup] runApp at ${_startup.elapsedMilliseconds} ms'); // ignore: avoid_print
    WidgetsBinding.instance.addPostFrameCallback((_) => print('[startup] first frame at ${_startup.elapsedMilliseconds} ms')); // ignore: avoid_print
  }
}

/// Start-up failed before the app could exist (no database, no settings): a plain localized page with Try again,
/// which runs the whole start again.
class _StartFailedApp extends StatelessWidget {
  const _StartFailedApp();

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildPdfNovaTheme(Brightness.light),
    darkTheme: buildPdfNovaTheme(Brightness.dark),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Builder(
      builder: (context) {
        final l = AppLocalizations.of(context);
        return Scaffold(
          body: SafeArea(
            child: PdfNovaErrorState(
              title: l.startFailedTitle,
              message: l.startFailedBody(AppConfig.supportEmail),
              actions: [PdfNovaPrimaryButton(label: l.commonRetry, onPressed: bootstrap)],
            ),
          ),
        );
      },
    ),
  );
}

/// Release builds: nothing reaches logcat through debugPrint (PDF NOVA's own logs, the plugins' and FlutterError's
/// error dumps), so a file path, a page's text or a token in a message can never be logged. Uncaught async errors
/// note their type only and the app keeps running.
@visibleForTesting
void quietReleaseLogs() {
  debugPrint = (String? message, {int? wrapWidth}) {};
  PlatformDispatcher.instance.onError = (error, stack) {
    print('[error] uncaught ${error.runtimeType}'); // ignore: avoid_print
    ErrorLog.record(error, stack);
    return true;
  };
}
