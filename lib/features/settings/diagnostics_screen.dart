import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/ai/ai_transports.dart';
import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';

enum _State { ok, test, missing }

/// Developer diagnostics (debug/profile builds only; the route isn't registered in release).
/// English-only on purpose: it's a checklist for whoever configures the build, not a user screen.
/// Every row: service · status · exactly what to provide (see docs/AI_SETUP_REQUIRED.md, docs/CLOUD_SETUP.md).
class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final backend = AppConfig.aiBaseUrl;
    final rows = <(String, _State, String, String)>[
      ('Build', kReleaseMode ? _State.ok : _State.test, kReleaseMode ? 'release' : (kProfileMode ? 'profile' : 'debug'), 'Release builds never read developer AI keys and never serve test ads.'),
      (
        'Cloud AI (production)',
        backend.isEmpty ? _State.missing : _State.ok,
        backend.isEmpty ? 'Not configured' : backend,
        '--dart-define=PDFNOVA_API_BASE_URL=https://api.your-domain.com (PDF NOVA backend holding the model key).',
      ),
      (
        'Cloud AI (developer key)',
        DevAiConfig.enabled ? _State.test : _State.missing,
        DevAiConfig.enabled ? '${DevAiConfig.vendor.name} · ${DevAiConfig.model} — INSECURE, debug only' : 'Not set',
        '--dart-define=PDFNOVA_DEV_AI_PROVIDER=anthropic|openai|gemini --dart-define=PDFNOVA_DEV_AI_KEY=… [--dart-define=PDFNOVA_DEV_AI_MODEL=…]. Never for release.',
      ),
      (
        'Cloud conversion',
        FeatureFlags.enableCloudConversion ? _State.ok : _State.missing,
        FeatureFlags.enableCloudConversion ? '$backend/v1/convert' : 'Not configured (local DOCX/XLSX/PPTX → PDF still works)',
        'Same PDFNOVA_API_BASE_URL; backend runs a LibreOffice/Gotenberg converter (docs/CLOUD_SETUP.md).',
      ),
      (
        'Ad environment',
        AdConfig.environment == AdEnvironment.production ? _State.ok : _State.test,
        AdConfig.environment.name,
        'dev = debug build (Google sample units) · qa = qa flavor release · production = prod flavor release (lib/core/config/app_config.dart AdConfig).',
      ),
      // Never the raw ids, only whether each one is set: an id shown as selectable text could be sent to the browser.
      for (final (name, id, define) in [
        ('Native slot unit', AdConfig.ids.slotId, 'PDFNOVA_ADMOB_NATIVE_ID'),
        ('Native panel unit', AdConfig.ids.panelId, 'PDFNOVA_ADMOB_NATIVE_PANEL_ID'),
        ('Rewarded unit (documents)', AdConfig.ids.documentRewardedId, 'PDFNOVA_ADMOB_REWARDED_ID'),
        ('Rewarded unit (AI)', AdConfig.ids.aiRewardedId, 'PDFNOVA_ADMOB_REWARDED_AI_ID'),
        ('Interstitial unit', AdConfig.ids.interstitialId, 'PDFNOVA_ADMOB_INTERSTITIAL_ID'),
        ('Interstitial unit (before OCR)', AdConfig.ids.ocrInterstitialId, 'PDFNOVA_ADMOB_INTERSTITIAL_OCR_ID'),
      ])
        (
          name,
          id == null ? _State.missing : (AdConfig.isSampleId(id) ? _State.test : _State.ok),
          id == null ? 'Not set (no ad of this type)' : (AdConfig.isSampleId(id) ? 'Google sample unit' : 'Real unit set'),
          'ADMOB_REAL_IDS block in app_config.dart, or --dart-define=$define=….',
        ),
      ('AdMob app id', _State.ok, 'Gradle realAdmobAppId', 'android/app/build.gradle.kts (ADMOB_REAL_IDS); -PadmobAppId=… overrides it.'),
      ('AdMob test devices', AdConfig.testDeviceIds.isEmpty ? _State.missing : _State.ok, '${AdConfig.testDeviceIds.length} registered', '--dart-define=PDFNOVA_ADMOB_TEST_DEVICES=<id from the SDK log>,… (qa phones).'),
      ('Consent (UMP)', _State.ok, 'SDK integrated', 'Create the GDPR/US-states messages in AdMob → Privacy & messaging for the production app.'),
      (
        'Billing (Premium)',
        FeatureFlags.enablePremium ? _State.ok : _State.missing,
        FeatureFlags.enablePremium ? 'Product ids set' : 'Not configured (no prices shown)',
        '--dart-define=PDFNOVA_PRO_MONTHLY_ID=… --dart-define=PDFNOVA_PRO_YEARLY_ID=… (subscriptions created in Play Console).',
      ),
      ('OCR (Latin)', _State.ok, 'ML Kit, on-device', 'Nothing to provide.'),
      ('OCR (Arabic)', _State.ok, 'Tesseract ara+eng (bundled tessdata)', 'Nothing to provide.'),
      ('Local AI', _State.ok, 'Document analyzer, tasks, search — on-device', 'Nothing to provide.'),
      ('Privacy policy', _State.ok, AppConfig.privacyPolicyUrl, '--dart-define=PDFNOVA_PRIVACY_URL=… before publishing.'),
    ];
    return Scaffold(
      appBar: const PdfNovaFlowHeader(title: 'Developer diagnostics'),
      body: ListView.separated(
        padding: const EdgeInsets.all(PSpace.md),
        itemCount: rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: PSpace.sm),
        itemBuilder: (context, i) {
          final (service, state, status, requirement) = rows[i];
          final (icon, color) = switch (state) {
            _State.ok => (Icons.check_circle_rounded, c.success),
            _State.test => (Icons.science_outlined, c.warning),
            _State.missing => (Icons.radio_button_unchecked_rounded, c.textTertiary),
          };
          return PdfNovaCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(service, style: PType.titleMd),
                      const SizedBox(height: 2),
                      Text(status, style: PType.bodyMd.copyWith(color: c.textSecondary)), // plain text: no selection menu that sends ids / URLs to a browser
                      const SizedBox(height: 6),
                      Text(requirement, style: PType.labelMd.copyWith(color: c.textTertiary)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
