import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';
import '../../core/utilities/l10n_x.dart';
import '../../core/utilities/support_mail.dart';
import '../../core/utilities/legal_links.dart';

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
        padding: EdgeInsets.fromLTRB(PSpace.margin, PSpace.margin, PSpace.margin, PSpace.margin + MediaQuery.paddingOf(context).bottom),
        children: [
          for (final (q, a) in faqs)
            Padding(
              padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
              child: PdfNovaCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  expansionAnimationStyle: AnimationStyle(duration: PMotion.of(context, PMotion.expand), curve: PMotion.expandCurve),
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
            onPressed: () => mailSupport(context, 'Support'),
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
        padding: EdgeInsets.fromLTRB(PSpace.margin, PSpace.margin, PSpace.margin, PSpace.margin + MediaQuery.paddingOf(context).bottom),
        children: [
          const SizedBox(height: PSpace.lg),
          const Center(child: PdfNovaLogo(height: 72)),
          const SizedBox(height: PSpace.md),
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
                onTap: () => openLegalPage(context, LegalPage.terms),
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
        padding: EdgeInsets.fromLTRB(PSpace.margin, PSpace.margin, PSpace.margin, PSpace.margin + MediaQuery.paddingOf(context).bottom),
        children: [
          point(Icons.phonelink_lock_outlined, l.onbPrivacyTitle, l.onbPrivacyBody),
          point(Icons.cloud_off_outlined, l.settingsCloudProcessing, l.settingsCloudNote),
          point(Icons.policy_outlined, l.settingsAiRetention, l.settingsAiRetentionValue),
          point(Icons.help_outline_rounded, l.helpFaqPrivacy, l.helpFaqPrivacyA),
          const SizedBox(height: PSpace.md),
          PdfNovaSecondaryButton(
            label: l.settingsPrivacyPolicy,
            icon: Icons.open_in_new_rounded,
            onPressed: () => openLegalPage(context, LegalPage.privacy),
          ),
        ],
      ),
    );
  }
}
