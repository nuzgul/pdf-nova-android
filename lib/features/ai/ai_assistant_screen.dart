import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/ai/ai_models.dart';
import '../../core/ai/ai_service.dart';
import '../../core/ai/doc_index.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../files/document_actions.dart';
import 'cloud_gate.dart';

/// The cloud model for this build (Paperly backend, or a developer key in debug builds), null when none.
final cloudAiProvider = Provider<AiProvider?>((ref) => createCloudProvider());

/// One exchange in the conversation.
class _Turn {
  _Turn(this.question, {this.label, this.doc = 0});
  final String question;
  final String? label; // chip label shown instead of the raw prompt
  final int doc; // document the result is about (summaries, tasks)
  AiAnswer? answer;
  DocumentSummary? summary;
  List<DocumentTask>? tasks;
  List<InsightItem>? insights;
  Object? error;
  bool get pending => answer == null && summary == null && tasks == null && insights == null && error == null;
}

/// Stitch "Ask your PDF": structured summary, Tasks & Deadlines, questions (one or several documents).
/// Works fully on-device (extraction and retrieval with real page numbers) and, only when a cloud model is
/// configured *and* the user opted in, sends the relevant passages for written answers.
class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key, this.docIds = const [], this.task = AiTask.ask, this.start});
  final List<String> docIds;
  final AiTask task;
  final String? start; // Home shortcut to run once the document is read: risks | dates | amounts
  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  final _docs = <Document>[];
  AiCorpus? _corpus;
  int _loaded = 0, _toLoad = 0;
  (int, int)? _ocr; // scanned pages being read: done, total
  Object? _loadError;
  final _turns = <_Turn>[];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _tts = FlutterTts();
  bool _speaking = false;

  bool get _cloud => ref.read(cloudAiProvider) != null && ref.read(settingsProvider).aiConsent;
  AiProvider get _provider => _cloud ? ref.read(cloudAiProvider)! : const LocalAnalysisProvider();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _start() async {
    final repo = ref.read(documentRepositoryProvider);
    var docs = <Document>[for (final id in widget.docIds) ?await repo.byId(id)];
    if (docs.isEmpty && mounted) docs = await pickDocuments(context, ref, multi: widget.task == AiTask.multi || widget.task == AiTask.ask);
    if (!mounted) return;
    if (docs.isEmpty) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {
      _docs.addAll(docs.take(5)); // ponytail: 5-document cap keeps indexing fast; raise with a background indexer
      _toLoad = _docs.fold(0, (n, d) => n + (d.pageCount ?? 0));
    });
    try {
      final loaded = await loadCorpus(context, List.of(_docs), onPage: () => mounted ? setState(() => _loaded++) : null, onOcr: (n, t) => mounted ? setState(() => _ocr = (n, t)) : null);
      if (!mounted) return;
      if (loaded == null) {
        Navigator.of(context).maybePop();
        return;
      }
      setState(() {
        _docs
          ..clear()
          ..addAll(loaded.$2);
        _corpus = loaded.$1;
      });
      if (_corpus!.isEmpty) return;
      switch (widget.task) {
        case AiTask.summary:
          _summarize();
        case AiTask.tasks:
          _extractTasks();
        default:
          break;
      }
      if (!mounted) return;
      final l = context.l10n;
      switch (widget.start) {
        case 'risks':
          _ask(l.aiPromptRisks, label: l.aiKeyRisks);
        case 'dates':
          _find(_dateRe, l.aiFindDates);
        case 'amounts':
          _find(_amountRe, l.aiFindAmounts);
      }
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  void _scrollDown() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: PMotion.base, curve: PMotion.curve);
  });

  String get _locale => Localizations.localeOf(context).languageCode;

  /// Runs [work] for a new turn and stores its result (or error) on the turn.
  Future<void> _run(_Turn turn, Future<void> Function() work) async {
    setState(() => _turns.add(turn));
    _scrollDown();
    try {
      await work();
    } catch (e) {
      turn.error = e;
    }
    if (mounted) setState(() {});
    _scrollDown();
  }

  Future<void> _ask(String question, {String? label}) async {
    final corpus = _corpus;
    if (corpus == null || question.trim().isEmpty) return;
    _input.clear();
    final p = _provider;
    final turn = _Turn(question, label: label);
    await _run(turn, () async {
      turn.answer = corpus.names.length > 1
          ? await p.askAcrossDocuments(corpus, question, locale: _locale)
          : await p.askDocument(corpus, question, locale: _locale, history: [for (final t in _turns.where((t) => t.answer?.generated ?? false)) (t.question, t.answer!.text)]);
    });
  }

  Future<void> _summarize() async {
    final l = context.l10n;
    for (var d = 0; d < (_corpus?.names.length ?? 0); d++) {
      final turn = _Turn(l.aiSummarize, label: _docs.length > 1 ? '${l.aiSummarize} · ${_docs[d].displayName}' : l.aiSummarize, doc: d);
      await _run(turn, () async => turn.summary = await _provider.summarize(_corpus!, doc: d, locale: _locale));
    }
  }

  Future<void> _extractTasks() async {
    final l = context.l10n;
    for (var d = 0; d < (_corpus?.names.length ?? 0); d++) {
      final turn = _Turn(l.toolTasks, label: _docs.length > 1 ? '${l.toolTasks} · ${_docs[d].displayName}' : l.toolTasks, doc: d);
      await _run(turn, () async => turn.tasks = await _provider.extractTasks(_corpus!, doc: d, locale: _locale));
    }
  }

  Future<void> _insights(InsightKind kind, String label) async {
    for (var d = 0; d < (_corpus?.names.length ?? 0); d++) {
      final turn = _Turn(label, label: _docs.length > 1 ? '$label · ${_docs[d].displayName}' : label, doc: d);
      await _run(turn, () async => turn.insights = await _provider.extractInsights(_corpus!, kind, doc: d, locale: _locale));
    }
  }

  void _find(RegExp re, String label) {
    final l = context.l10n;
    final hits = <AiCitation>[];
    for (final p in _corpus!.passages) {
      for (final m in re.allMatches(p.text)) {
        if (hits.length < 40) hits.add(AiCitation(doc: p.doc, page: p.page, quote: m.group(0)));
      }
    }
    setState(
      () => _turns.add(
        _Turn(label, label: label)
          ..answer = AiAnswer(text: hits.isEmpty ? l.aiFindNone : hits.map((h) => '• ${h.quote}  (${l.commonPageN(h.page + 1)})').join('\n'), citations: hits, generated: false),
      ),
    );
    _scrollDown();
  }

  Future<void> _enableCloud() async {
    final l = context.l10n;
    final ok = await showPaperlyConfirm(context, title: l.aiConsentTitle, message: l.aiConsentBody, confirmLabel: l.aiConsentAllow, icon: Icons.cloud_outlined, cancelLabel: l.aiConsentNotNow);
    if (ok) ref.read(settingsProvider.notifier).update((s) => s.copyWith(aiConsent: true));
  }

  Future<void> _speak(String text) async {
    if (_speaking) {
      await _tts.stop();
      setState(() => _speaking = false);
      return;
    }
    setState(() => _speaking = true);
    await _tts.awaitSpeakCompletion(true);
    await _tts.setSpeechRate(ref.read(settingsProvider).ttsRate / 2);
    await _tts.speak(text.replaceAll('• ', ''));
    if (mounted) setState(() => _speaking = false);
  }

  void _openPage(int doc, int page) => context.push('/viewer?doc=${_docs[doc].id}&page=${page + 1}');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final settings = ref.watch(settingsProvider);
    final backend = ref.watch(cloudAiProvider) != null;
    final cloud = backend && settings.aiConsent;
    final ready = _corpus != null;
    final noText = ready && _corpus!.isEmpty;
    return Scaffold(
      appBar: PaperlyFlowHeader(
        title: switch (widget.task) {
          AiTask.summary => l.toolSummarize,
          AiTask.tasks => l.toolTasks,
          AiTask.multi => l.toolMultiAi,
          _ => l.aiTitle,
        },
        titleBadge: PaperlyAiBadge(label: l.badgeAi),
        subtitle: Text(l.aiSubtitle, style: PType.bodySm.copyWith(color: c.textSecondary)),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, PSpace.md),
              children: [
                for (final d in _docs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: PSpace.sm),
                    child: PaperlyCard(
                      color: c.container,
                      padding: const EdgeInsets.symmetric(horizontal: PSpace.md, vertical: 12),
                      child: Row(
                        children: [
                          PaperlyIconTile(icon: Icons.picture_as_pdf_outlined, size: 40, color: c.brand, background: c.card),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: PType.titleMd),
                                Text(
                                  [l.commonPages(d.pageCount ?? 0), if (ready) noText ? l.aiNoTextLayer : l.aiIndexed].join(' • '),
                                  style: PType.labelMd.copyWith(color: noText ? c.warningOn : c.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                PaperlyCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PaperlyIconTile(icon: cloud ? Icons.cloud_done_outlined : Icons.shield_outlined, size: 36, color: cloud ? c.brand : c.success),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cloud ? l.aiModeCloud : l.aiModeLocal, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(cloud ? l.aiModeCloudBody : (backend ? l.aiModeLocalBodyCanEnable : l.aiModeLocalBody), style: PType.labelMd.copyWith(color: c.textSecondary)),
                            if (backend && !cloud) TextButton(onPressed: _enableCloud, child: Text(l.aiEnableCloud)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: PSpace.md),
                if (_loadError != null)
                  PaperlyErrorState(title: l.errTitle, message: failureMessage(l, _loadError!))
                else if (!ready && _ocr != null)
                  OcrProgress(_ocr!.$1, _ocr!.$2)
                else if (!ready)
                  Column(
                    children: [
                      Text(l.aiIndexing(_loaded, _toLoad), style: PType.labelMd.copyWith(color: c.textSecondary)),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: _toLoad == 0 ? null : (_loaded / _toLoad).clamp(0, 1)),
                    ],
                  )
                else if (noText)
                  PaperlyEmptyState(
                    icon: Icons.document_scanner_outlined,
                    title: l.aiNoTextTitle,
                    message: l.aiNoTextBody,
                    actions: [if (_docs.length == 1) PaperlySecondaryButton(label: l.toolOcr, onPressed: () => context.push('/ocr?doc=${_docs.first.id}&searchable=1'))],
                  )
                else ...[
                  Text(l.aiInsights, style: PType.labelLg.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 8),
                  // Two rows that scroll sideways together, so a growing list of actions stays compact.
                  PaperlyHScroll(
                    rows: 2,
                    children: [
                      _chip(Icons.summarize_outlined, l.aiSummarize, _summarize),
                      _chip(Icons.checklist_rounded, l.toolTasks, _extractTasks),
                      _chip(Icons.event_outlined, l.aiFindDates, () => _find(_dateRe, l.aiFindDates)),
                      _chip(Icons.payments_outlined, l.aiFindAmounts, () => _find(_amountRe, l.aiFindAmounts)),
                      if (cloud) _chip(Icons.warning_amber_rounded, l.aiKeyRisks, () => _ask(l.aiPromptRisks, label: l.aiKeyRisks)),
                      if (cloud) _chip(Icons.groups_outlined, l.aiPeopleOrgs, () => _insights(InsightKind.people, l.aiPeopleOrgs)),
                      if (cloud) _chip(Icons.timeline_rounded, l.aiTimeline, () => _insights(InsightKind.timeline, l.aiTimeline)),
                      if (cloud) _chip(Icons.gavel_rounded, l.aiKeyTerms, () => _insights(InsightKind.terms, l.aiKeyTerms)),
                    ],
                  ),
                  for (final t in _turns) ...[const SizedBox(height: PSpace.lg), _question(context, t), const SizedBox(height: PSpace.md), _response(context, t)],
                ],
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.md, 0, PSpace.md, PSpace.sm),
              child: Container(
                padding: const EdgeInsets.fromLTRB(PSpace.md, 4, 6, 4),
                decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _input,
                        enabled: ready && !noText,
                        minLines: 1,
                        maxLines: 4,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _ask,
                        decoration: InputDecoration(hintText: _docs.length > 1 ? l.aiInputHintMulti : (cloud ? l.aiInputHint : l.aiInputHintLocal), border: InputBorder.none, filled: false),
                      ),
                    ),
                    PaperlyIconButton(icon: Icons.send_rounded, tooltip: l.aiSend, filled: true, onPressed: ready && !noText ? () => _ask(_input.text) : null),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static final _dateRe = RegExp(
    r'\b(\d{1,2}[/.-]\d{1,2}[/.-]\d{2,4}|\d{4}-\d{2}-\d{2}|\d{1,2} (?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec|janv|févr|mars|avr|mai|juin|juil|août|sept|oct|nov|déc)[a-zé]*\.? \d{4}|(?:January|February|March|April|May|June|July|August|September|October|November|December) \d{1,2},? \d{4})\b',
    caseSensitive: false,
  );
  static final _amountRe = RegExp(r'(?:[$€£]\s?\d[\d,. ]*\d|\d[\d,. ]*\d\s?(?:€|EUR|USD|TND|DT|MAD|GBP|\$))');

  Widget _chip(IconData icon, String label, VoidCallback onTap) {
    final c = context.pc;
    return Pressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PRadius.pill),
      semanticLabel: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(PRadius.pill),
          border: Border.all(color: c.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: c.brand),
            const SizedBox(width: 6),
            Text(label, maxLines: 1, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _question(BuildContext context, _Turn t) {
    final c = context.pc;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.card)),
          child: Text(t.label ?? t.question, style: PType.bodyLg.copyWith(color: Colors.white)),
        ),
      ),
    );
  }

  Widget _response(BuildContext context, _Turn t) {
    final l = context.l10n;
    final c = context.pc;
    final generated = t.summary?.generated ?? t.answer?.generated ?? ((t.tasks != null || t.insights != null) && _cloud);
    final header = Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
          child: const Icon(Icons.auto_awesome, size: 16, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Text(l.aiName, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(width: 8),
        PaperlyTag(generated ? l.aiTagCloud : l.aiTagLocal),
      ],
    );
    final Widget body;
    if (t.pending) {
      body = const Padding(padding: EdgeInsets.all(PSpace.md), child: LinearProgressIndicator());
    } else if (t.error != null) {
      body = Text(failureMessage(l, t.error!), style: PType.bodyMd.copyWith(color: c.error));
    } else if (t.summary != null) {
      body = _summaryView(context, t.summary!);
    } else if (t.tasks != null) {
      body = _tasksView(context, t.tasks!);
    } else if (t.insights != null) {
      body = _insightsView(context, t.insights!);
    } else if (!t.answer!.generated && t.answer!.citations.isEmpty) {
      body = _localAnswer(context, t);
    } else {
      body = _answerView(context, t.answer!);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: PSpace.sm),
        PaperlyCard(child: body),
      ],
    );
  }

  // ---------------------------------------------------------------------------------------------- result views

  Widget _summaryView(BuildContext context, DocumentSummary s) {
    final l = context.l10n;
    final c = context.pc;
    Widget label(String text) => Text(
      text.toUpperCase(),
      style: PType.labelSm.copyWith(color: c.textTertiary, letterSpacing: 1, fontWeight: FontWeight.w600),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PaperlyTag(aiDocTypeLabel(l, s.type), tone: TagTone.brand, icon: Icons.description_outlined),
            if (s.pageCount > 0) PaperlyTag(l.commonPages(s.pageCount)),
          ],
        ),
        if (s.overview != null) ...[const SizedBox(height: PSpace.md), label(l.aiOverview), const SizedBox(height: 4), SelectableText(s.overview!, style: PType.bodyLg.copyWith(height: 1.5))],
        const SizedBox(height: PSpace.md),
        label(l.aiKeyFacts),
        const SizedBox(height: 4),
        for (final f in s.fields)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 118,
                  child: Text(aiFieldLabel(l, f.key), style: PType.labelMd.copyWith(color: c.textSecondary)),
                ),
                Expanded(
                  child: f.value == null
                      ? Text(
                          l.aiNotSpecified,
                          style: PType.bodyMd.copyWith(color: c.textTertiary, fontStyle: FontStyle.italic),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SelectableText(f.value!, style: PType.bodyMd.copyWith(fontWeight: FontWeight.w600)),
                            if (f.source != null) Padding(padding: const EdgeInsets.only(top: 3), child: _pageChip(context, f.source!.doc, f.source!.page)),
                          ],
                        ),
                ),
              ],
            ),
          ),
        if (s.keyPoints.isNotEmpty) ...[
          const SizedBox(height: PSpace.md),
          label(s.generated ? l.aiKeyPoints : l.aiKeySentences),
          for (final k in s.keyPoints)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText('• ${k.text}', style: PType.bodyMd.copyWith(height: 1.45)),
                  if (k.source != null) Padding(padding: const EdgeInsets.only(top: 3, left: 10), child: _pageChip(context, k.source!.doc, k.source!.page)),
                ],
              ),
            ),
        ],
        const SizedBox(height: PSpace.md),
        Text(s.generated ? l.aiGeneratedNote : (ref.read(cloudAiProvider) == null ? l.aiSummaryLocalNoCloud : l.aiSummaryLocalNote), style: PType.labelSm.copyWith(color: c.textTertiary)),
        const SizedBox(height: PSpace.sm),
        _answerActions(context, summaryAsText(l, s)),
      ],
    );
  }

  Widget _tasksView(BuildContext context, List<DocumentTask> tasks) {
    final l = context.l10n;
    final c = context.pc;
    if (tasks.isEmpty) {
      return Row(
        children: [
          Icon(Icons.check_circle_outline_rounded, color: c.success),
          const SizedBox(width: 10),
          Expanded(child: Text(l.aiTasksNone, style: PType.bodyMd)),
        ],
      );
    }
    Widget row(String k, String? v) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(k, style: PType.labelMd.copyWith(color: c.textSecondary)),
          ),
          Expanded(
            child: Text(
              v ?? l.aiNotSpecified,
              style: v == null ? PType.labelMd.copyWith(color: c.textTertiary, fontStyle: FontStyle.italic) : PType.labelLg.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.aiTasksCount(tasks.length), style: PType.labelMd.copyWith(color: c.textTertiary)),
        for (final t in tasks)
          Container(
            margin: const EdgeInsets.only(top: PSpace.sm),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.input)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText(t.task, style: PType.bodyMd.copyWith(height: 1.4)),
                const SizedBox(height: 4),
                row(l.aiTaskResponsible, t.responsible),
                row(l.aiTaskDeadline, t.deadline),
                if (t.amount != null) row(l.aiTaskAmount, t.amount),
                if (t.source != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 96,
                          child: Text(l.aiTaskSource, style: PType.labelMd.copyWith(color: c.textSecondary)),
                        ),
                        _pageChip(context, t.source!.doc, t.source!.page),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: PSpace.sm),
        _answerActions(context, tasksAsText(l, tasks)),
      ],
    );
  }

  /// People & organisations, timeline or key terms: compact rows, each with its type and its source page.
  Widget _insightsView(BuildContext context, List<InsightItem> items) {
    final l = context.l10n;
    final c = context.pc;
    String? typeLabel(String? t) => switch (t) {
      'person' => l.aiTypePerson,
      'organization' || 'organisation' => l.aiTypeOrganization,
      'clause' => l.aiTypeClause,
      'term' => l.aiTypeTerm,
      _ => null,
    };
    if (items.isEmpty) return Text(l.aiFindNone, style: PType.bodyMd);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, it) in items.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : PSpace.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(it.title, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
                          if (typeLabel(it.type) case final t?) PaperlyTag(t),
                        ],
                      ),
                      if (it.detail != null) SelectableText(it.detail!, style: PType.bodyMd.copyWith(color: c.textSecondary, height: 1.35)),
                    ],
                  ),
                ),
                if (it.source != null) ...[const SizedBox(width: 8), _pageChip(context, it.source!.doc, it.source!.page)],
              ],
            ),
          ),
        const SizedBox(height: PSpace.sm),
        _answerActions(
          context,
          [for (final it in items) '• ${it.title}${it.detail == null ? '' : ' — ${it.detail}'}${it.source == null ? '' : ' (${l.commonPageN(it.source!.page + 1)})'}'].join('\n'),
        ),
      ],
    );
  }

  /// On-device answer: a fact found for the question (if any), then the best passages.
  Widget _localAnswer(BuildContext context, _Turn t) {
    final l = context.l10n;
    final c = context.pc;
    final a = t.answer!;
    final terms = tokenize(t.question).toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (a.fact != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(PRadius.input)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.aiFactFound,
                  style: PType.labelSm.copyWith(color: c.successOn, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                SelectableText('${aiFieldLabel(l, a.fact!.key)}: ${a.fact!.value}', style: PType.titleMd),
                if (a.fact!.source != null) Padding(padding: const EdgeInsets.only(top: 6), child: _pageChip(context, a.fact!.source!.doc, a.fact!.source!.page)),
              ],
            ),
          ),
          const SizedBox(height: PSpace.sm),
        ],
        if (a.passages.isEmpty)
          Text(l.aiNoMatches, style: PType.bodyMd.copyWith(color: c.textSecondary))
        else ...[
          Text(l.aiPassagesIntro, style: PType.labelMd.copyWith(color: c.textTertiary)),
          for (final h in a.passages) ...[
            const SizedBox(height: PSpace.sm),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.input)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_highlighted(context, _snippet(h.passage.text, terms), terms), const SizedBox(height: 6), _pageChip(context, h.passage.doc, h.passage.page)],
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _answerView(BuildContext context, AiAnswer a) {
    final l = context.l10n;
    final c = context.pc;
    final pages = {for (final ci in a.citations) (ci.doc, ci.page)}.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(a.text, style: PType.bodyLg.copyWith(height: 1.5)),
        if (pages.isNotEmpty) ...[
          const SizedBox(height: PSpace.sm),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final (d, p) in pages.take(12)) _pageChip(context, d, p)]),
        ],
        if (a.generated) ...[const SizedBox(height: PSpace.sm), Text(l.aiGeneratedNote, style: PType.labelSm.copyWith(color: c.textTertiary))],
        const SizedBox(height: PSpace.sm),
        _answerActions(context, a.text),
      ],
    );
  }

  Widget _answerActions(BuildContext context, String text) {
    final l = context.l10n;
    return Wrap(
      spacing: 8,
      children: [
        TextButton.icon(
          onPressed: () => Clipboard.setData(ClipboardData(text: text)).then((_) => mounted ? showPaperlySnack(this.context, l.commonCopied) : null),
          icon: const Icon(Icons.copy_rounded, size: 18),
          label: Text(l.commonCopy),
        ),
        TextButton.icon(onPressed: () => _speak(text), icon: Icon(_speaking ? Icons.stop_rounded : Icons.volume_up_rounded, size: 18), label: Text(_speaking ? l.readPause : l.aiListen)),
        TextButton.icon(
          onPressed: () => SharePlus.instance.share(ShareParams(text: text)),
          icon: const Icon(Icons.ios_share_rounded, size: 18),
          label: Text(l.commonShare),
        ),
      ],
    );
  }

  Widget _pageChip(BuildContext context, int doc, int page) {
    final l = context.l10n;
    final c = context.pc;
    final label = _docs.length > 1 ? '${_docs[doc].displayName} · ${l.commonPageN(page + 1)}' : l.commonPageN(page + 1);
    return Pressable(
      onTap: () => _openPage(doc, page),
      borderRadius: BorderRadius.circular(PRadius.badge),
      semanticLabel: l.aiOpenPage(label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: c.aiTint, borderRadius: BorderRadius.circular(PRadius.badge)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.menu_book_outlined, size: 14, color: c.brand),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PType.labelMd.copyWith(color: c.brand, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ~320 characters around the first matching word, cut at word boundaries.
  static String _snippet(String text, Set<String> terms) {
    if (text.length <= 320) return text;
    final m = RegExp(r'[\p{L}\p{N}]+', unicode: true).allMatches(text).where((m) => terms.contains(m.group(0)!.toLowerCase())).firstOrNull;
    var start = ((m?.start ?? 0) - 120).clamp(0, text.length);
    var end = (start + 320).clamp(0, text.length);
    if (start > 0) start = text.indexOf(' ', start) + 1;
    if (end < text.length) end = text.lastIndexOf(' ', end);
    return '${start > 0 ? '… ' : ''}${text.substring(start, end)}${end < text.length ? ' …' : ''}';
  }

  Widget _highlighted(BuildContext context, String text, Set<String> terms) {
    final c = context.pc;
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in RegExp(r'[\p{L}\p{N}]+', unicode: true).allMatches(text)) {
      if (!terms.contains(m.group(0)!.toLowerCase())) continue;
      spans.add(TextSpan(text: text.substring(last, m.start)));
      spans.add(
        TextSpan(
          text: m.group(0),
          style: const TextStyle(backgroundColor: Color(0xFFFDE047), color: Color(0xFF171B26), fontWeight: FontWeight.w600),
        ),
      );
      last = m.end;
    }
    spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(
      TextSpan(children: spans),
      style: PType.bodyMd.copyWith(height: 1.45, color: c.textPrimary),
    );
  }
}

String aiDocTypeLabel(AppLocalizations l, DocType t) => l.aiDocType(t.name);
String aiFieldLabel(AppLocalizations l, FieldKey k) => l.aiField(k == FieldKey.date ? 'docDate' : k.name); // "date" is an ICU keyword

/// Plain-text version for copy / share / listen.
String summaryAsText(AppLocalizations l, DocumentSummary s) => [
  aiDocTypeLabel(l, s.type),
  if (s.overview != null) s.overview!,
  for (final f in s.fields) '${aiFieldLabel(l, f.key)}: ${f.value ?? l.aiNotSpecified}${f.source == null ? '' : ' (${l.commonPageN(f.source!.page + 1)})'}',
  for (final k in s.keyPoints) '• ${k.text}${k.source == null ? '' : ' (${l.commonPageN(k.source!.page + 1)})'}',
].join('\n');

String tasksAsText(AppLocalizations l, List<DocumentTask> tasks) => [
  for (final t in tasks)
    [
      '• ${t.task}',
      if (t.responsible != null) '  ${l.aiTaskResponsible}: ${t.responsible}',
      if (t.deadline != null) '  ${l.aiTaskDeadline}: ${t.deadline}',
      if (t.amount != null) '  ${l.aiTaskAmount}: ${t.amount}',
      if (t.source != null) '  ${l.aiTaskSource}: ${l.commonPageN(t.source!.page + 1)}',
    ].join('\n'),
].join('\n');
