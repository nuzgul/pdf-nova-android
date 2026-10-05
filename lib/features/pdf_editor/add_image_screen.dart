import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/utilities/l10n_x.dart';
import '../image_to_pdf/image_to_pdf_screen.dart' show pickImagesToWork;
import '../page_organizer/page_grid.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import 'edit_items.dart';
import 'editor_workspace.dart' show annotateColorName, colorSwatches;
import 'page_edit_canvas.dart';

/// Stitch "Add Image Studio" (design_reference/v2/add_image.png): the page with the picture (handles, size, centre
/// snapping, rotate · crop · duplicate · delete under it, zoom), the picture card with Replace, opacity, corner
/// rounding, border, blend mode, arrangement and page alignment; "Discard" / "Flatten & embed image".
class AddImageScreen extends ConsumerStatefulWidget {
  const AddImageScreen({super.key, required this.docId, this.pickOnOpen = true, this.imagePath});
  final String docId;
  final bool pickOnOpen;
  final String? imagePath; // a picture to place at once (another screen's result); no picker then
  @override
  ConsumerState<AddImageScreen> createState() => _AddImageScreenState();
}

class _AddImageScreenState extends ConsumerState<AddImageScreen> {
  final _history = EditHistory();
  final _viewport = TransformationController();
  final _info = <String, ({int bytes, int w, int h})>{};
  int _page = 0;
  String? _selected;
  String? _focus; // "Fit image": the view zooms to it
  bool _snap = true;
  bool _canvasTouch = false;

  static const _borderColors = [0xFFFFFFFF, 0xFF3525CD, 0xFFDC2626];

  @override
  void initState() {
    super.initState();
    if (widget.imagePath != null || widget.pickOnOpen) WidgetsBinding.instance.addPostFrameCallback((_) => _add(widget.imagePath));
  }

  @override
  void dispose() {
    _viewport.dispose();
    super.dispose();
  }

  ImageItem? get _sel => _history.items.whereType<ImageItem>().where((i) => i.id == _selected).firstOrNull;

  List<ImageItem> get _onPage => [
    for (final i in _history.items.whereType<ImageItem>())
      if (i.page == _page) i,
  ];

  void _set(ImageItem next) => setState(() => _history.replace(next));

  Future<({int bytes, int w, int h})> _infoOf(String path) async {
    if (_info[path] case final i?) return i;
    final bytes = await File(path).readAsBytes();
    final im = await decodeImageFromList(bytes);
    final r = (bytes: bytes.length, w: im.width, h: im.height);
    im.dispose();
    return _info[path] = r;
  }

  Future<void> _add([String? path]) async {
    final paths = path != null ? [path] : await pickImagesToWork(context, ref);
    if (paths.isEmpty || !mounted) return;
    final info = await _infoOf(paths.first);
    if (!mounted) return;
    final w = 180.0, h = w * info.h / info.w;
    final item = ImageItem(page: _page, box: Rect.fromLTWH(60, 80, w, h), path: paths.first);
    setState(() {
      _history.add(item);
      _selected = item.id;
    });
  }

  Future<void> _swap(ImageItem it) async {
    final paths = await pickImagesToWork(context, ref);
    if (paths.isEmpty || !mounted) return;
    final info = await _infoOf(paths.first);
    if (mounted) _set(it.swapped(paths.first, info.w / info.h));
  }

  Future<void> _crop(ImageItem it) async {
    final info = await _infoOf(it.path);
    if (!mounted) return;
    final r = await showPdfNovaSheet<Rect>(
      context,
      builder: (ctx) => _CropSheet(path: it.path, initial: it.crop, aspect: info.w / info.h),
    );
    if (r != null && mounted) _set(it.cropped(r, info.w / info.h));
  }

  void _align(ImageItem it, PdfPage page, {double? x, double? y}) {
    final b = it.box;
    final dx = x == null ? 0.0 : x * (page.width - b.width) - b.left;
    final dy = y == null ? 0.0 : y * (page.height - b.height) - b.top;
    _set(it.moved(Offset(dx, dy)));
  }

  /// To the very top / bottom of this page's stack.
  void _toEdge(ImageItem it, int dir) => setState(() {
    for (var n = 0; n < _history.items.length; n++) {
      final before = _history.items;
      _history.reorder(it.id, dir);
      if (identical(before, _history.items)) break;
    }
  });

  static String _size(int bytes) => bytes >= 1 << 20 ? '${(bytes / (1 << 20)).toStringAsFixed(1)} MB' : '${(bytes / 1024).ceil()} KB';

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
          final sel = _sel;
          final onPage = _onPage;

          Widget card(List<Widget> children) => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), boxShadow: PShadow.card(c)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          );

          Widget title(String text, {String? trailing}) => Row(
            children: [
              Expanded(
                child: Text(text, style: PType.titleMd.copyWith(color: c.textPrimary)),
              ),
              if (trailing != null) Text(trailing, style: PType.labelMd.copyWith(color: c.textSecondary)),
            ],
          );

          Widget cell(String label, bool on, VoidCallback onTap) => Semantics(
            button: true,
            selected: on,
            child: Material(
              color: on ? c.brandTint : c.surfaceContainer.withValues(alpha: .6),
              borderRadius: BorderRadius.circular(PRadius.sm),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(PRadius.sm),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: PType.labelMd.copyWith(color: on ? c.brandStrong : c.textPrimary, fontWeight: on ? FontWeight.w600 : FontWeight.w500),
                  ),
                ),
              ),
            ),
          );

          Widget smallBtn(String label, VoidCallback? onTap) => Material(
            color: c.card,
            borderRadius: BorderRadius.circular(PRadius.sm),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(PRadius.sm),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Text(
                  label,
                  style: PType.labelMd.copyWith(color: onTap == null ? c.textTertiary : c.textPrimary, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          );

          final bar = sel == null
              ? null
              : Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: PShadow.md(c)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l.organizeRotateRight,
                        icon: Icon(Icons.rotate_right_rounded, color: c.textPrimary),
                        onPressed: () => _set(sel.rotated()),
                      ),
                      IconButton(
                        tooltip: l.imgCrop,
                        icon: Icon(Icons.crop_rounded, color: c.textPrimary),
                        onPressed: () => _crop(sel),
                      ),
                      IconButton(
                        tooltip: l.organizeDuplicate,
                        icon: Icon(Icons.copy_rounded, color: c.textPrimary),
                        onPressed: () => setState(() => _selected = _history.duplicate(sel.id).id),
                      ),
                      IconButton(
                        tooltip: l.commonDelete,
                        icon: Icon(Icons.delete_outline_rounded, color: c.error),
                        onPressed: () => setState(() {
                          _history.remove(sel.id);
                          _selected = null;
                        }),
                      ),
                    ],
                  ),
                );

          final canvas = Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.containerHigh.withValues(alpha: .7), borderRadius: BorderRadius.circular(16), boxShadow: PShadow.card(c)),
            child: Column(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: math.min(560, MediaQuery.sizeOf(context).height * .6)),
                  child: AspectRatio(
                    aspectRatio: page.width / page.height,
                    child: Builder(
                      builder: (context) {
                        return Listener(
                          onPointerDown: (_) => setState(() => _canvasTouch = true),
                          onPointerUp: (_) => setState(() => _canvasTouch = false),
                          onPointerCancel: (_) => setState(() => _canvasTouch = false),
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.md(c)),
                            child: PageEditCanvas(
                              doc: pdf,
                              pageIndex: _page,
                              history: _history,
                              onChanged: () => setState(() {}),
                              tool: CanvasTool.select,
                              style: const ToolStyle(),
                              selectedId: _selected,
                              onSelect: (id) => setState(() {
                                _selected = id;
                                _focus = null;
                              }),
                              viewport: _viewport,
                              focusId: _focus,
                              snap: _snap,
                              sizeLabel: true,
                              selectionBar: bar,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.zoom_in_rounded, size: 18, color: c.brandStrong),
                    const SizedBox(width: 4),
                    Expanded(
                      child: ListenableBuilder(
                        listenable: _viewport,
                        builder: (context, _) => Text(
                          l.imgZoom((_viewport.value.getMaxScaleOnAxis() * 100).round()),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PType.labelMd.copyWith(color: c.textSecondary),
                        ),
                      ),
                    ),
                    smallBtn(
                      l.imgResetView,
                      () => setState(() {
                        _focus = null;
                        _viewport.value = Matrix4.identity();
                      }),
                    ),
                    const SizedBox(width: 6),
                    smallBtn(l.imgFitImage, sel == null ? null : () => setState(() => _focus = sel.id)),
                  ],
                ),
              ],
            ),
          );

          final info = sel == null ? null : _info[sel.path];
          if (sel != null && info == null) _infoOf(sel.path).then((_) => mounted ? setState(() {}) : null);

          return ToolScaffold(
            toolId: 'add_image',
            title: l.imgStudio,
            unsavedChanges: _history.items.isNotEmpty,
            actions: [PdfNovaIconButton(icon: Icons.add_photo_alternate_outlined, tooltip: l.toolAddImage, onPressed: () => _add())],
            actionLabel: l.imgEmbed,
            actionIcon: Icons.lock_outline_rounded,
            canRun: _history.items.isNotEmpty,
            secondaryAction: (
              label: l.imgDiscard,
              icon: Icons.close_rounded,
              onPressed: () async {
                if (_history.items.isNotEmpty) {
                  final ok = await showPdfNovaConfirm(context, title: l.imgDiscardTitle, message: l.imgDiscardBody, confirmLabel: l.imgDiscard, icon: Icons.delete_outline_rounded);
                  if (ok != true || !mounted) return;
                  setState(() => _history.set(const []));
                }
                if (context.mounted) context.pop();
              },
            ),
            run: (progress) async {
              progress.indeterminate(l.processingSaving);
              final bytes = await applyEdits(doc.path, _history.items, password: password);
              return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} with image.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            body: ListView(
              physics: _canvasTouch ? const NeverScrollableScrollPhysics() : null,
              padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(PRadius.pill),
                    onTap: () async {
                      final v = await pickPageSheet(context, pdf, _page);
                      if (v != null && mounted) {
                        setState(() {
                          _page = v;
                          _selected = null;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.pill)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.picture_as_pdf_outlined, size: 18, color: c.brandStrong),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${doc.displayName} • ${l.commonPageOf(_page + 1, pdf.pages.length)} • ${_size(doc.sizeBytes)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.labelMd.copyWith(color: c.textPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    button: true,
                    toggled: _snap,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(PRadius.pill),
                      onTap: () => setState(() => _snap = !_snap),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: c.tertiary.withValues(alpha: .10), borderRadius: BorderRadius.circular(PRadius.pill)),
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
                              child: Text(
                                '${l.imgActive(onPage.length)} • ${_snap ? l.imgSnapOn : l.imgSnapOff}',
                                style: PType.labelMd.copyWith(color: c.tertiary, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                canvas,
                const SizedBox(height: 12),
                if (sel == null)
                  card([
                    Text(onPage.isEmpty ? l.imgNone : l.imgTapToEdit, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                    const SizedBox(height: 12),
                    PdfNovaSecondaryButton(label: l.toolAddImage, icon: Icons.add_photo_alternate_outlined, onPressed: () => _add()),
                  ])
                else ...[
                  card([
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(PRadius.sm),
                          child: Container(
                            width: 56,
                            height: 56,
                            color: c.surfaceContainer,
                            child: Image.file(File(sel.path), fit: BoxFit.cover, cacheWidth: 160),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.basename(sel.path),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.titleMd.copyWith(color: c.textPrimary),
                              ),
                              if (info != null)
                                Text(
                                  '${_size(info.bytes)} • ${p.extension(sel.path).replaceFirst('.', '').toUpperCase()} • ${info.w}×${info.h} px',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PType.bodySm.copyWith(color: c.textSecondary),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Material(
                          color: c.brandTint,
                          borderRadius: BorderRadius.circular(PRadius.card),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(PRadius.card),
                            onTap: () => _swap(sel),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.swap_horiz_rounded, size: 20, color: c.brandStrong),
                                  const SizedBox(width: 4),
                                  Text(
                                    l.imgSwap,
                                    style: PType.labelMd.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ]),
                  const SizedBox(height: 12),
                  card([
                    Row(
                      children: [
                        Expanded(
                          child: Text(l.designOpacity, style: PType.titleMd.copyWith(color: c.textPrimary)),
                        ),
                        Text('${(sel.opacity * 100).round()}%', style: PType.titleSm.copyWith(color: c.brandStrong)),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 8,
                        activeTrackColor: c.brandTint,
                        inactiveTrackColor: c.brandTint,
                        thumbColor: c.brandStrong,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                      ),
                      child: Slider(
                        value: sel.opacity.clamp(.1, 1),
                        min: .1,
                        onChangeStart: (_) => _history.beginGesture(),
                        onChanged: (v) => setState(() => _history.liveReplace(sel.withOpacity((v * 100).roundToDouble() / 100))),
                        onChangeEnd: (_) => setState(_history.endGesture),
                      ),
                    ),
                    const SizedBox(height: 4),
                    title(l.imgCorners, trailing: sel.circle ? l.imgCircle : (sel.radius == 0 ? l.imgSquare : l.imgRounded(sel.radius.round()))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final (i, (label, radius, circle)) in [(l.imgSquare, 0.0, false), ('12 pt', 12.0, false), ('24 pt', 24.0, false), (l.imgCircle, 0.0, true)].indexed) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: cell(label, sel.circle == circle && (circle || sel.radius == radius), () => _set(sel.styled(radius: radius, circle: circle))),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.imgBorder, style: PType.titleMd.copyWith(color: c.textPrimary)),
                              Text(
                                sel.borderColor == 0 ? l.imgBorderNone : '${sel.borderWidth.round()} pt • ${annotateColorName(l, sel.borderColor)}',
                                style: PType.bodySm.copyWith(color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        for (final col in [0, ..._borderColors])
                          Semantics(
                            button: true,
                            selected: sel.borderColor == col,
                            label: col == 0 ? l.imgBorderNone : annotateColorName(l, col),
                            excludeSemantics: true,
                            child: InkResponse(
                              radius: 22,
                              onTap: () => _set(sel.styled(borderColor: col)),
                              child: SizedBox.square(
                                dimension: 40,
                                child: Center(
                                  child: Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: col == 0 ? c.card : Color(col),
                                      shape: BoxShape.circle,
                                      boxShadow: PShadow.card(c),
                                      border: Border.all(color: sel.borderColor == col ? c.brandStrong : c.border, width: sel.borderColor == col ? 2.5 : 1),
                                    ),
                                    child: col == 0 ? Icon(Icons.block_rounded, size: 16, color: c.textTertiary) : null,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        Semantics(
                          button: true,
                          label: l.annCustomColor,
                          excludeSemantics: true,
                          child: InkResponse(
                            radius: 22,
                            onTap: () async {
                              final v = await showPdfNovaSheet<int>(
                                context,
                                builder: (ctx) => PdfNovaSheetBody(icon: Icons.colorize_outlined, title: l.imgBorder, child: colorSwatches(ctx, sel.borderColor, (v) => Navigator.pop(ctx, v))),
                              );
                              if (v != null && mounted) _set(sel.styled(borderColor: v));
                            },
                            child: SizedBox.square(
                              dimension: 40,
                              child: Center(
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(color: c.surfaceContainer, shape: BoxShape.circle),
                                  child: Icon(Icons.colorize_outlined, size: 16, color: c.textPrimary),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (sel.borderColor != 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final (i, w) in const [1.0, 2.0, 4.0].indexed) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(child: cell('${w.round()} pt', sel.borderWidth == w, () => _set(sel.styled(borderWidth: w)))),
                          ],
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    title(l.imgBlend),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final b in ImageBlend.values)
                          Semantics(
                            button: true,
                            selected: sel.blend == b,
                            child: Material(
                              color: sel.blend == b ? c.brandStrong : c.surfaceContainer.withValues(alpha: .6),
                              borderRadius: BorderRadius.circular(PRadius.sm),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(PRadius.sm),
                                onTap: () => _set(sel.styled(blend: b)),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  child: Text(switch (b) {
                                    ImageBlend.normal => l.imgBlendNormal,
                                    ImageBlend.multiply => l.imgBlendMultiply,
                                    ImageBlend.darken => l.imgBlendDarken,
                                    ImageBlend.screen => l.imgBlendScreen,
                                    ImageBlend.overlay => l.imgBlendOverlay,
                                  }, style: PType.labelMd.copyWith(color: sel.blend == b ? Colors.white : c.textPrimary, fontWeight: FontWeight.w500)),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ]),
                  const SizedBox(height: 12),
                  card([
                    title(l.imgArrange),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: PdfNovaSecondaryButton(label: l.imgToFront, icon: Icons.flip_to_front_rounded, onPressed: () => _toEdge(sel, 1)),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: PdfNovaSecondaryButton(label: l.imgToBack, icon: Icons.flip_to_back_rounded, onPressed: () => _toEdge(sel, -1)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(tooltip: l.alignLeft, icon: const Icon(Icons.align_horizontal_left_rounded), onPressed: () => _align(sel, page, x: 0)),
                          IconButton(tooltip: l.alignCenter, icon: const Icon(Icons.align_horizontal_center_rounded), onPressed: () => _align(sel, page, x: .5)),
                          IconButton(tooltip: l.alignRight, icon: const Icon(Icons.align_horizontal_right_rounded), onPressed: () => _align(sel, page, x: 1)),
                          SizedBox(height: 24, child: VerticalDivider(width: 1, color: c.border)),
                          IconButton(tooltip: l.imgAlignTop, icon: const Icon(Icons.align_vertical_top_rounded), onPressed: () => _align(sel, page, y: 0)),
                          IconButton(tooltip: l.imgAlignMiddle, icon: const Icon(Icons.align_vertical_center_rounded), onPressed: () => _align(sel, page, y: .5)),
                          IconButton(tooltip: l.imgAlignBottom, icon: const Icon(Icons.align_vertical_bottom_rounded), onPressed: () => _align(sel, page, y: 1)),
                        ],
                      ),
                    ),
                  ]),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Drag the frame's corners (or the frame itself) over the picture; returns the kept part as fractions.
class _CropSheet extends StatefulWidget {
  const _CropSheet({required this.path, required this.initial, required this.aspect});
  final String path;
  final Rect initial;
  final double aspect;
  @override
  State<_CropSheet> createState() => _CropSheetState();
}

class _CropSheetState extends State<_CropSheet> {
  late Rect _r = widget.initial;
  int? _corner; // 0 tl, 1 tr, 2 br, 3 bl; null = move

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return PdfNovaSheetBody(
      icon: Icons.crop_rounded,
      title: l.imgCrop,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .5),
        child: AspectRatio(
          aspectRatio: widget.aspect,
          child: LayoutBuilder(
            builder: (context, box) {
              final size = box.biggest;
              Rect px(Rect r) => Rect.fromLTRB(r.left * size.width, r.top * size.height, r.right * size.width, r.bottom * size.height);
              final f = px(_r);
              final corners = [f.topLeft, f.topRight, f.bottomRight, f.bottomLeft];
              return GestureDetector(
                onPanStart: (d) {
                  final hit = corners.indexWhere((q) => (q - d.localPosition).distance < 28);
                  _corner = hit < 0 ? null : hit;
                },
                onPanUpdate: (d) => setState(() {
                  final dx = d.delta.dx / size.width, dy = d.delta.dy / size.height;
                  const min = .08;
                  var r = _r;
                  switch (_corner) {
                    case 0:
                      r = Rect.fromLTRB(math.min(r.left + dx, r.right - min), math.min(r.top + dy, r.bottom - min), r.right, r.bottom);
                    case 1:
                      r = Rect.fromLTRB(r.left, math.min(r.top + dy, r.bottom - min), math.max(r.right + dx, r.left + min), r.bottom);
                    case 2:
                      r = Rect.fromLTRB(r.left, r.top, math.max(r.right + dx, r.left + min), math.max(r.bottom + dy, r.top + min));
                    case 3:
                      r = Rect.fromLTRB(math.min(r.left + dx, r.right - min), r.top, r.right, math.max(r.bottom + dy, r.top + min));
                    default:
                      final sx = dx.clamp(-r.left, 1 - r.right), sy = dy.clamp(-r.top, 1 - r.bottom);
                      r = r.shift(Offset(sx, sy));
                  }
                  _r = Rect.fromLTRB(r.left.clamp(0, 1), r.top.clamp(0, 1), r.right.clamp(0, 1), r.bottom.clamp(0, 1));
                }),
                child: Stack(
                  children: [
                    Positioned.fill(child: Image.file(File(widget.path), fit: BoxFit.fill)),
                    Positioned.fill(child: CustomPaint(painter: _CropShade(f, c.brandStrong))),
                    for (final q in corners)
                      Positioned(
                        left: q.dx - 9,
                        top: q.dy - 9,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.brandStrong, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
      primary: PdfNovaPrimaryButton(label: l.commonApply, onPressed: () => Navigator.pop(context, _r)),
      secondary: PdfNovaSecondaryButton(label: l.imgCropReset, onPressed: () => setState(() => _r = fullCrop)),
    );
  }
}

class _CropShade extends CustomPainter {
  _CropShade(this.frame, this.color);
  final Rect frame;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final shade = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(frame);
    canvas.drawPath(shade, Paint()..color = Colors.black.withValues(alpha: .45));
    canvas.drawRect(
      frame,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_CropShade o) => o.frame != frame;
}
