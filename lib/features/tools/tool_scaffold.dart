import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ads/rewards.dart' show RewardKind;
import '../../core/analytics/analytics.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/sf_ops.dart' show protectPdf;
import '../../core/providers.dart';
import '../../core/services/play_store.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../files/save_location.dart';
import '../premium/reward_unlock_sheet.dart';
import '../premium/profile_sheet.dart';
import 'tool_info_sheet.dart';
import 'tool_registry.dart';
import 'workspace_ui.dart';

/// Cooperative cancellation + real progress for tool tasks. The scaffold also stops waiting for a run as soon as it
/// is cancelled (or stalls), so a long engine call that never checks can't keep the spinner up.
class ToolProgress {
  ToolProgress(this._onUpdate);
  final void Function(int done, int total, String? label) _onUpdate;
  final _stopped = Completer<PdfNovaFailure>();
  PdfNovaFailure? _reason;
  DateTime _last = DateTime.now();

  bool get cancelled => _reason != null;
  void cancel() => _stop(const PdfNovaFailure(FailureKind.cancelled));

  /// No progress for too long (see [ToolScaffold.stallLimit]).
  void stall() => _stop(const PdfNovaFailure(FailureKind.processingFailed, detail: stalledDetail));
  static const stalledDetail = 'stalled';

  void _stop(PdfNovaFailure f) {
    _reason ??= f;
    if (!_stopped.isCompleted) _stopped.complete(f);
  }

  /// Completes with the reason when the run is cancelled or stalls.
  Future<PdfNovaFailure> get stopped => _stopped.future;

  /// When the run last reported anything (progress or a step label).
  DateTime get lastUpdate => _last;

  /// Throws [FailureKind.cancelled] if the user cancelled; call between pages.
  void check() {
    if (_reason case final r?) throw r;
  }

  void report(int done, int total, {String? label}) {
    check();
    _last = DateTime.now();
    _onUpdate(done, total, label);
  }

  void indeterminate(String? label) {
    _last = DateTime.now();
    _onUpdate(0, 0, label);
  }
}

/// The password of the document a tool opened ([ToolDocument] puts it above the tool), for [keepInputPassword].
class ToolSource extends InheritedWidget {
  const ToolSource({super.key, required this.password, required super.child});
  final String? password;
  static String? passwordOf(BuildContext context) => context.getInheritedWidgetOfExactType<ToolSource>()?.password;
  @override
  bool updateShouldNotify(ToolSource old) => old.password != password;
}

/// Tools whose output keeps its own security: Protect sets a password, Unlock removes it on purpose, a certificate
/// signature would be broken by a rewrite, and PDF/A forbids encryption.
const _ownSecurity = {'protect', 'unlock', 'cert_sign', 'pdfa'};

/// A PDF made from a password-protected document is saved with that password (audit 2026-11-21: Split, Organize,
/// Compress, Redact … wrote it out unprotected, then published the copy to Documents). Already-encrypted outputs,
/// other files and documents opened without a password are left as they are.
// ponytail: only the user password is known here; the original's permission flags are not carried over.
Future<List<int>> keepInputPassword(List<int> bytes, String name, String? password, String toolId) async {
  if (password == null || password.isEmpty || _ownSecurity.contains(toolId) || !name.toLowerCase().endsWith('.pdf')) return bytes;
  if (_encrypted(bytes)) return bytes;
  return protectPdf(Uint8List.fromList(bytes), userPassword: password);
}

/// Whether [b]'s trailer (or cross-reference stream dictionary) names a security handler.
bool _encrypted(List<int> b) {
  const n = [0x2F, 0x45, 0x6E, 0x63, 0x72, 0x79, 0x70, 0x74]; // "/Encrypt"
  for (var i = math.max(0, b.length - (64 << 10)); i <= b.length - n.length; i++) {
    var k = 0;
    while (k < n.length && b[i + k] == n[k]) {
      k++;
    }
    if (k == n.length) return true;
  }
  return false;
}

class ToolResultFile {
  const ToolResultFile({required this.name, required this.sourceType, this.bytes, this.path, this.category}) : assert(bytes != null || path != null);
  final String name;
  final SourceType sourceType;
  final List<int>? bytes;
  final String? path; // a finished temp file (large outputs) — moved into the library
  final String? category;
}

class ToolOutput {
  const ToolOutput(this.files, {this.details});
  final List<ToolResultFile> files;

  /// Extra success content (e.g. real before/after sizes).
  final Widget Function(BuildContext context, List<Document> saved)? details;
}

enum _Phase { configure, processing, success, error }

/// Shared tool shell: configure → credit gate (reward unlock if needed) → real progress → atomic save →
/// credit consumed only after success → success screen → leaving it is a safe transition for ads (docs/ADS.md).
/// The configure body stays mounted (IndexedStack), so a failure or an unavailable ad never loses user input.
class ToolScaffold extends ConsumerStatefulWidget {
  const ToolScaffold({
    super.key,
    required this.toolId,
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.run,
    this.subtitle,
    this.actionIcon,
    this.canRun = true,
    this.hideActionUntilReady = false,
    this.consumesCredit = true,
    this.actions = const [],
    this.successTitle,
    this.bottomExtra,
    this.analyticsEvent = AnalyticsEvent.exportCompleted,
    this.onDone,
    this.unsavedChanges = false,
    this.onAction,
    this.confirm,
    this.chrome = true,
    this.focusable = false,
    this.secondaryAction,
    this.overline,
    this.bottomLeading,
    this.bottomFooter,
    this.dirty,
  });

  /// The one dirty-state rule of the modifying tools (owner, round 9 #6 / #34): while false the primary
  /// Save / Apply / Export action is hidden and reserves no space; the first real change (true) slides it in.
  /// Opening a tool, switching tabs or selecting must leave it false. Null: the older [canRun] /
  /// [hideActionUntilReady] pair decides (tools that always have something to run, e.g. Merge).
  final bool? dirty;

  /// Under the primary button (Stitch Annotate: "Share marked PDF" + pages).
  final Widget? bottomFooter;

  /// A widget before the primary button in the bottom bar (e.g. the Whiteout undo / redo pair).
  final Widget? bottomLeading;

  /// Stitch bottom bars pair a secondary button (e.g. "Review Each", "Preview") with the primary one.
  final ({String label, IconData icon, VoidCallback? onPressed})? secondaryAction;

  /// Small caps above the title; defaults to the tool's category ("ORGANIZE PDF", "EDIT & SIGN"…).
  final String? overline;

  /// False while the user edits one object in focus (editor): the Save bar and credit hint slide away so the
  /// page gets the room; the bottom system inset stays reserved.
  final bool chrome;

  /// Page tools: full-screen document focus — the [DocumentFullscreenControl] in the page's top-right corner hides the
  /// header, the action bar and the tool's own chrome ([DocumentFocus]) so the document gets the whole screen; zoom,
  /// page and edits are kept (owner, round 8 #2, round 9 #1 / #24).
  final bool focusable;

  /// Asked before anything runs (e.g. "Replace 14 occurrences?"); false leaves the inputs as they are.
  final Future<bool> Function()? confirm;

  /// Replaces the run (no credit, no progress): for a configure step that hands over to another flow.
  final Future<void> Function()? onAction;

  /// Leaving (Back, the header's back arrow, another route) while the user has unsaved edits asks the shared
  /// question: Save & Continue (runs the tool, then leaves) / Discard Changes / Cancel.
  final bool unsavedChanges;

  final String toolId;
  final String title;
  final Widget? subtitle;
  final Widget body;
  final String actionLabel;
  final IconData? actionIcon;
  final bool canRun;

  /// The action bar stays out of the way (no reserved space) until [canRun]: it slides in with the first real change.
  final bool hideActionUntilReady;
  final bool consumesCredit;
  final Future<ToolOutput> Function(ToolProgress progress) run;
  final List<Widget> actions;
  final String? successTitle;
  final Widget? bottomExtra;
  final AnalyticsEvent analyticsEvent;

  /// Replaces the default after Done (the same tool again, fresh; e.g. scanner clears its session and opens Files).
  final Future<void> Function()? onDone;

  /// A run that reports nothing (no page done, no new step) for this long is stopped with a clear error instead of
  /// spinning forever; the user can also cancel at any time.
  @visibleForTesting
  static Duration stallLimit = const Duration(minutes: 10);

  @override
  ConsumerState<ToolScaffold> createState() => ToolScaffoldState();
}

/// Public so a screen can start its run from another control (a `GlobalKey<ToolScaffoldState>`, e.g. a 1-tap preset).
class ToolScaffoldState extends ConsumerState<ToolScaffold> {
  bool _docFocus = false; // full-screen document focus (owner, round 8 #2)
  Future<void> start() => _start();

  late final ToolDef? _tool = allTools.where((t) => t.id == widget.toolId).firstOrNull;
  _Phase _phase = _Phase.configure;
  int _done = 0;
  int _total = 0;
  String? _label;
  Object? _error;
  ToolProgress? _progress;
  List<Document> _saved = const [];
  SavedLocation? _savedTo; // user-visible folder, e.g. "Documents/PDF NOVA/PDF" (null = app library only)
  ToolOutput? _output;
  bool _discarded = false;
  Timer? _watchdog; // stops a run that reports nothing for [ToolScaffold.stallLimit]
  // Last interstitial when this tool opened: a newer one (an OCR ad) means this action already had its ad.
  DateTime? _adAtOpen;

  @override
  void initState() {
    super.initState();
    _adAtOpen = ref.read(monetizationCoordinatorProvider).lastInterstitialAt;
  }

  @override
  void dispose() {
    _watchdog?.cancel();
    _progress?.cancel(); // leaving the screen ends the run's work at its next check
    super.dispose();
  }

  /// [leaveAfter]: "Save & Continue" from the unsaved-changes question — after a successful save the tool closes
  /// (a snack offers the result) instead of showing its success screen.
  Future<void> _start({bool leaveAfter = false}) async {
    // One job per tap: before the processing phase shows there are awaits (confirm, the credit count) during which a
    // second tap on the action started a second job: two outputs, two credits (audit 2026-11-21).
    if (_starting) return;
    _starting = true;
    try {
      await _startOnce(leaveAfter: leaveAfter);
    } finally {
      _starting = false;
    }
  }

  bool _starting = false;

  Future<void> _startOnce({bool leaveAfter = false}) async {
    final inputPassword = ToolSource.passwordOf(context);
    if (widget.confirm != null && !await widget.confirm!()) return;
    if (!mounted) return;
    final premium = ref.read(isPremiumProvider);
    if (widget.consumesCredit && !premium) {
      final credits = await ref.read(creditRepositoryProvider).read();
      if (credits.credits <= 0) {
        if (!mounted) return;
        final unlocked = await showRewardUnlock(context);
        if (!unlocked || !mounted) return; // edits/inputs are untouched
      }
    }
    final progress = ToolProgress((d, t, label) {
      if (!mounted) return;
      setState(() {
        _done = d;
        _total = t;
        _label = label;
      });
    });
    setState(() {
      _phase = _Phase.processing;
      _progress = progress;
      _done = 0;
      _total = 0;
      _label = null;
      _error = null;
    });
    try {
      _watchdog?.cancel();
      _watchdog = Timer.periodic(Duration(milliseconds: math.max(50, ToolScaffold.stallLimit.inMilliseconds ~/ 10)), (_) {
        if (DateTime.now().difference(progress.lastUpdate) > ToolScaffold.stallLimit) progress.stall();
      });
      final run = widget.run(progress);
      // Cancel / stall end the wait at once; a run that finishes later is simply dropped (it saved nothing).
      final out = await Future.any([run, progress.stopped.then<ToolOutput>((f) => throw f)]);
      _watchdog?.cancel();
      progress.check();
      setState(() => _label = context.l10n.processingSaving);
      final repo = ref.read(documentRepositoryProvider);
      final saved = <Document>[];
      for (final f in out.files) {
        if (f.bytes != null) {
          final bytes = await keepInputPassword(f.bytes!, f.name, inputPassword, widget.toolId);
          saved.add(await repo.saveBytes(bytes, f.name, sourceType: f.sourceType, category: f.category));
        } else {
          saved.add(await repo.importFile(File(f.path!), displayName: f.name, sourceType: f.sourceType, category: f.category));
          try {
            await File(f.path!).delete();
          } on FileSystemException {
            // temp file; purged later
          }
        }
      }
      if (widget.consumesCredit) {
        // The document is saved and the database committed: only now does this count as a modification.
        final pro = ref.read(isPremiumProvider);
        final snap = await ref.read(creditRepositoryProvider).recordSuccessfulExport(premium: pro);
        final ads = ref.read(monetizationCoordinatorProvider);
        ads.onModificationCommitted(snap.lifetimeExports, adShownForIt: ads.lastInterstitialAt != _adAtOpen);
        unawaited(maybeAskForReview(ads, snap.lifetimeExports));
        if (!pro) {
          Analytics.log(AnalyticsEvent.documentCreditUsed);
          // The last free operation is used: load the rewarded ad now, so the offer plays at once next time.
          if (snap.credits == 0) ref.read(adProviderProvider).preloadRewarded(RewardKind.documents).ignore();
        }
      }
      // Settings → Default save location: a visible copy in Documents/PDF NOVA/<PDF|Scans|Word…> (or the picked folder).
      final savedTo = mounted ? await publishSaved(context, ref, saved) : null;
      Analytics.log(widget.analyticsEvent, toolId: widget.toolId);
      if (!mounted) return;
      if (leaveAfter) {
        final messenger = ScaffoldMessenger.of(context);
        final router = Navigator.of(context);
        final l = context.l10n;
        final first = saved.firstOrNull;
        setState(() {
          _phase = _Phase.configure; // leaving shows the tool, not a success page
          _discarded = true; // no guard any more: the edits are saved
        });
        router.pop();
        messenger.showSnackBar(
          SnackBar(
            content: Text(l.savedOk),
            action: first == null ? null : SnackBarAction(label: l.viewFile, onPressed: () => openDocument(router.context, first)),
            persist: false, // closes on its own despite the action
          ),
        );
        return;
      }
      setState(() {
        _saved = saved;
        _savedTo = savedTo;
        _output = out;
        _phase = _Phase.success;
      });
    } catch (e) {
      _watchdog?.cancel();
      if (kDebugMode) debugPrint('[tool] ${widget.toolId} failed: $e');
      if (!mounted) return;
      final f = asFailure(e);
      setState(() {
        _error = f;
        _phase = f.kind == FailureKind.cancelled ? _Phase.configure : _Phase.error;
      });
      if (f.kind == FailureKind.cancelled) showPdfNovaSnack(context, context.l10n.errCancelled);
    }
  }

  Future<void> _finish() async {
    // Safe transition: the document is already saved, so an ad here can never jeopardize the export.
    await ref.read(monetizationCoordinatorProvider).atSafeTransition('tool_done');
    if (!mounted) return;
    if (widget.onDone != null) {
      await widget.onDone!();
      return;
    }
    // Done starts the same tool again, fresh, the way the Tools grid opens it (a document tool asks for a document
    // first). The new session replaces this finished screen, so Back still leads where the tool was opened from.
    final tool = _tool;
    if (tool != null && GoRouter.maybeOf(context) != null && await launchTool(context, ref, tool, replace: true)) return;
    if (mounted) Navigator.of(context).maybePop(); // no document picked, or a screen outside the app router
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final processing = _phase == _Phase.processing;
    final canRun = widget.canRun && (widget.dirty ?? true);
    final hideUntilReady = widget.hideActionUntilReady || widget.dirty != null;

    Widget overlay() => switch (_phase) {
      _Phase.processing => PdfNovaProgressView(
        title: _label ?? l.processingTitle,
        detail: _total > 0 ? l.processingPage(_done.clamp(1, _total), _total) : null,
        fraction: _total > 0 ? _done / _total : null,
        onCancel: () => _progress?.cancel(),
      ),
      _Phase.success => PdfNovaSuccessState(
        title: widget.successTitle ?? l.successTitle,
        message: _saved.isEmpty ? null : '${l.successFiles(_saved.length)} • ${_savedTo == null ? l.successSavedToLibrary : l.successSavedTo(_savedTo!.shown)}',
        details: Column(
          children: [
            if (_output?.details != null) ...[_output!.details!(context, _saved), const SizedBox(height: PSpace.md)],
            for (final d in _saved.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: DocumentListRow(doc: d),
              ),
            if (_saved.isNotEmpty)
              // Already saved in the visible PDF NOVA folder: open that folder. Kept in the app only: save a copy.
              _savedTo != null
                  ? TextButton.icon(onPressed: () => revealSaved(context, _savedTo!), icon: const Icon(Icons.folder_open_rounded, size: 18), label: Text(l.commonShowInFolder))
                  : TextButton.icon(
                      onPressed: () => saveCopyToDevice(context, _saved.first.path, mimeType: _saved.first.mimeType),
                      icon: const Icon(Icons.save_alt_rounded, size: 18),
                      label: Text(l.commonSaveToDevice),
                    ),
          ],
        ),
        actions: [
          if (_saved.isNotEmpty) SavedActionsPopup(onShare: () => shareFiles(context, [for (final d in _saved) d.path]), onView: () => openDocument(context, _saved.first)),
          PdfNovaPrimaryButton(label: l.commonDone, onPressed: _finish),
        ],
      ),
      _Phase.error => PdfNovaErrorState(
        title: l.errTitle,
        message: _error is PdfNovaFailure && (_error! as PdfNovaFailure).detail == ToolProgress.stalledDetail
            ? l.toolStalled
            : failureMessage(l, _error ?? const PdfNovaFailure(FailureKind.processingFailed)),
        actions: [
          PdfNovaPrimaryButton(label: l.commonRetry, onPressed: () => setState(() => _phase = _Phase.configure)),
          PdfNovaSecondaryButton(label: l.commonClose, onPressed: () => Navigator.of(context).maybePop()),
        ],
      ),
      _Phase.configure => const SizedBox.shrink(),
    };

    final guardEdits = widget.unsavedChanges && _phase == _Phase.configure && !_discarded;
    return PopScope(
      canPop: !processing && !guardEdits,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) {
          // Leaving a finished tool with Back is a safe transition too (the result is already saved).
          if (_phase == _Phase.success) {
            final coordinator = ref.read(monetizationCoordinatorProvider);
            WidgetsBinding.instance.addPostFrameCallback((_) => coordinator.atSafeTransition('tool_back').ignore());
          }
          return;
        }
        if (processing) {
          _progress?.cancel();
        } else if (guardEdits) {
          if (!mounted) return;
          final choice = await askUnsavedChanges(this.context);
          if (!mounted) return;
          switch (choice) {
            case UnsavedChoice.save:
              if (widget.canRun && (widget.dirty ?? true) && widget.onAction == null) await _start(leaveAfter: true);
            case UnsavedChoice.discard:
              setState(() => _discarded = true);
              Navigator.of(this.context).pop();
            case UnsavedChoice.cancel:
              break;
          }
        }
      },
      child: Scaffold(
        appBar: _docFocus ? null : PdfNovaFlowHeader(
          title: widget.title,
          subtitle: widget.subtitle,
          overline: widget.overline ?? (_tool == null ? null : categoryTitle(l, _tool.category)),
          actions: _phase == _Phase.configure
              ? [
                  ...widget.actions,
                  if (_tool != null) PdfNovaIconButton(icon: Icons.more_vert_rounded, tooltip: l.toolInfoFor(widget.title), color: c.textSecondary, onPressed: () => showToolInfo(context, ref, _tool)),
                  // Editors with their own actions (undo, redo…) keep the title readable: no profile button there.
                  if (widget.actions.length < 2) PdfNovaProfileButton(tooltip: l.profileTooltip, onTap: () => showProfileSheet(context, ref)),
                ]
              : const [],
        ),
        body: DocumentFocus(
          active: _docFocus,
          onToggle: widget.focusable ? () => setState(() => _docFocus = !_docFocus) : null,
          child: Stack(
            children: [
              Positioned.fill(
                child: IndexedStack(
          index: _phase == _Phase.configure ? 0 : 1,
          children: [
            // Every tool shares the workflow background family behind its own layout.
            PdfNovaBackdrop(
              style: DecorStyle.workflow,
              // Full-screen focus has no header / action bar to keep the body off the status and navigation bars:
              // one SafeArea for every tool's body (the same tree either way, so nothing is rebuilt).
              child: SafeArea(
                left: _docFocus,
                top: _docFocus,
                right: _docFocus,
                bottom: _docFocus,
                child: MoreBelowHint(
                  hintKey: widget.toolId,
                  child: ToolIdScope(toolId: widget.toolId, child: widget.body),
                ),
              ),
            ),
            ColoredBox(
              color: c.canvas,
              child: SafeArea(top: false, child: overlay()),
            ),
          ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _phase == _Phase.configure && !_docFocus
            // Hidden until the first real change: the bar slides up and fades in (owner, round 9 #6).
            ? AnimatedSwitcher(
                duration: PMotion.of(context, PMotion.base),
                switchInCurve: PMotion.curve,
                switchOutCurve: PMotion.curve,
                transitionBuilder: (child, a) => SizeTransition(
                  sizeFactor: a,
                  alignment: Alignment.topCenter,
                  child: FadeTransition(
                    opacity: a,
                    child: SlideTransition(position: Tween(begin: const Offset(0, .35), end: Offset.zero).animate(a), child: child),
                  ),
                ),
                child: widget.chrome && (canRun || !hideUntilReady)
                    // Stitch action bar: bg-surface/90, px-margin py-3, shadow 0 -4 24 rgba(0,0,0,.06); secondary + primary.
                    ? DecoratedBox(
                        key: const ValueKey('tool-action-bar'),
                        decoration: BoxDecoration(
                          color: c.canvas.withValues(alpha: .96),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 24, offset: const Offset(0, -4))],
                        ),
                        child: SafeArea(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 12),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ?widget.bottomExtra,
                                // The secondary button takes the width its label needs, up to half the bar ("Preview all"
                                // was cut at 412 dp when it had a third); the primary action takes the rest.
                                LayoutBuilder(
                                  builder: (context, bar) => Row(
                                    children: [
                                      if (widget.bottomLeading case final w?) ...[w, const SizedBox(width: 8)],
                                      if (widget.secondaryAction case final a?) ...[
                                        ConstrainedBox(
                                          constraints: BoxConstraints(maxWidth: bar.maxWidth / 2),
                                          child: PdfNovaSecondaryButton(label: a.label, icon: a.icon, expand: false, onPressed: a.onPressed),
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      Expanded(
                                        child: PdfNovaPrimaryButton(label: widget.actionLabel, icon: widget.actionIcon, onPressed: canRun ? (widget.onAction ?? _start) : null),
                                      ),
                                    ],
                                  ),
                                ),
                                if (widget.bottomFooter case final w?) ...[const SizedBox(height: 8), w],
                                _CreditHint(consumes: widget.consumesCredit),
                              ],
                            ),
                          ),
                        ),
                      )
                    : SizedBox(key: const ValueKey('tool-action-none'), width: double.infinity, height: MediaQuery.paddingOf(context).bottom),
              )
            : null,
      ),
    );
  }
}

class _CreditHint extends ConsumerWidget {
  const _CreditHint({required this.consumes});
  final bool consumes;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!consumes || ref.watch(isPremiumProvider)) return const SizedBox.shrink();
    final credits = ref.watch(creditsProvider).value?.credits;
    if (credits == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        context.l10n.creditHint(credits),
        textAlign: TextAlign.center,
        style: PType.labelMd.copyWith(color: context.pc.textTertiary),
      ),
    );
  }
}

/// Whether the enclosing [ToolScaffold] is in full-screen document focus: tools hide their own non-essential chrome
/// (tabs, helper bars, settings panels) and keep the page, its navigator and the essential editing actions.
class DocumentFocus extends InheritedWidget {
  const DocumentFocus({super.key, required this.active, this.onToggle, required super.child});
  final bool active;

  /// Enters / leaves focus; null when the tool has no full-screen mode.
  final VoidCallback? onToggle;

  static DocumentFocus? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<DocumentFocus>();
  static bool activeOf(BuildContext context) => of(context)?.active ?? false;

  @override
  bool updateShouldNotify(DocumentFocus old) => old.active != active || (old.onToggle == null) != (onToggle == null);
}
