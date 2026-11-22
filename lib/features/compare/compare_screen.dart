import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/sf_ops.dart' show Fonts, readMetadata;
import '../../core/pdf/text_diff.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../conversion/simple_tools.dart' show textToPdf;
import '../files/document_actions.dart';
import '../files/save_location.dart';
import '../premium/profile_sheet.dart';
import '../tools/document_canvas.dart';
import '../tools/tool_document.dart' show docMeta;
import '../tools/tool_info_sheet.dart';
import '../tools/tool_registry.dart';
import '../tools/tool_scaffold.dart' show DocumentFocus;
import '../viewer/password_sheet.dart';
import '../tools/workspace_ui.dart';

/// [page]: position in the aligned list (navigation); [shown]: the page number shown, the revised file's page (else
/// the original's).
typedef _PageDiff = ({int page, int shown, List<DiffPart> parts, List<DiffSegment> segments, bool onlyA, bool onlyB});
typedef _Loaded = ({List<String> texts, List<Size> sizes, Map<String, String> meta});

enum _Filter { all, text, added, removed, layout, metadata }

enum _View { side, heat, list }

/// Stitch "Compare PDFs & Diff Viewer" (design_reference/v2/compare.png). Text comparison of two PDFs, page by page,
/// fully on-device: word additions / deletions / replacements per page, pages that exist in only one file, page-size
/// (layout) differences and document-property differences. Images and colours are not compared (the screen says
/// so). Scanned PDFs need OCR first and the screen says so instead of reporting "no differences".
class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key, this.initialDocId, this.otherDocId});
  final String? initialDocId;

  /// The revised file when both are known up front (`/compare?doc=a&doc2=b`, e.g. two files picked in Files).
  final String? otherDocId;
  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  Document? _a, _b;
  String? _pwA, _pwB;
  bool _running = false;
  int _done = 0, _total = 0;
  _Loaded? _la, _lb;
  List<_PageDiff>? _result;
  Object? _error;
  bool _noText = false;
  _View _view = _View.side;
  _Filter _filter = _Filter.all;
  bool _ignoreFormatting = true;
  int _page = 0;
  int _cursor = 0; // the change "Next change" stands on
  double _zoom = 1;
  final _pageKeys = <int, GlobalKey>{};
  final _viewerKey = GlobalKey();
  bool _exporting = false;
  bool _focus = false; // full-screen focus on the diff viewer (owner, round 9 #1 / #24)

  @override
  void initState() {
    super.initState();
    final repo = ref.read(documentRepositoryProvider);
    if (widget.initialDocId != null) {
      repo.byId(widget.initialDocId!).then((d) {
        if (mounted && d != null) setState(() => _a = d);
      });
    }
    final other = widget.otherDocId;
    if (other != null && other.isNotEmpty) {
      repo.byId(other).then((d) {
        if (mounted && d != null) setState(() => _b = d);
      });
    }
  }

  Future<void> _pick(bool first) async {
    if (_running) return; // a running compare keeps its files (audit 2026-11-21: old diff under the new name)
    final picked = await pickDocuments(context, ref);
    if (picked.isEmpty || !mounted) return;
    final d = picked.first;
    String? pw;
    if (d.encrypted) {
      pw = await askPdfPassword(context, d.path);
      if (pw == null) return;
    }
    setState(() {
      if (first) {
        _a = d;
        _pwA = pw;
      } else {
        _b = d;
        _pwB = pw;
      }
      _result = null;
    });
  }

  void _swap() {
    if (_running) return; // swapped mid-run, the second file was read twice: "0 changes" (audit 2026-11-21)
    final had = _result != null;
    setState(() {
      final a = _a, pw = _pwA;
      _a = _b;
      _pwA = _pwB;
      _b = a;
      _pwB = pw;
      _result = null;
    });
    if (had && _a != null && _b != null) _compare(); // an active comparison stays active
  }

  Future<_Loaded> _load(Document d, String? pw) async {
    final doc = await openForProcessing(d.path, password: pw);
    final texts = <String>[], sizes = <Size>[];
    try {
      for (final page in doc.pages) {
        texts.add(await pageText(page));
        sizes.add(Size(page.width, page.height));
        if (mounted) setState(() => _done++);
      }
    } finally {
      await doc.dispose();
    }
    var meta = const <String, String>{};
    try {
      meta = (await readMetadata(await File(d.path).readAsBytes(), password: pw)).fields;
    } catch (_) {
      // Properties are a bonus: a file Syncfusion cannot open still gets its text compared.
    }
    return (texts: texts, sizes: sizes, meta: meta);
  }

  Future<void> _compare() async {
    setState(() {
      _running = true;
      _error = null;
      _result = null;
      _done = 0;
      _total = (_a!.pageCount ?? 0) + (_b!.pageCount ?? 0);
    });
    try {
      final (a, b, pwA, pwB) = (_a!, _b!, _pwA, _pwB);
      _la = await _load(a, pwA);
      _lb = await _load(b, pwB);
      await _diff();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  /// Re-runs only the diff on the texts already read (the "ignore formatting" switch).
  Future<void> _diff() async {
    final ta = _la!.texts, tb = _lb!.texts;
    _noText = ta.every((t) => t.trim().isEmpty) || tb.every((t) => t.trim().isEmpty);
    // Pages aligned first: one inserted or removed page no longer marks every later page as changed (audit 2026-11-21).
    final diffs = await diffAligned(ta, tb, ignoreFormatting: _ignoreFormatting);
    final out = <_PageDiff>[
      for (final (i, d) in diffs.indexed) (page: i, shown: d.b ?? d.a!, parts: d.parts, segments: diffSegments(d.parts), onlyA: d.b == null, onlyB: d.a == null),
    ];
    if (!mounted) return;
    setState(() {
      _result = out;
      _cursor = 0;
      final first = out.where((x) => _changes(x).isNotEmpty).firstOrNull;
      _page = first?.page ?? 0;
    });
  }

  static List<DiffSegment> _changes(_PageDiff x) => [
    for (final s in x.segments)
      if (s.kind != ChangeKind.same) s,
  ];

  bool _keeps(DiffSegment s) => switch (_filter) {
    _Filter.added => s.kind == ChangeKind.added || s.kind == ChangeKind.replaced,
    _Filter.removed => s.kind == ChangeKind.removed || s.kind == ChangeKind.replaced,
    _ => true,
  };

  /// Pages whose size differs, plus pages that exist in one file only.
  List<({int page, String a, String b})> get _layout {
    final sa = _la?.sizes ?? const <Size>[], sb = _lb?.sizes ?? const <Size>[];
    String f(Size s) => '${s.width.round()} × ${s.height.round()} pt';
    return [
      for (var i = 0; i < (sa.length > sb.length ? sa.length : sb.length); i++)
        if (i >= sa.length)
          (page: i, a: '—', b: f(sb[i]))
        else if (i >= sb.length)
          (page: i, a: f(sa[i]), b: '—')
        else if ((sa[i].width - sb[i].width).abs() > 1 || (sa[i].height - sb[i].height).abs() > 1)
          (page: i, a: f(sa[i]), b: f(sb[i])),
    ];
  }

  List<({String field, String a, String b})> get _meta {
    final ma = _la?.meta ?? const <String, String>{}, mb = _lb?.meta ?? const <String, String>{};
    return [
      for (final k in {...ma.keys, ...mb.keys})
        if ((ma[k] ?? '') != (mb[k] ?? '')) (field: k, a: ma[k] ?? '—', b: mb[k] ?? '—'),
    ];
  }

  void _goTo(int page) {
    setState(() => _page = page);
    if (_view != _View.list) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _pageKeys[page]?.currentContext;
      if (ctx != null) Scrollable.ensureVisible(ctx, duration: PMotion.of(ctx, PMotion.base), alignment: .05);
    });
  }

  void _nextChange(List<({int page, int index})> flat) {
    if (flat.isEmpty) return;
    final next = (_cursor + 1) % flat.length;
    setState(() {
      _cursor = next;
      if (_filter == _Filter.layout || _filter == _Filter.metadata) _filter = _Filter.all;
    });
    _goTo(flat[next].page);
    final ctx = _viewerKey.currentContext;
    if (ctx != null && _view != _View.list) Scrollable.ensureVisible(ctx, duration: PMotion.of(ctx, PMotion.base), alignment: .02);
  }

  String _report(List<_PageDiff> result) {
    final l = context.l10n;
    final b = StringBuffer()
      ..writeln('${l.compareOriginal}: ${_a!.displayName}')
      ..writeln('${l.compareRevised}: ${_b!.displayName}')
      ..writeln();
    for (final x in result.where((x) => _changes(x).isNotEmpty)) {
      b.writeln('— ${l.commonPageN(x.shown + 1)}${x.onlyA ? ' (${l.compareOnlyOriginal})' : (x.onlyB ? ' (${l.compareOnlyRevised})' : '')}');
      for (final s in _changes(x)) {
        if (s.before.isNotEmpty) b.writeln('  − ${s.before}');
        if (s.after.isNotEmpty) b.writeln('  + ${s.after}');
      }
      b.writeln();
    }
    if (_layout.isNotEmpty) {
      b.writeln('— ${l.compareLayout}');
      for (final d in _layout) {
        b.writeln('  ${l.commonPageN(d.page + 1)}: ${d.a} → ${d.b}');
      }
      b.writeln();
    }
    if (_meta.isNotEmpty) {
      b.writeln('— ${l.compareMetadata}');
      for (final d in _meta) {
        b.writeln('  ${d.field}: ${d.a} → ${d.b}');
      }
    }
    return b.toString();
  }

  String get _reportName => '${context.l10n.toolCompare} ${p.basenameWithoutExtension(_a!.displayName)} vs ${p.basenameWithoutExtension(_b!.displayName)}';

  /// The report of every change as a PDF or plain text, saved like any other output (library + chosen save location).
  Future<void> _export(List<_PageDiff> result) async {
    final l = context.l10n;
    final pdf = await showPdfNovaSheet<bool>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        title: l.compareExport,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.picture_as_pdf_outlined), title: Text(l.compareExportPdf), onTap: () => Navigator.pop(ctx, true)),
            ListTile(leading: const Icon(Icons.notes_rounded), title: Text(l.compareExportTxt), onTap: () => Navigator.pop(ctx, false)),
          ],
        ),
      ),
    );
    if (pdf == null || !mounted) return;
    setState(() => _exporting = true);
    try {
      final text = _report(result);
      final bytes = pdf ? await textToPdf(text, await Fonts.load()) : utf8.encode(text);
      final doc = await ref.read(documentRepositoryProvider).saveBytes(bytes, '$_reportName.${pdf ? 'pdf' : 'txt'}', sourceType: SourceType.converted);
      if (!mounted) return;
      final where = await publishSaved(context, ref, [doc]);
      if (!mounted) return;
      showPdfNovaSnack(context, where == null ? l.successSavedToLibrary : l.successSavedTo(where.shown));
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(l, e));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _share(List<_PageDiff> result) async {
    final l = context.l10n;
    try {
      final dir = (await ref.read(documentRepositoryProvider).tempFiles()).dir('work');
      await dir.create(recursive: true);
      final file = File(p.join(dir.path, '${DocumentRepository.sanitizeFileName(_reportName)}.txt'));
      await file.writeAsString(_report(result));
      if (mounted) await shareFiles(context, [file.path]);
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(l, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final result = _result;
    final changed = result?.where((x) => _changes(x).isNotEmpty).toList() ?? const <_PageDiff>[];
    final flat = [
      for (final x in changed)
        for (var i = 0; i < _changes(x).length; i++) (page: x.page, index: i),
    ];
    int kind(ChangeKind k) => changed.fold(0, (n, x) => n + x.segments.where((s) => s.kind == k).length);
    final pagesA = _la?.texts.length ?? 0, pagesB = _lb?.texts.length ?? 0;
    final layout = result == null ? const <({int page, String a, String b})>[] : _layout;
    final meta = result == null ? const <({String field, String a, String b})>[] : _meta;
    final ready = result != null && !_noText;
    final tool = allTools.where((t) => t.id == 'compare').firstOrNull;
    final viewer = ready && !(flat.isEmpty && _filter != _Filter.layout && _filter != _Filter.metadata);
    final focus = _focus && viewer;
    return DocumentFocus(
      active: focus,
      onToggle: viewer ? () => setState(() => _focus = !_focus) : null,
      child: Scaffold(
        appBar: focus
            ? null
            : PdfNovaFlowHeader(
                title: l.toolCompare,
                actions: [
                  if (tool != null) PdfNovaIconButton(icon: Icons.more_vert_rounded, tooltip: l.toolInfoFor(l.toolCompare), color: c.textSecondary, onPressed: () => showToolInfo(context, ref, tool)),
                  PdfNovaProfileButton(tooltip: l.profileTooltip, onTap: () => showProfileSheet(context, ref)),
                ],
              ),
        bottomNavigationBar: !focus && ready && (flat.isNotEmpty || layout.isNotEmpty || meta.isNotEmpty)
            ? Container(
                decoration: BoxDecoration(
                  color: c.card,
                  border: Border(top: BorderSide(color: c.outlineVariant.withValues(alpha: .3))),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: PdfNovaPrimaryButton(label: l.compareExport, icon: Icons.download_rounded, loading: _exporting, onPressed: _exporting ? null : () => _export(result)),
                        ),
                        const SizedBox(width: 12),
                        Semantics(
                          button: true,
                          label: l.compareShare,
                          child: Material(
                            color: c.surfaceContainer,
                            borderRadius: BorderRadius.circular(PRadius.card),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(PRadius.card),
                              onTap: () => _share(result),
                              child: SizedBox(width: 48, height: 48, child: Icon(Icons.share_outlined, size: 22, color: c.brandInk)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : null,
        // Full screen: the diff viewer alone, the page canvas's control to come back (owner, round 9 #24).
        body: focus
            ? SafeArea(
                child: Padding(padding: const EdgeInsets.all(4), child: _viewer(context, result, changed, flat, layout, meta, fill: true)),
              )
            : MoreBelowHint(
                hintKey: 'compare',
                child: ListView(
                  padding: const EdgeInsets.all(PSpace.margin),
                  children: [
                    PdfNovaSection(
                      icon: Icons.difference_outlined,
                      title: l.compareActive,
                      trailing: StitchSmallButton(label: l.compareSwap, icon: Icons.swap_horiz_rounded, onPressed: _a != null || _b != null ? _swap : null),
                      children: [
                        _slot(context, l.compareOriginal, _a, () => _pick(true), false),
                        const SizedBox(height: PSpace.sm),
                        _slot(context, l.compareRevised, _b, () => _pick(false), true),
                        if (result == null) ...[
                          const SizedBox(height: 12),
                          PdfNovaPrimaryButton(
                            label: l.compareRun,
                            icon: Icons.compare_arrows_rounded,
                            loading: _running,
                            onPressed: _a != null && _b != null && !_running && _a!.id != _b!.id ? _compare : null,
                          ),
                          if (_running && _total > 0) ...[const SizedBox(height: 12), LinearProgressIndicator(value: (_done / _total).clamp(0, 1))],
                        ],
                        if (ready) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _stat(c.surfaceContainer, c.textPrimary, l.compareChanges(flat.length), dot: c.brandStrong),
                              _stat(c.successOn, Colors.white, l.compareAddedN(kind(ChangeKind.added)), icon: Icons.add_rounded),
                              _stat(c.errorStrong, Colors.white, l.compareDeletedN(kind(ChangeKind.removed)), icon: Icons.remove_rounded),
                              // brand is a text accent (dark #FF7A8A: white on it 2.5:1); keep it where white reaches WCAG AA, else brandStrong.
                              _stat(1.05 / (c.brand.computeLuminance() + .05) >= 4.5 ? c.brand : c.brandStrong, Colors.white, l.compareReplacedN(kind(ChangeKind.replaced)), icon: Icons.edit_outlined),
                              _stat(c.surfaceContainer, c.textSecondary, '${changed.length}/${result.length} ${l.comparePagesChanged}'),
                              if (pagesA != pagesB) _stat(c.warningTint, c.warningOn, l.comparePageCounts(pagesA, pagesB), icon: Icons.warning_amber_rounded),
                            ],
                          ),
                        ],
                      ],
                    ),
                    if (_error != null) ...[const SizedBox(height: PSpace.md), PdfNovaErrorState(title: l.errTitle, message: failureMessage(l, _error!))],
                    if (result != null) ...[
                      const SizedBox(height: PSpace.md),
                      if (_noText)
                        PdfNovaEmptyState(icon: Icons.document_scanner_outlined, title: l.compareNoTextTitle, message: l.compareNoTextBody)
                      else ...[
                        PdfNovaSegmented<_View>(
                          value: _view,
                          onChanged: (v) => setState(() => _view = v),
                          segments: [
                            (value: _View.side, label: l.compareSide, icon: Icons.vertical_split_outlined),
                            (value: _View.heat, label: l.compareHeat, icon: Icons.layers_outlined),
                            (value: _View.list, label: l.compareListView, icon: Icons.format_list_bulleted_rounded),
                          ],
                        ),
                        const SizedBox(height: PSpace.md),
                        if (flat.isEmpty && _filter != _Filter.layout && _filter != _Filter.metadata)
                          PdfNovaSuccessState(title: l.compareIdentical, message: l.compareIdenticalBody)
                        else
                          _viewer(context, result, changed, flat, layout, meta),
                        const SizedBox(height: PSpace.md),
                        _filters(context, flat.length, layout.length, meta.length),
                        const SizedBox(height: PSpace.md),
                        _PageMap(result: result, current: _page, onPage: _goTo),
                        const SizedBox(height: PSpace.md),
                        PdfNovaNoteCard(title: l.compareScopeTitle, body: l.compareScopeBody, icon: Icons.info_outline_rounded),
                      ],
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  Widget _stat(Color bg, Color fg, String label, {IconData? icon, Color? dot}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(PRadius.pill)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (dot != null) ...[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
        ],
        if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
        Flexible(
          child: Text(
            label,
            style: PType.labelSm.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  Widget _slot(BuildContext context, String label, Document? d, VoidCallback onPick, bool revised) {
    final l = context.l10n;
    final c = context.pc;
    return Material(
      color: c.container,
      borderRadius: BorderRadius.circular(PRadius.input),
      child: InkWell(
        borderRadius: BorderRadius.circular(PRadius.input),
        onTap: onPick,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: revised ? c.successTint : c.errorTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                child: Icon(d == null ? Icons.add_rounded : (revised ? Icons.description_outlined : Icons.picture_as_pdf_outlined), size: 20, color: revised ? c.successOn : c.error),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(color: revised ? c.successOn : c.errorTint, borderRadius: BorderRadius.circular(4)),
                      child: Text(
                        label,
                        style: PType.labelSm.copyWith(color: revised ? Colors.white : c.error, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      d?.displayName ?? l.compareChoose,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.titleSm.copyWith(color: c.textPrimary),
                    ),
                    if (d != null) Text(docMeta(context, d), style: PType.bodySm.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _viewer(
    BuildContext context,
    List<_PageDiff> result,
    List<_PageDiff> changed,
    List<({int page, int index})> flat,
    List<({int page, String a, String b})> layout,
    List<({String field, String a, String b})> meta, {
    bool fill = false,
  }) {
    final l = context.l10n;
    final c = context.pc;
    final page = result[_page.clamp(0, result.length - 1)];
    final active = flat.isEmpty ? null : flat[_cursor.clamp(0, flat.length - 1)];
    final special = _filter == _Filter.layout || _filter == _Filter.metadata;
    final paged = !special && _view != _View.list;

    Widget zoomButton(IconData icon, String tip, VoidCallback? onTap) =>
        IconButton(onPressed: onTap, tooltip: tip, icon: Icon(icon, size: 18), color: c.textSecondary, constraints: const BoxConstraints.tightFor(width: 36, height: 36), padding: EdgeInsets.zero);

    final Widget content;
    if (_filter == _Filter.layout) {
      content = layout.isEmpty
          ? Text(l.compareNoLayout, style: PType.bodyMd.copyWith(color: c.textSecondary))
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final d in layout) _valueChange(context, l.commonPageN(d.page + 1), d.a, d.b)]);
    } else if (_filter == _Filter.metadata) {
      content = meta.isEmpty
          ? Text(l.compareNoMeta, style: PType.bodyMd.copyWith(color: c.textSecondary))
          : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (final d in meta) _valueChange(context, d.field, d.a, d.b)]);
    } else if (_view == _View.list) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final x in changed)
            if (_changes(x).any(_keeps)) ...[
              Padding(
                key: _pageKeys.putIfAbsent(x.page, GlobalKey.new),
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(l.commonPageN(x.shown + 1), style: PType.titleSm.copyWith(color: c.textPrimary)),
                    ),
                    Text(x.onlyA ? l.compareOnlyOriginal : (x.onlyB ? l.compareOnlyRevised : l.compareChanges(_changes(x).length)), style: PType.labelSm.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              for (final (i, s) in _changes(x).indexed)
                if (_keeps(s)) _block(context, s, active: active?.page == x.page && active?.index == i),
              const SizedBox(height: 8),
            ],
        ],
      );
    } else if (_view == _View.heat) {
      content = _changes(page).isEmpty ? Text(l.compareNoChangesPage, style: PType.bodyMd.copyWith(color: c.textSecondary)) : _DiffText(parts: page.parts);
    } else {
      // Side-by-side: the page's text in order, each change as a block (a replacement shows old | new).
      var n = -1;
      final indexed = [for (final s in page.segments) (s, s.kind == ChangeKind.same ? -1 : ++n)];
      content = _changes(page).isEmpty
          ? Text(l.compareNoChangesPage, style: PType.bodyMd.copyWith(color: c.textSecondary))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (s, i) in indexed)
                  if (s.kind == ChangeKind.same)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(_short(s.before), style: PType.bodyMd.copyWith(color: c.textSecondary, height: 1.6)),
                    )
                  else if (_keeps(s))
                    _block(context, s, active: active?.page == page.page && active?.index == i),
              ],
            );
    }

    final text = Padding(
      padding: const EdgeInsets.all(PSpace.margin),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(MediaQuery.textScalerOf(context).scale(1) * _zoom)),
        child: content,
      ),
    );
    // The page canvas (owner, round 9 #1–5): "n / N" and the full-screen control in the corner of the title strip, the
    // side navigation centred on the page's text; no "Page N / M" title and no page row under the text. Full screen:
    // the canvas fills the screen and the text scrolls inside it.
    final canvas = DocumentCanvas(
      expand: fill,
      page: page.page,
      count: result.length,
      onPage: paged ? _goTo : null,
      counter: paged,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: c.container,
            constraints: const BoxConstraints(minHeight: 52),
            // The end side is the corner controls' (counter + full screen).
            padding: EdgeInsetsDirectional.fromSTEB(12, 4, paged ? 112 : 56, 4),
            child: Row(
              children: [
                Icon(Icons.menu_book_outlined, size: 18, color: c.outline),
                const SizedBox(width: 8),
                Flexible(
                  child: paged
                      ? StitchPill(page.onlyA ? l.compareOnlyOriginal : (page.onlyB ? l.compareOnlyRevised : l.compareChanges(_changes(page).length)))
                      : Text(
                          special ? (_filter == _Filter.layout ? l.compareLayout : l.compareMetadata) : l.compareFilterAll,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                        ),
                ),
              ],
            ),
          ),
          if (fill) Expanded(child: SingleChildScrollView(child: text)) else text,
        ],
      ),
    );

    return Container(
      key: _viewerKey,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (fill) Expanded(child: canvas) else canvas,
          Container(
            color: c.container,
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: PShadow.card(c)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      zoomButton(Icons.zoom_out_rounded, l.woZoomOut, _zoom > .85 ? () => setState(() => _zoom = (_zoom - .1).clamp(.8, 1.6)) : null),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '${(_zoom * 100).round()}%',
                          textAlign: TextAlign.center,
                          style: PType.labelSm.copyWith(color: c.textSecondary),
                        ),
                      ),
                      zoomButton(Icons.zoom_in_rounded, l.woZoomIn, _zoom < 1.55 ? () => setState(() => _zoom = (_zoom + .1).clamp(.8, 1.6)) : null),
                    ],
                  ),
                ),
                if (!special && flat.isNotEmpty)
                  Material(
                    color: c.brandStrong,
                    borderRadius: BorderRadius.circular(PRadius.pill),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(PRadius.pill),
                      onTap: () => _nextChange(flat),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                l.compareNextChange(_cursor.clamp(0, flat.length - 1) + 1, flat.length),
                                style: PType.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.arrow_downward_rounded, size: 18, color: Colors.white),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Long unchanged runs are shortened to their ends so the changes stay readable.
  static String _short(String s) {
    final w = diffTokens(s);
    return w.length <= 40 ? s : '${w.take(18).join(' ')} … ${w.skip(w.length - 18).join(' ')}';
  }

  /// One change, Stitch-style: red "removed" block, green "added" block, or old | new for a replacement.
  Widget _block(BuildContext context, DiffSegment s, {required bool active}) {
    final l = context.l10n;
    final c = context.pc;
    Widget head(IconData icon, String t, Color fg) => Row(
      children: [
        Icon(icon, size: 16, color: fg),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            t,
            style: PType.labelSm.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
    final removed = Text(
      s.before,
      style: PType.bodyMd.copyWith(color: c.error, decoration: TextDecoration.lineThrough, decorationColor: c.error),
    );
    final added = Text(
      s.after,
      style: PType.bodyMd.copyWith(color: c.successOn, fontWeight: FontWeight.w600),
    );
    final (bg, child) = switch (s.kind) {
      ChangeKind.removed => (
        c.errorTint,
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [head(Icons.remove_circle_outline_rounded, l.compareRemovedFrom, c.error), const SizedBox(height: 4), removed]),
      ),
      ChangeKind.added => (
        c.successTint,
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [head(Icons.check_circle_outline_rounded, l.compareAddedIn, c.successOn), const SizedBox(height: 4), added]),
      ),
      _ => (
        c.container,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            head(Icons.edit_outlined, l.compareModified, c.brandStrong),
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: c.errorTint, borderRadius: BorderRadius.circular(6)),
                    child: removed,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: c.successTint, borderRadius: BorderRadius.circular(6)),
                    child: added,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    };
    return Semantics(
      label: l.compareSemantics,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(PRadius.sm),
          border: active ? Border.all(color: c.brandStrong, width: 2) : null,
        ),
        child: child,
      ),
    );
  }

  Widget _valueChange(BuildContext context, String title, String a, String b) {
    final c = context.pc;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: c.errorTint, borderRadius: BorderRadius.circular(4)),
                child: Text(
                  a,
                  style: PType.bodySm.copyWith(color: c.error, decoration: TextDecoration.lineThrough, decorationColor: c.error),
                ),
              ),
              Icon(Icons.arrow_forward_rounded, size: 14, color: c.textTertiary),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(4)),
                child: Text(
                  b,
                  style: PType.bodySm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filters(BuildContext context, int text, int layout, int meta) {
    final l = context.l10n;
    final c = context.pc;
    final chips = [
      (_Filter.all, l.compareFilterAllN(text + layout + meta)),
      (_Filter.text, l.compareFilterText(text)),
      (_Filter.added, l.compareFilterAdded),
      (_Filter.removed, l.compareFilterRemoved),
      (_Filter.layout, l.compareFilterLayout(layout)),
      (_Filter.metadata, l.compareFilterMeta(meta)),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(l.compareFilters, style: PType.titleSm.copyWith(color: c.textPrimary)),
                ),
                Text(l.compareEngine, style: PType.labelSm.copyWith(color: c.textTertiary)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          PdfNovaScrollCue(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  for (final (f, t) in chips)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: PdfNovaFilterChip(label: t, selected: _filter == f, onTap: () => setState(() => _filter = f)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
                  child: Icon(Icons.space_bar_rounded, size: 18, color: c.brandInk),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.compareIgnoreFmt, style: PType.titleSm.copyWith(color: c.textPrimary)),
                      Text(l.compareIgnoreFmtSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StitchToggle(
                  key: const Key('compareIgnoreFormatting'),
                  value: _ignoreFormatting,
                  semanticLabel: l.compareIgnoreFmt,
                  onChanged: (v) {
                    setState(() => _ignoreFormatting = v);
                    _diff();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Stitch "Page Distribution Map": every page as a cell: "+n" = only additions (green), "−n" = only deletions (red),
/// "~n" = both (brand tint), amber = page in one file only, plain number = unchanged; the current page is filled.
class _PageMap extends StatelessWidget {
  const _PageMap({required this.result, required this.current, required this.onPage});
  final List<_PageDiff> result;
  final int current;
  final ValueChanged<int> onPage;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final l = context.l10n;
    Widget legend(Color color, String t) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(t, style: PType.labelSm.copyWith(color: c.textSecondary)),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.compareDistribution, style: PType.titleSm.copyWith(color: c.textPrimary)),
              ),
              Text(
                l.comparePagesAnalyzed(result.length),
                style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, box) {
              const gap = 6.0;
              final cols = (box.maxWidth / 50).floor().clamp(4, 12);
              final w = (box.maxWidth - gap * (cols - 1)) / cols;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final x in result)
                    Builder(
                      builder: (context) {
                        final add = x.segments.where((s) => s.kind == ChangeKind.added).length;
                        final del = x.segments.where((s) => s.kind == ChangeKind.removed).length;
                        final rep = x.segments.where((s) => s.kind == ChangeKind.replaced).length;
                        final n = add + del + rep;
                        final isCurrent = x.page == current;
                        final (bg, fg, text) = isCurrent
                            ? (c.brandStrong, Colors.white, '${x.shown + 1}')
                            : x.onlyA || x.onlyB
                            ? (c.warningTint, c.warningOn, '${x.shown + 1}')
                            : n == 0
                            ? (c.container, c.textTertiary, '${x.shown + 1}')
                            : rep > 0 || (add > 0 && del > 0)
                            ? (c.brandTint, c.brandStrong, '~$n')
                            : add > 0
                            ? (c.successTint, c.successOn, '+$add')
                            : (c.errorTint, c.error, '−$del');
                        return Semantics(
                          button: true,
                          selected: isCurrent,
                          label: '${l.commonPageN(x.shown + 1)}, ${n > 0 ? l.compareChanges(n) : l.compareUnchanged}',
                          excludeSemantics: true,
                          onTap: () => onPage(x.page),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => onPage(x.page),
                            child: Container(
                              width: w,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
                              child: Text(
                                text,
                                style: PType.labelSm.copyWith(color: fg, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              legend(c.brandStrong, l.compareCurrent(current + 1)),
              legend(c.successTint, l.compareFilterAdded),
              legend(c.errorTint, l.compareFilterRemoved),
              legend(c.brandTint, l.compareBoth),
              legend(c.warningTint, l.compareOnePdfOnly),
            ],
          ),
        ],
      ),
    );
  }
}

class _DiffText extends StatelessWidget {
  const _DiffText({required this.parts});
  final List<DiffPart> parts;
  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final l = context.l10n;
    // Long unchanged runs are shortened to their ends so the changes stay readable.
    String trim(String s) {
      final w = diffTokens(s);
      return w.length <= 16 ? s : '${w.take(6).join(' ')} … ${w.skip(w.length - 6).join(' ')}';
    }

    return Semantics(
      label: l.compareSemantics,
      child: Text.rich(
        TextSpan(
          children: [
            for (final p in parts)
              switch (p.op) {
                DiffOp.same => TextSpan(
                  text: '${trim(p.text)} ',
                  style: TextStyle(color: c.textSecondary),
                ),
                DiffOp.added => TextSpan(
                  text: '${p.text} ',
                  style: TextStyle(color: c.successOn, backgroundColor: c.successTint, fontWeight: FontWeight.w600),
                ),
                DiffOp.removed => TextSpan(
                  text: '${p.text} ',
                  style: TextStyle(color: c.error, backgroundColor: c.errorTint, decoration: TextDecoration.lineThrough),
                ),
              },
          ],
        ),
        style: PType.bodyMd.copyWith(height: 1.5),
      ),
    );
  }
}
