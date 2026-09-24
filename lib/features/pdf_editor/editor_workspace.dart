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
  final _existingEdits = <int, Map<int, ({Offset delta, String? text, bool deleted})>>{};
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
      setState(() => _existing[page] = [for (final o in list) ExistingText(o.index, o.text, o.viewRect, o.fontSize)]);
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
        child: TextField(controller: ctrl, autofocus: true, minLines: note ? 3 : 1, maxLines: 6, decoration: InputDecoration(hintText: note ? l.editNoteHint : l.editTextHint)),
        primary: PaperlyPrimaryButton(label: l.commonDone, onPressed: () => Navigator.pop(ctx, ctrl.text)),
      ),
    );
  }

  Future<void> _editExisting(ExistingText t) async {
    final l = context.l10n;
    final cur = _existingEdits[_page]?[t.index];
    final ctrl = TextEditingController(text: cur?.text ?? t.text);
    final r = await showPaperlySheet<String>(
      context,
      builder: (ctx) => PaperlySheetBody(
        icon: Icons.edit_note_rounded,
        title: l.editExistingTitle,
        message: l.editExistingBody,
        child: TextField(controller: ctrl, autofocus: true, maxLines: 4),
        primary: PaperlyPrimaryButton(label: l.commonApply, onPressed: () => Navigator.pop(ctx, ctrl.text)),
        secondary: PaperlySecondaryButton(label: l.editDeleteText, icon: Icons.delete_outline_rounded, foreground: context.pc.error, onPressed: () => Navigator.pop(ctx, '\u0000delete')),
      ),
    );
    if (r == null) return;
    setState(() {
      final m = _existingEdits.putIfAbsent(_page, () => {});
      final prev = m[t.index];
      m[t.index] = r == '\u0000delete'
          ? (delta: prev?.delta ?? Offset.zero, text: prev?.text, deleted: true)
          : (delta: prev?.delta ?? Offset.zero, text: r == t.text ? null : r, deleted: false);
    });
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
      _selected = item.id;
      _tool = CanvasTool.select;
    });
  }

  List<ObjectEdit> get _objectEdits => [
        for (final pe in _existingEdits.entries)
          for (final e in pe.value.entries) ObjectEdit(page: pe.key, index: e.key, newText: e.value.text, delta: e.value.delta, delete: e.value.deleted),
      ];

  bool get _dirty => _history.items.isNotEmpty || _objectEdits.isNotEmpty;

  TextItem? get _selectedText => _history.items.where((i) => i.id == _selected).whereType<TextItem>().firstOrNull;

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
          final pageItems = _history.items.where((i) => i.page == _page).toList();
          return ToolScaffold(
              unsavedChanges: _dirty,
              toolId: widget.mode == EditorMode.editor ? 'edit_text' : 'annotate',
              title: widget.mode == EditorMode.editor ? l.toolEditText : l.toolAnnotate,
              subtitle: Text('${doc.displayName} • ${l.commonPageOf(_page + 1, pdf.pages.length)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: PType.bodySm.copyWith(color: c.textSecondary)),
              actions: [
                PaperlyIconButton(icon: Icons.undo_rounded, tooltip: l.commonUndo, onPressed: _history.canUndo ? () => setState(_history.undo) : null),
                PaperlyIconButton(icon: Icons.redo_rounded, tooltip: l.commonRedo, onPressed: _history.canRedo ? () => setState(_history.redo) : null),
              ],
              actionLabel: l.editSave,
              actionIcon: Icons.check_circle_outline_rounded,
              canRun: _dirty,
              run: (progress) async {
                progress.indeterminate(l.processingSaving);
                final bytes = await applyEdits(doc.path, _history.items, objectEdits: _objectEdits, password: password);
                final base = p.basenameWithoutExtension(doc.displayName);
                return ToolOutput([ToolResultFile(name: '$base ${widget.mode == EditorMode.editor ? 'edited' : 'annotated'}.pdf', sourceType: SourceType.edited, bytes: bytes)]);
              },
              body: Column(children: [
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
                        items: pageItems,
                        tool: _tool,
                        style: _style,
                        selectedId: _selected,
                        onAdd: (i) => setState(() => _history.add(i)),
                        onUpdate: (i) => setState(() => _history.replace(i)),
                        onSelect: (id) => setState(() => _selected = id),
                        onRequestText: ({String? initial, bool note = false}) => _askText(initial: initial, note: note),
                        existingText: _existing[_page] ?? const [],
                        existingEdits: _existingEdits[_page] ?? const {},
                        onTapExisting: _editExisting,
                        onMoveExisting: (t, d) => setState(() {
                          final m = _existingEdits.putIfAbsent(_page, () => {});
                          final prev = m[t.index];
                          m[t.index] = (delta: (prev?.delta ?? Offset.zero) + d, text: prev?.text, deleted: prev?.deleted ?? false);
                        }),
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
                if (_selectedText != null)
                  _TypographyStudio(
                    item: _selectedText!,
                    onChange: (t) => setState(() => _history.replace(t)),
                    onEdit: () async {
                      final t = _selectedText!;
                      final text = await _askText(initial: t.text);
                      if (text != null && text.trim().isNotEmpty) setState(() => _history.replace(t.copy(text: text)));
                    },
                    onDelete: () => setState(() {
                      _history.remove(_selected!);
                      _selected = null;
                    }),
                    onDuplicate: () => setState(() {
                      final t = _selectedText!;
                      final copy = TextItem(page: t.page, box: t.box.shift(const Offset(12, 12)), text: t.text, size: t.size, color: t.color, font: t.font, bold: t.bold, italic: t.italic, underline: t.underline, strike: t.strike, align: t.align, border: t.border);
                      _history.add(copy);
                      _selected = copy.id;
                    }),
                  )
                else if (_selected != null)
                  _SelectionBar(
                    item: _history.items.firstWhere((i) => i.id == _selected),
                    onDelete: () => setState(() {
                      _history.remove(_selected!);
                      _selected = null;
                    }),
                    onRotate: (i) => setState(() => _history.replace(i.rotated())),
                  )
                else if (_tool != CanvasTool.editText && _tool != CanvasTool.select)
                  _StylePanel(tool: _tool, style: _style, onChange: (s) => setState(() => _style = s)),
              ]),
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
      child: Row(children: [
        Icon(icon, size: 16, color: warning ? c.warningOn : c.brand),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: PType.labelMd.copyWith(color: warning ? c.warningOn : c.brand, fontWeight: FontWeight.w600))),
      ]),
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
        (CanvasTool.rect, Icons.category_outlined, l.editTabShape),
        (CanvasTool.select, Icons.pan_tool_alt_outlined, l.editTabSelect),
      ] else ...[
        (CanvasTool.highlight, Icons.border_color_outlined, l.annHighlight),
        (CanvasTool.underline, Icons.format_underlined_rounded, l.annUnderline),
        (CanvasTool.strikeout, Icons.strikethrough_s_rounded, l.annStrike),
        (CanvasTool.pen, Icons.edit_outlined, l.annPen),
        (CanvasTool.highlighterPen, Icons.brush_outlined, l.annMarker),
        (CanvasTool.note, Icons.sticky_note_2_outlined, l.annNote),
        (CanvasTool.text, Icons.text_fields_rounded, l.annTextBox),
        (CanvasTool.rect, Icons.crop_square_rounded, l.annRect),
        (CanvasTool.circle, Icons.circle_outlined, l.annCircle),
        (CanvasTool.line, Icons.horizontal_rule_rounded, l.annLine),
        (CanvasTool.arrow, Icons.arrow_right_alt_rounded, l.annArrow),
        (CanvasTool.stamp, Icons.approval_outlined, l.annStamp),
        (CanvasTool.whiteout, Icons.format_color_reset_outlined, l.toolWhiteout),
        (CanvasTool.select, Icons.pan_tool_alt_outlined, l.editTabSelect),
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
                    child: Row(children: [
                      Icon(icon, size: 20, color: t == tool ? c.brand : c.textSecondary),
                      const SizedBox(width: 6),
                      Text(label, style: PType.labelLg.copyWith(color: t == tool ? c.brand : c.textSecondary, fontWeight: FontWeight.w600)),
                    ]),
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
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      PaperlyIconButton(icon: Icons.chevron_left_rounded, tooltip: l.editPrevPage, onPressed: page > 0 ? () => onPage(page - 1) : null),
      Text(l.commonPageOf(page + 1, count), style: PType.labelLg.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
      PaperlyIconButton(icon: Icons.chevron_right_rounded, tooltip: l.editNextPage, onPressed: page < count - 1 ? () => onPage(page + 1) : null),
    ]);
  }
}

Widget colorSwatches(BuildContext context, int selected, ValueChanged<int> onPick) {
  final c = context.pc;
  return SizedBox(
    height: 48,
    child: ListView(scrollDirection: Axis.horizontal, children: [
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
                decoration: BoxDecoration(color: Color(col), shape: BoxShape.circle, border: Border.all(color: col == selected ? c.brand : c.divider, width: col == selected ? 3 : 1)),
                child: col == selected ? Icon(Icons.check_rounded, color: col == 0xFFFFFFFF || col == 0xFFFDE047 ? Colors.black : Colors.white) : null,
              ),
            ),
          ),
        ),
    ]),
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
    final stroke = const {CanvasTool.pen, CanvasTool.highlighterPen, CanvasTool.rect, CanvasTool.circle, CanvasTool.line, CanvasTool.arrow}.contains(tool);
    return Container(
      padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, 0),
      decoration: BoxDecoration(color: c.card, border: Border(top: BorderSide(color: c.divider))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        if (tool != CanvasTool.whiteout) colorSwatches(context, style.color, (v) => onChange(style.copyWith(color: v))),
        if (stroke)
          Row(children: [
            Text(l.annWidth, style: PType.labelMd),
            Expanded(child: Slider(value: style.width, min: 1, max: 24, onChanged: (v) => onChange(style.copyWith(width: v)))),
          ]),
        if (tool == CanvasTool.text)
          Row(children: [
            Text(l.designFontSize, style: PType.labelMd),
            Expanded(child: Slider(value: style.fontSize, min: 6, max: 48, divisions: 42, label: '${style.fontSize.round()} pt', onChanged: (v) => onChange(style.copyWith(fontSize: v)))),
          ]),
        if (tool == CanvasTool.stamp)
          SizedBox(
            height: 48,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              for (final s in const ['APPROVED', 'REJECTED', 'DRAFT', 'CONFIDENTIAL', 'REVIEWED', 'PAID'])
                Padding(padding: const EdgeInsets.only(right: 8), child: PaperlyFilterChip(label: s, selected: style.stampText == s, onTap: () => onChange(style.copyWith(stampText: s)))),
            ]),
          ),
        Text(_hint(l, tool), style: PType.labelMd.copyWith(color: c.textTertiary)),
        const SizedBox(height: PSpace.sm),
      ]),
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

class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.item, required this.onDelete, required this.onRotate});
  final EditItem item;
  final VoidCallback onDelete;
  final ValueChanged<ImageItem> onRotate;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: PSpace.md, vertical: 6),
      decoration: BoxDecoration(color: c.card, border: Border(top: BorderSide(color: c.divider))),
      child: Row(children: [
        Expanded(child: Text(l.editSelectionHint, style: PType.labelMd.copyWith(color: c.textSecondary))),
        if (item is ImageItem) PaperlyIconButton(icon: Icons.rotate_right_rounded, tooltip: l.organizeRotateRight, onPressed: () => onRotate(item as ImageItem)),
        PaperlyIconButton(icon: Icons.delete_outline_rounded, tooltip: l.commonDelete, color: c.error, onPressed: onDelete),
      ]),
    );
  }
}

/// Stitch "Typography Studio" for the selected text box.
class _TypographyStudio extends StatelessWidget {
  const _TypographyStudio({required this.item, required this.onChange, required this.onEdit, required this.onDelete, required this.onDuplicate});
  final TextItem item;
  final ValueChanged<TextItem> onChange;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    Widget toggle(IconData icon, String tip, bool on, VoidCallback f) => Semantics(
          selected: on,
          child: PaperlyIconButton(icon: icon, tooltip: tip, tinted: on, color: on ? c.brand : c.textSecondary, onPressed: f),
        );
    return Container(
      constraints: const BoxConstraints(maxHeight: 300),
      decoration: BoxDecoration(color: c.card, boxShadow: PShadow.modal(c), borderRadius: const BorderRadius.vertical(top: Radius.circular(PRadius.sheet))),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.md, PSpace.md, PSpace.sm),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            PaperlyIconTile(icon: Icons.text_fields_rounded, size: 36, color: c.brand),
            const SizedBox(width: 10),
            Expanded(child: Text(l.editTypography, style: PType.titleMd)),
            TextButton.icon(onPressed: onEdit, icon: const Icon(Icons.edit_outlined, size: 18), label: Text(l.editEditText)),
            PaperlyIconButton(icon: Icons.copy_rounded, tooltip: l.organizeDuplicate, onPressed: onDuplicate),
            PaperlyIconButton(icon: Icons.delete_outline_rounded, tooltip: l.commonDelete, color: c.error, onPressed: onDelete),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: Wrap(spacing: 8, children: [
                for (final (f, label) in [(FontKind.sans, 'Inter'), (FontKind.serif, 'Serif'), (FontKind.mono, 'Mono')])
                  PaperlyFilterChip(label: label, selected: item.font == f, onTap: () => onChange(item.copy(font: f))),
              ]),
            ),
            PaperlyIconButton(icon: Icons.remove_rounded, tooltip: l.editSmaller, tinted: true, onPressed: item.size > 6 ? () => onChange(item.copy(size: item.size - 1)) : null),
            SizedBox(width: 44, child: Text('${item.size.round()}\npt', textAlign: TextAlign.center, style: PType.labelLg)),
            PaperlyIconButton(icon: Icons.add_rounded, tooltip: l.editLarger, tinted: true, onPressed: item.size < 96 ? () => onChange(item.copy(size: item.size + 1)) : null),
          ]),
          Row(children: [
            toggle(Icons.format_bold_rounded, l.editBold, item.bold, () => onChange(item.copy(bold: !item.bold))),
            toggle(Icons.format_italic_rounded, l.editItalic, item.italic, () => onChange(item.copy(italic: !item.italic))),
            toggle(Icons.format_underlined_rounded, l.annUnderline, item.underline, () => onChange(item.copy(underline: !item.underline))),
            toggle(Icons.strikethrough_s_rounded, l.annStrike, item.strike, () => onChange(item.copy(strike: !item.strike))),
            const Spacer(),
            toggle(Icons.format_align_left_rounded, l.alignLeft, item.align == TextAlignKind.left, () => onChange(item.copy(align: TextAlignKind.left))),
            toggle(Icons.format_align_center_rounded, l.alignCenter, item.align == TextAlignKind.center, () => onChange(item.copy(align: TextAlignKind.center))),
            toggle(Icons.format_align_right_rounded, l.alignRight, item.align == TextAlignKind.right, () => onChange(item.copy(align: TextAlignKind.right))),
          ]),
          colorSwatches(context, item.color, (v) => onChange(item.copy(color: v))),
        ]),
      ),
    );
  }
}
