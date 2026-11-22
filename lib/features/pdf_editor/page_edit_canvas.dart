import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/pdf/pdfium_edit.dart' show LineAlign, PathVerb, PathOp, RecognizedLine, TextFit;
import '../../core/pdf/scan_patch.dart' show unuprightPoint;
import '../../core/utilities/l10n_x.dart';
import '../tools/workspace_ui.dart';
import 'edit_items.dart';
import 'object_controls.dart';

enum CanvasTool { select, text, pen, highlighterPen, highlight, underline, strikeout, note, shape, whiteout, stamp, editText, erase }

/// Live style for new items.
class ToolStyle {
  const ToolStyle({
    this.color = 0xFF3525CD,
    this.fill = 0,
    this.width = 3,
    this.opacity = 1,
    this.fontSize = 16,
    this.font = FontKind.sans,
    this.stampText = 'APPROVED',
    this.shape = ShapeKind.rect,
    this.cover = 0xFFFFFFFF,
    this.coverStrip = false,
    this.coverGrain = false,
    this.coverFeather = 0,
    this.straighten = false,
    this.fontFamily,
    this.fontWeight,
    this.fontItalic = false,
  });

  /// Add Text's font-library family / weight / slant for new text (round 11); null family: the classic [font].
  final String? fontFamily;
  final int? fontWeight;
  final bool fontItalic;
  final bool straighten; // pen strokes that are nearly a line / box / ellipse become that shape
  final int cover; // whiteout colour
  final bool coverStrip; // whiteout snaps to the text lines under the drag
  final bool coverGrain;
  final double coverFeather;
  final int color;
  final int fill; // 0 = none
  final double width;
  final double opacity;
  final double fontSize;
  final FontKind font;
  final String stampText;
  final ShapeKind shape;
  ToolStyle copyWith({
    int? color,
    int? fill,
    double? width,
    double? opacity,
    double? fontSize,
    FontKind? font,
    String? stampText,
    ShapeKind? shape,
    int? cover,
    bool? coverStrip,
    bool? coverGrain,
    double? coverFeather,
    bool? straighten,
    String? fontFamily,
    int? fontWeight,
    bool? fontItalic,
  }) => ToolStyle(
    fontFamily: fontFamily ?? this.fontFamily,
    fontWeight: fontWeight ?? this.fontWeight,
    fontItalic: fontItalic ?? this.fontItalic,
    straighten: straighten ?? this.straighten,
    cover: cover ?? this.cover,
    coverStrip: coverStrip ?? this.coverStrip,
    coverGrain: coverGrain ?? this.coverGrain,
    coverFeather: coverFeather ?? this.coverFeather,
    color: color ?? this.color,
    fill: fill ?? this.fill,
    width: width ?? this.width,
    opacity: opacity ?? this.opacity,
    fontSize: fontSize ?? this.fontSize,
    font: font ?? this.font,
    stampText: stampText ?? this.stampText,
    shape: shape ?? this.shape,
  );
}

/// A text object that already exists in the PDF, shown for "Edit existing text".
class ExistingText {
  const ExistingText(this.index, this.text, this.viewRect, this.style, {this.ocr, this.members = const []});
  final int index;
  final String text;
  final Rect viewRect;
  final SourceTextStyle style;

  /// The other objects of a line drawn one object per word / glyph ([TextObjectEdit.members]).
  final List<int> members;

  /// A line recognised by OCR on a scan (no PDF object behind it; [index] is negative).
  final RecognizedLine? ocr;
}

/// A long press of one finger: a second finger landing before the deadline turns it down, so the pinch it starts
/// keeps both pointers.
class _OneFingerLongPress extends LongPressGestureRecognizer {
  _OneFingerLongPress({super.debugOwner});

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (state == GestureRecognizerState.possible && event.pointer != primaryPointer) {
      resolve(GestureDisposition.rejected);
      return;
    }
    super.addAllowedPointer(event);
  }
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

String fontFamilyFor(FontKind f) => switch (f) {
  FontKind.sans => 'Inter',
  FontKind.serif => 'serif',
  FontKind.mono => 'monospace',
};

/// What a drag on the canvas is doing.
enum _DragKind { move, resize, rotate, endA, endB, existing }

/// What a touch on the zoomable canvas turned into: the selected object / the active tool, or the page view.
enum _Gesture { edit, view }

class _Drag {
  _Drag(this.kind, this.start, this.item, {this.handle});
  final _DragKind kind;
  final Offset start; // view point where the drag began
  final EditItem item; // item as it was when the drag began (absolute updates → no drift)
  final Handle? handle;
}

/// One page of the editor. Reads and writes [history] directly; every drag/resize/rotate is one undo step.
class PageEditCanvas extends StatefulWidget {
  const PageEditCanvas({
    super.key,
    required this.doc,
    required this.pageIndex,
    required this.history,
    required this.onChanged,
    required this.tool,
    required this.style,
    required this.onSelect,
    this.selectedId,
    this.onRequestText,
    this.existingText = const [],
    this.onTapExisting,
    this.pictures = const [],
    this.onTapPicture,
    this.viewport,
    this.focusId,
    this.panOffObject = false,
    this.onTapSelected,
    this.hidden = const {},
    this.stylusOnly = false,
    this.snap = false,
    this.sizeLabel = false,
    this.selectionBar,
    this.group = const {},
    this.onLongPressItem,
    this.textPreviews = const {},
    this.onDragExisting,
  });

  /// A drag starting on a recognised (OCR) line that has no preview yet: the host renders its scanned letters as a
  /// layer ([TextEditPreview.letters]) so they move with the finger from the first frame (round 16).
  final void Function(TextObjectEdit)? onDragExisting;

  /// Multi-select: the other objects selected together with [selectedId]; dragging any of them moves them all.
  final Set<String> group;

  /// A long press on an added object (the host adds it to / removes it from the multi-selection).
  final void Function(String id)? onLongPressItem;

  /// PDFium renderings of changed existing text by [TextObjectEdit.previewId] ([renderTextEditPreview]); shown instead
  /// of the Flutter approximation while their key matches the edit (a recognised line's always: its letters are a
  /// layer the canvas moves itself).
  final Map<String, TextEditPreview> textPreviews;

  /// Moving an object snaps its centre to the page's vertical / horizontal centre line (with guides).
  final bool snap;

  /// Shows the selected object's size (points) above it.
  final bool sizeLabel;

  /// Actions shown just under the selected object (Add Image: rotate · crop · duplicate · delete).
  final Widget? selectionBar;

  /// Palm rejection: pen / marker strokes only come from a stylus; a finger pans and zooms the page.
  final bool stylusOnly;

  /// Items not drawn and not hit (Whiteout studio: masks switched off with the eye).
  final Set<String> hidden;

  final PdfDocument doc;
  final int pageIndex;
  final EditHistory history;
  final VoidCallback onChanged; // host setState
  final CanvasTool tool;
  final ToolStyle style;
  final String? selectedId;
  final void Function(String?) onSelect;

  /// Asks the host for text (new text box / sticky note); returns null when cancelled.
  final Future<String?> Function({String? initial, bool note})? onRequestText;

  final List<ExistingText> existingText;
  final void Function(ExistingText)? onTapExisting;

  /// Round 24: the page's own pictures (Edit Text): a tap on one not yet edited calls [onTapPicture].
  final List<({int index, Rect view})> pictures;
  final void Function(({int index, Rect view}))? onTapPicture;

  /// The pinch-zoom / pan view of the page, when the host controls it (focus zoom, reset on page change).
  /// Without one the canvas keeps its own and takes the page's proportions.
  final TransformationController? viewport;

  /// The object being edited in focus: the view zooms to it (if it is small on screen); null zooms back out.
  final String? focusId;

  /// Focused editing: one finger off the selected object pans the page instead of using the tool.
  final bool panOffObject;

  /// A tap on the object that is already selected (e.g. to edit a text box's words).
  final void Function(EditItem)? onTapSelected;

  @override
  State<PageEditCanvas> createState() => _PageEditCanvasState();
}

class _PageEditCanvasState extends State<PageEditCanvas> with SingleTickerProviderStateMixin {
  PdfPageText? _text;
  final _draft = _Draft();
  _Drag? _drag;
  Map<String, EditItem>? _groupStart; // a multi-selection being dragged: where each member started
  double _k = 1; // screen px per view point at zoom 1 (set in build)
  // Zoomable canvas (editor)
  Offset _pageOrigin = Offset.zero; // where the fitted page sits in the canvas
  Size _box = Size.zero;
  _Gesture? _gesture;
  Matrix4? _viewStart;
  Offset? _focalStart;
  Matrix4? _animFrom;
  Matrix4? _focusSet; // the focus view this canvas set last (see _refocus)
  bool _refocusQueued = false;
  bool _touched = false; // the pinch hint fades at the first touch
  Offset? _down; // where the finger went down: an edit starts there, not where the gesture won its slop
  final _ownView = TransformationController();
  TransformationController get _vp => widget.viewport ?? _ownView;
  late final _anim = AnimationController(vsync: this)..addListener(_onAnim);

  PdfPage get _page => widget.doc.pages[widget.pageIndex];
  EditHistory get _h => widget.history;

  /// This page's new content (text-object edits are drawn by the Edit Text overlay instead).
  List<EditItem> get _items => [
    for (final i in _h.items)
      if (i.page == widget.pageIndex && i is! TextObjectEdit && !widget.hidden.contains(i.id)) i,
  ];
  EditItem? get _selected => _items.where((i) => i.id == widget.selectedId).firstOrNull;
  Map<int, TextObjectEdit> get _objectEdits => {
    for (final e in _h.items.whereType<TextObjectEdit>())
      if (e.page == widget.pageIndex) e.index: e,
  };

  double get _zoom => _vp.value.getMaxScaleOnAxis();
  double get _kv => _k * _zoom; // screen px per view point, zoom included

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
      _anim.stop();
      _vp.value = Matrix4.identity();
    } else if (old.focusId != widget.focusId) {
      _animFrom = _vp.value.clone();
      _anim
        // Reduced motion: 1 ms, so the jump lands on the next frame, never synchronously during this build (audit
        // 2026-11-21: Add Image's viewport listener was dirtied mid-build).
        ..duration = PMotion.size(context, const Duration(milliseconds: 280))
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    _ownView.dispose();
    _draft.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------------------------- zoom & pan

  /// Scale [s] with translation [t], kept so the zoomed page area always covers the canvas.
  Matrix4 _view(double s, Offset t) {
    final tx = t.dx.clamp(_box.width * (1 - s), 0.0), ty = t.dy.clamp(_box.height * (1 - s), 0.0);
    return Matrix4.diagonal3Values(s, s, 1)..setTranslationRaw(tx, ty, 0);
  }

  /// The view for the focused object: zoomed until text reads at about 22 px (at most 2.5×, and never so far
  /// that the object stops fitting), centred on it. No focus: the whole page.
  (double, Offset) _focusView() {
    final it = _items.where((i) => i.id == widget.focusId).firstOrNull;
    if (it == null || _box.isEmpty) return (1, Offset.zero);
    final b = it.bounds;
    final r = Rect.fromLTRB(b.left * _k, b.top * _k, b.right * _k, b.bottom * _k).shift(_pageOrigin);
    final fit = (it is TextItem ? .9 : .6) * math.min(_box.width / math.max(r.width, 1), _box.height / math.max(r.height, 1));
    final wanted = it is TextItem ? 22 / math.max(it.size * _k, .1) : fit;
    final s = math.min(wanted, fit).clamp(1.0, 2.5);
    return (s, _box.center(Offset.zero) - r.center * s);
  }

  void _onAnim() {
    final from = _animFrom, v = _vp;
    if (from == null) return;
    final (s1, t1) = _focusView(); // re-read every frame: the canvas grows while the editor chrome slides away
    final a = Curves.easeOutCubic.transform(_anim.value);
    final s0 = from.getMaxScaleOnAxis();
    v.value = _focusSet = _view(s0 + (s1 - s0) * a, Offset.lerp(Offset(from.storage[12], from.storage[13]), t1, a)!);
  }

  /// The canvas changed size after the focus animation ended (the Add Text sheet's keyboard closing, the editor
  /// chrome leaving): a view still holding that zoom is computed again for the new canvas, else the object stays at
  /// the small canvas's zoom, off centre, even off screen. A view moved since (pinch, pan, a host's reset) is kept.
  void _refocus() {
    if (_refocusQueued || _anim.isAnimating || _focusSet == null || _vp.value != _focusSet) return;
    _refocusQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refocusQueued = false;
      if (!mounted || _anim.isAnimating || _vp.value != _focusSet) return;
      final (s, t) = _focusView();
      _vp.value = _focusSet = _view(s, t);
    });
  }

  /// Canvas point → view point (page coordinates), through the zoom.
  Offset _toPt(Offset local) {
    final q = MatrixUtils.transformPoint(Matrix4.inverted(_vp.value), local);
    return (q - _pageOrigin) / _k;
  }

  void _scaleStart(ScaleStartDetails d) {
    _anim.stop();
    // One finger on the selected object (or with a drawing tool) edits; two fingers, or one elsewhere, move the view.
    final finger = d.kind == null || d.kind == PointerDeviceKind.touch;
    final palm = widget.stylusOnly && finger && (widget.tool == CanvasTool.pen || widget.tool == CanvasTool.highlighterPen);
    if (d.pointerCount == 1 && _panStart(_toPt(_down ?? d.localFocalPoint), keepSelection: widget.panOffObject || palm)) {
      _gesture = _Gesture.edit;
      return;
    }
    _gesture = _Gesture.view;
    _viewStart = _vp.value.clone();
    _focalStart = d.localFocalPoint;
  }

  void _scaleUpdate(ScaleUpdateDetails d) {
    if (_gesture == _Gesture.edit) return _panUpdate(_toPt(d.localFocalPoint));
    final m0 = _viewStart, f0 = _focalStart;
    if (_gesture != _Gesture.view || m0 == null || f0 == null) return;
    final s = (m0.getMaxScaleOnAxis() * d.scale).clamp(1.0, 5.0);
    if (d.pointerCount >= 2 && (d.scale - 1).abs() > .04) markPinchLearned(context);
    final under = MatrixUtils.transformPoint(Matrix4.inverted(m0), f0); // stays under the fingers
    _vp.value = _view(s, d.localFocalPoint - under * s);
  }

  void _scaleEnd(ScaleEndDetails d) {
    final g = _gesture;
    _gesture = null;
    if (g != _Gesture.edit) return;
    // A second finger landed: the recognizer restarts as a pinch, so a just-begun stroke or frame is dropped.
    if (d.pointerCount > 1 && _drag == null) {
      _draft.clear();
      return;
    }
    _panEnd();
  }

  Future<void> _loadText() async {
    final index = widget.pageIndex;
    try {
      final t = await _page.loadStructuredText();
      // A slower load for the page swiped away from must not replace the current page's text (highlights would
      // take the other page's character boxes).
      if (mounted && widget.pageIndex == index) setState(() => _text = t);
    } catch (_) {
      // no text layer
    }
  }

  EditItem? _hit(Offset p) {
    for (final i in _items.reversed) {
      if (i is ImageObjectEdit && i.deleted) continue;
      if (itemContains(i, p, tolerance: 6 / _kv + 2)) return i;
    }
    return null;
  }

  ExistingText? _hitExisting(Offset p) => widget.tool == CanvasTool.editText
      ? widget.existingText.where((e) {
          if (_objectEdits[e.index]?.deleted ?? false) return false;
          final d = _objectEdits[e.index]?.delta ?? Offset.zero;
          return e.ocr?.angle != null ? e.ocr!.covers(p - d, slack: 4) : e.viewRect.shift(d).inflate(4).contains(p);
        }).lastOrNull
      : null;

  void _add(EditItem item, {bool select = true}) {
    _h.add(item);
    widget.onChanged();
    if (select) widget.onSelect(item.id);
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
    // Objects win over tools: tapping an item selects it in every tool (the eraser removes it).
    final hit = _hit(p);
    if (hit != null && widget.tool == CanvasTool.erase) {
      _h.remove(hit.id);
      if (hit.id == widget.selectedId) widget.onSelect(null);
      widget.onChanged();
      return;
    }
    if (hit != null) {
      hit.id == widget.selectedId ? widget.onTapSelected?.call(hit) : widget.onSelect(hit.id);
      return;
    }
    final existing = _hitExisting(p);
    if (existing != null) {
      widget.onSelect(null);
      widget.onTapExisting?.call(existing);
      return;
    }
    final picture = widget.tool == CanvasTool.editText ? widget.pictures.where((x) => x.view.contains(p) && !_items.any((i) => i is ImageObjectEdit && i.index == x.index && !i.deleted)).lastOrNull : null;
    if (picture != null) {
      widget.onTapPicture?.call(picture);
      return;
    }
    if (widget.selectedId != null) {
      widget.onSelect(null); // first tap on empty page just deselects
      return;
    }
    switch (widget.tool) {
      case CanvasTool.text:
        final text = await widget.onRequestText?.call();
        if (text == null || text.trim().isEmpty) return;
        final lines = text.split('\n');
        // Readable on any page: the size is meant for a Letter/A4-wide page and grows with larger (scanned) pages.
        final size = (s.fontSize * math.max(1, _page.width / 612)).roundToDouble();
        final item = TextItem(
          page: widget.pageIndex,
          box: Rect.zero,
          text: text,
          size: size,
          color: s.color,
          font: s.font,
          family: s.fontFamily,
          weight: s.fontWeight,
          bold: (s.fontWeight ?? 400) >= 600,
          italic: s.fontItalic,
        );
        final w = lines.map((l) => textItemLineWidth(item, l, size)).reduce(math.max) + 8;
        _add(item.copy(box: Rect.fromLTWH(p.dx, p.dy, w.clamp(40, math.max(40, _page.width - p.dx)).toDouble(), lines.length * size * 1.25 + 4)));
      case CanvasTool.note:
        final text = await widget.onRequestText?.call(note: true);
        if (text == null || text.trim().isEmpty) return;
        _add(NoteItem(page: widget.pageIndex, at: p, text: text, color: s.color));
      case CanvasTool.stamp:
        final size = s.fontSize.clamp(14, 40).toDouble();
        final w = s.stampText.length * size * .68 + size;
        _add(
          TextItem(
            page: widget.pageIndex,
            box: Rect.fromCenter(center: p, width: w, height: size * 2),
            text: s.stampText,
            size: size,
            color: s.color,
            bold: true,
            border: true,
          ),
        );
      default:
        break;
    }
  }

  /// Dragging the selected item's body moves it (its handles are [ObjectControls]'s).
  _Drag? _grabSelected(EditItem sel, Offset p) => sel is! MarkupItem && itemContains(sel, p, tolerance: 6 / _kv + 2) ? _Drag(_DragKind.move, p, sel) : null;

  /// A handle of [ObjectControls] starts a drag: absolute positions from then on ([_panUpdate]).
  void _handleStart(EditItem sel, ObjectHandle h) {
    _drag = switch (h) {
      ObjectHandle.resize => _Drag(_DragKind.resize, Offset.zero, sel, handle: Handle.bottomRight),
      ObjectHandle.stretch => _Drag(_DragKind.resize, Offset.zero, sel, handle: Handle.right),
      ObjectHandle.rotate => _Drag(_DragKind.rotate, Offset.zero, sel),
      ObjectHandle.endA => _Drag(_DragKind.endA, Offset.zero, sel),
      ObjectHandle.endB => _Drag(_DragKind.endB, Offset.zero, sel),
      ObjectHandle.delete => null,
    };
    if (_drag != null) _h.beginGesture();
  }

  /// The delete corner: the selected item (and the rest of a multi-selection) go in one undo step.
  void _delete(EditItem sel) {
    // A picture of the PDF is deleted by its edit (undo brings it back); added items are taken away.
    sel is ImageObjectEdit ? _h.replace(sel.copy(deleted: true)) : _h.removeAll({sel.id, ...widget.group});
    widget.onSelect(null);
    widget.onChanged();
  }

  /// Starts a drag at [p]: the selected object's handles/body, then the tool. False when the drag does nothing
  /// here (the zoomable canvas then pans instead). [keepSelection]: a drag off the object leaves it selected.
  bool _erasing = false;
  bool _snapX = false, _snapY = false; // the dragged object sits on the page's centre line (guides shown)

  /// Erase tool: removes whatever added item is under the finger (one undo step per drag).
  void _eraseAt(Offset p) {
    final hit = _hit(p);
    if (hit == null) return;
    _h.live(_h.items.where((i) => i.id != hit.id).toList());
    if (hit.id == widget.selectedId) widget.onSelect(null);
    widget.onChanged();
  }

  bool _panStart(Offset p, {bool keepSelection = false}) {
    if (widget.tool == CanvasTool.erase && !keepSelection) {
      _erasing = true;
      _h.beginGesture();
      _eraseAt(p);
      return true;
    }
    final sel = _selected;
    var drag = sel == null ? null : _grabSelected(sel, p);
    if (drag == null && widget.group.isNotEmpty) {
      final hit = _hit(p);
      if (hit != null && widget.group.contains(hit.id)) drag = _Drag(_DragKind.move, p, hit);
    }
    if (drag != null && drag.kind == _DragKind.move && widget.group.isNotEmpty) {
      _groupStart = {
        for (final i in _items)
          if (i.id == widget.selectedId || widget.group.contains(i.id)) i.id: i,
      };
    }
    if (drag == null && widget.tool == CanvasTool.select) {
      final hit = _hit(p);
      if (hit != null && hit is! MarkupItem) {
        widget.onSelect(hit.id);
        drag = _Drag(_DragKind.move, p, hit);
      }
    }
    if (drag == null && widget.tool == CanvasTool.editText) {
      final e = _hitExisting(p);
      if (e != null) {
        final edit = _objectEdits[e.index] ?? TextObjectEdit(page: widget.pageIndex, index: e.index, original: e.viewRect, originalText: e.text, style: e.style, ocr: e.ocr, members: e.members);
        if (e.ocr != null && !widget.textPreviews.containsKey(edit.previewId)) widget.onDragExisting?.call(edit);
        drag = _Drag(_DragKind.existing, p, edit);
      }
    }
    if (drag != null) {
      _drag = drag;
      _h.beginGesture();
      return true;
    }
    if (keepSelection) return false;
    if (sel != null) widget.onSelect(null);
    switch (widget.tool) {
      case CanvasTool.pen || CanvasTool.highlighterPen:
        _draft.begin(stroke: [p]);
      case CanvasTool.select || CanvasTool.editText || CanvasTool.text || CanvasTool.note || CanvasTool.stamp:
        return false;
      default:
        _draft.begin(at: p);
    }
    return true;
  }

  void _panUpdate(Offset p) {
    if (_erasing) return _eraseAt(p);
    final d = _drag;
    if (_groupStart case final g? when d != null && d.kind == _DragKind.move) {
      final delta = p - d.start;
      _h.live([for (final x in _h.items) g[x.id]?.moved(delta) ?? x]);
      setState(() {}); // the host hears about it once, at the end of the drag (_panEnd): no host rebuild per move
      return;
    }
    if (d != null) {
      final it = d.item;
      var next = switch (d.kind) {
        _DragKind.move || _DragKind.existing => it.moved(p - d.start),
        _DragKind.rotate => it.rotatedTo(rotationFor(it.bounds.center, p)),
        _DragKind.endA => (it as ShapeItem).copy(a: p),
        _DragKind.endB => (it as ShapeItem).copy(b: p),
        _DragKind.resize => _resized(it, d.handle!, p),
      };
      if (widget.snap && d.kind == _DragKind.move) {
        final c = next.bounds.center, tol = 8 / _kv;
        final dx = _page.width / 2 - c.dx, dy = _page.height / 2 - c.dy;
        _snapX = dx.abs() < tol;
        _snapY = dy.abs() < tol;
        if (_snapX || _snapY) next = next.moved(Offset(_snapX ? dx : 0, _snapY ? dy : 0));
      }
      _h.liveReplace(next);
      setState(() {});
      return;
    }
    // The stroke / frame being drawn repaints its own layer, no rebuild (round 10, phone perf: a setState here rebuilt
    // the canvas and repainted the rendered page at every move, so drawing a shape ran at 60 fps on a 120 Hz phone).
    _draft.extend(p);
  }

  EditItem _resized(EditItem it, Handle h, Offset p) {
    final nb = resizeFrame(it.bounds, it.rotation, h, p, keepAspect: it.keepAspect, min: 8);
    // Text scales its font with corner drags; edge drags only change the frame.
    if (it is TextItem && h.isCorner && it.bounds.height > 0) return it.copy(box: nb, size: (it.size * nb.height / it.bounds.height).clamp(4, 200).toDouble());
    return it.resized(nb);
  }

  void _panEnd() {
    final s = widget.style;
    if (_erasing) {
      _erasing = false;
      _h.endGesture();
      widget.onChanged();
      return;
    }
    if (_drag != null) {
      _drag = null;
      _groupStart = null;
      _snapX = _snapY = false;
      _h.endGesture();
      widget.onChanged();
      return;
    }
    if (_draft.stroke case final stroke?) {
      _draft.clear();
      if (stroke.length > 1) {
        final hl = widget.tool == CanvasTool.highlighterPen;
        final shape = s.straighten && !hl ? straightenStroke(stroke) : null;
        if (shape != null) {
          _add(ShapeItem(page: widget.pageIndex, kind: shape.kind, a: shape.a, b: shape.b, color: s.color, width: s.width), select: false);
          return;
        }
        // Ink isn't auto-selected: the next stroke often starts on the previous one.
        _add(InkItem(page: widget.pageIndex, strokes: [stroke], color: s.color, width: hl ? math.max(s.width, 12) : s.width, highlighter: hl), select: false);
      }
      return;
    }
    final a = _draft.start, b = _draft.now;
    _draft.clear();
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
        // Scanned pages have no text boxes: fall back to the dragged area, at least a body line tall (a straight swipe
        // along a line is ~0 pt high and gave an invisible highlight, QA-008).
        final area = r.height >= 14 ? r : Rect.fromCenter(center: r.center, width: r.width, height: 14);
        _add(MarkupItem(page: widget.pageIndex, kind: kind, viewRects: view.isEmpty ? [area] : view, pageRects: pageR.isEmpty ? [viewRectToPage(area, _page)] : pageR, color: s.color), select: false);
      case CanvasTool.shape:
        final seg = s.shape == ShapeKind.line || s.shape == ShapeKind.arrow;
        _add(ShapeItem(page: widget.pageIndex, kind: s.shape, a: seg ? a : r.topLeft, b: seg ? b : r.bottomRight, color: s.color, fill: s.fill, width: s.width, opacity: s.opacity));
      case CanvasTool.whiteout when s.coverStrip:
        // Text strip: one mask per text line under the drag (the dragged area on scans).
        final (view, _) = _textLinesIn(r);
        final boxes = view.isEmpty ? [r] : [for (final v in view) v.inflate(1.5)];
        for (final (n, b) in boxes.indexed) {
          _add(
            WhiteoutItem(page: widget.pageIndex, box: b, color: s.cover, grain: s.coverGrain, feather: s.coverFeather, strip: true),
            select: n == boxes.length - 1,
          );
        }
      case CanvasTool.whiteout:
        _add(WhiteoutItem(page: widget.pageIndex, box: r, color: s.cover, grain: s.coverGrain, feather: s.coverFeather));
      default:
        break;
    }
  }

  /// The rendered page, one widget per page / screen / theme, on its own layer: a canvas rebuild (an object dragged,
  /// an item added) neither rebuilds nor repaints it, nor does the draft or an item repainting over it (round 10,
  /// phone perf).
  (Object, Widget)? _pageLayer;

  Widget _renderedPage(PdfNovaColors c) {
    final screen = MediaQuery.sizeOf(context) * MediaQuery.devicePixelRatioOf(context);
    final key = (widget.doc, widget.pageIndex, c.shadow, screen);
    if (_pageLayer case (final k, final w) when k == key) return w;
    final w = RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.modal(c)),
        child: PdfPageView(
          document: widget.doc,
          pageNumber: widget.pageIndex + 1,
          // Rendered for the whole screen (at most 220 dpi), not for the canvas: the canvas grows and shrinks while the
          // editor chrome slides (focus on a new shape, the keyboard, a panel), and pdfrx rendered the page again at
          // every frame of that slide (round 10, phone perf).
          pageSizeCallback: (_, page, _) {
            final s = math.min(220 / 72, math.min(screen.width / page.width, screen.height / page.height));
            return Size(page.width * s, page.height * s);
          },
        ),
      ),
    );
    _pageLayer = (key, w);
    return w;
  }

  /// The page and everything drawn on it, in view points × [k] (no gestures).
  List<Widget> _layers(PdfNovaColors c, double k, List<EditItem> items, Map<int, TextObjectEdit> edits, {required bool chrome}) {
    Rect px(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
    return [
      Positioned.fill(child: _renderedPage(c)),
      // existing text objects (Edit Text)
      if (widget.tool == CanvasTool.editText)
        for (final e in widget.existingText)
          if (e.ocr != null)
            ..._recognizedOverlay(e, edits[e.index], k, c)
          else ...[
            // A changed text hides the original where it was, as the save does (the native object is removed): the
            // preview never shows the old words under or beside the new ones (#42).
            if (_changed(edits[e.index]))
              Positioned(
                left: (e.viewRect.left - 1) * k,
                top: (e.viewRect.top - 1) * k,
                width: (e.viewRect.width + 2) * k,
                height: (e.viewRect.height + 2) * k,
                child: const IgnorePointer(child: ColoredBox(color: Color(0xFFFFFFFF))),
              ),
            if (!(edits[e.index]?.deleted ?? false)) _existingOverlay(e, edits[e.index], k, c),
          ],
      // new content, in z-order (what the export writes)
      for (final i in items) _itemWidget(i, k, px),
      if (chrome) ...[
        for (final i in items.where((i) => widget.group.contains(i.id))) _groupOutline(i, k, c),
        for (final i in items.where((i) => i.id == widget.selectedId)) _selectionChrome(i, k, c),
      ],
      Positioned.fill(
        child: IgnorePointer(
          // Its own layer, repainted by [_draft] alone while a stroke or frame is drawn (round 10, phone perf).
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _DraftPainter(draft: _draft, k: k, brand: c.brand, tool: widget.tool, style: widget.style),
            ),
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final page = _page;
    final items = _items;
    final edits = _objectEdits;
    final label = context.l10n.commonPageOf(widget.pageIndex + 1, widget.doc.pages.length);
    final viewport = _vp;
    // Zoomable: the page is fitted in the whole canvas; one scale gesture decides between editing and moving
    // the view, so dragging an object never scrolls the page at the same time.
    final canvas = Semantics(
      container: true,
      label: label,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.biggest;
          if (size != _box) _refocus();
          _box = size;
          final aspect = page.width / page.height;
          final w = math.min(size.width, size.height * aspect);
          final pageRect = Rect.fromLTWH((size.width - w) / 2, (size.height - w / aspect) / 2, w, w / aspect);
          final k = _k = w / page.width;
          _pageOrigin = pageRect.topLeft;
          return SizedBox.fromSize(
            size: size,
            child: ClipRect(
              child: Stack(
                children: [
                  AnimatedBuilder(
                    animation: viewport,
                    child: Stack(clipBehavior: Clip.none, children: _layers(c, k, items, edits, chrome: false)),
                    builder: (context, content) => Transform(
                      transform: viewport.value,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fromRect(
                            rect: pageRect,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned.fill(child: content!),
                                for (final i in items.where((i) => widget.group.contains(i.id))) _groupOutline(i, k, c),
                                for (final i in items.where((i) => i.id == widget.selectedId)) _selectionChrome(i, k, c),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Listener(
                      onPointerDown: (e) {
                        _down = e.localPosition;
                        if (!_touched) setState(() => _touched = true);
                      },
                      // Long press = one finger only: two fingers resting on an object before they spread are a
                      // pinch (the stock recognizer took both pointers after 500 ms: no zoom, and a group toggled).
                      child: RawGestureDetector(
                        gestures: {
                          if (widget.onLongPressItem != null)
                            _OneFingerLongPress: GestureRecognizerFactoryWithHandlers<_OneFingerLongPress>(
                              () => _OneFingerLongPress(debugOwner: this),
                              (r) => r.onLongPressStart = (d) {
                                if (_hit(_toPt(d.localPosition)) case final hit?) widget.onLongPressItem!(hit.id);
                              },
                            ),
                        },
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTapUp: (d) => _tap(_toPt(d.localPosition)),
                          onScaleStart: _scaleStart,
                          onScaleUpdate: _scaleUpdate,
                          onScaleEnd: _scaleEnd,
                        ),
                      ),
                    ),
                  ),
                  // The selected object's frame and handles, in screen space through the page transform (one size at
                  // every zoom, same page coordinates).
                  if (_selected case final sel?)
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: viewport,
                        builder: (context, _) => ObjectControls(
                          frame: sel.bounds,
                          rotation: sel.rotation,
                          segment: sel is ShapeItem && sel.isSegment ? (sel.a, sel.b) : null,
                          toScreen: (v) => MatrixUtils.transformPoint(viewport.value, pageRect.topLeft + v * k),
                          toDoc: _toPt,
                          // One resize corner (owner, round 9 #16): pictures keep their proportions there; no
                          // separate stretch handle (Add Image's crop reshapes a picture).
                          resize: sel.canResize,
                          rotate: sel.canRotate,
                          onDelete: () => _delete(sel),
                          onStart: (h) => _handleStart(sel, h),
                          onDrag: (_, p) => _panUpdate(p),
                          onEnd: _panEnd,
                        ),
                      ),
                    ),
                  if (widget.selectionBar case final bar? when _drag == null)
                    if (_selected case final sel? when sel is! ShapeItem || !sel.isSegment)
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: viewport,
                          builder: (context, _) => CustomSingleChildLayout(
                            delegate: _BelowObject(_onScreen(sel, k, pageRect.topLeft, viewport.value), above: sel.canRotate ? 56 : 40),
                            child: bar,
                          ),
                        ),
                      ),
                  // Keyed: the handles / selection bar appearing above it must not replace it (its corner hand stays
                  // until tapped away, owner round 9 #12).
                  Positioned.fill(key: const ValueKey('pinch-hint-layer'), child: PinchZoomHint(dismissed: _touched)),
                ],
              ),
            ),
          );
        },
      ),
    );
    // Own layer: a drag or a stroke repaints the page canvas only, not the tool's chrome around it (#68).
    final layer = RepaintBoundary(child: canvas);
    return widget.viewport == null ? AspectRatio(aspectRatio: page.width / page.height, child: layer) : layer;
  }

  /// A recognised line that saving will rewrite (moved, restyled, retyped or deleted).
  static bool _changed(TextObjectEdit? ed) => ed?.changed ?? false;

  /// A line recognised by OCR on a scan (round 16, owner: "keep changing text format and style"): the scan's own pixels
  /// are its preview — nothing is ever drawn in an app font or as a flat box, over it or over a neighbour. Once its
  /// PDFium patch is rendered (the same pieces Save composes), a changed line shows the paper with its letters taken out
  /// where it was and the letters — scanned, or the new words in the scan's style — over it at the edit's current place,
  /// so a drag moves them live; until then the scan stays as it is under the outline (a deleted line: the paper alone).
  List<Widget> _recognizedOverlay(ExistingText e, TextObjectEdit? ed, double k, PdfNovaColors c) {
    final pv = ed == null ? null : widget.textPreviews[ed.previewId];
    final delta = ed?.delta ?? Offset.zero, deleted = ed?.deleted ?? false, changed = _changed(ed);
    // Changed words: the outline grows to the words as Save typesets them. Grown, not replaced: on a reopened line the
    // typeset word boxes can be narrower than the scanned letters (phone: "L" of "Lumia" left out).
    // ponytail: a shorter edit keeps the scanned box; shrink to target when that matters.
    Rect? grow(Rect? a, Rect? t) => a == null || t == null ? a : a.expandToInclude(t);
    final box = grow(e.ocr!.box, changed ? pv?.target : null)!, upright = grow(e.ocr!.upright, changed ? pv?.upright : null);
    Widget at(Rect r, Widget child) => Positioned(left: r.left, top: r.top, width: r.width, height: r.height, child: IgnorePointer(child: child));
    Rect px(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
    final outline = DecoratedBox(
      decoration: BoxDecoration(
        color: changed ? null : c.brand.withValues(alpha: .06),
        border: Border.all(color: c.brand.withValues(alpha: ed != null ? .9 : .35), width: ed != null ? 2 : 1),
        borderRadius: BorderRadius.circular(3),
      ),
    );
    return [
      // Words changed in place (round 17): exactly what Save writes; moved (or being dragged): paper + letters.
      if (pv != null && changed && pv.still != null && delta == Offset.zero && !deleted)
        at(px(pv.rect), RawImage(image: pv.still, fit: BoxFit.fill, filterQuality: FilterQuality.medium))
      else if (pv != null && changed) ...[
        at(px(pv.rect), RawImage(image: pv.image, fit: BoxFit.fill, filterQuality: FilterQuality.medium)),
        if (!deleted && pv.letters != null) at(px(pv.rect.shift(delta)), RawImage(image: pv.letters, fit: BoxFit.fill, filterQuality: FilterQuality.medium)),
      ],
      if (!deleted)
        if (e.ocr!.angle != null && upright != null)
          // A tilted line (round 18): its outline runs along the line.
          at(
            Rect.fromCenter(center: (unuprightPoint(upright.center, e.ocr!.angle!) + delta) * k, width: upright.width * k + 4, height: upright.height * k + 4),
            Transform.rotate(angle: e.ocr!.angle! * math.pi / 180, child: outline),
          )
        else
          at(px(box.shift(delta)).inflate(2), outline),
    ];
  }

  Widget _existingOverlay(ExistingText e, TextObjectEdit? ed, double k, PdfNovaColors c) {
    final pv = ed == null ? null : widget.textPreviews[ed.previewId];
    if (pv != null && pv.key == ed!.previewKey) {
      // What Save writes, drawn by PDFium (round 12): the PDF's own font, size, weight and baseline, no Flutter guess.
      return Positioned(
        left: pv.rect.left * k,
        top: pv.rect.top * k,
        width: pv.rect.width * k,
        height: pv.rect.height * k,
        child: IgnorePointer(
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(border: Border.all(color: c.brand.withValues(alpha: .9), width: 2), borderRadius: BorderRadius.circular(3)),
            child: RawImage(image: pv.image, fit: BoxFit.fill, filterQuality: FilterQuality.medium),
          ),
        ),
      );
    }
    final r = e.viewRect.shift(ed?.delta ?? Offset.zero);
    final st = e.style;
    // The original is hidden once changed, so a move or restyle previews its own words at the new place too.
    final shown = ed?.text ?? (_changed(ed) ? e.text : null);
    // A right-aligned or centred line keeps its right edge / centre, as the PDF edit writes it (#38): a longer
    // replacement grows to the left / both ways, a shorter one sits at that edge.
    final align = st.align;
    var left = r.left * k - 2;
    if (shown != null && align != LineAlign.left && ed!.fit != TextFit.wrap) {
      final extra = math.max(0.0, _previewWidth(ed, st, r.width * k, k, shown) - r.width * k);
      left -= align == LineAlign.right ? extra : extra / 2;
    }
    return Positioned(
      left: left,
      top: r.top * k - 2,
      child: IgnorePointer(
        child: Container(
          alignment: switch (align) {
            _ when shown == null => null,
            LineAlign.left => null,
            LineAlign.center => Alignment.center,
            LineAlign.right => Alignment.centerRight,
          },
          constraints: BoxConstraints(minWidth: r.width * k + 4, minHeight: r.height * k + 4),
          decoration: BoxDecoration(
            color: shown != null ? Colors.white : c.brand.withValues(alpha: .06),
            border: Border.all(
              color: c.brand.withValues(alpha: ed != null ? .9 : .35),
              width: ed != null ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(3),
          ),
          padding: const EdgeInsets.all(2),
          // Replaced text previews in the face it resolves to (else the family class), weight, slant, colour and
          // effective size, fitted / wrapped to the original box like the PDF edit.
          child: shown == null ? null : _preview(ed!, st, r.width * k, k, shown),
        ),
      ),
    );
  }

  static TextStyle _previewStyle(TextObjectEdit ed, SourceTextStyle st, double k) {
    final ov = ed.overrides; // inspector overrides win over the detected style
    return TextStyle(
      fontFamily: ed.previewFamily ?? fontFamilyFor(st.font),
      fontSize: (ov.size ?? st.size) * k,
      // Wrapped lines one paragraph line apart, like the PDF edit (#38); 1.2 em when the line stands alone.
      height: ed.fit == TextFit.wrap ? (st.linePitch == null || st.size <= 0 ? 1.2 : st.linePitch! / st.size) : 1.0,
      color: Color((ov.argb ?? st.color) | 0xFF000000),
      fontWeight: ov.bold ?? st.bold ? FontWeight.w700 : FontWeight.w400,
      fontStyle: ov.italic ?? st.italic ? FontStyle.italic : FontStyle.normal,
      // The source's own letter / word spacing (never the surrounding UI text's), so the preview is as wide as the edit.
      letterSpacing: st.charSpacing * k,
      wordSpacing: st.wordSpacing * k,
    );
  }

  /// One-line width of [text] in the preview style (px).
  static double _naturalWidth(TextStyle style, String text) => (TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout()).width;

  /// How wide the preview draws [text] on one line: Fit scales it down to the box (not below 85 %), Expand as is.
  static double _previewWidth(TextObjectEdit ed, SourceTextStyle st, double boxWidth, double k, String text) {
    final w = _naturalWidth(_previewStyle(ed, st, k), text);
    return ed.fit == TextFit.fit && w > boxWidth + .5 ? w * math.max(.85, boxWidth / w) : w;
  }

  static Widget _preview(TextObjectEdit ed, SourceTextStyle st, double boxWidth, double k, String text) {
    final style = _previewStyle(ed, st, k);
    if (ed.fit == TextFit.wrap) {
      return SizedBox(
        width: boxWidth,
        child: Text(
          text,
          style: style,
          textAlign: switch (st.align) {
            LineAlign.left => TextAlign.start,
            LineAlign.center => TextAlign.center,
            LineAlign.right => TextAlign.right,
          },
        ),
      );
    }
    if (ed.fit == TextFit.fit) {
      final w = _naturalWidth(style, text);
      if (w > boxWidth + .5 && w > 0) {
        final s = math.max(.85, boxWidth / w); // the engine's floor (PdfiumPage.editText)
        return Text(text, softWrap: false, style: style.copyWith(fontSize: style.fontSize! * s));
      }
    }
    return Text(text, softWrap: false, style: style);
  }

  /// Round 24: an edited picture of the PDF, drawn by PDFium — the page without it at its original place, the picture
  /// at its box (nothing over a deleted one); an outline until the preview is rendered.
  Widget _pictureEdit(ImageObjectEdit i, double k, Rect Function(Rect) px) {
    final pv = widget.textPreviews[i.id];
    Widget at(Rect r, Widget child) => Positioned.fromRect(rect: px(r), child: child);
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(
          children: [
            if (pv != null && pv.key == i.previewKey) ...[
              at(i.original, RawImage(image: pv.image, fit: BoxFit.fill, filterQuality: FilterQuality.medium)),
              if (!i.deleted && pv.letters != null) at(i.box, RawImage(image: pv.letters, fit: BoxFit.fill, filterQuality: FilterQuality.medium)),
            ] else if (!i.deleted)
              at(i.box, DecoratedBox(decoration: BoxDecoration(border: Border.all(color: context.pc.brand, width: 2)))),
          ],
        ),
      ),
    );
  }

  Widget _itemWidget(EditItem i, double k, Rect Function(Rect) px) {
    Widget rotated(Rect b, double deg, Widget child) {
      final r = px(b);
      return Positioned(
        left: r.left,
        top: r.top,
        width: r.width,
        height: r.height,
        child: IgnorePointer(
          child: Transform.rotate(angle: deg * math.pi / 180, child: child),
        ),
      );
    }

    return switch (i) {
      TextItem() => rotated(
        i.box,
        i.rotation,
        Container(
          padding: i.border ? EdgeInsets.all(i.size * .5 * k) : EdgeInsets.zero,
          decoration: i.border
              ? BoxDecoration(
                  border: Border.all(color: Color(i.color), width: 2.4 * k),
                )
              : null,
          child: Text(
            i.text,
            softWrap: false,
            overflow: TextOverflow.visible,
            textAlign: switch (i.align) {
              TextAlignKind.left => TextAlign.left,
              TextAlignKind.center => TextAlign.center,
              TextAlignKind.right => TextAlign.right,
            },
            // A font-library face previews in the very bytes the export embeds, at its own weight and slant.
            style: TextStyle(
              fontFamily: libraryPreviewStyle(i)?.family ?? fontFamilyFor(i.font),
              fontSize: i.size * k,
              height: 1.25,
              color: Color(i.color),
              fontWeight: libraryPreviewStyle(i)?.weight ?? (i.bold ? FontWeight.w700 : FontWeight.w400),
              fontStyle: libraryPreviewStyle(i)?.style ?? (i.italic ? FontStyle.italic : FontStyle.normal),
              decoration: TextDecoration.combine([if (i.underline) TextDecoration.underline, if (i.strike) TextDecoration.lineThrough]),
              decorationColor: Color(i.color),
            ),
          ),
        ),
      ),
      ImageItem() => rotated(i.box, i.rotation, PictureView(item: i, k: k)),
      ImageObjectEdit() => _pictureEdit(i, k, px),
      _ => Positioned.fill(
        child: IgnorePointer(
          child: RepaintBoundary(child: CustomPaint(painter: _ItemPainter(i, k))),
        ),
      ),
    };
  }

  /// The frame of an object that is part of a multi-selection (no handles: the group moves or is deleted as one).
  Widget _groupOutline(EditItem i, double k, PdfNovaColors c) {
    final z = _zoom;
    final b = i is ShapeItem && i.isSegment ? Rect.fromPoints(i.a, i.b) : i.bounds;
    return Positioned.fromRect(
      rect: Rect.fromLTRB(b.left * k - 3 / z, b.top * k - 3 / z, b.right * k + 3 / z, b.bottom * k + 3 / z),
      child: IgnorePointer(
        child: Transform.rotate(
          angle: i.rotation * math.pi / 180,
          child: DecoratedBox(
            key: ValueKey('group-${i.id}'),
            decoration: BoxDecoration(
              color: c.brand.withValues(alpha: .06),
              border: Border.all(color: c.brand, width: 1.5 / z),
              borderRadius: BorderRadius.circular(3 / z),
            ),
          ),
        ),
      ),
    );
  }

  /// Snap guides and the size label of the selected item, on the page (its frame and handles: [ObjectControls]).
  Widget _selectionChrome(EditItem i, double k, PdfNovaColors c) {
    final z = _zoom; // guides and labels keep their on-screen size when the page is zoomed
    final b = i.bounds;
    return Positioned.fill(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (_drag != null && _snapX) ...[
            Positioned(
              left: _page.width / 2 * k - .75 / z,
              top: 0,
              bottom: 0,
              width: 1.5 / z,
              child: IgnorePointer(child: ColoredBox(color: c.error.withValues(alpha: .8))),
            ),
            Positioned(left: _page.width / 2 * k, top: 4 / z, child: _guideTag('X: 50%', c.error, z)),
          ],
          if (_drag != null && _snapY) ...[
            Positioned(
              top: _page.height / 2 * k - .75 / z,
              left: 0,
              right: 0,
              height: 1.5 / z,
              child: IgnorePointer(child: ColoredBox(color: c.brand.withValues(alpha: .8))),
            ),
            Positioned(right: 4 / z, top: _page.height / 2 * k - 20 / z, child: _guideTag('Y: ${context.l10n.alignCenter}', c.brand, z)),
          ],
          if (widget.sizeLabel)
            // Above the frame's top-left corner, or just inside it when the page edge is too close.
            Positioned(
              left: b.left * k,
              top: b.top * k - 30 / z < 0 ? b.top * k + 6 / z : b.top * k - 30 / z,
              child: IgnorePointer(
                child: Transform.scale(
                  scale: 1 / z,
                  alignment: Alignment.topLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFF283044), borderRadius: BorderRadius.circular(6)),
                    child: Text(
                      '${b.width.round()} × ${b.height.round()} pt${i.keepAspect ? '  ${_ratio(b)}' : ''}',
                      style: PType.labelSm.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// The object's bounds on screen (rotation and zoom included).
  static Rect _onScreen(EditItem i, double k, Offset origin, Matrix4 view) {
    final pts = [for (final h in Handle.values) MatrixUtils.transformPoint(view, origin + handlePoint(i.bounds, i.rotation, h) * k)];
    return Rect.fromLTRB(pts.map((p) => p.dx).reduce(math.min), pts.map((p) => p.dy).reduce(math.min), pts.map((p) => p.dx).reduce(math.max), pts.map((p) => p.dy).reduce(math.max));
  }

  static String _ratio(Rect b) {
    final r = b.width / math.max(b.height, 1);
    for (final (w, h) in const [(1, 1), (4, 3), (3, 2), (16, 9), (3, 4), (2, 3), (9, 16)]) {
      if ((r - w / h).abs() < .03) return '$w:$h';
    }
    return '${r.toStringAsFixed(2)}:1';
  }

  static Widget _guideTag(String text, Color color, double z) => IgnorePointer(
    child: Transform.scale(
      scale: 1 / z,
      alignment: Alignment.topLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
        child: Text(text, style: PType.labelSm.copyWith(color: Colors.white)),
      ),
    ),
  );
}

/// A placed picture as it will be written: cropped, faded, rounded or elliptical, bordered and blended with the
/// page (drawn straight onto the page's canvas so Multiply / Screen / … mix with what is under it).
class PictureView extends StatefulWidget {
  const PictureView({super.key, required this.item, required this.k});
  final ImageItem item;
  final double k;
  @override
  State<PictureView> createState() => _PictureViewState();
}

class _PictureViewState extends State<PictureView> {
  ImageStream? _stream;
  late final _listener = ImageStreamListener((info, _) {
    if (mounted) setState(() => _image = info.image);
  });
  ui.Image? _image;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(PictureView old) {
    super.didUpdateWidget(old);
    if (old.item.path != widget.item.path) _resolve();
  }

  void _resolve() {
    final next = ResizeImage(FileImage(File(widget.item.path)), width: 2048, height: 2048, policy: ResizeImagePolicy.fit).resolve(createLocalImageConfiguration(context));
    if (next.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = next..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.item;
    final radius = BorderRadius.circular(i.radius * widget.k);
    final pic = CustomPaint(painter: _PicturePainter(_image, i), size: Size.infinite);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        shape: i.circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: i.circle ? null : radius,
        border: i.borderColor == 0 ? null : Border.all(color: Color(i.borderColor), width: i.borderWidth * widget.k, strokeAlign: BorderSide.strokeAlignCenter),
      ),
      child: i.circle ? ClipOval(child: pic) : (i.radius > 0 ? ClipRRect(borderRadius: radius, child: pic) : pic),
    );
  }
}

class _PicturePainter extends CustomPainter {
  _PicturePainter(this.image, this.item);
  final ui.Image? image;
  final ImageItem item;

  @override
  void paint(Canvas canvas, Size size) {
    final im = image;
    if (im == null) return;
    final c = item.crop;
    final src = Rect.fromLTRB(c.left * im.width, c.top * im.height, c.right * im.width, c.bottom * im.height);
    canvas.drawImageRect(
      im,
      src,
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(0, 0, 0, item.opacity.clamp(.1, 1))
        ..blendMode = switch (item.blend) {
          ImageBlend.normal => BlendMode.srcOver,
          ImageBlend.multiply => BlendMode.multiply,
          ImageBlend.darken => BlendMode.darken,
          ImageBlend.screen => BlendMode.screen,
          ImageBlend.overlay => BlendMode.overlay,
        },
    );
  }

  @override
  bool shouldRepaint(_PicturePainter o) => o.image != image || !identical(o.item, item);
}

Path pathFromOps(List<PathOp> ops, double k) {
  final path = Path();
  for (final (verb, pts) in ops) {
    switch (verb) {
      case PathVerb.move:
        path.moveTo(pts[0].dx * k, pts[0].dy * k);
      case PathVerb.line:
        path.lineTo(pts[0].dx * k, pts[0].dy * k);
      case PathVerb.cubic:
        path.cubicTo(pts[0].dx * k, pts[0].dy * k, pts[1].dx * k, pts[1].dy * k, pts[2].dx * k, pts[2].dy * k);
      case PathVerb.close:
        path.close();
    }
  }
  return path;
}

void _polyline(Canvas canvas, List<Offset> pts, double k, Paint p) {
  if (pts.length < 2) return;
  final path = Path()..moveTo(pts.first.dx * k, pts.first.dy * k);
  for (final q in pts.skip(1)) {
    path.lineTo(q.dx * k, q.dy * k);
  }
  canvas.drawPath(path, p);
}

/// Paints one non-widget item; repaints only when that item changes.
class _ItemPainter extends CustomPainter {
  _ItemPainter(this.item, this.k);
  final EditItem item;
  final double k;

  @override
  void paint(Canvas canvas, Size size) {
    final i = item;
    switch (i) {
      case WhiteoutItem():
        final r = Rect.fromLTRB(i.box.left * k, i.box.top * k, i.box.right * k, i.box.bottom * k);
        if (i.feather > 0) {
          canvas.drawRect(
            r.inflate(i.feather * k * .5),
            Paint()
              ..color = Color(i.color)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, i.feather * k * .5),
          );
        }
        canvas.drawRect(r, Paint()..color = Color(i.color));
        if (i.grain) {
          // Preview of the scan grain (the export writes real per-pixel noise).
          final rnd = math.Random(i.id.hashCode);
          final dots = [for (var n = 0; n < math.min(1500, r.width * r.height ~/ 30); n++) Offset(r.left + rnd.nextDouble() * r.width, r.top + rnd.nextDouble() * r.height)];
          final lum = Color(i.color).computeLuminance() > .5;
          canvas.drawPoints(
            ui.PointMode.points,
            dots,
            Paint()
              ..color = (lum ? Colors.black : Colors.white).withValues(alpha: .07)
              ..strokeWidth = 1.2,
          );
        }
      case InkItem():
        final p = Paint()
          ..color = i.highlighter ? Color(i.color).withValues(alpha: .4) : Color(i.color)
          ..strokeWidth = i.width * k
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
        for (final s in i.strokes) {
          _polyline(canvas, s, k, p);
        }
      case ShapeItem():
        paintShape(canvas, i, k);
      case MarkupItem():
        for (final r in i.viewRects) {
          final s = Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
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
      case TextItem() || ImageItem() || TextObjectEdit() || ImageObjectEdit():
        break;
    }
  }

  @override
  bool shouldRepaint(_ItemPainter old) => !identical(old.item, item) || old.k != k;
}

void paintShape(Canvas canvas, ShapeItem s, double k) {
  final path = pathFromOps(shapeOutline(s), k);
  final fill = s.fillArgb;
  if (fill != null) canvas.drawPath(path, Paint()..color = Color(fill));
  canvas.drawPath(
    path,
    Paint()
      ..color = Color(s.strokeArgb)
      ..strokeWidth = s.width * k
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
}

/// The stroke or drag frame being drawn. A pointer move only repaints its painter, nothing is rebuilt (round 10,
/// phone perf).
class _Draft extends ChangeNotifier {
  List<Offset>? stroke;
  Offset? start, now;

  void begin({List<Offset>? stroke, Offset? at}) {
    this.stroke = stroke;
    start = now = at;
    notifyListeners();
  }

  void extend(Offset p) {
    if (stroke case final s?) {
      s.add(p);
    } else if (start != null) {
      now = p;
    } else {
      return;
    }
    notifyListeners();
  }

  void clear() {
    if (stroke == null && start == null) return;
    stroke = null;
    start = now = null;
    notifyListeners();
  }
}

/// In-progress stroke or drag rectangle ([draft], repainted as it changes).
class _DraftPainter extends CustomPainter {
  _DraftPainter({required this.draft, required this.k, required this.brand, required this.tool, required this.style}) : super(repaint: draft);
  final _Draft draft;
  final double k;
  final Color brand;
  final CanvasTool tool;
  final ToolStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final ds = draft.stroke;
    if (ds != null) {
      final hl = tool == CanvasTool.highlighterPen;
      _polyline(
        canvas,
        ds,
        k,
        Paint()
          ..color = hl ? Color(style.color).withValues(alpha: .4) : Color(style.color)
          ..strokeWidth = (hl ? math.max(style.width, 12) : style.width) * k
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }
    final a = draft.start, b = draft.now;
    if (a == null || b == null) return;
    final s = Rect.fromPoints(a * k, b * k);
    final outline = Paint()
      ..color = brand
      ..style = PaintingStyle.stroke;
    switch (tool) {
      case CanvasTool.shape:
        final seg = style.shape == ShapeKind.line || style.shape == ShapeKind.arrow;
        final r = Rect.fromPoints(a, b);
        paintShape(
          canvas,
          ShapeItem(id: 'draft', page: 0, kind: style.shape, a: seg ? a : r.topLeft, b: seg ? b : r.bottomRight, color: style.color, fill: style.fill, width: style.width, opacity: style.opacity),
          k,
        );
      case CanvasTool.whiteout:
        canvas.drawRect(s, Paint()..color = Colors.white);
        canvas.drawRect(s, outline);
      case CanvasTool.highlight || CanvasTool.underline || CanvasTool.strikeout:
        canvas.drawRect(s, Paint()..color = brand.withValues(alpha: .12));
        canvas.drawRect(s, outline);
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(_DraftPainter old) => old.draft != draft || old.k != k || old.brand != brand || old.tool != tool || !identical(old.style, style);
}

/// Places the selection bar just under the object, centred on it; above it when the canvas ends first. Always
/// kept inside the canvas.
class _BelowObject extends SingleChildLayoutDelegate {
  _BelowObject(this.object, {required this.above});
  final Rect object;
  final double above; // gap kept above the object (room for the rotate handle)

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) => constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    const m = 6.0;
    final x = (object.center.dx - child.width / 2).clamp(m, math.max(m, size.width - child.width - m)).toDouble();
    double y = object.bottom + 24; // clear of the resize corner's touch target
    if (y + child.height > size.height - m) y = object.top - above - child.height;
    return Offset(x, y.clamp(m, math.max(m, size.height - child.height - m)).toDouble());
  }

  @override
  bool shouldRelayout(_BelowObject old) => old.object != object || old.above != above;
}
