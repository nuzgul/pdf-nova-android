import 'package:flutter/material.dart';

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
              TweenAnimationBuilder<double>(
                tween: Tween(begin: .6, end: 1),
                duration: PMotion.slow,
                curve: PMotion.spring,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(color: c.success.withValues(alpha: .14), shape: BoxShape.circle),
                  child: Icon(Icons.check_circle_rounded, size: 52, color: c.success),
                ),
              ),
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

Future<T?> showPdfNovaSheet<T>(BuildContext context, {required WidgetBuilder builder, bool scrollControlled = true}) {
  return showModalBottomSheet<T>(
    context: context,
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
