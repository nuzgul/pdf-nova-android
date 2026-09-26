import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/ai/ai_models.dart';
import '../../core/ai/doc_index.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/errors/paperly_failure.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../files/document_actions.dart';
import '../pdf_editor/editor_workspace.dart' show EditorPageBar;
import 'ai_assistant_screen.dart' show cloudAiProvider;
import 'cloud_gate.dart';
import 'study_sets.dart';

enum _Scope { page, range, document }

/// What the Study screen can make. [askMe] is a practice session built on exam questions.
const learnKinds = [StudyKind.notes, StudyKind.concepts, StudyKind.glossary, StudyKind.explain, StudyKind.summary, StudyKind.outline, StudyKind.mindmap, StudyKind.formulas, StudyKind.compare];
const practiseKinds = [StudyKind.flashcards, StudyKind.quiz, StudyKind.qa, StudyKind.exam, StudyKind.likely, StudyKind.review];

String studyKindLabel(AppLocalizations l, StudyKind k) => switch (k) {
  StudyKind.notes => l.studyNotes,
  StudyKind.concepts => l.studyConcepts,
  StudyKind.glossary => l.studyGlossary,
  StudyKind.explain => l.studyExplain,
  StudyKind.summary => l.studySummary,
  StudyKind.outline => l.studyOutline,
  StudyKind.mindmap => l.studyMindmap,
  StudyKind.formulas => l.studyFormulas,
  StudyKind.compare => l.studyCompare,
  StudyKind.flashcards => l.studyFlashcards,
  StudyKind.quiz => l.studyQuiz,
  StudyKind.qa => l.studyQa,
  StudyKind.exam => l.studyExam,
  StudyKind.likely => l.studyLikely,
  StudyKind.review => l.studyReview,
};

IconData studyKindIcon(StudyKind k) => switch (k) {
  StudyKind.notes => Icons.sticky_note_2_outlined,
  StudyKind.concepts => Icons.lightbulb_outline_rounded,
  StudyKind.glossary => Icons.menu_book_outlined,
  StudyKind.explain => Icons.child_care_outlined,
  StudyKind.summary => Icons.summarize_outlined,
  StudyKind.outline => Icons.format_list_bulleted_rounded,
  StudyKind.mindmap => Icons.account_tree_outlined,
  StudyKind.formulas => Icons.functions_rounded,
  StudyKind.compare => Icons.compare_arrows_rounded,
  StudyKind.flashcards => Icons.style_outlined,
  StudyKind.quiz => Icons.quiz_outlined,
  StudyKind.qa => Icons.question_answer_outlined,
  StudyKind.exam => Icons.assignment_outlined,
  StudyKind.likely => Icons.trending_up_rounded,
  StudyKind.review => Icons.replay_rounded,
};

/// Plain text of a study set (copy / share), with the source page of every item.
String studyAsText(AppLocalizations l, StudyKind kind, List<StudyItem> items) => [
  for (final i in items)
    [
      if (kind == StudyKind.outline || kind == StudyKind.mindmap) '${'  ' * i.level}• ${i.front}' else i.front,
      for (final (n, o) in i.options.indexed) '  ${String.fromCharCode(65 + n)}. $o${i.answer == n ? ' ✓' : ''}',
      ?i.back,
      if (i.source != null) '(${l.studySource(i.source!.page + 1)})',
    ].join('\n'),
].join('\n\n');

/// AI Study: notes, key concepts, glossary, simple explanations, section summaries, outlines, mind-map data,
/// formulas and comparisons to learn; flashcards, quizzes, practice and exam questions, memory review and an
/// "Ask me" tutor to practise. From the current page, a page range or the whole document (long documents are
/// covered evenly, not just their first pages). Every item links to the page it came from. Needs Cloud AI.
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
  bool _askMe = false;
  _Scope _scope = _Scope.document;
  int _page = 0;
  RangeValues? _range;
  bool _busy = false;
  StudyMaterial? _result;
  bool _askMeResult = false;
  List<Passage> _resultScope = const [];
  Object? _error;
  int _generation = 0; // new results reset the result view's state
  final _topic = TextEditingController();
  final _store = StudySetStore();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _topic.dispose();
    super.dispose();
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

  String _scopeLabel(AppLocalizations l) => switch (_scope) {
    _Scope.document => l.translateScopeDocument,
    _Scope.page => l.commonPageN(_page + 1),
    _Scope.range => l.studyPagesRange(_range!.start.round(), _range!.end.round()),
  };

  StudyKind get _effectiveKind => _askMe ? StudyKind.exam : _kind;

  Future<void> _generate() async {
    final l = context.l10n;
    final scope = _scoped;
    if (scope.isEmpty) {
      showPaperlySnack(context, l.aiNoTextBody);
      return;
    }
    if (_effectiveKind == StudyKind.compare && _topic.text.trim().isEmpty) {
      showPaperlySnack(context, l.studyCompareHint);
      return;
    }
    final provider = await requireCloud(context, ref);
    if (provider == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
    });
    try {
      final r = await provider.generateStudyMaterial(
        _corpus!,
        _effectiveKind,
        scope: scope,
        topic: _effectiveKind == StudyKind.compare ? _topic.text.trim() : null,
        count: _askMe ? 8 : null,
        locale: Localizations.localeOf(context).languageCode,
      );
      if (mounted) {
        setState(() {
          _result = r;
          _askMeResult = _askMe;
          _resultScope = scope;
          _generation++;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final r = _result;
    if (r == null || _doc == null) return;
    await _store.save(docId: _doc!.id, docName: _doc!.displayName, kind: r.kind, items: r.items, scope: _scopeLabel(context.l10n));
    if (mounted) showPaperlySnack(context, context.l10n.studySaved);
  }

  Future<void> _openSaved() async {
    final l = context.l10n;
    final sets = await _store.list(docId: _doc?.id);
    if (!mounted) return;
    final picked = await showPaperlySheet<StudySet>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => PaperlySheetBody(
          icon: Icons.bookmarks_outlined,
          title: l.studySavedSets,
          message: sets.isEmpty ? l.studyNoSavedSets : null,
          child: Column(
            children: [
              for (final s in sets)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(studyKindIcon(s.kind)),
                  title: Text('${studyKindLabel(l, s.kind)} · ${s.items.length}'),
                  subtitle: Text('${s.scope} · ${MaterialLocalizations.of(ctx).formatMediumDate(s.createdAt)}'),
                  onTap: () => Navigator.pop(ctx, s),
                  trailing: IconButton(
                    tooltip: l.commonDelete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () async {
                      await _store.delete(s.id);
                      setSheet(() => sets.remove(s));
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _result = StudyMaterial(picked.kind, picked.items);
        _askMeResult = false;
        _kind = picked.kind;
        _askMe = false;
        _resultScope = _corpus?.passages ?? const [];
        _error = null;
        _generation++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final configured = ref.watch(cloudAiProvider) != null;
    final pages = _corpus?.pageTexts.first.length ?? 0;
    Widget chip(StudyKind k, {bool askMe = false}) => PaperlyFilterChip(
      label: askMe ? l.studyAskMe : studyKindLabel(l, k),
      icon: askMe ? Icons.record_voice_over_outlined : studyKindIcon(k),
      selected: askMe ? _askMe : (!_askMe && _kind == k),
      onTap: () => setState(() {
        _askMe = askMe;
        if (!askMe) _kind = k;
      }),
    );
    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(top: PSpace.md, bottom: 8),
      child: Text(t, style: PType.labelLg.copyWith(color: c.textSecondary)),
    );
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
        actions: [PaperlyIconButton(icon: Icons.bookmarks_outlined, tooltip: l.studySavedSets, onPressed: _doc == null ? null : _openSaved)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(PSpace.md),
        children: [
          if (!configured) ...[CloudNotConfiguredCard(message: l.studyNotConfigured), const SizedBox(height: PSpace.sm)],
          label(l.studyLearn),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final k in learnKinds) chip(k)]),
          label(l.studyPractise),
          Wrap(spacing: 8, runSpacing: 8, children: [for (final k in practiseKinds) chip(k), chip(StudyKind.exam, askMe: true)]),
          if (!_askMe && _kind == StudyKind.compare) ...[
            const SizedBox(height: PSpace.md),
            TextField(
              controller: _topic,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l.studyCompare, hintText: l.studyCompareHint),
            ),
          ],
          label(l.studyScope),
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
          PaperlyPrimaryButton(label: _askMe ? l.studyAskMeStart : l.studyGenerate, icon: Icons.auto_awesome, onPressed: _busy || !configured || _corpus == null ? null : _generate),
          if (_busy) ...[const SizedBox(height: PSpace.md), const LinearProgressIndicator()],
          if (_error != null) ...[
            const SizedBox(height: PSpace.md),
            Text(_error is PaperlyFailure && (_error as PaperlyFailure).detail == 'no study items' ? l.studyNothingFound : failureMessage(l, _error!), style: PType.bodyMd.copyWith(color: c.error)),
          ],
          if (_result != null) ...[
            const SizedBox(height: PSpace.lg),
            if (_askMeResult)
              AskMeSession(key: ValueKey(_generation), items: _result!.items, corpus: _corpus!, scope: _resultScope, onSource: _openPage)
            else
              StudyResultView(key: ValueKey(_generation), kind: _result!.kind, items: _result!.items, onSource: _openPage),
            const SizedBox(height: PSpace.sm),
            Text(l.aiGeneratedNote, style: PType.labelSm.copyWith(color: c.textTertiary)),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: () => Clipboard.setData(ClipboardData(text: studyAsText(l, _result!.kind, _result!.items))).then((_) => mounted ? showPaperlySnack(this.context, l.commonCopied) : null),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  label: Text(l.commonCopy),
                ),
                TextButton.icon(
                  onPressed: () => SharePlus.instance.share(ShareParams(text: studyAsText(l, _result!.kind, _result!.items))),
                  icon: const Icon(Icons.ios_share_rounded, size: 18),
                  label: Text(l.commonShare),
                ),
                TextButton.icon(onPressed: _busy || _corpus == null ? null : _generate, icon: const Icon(Icons.refresh_rounded, size: 18), label: Text(l.studyRegenerate)),
                TextButton.icon(onPressed: _save, icon: const Icon(Icons.bookmark_add_outlined, size: 18), label: Text(l.studySave)),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _openPage(int page) {
    if (_doc != null) context.push('/viewer?doc=${_doc!.id}&page=${page + 1}');
  }
}

/// A link to the item's page ("Source: page 12"); nothing when the model gave no valid source.
class StudySourceLink extends StatelessWidget {
  const StudySourceLink(this.source, this.onSource, {super.key});
  final SourceRef? source;
  final ValueChanged<int> onSource;

  @override
  Widget build(BuildContext context) {
    final s = source;
    if (s == null) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: EdgeInsets.zero),
        onPressed: () => onSource(s.page),
        icon: const Icon(Icons.menu_book_outlined, size: 16),
        label: Text(context.l10n.studySource(s.page + 1)),
      ),
    );
  }
}

/// Generated study material, shown the way each mode is used: flip cards, a scored quiz, questions with hidden
/// answers, a review pass, an indented outline / mind map, or plain cards.
class StudyResultView extends StatefulWidget {
  const StudyResultView({super.key, required this.kind, required this.items, required this.onSource});
  final StudyKind kind;
  final List<StudyItem> items;
  final ValueChanged<int> onSource;
  @override
  State<StudyResultView> createState() => _StudyResultViewState();
}

class _StudyResultViewState extends State<StudyResultView> {
  final _open = <int>{}; // flipped cards / revealed answers
  final _chosen = <int, int>{}; // quiz item → chosen option
  final _known = <int>{}, _again = <int>{}; // memory review

  bool get _hidesAnswers => const {StudyKind.exam, StudyKind.qa, StudyKind.likely}.contains(widget.kind);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final items = widget.items;
    switch (widget.kind) {
      case StudyKind.outline || StudyKind.mindmap:
        return PaperlyCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final i in items)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: 18.0 * i.level, bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6, right: 8),
                        child: Icon(i.level == 0 ? Icons.circle : (i.level == 1 ? Icons.circle_outlined : Icons.remove_rounded), size: i.level == 0 ? 10 : 8, color: c.brand),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(i.front, style: i.level == 0 ? PType.titleMd : (i.level == 1 ? PType.labelLg.copyWith(fontWeight: FontWeight.w600) : PType.bodyMd)),
                            if (i.back != null) Text(i.back!, style: PType.bodySm.copyWith(color: c.textSecondary)),
                            StudySourceLink(i.source, widget.onSource),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      case StudyKind.quiz:
        return Column(
          children: [
            if (_chosen.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: PSpace.sm),
                child: Text(l.studyScore(_chosen.entries.where((e) => items[e.key].answer == e.value).length, items.length), style: PType.titleMd),
              ),
            for (final (i, item) in items.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: PSpace.sm),
                child: PaperlyCard(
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
                            icon: _chosen[i] == null ? null : (n == item.answer ? Icons.check_circle_rounded : (n == _chosen[i] ? Icons.cancel_rounded : null)),
                            selected: _chosen[i] == n || (_chosen[i] != null && n == item.answer),
                            onTap: _chosen[i] != null ? () {} : () => setState(() => _chosen[i] = n),
                          ),
                        ),
                      if (_chosen[i] != null) ...[
                        Text(
                          _chosen[i] == item.answer ? l.studyCorrect : l.studyIncorrect(item.options[item.answer!]),
                          style: PType.labelLg.copyWith(color: _chosen[i] == item.answer ? c.successOn : c.error),
                        ),
                        if (item.back != null) Text(item.back!, style: PType.bodySm.copyWith(color: c.textSecondary)),
                      ],
                      StudySourceLink(item.source, widget.onSource),
                    ],
                  ),
                ),
              ),
          ],
        );
      case StudyKind.flashcards || StudyKind.review:
        final review = widget.kind == StudyKind.review;
        final done = review && _known.length + _again.length == items.length;
        return Column(
          children: [
            if (review)
              Padding(
                padding: const EdgeInsets.only(bottom: PSpace.sm),
                child: Row(
                  children: [
                    Expanded(child: Text(done ? l.studyReviewDone(_known.length, items.length) : l.studyReviewProgress(_known.length + _again.length, items.length), style: PType.titleMd)),
                    if (done && _again.isNotEmpty)
                      TextButton(
                        onPressed: () => setState(() {
                          _open.removeAll(_again);
                          _again.clear();
                        }),
                        child: Text(l.studyReviewAgain),
                      ),
                  ],
                ),
              ),
            for (final (i, item) in items.indexed)
              if (!review || !_known.contains(i) || done)
                Padding(
                  padding: const EdgeInsets.only(bottom: PSpace.sm),
                  child: PaperlyCard(
                    onTap: () => setState(() => _open.contains(i) ? _open.remove(i) : _open.add(i)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_open.contains(i) ? (item.back ?? '') : item.front, style: PType.titleMd.copyWith(color: _open.contains(i) ? c.brand : c.textPrimary)),
                        const SizedBox(height: 6),
                        Text(_open.contains(i) ? l.studyFlipBack : l.studyFlip, style: PType.labelSm.copyWith(color: c.textTertiary)),
                        if (review && _open.contains(i) && !_known.contains(i) && !_again.contains(i))
                          Row(
                            children: [
                              TextButton.icon(onPressed: () => setState(() => _known.add(i)), icon: const Icon(Icons.check_rounded, size: 18), label: Text(l.studyGotIt)),
                              TextButton.icon(onPressed: () => setState(() => _again.add(i)), icon: const Icon(Icons.replay_rounded, size: 18), label: Text(l.studyAgain)),
                            ],
                          ),
                        StudySourceLink(item.source, widget.onSource),
                      ],
                    ),
                  ),
                ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_hidesAnswers)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: () => setState(() => _open.length == items.length ? _open.clear() : _open.addAll(List.generate(items.length, (i) => i))),
                  child: Text(_open.length == items.length ? l.studyHideAllAnswers : l.studyShowAllAnswers),
                ),
              ),
            for (final (i, item) in items.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: PSpace.sm),
                child: PaperlyCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(
                        _hidesAnswers ? '${i + 1}. ${item.front}' : item.front,
                        style: widget.kind == StudyKind.notes ? PType.bodyMd : (widget.kind == StudyKind.formulas ? PType.titleMd.copyWith(fontFamily: 'monospace') : PType.titleMd),
                      ),
                      if (item.back != null)
                        if (_hidesAnswers && !_open.contains(i))
                          TextButton(
                            style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
                            onPressed: () => setState(() => _open.add(i)),
                            child: Text(l.studyShowAnswer),
                          )
                        else ...[
                          const SizedBox(height: 6),
                          SelectableText(item.back!, style: PType.bodyMd.copyWith(height: 1.45)),
                        ],
                      StudySourceLink(item.source, widget.onSource),
                    ],
                  ),
                ),
              ),
          ],
        );
    }
  }
}

/// "Ask me": one question at a time; the user answers in their own words, the tutor scores it against the
/// document, explains what's missing, then the next question.
class AskMeSession extends ConsumerStatefulWidget {
  const AskMeSession({super.key, required this.items, required this.corpus, required this.scope, required this.onSource});
  final List<StudyItem> items;
  final AiCorpus corpus;
  final List<Passage> scope;
  final ValueChanged<int> onSource;
  @override
  ConsumerState<AskMeSession> createState() => _AskMeSessionState();
}

class _AskMeSessionState extends ConsumerState<AskMeSession> {
  int _i = 0;
  final _answer = TextEditingController();
  StudyAssessment? _result;
  bool _checking = false;
  Object? _error;
  final _scores = <int>[];

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final item = widget.items[_i];
    final provider = await requireCloud(context, ref);
    if (provider == null || !mounted) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final page = item.source?.page;
      final near = page == null ? widget.scope.take(6).toList() : widget.scope.where((p) => (p.page - page).abs() <= 1).take(8).toList();
      final r = await provider.assessAnswer(
        widget.corpus,
        question: item.front,
        expected: item.back ?? '',
        answer: _answer.text.trim(),
        scope: near.isEmpty ? widget.scope.take(6).toList() : near,
        locale: Localizations.localeOf(context).languageCode,
      );
      if (mounted) {
        setState(() {
          _result = r;
          _scores.add(r.score);
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    if (_i >= widget.items.length) {
      final avg = _scores.isEmpty ? 0 : (_scores.reduce((a, b) => a + b) / _scores.length).round();
      return PaperlyCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.studyAskMeDone(_scores.length), style: PType.titleMd),
            const SizedBox(height: 6),
            Text(l.studyAverageScore(avg), style: PType.bodyMd.copyWith(color: c.textSecondary)),
          ],
        ),
      );
    }
    final item = widget.items[_i];
    final r = _result;
    final verdictColor = r == null ? c.textPrimary : (r.verdict == 'correct' ? c.successOn : (r.verdict == 'partly' ? c.warningOn : c.error));
    return PaperlyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.studyQuestionOf(_i + 1, widget.items.length), style: PType.labelMd.copyWith(color: c.textTertiary)),
          const SizedBox(height: 4),
          Text(item.front, style: PType.titleMd),
          StudySourceLink(item.source, widget.onSource),
          const SizedBox(height: PSpace.sm),
          TextField(
            controller: _answer,
            minLines: 2,
            maxLines: 6,
            enabled: r == null && !_checking,
            decoration: InputDecoration(labelText: l.studyYourAnswer),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: PSpace.sm),
          if (r == null)
            FilledButton(
              onPressed: _checking || _answer.text.trim().isEmpty ? null : _check,
              child: _checking ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(l.studyCheckAnswer),
            )
          else ...[
            Text(
              '${switch (r.verdict) {
                'correct' => l.studyVerdictCorrect,
                'partly' => l.studyVerdictPartly,
                _ => l.studyVerdictIncorrect,
              }} · ${r.score}/100',
              style: PType.titleMd.copyWith(color: verdictColor),
            ),
            const SizedBox(height: 4),
            Text(r.feedback, style: PType.bodyMd),
            if (r.missing.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(l.studyMissing, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
              for (final m in r.missing) Text('• $m', style: PType.bodyMd.copyWith(color: c.textSecondary)),
            ],
            if (item.back != null) ...[
              const SizedBox(height: 6),
              Text(l.studyModelAnswer, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
              Text(item.back!, style: PType.bodyMd.copyWith(color: c.textSecondary)),
            ],
            StudySourceLink(r.source ?? item.source, widget.onSource),
            const SizedBox(height: PSpace.sm),
            FilledButton(
              onPressed: () => setState(() {
                _i++;
                _result = null;
                _answer.clear();
              }),
              child: Text(_i + 1 < widget.items.length ? l.studyNextQuestion : l.commonDone),
            ),
          ],
          if (_error != null) Text(failureMessage(l, _error!), style: PType.bodyMd.copyWith(color: c.error)),
        ],
      ),
    );
  }
}
