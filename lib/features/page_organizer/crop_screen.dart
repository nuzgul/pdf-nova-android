import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/pdfium_edit.dart';
import '../../core/utilities/l10n_x.dart';
import '../pdf_editor/editor_workspace.dart' show EditorInfoBar, EditorPageBar;
import '../tools/tool_document.dart';
import 'page_grid.dart';
import '../tools/tool_scaffold.dart';

/// Sets the CropBox of [pages] (0-based; null = all) to [fraction] of each page's displayed area
/// (0..1, top-left origin). Content outside stays in the file — cropping hides, it doesn't delete.
Future<Uint8List> cropPdf(String path, Rect fraction, {List<int>? pages, String? password}) {
  return pdfiumEdit(path, password: password, (e) {
    for (var i = 0; i < e.pageCount; i++) {
      if (pages != null && !pages.contains(i)) continue;
      e.withPage(i, (pg) {
        final (vw, vh) = pg.rotation.isOdd ? (pg.height, pg.width) : (pg.width, pg.height);
        pg.setCropBox(pg.rectFromView(Rect.fromLTRB(fraction.left * vw, fraction.top * vh, fraction.right * vw, fraction.bottom * vh)));
      });
    }
  });
}

class CropScreen extends StatefulWidget {
  const CropScreen({super.key, required this.docId});
  final String docId;
  @override
  State<CropScreen> createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  Rect _frac = const Rect.fromLTRB(.05, .05, .95, .95);
  int _page = 0;
  bool _all = true;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => PdfDocLoader(
        path: doc.path,
        password: password,
        builder: (context, pdf) => ToolScaffold(
          toolId: 'crop_pages',
          title: l.toolCropPages,
          subtitle: Text(
            doc.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          actionLabel: l.cropApply,
          actionIcon: Icons.crop_rounded,
          canRun: _frac.width > .02 && _frac.height > .02,
          bottomExtra: Padding(
            padding: const EdgeInsets.only(bottom: PSpace.sm),
            child: PaperlySegmented<bool>(
              segments: [(value: true, label: l.cropAllPages, icon: null), (value: false, label: l.cropThisPage, icon: null)],
              value: _all,
              onChanged: (v) => setState(() => _all = v),
            ),
          ),
          run: (progress) async {
            progress.indeterminate(l.processingSaving);
            final bytes = await cropPdf(doc.path, _frac, pages: _all ? null : [_page], password: password);
            return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} cropped.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: Column(
            children: [
              EditorInfoBar(icon: Icons.info_outline_rounded, text: l.cropInfo),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(PSpace.lg),
                  child: Center(
                    child: _CropCanvas(doc: pdf, pageIndex: _page, frac: _frac, onChanged: (f) => setState(() => _frac = f)),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [TextButton.icon(onPressed: () => setState(() => _frac = const Rect.fromLTRB(0, 0, 1, 1)), icon: const Icon(Icons.fullscreen_rounded), label: Text(l.cropReset))],
              ),
              EditorPageBar(page: _page, count: pdf.pages.length, onPage: (v) => setState(() => _page = v)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Page preview with a draggable crop frame: drag inside to move, drag a corner handle to resize.
class _CropCanvas extends StatefulWidget {
  const _CropCanvas({required this.doc, required this.pageIndex, required this.frac, required this.onChanged});
  final PdfDocument doc;
  final int pageIndex;
  final Rect frac;
  final ValueChanged<Rect> onChanged;
  @override
  State<_CropCanvas> createState() => _CropCanvasState();
}

class _CropCanvasState extends State<_CropCanvas> {
  int? _corner; // 0 tl, 1 tr, 2 bl, 3 br, null = move

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final page = widget.doc.pages[widget.pageIndex];
    return AspectRatio(
      aspectRatio: page.width / page.height,
      child: LayoutBuilder(
        builder: (context, box) {
          final size = Size(box.maxWidth, box.maxHeight);
          final f = widget.frac;
          final r = Rect.fromLTRB(f.left * size.width, f.top * size.height, f.right * size.width, f.bottom * size.height);
          final corners = [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight];
          return GestureDetector(
            onPanStart: (d) {
              final hit = corners.indexWhere((p) => (p - d.localPosition).distance < 32);
              _corner = hit < 0 ? null : hit;
            },
            onPanUpdate: (d) {
              final dx = d.delta.dx / size.width, dy = d.delta.dy / size.height;
              var n = switch (_corner) {
                0 => Rect.fromLTRB(f.left + dx, f.top + dy, f.right, f.bottom),
                1 => Rect.fromLTRB(f.left, f.top + dy, f.right + dx, f.bottom),
                2 => Rect.fromLTRB(f.left + dx, f.top, f.right, f.bottom + dy),
                3 => Rect.fromLTRB(f.left, f.top, f.right + dx, f.bottom + dy),
                _ => f.shift(Offset(dx, dy)),
              };
              if (_corner == null) {
                // keep the frame inside the page when moving
                n = n.shift(Offset((-n.left).clamp(0, 1) - (n.right - 1).clamp(0, 1), (-n.top).clamp(0, 1) - (n.bottom - 1).clamp(0, 1)));
              }
              n = Rect.fromLTRB(n.left.clamp(0, 1), n.top.clamp(0, 1), n.right.clamp(0, 1), n.bottom.clamp(0, 1));
              if (n.width > .05 && n.height > .05) widget.onChanged(n);
            },
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.modal(c)),
                    child: PdfPageView(document: widget.doc, pageNumber: widget.pageIndex + 1, maximumDpi: 200),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(child: CustomPaint(painter: _ShadePainter(r, c.brand))),
                ),
                for (final p in corners)
                  Positioned(
                    left: p.dx - 12,
                    top: p.dy - 12,
                    child: IgnorePointer(
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.brand, width: 3),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ShadePainter extends CustomPainter {
  _ShadePainter(this.r, this.brand);
  final Rect r;
  final Color brand;
  @override
  void paint(Canvas canvas, Size size) {
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRect(r);
    canvas.drawPath(outside, Paint()..color = Colors.black.withValues(alpha: .45));
    canvas.drawRect(
      r,
      Paint()
        ..color = brand
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_ShadePainter old) => old.r != r;
}
