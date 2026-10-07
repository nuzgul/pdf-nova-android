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

/// Stitch "Annotate PDF & Markup" (design_reference/v2/annotate.png): document bar (undo / redo, palm rejection),
/// the page with a floating bar for the selected mark, the tool strip, the tool's colour / stroke card, the
/// multiply / auto-straighten / flatten switches, the annotation count with its filters, then "Flatten & save",
/// "Share marked PDF" and the page grid. Focused editing of text boxes and shapes keeps the full-screen layout.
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

  Future<void> _customColor(int current, ValueChanged<int> onPick) async {
    final l = context.l10n;
    final v = await showPdfNovaSheet<int>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.colorize_outlined,
        title: l.designColor,
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final col in {..._markupColors, ...editorPalette})
              Semantics(
                button: true,
                selected: col == current,
                label: annotateColorName(l, col),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.pop(ctx, col),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Color(col),
                      shape: BoxShape.circle,
                      border: Border.all(color: col == current ? ctx.pc.brandStrong : ctx.pc.border, width: col == current ? 3 : 1),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (v != null && mounted) onPick(v);
  }

  Widget _annotateScaffold(BuildContext context, Document doc, String? password, PdfDocument pdf) {
    final l = context.l10n;
    final c = context.pc;
    final page = pdf.pages[_page];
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

    // Colour circles of the active tool (or the selected mark) + the custom picker.
    Widget colors(int current, ValueChanged<int> pick, {required bool pastel}) {
      final palette = pastel ? _markupColors : _inkColors;
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final col in palette)
            Semantics(
              button: true,
              selected: col == current,
              label: annotateColorName(l, col),
              excludeSemantics: true,
              onTap: () => pick(col),
              child: InkResponse(
                onTap: () => pick(col),
                radius: 24,
                child: SizedBox.square(
                  dimension: 44,
                  child: Center(
                    child: AnimatedContainer(
                      duration: PMotion.fast,
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Color(col),
                        shape: BoxShape.circle,
                        boxShadow: PShadow.card(c),
                        border: col == current ? Border.all(color: c.brandStrong, width: 2.5) : null,
                      ),
                      child: col == current ? Icon(Icons.check_rounded, size: 18, color: Color(col).computeLuminance() < .4 ? Colors.white : const Color(0xFF1E293B)) : null,
                    ),
                  ),
                ),
              ),
            ),
          Semantics(
            button: true,
            selected: !palette.contains(current),
            label: l.annCustomColor,
            excludeSemantics: true,
            onTap: () => _customColor(current, pick),
            child: InkResponse(
              onTap: () => _customColor(current, pick),
              radius: 24,
              child: SizedBox.square(
                dimension: 44,
                child: Center(
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: palette.contains(current) ? c.surfaceContainer : Color(current),
                      shape: BoxShape.circle,
                      border: palette.contains(current) ? null : Border.all(color: c.brandStrong, width: 2.5),
                    ),
                    child: Icon(Icons.colorize_outlined, size: 18, color: palette.contains(current) || Color(current).computeLuminance() > .4 ? c.textPrimary : Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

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
    } else if (sel case final MarkupItem m) {
      styleCard = card(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            caps(
              l.annColorOf(label),
              trailing: Text(annotateColorName(l, m.color), style: PType.labelSm.copyWith(color: c.brandStrong)),
            ),
            const SizedBox(height: 8),
            colors(m.color, (v) => _update(() => _history.replace(_recolored(m, v))), pastel: m.kind == MarkupKind.highlight),
          ],
        ),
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
              const SizedBox(height: 8),
              coverSwatches(context, _style.cover, (v) => setStyle(_style.copyWith(cover: v))),
            ] else ...[
              caps(
                l.annColorOf(label),
                trailing: Text(annotateColorName(l, _style.color), style: PType.labelSm.copyWith(color: c.brandStrong)),
              ),
              const SizedBox(height: 8),
              colors(_style.color, (v) => setStyle(_style.copyWith(color: v)), pastel: _pastel(t)),
            ],
            if (closed) ...[const SizedBox(height: 12), caps(l.editFill), const SizedBox(height: 8), fillSwatches(context, _style.fill, (v) => setStyle(_style.copyWith(fill: v)))],
            if (stroke) ...[
              const SizedBox(height: 16),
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
            const SizedBox(height: 8),
            Text(_StylePanel._hint(l, t), style: PType.labelSm.copyWith(color: c.textTertiary)),
          ],
        ),
      );
    }

    // Floating bar over the page for the selected mark: quick colours · note (delete: the mark's X corner).
    final quick = sel == null ? null : _colorOf(sel);
    final floating = sel == null
        ? null
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(color: const Color(0xFF283044), borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.modal(c)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (quick != null) ...[
                  for (final col in (sel is MarkupItem && sel.kind == MarkupKind.highlight) || (sel is InkItem && sel.highlighter) ? _markupColors.take(3) : _inkColors.take(3))
                    Semantics(
                      button: true,
                      selected: quick == col,
                      label: annotateColorName(l, col),
                      excludeSemantics: true,
                      onTap: () => _update(() => _history.replace(_recolored(sel, col))),
                      child: InkResponse(
                        onTap: () => _update(() => _history.replace(_recolored(sel, col))),
                        radius: 18,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Container(
                            width: 18,
                            height: 18,
                            decoration: BoxDecoration(
                              color: Color(col),
                              shape: BoxShape.circle,
                              border: Border.all(color: quick == col ? Colors.white : Colors.transparent, width: 2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Container(width: 1, height: 16, margin: const EdgeInsets.symmetric(horizontal: 4), color: const Color(0xFF777587)),
                ],
                if (sel is MarkupItem)
                  IconButton(
                    tooltip: l.annAddNote,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.add_comment_outlined, size: 18, color: Color(0xFFEEF0FF)),
                    onPressed: () => _noteOn(sel),
                  ),
              ],
            ),
          );

    return ToolScaffold(
      unsavedChanges: _dirty,
      toolId: 'annotate',
      title: l.toolAnnotate,
      actions: [PdfNovaIconButton(icon: Icons.layers_outlined, tooltip: l.editPageItemsTip, onPressed: _showItems)],
      actionLabel: _flatten ? l.annFlattenSave : l.annSave,
      actionIcon: _flatten ? Icons.layers_rounded : Icons.check_circle_outline_rounded,
      canRun: _dirty,
      // Pages next to Save; sharing is offered right after a successful save (no permanent Share button).
      bottomLeading: Tooltip(
        message: l.viewerPages,
        child: Material(
          color: c.card,
          borderRadius: BorderRadius.circular(PRadius.button),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.button),
            onTap: () async {
              final v = await pickPageSheet(context, pdf, _page);
              if (v != null && mounted) {
                _update(() {
                  _page = v;
                  _selected = null;
                });
              }
            },
            child: SizedBox.square(
              dimension: 48,
              child: Icon(Icons.grid_view_rounded, color: c.textPrimary, semanticLabel: l.viewerPages),
            ),
          ),
        ),
      ),
      run: (progress) async {
        progress.indeterminate(l.processingSaving);
        var bytes = await applyEdits(doc.path, _history.items, password: password, multiplyMarkers: _multiply, inkAsContent: _flatten);
        if (_flatten) bytes = await flattenPdf(bytes);
        return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} annotated.pdf', sourceType: SourceType.edited, bytes: bytes)]);
      },
      body: ListView(
        physics: _canvasTouch ? const NeverScrollableScrollPhysics() : null,
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // Document bar
          Container(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, 8, 12, 8),
            decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .5), boxShadow: PShadow.card(c)),
            child: Row(
              children: [
                Icon(Icons.description_outlined, size: 20, color: c.brandStrong),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PType.titleSm.copyWith(color: c.textPrimary),
                      ),
                      Text(l.commonPageOf(_page + 1, pdf.pages.length), maxLines: 1, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                IconButton(tooltip: l.commonUndo, icon: const Icon(Icons.undo_rounded, size: 20), onPressed: _history.canUndo ? () => _update(_history.undo) : null),
                IconButton(tooltip: l.commonRedo, icon: const Icon(Icons.redo_rounded, size: 20), onPressed: _history.canRedo ? () => _update(_history.redo) : null),
                Semantics(
                  button: true,
                  toggled: _palm,
                  child: Tooltip(
                    message: l.annPalmSub,
                    child: InkWell(
                      key: const Key('palmToggle'),
                      borderRadius: BorderRadius.circular(PRadius.pill),
                      onTap: () => _update(() => _palm = !_palm),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 32),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(color: c.containerHigh, borderRadius: BorderRadius.circular(PRadius.pill)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(color: _palm ? const Color(0xFF00A36C) : c.textTertiary, shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 4),
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .28),
                              child: Text(
                                l.annPalm,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.labelSm.copyWith(color: c.textSecondary, fontWeight: FontWeight.w500),
                              ),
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
          const SizedBox(height: 12),
          // The page
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.md(c)),
              child: Column(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: math.min(620, MediaQuery.sizeOf(context).height * .66)),
                    child: AspectRatio(
                      aspectRatio: page.width / page.height,
                      child: Listener(
                        onPointerDown: (_) => _update(() => _canvasTouch = true),
                        onPointerUp: (_) => _update(() => _canvasTouch = false),
                        onPointerCancel: (_) => _update(() => _canvasTouch = false),
                        child: Stack(
                          children: [
                            Positioned.fill(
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
                                stylusOnly: _palm,
                                onTapSelected: (i) {
                                  if (i is TextItem) _editText(i);
                                },
                              ),
                            ),
                            if (floating != null) PositionedDirectional(top: 6, start: 6, end: 6, child: Center(child: floating)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      PdfNovaIconButton(
                        icon: Icons.chevron_left_rounded,
                        tooltip: l.editPrevPage,
                        onPressed: _page > 0
                            ? () => _update(() {
                                _page--;
                                _selected = null;
                              })
                            : null,
                      ),
                      PdfNovaIconButton(
                        icon: Icons.chevron_right_rounded,
                        tooltip: l.editNextPage,
                        onPressed: _page < pdf.pages.length - 1
                            ? () => _update(() {
                                _page++;
                                _selected = null;
                              })
                            : null,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: c.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.pill)),
                        child: Text(
                          l.commonPageN(_page + 1),
                          style: PType.labelSm.copyWith(color: c.textSecondary, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (sel != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, 8, PSpace.margin, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(PRadius.card),
                child: SelectionActions(
                  onDuplicate: sel is MarkupItem ? null : () => _update(() => _selected = _history.duplicate(sel.id).id),
                  onForward: () => _update(() => _history.reorder(sel.id, 1)),
                  onBackward: () => _update(() => _history.reorder(sel.id, -1)),
                ),
              ),
            ),
          const SizedBox(height: 12),
          // Tool strip: a compact icon toolbar (owner, round 8 #12): only the tool in use is named, the others are 48 dp
          // icons named by their tooltip (long press) and screen-reader label; 48 dp tall (was 56 with labels).
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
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
              padding: const EdgeInsets.all(6),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
            child: styleCard,
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
            child: card(
              Column(
                children: [
                  toggle(l.annMultiply, l.annMultiplySub, _multiply, (v) => _update(() => _multiply = v)),
                  const SizedBox(height: 16),
                  toggle(l.annStraighten, l.annStraightenSub, _style.straighten, (v) => setStyle(_style.copyWith(straighten: v))),
                  const SizedBox(height: 16),
                  toggle(l.annFlattenOnSave, l.annFlattenOnSaveSub, _flatten, (v) => _update(() => _flatten = v), key: const Key('flattenToggle')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Annotation count + filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
            child: Container(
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
          ),
        ],
      ),
    );
  }
}
