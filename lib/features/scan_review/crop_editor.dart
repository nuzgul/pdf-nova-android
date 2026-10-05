import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';
import '../../core/scanner/edge_detect.dart';
import '../../core/scanner/scan_processing.dart';
import '../../core/utilities/l10n_x.dart';

/// Manual perspective crop: drag the four corners; the page is rectified to that quadrilateral.
/// Opens right after a capture or import with the detected corners, and from the review screen.
/// A corner may go up to [overhang] past the photo's edge (a page cut off by the frame): its handle stays pinned
/// at the border, the outline runs through the real point, and the warp fills the part nobody photographed with
/// white. What Apply returns is exactly what [processScan] warps (it becomes [ScanEdit.quad]).
const overhang = .15;

class CropEditor extends StatefulWidget {
  const CropEditor({super.key, required this.photoPath, required this.initial, this.bend, this.options = DetectOptions.document});
  final String photoPath;
  final Quad initial;
  final List<double>? bend; // curvature of the detected sides, drawn and kept while corners stay close
  final DetectOptions options;
  @override
  State<CropEditor> createState() => _CropEditorState();
}

class _CropEditorState extends State<CropEditor> {
  late List<NPoint> _pts = widget.initial.points;
  late List<NPoint> _detected = widget.initial.points; // where each corner was detected
  late List<double>? _bend = widget.bend;
  // Decoded once at screen size (a 12 MP photo at full size is slow and heavy); corners are normalised anyway.
  late final _image = ResizeImage(FileImage(File(widget.photoPath)), width: 1440);
  Size? _imgSize;
  ui.Image? _pixels; // same decode, kept for the loupe
  int? _dragging;
  bool _detecting = false;

  @override
  void initState() {
    super.initState();
    final stream = _image.resolve(ImageConfiguration.empty);
    late ImageStreamListener l;
    l = ImageStreamListener((info, _) {
      if (mounted) {
        setState(() {
          _imgSize = Size(info.image.width.toDouble(), info.image.height.toDouble());
          _pixels = info.image.clone();
        });
      }
      stream.removeListener(l);
    });
    stream.addListener(l);
  }

  @override
  void dispose() {
    _pixels?.dispose();
    super.dispose();
  }

  /// The outline as the processor will cut it (curved sides included), in screen pixels.
  List<Offset> _outline(Quad quad, Offset Function(NPoint) toPx) {
    final hm = Homography.of(quad);
    return [
      for (var k = 0; k < 4 * 24; k++)
        () {
          final side = k ~/ 24, t = (k % 24) / 24;
          final (u, v) = switch (side) {
            0 => (t, 0.0),
            1 => (1.0, t),
            2 => (1 - t, 1.0),
            _ => (0.0, 1 - t),
          };
          final c = coons(_bend, u, v);
          return toPx(hm.map(c.x, c.y));
        }(),
    ];
  }

  /// The corners as TL, TR, BR, BL even if the user dragged two past each other.
  Quad get _quad {
    final q = Quad(_pts[0], _pts[1], _pts[2], _pts[3]);
    return q.isConvex ? q : Quad.ordered(_pts);
  }

  Future<void> _autoDetect() async {
    setState(() => _detecting = true);
    final d = await detectOnStill(await File(widget.photoPath).readAsBytes(), options: widget.options);
    if (!mounted) return;
    setState(() {
      _detecting = false;
      if (d != null) {
        _pts = _detected = d.quad.points;
        _bend = d.bend;
      }
    });
    if (d == null) showPdfNovaSnack(context, context.l10n.scanNoEdges);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final quad = _quad;
    final valid = quad.isConvex && quad.area > .02;
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F19),
        foregroundColor: Colors.white,
        title: Text(l.scanCrop, style: PType.headlineSm.copyWith(color: Colors.white)),
      ),
      body: Column(
        children: [
          Expanded(
            child: _imgSize == null
                ? const Center(child: CircularProgressIndicator())
                : LayoutBuilder(
                    builder: (context, box) {
                      final fitted = applyBoxFit(BoxFit.contain, _imgSize!, Size(box.maxWidth - 32, box.maxHeight - 32));
                      final r = Alignment.center.inscribe(fitted.destination, Offset.zero & box.biggest);
                      Offset toPx(NPoint p) => Offset(r.left + p.x * r.width, r.top + p.y * r.height);
                      NPoint toN(Offset o) => NPoint(((o.dx - r.left) / r.width).clamp(-overhang, 1 + overhang), ((o.dy - r.top) / r.height).clamp(-overhang, 1 + overhang));
                      NPoint pin(NPoint p) => NPoint(p.x.clamp(0, 1), p.y.clamp(0, 1)); // where the handle is drawn
                      return Stack(
                        children: [
                          Positioned.fromRect(
                            rect: r,
                            child: Image(image: _image, fit: BoxFit.fill),
                          ),
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _CropPainter(_outline(quad, toPx), valid: valid, dimRect: r),
                            ),
                          ),
                          for (var i = 0; i < 4; i++)
                            Positioned(
                              left: toPx(pin(_pts[i])).dx - 24,
                              top: toPx(pin(_pts[i])).dy - 24,
                              child: Semantics(
                                label: l.scanCorner(i + 1),
                                child: GestureDetector(
                                  onPanStart: (_) => setState(() => _dragging = i),
                                  onPanUpdate: (d) => setState(() {
                                    _pts = [..._pts]..[i] = toN(toPx(_pts[i]) + d.delta);
                                    // A corner moved far from where it was detected: detection was wrong there,
                                    // so its measured curvature is too; straight sides from now on.
                                    if (_pts[i].dist(_detected[i]) > .03) _bend = null;
                                  }),
                                  onPanEnd: (_) => setState(() => _dragging = null),
                                  child: Container(
                                    width: 48,
                                    height: 48,
                                    alignment: Alignment.center,
                                    child: Container(
                                      width: _dragging == i ? 30 : 24,
                                      height: _dragging == i ? 30 : 24,
                                      decoration: BoxDecoration(
                                        color: c.brand,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 3),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          // Loupe in the top corner away from the finger, centred exactly on the dragged corner.
                          if (_dragging != null && _pixels != null)
                            Positioned(
                              top: 12,
                              left: toPx(pin(_pts[_dragging!])).dx < box.maxWidth / 2 ? null : 12,
                              right: toPx(pin(_pts[_dragging!])).dx < box.maxWidth / 2 ? 12 : null,
                              child: CustomPaint(
                                size: const Size.square(128),
                                painter: _Loupe(_pixels!, point: _pts[_dragging!], prev: _pts[(_dragging! + 3) % 4], next: _pts[(_dragging! + 1) % 4], shown: r.size, color: c.brand),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(PSpace.md),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _DarkButton(
                          icon: Icons.crop_free_rounded,
                          label: l.scanFullPage,
                          onTap: () => setState(() {
                            _pts = _detected = Quad.full.points;
                            _bend = null;
                          }),
                        ),
                      ),
                      const SizedBox(width: PSpace.sm),
                      Expanded(
                        child: _DarkButton(icon: Icons.auto_fix_high_rounded, label: _detecting ? '…' : l.scanDetectEdges, onTap: _detecting ? null : _autoDetect),
                      ),
                    ],
                  ),
                  const SizedBox(height: PSpace.sm),
                  PdfNovaPrimaryButton(
                    label: l.commonApply,
                    icon: Icons.check_rounded,
                    onPressed: valid
                        ? () {
                            // Exactly these corners are what the processor warps (ScanEdit.quad): no other copy.
                            if (kDebugMode) debugPrint('[scan] crop applied: $quad on a ${_imgSize!.width.round()}×${_imgSize!.height.round()} preview');
                            Navigator.pop(context, PageOutline(quad, _bend));
                          }
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DarkButton extends StatelessWidget {
  const _DarkButton({required this.icon, required this.label, this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(icon, color: Colors.white),
    label: Text(label, style: const TextStyle(color: Colors.white)),
    style: OutlinedButton.styleFrom(
      side: const BorderSide(color: Colors.white24),
      minimumSize: const Size(0, 52),
    ),
  );
}

class _CropPainter extends CustomPainter {
  const _CropPainter(this.pts, {required this.valid, required this.dimRect});
  final List<Offset> pts;
  final bool valid;
  final Rect dimRect;

  @override
  void paint(Canvas canvas, Size size) {
    final poly = Path()..addPolygon(pts, true);
    canvas.drawPath(Path.combine(ui.PathOperation.difference, Path()..addRect(dimRect), poly), Paint()..color = Colors.black54);
    canvas.drawPath(
      poly,
      Paint()
        ..color = valid ? const Color(0xFF34D399) : const Color(0xFFEF4444)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_CropPainter old) => true;
}

/// Loupe: the photo around the dragged corner at 3x, the corner at the centre under a crosshair, with the two
/// sides that meet there, so the corner can be put exactly on the paper's corner.
class _Loupe extends CustomPainter {
  _Loupe(this.image, {required this.point, required this.prev, required this.next, required this.shown, required this.color});
  final ui.Image image;
  final NPoint point, prev, next;
  final Size shown; // on-screen size of the whole photo
  final Color color;
  static const zoom = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final centre = Offset(r, r);
    final circle = Path()..addOval(Rect.fromCircle(center: centre, radius: r));
    canvas.save();
    canvas.clipPath(circle);
    // Photo pixels per screen pixel, then the source window that fills the loupe at [zoom].
    final perPx = image.width / shown.width;
    final half = r / zoom * perPx;
    final src = Rect.fromCenter(center: Offset(point.x * image.width, point.y * image.height), width: 2 * half, height: 2 * half);
    canvas.drawColor(Colors.black, BlendMode.src);
    canvas.drawImageRect(image, src, Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
    Offset at(NPoint p) => centre + Offset((p.x - point.x) * shown.width, (p.y - point.y) * shown.height) * zoom;
    final edge = Paint()
      ..color = color
      ..strokeWidth = 2;
    canvas.drawLine(centre, at(prev), edge);
    canvas.drawLine(centre, at(next), edge);
    final cross = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5;
    canvas.drawLine(centre - const Offset(12, 0), centre + const Offset(12, 0), cross);
    canvas.drawLine(centre - const Offset(0, 12), centre + const Offset(0, 12), cross);
    canvas.restore();
    canvas.drawPath(
      circle,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_Loupe old) => old.point != point || old.image != image;
}
