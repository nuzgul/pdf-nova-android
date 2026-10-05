import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/utilities/l10n_x.dart';

/// Opens a PDF once for a tool screen and exposes the document to [builder] (thumbnails, page count).
class PdfDocLoader extends StatefulWidget {
  const PdfDocLoader({super.key, required this.path, required this.builder, this.password});
  final String path;
  final String? password;
  final Widget Function(BuildContext context, PdfDocument doc) builder;

  @override
  State<PdfDocLoader> createState() => _PdfDocLoaderState();
}

class _PdfDocLoaderState extends State<PdfDocLoader> {
  // One ref per path: host setState() must never look like a new document (that would reload it).
  late PdfDocumentRef _ref = _makeRef();

  PdfDocumentRef _makeRef() {
    final password = widget.password;
    return PdfDocumentRefFile(widget.path, passwordProvider: password == null ? null : () => password, firstAttemptByEmptyPassword: password == null);
  }

  @override
  void didUpdateWidget(PdfDocLoader old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path || old.password != widget.password) _ref = _makeRef();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final builder = widget.builder;
    return PdfDocumentViewBuilder(
      documentRef: _ref,
      // Full-screen tools use this as the route root, so loading/error states bring their own surface + back.
      loadingBuilder: (_) => const Scaffold(body: Center(child: CircularProgressIndicator())),
      errorBuilder: (ctx, e, st) => Scaffold(
        appBar: PdfNovaFlowHeader(title: l.errTitle),
        body: PdfNovaErrorState(title: l.errTitle, message: e is PdfPasswordException ? l.errIncorrectPassword : l.errCorruptPdf),
      ),
      builder: (ctx, doc) => doc == null ? const Scaffold(body: Center(child: CircularProgressIndicator())) : builder(ctx, doc),
    );
  }
}

/// A single page tile: rendered page, number, selection check and optional rotation preview.
class PageTile extends StatelessWidget {
  const PageTile({super.key, required this.doc, required this.page, this.selected = false, this.onTap, this.onLongPress, this.quarterTurns = 0, this.label, this.dimmed = false});
  final PdfDocument doc;
  final int page;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final int quarterTurns;
  final String? label;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: context.l10n.commonPageOf(page, doc.pages.length),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: AnimatedContainer(
                      duration: PMotion.fast,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(PRadius.sm),
                        border: Border.all(color: selected ? c.brand : c.border, width: selected ? 2.5 : 1),
                        boxShadow: PShadow.card(c),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Opacity(
                        opacity: dimmed ? .35 : 1,
                        child: AnimatedRotation(
                          turns: quarterTurns / 4,
                          duration: PMotion.base,
                          child: PdfPageView(document: doc, pageNumber: page, maximumDpi: 60),
                        ),
                      ),
                    ),
                  ),
                  if (selected)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
                        padding: const EdgeInsets.all(2),
                        child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label ?? '$page',
              style: PType.labelMd.copyWith(color: selected ? c.brand : c.textSecondary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

const pageGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 120, childAspectRatio: .66, mainAxisSpacing: 14, crossAxisSpacing: 12);

/// Page thumbnails in a sheet; returns the tapped page (0-based).
Future<int?> pickPageSheet(BuildContext context, PdfDocument pdf, int current) {
  final l = context.l10n;
  final c = context.pc;
  return showPdfNovaSheet<int>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.auto_stories_outlined,
      title: l.viewerPages,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .55),
        child: GridView.builder(
          shrinkWrap: true,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 110, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: .72),
          itemCount: pdf.pages.length,
          itemBuilder: (_, i) => Semantics(
            button: true,
            selected: i == current,
            label: l.commonPageN(i + 1),
            child: InkWell(
              onTap: () => Navigator.pop(ctx, i),
              borderRadius: BorderRadius.circular(PRadius.sm),
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: i == current ? c.brandStrong : c.border, width: i == current ? 2 : 1),
                      ),
                      child: PdfPageView(document: pdf, pageNumber: i + 1, maximumDpi: 40),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('${i + 1}', style: PType.labelSm.copyWith(color: i == current ? c.brandStrong : c.textSecondary)),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
