import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/utilities/l10n_x.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import 'page_grid.dart';

class _Item {
  _Item(this.id, this.page, [this.turns = 0]);
  final int id; // stable key for reordering/duplicates
  final int page; // source page (1-based)
  int turns;
}

/// Thumbnail workspace: drag to reorder, rotate, duplicate, delete, multi-select, extract selection.
class OrganizeScreen extends ConsumerStatefulWidget {
  const OrganizeScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<OrganizeScreen> createState() => _OrganizeScreenState();
}

class _OrganizeScreenState extends ConsumerState<OrganizeScreen> {
  List<_Item>? _items;
  final _selected = <int>{}; // item ids
  final _history = <List<(int, int, int)>>[];
  int _nextId = 0;
  bool _extractOnly = false;

  void _init(int count) {
    _items ??= [for (var i = 1; i <= count; i++) _Item(_nextId++, i)];
  }

  void _snapshot() {
    _history.add([for (final i in _items!) (i.id, i.page, i.turns)]);
    if (_history.length > 50) _history.removeAt(0);
  }

  void _undo() {
    if (_history.isEmpty) return;
    setState(() {
      _items = [for (final (id, page, turns) in _history.removeLast()) _Item(id, page, turns)];
      _selected.removeWhere((id) => !_items!.any((i) => i.id == id));
    });
  }

  List<_Item> get _targets => _selected.isEmpty ? const [] : _items!.where((i) => _selected.contains(i.id)).toList();

  void _rotate(int delta) => setState(() {
    _snapshot();
    for (final i in _targets) {
      i.turns = (i.turns + delta) % 4;
    }
  });

  void _duplicate() => setState(() {
    _snapshot();
    for (final t in _targets.reversed) {
      final idx = _items!.indexOf(t);
      _items!.insert(idx + 1, _Item(_nextId++, t.page, t.turns));
    }
  });

  void _delete() {
    if (_targets.length >= _items!.length) {
      showPaperlySnack(context, context.l10n.organizeKeepOne);
      return;
    }
    setState(() {
      _snapshot();
      _items!.removeWhere((i) => _selected.contains(i.id));
      _selected.clear();
    });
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
          return ToolScaffold(
            toolId: 'organize',
            title: l.toolOrganize,
            subtitle: Text(l.commonPages(items.length), style: PType.bodySm.copyWith(color: c.textSecondary)),
            actions: [PaperlyIconButton(icon: Icons.undo_rounded, tooltip: l.commonUndo, onPressed: _history.isEmpty ? null : _undo)],
            actionLabel: _extractOnly ? l.organizeExtract(_selected.length) : l.organizeSave,
            actionIcon: Icons.save_outlined,
            canRun: _extractOnly ? hasSel : changed,
            run: (progress) async {
              progress.indeterminate(null);
              final list = _extractOnly ? items.where((i) => _selected.contains(i.id)).toList() : items;
              final bytes = await reorganizePdf(doc.path, [for (final i in list) PageSpec(i.page, quarterTurns: i.turns)], password: password);
              final base = p.basenameWithoutExtension(doc.displayName);
              return ToolOutput([ToolResultFile(name: _extractOnly ? '$base extract.pdf' : '$base organized.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            bottomExtra: Padding(
              padding: const EdgeInsets.only(bottom: PSpace.sm),
              child: _SelectionBar(
                count: _selected.length,
                onRotateLeft: hasSel ? () => _rotate(3) : null,
                onRotateRight: hasSel ? () => _rotate(1) : null,
                onDuplicate: hasSel ? _duplicate : null,
                onDelete: hasSel ? _delete : null,
                extractOnly: _extractOnly,
                onToggleExtract: (v) => setState(() => _extractOnly = v),
              ),
            ),
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.sm, PSpace.sm, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(hasSel ? l.commonFilesSelected(_selected.length) : l.organizeHint, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _selected.length == items.length ? _selected.clear() : _selected.addAll(items.map((i) => i.id))),
                        child: Text(_selected.length == items.length ? l.selectNone : l.selectAll),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _ReorderGrid(
                    pdf: pdf,
                    items: items,
                    selected: _selected,
                    onTap: (it) => setState(() => _selected.contains(it.id) ? _selected.remove(it.id) : _selected.add(it.id)),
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

/// Grid with long-press drag-to-reorder (DragTarget per slot; works with any column count).
class _ReorderGrid extends StatelessWidget {
  const _ReorderGrid({required this.pdf, required this.items, required this.selected, required this.onTap, required this.onMove});
  final PdfDocument pdf;
  final List<_Item> items;
  final Set<int> selected;
  final void Function(_Item) onTap;
  final void Function(int from, int to) onMove;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.sm, PSpace.margin, PSpace.xl),
      gridDelegate: pageGridDelegate,
      itemCount: items.length,
      itemBuilder: (context, i) {
        final it = items[i];
        final tile = PageTile(doc: pdf, page: it.page, quarterTurns: it.turns, selected: selected.contains(it.id), label: '${i + 1}', onTap: () => onTap(it));
        return DragTarget<int>(
          onWillAcceptWithDetails: (d) => d.data != i,
          onAcceptWithDetails: (d) => onMove(d.data, i),
          builder: (context, candidates, _) => LongPressDraggable<int>(
            data: i,
            feedback: SizedBox(
              width: 90,
              height: 130,
              child: Material(
                color: Colors.transparent,
                child: Opacity(
                  opacity: .85,
                  child: PageTile(doc: pdf, page: it.page, quarterTurns: it.turns),
                ),
              ),
            ),
            childWhenDragging: Opacity(opacity: .3, child: tile),
            child: AnimatedContainer(
              duration: PMotion.fast,
              padding: EdgeInsets.only(left: candidates.isNotEmpty ? 6 : 0),
              decoration: BoxDecoration(
                border: candidates.isNotEmpty ? Border(left: BorderSide(color: c.brand, width: 3)) : null,
              ),
              child: tile,
            ),
          ),
        );
      },
    );
  }
}

class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.count, this.onRotateLeft, this.onRotateRight, this.onDuplicate, this.onDelete, required this.extractOnly, required this.onToggleExtract});
  final int count;
  final VoidCallback? onRotateLeft;
  final VoidCallback? onRotateRight;
  final VoidCallback? onDuplicate;
  final VoidCallback? onDelete;
  final bool extractOnly;
  final ValueChanged<bool> onToggleExtract;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              PaperlyIconButton(icon: Icons.rotate_left_rounded, tooltip: l.organizeRotateLeft, onPressed: onRotateLeft),
              PaperlyIconButton(icon: Icons.rotate_right_rounded, tooltip: l.organizeRotateRight, onPressed: onRotateRight),
              PaperlyIconButton(icon: Icons.control_point_duplicate_rounded, tooltip: l.organizeDuplicate, onPressed: onDuplicate),
              PaperlyIconButton(icon: Icons.delete_outline_rounded, tooltip: l.commonDelete, color: onDelete == null ? null : c.error, onPressed: onDelete),
            ],
          ),
        ),
        SwitchListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(l.organizeExtractOnly, style: PType.bodyMd),
          value: extractOnly,
          onChanged: onToggleExtract,
        ),
      ],
    );
  }
}
