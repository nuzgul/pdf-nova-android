import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../core/credits/credit_repository.dart';
import '../core/database/database.dart';
import '../core/files/document_repository.dart';
import '../core/files/temporary_file_manager.dart';
import '../core/providers.dart';
import '../core/settings/app_settings.dart';
import 'app.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await pdfrxFlutterInitialize();

  final db = PaperlyDatabase();
  final settings = await SettingsRepository(db).load();
  await CreditRepository(db).ensureInitialized();
  if (settings.autoPurgeTemp) {
    unawaited(DocumentRepository(db).clearTemporaryFiles(olderThan: TemporaryFileManager.retention).catchError((_) => 0));
  }

  // Bundled assets that aren't Dart packages still need their notices on the licenses page.
  LicenseRegistry.addLicense(() async* {
    final ofl = await rootBundle.loadString('assets/fonts/Inter-OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Inter (font)'], ofl);
    yield LicenseEntryWithLineBreaks(const ['Noto Naskh Arabic (font)'], 'Copyright 2022 The Noto Project Authors (https://github.com/notofonts/arabic)\n\n$ofl');
    yield LicenseEntryWithLineBreaks(const ['Arimo, Gelasio, Open Sans, Lato, Montserrat, Roboto (fonts)'], await rootBundle.loadString('assets/fonts/hf/LICENSES.txt'));
    yield const LicenseEntryWithLineBreaks(
      ['Tesseract OCR, Tesseract4Android, tessdata_fast'],
      'Copyright Google Inc., Robert Theis and contributors.\n\nLicensed under the Apache License, Version 2.0 (the "License"); you may not use this file except in compliance with the License. You may obtain a copy of the License at http://www.apache.org/licenses/LICENSE-2.0\n\nUnless required by applicable law or agreed to in writing, software distributed under the License is distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.',
    );
  });

  // Release builds: report errors without document content (FlutterError details never include file data).
  FlutterError.onError = (details) => FlutterError.presentError(details);
  if (kReleaseMode) {
    // Uncaught async errors: note the type only (messages can contain file names or text) and keep running.
    PlatformDispatcher.instance.onError = (error, _) {
      debugPrint('[error] uncaught ${error.runtimeType}');
      return true;
    };
    // A widget that fails to build shows a quiet placeholder instead of Flutter's grey error box.
    ErrorWidget.builder = (_) => const Center(child: Icon(Icons.error_outline_rounded, color: Color(0xFF9CA3AF)));
  }

  runApp(ProviderScope(overrides: [databaseProvider.overrideWithValue(db), initialSettingsProvider.overrideWithValue(settings)], child: const PaperlyApp()));
}
