import 'package:flutter/material.dart';

import '../database/database.dart';
import '../design_system/tokens.dart' show PaperlyAccent;

enum ViewerMode { continuous, horizontal, single }

enum ScanQuality { standard, high, max }

enum CompressionLevel { light, balanced, maximum }

/// Where saved files also appear for the user (docs/STORAGE.md). The private library always keeps a copy.
enum SaveTarget { documents, folder, appOnly }

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.accent = PaperlyAccent.indigo,
    this.appLock = false,
    this.signatureAutoSave = false,
    this.defaultSignatureId,
    this.localeCode,
    this.viewerMode = ViewerMode.continuous,
    this.scanQuality = ScanQuality.high,
    this.compression = CompressionLevel.balanced,
    this.ocrLanguage = 'auto',
    this.keepScreenAwake = false,
    this.onboardingDone = false,
    this.aiConsent = false,
    this.cloudConversionConsent = false,
    this.autoPurgeTemp = true,
    this.smartCategories = true,
    this.ttsRate = 1.0,
    this.nightReading = false,
    this.lockOrientation = false,
    this.saveTarget = SaveTarget.documents,
    this.saveFolderUri,
    this.saveFolderLabel,
    this.publishedFolder,
  });

  final ThemeMode themeMode;
  final PaperlyAccent accent; // interface accent colour (never applied to document content)
  final bool appLock; // biometric / device-credential lock on launch and when coming back to the app
  final bool signatureAutoSave; // Sign PDF: new signatures go to the vault
  final String? defaultSignatureId; // the vault signature marked as default
  final String? localeCode; // null = follow system
  final ViewerMode viewerMode;
  final ScanQuality scanQuality;
  final CompressionLevel compression;
  final String ocrLanguage; // auto | en | fr | ar | es | de | it
  final bool keepScreenAwake;
  final bool onboardingDone;
  final bool aiConsent; // explicit opt-in before any document text is sent to the Paperly backend
  final bool cloudConversionConsent;
  final bool autoPurgeTemp;
  final bool smartCategories; // on-device keyword categorisation
  final double ttsRate;
  final bool nightReading;
  final bool lockOrientation;
  final SaveTarget saveTarget;
  final String? saveFolderUri; // SaveTarget.folder: the picked folder (content:// tree URI, permission persisted)
  final String? saveFolderLabel; // what the user sees for it, e.g. "Documents/Work"
  final String? publishedFolder; // the Documents/<name> folder last written to (moves files when the name changes)

  Map<String, String> toMap() => {
    'themeMode': themeMode.name,
    'accent': accent.name,
    'appLock': '$appLock',
    'signatureAutoSave': '$signatureAutoSave',
    'defaultSignatureId': defaultSignatureId ?? '',
    'localeCode': localeCode ?? '',
    'viewerMode': viewerMode.name,
    'scanQuality': scanQuality.name,
    'compression': compression.name,
    'ocrLanguage': ocrLanguage,
    'keepScreenAwake': '$keepScreenAwake',
    'onboardingDone': '$onboardingDone',
    'aiConsent': '$aiConsent',
    'cloudConversionConsent': '$cloudConversionConsent',
    'autoPurgeTemp': '$autoPurgeTemp',
    'smartCategories': '$smartCategories',
    'ttsRate': '$ttsRate',
    'nightReading': '$nightReading',
    'lockOrientation': '$lockOrientation',
    'saveTarget': saveTarget.name,
    'saveFolderUri': saveFolderUri ?? '',
    'saveFolderLabel': saveFolderLabel ?? '',
    'publishedFolder': publishedFolder ?? '',
  };

  static AppSettings fromMap(Map<String, String> m) {
    T pick<T extends Enum>(List<T> values, String? v, T d) => values.where((e) => e.name == v).firstOrNull ?? d;
    bool b(String k, bool d) => m[k] == null ? d : m[k] == 'true';
    return AppSettings(
      themeMode: pick(ThemeMode.values, m['themeMode'], ThemeMode.system),
      accent: pick(PaperlyAccent.values, m['accent'], PaperlyAccent.indigo),
      appLock: b('appLock', false),
      signatureAutoSave: b('signatureAutoSave', false),
      defaultSignatureId: (m['defaultSignatureId'] ?? '').isEmpty ? null : m['defaultSignatureId'],
      localeCode: (m['localeCode'] ?? '').isEmpty ? null : m['localeCode'],
      viewerMode: pick(ViewerMode.values, m['viewerMode'], ViewerMode.continuous),
      scanQuality: pick(ScanQuality.values, m['scanQuality'], ScanQuality.high),
      compression: pick(CompressionLevel.values, m['compression'], CompressionLevel.balanced),
      ocrLanguage: m['ocrLanguage'] ?? 'auto',
      keepScreenAwake: b('keepScreenAwake', false),
      onboardingDone: b('onboardingDone', false),
      aiConsent: b('aiConsent', false),
      cloudConversionConsent: b('cloudConversionConsent', false),
      autoPurgeTemp: b('autoPurgeTemp', true),
      smartCategories: b('smartCategories', true),
      ttsRate: double.tryParse(m['ttsRate'] ?? '') ?? 1.0,
      nightReading: b('nightReading', false),
      lockOrientation: b('lockOrientation', false),
      saveTarget: pick(SaveTarget.values, m['saveTarget'], SaveTarget.documents),
      saveFolderUri: (m['saveFolderUri'] ?? '').isEmpty ? null : m['saveFolderUri'],
      saveFolderLabel: (m['saveFolderLabel'] ?? '').isEmpty ? null : m['saveFolderLabel'],
      publishedFolder: (m['publishedFolder'] ?? '').isEmpty ? null : m['publishedFolder'],
    );
  }

  AppSettings copyWith({
    ThemeMode? themeMode,
    PaperlyAccent? accent,
    bool? appLock,
    bool? signatureAutoSave,
    String? Function()? defaultSignatureId,
    String? Function()? localeCode,
    ViewerMode? viewerMode,
    ScanQuality? scanQuality,
    CompressionLevel? compression,
    String? ocrLanguage,
    bool? keepScreenAwake,
    bool? onboardingDone,
    bool? aiConsent,
    bool? cloudConversionConsent,
    bool? autoPurgeTemp,
    bool? smartCategories,
    double? ttsRate,
    bool? nightReading,
    bool? lockOrientation,
    SaveTarget? saveTarget,
    String? Function()? saveFolderUri,
    String? Function()? saveFolderLabel,
    String? publishedFolder,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    accent: accent ?? this.accent,
    appLock: appLock ?? this.appLock,
    signatureAutoSave: signatureAutoSave ?? this.signatureAutoSave,
    defaultSignatureId: defaultSignatureId == null ? this.defaultSignatureId : defaultSignatureId(),
    localeCode: localeCode == null ? this.localeCode : localeCode(),
    viewerMode: viewerMode ?? this.viewerMode,
    scanQuality: scanQuality ?? this.scanQuality,
    compression: compression ?? this.compression,
    ocrLanguage: ocrLanguage ?? this.ocrLanguage,
    keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    aiConsent: aiConsent ?? this.aiConsent,
    cloudConversionConsent: cloudConversionConsent ?? this.cloudConversionConsent,
    autoPurgeTemp: autoPurgeTemp ?? this.autoPurgeTemp,
    smartCategories: smartCategories ?? this.smartCategories,
    ttsRate: ttsRate ?? this.ttsRate,
    nightReading: nightReading ?? this.nightReading,
    lockOrientation: lockOrientation ?? this.lockOrientation,
    saveTarget: saveTarget ?? this.saveTarget,
    saveFolderUri: saveFolderUri == null ? this.saveFolderUri : saveFolderUri(),
    saveFolderLabel: saveFolderLabel == null ? this.saveFolderLabel : saveFolderLabel(),
    publishedFolder: publishedFolder ?? this.publishedFolder,
  );
}

class SettingsRepository {
  SettingsRepository(this._db);
  final PaperlyDatabase _db;

  Future<AppSettings> load() async {
    final rows = await _db.select(_db.settings).get();
    return AppSettings.fromMap({for (final r in rows) r.key: r.value});
  }

  Future<void> save(AppSettings s) => _db.batch((b) {
    b.insertAllOnConflictUpdate(_db.settings, [for (final e in s.toMap().entries) SettingsCompanion.insert(key: e.key, value: e.value)]);
  });

  Future<void> wipeAllLocalData() => _db.transaction(() async {
    for (final t in _db.allTables) {
      if (t.actualTableName == 'credit_state' || t.actualTableName == 'reward_grants') continue; // credits survive a reset
      await _db.delete(t).go();
    }
  });
}
