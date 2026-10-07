import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/redaction.dart';
import '../../core/pdf/sf_ops.dart' show flattenPdf;
import '../../core/utilities/l10n_x.dart';
import '../page_organizer/page_grid.dart';
import '../pdf_tools/box_editor.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

/// A redaction box while preparing: movable, resizable and deletable. [term] and [found] remember a search
/// match (typed term or detected personal data), so "the text is gone" is only verified for terms whose matches
/// were all kept as found.
class _Mark {
  _Mark(this.page, this.rect, {this.term}) : id = '${_next++}', found = rect;
  static var _next = 0;
  final String id;
  final int page;
  Rect rect;
  final String? term;
  final Rect found;
}

enum _Panel { areas, find, pages }

/// Stitch "Document Review" redaction (design_reference/v2/redact.png). True redaction in two clear steps. Preview: marks are boxes you can move, resize or delete; nothing is
/// removed. Apply redactions: pages with marks are rebuilt as images with the areas burned in, then the output
/// is verified (searched terms must be gone) before saving. Applied redactions can't be undone.
/// Marks come from dragging on the page, whole pages, typed search terms or on-device personal-data detection.
class RedactScreen extends StatefulWidget {
  const RedactScreen({super.key, required this.docId});
  final String docId;
  @override
  State<RedactScreen> createState() => _RedactScreenState();
}

class _RedactScreenState extends State<RedactScreen> {
  final _marks = <_Mark>[];
  final _terms = <String>[]; // typed search terms, shown as chips
  final _termCounts = <String, int>{}; // every verifiable term (typed or detected) → matches marked
  final _search = TextEditingController();
  int _page = 0;
  String? _selected;
  bool _searching = false;
  _Panel _panel = _Panel.areas;
  List<PiiMatch>? _pii; // null: not scanned yet
  final _piiKinds = <PiiKind>{};
  final _piiMarked = <PiiKind>{};
  bool _white = false; // Stitch "Mode": blackout or whiteout boxes
  bool _flatten = false;
  bool _canvasTouch = false; // a finger on the page: the list must not scroll

  RedactionMap get _map {
    final m = <int, List<Rect>>{};
    for (final k in _marks) {
      m.putIfAbsent(k.page, () => []).add(k.rect);
    }
    return m;
  }

  /// Terms whose every match is still marked where it was found. A moved or deleted match means the user chose to
  /// keep that occurrence, so the term may legitimately remain in the output.
  List<String> get _verifiableTerms => [
    for (final t in _termCounts.keys)
      if (_marks.where((k) => k.term == t).length == _termCounts[t] && _marks.where((k) => k.term == t).every((k) => k.rect == k.found)) t,
  ];

  void _addTermMarks(String term, Map<int, List<Rect>> found) {
    for (final e in found.entries) {
      for (final r in e.value) {
        _marks.add(_Mark(e.key, r, term: term));
      }
    }
    _termCounts[term] = (_termCounts[term] ?? 0) + found.values.fold(0, (a, b) => a + b.length);
  }

  Future<void> _markTerm(PdfDocument pdf) async {
    final term = _search.text.trim();
    if (term.isEmpty || _terms.contains(term)) return;
    setState(() => _searching = true);
    try {
      final found = await findTermRects(pdf, term);
      if (!mounted) return;
      if (found.isEmpty) {
        showPdfNovaSnack(context, context.l10n.redactNoMatches(term));
        return;
      }
      final n = found.values.fold(0, (a, b) => a + b.length);
      setState(() {
        _terms.add(term);
        _addTermMarks(term, found);
        _page = found.keys.reduce((a, b) => a < b ? a : b);
        _selected = null;
        _search.clear();
      });
      showPdfNovaSnack(context, context.l10n.redactMatches(n, term));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _detectPii(PdfDocument pdf) async {
    setState(() => _searching = true);
    try {
      final found = await findPii(pdf);
      if (!mounted) return;
      setState(() {
        _pii = found;
        _piiKinds
          ..clear()
          ..addAll(found.map((m) => m.kind).where((k) => !_piiMarked.contains(k)));
      });
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _markPii() {
    final chosen = [
      for (final m in _pii ?? const <PiiMatch>[])
        if (_piiKinds.contains(m.kind) && !_piiMarked.contains(m.kind)) m,
    ];
    if (chosen.isEmpty) return;
    setState(() {
      for (final m in chosen) {
        _addTermMarks(m.text, {m.page: m.rects});
      }
      _piiMarked.addAll(_piiKinds);
      _piiKinds.clear();
      _page = chosen.map((m) => m.page).reduce((a, b) => a < b ? a : b);
      _selected = null;
      _panel = _Panel.areas;
    });
    showPdfNovaSnack(context, context.l10n.redactPiiMarked(chosen.fold(0, (a, m) => a + m.rects.length)));
  }

  String _piiLabel(PiiKind k) {
    final l = context.l10n;
    return switch (k) {
      PiiKind.email => l.redactPiiEmail,
      PiiKind.card => l.redactPiiCard,
      PiiKind.iban => l.redactPiiIban,
      PiiKind.ssn => l.redactPiiSsn,
      PiiKind.phone => l.redactPiiPhone,
    };
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggleWholePage(PdfDocument pdf, int i) {
    final page = pdf.pages[i];
    final whole = Rect.fromLTWH(0, 0, page.width, page.height);
    setState(() {
      final existing = _marks.where((k) => k.page == i && k.rect == whole).toList();
      if (existing.isNotEmpty) {
        _marks.removeWhere(existing.contains);
      } else {
        final m = _Mark(i, whole);
        _marks.add(m);
        if (i == _page) _selected = m.id;
      }
    });
  }

  bool _wholePage(PdfDocument pdf, int i) {
    final page = pdf.pages[i];
    final whole = Rect.fromLTWH(0, 0, page.width, page.height);
    return _marks.any((k) => k.page == i && k.rect == whole);
  }

  Widget _areasPanel(PdfDocument pdf) {
    final l = context.l10n;
    final c = context.pc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.visibility_outlined, size: 16, color: c.brandStrong),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l.redactHowTo, style: PType.bodySm.copyWith(color: c.textSecondary)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _findPanel(PdfDocument pdf) {
    final l = context.l10n;
    final c = context.pc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: PdfNovaSearchField(hint: l.redactSearchHint, controller: _search, onSubmitted: (_) => _markTerm(pdf)),
            ),
            const SizedBox(width: PSpace.sm),
            _searching
                ? const SizedBox.square(
                    dimension: 44,
                    child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : PdfNovaIconButton(icon: Icons.playlist_add_check_rounded, tooltip: l.redactMarkAll, tinted: true, color: c.brand, onPressed: () => _markTerm(pdf)),
          ],
        ),
        if (_terms.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 6, children: [for (final t in _terms) StitchPill(t, icon: Icons.search_rounded)]),
        ],
      ],
    );
  }

  /// Whole pages to remove: tap a page number to blank it entirely (tap again to keep it).
  Widget _pagesPanel(PdfDocument pdf) {
    final l = context.l10n;
    final c = context.pc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.redactPagesHint, style: PType.bodySm.copyWith(color: c.textSecondary)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < pdf.pages.length; i++)
              Builder(
                builder: (context) {
                  final on = _wholePage(pdf, i);
                  return Semantics(
                    button: true,
                    selected: on,
                    label: l.commonPageN(i + 1),
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => _toggleWholePage(pdf, i),
                      onLongPress: () => setState(() => _page = i),
                      child: Container(
                        width: 44,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: on ? Colors.black : c.container,
                          borderRadius: BorderRadius.circular(6),
                          border: i == _page ? Border.all(color: c.brandStrong, width: 2) : null,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: PType.labelMd.copyWith(color: on ? Colors.white : c.textPrimary, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _piiCard(PdfDocument pdf) {
    final l = context.l10n;
    final c = context.pc;
    final pii = _pii;
    final counts = <PiiKind, int>{};
    for (final m in pii ?? const <PiiMatch>[]) {
      counts[m.kind] = (counts[m.kind] ?? 0) + 1;
    }
    final selectedCount = counts.entries.where((e) => _piiKinds.contains(e.key)).fold(0, (a, e) => a + e.value);
    IconData icon(PiiKind k) => switch (k) {
      PiiKind.email => Icons.alternate_email_rounded,
      PiiKind.card => Icons.credit_card_rounded,
      PiiKind.iban => Icons.account_balance_outlined,
      PiiKind.ssn => Icons.badge_outlined,
      PiiKind.phone => Icons.phone_outlined,
    };
    return _card([
      Row(
        children: [
          _tile(Icons.auto_awesome_outlined, c.brandTint, c.brandStrong),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.redactPiiTitle, style: PType.titleSm.copyWith(color: c.textPrimary)),
                Text(l.redactPiiSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StitchPill(pii == null ? l.redactScanReady : l.redactPiiFound(pii.length)),
        ],
      ),
      const SizedBox(height: 12),
      if (pii == null)
        PdfNovaSecondaryButton(label: l.redactPiiScan, icon: Icons.manage_search_rounded, onPressed: _searching ? null : () => _detectPii(pdf))
      else if (pii.isEmpty)
        Text(l.redactPiiNone, style: PType.bodySm.copyWith(color: c.textSecondary))
      else ...[
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in PiiKind.values)
              Builder(
                builder: (context) {
                  final n = counts[k] ?? 0;
                  final marked = _piiMarked.contains(k);
                  final on = _piiKinds.contains(k) || marked;
                  return Semantics(
                    button: true,
                    selected: on,
                    enabled: n > 0 && !marked,
                    child: Material(
                      color: n == 0 ? c.container : (on ? c.brandTint : c.surfaceContainer),
                      borderRadius: BorderRadius.circular(PRadius.sm),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(PRadius.sm),
                        onTap: n == 0 || marked ? null : () => setState(() => _piiKinds.contains(k) ? _piiKinds.remove(k) : _piiKinds.add(k)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(on ? Icons.check_circle_outline_rounded : icon(k), size: 16, color: n == 0 ? c.textTertiary : (on ? c.brandStrong : c.textSecondary)),
                              const SizedBox(width: 6),
                              Text(
                                marked ? '${_piiLabel(k)} · ${l.redactMarked}' : l.redactPiiCount(_piiLabel(k), n),
                                style: PType.labelSm.copyWith(color: n == 0 ? c.textTertiary : (on ? c.brandStrong : c.textSecondary), fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        Material(
          color: selectedCount == 0 ? c.container : c.surfaceContainer,
          borderRadius: BorderRadius.circular(PRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.card),
            onTap: selectedCount == 0 ? null : _markPii,
            child: SizedBox(
              height: 44,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.checklist_rtl_rounded, size: 18, color: selectedCount == 0 ? c.textTertiary : c.brandStrong),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l.redactPiiMark(selectedCount),
                      style: PType.labelMd.copyWith(color: selectedCount == 0 ? c.textTertiary : c.brandStrong, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ]);
  }

  Widget _sanitizeCard() {
    final l = context.l10n;
    final c = context.pc;
    Widget row(String title, String body, bool value, ValueChanged<bool>? onChanged) => InkWell(
      borderRadius: BorderRadius.circular(PRadius.sm),
      onTap: onChanged == null ? null : () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(value: value, onChanged: onChanged == null ? null : (v) => onChanged(v ?? false)),
            const SizedBox(width: 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                  Text(body, style: PType.bodySm.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return _card([
      Row(
        children: [
          _tile(Icons.cleaning_services_outlined, c.successTint, c.successOn),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.redactTabSanitize, style: PType.titleSm.copyWith(color: c.textPrimary)),
                Text(l.redactSanitizeSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      // Always applied: the redacted file is a new document (no /Info, no outline); pages with marks are rebuilt.
      row(l.redactSanitizeMeta, l.redactSanitizeMetaSub, true, null),
      row(l.redactSanitizeOutline, l.redactSanitizeOutlineSub, true, null),
      row(l.redactSanitizePages, l.redactSanitizePagesSub, true, null),
      row(l.redactFlatten, l.redactFlattenSub, _flatten, (v) => setState(() => _flatten = v)),
    ]);
  }

  Widget _card(List<Widget> children) {
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _tile(IconData icon, Color bg, Color fg) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(PRadius.card)),
    child: Icon(icon, size: 20, color: fg),
  );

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
          final page = pdf.pages[_page];
          final onPage = _marks.where((k) => k.page == _page).length;
          return ToolScaffold(
            toolId: 'redact',
            focusable: true,
            title: l.toolRedact,
            unsavedChanges: _marks.isNotEmpty,
            successTitle: l.redactDone,
            actions: [
              PdfNovaIconButton(
                icon: Icons.layers_clear_outlined,
                tooltip: l.redactClearAll,
                onPressed: _marks.isEmpty
                    ? null
                    : () => setState(() {
                        _marks.clear();
                        _terms.clear();
                        _termCounts.clear();
                        _piiMarked.clear();
                        _pii = null;
                        _selected = null;
                      }),
              ),
            ],
            actionLabel: l.redactApply(_marks.length),
            actionIcon: Icons.security_update_good_outlined,
            canRun: _marks.isNotEmpty,
            hideActionUntilReady: true, // Apply slides in with the first mark (owner, round 8 #59)
            // Permanent: one clear confirmation instead of a standing warning (#60).
            confirm: () => showPdfNovaConfirm(
              context,
              title: l.redactConfirmTitle,
              message: l.redactConfirmBody,
              confirmLabel: l.redactConfirmAction,
              destructive: true,
              icon: Icons.security_rounded,
            ),
            run: (progress) async {
              var bytes = await redactPdf(
                doc.path,
                _map,
                password: password,
                white: _white,
                mustNotContain: _verifiableTerms,
                onProgress: (d, t) {
                  progress.report(d, t, label: l.redactProcessing);
                  if (d == t) progress.indeterminate(l.redactVerifying);
                },
              );
              if (_flatten) bytes = await flattenPdf(bytes);
              return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} redacted.pdf', sourceType: SourceType.redacted, bytes: bytes)]);
            },
            body: Listener(
              onPointerUp: (_) => _canvasTouch ? setState(() => _canvasTouch = false) : null,
              onPointerCancel: (_) => _canvasTouch ? setState(() => _canvasTouch = false) : null,
              child: ListView(
                physics: _canvasTouch ? const NeverScrollableScrollPhysics() : null,
                padding: const EdgeInsets.all(PSpace.margin),
                children: [
                  Row(
                    children: [
                      Icon(Icons.security_rounded, size: 22, color: c.brandStrong),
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
                            Text(l.redactAreas(_marks.length), key: const Key('redact-count'), style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 180),
                        child: StitchPill(l.redactPermanent.toUpperCase(), icon: Icons.circle, color: c.error, background: c.errorTint),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: PdfNovaSegmented<_Panel>(
                          value: _panel,
                          onChanged: (v) => setState(() => _panel = v),
                          segments: [
                            (value: _Panel.areas, label: l.redactTabAreas, icon: Icons.highlight_alt_rounded),
                            (value: _Panel.find, label: l.redactTabFind, icon: Icons.saved_search_rounded),
                            (value: _Panel.pages, label: l.redactTabPages, icon: Icons.auto_stories_outlined),
                          ],
                        ),
                      ),
                      // Redact whole page lives in the mode bar (#58).
                      IconButton(
                        key: const Key('redact-whole-page'),
                        tooltip: _wholePage(pdf, _page) ? l.redactUnmarkPage : l.redactWholePage,
                        isSelected: _wholePage(pdf, _page),
                        icon: Icon(Icons.crop_portrait_rounded, color: _wholePage(pdf, _page) ? c.error : c.textSecondary),
                        onPressed: () => _toggleWholePage(pdf, _page),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  switch (_panel) {
                    _Panel.areas => _areasPanel(pdf),
                    _Panel.find => _findPanel(pdf),
                    _Panel.pages => _pagesPanel(pdf),
                  },
                  const SizedBox(height: 12),
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 6, 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(l.commonPageOf(_page + 1, pdf.pages.length).toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
                              ),
                              for (final (icon, tip, to) in [(Icons.chevron_left_rounded, l.editPrevPage, _page - 1), (Icons.chevron_right_rounded, l.editNextPage, _page + 1)])
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(start: 6),
                                  child: IconButton(
                                    tooltip: tip,
                                    onPressed: to < 0 || to >= pdf.pages.length
                                        ? null
                                        : () => setState(() {
                                            _page = to;
                                            _selected = null;
                                          }),
                                    style: IconButton.styleFrom(backgroundColor: c.container, minimumSize: const Size(36, 36)),
                                    icon: Icon(icon, size: 18),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        LayoutBuilder(
                          builder: (context, box) {
                            final w = box.maxWidth - 24;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Listener(
                                onPointerDown: (_) => setState(() => _canvasTouch = true),
                                child: SizedBox(
                                  width: w,
                                  height: w * page.height / page.width,
                                  child: PageBoxEditor(
                                    pageSize: Size(page.width, page.height),
                                    pageKey: _page,
                                    page: PdfPageView(document: pdf, pageNumber: _page + 1, maximumDpi: 220),
                                    previewDraw: true,
                                    drawColor: c.error,
                                    minSize: 4,
                                    boxes: [
                                      for (final k in _marks)
                                        if (k.page == _page) EditableBox(k.id, k.rect, preview: true, label: l.redactPreviewLabel),
                                    ],
                                    selectedId: _selected,
                                    onSelect: (id) => setState(() => _selected = id),
                                    onCreate: (r) => setState(() {
                                      final m = _Mark(_page, r);
                                      _marks.add(m);
                                      _selected = m.id;
                                    }),
                                    onUpdate: (id, r) => setState(() => _marks.firstWhere((k) => k.id == id).rect = r),
                                    actionsFor: (b) => [
                                      (
                                        icon: Icons.delete_outline_rounded,
                                        label: l.commonDelete,
                                        destructive: true,
                                        onTap: () => setState(() {
                                          _marks.removeWhere((k) => k.id == b.id);
                                          _selected = null;
                                        }),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 6, 6),
                          child: Row(
                            children: [
                              Icon(Icons.verified_outlined, size: 18, color: onPage > 0 ? c.tertiary : c.textTertiary),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(l.redactOnPage(onPage), style: PType.labelMd.copyWith(color: c.textPrimary)),
                              ),
                              Text('${l.redactMode} ', style: PType.labelSm.copyWith(color: c.textSecondary)),
                              PopupMenuButton<bool>(
                                initialValue: _white,
                                tooltip: l.redactMode,
                                onSelected: (v) => setState(() => _white = v),
                                itemBuilder: (_) => [PopupMenuItem(value: false, child: Text(l.redactBlackout)), PopupMenuItem(value: true, child: Text(l.redactWhiteout))],
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                                  child: Text(
                                    _white ? l.redactWhiteout : l.redactBlackout,
                                    style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PSpace.md),
                  _piiCard(pdf),
                  const SizedBox(height: PSpace.md),
                  _sanitizeCard(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
