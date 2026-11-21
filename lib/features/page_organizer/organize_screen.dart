import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import '../viewer/password_sheet.dart';
import 'page_grid.dart';

/// A 36 dp pill / button that still answers in a 48 dp row (round 8 #69): the band above and below it is tappable
/// too, and the whole target is one screen-reader button. [iconOnly]: a 36 dp square, named by its tooltip, 48 dp wide
/// too.
Widget _target48({required String label, required VoidCallback? onTap, bool? toggled, bool iconOnly = false, required Widget child}) {
  final target = Semantics(
    button: true,
    enabled: onTap != null,
    toggled: toggled,
    label: label,
    onTap: onTap,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      excludeFromSemantics: true,
      child: Padding(padding: EdgeInsets.symmetric(vertical: 6, horizontal: iconOnly ? 6 : 0), child: child),
    ),
  );
  return iconOnly ? Tooltip(message: label, child: target) : target;
}

class _Item {
  _Item(this.id, this.page, {this.turns = 0, this.source = 0, this.blank});
  final int id; // stable key for reordering/duplicates
  final int page; // source page (1-based)
  final int source; // 0 = this document, n = added file n - 1
  final (double, double)? blank; // an inserted empty page of this size (points)
  int turns;

  _Item copy([int? id]) => _Item(id ?? this.id, page, turns: turns, source: source, blank: blank);
}

/// Stitch "Organize & Merge Studio" (design_reference/v2/organize.png): title with Select all / Save, action pills,
/// page cards, the selection bar and Apply.
/// Organize & merge workspace: drag to reorder, rotate (selection or all), duplicate, delete, multi-select,
/// extract the selection, add pages of other PDFs, insert blank pages. Split and Crop open their own tools.
class OrganizeScreen extends ConsumerStatefulWidget {
  const OrganizeScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<OrganizeScreen> createState() => _OrganizeScreenState();
}

class _OrganizeScreenState extends ConsumerState<OrganizeScreen> {
  List<_Item>? _items;
  final _selected = <int>{}; // item ids
  final _history = <List<_Item>>[];
  final _added = <({Document doc, String? password, PdfDocument pdf})>[]; // Add files
  int _nextId = 0;
  bool _extractOnly = false;
  final _scaffold = GlobalKey<ToolScaffoldState>(); // the header's Save runs the same export

  @override
  void dispose() {
    for (final a in _added) {
      a.pdf.dispose();
    }
    super.dispose();
  }

  void _init(int count) {
    _items ??= [for (var i = 1; i <= count; i++) _Item(_nextId++, i)];
  }

  void _snapshot() {
    _history.add([for (final i in _items!) i.copy()]);
    if (_history.length > 50) _history.removeAt(0);
  }

  void _undo() {
    if (_history.isEmpty) return;
    setState(() {
      _items = _history.removeLast();
      _selected.removeWhere((id) => !_items!.any((i) => i.id == id));
    });
  }

  List<_Item> get _targets => _selected.isEmpty ? const [] : _items!.where((i) => _selected.contains(i.id)).toList();

  /// Where new pages go: after the last selected page, or at the end.
  int get _insertAt {
    final sel = [
      for (final (i, it) in _items!.indexed)
        if (_selected.contains(it.id)) i,
    ];
    return sel.isEmpty ? _items!.length : sel.last + 1;
  }

  void _rotate(int delta, {bool all = false}) => setState(() {
    _snapshot();
    for (final i in all ? _items! : _targets) {
      i.turns = (i.turns + delta) % 4;
    }
  });

  void _duplicate() => setState(() {
    _snapshot();
    for (final t in _targets.reversed) {
      final idx = _items!.indexOf(t);
      _items!.insert(idx + 1, t.copy(_nextId++));
    }
  });

  void _delete() {
    if (_targets.length >= _items!.length) {
      showPdfNovaSnack(context, context.l10n.organizeKeepOne);
      return;
    }
    setState(() {
      _snapshot();
      _items!.removeWhere((i) => _selected.contains(i.id));
      _selected.clear();
    });
  }

  PdfPage _pageOf(PdfDocument main, _Item it) => (it.source == 0 ? main : _added[it.source - 1].pdf).pages[it.page - 1];

  void _insertBlank(PdfDocument main) {
    final at = _insertAt;
    final items = _items!;
    final like = items.isEmpty ? null : items[(at - 1).clamp(0, items.length - 1)];
    final page = like == null || like.blank != null ? main.pages.first : _pageOf(main, like);
    setState(() {
      _snapshot();
      items.insert(at, _Item(_nextId++, 0, blank: like?.blank ?? (page.width, page.height)));
    });
  }

  Future<void> _addFiles() async {
    final docs = await pickDocuments(context, ref, multi: true);
    for (final d in docs) {
      if (!mounted) return;
      String? pw;
      if (d.encrypted) {
        pw = await askPdfPassword(context, d.path);
        if (pw == null) continue;
      }
      final password = pw;
      final PdfDocument pdf;
      try {
        pdf = await PdfDocument.openFile(d.path, passwordProvider: passwordOnce(password), firstAttemptByEmptyPassword: password == null);
      } catch (e) {
        // A corrupt / wrong-password file is skipped; the rest of the pick is still added.
        if (mounted) showPdfNovaSnack(context, failureMessage(context.l10n, e));
        continue;
      }
      if (!mounted) {
        await pdf.dispose();
        return;
      }
      setState(() {
        _snapshot();
        _added.add((doc: d, password: password, pdf: pdf));
        final at = _insertAt;
        _items!.insertAll(at, [for (var n = 1; n <= pdf.pages.length; n++) _Item(_nextId++, n, source: _added.length)]);
      });
    }
  }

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
          _init(pdf.pages.length);
          final items = _items!;
          final changed = _history.isNotEmpty;
          final hasSel = _selected.isNotEmpty;
          final merged = _added.isNotEmpty;
          final insertAt = _insertAt;
          void selectAll() => setState(() => _selected.length == items.length ? _selected.clear() : _selected.addAll(items.map((i) => i.id)));
          final VoidCallback? save = changed || (_extractOnly && hasSel) ? () => _scaffold.currentState?.start() : null;
          Widget pill(String label, IconData icon, VoidCallback? onTap, {bool primary = false, bool danger = false, bool on = false}) => Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: _target48(
              label: label,
              onTap: onTap,
              toggled: on ? true : null,
              child: Material(
                color: primary || on ? c.brandStrong : (danger ? c.errorTint : c.card),
                borderRadius: BorderRadius.circular(PRadius.pill),
                elevation: primary || on || danger ? 0 : .5,
                child: InkWell(
                  borderRadius: BorderRadius.circular(PRadius.pill),
                  onTap: onTap,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 18, color: primary || on ? Colors.white : (danger ? c.error : c.brandInk)),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: PType.labelMd.copyWith(color: primary || on ? Colors.white : (danger ? c.error : c.textPrimary), fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          return ToolScaffold(
            key: _scaffold,
            toolId: 'organize',
            title: l.toolOrganize,
            unsavedChanges: changed,
            actions: [PdfNovaIconButton(icon: Icons.undo_rounded, tooltip: l.commonUndo, onPressed: _history.isEmpty ? null : _undo)],
            actionLabel: _extractOnly ? l.organizeExtract(_selected.length) : l.organizeApply(items.length),
            actionIcon: Icons.done_all_rounded,
            canRun: _extractOnly ? hasSel : changed,
            run: (progress) async {
              progress.indeterminate(null);
              final list = _extractOnly ? items.where((i) => _selected.contains(i.id)).toList() : items;
              final bytes = await reorganizePdf(
                doc.path,
                [for (final i in list) i.blank != null ? PageSpec.blank(i.blank!, quarterTurns: i.turns) : PageSpec(i.page, quarterTurns: i.turns, source: i.source)],
                password: password,
                extra: [for (final a in _added) (path: a.doc.path, password: a.password)],
              );
              final base = p.basenameWithoutExtension(doc.displayName);
              return ToolOutput([
                ToolResultFile(
                  name: _extractOnly ? '$base extract.pdf' : (merged ? '$base merged.pdf' : '$base organized.pdf'),
                  sourceType: merged && !_extractOnly ? SourceType.merged : SourceType.edited,
                  bytes: bytes,
                ),
              ]);
            },
            bottomExtra: Padding(
              padding: const EdgeInsets.only(bottom: PSpace.sm),
              child: _SelectionBar(
                onRotateLeft: hasSel ? () => _rotate(3) : null,
                onRotateRight: hasSel ? () => _rotate(1) : null,
                onDuplicate: hasSel ? _duplicate : null,
                onDelete: hasSel ? _delete : null,
                extractOnly: _extractOnly,
                onToggleExtract: () => setState(() => _extractOnly = !_extractOnly),
              ),
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.organizeStudio,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.headlineSm.copyWith(color: c.textPrimary),
                            ),
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(text: doc.displayName),
                                  const TextSpan(text: '  •  '),
                                  TextSpan(
                                    text: l.commonPages(items.length),
                                    style: TextStyle(color: c.brandInk, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.labelSm.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 2),
                      _target48(
                        label: _selected.length == items.length ? l.selectNone : l.selectAll,
                        iconOnly: true, // round 8 #12 / #70: no label to push the title off a small phone
                        onTap: selectAll,
                        child: Material(
                          color: c.containerHigh,
                          borderRadius: BorderRadius.circular(PRadius.sm),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(PRadius.sm),
                            onTap: selectAll,
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 36, minWidth: 36),
                              child: Icon(_selected.length == items.length ? Icons.deselect_rounded : Icons.select_all_rounded, size: 20, color: c.brandInk),
                            ),
                          ),
                        ),
                      ),
                      _target48(
                        label: l.commonSave,
                        onTap: save,
                        child: Material(
                          color: save != null ? c.brandStrong : c.disabled,
                          borderRadius: BorderRadius.circular(PRadius.sm),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(PRadius.sm),
                            onTap: save,
                            child: Container(
                              constraints: const BoxConstraints(minHeight: 36),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.save_outlined, size: 18, color: Colors.white),
                                  const SizedBox(width: 4),
                                  Text(
                                    l.commonSave,
                                    style: PType.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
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
                SizedBox(
                  height: 52,
                  child: PdfNovaScrollCue(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(PSpace.margin, 2, PSpace.margin, 2), // 36 dp pills in 48 dp targets
                      children: [
                        pill(l.organizeAddFiles, Icons.add_rounded, _addFiles, primary: true),
                        pill(l.organizeInsertBlank, Icons.note_add_outlined, () => _insertBlank(pdf)),
                        pill(l.toolSplit, Icons.splitscreen_outlined, () => context.push('/split?doc=${doc.id}')),
                        pill(l.organizeRotateAll, Icons.rotate_right_rounded, () => _rotate(1, all: true)),
                        if (hasSel) pill('${l.commonDelete} (${_selected.length})', Icons.delete_outline_rounded, _delete, danger: true),
                        pill(l.organizeExtractSelected, Icons.file_download_outlined, () => setState(() => _extractOnly = !_extractOnly), on: _extractOnly),
                        pill(l.toolCropPages, Icons.crop_rounded, () => context.push('/crop?doc=${doc.id}')),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.drag_indicator_rounded, size: 16, color: c.brandInk),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(l.organizeHint, style: PType.labelSm.copyWith(color: c.textSecondary)),
                      ),
                      const SizedBox(width: 8),
                      PdfNovaRollingText(
                        l.organizeSelectedOf(_selected.length, items.length),
                        value: _selected.length,
                        style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                if (merged)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, 4),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final (i, a) in _added.indexed) StitchBadge('${String.fromCharCode(66 + i)} • ${a.doc.displayName}', icon: Icons.picture_as_pdf_outlined, tone: StitchBadgeTone.neutral),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: _ReorderGrid(
                    pdf: pdf,
                    added: [for (final a in _added) a.pdf],
                    items: items,
                    selected: _selected,
                    insertAt: insertAt,
                    onTap: (it) => setState(() => _selected.contains(it.id) ? _selected.remove(it.id) : _selected.add(it.id)),
                    onRotate: (it) => setState(() {
                      _snapshot();
                      it.turns = (it.turns + 1) % 4;
                    }),
                    onMove: (from, to) => setState(() {
                      _snapshot();
                      final it = items.removeAt(from);
                      items.insert(to, it);
                    }),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Stitch page cards (two per row; four on wide screens) with long-press drag-to-reorder: "P. n" badge, check when
/// selected (else a rotate button), the page, its name and source, and the insert-position marker.
class _ReorderGrid extends StatelessWidget {
  const _ReorderGrid({required this.pdf, required this.added, required this.items, required this.selected, required this.insertAt, required this.onTap, required this.onRotate, required this.onMove});
  final PdfDocument pdf;
  final List<PdfDocument> added;
  final List<_Item> items;
  final Set<int> selected;
  final int insertAt;
  final void Function(_Item) onTap;
  final void Function(_Item) onRotate;
  final void Function(int from, int to) onMove;

  Widget _card(BuildContext context, _Item it, int index, {bool interactive = true}) {
    final c = context.pc;
    final l = context.l10n;
    final on = selected.contains(it.id);
    final blank = it.blank != null;
    final src = blank ? null : (it.source == 0 ? pdf : added[it.source - 1]);
    return Semantics(
      button: true,
      selected: on,
      label: blank ? l.organizeBlankPage : l.commonPageN(index + 1),
      excludeSemantics: true,
      onTap: interactive ? () => onTap(it) : null,
      child: GestureDetector(
        onTap: interactive ? () => onTap(it) : null,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: c.card,
            borderRadius: BorderRadius.circular(PRadius.card),
            border: Border.all(color: on ? c.brandStrong : Colors.transparent, width: 2),
            boxShadow: PShadow.card(c),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 30, 10, 8),
                        child: blank
                            ? DecoratedBox(
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
                                child: Center(child: Icon(Icons.note_add_outlined, size: 26, color: c.brandStrong)),
                              )
                            : AnimatedRotation(
                                turns: it.turns / 4,
                                duration: PMotion.of(context, PMotion.base),
                                child: DecoratedBox(
                                  decoration: const BoxDecoration(color: Colors.white),
                                  child: PdfPageView(document: src!, pageNumber: it.page, maximumDpi: 60),
                                ),
                              ),
                      ),
                      PositionedDirectional(
                        top: 6,
                        start: 6,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: on || blank ? c.brandStrong : c.card, borderRadius: BorderRadius.circular(6)),
                          child: Text(
                            context.l10n.pageShort('${index + 1}'),
                            style: PType.labelSm.copyWith(color: on || blank ? Colors.white : c.textPrimary, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        top: 4,
                        end: 4,
                        child: on
                            ? Container(
                                margin: const EdgeInsets.all(2),
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
                                child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (interactive)
                                    Tooltip(
                                      message: l.organizeRotateRight,
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () => onRotate(it),
                                        child: Container(
                                          margin: const EdgeInsets.all(2),
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
                                          child: Icon(Icons.rotate_right_rounded, size: 14, color: c.textPrimary),
                                        ),
                                      ),
                                    ),
                                  Container(
                                    margin: const EdgeInsets.all(2),
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(color: c.card, shape: BoxShape.circle),
                                    child: Icon(Icons.open_with_rounded, size: 14, color: c.textSecondary),
                                  ),
                                ],
                              ),
                      ),
                      if (blank)
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 12,
                          child: Text(
                            l.organizeBlankPage,
                            textAlign: TextAlign.center,
                            style: PType.labelSm.copyWith(color: c.textSecondary),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        blank ? l.organizeBlankPage : l.commonPageN(it.page),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (blank)
                      StitchBadge(l.organizeInserted, tone: StitchBadgeTone.brand)
                    else if (it.source > 0)
                      StitchBadge(String.fromCharCode(65 + it.source), tone: StitchBadgeTone.neutral)
                    else if (it.turns != 0)
                      Text('${it.turns * 90}°', style: PType.labelSm.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final l = context.l10n;
    return LayoutBuilder(
      builder: (context, box) => GridView.builder(
        padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.sm, PSpace.margin, PSpace.xl),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: box.maxWidth >= 560 ? 4 : 2, childAspectRatio: .68, mainAxisSpacing: 12, crossAxisSpacing: 12),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final it = items[i];
          final tile = _card(context, it, i);
          final marker = insertAt == i + 1 && selected.isNotEmpty;
          return DragTarget<int>(
            onWillAcceptWithDetails: (d) => d.data != i,
            onAcceptWithDetails: (d) => onMove(d.data, i),
            builder: (context, candidates, _) => LongPressDraggable<int>(
              data: i,
              feedback: SizedBox(
                width: 130,
                height: 190,
                child: Material(
                  color: Colors.transparent,
                  child: Opacity(opacity: .85, child: _card(context, it, i, interactive: false)),
                ),
              ),
              childWhenDragging: Opacity(opacity: .3, child: tile),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: AnimatedContainer(
                      duration: PMotion.of(context, PMotion.fast),
                      padding: EdgeInsetsDirectional.only(start: candidates.isNotEmpty ? 6 : 0),
                      decoration: BoxDecoration(
                        border: candidates.isNotEmpty ? BorderDirectional(start: BorderSide(color: c.brandStrong, width: 3)) : null,
                      ),
                      child: tile,
                    ),
                  ),
                  // New pages (added files, blank pages) go right after this card.
                  if (marker)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: -9,
                      child: IgnorePointer(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                              decoration: BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.pill)),
                              child: Text(
                                l.organizeInsertPosition.toUpperCase(),
                                style: PType.labelSm.copyWith(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: .5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Selection actions with labels (Stitch): rotate left/right, duplicate, extract (toggles "export only the
/// selection"), delete.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({this.onRotateLeft, this.onRotateRight, this.onDuplicate, this.onDelete, required this.extractOnly, required this.onToggleExtract});
  final VoidCallback? onRotateLeft;
  final VoidCallback? onRotateRight;
  final VoidCallback? onDuplicate;
  final VoidCallback? onDelete;
  final bool extractOnly;
  final VoidCallback onToggleExtract;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    // Compact icon toolbar (owner, round 8 #12): no permanent labels, the name is the tooltip (long press) and the
    // screen-reader label; one 48 dp row.
    Widget action(IconData icon, String label, VoidCallback? onTap, {Color? color, bool? toggled}) {
      final active = toggled ?? false;
      final fg = onTap == null ? c.textTertiary.withValues(alpha: .6) : (active ? Colors.white : color ?? c.brand);
      return Expanded(
        child: Tooltip(
          message: label,
          child: Semantics(
            button: true,
            enabled: onTap != null,
            toggled: toggled,
            label: label,
            excludeSemantics: true,
            onTap: onTap, // excludeSemantics drops the InkWell's own tap action
            child: Material(
              color: active ? c.brandStrong : Colors.transparent,
              borderRadius: BorderRadius.circular(PRadius.input),
              child: InkWell(
                borderRadius: BorderRadius.circular(PRadius.input),
                onTap: onTap,
                child: SizedBox(height: 48, child: Icon(icon, color: fg, size: 22)),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
      child: Row(
        children: [
          action(Icons.rotate_left_rounded, l.organizeRotateLeft, onRotateLeft),
          action(Icons.rotate_right_rounded, l.organizeRotateRight, onRotateRight),
          action(Icons.control_point_duplicate_rounded, l.organizeDuplicate, onDuplicate),
          action(Icons.open_in_new_rounded, l.organizeExtractShort, onToggleExtract, toggled: extractOnly),
          action(Icons.delete_outline_rounded, l.commonDelete, onDelete, color: c.error),
        ],
      ),
    );
  }
}
