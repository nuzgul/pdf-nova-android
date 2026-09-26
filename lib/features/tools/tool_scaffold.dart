import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics/analytics.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/errors/paperly_failure.dart';
import '../../core/files/document_repository.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../files/save_location.dart';
import '../premium/reward_unlock_sheet.dart';

/// Cooperative cancellation + real progress for tool tasks.
class ToolProgress {
  ToolProgress(this._onUpdate);
  final void Function(int done, int total, String? label) _onUpdate;
  bool _cancelled = false;

  bool get cancelled => _cancelled;
  void cancel() => _cancelled = true;

  /// Throws [FailureKind.cancelled] if the user cancelled; call between pages.
  void check() {
    if (_cancelled) throw const PaperlyFailure(FailureKind.cancelled);
  }

  void report(int done, int total, {String? label}) {
    check();
    _onUpdate(done, total, label);
  }

  void indeterminate(String? label) => _onUpdate(0, 0, label);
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
    this.consumesCredit = true,
    this.actions = const [],
    this.successTitle,
    this.bottomExtra,
    this.analyticsEvent = AnalyticsEvent.exportCompleted,
    this.onDone,
    this.unsavedChanges = false,
    this.onAction,
  });

  /// Replaces the run (no credit, no progress): for a configure step that hands over to another flow.
  final Future<void> Function()? onAction;

  /// Back asks before discarding while the user has unexported edits (editor, sign, redact…).
  final bool unsavedChanges;

  final String toolId;
  final String title;
  final Widget? subtitle;
  final Widget body;
  final String actionLabel;
  final IconData? actionIcon;
  final bool canRun;
  final bool consumesCredit;
  final Future<ToolOutput> Function(ToolProgress progress) run;
  final List<Widget> actions;
  final String? successTitle;
  final Widget? bottomExtra;
  final AnalyticsEvent analyticsEvent;

  /// Replaces the default "pop" after Done (e.g. scanner clears its session and opens Files).
  final Future<void> Function()? onDone;

  @override
  ConsumerState<ToolScaffold> createState() => _ToolScaffoldState();
}

class _ToolScaffoldState extends ConsumerState<ToolScaffold> {
  _Phase _phase = _Phase.configure;
  int _done = 0;
  int _total = 0;
  String? _label;
  Object? _error;
  ToolProgress? _progress;
  List<Document> _saved = const [];
  SavedLocation? _savedTo; // user-visible folder, e.g. "Documents/Paperly/PDF" (null = app library only)
  ToolOutput? _output;

  Future<void> _start() async {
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
      final out = await widget.run(progress);
      progress.check();
      setState(() => _label = context.l10n.processingSaving);
      final repo = ref.read(documentRepositoryProvider);
      final saved = <Document>[];
      for (final f in out.files) {
        if (f.bytes != null) {
          saved.add(await repo.saveBytes(f.bytes!, f.name, sourceType: f.sourceType, category: f.category));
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
        final snap = await ref.read(creditRepositoryProvider).recordSuccessfulExport(premium: ref.read(isPremiumProvider));
        ref.read(monetizationCoordinatorProvider).onModificationCommitted(snap.lifetimeExports);
      }
      // Settings → Default save location: a visible copy in Documents/Paperly/<PDF|Scans|Word…> (or the picked folder).
      final savedTo = mounted ? await publishSaved(context, ref, saved) : null;
      Analytics.log(widget.analyticsEvent, toolId: widget.toolId);
      if (!mounted) return;
      setState(() {
        _saved = saved;
        _savedTo = savedTo;
        _output = out;
        _phase = _Phase.success;
      });
    } catch (e) {
      if (kDebugMode) debugPrint('[tool] ${widget.toolId} failed: $e');
      if (!mounted) return;
      final f = asFailure(e);
      setState(() {
        _error = f;
        _phase = f.kind == FailureKind.cancelled ? _Phase.configure : _Phase.error;
      });
      if (f.kind == FailureKind.cancelled) showPaperlySnack(context, context.l10n.errCancelled);
    }
  }

  Future<void> _finish() async {
    // Safe transition: the document is already saved, so an ad here can never jeopardize the export.
    await ref.read(monetizationCoordinatorProvider).atSafeTransition('tool_done');
    if (!mounted) return;
    if (widget.onDone != null) {
      await widget.onDone!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final processing = _phase == _Phase.processing;

    Widget overlay() => switch (_phase) {
      _Phase.processing => PaperlyProgressView(
        title: _label ?? l.processingTitle,
        detail: _total > 0 ? l.processingPage(_done.clamp(1, _total), _total) : null,
        fraction: _total > 0 ? _done / _total : null,
        onCancel: () => _progress?.cancel(),
      ),
      _Phase.success => PaperlySuccessState(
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
          ],
        ),
        actions: [
          if (_saved.isNotEmpty)
            Row(
              children: [
                Expanded(
                  child: PaperlySecondaryButton(
                    label: l.commonShare,
                    icon: Icons.ios_share_rounded,
                    onPressed: () => shareFiles(context, [for (final d in _saved) d.path]),
                  ),
                ),
                const SizedBox(width: PSpace.sm),
                Expanded(
                  // Already saved in the visible Paperly folder: open that folder. Kept in the app only: save a copy.
                  child: _savedTo != null
                      ? PaperlySecondaryButton(label: l.commonShowInFolder, icon: Icons.folder_open_rounded, onPressed: () => revealSaved(context, _savedTo!))
                      : PaperlySecondaryButton(
                          label: l.commonSaveToDevice,
                          icon: Icons.save_alt_rounded,
                          onPressed: () => saveCopyToDevice(context, _saved.first.path, mimeType: _saved.first.mimeType),
                        ),
                ),
              ],
            ),
          if (_saved.isNotEmpty && isPdf(_saved.first))
            PaperlySecondaryButton(label: l.commonOpen, icon: Icons.open_in_new_rounded, onPressed: () => openDocument(context, _saved.first)),
          PaperlyPrimaryButton(label: l.commonDone, onPressed: _finish),
        ],
      ),
      _Phase.error => PaperlyErrorState(
        title: l.errTitle,
        message: failureMessage(l, _error ?? const PaperlyFailure(FailureKind.processingFailed)),
        actions: [
          PaperlyPrimaryButton(label: l.commonRetry, onPressed: () => setState(() => _phase = _Phase.configure)),
          PaperlySecondaryButton(label: l.commonClose, onPressed: () => Navigator.of(context).maybePop()),
        ],
      ),
      _Phase.configure => const SizedBox.shrink(),
    };

    final guardEdits = widget.unsavedChanges && _phase == _Phase.configure;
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
          final leave = await showPaperlyConfirm(
            context,
            title: l.editDiscardTitle,
            message: l.editDiscardBody,
            confirmLabel: l.scanDiscard,
            destructive: true,
          );
          if (leave && context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: PaperlyFlowHeader(title: widget.title, subtitle: widget.subtitle, actions: _phase == _Phase.configure ? widget.actions : const []),
        body: IndexedStack(
          index: _phase == _Phase.configure ? 0 : 1,
          children: [
            widget.body,
            ColoredBox(
              color: c.canvas,
              child: SafeArea(top: false, child: overlay()),
            ),
          ],
        ),
        bottomNavigationBar: _phase == _Phase.configure
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.sm, PSpace.margin, PSpace.md),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ?widget.bottomExtra,
                      PaperlyPrimaryButton(label: widget.actionLabel, icon: widget.actionIcon, onPressed: widget.canRun ? (widget.onAction ?? _start) : null),
                      _CreditHint(consumes: widget.consumesCredit),
                    ],
                  ),
                ),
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
