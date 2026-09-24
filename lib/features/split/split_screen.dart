import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/utilities/l10n_x.dart';
import '../page_organizer/page_grid.dart';
import '../tools/tool_scaffold.dart';
import '../tools/tool_document.dart';

enum SplitMode { ranges, everyN, everyPage, selected }

/// Split (many outputs) and Extract pages (one output) — `extract: true` starts in selected-pages mode.
class SplitScreen extends ConsumerStatefulWidget {
  const SplitScreen({super.key, required this.docId, this.extract = false});
  final String docId;
  final bool extract;
  @override
  ConsumerState<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends ConsumerState<SplitScreen> {
  late SplitMode _mode = widget.extract ? SplitMode.selected : SplitMode.ranges;
  final _ranges = TextEditingController();
  final _every = TextEditingController(text: '2');
  final _selected = <int>{};

  @override
  void dispose() {
    _ranges.dispose();
    _every.dispose();
    super.dispose();
  }

  /// Returns groups or a localized validation error.
  (List<List<int>>?, String?) _groups(int pageCount) {
    final l = context.l10n;
    try {
      return switch (_mode) {
        SplitMode.ranges => (parsePageRanges(_ranges.text, pageCount), null),
        SplitMode.everyN => (chunkPages(pageCount, int.tryParse(_every.text) ?? 0), null),
        SplitMode.everyPage => (chunkPages(pageCount, 1), null),
        SplitMode.selected => _selected.isEmpty ? (null, l.splitSelectPages) : ([(_selected.toList()..sort())], null),
      };
    } on FormatException catch (e) {
      if (_mode == SplitMode.ranges && _ranges.text.trim().isEmpty) return (null, null);
      return (
        null,
        switch (e.message) {
          'out_of_range' => l.rangeOutOfBounds(pageCount),
          'reversed' => l.rangeReversed,
          'every' => l.splitEveryInvalid,
          _ => l.rangeSyntax,
        },
      );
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
          final count = pdf.pages.length;
          final (groups, error) = _groups(count);
          final base = p.basenameWithoutExtension(doc.displayName);
          return ToolScaffold(
            toolId: widget.extract ? 'extract_pages' : 'split',
            title: widget.extract ? l.toolExtractPages : l.toolSplit,
            subtitle: Text(
              doc.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.bodySm.copyWith(color: c.textSecondary),
            ),
            actionLabel: groups == null ? (widget.extract ? l.toolExtractPages : l.toolSplit) : l.splitAction(groups.length),
            actionIcon: Icons.call_split_rounded,
            canRun: groups != null && groups.isNotEmpty,
            run: (progress) async {
              final outs = await splitPdf(doc.path, groups!, password: password, onProgress: (d, t) => progress.report(d, t));
              return ToolOutput([
                for (final (i, bytes) in outs.indexed)
                  ToolResultFile(
                    name: groups.length == 1 ? '$base pages ${formatPageList(groups[0])}.pdf' : '$base part ${i + 1} (${formatPageList(groups[i])}).pdf',
                    sourceType: SourceType.split,
                    bytes: bytes,
                  ),
              ]);
            },
            body: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(PSpace.margin),
                  sliver: SliverList.list(
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final m in SplitMode.values)
                            PaperlyFilterChip(
                              label: switch (m) {
                                SplitMode.ranges => l.splitRanges,
                                SplitMode.everyN => l.splitEveryN,
                                SplitMode.everyPage => l.splitEveryPage,
                                SplitMode.selected => l.splitSelected,
                              },
                              selected: _mode == m,
                              onTap: () => setState(() => _mode = m),
                            ),
                        ],
                      ),
                      const SizedBox(height: PSpace.md),
                      if (_mode == SplitMode.ranges)
                        TextField(
                          controller: _ranges,
                          onChanged: (_) => setState(() {}),
                          keyboardType: TextInputType.visiblePassword, // digits, comma and dash without autocorrect
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,\- ]'))],
                          decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-3, 5, 8-12', errorText: error, helperText: l.splitRangesHelp),
                        ),
                      if (_mode == SplitMode.everyN)
                        TextField(
                          controller: _every,
                          onChanged: (_) => setState(() {}),
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: InputDecoration(labelText: l.splitEveryLabel, errorText: error),
                        ),
                      if (_mode == SplitMode.selected) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _selected.isEmpty ? l.splitTapPages : '${l.commonFilesSelected(_selected.length)}: ${formatPageList(_selected.toList())}',
                                style: PType.bodyMd.copyWith(color: error != null && _selected.isEmpty ? c.textSecondary : c.textPrimary),
                              ),
                            ),
                            TextButton(
                              onPressed: () => setState(() => _selected.length == count ? _selected.clear() : _selected.addAll([for (var i = 1; i <= count; i++) i])),
                              child: Text(_selected.length == count ? l.selectNone : l.selectAll),
                            ),
                          ],
                        ),
                      ],
                      if (groups != null && _mode != SplitMode.selected) ...[
                        const SizedBox(height: PSpace.md),
                        PaperlyCard(
                          color: c.container,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.splitPreview(groups.length), style: PType.titleMd.copyWith(color: c.textPrimary)),
                              const SizedBox(height: 6),
                              for (final (i, g) in groups.take(6).indexed) Text('${i + 1}. ${l.pagesLabel} ${formatPageList(g)}', style: PType.bodySm.copyWith(color: c.textSecondary)),
                              if (groups.length > 6) Text('…', style: PType.bodySm.copyWith(color: c.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: PSpace.md),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, PSpace.xl),
                  sliver: SliverGrid.builder(
                    gridDelegate: pageGridDelegate,
                    itemCount: count,
                    itemBuilder: (_, i) => PageTile(
                      doc: pdf,
                      page: i + 1,
                      selected: _mode == SplitMode.selected ? _selected.contains(i + 1) : (groups?.any((g) => g.contains(i + 1)) ?? false),
                      onTap: _mode != SplitMode.selected ? null : () => setState(() => _selected.contains(i + 1) ? _selected.remove(i + 1) : _selected.add(i + 1)),
                    ),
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
