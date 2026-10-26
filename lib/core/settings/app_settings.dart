import 'package:flutter/material.dart';

import '../database/database.dart';
import '../design_system/tokens.dart' show LightBackground, PdfNovaAccent;

enum ViewerMode { continuous, horizontal, single }

/// Where documents may be processed — the one source of truth behind Settings' "Offline mode" and "Cloud processing"
/// switches, so they can never both be on. offline: nothing leaves the device, cloud-only tools say why they can't
/// run. cloud: AI and cloud conversion are allowed (each still asks consent before its first upload).
enum ProcessingMode { offline, cloud }

/// Page size for new PDFs made from text, images and templates (Settings → Default page format).
enum DefaultPageFormat { a4, letter }

/// Scan Quality Preset: Fast / Standard / High / Super HD (300 DPI). Higher = sharper, larger files, more memory.
enum ScanQuality { fast, standard, high, max }

enum CompressionLevel { light, balanced, maximum }

/// Where saved files also appear for the user (docs/STORAGE.md). The private library always keeps a copy.
enum SaveTarget { documents, folder, appOnly }

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.accent = PdfNovaAccent.crimson,
    this.lightBackground = LightBackground.blush,
    this.accentCustom,
    this.lightBackgroundCustom,
    this.toolsGrid = false,
    this.appLock = false,
    this.autoRectify = true,
    this.processingMode = ProcessingMode.cloud,
    this.defaultPageFormat = DefaultPageFormat.a4,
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
    this.ttsVoiceType = 'auto',
    this.nightReading = false,
    this.readingPaper = 'sepia', // Stitch reading mode opens on sepia paper
    this.lockOrientation = false,
    this.quickActions = true,
    this.saveTarget = SaveTarget.documents,
    this.saveFolderUri,
    this.saveFolderLabel,
    this.publishedFolder,
    this.learnedHints = const {},
    this.usageStats = true,
  });

  final ThemeMode themeMode;
  final PdfNovaAccent accent; // interface accent colour (never applied to document content)
  final LightBackground lightBackground; // Light theme: app background (never behind document pages); default "Rose poudré"
  final int? accentCustom; // Settings → More colours: an accent generated from any colour (ARGB), over [accent]
  final int? lightBackgroundCustom; // Settings → More colours: any light background (ARGB), over [lightBackground]
  final bool toolsGrid; // Tools tab: icon grid instead of the categorised list
  final bool appLock; // biometric / device-credential lock on launch and when coming back to the app
  final bool autoRectify; // scanner: find the page edges, straighten and crop automatically
  final ProcessingMode processingMode;
  final DefaultPageFormat defaultPageFormat;
  bool get offlineMode => processingMode == ProcessingMode.offline;
  bool get cloudProcessing => processingMode == ProcessingMode.cloud;
  final bool signatureAutoSave; // Sign PDF: new signatures go to the vault
  final String? defaultSignatureId; // the vault signature marked as default
  final String? localeCode; // null = follow system
  final ViewerMode viewerMode;
  final ScanQuality scanQuality;
  final CompressionLevel compression;
  final String ocrLanguage; // auto | en | fr | ar | es | de | it
  final bool keepScreenAwake;
  final bool onboardingDone;
  final bool aiConsent; // explicit opt-in before any document text is sent to the PDF NOVA backend
  final bool cloudConversionConsent;
  final bool autoPurgeTemp;
  final bool smartCategories; // on-device keyword categorisation
  final double ttsRate;
  final String ttsVoiceType; // Read Aloud: 'auto' (the system's voice), 'female' or 'male' when the engine says so
  final bool nightReading;
  final String readingPaper; // reading mode: day | sepia | dusk | oled (display only)
  final bool lockOrientation;
  final bool quickActions; // Android quick-actions notification (Scan, Edit PDF, Sign PDF, Ask AI); on by default since round 9 #25 (an explicit off, stored as 'false', stays off)
  final SaveTarget saveTarget;
  final String? saveFolderUri; // SaveTarget.folder: the picked folder (content:// tree URI, permission persisted)
  final String? saveFolderLabel; // what the user sees for it, e.g. "Documents/Work"
  final String? publishedFolder; // the Documents/<name> folder last written to (moves files when the name changes)
  final Set<String> learnedHints; // one-time hints already taught: 'zoom:<tool>', 'more:<tool>', 'liveText'
  final bool usageStats; // Settings → Share anonymous usage statistics (core/analytics/analytics.dart)

  Map<String, String> toMap() => {
    'themeMode': themeMode.name,
    'accent2': accent.name, // 'accent' was always written as indigo (the old implicit default): a new key keeps real choices
    // 'lightBackground' was always written (standard, the old default): a new key keeps real choices, and a profile
    // that never chose gets the new default "Rose poudré" (owner, round 12).
    'lightBackground2': lightBackground.name,
    'accentCustom': accentCustom?.toRadixString(16) ?? '',
    'lightBackgroundCustom': lightBackgroundCustom?.toRadixString(16) ?? '',
    'toolsGrid': '$toolsGrid',
    'appLock': '$appLock',
    'autoRectify': '$autoRectify',
    'processingMode': processingMode.name,
    'defaultPageFormat': defaultPageFormat.name,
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
    'ttsVoiceType': ttsVoiceType,
    'nightReading': '$nightReading',
    'readingPaper': readingPaper,
    'lockOrientation': '$lockOrientation',
    'quickActions': '$quickActions',
    'saveTarget': saveTarget.name,
    'saveFolderUri': saveFolderUri ?? '',
    'saveFolderLabel': saveFolderLabel ?? '',
    'publishedFolder': publishedFolder ?? '',
    'learnedHints': learnedHints.join(','),
    'usageStats': '$usageStats',
  };

  static AppSettings fromMap(Map<String, String> m) {
    T pick<T extends Enum>(List<T> values, String? v, T d) => values.where((e) => e.name == v).firstOrNull ?? d;
    bool b(String k, bool d) => m[k] == null ? d : m[k] == 'true';
    return AppSettings(
      themeMode: pick(ThemeMode.values, m['themeMode'], ThemeMode.system),
      accent: pick(PdfNovaAccent.values, m['accent2'] ?? (m['accent'] == 'indigo' ? null : m['accent']), PdfNovaAccent.crimson),
      lightBackground: pick(LightBackground.values, m['lightBackground2'] ?? (m['lightBackground'] == 'standard' ? null : m['lightBackground']), LightBackground.blush),
      accentCustom: int.tryParse(m['accentCustom'] ?? '', radix: 16),
      lightBackgroundCustom: int.tryParse(m['lightBackgroundCustom'] ?? '', radix: 16),
      toolsGrid: b('toolsGrid', false),
      appLock: b('appLock', false),
      autoRectify: b('autoRectify', true),
      defaultPageFormat: pick(DefaultPageFormat.values, m['defaultPageFormat'], DefaultPageFormat.a4),
      // Older installs stored a plain offlineMode flag.
      processingMode: m['processingMode'] != null ? pick(ProcessingMode.values, m['processingMode'], ProcessingMode.cloud) : (b('offlineMode', false) ? ProcessingMode.offline : ProcessingMode.cloud),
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
      ttsVoiceType: m['ttsVoiceType'] ?? 'auto',
      nightReading: b('nightReading', false),
      readingPaper: m['readingPaper'] ?? 'sepia',
      lockOrientation: b('lockOrientation', false),
      quickActions: b('quickActions', true), // a missing value = a new install: on; a stored 'false' (turned off before) stays off
      saveTarget: pick(SaveTarget.values, m['saveTarget'], SaveTarget.documents),
      saveFolderUri: (m['saveFolderUri'] ?? '').isEmpty ? null : m['saveFolderUri'],
      saveFolderLabel: (m['saveFolderLabel'] ?? '').isEmpty ? null : m['saveFolderLabel'],
      publishedFolder: (m['publishedFolder'] ?? '').isEmpty ? null : m['publishedFolder'],
      learnedHints: {...?m['learnedHints']?.split(',').where((k) => k.isNotEmpty)},
      usageStats: b('usageStats', true),
    );
  }

  AppSettings copyWith({
    ThemeMode? themeMode,
    PdfNovaAccent? accent,
    LightBackground? lightBackground,
    int? Function()? accentCustom,
    int? Function()? lightBackgroundCustom,
    bool? toolsGrid,
    bool? appLock,
    bool? autoRectify,
    ProcessingMode? processingMode,
    DefaultPageFormat? defaultPageFormat,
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
    String? ttsVoiceType,
    bool? nightReading,
    String? readingPaper,
    bool? lockOrientation,
    bool? quickActions,
    SaveTarget? saveTarget,
    String? Function()? saveFolderUri,
    String? Function()? saveFolderLabel,
    String? publishedFolder,
    Set<String>? learnedHints,
    bool? usageStats,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    accent: accent ?? this.accent,
    lightBackground: lightBackground ?? this.lightBackground,
    accentCustom: accentCustom == null ? this.accentCustom : accentCustom(),
    lightBackgroundCustom: lightBackgroundCustom == null ? this.lightBackgroundCustom : lightBackgroundCustom(),
    toolsGrid: toolsGrid ?? this.toolsGrid,
    appLock: appLock ?? this.appLock,
    autoRectify: autoRectify ?? this.autoRectify,
    processingMode: processingMode ?? this.processingMode,
    defaultPageFormat: defaultPageFormat ?? this.defaultPageFormat,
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
    ttsVoiceType: ttsVoiceType ?? this.ttsVoiceType,
    nightReading: nightReading ?? this.nightReading,
    readingPaper: readingPaper ?? this.readingPaper,
    lockOrientation: lockOrientation ?? this.lockOrientation,
    quickActions: quickActions ?? this.quickActions,
    saveTarget: saveTarget ?? this.saveTarget,
    saveFolderUri: saveFolderUri == null ? this.saveFolderUri : saveFolderUri(),
    saveFolderLabel: saveFolderLabel == null ? this.saveFolderLabel : saveFolderLabel(),
    publishedFolder: publishedFolder ?? this.publishedFolder,
    learnedHints: learnedHints ?? this.learnedHints,
    usageStats: usageStats ?? this.usageStats,
  );
}

class SettingsRepository {
  SettingsRepository(this._db);
  final PdfNovaDatabase _db;

  Future<AppSettings> load() async {
    final rows = await _db.select(_db.settings).get();
    return AppSettings.fromMap({for (final r in rows) r.key: r.value});
  }

  /// One extra value in the settings table (not part of [AppSettings]), e.g. the search history.
  Future<String?> readValue(String key) async => (await (_db.select(_db.settings)..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> writeValue(String key, String value) => _db.into(_db.settings).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));

  Future<void> save(AppSettings s) => _db.batch((b) {
    b.insertAllOnConflictUpdate(_db.settings, [for (final e in s.toMap().entries) SettingsCompanion.insert(key: e.key, value: e.value)]);
  });
}
