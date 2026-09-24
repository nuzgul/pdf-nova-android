import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../image_to_pdf/image_to_pdf_screen.dart';
import '../page_organizer/page_grid.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import 'edit_items.dart';
import 'page_edit_canvas.dart';

enum EditorMode { editor, annotate }

const _deleteMarker = '\u0000delete'; // sheet result for "Delete text" (can't collide with typed text)

const editorPalette = [0xFF171B26, 0xFF3525CD, 0xFFDC2626, 0xFF0E9F6E, 0xFF64748B, 0xFFF59E0B, 0xFFFDE047, 0xFFFFFFFF];

/// Stitch "Edit PDF (Add & Modify Text)" and the Annotation Studio share this workspace.
class EditorWorkspace extends ConsumerStatefulWidget {
  const EditorWorkspace({super.key, required this.docId, required this.mode, this.initialTool, this.pickImage = false});
  final String docId;
  final EditorMode mode;
  final CanvasTool? initialTool;
  final bool pickImage; // "Add image" tool entry
  @override
  ConsumerState<EditorWorkspace> createState() => _EditorWorkspaceState();
}

class _EditorWorkspaceState extends ConsumerState<EditorWorkspace> {
  final _history = EditHistory();
  late CanvasTool _tool = widget.initialTool ?? (widget.mode == EditorMode.editor ? CanvasTool.editText : CanvasTool.highlight);
  ToolStyle _style = const ToolStyle();
  int _page = 0;
  String? _selected;
  // Edit-existing-text state
  final _existing = <int, List<ExistingText>>{};
  bool _loadingExisting = false;

  @override
  void initState() {
    super.initState();
    if (widget.mode == EditorMode.annotate) _style = _style.copyWith(color: 0xFFFDE047);
    if (widget.pickImage) WidgetsBinding.instance.addPostFrameCallback((_) => _addImage());
  }

  void _setTool(CanvasTool t) {
    setState(() {
      _tool = t;
      _selected = null;
      _style = switch (t) {
        CanvasTool.highlight || CanvasTool.highlighterPen => _style.copyWith(color: 0xFFFDE047),
        CanvasTool.underline || CanvasTool.strikeout => _style.copyWith(color: 0xFFDC2626),
        CanvasTool.stamp => _style.copyWith(color: 0xFF0E9F6E),
        CanvasTool.shape when _style.color == 0xFFFDE047 => _style.copyWith(color: 0xFFDC2626),
        _ when _style.color == 0xFFFDE047 => _style.copyWith(color: 0xFF3525CD),
        _ => _style,
      };
    });
  }

  Future<void> _loadExisting(String path, String? password) async {
    if (_existing.containsKey(_page) || _loadingExisting) return;
    setState(() => _loadingExisting = true);
    final page = _page;
    try {
      final list = await readTextObjects(path, page, password: password);
      if (!mounted) return;
      setState(() => _existing[page] = [for (final o in list) ExistingText(o.index, o.text, o.viewRect, o.style)]);
    } catch (e) {
      _existing[page] = const []; // no retry loop; the info bar then offers "Add text"
      if (mounted) showPaperlySnack(context, failureMessage(context.l10n, e));
    } finally {
      if (mounted) setState(() => _loadingExisting = false);
    }
  }

  Future<String?> _askText({String? initial, bool note = false, String? title}) async {
    final l = context.l10n;
    final ctrl = TextEditingController(text: initial);
    return showPaperlySheet<String>(
      context,
      builder: (ctx) => PaperlySheetBody(
        icon: note ? Icons.sticky_note_2_outlined : Icons.text_fields_rounded,
        title: title ?? (note ? l.editNoteTitle : l.editAddTextTitle),
        child: TextField(
          controller: ctrl,
          autofocus: true,
          minLines: note ? 3 : 1,
          maxLines: 6,
          decoration: InputDecoration(hintText: note ? l.editNoteHint : l.editTextHint),
        ),
        primary: PaperlyPrimaryButton(label: l.commonDone, onPressed: () => Navigator.pop(ctx, ctrl.text)),
      ),
    );
  }

  TextObjectEdit _editOf(ExistingText t) =>
      _history.items.whereType<TextObjectEdit>().where((e) => e.page == _page && e.index == t.index).firstOrNull ??
      TextObjectEdit(page: _page, index: t.index, original: t.viewRect, originalText: t.text, style: t.style);

  Future<void> _editExisting(ExistingText t) async {
    final l = context.l10n;
    final cur = _editOf(t);
    final ctrl = TextEditingController(text: cur.text ?? t.text);
    final r = await showPaperlySheet<String>(
      context,
      builder: (ctx) => PaperlySheetBody(
        icon: Icons.edit_note_rounded,
        title: l.editExistingTitle,
        message: l.editExistingBody,
        child: TextField(controller: ctrl, autofocus: true, maxLines: 4),
        primary: PaperlyPrimaryButton(label: l.commonApply, onPressed: () => Navigator.pop(ctx, ctrl.text)),
        secondary: PaperlySecondaryButton(label: l.editDeleteText, icon: Icons.delete_outline_rounded, foreground: context.pc.error, onPressed: () => Navigator.pop(ctx, _deleteMarker)),
      ),
    );
    if (r == null) return;
    setState(() => _history.replace(r == _deleteMarker ? cur.copy(deleted: true) : cur.copy(text: () => r == t.text ? null : r, deleted: false)));
  }

  Future<void> _addImage() async {
    final paths = await pickImagesToWork(context, ref);
    if (paths.isEmpty || !mounted) return;
    final image = await decodeImageFromList(await File(paths.first).readAsBytes());
    final w = 180.0, h = w * image.height / image.width;
    image.dispose();
    if (!mounted) return;
    final item = ImageItem(page: _page, box: Rect.fromLTWH(60, 80, w, h), path: paths.first);
    setState(() {
      _history.add(item);
      _selected = item.id; // selected at once: drag to move, handles to resize/rotate
    });
  }

  bool get _dirty => _history.items.isNotEmpty;

  EditItem? get _selectedItem => _history.items.where((i) => i.id == _selected).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => PdfDocLoader(
        path: doc.path,
        password: password,
        builder: (context, pdf) {
          if (_tool == CanvasTool.editText) WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting(doc.path, password));
          return ToolScaffold(
            unsavedChanges: _dirty,
            toolId: widget.mode == EditorMode.editor ? 'edit_text' : 'annotate',
            title: widget.mode == EditorMode.editor ? l.toolEditText : l.toolAnnotate,
            subtitle: Text(
              '${doc.displayName} • ${l.commonPageOf(_page + 1, pdf.pages.length)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.bodySm.copyWith(color: c.textSecondary),
            ),
            actions: [
              PaperlyIconButton(icon: Icons.undo_rounded, tooltip: l.commonUndo, onPressed: _history.canUndo ? () => setState(_history.undo) : null),
              PaperlyIconButton(icon: Icons.redo_rounded, tooltip: l.commonRedo, onPressed: _history.canRedo ? () => setState(_history.redo) : null),
            ],
            actionLabel: l.editSave,
            actionIcon: Icons.check_circle_outline_rounded,
            canRun: _dirty,
            run: (progress) async {
              progress.indeterminate(l.processingSaving);
              final bytes = await applyEdits(doc.path, _history.items, password: password);
              final base = p.basenameWithoutExtension(doc.displayName);
              return ToolOutput([ToolResultFile(name: '$base ${widget.mode == EditorMode.editor ? 'edited' : 'annotated'}.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            body: Column(
              children: [
                _ToolTabs(mode: widget.mode, tool: _tool, onTool: _setTool, onImage: _addImage),
                if (_tool == CanvasTool.editText)
                  EditorInfoBar(icon: Icons.touch_app_outlined, text: _loadingExisting ? l.editLoadingText : ((_existing[_page]?.isEmpty ?? false) ? l.editNoTextObjects : l.editExistingHint)),
                if (_tool == CanvasTool.whiteout) EditorInfoBar(icon: Icons.warning_amber_rounded, text: l.editWhiteoutWarning, warning: true),
                // ponytail: page is fitted, no pinch-zoom (gesture arena would fight the drawing tools); add a zoom mode if users need it.
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(PSpace.md),
                    child: Center(
                      child: PageEditCanvas(
                        doc: pdf,
                        pageIndex: _page,
                        history: _history,
                        onChanged: () => setState(() {}),
                        tool: _tool,
                        style: _style,
                        selectedId: _selected,
                        onSelect: (id) => setState(() => _selected = id),
                        onRequestText: ({String? initial, bool note = false}) => _askText(initial: initial, note: note),
                        existingText: _existing[_page] ?? const [],
                        onTapExisting: _editExisting,
                      ),
                    ),
                  ),
                ),
                EditorPageBar(
                  page: _page,
                  count: pdf.pages.length,
                  onPage: (v) => setState(() {
                    _page = v;
                    _selected = null;
                  }),
                ),
                if (_selectedItem case final sel?) ...[
                  if (sel is TextItem)
                    _TypographyStudio(
                      item: sel,
                      onChange: (t) => setState(() => _history.replace(t)),
                      onEdit: () async {
                        final text = await _askText(initial: sel.text);
                        if (text != null && text.trim().isNotEmpty) setState(() => _history.replace(sel.copy(text: text)));
                      },
                    )
                  else if (sel is ShapeItem || sel is InkItem)
                    _ItemStylePanel(item: sel, history: _history, onChanged: () => setState(() {})),
                  SelectionActions(
                    onDuplicate: sel is MarkupItem ? null : () => setState(() => _selected = _history.duplicate(sel.id).id),
                    onForward: () => setState(() => _history.reorder(sel.id, 1)),
                    onBackward: () => setState(() => _history.reorder(sel.id, -1)),
                    onRotate: sel is ImageItem ? () => setState(() => _history.replace(sel.rotated())) : null,
                    onDelete: () => setState(() {
                      _history.remove(sel.id);
                      _selected = null;
                    }),
                  ),
                ] else if (_tool != CanvasTool.editText && _tool != CanvasTool.select)
                  _StylePanel(tool: _tool, style: _style, onChange: (s) => setState(() => _style = s)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class EditorInfoBar extends StatelessWidget {
  const EditorInfoBar({super.key, required this.icon, required this.text, this.warning = false});
  final IconData icon;
  final String text;
  final bool warning;
  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      margin: const EdgeInsets.fromLTRB(PSpace.md, 4, PSpace.md, 0),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: warning ? c.warningTint : c.aiTint, borderRadius: BorderRadius.circular(PRadius.pill)),
      child: Row(
        children: [
          Icon(icon, size: 16, color: warning ? c.warningOn : c.brand),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: PType.labelMd.copyWith(color: warning ? c.warningOn : c.brand, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolTabs extends StatelessWidget {
  const _ToolTabs({required this.mode, required this.tool, required this.onTool, required this.onImage});
  final EditorMode mode;
  final CanvasTool tool;
  final ValueChanged<CanvasTool> onTool;
  final VoidCallback onImage;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final tabs = <(CanvasTool?, IconData, String)>[
      if (mode == EditorMode.editor) ...[
        (CanvasTool.editText, Icons.edit_note_rounded, l.editTabEditText),
        (CanvasTool.text, Icons.add_box_outlined, l.editTabAddText),
        (null, Icons.add_photo_alternate_outlined, l.editTabImage),
        (CanvasTool.whiteout, Icons.format_color_reset_outlined, l.editTabErase),
        (CanvasTool.shape, Icons.category_outlined, l.editTabShape),
      ] else ...[
        (CanvasTool.highlight, Icons.border_color_outlined, l.annHighlight),
        (CanvasTool.underline, Icons.format_underlined_rounded, l.annUnderline),
        (CanvasTool.strikeout, Icons.strikethrough_s_rounded, l.annStrike),
        (CanvasTool.pen, Icons.edit_outlined, l.annPen),
        (CanvasTool.highlighterPen, Icons.brush_outlined, l.annMarker),
        (CanvasTool.note, Icons.sticky_note_2_outlined, l.annNote),
        (CanvasTool.text, Icons.text_fields_rounded, l.annTextBox),
        (CanvasTool.shape, Icons.category_outlined, l.editTabShape),
        (CanvasTool.stamp, Icons.approval_outlined, l.annStamp),
        (CanvasTool.whiteout, Icons.format_color_reset_outlined, l.toolWhiteout),
      ],
    ];
    return Container(
      height: 62,
      margin: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, 0),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(5),
        children: [
          for (final (t, icon, label) in tabs)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Semantics(
                selected: t == tool,
                button: true,
                label: label,
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(PRadius.input),
                  onTap: () => t == null ? onImage() : onTool(t),
                  child: AnimatedContainer(
                    duration: PMotion.fast,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(color: t == tool ? c.card : Colors.transparent, borderRadius: BorderRadius.circular(PRadius.input), boxShadow: t == tool ? PShadow.card(c) : null),
                    child: Row(
                      children: [
                        Icon(icon, size: 20, color: t == tool ? c.brand : c.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: PType.labelLg.copyWith(color: t == tool ? c.brand : c.textSecondary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class EditorPageBar extends StatelessWidget {
  const EditorPageBar({super.key, required this.page, required this.count, required this.onPage});
  final int page;
  final int count;
  final ValueChanged<int> onPage;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        PaperlyIconButton(icon: Icons.chevron_left_rounded, tooltip: l.editPrevPage, onPressed: page > 0 ? () => onPage(page - 1) : null),
        Text(l.commonPageOf(page + 1, count), style: PType.labelLg.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
        PaperlyIconButton(icon: Icons.chevron_right_rounded, tooltip: l.editNextPage, onPressed: page < count - 1 ? () => onPage(page + 1) : null),
      ],
    );
  }
}

Widget colorSwatches(BuildContext context, int selected, ValueChanged<int> onPick) {
  final c = context.pc;
  return SizedBox(
    height: 48,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final col in editorPalette)
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Semantics(
              button: true,
              selected: col == selected,
              label: '#${(col & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
              child: GestureDetector(
                onTap: () => onPick(col),
                child: AnimatedContainer(
                  duration: PMotion.fast,
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Color(col),
                    shape: BoxShape.circle,
                    border: Border.all(color: col == selected ? c.brand : c.divider, width: col == selected ? 3 : 1),
                  ),
                  child: col == selected ? Icon(Icons.check_rounded, color: col == 0xFFFFFFFF || col == 0xFFFDE047 ? Colors.black : Colors.white) : null,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

String shapeLabel(AppLocalizations l, ShapeKind k) => switch (k) {
  ShapeKind.rect => l.annRect,
  ShapeKind.roundRect => l.shapeRoundRect,
  ShapeKind.ellipse => l.annCircle,
  ShapeKind.triangle => l.shapeTriangle,
  ShapeKind.line => l.annLine,
  ShapeKind.arrow => l.annArrow,
  ShapeKind.check => l.shapeCheck,
  ShapeKind.cross => l.shapeCross,
};

IconData shapeIcon(ShapeKind k) => switch (k) {
  ShapeKind.rect => Icons.crop_square_rounded,
  ShapeKind.roundRect => Icons.rounded_corner_rounded,
  ShapeKind.ellipse => Icons.circle_outlined,
  ShapeKind.triangle => Icons.change_history_rounded,
  ShapeKind.line => Icons.horizontal_rule_rounded,
  ShapeKind.arrow => Icons.arrow_right_alt_rounded,
  ShapeKind.check => Icons.check_rounded,
  ShapeKind.cross => Icons.close_rounded,
};

/// "No fill" + palette, for closed shapes.
Widget fillSwatches(BuildContext context, int selected, ValueChanged<int> onPick) {
  final c = context.pc;
  final l = context.l10n;
  return Row(
    children: [
      Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Semantics(
          button: true,
          selected: selected == 0,
          label: l.editNoFill,
          child: GestureDetector(
            onTap: () => onPick(0),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.card,
                shape: BoxShape.circle,
                border: Border.all(color: selected == 0 ? c.brand : c.divider, width: selected == 0 ? 3 : 1),
              ),
              child: Icon(Icons.format_color_reset_outlined, size: 20, color: c.textSecondary),
            ),
          ),
        ),
      ),
      Expanded(child: colorSwatches(context, selected, onPick)),
    ],
  );
}

class _StylePanel extends StatelessWidget {
  const _StylePanel({required this.tool, required this.style, required this.onChange});
  final CanvasTool tool;
  final ToolStyle style;
  final ValueChanged<ToolStyle> onChange;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final shape = tool == CanvasTool.shape;
    final closed = shape && const {ShapeKind.rect, ShapeKind.roundRect, ShapeKind.ellipse, ShapeKind.triangle}.contains(style.shape);
    final stroke = shape || tool == CanvasTool.pen || tool == CanvasTool.highlighterPen;
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .34),
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (shape)
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final k in ShapeKind.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: PaperlyFilterChip(
                          label: shapeLabel(l, k),
                          icon: shapeIcon(k),
                          selected: style.shape == k,
                          onTap: () => onChange(style.copyWith(shape: k)),
                        ),
                      ),
                  ],
                ),
              ),
            if (shape) Text(l.editStroke, style: PType.labelMd.copyWith(color: c.textSecondary)),
            if (tool != CanvasTool.whiteout) colorSwatches(context, style.color, (v) => onChange(style.copyWith(color: v))),
            if (closed) ...[Text(l.editFill, style: PType.labelMd.copyWith(color: c.textSecondary)), fillSwatches(context, style.fill, (v) => onChange(style.copyWith(fill: v)))],
            if (stroke)
              Row(
                children: [
                  Text(l.annWidth, style: PType.labelMd),
                  Expanded(
                    child: Slider(
                      value: style.width.clamp(1, 24),
                      min: 1,
                      max: 24,
                      onChanged: (v) => onChange(style.copyWith(width: v)),
                    ),
                  ),
                ],
              ),
            if (shape)
              Row(
                children: [
                  Text(l.designOpacity, style: PType.labelMd),
                  Expanded(
                    child: Slider(
                      value: style.opacity,
                      min: .1,
                      max: 1,
                      onChanged: (v) => onChange(style.copyWith(opacity: v)),
                    ),
                  ),
                ],
              ),
            if (tool == CanvasTool.text)
              Row(
                children: [
                  Text(l.designFontSize, style: PType.labelMd),
                  Expanded(
                    child: Slider(
                      value: style.fontSize,
                      min: 6,
                      max: 48,
                      divisions: 42,
                      label: '${style.fontSize.round()} pt',
                      onChanged: (v) => onChange(style.copyWith(fontSize: v)),
                    ),
                  ),
                ],
              ),
            if (tool == CanvasTool.stamp)
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final s in const ['APPROVED', 'REJECTED', 'DRAFT', 'CONFIDENTIAL', 'REVIEWED', 'PAID'])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: PaperlyFilterChip(
                          label: s,
                          selected: style.stampText == s,
                          onTap: () => onChange(style.copyWith(stampText: s)),
                        ),
                      ),
                  ],
                ),
              ),
            Text(_hint(l, tool), style: PType.labelMd.copyWith(color: c.textTertiary)),
            const SizedBox(height: PSpace.sm),
          ],
        ),
      ),
    );
  }

  static String _hint(AppLocalizations l, CanvasTool t) => switch (t) {
    CanvasTool.highlight || CanvasTool.underline || CanvasTool.strikeout => l.annHintMarkup,
    CanvasTool.pen || CanvasTool.highlighterPen => l.annHintDraw,
    CanvasTool.text || CanvasTool.note || CanvasTool.stamp => l.annHintTap,
    CanvasTool.whiteout => l.annHintWhiteout,
    _ => l.annHintShape,
  };
}

/// Style of the selected shape or ink. Each slider drag is one undo step.
class _ItemStylePanel extends StatelessWidget {
  const _ItemStylePanel({required this.item, required this.history, required this.onChanged});
  final EditItem item;
  final EditHistory history;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final it = item;
    void set(EditItem next) {
      history.replace(next);
      onChanged();
    }

    Widget slider(String label, double value, double min, double max, EditItem Function(double) f) => Row(
      children: [
        Text(label, style: PType.labelMd),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChangeStart: (_) => history.beginGesture(),
            onChanged: (v) {
              history.liveReplace(f(v));
              onChanged();
            },
            onChangeEnd: (_) {
              history.endGesture();
              onChanged();
            },
          ),
        ),
      ],
    );

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .3),
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (it is ShapeItem) ...[
              Text(l.editStroke, style: PType.labelMd.copyWith(color: c.textSecondary)),
              colorSwatches(context, it.color, (v) => set(it.copy(color: v))),
              if (it.isClosed) ...[Text(l.editFill, style: PType.labelMd.copyWith(color: c.textSecondary)), fillSwatches(context, it.fill, (v) => set(it.copy(fill: v)))],
              slider(l.annWidth, it.width, 1, 24, (v) => it.copy(width: v)),
              slider(l.designOpacity, it.opacity, .1, 1, (v) => it.copy(opacity: v)),
            ],
            if (it is InkItem) ...[colorSwatches(context, it.color, (v) => set(it.styled(color: v))), slider(l.annWidth, it.width, 1, 24, (v) => it.styled(width: v))],
          ],
        ),
      ),
    );
  }
}

/// Contextual actions for the selected object (editor, annotate, sign).
class SelectionActions extends StatelessWidget {
  const SelectionActions({super.key, required this.onDelete, this.onDuplicate, this.onForward, this.onBackward, this.onRotate});
  final VoidCallback onDelete;
  final VoidCallback? onDuplicate, onForward, onBackward, onRotate;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: PSpace.sm, vertical: 4),
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(
                l.editSelectionHint,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: PType.labelMd.copyWith(color: c.textSecondary),
              ),
            ),
          ),
          if (onRotate != null) PaperlyIconButton(icon: Icons.rotate_90_degrees_cw_outlined, tooltip: l.organizeRotateRight, onPressed: onRotate),
          if (onDuplicate != null) PaperlyIconButton(icon: Icons.copy_rounded, tooltip: l.organizeDuplicate, onPressed: onDuplicate),
          if (onForward != null) PaperlyIconButton(icon: Icons.flip_to_front_rounded, tooltip: l.editBringForward, onPressed: onForward),
          if (onBackward != null) PaperlyIconButton(icon: Icons.flip_to_back_rounded, tooltip: l.editSendBackward, onPressed: onBackward),
          PaperlyIconButton(icon: Icons.delete_outline_rounded, tooltip: l.commonDelete, color: c.error, onPressed: onDelete),
        ],
      ),
    );
  }
}

/// Stitch "Typography Studio" for the selected text box.
class _TypographyStudio extends StatelessWidget {
  const _TypographyStudio({required this.item, required this.onChange, required this.onEdit});
  final TextItem item;
  final ValueChanged<TextItem> onChange;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    Widget toggle(IconData icon, String tip, bool on, VoidCallback f) => Semantics(
      selected: on,
      child: PaperlyIconButton(icon: icon, tooltip: tip, tinted: on, color: on ? c.brand : c.textSecondary, onPressed: f),
    );
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .3),
      decoration: BoxDecoration(
        color: c.card,
        boxShadow: PShadow.modal(c),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(PRadius.sheet)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.md, PSpace.md, PSpace.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                PaperlyIconTile(icon: Icons.text_fields_rounded, size: 36, color: c.brand),
                const SizedBox(width: 10),
                Expanded(child: Text(l.editTypography, style: PType.titleMd)),
                TextButton.icon(onPressed: onEdit, icon: const Icon(Icons.edit_outlined, size: 18), label: Text(l.editEditText)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final (f, label) in [(FontKind.sans, 'Inter'), (FontKind.serif, 'Serif'), (FontKind.mono, 'Mono')])
                        PaperlyFilterChip(
                          label: label,
                          selected: item.font == f,
                          onTap: () => onChange(item.copy(font: f)),
                        ),
                    ],
                  ),
                ),
                PaperlyIconButton(
                  icon: Icons.remove_rounded,
                  tooltip: l.editSmaller,
                  tinted: true,
                  onPressed: item.size > 6 ? () => onChange(item.copy(size: item.size - 1)) : null,
                ),
                SizedBox(
                  width: 44,
                  child: Text('${item.size.round()}\npt', textAlign: TextAlign.center, style: PType.labelLg),
                ),
                PaperlyIconButton(
                  icon: Icons.add_rounded,
                  tooltip: l.editLarger,
                  tinted: true,
                  onPressed: item.size < 96 ? () => onChange(item.copy(size: item.size + 1)) : null,
                ),
              ],
            ),
            Row(
              children: [
                toggle(Icons.format_bold_rounded, l.editBold, item.bold, () => onChange(item.copy(bold: !item.bold))),
                toggle(Icons.format_italic_rounded, l.editItalic, item.italic, () => onChange(item.copy(italic: !item.italic))),
                toggle(Icons.format_underlined_rounded, l.annUnderline, item.underline, () => onChange(item.copy(underline: !item.underline))),
                toggle(Icons.strikethrough_s_rounded, l.annStrike, item.strike, () => onChange(item.copy(strike: !item.strike))),
                const Spacer(),
                toggle(Icons.format_align_left_rounded, l.alignLeft, item.align == TextAlignKind.left, () => onChange(item.copy(align: TextAlignKind.left))),
                toggle(Icons.format_align_center_rounded, l.alignCenter, item.align == TextAlignKind.center, () => onChange(item.copy(align: TextAlignKind.center))),
                toggle(Icons.format_align_right_rounded, l.alignRight, item.align == TextAlignKind.right, () => onChange(item.copy(align: TextAlignKind.right))),
              ],
            ),
            colorSwatches(context, item.color, (v) => onChange(item.copy(color: v))),
          ],
        ),
      ),
    );
  }
}
