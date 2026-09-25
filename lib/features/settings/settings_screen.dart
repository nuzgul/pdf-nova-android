import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/ai/ai_transports.dart';
import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/providers.dart';
import '../../core/settings/app_settings.dart';
import '../../core/services/platform_bridge.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../files/document_thumbnail.dart';
import '../premium/main_top_bar.dart';

final _docCountProvider = StreamProvider.autoDispose((ref) => ref.watch(documentRepositoryProvider).watchCounts().map((m) => m[DocFilter.all] ?? 0));
final _adPrivacyRequiredProvider = FutureProvider.autoDispose((ref) => ref.watch(consentServiceProvider).privacyOptionsRequired().catchError((_) => false));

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

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<T?> _choose<T>(BuildContext context, {required String title, required IconData icon, required T current, required List<(T, String)> options}) {
    return showPaperlySheet<T>(
      context,
      builder: (ctx) => PaperlySheetBody(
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

    String viewerLabel(ViewerMode m) => switch (m) {
      ViewerMode.continuous => l.viewerContinuous,
      ViewerMode.horizontal => l.viewerHorizontal,
      ViewerMode.single => l.viewerSingle,
    };
    String scanLabel(ScanQuality q) => switch (q) {
      ScanQuality.standard => l.scanQualityStandard,
      ScanQuality.high => l.scanQualityHigh,
      ScanQuality.max => l.scanQualityMax,
    };
    String compLabel(CompressionLevel c) => switch (c) {
      CompressionLevel.light => l.compressionLight,
      CompressionLevel.balanced => l.compressionBalanced,
      CompressionLevel.maximum => l.compressionMaximum,
    };
    String ocrLabel(String code) => code == 'auto' ? l.ocrAuto : languageName(l, code);

    Widget section(String title, {IconData? icon, String? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(4, PSpace.xl, 4, PSpace.gutterSm),
      child: Row(
        children: [
          if (icon != null) ...[Icon(icon, size: 18, color: c.brand), const SizedBox(width: 10)],
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title.toUpperCase(),
                style: PType.labelMd.copyWith(color: c.textSecondary, letterSpacing: 1.2, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing,
              style: PType.labelMd.copyWith(color: c.successOn, fontWeight: FontWeight.w600),
            ),
        ],
      ),
    );

    return Scaffold(
      appBar: MainTopBar(section: l.navSettings),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.md, PSpace.margin, 140),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(l.settingsTitle, style: PType.displayLg.copyWith(color: c.textPrimary, fontSize: 30)),
                    ),
                    const SizedBox(height: 4),
                    Text(l.settingsSubtitle, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              PaperlyTag(premium ? l.settingsPlanPro : l.settingsPlanFree, icon: Icons.verified_outlined, tone: premium ? TagTone.premium : TagTone.brand),
            ],
          ),
          const SizedBox(height: PSpace.lg),
          // Plan card
          PaperlyCard(
            padding: const EdgeInsets.all(PSpace.md),
            child: Column(
              children: [
                Row(
                  children: [
                    const PaperlyBrandMark(size: 56),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(premium ? l.profilePlanPremium : l.profilePlanFree, style: PType.headlineSm.copyWith(color: c.textPrimary)),
                          Text(premium ? l.settingsPremiumActive : l.profileCredits(credits?.credits ?? AppConfig.freeCreditsOnInstall), style: PType.bodySm.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                    PaperlySecondaryButton(label: premium ? l.settingsManage : l.settingsUpgrade, expand: false, foreground: c.brand, onPressed: () => context.push('/premium')),
                  ],
                ),
                const SizedBox(height: PSpace.md),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.input)),
                  child: Row(
                    children: [
                      _Stat(label: l.settingsStatDocs, value: '$docCount'),
                      _Stat(label: l.settingsStatExports, value: '${credits?.lifetimeExports ?? 0}', color: c.brand),
                      _Stat(label: l.settingsStatCloud, value: s.aiConsent || s.cloudConversionConsent ? l.settingsStatCloudOn : l.settingsStatCloudValue, color: c.success),
                    ],
                  ),
                ),
              ],
            ),
          ),
          section(l.settingsAppearance, icon: Icons.palette_outlined),
          PaperlyCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.settingsTheme, style: PType.titleMd.copyWith(color: c.textPrimary)),
                const SizedBox(height: PSpace.gutterSm),
                PaperlySegmented<ThemeMode>(
                  value: s.themeMode,
                  onChanged: (m) => ctl.update((s) => s.copyWith(themeMode: m)),
                  segments: [
                    (value: ThemeMode.system, label: l.themeSystem, icon: Icons.desktop_windows_outlined),
                    (value: ThemeMode.light, label: l.themeLight, icon: Icons.light_mode_outlined),
                    (value: ThemeMode.dark, label: l.themeDark, icon: Icons.dark_mode_outlined),
                  ],
                ),
              ],
            ),
          ),
          section(l.settingsDocuments, icon: Icons.document_scanner_outlined),
          PaperlySettingsGroup(
            children: [
              PaperlySettingsTile(
                icon: Icons.chrome_reader_mode_outlined,
                title: l.settingsViewerMode,
                value: viewerLabel(s.viewerMode),
                onTap: () async {
                  final v = await _choose(
                    context,
                    title: l.settingsViewerMode,
                    icon: Icons.chrome_reader_mode_outlined,
                    current: s.viewerMode,
                    options: [for (final m in ViewerMode.values) (m, viewerLabel(m))],
                  );
                  if (v != null) ctl.update((s) => s.copyWith(viewerMode: v));
                },
              ),
              PaperlySettingsTile(
                icon: Icons.folder_special_outlined,
                title: l.settingsSaveLocation,
                value: s.saveCopyToDownloads ? l.settingsSaveLocationBoth : l.settingsSaveLocationValue,
                onTap: () async {
                  final v = await _choose<bool>(
                    context,
                    title: l.settingsSaveLocation,
                    icon: Icons.folder_special_outlined,
                    current: s.saveCopyToDownloads,
                    options: [(false, l.settingsSaveLocationValue), (true, l.settingsSaveLocationBoth)],
                  );
                  if (v == null || !context.mounted) return;
                  if (v && await PlatformBridge.instance.sdkInt() < 29) {
                    if (context.mounted) showPaperlySnack(context, l.settingsNeedsAndroid10);
                    return;
                  }
                  ctl.update((s) => s.copyWith(saveCopyToDownloads: v));
                },
              ),
              PaperlySettingsTile(
                icon: Icons.photo_camera_outlined,
                title: l.settingsScanQuality,
                value: scanLabel(s.scanQuality),
                onTap: () async {
                  final v = await _choose(
                    context,
                    title: l.settingsScanQuality,
                    icon: Icons.photo_camera_outlined,
                    current: s.scanQuality,
                    options: [for (final q in ScanQuality.values) (q, scanLabel(q))],
                  );
                  if (v != null) ctl.update((s) => s.copyWith(scanQuality: v));
                },
              ),
              PaperlySettingsTile(
                icon: Icons.compress_rounded,
                title: l.settingsCompression,
                value: compLabel(s.compression),
                onTap: () async {
                  final v = await _choose(
                    context,
                    title: l.settingsCompression,
                    icon: Icons.compress_rounded,
                    current: s.compression,
                    options: [for (final q in CompressionLevel.values) (q, compLabel(q))],
                  );
                  if (v != null) ctl.update((s) => s.copyWith(compression: v));
                },
              ),
              PaperlySettingsTile(
                icon: Icons.translate_rounded,
                title: l.settingsOcrLanguage,
                value: ocrLabel(s.ocrLanguage),
                onTap: () async {
                  final v = await _choose(
                    context,
                    title: l.settingsOcrLanguage,
                    icon: Icons.translate_rounded,
                    current: s.ocrLanguage,
                    options: [
                      for (final code in const ['auto', 'en', 'fr', 'ar']) (code, ocrLabel(code)),
                    ],
                  );
                  if (v != null) ctl.update((s) => s.copyWith(ocrLanguage: v));
                },
              ),
            ],
          ),
          section(l.settingsReading, icon: Icons.menu_book_outlined),
          PaperlySettingsGroup(
            children: [
              PaperlySettingsTile(
                icon: Icons.light_mode_outlined,
                title: l.settingsKeepAwake,
                trailing: Switch(
                  value: s.keepScreenAwake,
                  onChanged: (v) => ctl.update((s) => s.copyWith(keepScreenAwake: v)),
                ),
              ),
              PaperlySettingsTile(
                icon: Icons.nightlight_outlined,
                title: l.settingsNightReading,
                subtitle: l.settingsNightReadingSub,
                trailing: Switch(
                  value: s.nightReading,
                  onChanged: (v) => ctl.update((s) => s.copyWith(nightReading: v)),
                ),
              ),
            ],
          ),
          section(l.settingsPrivacy, icon: Icons.shield_outlined, trailing: l.settingsLocalFirst),
          PaperlySettingsGroup(
            children: [
              Column(
                children: [
                  PaperlySettingsTile(
                    icon: Icons.cloud_off_outlined,
                    title: l.settingsCloudProcessing,
                    subtitle: l.settingsCloudProcessingSub,
                    trailing: Switch(
                      value: s.aiConsent || s.cloudConversionConsent,
                      onChanged: (v) => ctl.update((s) => s.copyWith(aiConsent: v, cloudConversionConsent: v)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(PSpace.md, 0, PSpace.md, PSpace.md),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: c.aiTint, borderRadius: BorderRadius.circular(PRadius.input)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.verified_user_outlined, size: 18, color: c.success),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(l.settingsCloudNote, style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              PaperlySettingsTile(
                icon: Icons.auto_delete_outlined,
                title: l.settingsAutoPurge,
                subtitle: l.settingsAutoPurgeSub,
                trailing: Switch(
                  value: s.autoPurgeTemp,
                  onChanged: (v) => ctl.update((s) => s.copyWith(autoPurgeTemp: v)),
                ),
              ),
              const _StorageFootprintTile(),
              PaperlySettingsTile(
                icon: Icons.category_outlined,
                title: l.settingsSmartCategories,
                subtitle: l.settingsSmartCategoriesSub,
                trailing: Switch(
                  value: s.smartCategories,
                  onChanged: (v) => ctl.update((s) => s.copyWith(smartCategories: v)),
                ),
              ),
              if (adPrivacy && !premium)
                PaperlySettingsTile(icon: Icons.privacy_tip_outlined, title: l.settingsAdPrivacy, subtitle: l.settingsAdPrivacySub, onTap: () => ref.read(consentServiceProvider).showPrivacyOptions()),
            ],
          ),
          section(l.settingsAiFeatures, icon: Icons.auto_awesome),
          PaperlySettingsGroup(
            children: [
              PaperlySettingsTile(
                icon: Icons.cloud_outlined,
                title: l.settingsCloudAi,
                value: aiStatusLabel(l),
                iconColor: c.brand,
                onTap: () => showPaperlySheet<void>(
                  context,
                  builder: (ctx) => PaperlySheetBody(
                    icon: Icons.cloud_outlined,
                    title: l.settingsCloudAi,
                    message: l.settingsCloudAiInfo,
                    primary: PaperlySecondaryButton(label: l.commonClose, onPressed: () => Navigator.pop(ctx)),
                  ),
                ),
              ),
              PaperlySettingsTile(
                icon: Icons.manage_search_rounded,
                title: l.settingsLocalSearch,
                value: l.settingsAvailable,
                iconColor: c.success,
                trailing: Icon(Icons.check_circle_rounded, color: c.success, size: 20),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(PSpace.md, 0, PSpace.md, PSpace.md),
                child: Text(l.settingsAiExplain, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ),
              PaperlySettingsTile(icon: Icons.policy_outlined, title: l.settingsAiRetention, iconColor: c.success, onTap: () => context.push('/settings/privacy')),
              PaperlySettingsTile(
                icon: Icons.school_outlined,
                title: l.settingsAiRetentionValue,
                iconColor: c.success,
                trailing: Icon(Icons.check_rounded, color: c.success),
              ),
              if (s.aiConsent) PaperlySettingsTile(icon: Icons.restart_alt_rounded, title: l.settingsAiConsentReset, onTap: () => ctl.update((s) => s.copyWith(aiConsent: false))),
            ],
          ),
          section(l.settingsPremiumState, icon: Icons.workspace_premium_outlined),
          PaperlySettingsGroup(
            children: [
              PaperlySettingsTile(
                icon: Icons.workspace_premium_outlined,
                title: premium ? l.profilePlanPremium : l.profilePlanFree,
                subtitle: premium ? l.settingsPremiumActive : l.profileCredits(credits?.credits ?? 0),
                iconColor: c.premium,
                onTap: () => context.push('/premium'),
              ),
              if (kDebugMode)
                PaperlySettingsTile(
                  icon: Icons.bug_report_outlined,
                  title: l.settingsDebugPremium,
                  trailing: Switch(value: premium, onChanged: (v) => ref.read(entitlementServiceProvider).debugSetPremium(v)),
                ),
            ],
          ),
          section(l.settingsGeneral, icon: Icons.info_outline_rounded),
          PaperlySettingsGroup(
            children: [
              PaperlySettingsTile(
                icon: Icons.translate_rounded,
                title: l.settingsLanguage,
                value: languageName(l, s.localeCode),
                onTap: () async {
                  final v = await _choose<String>(
                    context,
                    title: l.settingsLanguage,
                    icon: Icons.translate_rounded,
                    current: s.localeCode ?? '',
                    options: [('', l.settingsLanguageSystem), for (final code in AppLocalizations.supportedLocales.map((e) => e.languageCode)) (code, languageName(l, code))],
                  );
                  if (v != null) ctl.update((s) => s.copyWith(localeCode: () => v.isEmpty ? null : v));
                },
              ),
              PaperlySettingsTile(icon: Icons.support_agent_outlined, title: l.settingsHelp, onTap: () => context.push('/settings/help')),
              PaperlySettingsTile(icon: Icons.privacy_tip_outlined, title: l.settingsPrivacyPolicy, onTap: () => context.push('/settings/privacy')),
              PaperlySettingsTile(
                icon: Icons.gavel_outlined,
                title: l.settingsTerms,
                onTap: () => launchUrl(Uri.parse(AppConfig.termsUrl), mode: LaunchMode.externalApplication),
              ),
              PaperlySettingsTile(icon: Icons.info_outline_rounded, title: l.settingsAbout, onTap: () => context.push('/settings/about')),
              // Debug/profile builds only: configuration checklist (never shown to users of a release build).
              if (!kReleaseMode) PaperlySettingsTile(icon: Icons.developer_mode_outlined, title: 'Developer diagnostics', onTap: () => context.push('/dev/diagnostics')),
            ],
          ),
          const SizedBox(height: PSpace.xl),
          Center(
            child: Column(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(color: c.success, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 8),
                    Text(l.settingsVersion('1.0.0'), style: PType.labelMd.copyWith(color: c.successOn)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  l.settingsFooter,
                  textAlign: TextAlign.center,
                  style: PType.labelSm.copyWith(color: c.textTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color});
  final String label;
  final String value;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: PType.labelSm.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(value, style: PType.metric.copyWith(fontSize: 20, color: color ?? c.textPrimary)),
        ],
      ),
    );
  }
}

class _StorageFootprintTile extends ConsumerStatefulWidget {
  const _StorageFootprintTile();
  @override
  ConsumerState<_StorageFootprintTile> createState() => _StorageFootprintTileState();
}

class _StorageFootprintTileState extends ConsumerState<_StorageFootprintTile> {
  bool _busy = false;
  int? _size;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final size = await (await ref.read(documentRepositoryProvider).tempFiles()).sizeBytes();
    if (mounted) setState(() => _size = size);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return PaperlySettingsTile(
      icon: Icons.cleaning_services_outlined,
      iconColor: c.error,
      title: l.settingsStorage,
      subtitle: _size == null ? null : l.settingsStorageSub(formatBytes(_size!)),
      trailing: PaperlySecondaryButton(
        label: l.settingsClear,
        icon: Icons.delete_sweep_outlined,
        expand: false,
        onPressed: _busy
            ? null
            : () async {
                setState(() => _busy = true);
                final freed = await ref.read(documentRepositoryProvider).clearTemporaryFiles();
                await ThumbnailCache.instance.clear();
                if (!mounted) return;
                setState(() => _busy = false);
                _refresh();
                showPaperlySnack(this.context, l.settingsCleared(formatBytes(freed)));
              },
      ),
    );
  }
}
