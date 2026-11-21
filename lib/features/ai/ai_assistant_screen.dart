import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../core/ai/ai_models.dart';
import '../../core/auth/account_sync.dart' show aiAuthHeaders;
import '../../core/ai/ai_service.dart';
import '../../core/ai/doc_index.dart';
import '../../core/ai/task_extractor.dart' show parseDeadlineDate;
import '../../core/database/database.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/ocr/receipt_parser.dart' show csvEscape;
import '../../core/pdf/sf_ops.dart' show Fonts;
import '../../core/providers.dart';
import '../../core/tts/audio_export.dart' show DeviceTtsAudioProvider, exportSpeechMp3;
import '../../core/tts/sentences.dart' show speechLanguageFor;
import '../../core/utilities/l10n_x.dart';
import '../../core/utilities/support_mail.dart';
import '../../l10n/generated/app_localizations.dart';
import '../conversion/simple_tools.dart' show textToPdf;
import '../files/document_actions.dart';
import '../files/save_location.dart';
import '../premium/profile_sheet.dart';
import 'cloud_gate.dart';

part 'ai_layouts.dart';

/// The cloud model for this build (PDF NOVA backend, or a developer key in debug builds), null when none or when
/// Settings → Offline mode keeps everything on the device.
final cloudAiProvider = Provider<AiProvider?>((ref) => ref.watch(settingsProvider.select((s) => s.offlineMode)) ? null : createCloudProvider(proHeaders: () => aiAuthHeaders(ref)));

/// One exchange in the conversation.
class _Turn {
  _Turn(this.question, {this.label, this.doc = 0});
  final String question;
  final String? label; // chip label shown instead of the raw prompt
  final int doc; // document the result is about (summaries, tasks)
  final DateTime at = DateTime.now();
  Duration? took; // how long the result took
  AiAnswer? answer;
  DocumentSummary? summary;
  List<DocumentTask>? tasks;
  List<InsightItem>? insights;
  Object? error;
  Future<void> Function()? work; // what produced the result, for Try again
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
  bool _exporting = false;
  _TaskFilter _taskFilter = _TaskFilter.all;
  final _pinned = <_Turn>{};
  final _done = <DocumentTask>{}; // tasks ticked off (this session)
  int _length = 1; // summary length: 0 concise, 1 balanced, 2 deep dive
  bool _bullets = false; // summary mode: bullet points & actions
  int _group = 0; // tasks: 0 by due date, 1 by owner, 2 by page

  void _update(VoidCallback f) => setState(f); // for the layouts extension

  bool get _cloud => ref.read(cloudAiProvider) != null && ref.read(settingsProvider).aiConsent;

  /// The engine for one action. Cloud: through [requireCloud] (Free plan: two rewarded ads per action; questions
  /// in Ask PDF are Pro). On-device: nothing to unlock. Null: nothing may be sent (the gate already said why).
  Future<AiProvider?> _unlock({bool ask = false}) async => _cloud ? await requireCloud(context, ref, proOnly: ask && widget.task == AiTask.ask) : const LocalAnalysisProvider();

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
    _docs.addAll(docs.take(_maxDocs)); // ponytail: 5-document cap keeps indexing fast; raise with a background indexer
    try {
      if (!await _index()) {
        if (mounted) Navigator.of(context).maybePop();
        return;
      }
      if (!mounted || _corpus!.isEmpty) return;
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
          _ask(l.aiPromptRisks, label: l.aiKeyRisks, wholeDocument: true);
        case 'conflicts':
          _ask(l.aiPromptConflicts, label: l.aiKeyConflicts, wholeDocument: true);
        case 'dates':
          _find(dateRe, l.aiFindDates);
        case 'amounts':
          _find(amountRe, l.aiFindAmounts);
      }
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  static const _maxDocs = 5;

  /// Reads [_docs] into the corpus (again, after documents were added or removed). False when nothing could be
  /// read (every password prompt cancelled).
  Future<bool> _index() async {
    setState(() {
      _corpus = null;
      _loaded = 0;
      _ocr = null;
      _loadError = null;
      _toLoad = _docs.fold(0, (n, d) => n + (d.pageCount ?? 0));
    });
    final loaded = await loadCorpus(context, List.of(_docs), onPage: () => mounted ? setState(() => _loaded++) : null, onOcr: (n, t) => mounted ? setState(() => _ocr = (n, t)) : null);
    if (!mounted || loaded == null) return false;
    setState(() {
      _docs
        ..clear()
        ..addAll(loaded.$2);
      _corpus = loaded.$1;
    });
    return true;
  }

  /// Adds or removes documents: answers refer to documents by position, so the conversation starts over.
  Future<void> _changeDocs({Document? remove}) async {
    if (remove != null) {
      if (_docs.length < 2) return;
      _docs.remove(remove);
    } else {
      final picked = await pickDocuments(context, ref, multi: true);
      if (!mounted) return;
      final fresh = [
        for (final d in picked)
          if (!_docs.any((e) => e.id == d.id)) d,
      ];
      if (fresh.isEmpty) return;
      _docs.addAll(fresh.take(_maxDocs - _docs.length));
    }
    _turns.clear();
    try {
      await _index();
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  /// On-device search of every document for a word or phrase (no AI).
  Future<void> _searchAll() async {
    final l = context.l10n;
    final ctrl = TextEditingController();
    final term = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.aiSearchAll),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onSubmitted: (v) => Navigator.pop(ctx, v),
          decoration: InputDecoration(hintText: l.aiSearchAllHint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(l.aiSearchAllAction)),
        ],
      ),
    );
    ctrl.dispose();
    if (term == null || term.trim().isEmpty || !mounted) return;
    _find(RegExp('[^.\\n]{0,50}${RegExp.escape(term.trim())}[^.\\n]{0,50}', caseSensitive: false), '${l.aiSearchAll}: “${term.trim()}”');
  }

  void _scrollDown() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _scroll.hasClients) PMotion.scroll(context, _scroll.position, _scroll.position.maxScrollExtent, curve: PMotion.curve);
  });

  String get _locale => Localizations.localeOf(context).languageCode;

  /// Runs [work] for a new turn and stores its result (or error) on the turn.
  Future<void> _run(_Turn turn, Future<void> Function() work) async {
    // The screen may be gone mid-way through a multi-document summary: send nothing more (each turn is a paid /
    // rate-limited AI call) and don't touch a defunct State.
    if (!mounted) return;
    setState(() => _turns.add(turn));
    _scrollDown();
    turn.work = work;
    await _exec(turn);
    _scrollDown();
  }

  Future<void> _exec(_Turn turn) async {
    final clock = Stopwatch()..start();
    try {
      await turn.work!();
    } catch (e) {
      turn.error = e;
    }
    turn.took = clock.elapsed;
    if (mounted) setState(() {});
  }

  /// Try again on a turn that failed for a passing reason (network, the model): the same request once more.
  Future<void> _retry(_Turn turn) async {
    setState(() => turn.error = null);
    await _exec(turn);
  }

  Future<void> _ask(String question, {String? label, bool wholeDocument = false}) async {
    final corpus = _corpus;
    if (corpus == null || question.trim().isEmpty) return;
    final p = await _unlock(ask: true);
    if (p == null || !mounted) return; // nothing sent: the question stays in the box
    _input.clear();
    final turn = _Turn(question, label: label);
    await _run(turn, () async {
      turn.answer = corpus.names.length > 1
          ? await p.askAcrossDocuments(corpus, question, locale: _locale, wholeDocument: wholeDocument)
          : await p.askDocument(
              corpus,
              question,
              locale: _locale,
              wholeDocument: wholeDocument,
              history: [for (final t in _turns.where((t) => t.answer?.generated ?? false)) (t.question, t.answer!.text)],
            );
    });
  }

  /// One action for every document ([unlocked]: an engine already unlocked for this action).
  Future<void> _summarize([AiProvider? unlocked]) async {
    final p = unlocked ?? await _unlock();
    if (p == null || !mounted) return;
    final l = context.l10n;
    for (var d = 0; d < (_corpus?.names.length ?? 0); d++) {
      final turn = _Turn(l.aiSummarize, label: _docs.length > 1 ? '${l.aiSummarize} · ${_docs[d].displayName}' : l.aiSummarize, doc: d);
      await _run(turn, () async => turn.summary = await p.summarize(_corpus!, doc: d, locale: _locale));
    }
  }

  Future<void> _extractTasks([AiProvider? unlocked]) async {
    final p = unlocked ?? await _unlock();
    if (p == null || !mounted) return;
    final l = context.l10n;
    for (var d = 0; d < (_corpus?.names.length ?? 0); d++) {
      final turn = _Turn(l.toolTasks, label: _docs.length > 1 ? '${l.toolTasks} · ${_docs[d].displayName}' : l.toolTasks, doc: d);
      await _run(turn, () async => turn.tasks = await p.extractTasks(_corpus!, doc: d, locale: _locale));
    }
  }

  Future<void> _insights(InsightKind kind, String label) async {
    final p = await _unlock();
    if (p == null || !mounted) return;
    for (var d = 0; d < (_corpus?.names.length ?? 0); d++) {
      final turn = _Turn(label, label: _docs.length > 1 ? '$label · ${_docs[d].displayName}' : label, doc: d);
      await _run(turn, () async => turn.insights = await p.extractInsights(_corpus!, kind, doc: d, locale: _locale));
    }
  }

  void _find(RegExp re, String label) {
    final l = context.l10n;
    final hits = [for (final m in findInCorpus(_corpus!, re)) AiCitation(doc: m.doc, page: m.page, quote: m.text)];
    setState(
      () => _turns.add(
        _Turn(label, label: label)
          ..answer = AiAnswer(
            text: hits.isEmpty ? l.aiFindNone : hits.map((h) => '• ${h.quote?.trim()}  (${_docs.length > 1 ? '${h.doc + 1}. ' : ''}${l.commonPageN(h.page + 1)})').join('\n'),
            citations: hits,
            generated: false,
          ),
      ),
    );
    _scrollDown();
  }

  Future<void> _enableCloud() async {
    // Ask PDF with PDF NOVA AI is part of Pro: a Free user sees the offer, not a request to send passages.
    if (widget.task == AiTask.ask && !ref.read(isPremiumProvider)) return showAiProOffer(context);
    final l = context.l10n;
    final ok = await showPdfNovaConfirm(context, title: l.aiConsentTitle, message: l.aiConsentBody, confirmLabel: l.aiConsentAllow, icon: Icons.cloud_outlined, cancelLabel: l.aiConsentNotNow);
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

  /// "Listen to this PDF": the summary spoken by the phone's own voice engine into an MP3 (nothing uploaded), saved
  /// like the other exports (library + public folder).
  Future<List<int>> _speechMp3(String text) async {
    showPdfNovaSnack(context, context.l10n.aiMakingAudio);
    final lang = Localizations.localeOf(context).languageCode;
    final rate = ref.read(settingsProvider).ttsRate;
    final out = File(p.join((await ref.read(documentRepositoryProvider).workDir()).path, 'summary_${DateTime.now().millisecondsSinceEpoch}.mp3'));
    try {
      await exportSpeechMp3(parts: [text.replaceAll('• ', '')], out: out, provider: DeviceTtsAudioProvider(), languageFor: (t) => speechLanguageFor(t, lang), rate: rate);
      return await out.readAsBytes();
    } finally {
      if (await out.exists()) await out.delete();
    }
  }

  /// [quote]: the cited passage; its first words are highlighted in the viewer (a whole quote rarely matches the
  /// page text exactly: line breaks, hyphens).
  void _openPage(int doc, int page, {String? quote}) {
    final words = (quote ?? '').trim().split(RegExp(r'\s+')).take(6).join(' ');
    context.push('/viewer?doc=${_docs[doc].id}&page=${page + 1}${words.isEmpty ? '' : '&find=${Uri.encodeQueryComponent(words)}'}');
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(settingsProvider.select((s) => s.aiConsent));
    ref.watch(cloudAiProvider);
    return switch (widget.task) {
      AiTask.summary => _summaryLayout(context),
      AiTask.tasks => _tasksLayout(context),
      _ => _chatLayout(context),
    };
  }

  // ---------------------------------------------------------------------------------------------- result views

  Widget _summaryView(BuildContext context, DocumentSummary s) {
    final l = context.l10n;
    final c = context.pc;
    final sources = {
      for (final r in [...s.fields.map((f) => f.source), ...s.keyPoints.map((k) => k.source)])
        if (r != null) (r.doc, r.page),
    }.toList()..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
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
            PdfNovaTag(aiDocTypeLabel(l, s.type), tone: TagTone.brand, icon: Icons.description_outlined),
            if (s.pageCount > 0) PdfNovaTag(l.commonPages(s.pageCount)),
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
                  if (k.source != null) Padding(padding: const EdgeInsetsDirectional.only(top: 3, start: 10), child: _pageChip(context, k.source!.doc, k.source!.page)),
                ],
              ),
            ),
        ],
        if (sources.isNotEmpty) ...[
          const SizedBox(height: PSpace.md),
          label(l.aiSourcePages),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final (d, pg) in sources) _pageChip(context, d, pg)]),
        ],
        const SizedBox(height: PSpace.md),
        Text(s.generated ? l.aiGeneratedNote : (ref.read(cloudAiProvider) == null ? l.aiSummaryLocalNoCloud : l.aiSummaryLocalNote), style: PType.labelSm.copyWith(color: c.textTertiary)),
        const SizedBox(height: PSpace.sm),
        _answerActions(context, summaryAsText(l, s)),
        TextButton.icon(
          onPressed: _exporting ? null : () => _saveExport(() async => textToPdf(summaryAsText(l, s), await Fonts.load()), l.aiSummaryFileName, 'pdf'),
          icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
          label: Text(l.aiSaveAsPdf),
        ),
        TextButton.icon(
          key: const Key('ai-summary-mp3'),
          onPressed: _exporting ? null : () => _saveExport(() => _speechMp3(summaryAsText(l, s)), l.aiSummaryFileName, 'mp3'),
          icon: const Icon(Icons.audio_file_outlined, size: 18),
          label: Text(l.aiSaveAsMp3),
        ),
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
    final shown = [
      for (final t in tasks)
        if (_taskFilter.test(t)) t,
    ];
    final dated = [
      for (final t in tasks)
        if (parseDeadlineDate(t.deadline) != null) t,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.aiTasksCount(tasks.length), style: PType.labelMd.copyWith(color: c.textTertiary)),
        const SizedBox(height: PSpace.sm),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (f, label) in [
              (_TaskFilter.all, l.filterAll),
              (_TaskFilter.deadline, l.aiTasksWithDeadline),
              (_TaskFilter.amount, l.aiTasksWithAmount),
              (_TaskFilter.unassigned, l.aiTasksUnassigned),
            ])
              if (f == _TaskFilter.all || tasks.any(f.test))
                PdfNovaFilterChip(label: '$label (${tasks.where(f.test).length})', selected: _taskFilter == f, onTap: () => setState(() => _taskFilter = f)),
          ],
        ),
        for (final t in shown)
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
        _answerActions(context, tasksAsText(l, shown)),
        Wrap(
          spacing: 8,
          children: [
            TextButton.icon(
              onPressed: _exporting ? null : () => _saveExport(() async => tasksAsCsv(l, shown), l.aiTasksFileName, 'csv'),
              icon: const Icon(Icons.table_view_outlined, size: 18),
              label: Text(l.aiTasksExportCsv),
            ),
            TextButton.icon(
              onPressed: _exporting || dated.isEmpty ? null : () => _saveExport(() async => utf8.encode(tasksAsIcs(l, dated, DateTime.now())), l.aiTasksFileName, 'ics'),
              icon: const Icon(Icons.event_available_outlined, size: 18),
              label: Text(l.aiTasksExportCalendar(dated.length)),
            ),
          ],
        ),
      ],
    );
  }

  /// A CSV / calendar export saved like other outputs (library, plus the public folder when enabled).
  Future<void> _saveExport(Future<List<int>> Function() build, String base, String ext) async {
    final l = context.l10n;
    setState(() => _exporting = true);
    try {
      final name = _docs.length == 1 ? '${_docs.first.displayName.replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '')} $base' : base;
      final saved = await ref.read(documentRepositoryProvider).saveBytes(await build(), '$name.$ext', sourceType: SourceType.converted);
      if (!mounted) return;
      final where = await publishSaved(context, ref, [saved]);
      if (mounted) showPdfNovaSnack(context, where == null ? l.successSavedToLibrary : l.successSavedTo(where.shown));
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(l, e));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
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
                          if (typeLabel(it.type) case final t?) PdfNovaTag(t),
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

  Widget _answerActions(BuildContext context, String text) {
    final l = context.l10n;
    return Wrap(
      spacing: 8,
      children: [
        TextButton.icon(
          onPressed: () => Clipboard.setData(ClipboardData(text: text)).then((_) => mounted ? showPdfNovaSnack(this.context, l.commonCopied) : null),
          icon: const Icon(Icons.copy_rounded, size: 18),
          label: Text(l.commonCopy),
        ),
        TextButton.icon(onPressed: () => _speak(text), icon: Icon(_speaking ? Icons.stop_rounded : Icons.volume_up_rounded, size: 18), label: Text(_speaking ? l.readPause : l.aiListen)),
        TextButton.icon(
          onPressed: () => SharePlus.instance.share(ShareParams(text: text)),
          icon: const Icon(Icons.ios_share_rounded, size: 18),
          label: Text(l.commonShare),
        ),
        TextButton.icon(
          onPressed: () => mailSupport(context, 'AI answer report', details: 'Reported AI answer:\n$text'),
          icon: const Icon(Icons.flag_outlined, size: 18),
          label: Text(l.aiReportAnswer),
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

enum _TaskFilter {
  all,
  urgent, // dated, due within a week or already past
  upcoming, // dated, more than a week away
  deadline,
  amount,
  unassigned;

  bool test(DocumentTask t) {
    int? days() {
      final d = parseDeadlineDate(t.deadline);
      return d == null ? null : DateUtils.dateOnly(d).difference(DateUtils.dateOnly(DateTime.now())).inDays;
    }

    return switch (this) {
      all => true,
      urgent => (days() ?? 99) <= 7,
      upcoming => (days() ?? 0) > 7,
      deadline => t.deadline != null,
      amount => t.amount != null,
      unassigned => t.responsible == null,
    };
  }
}

/// Tasks as a spreadsheet (UTF-8 with BOM so Excel reads accents; formula-looking cells neutralised).
List<int> tasksAsCsv(AppLocalizations l, List<DocumentTask> tasks) => [
  0xEF,
  0xBB,
  0xBF,
  ...utf8.encode(
    [
      [l.aiTaskTask, l.aiTaskResponsible, l.aiTaskDeadline, l.aiTaskAmount, l.aiTaskSource].map(csvEscape).join(','),
      for (final t in tasks) [t.task, t.responsible ?? '', t.deadline ?? '', t.amount ?? '', t.source == null ? '' : '${t.source!.page + 1}'].map(csvEscape).join(','),
    ].join('\r\n'),
  ),
];

/// Tasks whose deadline is a calendar date, as all-day events (.ics) any calendar app imports.
String tasksAsIcs(AppLocalizations l, List<DocumentTask> tasks, DateTime now) {
  String esc(String v) => v.replaceAll('\\', '\\\\').replaceAll(';', '\\;').replaceAll(',', '\\,').replaceAll('\n', '\\n');
  String day(DateTime d) => '${d.year.toString().padLeft(4, '0')}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
  final stamp = '${day(now.toUtc())}T${now.toUtc().hour.toString().padLeft(2, '0')}${now.toUtc().minute.toString().padLeft(2, '0')}00Z';
  // ponytail: lines are not folded at 75 octets; calendar apps accept long lines.
  return [
    'BEGIN:VCALENDAR',
    'VERSION:2.0',
    'PRODID:-//PDF NOVA//Tasks//EN',
    for (final (i, t) in tasks.indexed)
      if (parseDeadlineDate(t.deadline) case final d?) ...[
        'BEGIN:VEVENT',
        'UID:pdfnova-${now.microsecondsSinceEpoch}-$i@pdfnova',
        'DTSTAMP:$stamp',
        'DTSTART;VALUE=DATE:${day(d)}',
        'DTEND;VALUE=DATE:${day(d.add(const Duration(days: 1)))}',
        'SUMMARY:${esc(t.task)}',
        'DESCRIPTION:${esc([if (t.responsible != null) '${l.aiTaskResponsible}: ${t.responsible}', if (t.amount != null) '${l.aiTaskAmount}: ${t.amount}', if (t.source != null) l.commonPageN(t.source!.page + 1)].join('\n'))}',
        'END:VEVENT',
      ],
    'END:VCALENDAR',
  ].join('\r\n');
}
