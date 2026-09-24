import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/utilities/l10n_x.dart';
import 'edit_items.dart';

enum CanvasTool { select, text, pen, highlighterPen, highlight, underline, strikeout, note, rect, circle, line, arrow, whiteout, stamp, editText }

/// Live style for new items.
class ToolStyle {
  const ToolStyle({this.color = 0xFF3525CD, this.width = 3, this.opacity = 1, this.fontSize = 14, this.font = FontKind.sans, this.stampText = 'APPROVED'});
  final int color;
  final double width;
  final double opacity;
  final double fontSize;
  final FontKind font;
  final String stampText;
  ToolStyle copyWith({int? color, double? width, double? opacity, double? fontSize, FontKind? font, String? stampText}) => ToolStyle(
    color: color ?? this.color,
    width: width ?? this.width,
    opacity: opacity ?? this.opacity,
    fontSize: fontSize ?? this.fontSize,
    font: font ?? this.font,
    stampText: stampText ?? this.stampText,
  );
  int get argb => (color & 0x00FFFFFF) | ((opacity * 255).round() << 24);
}

/// A text object that already exists in the PDF, shown for "Edit existing text".
class ExistingText {
  const ExistingText(this.index, this.text, this.viewRect, this.fontSize);
  final int index;
  final String text;
  final Rect viewRect;
  final double fontSize;
}

/// View-points rect → PDF page-space rect (y up, unrotated) for a pdfrx page.
Rect viewRectToPage(Rect r, PdfPage page) {
  final rot = page.rotation.index;
  final uw = rot.isOdd ? page.height : page.width, uh = rot.isOdd ? page.width : page.height;
  Offset f(double x, double y) => switch (rot) {
    1 => Offset(y, x),
    2 => Offset(uw - x, y),
    3 => Offset(uw - y, uh - x),
    _ => Offset(x, uh - y),
  };
  return Rect.fromPoints(f(r.left, r.top), f(r.right, r.bottom));
}

class PageEditCanvas extends StatefulWidget {
  const PageEditCanvas({
    super.key,
    required this.doc,
    required this.pageIndex,
    required this.items,
    required this.tool,
    required this.style,
    required this.onAdd,
    required this.onUpdate,
    required this.onSelect,
    this.selectedId,
    this.onRequestText,
    this.existingText = const [],
    this.existingEdits = const {},
    this.onTapExisting,
    this.onMoveExisting,
  });

  final PdfDocument doc;
  final int pageIndex;
  final List<EditItem> items; // this page's items
  final CanvasTool tool;
  final ToolStyle style;
  final String? selectedId;
  final void Function(EditItem) onAdd;
  final void Function(EditItem) onUpdate;
  final void Function(String?) onSelect;

  /// Asks the host for text (new text box / sticky note); returns null when cancelled.
  final Future<String?> Function({String? initial, bool note})? onRequestText;

  final List<ExistingText> existingText;
  final Map<int, ({Offset delta, String? text, bool deleted})> existingEdits;
  final void Function(ExistingText)? onTapExisting;
  final void Function(ExistingText, Offset delta)? onMoveExisting;

  @override
  State<PageEditCanvas> createState() => _PageEditCanvasState();
}

class _PageEditCanvasState extends State<PageEditCanvas> {
  PdfPageText? _text;
  List<Offset>? _stroke;
  Offset? _dragStart, _dragNow;
  String? _moving; // item id being dragged
  bool _resizing = false;
  int? _movingExisting;
  Offset _existingDelta = Offset.zero;

  PdfPage get _page => widget.doc.pages[widget.pageIndex];

  @override
  void initState() {
    super.initState();
    _loadText();
  }

  @override
  void didUpdateWidget(PageEditCanvas old) {
    super.didUpdateWidget(old);
    if (old.pageIndex != widget.pageIndex) {
      _text = null;
      _loadText();
    }
  }

  Future<void> _loadText() async {
    try {
      final t = await _page.loadStructuredText();
      if (mounted) setState(() => _text = t);
    } catch (_) {
      // no text layer
    }
  }

  EditItem? _hit(Offset p) {
    for (final i in widget.items.reversed) {
      if (i.bounds.inflate(8).contains(p)) return i;
    }
    return null;
  }

  /// Character boxes under a drag rectangle, grouped into line rects (view + page space).
  (List<Rect>, List<Rect>) _textLinesIn(Rect sel) {
    final t = _text;
    if (t == null || t.charRects.isEmpty) return (const [], const []);
    final size = Size(_page.width, _page.height);
    final view = <Rect>[], pageR = <Rect>[];
    Rect? curV, curP;
    double? lineY;
    for (final pr in t.charRects) {
      if (pr.isEmpty) continue;
      final vr = pr.toRect(page: _page, scaledPageSize: size);
      if (!vr.overlaps(sel)) continue;
      final pageRect = Rect.fromLTRB(pr.left, pr.bottom, pr.right, pr.top);
      if (lineY != null && (vr.center.dy - lineY).abs() < vr.height * .6 && curV != null) {
        curV = curV.expandToInclude(vr);
        curP = curP!.expandToInclude(pageRect);
      } else {
        if (curV != null) {
          view.add(curV);
          pageR.add(curP!);
        }
        curV = vr;
        curP = pageRect;
        lineY = vr.center.dy;
      }
    }
    if (curV != null) {
      view.add(curV);
      pageR.add(curP!);
    }
    return (view, pageR);
  }

  Future<void> _tap(Offset p) async {
    final s = widget.style;
    switch (widget.tool) {
      case CanvasTool.select:
        widget.onSelect(_hit(p)?.id);
      case CanvasTool.editText:
        final hit = widget.existingText.where((e) => e.viewRect.inflate(4).contains(p)).lastOrNull;
        if (hit != null) widget.onTapExisting?.call(hit);
      case CanvasTool.text:
        final text = await widget.onRequestText?.call();
        if (text == null || text.trim().isEmpty) return;
        final lines = text.split('\n');
        final w = lines.map((l) => l.length).reduce(math.max) * s.fontSize * .55 + 8;
        final item = TextItem(
          page: widget.pageIndex,
          box: Rect.fromLTWH(p.dx, p.dy, w.clamp(40, _page.width - p.dx), lines.length * s.fontSize * 1.25 + 4),
          text: text,
          size: s.fontSize,
          color: s.color,
          font: s.font,
        );
        widget.onAdd(item);
        widget.onSelect(item.id);
      case CanvasTool.note:
        final text = await widget.onRequestText?.call(note: true);
        if (text == null || text.trim().isEmpty) return;
        widget.onAdd(NoteItem(page: widget.pageIndex, at: p, text: text, color: s.color));
      case CanvasTool.stamp:
        final size = s.fontSize.clamp(14, 40).toDouble();
        final w = s.stampText.length * size * .68 + size;
        final item = TextItem(
          page: widget.pageIndex,
          box: Rect.fromCenter(center: p, width: w, height: size * 2),
          text: s.stampText,
          size: size,
          color: s.color,
          bold: true,
          border: true,
        );
        widget.onAdd(item);
        widget.onSelect(item.id);
      default:
        break;
    }
  }

  void _panStart(Offset p) {
    if (widget.tool == CanvasTool.select) {
      final sel = widget.items.where((i) => i.id == widget.selectedId).firstOrNull;
      if (sel != null && (p - sel.bounds.bottomRight).distance < 28) {
        _resizing = true;
        _moving = sel.id;
        return;
      }
      final hit = _hit(p);
      if (hit != null) {
        _moving = hit.id;
        widget.onSelect(hit.id);
      }
      return;
    }
    if (widget.tool == CanvasTool.editText) {
      final hit = widget.existingText.where((e) => e.viewRect.inflate(4).contains(p)).lastOrNull;
      if (hit != null) {
        _movingExisting = hit.index;
        _existingDelta = Offset.zero;
      }
      return;
    }
    if (widget.tool == CanvasTool.pen || widget.tool == CanvasTool.highlighterPen) {
      setState(() => _stroke = [p]);
    } else {
      setState(() {
        _dragStart = p;
        _dragNow = p;
      });
    }
  }

  void _panUpdate(Offset p, Offset delta) {
    if (_moving != null) {
      final it = widget.items.firstWhere((i) => i.id == _moving);
      if (_resizing) {
        final b = it.bounds;
        final nb = Rect.fromLTRB(b.left, b.top, math.max(b.left + 16, p.dx), math.max(b.top + 12, p.dy));
        if (it is ImageItem) {
          final ratio = b.width / b.height; // keep aspect for images/signatures
          widget.onUpdate(it.resized(Rect.fromLTWH(b.left, b.top, nb.width, nb.width / ratio)));
        } else if (it is TextItem) {
          widget.onUpdate(it.copy(box: nb, size: it.size * (nb.height / b.height)));
        } else {
          widget.onUpdate(it.resized(nb));
        }
      } else {
        widget.onUpdate(it.moved(delta));
      }
      return;
    }
    if (_movingExisting != null) {
      setState(() => _existingDelta += delta);
      return;
    }
    if (_stroke != null) {
      setState(() => _stroke!.add(p));
    } else if (_dragStart != null) {
      setState(() => _dragNow = p);
    }
  }

  void _panEnd() {
    final s = widget.style;
    if (_moving != null) {
      _moving = null;
      _resizing = false;
      return;
    }
    if (_movingExisting != null) {
      final e = widget.existingText.firstWhere((x) => x.index == _movingExisting);
      widget.onMoveExisting?.call(e, _existingDelta);
      setState(() {
        _movingExisting = null;
        _existingDelta = Offset.zero;
      });
      return;
    }
    if (_stroke != null) {
      if (_stroke!.length > 1) {
        final hl = widget.tool == CanvasTool.highlighterPen;
        widget.onAdd(InkItem(page: widget.pageIndex, strokes: [_stroke!], color: s.color, width: hl ? math.max(s.width, 12) : s.width, highlighter: hl));
      }
      setState(() => _stroke = null);
      return;
    }
    final a = _dragStart, b = _dragNow;
    setState(() => _dragStart = _dragNow = null);
    if (a == null || b == null || (a - b).distance < 6) return;
    final r = Rect.fromPoints(a, b);
    switch (widget.tool) {
      case CanvasTool.highlight || CanvasTool.underline || CanvasTool.strikeout:
        final (view, pageR) = _textLinesIn(r);
        final kind = switch (widget.tool) {
          CanvasTool.underline => MarkupKind.underline,
          CanvasTool.strikeout => MarkupKind.strikeout,
          _ => MarkupKind.highlight,
        };
        // Scanned pages have no text boxes: fall back to the dragged area.
        widget.onAdd(MarkupItem(page: widget.pageIndex, kind: kind, viewRects: view.isEmpty ? [r] : view, pageRects: pageR.isEmpty ? [viewRectToPage(r, _page)] : pageR, color: s.color));
      case CanvasTool.rect:
        widget.onAdd(ShapeItem(page: widget.pageIndex, kind: ShapeKind.rect, a: a, b: b, color: s.color, width: s.width));
      case CanvasTool.circle:
        widget.onAdd(ShapeItem(page: widget.pageIndex, kind: ShapeKind.circle, a: a, b: b, color: s.color, width: s.width));
      case CanvasTool.line:
        widget.onAdd(ShapeItem(page: widget.pageIndex, kind: ShapeKind.line, a: a, b: b, color: s.color, width: s.width));
      case CanvasTool.arrow:
        widget.onAdd(ShapeItem(page: widget.pageIndex, kind: ShapeKind.arrow, a: a, b: b, color: s.color, width: s.width));
      case CanvasTool.whiteout:
        widget.onAdd(WhiteoutItem(page: widget.pageIndex, box: r));
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final page = _page;
    return Semantics(
      container: true,
      label: context.l10n.commonPageOf(widget.pageIndex + 1, widget.doc.pages.length),
      child: AspectRatio(
        aspectRatio: page.width / page.height,
        child: LayoutBuilder(
          builder: (context, box) {
            final k = box.maxWidth / page.width;
            Offset toPt(Offset px) => px / k;
            final canvas = Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.modal(c)),
                    child: PdfPageView(document: widget.doc, pageNumber: widget.pageIndex + 1, maximumDpi: 220),
                  ),
                ),
                // existing text objects (Edit Text)
                if (widget.tool == CanvasTool.editText)
                  for (final e in widget.existingText)
                    Builder(
                      builder: (context) {
                        final ed = widget.existingEdits[e.index];
                        if (ed?.deleted ?? false) return const SizedBox();
                        final d = (ed?.delta ?? Offset.zero) + (e.index == _movingExisting ? _existingDelta : Offset.zero);
                        final r = e.viewRect.shift(d);
                        return Positioned(
                          left: r.left * k - 2,
                          top: r.top * k - 2,
                          width: r.width * k + 4,
                          height: r.height * k + 4,
                          child: IgnorePointer(
                            child: Container(
                              decoration: BoxDecoration(
                                color: ed?.text != null ? Colors.white : c.brand.withValues(alpha: .06),
                                border: Border.all(
                                  color: c.brand.withValues(alpha: ed != null ? .9 : .35),
                                  width: ed != null ? 2 : 1,
                                ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: ed?.text == null
                                  ? null
                                  : FittedBox(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        ed!.text!,
                                        style: TextStyle(fontSize: e.fontSize * k, color: Colors.black),
                                      ),
                                    ),
                            ),
                          ),
                        );
                      },
                    ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _ItemsPainter(
                        items: widget.items,
                        k: k,
                        selectedId: widget.selectedId,
                        brand: c.brand,
                        draftStroke: _stroke,
                        draftRect: _dragStart == null || _dragNow == null ? null : Rect.fromPoints(_dragStart!, _dragNow!),
                        draftTool: widget.tool,
                        style: widget.style,
                      ),
                    ),
                  ),
                ),
                for (final i in widget.items)
                  if (i is TextItem)
                    Positioned(
                      left: i.box.left * k,
                      top: i.box.top * k,
                      width: i.box.width * k,
                      height: i.box.height * k,
                      child: IgnorePointer(
                        child: Container(
                          padding: i.border ? EdgeInsets.all(i.size * .5 * k) : EdgeInsets.zero,
                          decoration: i.border
                              ? BoxDecoration(
                                  border: Border.all(color: Color(i.color), width: 2.4 * k),
                                )
                              : null,
                          child: Text(
                            i.text,
                            textAlign: switch (i.align) {
                              TextAlignKind.left => TextAlign.left,
                              TextAlignKind.center => TextAlign.center,
                              TextAlignKind.right => TextAlign.right,
                            },
                            style: TextStyle(
                              fontFamily: switch (i.font) {
                                FontKind.sans => 'Inter',
                                FontKind.serif => 'serif',
                                FontKind.mono => 'monospace',
                              },
                              fontSize: i.size * k,
                              height: 1.25,
                              color: Color(i.color),
                              fontWeight: i.bold ? FontWeight.w700 : FontWeight.w400,
                              fontStyle: i.italic ? FontStyle.italic : FontStyle.normal,
                              decoration: TextDecoration.combine([if (i.underline) TextDecoration.underline, if (i.strike) TextDecoration.lineThrough]),
                              decorationColor: Color(i.color),
                            ),
                          ),
                        ),
                      ),
                    )
                  else if (i is ImageItem)
                    Positioned(
                      left: i.box.left * k,
                      top: i.box.top * k,
                      width: i.box.width * k,
                      height: i.box.height * k,
                      child: IgnorePointer(
                        child: RotatedBox(
                          quarterTurns: i.turns,
                          child: Image.file(File(i.path), fit: BoxFit.fill),
                        ),
                      ),
                    ),
                // selection chrome
                for (final i in widget.items.where((i) => i.id == widget.selectedId))
                  Positioned(
                    left: i.bounds.left * k - 4,
                    top: i.bounds.top * k - 4,
                    width: i.bounds.width * k + 8,
                    height: i.bounds.height * k + 8,
                    child: IgnorePointer(
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                border: Border.all(color: c.brand, width: 2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                          for (final a in [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft])
                            Align(
                              alignment: a,
                              child: Transform.translate(
                                offset: Offset(a.x * 6, a.y * 6),
                                child: Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
                                ),
                              ),
                            ),
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Transform.translate(
                              offset: const Offset(8, 8),
                              child: Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: c.brand,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(Icons.open_in_full_rounded, size: 12, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) => _tap(toPt(d.localPosition)),
                    onPanStart: (d) => _panStart(toPt(d.localPosition)),
                    onPanUpdate: (d) => _panUpdate(toPt(d.localPosition), d.delta / k),
                    onPanEnd: (_) => _panEnd(),
                  ),
                ),
              ],
            );
            return canvas;
          },
        ),
      ),
    );
  }
}

class _ItemsPainter extends CustomPainter {
  _ItemsPainter({required this.items, required this.k, required this.selectedId, required this.brand, this.draftStroke, this.draftRect, required this.draftTool, required this.style});
  final List<EditItem> items;
  final double k;
  final String? selectedId;
  final Color brand;
  final List<Offset>? draftStroke;
  final Rect? draftRect;
  final CanvasTool draftTool;
  final ToolStyle style;

  Rect _s(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);

  void _path(Canvas canvas, List<Offset> pts, Paint p) {
    if (pts.length < 2) return;
    final path = Path()..moveTo(pts.first.dx * k, pts.first.dy * k);
    for (final q in pts.skip(1)) {
      path.lineTo(q.dx * k, q.dy * k);
    }
    canvas.drawPath(path, p);
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final i in items) {
      switch (i) {
        case WhiteoutItem():
          canvas.drawRect(_s(i.box), Paint()..color = Color(i.color));
        case InkItem():
          final p = Paint()
            ..color = i.highlighter ? Color(i.color).withValues(alpha: .4) : Color(i.color)
            ..strokeWidth = i.width * k
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round;
          for (final s in i.strokes) {
            _path(canvas, s, p);
          }
        case ShapeItem():
          final p = Paint()
            ..color = Color(i.color)
            ..strokeWidth = i.width * k
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round;
          switch (i.kind) {
            case ShapeKind.rect:
              canvas.drawRect(_s(Rect.fromPoints(i.a, i.b)), p);
            case ShapeKind.circle:
              canvas.drawOval(_s(Rect.fromPoints(i.a, i.b)), p);
            case ShapeKind.line:
              _path(canvas, [i.a, i.b], p);
            case ShapeKind.arrow:
              _path(canvas, [i.a, i.b], p);
              _path(canvas, arrowHead(i.a, i.b, 14 + i.width * 2), p);
          }
        case MarkupItem():
          for (final r in i.viewRects) {
            final s = _s(r);
            switch (i.kind) {
              case MarkupKind.highlight:
                canvas.drawRect(s, Paint()..color = Color(i.color).withValues(alpha: .38));
              case MarkupKind.underline:
                canvas.drawRect(Rect.fromLTWH(s.left, s.bottom - 1.5 * k, s.width, 1.5 * k), Paint()..color = Color(i.color));
              case MarkupKind.strikeout:
                canvas.drawRect(Rect.fromLTWH(s.left, s.center.dy - .75 * k, s.width, 1.5 * k), Paint()..color = Color(i.color));
            }
          }
        case NoteItem():
          final c = Offset(i.at.dx * k, i.at.dy * k);
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: 22 * k, height: 22 * k), Radius.circular(4 * k)), Paint()..color = Color(i.color));
          canvas.drawRect(Rect.fromCenter(center: c, width: 12 * k, height: 2 * k), Paint()..color = Colors.white);
        case TextItem() || ImageItem():
          break;
      }
    }
    final ds = draftStroke;
    if (ds != null) {
      final hl = draftTool == CanvasTool.highlighterPen;
      _path(
        canvas,
        ds,
        Paint()
          ..color = hl ? Color(style.color).withValues(alpha: .4) : Color(style.color)
          ..strokeWidth = (hl ? math.max(style.width, 12) : style.width) * k
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
    final dr = draftRect;
    if (dr != null) {
      final s = _s(dr);
      final p = Paint()
        ..color = Color(style.color)
        ..strokeWidth = style.width * k
        ..style = PaintingStyle.stroke;
      switch (draftTool) {
        case CanvasTool.circle:
          canvas.drawOval(s, p);
        case CanvasTool.line || CanvasTool.arrow:
          canvas.drawLine(Offset(dr.left, dr.top) * k, Offset(dr.right, dr.bottom) * k, p);
        case CanvasTool.whiteout:
          canvas.drawRect(s, Paint()..color = Colors.white);
          canvas.drawRect(
            s,
            Paint()
              ..color = brand
              ..style = PaintingStyle.stroke,
          );
        case CanvasTool.highlight || CanvasTool.underline || CanvasTool.strikeout:
          canvas.drawRect(s, Paint()..color = brand.withValues(alpha: .12));
          canvas.drawRect(
            s,
            Paint()
              ..color = brand
              ..style = PaintingStyle.stroke,
          );
        default:
          canvas.drawRect(s, p);
      }
    }
  }

  @override
  bool shouldRepaint(_ItemsPainter old) => true;
}
