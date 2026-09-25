import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ai/ai_service.dart';
import '../../core/ai/doc_index.dart';
import '../../core/config/app_config.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/ocr/searchable_pdf.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../scan_review/scan_export_screen.dart' show scanOcrProvider;
import '../viewer/password_sheet.dart';
import 'ai_assistant_screen.dart' show cloudAiProvider;

/// Reads the text of [docs] (asking for passwords as needed) into an [AiCorpus]. Scanned pages without a text layer
/// are read with on-device OCR ([onOcr] reports its progress). Documents whose password prompt is cancelled are
/// left out; returns the documents actually loaded alongside the corpus.
Future<(AiCorpus, List<Document>)?> loadCorpus(BuildContext context, List<Document> docs, {void Function()? onPage, void Function(int done, int total)? onOcr}) async {
  final ocr = ProviderScope.containerOf(context, listen: false).read(scanOcrProvider);
  final pageTexts = <List<String>>[];
  final kept = <Document>[];
  for (final d in docs) {
    String? pw;
    if (d.encrypted) {
      if (!context.mounted) return null;
      pw = await askPdfPassword(context, d.path);
      if (pw == null) continue;
    }
    pageTexts.add(await pageTextsWithOcr(d.path, password: pw, ocr: ocr, onText: (_, _) => onPage?.call(), onOcr: onOcr, isCancelled: () => !context.mounted));
    kept.add(d);
  }
  if (kept.isEmpty) return null;
  return (AiCorpus([for (final d in kept) d.displayName], pageTexts), kept);
}

/// "Recognizing text…" with progress, while scanned pages are read by OCR.
class OcrProgress extends StatelessWidget {
  const OcrProgress(this.done, this.total, {super.key});
  final int done, total;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('${context.l10n.ocrRecognizing} $done/$total', style: PType.labelMd.copyWith(color: context.pc.textSecondary)),
      const SizedBox(height: 8),
      LinearProgressIndicator(value: total == 0 ? null : done / total),
    ],
  );
}

/// The cloud provider, after making sure the user agreed to send passages and (Free plan) still has AI actions
/// left today. Null when none is configured, the user declined, or the daily allowance is used up; callers show
/// [CloudNotConfiguredCard] in the first case. Nothing is sent before this returns.
Future<AiProvider?> requireCloud(BuildContext context, WidgetRef ref) async {
  final provider = ref.read(cloudAiProvider);
  if (provider == null) return null;
  final l = context.l10n;
  if (!ref.read(settingsProvider).aiConsent) {
    final ok = await showPaperlyConfirm(context, title: l.aiConsentTitle, message: l.aiConsentBody, confirmLabel: l.aiConsentAllow, icon: Icons.cloud_outlined, cancelLabel: l.aiConsentNotNow);
    if (!ok) return null;
    ref.read(settingsProvider.notifier).update((s) => s.copyWith(aiConsent: true));
  }
  // Free plan: a daily allowance of cloud AI actions. Pro: unlimited.
  if (!ref.read(isPremiumProvider) && !await ref.read(aiQuotaProvider).tryUse()) {
    if (!context.mounted) return null;
    final seePro = await showPaperlyConfirm(
      context,
      title: l.aiQuotaTitle,
      message: l.aiQuotaBody(AppConfig.freeAiActionsPerDay),
      confirmLabel: l.aiQuotaSeePro,
      cancelLabel: l.commonClose,
      icon: Icons.auto_awesome,
    );
    if (seePro && context.mounted) unawaited(context.push('/premium'));
    return null;
  }
  return provider;
}

/// Honest "not configured" state. The Configure / Learn more buttons (developer diagnostics) exist only in
/// debug and profile builds; production users just see the explanation.
class CloudNotConfiguredCard extends StatelessWidget {
  const CloudNotConfiguredCard({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: c.warningTint, borderRadius: BorderRadius.circular(PRadius.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.cloud_off_outlined, color: c.warningOn),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: PType.bodyMd.copyWith(color: c.warningOn, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (!kReleaseMode)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(onPressed: () => context.push('/dev/diagnostics'), icon: const Icon(Icons.tune_rounded, size: 18), label: Text(l.cloudConfigure)),
                  TextButton(onPressed: () => context.push('/dev/diagnostics'), child: Text(l.cloudLearnMore)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
