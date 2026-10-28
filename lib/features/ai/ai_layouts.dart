part of 'ai_assistant_screen.dart';

/// Stitch "Ask Across" (chat with an active corpus, source cards, follow-ups), "Summarize" (synthesis mode, length,
/// structured brief, quick actions) and "Tasks & Deadlines" (filters, grouping, task cards, exports)
/// — design_reference/v2/ask_across.png, summarize.png, tasks.png. Same on-device / cloud logic as before.
extension _AiLayouts on _AiAssistantScreenState {
  bool get _ready => _corpus != null;
  bool get _noText => _ready && _corpus!.isEmpty;

  /// A failed request: what went wrong, and Try again when the cause can pass (network, the model).
  Widget _turnError(BuildContext context, _Turn t) {
    final transient = const {FailureKind.networkUnavailable, FailureKind.aiUnavailable}.contains(asFailure(t.error!).kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(failureMessage(context.l10n, t.error!), style: PType.bodyMd.copyWith(color: context.pc.error)),
        if (transient && t.work != null) TextButton.icon(onPressed: () => _retry(t), icon: const Icon(Icons.refresh_rounded, size: 18), label: Text(context.l10n.commonRetry)),
      ],
    );
  }

  Widget _white(BuildContext context, List<Widget> children, {EdgeInsets padding = const EdgeInsets.all(12), double radius = 16}) {
    final c = context.pc;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(radius), boxShadow: PShadow.card(c)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _caps(BuildContext context, String text, {Color? color}) => Text(text.toUpperCase(), style: PType.sectionHeader.copyWith(color: color ?? context.pc.textSecondary));

  /// What is being read and whether it is ready: loading bar, OCR progress, error or "no text" state.
  Widget? _loadState(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    if (_loadError != null) return PdfNovaErrorState(title: l.errTitle, message: failureMessage(l, _loadError!));
    if (!_ready && _ocr != null) return OcrProgress(_ocr!.$1, _ocr!.$2);
    if (!_ready) {
      return Column(
        children: [
          Text(l.aiIndexing(_loaded, _toLoad), style: PType.labelMd.copyWith(color: c.textSecondary)),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: _toLoad == 0 ? null : (_loaded / _toLoad).clamp(0, 1)),
        ],
      );
    }
    if (_noText) {
      return PdfNovaEmptyState(
        icon: Icons.document_scanner_outlined,
        title: l.aiNoTextTitle,
        message: l.aiNoTextBody,
        actions: [if (_docs.length == 1) PdfNovaSecondaryButton(label: l.toolOcr, onPressed: () => context.push('/ocr?doc=${_docs.first.id}&searchable=1'))],
      );
    }
    return null;
  }

  /// On-device vs cloud, with the way to turn the cloud model on (consent).
  Widget _engineRow(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final backend = ref.watch(cloudAiProvider) != null;
    final cloud = backend && ref.watch(settingsProvider).aiConsent;
    return Row(
      children: [
        Icon(cloud ? Icons.cloud_done_outlined : Icons.auto_awesome_outlined, size: 16, color: c.tertiary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            cloud ? l.aiEngineCloud : l.aiEngineLocal,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.labelMd.copyWith(color: c.tertiary, fontWeight: FontWeight.w500),
          ),
        ),
        if (backend && !cloud)
          TextButton(onPressed: _enableCloud, child: Text(l.aiEnableCloud))
        else
          Flexible(
            child: Text(
              cloud ? l.aiEngineCloudSub : l.aiEngineLocalSub,
              textAlign: TextAlign.end,
              maxLines: 2,
              style: PType.labelSm.copyWith(color: c.textSecondary, fontFamily: 'monospace'),
            ),
          ),
      ],
    );
  }

  PreferredSizeWidget _header(BuildContext context) {
    final l = context.l10n;
    return PdfNovaFlowHeader(
      title: switch (widget.task) {
        AiTask.summary => l.toolSummarize,
        AiTask.tasks => l.toolTasks,
        AiTask.multi => l.toolMultiAi,
        _ => l.aiTitle,
      },
      overline: l.badgeAi,
      actions: [PdfNovaProfileButton(tooltip: l.profileTooltip, onTap: () => showProfileSheet(context, ref))],
    );
  }

  Widget _bar(
    BuildContext context, {
    required String secondary,
    required IconData secondaryIcon,
    VoidCallback? onSecondary,
    required String primary,
    required IconData primaryIcon,
    VoidCallback? onPrimary,
  }) {
    final c = context.pc;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.canvas.withValues(alpha: .96),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 24, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 12),
          child: Row(
            children: [
              Flexible(
                child: PdfNovaSecondaryButton(label: secondary, icon: secondaryIcon, expand: false, onPressed: onSecondary),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: PdfNovaPrimaryButton(label: primary, icon: primaryIcon, onPressed: onPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Stitch reference chip: "P. 4 ↗" (with the document's number when several are open).
  Widget _ref(BuildContext context, int doc, int page) {
    final l = context.l10n;
    final c = context.pc;
    final label = _docs.length > 1 ? '${doc + 1} · ${l.pageShort('${page + 1}')}' : l.pageShort('${page + 1}');
    return Semantics(
      button: true,
      label: l.aiOpenPage(_docs.length > 1 ? '${_docs[doc].displayName} · ${l.commonPageN(page + 1)}' : l.commonPageN(page + 1)),
      excludeSemantics: true,
      onTap: () => _openPage(doc, page),
      child: Material(
        color: c.containerHigh,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => _openPage(doc, page),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 2),
                Icon(Icons.north_east_rounded, size: 12, color: c.brandStrong),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------------------------------------ chat

  Widget _chatLayout(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final backend = ref.watch(cloudAiProvider) != null;
    final cloud = backend && ref.watch(settingsProvider).aiConsent;
    final multi = _docs.length > 1;
    final pages = _docs.fold<int>(0, (n, d) => n + (d.pageCount ?? 0));
    final state = _loadState(context);
    final asked = {for (final t in _turns) t.label ?? t.question};
    final followUps = <(String, VoidCallback)>[
      if (cloud && multi) (l.aiCompareDocs, () => _ask(l.aiPromptCompare, label: l.aiCompareDocs)),
      if (cloud && multi) (l.aiConflicts, () => _ask(l.aiPromptConflicts, label: l.aiConflicts, wholeDocument: true)),
      if (cloud && multi) (l.aiCommonPoints, () => _ask(l.aiPromptCommon, label: l.aiCommonPoints)),
      if (cloud) (l.aiKeyRisks, () => _ask(l.aiPromptRisks, label: l.aiKeyRisks, wholeDocument: true)),
      (l.aiSummarize, _summarize),
      (l.toolTasks, _extractTasks),
      (l.aiFindDates, () => _find(dateRe, l.aiFindDates)),
      (l.aiFindAmounts, () => _find(amountRe, l.aiFindAmounts)),
    ].where((f) => !asked.contains(f.$1)).take(3).toList();

    Widget chip(IconData icon, String label, VoidCallback onTap) => Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: c.surfaceContainer.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(PRadius.pill),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.pill),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 36),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: c.brandStrong),
                const SizedBox(width: 6),
                Text(label, maxLines: 1, style: PType.labelSm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: _header(context),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 16),
              children: [
                _white(context, [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Icon(Icons.library_books_outlined, size: 18, color: c.brandStrong),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _caps(context, l.aiActiveCorpus),
                                const SizedBox(width: 4),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(color: _ready && !_noText ? c.tertiary : c.textTertiary, shape: BoxShape.circle),
                                ),
                              ],
                            ),
                            Text(
                              multi ? l.aiCorpusTitle : _docs.firstOrNull?.displayName ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.titleSm.copyWith(color: c.textPrimary),
                            ),
                            Text(l.aiCorpusMeta(_docs.length, pages), style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      if (_docs.length < _AiAssistantScreenState._maxDocs)
                        Material(
                          color: c.surfaceContainer.withValues(alpha: .6),
                          borderRadius: BorderRadius.circular(PRadius.sm),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(PRadius.sm),
                            onTap: _ready ? () => _changeDocs() : null,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.tune_rounded, size: 14, color: c.brandStrong),
                                  const SizedBox(width: 4),
                                  Text(
                                    l.aiAddPdf,
                                    style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ], radius: PRadius.card),
                const SizedBox(height: 8),
                SizedBox(
                  height: 36,
                  child: PdfNovaScrollCue(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final (i, d) in _docs.indexed)
                          Container(
                            margin: const EdgeInsetsDirectional.only(end: 6),
                            padding: const EdgeInsetsDirectional.only(start: 8, end: 4),
                            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm), boxShadow: PShadow.card(c)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(color: i.isEven ? c.brandStrong : c.tertiary, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 6),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 150),
                                  child: Text(
                                    '${i + 1}. ${d.displayName}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: PType.labelMd.copyWith(color: c.textPrimary),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text('${d.pageCount ?? 0}p', style: PType.labelSm.copyWith(color: c.textSecondary)),
                                if (multi)
                                  IconButton(
                                    tooltip: l.mergeRemove,
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.close_rounded, size: 16),
                                    onPressed: _ready ? () => _changeDocs(remove: d) : null,
                                  )
                                else
                                  const SizedBox(width: 6),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (_ready && !_noText)
                  Row(
                    children: [
                      Icon(Icons.verified_outlined, size: 15, color: c.tertiary),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          l.aiIndexed,
                          style: PType.labelSm.copyWith(color: c.tertiary, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Text('  •  ', style: PType.labelSm.copyWith(color: c.textTertiary)),
                      Flexible(
                        child: Text(cloud ? l.aiEngineCloud : l.aiTagLocal, style: PType.labelSm.copyWith(color: c.textSecondary)),
                      ),
                      if (backend && !cloud) ...[const Spacer(), TextButton(onPressed: _enableCloud, child: Text(l.aiEnableCloud))],
                    ],
                  ),
                if (state != null) ...[
                  const SizedBox(height: 12),
                  state,
                ] else ...[
                  const SizedBox(height: 8),
                  PdfNovaHScroll(
                    rows: 2,
                    spacing: 6,
                    autoScroll: true, // discovery row (document insights): slowly reveals the next actions
                    children: [
                      if (multi) chip(Icons.manage_search_rounded, l.aiSearchAll, _searchAll),
                      if (cloud && multi) chip(Icons.compare_arrows_rounded, l.aiCompareDocs, () => _ask(l.aiPromptCompare, label: l.aiCompareDocs)),
                      if (cloud && multi) chip(Icons.report_problem_outlined, l.aiConflicts, () => _ask(l.aiPromptConflicts, label: l.aiConflicts, wholeDocument: true)),
                      if (cloud && multi) chip(Icons.join_inner_rounded, l.aiCommonPoints, () => _ask(l.aiPromptCommon, label: l.aiCommonPoints)),
                      chip(Icons.summarize_outlined, l.aiSummarize, _summarize),
                      chip(Icons.school_outlined, l.aiStudyThese, () => context.push('/ai/study?doc=${_docs.first.id}${multi ? '&docs=${_docs.skip(1).map((d) => d.id).join(',')}' : ''}')),
                      chip(Icons.checklist_rounded, l.toolTasks, _extractTasks),
                      chip(Icons.event_outlined, l.aiFindDates, () => _find(dateRe, l.aiFindDates)),
                      chip(Icons.payments_outlined, l.aiFindAmounts, () => _find(amountRe, l.aiFindAmounts)),
                      if (cloud) chip(Icons.warning_amber_rounded, l.aiKeyRisks, () => _ask(l.aiPromptRisks, label: l.aiKeyRisks, wholeDocument: true)),
                      if (cloud) chip(Icons.groups_outlined, l.aiPeopleOrgs, () => _insights(InsightKind.people, l.aiPeopleOrgs)),
                      if (cloud) chip(Icons.timeline_rounded, l.aiTimeline, () => _insights(InsightKind.timeline, l.aiTimeline)),
                      if (cloud) chip(Icons.gavel_rounded, l.aiKeyTerms, () => _insights(InsightKind.terms, l.aiKeyTerms)),
                    ],
                  ),
                  for (final t in _turns) ...[const SizedBox(height: 16), _bubble(context, t), const SizedBox(height: 12), _copilotCard(context, t)],
                  if (_turns.isNotEmpty && !_turns.last.pending && followUps.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(Icons.lightbulb_outline_rounded, size: 15, color: c.brandStrong),
                        const SizedBox(width: 6),
                        _caps(context, l.aiFollowUps),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (final (label, run) in followUps) ...[
                      Material(
                        color: c.card,
                        borderRadius: BorderRadius.circular(PRadius.card),
                        elevation: .5,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(PRadius.card),
                          onTap: run,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(label, style: PType.bodySm.copyWith(color: c.textPrimary)),
                                ),
                                Icon(Icons.arrow_forward_rounded, size: 16, color: c.brandStrong),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                  ],
                ],
              ],
            ),
          ),
          // Input bar
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.canvas.withValues(alpha: .96),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 24, offset: const Offset(0, -4))],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(PSpace.margin, 8, PSpace.margin, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), boxShadow: PShadow.card(c)),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: l.aiAddPdf,
                            icon: Icon(Icons.add_circle_outline_rounded, color: c.textSecondary),
                            onPressed: _ready && _docs.length < _AiAssistantScreenState._maxDocs ? () => _changeDocs() : null,
                          ),
                          Expanded(
                            child: TextField(
                              controller: _input,
                              enabled: _ready && !_noText,
                              minLines: 1,
                              maxLines: 4,
                              textInputAction: TextInputAction.send,
                              onSubmitted: _ask,
                              decoration: InputDecoration(
                                hintText: multi ? l.aiInputHintMulti : (cloud ? l.aiInputHint : l.aiInputHintLocal),
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                disabledBorder: InputBorder.none,
                                filled: false,
                                isDense: true,
                              ),
                            ),
                          ),
                          Semantics(
                            button: true,
                            label: l.aiSend,
                            excludeSemantics: true,
                            onTap: _ready && !_noText ? () => _ask(_input.text) : null,
                            child: Material(
                              color: _ready && !_noText ? c.brandStrong : c.disabled,
                              borderRadius: BorderRadius.circular(PRadius.card),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(PRadius.card),
                                onTap: _ready && !_noText ? () => _ask(_input.text) : null,
                                child: const SizedBox.square(dimension: 40, child: Icon(Icons.arrow_upward_rounded, size: 20, color: Colors.white)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(cloud ? Icons.cloud_outlined : Icons.lock_outline_rounded, size: 12, color: c.tertiary),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            cloud ? l.aiFooterCloud : l.aiFooterLocal,
                            textAlign: TextAlign.center,
                            style: PType.labelSm.copyWith(color: c.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(BuildContext context, _Turn t) {
    final c = context.pc;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .82),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: c.brandStrong,
                borderRadius: const BorderRadiusDirectional.only(topStart: Radius.circular(16), topEnd: Radius.circular(16), bottomStart: Radius.circular(16), bottomEnd: Radius.circular(4)),
              ),
              child: Text(t.label ?? t.question, style: PType.bodyMd.copyWith(color: Colors.white)),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(TimeOfDay.fromDateTime(t.at).format(context), style: PType.labelSm.copyWith(color: c.textSecondary)),
                const SizedBox(width: 4),
                Icon(t.pending ? Icons.done_rounded : Icons.done_all_rounded, size: 13, color: c.tertiary),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The assistant's card: who answered, from how many documents and how fast; the result; sources; actions.
  Widget _copilotCard(BuildContext context, _Turn t) {
    final l = context.l10n;
    final c = context.pc;
    final generated = t.summary?.generated ?? t.answer?.generated ?? ((t.tasks != null || t.insights != null) && _cloud);
    final docsUsed = {...?t.answer?.citations.map((ci) => ci.doc), ...?t.answer?.passages.map((h) => h.passage.doc)}.length;
    final pinned = _pinned.contains(t);
    final Widget body;
    String? plain;
    if (t.pending) {
      body = const Padding(padding: EdgeInsets.all(PSpace.md), child: LinearProgressIndicator());
    } else if (t.error != null) {
      body = _turnError(context, t);
    } else if (t.summary != null) {
      body = _summaryView(context, t.summary!);
    } else if (t.tasks != null) {
      body = _tasksView(context, t.tasks!);
    } else if (t.insights != null) {
      body = _insightsView(context, t.insights!);
    } else if (!t.answer!.generated && t.answer!.citations.isEmpty) {
      body = _localAnswer(context, t);
    } else {
      plain = t.answer!.text;
      body = _sourcedAnswer(context, t.answer!);
    }
    return _white(context, [
      Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
            child: Icon(Icons.auto_awesome, size: 18, color: c.brandStrong),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(l.aiName, style: PType.titleSm.copyWith(color: c.textPrimary)),
                    StitchBadge(_docs.length > 1 && generated ? l.aiCrossDoc : (generated ? l.aiTagCloud : l.aiTagLocal), tone: StitchBadgeTone.brand),
                  ],
                ),
                if (!t.pending && t.error == null)
                  Text(
                    [if (_docs.length > 1 && docsUsed > 0) l.aiFromDocs(docsUsed, _docs.length), if (t.took != null) l.aiTookMs(t.took!.inMilliseconds)].join(' • '),
                    style: PType.labelSm.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: pinned ? l.aiPinned : l.aiPin,
            visualDensity: VisualDensity.compact,
            icon: Icon(pinned ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, size: 18, color: pinned ? c.brandStrong : c.textSecondary),
            onPressed: () => _update(() => pinned ? _pinned.remove(t) : _pinned.add(t)),
          ),
        ],
      ),
      const SizedBox(height: 8),
      body,
      if (plain != null && plain.isNotEmpty) ...[
        Divider(height: 20, color: c.divider),
        Wrap(
          spacing: 4,
          children: [
            TextButton.icon(
              onPressed: () => Clipboard.setData(ClipboardData(text: plain!)).then((_) => mounted ? showPdfNovaSnack(this.context, l.commonCopied) : null),
              icon: const Icon(Icons.content_copy_rounded, size: 15),
              label: Text(l.commonCopy),
            ),
            TextButton.icon(
              onPressed: _exporting ? null : () => _saveExport(() async => textToPdf('${t.label ?? t.question}\n\n$plain', await Fonts.load()), l.aiNoteFileName, 'pdf'),
              icon: const Icon(Icons.note_add_outlined, size: 15),
              label: Text(l.aiExportNote),
            ),
            TextButton.icon(onPressed: () => _speak(plain!), icon: Icon(_speaking ? Icons.stop_rounded : Icons.volume_up_rounded, size: 15), label: Text(_speaking ? l.readPause : l.aiListen)),
            TextButton.icon(
              onPressed: () => SharePlus.instance.share(ShareParams(text: plain!)),
              icon: const Icon(Icons.ios_share_rounded, size: 15),
              label: Text(l.commonShare),
            ),
            TextButton.icon(
              onPressed: () => mailSupport(context, 'AI answer report', details: 'Reported AI answer:\n$plain'),
              icon: const Icon(Icons.flag_outlined, size: 15),
              label: Text(l.aiReportAnswer),
            ),
          ],
        ),
      ],
    ]);
  }

  /// A written answer with its sources as cards (document, page, quoted passage) and direct-reference chips.
  Widget _sourcedAnswer(BuildContext context, AiAnswer a) {
    final l = context.l10n;
    final c = context.pc;
    final quoted = [
      for (final ci in a.citations)
        if ((ci.quote ?? '').trim().isNotEmpty) ci,
    ];
    final pages = {for (final ci in a.citations) (ci.doc, ci.page)}.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectableText(a.text, style: PType.bodyMd.copyWith(color: c.textPrimary, height: 1.5)),
        for (final ci in quoted.take(6)) ...[
          const SizedBox(height: 8),
          Material(
            color: c.surfaceContainer.withValues(alpha: .6),
            borderRadius: BorderRadius.circular(PRadius.sm),
            child: InkWell(
              borderRadius: BorderRadius.circular(PRadius.sm),
              onTap: () => _openPage(ci.doc, ci.page, quote: ci.quote),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: ci.doc.isEven ? c.brandStrong : c.tertiary, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            _docs[ci.doc].displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(context.l10n.pageShort('${ci.page + 1}'), style: PType.labelSm.copyWith(color: c.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ci.quote!.trim(),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: PType.bodySm.copyWith(color: c.textSecondary, height: 1.45),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        if (pages.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l.aiDirectRefs, style: PType.labelSm.copyWith(color: c.textSecondary)),
              for (final (d, p) in pages.take(12)) _ref(context, d, p),
            ],
          ),
        ],
        if (a.generated) ...[const SizedBox(height: 8), Text(l.aiGeneratedNote, style: PType.labelSm.copyWith(color: c.textTertiary))],
      ],
    );
  }

  // ------------------------------------------------------------------------------------------------ summary

  static const _pointLimits = [3, 6, 999];
  static const _dateKeys = {FieldKey.date, FieldKey.issueDate, FieldKey.dueDate, FieldKey.effectiveDate, FieldKey.termination, FieldKey.period};
  static const _moneyKeys = {FieldKey.subtotal, FieldKey.tax, FieldKey.total, FieldKey.payment, FieldKey.openingBalance, FieldKey.closingBalance};

  /// The summary as plain text, limited like the view (length preset).
  String _summaryText(AppLocalizations l, DocumentSummary s) {
    final limit = _pointLimits[_length];
    return summaryAsText(
      l,
      DocumentSummary(
        type: s.type,
        fields: _length == 0
            ? [
                for (final f in s.fields)
                  if (f.value != null) f,
              ]
            : s.fields,
        overview: s.overview,
        keyPoints: s.keyPoints.take(limit).toList(),
        generated: s.generated,
        pageCount: s.pageCount,
      ),
    );
  }

  Widget _summaryLayout(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final state = _loadState(context);
    final summaries = [
      for (final t in _turns)
        if (t.summary != null || (t.pending && t.tasks == null && t.label != null && t.question == l.aiSummarize)) t,
    ];
    final done = [
      for (final t in summaries)
        if (t.summary != null) t,
    ];
    final all = done.map((t) => _summaryText(l, t.summary!)).join('\n\n');
    final busy = _turns.any((t) => t.pending);

    Widget modePill(bool bullets, IconData icon, String label) {
      final on = _bullets == bullets;
      return Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? c.brandStrong : c.surfaceContainer.withValues(alpha: .6),
          borderRadius: BorderRadius.circular(PRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.card),
            onTap: () {
              _update(() => _bullets = bullets);
              // Bullet points & actions also needs the action items of each document.
              if (bullets && !_turns.any((t) => t.tasks != null || (t.pending && t.question == l.toolTasks)) && _ready && !_noText) _extractTasks();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: on ? Colors.white : c.textPrimary),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: PType.labelMd.copyWith(color: on ? Colors.white : c.textPrimary, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget tile(IconData icon, String label, VoidCallback? onTap) => Expanded(
      child: Material(
        color: c.surfaceContainer.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(PRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.card),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Column(
              children: [
                Icon(icon, size: 22, color: onTap == null ? c.textTertiary : c.brandStrong),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: PType.labelSm.copyWith(color: onTap == null ? c.textTertiary : c.textPrimary, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: _header(context),
      bottomNavigationBar: _bar(
        context,
        secondary: l.aiRegenerate,
        secondaryIcon: Icons.autorenew_rounded,
        onSecondary: !_ready || _noText || busy
            ? null
            : () async {
                final p = await _unlock(); // one action: summary (and its action items) again
                if (p == null || !mounted) return;
                _update(() => _turns.clear());
                _summarize(p);
                if (_bullets) _extractTasks(p);
              },
        primary: l.aiSaveBrief,
        primaryIcon: Icons.ios_share_rounded,
        onPrimary: done.isEmpty || _exporting ? null : () => _saveExport(() async => textToPdf(all, await Fonts.load()), l.aiSummaryFileName, 'pdf'),
      ),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
        children: [
          for (final d in _docs) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Icon(Icons.picture_as_pdf_outlined, color: c.brandStrong),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              d.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.titleSm.copyWith(color: c.textPrimary),
                            ),
                            Text([l.commonPages(d.pageCount ?? 0), formatBytes(d.sizeBytes)].join(' • '), style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: (_ready && !_noText ? const Color(0xFF85F8C4) : c.containerHigh).withValues(alpha: .7), borderRadius: BorderRadius.circular(PRadius.pill)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_ready ? Icons.bolt_rounded : Icons.hourglass_top_rounded, size: 14, color: const Color(0xFF002114)),
                            const SizedBox(width: 2),
                            Text(
                              _ready ? (_noText ? l.aiNoTextLayer : l.aiReady) : l.aiReading,
                              style: PType.labelSm.copyWith(color: const Color(0xFF002114), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 16, color: c.border),
                  _engineRow(context),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (state != null) ...[
            const SizedBox(height: 8),
            state,
          ] else ...[
            const SizedBox(height: 8),
            _caps(context, l.aiSynthesisMode),
            const SizedBox(height: 8),
            SizedBox(
              height: 42,
              child: PdfNovaScrollCue(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [modePill(false, Icons.article_outlined, l.aiModeBrief), const SizedBox(width: 8), modePill(true, Icons.checklist_rtl_rounded, l.aiModeBullets)],
                ),
              ),
            ),
            const SizedBox(height: 12),
            StitchSegmented<int>(
              value: _length,
              onChanged: (v) => _update(() => _length = v),
              segments: [(value: 0, label: l.aiLenConcise, icon: null), (value: 1, label: l.aiLenBalanced, icon: null), (value: 2, label: l.aiLenDeep, icon: null)],
            ),
            for (final t in summaries) ...[const SizedBox(height: 12), _briefCard(context, t)],
            const SizedBox(height: 12),
            Row(
              children: [
                tile(
                  Icons.content_copy_rounded,
                  l.aiCopyText,
                  done.isEmpty ? null : () => Clipboard.setData(ClipboardData(text: all)).then((_) => mounted ? showPdfNovaSnack(this.context, l.commonCopied) : null),
                ),
                const SizedBox(width: 8),
                tile(_speaking ? Icons.stop_rounded : Icons.volume_up_outlined, _speaking ? l.readPause : l.aiReadAloud, done.isEmpty ? null : () => _speak(all)),
                const SizedBox(width: 8),
                tile(Icons.forum_outlined, l.aiAskCopilot, () => context.push('/ai/ask?doc=${_docs.first.id}${_docs.length > 1 ? '&docs=${_docs.skip(1).map((d) => d.id).join(',')}' : ''}')),
                const SizedBox(width: 8),
                tile(Icons.share_outlined, l.commonShare, done.isEmpty ? null : () => SharePlus.instance.share(ShareParams(text: all))),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                key: const Key('ai-brief-mp3'),
                onPressed: done.isEmpty || _exporting ? null : () => _saveExport(() => _speechMp3(all), l.aiSummaryFileName, 'mp3'),
                icon: const Icon(Icons.audio_file_outlined, size: 18),
                label: Text(l.aiSaveAsMp3),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _briefCard(BuildContext context, _Turn t) {
    final l = context.l10n;
    final c = context.pc;
    final s = t.summary;
    if (s == null) {
      return _white(context, [if (t.error != null) _turnError(context, t) else const Padding(padding: EdgeInsets.all(PSpace.md), child: LinearProgressIndicator())]);
    }
    final points = s.keyPoints.take(_pointLimits[_length]).toList();
    final dates = [
      for (final f in s.fields)
        if (_dateKeys.contains(f.key) && f.value != null) f,
    ];
    final money = [
      for (final f in s.fields)
        if (_moneyKeys.contains(f.key) && f.value != null) f,
    ];
    final facts = [
      for (final f in s.fields)
        if (!_dateKeys.contains(f.key) && !_moneyKeys.contains(f.key) && (f.value != null || _length == 2)) f,
    ];
    final tasks = _bullets ? _turns.where((x) => x.tasks != null && x.doc == t.doc).firstOrNull?.tasks : null;
    final sources = {
      for (final r in [...s.fields.map((f) => f.source), ...points.map((k) => k.source)])
        if (r != null) (r.doc, r.page),
    }.toList()..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);

    Widget section(IconData icon, String title) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.brandStrong),
          const SizedBox(width: 8),
          Expanded(
            child: Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
          ),
        ],
      ),
    );

    return _white(context, [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_outlined, size: 20, color: c.brandStrong),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _caps(context, s.generated ? l.aiSummaryCaps : l.aiSummaryCapsLocal, color: c.brandStrong),
                Text(_docs.length > 1 ? '${aiDocTypeLabel(l, s.type)} · ${_docs[t.doc].displayName}' : aiDocTypeLabel(l, s.type), style: PType.headlineSm.copyWith(color: c.textPrimary)),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: c.containerHigh, borderRadius: BorderRadius.circular(6)),
            child: Text(
              [if (t.took != null) l.aiTookMs(t.took!.inMilliseconds), s.generated ? l.aiTagCloud : l.aiTagLocal].join(' • '),
              style: PType.labelSm.copyWith(color: c.brandStrong, fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
      Divider(height: 20, color: c.divider),
      if (s.overview != null && !_bullets) SelectableText(s.overview!, style: PType.bodyMd.copyWith(color: c.textPrimary, height: 1.5)),
      if (points.isNotEmpty) ...[
        section(Icons.insights_rounded, s.generated ? l.aiKeyPoints : l.aiKeySentences),
        for (final k in points)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 7, end: 8),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(k.text, style: PType.bodyMd.copyWith(color: c.textPrimary, height: 1.45)),
                      if (k.source != null) Padding(padding: const EdgeInsets.only(top: 4), child: _ref(context, k.source!.doc, k.source!.page)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
      if (tasks != null && tasks.isNotEmpty) ...[
        section(Icons.checklist_rtl_rounded, l.aiActions),
        for (final task in tasks.take(_pointLimits[_length] == 999 ? tasks.length : _pointLimits[_length] * 2))
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_box_outline_blank_rounded, size: 16, color: c.textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text([task.task, if (task.deadline != null) '— ${task.deadline}'].join(' '), style: PType.bodySm.copyWith(color: c.textPrimary, height: 1.4)),
                ),
                if (task.source != null) _ref(context, task.source!.doc, task.source!.page),
              ],
            ),
          ),
      ],
      if (dates.isNotEmpty) ...[
        Divider(height: 20, color: c.divider),
        section(Icons.event_available_outlined, l.aiKeyDates),
        for (final f in dates)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
            child: Row(
              children: [
                Icon(Icons.event_outlined, size: 20, color: c.brandStrong),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(aiFieldLabel(l, f.key), style: PType.titleSm.copyWith(color: c.textPrimary)),
                ),
                Flexible(
                  child: Text(
                    f.value!,
                    textAlign: TextAlign.end,
                    style: PType.labelMd.copyWith(color: c.brandStrong, fontWeight: FontWeight.w700, fontFamily: 'monospace'),
                  ),
                ),
                if (f.source != null) ...[const SizedBox(width: 6), _ref(context, f.source!.doc, f.source!.page)],
              ],
            ),
          ),
      ],
      if (money.isNotEmpty) ...[
        Divider(height: 20, color: c.divider),
        section(Icons.account_balance_outlined, l.aiFigures),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.1 / MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6),
          children: [
            for (final f in money)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            aiFieldLabel(l, f.key),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.labelSm.copyWith(color: c.textSecondary),
                          ),
                        ),
                        if (f.source != null) _ref(context, f.source!.doc, f.source!.page),
                      ],
                    ),
                    Text(
                      f.value!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.titleMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
      if (facts.isNotEmpty) ...[
        Divider(height: 20, color: c.divider),
        section(Icons.fact_check_outlined, l.aiKeyFacts),
        for (final f in facts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 112,
                  child: Text(aiFieldLabel(l, f.key), style: PType.labelMd.copyWith(color: c.textSecondary)),
                ),
                Expanded(
                  child: f.value == null
                      ? Text(
                          l.aiNotSpecified,
                          style: PType.bodySm.copyWith(color: c.textTertiary, fontStyle: FontStyle.italic),
                        )
                      : SelectableText(
                          f.value!,
                          style: PType.bodyMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                        ),
                ),
                if (f.source != null) ...[const SizedBox(width: 6), _ref(context, f.source!.doc, f.source!.page)],
              ],
            ),
          ),
      ],
      if (sources.isNotEmpty) ...[
        Divider(height: 20, color: c.divider),
        _caps(context, l.aiSourcePages),
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: [for (final (d, pg) in sources) _ref(context, d, pg)]),
      ],
      const SizedBox(height: 10),
      Text(s.generated ? l.aiGeneratedNote : (ref.read(cloudAiProvider) == null ? l.aiSummaryLocalNoCloud : l.aiSummaryLocalNote), style: PType.labelSm.copyWith(color: c.textTertiary)),
    ]);
  }

  // ------------------------------------------------------------------------------------------------ tasks

  Widget _tasksLayout(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final state = _loadState(context);
    final busy = _turns.any((t) => t.pending);
    final all = [
      for (final t in _turns)
        if (t.tasks != null) ...t.tasks!,
    ];
    final shown = [
      for (final t in all)
        if (_taskFilter.test(t)) t,
    ];
    DateTime? due(DocumentTask t) => parseDeadlineDate(t.deadline);
    switch (_group) {
      case 1:
        shown.sort((a, b) => (a.responsible ?? '￿').toLowerCase().compareTo((b.responsible ?? '￿').toLowerCase()));
      case 2:
        shown.sort((a, b) => (a.source?.page ?? 1 << 30).compareTo(b.source?.page ?? 1 << 30));
      default:
        shown.sort((a, b) => (due(a) ?? DateTime(9999)).compareTo(due(b) ?? DateTime(9999)));
    }
    final dated = [
      for (final t in shown)
        if (due(t) != null) t,
    ];
    final pages = _docs.fold<int>(0, (n, d) => n + (d.pageCount ?? 0));
    final cloud = _cloud;

    Widget pill(_TaskFilter f, String label) {
      final on = _taskFilter == f;
      return Padding(
        padding: const EdgeInsetsDirectional.only(end: 8),
        child: Semantics(
          button: true,
          selected: on,
          child: Material(
            color: on ? c.brandStrong : c.card,
            borderRadius: BorderRadius.circular(PRadius.sm),
            elevation: on ? 0 : .5,
            child: InkWell(
              borderRadius: BorderRadius.circular(PRadius.sm),
              onTap: () => _update(() => _taskFilter = f),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Text(
                  '$label (${all.where(f.test).length})',
                  style: PType.labelMd.copyWith(color: on ? Colors.white : c.textPrimary, fontWeight: on ? FontWeight.w600 : FontWeight.w500),
                ),
              ),
            ),
          ),
        ),
      );
    }

    Widget exportRow(IconData icon, String title, String sub, VoidCallback? onTap) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(PRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.card),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                  child: Icon(icon, size: 20, color: onTap == null ? c.textTertiary : c.brandStrong),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: PType.titleSm.copyWith(color: onTap == null ? c.textTertiary : c.textPrimary)),
                      Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: _header(context),
      bottomNavigationBar: _bar(
        context,
        secondary: l.aiRescan,
        secondaryIcon: Icons.refresh_rounded,
        onSecondary: !_ready || _noText || busy
            ? null
            : () {
                _update(() {
                  _turns.clear();
                  _done.clear();
                });
                _extractTasks();
              },
        primary: l.aiExportTasks(shown.length),
        primaryIcon: Icons.download_rounded,
        onPrimary: shown.isEmpty || _exporting ? null : () => _saveExport(() async => tasksAsCsv(l, shown), l.aiTasksFileName, 'csv'),
      ),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
        children: [
          _white(context, [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                  child: Icon(Icons.description_outlined, color: c.brandStrong),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _docs.length == 1 ? _docs.first.displayName : l.aiCorpusTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PType.titleSm.copyWith(color: c.textPrimary),
                      ),
                      Text('${l.commonPages(pages)} • ${l.aiTasksCount(all.length)}', style: PType.bodySm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                StitchStatusChip(busy || !_ready ? l.aiReading : l.aiExtractionDone, active: _ready && !busy),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.pill)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(cloud ? Icons.cloud_outlined : Icons.lock_outline_rounded, size: 14, color: c.textSecondary),
                      const SizedBox(width: 4),
                      Text(cloud ? l.aiEngineCloud : l.aiEngineLocal, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                if (ref.watch(cloudAiProvider) != null && !cloud) TextButton(onPressed: _enableCloud, child: Text(l.aiEnableCloud)),
              ],
            ),
          ], radius: PRadius.card),
          const SizedBox(height: 12),
          if (state != null)
            state
          else if (busy && all.isEmpty)
            const Padding(padding: EdgeInsets.all(PSpace.md), child: LinearProgressIndicator())
          else ...[
            for (final t in _turns)
              if (t.error != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: _turnError(context, t)),
            SizedBox(
              height: 40,
              child: PdfNovaScrollCue(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    pill(_TaskFilter.all, l.aiAllTasks),
                    for (final (f, label) in [
                      (_TaskFilter.urgent, l.aiFilterUrgent),
                      (_TaskFilter.upcoming, l.aiFilterUpcoming),
                      (_TaskFilter.deadline, l.aiTasksWithDeadline),
                      (_TaskFilter.amount, l.aiTasksWithAmount),
                      (_TaskFilter.unassigned, l.aiTasksUnassigned),
                    ])
                      if (all.any(f.test)) pill(f, label),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _caps(context, l.aiGroupedView)),
                SizedBox(
                  width: (MediaQuery.sizeOf(context).width * .62).clamp(180.0, 280.0),
                  child: StitchSegmented<int>(
                    value: _group,
                    onChanged: (v) => _update(() => _group = v),
                    segments: [(value: 0, label: l.aiGroupDue, icon: null), (value: 1, label: l.aiGroupOwner, icon: null), (value: 2, label: l.aiGroupPage, icon: null)],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (all.isEmpty)
              _white(context, [
                Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded, color: c.success),
                    const SizedBox(width: 10),
                    Expanded(child: Text(l.aiTasksNone, style: PType.bodyMd)),
                  ],
                ),
              ]),
            for (final t in shown) ...[_taskCard(context, t), const SizedBox(height: 10)],
            if (all.isNotEmpty) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.hub_outlined, color: c.brandStrong),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(l.aiExportIntegrations, style: PType.titleMd.copyWith(color: c.textPrimary)),
                        ),
                      ],
                    ),
                    exportRow(
                      Icons.calendar_month_outlined,
                      l.aiExportIcal,
                      l.aiTasksExportCalendar(dated.length),
                      _exporting || dated.isEmpty ? null : () => _saveExport(() async => utf8.encode(tasksAsIcs(l, dated, DateTime.now())), l.aiTasksFileName, 'ics'),
                    ),
                    exportRow(Icons.table_view_outlined, l.aiTasksExportCsv, l.aiExportCsvSub, _exporting ? null : () => _saveExport(() async => tasksAsCsv(l, shown), l.aiTasksFileName, 'csv')),
                    exportRow(Icons.ios_share_rounded, l.aiShareList, l.aiShareListSub, () => SharePlus.instance.share(ShareParams(text: tasksAsText(l, shown)))),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _taskCard(BuildContext context, DocumentTask t) {
    final l = context.l10n;
    final c = context.pc;
    final due = parseDeadlineDate(t.deadline);
    final today = DateUtils.dateOnly(DateTime.now());
    final days = due == null ? null : DateUtils.dateOnly(due).difference(today).inDays;
    final urgent = days != null && days <= 7;
    final done = _done.contains(t);
    final bar = urgent ? c.error : c.brandStrong;

    Widget action(IconData icon, String label, VoidCallback? onTap) => Material(
      color: c.surfaceContainer.withValues(alpha: .6),
      borderRadius: BorderRadius.circular(PRadius.sm),
      child: InkWell(
        borderRadius: BorderRadius.circular(PRadius.sm),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: onTap == null ? c.textTertiary : c.brandStrong),
              const SizedBox(width: 6),
              Text(label, style: PType.labelMd.copyWith(color: onTap == null ? c.textTertiary : c.brandStrong)),
            ],
          ),
        ),
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(PRadius.card),
      child: Container(
        decoration: BoxDecoration(
          color: c.card,
          border: BorderDirectional(start: BorderSide(color: bar, width: 5)),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(8, 10, 10, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: done,
              onChanged: (v) => _update(() => v == true ? _done.add(t) : _done.remove(t)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              side: BorderSide(color: c.outlineVariant, width: 2),
              activeColor: c.brandStrong,
              visualDensity: VisualDensity.compact,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: SelectableText(
                          t.task,
                          style: PType.titleSm.copyWith(color: done ? c.textTertiary : c.textPrimary, decoration: done ? TextDecoration.lineThrough : null, height: 1.35),
                        ),
                      ),
                      if (days != null || t.deadline != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .32),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(color: urgent ? c.errorTint : c.containerHigh, borderRadius: BorderRadius.circular(6)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (urgent)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(end: 4),
                                  child: Icon(Icons.alarm_rounded, size: 14, color: c.error),
                                ),
                              Flexible(
                                child: Text(
                                  days == null ? t.deadline! : (days < 0 ? l.aiOverdue : (days == 0 ? l.aiDueToday : l.aiDueIn(days))),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: PType.labelSm.copyWith(color: urgent ? c.error : c.textPrimary, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (days != null && t.deadline != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(t.deadline!, style: PType.bodySm.copyWith(color: urgent ? c.error : c.textSecondary)),
                    ),
                  if (t.amount != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(Icons.payments_outlined, size: 16, color: c.tertiary),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              t.amount!,
                              style: PType.labelMd.copyWith(color: c.tertiary, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: t.responsible == null ? c.brandTint : c.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(t.responsible == null ? Icons.person_add_alt_outlined : Icons.person_outline_rounded, size: 16, color: c.textPrimary),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                t.responsible ?? l.aiTasksUnassigned,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.labelMd.copyWith(color: c.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (t.source != null) _ref(context, t.source!.doc, t.source!.page),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      action(
                        Icons.event_available_outlined,
                        l.aiAddToCalendar,
                        due == null || _exporting ? null : () => _saveExport(() async => utf8.encode(tasksAsIcs(l, [t], DateTime.now())), l.aiTasksFileName, 'ics'),
                      ),
                      action(Icons.share_outlined, l.commonShare, () => SharePlus.instance.share(ShareParams(text: tasksAsText(l, [t])))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
