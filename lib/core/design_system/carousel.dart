import 'package:flutter/material.dart';

import 'tokens.dart';

/// Paperly's horizontal row with discovery cues, used for every horizontally scrolling set of chips or cards:
/// - a subtle arrow at the edge where more content is hidden, which fades out when that end is reached
///   (tapping it scrolls most of a screen that way);
/// - one small peek (the row slides a few pixels and settles) the first time the row is on screen, so it reads
///   as scrollable. Skipped with reduced motion, when everything fits, or once the user has scrolled.
/// [rows] > 1 lays the children out in that many rows (in order, filled row by row) that scroll together.
/// Right-to-left layouts mirror everything.
class PaperlyHScroll extends StatefulWidget {
  const PaperlyHScroll({super.key, required this.children, this.rows = 1, this.spacing = 8, this.runSpacing = 8, this.padding = EdgeInsets.zero, this.peek = 18});
  final List<Widget> children;
  final int rows;
  final double spacing;
  final double runSpacing;
  final EdgeInsetsGeometry padding;
  final double peek; // how far the first-view peek slides, in logical pixels

  @override
  State<PaperlyHScroll> createState() => _PaperlyHScrollState();
}

class _PaperlyHScrollState extends State<PaperlyHScroll> {
  final _c = ScrollController();
  bool _back = false, _forward = false;
  bool _peeked = false;
  ScrollPosition? _outer;

  @override
  void initState() {
    super.initState();
    _c.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _update();
      _maybePeek();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final outer = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
    if (outer != _outer) {
      _outer?.removeListener(_maybePeek);
      _outer = _peeked ? null : outer
        ?..addListener(_maybePeek);
    }
  }

  @override
  void dispose() {
    _outer?.removeListener(_maybePeek);
    _c.dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted || !_c.hasClients || !_c.position.hasContentDimensions) return;
    final p = _c.position;
    final back = p.pixels > p.minScrollExtent + 1, forward = p.pixels < p.maxScrollExtent - 1;
    if (back != _back || forward != _forward) {
      setState(() {
        _back = back;
        _forward = forward;
      });
    }
  }

  /// Peeks once, when at least part of the row is on screen (in a visible route or tab).
  void _maybePeek() {
    if (_peeked || !mounted || !_c.hasClients || !_c.position.hasContentDimensions) return;
    if (_c.position.maxScrollExtent <= 0 || MediaQuery.disableAnimationsOf(context)) return;
    if (!TickerMode.valuesOf(context).enabled) return; // an offstage tab or a covered route
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top + box.size.height <= 0 || top >= MediaQuery.sizeOf(context).height * .92) return;
    _peeked = true;
    _outer?.removeListener(_maybePeek);
    _outer = null;
    Future.delayed(const Duration(milliseconds: 450), () async {
      if (!mounted || !_c.hasClients) return;
      final p = _c.position;
      if (p.pixels != p.minScrollExtent || p.isScrollingNotifier.value) return; // the user got there first
      await _c.animateTo(p.minScrollExtent + widget.peek.clamp(0, p.maxScrollExtent), duration: const Duration(milliseconds: 340), curve: Curves.easeOutCubic);
      if (mounted && _c.hasClients) await _c.animateTo(_c.position.minScrollExtent, duration: const Duration(milliseconds: 420), curve: Curves.easeInOutCubic);
    });
  }

  void _page(bool forward) {
    final p = _c.position;
    final to = (p.pixels + (forward ? 1 : -1) * p.viewportDimension * .75).clamp(p.minScrollExtent, p.maxScrollExtent);
    _c.animateTo(to, duration: MediaQuery.disableAnimationsOf(context) ? const Duration(milliseconds: 1) : PMotion.slow, curve: PMotion.curve);
  }

  @override
  Widget build(BuildContext context) {
    final perRow = (widget.children.length / widget.rows).ceil();
    Widget row(List<Widget> items) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, w) in items.indexed) ...[if (i > 0) SizedBox(width: widget.spacing), w],
      ],
    );
    final rows = [for (var r = 0; r < widget.rows && r * perRow < widget.children.length; r++) widget.children.sublist(r * perRow, ((r + 1) * perRow).clamp(0, widget.children.length))];
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _update();
          _maybePeek();
        });
        return false;
      },
      child: Stack(
        alignment: AlignmentDirectional.centerStart, // a short row starts at the leading edge, like any list
        children: [
          // Content fades out under an arrow, so the arrow never sits on top of readable text (any background).
          ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) {
              final rtl = Directionality.of(context) == TextDirection.rtl;
              final (left, right) = rtl ? (_forward, _back) : (_back, _forward);
              final f = rect.width <= 0 ? 0.0 : (40 / rect.width).clamp(0.0, .3);
              return LinearGradient(
                colors: [left ? Colors.transparent : Colors.black, Colors.black, Colors.black, right ? Colors.transparent : Colors.black],
                stops: [0, f, 1 - f, 1],
              ).createShader(rect);
            },
            child: SingleChildScrollView(
              controller: _c,
              scrollDirection: Axis.horizontal,
              padding: widget.padding,
              child: rows.length == 1
                  ? row(rows.single)
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (i, items) in rows.indexed) ...[if (i > 0) SizedBox(height: widget.runSpacing), row(items)],
                      ],
                    ),
            ),
          ),
          PositionedDirectional(
            start: 2,
            child: _Arrow(key: const ValueKey('hscroll-back'), visible: _back, forward: false, onTap: () => _page(false)),
          ),
          PositionedDirectional(
            end: 2,
            child: _Arrow(key: const ValueKey('hscroll-forward'), visible: _forward, forward: true, onTap: () => _page(true)),
          ),
        ],
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({super.key, required this.visible, required this.forward, required this.onTap});
  final bool visible;
  final bool forward;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    // Decorative for screen readers: the row itself scrolls with the standard accessibility actions.
    return ExcludeSemantics(
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: PMotion.base,
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: c.card.withValues(alpha: .94),
                  shape: BoxShape.circle,
                  boxShadow: PShadow.card(c),
                  border: Border.all(color: c.border),
                ),
                child: Icon(forward ? Icons.chevron_right_rounded : Icons.chevron_left_rounded, size: 20, color: c.textSecondary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
