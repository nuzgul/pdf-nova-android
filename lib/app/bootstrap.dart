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
import '../core/credits/credit_repository.dart';
import '../core/database/database.dart';
import '../core/files/document_repository.dart';
import '../core/files/temporary_file_manager.dart';
import '../core/ocr/ocr_service.dart' show OcrPageCache;
import '../core/providers.dart';
import '../core/settings/app_settings.dart';
import 'app.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  // OCR readings kept across sessions (round 18): a page read once is never read again.
  OcrPageCache.diskDir = Directory(p.join((await getApplicationSupportDirectory()).path, 'ocr_cache'));

  // Independent start-up work runs side by side (PDFium, the database isolate, Firebase), not one after the other.
  final db = PdfNovaDatabase();
  final (_, settings, _, _) = await (
    pdfrxFlutterInitialize(),
    SettingsRepository(db).load(),
    CreditRepository(db).ensureInitialized(),
    FirebaseSetup.init(), // optional account; no-op (→ "Configuration required") without the PDFNOVA_FIREBASE_* defines
  ).wait;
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
    yield const LicenseEntryWithLineBreaks(
      ['Tesseract OCR, Tesseract4Android, tessdata_fast'],
      'Copyright Google Inc., Robert Theis and contributors.\n\nLicensed under the Apache License, Version 2.0 (the "License"); you may not use this file except in compliance with the License. You may obtain a copy of the License at http://www.apache.org/licenses/LICENSE-2.0\n\nUnless required by applicable law or agreed to in writing, software distributed under the License is distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.',
    );
  });

  // Release builds: report errors without document content (FlutterError details never include file data).
  FlutterError.onError = (details) => FlutterError.presentError(details);
  if (kReleaseMode) {
    quietReleaseLogs();
    // A widget that fails to build shows a quiet placeholder instead of Flutter's grey error box.
    ErrorWidget.builder = (_) => const Center(child: Icon(Icons.error_outline_rounded, color: Color(0xFF9CA3AF)));
  }

  runApp(ProviderScope(overrides: [databaseProvider.overrideWithValue(db), initialSettingsProvider.overrideWithValue(settings)], child: const PdfNovaApp()));
}

/// Release builds: nothing reaches logcat through debugPrint (PDF NOVA's own logs, the plugins' and FlutterError's
/// error dumps), so a file path, a page's text or a token in a message can never be logged. Uncaught async errors
/// note their type only and the app keeps running.
@visibleForTesting
void quietReleaseLogs() {
  debugPrint = (String? message, {int? wrapWidth}) {};
  PlatformDispatcher.instance.onError = (error, _) {
    print('[error] uncaught ${error.runtimeType}'); // ignore: avoid_print
    return true;
  };
}
