import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/gestures.dart' show EagerGestureRecognizer;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/database.dart';
import '../../core/providers.dart';
import '../../core/pdf/image_pdf.dart' show decodeImageChecked;

/// Signatures the user explicitly chose to keep. Images live in app-private storage (never backed up:
/// allowBackup=false + data-extraction rules), and are deleted with the row.
final savedSignaturesProvider = StreamProvider<List<SavedSignature>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.savedSignatures)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
});

Future<Directory> _sigDir() async => Directory(p.join((await getApplicationSupportDirectory()).path, 'signatures')).create(recursive: true);

/// Writes PNG bytes to a private file. [keep] = saved for reuse (DB row) vs. one-off (work dir, purged).
Future<String> storeSignature(WidgetRef ref, Uint8List png, {required bool keep, String kind = 'signature'}) async {
  final id = const Uuid().v4();
  final dir = keep ? await _sigDir() : await ref.read(documentRepositoryProvider).workDir();
  final f = File(p.join(dir.path, 'sig_$id.png'));
  await f.writeAsBytes(png, flush: true);
  if (keep) {
    final db = ref.read(databaseProvider);
    await db.into(db.savedSignatures).insert(SavedSignaturesCompanion.insert(id: id, kind: kind, path: f.path, createdAt: DateTime.now()));
  }
  return f.path;
}

Future<void> deleteSavedSignature(WidgetRef ref, SavedSignature s) async {
  final db = ref.read(databaseProvider);
  await (db.delete(db.savedSignatures)..where((t) => t.id.equals(s.id))).go();
  try {
    await File(s.path).delete();
  } on FileSystemException {
    // already gone
  }
}

/// Strokes → tightly cropped transparent PNG at 3× for crisp output.
Future<Uint8List?> strokesToPng(List<List<Offset>> strokes, Color color, double width) async {
  final pts = strokes.expand((s) => s).toList();
  if (pts.length < 2) return null;
  var bounds = Rect.fromPoints(pts.first, pts.first);
  for (final q in pts) {
    bounds = bounds.expandToInclude(Rect.fromPoints(q, q));
  }
  bounds = bounds.inflate(width + 4);
  const scale = 3.0;
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec)
    ..scale(scale)
    ..translate(-bounds.left, -bounds.top);
  final paint = Paint()
    ..color = color
    ..strokeWidth = width
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  for (final s in strokes) {
    if (s.length == 1) {
      canvas.drawCircle(s.first, width / 2, paint..style = PaintingStyle.fill);
      paint.style = PaintingStyle.stroke;
      continue;
    }
    final path = Path()..moveTo(s.first.dx, s.first.dy);
    for (var i = 1; i < s.length - 1; i++) {
      final mid = Offset((s[i].dx + s[i + 1].dx) / 2, (s[i].dy + s[i + 1].dy) / 2);
      path.quadraticBezierTo(s[i].dx, s[i].dy, mid.dx, mid.dy);
    }
    path.lineTo(s.last.dx, s.last.dy);
    canvas.drawPath(path, paint);
  }
  final image = await rec.endRecording().toImage((bounds.width * scale).ceil(), (bounds.height * scale).ceil());
  try {
    return (await image.toByteData(format: ui.ImageByteFormat.png))?.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// Typed name rendered as a transparent PNG.
Future<Uint8List> typedToPng(String text, TextStyle style) async {
  const scale = 3.0;
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec)..scale(scale);
  tp.paint(canvas, const Offset(6, 4));
  final image = await rec.endRecording().toImage(((tp.width + 12) * scale).ceil(), ((tp.height + 8) * scale).ceil());
  try {
    return (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// A signature image the user imported (photo of paper, scan, or a transparent PNG), ready to place: see
/// [prepareSignatureBytes]. Runs off the UI thread.
Future<Uint8List> prepareSignatureImage(String path, {required bool removeBackground}) async {
  final bytes = await File(path).readAsBytes();
  return Isolate.run(() => prepareSignatureBytes(bytes, removeBackground: removeBackground));
}

/// Imported signature → PNG trimmed to the ink with a small margin.
/// - [removeBackground]: light paper becomes transparent (a soft ramp, so the ink's anti-aliased edge stays
///   smooth) and the ink keeps its colour.
/// - Whatever was already transparent stays transparent (a transparent PNG's clear pixels are often stored as
///   black: they must not turn into a black box).
/// - Margins are cut to what is visible: transparent, or near-white when the background is kept.
Uint8List prepareSignatureBytes(Uint8List bytes, {required bool removeBackground}) {
  final decoded = decodeImageChecked(bytes);
  if (decoded == null) throw const FormatException('image');
  var im = img.bakeOrientation(decoded);
  if (im.width > 1600) im = img.copyResize(im, width: 1600);
  im = im.convert(numChannels: 4);
  var minX = im.width, minY = im.height, maxX = -1, maxY = -1;
  for (final px in im) {
    final l = img.getLuminance(px);
    var a = px.a.toInt();
    if (removeBackground) a = math.min(a, l >= 190 ? 0 : (l <= 120 ? 255 : ((190 - l) / 70 * 255).round()));
    px.a = a;
    if (a > 40 && (removeBackground || l < 235)) {
      if (px.x < minX) minX = px.x;
      if (px.y < minY) minY = px.y;
      if (px.x > maxX) maxX = px.x;
      if (px.y > maxY) maxY = px.y;
    }
  }
  if (maxX >= minX && maxY >= minY) {
    final x = math.max(0, minX - 8), y = math.max(0, minY - 8);
    im = img.copyCrop(im, x: x, y: y, width: math.min(im.width, maxX + 9) - x, height: math.min(im.height, maxY + 9) - y);
  }
  return img.encodePng(im);
}

class SignaturePadController extends ChangeNotifier {
  final strokes = <List<Offset>>[];
  bool get isEmpty => strokes.isEmpty;

  /// [isEmpty] as a listenable that changes only when it flips (first touch, clear, undo of the last stroke), not
  /// at every point: the pad's buttons listen to this, so drawing rebuilds nothing but the ink (round 8 #68).
  final empty = ValueNotifier(true);

  void _changed() {
    empty.value = strokes.isEmpty;
    notifyListeners();
  }

  void start(Offset p) {
    strokes.add([p]);
    _changed();
  }

  void extend(Offset p) {
    strokes.last.add(p);
    notifyListeners();
  }

  void clear() {
    strokes.clear();
    _changed();
  }

  void undo() {
    if (strokes.isNotEmpty) strokes.removeLast();
    _changed();
  }

  @override
  void dispose() {
    empty.dispose();
    super.dispose();
  }
}

/// Drawing surface for a signature. The first finger (or stylus) to touch it owns the gesture until it lifts:
/// an eager recognizer wins the gesture arena at once, so a scrolling parent, a sheet or the page never moves while
/// signing, however vertical the stroke. Extra fingers are ignored.
class SignaturePad extends StatefulWidget {
  const SignaturePad({super.key, required this.controller, required this.color, required this.width, required this.semanticLabel});
  final SignaturePadController controller;
  final Color color;
  final double width;
  final String semanticLabel;

  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<SignaturePad> {
  int? _pointer;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      child: RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        gestures: {EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(EagerGestureRecognizer.new, (_) {})},
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) {
            if (_pointer != null) return;
            _pointer = e.pointer;
            widget.controller.start(e.localPosition);
          },
          onPointerMove: (e) {
            if (e.pointer == _pointer) widget.controller.extend(e.localPosition);
          },
          onPointerUp: (e) {
            if (e.pointer == _pointer) _pointer = null;
          },
          onPointerCancel: (e) {
            if (e.pointer == _pointer) _pointer = null;
          },
          // Each new point repaints the ink only (the painter listens to the controller): no widget rebuilds, so no
          // relayout or repaint of the screen around the pad (round 8 #68).
          child: RepaintBoundary(
            child: CustomPaint(painter: _PadPainter(widget.controller, widget.color, widget.width), size: Size.infinite),
          ),
        ),
      ),
    );
  }
}

class _PadPainter extends CustomPainter {
  _PadPainter(this.pad, this.color, this.width) : super(repaint: pad);
  final SignaturePadController pad;
  final Color color;
  final double width;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final s in pad.strokes) {
      if (s.length == 1) {
        canvas.drawCircle(s.first, width / 2, Paint()..color = color);
        continue;
      }
      canvas.drawPath(Path()..addPolygon(s, false), paint);
    }
  }

  @override
  bool shouldRepaint(_PadPainter old) => old.pad != pad || old.color != color || old.width != width;
}
