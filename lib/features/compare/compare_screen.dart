import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/text_diff.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../files/document_thumbnail.dart';
import '../viewer/password_sheet.dart';

typedef _PageDiff = ({int page, List<DiffPart> parts, bool onlyA, bool onlyB});

/// Text comparison of two PDFs, page by page, fully on-device. Scanned PDFs need OCR first and the
/// screen says so instead of reporting "no differences".
class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key, this.initialDocId});
  final String? initialDocId;
  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  Document? _a, _b;
  String? _pwA, _pwB;
  bool _running = false;
  int _done = 0, _total = 0;
  List<_PageDiff>? _result;
  Object? _error;
  bool _noText = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialDocId != null) {
      ref.read(documentRepositoryProvider).byId(widget.initialDocId!).then((d) {
        if (mounted && d != null) setState(() => _a = d);
      });
    }
  }

  Future<void> _pick(bool first) async {
    final picked = await pickDocuments(context, ref);
    if (picked.isEmpty || !mounted) return;
    final d = picked.first;
    String? pw;
    if (d.encrypted) {
      pw = await askPdfPassword(context, d.path);
      if (pw == null) return;
    }
    setState(() {
      if (first) {
        _a = d;
        _pwA = pw;
      } else {
        _b = d;
        _pwB = pw;
      }
      _result = null;
    });
  }

  Future<List<String>> _texts(Document d, String? pw) async {
    final doc = await openForProcessing(d.path, password: pw);
    try {
      final out = <String>[];
      for (final p in doc.pages) {
        out.add(await pageText(p));
        if (mounted) setState(() => _done++);
      }
      return out;
    } finally {
      await doc.dispose();
    }
  }

  Future<void> _compare() async {
    setState(() {
      _running = true;
      _error = null;
      _result = null;
      _done = 0;
      _total = (_a!.pageCount ?? 0) + (_b!.pageCount ?? 0);
    });
    try {
      final ta = await _texts(_a!, _pwA), tb = await _texts(_b!, _pwB);
      _noText = ta.every((t) => t.trim().isEmpty) || tb.every((t) => t.trim().isEmpty);
      final pages = ta.length > tb.length ? ta.length : tb.length;
      final out = <_PageDiff>[];
      for (var i = 0; i < pages; i++) {
        final a = i < ta.length ? ta[i] : '', b = i < tb.length ? tb[i] : '';
        out.add((page: i, parts: diffWords(a, b), onlyA: i >= tb.length, onlyB: i >= ta.length));
        if (i % 10 == 9) await Future<void>.delayed(Duration.zero); // keep the UI responsive on long docs
      }
      if (mounted) setState(() => _result = out);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final result = _result;
    final changed = result?.where((p) => changeCount(p.parts) > 0).toList() ?? const [];
    int words(DiffOp op) => result == null ? 0 : [for (final p in result) ...p.parts].where((x) => x.op == op).fold(0, (n, x) => n + diffTokens(x.text).length);
    return Scaffold(
      appBar: PaperlyFlowHeader(title: l.toolCompare),
      body: ListView(
        padding: const EdgeInsets.all(PSpace.md),
        children: [
          _slot(context, l.compareOriginal, _a, () => _pick(true)),
          const SizedBox(height: PSpace.sm),
          _slot(context, l.compareRevised, _b, () => _pick(false)),
          const SizedBox(height: PSpace.md),
          PaperlyPrimaryButton(label: l.compareRun, icon: Icons.compare_arrows_rounded, loading: _running, onPressed: _a != null && _b != null && !_running && _a!.id != _b!.id ? _compare : null),
          if (_running && _total > 0) ...[const SizedBox(height: PSpace.md), LinearProgressIndicator(value: (_done / _total).clamp(0, 1))],
          if (_error != null) ...[const SizedBox(height: PSpace.md), PaperlyErrorState(title: l.errTitle, message: failureMessage(l, _error!))],
          if (result != null) ...[
            const SizedBox(height: PSpace.lg),
            if (_noText)
              PaperlyEmptyState(icon: Icons.document_scanner_outlined, title: l.compareNoTextTitle, message: l.compareNoTextBody)
            else ...[
              PaperlyCard(
                child: Row(
                  children: [
                    Expanded(child: _metric(context, '${changed.length}/${result.length}', l.comparePagesChanged)),
                    Expanded(child: _metric(context, '+${words(DiffOp.added)}', l.compareWordsAdded, color: c.success)),
                    Expanded(child: _metric(context, '−${words(DiffOp.removed)}', l.compareWordsRemoved, color: c.error)),
                  ],
                ),
              ),
              const SizedBox(height: PSpace.md),
              if (changed.isEmpty)
                PaperlySuccessState(title: l.compareIdentical, message: l.compareIdenticalBody)
              else
                for (final p in changed) ...[
                  PaperlySectionHeader(title: l.commonPageN(p.page + 1), trailingText: p.onlyA ? l.compareOnlyOriginal : (p.onlyB ? l.compareOnlyRevised : l.compareChanges(changeCount(p.parts)))),
                  const SizedBox(height: PSpace.sm),
                  PaperlyCard(child: _DiffText(parts: p.parts)),
                  const SizedBox(height: PSpace.md),
                ],
            ],
          ],
        ],
      ),
    );
  }

  Widget _metric(BuildContext context, String value, String label, {Color? color}) {
    final c = context.pc;
    return Column(
      children: [
        Text(value, style: PType.metric.copyWith(fontSize: 22, color: color ?? c.textPrimary)),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: PType.labelSm.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }

  Widget _slot(BuildContext context, String label, Document? d, VoidCallback onPick) {
    final l = context.l10n;
    final c = context.pc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: PType.labelLg.copyWith(color: c.textSecondary)),
        const SizedBox(height: 6),
        d == null
            ? PaperlyCard(
                onTap: onPick,
                color: c.container,
                child: Row(
                  children: [
                    PaperlyIconTile(icon: Icons.add_rounded, size: 40, color: c.brand),
                    const SizedBox(width: PSpace.md),
                    Expanded(child: Text(l.compareChoose, style: PType.titleMd)),
                  ],
                ),
              )
            : PaperlyDocumentRow(
                title: d.displayName,
                meta: documentMeta(context, d),
                thumbnail: DocumentThumbnail(doc: d),
                onTap: onPick,
              ),
      ],
    );
  }
}

class _DiffText extends StatelessWidget {
  const _DiffText({required this.parts});
  final List<DiffPart> parts;
  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final l = context.l10n;
    // Long unchanged runs are shortened to their ends so the changes stay readable.
    String trim(String s) {
      final w = diffTokens(s);
      return w.length <= 16 ? s : '${w.take(6).join(' ')} … ${w.skip(w.length - 6).join(' ')}';
    }

    return Semantics(
      label: l.compareSemantics,
      child: Text.rich(
        TextSpan(
          children: [
            for (final p in parts)
              switch (p.op) {
                DiffOp.same => TextSpan(
                  text: '${trim(p.text)} ',
                  style: TextStyle(color: c.textSecondary),
                ),
                DiffOp.added => TextSpan(
                  text: '${p.text} ',
                  style: TextStyle(color: c.successOn, backgroundColor: c.successTint, fontWeight: FontWeight.w600),
                ),
                DiffOp.removed => TextSpan(
                  text: '${p.text} ',
                  style: TextStyle(color: c.error, backgroundColor: c.errorTint, decoration: TextDecoration.lineThrough),
                ),
              },
          ],
        ),
        style: PType.bodyMd.copyWith(height: 1.5),
      ),
    );
  }
}
