import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ads/rewards.dart';
import '../../core/ai/ai_service.dart';
import '../../core/ai/doc_index.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/ocr/searchable_pdf.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../scan_review/scan_export_screen.dart' show scanOcrProvider;
import '../viewer/password_sheet.dart';
import 'ai_assistant_screen.dart' show cloudAiProvider;

/// Page texts and indexes of the documents AI tools read in this session (see [CorpusCache]).
final corpusCache = CorpusCache();

/// Reads the text of [docs] (asking for passwords as needed) into an [AiCorpus]. Scanned pages without a text layer
/// are read with on-device OCR ([onOcr] reports its progress). A document version already read in this session (by
/// any AI tool) is not read, recognised or indexed again. Documents whose password prompt is cancelled are left out;
/// returns the documents actually loaded alongside the corpus.
Future<(AiCorpus, List<Document>)?> loadCorpus(BuildContext context, List<Document> docs, {void Function()? onPage, void Function(int done, int total)? onOcr}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final ocr = container.read(scanOcrProvider);
  final ocrLanguage = container.read(settingsProvider).ocrLanguage;
  final pageTexts = <List<String>>[];
  final keys = <String>[];
  final kept = <Document>[];
  for (final d in docs) {
    final st = File(d.path).statSync();
    final key = '${d.path}|${st.size}|${st.modified.microsecondsSinceEpoch}|$ocrLanguage';
    String? pw;
    if (d.encrypted) {
      if (!context.mounted) return null;
      pw = await askPdfPassword(context, d.path);
      if (pw == null) continue;
    }
    Future<List<String>> read() => pageTextsWithOcr(d.path, password: pw, ocr: ocr, onText: (_, _) => onPage?.call(), onOcr: onOcr, isCancelled: () => !context.mounted);
    // A protected document's text is never kept: it is read again, behind its password, every time.
    pageTexts.add(d.encrypted ? await read() : await corpusCache.texts(key, read));
    keys.add(key);
    kept.add(d);
  }
  if (kept.isEmpty) return null;
  final names = [for (final d in kept) d.displayName];
  return (kept.any((d) => d.encrypted) ? AiCorpus(names, pageTexts) : corpusCache.corpus(keys, names, pageTexts), kept);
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

/// The cloud provider for ONE AI action, or null when nothing may be sent: none configured (callers show
/// [CloudNotConfiguredCard]); a Pro-only tool ([proOnly]: Ask PDF, AI Study) for a Free user (the Pro offer
/// instead); the user declined to send passages; or, Free plan, the two rewarded ads of [showAiAdGate] were not
/// both earned. Pro: every AI tool, no ads. Nothing is sent before this returns.
// The server enforces the unlock on /v1/ai when REQUIRE_AI_UNLOCK is on (docs/ads/SSV_PROTOCOL.md §5).
Future<AiProvider?> requireCloud(BuildContext context, WidgetRef ref, {bool proOnly = false}) async {
  final provider = ref.read(cloudAiProvider);
  if (provider == null) return null;
  final pro = ref.read(isPremiumProvider);
  if (proOnly && !pro) {
    await showAiProOffer(context);
    return null;
  }
  final l = context.l10n;
  if (!ref.read(settingsProvider).aiConsent) {
    final ok = await showPdfNovaConfirm(context, title: l.aiConsentTitle, message: l.aiConsentBody, confirmLabel: l.aiConsentAllow, icon: Icons.cloud_outlined, cancelLabel: l.aiConsentNotNow);
    if (!ok) return null;
    ref.read(settingsProvider.notifier).update((s) => s.copyWith(aiConsent: true));
  }
  if (!pro && (!context.mounted || !await showAiAdGate(context, ref))) return null;
  return provider;
}

/// Ask PDF and AI Study are part of Pro: what a Free user sees instead of using them.
Future<void> showAiProOffer(BuildContext context) async {
  final l = context.l10n;
  final go = await showPdfNovaConfirm(context, title: l.aiProOnlyTitle, message: l.aiProOnlyBody, confirmLabel: l.aiQuotaSeePro, cancelLabel: l.commonClose, icon: Icons.workspace_premium_outlined);
  if (go && context.mounted) unawaited(context.push('/premium'));
}

/// Free plan: one AI action unlocks after two rewarded ads, each started by the user ("Ad 1 of 2", then "Ad 2 of 2").
/// Each ad counts only once the server verified its AdMob callback (SSV); an ad closed early, not available or not
/// verified unlocks nothing, and the caller keeps what the user typed. True when the server says unlocked.
// The answer is the earned unlock, not the sheet's result: a sheet dragged or backed away while the second ad ran
// (stray input as the ad closes, or the device runner's BACK) must not throw away two watched ads.
Future<bool> showAiAdGate(BuildContext context, WidgetRef ref) async {
  final flow = ref.read(rewardedFlowProvider);
  if (flow.takeAiUnlock()) return true; // earned earlier, its sheet was gone before it could be used
  await showPdfNovaSheet<bool>(context, builder: (_) => const _AiAdGateSheet());
  return flow.takeAiUnlock();
}

class _AiAdGateSheet extends ConsumerStatefulWidget {
  const _AiAdGateSheet();
  @override
  ConsumerState<_AiAdGateSheet> createState() => _AiAdGateSheetState();
}

class _AiAdGateSheetState extends ConsumerState<_AiAdGateSheet> {
  static const _ads = 2;
  late int _earned = ref.read(rewardedFlowProvider).aiStep; // an ad verified earlier this session still counts
  bool _loading = false;
  RewardStatus? _failed; // why the last ad did not count

  @override
  void initState() {
    super.initState();
    ref.read(adProviderProvider).preloadRewarded(RewardKind.ai).ignore(); // the user is about to watch one
  }

  Future<void> _watch() async {
    if (_loading) return; // one ad at a time
    setState(() {
      _loading = true;
      _failed = null;
    });
    final consent = ref.read(consentServiceProvider);
    if (!consent.canRequestAds) {
      try {
        await consent.gatherAndInitialize();
      } catch (_) {}
    }
    // The server verifies each ad (SSV) and says which step it was and when the unlock exists.
    final flow = ref.read(rewardedFlowProvider);
    final r = await flow.run(RewardKind.ai);
    if (!mounted || !(ModalRoute.of(context)?.isCurrent ?? false)) return; // closed meanwhile: an unlock waits in flow
    if (r.status == RewardStatus.granted && r.unlocked) {
      showPdfNovaSnack(context, context.l10n.aiAdsUnlocked); // "AI access unlocked", and the AI action goes on
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _loading = false;
      if (r.status == RewardStatus.granted) {
        _earned = r.step.clamp(0, _ads); // "Ad 2 of 2" next
      } else {
        _failed = r.status;
      }
    });
  }

  void _premium() {
    Navigator.pop(context, false);
    context.push('/premium');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final step = l.aiAdsStep((_earned + 1).clamp(1, _ads), _ads);
    if (_loading) {
      // No Back / barrier tap while the ad runs or is verified (no fixed height: large text fits).
      return PopScope(canPop: false, child: SingleChildScrollView(child: PdfNovaProgressView(title: step, detail: l.rewardLoadingBody)));
    }
    final failed = _failed;
    return PdfNovaSheetBody(
      icon: failed == null ? Icons.auto_awesome : Icons.info_outline_rounded,
      iconColor: failed == null ? null : c.warning,
      title: switch (failed) {
        null => l.aiAdsTitle,
        RewardStatus.dismissed => l.rewardDismissed,
        RewardStatus.offline => l.rewardOffline,
        RewardStatus.verifying => l.rewardVerifying,
        RewardStatus.rejected || RewardStatus.duplicate => l.rewardRejected,
        _ => l.rewardAdNotNow,
      },
      message: switch (failed) {
        null => l.aiAdsBody,
        RewardStatus.dismissed => l.aiAdsDismissedBody,
        RewardStatus.unavailable => l.aiAdsUnavailableBody,
        _ => null,
      },
      child: Align(
        child: Container(
          margin: const EdgeInsets.only(top: PSpace.md),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(color: c.aiTint, borderRadius: BorderRadius.circular(PRadius.pill)),
          child: Text(step, style: PType.labelLg.copyWith(color: c.brand, fontWeight: FontWeight.w700)),
        ),
      ),
      primary: PdfNovaPrimaryButton(
        label: switch (failed) {
          null => l.aiAdsWatch,
          RewardStatus.verifying => l.rewardCheckAgain,
          _ => l.commonRetry,
        },
        icon: Icons.play_circle_outline_rounded,
        onPressed: _watch,
      ),
      secondary: Row(
        children: [
          Expanded(
            child: PdfNovaSecondaryButton(label: l.rewardViewPremium, icon: Icons.workspace_premium_outlined, onPressed: _premium),
          ),
          const SizedBox(width: PSpace.sm),
          Expanded(
            child: PdfNovaSecondaryButton(label: l.commonCancel, onPressed: () => Navigator.pop(context, false)),
          ),
        ],
      ),
    );
  }
}

/// Honest "not configured" state. With Settings → Offline mode on, it says the tool needs the cloud instead and
/// links to the switch. The Configure / Learn more buttons (developer diagnostics) exist only in debug and profile
/// builds; production users just see the explanation.
class CloudNotConfiguredCard extends ConsumerWidget {
  const CloudNotConfiguredCard({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.pc;
    final offline = ref.watch(settingsProvider.select((s) => s.offlineMode));
    final message = offline ? l.offlineModeBlocked : this.message;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: c.warningTint, borderRadius: BorderRadius.circular(PRadius.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(offline ? Icons.wifi_off_rounded : Icons.cloud_off_outlined, color: c.warningOn),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: PType.bodyMd.copyWith(color: c.warningOn, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (offline)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextButton.icon(onPressed: () => context.go('/settings'), icon: const Icon(Icons.settings_outlined, size: 18), label: Text(l.offlineModeOpenSettings)),
            )
          else if (!kReleaseMode)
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
