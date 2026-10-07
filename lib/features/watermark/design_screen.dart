import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../page_organizer/page_grid.dart';
import '../pdf_editor/edit_items.dart' show rotationFor;
import '../pdf_editor/editor_workspace.dart' show colorSwatches;
import '../pdf_editor/object_controls.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import '../tools/workspace_ui.dart';

part 'design_layouts.dart';

const _red = 0xFFDC2626, _gray = 0xFF6B7280, _indigo = 0xFF4F46E5, _green = 0xFF059669, _ink = 0xFF171B26, _amber = 0xFFD97706;

enum _Scope { all, skipFirst, firstOnly, custom, current }

enum _StampGroup { all, status, legal, financial, custom }

/// A stamp preset: text, colour, icon and group (Stitch "Audit Stamps" tiles).
typedef _StampPreset = ({String text, int color, IconData icon, _StampGroup group});

const _stampPresets = <_StampPreset>[
  (text: 'APPROVED', color: _green, icon: Icons.check_circle_outline_rounded, group: _StampGroup.status),
  (text: 'RECEIVED', color: _indigo, icon: Icons.move_to_inbox_outlined, group: _StampGroup.status),
  (text: 'REVIEWED', color: _indigo, icon: Icons.fact_check_outlined, group: _StampGroup.status),
  (text: 'REJECTED', color: _red, icon: Icons.cancel_outlined, group: _StampGroup.status),
  (text: 'DRAFT', color: _gray, icon: Icons.draw_outlined, group: _StampGroup.status),
  (text: 'CONFIDENTIAL', color: _red, icon: Icons.lock_outline_rounded, group: _StampGroup.legal),
  (text: 'VOID', color: _red, icon: Icons.block_rounded, group: _StampGroup.legal),
  (text: 'ORIGINAL', color: _green, icon: Icons.verified_outlined, group: _StampGroup.legal),
  (text: 'COPY', color: _gray, icon: Icons.content_copy_rounded, group: _StampGroup.legal),
  (text: 'PAID', color: _green, icon: Icons.paid_outlined, group: _StampGroup.financial),
  (text: 'UNPAID', color: _red, icon: Icons.money_off_rounded, group: _StampGroup.financial),
  (text: 'INVOICED', color: _indigo, icon: Icons.receipt_long_outlined, group: _StampGroup.financial),
  (text: 'DUE', color: _amber, icon: Icons.schedule_rounded, group: _StampGroup.financial),
];

/// Undo / redo snapshot of the stamp being placed.
typedef _Snap = ({String text, String custom, int color, double opacity, double angle, (double, double)? at, MarkPosition position, bool date, bool id});

/// Watermark / Page numbers / Stamps — one screen with three Stitch layouts (design_reference/v2/watermark.png,
/// page_numbers.png, stamps_letterhead.png) and a live preview of any page. Watermark and Page numbers share tabs with
/// Header & Footer (header_footer_screen.dart); Stamps share tabs with Letterhead.
class DesignScreen extends ConsumerStatefulWidget {
  const DesignScreen({super.key, required this.docId, required this.kind});
  final String docId;
  final DesignKind kind;
  @override
  ConsumerState<DesignScreen> createState() => _DesignScreenState();
}

class _DesignScreenState extends ConsumerState<DesignScreen> {
  late DesignKind _kind = widget.kind;
  String _text = '';
  final _custom = TextEditingController();
  MarkPosition _position = MarkPosition.center;
  double _opacity = .22;
  double _angle = 45;
  double _fontSize = 64;
  int _color = _red;
  NumberFormatKind _format = NumberFormatKind.n;
  NumberFont _numberFont = NumberFont.inter;
  double _numberMargin = 42; // 15 mm
  final _startNumber = TextEditingController(text: '1');
  final _pattern = TextEditingController(text: 'REF-{n}');
  final _range = TextEditingController();
  _Scope _scope = _Scope.all;
  bool _stampDate = true;
  bool _isoDate = true;
  bool _stampId = false;
  final _stampIdText = TextEditingController();
  bool _tiled = false;
  bool _underlay = false;
  Uint8List? _logo; // watermark type Logo
  String? _logoName;
  bool _logoMode = false;
  double _logoScale = .4;
  (double, double)? _at; // stamp dragged on the preview
  int _page = 0; // previewed page, 0-based
  _StampGroup _group = _StampGroup.all;
  final _customStamps = <String>[];
  final _undo = <_Snap>[], _redo = <_Snap>[];

  @override
  void initState() {
    super.initState();
    _defaults(_kind);
    _stampIdText.text = '#${widget.docId.replaceAll(RegExp('[^A-Za-z0-9]'), '').toUpperCase().padRight(8, '0').substring(0, 8)}';
    _opened = _settings;
  }

  late final Object _opened;

  /// Everything that changes the output: compared with how the screen opened to know about unsaved changes.
  Object get _settings => (
    _kind, _text, _custom.text, _position, _opacity, _angle, _fontSize, _color, _format, _numberFont, _numberMargin, //
    _startNumber.text, _pattern.text, _range.text, _scope, _stampDate, _isoDate, _stampId, _stampIdText.text, //
    _tiled, _underlay, _logo, _logoMode, _logoScale, _at,
  );

  void _defaults(DesignKind k) {
    _kind = k;
    _text = switch (k) {
      DesignKind.watermark => 'CONFIDENTIAL',
      DesignKind.stamp => 'APPROVED',
      _ => '',
    };
    _custom.clear();
    _position = switch (k) {
      DesignKind.watermark => MarkPosition.center,
      DesignKind.stamp => MarkPosition.bottomRight,
      _ => MarkPosition.bottomCenter,
    };
    _opacity = switch (k) {
      DesignKind.watermark => .22,
      DesignKind.stamp => .92,
      _ => 1,
    };
    _angle = switch (k) {
      DesignKind.watermark => 45,
      DesignKind.stamp => 5,
      _ => 0,
    };
    _fontSize = switch (k) {
      DesignKind.watermark => 64,
      DesignKind.stamp => 26,
      _ => 10,
    };
    _color = switch (k) {
      DesignKind.watermark => _red,
      DesignKind.stamp => _green,
      _ => _ink,
    };
    _scope = k == DesignKind.stamp ? _Scope.current : _Scope.all;
    _at = null;
    _numberMargin = 42;
    _format = NumberFormatKind.n;
    _numberFont = NumberFont.inter;
    _startNumber.text = '1';
  }

  @override
  void dispose() {
    for (final c in [_custom, _startNumber, _range, _pattern, _stampIdText]) {
      c.dispose();
    }
    super.dispose();
  }

  void _update(VoidCallback f) => setState(f);

  _Snap get _snap => (text: _text, custom: _custom.text, color: _color, opacity: _opacity, angle: _angle, at: _at, position: _position, date: _stampDate, id: _stampId);

  void _restore(_Snap s) {
    _text = s.text;
    _custom.text = s.custom;
    _color = s.color;
    _opacity = s.opacity;
    _angle = s.angle;
    _at = s.at;
    _position = s.position;
    _stampDate = s.date;
    _stampId = s.id;
  }

  /// A stamp edit that undo can take back.
  void _edit(VoidCallback f) => setState(() {
    _undo.add(_snap);
    if (_undo.length > 50) _undo.removeAt(0);
    _redo.clear();
    f();
  });

  void _undoStep() => setState(() {
    _redo.add(_snap);
    _restore(_undo.removeLast());
  });

  void _redoStep() => setState(() {
    _undo.add(_snap);
    _restore(_redo.removeLast());
  });

  String _date() => _isoDate ? DateFormat('yyyy-MM-dd').format(DateTime.now()) : DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.now());

  String get _effectiveText {
    final t = _custom.text.trim().isNotEmpty ? _custom.text.trim() : _text;
    if (_kind != DesignKind.stamp) return t;
    final second = [if (_stampDate) _date(), if (_stampId && _stampIdText.text.trim().isNotEmpty) _stampIdText.text.trim()].join(' • ');
    return second.isEmpty ? t : '$t\n$second';
  }

  bool get _usesLogo => _kind == DesignKind.watermark && _logoMode;

  DesignSpec _spec(Set<int>? pages) => DesignSpec(
    kind: _kind,
    text: _effectiveText,
    position: _position,
    fontSize: _fontSize,
    color: _color,
    opacity: _opacity,
    angle: _angle,
    pages: pages,
    numberFormat: _format,
    startPage: pages == null || pages.isEmpty ? 1 : pages.reduce((a, b) => a < b ? a : b),
    startNumber: int.tryParse(_startNumber.text) ?? 1,
    pageWord: context.l10n.designPageWord,
    pageOfTotal: context.l10n.hfPageOfTotal('{page}', '{total}'),
    numberFont: _numberFont,
    numberMargin: _numberMargin,
    tiled: _kind == DesignKind.watermark && _tiled,
    image: _usesLogo ? _logo : null,
    imageScale: _logoScale,
    underlay: _kind == DesignKind.watermark && _underlay,
    at: _kind == DesignKind.stamp ? _at : null,
    customPattern: _pattern.text.contains('{n}') ? _pattern.text : '${_pattern.text}{n}',
  );

  Future<void> _pickLogo() async {
    final picked = await FilePicker.pickFiles(type: FileType.image);
    if (picked.isEmpty) return;
    final f = picked.first;
    final b = BytesBuilder(copy: false);
    await for (final chunk in f.readAsByteStream()) {
      b.add(chunk);
    }
    await ref.read(documentRepositoryProvider).discardTemp([f.path]);
    if (mounted) {
      setState(() {
        _logo = b.takeBytes();
        _logoName = f.name;
      });
    }
  }

  /// Every page with the decoration, swipeable (Stitch "Preview all" / full canvas).
  void _fullPreview(PdfDocument pdf, DesignSpec spec) => showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.all(12),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: MediaQuery.sizeOf(ctx).height * .8,
        child: Stack(
          children: [
            PageView(
              controller: PageController(initialPage: _page),
              children: [
                for (var i = 0; i < pdf.pages.length; i++)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
                    child: Column(
                      children: [
                        Expanded(
                          child: _Preview(pdf: pdf, spec: spec, page: i + 1, maxHeight: 2000),
                        ),
                        const SizedBox(height: 8),
                        Text(ctx.l10n.commonPageOf(i + 1, pdf.pages.length), style: PType.labelMd),
                      ],
                    ),
                  ),
              ],
            ),
            PositionedDirectional(
              top: 4,
              end: 4,
              child: IconButton.filledTonal(tooltip: ctx.l10n.commonClose, icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(ctx)),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title = switch (_kind) {
      DesignKind.watermark => l.toolWatermark,
      DesignKind.pageNumbers => l.toolPageNumbers,
      DesignKind.stamp => l.toolStamp,
    };
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => PdfDocLoader(
        path: doc.path,
        password: password,
        builder: (context, pdf) {
          final count = pdf.pages.length;
          _page = _page.clamp(0, count - 1);
          Set<int>? pages;
          String? rangeError;
          switch (_scope) {
            case _Scope.all:
              pages = null;
            case _Scope.skipFirst:
              pages = {for (var i = 2; i <= count; i++) i};
            case _Scope.firstOnly:
              pages = {1};
            case _Scope.current:
              pages = {_page + 1};
            case _Scope.custom:
              try {
                pages = parsePageSelection(_range.text, count).toSet();
              } on FormatException {
                rangeError = l.rangeSyntax;
              }
          }
          final valid =
              (_scope != _Scope.custom || (pages != null && pages.isNotEmpty)) &&
              (pages == null || pages.isNotEmpty) &&
              switch (_kind) {
                DesignKind.watermark => _usesLogo ? _logo != null : _effectiveText.trim().isNotEmpty,
                DesignKind.stamp => _effectiveText.trim().isNotEmpty,
                DesignKind.pageNumbers => int.tryParse(_startNumber.text) != null && (_format != NumberFormatKind.custom || _pattern.text.trim().isNotEmpty),
              };
          final spec = _spec(pages);
          final selected = pages?.length ?? count;
          return ToolScaffold(
            unsavedChanges: _settings != _opened,
            toolId: switch (_kind) {
              DesignKind.watermark => 'watermark',
              DesignKind.pageNumbers => 'page_numbers',
              DesignKind.stamp => 'stamp',
            },
            title: title,
            actionLabel: switch (_kind) {
              DesignKind.watermark => l.designApplyWatermark,
              DesignKind.pageNumbers => l.designApplyNumbers,
              DesignKind.stamp => l.designBurnIn,
            },
            actionIcon: switch (_kind) {
              DesignKind.watermark => Icons.auto_fix_high_rounded,
              DesignKind.pageNumbers => Icons.format_list_numbered_rounded,
              DesignKind.stamp => Icons.check_rounded,
            },
            canRun: valid,
            secondaryAction: _kind == DesignKind.pageNumbers ? (label: l.designPreviewAll, icon: Icons.preview_outlined, onPressed: () => _fullPreview(pdf, spec)) : null,
            bottomLeading: switch (_kind) {
              DesignKind.stamp => Container(
                decoration: BoxDecoration(color: context.pc.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.card)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(tooltip: l.commonUndo, onPressed: _undo.isEmpty ? null : _undoStep, icon: const Icon(Icons.undo_rounded)),
                    IconButton(tooltip: l.commonRedo, onPressed: _redo.isEmpty ? null : _redoStep, icon: const Icon(Icons.redo_rounded)),
                  ],
                ),
              ),
              DesignKind.watermark => Semantics(
                button: true,
                label: l.designPreviewAll,
                child: Material(
                  color: context.pc.surfaceContainer,
                  borderRadius: BorderRadius.circular(PRadius.card),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(PRadius.card),
                    onTap: () => _fullPreview(pdf, spec),
                    child: const SizedBox(width: 48, height: 48, child: Icon(Icons.fullscreen_rounded)),
                  ),
                ),
              ),
              _ => null,
            },
            run: (progress) async {
              progress.indeterminate(null);
              final fonts = await Fonts.load();
              final bytes = await applyDesign(await File(doc.path).readAsBytes(), fonts, spec, password: password);
              return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} ${title.toLowerCase()}.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            // Live preview first, navigator floating under the page, settings below (owner, round 8 #48 / #3).
            focusable: true,
            body: PreviewFirstLayout(
              page: _page,
              count: count,
              onPage: (v) => _update(() => _page = v),
              preview: _Preview(
                pdf: pdf,
                spec: spec,
                page: _page + 1,
                maxHeight: double.infinity,
                onDrag: _kind == DesignKind.stamp ? (at) => _update(() => _at = at) : null,
                onFontSize: (v) => _update(() => _fontSize = v.clamp(12, 60)),
                onTilt: (v) => _update(() => _angle = v.clamp(-30, 30)),
              ),
              settings: switch (_kind) {
                DesignKind.watermark => _watermarkLayout(doc, pdf, spec, selected, rangeError),
                DesignKind.pageNumbers => _numbersLayout(doc, pdf, spec, selected, rangeError),
                DesignKind.stamp => _stampLayout(doc, pdf, spec, selected, rangeError),
              },
            ),
          );
        },
      ),
    );
  }
}

/// Approximate on-screen preview of one page (same positioning rules as the exporter, scaled to the page).
/// [onDrag]: the stamp follows the finger (centre as page fractions). With it, the stamp also has the shared
/// [ObjectControls] (owner, round 8 #6): the bottom-right corner scales it about its centre ([onFontSize]), the stem
/// tilts it ([onTilt]). It has no delete corner: the stamp is what the tool applies.
class _Preview extends StatelessWidget {
  const _Preview({required this.pdf, required this.spec, required this.page, this.maxHeight = 360, this.onDrag, this.onFontSize, this.onTilt});
  final PdfDocument pdf;
  final DesignSpec spec;
  final int page; // 1-based
  final double maxHeight;
  final ValueChanged<(double, double)>? onDrag;
  final ValueChanged<double>? onFontSize, onTilt;

  static Alignment _align(MarkPosition p) => switch (p) {
    MarkPosition.topLeft => Alignment.topLeft,
    MarkPosition.topCenter => Alignment.topCenter,
    MarkPosition.topRight => Alignment.topRight,
    MarkPosition.center => Alignment.center,
    MarkPosition.middleLeft => Alignment.centerLeft,
    MarkPosition.middleRight => Alignment.centerRight,
    MarkPosition.bottomLeft => Alignment.bottomLeft,
    MarkPosition.bottomCenter => Alignment.bottomCenter,
    MarkPosition.bottomRight => Alignment.bottomRight,
  };

  /// The stamp's unrotated frame in page points, as the preview lays it out at [k] px per point (its text in the
  /// inherited style, padding, frame line).
  static Rect _stampFrame(BuildContext context, TextDraw m, Size page, double k) {
    final tp = TextPainter(
      text: TextSpan(
        text: m.text,
        style: DefaultTextStyle.of(context).style.merge(
          TextStyle(fontFamily: 'Inter', fontSize: m.fontSize * k, height: 1.15, fontWeight: m.bold ? FontWeight.w700 : FontWeight.w400),
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final pad = m.fontSize * .5 + 2.4;
    final size = Size(tp.width / k + pad * 2, tp.height / k + pad * 2);
    tp.dispose();
    final centre = switch (m.at) {
      (final x, final y) => Offset(x * page.width, y * page.height),
      _ => _align(m.position).inscribe(size + Offset(m.margin * 2, m.margin * 2), Offset.zero & page).center,
    };
    return Rect.fromCenter(center: centre, width: size.width, height: size.height);
  }

  @override
  Widget build(BuildContext context) {
    final pg = pdf.pages[(page - 1).clamp(0, pdf.pages.length - 1)];
    final marks = marksFor(spec, page, pdf.pages.length);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: AspectRatio(
          aspectRatio: pg.width / pg.height,
          child: LayoutBuilder(
            builder: (context, box) {
              final k = box.maxWidth / pg.width; // px per pt
              Widget mark(TextDraw m) => Transform.rotate(
                angle: -m.angle * 3.14159 / 180,
                child: Opacity(
                  opacity: m.opacity.clamp(.05, 1),
                  child: spec.image != null
                      ? Image.memory(spec.image!, width: box.maxWidth * spec.imageScale, gaplessPlayback: true)
                      : Container(
                          padding: m.border ? EdgeInsets.all(m.fontSize * .5 * k) : EdgeInsets.zero,
                          decoration: m.border
                              ? BoxDecoration(
                                  border: Border.all(color: Color(m.color), width: 2.4 * k),
                                )
                              : null,
                          child: Text(
                            m.text,
                            softWrap: false,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: spec.kind != DesignKind.pageNumbers
                                  ? 'Inter'
                                  : switch (spec.numberFont) {
                                      NumberFont.times => 'serif',
                                      NumberFont.courier => 'monospace',
                                      NumberFont.inter => 'Inter',
                                    },
                              fontSize: m.fontSize * k,
                              height: 1.15,
                              color: Color(m.color),
                              fontWeight: m.bold ? FontWeight.w700 : FontWeight.w400,
                            ),
                          ),
                        ),
                ),
              );
              final content = Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(PRadius.sm), boxShadow: PShadow.md(context.pc)),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned.fill(
                      child: PdfPageView(document: pdf, pageNumber: pg.pageNumber, maximumDpi: 200),
                    ),
                    for (final m in marks)
                      if (m.at case (final x, final y))
                        Positioned(
                          left: box.maxWidth * x - box.maxWidth,
                          top: box.maxHeight * y - box.maxHeight,
                          width: box.maxWidth * 2,
                          height: box.maxHeight * 2,
                          child: Center(child: mark(m)),
                        )
                      else
                        Align(
                          alignment: _align(m.position),
                          child: Padding(padding: EdgeInsets.all(m.margin * k), child: mark(m)),
                        ),
                    if (marks.isEmpty) Positioned(left: 8, top: 8, child: StitchPill(context.l10n.designNotInScope, icon: Icons.info_outline_rounded)),
                  ],
                ),
              );
              if (onDrag == null) return PinchZoomArea(child: content);
              void drag(Offset o) => onDrag!(((o.dx / box.maxWidth).clamp(.08, .92), (o.dy / box.maxHeight).clamp(.05, .95)));
              final pageSize = Size(pg.width, pg.height);
              final stamp = spec.kind == DesignKind.stamp && spec.image == null ? marks.firstOrNull : null;
              Widget controls(Matrix4 view) {
                final m = stamp!, frame = _stampFrame(context, m, pageSize, k);
                return ObjectControls(
                  frame: frame,
                  rotation: -m.angle, // the exporter's angle turns counter-clockwise
                  toScreen: (v) => MatrixUtils.transformPoint(view, v * k),
                  toDoc: (l) => MatrixUtils.transformPoint(Matrix4.inverted(view), l) / k,
                  resize: onFontSize != null,
                  rotate: onTilt != null,
                  // A stamp snapped to a corner is pinned where it is first, so it scales and turns about its centre.
                  onStart: (_) {
                    if (m.at == null) onDrag!((frame.center.dx / pageSize.width, frame.center.dy / pageSize.height));
                  },
                  onDrag: (h, p) {
                    final c = frame.center;
                    if (h == ObjectHandle.rotate) {
                      final deg = rotationFor(c, p);
                      return onTilt!(-(deg > 180 ? deg - 360 : deg));
                    }
                    // The corner follows the finger along the diagonal: scale about the centre.
                    final d = frame.bottomRight - c, q = p - c;
                    final along = (q.dx * d.dx + q.dy * d.dy) / d.distanceSquared;
                    if (along > 0) onFontSize!(m.fontSize * along);
                  },
                );
              }

              return PinchZoomArea(onDragStart: drag, onDragUpdate: drag, onTapUp: drag, overlay: stamp == null ? null : controls, child: content);
            },
          ),
        ),
      ),
    );
  }
}
