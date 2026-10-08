import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/utilities/l10n_x.dart';
import '../page_organizer/page_grid.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import '../tools/workspace_ui.dart' show PreviewFirstLayout;
import 'edit_items.dart';
import 'editor_workspace.dart' show colorSwatches, coverColorName, coverPalette;
import 'page_edit_canvas.dart';

enum _MaskStyle { box, strip, freeform }

/// Stitch "Whiteout Studio" (design_reference/v2/whiteout.png): the visual-only warning with the way to real
/// redaction, the page with its masks (move / resize handles, colour · duplicate · delete bar, zoom), the masking
/// style, the surface match (cover colours, page-colour sampling, scan grain, feathered edge), the masks on the page
/// (select, hide, delete, new) and undo / redo beside "Apply". Masks are written into a copy; the original stays.
class WhiteoutScreen extends ConsumerStatefulWidget {
  const WhiteoutScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<WhiteoutScreen> createState() => _WhiteoutScreenState();
}

class _WhiteoutScreenState extends ConsumerState<WhiteoutScreen> {
  final _history = EditHistory();
  final _viewport = TransformationController();
  final _hidden = <String>{};
  final _hasText = <int, bool>{};
  ToolStyle _style = const ToolStyle();
  _MaskStyle _mask = _MaskStyle.box;
  int _page = 0;
  String? _selected;
  bool _peek = false; // all masks hidden to compare with the original
  bool _sampling = false;
  final _canvasKey = GlobalKey(); // the page canvas, for the zoom buttons' centre

  static const _freeformWidth = 14.0; // ponytail: fixed brush; a size slider if people ask

  @override
  void dispose() {
    _viewport.dispose();
    super.dispose();
  }

  List<EditItem> get _masks => [
    for (final i in _history.items)
      if (i.page == _page && (i is WhiteoutItem || i is InkItem)) i,
  ];

  EditItem? get _sel => _history.items.where((i) => i.id == _selected).firstOrNull;

  int get _cover => switch (_sel) {
    final WhiteoutItem w => w.color,
    final InkItem i => i.color,
    _ => _style.cover,
  };

  /// New colour for the next masks, and the selected one.
  void _setCover(int v) => setState(() {
    _style = _style.copyWith(cover: v);
    switch (_sel) {
      case final WhiteoutItem w:
        _history.replace(w.recolored(v));
      case final InkItem i:
        _history.replace(i.styled(color: v));
      default:
    }
  });

  void _setSurface({bool? grain, double? feather}) => setState(() {
    _style = _style.copyWith(coverGrain: grain, coverFeather: feather);
    if (_sel case final WhiteoutItem w) _history.replace(w.copy(grain: grain, feather: feather));
  });

  Future<void> _checkText(PdfDocument pdf) async {
    if (_hasText.containsKey(_page)) return;
    final page = _page;
    _hasText[page] = true;
    try {
      final t = await pdf.pages[page].loadStructuredText();
      if (mounted) setState(() => _hasText[page] = t.fullText.trim().isNotEmpty);
    } catch (_) {
      if (mounted) setState(() => _hasText[page] = false);
    }
  }

  /// Eyedropper: the page colour just around the selected mask (or the whole page), as the median of the pixels.
  Future<void> _sample(PdfDocument pdf) async {
    final page = pdf.pages[_page];
    setState(() => _sampling = true);
    try {
      final im = await page.render(fullWidth: page.width, fullHeight: page.height, backgroundColor: 0xFFFFFFFF);
      if (im == null) return;
      final px = im.pixels, w = im.width, h = im.height;
      final around = _sel?.bounds;
      final rs = <int>[], gs = <int>[], bs = <int>[];
      void take(int x, int y) {
        if (x < 0 || y < 0 || x >= w || y >= h) return;
        final o = (y * w + x) * 4;
        bs.add(px[o]);
        gs.add(px[o + 1]);
        rs.add(px[o + 2]);
      }

      if (around != null) {
        final r = around.inflate(4);
        for (var x = r.left.floor(); x <= r.right.ceil(); x++) {
          take(x, r.top.floor());
          take(x, r.bottom.ceil());
        }
        for (var y = r.top.floor(); y <= r.bottom.ceil(); y++) {
          take(r.left.floor(), y);
          take(r.right.ceil(), y);
        }
      } else {
        for (var y = 0; y < h; y += 6) {
          for (var x = 0; x < w; x += 6) {
            take(x, y);
          }
        }
      }
      im.dispose();
      if (rs.isEmpty) return;
      int median(List<int> v) => (v..sort())[v.length ~/ 2];
      _setCover(0xFF000000 | median(rs) << 16 | median(gs) << 8 | median(bs));
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(context.l10n, e));
    } finally {
      if (mounted) setState(() => _sampling = false);
    }
  }

  void _newMask(PdfDocument pdf) {
    final page = pdf.pages[_page];
    final w = math.min(160.0, page.width * .6), h = 36.0;
    final m = WhiteoutItem(
      page: _page,
      box: Rect.fromCenter(center: Offset(page.width / 2, page.height / 2), width: w, height: h),
      color: _style.cover,
      grain: _style.coverGrain,
      feather: _style.coverFeather,
    );
    setState(() {
      _history.add(m);
      _selected = m.id;
      _peek = false;
    });
  }

  void _zoom(double factor) {
    final m = _viewport.value;
    final s0 = m.getMaxScaleOnAxis();
    final s = (s0 * factor).clamp(1.0, 5.0);
    final box = _canvasKey.currentContext?.size ?? Size.zero;
    final c = box.center(Offset.zero);
    final under = (c - Offset(m.storage[12], m.storage[13])) / s0; // stays in the middle
    final t = c - under * s;
    _viewport.value = Matrix4.diagonal3Values(s, s, 1)..setTranslationRaw(t.dx.clamp(box.width * (1 - s), 0.0), t.dy.clamp(box.height * (1 - s), 0.0), 0);
  }

  Future<void> _pickPage(PdfDocument pdf) async {
    final picked = await pickPageSheet(context, pdf, _page);
    if (picked != null && mounted) {
      setState(() {
        _page = picked;
        _selected = null;
      });
    }
  }

  String _colorName(int v) {
    final l = context.l10n;
    final i = coverPalette.indexOf(v);
    final hex = '#${(v & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
    return '$hex (${i < 0 ? l.woSampled : [l.coverWhite, l.coverPaper, l.coverGray, l.coverBlack][i]})';
  }

  /// The selected mask's own controls, right under it on the page: Color · Copy (delete: its X corner).
  Widget _selectionBar(EditItem sel, PdfDocument pdf) {
    final l = context.l10n;
    final c = context.pc;
    Widget dot(int v) => Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: Color(v),
        shape: BoxShape.circle,
        border: Border.all(color: c.border),
      ),
    );
    Widget item(Widget icon, String label, {Color? color, VoidCallback? onTap}) {
      final row = Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: SizedBox(
          height: 44,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 6),
              Text(
                label,
                style: PType.labelMd.copyWith(color: color ?? c.textPrimary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
      return onTap == null ? row : InkWell(onTap: onTap, borderRadius: BorderRadius.circular(PRadius.pill), child: row);
    }

    Widget gap() => Container(width: 1, height: 22, color: c.border);
    return FittedBox(
      key: const ValueKey('wo-selection-bar'),
      fit: BoxFit.scaleDown,
      child: DecoratedBox(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: PShadow.modal(c)),
        child: Material(
          color: c.card,
          shape: StadiumBorder(side: BorderSide(color: c.border)),
          clipBehavior: Clip.antiAlias,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PopupMenuButton<int>(
                tooltip: l.designColor,
                position: PopupMenuPosition.under,
                onSelected: (v) => v == -1 ? _sample(pdf) : _setCover(v),
                itemBuilder: (_) => [
                  for (final col in coverPalette)
                    PopupMenuItem(
                      value: col,
                      child: Row(
                        children: [
                          dot(col),
                          const SizedBox(width: 10),
                          Flexible(child: Text(_colorName(col))),
                        ],
                      ),
                    ),
                  PopupMenuItem(
                    value: -1,
                    enabled: !_sampling,
                    child: Row(
                      children: [
                        Icon(Icons.colorize_rounded, size: 18, color: c.brandStrong),
                        const SizedBox(width: 8),
                        Flexible(child: Text(l.woEyedropper)),
                      ],
                    ),
                  ),
                ],
                child: item(dot(_cover), l.designColor),
              ),
              gap(),
              item(Icon(Icons.copy_rounded, size: 18, color: c.textSecondary), l.commonCopy, onTap: () => setState(() => _selected = _history.duplicate(sel.id).id)),
            ],
          ),
        ),
      ),
    );
  }

  String _maskLabel(EditItem m, int n) {
    final l = context.l10n;
    final kind = switch (m) {
      WhiteoutItem(strip: true) => l.woStrip,
      InkItem() => l.woFreeform,
      _ => l.woBox,
    };
    return '$kind $n';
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
          WidgetsBinding.instance.addPostFrameCallback((_) => _checkText(pdf));
          final masks = _masks;
          final sel = _sel;
          final hidden = _peek ? {for (final m in masks) m.id} : _hidden;
          final tool = _mask == _MaskStyle.freeform ? CanvasTool.pen : CanvasTool.whiteout;
          final style = _mask == _MaskStyle.freeform ? _style.copyWith(color: _style.cover, width: _freeformWidth) : _style.copyWith(coverStrip: _mask == _MaskStyle.strip);
          final hasText = _hasText[_page];

          Widget squareBtn(IconData icon, String tip, VoidCallback onTap, {bool on = false}) => Semantics(
            button: true,
            toggled: on,
            label: tip,
            excludeSemantics: true,
            onTap: onTap,
            child: Tooltip(
              message: tip,
              child: Material(
                color: on ? c.brandTint : c.surfaceContainer,
                borderRadius: BorderRadius.circular(PRadius.sm),
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(PRadius.sm),
                  child: SizedBox.square(dimension: 44, child: Icon(icon, size: 20, color: on ? c.brandStrong : c.textSecondary)),
                ),
              ),
            ),
          );

          // Undo / redo: in the header (the action bar only comes with a mask); floating on the page in full screen.
          List<Widget> undoRedo() => [
            PdfNovaIconButton(icon: Icons.undo_rounded, tooltip: l.commonUndo, onPressed: _history.canUndo ? () => setState(_history.undo) : null),
            PdfNovaIconButton(icon: Icons.redo_rounded, tooltip: l.commonRedo, onPressed: _history.canRedo ? () => setState(_history.redo) : null),
          ];

          // 36 dp circles in 48 dp targets (round 8 #69).
          Widget roundBtn(IconData icon, String tip, VoidCallback? onTap, {Color? color}) => IconButton(
            tooltip: tip,
            onPressed: onTap,
            style: IconButton.styleFrom(backgroundColor: c.surfaceContainer, minimumSize: const Size(36, 36)),
            icon: Icon(icon, size: 18, color: color ?? c.textSecondary),
          );

          // A Builder, not a LayoutBuilder: a drag rebuilding the canvas would otherwise lay out and repaint the whole
          // preview (perf, owner #36).
          final canvas = Builder(
            builder: (context) {
              return Stack(
                children: [
                  Positioned.fill(
                    key: _canvasKey,
                    child: PageEditCanvas(
                      doc: pdf,
                      pageIndex: _page,
                      history: _history,
                      onChanged: () => setState(() {}),
                      tool: tool,
                      style: style,
                      selectedId: _selected,
                      onSelect: (id) => setState(() => _selected = id),
                      viewport: _viewport,
                      hidden: hidden,
                      selectionBar: sel == null || hidden.contains(sel.id) ? null : _selectionBar(sel, pdf),
                    ),
                  ),
                  // Full screen hides the header: undo / redo float on the page (owner, round 9 #24).
                  if (DocumentFocus.activeOf(context))
                    PositionedDirectional(
                      start: 6,
                      bottom: 6,
                      child: DecoratedBox(
                        key: const Key('focus-undo'),
                        decoration: BoxDecoration(color: c.card.withValues(alpha: .92), borderRadius: BorderRadius.circular(PRadius.pill), border: Border.all(color: c.border), boxShadow: PShadow.raised(c)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: undoRedo()),
                      ),
                    ),
                  PositionedDirectional(
                    end: 6,
                    bottom: 6,
                    child: ListenableBuilder(
                            listenable: _viewport,
                            builder: (context, _) {
                              final s = _viewport.value.getMaxScaleOnAxis();
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: PShadow.modal(c)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    roundBtn(Icons.remove_rounded, l.woZoomOut, s > 1.01 ? () => _zoom(1 / 1.25) : null),
                                    SizedBox(
                                      width: 44,
                                      child: Text(
                                        '${(s * 100).round()}%',
                                        textAlign: TextAlign.center,
                                        style: PType.labelSm.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    roundBtn(Icons.add_rounded, l.woZoomIn, s < 4.99 ? () => _zoom(1.25) : null),
                                    IconButton(
                                      tooltip: l.woZoomFit,
                                      icon: Icon(Icons.fit_screen_outlined, size: 20, color: c.textSecondary),
                                      onPressed: () => _viewport.value = Matrix4.identity(),
                                    ),
                                  ],
                                ),
                              );
                            },
                    ),
                  ),
                ],
              );
            },
          );

          // Compact icon toolbar (owner, round 8 #12): the name is the tooltip / long press and the screen-reader label.
          Widget styleTile(_MaskStyle m, IconData icon, String label) => Semantics(
            selected: _mask == m,
            child: PdfNovaIconButton(
              icon: icon,
              tooltip: label,
              size: 40,
              filled: _mask == m,
              tinted: _mask != m,
              onPressed: () => setState(() {
                _mask = m;
                _selected = null;
              }),
            ),
          );

          final eyedropper = Semantics(
            button: true,
            label: l.woEyedropper,
            excludeSemantics: true,
            onTap: _sampling ? null : () => _sample(pdf),
            child: Tooltip(
              message: l.woEyedropper,
              child: GestureDetector(
                key: const Key('wo-eyedropper'),
                behavior: HitTestBehavior.opaque,
                onTap: _sampling ? null : () => _sample(pdf),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12), // a 20 dp dot in a 36 × 44 dp target
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(color: c.brandTint, shape: BoxShape.circle, border: Border.all(color: c.divider)),
                    child: Center(
                      child: _sampling
                          ? const SizedBox.square(dimension: 12, child: CircularProgressIndicator(strokeWidth: 2))
                          : Icon(Icons.colorize_rounded, size: 12, color: c.brandStrong),
                    ),
                  ),
                ),
              ),
            ),
          );

          final featherNow = switch (sel) {
            final WhiteoutItem w => w.feather,
            _ => _style.coverFeather,
          };
          final grainNow = switch (sel) {
            final WhiteoutItem w => w.grain,
            _ => _style.coverGrain,
          };

          return ToolScaffold(
            toolId: 'whiteout',
            title: l.toolWhiteout,
            overline: l.woStudio,
            unsavedChanges: _history.items.isNotEmpty,
            // Apply slides in with the first mask (owner, round 9 #6 / #34) and needs one that is shown.
            dirty: _history.items.isNotEmpty,
            canRun: _history.items.any((i) => !_hidden.contains(i.id)),
            actions: undoRedo(),
            actionLabel: l.woApply,
            actionIcon: Icons.verified_outlined,
            run: (progress) async {
              progress.indeterminate(l.processingSaving);
              final bytes = await applyEdits(doc.path, [
                for (final i in _history.items)
                  if (!_hidden.contains(i.id)) i,
              ], password: password);
              return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} whiteout.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            // The page first with its side navigation and full-screen control, settings below (owner, round 9 #1–5).
            focusable: true,
            body: PreviewFirstLayout(
              page: _page,
              count: pdf.pages.length,
              onPage: (v) => setState(() {
                _page = v;
                _selected = null;
              }),
              share: .6,
              preview: canvas,
              settings: [
                Container(
                  key: const ValueKey('wo-warning'),
                  padding: const EdgeInsets.fromLTRB(4, 4, 8, 4), // 48 dp tall: the info icon's whole target
                  decoration: BoxDecoration(color: c.containerHigh, borderRadius: BorderRadius.circular(PRadius.card)),
                  child: Row(
                    children: [
                      Tooltip(
                        message: l.woLayerBody,
                        triggerMode: TooltipTriggerMode.tap,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Icon(Icons.info_outline_rounded, size: 20, color: c.brandStrong, semanticLabel: l.woLayerBody),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.woLayerOnly.toUpperCase(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600, letterSpacing: .5),
                            ),
                            InkWell(
                              onTap: () => context.push('/redact?doc=${doc.id}'),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        l.woSwitchRedact,
                                        style: PType.labelSm.copyWith(color: c.iris, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.arrow_forward_rounded, size: 14, color: c.iris),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(l.woMaskingStyle, style: PType.titleMd.copyWith(color: c.textPrimary)),
                    ),
                    Flexible(
                      child: Text(
                        l.woDragToDraw,
                        textAlign: TextAlign.end,
                        style: PType.labelSm.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    styleTile(_MaskStyle.box, Icons.crop_square_rounded, l.woBox),
                    styleTile(_MaskStyle.strip, Icons.border_color_outlined, l.woStrip),
                    styleTile(_MaskStyle.freeform, Icons.brush_outlined, l.woFreeform),
                    // The Vector / Scan tag takes what is left (ellipsis on a small phone with large text).
                    Expanded(
                      child: hasText == null
                          ? const SizedBox.shrink()
                          : Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: Container(
                                margin: const EdgeInsetsDirectional.only(start: 4, end: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(color: c.surfaceContainer, borderRadius: BorderRadius.circular(4)),
                                child: Text(hasText ? l.woVector : l.woScan, maxLines: 1, overflow: TextOverflow.ellipsis, style: PType.labelSm.copyWith(color: c.textSecondary)),
                              ),
                            ),
                    ),
                    squareBtn(_peek ? Icons.layers_clear_outlined : Icons.layers_outlined, _peek ? l.woShowMasks : l.woHideMasks, () => setState(() => _peek = !_peek), on: _peek),
                    const SizedBox(width: 4),
                    squareBtn(Icons.auto_stories_outlined, l.viewerPages, () => _pickPage(pdf)),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), boxShadow: PShadow.card(c)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        children: [
                          Text(l.woSurface, style: PType.titleSm.copyWith(color: c.textPrimary)),
                          Text(_colorName(_cover), style: PType.labelSm.copyWith(color: c.brandStrong)),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(child: colorSwatches(context, _cover, _setCover, palette: coverPalette, name: (col) => coverColorName(l, col))),
                          eyedropper,
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.woGrain, style: PType.titleSm.copyWith(color: c.textPrimary)),
                                Text(l.woGrainSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          StitchToggle(
                            value: grainNow,
                            onChanged: (v) => _setSurface(grain: v),
                            semanticLabel: l.woGrain,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(l.woFeather, style: PType.titleSm.copyWith(color: c.textPrimary)),
                          ),
                          Text(
                            '${featherNow.toStringAsFixed(1)} pt',
                            style: PType.labelSm.copyWith(color: c.brandStrong, fontFamily: 'monospace', fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      // Stitch range: 8 px track (primary / surface-container-high), 20 px primary thumb.
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 8,
                          activeTrackColor: c.brandStrong,
                          inactiveTrackColor: c.containerHigh,
                          thumbColor: c.brandStrong,
                          overlayColor: c.brandStrong.withValues(alpha: .12),
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                          trackShape: const RoundedRectSliderTrackShape(),
                        ),
                        child: Slider(
                          value: featherNow,
                          max: 4,
                          onChanged: sel is InkItem ? null : (v) => _setSurface(feather: (v * 10).roundToDouble() / 10),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(l.woActive(masks.length), style: PType.titleMd.copyWith(color: c.textPrimary)),
                    ),
                    TextButton.icon(onPressed: () => _newMask(pdf), icon: const Icon(Icons.add_box_outlined, size: 20), label: Text(l.woNewMask)),
                  ],
                ),
                const SizedBox(height: 4),
                for (final (n, m) in masks.indexed) ...[
                  Builder(
                    builder: (context) {
                      final on = m.id == _selected;
                      final off = _hidden.contains(m.id);
                      return Material(
                        color: c.card,
                        borderRadius: BorderRadius.circular(PRadius.card),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(PRadius.card),
                          onTap: () => setState(() => _selected = on ? null : m.id),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(PRadius.card),
                              border: Border.all(color: on ? c.brandStrong.withValues(alpha: .4) : c.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(color: on ? c.brandTint : c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
                                  child: Icon(
                                    switch (m) {
                                      WhiteoutItem(strip: true) => Icons.border_color_outlined,
                                      InkItem() => Icons.brush_outlined,
                                      _ => Icons.crop_square_rounded,
                                    },
                                    size: 20,
                                    color: on ? c.brandStrong : c.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 6,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            _maskLabel(m, n + 1),
                                            style: PType.titleSm.copyWith(color: off ? c.textTertiary : c.textPrimary, decoration: off ? TextDecoration.lineThrough : null),
                                          ),
                                          if (on) StitchBadge(l.woSelected, tone: StitchBadgeTone.brand),
                                        ],
                                      ),
                                      // Follows a drag on the page live without rebuilding the screen per move.
                                      ListenableBuilder(
                                        listenable: _history,
                                        builder: (context, _) {
                                          final b = (_history.items.where((i) => i.id == m.id).firstOrNull ?? m).bounds;
                                          return Text(
                                            'X: ${b.left.round()}, Y: ${b.top.round()} • ${b.width.round()}×${b.height.round()} pt',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: PType.bodySm.copyWith(color: c.textSecondary, fontFamily: 'monospace'),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: off ? l.woShowMask : l.woHideMask,
                                  icon: Icon(off ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: off ? c.textTertiary : c.brandStrong),
                                  onPressed: () => setState(() {
                                    off ? _hidden.remove(m.id) : _hidden.add(m.id);
                                    if (!off && _selected == m.id) _selected = null;
                                  }),
                                ),
                                IconButton(
                                  tooltip: l.commonDelete,
                                  icon: Icon(Icons.delete_outline_rounded, color: c.textSecondary),
                                  onPressed: () => setState(() {
                                    _history.remove(m.id);
                                    _hidden.remove(m.id);
                                    if (_selected == m.id) _selected = null;
                                  }),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                ],
                if (masks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(l.woNoMasks, style: PType.bodySm.copyWith(color: c.textSecondary)),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
