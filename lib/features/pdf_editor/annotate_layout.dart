part of 'editor_workspace.dart';

/// Stitch highlighter swatches (Neon yellow, Mint, Sky, Coral, Lavender) and the ink swatches of the other tools.
const _markupColors = [0xFFFDE047, 0xFF86EFAC, 0xFF7DD3FC, 0xFFFDA4AF, 0xFFD8B4FE];
const _inkColors = [0xFF171B26, 0xFF3525CD, 0xFFDC2626, 0xFF0E9F6E, 0xFFF59E0B];

String annotateColorName(AppLocalizations l, int v) => switch (v) {
  0xFFFDE047 => l.annColYellow,
  0xFF86EFAC => l.annColMint,
  0xFF7DD3FC => l.annColSky,
  0xFFFDA4AF => l.annColCoral,
  0xFFD8B4FE => l.annColLavender,
  0xFF171B26 => l.annColInk,
  0xFF3525CD => l.annColIndigo,
  0xFFDC2626 => l.annColRed,
  0xFF0E9F6E => l.annColGreen,
  0xFFF59E0B => l.annColAmber,
  _ => '#${(v & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
};

/// Stitch "Annotate PDF & Markup" (design_reference/v2/annotate.png), round 9 (owner #1–6, #13, #17): the page canvas
/// first and as large as it gets (side page navigation, "n / N", full screen and the palm-rejection chip float on it;
/// the selected mark's floating bar too), the tool strip right under it, then a scrolling panel with the tool's colour /
/// stroke card, the multiply / auto-straighten / flatten switches and the annotation count with its filters. Undo / redo
/// and the page items are in the header; "Save" slides in with the first annotation. Focused editing of text boxes and
/// shapes keeps the full-screen layout.
extension _AnnotateLayout on _EditorWorkspaceState {
  static const _strokes = [1.0, 3.0, 6.0, 12.0];

  List<(CanvasTool, IconData, String)> _annotateTools(AppLocalizations l) => [
    (CanvasTool.highlight, Icons.border_color_outlined, l.annHighlight),
    (CanvasTool.underline, Icons.format_underlined_rounded, l.annUnderline),
    (CanvasTool.pen, Icons.edit_outlined, l.annPen),
    (CanvasTool.note, Icons.sticky_note_2_outlined, l.annNote),
    (CanvasTool.shape, Icons.category_outlined, l.annShapes),
    (CanvasTool.text, Icons.chat_bubble_outline_rounded, l.annCallout),
    (CanvasTool.erase, Icons.cleaning_services_outlined, l.annErase),
    (CanvasTool.strikeout, Icons.strikethrough_s_rounded, l.annStrike),
    (CanvasTool.highlighterPen, Icons.brush_outlined, l.annMarker),
    (CanvasTool.stamp, Icons.approval_outlined, l.annStamp),
    (CanvasTool.whiteout, Icons.format_color_reset_outlined, l.toolWhiteout),
  ];

  static bool _pastel(CanvasTool t) => t == CanvasTool.highlight || t == CanvasTool.highlighterPen;

  EditItem _recolored(EditItem it, int v) => switch (it) {
    final MarkupItem m => MarkupItem(id: m.id, page: m.page, kind: m.kind, viewRects: m.viewRects, pageRects: m.pageRects, color: v),
    final NoteItem n => NoteItem(id: n.id, page: n.page, at: n.at, text: n.text, color: v),
    final InkItem i => i.styled(color: v),
    final WhiteoutItem w => w.recolored(v),
    final ShapeItem s => s.copy(color: v),
    final TextItem t => t.copy(color: v),
    _ => it,
  };

  int? _colorOf(EditItem it) => switch (it) {
    MarkupItem(:final color) || NoteItem(:final color) || InkItem(:final color) || ShapeItem(:final color) || TextItem(:final color) => color,
    _ => null,
  };

  /// A sticky note attached to the selected highlight (Stitch: add_comment in the floating bar).
  Future<void> _noteOn(EditItem it) async {
    final text = await _askText(note: true);
    if (text == null || text.trim().isEmpty || !mounted) return;
    final note = NoteItem(page: it.page, at: it.bounds.topRight + const Offset(6, -6), text: text);
    _update(() {
      _history.add(note);
      _selected = null;
    });
  }

  Widget _annotateScaffold(BuildContext context, Document doc, String? password, PdfDocument pdf) {
    final l = context.l10n;
    final c = context.pc;
    final sel = _selectedItem;
    final onPage = [
      for (final i in _history.items)
        if (i.page == _page && i is! TextObjectEdit) i,
    ];
    final notes = onPage.whereType<NoteItem>().length;
    final tools = _annotateTools(l);
    final label = tools.firstWhere((t) => t.$1 == _tool, orElse: () => tools.first).$3;

    Widget card(Widget child, {EdgeInsets padding = const EdgeInsets.all(12)}) => Container(
      padding: padding,
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
      child: child,
    );

    Widget caps(String text, {Widget? trailing}) => Row(
      children: [
        Expanded(
          child: Text(text.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
        ),
        ?trailing,
      ],
    );

    Widget toggle(String title, String sub, bool value, ValueChanged<bool> onChanged, {Key? key}) => Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: PType.titleMd.copyWith(color: c.textPrimary)),
              Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
        const SizedBox(width: 12),
        StitchToggle(key: key, value: value, onChanged: onChanged, semanticLabel: title),
      ],
    );

    // The tool's (or the selected mark's) colours: the shared compact row ending with "More colours" (owner, round 9 #13).
    Widget colors(int current, ValueChanged<int> pick, {required bool pastel}) => colorSwatches(context, current, pick, palette: pastel ? _markupColors : _inkColors);

    String strokeName(double w) => switch (w) {
      1 => l.annWidthHair,
      3 => l.annWidthFine,
      6 => l.annWidthStd,
      12 => l.annWidthBold,
      _ => '',
    };

    Widget strokeCells(double current, ValueChanged<double> pick) => Row(
      children: [
        for (final (i, w) in _strokes.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              button: true,
              selected: current == w,
              label: '${w.round()} pt',
              excludeSemantics: true,
              onTap: () => pick(w),
              child: Material(
                color: current == w ? c.brandTint : c.surfaceContainer.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(PRadius.sm),
                child: InkWell(
                  onTap: () => pick(w),
                  borderRadius: BorderRadius.circular(PRadius.sm),
                  child: SizedBox(
                    height: 48,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 24,
                          height: w.clamp(2, 12) / 1.2,
                          decoration: BoxDecoration(color: current == w ? c.brandStrong : c.textPrimary, borderRadius: BorderRadius.circular(PRadius.pill)),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${w.round()}pt',
                          style: PType.labelSm.copyWith(color: current == w ? c.brandStrong : c.textSecondary, fontWeight: current == w ? FontWeight.w600 : FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );

    SliderThemeData sliderTheme() =>
        SliderTheme.of(context)
            .copyWith(trackHeight: 6, activeTrackColor: c.brandStrong, inactiveTrackColor: c.containerHigh, thumbColor: c.brandStrong, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9));

    Widget slider(String title, double value, double min, double max, ValueChanged<double> onChanged, {String? valueLabel}) => Row(
      children: [
        Text(title, style: PType.labelMd.copyWith(color: c.textSecondary)),
        Expanded(
          child: SliderTheme(
            data: sliderTheme(),
            child: Slider(value: value.clamp(min, max), min: min, max: max, onChanged: onChanged),
          ),
        ),
        if (valueLabel != null)
          Text(
            valueLabel,
            style: PType.labelSm.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
          ),
      ],
    );

    void setStyle(ToolStyle s) => _update(() => _style = s);

    // The tool's style card (Stitch "HIGHLIGHT COLOR" / "STROKE WIDTH"), or the selected ink / cover's own style.
    final Widget styleCard;
    if (sel is InkItem || sel is WhiteoutItem) {
      styleCard = card(
        _ItemStylePanel(item: sel!, history: _history, onChanged: () => _update(() {})),
        padding: const EdgeInsets.only(bottom: 8),
      );
    } else if (sel != null && (sel is MarkupItem || sel is NoteItem)) {
      // The selected mark / note's own colour (the quick colours of its floating bar moved here: one colour row).
      final col = _colorOf(sel)!;
      final name = switch (sel) {
        MarkupItem(kind: MarkupKind.highlight) => l.annHighlight,
        MarkupItem(kind: MarkupKind.underline) => l.annUnderline,
        MarkupItem() => l.annStrike,
        _ => l.annNote,
      };
      styleCard = card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            caps(
              l.annColorOf(name),
              trailing: Text(annotateColorName(l, col), style: PType.labelSm.copyWith(color: c.brandStrong)),
            ),
            colors(col, (v) => _update(() => _history.replace(_recolored(sel, v))), pastel: sel is MarkupItem && sel.kind == MarkupKind.highlight),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      );
    } else if (_tool == CanvasTool.erase) {
      styleCard = card(
        Row(
          children: [
            Icon(Icons.cleaning_services_outlined, color: c.brandStrong),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l.annEraseHint, style: PType.bodySm.copyWith(color: c.textSecondary)),
            ),
          ],
        ),
      );
    } else {
      final t = _tool;
      final shape = t == CanvasTool.shape;
      final closed = shape && const {ShapeKind.rect, ShapeKind.roundRect, ShapeKind.ellipse, ShapeKind.triangle}.contains(_style.shape);
      final stroke = shape || t == CanvasTool.pen || t == CanvasTool.highlighterPen;
      styleCard = card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (shape) ...[
              SizedBox(
                height: 40,
                child: PdfNovaScrollCue(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final k in ShapeKind.values)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: PdfNovaFilterChip(
                            label: shapeLabel(l, k),
                            icon: shapeIcon(k),
                            selected: _style.shape == k,
                            onTap: () => setStyle(_style.copyWith(shape: k)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (t == CanvasTool.whiteout) ...[
              caps(l.editCoverColor),
              coverSwatches(context, _style.cover, (v) => setStyle(_style.copyWith(cover: v))),
            ] else ...[
              caps(
                l.annColorOf(label),
                trailing: Text(annotateColorName(l, _style.color), style: PType.labelSm.copyWith(color: c.brandStrong)),
              ),
              colors(_style.color, (v) => setStyle(_style.copyWith(color: v)), pastel: _pastel(t)),
            ],
            if (closed) ...[const SizedBox(height: 4), caps(l.editFill), fillSwatches(context, _style.fill, (v) => setStyle(_style.copyWith(fill: v)))],
            if (stroke) ...[
              const SizedBox(height: 8),
              caps(
                l.annStrokeWidth,
                trailing: Text(
                  ['${_style.width.round()} pt', if (strokeName(_style.width.roundToDouble()) case final n when n.isNotEmpty) '($n)'].join(' '),
                  style: PType.labelSm.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 8),
              strokeCells(_style.width, (w) => setStyle(_style.copyWith(width: w))),
              slider(l.annWidth, _style.width, 1, 24, (v) => setStyle(_style.copyWith(width: v.roundToDouble()))),
            ],
            if (shape) slider(l.designOpacity, _style.opacity, .1, 1, (v) => setStyle(_style.copyWith(opacity: v)), valueLabel: '${(_style.opacity * 100).round()}%'),
            if (t == CanvasTool.text) slider(l.designFontSize, _style.fontSize, 6, 48, (v) => setStyle(_style.copyWith(fontSize: v.roundToDouble())), valueLabel: '${_style.fontSize.round()} pt'),
            if (t == CanvasTool.stamp) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final s in const ['APPROVED', 'REJECTED', 'DRAFT', 'CONFIDENTIAL', 'REVIEWED', 'PAID'])
                    PdfNovaFilterChip(
                      label: s,
                      selected: _style.stampText == s,
                      onTap: () => setStyle(_style.copyWith(stampText: s)),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 4),
            Text(_StylePanel._hint(l, t), style: PType.labelSm.copyWith(color: c.textTertiary)),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      );
    }

    // Floating bar on the page for a selected text mark: add a note to it (delete: the mark's X corner; its colour: the
    // card under the page).
    final floating = sel is! MarkupItem
        ? null
        : Container(
            key: const Key('mark-bar'),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(color: const Color(0xFF283044), borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.modal(c)),
            child: IconButton(
              tooltip: l.annAddNote,
              icon: const Icon(Icons.add_comment_outlined, size: 18, color: Color(0xFFEEF0FF)),
              onPressed: () => _noteOn(sel),
            ),
          );

    // Tool strip: a compact icon toolbar (owner, round 8 #12): only the tool in use is named, the others are 48 dp
    // icons named by their tooltip (long press) and screen-reader label; right under the page (owner, round 9 #2).
    final strip = Padding(
      padding: const EdgeInsets.fromLTRB(PSpace.sm, 4, PSpace.sm, 0),
      child: card(
        SizedBox(
          height: 48,
          child: PdfNovaScrollCue(
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final (t, icon, name) in tools)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 4),
                    child: Semantics(
                      button: true,
                      selected: t == _tool,
                      label: name,
                      excludeSemantics: true,
                      onTap: () => _setTool(t),
                      child: Tooltip(
                        message: name,
                        child: Material(
                          color: t == _tool ? c.brandStrong : Colors.transparent,
                          borderRadius: BorderRadius.circular(PRadius.sm),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(PRadius.sm),
                            onTap: () => _setTool(t),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 48),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: t == _tool ? 12 : 6),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Icon(icon, size: 20, color: t == _tool ? Colors.white : c.textSecondary),
                                        if (t == _tool && t != CanvasTool.erase && t != CanvasTool.whiteout)
                                          Positioned(
                                            top: -2,
                                            right: -4,
                                            child: Container(
                                              width: 7,
                                              height: 7,
                                              decoration: BoxDecoration(
                                                color: Color(_style.color),
                                                shape: BoxShape.circle,
                                                border: Border.all(color: Colors.white),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    if (t == _tool) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        name,
                                        maxLines: 1,
                                        style: PType.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        padding: const EdgeInsets.all(4),
      ),
    );

    return ToolScaffold(
      unsavedChanges: _dirty,
      // "Save" only once something is drawn (owner, round 9 #6): opening, picking a tool or a page is no change.
      dirty: _dirty,
      focusable: true,
      toolId: 'annotate',
      title: l.toolAnnotate,
      actions: [
        PdfNovaIconButton(icon: Icons.layers_outlined, tooltip: l.editPageItemsTip, onPressed: _showItems),
        PdfNovaIconButton(icon: Icons.undo_rounded, tooltip: l.commonUndo, onPressed: _history.canUndo ? () => _update(_history.undo) : null),
        PdfNovaIconButton(icon: Icons.redo_rounded, tooltip: l.commonRedo, onPressed: _history.canRedo ? () => _update(_history.redo) : null),
      ],
      actionLabel: _flatten ? l.annFlattenSave : l.annSave,
      actionIcon: _flatten ? Icons.layers_rounded : Icons.check_circle_outline_rounded,
      run: (progress) async {
        progress.indeterminate(l.processingSaving);
        var bytes = await applyEdits(doc.path, _history.items, password: password, multiplyMarkers: _multiply, inkAsContent: _flatten);
        if (_flatten) bytes = await flattenPdf(bytes);
        return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} annotated.pdf', sourceType: SourceType.edited, bytes: bytes)]);
      },
      body: Builder(
        builder: (context) {
          final full = DocumentFocus.activeOf(context); // below ToolScaffold: full-screen focus (owner, round 9 #24)
          return LayoutBuilder(
            builder: (context, box) => Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: full ? const EdgeInsets.all(4) : const EdgeInsets.fromLTRB(PSpace.sm, 4, PSpace.sm, 0),
                    child: DocumentCanvas(
                      key: const ValueKey('page-preview'),
                      page: _page,
                      count: pdf.pages.length,
                      onPage: (v) => _update(() {
                        _page = v;
                        _selected = null;
                      }),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Listener(
                              // Palm rejection turns on with the first stylus touch (owner, round 9 #17).
                              onPointerDown: (e) {
                                if (!_stylusSeen && (e.kind == PointerDeviceKind.stylus || e.kind == PointerDeviceKind.invertedStylus)) _update(() => _stylusSeen = true);
                              },
                              child: PageEditCanvas(
                                doc: pdf,
                                pageIndex: _page,
                                history: _history,
                                onChanged: () => _update(() {}),
                                tool: _tool,
                                style: _style,
                                selectedId: _selected,
                                onSelect: (id) => _update(() => _selected = id),
                                onRequestText: ({String? initial, bool note = false}) => _askText(initial: initial, note: note),
                                viewport: _viewport,
                                stylusOnly: _palmActive,
                                onTapSelected: (i) {
                                  if (i is TextItem) _editText(i);
                                },
                              ),
                            ),
                          ),
                          PositionedDirectional(top: 0, start: 0, child: _palmChip(context)),
                          if (floating != null) PositionedDirectional(bottom: 8, start: 56, end: 56, child: Center(child: floating)),
                          if (full) PositionedDirectional(start: 6, bottom: 6, child: _undoPill()),
                        ],
                      ),
                    ),
                  ),
                ),
                if (!full) ...[
                  strip,
                  // The settings scroll in their own share of the body; the page keeps the rest.
                  SizedBox(
                    height: box.maxHeight * .3,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(PSpace.sm, 8, PSpace.sm, 16),
                      children: [
                        if (sel != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(PRadius.card),
                            child: SelectionActions(
                              onDuplicate: sel is MarkupItem ? null : () => _update(() => _selected = _history.duplicate(sel.id).id),
                              onForward: () => _update(() => _history.reorder(sel.id, 1)),
                              onBackward: () => _update(() => _history.reorder(sel.id, -1)),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        styleCard,
                        const SizedBox(height: 8),
                        card(
                          Column(
                            children: [
                              toggle(l.annMultiply, l.annMultiplySub, _multiply, (v) => _update(() => _multiply = v)),
                              const SizedBox(height: 12),
                              toggle(l.annStraighten, l.annStraightenSub, _style.straighten, (v) => setStyle(_style.copyWith(straighten: v))),
                              const SizedBox(height: 12),
                              toggle(l.annFlattenOnSave, l.annFlattenOnSaveSub, _flatten, (v) => _update(() => _flatten = v), key: const Key('flattenToggle')),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Annotation count + filters
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            runSpacing: 8,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(l.annOnPage(onPage.length, _page + 1), style: PType.titleSm.copyWith(color: c.textPrimary)),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(color: c.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.sm)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    for (final (i, (name, n, where)) in [
                                      (l.annFilterAll, onPage.length, null),
                                      (l.annFilterNotes, notes, (EditItem e) => e is NoteItem),
                                      (l.annFilterMarks, onPage.length - notes, (EditItem e) => e is! NoteItem),
                                    ].indexed)
                                      InkWell(
                                        borderRadius: BorderRadius.circular(6),
                                        onTap: n == 0 ? null : () => _showItems(where: where),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                          decoration: i == 0 ? BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(6), boxShadow: PShadow.card(c)) : null,
                                          child: Text(
                                            '$name ($n)',
                                            style: PType.labelSm.copyWith(color: i == 0 ? c.brandStrong : c.textSecondary, fontWeight: i == 0 ? FontWeight.w600 : FontWeight.w500),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  /// Palm rejection is ON by default (owner, round 9 #17). So that a finger-only phone still draws, ON takes effect
  /// once a stylus has touched the page in this session: from then on fingers pan and zoom, only the pen draws.
  bool get _palmActive => _palm && _stylusSeen;

  /// The palm-rejection switch, floating in the page's top-left corner: a gently pulsing green dot while it is on.
  Widget _palmChip(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Semantics(
      button: true,
      toggled: _palm,
      label: l.annPalm,
      excludeSemantics: true,
      onTap: () => _update(() => _palm = !_palm),
      child: Tooltip(
        message: l.annPalmSub,
        child: GestureDetector(
          key: const Key('palmToggle'),
          behavior: HitTestBehavior.opaque,
          onTap: () => _update(() => _palm = !_palm),
          // A 32 dp chip in a 44 dp target.
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Container(
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(color: c.card.withValues(alpha: .9), borderRadius: BorderRadius.circular(PRadius.pill), border: Border.all(color: c.border), boxShadow: PShadow.raised(c)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PalmStatusDot(on: _palm),
                  const SizedBox(width: 6),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .3),
                    child: Text(
                      l.annPalm,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.labelSm.copyWith(color: c.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Palm rejection's status (owner, round 9 #17): green while on, scaling 1.0 → 1.08 → 1.0 in a slow, smooth 2.4 s
/// loop (no blinking); grey and still when off, and still when the system asks for reduced motion. Its own layer, so
/// the pulse repaints the dot only.
class PalmStatusDot extends StatefulWidget {
  const PalmStatusDot({super.key, required this.on});
  final bool on;

  static const green = Color(0xFF00A36C);

  @override
  State<PalmStatusDot> createState() => _PalmStatusDotState();
}

class _PalmStatusDotState extends State<PalmStatusDot> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  late final _scale = Tween(begin: 1.0, end: 1.08).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PalmStatusDot old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final run = widget.on && !MediaQuery.disableAnimationsOf(context);
    if (run && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true); // 1.2 s up, 1.2 s down
    } else if (!run && (_pulse.isAnimating || _pulse.value != 0)) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ScaleTransition(
      key: const Key('palm-dot'),
      scale: _scale,
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: widget.on ? PalmStatusDot.green : context.pc.textTertiary, shape: BoxShape.circle),
      ),
    ),
  );
}
