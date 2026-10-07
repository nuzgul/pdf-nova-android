import 'dart:io';
import 'dart:math' as math;

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart' show PdfPageView;

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/sf_ops.dart' show TocEntry, readToc;
import '../../core/utilities/l10n_x.dart';
import '../page_organizer/page_grid.dart';
import '../tools/tool_scaffold.dart';
import '../tools/tool_document.dart';

enum SplitMode { ranges, everyN, everyPage, selected, bookmarks }

/// Stitch "Split & Segment" (design_reference/v2/split.png): method tiles, the visual page map (colour per output;
/// tap a page to cut there), the output files as cards (edit / delete a range, add one), the naming rule and ZIP.
/// Split (many outputs) and Extract pages (one output) — `extract: true` starts in selected-pages mode. Modes: page
/// ranges, every N pages, every page, selected pages, and at the PDF's chapter bookmarks (top-level outline
/// entries, each part named after its chapter). The page map shows which output each page goes to.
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
  final _name = TextEditingController();
  List<TocEntry>? _chapters; // top-level outline entries, loaded when the bookmarks mode is picked
  bool _loadingChapters = false;
  bool _dated = false; // file names end with today's date
  bool _zip = false; // one ZIP with every part
  bool _expandMap = false; // page map: every page instead of the first 12

  @override
  void dispose() {
    _ranges.dispose();
    _every.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _loadChapters(String path, String? password) async {
    if (_chapters != null || _loadingChapters) return;
    setState(() => _loadingChapters = true);
    try {
      final toc = await readToc(await File(path).readAsBytes(), password: password);
      if (mounted) {
        setState(
          () => _chapters = [
            for (final e in toc.entries)
              if (e.level == 0) e,
          ],
        );
      }
    } catch (_) {
      if (mounted) setState(() => _chapters = const []);
    } finally {
      if (mounted) setState(() => _loadingChapters = false);
    }
  }

  /// One part per chapter: from its page to the page before the next chapter (pages before the first go with it).
  List<({String title, List<int> pages})> _chapterParts(int count) {
    final starts = <int, String>{};
    for (final e in _chapters ?? const <TocEntry>[]) {
      starts.putIfAbsent(e.page.clamp(0, count - 1), () => e.title.trim());
    }
    final keys = starts.keys.toList()..sort();
    return [
      for (final (i, k) in keys.indexed) (title: starts[k]!, pages: [for (var n = i == 0 ? 1 : k + 1; n <= (i + 1 < keys.length ? keys[i + 1] : count); n++) n]),
    ];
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
        SplitMode.bookmarks => _chapters == null ? (null, null) : (_chapterParts(pageCount).length < 2 ? (null, l.splitNoChapters) : ([for (final c in _chapterParts(pageCount)) c.pages], null)),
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

  static const _rangeColors = [Color(0xFF3525CD), Color(0xFF047857), Color(0xFF6366F1), Color(0xFFB45309), Color(0xFFBE185D), Color(0xFF0E7490)];

  /// Page map (ranges mode): a tap on page [n] adds or removes a cut before it, so the ranges stay a clean
  /// partition of the document (1-4, 5-9, 10-12 …).
  void _toggleCut(int n, int count, List<List<int>>? groups) {
    if (n <= 1) return;
    final cuts = <int>{
      for (final g in groups ?? const <List<int>>[])
        if (g.isNotEmpty && g.first > 1) g.first,
    };
    cuts.contains(n) ? cuts.remove(n) : cuts.add(n);
    final starts = [1, ...cuts.toList()..sort()];
    _ranges.text = [
      for (final (i, s) in starts.indexed)
        () {
          final e = i + 1 < starts.length ? starts[i + 1] - 1 : count;
          return s == e ? '$s' : '$s-$e';
        }(),
    ].join(', ');
    setState(() {});
  }

  /// Edits one range of the list (or adds one when [index] is null).
  Future<void> _editRange(int count, {int? index}) async {
    final l = context.l10n;
    final parts = _ranges.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final ctrl = TextEditingController(text: index == null ? '' : parts[index]);
    final v = await showPdfNovaSheet<String>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.call_split_rounded,
        title: index == null ? l.splitAddRange : l.splitEditRange(index + 1),
        message: l.splitRangesHelp,
        child: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.visiblePassword,
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9\- ]'))],
          decoration: InputDecoration(hintText: '1-$count'),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        primary: PdfNovaPrimaryButton(label: l.commonApply, onPressed: () => Navigator.pop(ctx, ctrl.text)),
      ),
    );
    if (v == null || v.trim().isEmpty || !mounted) return;
    index == null ? parts.add(v.trim()) : parts[index] = v.trim();
    _ranges.text = parts.join(', ');
    setState(() {});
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
          final stem = _name.text.trim().isEmpty ? p.basenameWithoutExtension(doc.displayName) : _name.text.trim();
          final date = _dated ? ' ${DateFormat('yyyy-MM-dd').format(DateTime.now())}' : '';
          final titles = _mode == SplitMode.bookmarks && groups != null ? [for (final c in _chapterParts(count)) c.title] : null;
          String outName(int i) => groups!.length == 1
              ? '$stem pages ${formatPageList(groups[0])}$date.pdf'
              : (titles != null ? '$stem ${i + 1} ${DocumentRepository.sanitizeFileName(titles[i])}$date.pdf' : '$stem part ${i + 1} (${formatPageList(groups[i])})$date.pdf');
          final partOf = <int, int>{
            for (final (i, g) in (groups ?? const <List<int>>[]).indexed)
              for (final n in g) n: i,
          };
          final allocated = partOf.length;
          final mapCount = _expandMap ? count : math.min(12, count);

          Widget caps(String text) => Text(text.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary));

          Widget card(List<Widget> children) => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          );

          Widget method(SplitMode m, IconData icon, String title, String sub) {
            final on = _mode == m;
            return Semantics(
              button: true,
              selected: on,
              child: Material(
                color: on ? c.brandStrong : c.card,
                borderRadius: BorderRadius.circular(PRadius.card),
                elevation: on ? 0 : .5,
                child: InkWell(
                  borderRadius: BorderRadius.circular(PRadius.card),
                  onTap: () {
                    setState(() => _mode = m);
                    if (m == SplitMode.bookmarks) _loadChapters(doc.path, password);
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(icon, size: 22, color: on ? Colors.white : c.textSecondary),
                            const Spacer(),
                            if (on) const Icon(Icons.check_circle_outline_rounded, size: 18, color: Colors.white),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PType.titleSm.copyWith(color: on ? Colors.white : c.textPrimary),
                        ),
                        Text(
                          sub,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PType.labelSm.copyWith(color: on ? Colors.white.withValues(alpha: .85) : c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          Widget option(String title, String sub, bool v, ValueChanged<bool> f) => Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                    ),
                    Text(sub, style: PType.labelSm.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              Checkbox(
                value: v,
                onChanged: (x) => f(x ?? false),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                activeColor: c.brandStrong,
              ),
            ],
          );

          return ToolScaffold(
            toolId: widget.extract ? 'extract_pages' : 'split',
            unsavedChanges: _ranges.text.trim().isNotEmpty || _selected.isNotEmpty,
            title: widget.extract ? l.toolExtractPages : l.toolSplit,
            actionLabel: groups == null ? (widget.extract ? l.toolExtractPages : l.toolSplit) : l.splitAction(groups.length),
            actionIcon: Icons.content_cut_rounded,
            canRun: groups != null && groups.isNotEmpty,
            secondaryAction: (
              label: l.recolorReset,
              icon: Icons.restart_alt_rounded,
              onPressed: () => setState(() {
                _mode = widget.extract ? SplitMode.selected : SplitMode.ranges;
                _ranges.clear();
                _every.text = '2';
                _selected.clear();
                _name.clear();
                _dated = false;
                _zip = false;
              }),
            ),
            run: (progress) async {
              final outs = await splitPdf(doc.path, groups!, password: password, onProgress: (d, t) => progress.report(d, t));
              if (_zip && outs.length > 1) {
                final archive = Archive();
                for (final (i, bytes) in outs.indexed) {
                  archive.add(ArchiveFile.bytes(outName(i), bytes));
                }
                return ToolOutput([ToolResultFile(name: '$stem split$date.zip', sourceType: SourceType.split, bytes: Uint8List.fromList(ZipEncoder().encodeBytes(archive)))]);
              }
              return ToolOutput([for (final (i, bytes) in outs.indexed) ToolResultFile(name: outName(i), sourceType: SourceType.split, bytes: bytes)]);
            },
            body: ListView(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.splitSuite.toUpperCase(),
                        style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600, letterSpacing: .6),
                      ),
                    ),
                    StitchStatusChip(groups == null ? l.splitChoose : l.splitReady, active: groups != null),
                  ],
                ),
                const SizedBox(height: 4),
                Text(widget.extract ? l.toolExtractPages : l.splitHeadline, style: PType.headlineSm.copyWith(color: c.textPrimary)),
                Text(l.splitSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                const SizedBox(height: 12),
                card([
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.card)),
                        child: Icon(Icons.picture_as_pdf_outlined, size: 26, color: c.brandStrong),
                      ),
                      const SizedBox(width: 10),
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
                            Text('${l.commonPages(count)} • ${formatBytes(doc.sizeBytes)}', style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ]),
                const SizedBox(height: 16),
                caps(l.splitMethod),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 2.0 / MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5),
                  children: [
                    method(SplitMode.ranges, Icons.call_split_rounded, l.splitRanges, _ranges.text.trim().isEmpty ? l.splitRangesHelp : _ranges.text),
                    method(SplitMode.everyN, Icons.repeat_rounded, l.splitEveryN, l.splitEveryNSub),
                    method(SplitMode.everyPage, Icons.burst_mode_outlined, l.splitEveryPage, l.splitEveryPageSub(count)),
                    method(SplitMode.bookmarks, Icons.auto_stories_outlined, l.splitBookmarks, l.splitBookmarksSub),
                    method(SplitMode.selected, Icons.touch_app_outlined, l.splitSelected, l.splitSelectedSub),
                  ],
                ),
                const SizedBox(height: 12),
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
                if (_mode == SplitMode.selected)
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
                if (_mode == SplitMode.bookmarks) ...[
                  if (_loadingChapters)
                    const LinearProgressIndicator()
                  else if (error != null)
                    PdfNovaNoteCard(title: error, body: l.splitNoChaptersBody, icon: Icons.bookmarks_outlined, tone: TagTone.warning),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    caps(l.splitPageMap),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(l.splitMapShowing(mapCount, count), style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ),
                    if (count > 12)
                      TextButton.icon(
                        onPressed: () => setState(() => _expandMap = !_expandMap),
                        icon: Icon(_expandMap ? Icons.zoom_out_rounded : Icons.zoom_in_rounded, size: 16),
                        label: Text(_expandMap ? l.splitCollapse : l.splitExpand(count)),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                card([
                  LayoutBuilder(
                    builder: (context, box) => GridView.count(
                      crossAxisCount: box.maxWidth >= 560 ? 8 : 4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      childAspectRatio: .68,
                      children: [
                        for (var n = 1; n <= mapCount; n++)
                          () {
                            final part = partOf[n];
                            final picked = _mode == SplitMode.selected && _selected.contains(n);
                            final color = part == null ? c.outlineVariant : _rangeColors[part % _rangeColors.length];
                            final tappable = _mode == SplitMode.selected || _mode == SplitMode.ranges;
                            return Semantics(
                              button: tappable,
                              selected: part != null,
                              label: part == null ? l.commonPageN(n) : '${l.commonPageN(n)}, ${l.splitPartShort(part + 1)}',
                              excludeSemantics: true,
                              onTap: !tappable ? null : () => _mode == SplitMode.selected ? setState(() => picked ? _selected.remove(n) : _selected.add(n)) : _toggleCut(n, count, groups),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(PRadius.sm),
                                onTap: !tappable ? null : () => _mode == SplitMode.selected ? setState(() => picked ? _selected.remove(n) : _selected.add(n)) : _toggleCut(n, count, groups),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: c.surfaceContainer.withValues(alpha: .5),
                                    borderRadius: BorderRadius.circular(PRadius.sm),
                                    border: Border(top: BorderSide(color: color, width: 4)),
                                  ),
                                  padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'p.$n',
                                              style: PType.labelSm.copyWith(fontSize: 10, color: part == null ? c.textSecondary : color, fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                          Container(
                                            width: 7,
                                            height: 7,
                                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Expanded(
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(3),
                                          child: ColoredBox(
                                            color: Colors.white,
                                            child: PdfPageView(document: pdf, pageNumber: n, maximumDpi: 30),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (var i = 0; i < math.min(groups?.length ?? 0, 6); i++)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(color: _rangeColors[i % _rangeColors.length], shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 4),
                            Text(l.splitPartShort(i + 1), style: PType.labelSm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      if (_mode == SplitMode.ranges || _mode == SplitMode.selected)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.touch_app_outlined, size: 14, color: c.brandStrong),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(_mode == SplitMode.ranges ? l.splitTapToCut : l.splitTapPages, style: PType.labelSm.copyWith(color: c.brandStrong)),
                            ),
                          ],
                        ),
                    ],
                  ),
                ]),
                if (groups != null && groups.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: caps(l.splitOutputs(groups.length))),
                      Text(
                        allocated == count ? l.splitAllAllocated(count) : l.splitAllocated(allocated, count),
                        style: PType.labelSm.copyWith(color: allocated == count ? c.tertiary : c.textSecondary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  for (final (i, g) in groups.take(_expandMap ? groups.length : 8).indexed) ...[
                    card([
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: _rangeColors[i % _rangeColors.length], borderRadius: BorderRadius.circular(PRadius.sm)),
                            child: Text(
                              '${i + 1}',
                              style: PType.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  titles != null ? titles[i] : l.splitPartShort(i + 1),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PType.titleSm.copyWith(color: c.textPrimary),
                                ),
                                Text(
                                  '${l.pagesLabel} ${formatPageList(g)} (${l.commonPages(g.length)})',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PType.bodySm.copyWith(color: c.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (_mode == SplitMode.ranges) ...[
                            IconButton(
                              tooltip: l.commonEdit,
                              visualDensity: VisualDensity.compact,
                              style: IconButton.styleFrom(backgroundColor: c.surfaceContainer),
                              icon: Icon(Icons.edit_outlined, size: 16, color: c.textSecondary),
                              onPressed: () => _editRange(count, index: i),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: l.commonDelete,
                              visualDensity: VisualDensity.compact,
                              style: IconButton.styleFrom(backgroundColor: c.surfaceContainer),
                              icon: Icon(Icons.delete_outline_rounded, size: 16, color: c.error),
                              onPressed: () {
                                final parts = _ranges.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
                                if (i < parts.length) parts.removeAt(i);
                                _ranges.text = parts.join(', ');
                                setState(() {});
                              },
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .5), borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Row(
                          children: [
                            Icon(Icons.description_outlined, size: 16, color: _rangeColors[i % _rangeColors.length]),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                outName(i),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.labelSm.copyWith(color: c.textPrimary),
                              ),
                            ),
                            Text('~ ${formatBytes(doc.sizeBytes * g.length ~/ math.max(1, count))}', style: PType.labelSm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                    ]),
                    const SizedBox(height: 8),
                  ],
                  if (!_expandMap && groups.length > 8)
                    Text(
                      '+ ${groups.length - 8}',
                      textAlign: TextAlign.center,
                      style: PType.bodySm.copyWith(color: c.textSecondary),
                    ),
                ],
                if (_mode == SplitMode.ranges) ...[
                  const SizedBox(height: 4),
                  Material(
                    color: c.card,
                    borderRadius: BorderRadius.circular(PRadius.card),
                    elevation: .5,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(PRadius.card),
                      onTap: () => _editRange(count),
                      child: SizedBox(
                        height: 48,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_circle_outline_rounded, size: 20, color: c.brandStrong),
                            const SizedBox(width: 8),
                            Text(l.splitAddRange, style: PType.titleSm.copyWith(color: c.brandStrong)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                card([
                  Row(
                    children: [
                      Icon(Icons.badge_outlined, size: 20, color: c.brandStrong),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(l.splitNaming, style: PType.titleSm.copyWith(color: c.textPrimary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _name,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: l.splitNamePrefix, hintText: p.basenameWithoutExtension(doc.displayName), prefixIcon: const Icon(Icons.drive_file_rename_outline_rounded)),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StitchBadge('[${l.splitTokenName}]', tone: StitchBadgeTone.brand),
                      StitchBadge('[${l.splitTokenRange}]', tone: StitchBadgeTone.brand),
                      FilterChip(label: Text('[${l.splitTokenDate}]'), selected: _dated, onSelected: (v) => setState(() => _dated = v), visualDensity: VisualDensity.compact),
                    ],
                  ),
                  if (groups != null && groups.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.preview_outlined, size: 14, color: c.textSecondary),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            outName(0),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.labelSm.copyWith(color: c.textSecondary, fontFamily: 'monospace'),
                          ),
                        ),
                      ],
                    ),
                  ],
                  Divider(height: 20, color: c.divider),
                  option(l.splitZip, l.splitZipSub, _zip, (v) => setState(() => _zip = v)),
                ]),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.verified_outlined, size: 14, color: c.tertiary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(l.splitLossless, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
