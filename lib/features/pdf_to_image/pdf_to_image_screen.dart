import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/utilities/l10n_x.dart';
import '../page_organizer/page_grid.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

enum _Which { all, current, selected }

class PdfToImageScreen extends ConsumerStatefulWidget {
  const PdfToImageScreen({super.key, required this.docId, this.png = false, this.currentPage});
  final String docId;
  final bool png;
  final int? currentPage;
  @override
  ConsumerState<PdfToImageScreen> createState() => _PdfToImageScreenState();
}

class _PdfToImageScreenState extends ConsumerState<PdfToImageScreen> {
  late bool _png = widget.png;
  late _Which _which = widget.currentPage != null ? _Which.current : _Which.all;
  final _range = TextEditingController();
  double _dpi = 150;
  int _quality = 85;

  @override
  void dispose() {
    _range.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => PdfDocLoader(
        path: doc.path,
        password: password,
        builder: (context, pdf) {
          final count = pdf.pages.length;
          List<int>? pages;
          String? error;
          switch (_which) {
            case _Which.all:
              pages = [for (var i = 1; i <= count; i++) i];
            case _Which.current:
              pages = [(widget.currentPage ?? 1).clamp(1, count)];
            case _Which.selected:
              try {
                pages = parsePageSelection(_range.text, count);
              } on FormatException {
                error = _range.text.trim().isEmpty ? null : l.rangeSyntax;
              }
          }
          final base = p.basenameWithoutExtension(doc.displayName);
          return ToolScaffold(
            toolId: _png ? 'pdf_to_png' : 'pdf_to_jpg',
            title: _png ? l.toolPdfToPng : l.toolPdfToJpg,
            subtitle: Text(
              doc.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.bodySm.copyWith(color: c.textSecondary),
            ),
            actionLabel: pages == null ? l.p2iExport : l.p2iExportCount(pages.length),
            actionIcon: Icons.image_outlined,
            canRun: pages != null && pages.isNotEmpty,
            run: (progress) async {
              final sel = pages!;
              final src = await openForProcessing(doc.path, password: password);
              try {
                final files = <ToolResultFile>[];
                for (final (i, n) in sel.indexed) {
                  progress.report(i, sel.length);
                  final r = await renderPageBgra(src.pages[n - 1], _dpi);
                  final bytes = await encodeBgra(r.bgra, r.width, r.height, png: _png, quality: _quality);
                  files.add(ToolResultFile(name: '$base p$n.${_png ? 'png' : 'jpg'}', sourceType: SourceType.converted, bytes: bytes));
                }
                progress.report(sel.length, sel.length);
                return ToolOutput(files);
              } finally {
                await src.dispose();
              }
            },
            body: ListView(
              padding: const EdgeInsets.all(PSpace.margin),
              children: [
                Text(l.p2iFormat, style: PType.labelLg.copyWith(color: c.textSecondary)),
                const SizedBox(height: 8),
                PaperlySegmented<bool>(value: _png, onChanged: (v) => setState(() => _png = v), segments: [(value: false, label: 'JPEG', icon: null), (value: true, label: 'PNG', icon: null)]),
                const SizedBox(height: PSpace.lg),
                Text(l.p2iPages, style: PType.labelLg.copyWith(color: c.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    PaperlyFilterChip(label: l.commonAllPages, selected: _which == _Which.all, onTap: () => setState(() => _which = _Which.all)),
                    if (widget.currentPage != null)
                      PaperlyFilterChip(label: l.p2iCurrent(widget.currentPage!), selected: _which == _Which.current, onTap: () => setState(() => _which = _Which.current)),
                    PaperlyFilterChip(label: l.splitSelected, selected: _which == _Which.selected, onTap: () => setState(() => _which = _Which.selected)),
                  ],
                ),
                if (_which == _Which.selected) ...[
                  const SizedBox(height: PSpace.md),
                  TextField(
                    controller: _range,
                    onChanged: (_) => setState(() {}),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,\- ]'))],
                    keyboardType: TextInputType.visiblePassword,
                    decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-3, 5', errorText: error),
                  ),
                ],
                const SizedBox(height: PSpace.lg),
                Text(l.p2iResolution, style: PType.labelLg.copyWith(color: c.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (dpi, label) in [(96.0, l.p2iScreen), (150.0, l.p2iStandard), (300.0, l.p2iPrint)])
                      PaperlyFilterChip(label: '$label • ${dpi.round()} DPI', selected: _dpi == dpi, onTap: () => setState(() => _dpi = dpi)),
                  ],
                ),
                if (!_png) ...[
                  const SizedBox(height: PSpace.lg),
                  Text('${l.imgQuality}: $_quality', style: PType.labelLg.copyWith(color: c.textSecondary)),
                  Slider(value: _quality.toDouble(), min: 40, max: 100, divisions: 12, label: '$_quality', onChanged: (v) => setState(() => _quality = v.round())),
                ],
                const SizedBox(height: PSpace.md),
                if (pages != null && pages.isNotEmpty)
                  SizedBox(
                    height: 150,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: pages.length.clamp(0, 30),
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, i) => SizedBox(
                        width: 90,
                        child: PageTile(doc: pdf, page: pages![i]),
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
