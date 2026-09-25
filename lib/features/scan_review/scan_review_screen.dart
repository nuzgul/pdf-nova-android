import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/scanner/edge_detect.dart';
import '../../core/scanner/scan_processing.dart';
import '../../core/utilities/l10n_x.dart';
import '../scanner/scan_session.dart';
import 'crop_editor.dart';

/// Stitch "Scan Review & Enhancement".
class ScanReviewScreen extends ConsumerStatefulWidget {
  const ScanReviewScreen({super.key});
  @override
  ConsumerState<ScanReviewScreen> createState() => _ScanReviewScreenState();
}

class _ScanReviewScreenState extends ConsumerState<ScanReviewScreen> {
  final _pager = PageController();
  int _index = 0;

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

  Future<void> _delete(ScanPage page) async {
    final l = context.l10n;
    final ok = await showPaperlyConfirm(context, title: l.scanDeletePageTitle, message: l.scanDeletePageBody, confirmLabel: l.commonDelete, destructive: true);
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
    await showPaperlySheet<void>(
      context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final pg = ref.watch(scanSessionProvider).pages.where((p) => p.id == page.id).firstOrNull;
          if (pg == null) return const SizedBox();
          final e = pg.edit;
          void up(ScanEdit Function(ScanEdit) f) => ref.read(scanSessionProvider.notifier).updateEdit(pg.id, f);
          return PaperlySheetBody(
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
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.scanSharpen),
                  value: e.sharpen,
                  onChanged: (v) => up((e) => e.copyWith(sharpen: v)),
                ),
                TextButton(onPressed: () => up((e) => e.copyWith(brightness: 0, contrast: 1, sharpen: false)), child: Text(l.scanReset)),
              ],
            ),
            primary: PaperlyPrimaryButton(label: l.commonDone, onPressed: () => Navigator.pop(ctx)),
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
        appBar: PaperlyFlowHeader(title: l.scanReviewTitle),
        body: PaperlyEmptyState(icon: Icons.document_scanner_outlined, title: l.scanNoPages),
      );
    }
    final i = _index.clamp(0, pages.length - 1);
    final page = pages[i];
    final filters = [
      (ScanFilter.original, l.filterOriginal, Icons.photo_camera_outlined, const Color(0xFFEA7A20)),
      (ScanFilter.enhanced, l.filterAuto, Icons.auto_fix_high_rounded, c.brand),
      (ScanFilter.document, l.filterDocument, Icons.description_outlined, const Color(0xFF0E9F6E)),
      (ScanFilter.bw, l.filterBw, Icons.contrast_rounded, const Color(0xFF171B26)),
      (ScanFilter.grayscale, l.filterGrayscale, Icons.tonality_rounded, const Color(0xFF6B7280)),
      (ScanFilter.color, l.filterColor, Icons.palette_outlined, const Color(0xFF06B6D4)),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // header
            Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, PSpace.sm),
              child: Row(
                children: [
                  PaperlySecondaryButton(
                    label: l.scanRetake,
                    icon: Icons.chevron_left_rounded,
                    expand: false,
                    onPressed: () => context.push(Uri(path: '/scanner', queryParameters: {'replace': page.id, 'mode': session.mode.name}).toString()),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(l.commonPageOf(i + 1, pages.length), style: PType.headlineSm.copyWith(color: c.textPrimary)),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var d = 0; d < pages.length.clamp(0, 8); d++)
                              AnimatedContainer(
                                duration: PMotion.fast,
                                margin: const EdgeInsets.symmetric(horizontal: 3),
                                width: d == i ? 22 : 7,
                                height: 7,
                                decoration: BoxDecoration(color: d == i ? c.brand : c.containerHigh, borderRadius: BorderRadius.circular(PRadius.pill)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () => context.push('/scan-export'),
                    style: FilledButton.styleFrom(shape: const StadiumBorder(), minimumSize: const Size(0, 48), padding: const EdgeInsets.symmetric(horizontal: 18)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l.commonDone, style: PType.titleMd.copyWith(color: Colors.white)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(PRadius.pill)),
                          child: Text('${pages.length}', style: PType.labelLg.copyWith(color: Colors.white)),
                        ),
                      ],
                    ),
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
            // page strip (drag to reorder)
            if (pages.length > 1)
              SizedBox(
                height: 70,
                child: ReorderableListView.builder(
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
                    onTap: () => _pager.animateToPage(n, duration: PMotion.base, curve: PMotion.curve),
                    child: Container(
                      width: 44,
                      margin: const EdgeInsets.only(right: 8),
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
            // filters
            Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.sm, PSpace.sm, PSpace.sm),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l.scanSmartFilters, style: PType.headlineSm.copyWith(color: c.textPrimary)),
                  ),
                  TextButton.icon(onPressed: () => _adjust(page), icon: const Icon(Icons.tune_rounded, size: 18), label: Text(l.scanAdjust)),
                ],
              ),
            ),
            SizedBox(
              height: 104,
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
                        showPaperlySnack(context, l.scanFilterAppliedAll);
                      },
                    ),
                ],
              ),
            ),
            // tools
            Container(
              margin: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, 0),
              padding: const EdgeInsets.symmetric(vertical: 8),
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
                  _ToolButton(
                    icon: Icons.cleaning_services_outlined,
                    label: l.scanCleanUp,
                    active: page.edit.cleanup,
                    onTap: () => ref.read(scanSessionProvider.notifier).updateEdit(page.id, (e) => e.copyWith(cleanup: !e.cleanup)),
                  ),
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
                    child: PaperlySecondaryButton(
                      label: l.scanAddPage,
                      icon: Icons.add_a_photo_outlined,
                      onPressed: () => context.push(Uri(path: '/scanner', queryParameters: {'mode': session.mode.name, 'fromReview': '1'}).toString()),
                    ),
                  ),
                  const SizedBox(width: PSpace.sm),
                  Expanded(
                    flex: 2,
                    child: PaperlyPrimaryButton(label: l.scanExportPdf, icon: Icons.picture_as_pdf_outlined, onPressed: () => context.push('/scan-export')),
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

class _PagePreview extends ConsumerStatefulWidget {
  const _PagePreview({required this.page, required this.quality});
  final ScanPage page;
  final String quality;

  @override
  ConsumerState<_PagePreview> createState() => _PagePreviewState();
}

class _PagePreviewState extends ConsumerState<_PagePreview> {
  bool _original = false; // press and hold: the unprocessed photo, to compare

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final page = widget.page, quality = widget.quality;
    final preview = ref.watch(scanPreviewProvider((page.viewPath, page.edit.cacheKey, page.edit)));
    return Container(
      decoration: BoxDecoration(color: c.brandTint.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sheet)),
      padding: const EdgeInsets.all(PSpace.md),
      child: Column(
        children: [
          Row(
            children: [
              if (page.autoDetected && page.edit.quad.maxCornerDistance(Quad.full) > .01) PaperlyTag(l.scanAutoRectified, icon: Icons.auto_awesome, tone: TagTone.ai),
              const Spacer(),
              PaperlyTag(page.side == null ? quality : (page.side == 'front' ? l.scanIdFrontLabel : l.scanIdBackLabel), icon: Icons.circle, tone: TagTone.success),
            ],
          ),
          const SizedBox(height: PSpace.sm),
          Expanded(
            child: preview.when(
              data: (path) => GestureDetector(
                onLongPressStart: (_) => setState(() => _original = true),
                onLongPressEnd: (_) => setState(() => _original = false),
                child: InteractiveViewer(
                  maxScale: 5,
                  child: Center(
                    child: Container(
                      decoration: BoxDecoration(boxShadow: PShadow.modal(c)),
                      child: Image.file(File(_original ? page.viewPath : path), gaplessPlayback: true),
                    ),
                  ),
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
              error: (e, _) => PaperlyErrorState(title: l.errTitle, message: l.scanProcessFailed),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.pinch_outlined, size: 16, color: c.textTertiary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '${l.scanPinchHint} • ${l.scanHoldCompare}',
                  textAlign: TextAlign.center,
                  style: PType.labelMd.copyWith(color: c.textTertiary),
                ),
              ),
            ],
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
      child: Pressable(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(PRadius.card),
        child: SizedBox(
          width: 86,
          child: Column(
            children: [
              AnimatedContainer(
                duration: PMotion.fast,
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: selected ? c.card : color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(PRadius.card + 2),
                  border: Border.all(color: selected ? c.brand : Colors.transparent, width: 3),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PType.labelMd.copyWith(color: selected ? c.brand : c.textSecondary, fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({required this.icon, required this.label, required this.onTap, this.destructive = false, this.active = false});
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
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: destructive ? c.errorTint : (active ? c.brandTint : c.card), shape: BoxShape.circle),
                child: Icon(icon, color: fg),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: PType.labelMd.copyWith(color: fg, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
