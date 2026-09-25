import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';
import '../../core/scanner/edge_detect.dart';
import '../../core/scanner/scan_processing.dart';
import '../../core/utilities/l10n_x.dart';

/// Manual perspective crop: drag the four corners; the page is rectified to that quadrilateral.
/// Opens right after a capture or import with the detected corners, and from the review screen.
class CropEditor extends StatefulWidget {
  const CropEditor({super.key, required this.photoPath, required this.initial, this.options = DetectOptions.document});
  final String photoPath;
  final Quad initial;
  final DetectOptions options;
  @override
  State<CropEditor> createState() => _CropEditorState();
}

class _CropEditorState extends State<CropEditor> {
  late List<NPoint> _pts = widget.initial.points;
  // Decoded once at screen size (a 12 MP photo at full size is slow and heavy); corners are normalised anyway.
  late final _image = ResizeImage(FileImage(File(widget.photoPath)), width: 1440);
  Size? _imgSize;
  int? _dragging;
  bool _detecting = false;

  @override
  void initState() {
    super.initState();
    final stream = _image.resolve(ImageConfiguration.empty);
    late ImageStreamListener l;
    l = ImageStreamListener((info, _) {
      if (mounted) setState(() => _imgSize = Size(info.image.width.toDouble(), info.image.height.toDouble()));
      stream.removeListener(l);
    });
    stream.addListener(l);
  }

  Future<void> _autoDetect() async {
    setState(() => _detecting = true);
    final d = await detectOnStill(await File(widget.photoPath).readAsBytes(), options: widget.options);
    if (!mounted) return;
    setState(() {
      _detecting = false;
      if (d != null) _pts = d.quad.points;
    });
    if (d == null) showPaperlySnack(context, context.l10n.scanNoEdges);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final quad = Quad(_pts[0], _pts[1], _pts[2], _pts[3]);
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
                      NPoint toN(Offset o) => NPoint(((o.dx - r.left) / r.width).clamp(0, 1), ((o.dy - r.top) / r.height).clamp(0, 1));
                      return Stack(
                        children: [
                          Positioned.fromRect(
                            rect: r,
                            child: Image(image: _image, fit: BoxFit.fill),
                          ),
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _CropPainter([for (final p in _pts) toPx(p)], valid: valid, dimRect: r),
                            ),
                          ),
                          for (var i = 0; i < 4; i++)
                            Positioned(
                              left: toPx(_pts[i]).dx - 24,
                              top: toPx(_pts[i]).dy - 24,
                              child: Semantics(
                                label: l.scanCorner(i + 1),
                                child: GestureDetector(
                                  onPanStart: (_) => setState(() => _dragging = i),
                                  onPanUpdate: (d) => setState(() => _pts = [..._pts]..[i] = toN(toPx(_pts[i]) + d.delta)),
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
                          if (_dragging != null)
                            Positioned(
                              top: 12,
                              left: toPx(_pts[_dragging!]).dx < box.maxWidth / 2 ? null : 12,
                              right: toPx(_pts[_dragging!]).dx < box.maxWidth / 2 ? 12 : null,
                              child: _Magnifier(image: _image, point: _pts[_dragging!]),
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
                        child: _DarkButton(icon: Icons.crop_free_rounded, label: l.scanFullPage, onTap: () => setState(() => _pts = Quad.full.points)),
                      ),
                      const SizedBox(width: PSpace.sm),
                      Expanded(
                        child: _DarkButton(icon: Icons.auto_fix_high_rounded, label: _detecting ? '…' : l.scanDetectEdges, onTap: _detecting ? null : _autoDetect),
                      ),
                    ],
                  ),
                  const SizedBox(height: PSpace.sm),
                  PaperlyPrimaryButton(label: l.commonApply, icon: Icons.check_rounded, onPressed: valid ? () => Navigator.pop(context, quad) : null),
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

/// Loupe showing the photo under the dragged corner at 3× for precise placement.
class _Magnifier extends StatelessWidget {
  const _Magnifier({required this.image, required this.point});
  final ImageProvider image;
  final NPoint point;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
      clipBehavior: Clip.antiAlias,
      child: FittedBox(
        fit: BoxFit.cover,
        alignment: Alignment(point.x * 2 - 1, point.y * 2 - 1),
        child: Transform.scale(
          scale: 3,
          alignment: Alignment(point.x * 2 - 1, point.y * 2 - 1),
          child: Image(image: image),
        ),
      ),
    );
  }
}
