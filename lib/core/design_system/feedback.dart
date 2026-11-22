import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/services.dart';

import 'buttons.dart';
import 'surfaces.dart';
import 'tokens.dart';

class _StateView extends StatelessWidget {
  const _StateView({required this.icon, required this.color, required this.title, this.message, this.actions = const []});
  final IconData icon;
  final Color color;
  final String title;
  final String? message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(PSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(color: color.withValues(alpha: .12), shape: BoxShape.circle),
                child: Icon(icon, size: 40, color: color),
              ),
              const SizedBox(height: PSpace.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: PType.headlineSm.copyWith(color: c.textPrimary),
              ),
              if (message != null) ...[
                const SizedBox(height: PSpace.sm),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: PType.bodyMd.copyWith(color: c.textSecondary),
                ),
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: PSpace.lg),
                for (final a in actions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: PSpace.sm),
                    child: a,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A list that is still loading (UI-PERF-007 / P2): nothing for the first 300 ms — most local lists are ready sooner,
/// so nothing flashes — then [rows] still placeholders in the document row's shape (thumbnail + two lines). No shimmer:
/// no ticker on a utility screen, and nothing to slow down for reduced motion.
class PdfNovaListSkeleton extends StatefulWidget {
  const PdfNovaListSkeleton({super.key, this.rows = 3, this.padding = const EdgeInsets.symmetric(horizontal: PSpace.margin)});
  final int rows;
  final EdgeInsetsGeometry padding;
  static const delay = Duration(milliseconds: 300);

  @override
  State<PdfNovaListSkeleton> createState() => _PdfNovaListSkeletonState();
}

class _PdfNovaListSkeletonState extends State<PdfNovaListSkeleton> {
  late final Timer _timer;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(PdfNovaListSkeleton.delay, () => setState(() => _shown = true));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shown) return const SizedBox.shrink();
    final c = context.pc;
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(color: c.containerHigh, borderRadius: BorderRadius.circular(PRadius.badge)),
    );
    return ExcludeSemantics(
      key: const Key('listSkeleton'),
      child: Padding(
        padding: widget.padding,
        child: Column(
          children: [
            for (var i = 0; i < widget.rows; i++)
              Container(
                margin: const EdgeInsets.only(bottom: PSpace.sm + 2),
                padding: const EdgeInsets.all(14),
                decoration: PdfNovaSurface.of(c),
                child: Row(
                  children: [
                    bar(56, 64),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(widthFactor: i.isEven ? .7 : .55, child: bar(double.infinity, 16)),
                          const SizedBox(height: 10),
                          FractionallySizedBox(widthFactor: .45, child: bar(double.infinity, 12)),
                        ],
                      ),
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

class PdfNovaEmptyState extends StatelessWidget {
  const PdfNovaEmptyState({super.key, required this.icon, required this.title, this.message, this.actions = const []});
  final IconData icon;
  final String title;
  final String? message;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => _StateView(icon: icon, color: context.pc.brand, title: title, message: message, actions: actions);
}

class PdfNovaErrorState extends StatelessWidget {
  const PdfNovaErrorState({super.key, required this.title, this.message, this.actions = const [], this.icon = Icons.error_outline_rounded});
  final String title;
  final String? message;
  final List<Widget> actions;
  final IconData icon;
  @override
  Widget build(BuildContext context) => _StateView(icon: icon, color: context.pc.error, title: title, message: message, actions: actions);
}

class PdfNovaSuccessState extends StatelessWidget {
  const PdfNovaSuccessState({super.key, required this.title, this.message, this.actions = const [], this.details});
  final String title;
  final String? message;
  final List<Widget> actions;
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(PSpace.lg),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PdfNovaSuccessMark(color: c.success),
              const SizedBox(height: PSpace.lg),
              Semantics(
                liveRegion: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: PType.headlineMd.copyWith(color: c.textPrimary),
                ),
              ),
              if (message != null) ...[
                const SizedBox(height: PSpace.sm),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: PType.bodyMd.copyWith(color: c.textSecondary),
                ),
              ],
              if (details != null) ...[const SizedBox(height: PSpace.lg), details!],
              const SizedBox(height: PSpace.lg),
              for (final a in actions)
                Padding(
                  padding: const EdgeInsets.only(bottom: PSpace.sm),
                  child: a,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pull to refresh with resistance (M2): past the top, the list follows the finger at 35 % of its travel (the spinner
/// of [RefreshIndicator] shows in the gap) and glides back on release while the refresh runs. Android's clamping
/// scroll only — iOS bouncing already resists; reduced motion: the list stays put.
class PdfNovaRefresh extends StatefulWidget {
  const PdfNovaRefresh({super.key, required this.onRefresh, required this.child});
  final RefreshCallback onRefresh;
  final Widget child;

  static const ratio = .35;

  @override
  State<PdfNovaRefresh> createState() => _PdfNovaRefreshState();
}

class _PdfNovaRefreshState extends State<PdfNovaRefresh> with SingleTickerProviderStateMixin {
  late final _pull = AnimationController.unbounded(vsync: this);
  double _finger = 0; // finger travel past the top, dp

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical || MediaQuery.disableAnimationsOf(context)) return false;
    if (n is OverscrollNotification && n.dragDetails != null && n.overscroll < 0 && n.metrics.extentBefore == 0) {
      _finger -= n.overscroll;
    } else if (n is ScrollUpdateNotification && n.dragDetails != null && _finger > 0) {
      _finger = math.max(0, _finger - (n.scrollDelta ?? 0).abs());
    } else if (n is ScrollEndNotification || (n is UserScrollNotification && n.direction == ScrollDirection.idle)) {
      if (_finger > 0) _pull.animateTo(0, duration: PMotion.base, curve: Curves.easeOutCubic);
      _finger = 0;
      return false;
    } else {
      return false;
    }
    _pull.value = _finger * PdfNovaRefresh.ratio;
    return false;
  }

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: widget.onRefresh,
    child: NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: AnimatedBuilder(
        animation: _pull,
        builder: (_, child) => Transform.translate(offset: Offset(0, _pull.value), child: child),
        child: widget.child,
      ),
    ),
  );
}

/// Success mark (M6): the circle draws clockwise from 12 o'clock while its tinted disc fades in, then — only once the
/// circle is closed — the tick draws, short leg then long leg; 470 ms in all, ending with a soft glow. Reduced motion:
/// drawn at once.
class PdfNovaSuccessMark extends StatefulWidget {
  const PdfNovaSuccessMark({super.key, required this.color, this.size = 96});
  final Color color;
  final double size;

  @override
  State<PdfNovaSuccessMark> createState() => _PdfNovaSuccessMarkState();
}

class _PdfNovaSuccessMarkState extends State<PdfNovaSuccessMark> with SingleTickerProviderStateMixin {
  late final _draw = AnimationController(vsync: this, duration: PMotion.successDraw);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The mark only appears once the job is really done: one haptic, in the frame the mark starts (or appears).
    if (_draw.isDismissed) HapticFeedback.mediumImpact();
    if (MediaQuery.disableAnimationsOf(context)) {
      _draw.value = 1;
    } else if (_draw.isDismissed) {
      _draw.forward();
    }
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(widget.size), painter: SuccessMarkPainter(_draw, widget.color)),
  );
}

/// Paints [PdfNovaSuccessMark] at [progress] 0…1 (public for tests).
class SuccessMarkPainter extends CustomPainter {
  SuccessMarkPainter(this.progress, this.color) : super(repaint: progress);
  final Animation<double> progress;
  final Color color;

  /// The circle owns the first 60 % (≈280 ms of 470), the tick the rest.
  static const circleShare = .6;

  static double circleAt(double t) => Curves.easeInOut.transform((t / circleShare).clamp(0.0, 1.0));
  static double tickAt(double t) => Curves.easeOut.transform(((t - circleShare) / (1 - circleShare)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final circle = circleAt(progress.value), tick = tickAt(progress.value);
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawCircle(center, r, Paint()..color = color.withValues(alpha: .14 * circle));
    if (tick > 0) {
      canvas.drawCircle(
        center,
        r * .62,
        Paint()
          ..color = color.withValues(alpha: .22 * tick)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .055
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawArc(Rect.fromCircle(center: center, radius: r * .6), -math.pi / 2, 2 * math.pi * circle, false, stroke);
    if (tick == 0) return;
    final k = size.width / 96;
    final path = Path()
      ..moveTo(center.dx - 13 * k, center.dy + 1 * k)
      ..lineTo(center.dx - 4 * k, center.dy + 10 * k)
      ..lineTo(center.dx + 14 * k, center.dy - 9 * k);
    final metric = path.computeMetrics().first;
    canvas.drawPath(metric.extractPath(0, metric.length * tick), stroke);
  }

  @override
  bool shouldRepaint(SuccessMarkPainter old) => old.color != color || old.progress != progress;
}

/// Real progress: pass [fraction] only when measurable; otherwise indeterminate. Never invented.
class PdfNovaProgressView extends StatelessWidget {
  const PdfNovaProgressView({super.key, required this.title, this.detail, this.fraction, this.onCancel, this.cancelLabel});
  final String title;
  final String? detail; // e.g. "Processing page 18 of 74"
  final double? fraction;
  final VoidCallback? onCancel;
  final String? cancelLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 88,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(value: fraction, strokeWidth: 6, backgroundColor: c.containerHigh),
                    ),
                    if (fraction != null)
                      Text(
                        '${(fraction! * 100).round()}%',
                        style: PType.titleMd.copyWith(color: c.textPrimary, fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: PSpace.lg),
              Semantics(
                liveRegion: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: PType.headlineSm.copyWith(color: c.textPrimary),
                ),
              ),
              if (detail != null) ...[
                const SizedBox(height: PSpace.sm),
                Text(
                  detail!,
                  textAlign: TextAlign.center,
                  style: PType.bodyMd.copyWith(color: c.textSecondary, fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ],
              if (onCancel != null) ...[
                const SizedBox(height: PSpace.lg),
                PdfNovaSecondaryButton(label: cancelLabel ?? MaterialLocalizations.of(context).cancelButtonLabel, onPressed: onCancel, expand: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// [dismissible] false: no swipe-down or tap outside (a swipe closes a sheet even while its PopScope blocks Back).
Future<T?> showPdfNovaSheet<T>(BuildContext context, {required WidgetBuilder builder, bool scrollControlled = true, bool dismissible = true}) {
  return showModalBottomSheet<T>(
    context: context,
    isDismissible: dismissible,
    enableDrag: dismissible,
    useRootNavigator: true, // above the tab bar
    isScrollControlled: scrollControlled,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      // useSafeArea only covers the top: keep actions above a 3-button navigation bar.
      child: SafeArea(top: false, child: builder(ctx)),
    ),
  );
}

/// Standard sheet body: title, optional message, content, primary/secondary actions.
class PdfNovaSheetBody extends StatelessWidget {
  const PdfNovaSheetBody({super.key, required this.title, this.message, this.child, this.primary, this.secondary, this.icon, this.iconColor});
  final String title;
  final String? message;
  final Widget? child;
  final Widget? primary;
  final Widget? secondary;
  final IconData? icon;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, PSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (icon != null) ...[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: PdfNovaIconTile(icon: icon!, color: iconColor ?? c.brand, size: 52),
            ),
            const SizedBox(height: PSpace.md),
          ],
          Semantics(
            header: true,
            child: Text(title, style: PType.headlineSm.copyWith(color: c.textPrimary, fontSize: 20)),
          ),
          if (message != null) ...[const SizedBox(height: PSpace.sm), Text(message!, style: PType.bodyMd.copyWith(color: c.textSecondary))],
          if (child != null) ...[const SizedBox(height: PSpace.md), child!],
          if (primary != null) ...[const SizedBox(height: PSpace.lg), primary!],
          if (secondary != null) ...[const SizedBox(height: PSpace.sm), secondary!],
        ],
      ),
    );
  }
}

Future<bool> showPdfNovaConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
  IconData? icon,
}) async {
  final c = context.pc;
  final r = await showPdfNovaSheet<bool>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: icon ?? (destructive ? Icons.delete_outline_rounded : Icons.help_outline_rounded),
      iconColor: destructive ? c.error : c.brand,
      title: title,
      message: message,
      primary: PdfNovaPrimaryButton(label: confirmLabel, destructive: destructive, onPressed: () => Navigator.pop(ctx, true)),
      secondary: PdfNovaSecondaryButton(label: cancelLabel ?? MaterialLocalizations.of(ctx).cancelButtonLabel, onPressed: () => Navigator.pop(ctx, false)),
    ),
  );
  return r ?? false;
}

void showPdfNovaSnack(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: actionLabel == null ? null : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
        persist: false, // Flutter keeps a snackbar with an action on screen forever otherwise (Xiaomi QA 2026-10-19)
      ),
    );
}

/// A failure message the user must see. From inside a bottom sheet (the document picker) a snackbar would be drawn
/// under the sheet, so there it comes as a sheet of its own (Xiaomi QA 2026-10-19: an invalid PDF was refused silently).
Future<void> showPdfNovaError(BuildContext context, String title, String message) async {
  if (ModalRoute.of(context) is! ModalBottomSheetRoute) return showPdfNovaSnack(context, message);
  await showPdfNovaSheet<void>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.error_outline_rounded,
      iconColor: ctx.pc.error,
      title: title,
      message: message,
      primary: PdfNovaPrimaryButton(label: MaterialLocalizations.of(ctx).okButtonLabel, onPressed: () => Navigator.pop(ctx)),
    ),
  );
}
