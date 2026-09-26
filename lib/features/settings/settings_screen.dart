import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../files/save_location.dart';
import '../../core/files/output_folders.dart';
import '../../core/ai/ai_transports.dart';
import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/providers.dart';
import '../../core/settings/app_settings.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../app/app_lock_gate.dart';
import '../../core/ocr/ocr_service.dart';
import '../../core/security/app_lock.dart';
import '../files/document_thumbnail.dart';
import '../ocr/ocr_language.dart';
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
    String ocrLabel(String code) => ocrLanguageLabel(l, ocrLanguageFromSetting(code));
    final lock = ref.watch(lockSupportProvider).value;
    final canLock = lock == LockSupport.biometrics || lock == LockSupport.deviceCredential;

    Widget section(String title, {IconData? icon, String? trailing}) => Padding(
      padding: const EdgeInsets.fromLTRB(4, PSpace.xl, 4, PSpace.gutterSm),
      child: Row(
        children: [
          if (icon != null) ...[Icon(icon, size: 18, color: c.brand), const SizedBox(width: 10)],
          Expanded(
            child: Semantics(
              header: true,
              child: PaperlyFitText(
                title.toUpperCase(),
                maxLines: 2,
                minScale: .8,
                style: PType.labelMd.copyWith(color: c.textSecondary, letterSpacing: 1.2, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          if (trailing != null)
            Flexible(
              flex: 0,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .3),
                child: PaperlyFitText(
                  trailing,
                  style: PType.labelMd.copyWith(color: c.successOn, fontWeight: FontWeight.w600),
                ),
              ),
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
                      child: PaperlyFitText(l.settingsTitle, minScale: .7, style: PType.displayLg.copyWith(color: c.textPrimary, fontSize: 30)),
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, box) {
                    final plan = Row(
                      children: [
                        const PaperlyBrandMark(size: 48),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              PaperlyFitText(premium ? l.profilePlanPremium : l.profilePlanFree, style: PType.headlineSm.copyWith(color: c.textPrimary)),
                              Text(premium ? l.settingsPremiumActive : l.profileCredits(credits?.credits ?? AppConfig.freeCreditsOnInstall), style: PType.bodySm.copyWith(color: c.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    );
                    final button = PaperlySecondaryButton(label: premium ? l.settingsManage : l.settingsUpgrade, expand: false, foreground: c.brand, onPressed: () => context.push('/premium'));
                    // The button goes under the plan when both don't fit side by side (narrow phone, large text).
                    final roomy = box.maxWidth >= 290 * MediaQuery.textScalerOf(context).scale(14) / 14;
                    return roomy
                        ? Row(
                            children: [
                              Expanded(child: plan),
                              const SizedBox(width: 8),
                              button,
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              plan,
                              const SizedBox(height: PSpace.sm),
                              button,
                            ],
                          );
                  },
                ),
                const SizedBox(height: PSpace.md),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                  decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.input)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Stat(label: l.settingsStatDocs, value: '$docCount'),
                      _Stat(label: l.settingsStatExports, value: '${credits?.lifetimeExports ?? 0}', color: c.brand),
                      _Stat(label: l.settingsStatCloud, value: s.aiConsent || s.cloudConversionConsent ? l.settingsStatCloudOn : l.settingsStatCloudValue, color: c.success, word: true),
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
                const SizedBox(height: PSpace.md),
                const Divider(),
                const SizedBox(height: PSpace.md),
                _AccentPicker(
                  value: s.accent,
                  onChanged: (a) => ctl.update((s) => s.copyWith(accent: a)),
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
                value: saveLocationLabel(s) ?? l.settingsSaveLocationAppOnly,
                onTap: () => showSaveLocationSheet(context, ref),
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
                    options: [for (final lang in OcrLanguage.values) (lang.name, ocrLabel(lang.name))],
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
              PaperlySettingsTile(
                icon: Icons.fingerprint_rounded,
                iconColor: c.brand,
                title: l.settingsAppLock,
                subtitle: switch (lock) {
                  LockSupport.deviceCredential => l.settingsAppLockCredential,
                  LockSupport.notEnrolled => l.settingsAppLockNotEnrolled,
                  LockSupport.unavailable => l.settingsAppLockUnavailable,
                  _ => l.settingsAppLockSub,
                },
                trailing: Switch(
                  value: s.appLock && canLock,
                  onChanged: canLock
                      ? (v) async {
                          // Turning it on proves the unlock works first, so nobody locks themselves out.
                          if (v && !await ref.read(appLockAuthProvider).authenticate(l.appLockReason)) return;
                          ctl.update((s) => s.copyWith(appLock: v));
                        }
                      : null,
                ),
              ),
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
                            child: PaperlyFitText(l.settingsCloudNote, maxLines: 12, minScale: .85, style: PType.bodySm.copyWith(color: c.textSecondary)),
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
  const _Stat({required this.label, required this.value, this.color, this.word = false});
  final String label;
  final String value;
  final Color? color;
  final bool word; // a status word ("On consent"), not a number: smaller, and never broken mid-word

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            PaperlyFitText(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              style: PType.labelSm.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: 4),
            PaperlyFitText(
              value,
              maxLines: word ? 2 : 1,
              minScale: .7,
              textAlign: TextAlign.center,
              style: PType.metric.copyWith(fontSize: word ? 15 : 20, color: color ?? c.textPrimary, height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

/// Settings → Appearance → Accent tint: small round swatches; the choice recolours the interface, never documents.
class _AccentPicker extends StatelessWidget {
  const _AccentPicker({required this.value, required this.onChanged});
  final PaperlyAccent value;
  final ValueChanged<PaperlyAccent> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final title = Row(
      children: [
        PaperlyIconTile(icon: Icons.brush_rounded, size: 40, color: c.brand),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.settingsAccent, style: PType.titleMd.copyWith(color: c.textPrimary)),
              Text(accentName(l, value), style: PType.bodySm.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
      ],
    );
    final swatches = Wrap(
      spacing: 4,
      children: [
        for (final a in PaperlyAccent.values)
          Semantics(
            button: true,
            selected: a == value,
            label: accentName(l, a),
            excludeSemantics: true,
            child: InkResponse(
              onTap: () => onChanged(a),
              radius: 22,
              child: SizedBox.square(
                dimension: 40,
                child: Center(
                  child: AnimatedContainer(
                    duration: PMotion.fast,
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: (dark ? a.dark : a.light).brand,
                      shape: BoxShape.circle,
                      border: Border.all(color: a == value ? c.textPrimary.withValues(alpha: .7) : Colors.transparent, width: 2),
                    ),
                    child: a == value ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= 420
          ? Row(
              children: [
                Expanded(child: title),
                swatches,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                title,
                const SizedBox(height: PSpace.sm),
                swatches,
              ],
            ),
    );
  }
}

String accentName(AppLocalizations l, PaperlyAccent a) => switch (a) {
  PaperlyAccent.indigo => l.accentIndigo,
  PaperlyAccent.violet => l.accentViolet,
  PaperlyAccent.emerald => l.accentEmerald,
  PaperlyAccent.blue => l.accentBlue,
  PaperlyAccent.rose => l.accentRose,
};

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
