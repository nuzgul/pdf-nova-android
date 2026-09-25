import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/ai/ai_models.dart';
import '../../core/ai/doc_index.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../files/document_actions.dart';
import '../pdf_editor/editor_workspace.dart' show EditorPageBar;
import 'ai_assistant_screen.dart' show cloudAiProvider;
import 'cloud_gate.dart';

enum _Scope { page, range, document }

String studyKindLabel(AppLocalizations l, StudyKind k) => switch (k) {
  StudyKind.notes => l.studyNotes,
  StudyKind.flashcards => l.studyFlashcards,
  StudyKind.quiz => l.studyQuiz,
  StudyKind.qa => l.studyQa,
  StudyKind.glossary => l.studyGlossary,
  StudyKind.explain => l.studyExplain,
};

IconData studyKindIcon(StudyKind k) => switch (k) {
  StudyKind.notes => Icons.sticky_note_2_outlined,
  StudyKind.flashcards => Icons.style_outlined,
  StudyKind.quiz => Icons.quiz_outlined,
  StudyKind.qa => Icons.question_answer_outlined,
  StudyKind.glossary => Icons.menu_book_outlined,
  StudyKind.explain => Icons.lightbulb_outline_rounded,
};

/// AI Study: notes, flashcards, quiz, Q&A, glossary or explanations from the current page, a page range or the
/// whole document. Every item links to the page it came from. Needs Cloud AI (says so when missing).
class StudyScreen extends ConsumerStatefulWidget {
  const StudyScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends ConsumerState<StudyScreen> {
  Document? _doc;
  AiCorpus? _corpus;
  (int, int)? _ocr; // scanned pages being read: done, total
  StudyKind _kind = StudyKind.flashcards;
  _Scope _scope = _Scope.document;
  int _page = 0;
  RangeValues? _range;
  bool _busy = false;
  StudyMaterial? _result;
  Object? _error;
  final _flipped = <int>{};
  final _chosen = <int, int>{}; // quiz item → chosen option

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final repo = ref.read(documentRepositoryProvider);
    var d = widget.docId.isEmpty ? null : await repo.byId(widget.docId);
    if (d == null && mounted) d = (await pickDocuments(context, ref)).firstOrNull;
    if (!mounted) return;
    if (d == null) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() => _doc = d);
    try {
      final loaded = await loadCorpus(context, [d], onOcr: (n, t) => mounted ? setState(() => _ocr = (n, t)) : null);
      if (!mounted) return;
      setState(() {
        _corpus = loaded?.$1;
        final n = _corpus?.pageTexts.first.length ?? 1;
        _range = RangeValues(1, n.toDouble());
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  List<Passage> get _scoped {
    final all = _corpus!.passages;
    return switch (_scope) {
      _Scope.document => all,
      _Scope.page => all.where((p) => p.page == _page).toList(),
      _Scope.range => all.where((p) => p.page + 1 >= _range!.start.round() && p.page + 1 <= _range!.end.round()).toList(),
    };
  }

  Future<void> _generate() async {
    final l = context.l10n;
    final scope = _scoped;
    if (scope.isEmpty) {
      showPaperlySnack(context, l.aiNoTextBody);
      return;
    }
    final provider = await requireCloud(context, ref);
    if (provider == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
      _flipped.clear();
      _chosen.clear();
    });
    try {
      final r = await provider.generateStudyMaterial(_corpus!, _kind, scope: scope, locale: Localizations.localeOf(context).languageCode);
      if (mounted) setState(() => _result = r);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final configured = ref.watch(cloudAiProvider) != null;
    final pages = _corpus?.pageTexts.first.length ?? 0;
    return Scaffold(
      appBar: PaperlyFlowHeader(
        title: l.toolStudy,
        titleBadge: PaperlyAiBadge(label: l.badgeAi),
        subtitle: _doc == null
            ? null
            : Text(
                _doc!.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PType.bodySm.copyWith(color: c.textSecondary),
              ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(PSpace.md),
        children: [
          if (!configured) ...[CloudNotConfiguredCard(message: l.studyNotConfigured), const SizedBox(height: PSpace.md)],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final k in StudyKind.values) PaperlyFilterChip(label: studyKindLabel(l, k), icon: studyKindIcon(k), selected: _kind == k, onTap: () => setState(() => _kind = k))],
          ),
          const SizedBox(height: PSpace.md),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PaperlyFilterChip(label: l.studyScopePage, selected: _scope == _Scope.page, onTap: () => setState(() => _scope = _Scope.page)),
              PaperlyFilterChip(label: l.studyScopeRange, selected: _scope == _Scope.range, onTap: () => setState(() => _scope = _Scope.range)),
              PaperlyFilterChip(label: l.translateScopeDocument, selected: _scope == _Scope.document, onTap: () => setState(() => _scope = _Scope.document)),
            ],
          ),
          if (_corpus == null && _error == null) ...[const SizedBox(height: PSpace.md), _ocr == null ? const LinearProgressIndicator() : OcrProgress(_ocr!.$1, _ocr!.$2)],
          if (_scope == _Scope.page && pages > 0) EditorPageBar(page: _page.clamp(0, pages - 1), count: pages, onPage: (v) => setState(() => _page = v)),
          if (_scope == _Scope.range && pages > 1 && _range != null) ...[
            RangeSlider(
              values: _range!,
              min: 1,
              max: pages.toDouble(),
              divisions: pages - 1,
              labels: RangeLabels('${_range!.start.round()}', '${_range!.end.round()}'),
              onChanged: (v) => setState(() => _range = v),
            ),
            Center(
              child: Text(l.studyPagesRange(_range!.start.round(), _range!.end.round()), style: PType.labelMd.copyWith(color: c.textSecondary)),
            ),
          ],
          const SizedBox(height: PSpace.lg),
          PaperlyPrimaryButton(label: l.studyGenerate, icon: Icons.auto_awesome, onPressed: _busy || !configured || _corpus == null ? null : _generate),
          if (_busy) ...[const SizedBox(height: PSpace.md), const LinearProgressIndicator()],
          if (_error != null) ...[const SizedBox(height: PSpace.md), Text(failureMessage(l, _error!), style: PType.bodyMd.copyWith(color: c.error))],
          if (_result != null) ...[
            const SizedBox(height: PSpace.lg),
            if (_result!.kind == StudyKind.quiz && _chosen.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: PSpace.sm),
                child: Text(l.studyScore(_chosen.entries.where((e) => _result!.items[e.key].answer == e.value).length, _result!.items.length), style: PType.titleMd),
              ),
            for (final (i, item) in _result!.items.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: PSpace.sm),
                child: _item(context, i, item),
              ),
            Text(l.aiGeneratedNote, style: PType.labelSm.copyWith(color: c.textTertiary)),
            TextButton.icon(
              onPressed: () => Clipboard.setData(ClipboardData(text: _asText(l))).then((_) => mounted ? showPaperlySnack(this.context, l.commonCopied) : null),
              icon: const Icon(Icons.copy_rounded, size: 18),
              label: Text(l.commonCopy),
            ),
          ],
        ],
      ),
    );
  }

  String _asText(AppLocalizations l) => [
    for (final i in _result!.items)
      [
        i.front,
        for (final (n, o) in i.options.indexed) '  ${String.fromCharCode(65 + n)}. $o${i.answer == n ? ' ✓' : ''}',
        ?i.back,
        if (i.source != null) '(${l.commonPageN(i.source!.page + 1)})',
      ].join('\n'),
  ].join('\n\n');

  Widget _pageLink(BuildContext context, SourceRef? s) {
    if (s == null || _doc == null) return const SizedBox.shrink();
    final l = context.l10n;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: EdgeInsets.zero),
        onPressed: () => context.push('/viewer?doc=${_doc!.id}&page=${s.page + 1}'),
        icon: const Icon(Icons.menu_book_outlined, size: 16),
        label: Text(l.commonPageN(s.page + 1)),
      ),
    );
  }

  Widget _item(BuildContext context, int i, StudyItem item) {
    final l = context.l10n;
    final c = context.pc;
    switch (_result!.kind) {
      case StudyKind.flashcards:
        final flipped = _flipped.contains(i);
        return PaperlyCard(
          onTap: () => setState(() => flipped ? _flipped.remove(i) : _flipped.add(i)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(flipped ? (item.back ?? '') : item.front, style: PType.titleMd.copyWith(color: flipped ? c.brand : c.textPrimary)),
              const SizedBox(height: 6),
              Text(flipped ? l.studyFlipBack : l.studyFlip, style: PType.labelSm.copyWith(color: c.textTertiary)),
              _pageLink(context, item.source),
            ],
          ),
        );
      case StudyKind.quiz:
        final chosen = _chosen[i];
        return PaperlyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.front, style: PType.titleMd),
              const SizedBox(height: 8),
              for (final (n, o) in item.options.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: PaperlyFilterChip(
                    label: o,
                    icon: chosen == null ? null : (n == item.answer ? Icons.check_circle_rounded : (n == chosen ? Icons.cancel_rounded : null)),
                    selected: chosen == n || (chosen != null && n == item.answer),
                    onTap: chosen != null ? () {} : () => setState(() => _chosen[i] = n),
                  ),
                ),
              if (chosen != null)
                Text(chosen == item.answer ? l.studyCorrect : l.studyIncorrect(item.options[item.answer!]), style: PType.labelLg.copyWith(color: chosen == item.answer ? c.successOn : c.error)),
              _pageLink(context, item.source),
            ],
          ),
        );
      default:
        return PaperlyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(item.front, style: _result!.kind == StudyKind.notes ? PType.bodyMd : PType.titleMd),
              if (item.back != null) ...[const SizedBox(height: 6), SelectableText(item.back!, style: PType.bodyMd.copyWith(height: 1.45))],
              _pageLink(context, item.source),
            ],
          ),
        );
    }
  }
}
