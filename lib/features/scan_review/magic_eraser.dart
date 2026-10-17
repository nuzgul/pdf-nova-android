import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';
import '../../core/scanner/scan_processing.dart';
import '../../core/utilities/l10n_x.dart';

/// One brush stroke over the displayed page: points 0..1 across / down the shown image, and the brush radius as a
/// share of the shown image's width.
typedef EraserStroke = ({List<Offset> points, double radius});

/// The strokes as the page's [EraseMask] (round 20, magic eraser): cells over the warped, UNTURNED page, which
/// [ScanEdit.erase] fills with the paper around them on every reprocess and export. The image shown was turned
/// [turns] clockwise quarter turns. Painted into [base]'s grid when given (an object removal already chosen stays),
/// else a grid of [longSide] cells along the page's long side; [aspect] = the unturned page's width / height.
EraseMask paintedMask(List<EraserStroke> strokes, int turns, {EraseMask? base, double aspect = 1, int longSide = 400}) {
  final gw = base?.width ?? (aspect >= 1 ? longSide : math.max(1, (longSide * aspect).round()));
  final gh = base?.height ?? (aspect >= 1 ? math.max(1, (longSide / aspect).round()) : longSide);
  final cells = base == null ? Uint8List(gw * gh) : Uint8List.fromList(base.cells);
  final q = turns % 4;
  // The shown image's width runs along the unturned page's width (even turns) or height (odd turns).
  final across = q.isOdd ? gh : gw;
  Offset unturn(Offset d) => switch (q) {
    1 => Offset(d.dy, 1 - d.dx),
    2 => Offset(1 - d.dx, 1 - d.dy),
    3 => Offset(1 - d.dy, d.dx),
    _ => d,
  };
  void dab(Offset d, double r) {
    final c = unturn(d);
    final cx = c.dx * gw, cy = c.dy * gh;
    for (var y = (cy - r).floor(); y <= (cy + r).ceil(); y++) {
      for (var x = (cx - r).floor(); x <= (cx + r).ceil(); x++) {
        if (x < 0 || y < 0 || x >= gw || y >= gh) continue;
        final dx = x + .5 - cx, dy = y + .5 - cy;
        if (dx * dx + dy * dy <= r * r) cells[y * gw + x] = 1;
      }
    }
  }

  for (final s in strokes) {
    final r = math.max(.75, s.radius * across); // cells
    if (s.points.isEmpty) continue;
    dab(s.points.first, r);
    for (var i = 1; i < s.points.length; i++) {
      final a = s.points[i - 1], b = s.points[i];
      // Dabs every half radius along the segment (display units → cells along the image's width).
      final steps = math.max(1, ((b - a).distance * across / (r * .5)).ceil());
      for (var k = 1; k <= steps; k++) {
        dab(Offset.lerp(a, b, k / steps)!, r);
      }
    }
  }
  return EraseMask(gw, gh, cells);
}

/// Opens the magic eraser over [imagePath] (the page as processed, turned [turns]). Returns the page's new mask, null
/// for "Restore original" (nothing erased), or no record when the user backs out.
Future<({EraseMask? mask})?> showMagicEraser(BuildContext context, {required String imagePath, required int turns, EraseMask? base}) =>
    Navigator.of(context).push<({EraseMask? mask})>(MaterialPageRoute(fullscreenDialog: true, builder: (_) => MagicEraserScreen(imagePath: imagePath, turns: turns, base: base)));

/// Round 20: paint over a finger, stain, stamp or handwriting; "Erase" fills it with the paper around it.
// ponytail: no zoom while painting (a pinch would fight the brush); add a pan / zoom mode if small marks need it.
class MagicEraserScreen extends StatefulWidget {
  const MagicEraserScreen({super.key, required this.imagePath, required this.turns, this.base});
  final String imagePath;
  final int turns;
  final EraseMask? base;

  @override
  State<MagicEraserScreen> createState() => _MagicEraserScreenState();
}

class _MagicEraserScreenState extends State<MagicEraserScreen> {
  final _strokes = <EraserStroke>[];
  double _brush = 16; // radius, logical pixels on screen
  Size? _image; // pixels of the shown image

  @override
  void initState() {
    super.initState();
    () async {
      final im = await decodeImageFromList(await File(widget.imagePath).readAsBytes());
      if (mounted) setState(() => _image = Size(im.width.toDouble(), im.height.toDouble()));
      im.dispose();
    }();
  }

  void _apply() {
    final l = context.l10n;
    final size = _image;
    if (_strokes.isEmpty || size == null) {
      showPdfNovaSnack(context, l.scanEraserNothing);
      return;
    }
    // The unturned page's aspect: the shown one, turned back.
    final shown = size.width / size.height;
    Navigator.pop(context, (mask: paintedMask(_strokes, widget.turns, base: widget.base, aspect: widget.turns.isOdd ? 1 / shown : shown)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final size = _image;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.scanEraser),
        actions: [
          if (widget.base != null) TextButton(key: const Key('eraserRestore'), onPressed: () => Navigator.pop(context, (mask: null)), child: Text(l.scanReset)),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, PSpace.sm),
              child: Text(l.scanEraserHint, style: PType.bodySm.copyWith(color: c.textSecondary)),
            ),
            Expanded(
              child: size == null
                  ? const Center(child: CircularProgressIndicator())
                  : LayoutBuilder(
                      builder: (context, box) {
                        final k = math.min(box.maxWidth / size.width, box.maxHeight / size.height);
                        final w = size.width * k, h = size.height * k;
                        return Center(
                          child: SizedBox(
                            width: w,
                            height: h,
                            child: GestureDetector(
                              key: const Key('eraserCanvas'),
                              onPanStart: (d) => setState(() => _strokes.add((points: [Offset(d.localPosition.dx / w, d.localPosition.dy / h)], radius: _brush / w))),
                              onPanUpdate: (d) => setState(() => _strokes.last.points.add(Offset((d.localPosition.dx / w).clamp(0.0, 1.0), (d.localPosition.dy / h).clamp(0.0, 1.0)))),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.file(File(widget.imagePath), fit: BoxFit.fill, gaplessPlayback: true),
                                  CustomPaint(painter: _StrokesPainter(_strokes, c.error.withValues(alpha: .45))),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: PSpace.md),
              child: Row(
                children: [
                  Icon(Icons.brush_outlined, size: 18, color: c.textSecondary),
                  Expanded(
                    child: Slider(key: const Key('eraserBrush'), value: _brush, min: 6, max: 40, label: l.scanEraserBrush, onChanged: (v) => setState(() => _brush = v)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.md, 0, PSpace.md, PSpace.md),
              child: Row(
                children: [
                  IconButton(key: const Key('eraserUndo'), tooltip: l.scanEraserUndo, onPressed: _strokes.isEmpty ? null : () => setState(_strokes.removeLast), icon: const Icon(Icons.undo_rounded)),
                  TextButton(onPressed: _strokes.isEmpty ? null : () => setState(_strokes.clear), child: Text(l.scanEraserClear)),
                  const Spacer(),
                  SizedBox(
                    width: 160,
                    child: PdfNovaPrimaryButton(key: const Key('eraserApply'), label: l.scanEraserApply, icon: Icons.auto_fix_high_rounded, onPressed: _apply),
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

class _StrokesPainter extends CustomPainter {
  _StrokesPainter(this.strokes, this.color);
  final List<EraserStroke> strokes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // One layer: overlapping strokes don't darken each other.
    canvas.saveLayer(Offset.zero & size, Paint()..color = color);
    for (final s in strokes) {
      final p = Paint()
        ..color = Colors.black
        ..strokeWidth = s.radius * size.width * 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final pts = [for (final o in s.points) Offset(o.dx * size.width, o.dy * size.height)];
      if (pts.length == 1) {
        canvas.drawCircle(pts.first, s.radius * size.width, p..style = PaintingStyle.fill);
      } else {
        canvas.drawPoints(ui.PointMode.polygon, pts, p);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StrokesPainter old) => true;
}
