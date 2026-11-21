import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;

import '../../app/app_lock_gate.dart';
import '../../core/analytics/analytics.dart';
import '../../core/ai/ai_transports.dart';
import '../../core/auth/auth_service.dart';
import '../../core/billing/entitlement_service.dart' show PurchaseFlowState;
import '../../core/cloud/cloud_drives.dart';
import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/files/output_folders.dart';
import '../../core/ocr/ocr_service.dart';
import '../../core/providers.dart';
import '../../core/security/app_lock.dart';
import '../../core/services/platform_bridge.dart';
import '../../core/settings/app_settings.dart';
import '../../core/utilities/l10n_x.dart';
import '../../core/vault/vault_library.dart';
import '../../core/vault/vault_sync.dart';
import '../../core/utilities/legal_links.dart';
import '../../l10n/generated/app_localizations.dart';
import '../files/document_thumbnail.dart';
import '../files/save_location.dart';
import '../ocr/ocr_language.dart';
import '../premium/main_top_bar.dart';
import '../premium/profile_sheet.dart' show showProfileSheet;
import '../sign/certificate_screens.dart' show certificatesProvider;
import 'structured_info.dart';
import 'vault_screen.dart' show vaultPhaseLabel;

final _docCountProvider = StreamProvider.autoDispose((ref) => ref.watch(documentRepositoryProvider).watchCounts().map((m) => m[DocFilter.all] ?? 0));
final _appVersionProvider = FutureProvider((ref) => PlatformBridge.instance.appVersion());
final _adPrivacyRequiredProvider = FutureProvider.autoDispose((ref) => ref.watch(consentServiceProvider).privacyOptionsRequired().catchError((_) => false));
final _libraryBytesProvider = FutureProvider.autoDispose((ref) => ref.watch(documentRepositoryProvider).librarySizeBytes());
final _storageProvider = FutureProvider.autoDispose((ref) => PlatformBridge.instance.storageInfo());

/// Each language is shown in its own name, so it stays recognisable whatever the current UI language.
String languageName(AppLocalizations l, String? code) => switch (code) {
  null => l.settingsLanguageSystem,
  'en' => 'English',
  'fr' => 'Français',
  'ar' => 'العربية',
  'es' => 'Español',
  'de' => 'Deutsch',
  'it' => 'Italiano',
  _ => code,
};

/// Cloud AI status shown in Settings (see docs/AI_CURRENT_STATE.md).
String aiStatusLabel(AppLocalizations l) => AppConfig.aiBaseUrl.isNotEmpty ? l.settingsConfigured : (DevAiConfig.enabled ? l.settingsDevKey : l.settingsNotConfigured);

/// Stitch "Settings — Refined 2026 Redesign" (design_reference/v2/settings.png), in the owner's round 9 #27 order:
/// Account & Plan (membership card, sign in / profile, restore purchases), Appearance, Documents & Viewer, Scan & OCR,
/// Storage, Cloud Drives & Sync, Processing / AI, Security & Privacy, Notifications / Quick Actions, Support, About.
/// The optional PDF NOVA account (docs/ACCOUNTS.md) also lives in the top-bar profile sheet. Descriptions are clamped to
/// two lines with an (i) for the rest (ClampedDescription, round 9 #28).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<T?> _choose<T>(BuildContext context, {required String title, required IconData icon, required T current, required List<(T, String)> options}) {
    return showPdfNovaSheet<T>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: icon,
        title: title,
        child: RadioGroup<T>(
          groupValue: current,
          onChanged: (v) => Navigator.pop(ctx, v),
          child: Column(
            children: [for (final (v, label) in options) RadioListTile<T>(value: v, title: Text(label))],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final s = ref.watch(settingsProvider);
    final ctl = ref.read(settingsProvider.notifier);
    final premium = ref.watch(isPremiumProvider);
    final credits = ref.watch(creditsProvider).value;
    final docCount = ref.watch(_docCountProvider).value ?? 0;
    final adPrivacy = ref.watch(_adPrivacyRequiredProvider).value ?? false;
    final version = ref.watch(_appVersionProvider).value;
    final library = ref.watch(_libraryBytesProvider).value;
    final storage = ref.watch(_storageProvider).value;
    final drives = ref.watch(cloudDriveProvidersProvider);
    final auth = ref.watch(authServiceProvider);
    final lock = ref.watch(lockSupportProvider).value;
    final canLock = lock == LockSupport.biometrics || lock == LockSupport.deviceCredential;

    String viewerLabel(ViewerMode m) => switch (m) {
      ViewerMode.continuous => l.viewerContinuous,
      ViewerMode.horizontal => l.viewerHorizontal,
      ViewerMode.single => l.viewerSingle,
    };
    String scanLabel(ScanQuality q) => switch (q) {
      ScanQuality.fast => l.scanQualityFast,
      ScanQuality.standard => l.scanQualityStandard,
      ScanQuality.high => l.scanQualityHigh,
      ScanQuality.max => l.scanQualityMax,
    };
    String compLabel(CompressionLevel c) => switch (c) {
      CompressionLevel.light => l.compressionLight,
      CompressionLevel.balanced => l.compressionBalanced,
      CompressionLevel.maximum => l.compressionMaximum,
    };
    String pageLabel(DefaultPageFormat f) => switch (f) {
      DefaultPageFormat.a4 => l.settingsPageA4,
      DefaultPageFormat.letter => l.settingsPageLetter,
    };
    String ocrLabel(String code) => ocrLanguageLabel(l, ocrLanguageFromSetting(code));
    Future<void> pick<T>(String title, IconData icon, T current, List<(T, String)> options, AppSettings Function(AppSettings, T) apply) async {
      final v = await _choose<T>(context, title: title, icon: icon, current: current, options: options);
      if (v != null) ctl.update((s) => apply(s, v));
    }

    const gap = SizedBox(height: 12); // Stitch gap-space-md between sections
    final libraryShare = library == null || storage == null || storage.total <= 0 ? null : (library / storage.total).clamp(0.0, 1.0);

    return Scaffold(
      appBar: MainTopBar(section: l.navSettings, breadcrumb: true),
      body: PdfNovaBackdrop(
        style: DecorStyle.settings,
        child: ListView(
          padding: EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, MediaQuery.paddingOf(context).bottom + 48), // ends above the dock
          children: [
            // Order (owner, round 9 #27): Account & Plan, Appearance, Documents & Viewer, Scan & OCR, Storage, Cloud Drives & Sync,
            // Processing / AI, Security & Privacy, Notifications / Quick Actions, Support, About. Rows only moved.
            // 1 · Account & Plan: Pro status, sign in / profile; signed in: manage account, connected account, restore purchases
            StitchSectionLabel(l.settingsSecAccount),
            _MembershipCard(premium: premium, credits: credits?.credits ?? AppConfig.freeCreditsOnInstall, docCount: docCount, exports: credits?.lifetimeExports ?? 0, offline: s.offlineMode),
            const SizedBox(height: 8),
            StitchCard(
              children: [
                // The optional PDF NOVA account (docs/ACCOUNTS.md): signed out it signs in, signed in it opens the profile.
                switch (auth) {
                  AuthSignedIn(:final user) => StitchRow(
                    key: const Key('settingsAccountRow'),
                    icon: Icons.account_circle_outlined,
                    title: user.displayName?.trim().isNotEmpty ?? false ? user.displayName!.trim() : (user.email ?? l.accountTitle),
                    subtitle: user.displayName?.trim().isNotEmpty ?? false ? user.email : null,
                    trailing: const StitchValue(''),
                    onTap: () => showProfileSheet(context, ref),
                  ),
                  AuthConfigurationRequired() => StitchRow(
                    key: const Key('settingsAccountRow'),
                    icon: Icons.account_circle_outlined,
                    title: l.accountTitle,
                    subtitle: l.accountConfigRequired,
                    trailing: const StitchValue(''),
                    onTap: () => showProfileSheet(context, ref),
                  ),
                  _ => StitchRow(
                    key: const Key('settingsAccountRow'),
                    icon: Icons.account_circle_outlined,
                    title: l.accountSignIn,
                    subtitle: l.settingsAccountOptionalSub,
                    trailing: const StitchValue(''),
                    onTap: () => context.push('/account/sign-in'),
                  ),
                },
                if (auth is AuthSignedIn) ...[
                  StitchRow(key: const Key('settingsManageAccount'), icon: Icons.manage_accounts_outlined, title: l.settingsManageAccount, trailing: const StitchValue(''), onTap: () => context.push('/account/security')),
                  StitchRow(
                    key: const Key('settingsConnectedAccount'),
                    icon: Icons.link_rounded,
                    title: l.settingsConnectedAccount,
                    trailing: StitchValue(_providerNames(l, auth.user), icon: null),
                  ),
                  const _RestorePurchasesRow(),
                ],
              ],
            ),
            gap,
            // 2 · Appearance: theme, accent, language, viewer appearance (night reading)
            StitchSectionLabel(l.settingsSecAppearance),
            StitchCard(
              children: [
                StitchRow(
                  icon: Icons.palette_outlined,
                  title: l.settingsTheme,
                  below: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      StitchSegmented<ThemeMode>(
                        value: s.themeMode,
                        onChanged: (m) => ctl.update((s) => s.copyWith(themeMode: m)),
                        segments: [
                          (value: ThemeMode.system, label: l.themeSystem, icon: Icons.devices_outlined),
                          (value: ThemeMode.light, label: l.themeLight, icon: Icons.light_mode_outlined),
                          (value: ThemeMode.dark, label: l.themeDark, icon: Icons.dark_mode_outlined),
                        ],
                      ),
                      AnimatedSize(
                        duration: PMotion.size(context, PMotion.base),
                        curve: PMotion.curve,
                        alignment: Alignment.topCenter,
                        child: s.themeMode == ThemeMode.light
                            ? Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: _BackgroundPicker(
                                  value: s.lightBackground,
                                  custom: s.lightBackgroundCustom,
                                  onChanged: (b) => ctl.update((s) => s.copyWith(lightBackground: b, lightBackgroundCustom: () => null)),
                                  onCustom: (col) => ctl.update((s) => s.copyWith(lightBackgroundCustom: () => col.toARGB32())),
                                ),
                              )
                            : const SizedBox(width: double.infinity),
                      ),
                    ],
                  ),
                ),
                StitchRow(
                  icon: Icons.brush_outlined,
                  title: l.settingsAccent,
                  subtitle: s.accentCustom == null ? accentName(l, s.accent) : l.colorCustom,
                  below: _SwatchRow(
                    swatches: [
                      for (final a in PdfNovaAccent.values)
                        (
                          label: accentName(l, a),
                          color: (Theme.of(context).brightness == Brightness.dark ? a.dark : a.light).brand,
                          gradient: null,
                          selected: s.accentCustom == null && a == s.accent,
                          onTap: () => ctl.update((s) => s.copyWith(accent: a, accentCustom: () => null)),
                        ),
                    ],
                    customColor: s.accentCustom == null ? null : Color(s.accentCustom!),
                    onMore: () async {
                      final col = await _pickAnyColor(
                        context,
                        title: l.settingsAccent,
                        initial: s.accentCustom == null ? PdfNovaAccent.crimson.light.brand : Color(s.accentCustom!),
                        minLightness: .25,
                        maxLightness: .6,
                      );
                      if (col != null) ctl.update((s) => s.copyWith(accentCustom: () => col.toARGB32()));
                    },
                  ),
                ),
                StitchRow(
                  icon: Icons.translate_rounded,
                  title: l.settingsLanguage,
                  trailing: StitchValue(languageName(l, s.localeCode), icon: Icons.unfold_more_rounded),
                  onTap: () => pick<String>(l.settingsLanguage, Icons.translate_rounded, s.localeCode ?? '', [
                    ('', l.settingsLanguageSystem),
                    for (final code in AppLocalizations.supportedLocales.map((e) => e.languageCode)) (code, languageName(l, code)),
                  ], (s, v) => s.copyWith(localeCode: () => v.isEmpty ? null : v)),
                ),
              ],
            ),
            gap,
            // 3 · Documents & Viewer
            StitchSectionLabel(l.settingsSecDocuments),
            StitchCard(
              children: [
                StitchRow(
                  icon: Icons.description_outlined,
                  title: l.settingsPageFormat,
                  subtitle: l.settingsPageFormatSub,
                  trailing: StitchValue(pageLabel(s.defaultPageFormat), icon: Icons.unfold_more_rounded),
                  onTap: () => pick(l.settingsPageFormat, Icons.description_outlined, s.defaultPageFormat, [
                    for (final f in DefaultPageFormat.values) (f, pageLabel(f)),
                  ], (s, v) => s.copyWith(defaultPageFormat: v)),
                ),
                StitchRow(
                  icon: Icons.chrome_reader_mode_outlined,
                  title: l.settingsViewerMode,
                  trailing: StitchValue(viewerLabel(s.viewerMode), icon: Icons.unfold_more_rounded),
                  onTap: () =>
                      pick(l.settingsViewerMode, Icons.chrome_reader_mode_outlined, s.viewerMode, [for (final m in ViewerMode.values) (m, viewerLabel(m))], (s, v) => s.copyWith(viewerMode: v)),
                ),
                StitchRow(
                  icon: Icons.light_mode_outlined,
                  title: l.settingsKeepAwake,
                  trailing: StitchToggle(
                    value: s.keepScreenAwake,
                    semanticLabel: l.settingsKeepAwake,
                    onChanged: (v) => ctl.update((s) => s.copyWith(keepScreenAwake: v)),
                  ),
                ),
                StitchRow(
                  icon: Icons.nightlight_outlined,
                  title: l.settingsNightReading,
                  subtitle: l.settingsNightReadingSub,
                  trailing: StitchToggle(
                    value: s.nightReading,
                    semanticLabel: l.settingsNightReading,
                    onChanged: (v) => ctl.update((s) => s.copyWith(nightReading: v)),
                  ),
                ),
                StitchRow(
                  icon: Icons.compress_rounded,
                  title: l.settingsCompression,
                  subtitle: l.settingsCompressionSub,
                  trailing: StitchValue(compLabel(s.compression), icon: Icons.unfold_more_rounded),
                  onTap: () => pick(l.settingsCompression, Icons.compress_rounded, s.compression, [for (final q in CompressionLevel.values) (q, compLabel(q))], (s, v) => s.copyWith(compression: v)),
                ),
                StitchRow(
                  icon: Icons.category_outlined,
                  title: l.settingsSmartCategories,
                  badge: StitchBadge(l.settingsLocalFirstBadge),
                  subtitle: l.settingsSmartCategoriesSub,
                  trailing: StitchToggle(
                    value: s.smartCategories,
                    semanticLabel: l.settingsSmartCategories,
                    onChanged: (v) => ctl.update((s) => s.copyWith(smartCategories: v)),
                  ),
                ),
              ],
            ),
            gap,
            // 4 · Scan & OCR
            StitchSectionLabel(l.settingsSecScan, trailing: l.settingsOnDeviceOcr, trailingIcon: Icons.psychology_outlined, trailingColor: c.brandStrong),
            StitchCard(
              children: [
                StitchRow(
                  icon: Icons.high_quality_outlined,
                  title: l.settingsScanQuality,
                  subtitle: l.settingsScanQualitySub,
                  trailing: StitchValue(scanLabel(s.scanQuality), icon: Icons.unfold_more_rounded),
                  onTap: () => pick(l.settingsScanQuality, Icons.high_quality_outlined, s.scanQuality, [for (final q in ScanQuality.values) (q, scanLabel(q))], (s, v) => s.copyWith(scanQuality: v)),
                ),
                StitchRow(
                  icon: Icons.crop_free_rounded,
                  title: l.settingsAutoRectify,
                  subtitle: l.settingsAutoRectifySub,
                  trailing: StitchToggle(
                    value: s.autoRectify,
                    semanticLabel: l.settingsAutoRectify,
                    onChanged: (v) => ctl.update((s) => s.copyWith(autoRectify: v)),
                  ),
                ),
                StitchRow(
                  icon: Icons.translate_rounded,
                  title: l.settingsOcrLanguage,
                  trailing: StitchValue(ocrLabel(s.ocrLanguage), icon: Icons.unfold_more_rounded),
                  onTap: () => pick(l.settingsOcrLanguage, Icons.translate_rounded, s.ocrLanguage, [
                    for (final lang in OcrLanguage.values) (lang.name, ocrLabel(lang.name)),
                  ], (s, v) => s.copyWith(ocrLanguage: v)),
                ),
              ],
            ),
            gap,
            // 5 · Storage
            StitchSectionLabel(l.settingsSecStorage),
            StitchCard(
              children: [
                StitchRow(
                  icon: Icons.folder_special_outlined,
                  title: l.settingsSaveLocation,
                  trailing: StitchValue(saveLocationLabel(s) ?? l.settingsSaveLocationAppOnly, icon: Icons.unfold_more_rounded),
                  onTap: () => showSaveLocationSheet(context, ref),
                ),
                const _StorageCleanerRow(),
                StitchRow(
                  icon: Icons.auto_delete_outlined,
                  title: l.settingsAutoPurge,
                  subtitle: l.settingsAutoPurgeSub,
                  trailing: StitchToggle(
                    value: s.autoPurgeTemp,
                    semanticLabel: l.settingsAutoPurge,
                    onChanged: (v) => ctl.update((s) => s.copyWith(autoPurgeTemp: v)),
                  ),
                ),
              ],
            ),
            gap,
            // 6 · Cloud Drives & Sync
            StitchSectionLabel(l.settingsSecCloud, trailing: l.settingsLocalFirst, trailingColor: c.tertiary, dot: true),
            StitchCard(
              children: [
                StitchRow(
                  icon: Icons.cloud_done_outlined,
                  iconBackground: c.brandTint.withValues(alpha: .4),
                  title: l.settingsCloudDrives,
                  badge: StitchBadge(l.settingsDrivesConnected(drives.length), tone: StitchBadgeTone.neutral),
                  trailing: IconButton(
                    tooltip: l.cloudManage,
                    icon: Icon(Icons.tune_rounded, color: c.brandInk, size: 20),
                    onPressed: () => context.push('/cloud'),
                  ),
                  below: Wrap(spacing: 6, runSpacing: 6, children: [for (final d in CloudDrive.mobile) StitchStatusChip(d.label, active: drives.containsKey(d))]),
                ),
                // The real state of this device's vault (set up, syncing, offline…); the screen sets it up and manages it.
                ValueListenableBuilder<VaultStatus>(
                  valueListenable: ref.read(vaultSyncProvider).status,
                  builder: (context, vs, _) => StitchRow(
                    key: const Key('vaultRow'),
                    icon: Icons.cloud_sync_outlined,
                    title: l.settingsVaultSync,
                    badge: StitchBadge('E2EE', icon: Icons.lock_outline_rounded, tone: vs.enabled ? StitchBadgeTone.tertiary : StitchBadgeTone.neutral),
                    subtitle: l.settingsVaultSyncSub,
                    trailing: StitchValue(vaultPhaseLabel(l, vs.phase), color: vs.phase == VaultPhase.error || vs.phase == VaultPhase.removed ? c.error : null),
                    onTap: () => context.push('/vault'),
                    below: _UsageBar(
                      label: library == null ? l.commonOnDevice : l.settingsLibraryUsage(formatBytes(library), storage == null ? '—' : formatBytes(storage.free)),
                      percent: libraryShare,
                    ),
                  ),
                ),
              ],
            ),
            gap,
            // 7 · Processing / AI (offline mode and cloud processing are one choice, then the existing AI settings)
            StitchSectionLabel(l.settingsAiFeatures, trailing: aiStatusLabel(l), trailingIcon: Icons.auto_awesome, trailingColor: c.brandStrong),
            StitchCard(
              children: [
                // Offline mode and Cloud processing are one choice (ProcessingMode): switching one on switches the other off.
                StitchRow(
                  icon: Icons.offline_bolt_outlined,
                  title: l.settingsOfflineMode,
                  badge: StitchBadge(l.settingsLocalFirstBadge),
                  subtitle: l.settingsOfflineModeSub,
                  trailing: StitchToggle(
                    key: const Key('offlineToggle'),
                    value: s.offlineMode,
                    semanticLabel: l.settingsOfflineMode,
                    onChanged: (v) => ctl.update((s) => s.copyWith(processingMode: v ? ProcessingMode.offline : ProcessingMode.cloud)),
                  ),
                ),
                StitchRow(
                  icon: Icons.cloud_outlined,
                  title: l.settingsCloudProcessing,
                  badge: StitchBadge(aiStatusLabel(l), tone: AppConfig.aiBaseUrl.isNotEmpty ? StitchBadgeTone.tertiary : StitchBadgeTone.neutral),
                  subtitle: s.offlineMode ? l.settingsCloudOffInOffline : l.settingsCloudProcessingSub,
                  trailing: StitchToggle(
                    key: const Key('cloudToggle'),
                    value: s.cloudProcessing,
                    semanticLabel: l.settingsCloudProcessing,
                    onChanged: (v) => ctl.update((s) => s.copyWith(processingMode: v ? ProcessingMode.cloud : ProcessingMode.offline)),
                  ),
                  below: _Note(icon: Icons.verified_user_outlined, title: l.settingsCloudProcessing, text: l.settingsCloudNote),
                ),
                StitchRow(
                  icon: Icons.cloud_outlined,
                  title: l.settingsCloudAi,
                  subtitle: l.settingsAiExplain,
                  trailing: StitchValue(aiStatusLabel(l)),
                  onTap: () => showStructuredInfo(
                    context,
                    icon: Icons.cloud_outlined,
                    title: l.settingsCloudAi,
                    what: [l.cloudAiWhat1, l.cloudAiWhat2],
                    status: AppConfig.aiBaseUrl.isEmpty ? l.cloudAiMissing : (s.offlineMode ? l.cloudAiOfflineOn : l.cloudAiReady),
                    tone: AppConfig.aiBaseUrl.isEmpty ? StitchBadgeTone.neutral : (s.offlineMode ? StitchBadgeTone.brand : StitchBadgeTone.tertiary),
                    required: AppConfig.aiBaseUrl.isEmpty ? const [] : [l.cloudAiNeeds],
                  ),
                ),
                StitchRow(
                  icon: Icons.manage_search_rounded,
                  title: l.settingsLocalSearch,
                  trailing: StitchBadge(l.settingsAvailable, icon: Icons.check_circle_rounded, pill: true),
                ),
                StitchRow(icon: Icons.policy_outlined, title: l.settingsAiRetention, trailing: const StitchValue(''), onTap: () => context.push('/settings/privacy')),
                StitchRow(
                  icon: Icons.school_outlined,
                  title: l.settingsAiRetentionValue,
                  trailing: Icon(Icons.check_rounded, color: c.tertiary),
                ),
                if (s.aiConsent) StitchRow(icon: Icons.restart_alt_rounded, title: l.settingsAiConsentReset, onTap: () => ctl.update((s) => s.copyWith(aiConsent: false))),
              ],
            ),
            gap,
            // 8 · Security & Privacy
            StitchSectionLabel(l.settingsSecSecurity, trailing: l.commonOnDevice, trailingIcon: Icons.shield_outlined, trailingColor: c.textSecondary),
            StitchCard(
              children: [
                StitchRow(
                  icon: Icons.fingerprint_rounded,
                  title: l.settingsAppLock,
                  subtitle: switch (lock) {
                    LockSupport.deviceCredential => l.settingsAppLockCredential,
                    LockSupport.notEnrolled => l.settingsAppLockNotEnrolled,
                    LockSupport.unavailable => l.settingsAppLockUnavailable,
                    _ => null,
                  },
                  trailing: StitchToggle(
                    value: s.appLock && canLock,
                    semanticLabel: l.settingsAppLock,
                    onChanged: canLock
                        ? (v) async {
                            // Turning it on proves the unlock works first, so nobody locks themselves out.
                            if (v && !await ref.read(appLockAuthProvider).authenticate(l.appLockReason)) return;
                            ctl.update((s) => s.copyWith(appLock: v));
                          }
                        : null,
                  ),
                ),
                // Counts only certificates really imported on this device.
                Consumer(
                  builder: (context, ref, _) {
                    final n = ref.watch(certificatesProvider).value?.length ?? 0;
                    return StitchRow(
                      key: const Key('certRow'),
                      icon: Icons.verified_user_outlined,
                      title: l.settingsCryptoSignatures,
                      badge: StitchBadge('PAdES', tone: n > 0 ? StitchBadgeTone.tertiary : StitchBadgeTone.neutral),
                      subtitle: l.settingsCertSignSub,
                      trailing: StitchValue(l.certCount(n)),
                      onTap: () => context.push('/certificates'),
                    );
                  },
                ),
                if (adPrivacy && !premium) StitchRow(icon: Icons.privacy_tip_outlined, title: l.settingsAdPrivacy, trailing: const StitchValue(''), onTap: () => ref.read(consentServiceProvider).showPrivacyOptions()),
                if (Analytics.buildAllows)
                  StitchRow(
                    key: const Key('usageStatsRow'),
                    icon: Icons.insights_outlined,
                    title: l.settingsUsageStats,
                    subtitle: l.settingsUsageStatsSub,
                    trailing: StitchToggle(value: s.usageStats, semanticLabel: l.settingsUsageStats, onChanged: (v) => ctl.update((s) => s.copyWith(usageStats: v))),
                  ),
              ],
            ),
            gap,
            // 9 · Notifications / Quick Actions: on by default, Android 13+ asks once after onboarding (round 9 #25)
            StitchSectionLabel(l.settingsSecNotifications),
            const StitchCard(children: [_QuickActionsRow()]),
            gap,
            // 10 · Support
            StitchSectionLabel(l.settingsSecSupport),
            StitchCard(
              children: [
                StitchRow(icon: Icons.support_agent_outlined, title: l.settingsHelp, subtitle: l.settingsHelpSub, trailing: const StitchValue(''), onTap: () => context.push('/settings/help')),
                StitchRow(icon: Icons.policy_outlined, iconColor: c.textSecondary, title: l.settingsPrivacyPolicy, trailing: const StitchValue(''), onTap: () => context.push('/settings/privacy')),
                StitchRow(
                  icon: Icons.gavel_outlined,
                  iconColor: c.textSecondary,
                  title: l.settingsTerms,
                  trailing: const StitchValue(''),
                  onTap: () => openLegalPage(context, LegalPage.terms),
                ),
              ],
            ),
            gap,
            // 11 · About
            StitchSectionLabel(l.settingsSecAbout, trailing: version?.name, trailingColor: c.textSecondary),
            StitchCard(
              children: [
                StitchRow(icon: Icons.info_outline_rounded, iconColor: c.textSecondary, title: l.settingsAbout, trailing: const StitchValue(''), onTap: () => context.push('/settings/about')),
                StitchRow(
                  icon: Icons.tag_rounded,
                  iconColor: c.textSecondary,
                  title: l.settingsVersionBuild,
                  subtitle: [if (version != null) l.settingsVersionValue(version.name, '${version.code}'), l.settingsVersionUpdates].join('\n'),
                  trailing: AppConfig.qaPro ? StitchBadge(l.settingsQaBuild, icon: Icons.science_outlined, tone: StitchBadgeTone.brand, pill: true) : null,
                ),
                if (kDebugMode && !AppConfig.qaPro)
                  StitchRow(
                    icon: Icons.bug_report_outlined,
                    title: l.settingsDebugPremium,
                    trailing: StitchToggle(value: premium, onChanged: (v) => ref.read(entitlementServiceProvider).debugSetPremium(v)),
                  ),
                // Debug/profile builds only: configuration checklist (never shown to users of a release build).
                if (!kReleaseMode) StitchRow(icon: Icons.developer_mode_outlined, title: 'Developer diagnostics', onTap: () => context.push('/dev/diagnostics')),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline_rounded, size: 14, color: c.outline),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    l.settingsFooter,
                    textAlign: TextAlign.center,
                    style: PType.labelSm.copyWith(color: c.textSecondary),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "Google", "Microsoft, E-mail": how the signed-in account is connected (Firebase provider ids).
String _providerNames(AppLocalizations l, AccountUser user) {
  final names = {
    for (final p in user.providers)
      switch (p) {
        'google.com' => 'Google',
        'microsoft.com' => 'Microsoft',
        'facebook.com' => 'Facebook',
        'apple.com' => 'Apple',
        'password' => l.accountEmail,
        _ => p,
      },
  };
  return names.isEmpty ? (user.email ?? '') : names.join(', ');
}

/// Restore Purchases (Google Play) in Account & Plan: asks Play again and answers on the purchase-flow stream the Pro
/// screen listens to too (restored = Pro is back, nothing found, failed).
class _RestorePurchasesRow extends ConsumerStatefulWidget {
  const _RestorePurchasesRow();
  @override
  ConsumerState<_RestorePurchasesRow> createState() => _RestorePurchasesRowState();
}

class _RestorePurchasesRowState extends ConsumerState<_RestorePurchasesRow> {
  StreamSubscription<PurchaseFlowState>? _sub;
  bool _busy = false;

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _done(String Function(AppLocalizations l) message) {
    _sub?.cancel();
    if (!mounted) return;
    setState(() => _busy = false);
    showPdfNovaSnack(context, message(context.l10n));
  }

  Future<void> _restore() async {
    final svc = ref.read(entitlementServiceProvider);
    setState(() => _busy = true);
    _sub?.cancel();
    _sub = svc.flow.listen((st) {
      switch (st) {
        case PurchaseFlowState.pending:
          break;
        case PurchaseFlowState.restored || PurchaseFlowState.success:
          _done((l) => l.premiumWelcome);
        case PurchaseFlowState.nothingToRestore:
          _done((l) => l.premiumNothingToRestore);
        default:
          _done((l) => l.premiumRestoreFailed);
      }
    });
    try {
      await svc.restore();
    } catch (_) {
      _done((l) => l.premiumRestoreFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StitchRow(
      key: const Key('restorePurchasesRow'),
      icon: Icons.restore_rounded,
      title: context.l10n.premiumRestore,
      enabled: !_busy,
      trailing: _busy ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const StitchValue(''),
      onTap: _restore,
    );
  }
}

/// Quick-actions notification switch (round 8 #21, on by default since round 9 #25). Android 13+ asks for the permission
/// once after onboarding (app.dart); while it is on but notifications are blocked, the row says so and opens the system
/// settings, and posts the notification as soon as the user comes back with it allowed.
class _QuickActionsRow extends ConsumerStatefulWidget {
  const _QuickActionsRow();
  @override
  ConsumerState<_QuickActionsRow> createState() => _QuickActionsRowState();
}

class _QuickActionsRowState extends ConsumerState<_QuickActionsRow> with WidgetsBindingObserver {
  bool _allowed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_check());
  }

  Future<void> _check() async {
    final allowed = await PlatformBridge.instance.notificationsAllowed();
    if (!mounted) return;
    final nowAllowed = allowed && !_allowed;
    setState(() => _allowed = allowed);
    if (nowAllowed && ref.read(settingsProvider).quickActions) unawaited(PlatformBridge.instance.setQuickActions(context.l10n));
  }

  Future<void> _toggle(bool v) async {
    final l = context.l10n;
    final bridge = PlatformBridge.instance;
    if (v && !await bridge.requestNotifications()) {
      if (mounted) showPdfNovaSnack(context, l.quickBarDenied, actionLabel: l.permOpenSettings, onAction: openAppSettings);
      return;
    }
    if (v) setState(() => _allowed = true);
    await ref.read(settingsProvider.notifier).update((s) => s.copyWith(quickActions: v));
    await bridge.setQuickActions(v ? l : null);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final on = ref.watch(settingsProvider.select((s) => s.quickActions));
    final blocked = on && !_allowed;
    return StitchRow(
      icon: Icons.notifications_active_outlined,
      title: l.settingsQuickBar,
      subtitle: blocked ? l.settingsQuickBarBlocked : l.settingsQuickBarSub,
      trailing: StitchToggle(key: const Key('quickActionsToggle'), value: on, semanticLabel: l.settingsQuickBar, onChanged: _toggle),
      below: blocked ? Align(alignment: AlignmentDirectional.centerStart, child: StitchSmallButton(label: l.permOpenSettings, icon: Icons.settings_outlined, onPressed: openAppSettings)) : null,
    );
  }
}

/// Stitch membership card: gradient avatar tile, plan + badge, "Manage", and three stat pills.
class _MembershipCard extends StatelessWidget {
  const _MembershipCard({required this.premium, required this.credits, required this.docCount, required this.exports, required this.offline});
  final bool premium;
  final int credits, docCount, exports;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    Widget stat(String value, String label, {Color? color, bool live = false}) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(color: c.container.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (live) ...[
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: PdfNovaFitText(value, minScale: .7, style: PType.titleSm.copyWith(color: color ?? c.textPrimary)),
                ),
              ],
            ),
            PdfNovaFitText(
              label.toUpperCase(),
              maxLines: 2,
              minScale: .8,
              textAlign: TextAlign.center,
              style: PType.labelSm.copyWith(letterSpacing: .5, color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(PRadius.card),
        border: Border.all(color: c.border),
        boxShadow: PShadow.glow(c),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          PositionedDirectional(
            end: -32,
            top: -32,
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(shape: BoxShape.circle, color: c.brandTint.withValues(alpha: .35)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const PdfNovaBrandMark(size: 56),
                        if (premium)
                          PositionedDirectional(
                            end: -4,
                            bottom: -4,
                            child: Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: c.tertiary,
                                shape: BoxShape.circle,
                                border: Border.all(color: c.card, width: 2),
                              ),
                              child: const Icon(Icons.verified_rounded, size: 12, color: Colors.white),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 4,
                            runSpacing: 2,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              PdfNovaFitText(premium ? l.profilePlanPremium : l.profilePlanFree, maxLines: 2, style: PType.titleMd.copyWith(color: c.textPrimary)),
                              if (premium) StitchBadge('Pro', icon: Icons.workspace_premium_outlined, tone: StitchBadgeTone.brand, pill: true),
                            ],
                          ),
                          const SizedBox(height: 2),
                          PdfNovaFitText(premium ? l.settingsPremiumActive : l.profileCredits(credits), maxLines: 4, style: PType.bodySm.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    StitchSmallButton(label: premium ? l.settingsManage : l.settingsUpgrade, trailingIcon: Icons.chevron_right_rounded, onPressed: () => context.push('/premium')),
                  ],
                ),
                const SizedBox(height: 12),
                Divider(height: 1, color: c.divider),
                const SizedBox(height: 6),
                Row(
                  children: [
                    stat('$docCount', l.settingsStatDocs),
                    const SizedBox(width: 4),
                    stat('$exports', l.settingsStatExports, color: c.brandStrong),
                    const SizedBox(width: 4),
                    stat(offline ? l.settingsStatLocal : l.settingsStatCloudMode, l.settingsStatProcessing, color: c.tertiary, live: true),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "2.4 GB of 15 GB …    16% Used" with a thin progress bar (Stitch Vault Sync usage).
class _UsageBar extends StatelessWidget {
  const _UsageBar({required this.label, required this.percent});
  final String label;
  final double? percent;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: c.container,
        borderRadius: BorderRadius.circular(PRadius.sm),
        border: Border.all(color: c.outlineVariant.withValues(alpha: .2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: PType.labelSm.copyWith(color: c.textSecondary)),
              ),
              if (percent != null) Text('${(percent! * 100).clamp(0, 100).toStringAsFixed(percent! < .01 ? 1 : 0)}%', style: PType.titleSm.copyWith(color: c.brandInk)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(PRadius.pill),
            child: LinearProgressIndicator(value: percent ?? 0, minHeight: 6, backgroundColor: c.containerHigh, color: c.brandStrong),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.title, required this.text});
  final IconData icon;
  final String title; // heads the full-text sheet when the note needs more than two lines
  final String text;
  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: c.tertiary),
          const SizedBox(width: 8),
          Expanded(child: ClampedDescription(text, title: title, icon: icon)),
        ],
      ),
    );
  }
}

/// One line of compact colour swatches that scrolls sideways (owner, round 12): 28 px circles in 44 dp targets, the
/// chosen one ringed and ticked, "More colours" (+) last — ticked and filled with [customColor] while one is in use.
class _SwatchRow extends StatelessWidget {
  const _SwatchRow({required this.swatches, required this.onMore, this.customColor});
  final List<({String label, Color color, Gradient? gradient, bool selected, VoidCallback onTap})> swatches;
  final VoidCallback onMore;
  final Color? customColor;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    // The chosen swatch is brought into view when it is off screen (the default "Rose poudré" sits past the first
    // screenful on a narrow phone): this row only (Scrollable.ensureVisible would also move the Settings page), and
    // as a jump — a scroll animation would swallow taps on the swatches while it runs.
    final chosen = GlobalKey();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = chosen.currentContext, box = ctx?.findRenderObject();
      if (ctx != null && ctx.mounted && box != null) Scrollable.of(ctx).position.ensureVisible(box, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
    });
    Widget dot(String label, bool selected, VoidCallback onTap, {Color? color, Gradient? gradient, IconData? icon}) {
      final mark = color == null || color.computeLuminance() > .45 ? c.textPrimary : Colors.white;
      return Semantics(
        key: selected ? chosen : null,
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: Tooltip(
          message: label,
          child: InkResponse(
            onTap: onTap,
            radius: 22,
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: AnimatedContainer(
                  duration: PMotion.fast,
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: color ?? c.card,
                    gradient: gradient,
                    shape: BoxShape.circle,
                    border: Border.all(color: selected ? c.brandStrong : c.outlineVariant, width: selected ? 2.5 : 1),
                  ),
                  child: selected || icon != null ? Icon(selected ? Icons.check_rounded : icon, size: 16, color: mark) : null,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return PdfNovaHScroll(
      spacing: 0,
      children: [
        for (final s in swatches) dot(s.label, s.selected, s.onTap, color: s.color, gradient: s.gradient),
        dot(customColor == null ? l.colorMore : l.colorCustom, customColor != null, onMore, color: customColor, icon: Icons.add_rounded),
      ],
    );
  }
}

/// Settings → More colours: any colour by hue, saturation and lightness, with a live swatch. [minLightness] /
/// [maxLightness] keep the choice readable (a background stays a light tint, an accent stays a mid tone the contrast
/// rules of [accentSetFrom] can use). Null when dismissed.
Future<Color?> _pickAnyColor(BuildContext context, {required String title, required Color initial, double minLightness = 0, double maxLightness = 1}) {
  final l = context.l10n;
  var hsl = HSLColor.fromColor(initial);
  hsl = hsl.withLightness(hsl.lightness.clamp(minLightness, maxLightness));
  return showPdfNovaSheet<Color>(
    context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) {
        final c = ctx.pc;
        Widget slider(String label, double value, double min, double max, ValueChanged<double> onChanged, {Gradient? track}) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: PType.labelSm.copyWith(color: c.textSecondary)),
            if (track != null)
              Container(
                height: 8,
                margin: const EdgeInsets.fromLTRB(24, 6, 24, 0),
                decoration: BoxDecoration(gradient: track, borderRadius: BorderRadius.circular(4)),
              ),
            Slider(value: value.clamp(min, max), min: min, max: max, label: label, onChanged: (v) => set(() => onChanged(v))),
          ],
        );
        return PdfNovaSheetBody(
          icon: Icons.palette_outlined,
          title: title,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                key: const ValueKey('color-picker-preview'),
                height: 48,
                decoration: BoxDecoration(color: hsl.toColor(), borderRadius: BorderRadius.circular(PRadius.sm), border: Border.all(color: c.outlineVariant)),
              ),
              const SizedBox(height: 8),
              slider(
                l.colorHue,
                hsl.hue,
                0,
                360,
                (v) => hsl = hsl.withHue(v),
                track: LinearGradient(colors: [for (var h = 0; h <= 360; h += 60) HSLColor.fromAHSL(1, h.toDouble(), 1, .5).toColor()]),
              ),
              slider(l.colorSaturation, hsl.saturation, 0, 1, (v) => hsl = hsl.withSaturation(v)),
              slider(l.colorLightness, hsl.lightness, minLightness, maxLightness, (v) => hsl = hsl.withLightness(v)),
              const SizedBox(height: 8),
              PdfNovaPrimaryButton(label: l.commonApply, onPressed: () => Navigator.pop(ctx, hsl.toColor())),
            ],
          ),
        );
      },
    ),
  );
}

String accentName(AppLocalizations l, PdfNovaAccent a) => switch (a) {
  PdfNovaAccent.crimson => l.accentCrimson,
  PdfNovaAccent.indigo => l.accentIndigo,
  PdfNovaAccent.violet => l.accentViolet,
  PdfNovaAccent.emerald => l.accentEmerald,
  PdfNovaAccent.blue => l.accentBlue,
  PdfNovaAccent.rose => l.accentRose,
  PdfNovaAccent.burgundy => l.accentBurgundy,
  PdfNovaAccent.coral => l.accentCoral,
  PdfNovaAccent.cyan => l.accentCyan,
  PdfNovaAccent.teal => l.accentTeal,
  PdfNovaAccent.amber => l.accentAmber,
  PdfNovaAccent.graphite => l.accentGraphite,
};

/// Light theme backgrounds — soft tints, one gentle gradient, or any light colour — for app screens only (documents
/// keep white pages).
class _BackgroundPicker extends StatelessWidget {
  const _BackgroundPicker({required this.value, required this.custom, required this.onChanged, required this.onCustom});
  final LightBackground value;
  final int? custom;
  final ValueChanged<LightBackground> onChanged;
  final ValueChanged<Color> onCustom;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final customColor = custom == null ? null : Color(custom!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${l.settingsBackground} · ${customColor == null ? backgroundName(l, value) : l.colorCustom}', style: PType.titleSm.copyWith(color: c.textPrimary)),
        Text(l.settingsBackgroundSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
        const SizedBox(height: 4),
        _SwatchRow(
          swatches: [
            for (final b in LightBackground.values) (label: backgroundName(l, b), color: b.canvas, gradient: b.gradient, selected: customColor == null && b == value, onTap: () => onChanged(b)),
          ],
          customColor: customColor,
          onMore: () async {
            final col = await _pickAnyColor(context, title: l.settingsBackground, initial: customColor ?? value.canvas, minLightness: .84, maxLightness: .98);
            if (col != null) onCustom(col);
          },
        ),
      ],
    );
  }
}

String backgroundName(AppLocalizations l, LightBackground b) => switch (b) {
  LightBackground.standard => l.bgStandard,
  LightBackground.lavender => l.bgLavender,
  LightBackground.mist => l.bgMist,
  LightBackground.pearl => l.bgPearl,
  LightBackground.linen => l.bgLinen,
  LightBackground.blush => l.bgBlush,
  LightBackground.ice => l.bgIce,
  LightBackground.ivory => l.bgIvory,
  LightBackground.beige => l.bgBeige,
  LightBackground.sage => l.bgSage,
  LightBackground.gray => l.bgGray,
  LightBackground.twilight => l.bgGradient,
};

/// Settings → Storage → Clean only removes temporary files untouched for this long (in-flight work is newer).
const storageCleanGrace = Duration(hours: 1);

/// Storage cleaner (Stitch row with "Clean 340 MB"): PDF NOVA's temporary files (scanner and OCR working images,
/// conversion inputs, share/picker copies) plus the thumbnail cache. The library, exports, signatures and the
/// database live elsewhere and are never touched.
class _StorageCleanerRow extends ConsumerStatefulWidget {
  const _StorageCleanerRow();
  @override
  ConsumerState<_StorageCleanerRow> createState() => _StorageCleanerRowState();
}

class _StorageCleanerRowState extends ConsumerState<_StorageCleanerRow> {
  bool _busy = false;
  int? _size;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      final temp = await (await ref.read(documentRepositoryProvider).tempFiles()).sizeBytes();
      final thumbs = await ThumbnailCache.instance.sizeBytes();
      if (mounted) setState(() => _size = temp + thumbs);
    } catch (_) {
      if (mounted) setState(() => _size = 0);
    }
  }

  Future<void> _clean() async {
    final l = context.l10n;
    setState(() => _busy = true);
    final before = _size ?? 0;
    try {
      // Recent files may belong to a running task (vault sync .part, scan session, a tool's temp folder): keep them.
      await ref.read(documentRepositoryProvider).clearTemporaryFiles(olderThan: storageCleanGrace);
      await ThumbnailCache.instance.clear();
      await _refresh();
    } catch (_) {
      // best effort: a locked file must not leave the button stuck
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    showPdfNovaSnack(context, l.settingsCleared(formatBytes((before - (_size ?? 0)).clamp(0, before))));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final size = _size;
    final button = StitchSmallButton(
      label: size == null || size == 0 ? l.settingsNothingToClean : l.settingsCleanSize(formatBytes(size)),
      icon: Icons.auto_fix_high_outlined,
      onPressed: _busy || size == null || size == 0 ? null : _clean,
    );
    // Beside the text on roomy screens; under it when "Clean 340 MB" (German, large text) wouldn't fit.
    return LayoutBuilder(
      builder: (context, box) {
        final roomy = box.maxWidth >= 340 * MediaQuery.textScalerOf(context).scale(14) / 14;
        return StitchRow(
          icon: Icons.cleaning_services_outlined,
          title: l.settingsStorageCleaner,
          subtitle: size == null ? l.settingsStorageCleanerSub : l.settingsStorageSub(formatBytes(size)), // one line (round 8 #20)
          trailing: roomy ? button : null,
          below: roomy ? null : Align(alignment: AlignmentDirectional.centerStart, child: button),
        );
      },
    );
  }
}
