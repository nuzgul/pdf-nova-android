import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/pdf_ops.dart' show contentBoundsOf;
import '../../core/pdf/pdfium_edit.dart';
import '../../core/utilities/l10n_x.dart';
import '../tools/tool_document.dart';
import 'page_grid.dart';
import '../tools/tool_scaffold.dart';
import '../tools/workspace_ui.dart';

/// Sets the CropBox of [pages] (0-based; null = all) to [fraction] of each page's displayed area
/// (0..1, top-left origin). Content outside stays in the file — cropping hides, it doesn't delete.
Future<Uint8List> cropPdf(String path, Rect fraction, {List<int>? pages, String? password}) {
  return pdfiumEdit(path, password: password, (e) {
    for (var i = 0; i < e.pageCount; i++) {
      if (pages != null && !pages.contains(i)) continue;
      e.withPage(i, (pg) {
        final (vw, vh) = pg.rotation.isOdd ? (pg.height, pg.width) : (pg.width, pg.height);
        pg.setCropBox(pg.rectFromView(Rect.fromLTRB(fraction.left * vw, fraction.top * vh, fraction.right * vw, fraction.bottom * vh)));
      });
    }
  });
}

enum _CropScope { all, current, odd, even, custom }

const _mmPt = 72 / 25.4;

/// Stitch "Precision Cropping" (design_reference/v2/crop.png): the document with Auto-Snap, the page workspace
/// (size + aspect chip, zoom, frame with corner / edge handles, thirds grid and margin tags), aspect presets and
/// actions, margin calibration (typed or stepped, linked or per side), scope and engine settings, Reset / Apply.
/// Cropping hides what is outside the frame (the CropBox); nothing is deleted, and the tool asks before applying.
class CropScreen extends StatefulWidget {
  const CropScreen({super.key, required this.docId});
  final String docId;
  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  static const _initialFrame = Rect.fromLTRB(.05, .05, .95, .95);
  Rect _frac = _initialFrame;
  int _page = 0;
  _CropScope _scope = _CropScope.all;
  final _range = TextEditingController();
  double? _aspect; // locked width / height of the kept area (real proportions); null = freeform
  bool _linked = false;
  bool _snapping = false;
  bool _center = false; // keep the frame centred on the page
  double? _zoom; // canvas width as a fraction of the card (null = fit the screen height)
  bool _canvasTouch = false;
  final _margin = {
    for (final k in ['t', 'b', 'l', 'r']) k: TextEditingController(),
  };

  @override
  void dispose() {
    _range.dispose();
    for (final c in _margin.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Writes the frame's margins into the millimetre fields (after a drag, snap, aspect change or page change;
  /// typing in a field moves the frame without rewriting what is being typed).
  void _fill(PdfPage page) {
    String mm(double v) => (v / _mmPt).toStringAsFixed(v / _mmPt < 10 ? 1 : 0);
    _margin['t']!.text = mm(_frac.top * page.height);
    _margin['b']!.text = mm((1 - _frac.bottom) * page.height);
    _margin['l']!.text = mm(_frac.left * page.width);
    _margin['r']!.text = mm((1 - _frac.right) * page.width);
  }

  void _setFrac(Rect f, PdfPage page) {
    if (_center) f = Rect.fromCenter(center: const Offset(.5, .5), width: f.width, height: f.height);
    setState(() => _frac = f);
    _fill(page);
  }

  double _mm(String side, PdfPage page) => switch (side) {
    't' => _frac.top * page.height / _mmPt,
    'b' => (1 - _frac.bottom) * page.height / _mmPt,
    'l' => _frac.left * page.width / _mmPt,
    _ => (1 - _frac.right) * page.width / _mmPt,
  };

  /// [refill]: also rewrite the fields (steppers); typing leaves the field being typed alone.
  void _setMargin(PdfPage page, String side, String text, {bool refill = false}) {
    final mm = double.tryParse(text.replaceAll(',', '.'));
    if (mm == null || mm < 0) return;
    final sides = _linked ? ['t', 'b', 'l', 'r'] : [side];
    var f = _frac;
    for (final s in sides) {
      final fy = mm * _mmPt / page.height, fx = mm * _mmPt / page.width;
      f = switch (s) {
        't' => Rect.fromLTRB(f.left, fy, f.right, f.bottom),
        'b' => Rect.fromLTRB(f.left, f.top, f.right, 1 - fy),
        'l' => Rect.fromLTRB(fx, f.top, f.right, f.bottom),
        _ => Rect.fromLTRB(f.left, f.top, 1 - fx, f.bottom),
      };
    }
    if (f.width > .05 && f.height > .05 && f.left >= 0 && f.top >= 0 && f.right <= 1 && f.bottom <= 1) {
      setState(() => _frac = f);
      if (refill) _fill(page);
    }
  }

  /// The frame with the locked proportions, centred on the current one and inside the page.
  Rect _applyAspect(Rect f, PdfPage page) {
    final a = _aspect;
    if (a == null) return f;
    var w = f.width * page.width, h = f.height * page.height;
    if (w / h > a) {
      w = h * a;
    } else {
      h = w / a;
    }
    final fw = math.min(1.0, w / page.width), fh = math.min(1.0, h / page.height);
    final cx = f.center.dx.clamp(fw / 2, 1 - fw / 2), cy = f.center.dy.clamp(fh / 2, 1 - fh / 2);
    return Rect.fromCenter(center: Offset(cx, cy), width: fw, height: fh);
  }

  Future<void> _snap(String path, String? password, PdfPage page) async {
    setState(() => _snapping = true);
    try {
      final r = await contentBoundsOf(path, _page, password: password);
      if (!mounted) return;
      if (r == null) {
        showPdfNovaSnack(context, context.l10n.cropNoContent);
      } else {
        final pad = 4 * _mmPt;
        final f = Rect.fromLTRB(
          (r.left - pad / page.width).clamp(0.0, 1.0),
          (r.top - pad / page.height).clamp(0.0, 1.0),
          (r.right + pad / page.width).clamp(0.0, 1.0),
          (r.bottom + pad / page.height).clamp(0.0, 1.0),
        );
        _setFrac(_applyAspect(f, page), page);
      }
    } finally {
      if (mounted) setState(() => _snapping = false);
    }
  }

  /// A custom width : height lock (e.g. 16:9).
  Future<void> _customRatio(PdfPage page) async {
    final l = context.l10n;
    final w = TextEditingController(text: '16'), h = TextEditingController(text: '9');
    final a = await showPdfNovaSheet<double>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.tune_rounded,
        title: l.cropCustomRatio,
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: w,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l.cropRatioWidth),
              ),
            ),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text(':')),
            Expanded(
              child: TextField(
                controller: h,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l.cropRatioHeight),
              ),
            ),
          ],
        ),
        primary: PdfNovaPrimaryButton(
          label: l.commonApply,
          onPressed: () {
            final a = double.tryParse(w.text.replaceAll(',', '.')), b = double.tryParse(h.text.replaceAll(',', '.'));
            Navigator.pop(ctx, a != null && b != null && a > 0 && b > 0 ? a / b : null);
          },
        ),
      ),
    );
    if (a == null || !mounted) return;
    _aspect = a;
    _setFrac(_applyAspect(_frac, page), page);
  }

  List<int>? _pages(int count) => switch (_scope) {
    _CropScope.all => null,
    _CropScope.current => [_page],
    _CropScope.odd => [for (var i = 0; i < count; i += 2) i],
    _CropScope.even => [for (var i = 1; i < count; i += 2) i],
    _CropScope.custom => () {
      try {
        return [for (final n in parsePageSelection(_range.text, count)) n - 1];
      } on FormatException {
        return <int>[];
      }
    }(),
  };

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
          final count = pdf.pages.length;
          final pages = _pages(count);
          final n = pages?.length ?? count;
          if (_margin['t']!.text.isEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _fill(page) : null);
          final aspectName = switch (_aspect) {
            null => l.cropFreeform,
            final a when (a - 210 / 297).abs() < .001 => 'A4',
            final a when (a - 8.5 / 11).abs() < .001 => 'Letter',
            final a when (a - 1).abs() < .001 => l.cropSquare,
            final a => '${a.toStringAsFixed(2)}:1',
          };

          Widget card(List<Widget> children) => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          );

          Widget caps(String text) => Text(text.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary));

          Widget pill(String label, {IconData? icon, bool on = false, required VoidCallback onTap}) => Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: Semantics(
              button: true,
              selected: on,
              child: Material(
                color: on ? c.brandStrong : c.card,
                borderRadius: BorderRadius.circular(PRadius.sm),
                elevation: on ? 0 : .5,
                child: InkWell(
                  borderRadius: BorderRadius.circular(PRadius.sm),
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[Icon(icon, size: 16, color: on ? Colors.white : c.textSecondary), const SizedBox(width: 6)],
                        Text(label, style: PType.labelMd.copyWith(color: on ? Colors.white : c.textSecondary)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );

          Widget marginCell(String key, String label) => Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
              decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: PType.labelSm.copyWith(color: c.textSecondary)),
                        TextField(
                          controller: _margin[key],
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
                          style: PType.titleSm.copyWith(color: c.textPrimary),
                          decoration: const InputDecoration(
                            suffixText: 'mm',
                            isDense: true,
                            filled: false,
                            contentPadding: EdgeInsets.symmetric(vertical: 2),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                          ),
                          onChanged: (v) => _setMargin(page, key, v),
                        ),
                      ],
                    ),
                  ),
                  for (final (sign, icon, tip) in [(-1, Icons.remove_rounded, l.cropLess), (1, Icons.add_rounded, l.cropMore)])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 4),
                      child: Semantics(
                        button: true,
                        label: '$label: $tip',
                        excludeSemantics: true,
                        child: Material(
                          color: c.card,
                          borderRadius: BorderRadius.circular(6),
                          elevation: .5,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => _setMargin(page, key, '${math.max(0, _mm(key, page).round() + sign)}', refill: true),
                            child: SizedBox.square(dimension: 32, child: Icon(icon, size: 16, color: c.textPrimary)),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );

          Widget scopeTile(_CropScope s, String label) => Semantics(
            button: true,
            selected: _scope == s,
            child: Material(
              color: _scope == s ? c.brandTint.withValues(alpha: .6) : c.surfaceContainer.withValues(alpha: .5),
              borderRadius: BorderRadius.circular(PRadius.sm),
              child: InkWell(
                borderRadius: BorderRadius.circular(PRadius.sm),
                onTap: () => setState(() => _scope = s),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  child: Row(
                    children: [
                      Icon(_scope == s ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 18, color: _scope == s ? c.brandStrong : c.textSecondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          label,
                          style: PType.labelMd.copyWith(color: _scope == s ? c.brandStrong : c.textPrimary, fontWeight: _scope == s ? FontWeight.w600 : FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

          String tag(String side) {
            final v = _mm(side, page);
            final pct = side == 't' || side == 'b' ? (side == 't' ? _frac.top : 1 - _frac.bottom) : (side == 'l' ? _frac.left : 1 - _frac.right);
            return '${v.round()} mm (${(pct * 100).round()}%)';
          }

          // Canvas width: "fit" keeps the whole page within 52 % of the screen height.
          final canvas = LayoutBuilder(
            builder: (context, box) {
              final fit = math.min(1.0, MediaQuery.sizeOf(context).height * .52 * page.width / page.height / box.maxWidth);
              final z = (_zoom ?? fit).clamp(.4, 1.0);
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: PShadow.card(c)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(color: c.tertiary, shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: '${(_frac.width * page.width / _mmPt).round()} × ${(_frac.height * page.height / _mmPt).round()} mm',
                                          style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600),
                                        ),
                                        TextSpan(text: ' • $aspectName • ${(_frac.width * _frac.height * 100).round()}%'),
                                      ],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: PType.labelSm.copyWith(color: c.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: PShadow.card(c)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: l.woZoomOut,
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.remove_rounded, size: 16),
                              onPressed: z > .41 ? () => setState(() => _zoom = math.max(.4, z - .15)) : null,
                            ),
                            Text(
                              '${(z * 100).round()}%',
                              style: PType.labelSm.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                            ),
                            IconButton(
                              tooltip: l.woZoomIn,
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.add_rounded, size: 16),
                              onPressed: z < 1 ? () => setState(() => _zoom = math.min(1, z + .15)) : null,
                            ),
                            IconButton(
                              tooltip: l.woZoomFit,
                              visualDensity: VisualDensity.compact,
                              icon: Icon(Icons.fit_screen_outlined, size: 16, color: c.brandStrong),
                              onPressed: () => setState(() => _zoom = null),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Listener(
                    onPointerDown: (_) => setState(() => _canvasTouch = true),
                    onPointerUp: (_) => setState(() => _canvasTouch = false),
                    onPointerCancel: (_) => setState(() => _canvasTouch = false),
                    child: SizedBox(
                      width: box.maxWidth * z,
                      child: _CropCanvas(
                        doc: pdf,
                        pageIndex: _page,
                        frac: _frac,
                        aspect: _aspect,
                        onChanged: (f) => _setFrac(f, page),
                        tags: (top: '${l.cropTop}: ${tag('t')}', bottom: '${l.cropBottom}: ${tag('b')}', left: '${_mm('l', page).round()} mm', right: '${_mm('r', page).round()} mm'),
                      ),
                    ),
                  ),
                ],
              );
            },
          );

          return ToolScaffold(
            toolId: 'crop_pages',
            unsavedChanges: _frac != _initialFrame,
            title: l.toolCropPages,
            actionLabel: l.cropApplyN(n),
            actionIcon: Icons.crop_rounded,
            canRun: _frac.width > .02 && _frac.height > .02 && n > 0,
            secondaryAction: (
              label: l.recolorReset,
              icon: Icons.restart_alt_rounded,
              onPressed: () => setState(() {
                _aspect = null;
                _center = false;
                _frac = const Rect.fromLTRB(0, 0, 1, 1);
                _fill(page);
              }),
            ),
            confirm: () => showPdfNovaConfirm(context, title: l.cropConfirmTitle(n), message: l.cropInfo, confirmLabel: l.cropApply, icon: Icons.crop_rounded),
            run: (progress) async {
              progress.indeterminate(l.processingSaving);
              final bytes = await cropPdf(doc.path, _frac, pages: pages, password: password);
              return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} cropped.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            body: ListView(
              physics: _canvasTouch ? const NeverScrollableScrollPhysics() : null,
              padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
              children: [
                card([
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Icon(Icons.picture_as_pdf_outlined, size: 20, color: c.brandStrong),
                      ),
                      const SizedBox(width: 8),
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
                            Text('${l.commonPages(count)} • ${(page.width / _mmPt).round()} × ${(page.height / _mmPt).round()} mm', style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      Material(
                        color: c.surfaceContainer,
                        borderRadius: BorderRadius.circular(PRadius.sm),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(PRadius.sm),
                          onTap: _snapping ? null : () => _snap(doc.path, password, page),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _snapping ? const SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(Icons.auto_awesome, size: 16, color: c.brandStrong),
                                const SizedBox(width: 4),
                                Text(l.cropAutoSnap, style: PType.labelMd.copyWith(color: c.brandStrong)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ]),
                const SizedBox(height: 12),
                Row(
                  children: [
                    caps(l.cropWorkspace),
                    const SizedBox(width: 6),
                    StitchBadge(l.commonPageOf(_page + 1, count), tone: StitchBadgeTone.brand, pill: true),
                    const Spacer(),
                    Container(
                      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm), boxShadow: PShadow.card(c)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: l.editPrevPage,
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.chevron_left_rounded, size: 18),
                            onPressed: _page > 0
                                ? () {
                                    setState(() => _page--);
                                    _fill(pdf.pages[_page]);
                                  }
                                : null,
                          ),
                          Text(
                            'P. ${_page + 1}',
                            style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                          ),
                          IconButton(
                            tooltip: l.editNextPage,
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(Icons.chevron_right_rounded, size: 18),
                            onPressed: _page < count - 1
                                ? () {
                                    setState(() => _page++);
                                    _fill(pdf.pages[_page]);
                                  }
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.containerHigh.withValues(alpha: .7), borderRadius: BorderRadius.circular(16)),
                  child: canvas,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: caps(l.cropPresets)),
                    TextButton.icon(onPressed: () => _customRatio(page), icon: const Icon(Icons.tune_rounded, size: 14), label: Text(l.cropCustomRatio)),
                  ],
                ),
                SizedBox(
                  height: 40,
                  child: PdfNovaScrollCue(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        pill(l.cropSnap, icon: Icons.auto_fix_high_rounded, on: true, onTap: _snapping ? () {} : () => _snap(doc.path, password, page)),
                        for (final (a, label) in <(double?, String)>[(null, l.cropFreeform), (210 / 297, 'A4'), (8.5 / 11, 'US Letter'), (1, l.cropSquare)])
                          pill(
                            label,
                            icon: a == null ? Icons.crop_free_rounded : null,
                            on: false,
                            onTap: () {
                              _aspect = a;
                              _setFrac(_applyAspect(_frac, page), page);
                            },
                          ),
                        pill(
                          l.cropTrimHeaders,
                          icon: Icons.vertical_align_center_rounded,
                          onTap: () {
                            // Cuts a tenth of the page at the top and bottom (running headers, footers, page numbers).
                            _aspect = null;
                            _setFrac(Rect.fromLTRB(_frac.left, .1, _frac.right, .9), page);
                          },
                        ),
                        pill(l.cropReset, icon: Icons.fullscreen_rounded, onTap: () => _setFrac(const Rect.fromLTRB(0, 0, 1, 1), page)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                card([
                  Row(
                    children: [
                      Icon(Icons.straighten_rounded, size: 18, color: c.brandStrong),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(l.cropMargins, style: PType.titleSm.copyWith(color: c.textPrimary)),
                      ),
                      Semantics(
                        button: true,
                        toggled: _linked,
                        child: Material(
                          color: _linked ? c.brandTint : c.surfaceContainer,
                          borderRadius: BorderRadius.circular(6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(6),
                            onTap: () => setState(() => _linked = !_linked),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(_linked ? Icons.link_rounded : Icons.link_off_rounded, size: 14, color: c.brandStrong),
                                  const SizedBox(width: 4),
                                  Text(_linked ? l.cropLinked : l.cropUnlinked, style: PType.labelSm.copyWith(color: c.brandStrong)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(children: [marginCell('t', l.cropTop), const SizedBox(width: 8), marginCell('b', l.cropBottom)]),
                  const SizedBox(height: 8),
                  Row(children: [marginCell('l', l.cropLeft), const SizedBox(width: 8), marginCell('r', l.cropRight)]),
                ]),
                const SizedBox(height: 16),
                caps(l.cropScopeEngine),
                const SizedBox(height: 8),
                card([
                  Text(l.cropScope, style: PType.labelMd.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: scopeTile(_CropScope.current, '${l.cropThisPage} (P. ${_page + 1})')),
                      const SizedBox(width: 8),
                      Expanded(child: scopeTile(_CropScope.all, '${l.cropAllPages} (1–$count)')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: scopeTile(_CropScope.odd, l.cropOdd)),
                      const SizedBox(width: 8),
                      Expanded(child: scopeTile(_CropScope.even, l.cropEven)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  scopeTile(_CropScope.custom, l.designCustomRange),
                  if (_scope == _CropScope.custom) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _range,
                      keyboardType: TextInputType.visiblePassword,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-3, 5', errorText: _range.text.isNotEmpty && n == 0 ? l.rangeSyntax : null),
                    ),
                  ],
                  Divider(height: 24, color: c.divider),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.cropCenter, style: PType.titleSm.copyWith(color: c.textPrimary)),
                            Text(l.cropCenterSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      StitchToggle(
                        value: _center,
                        semanticLabel: l.cropCenter,
                        onChanged: (v) {
                          _center = v;
                          _setFrac(_frac, page);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(l.cropVector, style: PType.titleSm.copyWith(color: c.textPrimary)),
                                StitchBadge(l.cropVectorBadge, tone: StitchBadgeTone.tertiary),
                              ],
                            ),
                            Text(l.cropInfo, style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(Icons.verified_outlined, color: c.tertiary),
                    ],
                  ),
                ]),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Page preview with a draggable crop frame: drag inside to move, a corner or an edge handle to resize (corners
/// keep the locked [aspect], real width / height, when set). [tags] label the four margins on the frame.
class _CropCanvas extends StatefulWidget {
  const _CropCanvas({required this.doc, required this.pageIndex, required this.frac, required this.onChanged, this.aspect, this.tags});
  final PdfDocument doc;
  final int pageIndex;
  final Rect frac;
  final double? aspect;
  final ValueChanged<Rect> onChanged;
  final ({String top, String bottom, String left, String right})? tags;
  @override
  State<_CropCanvas> createState() => _CropCanvasState();
}

class _CropCanvasState extends State<_CropCanvas> {
  int? _grip; // 0 tl, 1 tr, 2 bl, 3 br, 4 top, 5 bottom, 6 left, 7 right, null = move
  Offset? _last; // previous drag point (page area coordinates, zoom excluded)

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final page = widget.doc.pages[widget.pageIndex];
    return AspectRatio(
      aspectRatio: page.width / page.height,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = Size(box.maxWidth, box.maxHeight);
          final f = widget.frac;
          final r = Rect.fromLTRB(f.left * size.width, f.top * size.height, f.right * size.width, f.bottom * size.height);
          final corners = [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight];
          final edges = [r.topCenter, r.bottomCenter, r.centerLeft, r.centerRight];
          Widget label(String text, {Color? color, Color? fg}) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: color ?? c.brandStrong, borderRadius: BorderRadius.circular(4), boxShadow: PShadow.card(c)),
            child: Text(
              text,
              style: PType.labelSm.copyWith(color: fg ?? Colors.white, fontWeight: FontWeight.w600, fontSize: 10),
            ),
          );
          return PinchZoomArea(
            onDragStart: (at) {
              _last = at;
              final hit = corners.indexWhere((p) => (p - at).distance < 30);
              final edge = hit >= 0 || widget.aspect != null ? -1 : edges.indexWhere((p) => (p - at).distance < 26);
              _grip = hit >= 0 ? hit : (edge >= 0 ? 4 + edge : null);
            },
            onDragEnd: () => _last = null,
            onDragUpdate: (at) {
              final delta = at - (_last ?? at);
              _last = at;
              final dx = delta.dx / size.width, dy = delta.dy / size.height;
              var n = switch (_grip) {
                0 => Rect.fromLTRB(f.left + dx, f.top + dy, f.right, f.bottom),
                1 => Rect.fromLTRB(f.left, f.top + dy, f.right + dx, f.bottom),
                2 => Rect.fromLTRB(f.left + dx, f.top, f.right, f.bottom + dy),
                3 => Rect.fromLTRB(f.left, f.top, f.right + dx, f.bottom + dy),
                4 => Rect.fromLTRB(f.left, f.top + dy, f.right, f.bottom),
                5 => Rect.fromLTRB(f.left, f.top, f.right, f.bottom + dy),
                6 => Rect.fromLTRB(f.left + dx, f.top, f.right, f.bottom),
                7 => Rect.fromLTRB(f.left, f.top, f.right + dx, f.bottom),
                _ => f.shift(Offset(dx, dy)),
              };
              final a = widget.aspect;
              if (_grip != null && _grip! < 4 && a != null) {
                // Height follows width; the corner opposite the dragged one stays put.
                final h = n.width * page.width / a / page.height;
                n = _grip! < 2 ? Rect.fromLTRB(n.left, n.bottom - h, n.right, n.bottom) : Rect.fromLTRB(n.left, n.top, n.right, n.top + h);
                if (n.top < 0 || n.bottom > 1) return;
              }
              if (_grip == null) {
                // keep the frame inside the page when moving
                n = n.shift(Offset((-n.left).clamp(0, 1) - (n.right - 1).clamp(0, 1), (-n.top).clamp(0, 1) - (n.bottom - 1).clamp(0, 1)));
              }
              n = Rect.fromLTRB(n.left.clamp(0, 1), n.top.clamp(0, 1), n.right.clamp(0, 1), n.bottom.clamp(0, 1));
              if (n.width > .05 && n.height > .05) widget.onChanged(n);
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.md(c)),
                    child: PdfPageView(document: widget.doc, pageNumber: widget.pageIndex + 1, maximumDpi: 200),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(child: CustomPaint(painter: _ShadePainter(r, c.brandStrong))),
                ),
                if (widget.aspect == null)
                  for (final (i, p) in edges.indexed)
                    Positioned(
                      left: p.dx - (i < 2 ? 9 : 3),
                      top: p.dy - (i < 2 ? 3 : 9),
                      child: IgnorePointer(
                        child: Container(
                          width: i < 2 ? 18 : 6,
                          height: i < 2 ? 6 : 18,
                          decoration: BoxDecoration(
                            color: c.brandStrong,
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                        ),
                      ),
                    ),
                for (final p in corners)
                  Positioned(
                    left: p.dx - 11,
                    top: p.dy - 11,
                    child: IgnorePointer(
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.brandStrong, width: 3),
                          boxShadow: PShadow.card(c),
                        ),
                        child: Center(
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
                          ),
                        ),
                      ),
                    ),
                  ),
                if (widget.tags case final t?) ...[
                  Positioned(
                    left: 0,
                    right: 0,
                    top: r.top - 22 < 0 ? r.top + 6 : r.top - 22,
                    child: IgnorePointer(child: Center(child: label(t.top))),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: r.bottom + 22 > size.height ? r.bottom - 22 : r.bottom + 6,
                    child: IgnorePointer(child: Center(child: label(t.bottom))),
                  ),
                  Positioned(
                    left: math.max(-8, r.left - 44),
                    top: r.center.dy - 9,
                    child: IgnorePointer(
                      child: label(t.left, color: c.card, fg: c.textPrimary),
                    ),
                  ),
                  Positioned(
                    right: math.max(-8, size.width - r.right - 44),
                    top: r.center.dy - 9,
                    child: IgnorePointer(
                      child: label(t.right, color: c.card, fg: c.textPrimary),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ShadePainter extends CustomPainter {
  _ShadePainter(this.r, this.brand);
  final Rect r;
  final Color brand;
  @override
  void paint(Canvas canvas, Size size) {
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(r);
    canvas.drawPath(outside, Paint()..color = Colors.black.withValues(alpha: .45));
    // Rule of thirds
    final grid = Paint()
      ..color = brand.withValues(alpha: .25)
      ..strokeWidth = 1;
    for (final t in const [1 / 3, 2 / 3]) {
      canvas.drawLine(Offset(r.left + r.width * t, r.top), Offset(r.left + r.width * t, r.bottom), grid);
      canvas.drawLine(Offset(r.left, r.top + r.height * t), Offset(r.right, r.top + r.height * t), grid);
    }
    canvas.drawRect(
      r,
      Paint()
        ..color = brand
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_ShadePainter old) => old.r != r;
}
