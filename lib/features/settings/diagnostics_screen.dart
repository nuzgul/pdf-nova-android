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
        'Rewarded ad unit',
        AppConfig.usingTestAds ? _State.test : _State.ok,
        AppConfig.usingTestAds ? 'Google test unit' : 'Production unit set',
        '--dart-define=PDFNOVA_ADMOB_REWARDED_ID=ca-app-pub-…/… (release only).',
      ),
      (
        'Interstitial ad unit',
        AppConfig.interstitialUnitId == null ? _State.missing : (AppConfig.usingTestAds ? _State.test : _State.ok),
        AppConfig.usingTestAds ? 'Google test unit' : 'Production unit set',
        '--dart-define=PDFNOVA_ADMOB_INTERSTITIAL_ID=ca-app-pub-…/… (release only).',
      ),
      ('AdMob app id', _State.test, 'Manifest placeholder admobAppId', 'Gradle property: -PadmobAppId=ca-app-pub-…~… (defaults to Google\'s test app id).'),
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
                      SelectableText(status, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                      const SizedBox(height: 6),
                      SelectableText(requirement, style: PType.labelMd.copyWith(color: c.textTertiary)),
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
