import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart' show openAppSettings;
import 'package:url_launcher/url_launcher.dart';

import '../../app/app_lock_gate.dart';
import '../../core/ai/ai_transports.dart';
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
import '../../l10n/generated/app_localizations.dart';
import '../files/document_thumbnail.dart';
import '../files/save_location.dart';
import '../ocr/ocr_language.dart';
import '../premium/main_top_bar.dart';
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

/// Stitch "Settings — Refined 2026 Redesign" (design_reference/v2/settings.png): membership card, then
/// Cloud Storage & Sync, Document Security & Biometrics, Document & Engine Preferences, App Preferences & Theme,
/// AI & Processing and Support & Trust groups. The optional PDF NOVA account lives in the top-bar profile sheet
/// (docs/ACCOUNTS.md), so the membership card shows the plan and the library instead of a person.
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
          padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 140),
          children: [
            // 1 · App Preferences & Theme
            StitchSectionLabel(l.settingsSecApp, trailing: version?.name, trailingColor: c.textSecondary),
            StitchCard(
              children: [
                StitchRow(
                  icon: Icons.palette_outlined,
                  title: l.settingsTheme,
                  subtitle: l.settingsThemeSub,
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
                        duration: PMotion.base,
                        curve: PMotion.curve,
                        alignment: Alignment.topCenter,
                        child: s.themeMode == ThemeMode.light
                            ? Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: _BackgroundPicker(
                                  value: s.lightBackground,
                                  onChanged: (b) => ctl.update((s) => s.copyWith(lightBackground: b)),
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
                  subtitle: accentName(l, s.accent),
                  trailing: _AccentSwatches(
                    value: s.accent,
                    onChanged: (a) => ctl.update((s) => s.copyWith(accent: a)),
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
                // Optional notification toolbar (round 8 #21). Android 13+ asks for the permission only when it is turned on.
                StitchRow(
                  icon: Icons.notifications_active_outlined,
                  title: l.settingsQuickBar,
                  subtitle: l.settingsQuickBarSub,
                  trailing: StitchToggle(
                    key: const Key('quickActionsToggle'),
                    value: s.quickActions,
                    semanticLabel: l.settingsQuickBar,
                    onChanged: (v) async {
                      final bridge = PlatformBridge.instance;
                      if (v && !await bridge.requestNotifications()) {
                        if (context.mounted) showPdfNovaSnack(context, l.quickBarDenied, actionLabel: l.permOpenSettings, onAction: openAppSettings);
                        return;
                      }
                      ctl.update((s) => s.copyWith(quickActions: v));
                      await bridge.setQuickActions(v ? l : null);
                    },
                  ),
                ),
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
                  subtitle: s.offlineMode ? l.offlineModeBlocked : l.settingsCloudProcessingSub,
                  trailing: StitchToggle(
                    key: const Key('cloudToggle'),
                    value: s.cloudProcessing,
                    semanticLabel: l.settingsCloudProcessing,
                    onChanged: (v) => ctl.update((s) => s.copyWith(processingMode: v ? ProcessingMode.cloud : ProcessingMode.offline)),
                  ),
                  below: _Note(icon: Icons.verified_user_outlined, text: l.settingsCloudNote),
                ),
              ],
            ),
            gap,
            // 2 · Document & Engine Preferences
            StitchSectionLabel(l.settingsSecEngine, trailing: l.settingsOnDeviceOcr, trailingIcon: Icons.psychology_outlined, trailingColor: c.brandStrong),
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
                  subtitle: l.settingsOcrLanguageSub,
                  trailing: StitchValue(ocrLabel(s.ocrLanguage), icon: Icons.unfold_more_rounded),
                  onTap: () => pick(l.settingsOcrLanguage, Icons.translate_rounded, s.ocrLanguage, [
                    for (final lang in OcrLanguage.values) (lang.name, ocrLabel(lang.name)),
                  ], (s, v) => s.copyWith(ocrLanguage: v)),
                ),
                StitchRow(
                  icon: Icons.compress_rounded,
                  title: l.settingsCompression,
                  subtitle: l.settingsCompressionSub,
                  trailing: StitchValue(compLabel(s.compression), icon: Icons.unfold_more_rounded),
                  onTap: () => pick(l.settingsCompression, Icons.compress_rounded, s.compression, [for (final q in CompressionLevel.values) (q, compLabel(q))], (s, v) => s.copyWith(compression: v)),
                ),
                StitchRow(
                  icon: Icons.chrome_reader_mode_outlined,
                  title: l.settingsViewerMode,
                  subtitle: l.settingsViewerModeSub,
                  trailing: StitchValue(viewerLabel(s.viewerMode), icon: Icons.unfold_more_rounded),
                  onTap: () =>
                      pick(l.settingsViewerMode, Icons.chrome_reader_mode_outlined, s.viewerMode, [for (final m in ViewerMode.values) (m, viewerLabel(m))], (s, v) => s.copyWith(viewerMode: v)),
                ),
                StitchRow(
                  icon: Icons.light_mode_outlined,
                  title: l.settingsKeepAwake,
                  subtitle: l.settingsKeepAwakeSub,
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
              ],
            ),
            gap,
            // 3 · Cloud Storage & Sync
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
                    icon: Icon(Icons.tune_rounded, color: c.brandStrong, size: 20),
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
                StitchRow(
                  icon: Icons.folder_special_outlined,
                  title: l.settingsSaveLocation,
                  subtitle: l.settingsSaveLocationSub,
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
            // 4 · AI & Processing (existing AI settings, in the Stitch group style)
            StitchSectionLabel(l.settingsAiFeatures, trailing: aiStatusLabel(l), trailingIcon: Icons.auto_awesome, trailingColor: c.brandStrong),
            StitchCard(
              children: [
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
            // 5 · Document Security & Biometrics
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
                    _ => l.settingsAppLockSub,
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
                // Counts only certificates really imported on this device.
                Consumer(
                  builder: (context, ref, _) {
                    final n = ref.watch(certificatesProvider).value?.length ?? 0;
                    return StitchRow(
                      key: const Key('certRow'),
                      icon: Icons.verified_user_outlined,
                      title: l.settingsCryptoSignatures,
                      badge: StitchBadge('PAdES', tone: n > 0 ? StitchBadgeTone.tertiary : StitchBadgeTone.neutral),
                      subtitle: l.toolCertSignSub,
                      trailing: StitchValue(l.certCount(n)),
                      onTap: () => context.push('/certificates'),
                    );
                  },
                ),
                if (adPrivacy && !premium)
                  StitchRow(
                    icon: Icons.privacy_tip_outlined,
                    title: l.settingsAdPrivacy,
                    subtitle: l.settingsAdPrivacySub,
                    trailing: const StitchValue(''),
                    onTap: () => ref.read(consentServiceProvider).showPrivacyOptions(),
                  ),
              ],
            ),
            gap,
            // 6 · Membership card
            _MembershipCard(premium: premium, credits: credits?.credits ?? AppConfig.freeCreditsOnInstall, docCount: docCount, exports: credits?.lifetimeExports ?? 0, offline: s.offlineMode),
            gap,
            // 7 · Support & Trust
            StitchSectionLabel(l.settingsSecSupport),
            StitchCard(
              children: [
                StitchRow(icon: Icons.support_agent_outlined, title: l.settingsHelp, subtitle: l.settingsHelpSub, trailing: const StitchValue(''), onTap: () => context.push('/settings/help')),
                StitchRow(
                  icon: Icons.policy_outlined,
                  iconColor: c.textSecondary,
                  title: l.settingsPrivacyPolicy,
                  subtitle: l.settingsPrivacyPolicySub,
                  trailing: const StitchValue(''),
                  onTap: () => context.push('/settings/privacy'),
                ),
                StitchRow(
                  icon: Icons.gavel_outlined,
                  iconColor: c.textSecondary,
                  title: l.settingsTerms,
                  trailing: const StitchValue(''),
                  onTap: () => launchUrl(Uri.parse(AppConfig.termsUrl), mode: LaunchMode.externalApplication),
                ),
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
              style: PType.labelSm.copyWith(fontSize: 10, letterSpacing: .5, color: c.textSecondary),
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
              if (percent != null) Text('${(percent! * 100).clamp(0, 100).toStringAsFixed(percent! < .01 ? 1 : 0)}%', style: PType.titleSm.copyWith(color: c.brandStrong)),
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
  const _Note({required this.icon, required this.text});
  final IconData icon;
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
          Expanded(
            child: Text(text, style: PType.bodySm.copyWith(color: c.textSecondary)),
          ),
        ],
      ),
    );
  }
}

/// Stitch accent hue: 24 px swatches, the chosen one ringed.
class _AccentSwatches extends StatelessWidget {
  const _AccentSwatches({required this.value, required this.onChanged});
  final PdfNovaAccent value;
  final ValueChanged<PdfNovaAccent> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Wrap(
      spacing: 2,
      runSpacing: 2,
      alignment: WrapAlignment.end,
      children: [
        for (final a in PdfNovaAccent.values)
          Semantics(
            button: true,
            selected: a == value,
            label: accentName(l, a),
            excludeSemantics: true,
            onTap: () => onChanged(a),
            child: InkResponse(
              onTap: () => onChanged(a),
              radius: 16,
              child: SizedBox.square(
                dimension: 32,
                child: Center(
                  child: AnimatedContainer(
                    duration: PMotion.fast,
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: (dark ? a.dark : a.light).brand,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.card, width: 2),
                      boxShadow: a == value ? [BoxShadow(color: c.brandStrong, spreadRadius: 2)] : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

String accentName(AppLocalizations l, PdfNovaAccent a) => switch (a) {
  PdfNovaAccent.crimson => l.accentCrimson,
  PdfNovaAccent.indigo => l.accentIndigo,
  PdfNovaAccent.violet => l.accentViolet,
  PdfNovaAccent.emerald => l.accentEmerald,
  PdfNovaAccent.blue => l.accentBlue,
  PdfNovaAccent.rose => l.accentRose,
};

/// Light theme backgrounds: soft tints and one gentle gradient, for app screens only (documents keep white pages).
class _BackgroundPicker extends StatelessWidget {
  const _BackgroundPicker({required this.value, required this.onChanged});
  final LightBackground value;
  final ValueChanged<LightBackground> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.settingsBackground, style: PType.titleSm.copyWith(color: c.textPrimary)),
        Text(l.settingsBackgroundSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final b in LightBackground.values)
              Semantics(
                button: true,
                selected: b == value,
                label: backgroundName(l, b),
                excludeSemantics: true,
                onTap: () => onChanged(b),
                child: InkWell(
                  onTap: () => onChanged(b),
                  borderRadius: BorderRadius.circular(PRadius.sm),
                  child: SizedBox(
                    width: 60,
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: PMotion.fast,
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: b.canvas,
                            gradient: b.gradient,
                            borderRadius: BorderRadius.circular(PRadius.sm),
                            border: Border.all(color: b == value ? c.brandStrong : c.outlineVariant, width: b == value ? 2.5 : 1),
                          ),
                          child: b == value ? Icon(Icons.check_rounded, color: c.brandStrong) : null,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          backgroundName(l, b),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: PType.labelSm.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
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
  LightBackground.twilight => l.bgGradient,
};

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
    await ref.read(documentRepositoryProvider).clearTemporaryFiles();
    await ThumbnailCache.instance.clear();
    await _refresh();
    if (!mounted) return;
    setState(() => _busy = false);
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
          subtitle: size == null ? l.settingsStorageCleanerSub : '${l.settingsStorageSub(formatBytes(size))} · ${l.settingsStorageCleanerSub}',
          trailing: roomy ? button : null,
          below: roomy ? null : Align(alignment: AlignmentDirectional.centerStart, child: button),
        );
      },
    );
  }
}
