import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/ai/ai_service.dart';
import '../../core/ai/doc_index.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/tts/sentences.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../viewer/password_sheet.dart';

final aiServiceProvider = Provider<AiDocumentService?>((ref) => createAiService());

/// One exchange in the conversation.
class _Turn {
  _Turn(this.question, {this.label});
  final String question;
  final String? label; // chip label shown instead of the raw prompt
  AiAnswer? answer;
  List<({Passage passage, double score})>? passages; // on-device search results
  Object? error;
  bool get pending => answer == null && passages == null && error == null;
}

/// Stitch "Ask your PDF". Works fully on-device (passage search with real page numbers, extractive key
/// sentences) and, only when the Paperly backend is configured *and* the user opted in, sends the most
/// relevant passages for a generated, cited answer.
class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key, this.docIds = const [], this.task = AiTask.ask, this.focusActions = false});
  final List<String> docIds;
  final AiTask task;
  final bool focusActions; // Home "Find action items"
  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  final _docs = <Document>[];
  DocIndex? _index;
  int _loaded = 0, _toLoad = 0;
  Object? _loadError;
  final _turns = <_Turn>[];
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _tts = FlutterTts();
  bool _speaking = false;

  bool get _cloud => ref.read(aiServiceProvider) != null && ref.read(settingsProvider).aiConsent;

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
    if (docs.isEmpty && mounted) docs = await pickDocuments(context, ref, multi: true);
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
      final passages = <Passage>[];
      for (final (i, d) in _docs.indexed) {
        String? pw;
        if (d.encrypted) {
          if (!mounted) return;
          pw = await askPdfPassword(context, d.path);
          if (pw == null) continue;
        }
        final pdf = await openForProcessing(d.path, password: pw);
        try {
          for (final (p, page) in pdf.pages.indexed) {
            passages.addAll(DocIndex.chunk(i, p, await pageText(page)));
            if (mounted) setState(() => _loaded++);
          }
        } finally {
          await pdf.dispose();
        }
      }
      if (!mounted) return;
      setState(() => _index = DocIndex(passages));
      if (widget.focusActions) {
        _cloud ? _ask(context.l10n.aiPromptRisks, label: context.l10n.homeAskActions) : _findActions();
      } else if (widget.task == AiTask.summary && !_cloud) {
        _runKeySentences();
      }
      if (_cloud && widget.task != AiTask.ask && !widget.focusActions && mounted) {
        final l = context.l10n;
        switch (widget.task) {
          case AiTask.summary:
            _ask(l.aiPromptSummary, label: l.aiSummarize, task: AiTask.summary);
          case AiTask.study:
            _ask(l.aiPromptStudy, label: l.aiStudyCards, task: AiTask.study);
          case AiTask.translate:
            _ask(l.aiPromptTranslate, label: l.aiTranslate, task: AiTask.translate, targetLanguage: _locale);
          case AiTask.ask:
            break;
        }
      }
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  void _scrollDown() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: PMotion.base, curve: PMotion.curve);
      });

  String get _locale => Localizations.localeOf(context).toLanguageTag();

  Future<void> _ask(String question, {String? label, AiTask task = AiTask.ask, String? targetLanguage}) async {
    final index = _index;
    if (index == null || question.trim().isEmpty) return;
    final turn = _Turn(question, label: label);
    setState(() => _turns.add(turn));
    _input.clear();
    _scrollDown();
    final hits = index.search(question, k: task == AiTask.ask ? 6 : 12);
    if (!_cloud) {
      setState(() => turn.passages = hits);
      _scrollDown();
      return;
    }
    // Generative path: send only the retrieved passages (or the opening pages for whole-document tasks).
    final context = task == AiTask.ask ? [for (final h in hits) h.passage] : index.passages.take(24).toList();
    try {
      final answer = await ref.read(aiServiceProvider)!.run(
            task,
            passages: context,
            question: question,
            targetLanguage: targetLanguage,
            locale: _locale,
            history: [for (final t in _turns.where((t) => t.answer != null)) (t.question, t.answer!.text)],
          );
      if (mounted) setState(() => turn.answer = answer);
    } catch (e) {
      if (mounted) setState(() => turn.error = e);
    }
    _scrollDown();
  }

  void _runKeySentences() {
    final l = context.l10n;
    final ks = _index!.keySentences(k: 7);
    setState(() => _turns.add(_Turn(l.aiKeySentences, label: l.aiKeySentences)
      ..answer = AiAnswer(
        text: ks.map((s) => '• ${s.sentence}').join('\n'),
        citations: [for (final s in ks) AiCitation(doc: s.passage.doc, page: s.passage.page, quote: s.sentence)],
        generated: false,
      )));
    _scrollDown();
  }

  /// Sentences that state an obligation, request or deadline (quoted with their page, not generated).
  void _findActions() {
    final l = context.l10n;
    final hits = <AiCitation>[];
    for (final p in _index!.passages) {
      for (final (s, e) in splitSentences(p.text)) {
        final sentence = p.text.substring(s, e);
        if (hits.length < 25 && _actionRe.hasMatch(sentence)) hits.add(AiCitation(doc: p.doc, page: p.page, quote: sentence));
      }
    }
    setState(() => _turns.add(_Turn(l.homeAskActions, label: l.homeAskActions)
      ..answer = AiAnswer(
        text: hits.isEmpty ? l.aiFindNone : hits.map((h) => '• ${h.quote}').join('\n'),
        citations: hits,
        generated: false,
      )));
    _scrollDown();
  }

  void _find(RegExp re, String label) {
    final l = context.l10n;
    final hits = <AiCitation>[];
    for (final p in _index!.passages) {
      for (final m in re.allMatches(p.text)) {
        if (hits.length < 40) hits.add(AiCitation(doc: p.doc, page: p.page, quote: m.group(0)));
      }
    }
    setState(() => _turns.add(_Turn(label, label: label)
      ..answer = AiAnswer(
        text: hits.isEmpty ? l.aiFindNone : hits.map((h) => '• ${h.quote}  (${l.commonPageN(h.page + 1)})').join('\n'),
        citations: hits,
        generated: false,
      )));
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
    final backend = ref.watch(aiServiceProvider) != null;
    final cloud = backend && settings.aiConsent;
    final ready = _index != null;
    final noText = ready && _index!.isEmpty;
    return Scaffold(
      appBar: PaperlyFlowHeader(
        title: l.aiTitle,
        titleBadge: PaperlyAiBadge(label: l.badgeAi),
        subtitle: Text(l.aiSubtitle, style: PType.bodySm.copyWith(color: c.textSecondary)),
      ),
      body: Column(children: [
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
                    child: Row(children: [
                      PaperlyIconTile(icon: Icons.picture_as_pdf_outlined, size: 40, color: c.brand, background: c.card),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(d.displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: PType.titleMd),
                          Text(
                            [l.commonPages(d.pageCount ?? 0), if (ready) noText ? l.aiNoTextLayer : l.aiIndexed].join(' • '),
                            style: PType.labelMd.copyWith(color: noText ? c.warningOn : c.textSecondary),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                ),
              PaperlyCard(
                padding: const EdgeInsets.all(14),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  PaperlyIconTile(icon: cloud ? Icons.cloud_done_outlined : Icons.shield_outlined, size: 36, color: cloud ? c.brand : c.success),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(cloud ? l.aiModeCloud : l.aiModeLocal, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(cloud ? l.aiModeCloudBody : (backend ? l.aiModeLocalBodyCanEnable : l.aiModeLocalBody), style: PType.labelMd.copyWith(color: c.textSecondary)),
                      if (backend && !cloud) TextButton(onPressed: _enableCloud, child: Text(l.aiEnableCloud)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: PSpace.md),
              if (_loadError != null)
                PaperlyErrorState(title: l.errTitle, message: failureMessage(l, _loadError!))
              else if (!ready)
                Column(children: [
                  Text(l.aiIndexing(_loaded, _toLoad), style: PType.labelMd.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: _toLoad == 0 ? null : (_loaded / _toLoad).clamp(0, 1)),
                ])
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
                Wrap(spacing: 8, runSpacing: 8, children: [
                  if (cloud) ...[
                    _chip(Icons.summarize_outlined, l.aiSummarize, () => _ask(l.aiPromptSummary, label: l.aiSummarize, task: AiTask.summary)),
                    _chip(Icons.warning_amber_rounded, l.aiKeyRisks, () => _ask(l.aiPromptRisks, label: l.aiKeyRisks)),
                    _chip(Icons.school_outlined, l.aiStudyCards, () => _ask(l.aiPromptStudy, label: l.aiStudyCards, task: AiTask.study)),
                    _chip(Icons.translate_rounded, l.aiTranslate, () => _ask(l.aiPromptTranslate, label: l.aiTranslate, task: AiTask.translate, targetLanguage: _locale)),
                  ],
                  _chip(Icons.format_quote_rounded, l.aiKeySentences, _runKeySentences),
                  _chip(Icons.event_outlined, l.aiFindDates, () => _find(_dateRe, l.aiFindDates)),
                  _chip(Icons.payments_outlined, l.aiFindAmounts, () => _find(_amountRe, l.aiFindAmounts)),
                ]),
                for (final t in _turns) ...[
                  const SizedBox(height: PSpace.lg),
                  _question(context, t),
                  const SizedBox(height: PSpace.md),
                  _response(context, t),
                ],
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
              child: Row(children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    enabled: ready && !noText,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (v) => _ask(v),
                    decoration: InputDecoration(hintText: cloud ? l.aiInputHint : l.aiInputHintLocal, border: InputBorder.none, filled: false),
                  ),
                ),
                PaperlyIconButton(icon: Icons.send_rounded, tooltip: l.aiSend, filled: true, onPressed: ready && !noText ? () => _ask(_input.text) : null),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  static final _dateRe = RegExp(r'\b(\d{1,2}[/.-]\d{1,2}[/.-]\d{2,4}|\d{4}-\d{2}-\d{2}|\d{1,2} (?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec|janv|févr|mars|avr|mai|juin|juil|août|sept|oct|nov|déc)[a-zé]*\.? \d{4}|(?:January|February|March|April|May|June|July|August|September|October|November|December) \d{1,2},? \d{4})\b', caseSensitive: false);
  static final _actionRe = RegExp(
    r'\b(must|shall|required to|please|deadline|due (?:by|on|date)|no later than|action item|to do|doit|doivent|devra|veuillez|avant le|au plus tard|date limite|échéance|debe|deben|antes del|fecha límite|muss|müssen|bis zum|spätestens|frist|deve|devono|entro il|scadenza)\b|يجب|ينبغي|قبل تاريخ|آخر أجل|موعد نهائي',
    caseSensitive: false,
    unicode: true,
  );
  static final _amountRe = RegExp(r'(?:[$€£]\s?\d[\d,. ]*\d|\d[\d,. ]*\d\s?(?:€|EUR|USD|TND|DT|MAD|GBP|\$))');

  Widget _chip(IconData icon, String label, VoidCallback onTap) {
    final c = context.pc;
    return Pressable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(PRadius.pill),
      semanticLabel: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.pill), border: Border.all(color: c.border)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 18, color: c.brand),
          const SizedBox(width: 8),
          Text(label, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
        ]),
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
    final generated = t.answer?.generated ?? false;
    final header = Row(children: [
      Container(width: 28, height: 28, decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle), child: const Icon(Icons.auto_awesome, size: 16, color: Colors.white)),
      const SizedBox(width: 10),
      Text(l.aiName, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
      const SizedBox(width: 8),
      PaperlyTag(generated ? l.aiTagCloud : l.aiTagLocal),
    ]);
    Widget body;
    if (t.pending) {
      body = const Padding(padding: EdgeInsets.all(PSpace.md), child: LinearProgressIndicator());
    } else if (t.error != null) {
      body = Text(failureMessage(l, t.error!), style: PType.bodyMd.copyWith(color: c.error));
    } else if (t.passages != null) {
      final terms = tokenize(t.question).toSet();
      body = t.passages!.isEmpty
          ? Text(l.aiNoMatches, style: PType.bodyMd.copyWith(color: c.textSecondary))
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.aiPassagesIntro, style: PType.labelMd.copyWith(color: c.textTertiary)),
              for (final h in t.passages!) ...[
                const SizedBox(height: PSpace.sm),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.input)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _highlighted(context, _snippet(h.passage.text, terms), terms),
                    const SizedBox(height: 6),
                    _pageChip(context, h.passage.doc, h.passage.page),
                  ]),
                ),
              ],
            ]);
    } else {
      final a = t.answer!;
      final pages = {for (final ci in a.citations) (ci.doc, ci.page)}.toList();
      body = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SelectableText(a.text, style: PType.bodyLg.copyWith(height: 1.5)),
        if (pages.isNotEmpty) ...[
          const SizedBox(height: PSpace.sm),
          Wrap(spacing: 6, runSpacing: 6, children: [for (final (d, p) in pages.take(12)) _pageChip(context, d, p)]),
        ],
        if (a.generated) ...[
          const SizedBox(height: PSpace.sm),
          Text(l.aiGeneratedNote, style: PType.labelSm.copyWith(color: c.textTertiary)),
        ],
        const SizedBox(height: PSpace.sm),
        Wrap(spacing: 8, children: [
          TextButton.icon(onPressed: () => Clipboard.setData(ClipboardData(text: a.text)).then((_) => mounted ? showPaperlySnack(this.context, l.commonCopied) : null), icon: const Icon(Icons.copy_rounded, size: 18), label: Text(l.commonCopy)),
          TextButton.icon(onPressed: () => _speak(a.text), icon: Icon(_speaking ? Icons.stop_rounded : Icons.volume_up_rounded, size: 18), label: Text(_speaking ? l.readPause : l.aiListen)),
          TextButton.icon(onPressed: () => SharePlus.instance.share(ShareParams(text: a.text)), icon: const Icon(Icons.ios_share_rounded, size: 18), label: Text(l.commonShare)),
        ]),
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      header,
      const SizedBox(height: PSpace.sm),
      PaperlyCard(child: body),
    ]);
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
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.menu_book_outlined, size: 14, color: c.brand),
          const SizedBox(width: 4),
          Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: PType.labelMd.copyWith(color: c.brand, fontWeight: FontWeight.w600))),
        ]),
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
      spans.add(TextSpan(text: m.group(0), style: TextStyle(backgroundColor: const Color(0xFFFDE047), color: const Color(0xFF171B26), fontWeight: FontWeight.w600)));
      last = m.end;
    }
    spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(TextSpan(children: spans), style: PType.bodyMd.copyWith(height: 1.45, color: c.textPrimary));
  }
}
