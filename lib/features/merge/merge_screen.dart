import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/analytics/analytics.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../files/document_thumbnail.dart';
import '../tools/tool_scaffold.dart';
import '../viewer/password_sheet.dart';

class MergeScreen extends ConsumerStatefulWidget {
  const MergeScreen({super.key, this.initialDocId});
  final String? initialDocId;
  @override
  ConsumerState<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends ConsumerState<MergeScreen> {
  final _items = <({Document doc, String? password})>[];
  final _name = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialDocId != null) {
      ref.read(documentRepositoryProvider).byId(widget.initialDocId!).then((d) {
        if (d != null) _add([d]);
      });
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _add(List<Document> docs) async {
    for (final d in docs) {
      if (_items.any((e) => e.doc.id == d.id)) continue;
      String? pw;
      if (d.encrypted) {
        pw = await askPdfPassword(context, d.path);
        if (pw == null) continue;
      }
      if (!mounted) return;
      setState(() => _items.add((doc: d, password: pw)));
    }
    if (_name.text.isEmpty && _items.isNotEmpty) _name.text = '${p.basenameWithoutExtension(_items.first.doc.displayName)} merged';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final totalPages = _items.fold<int>(0, (s, e) => s + (e.doc.pageCount ?? 0));
    final totalSize = _items.fold<int>(0, (s, e) => s + e.doc.sizeBytes);
    return ToolScaffold(
      toolId: 'merge',
      title: l.toolMerge,
      analyticsEvent: AnalyticsEvent.mergeCompleted,
      actionLabel: l.mergeAction(_items.length),
      actionIcon: Icons.call_merge_rounded,
      canRun: _items.length >= 2,
      successTitle: l.mergeSuccess,
      run: (progress) async {
        final bytes = await mergePdfs([for (final e in _items) (path: e.doc.path, password: e.password)], onProgress: (d, t) => progress.report(d, t));
        final name = _name.text.trim().isEmpty ? 'Merged' : _name.text.trim();
        return ToolOutput([ToolResultFile(name: '$name.pdf', sourceType: SourceType.merged, bytes: bytes)]);
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          PdfNovaCard(
            color: c.container,
            child: Row(
              children: [
                Expanded(
                  child: _Stat(label: l.mergeFiles, value: '${_items.length}'),
                ),
                Expanded(
                  child: _Stat(label: l.docDetailsPages, value: '$totalPages'),
                ),
                Expanded(
                  child: _Stat(label: l.docDetailsSize, value: formatBytes(totalSize)),
                ),
              ],
            ),
          ),
          const SizedBox(height: PSpace.md),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.outputName, suffixText: '.pdf'),
          ),
          const SizedBox(height: PSpace.lg),
          PdfNovaSectionHeader(title: l.mergeOrder, caps: true, trailingText: _items.length > 1 ? l.mergeDragHint.toUpperCase() : null),
          if (_items.isEmpty)
            SizedBox(
              height: 220,
              child: PdfNovaEmptyState(icon: Icons.library_add_outlined, title: l.mergeEmpty, message: l.mergeEmptyBody),
            )
          else
            ReorderableListView.builder(
              proxyDecorator: pdfNovaLift(inset: const EdgeInsets.only(bottom: PSpace.gutterSm)),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              itemCount: _items.length,
              onReorderItem: (a, b) => setState(() => _items.insert(b, _items.removeAt(a))),
              itemBuilder: (_, i) {
                final d = _items[i].doc;
                return Padding(
                  key: ValueKey(d.id),
                  padding: const EdgeInsets.only(bottom: PSpace.gutterSm),
                  child: PdfNovaCard(
                    padding: const EdgeInsetsDirectional.fromSTEB(4, 10, 8, 10),
                    child: Row(
                      children: [
                        ReorderableDragStartListener(
                          index: i,
                          child: Semantics(
                            label: l.reorderHandle,
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Icon(Icons.drag_indicator_rounded, color: c.textTertiary),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 44,
                          height: 54,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: DocumentThumbnail(doc: d),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${i + 1}. ${d.displayName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.titleMd.copyWith(color: c.textPrimary),
                              ),
                              Text('${d.pageCount == null ? '' : '${l.commonPages(d.pageCount!)} • '}${formatBytes(d.sizeBytes)}', style: PType.bodySm.copyWith(color: c.textSecondary)),
                            ],
                          ),
                        ),
                        PdfNovaIconButton(icon: Icons.close_rounded, tooltip: l.mergeRemove, onPressed: () => setState(() => _items.removeAt(i))),
                      ],
                    ),
                  ),
                );
              },
            ),
          const SizedBox(height: PSpace.sm),
          PdfNovaSecondaryButton(label: l.mergeAddFiles, icon: Icons.add_rounded, onPressed: () async => _add(await pickDocuments(context, ref, multi: true))),
          const SizedBox(height: PSpace.md),
          Row(
            children: [
              Icon(Icons.verified_user_outlined, size: 18, color: c.success),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l.originalsUntouched, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: PType.metric.copyWith(fontSize: 20, color: context.pc.textPrimary)),
      Text(label, style: PType.labelMd.copyWith(color: context.pc.textSecondary)),
    ],
  );
}
