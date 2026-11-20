import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/scanner/edge_detect.dart';
import '../../core/scanner/scan_processing.dart';
import '../../core/scanner/scan_quality.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../scanner/scan_session.dart';
import 'crop_editor.dart';
import 'magic_eraser.dart';

/// Quality signals (blur, exposure, cut-off corner, steep angle, desk inside the outline) of a page's photo with its
/// current outline, off the UI thread; keyed by the page id and its outline so a corner edit re-checks.
final scanQualityProvider = FutureProvider.autoDispose.family<ScanQuality, (String pageId, String outlineKey)>((ref, a) async {
  final pg = ref.read(scanSessionProvider).pages.where((p) => p.id == a.$1).firstOrNull;
  if (pg == null) return ScanQuality.fine;
  return assessScanFile(pg.viewPath, pg.edit);
});

/// Stitch "Scan Review & Enhancement".
class ScanReviewScreen extends ConsumerStatefulWidget {
  const ScanReviewScreen({super.key});
  @override
  ConsumerState<ScanReviewScreen> createState() => _ScanReviewScreenState();
}

class _ScanReviewScreenState extends ConsumerState<ScanReviewScreen> {
  final _pager = PageController();
  int _index = 0;
  final _qualityDismissed = <String>{}; // page ids whose "Retake?" banner was closed
  final _objectsDismissed = <String>{}; // page ids whose "Finger over the page" banner was closed

  void _retake(ScanPage page, ScanMode mode) => context.push(Uri(path: '/scanner', queryParameters: {'replace': page.id, 'mode': mode.name}).toString());

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Future<void> _crop(ScanPage page) async {
    final o = await Navigator.of(context).push<PageOutline>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => CropEditor(photoPath: page.viewPath, initial: page.edit.quad, bend: page.edit.bend, options: detectOptionsFor(ref.read(scanSessionProvider).mode)),
      ),
    );
    if (o != null) ref.read(scanSessionProvider.notifier).updateEdit(page.id, (e) => e.withOutline(o.quad, o.bend));
  }

  /// Magic eraser (round 20) over the page as processed; what is painted becomes the page's erase mask.
  Future<void> _eraser(ScanPage page) async {
    final base = page.edit.untoned;
    final String path;
    try {
      path = await ref.read(scanPreviewProvider((page.viewPath, base.cacheKey, base)).future);
    } catch (_) {
      return; // the page failed to process: the preview says so
    }
    if (!mounted) return;
    final r = await showMagicEraser(context, imagePath: path, turns: page.edit.turns, base: page.edit.erase);
    if (r != null) ref.read(scanSessionProvider.notifier).updateEdit(page.id, (e) => e.withErase(r.mask));
  }

  Future<void> _delete(ScanPage page) async {
    final l = context.l10n;
    final ok = await showPdfNovaConfirm(context, title: l.scanDeletePageTitle, message: l.scanDeletePageBody, confirmLabel: l.commonDelete, destructive: true);
    if (!ok) return;
    ref.read(scanSessionProvider.notifier).remove(page.id);
    final n = ref.read(scanSessionProvider).pages.length;
    if (n == 0 && mounted) {
      context.pop();
      return;
    }
    setState(() => _index = _index.clamp(0, n - 1));
  }

  Future<void> _adjust(ScanPage page) async {
    final l = context.l10n;
    await showPdfNovaSheet<void>(
      context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final pg = ref.watch(scanSessionProvider).pages.where((p) => p.id == page.id).firstOrNull;
          if (pg == null) return const SizedBox();
          final e = pg.edit;
          void up(ScanEdit Function(ScanEdit) f) => ref.read(scanSessionProvider.notifier).updateEdit(pg.id, f);
          return PdfNovaSheetBody(
            icon: Icons.tune_rounded,
            title: l.scanAdjust,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${l.scanBrightness}: ${(e.brightness * 100).round()}', style: PType.labelLg),
                Slider(
                  value: e.brightness,
                  min: -.5,
                  max: .5,
                  divisions: 20,
                  onChanged: (v) => up((e) => e.copyWith(brightness: v)),
                ),
                Text('${l.scanContrast}: ${(e.contrast * 100).round()}%', style: PType.labelLg),
                Slider(
                  value: e.contrast,
                  min: .5,
                  max: 2,
                  divisions: 30,
                  onChanged: (v) => up((e) => e.copyWith(contrast: v)),
                ),
                // On by default (round 8 #26); off and disabled where the filter is never sharpened (Original, B&W).
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.scanSharpen),
                  value: e.sharpen && e.sharpenable,
                  onChanged: e.sharpenable ? (v) => up((e) => e.copyWith(sharpen: v)) : null,
                ),
                TextButton(onPressed: () => up((e) => e.copyWith(brightness: 0, contrast: 1, sharpen: true)), child: Text(l.scanReset)),
              ],
            ),
            primary: PdfNovaPrimaryButton(label: l.commonDone, onPressed: () => Navigator.pop(ctx)),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final session = ref.watch(scanSessionProvider);
    final pages = session.pages;
    if (pages.isEmpty) {
      return Scaffold(
        appBar: PdfNovaFlowHeader(title: l.scanReviewTitle),
        body: PdfNovaEmptyState(icon: Icons.document_scanner_outlined, title: l.scanNoPages),
      );
    }
    final i = _index.clamp(0, pages.length - 1);
    final page = pages[i];
    final qualityKey = (page.id, '${page.edit.quad.toList().map((v) => v.toStringAsFixed(3)).join(',')}|${page.edit.turns}');
    final quality = ref.watch(scanQualityProvider(qualityKey)).asData?.value;
    final filters = [
      (ScanFilter.original, l.filterOriginal, Icons.photo_camera_outlined, const Color(0xFFEA7A20)),
      (ScanFilter.enhanced, l.filterAuto, Icons.auto_fix_high_rounded, c.brand),
      (ScanFilter.document, l.filterDocument, Icons.description_outlined, const Color(0xFF0E9F6E)),
      // Round 11 #25: the quick overrides next to Auto (Original, Document, Color, Object), then B&W and Grayscale.
      (ScanFilter.color, l.filterColor, Icons.palette_outlined, const Color(0xFF06B6D4)),
      (ScanFilter.object, l.filterObject, Icons.inventory_2_outlined, const Color(0xFFD97706)),
      (ScanFilter.bw, l.filterBw, Icons.contrast_rounded, c.textPrimary), // ink in light, light ink in dark (was near-black on dark)
      (ScanFilter.grayscale, l.filterGrayscale, Icons.tonality_rounded, const Color(0xFF6B7280)),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // header
            Padding(
              // Compact header (owner, round 8 #22): [‹ Retake] [1 / 1] [Done · 1], page count on one line.
              padding: const EdgeInsetsDirectional.fromSTEB(PSpace.sm, 4, PSpace.md, 4),
              child: Row(
                children: [
                  TextButton.icon(
                    key: const Key('scan-retake'),
                    onPressed: () => _retake(page, session.mode),
                    style: TextButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 8)),
                    icon: const Icon(Icons.chevron_left_rounded, size: 20),
                    label: Text(l.scanRetake),
                  ),
                  Expanded(
                    child: Text(
                      '${i + 1} / ${pages.length}',
                      key: const Key('scan-page-count'),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      semanticsLabel: l.commonPageOf(i + 1, pages.length),
                      style: PType.titleSm.copyWith(color: c.textPrimary, fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ),
                  FilledButton(
                    onPressed: () => context.push('/scan-export'),
                    style: FilledButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 14)),
                    child: Text('${l.commonDone} · ${pages.length}', style: PType.labelLg.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            // pages
            Expanded(
              child: PageView.builder(
                controller: _pager,
                itemCount: pages.length,
                onPageChanged: (v) => setState(() => _index = v),
                itemBuilder: (_, n) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: PSpace.md),
                  child: _PagePreview(page: pages[n], quality: '${dpiFor(ref.watch(settingsProvider).scanQuality)} DPI'),
                ),
              ),
            ),
            // Non-blocking quality check: reasons to retake, with the action; the scan is never rejected.
            if (!_qualityDismissed.contains(page.id))
              ref
                  .watch(scanQualityProvider(qualityKey))
                  .maybeWhen(
                    data: (q) => q.suggestRetake
                        ? Padding(
                            padding: const EdgeInsets.fromLTRB(PSpace.md, 0, PSpace.md, 4),
                            child: Container(
                              padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
                              decoration: BoxDecoration(color: c.warningTint, borderRadius: BorderRadius.circular(PRadius.card)),
                              child: Row(
                                children: [
                                  Icon(Icons.warning_amber_rounded, size: 18, color: c.warningOn),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text('${l.scanQualityTitle} ${q.issues.map((i) => _issueLabel(l, i)).join(', ')}', style: PType.labelMd.copyWith(color: c.warningOn)),
                                  ),
                                  TextButton(onPressed: () => _retake(page, session.mode), child: Text(l.scanRetake)),
                                  IconButton(tooltip: l.commonClose, icon: const Icon(Icons.close_rounded, size: 18), onPressed: () => setState(() => _qualityDismissed.add(page.id))),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                    orElse: () => const SizedBox.shrink(),
                  ),
            // A finger, pen or clip over the paper (round 8 #29), found with high confidence: removal is offered, never
            // done by itself; once removed, Undo puts the photo back. Writing is never reported (scan_objects.dart).
            if (!_objectsDismissed.contains(page.id))
              if (quality?.objectMask case final mask?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(PSpace.md, 0, PSpace.md, 4),
                  child: Container(
                    key: const Key('scan-objects'),
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
                    decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.card)),
                    child: Row(
                      children: [
                        Icon(page.edit.erase == null ? Icons.back_hand_outlined : Icons.auto_fix_high_rounded, size: 18, color: c.brand),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            (page.edit.erase == null ? l.scanObjectsFound : l.scanObjectsRemoved)(quality!.objects.map((o) => _objectLabel(l, o.kind)).toSet().join(', ')),
                            style: PType.labelMd.copyWith(color: c.textPrimary),
                          ),
                        ),
                        TextButton(
                          onPressed: () => ref.read(scanSessionProvider.notifier).updateEdit(page.id, (e) => e.withErase(e.erase == null ? mask : null)),
                          child: Text(page.edit.erase == null ? l.scanObjectsRemove : l.commonUndo),
                        ),
                        IconButton(tooltip: l.commonClose, icon: const Icon(Icons.close_rounded, size: 18), onPressed: () => setState(() => _objectsDismissed.add(page.id))),
                      ],
                    ),
                  ),
                ),
            // Double-sided: the backs can be put in the other order if the stack was turned the other way.
            if (session.mode == ScanMode.duplex && pages.any((p) => p.side == 'back'))
              Padding(
                padding: const EdgeInsets.fromLTRB(PSpace.md, 0, PSpace.md, 4),
                child: Row(
                  children: [
                    Icon(Icons.flip_rounded, size: 18, color: c.brand),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(l.duplexReviewHint, style: PType.labelMd.copyWith(color: c.textSecondary)),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(scanSessionProvider.notifier).reverseBacks();
                        showPdfNovaSnack(context, l.duplexFixed);
                      },
                      child: Text(l.duplexFixOrder),
                    ),
                  ],
                ),
              ),
            // page strip (drag to reorder)
            if (pages.length > 1)
              SizedBox(
                height: 70,
                child: PdfNovaScrollCue(
                  child: ReorderableListView.builder(
                    proxyDecorator: pdfNovaLift(inset: const EdgeInsetsDirectional.only(end: 8), radius: 6),
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: PSpace.md, vertical: 6),
                    itemCount: pages.length,
                    onReorderItem: (a, b) {
                      ref.read(scanSessionProvider.notifier).reorder(a, b);
                      setState(() => _index = b);
                      _pager.jumpToPage(b);
                    },
                    itemBuilder: (_, n) => GestureDetector(
                      key: ValueKey(pages[n].id),
                      onTap: () => MediaQuery.disableAnimationsOf(context) ? _pager.jumpToPage(n) : _pager.animateToPage(n, duration: PMotion.base, curve: PMotion.curve),
                      child: Container(
                        width: 44,
                        margin: const EdgeInsetsDirectional.only(end: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: n == i ? c.brand : c.border, width: n == i ? 2.5 : 1),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Semantics(
                          label: l.commonPageOf(n + 1, pages.length),
                          child: Image.file(File(pages[n].photoPath), fit: BoxFit.cover, cacheWidth: 100),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            // filters
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(PSpace.margin, PSpace.sm, PSpace.sm, PSpace.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l.scanSmartFilters, style: PType.titleSm.copyWith(color: c.textPrimary)),
                  ),
                  // QA / debug builds only (round 11 #29): profile, confidence, corners, timing, colour before/after.
                  if (AppConfig.qaDiagnostics)
                    IconButton(
                      key: const Key('scanDiagnosticsButton'),
                      tooltip: 'QA: scan diagnostics',
                      icon: const Icon(Icons.info_outline_rounded, size: 20),
                      onPressed: () async {
                        final text = await scanDiagnostics(await File(page.viewPath).readAsBytes(), page.edit, confidence: page.autoDetected ? page.confidence : null);
                        if (!context.mounted) return;
                        await showDialog<void>(
                          context: context,
                          builder: (_) => AlertDialog(title: const Text('Scan diagnostics (QA)'), content: SelectableText(text)),
                        );
                      },
                    ),
                  TextButton.icon(onPressed: () => _adjust(page), icon: const Icon(Icons.tune_rounded, size: 18), label: Text(l.scanAdjust)),
                ],
              ),
            ),
            SizedBox(
              height: 80,
              child: PdfNovaScrollCue(
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: PSpace.md),
                  children: [
                    for (final (f, label, icon, color) in filters)
                      _FilterTile(
                        label: label,
                        icon: icon,
                        color: color,
                        selected: page.edit.filter == f,
                        onTap: () => ref.read(scanSessionProvider.notifier).updateEdit(page.id, (e) => e.copyWith(filter: f)),
                        onLongPress: () {
                          ref.read(scanSessionProvider.notifier).applyFilterToAll(f);
                          showPdfNovaSnack(context, l.scanFilterAppliedAll);
                        },
                      ),
                  ],
                ),
              ),
            ),
            // tools
            Container(
              margin: const EdgeInsets.fromLTRB(PSpace.md, 4, PSpace.md, 0),
              padding: const EdgeInsets.symmetric(vertical: 2),
              decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sheet)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ToolButton(icon: Icons.crop_rounded, label: l.scanCrop, onTap: () => _crop(page)),
                  _ToolButton(
                    icon: Icons.rotate_right_rounded,
                    label: l.scanRotate,
                    onTap: () => ref.read(scanSessionProvider.notifier).updateEdit(page.id, (e) => e.copyWith(turns: (e.turns + 1) % 4)),
                  ),
                  // Clean Up = local shadow / uneven-light removal (off: global white balance only); Original is untouched
                  // either way, so the button shows off for it.
                  _ToolButton(
                    icon: Icons.cleaning_services_outlined,
                    label: l.scanCleanUp,
                    active: page.edit.cleanup && page.edit.filter != ScanFilter.original,
                    onTap: () => ref.read(scanSessionProvider.notifier).updateEdit(page.id, (e) => e.copyWith(cleanup: !e.cleanup)),
                  ),
                  _ToolButton(key: const Key('scanEraserTool'), icon: Icons.auto_fix_high_outlined, label: l.scanEraser, active: page.edit.erase != null, onTap: () => _eraser(page)),
                  _ToolButton(icon: Icons.delete_outline_rounded, label: l.commonDelete, destructive: true, onTap: () => _delete(page)),
                ],
              ),
            ),
            // actions
            Padding(
              padding: const EdgeInsets.all(PSpace.md),
              child: Row(
                children: [
                  Expanded(
                    child: PdfNovaSecondaryButton(
                      label: l.scanAddPage,
                      icon: Icons.add_a_photo_outlined,
                      onPressed: () => context.push(Uri(path: '/scanner', queryParameters: {'mode': session.mode.name, 'fromReview': '1'}).toString()),
                    ),
                  ),
                  const SizedBox(width: PSpace.sm),
                  Expanded(
                    flex: 2,
                    child: PdfNovaPrimaryButton(label: l.scanExportPdf, icon: Icons.picture_as_pdf_outlined, onPressed: () => context.push('/scan-export')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _objectLabel(AppLocalizations l, ObjectKind k) => switch (k) {
  ObjectKind.finger => l.scanObjectFinger,
  ObjectKind.pen => l.scanObjectPen,
  ObjectKind.clip => l.scanObjectClip,
};

String _issueLabel(AppLocalizations l, ScanIssue i) => switch (i) {
  ScanIssue.blurry => l.scanQualityBlurry,
  ScanIssue.dark => l.scanQualityDark,
  ScanIssue.bright => l.scanQualityBright,
  ScanIssue.cutOff => l.scanQualityCutOff,
  ScanIssue.perspective => l.scanQualityPerspective,
  ScanIssue.lowConfidence => l.scanQualityLowConfidence,
  ScanIssue.border => l.scanQualityBorder,
};

class _PagePreview extends ConsumerStatefulWidget {
  const _PagePreview({required this.page, required this.quality});
  final ScanPage page;
  final String quality;

  @override
  ConsumerState<_PagePreview> createState() => _PagePreviewState();
}

class _PagePreviewState extends ConsumerState<_PagePreview> {
  bool _original = false; // press and hold: the unprocessed photo, to compare
  bool _hint = true; // floating gesture hint over the page; gone after the first touch (owner, round 8 #25)

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final page = widget.page, quality = widget.quality;
    // Processed without brightness / contrast; those are drawn live as a colour matrix (round 8 #28).
    final base = page.edit.untoned;
    final preview = ref.watch(scanPreviewProvider((page.viewPath, base.cacheKey, base)));
    final toned = !_original && (page.edit.brightness != 0 || page.edit.contrast != 1);
    return Container(
      decoration: BoxDecoration(color: c.brandTint.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sheet)),
      padding: const EdgeInsets.all(PSpace.md),
      child: Column(
        children: [
          Row(
            children: [
              if (page.autoDetected && page.edit.quad.maxCornerDistance(Quad.full) > .01) PdfNovaTag(l.scanAutoRectified, icon: Icons.auto_awesome, tone: TagTone.ai),
              const Spacer(),
              PdfNovaTag(page.side == null ? quality : (page.side == 'front' ? l.scanIdFrontLabel : l.scanIdBackLabel), icon: Icons.circle, tone: TagTone.success),
            ],
          ),
          const SizedBox(height: PSpace.sm),
          Expanded(
            child: preview.when(
              data: (path) => Listener(
                onPointerDown: (_) => _hint ? setState(() => _hint = false) : null,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: GestureDetector(
                        onLongPressStart: (_) => setState(() => _original = true),
                        onLongPressEnd: (_) => setState(() => _original = false),
                        child: InteractiveViewer(
                          maxScale: 5,
                          child: Center(
                            child: Container(
                              decoration: BoxDecoration(boxShadow: PShadow.modal(c)),
                              child: toned
                                  ? ColorFiltered(
                                      key: const Key('scan-tone-preview'),
                                      colorFilter: ColorFilter.matrix(page.edit.toneMatrix),
                                      child: Image.file(File(path), gaplessPlayback: true),
                                    )
                                  : Image.file(File(_original ? page.viewPath : path), gaplessPlayback: true),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 8,
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: _hint ? 1 : 0,
                          duration: PMotion.base,
                          child: Center(
                            child: Container(
                              key: const Key('scan-gesture-hint'),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(color: Colors.black.withValues(alpha: .55), borderRadius: BorderRadius.circular(PRadius.pill)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.pinch_outlined, size: 14, color: Colors.white),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '${l.scanPinchHint} • ${l.scanHoldCompare}',
                                      maxLines: 2,
                                      textAlign: TextAlign.center,
                                      style: PType.labelSm.copyWith(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              loading: () => Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(opacity: .35, child: Image.file(File(page.viewPath), cacheWidth: 600)),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: PSpace.sm),
                      Text(l.scanProcessing, style: PType.labelLg.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ],
              ),
              // The original photo is kept; the user can move the corners and the preview is rebuilt.
              error: (e, _) => PdfNovaErrorState(title: l.errTitle, message: l.scanProcessFailed),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterTile extends StatelessWidget {
  const _FilterTile({required this.label, required this.icon, required this.color, required this.selected, required this.onTap, this.onLongPress});
  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Pressable(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(PRadius.card),
        child: SizedBox(
          width: 68,
          child: Column(
            children: [
              AnimatedContainer(
                duration: PMotion.fast,
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: selected ? c.card : color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(PRadius.card + 2),
                  border: Border.all(color: selected ? c.brand : Colors.transparent, width: 2),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PType.labelSm.copyWith(color: selected ? c.brand : c.textSecondary, fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({super.key, required this.icon, required this.label, required this.onTap, this.destructive = false, this.active = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final fg = destructive ? c.error : (active ? c.brand : c.textPrimary);
    return Semantics(
      button: true,
      selected: active,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      // Icon only (owner, round 8 #23): the name is the tooltip / long press and the screen-reader label; 48 dp target.
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: 26,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: destructive ? c.errorTint : (active ? c.brandTint : c.card), shape: BoxShape.circle),
              child: Icon(icon, color: fg, size: 20),
            ),
          ),
        ),
      ),
    );
  }
}
