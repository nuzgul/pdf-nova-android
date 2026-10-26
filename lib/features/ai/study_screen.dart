import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/ai/ai_models.dart';
import '../../core/ai/doc_index.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/files/document_repository.dart';
import '../../core/ocr/receipt_parser.dart' show csvEscape;
import '../../core/pdf/pdf_tools.dart' show detectHeadings;
import '../../core/pdf/sf_ops.dart' show Fonts;
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../core/utilities/support_mail.dart';
import '../../l10n/generated/app_localizations.dart';
import '../conversion/simple_tools.dart' show textToPdf;
import '../files/document_actions.dart';
import '../files/save_location.dart';
import '../pdf_editor/editor_workspace.dart' show EditorPageBar;
import '../premium/profile_sheet.dart';
import 'ai_assistant_screen.dart' show cloudAiProvider;
import 'cloud_gate.dart';
import 'study_sets.dart';
import '../tools/workspace_ui.dart';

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
  const StudyScreen({super.key, required this.docId, this.extraDocIds = const []});
  final String docId;
  final List<String> extraDocIds; // a study bundle: more documents studied together (Ask Across → Study)
  @override
  ConsumerState<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends ConsumerState<StudyScreen> {
  Document? _doc;
  List<Document> _docs = const []; // the bundle, in corpus order ([_doc] first)
  static const _maxDocs = 5;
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
  int _count = 10; // practice sets: how many cards / questions to ask for
  bool _exporting = false;
  final _topic = TextEditingController();
  final _store = StudySetStore();
  List<({String title, int page, int level})>? _topics; // detected headings: tap to study that section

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
    final first = d;
    final extra = [
      for (final id in widget.extraDocIds)
        if (id != first.id) ?await repo.byId(id),
    ];
    if (!mounted) return;
    setState(() {
      _doc = first;
      _docs = [first, ...extra].take(_maxDocs).toList();
    });
    detectHeadings(first.path).then((t) {
      if (!mounted) return;
      setState(
        () => _topics = [
          for (final h in t)
            if (h.level == 0) h,
        ].take(8).toList(),
      );
    }, onError: (_) {});
    await _index();
  }

  /// Reads the bundle's text (OCR for scanned pages). Page and range scopes apply to the first document.
  Future<void> _index() async {
    setState(() {
      _corpus = null;
      _error = null;
      _result = null;
    });
    try {
      final loaded = await loadCorpus(context, _docs, onOcr: (n, t) => mounted ? setState(() => _ocr = (n, t)) : null);
      if (!mounted) return;
      setState(() {
        _corpus = loaded?.$1;
        if (loaded != null) _docs = loaded.$2;
        final n = _corpus?.pageTexts.first.length ?? 1;
        _range = RangeValues(1, n.toDouble());
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _addDocs() async {
    final picked = await pickDocuments(context, ref, multi: true);
    if (!mounted) return;
    final add = [
      for (final d in picked)
        if (!_docs.any((e) => e.id == d.id)) d,
    ];
    if (add.isEmpty) return;
    setState(() => _docs = [..._docs, ...add].take(_maxDocs).toList());
    await _index();
  }

  Future<void> _removeDoc(Document d) async {
    setState(
      () => _docs = [
        for (final e in _docs)
          if (e.id != d.id) e,
      ],
    );
    await _index();
  }

  /// "A", "B", … for citations when several documents are studied together.
  List<String> get _labels => _docs.length < 2 ? const [] : [for (var i = 0; i < _docs.length; i++) String.fromCharCode(65 + i)];

  List<Passage> get _scoped {
    final all = _corpus!.passages;
    return switch (_scope) {
      _Scope.document => all,
      _Scope.page => all.where((p) => p.doc == 0 && p.page == _page).toList(),
      _Scope.range => all.where((p) => p.doc == 0 && p.page + 1 >= _range!.start.round() && p.page + 1 <= _range!.end.round()).toList(),
    };
  }

  String _scopeLabel(AppLocalizations l) => switch (_scope) {
    _Scope.document => _docs.length > 1 ? l.studyAllDocs(_docs.length) : l.translateScopeDocument,
    _Scope.page => l.commonPageN(_page + 1),
    _Scope.range => l.studyPagesRange(_range!.start.round(), _range!.end.round()),
  };

  StudyKind get _effectiveKind => _askMe ? StudyKind.exam : _kind;

  Future<void> _generate() async {
    final l = context.l10n;
    final scope = _scoped;
    if (scope.isEmpty) {
      showPdfNovaSnack(context, l.aiNoTextBody);
      return;
    }
    if (_effectiveKind == StudyKind.compare && _topic.text.trim().isEmpty) {
      showPdfNovaSnack(context, l.studyCompareHint);
      return;
    }
    final provider = await requireCloud(context, ref, proOnly: true);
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
        count: _askMe ? 8 : (practiseKinds.contains(_effectiveKind) ? _count : null),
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
    if (mounted) showPdfNovaSnack(context, context.l10n.studySaved);
  }

  /// Flashcard-style sets as an Anki-importable CSV (front, back), or any set as a PDF; saved like other outputs.
  Future<void> _export({required bool anki}) async {
    final r = _result;
    final d = _doc;
    if (r == null || d == null) return;
    final l = context.l10n;
    setState(() => _exporting = true);
    try {
      final base = '${d.displayName.replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '')} ${studyKindLabel(l, r.kind)}';
      final List<int> bytes;
      if (anki) {
        String back(StudyItem i) => [if (i.answer != null && i.answer! < i.options.length) i.options[i.answer!], ?i.back].join(' — ');
        bytes = [
          0xEF,
          0xBB,
          0xBF,
          ...utf8.encode([for (final i in r.items) '${csvEscape(i.front)},${csvEscape(back(i))}'].join('\r\n')),
        ];
      } else {
        bytes = await textToPdf('${studyKindLabel(l, r.kind)} — ${d.displayName}\n\n${studyAsText(l, r.kind, r.items)}', await Fonts.load());
      }
      final saved = await ref.read(documentRepositoryProvider).saveBytes(bytes, '$base.${anki ? 'csv' : 'pdf'}', sourceType: SourceType.converted);
      if (!mounted) return;
      final where = await publishSaved(context, ref, [saved]);
      if (mounted) showPdfNovaSnack(context, where == null ? l.successSavedToLibrary : l.successSavedTo(where.shown));
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(l, e));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _openSaved() async {
    final l = context.l10n;
    final sets = await _store.list(docId: _doc?.id);
    if (!mounted) return;
    final picked = await showPdfNovaSheet<StudySet>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => PdfNovaSheetBody(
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

  Future<void> _exportSheet() async {
    final l = context.l10n;
    final cards = _result != null && _result!.items.any((i) => i.back != null || i.answer != null);
    final anki = await showPdfNovaSheet<bool>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        title: l.studyExportDeck,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (cards) ListTile(leading: const Icon(Icons.style_outlined), title: Text(l.studyExportAnki), onTap: () => Navigator.pop(ctx, true)),
            ListTile(leading: const Icon(Icons.picture_as_pdf_outlined), title: Text(l.studyExportPdf), onTap: () => Navigator.pop(ctx, false)),
          ],
        ),
      ),
    );
    if (anki != null) await _export(anki: anki);
  }

  /// A detected heading: study the pages of that section.
  void _studyTopic(int index) {
    final t = _topics![index];
    final pages = _corpus?.pageTexts.first.length ?? 0;
    if (pages == 0) return;
    final next = index + 1 < _topics!.length ? _topics![index + 1].page : pages;
    setState(() {
      _scope = _Scope.range;
      _range = RangeValues((t.page + 1).toDouble().clamp(1, pages.toDouble()), next.toDouble().clamp((t.page + 1).toDouble(), pages.toDouble()));
    });
  }

  Widget _card(List<Widget> children, {Color? color}) {
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color ?? c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: color == null ? PShadow.card(c) : null),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final configured = ref.watch(cloudAiProvider) != null;
    final pages = _corpus?.pageTexts.first.length ?? 0;
    Widget chip(StudyKind k, {bool askMe = false}) => PdfNovaFilterChip(
      label: askMe ? l.studyAskMe : studyKindLabel(l, k),
      icon: askMe ? Icons.record_voice_over_outlined : studyKindIcon(k),
      selected: askMe ? _askMe : (!_askMe && _kind == k),
      onTap: () => setState(() {
        _askMe = askMe;
        if (!askMe) _kind = k;
      }),
    );
    final result = _result;
    final canGenerate = !_busy && configured && _corpus != null;
    final examKind = _askMe ? null : _kind;
    Widget examOption(StudyKind? k, String title, String count) {
      final on = k == null ? _askMe : (!_askMe && _kind == k);
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: on ? c.brandTint.withValues(alpha: .6) : c.container,
          borderRadius: BorderRadius.circular(PRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.card),
            onTap: () => setState(() {
              _askMe = k == null;
              if (k != null) _kind = k;
            }),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: on ? c.brandStrong : c.outlineVariant),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                  ),
                  Text(count, style: PType.labelSm.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: PdfNovaFlowHeader(
        title: l.toolStudy,
        overline: l.catSmart,
        actions: [
          PdfNovaIconButton(icon: Icons.bookmarks_outlined, tooltip: l.studySavedSets, color: c.textSecondary, onPressed: _doc == null ? null : _openSaved),
          PdfNovaProfileButton(tooltip: l.profileTooltip, onTap: () => showProfileSheet(context, ref)),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.card,
          border: Border(top: BorderSide(color: c.outlineVariant.withValues(alpha: .3))),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 12),
            child: Row(
              children: [
                if (result != null && !_askMeResult && result.items.length > 1) ...[
                  Semantics(
                    button: true,
                    label: l.studyShuffle,
                    child: Material(
                      color: c.surfaceContainer,
                      borderRadius: BorderRadius.circular(PRadius.card),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(PRadius.card),
                        onTap: () => setState(() {
                          _result = StudyMaterial(result.kind, [...result.items]..shuffle());
                          _generation++;
                        }),
                        child: const SizedBox(width: 48, height: 48, child: Icon(Icons.shuffle_rounded)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: result != null
                      ? PdfNovaPrimaryButton(label: l.studyExportDeck, icon: Icons.ios_share_rounded, loading: _exporting, onPressed: _exporting ? null : _exportSheet)
                      : PdfNovaPrimaryButton(label: _askMe ? l.studyAskMeStart : l.studyGenerate, icon: Icons.auto_awesome, loading: _busy, onPressed: canGenerate ? _generate : null),
                ),
              ],
            ),
          ),
        ),
      ),
      body: PdfNovaBackdrop(
        style: DecorStyle.workflow,
        child: MoreBelowHint(
          hintKey: 'study',
          child: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              if (_docs.length > 1)
                _bundle(context, pages)
              else if (_doc != null)
                _card(color: c.container, [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Icon(Icons.picture_as_pdf_outlined, size: 18, color: c.brandStrong),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _doc!.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PType.titleSm.copyWith(color: c.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      StitchPill(
                        _corpus == null ? (_error == null ? l.studyReading : l.errTitle) : l.studyAiReady,
                        icon: Icons.circle,
                        color: _corpus == null ? c.textSecondary : c.successOn,
                        background: _corpus == null ? c.surfaceContainer : c.successTint.withValues(alpha: .6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [
                      pages > 0 ? l.commonPages(pages) : (_doc!.pageCount == null ? '' : l.commonPages(_doc!.pageCount!)),
                      _scopeLabel(l),
                      if (_docs.length > 1) l.studyAllDocs(_docs.length),
                    ].where((s) => s.isNotEmpty).join(' • '),
                    style: PType.bodySm.copyWith(color: c.textSecondary),
                  ),
                  if (_corpus == null && _error == null) ...[const SizedBox(height: 8), _ocr == null ? const LinearProgressIndicator() : OcrProgress(_ocr!.$1, _ocr!.$2)],
                  if (_docs.length > 1) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final (i, d) in _docs.indexed.skip(1))
                          InputChip(
                            label: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 180),
                              child: Text('${_labels[i]} · ${d.displayName}', overflow: TextOverflow.ellipsis),
                            ),
                            onDeleted: _corpus == null ? null : () => _removeDoc(d),
                          ),
                      ],
                    ),
                  ],
                  Wrap(
                    spacing: 8,
                    children: [
                      if (_docs.length < _maxDocs) TextButton.icon(onPressed: _corpus == null ? null : _addDocs, icon: const Icon(Icons.library_add_outlined, size: 18), label: Text(l.studyAddPdf)),
                      TextButton.icon(
                        onPressed: () => context.push('/ai/multi?doc=${_docs.first.id}${_docs.length > 1 ? '&docs=${_docs.skip(1).map((d) => d.id).join(',')}' : ''}'),
                        icon: const Icon(Icons.forum_outlined, size: 18),
                        label: Text(_docs.length > 1 ? l.studyAskAcross : l.studyAskDoc),
                      ),
                    ],
                  ),
                ]),
              const SizedBox(height: PSpace.md),
              if (!configured) ...[CloudNotConfiguredCard(message: l.studyNotConfigured), const SizedBox(height: PSpace.md)],
              if (_docs.length > 1)
                // Stitch "Study copilot across PDFs": cross-document modes.
                PdfNovaScrollCue(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final (k, icon, label) in [
                          (null, Icons.forum_outlined, l.studyCrossQa),
                          (StudyKind.flashcards, Icons.style_outlined, l.studyFlashcards),
                          (StudyKind.compare, Icons.compare_outlined, l.studyComparative),
                          (StudyKind.exam, Icons.quiz_outlined, l.studyExamQuiz),
                        ])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: Material(
                              color: k != null && !_askMe && _kind == k ? c.brandStrong : c.card,
                              borderRadius: BorderRadius.circular(PRadius.card),
                              elevation: 1,
                              shadowColor: Colors.black12,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(PRadius.card),
                                onTap: () {
                                  if (k == null) {
                                    context.push('/ai/multi?doc=${_docs.first.id}&docs=${_docs.skip(1).map((d) => d.id).join(',')}');
                                  } else {
                                    setState(() {
                                      _askMe = false;
                                      _kind = k;
                                    });
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  child: Row(
                                    children: [
                                      Icon(icon, size: 18, color: k != null && !_askMe && _kind == k ? Colors.white : c.textSecondary),
                                      const SizedBox(width: 6),
                                      Text(
                                        label,
                                        style: PType.labelMd.copyWith(color: k != null && !_askMe && _kind == k ? Colors.white : c.textPrimary, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              else
                PdfNovaSegmented<StudyKind?>(
                  value: _askMe ? null : _kind,
                  onChanged: (v) => setState(() {
                    _askMe = false;
                    if (v != null) _kind = v;
                  }),
                  segments: [
                    (value: StudyKind.flashcards, label: l.studyFlashcards, icon: Icons.style_outlined),
                    (value: StudyKind.quiz, label: l.studyPracticeQuiz, icon: Icons.quiz_outlined),
                    (value: StudyKind.notes, label: l.studySmartNotes, icon: Icons.summarize_outlined),
                  ],
                ),
              if (_docs.length > 1 && !_askMe && _kind == StudyKind.compare) ...[
                const SizedBox(height: PSpace.sm),
                TextField(
                  controller: _topic,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(labelText: l.studyCompare, hintText: l.studyCompareHint),
                ),
              ],
              const SizedBox(height: PSpace.md),
              if (_busy)
                _card([
                  Text(l.studyGenerating(_askMe ? l.studyAskMe : studyKindLabel(l, _kind)), style: PType.titleSm.copyWith(color: c.textPrimary)),
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(),
                ])
              else if (result != null) ...[
                if (_askMeResult)
                  AskMeSession(key: ValueKey(_generation), items: result.items, corpus: _corpus!, scope: _resultScope, onSource: _openPage, docLabels: _labels)
                else
                  StudyResultView(key: ValueKey(_generation), kind: result.kind, items: result.items, onSource: _openPage, docLabels: _labels),
                const SizedBox(height: PSpace.sm),
                Text(l.aiGeneratedNote, style: PType.labelSm.copyWith(color: c.textTertiary)),
                Wrap(
                  spacing: 4,
                  children: [
                    TextButton.icon(
                      onPressed: () => Clipboard.setData(ClipboardData(text: studyAsText(l, result.kind, result.items))).then((_) => mounted ? showPdfNovaSnack(this.context, l.commonCopied) : null),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: Text(l.commonCopy),
                    ),
                    TextButton.icon(
                      onPressed: () => SharePlus.instance.share(ShareParams(text: studyAsText(l, result.kind, result.items))),
                      icon: const Icon(Icons.ios_share_rounded, size: 18),
                      label: Text(l.commonShare),
                    ),
                    TextButton.icon(onPressed: canGenerate ? _generate : null, icon: const Icon(Icons.refresh_rounded, size: 18), label: Text(l.studyRegenerate)),
                    TextButton.icon(onPressed: _save, icon: const Icon(Icons.bookmark_add_outlined, size: 18), label: Text(l.studySave)),
                    TextButton.icon(onPressed: () => setState(() => _result = null), icon: const Icon(Icons.tune_rounded, size: 18), label: Text(l.studyNewSet)),
                    TextButton.icon(
                      onPressed: () => mailSupport(context, 'AI answer report', details: 'Reported AI study set:\n${studyAsText(l, result.kind, result.items)}'),
                      icon: const Icon(Icons.flag_outlined, size: 18),
                      label: Text(l.aiReportAnswer),
                    ),
                    TextButton.icon(
                      onPressed: () => mailSupport(context, 'AI answer report', details: 'Reported AI study set:\n${studyAsText(l, result.kind, result.items)}'),
                      icon: const Icon(Icons.flag_outlined, size: 18),
                      label: Text(l.aiReportAnswer),
                    ),
                  ],
                ),
              ] else
                _card(color: c.container, [
                  Row(
                    children: [
                      Icon(Icons.touch_app_outlined, size: 18, color: c.brandStrong),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(l.studyStartHint, style: PType.bodySm.copyWith(color: c.textSecondary)),
                      ),
                    ],
                  ),
                ]),
              if (_error != null) ...[
                const SizedBox(height: PSpace.md),
                Text(
                  _error is PdfNovaFailure && (_error as PdfNovaFailure).detail == 'no study items' ? l.studyNothingFound : failureMessage(l, _error!),
                  style: PType.bodyMd.copyWith(color: c.error),
                ),
              ],
              if (_topics != null && _topics!.isNotEmpty) ...[
                const SizedBox(height: PSpace.lg),
                Row(
                  children: [
                    Expanded(
                      child: Text(l.studyKeyTopics, style: PType.titleMd.copyWith(color: c.textPrimary)),
                    ),
                    Text(l.studyTopicsCount(_topics!.length), style: PType.labelMd.copyWith(color: c.brandStrong)),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (i, t) in _topics!.indexed)
                      ActionChip(
                        avatar: CircleAvatar(radius: 4, backgroundColor: i.isEven ? c.brandStrong : c.tertiary),
                        label: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 220),
                          child: Text(t.title, overflow: TextOverflow.ellipsis),
                        ),
                        tooltip: l.studySource(t.page + 1),
                        onPressed: () => _studyTopic(i),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: PSpace.lg),
              _card([
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: Icon(Icons.assignment_outlined, size: 20, color: c.brandStrong),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.studyExamTitle, style: PType.titleSm.copyWith(color: c.textPrimary)),
                          Text(l.studyExamSub(_scopeLabel(l)), style: PType.bodySm.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                examOption(StudyKind.quiz, l.studyMcq, l.studyQuestionsN(_count)),
                examOption(StudyKind.exam, l.studyExam, l.studyQuestionsN(_count)),
                examOption(null, l.studyAskMe, l.studyQuestionsN(8)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(l.studyHowMany, style: PType.labelMd.copyWith(color: c.textSecondary)),
                    const SizedBox(width: 8),
                    for (final n in const [5, 10, 20])
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: PdfNovaFilterChip(label: '$n', selected: _count == n, onTap: () => setState(() => _count = n)),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Material(
                  color: canGenerate ? c.surfaceContainer : c.container,
                  borderRadius: BorderRadius.circular(PRadius.card),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(PRadius.card),
                    onTap: canGenerate && (examKind == StudyKind.quiz || examKind == StudyKind.exam || _askMe) ? _generate : null,
                    child: SizedBox(
                      height: 44,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bolt_rounded, size: 18, color: c.brandStrong),
                          const SizedBox(width: 6),
                          Text(
                            _askMe ? l.studyAskMeStart : l.studyMockTest(_count),
                            style: PType.labelMd.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: PSpace.md),
              _card([
                Text(l.studyMoreModes, style: PType.titleSm.copyWith(color: c.textPrimary)),
                PdfNovaCapsLabel(l.studyLearn),
                Wrap(spacing: 8, runSpacing: 8, children: [for (final k in learnKinds) chip(k)]),
                PdfNovaCapsLabel(l.studyPractise),
                Wrap(spacing: 8, runSpacing: 8, children: [for (final k in practiseKinds) chip(k), chip(StudyKind.exam, askMe: true)]),
                if (!_askMe && _kind == StudyKind.compare) ...[
                  const SizedBox(height: PSpace.md),
                  TextField(
                    controller: _topic,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(labelText: l.studyCompare, hintText: l.studyCompareHint),
                  ),
                ],
                PdfNovaCapsLabel(l.studyScope),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    PdfNovaFilterChip(label: l.studyScopePage, selected: _scope == _Scope.page, onTap: () => setState(() => _scope = _Scope.page)),
                    PdfNovaFilterChip(label: l.studyScopeRange, selected: _scope == _Scope.range, onTap: () => setState(() => _scope = _Scope.range)),
                    PdfNovaFilterChip(label: l.translateScopeDocument, selected: _scope == _Scope.document, onTap: () => setState(() => _scope = _Scope.document)),
                  ],
                ),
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
              ]),
            ],
          ),
        ),
      ),
    );
  }

  /// Stitch "Active study bundle": every document of the bundle as a card (letter used in citations, pages,
  /// indexing state), add / remove, and what was read on-device.
  Widget _bundle(BuildContext context, int pages) {
    final l = context.l10n;
    final c = context.pc;
    final total = _corpus?.pageTexts.fold<int>(0, (n, p) => n + p.length);
    const icons = [Icons.menu_book_outlined, Icons.psychology_outlined, Icons.notes_rounded, Icons.science_outlined, Icons.history_edu_outlined];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: _corpus == null ? c.outline : c.brandStrong, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l.studyBundle.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
            ),
            StitchPill([l.studyAllDocs(_docs.length), if (total != null) l.commonPages(total)].join(' • ')),
            const SizedBox(width: 6),
            if (_docs.length < _maxDocs) StitchSmallButton(label: l.studyAddPdf, icon: Icons.add_rounded, onPressed: _corpus == null ? null : _addDocs),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 128,
          child: PdfNovaScrollCue(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _docs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final d = _docs[i];
                final read = _corpus != null && i < _corpus!.pageTexts.length;
                final textPages = read ? _corpus!.pageTexts[i].where((t) => t.trim().isNotEmpty).length : 0;
                final n = read ? _corpus!.pageTexts[i].length : (d.pageCount ?? 0);
                final ratio = n == 0 ? 0.0 : textPages / n;
                return Container(
                  width: 230,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(color: [c.brandTint, c.successTint.withValues(alpha: .6), c.warningTint][i % 3], borderRadius: BorderRadius.circular(PRadius.sm)),
                            child: Icon(icons[i % icons.length], size: 18, color: [c.brandStrong, c.successOn, c.warningOn][i % 3]),
                          ),
                          const Spacer(),
                          StitchPill(l.studyDocLabel(_labels[i])),
                          if (i > 0)
                            IconButton(
                              tooltip: l.commonDelete,
                              visualDensity: VisualDensity.compact,
                              onPressed: _corpus == null ? null : () => _removeDoc(d),
                              icon: const Icon(Icons.close_rounded, size: 16),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        d.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PType.titleSm.copyWith(color: c.textPrimary),
                      ),
                      Text([l.commonPages(n), if (read) l.studyIndexed((ratio * 100).round())].join(' • '), style: PType.bodySm.copyWith(color: read ? c.successOn : c.textSecondary)),
                      const Spacer(),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(value: read ? ratio : null, minHeight: 4, color: [c.brandStrong, c.successOn, c.warningOn][i % 3], backgroundColor: c.surfaceContainer),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
          child: Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 16, color: c.brandStrong),
              const SizedBox(width: 8),
              Expanded(
                child: Text(_corpus == null ? l.studyReading : l.studyBundleReady(_corpus!.passages.length), maxLines: 2, style: PType.labelSm.copyWith(color: c.textSecondary)),
              ),
            ],
          ),
        ),
        if (_corpus == null && _error == null) ...[const SizedBox(height: 8), _ocr == null ? const LinearProgressIndicator() : OcrProgress(_ocr!.$1, _ocr!.$2)],
      ],
    );
  }

  void _openPage(SourceRef s) {
    if (s.doc < _docs.length) context.push('/viewer?doc=${_docs[s.doc].id}&page=${s.page + 1}');
  }
}

/// A link to the item's page ("Source: page 12"); nothing when the model gave no valid source.
class StudySourceLink extends StatelessWidget {
  const StudySourceLink(this.source, this.onSource, {super.key, this.docLabels = const []});
  final SourceRef? source;
  final ValueChanged<SourceRef> onSource;
  final List<String> docLabels; // several documents: "B · Source: p. 4"

  @override
  Widget build(BuildContext context) {
    final s = source;
    if (s == null) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        style: TextButton.styleFrom(visualDensity: VisualDensity.compact, padding: EdgeInsets.zero),
        onPressed: () => onSource(s),
        icon: const Icon(Icons.menu_book_outlined, size: 16),
        label: Text(s.doc < docLabels.length ? '${docLabels[s.doc]} · ${context.l10n.studySource(s.page + 1)}' : context.l10n.studySource(s.page + 1)),
      ),
    );
  }
}

/// Generated study material, shown the way each mode is used: flip cards, a scored quiz, questions with hidden
/// answers, a review pass, an indented outline / mind map, or plain cards.
class StudyResultView extends StatefulWidget {
  const StudyResultView({super.key, required this.kind, required this.items, required this.onSource, this.docLabels = const []});
  final StudyKind kind;
  final List<StudyItem> items;
  final ValueChanged<SourceRef> onSource;
  final List<String> docLabels;
  @override
  State<StudyResultView> createState() => _StudyResultViewState();
}

class _StudyResultViewState extends State<StudyResultView> {
  final _open = <int>{}; // flipped cards / revealed answers
  final _chosen = <int, int>{}; // quiz item → chosen option
  final _known = <int>{}, _again = <int>{}; // memory review
  final _rating = <int, int>{}; // flashcard → 0 hard, 1 good, 2 mastered (this session only)
  late final _queue = List.generate(widget.items.length, (i) => i); // flashcard deck order
  FlutterTts? _tts;

  @override
  void dispose() {
    _tts?.stop();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    final tts = _tts ??= FlutterTts();
    await tts.stop();
    await tts.speak(text);
  }

  /// Stitch flashcard deck: one card at a time; Hard brings it back after three cards, Good at the end of the
  /// session, Mastered takes it out. The session ends when every card is mastered.
  Widget _deck(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final items = widget.items;
    final mastery = _rating.isEmpty ? null : (_rating.values.fold(0, (a, r) => a + const [20, 60, 100][r]) / _rating.length).round();
    final header = Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l.studyProgress} ',
                  style: PType.bodyMd.copyWith(color: c.textSecondary),
                ),
                TextSpan(
                  text: _queue.isEmpty ? l.studyDeckDone : l.studyCardOf(items.length - _queue.length + 1, items.length),
                  style: PType.titleSm.copyWith(color: c.textPrimary),
                ),
              ],
            ),
          ),
        ),
        if (mastery != null) StitchPill(l.studyMastery(mastery), icon: Icons.insights_rounded, color: c.successOn, background: c.successTint.withValues(alpha: .5)),
      ],
    );
    if (_queue.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          const SizedBox(height: 12),
          PdfNovaSuccessState(title: l.studyDeckDone, message: l.studyCardsRated(_rating.length, items.length)),
          TextButton.icon(
            onPressed: () => setState(() {
              _queue.addAll(List.generate(items.length, (i) => i));
              _open.clear();
            }),
            icon: const Icon(Icons.replay_rounded, size: 18),
            label: Text(l.studyReviewAgainAll),
          ),
        ],
      );
    }
    final i = _queue.first;
    final item = items[i];
    final open = _open.contains(i);
    void rate(int r) => setState(() {
      _rating[i] = r;
      _queue.removeAt(0);
      _open.remove(i);
      if (r == 0) _queue.insert(_queue.length < 3 ? _queue.length : 3, i);
      if (r == 1) _queue.add(i);
    });
    Widget rateButton(int r, IconData icon, String label, String sub, Color bg, Color fg) => Expanded(
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(PRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.card),
          onTap: () => rate(r),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 16, color: fg),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(label, style: PType.titleSm.copyWith(color: fg)),
                    ),
                  ],
                ),
                PdfNovaFitText(sub, style: PType.labelSm.copyWith(color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        const SizedBox(height: 12),
        Semantics(
          button: true,
          label: open ? l.studyFlipBack : l.studyFlip,
          child: Material(
            color: c.card,
            elevation: 2,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(PRadius.sheet),
            child: InkWell(
              borderRadius: BorderRadius.circular(PRadius.sheet),
              onTap: () => setState(() => open ? _open.remove(i) : _open.add(i)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 280),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          if (item.source != null)
                            Flexible(
                              child: GestureDetector(
                                onTap: () => widget.onSource(item.source!),
                                child: StitchPill(
                                  item.source!.doc < widget.docLabels.length
                                      ? '${widget.docLabels[item.source!.doc]} · ${l.studyFromPage(item.source!.page + 1)}'
                                      : l.studyFromPage(item.source!.page + 1),
                                  icon: Icons.auto_stories_outlined,
                                ),
                              ),
                            ),
                          const Spacer(),
                          IconButton(
                            tooltip: l.toolReadAloud,
                            icon: Icon(Icons.volume_up_outlined, size: 20, color: c.textSecondary),
                            onPressed: () => _speak(open ? (item.back ?? '') : item.front),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Center(child: StitchPill((open ? l.studyAnswer : l.studyQuestion).toUpperCase())),
                      const SizedBox(height: 12),
                      Text(
                        open ? (item.back ?? '') : item.front,
                        textAlign: TextAlign.center,
                        style: (open ? PType.bodyLg : PType.headlineSm).copyWith(color: c.textPrimary),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.touch_app_outlined, size: 16, color: c.brandStrong),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(open ? l.studyFlipBack : l.studyFlip, style: PType.labelSm.copyWith(color: c.textSecondary)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            rateButton(0, Icons.sentiment_dissatisfied_outlined, l.studyHard, l.studyHardSub, c.errorTint.withValues(alpha: .6), c.error),
            const SizedBox(width: 8),
            rateButton(1, Icons.sentiment_satisfied_outlined, l.studyGood, l.studyGoodSub, c.surfaceContainer, c.brandStrong),
            const SizedBox(width: 8),
            rateButton(2, Icons.verified_outlined, l.studyMastered, l.studyMasteredSub, c.successTint.withValues(alpha: .5), c.successOn),
          ],
        ),
      ],
    );
  }

  bool get _hidesAnswers => const {StudyKind.exam, StudyKind.qa, StudyKind.likely}.contains(widget.kind);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final items = widget.items;
    switch (widget.kind) {
      case StudyKind.outline || StudyKind.mindmap:
        return PdfNovaCard(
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
                        padding: const EdgeInsetsDirectional.only(top: 6, end: 8),
                        child: Icon(i.level == 0 ? Icons.circle : (i.level == 1 ? Icons.circle_outlined : Icons.remove_rounded), size: i.level == 0 ? 10 : 8, color: c.brand),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(i.front, style: i.level == 0 ? PType.titleMd : (i.level == 1 ? PType.labelLg.copyWith(fontWeight: FontWeight.w600) : PType.bodyMd)),
                            if (i.back != null) Text(i.back!, style: PType.bodySm.copyWith(color: c.textSecondary)),
                            StudySourceLink(i.source, widget.onSource, docLabels: widget.docLabels),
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
                child: PdfNovaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.front, style: PType.titleMd),
                      const SizedBox(height: 8),
                      for (final (n, o) in item.options.indexed)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: PdfNovaFilterChip(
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
                      StudySourceLink(item.source, widget.onSource, docLabels: widget.docLabels),
                    ],
                  ),
                ),
              ),
          ],
        );
      case StudyKind.flashcards:
        return _deck(context);
      case StudyKind.review:
        final review = widget.kind == StudyKind.review;
        final done = review && _known.length + _again.length == items.length;
        final mastery = _rating.isEmpty ? null : (_rating.values.fold(0, (a, r) => a + const [20, 60, 100][r]) / _rating.length).round();
        return Column(
          children: [
            if (!review)
              Padding(
                padding: const EdgeInsets.only(bottom: PSpace.sm),
                child: Row(
                  children: [
                    Expanded(child: Text(l.studyCardsRated(_rating.length, items.length), style: PType.titleMd)),
                    if (mastery != null) PdfNovaTag(l.studyMastery(mastery), icon: Icons.insights_rounded, tone: TagTone.success),
                  ],
                ),
              ),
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
                  child: PdfNovaCard(
                    onTap: () => setState(() => _open.contains(i) ? _open.remove(i) : _open.add(i)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_open.contains(i) ? (item.back ?? '') : item.front, style: PType.titleMd.copyWith(color: _open.contains(i) ? c.brand : c.textPrimary)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(_open.contains(i) ? l.studyFlipBack : l.studyFlip, style: PType.labelSm.copyWith(color: c.textTertiary)),
                            ),
                            IconButton(
                              tooltip: l.toolReadAloud,
                              visualDensity: VisualDensity.compact,
                              icon: Icon(Icons.volume_up_outlined, size: 20, color: c.brand),
                              onPressed: () => _speak(_open.contains(i) ? (item.back ?? '') : item.front),
                            ),
                          ],
                        ),
                        if (!review && _open.contains(i))
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final (r, t, tone) in [(0, l.studyHard, TagTone.error), (1, l.studyGood, TagTone.brand), (2, l.studyMastered, TagTone.success)])
                                ChoiceChip(
                                  label: Text(t),
                                  selected: _rating[i] == r,
                                  selectedColor: switch (tone) {
                                    TagTone.error => c.errorTint,
                                    TagTone.success => c.successTint,
                                    _ => c.brandTint,
                                  },
                                  onSelected: (_) => setState(() => _rating[i] = r),
                                ),
                            ],
                          ),
                        if (review && _open.contains(i) && !_known.contains(i) && !_again.contains(i))
                          Row(
                            children: [
                              TextButton.icon(onPressed: () => setState(() => _known.add(i)), icon: const Icon(Icons.check_rounded, size: 18), label: Text(l.studyGotIt)),
                              TextButton.icon(onPressed: () => setState(() => _again.add(i)), icon: const Icon(Icons.replay_rounded, size: 18), label: Text(l.studyAgain)),
                            ],
                          ),
                        StudySourceLink(item.source, widget.onSource, docLabels: widget.docLabels),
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
                child: PdfNovaCard(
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
                      StudySourceLink(item.source, widget.onSource, docLabels: widget.docLabels),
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
  const AskMeSession({super.key, required this.items, required this.corpus, required this.scope, required this.onSource, this.docLabels = const []});
  final List<String> docLabels;
  final List<StudyItem> items;
  final AiCorpus corpus;
  final List<Passage> scope;
  final ValueChanged<SourceRef> onSource;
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
    final provider = await requireCloud(context, ref, proOnly: true);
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
      return PdfNovaCard(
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
    return PdfNovaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.studyQuestionOf(_i + 1, widget.items.length), style: PType.labelMd.copyWith(color: c.textTertiary)),
          const SizedBox(height: 4),
          Text(item.front, style: PType.titleMd),
          StudySourceLink(item.source, widget.onSource, docLabels: widget.docLabels),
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
            StudySourceLink(r.source ?? item.source, widget.onSource, docLabels: widget.docLabels),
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
