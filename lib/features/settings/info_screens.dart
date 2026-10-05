import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/utilities/l10n_x.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final faqs = [(l.helpFaqOpen, l.helpFaqOpenA), (l.helpFaqCredits, l.helpFaqCreditsA), (l.helpFaqPrivacy, l.helpFaqPrivacyA), (l.helpFaqRedact, l.helpFaqRedactA)];
    return Scaffold(
      appBar: PdfNovaFlowHeader(title: l.helpTitle),
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          for (final (q, a) in faqs)
            Padding(
              padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
              child: PdfNovaCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  title: Text(q, style: PType.titleMd.copyWith(color: c.textPrimary)),
                  childrenPadding: const EdgeInsets.fromLTRB(PSpace.md, 0, PSpace.md, PSpace.md),
                  children: [Text(a, style: PType.bodyMd.copyWith(color: c.textSecondary))],
                ),
              ),
            ),
          const SizedBox(height: PSpace.lg),
          PdfNovaSecondaryButton(
            label: l.helpContact,
            icon: Icons.mail_outline_rounded,
            onPressed: () => launchUrl(Uri(scheme: 'mailto', path: AppConfig.supportEmail, query: 'subject=PDF%20NOVA%20support')),
          ),
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Scaffold(
      appBar: PdfNovaFlowHeader(title: l.aboutTitle),
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          const SizedBox(height: PSpace.lg),
          const Center(child: PdfNovaBrandMark(size: 96)),
          const SizedBox(height: PSpace.md),
          Center(
            child: Text(l.appName, style: PType.headlineLg.copyWith(color: c.textPrimary)),
          ),
          Center(
            child: Text(l.settingsVersion('1.0.0'), style: PType.bodySm.copyWith(color: c.textTertiary)),
          ),
          const SizedBox(height: PSpace.lg),
          Text(
            l.aboutBody,
            textAlign: TextAlign.center,
            style: PType.bodyMd.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: PSpace.xl),
          PdfNovaSettingsGroup(
            children: [
              PdfNovaSettingsTile(
                icon: Icons.description_outlined,
                title: l.aboutLicenses,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: l.appName,
                  applicationIcon: const Padding(padding: EdgeInsets.all(8), child: PdfNovaBrandMark(size: 48)),
                ),
              ),
              PdfNovaSettingsTile(
                icon: Icons.gavel_outlined,
                title: l.settingsTerms,
                onTap: () => launchUrl(Uri.parse(AppConfig.termsUrl), mode: LaunchMode.externalApplication),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// In-app privacy summary; full policy is hosted (AppConfig.privacyPolicyUrl).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    Widget point(IconData icon, String title, String body) => Padding(
      padding: const EdgeInsets.only(bottom: PSpace.md),
      child: PdfNovaCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PdfNovaIconTile(icon: icon, color: c.success, size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: PType.titleMd.copyWith(color: c.textPrimary)),
                  const SizedBox(height: 4),
                  Text(body, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      appBar: PdfNovaFlowHeader(title: l.settingsPrivacyPolicy),
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          point(Icons.phonelink_lock_outlined, l.onbPrivacyTitle, l.onbPrivacyBody),
          point(Icons.cloud_off_outlined, l.settingsCloudProcessing, l.settingsCloudNote),
          point(Icons.policy_outlined, l.settingsAiRetention, l.settingsAiRetentionValue),
          point(Icons.help_outline_rounded, l.helpFaqPrivacy, l.helpFaqPrivacyA),
          const SizedBox(height: PSpace.md),
          PdfNovaSecondaryButton(
            label: l.settingsPrivacyPolicy,
            icon: Icons.open_in_new_rounded,
            onPressed: () => launchUrl(Uri.parse(AppConfig.privacyPolicyUrl), mode: LaunchMode.externalApplication),
          ),
        ],
      ),
    );
  }
}
