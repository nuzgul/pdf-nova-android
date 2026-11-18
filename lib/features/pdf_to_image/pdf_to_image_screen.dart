import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart' show ZipFileEncoder;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/files/output_folders.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart' show pickDocuments;
import '../files/save_location.dart';
import '../page_organizer/page_grid.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

enum _Which { all, current, selected, odd, even }

/// Stitch "PDF to JPG / PNG" (design_reference/v2/pdf_to_image.png). PDF → JPG / PNG: all, current, odd / even or chosen pages (typed or tapped on the thumbnails), resolution,
/// JPEG quality and grayscale, saved like other outputs (library + Documents/PDF NOVA/Images when enabled).
class PdfToImageScreen extends ConsumerStatefulWidget {
  const PdfToImageScreen({super.key, required this.docId, this.png = false, this.currentPage});
  final String docId;
  final bool png;
  final int? currentPage;
  @override
  ConsumerState<PdfToImageScreen> createState() => _PdfToImageScreenState();
}

/// Zips the (entry name, file path) pairs into [zipPath], streaming from disk (runs in an isolate).
Future<void> _zipFiles(String zipPath, List<(String, String)> entries) => Isolate.run(() async {
  final enc = ZipFileEncoder()..create(zipPath);
  for (final (name, path) in entries) {
    await enc.addFile(File(path), name);
  }
  await enc.close();
  for (final (_, path) in entries) {
    File(path).deleteSync();
  }
});

/// [bgra] turned to gray in place (luminance), for "Grayscale".
Uint8List _toGray(Uint8List bgra) {
  for (var i = 0; i + 3 < bgra.length; i += 4) {
    final v = (bgra[i + 2] * 299 + bgra[i + 1] * 587 + bgra[i] * 114) ~/ 1000;
    bgra[i] = bgra[i + 1] = bgra[i + 2] = v;
  }
  return bgra;
}

class _PdfToImageScreenState extends ConsumerState<PdfToImageScreen> {
  late bool _png = widget.png;
  late _Which _which = widget.currentPage != null ? _Which.current : _Which.all;
  final _range = TextEditingController();
  double _dpi = 150;
  int _quality = 85;
  bool _gray = false;
  bool _zip = false;
  bool _showAll = false;

  @override
  void dispose() {
    _range.dispose();
    super.dispose();
  }

  /// Taps on thumbnails edit the typed selection, so both stay in step.
  void _toggle(int n, int count, Set<int> chosen) {
    final sel = {...chosen};
    sel.contains(n) ? sel.remove(n) : sel.add(n);
    setState(() {
      _which = _Which.selected;
      _range.text = formatPageList(sel.toList()..sort());
    });
  }

  Future<Uint8List> _render(PdfDocument src, int n) async {
    final r = await renderPageBgra(src.pages[n - 1], _dpi);
    final bgra = _gray ? await Isolate.run(() => _toGray(r.bgra)) : r.bgra;
    return encodeBgra(bgra, r.width, r.height, png: _png, quality: _quality);
  }

  /// The first chosen page exactly as it will be exported (format, DPI, quality, colour), with its real size.
  Future<void> _preview(String path, String? password, int n) async {
    final l = context.l10n;
    final src = await openForProcessing(path, password: password);
    Uint8List bytes;
    try {
      bytes = await _render(src, n);
    } finally {
      await src.dispose();
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(12),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: InteractiveViewer(maxScale: 8, child: Image.memory(bytes, fit: BoxFit.contain)),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(child: Text('${l.commonPageN(n)} • ${_png ? 'PNG' : 'JPG'} • ${formatBytes(bytes.length)}', style: PType.labelMd)),
                  TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.commonClose)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(List<Widget> children) {
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _format(bool png) {
    final c = context.pc;
    final l = context.l10n;
    final on = _png == png;
    return Expanded(
      child: Material(
        color: on ? c.brandTint.withValues(alpha: .45) : c.card,
        borderRadius: BorderRadius.circular(PRadius.sheet),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.sheet),
          onTap: () => setState(() => _png = png),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PRadius.sheet),
              border: Border.all(color: on ? c.brandStrong : c.border, width: on ? 2 : 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(color: on ? c.brandStrong : c.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: Text(png ? 'PNG' : 'JPG', style: PType.titleSm.copyWith(color: on ? Colors.white : c.textPrimary)),
                    ),
                    const Spacer(),
                    Icon(on ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 22, color: on ? c.brandStrong : c.outlineVariant),
                  ],
                ),
                const SizedBox(height: 10),
                Text(png ? l.p2iPngTitle : 'JPG (JPEG)', style: PType.titleSm.copyWith(color: c.textPrimary)),
                Text(
                  png ? l.p2iPngSub : l.p2iJpgSub,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: PType.bodySm.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final settings = ref.watch(settingsProvider);
    final where = saveLocationLabel(settings);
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
            case _Which.odd:
              pages = [for (var i = 1; i <= count; i += 2) i];
            case _Which.even:
              pages = [for (var i = 2; i <= count; i += 2) i];
            case _Which.selected:
              try {
                pages = parsePageSelection(_range.text, count);
              } on FormatException {
                error = _range.text.trim().isEmpty ? null : l.rangeSyntax;
              }
          }
          final chosen = pages?.toSet() ?? const <int>{};
          final base = p.basenameWithoutExtension(doc.displayName);
          final first = pdf.pages.first;
          String px(double dpi) => '${(first.width * dpi / 72).round().clamp(1, 8000)} × ${(first.height * dpi / 72).round().clamp(1, 8000)} px';
          final shown = _showAll || count <= 24 ? count : 24;
          return ToolScaffold(
            toolId: _png ? 'pdf_to_png' : 'pdf_to_jpg',
            title: _png ? l.toolPdfToPng : l.toolPdfToJpg,
            actionLabel: pages == null ? l.p2iExport : l.p2iConvertTo(_png ? 'PNG' : 'JPG', pages.length),
            actionIcon: Icons.image_outlined,
            canRun: pages != null && pages.isNotEmpty,
            secondaryAction: (label: l.translatePreview, icon: Icons.zoom_in_rounded, onPressed: chosen.isEmpty ? null : () => _preview(doc.path, password, (pages!..sort()).first)),
            bottomFooter: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline_rounded, size: 14, color: c.textSecondary),
                  const SizedBox(width: 6),
                  Text(l.p2iOnDevice, style: PType.bodySm.copyWith(color: c.textSecondary)),
                ],
              ),
            ),
            run: (progress) async {
              final sel = pages!;
              final src = await openForProcessing(doc.path, password: password);
              // Each encoded page goes straight to a temp file (only paths stay in memory); the zip is built off the UI isolate.
              final dir = await Directory.systemTemp.createTemp('pdfnova_p2i_');
              var keep = false;
              try {
                final files = <ToolResultFile>[];
                for (final (i, n) in sel.indexed) {
                  progress.report(i, sel.length);
                  final name = '$base p$n.${_png ? 'png' : 'jpg'}';
                  final file = File(p.join(dir.path, '$i.${_png ? 'png' : 'jpg'}'));
                  await file.writeAsBytes(await _render(src, n), flush: true);
                  files.add(ToolResultFile(name: name, sourceType: SourceType.converted, path: file.path));
                }
                progress.report(sel.length, sel.length);
                if (_zip && files.length > 1) {
                  final zipPath = p.join(dir.path, 'images.zip');
                  await _zipFiles(zipPath, [for (final f in files) (f.name, f.path!)]);
                  keep = true;
                  return ToolOutput([ToolResultFile(name: '$base ${_png ? 'PNG' : 'JPG'}.zip', sourceType: SourceType.converted, path: zipPath)]);
                }
                keep = true;
                return ToolOutput(files);
              } finally {
                await src.dispose();
                // Kept files are moved into the library (and deleted) by the tool shell; on failure or cancel remove them all.
                if (!keep) await dir.delete(recursive: true).catchError((_) => dir);
              }
            },
            body: ListView(
              padding: const EdgeInsets.all(PSpace.margin),
              children: [
                _card([
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.card)),
                        child: Icon(Icons.picture_as_pdf_outlined, size: 24, color: c.brandStrong),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    doc.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: PType.titleSm.copyWith(color: c.textPrimary),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                StitchPill(l.p2iReady, color: c.successOn, background: c.successTint.withValues(alpha: .6)),
                              ],
                            ),
                            Text(docMeta(context, doc), style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      TextButton.icon(
                        onPressed: () async {
                          final picked = await pickDocuments(context, ref);
                          if (picked.isNotEmpty && context.mounted) context.pushReplacement('/pdf-to-image?doc=${picked.first.id}${_png ? '&format=png' : ''}');
                        },
                        icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                        label: Text(l.p2iReplace),
                      ),
                      TextButton.icon(onPressed: () => context.push('/viewer?doc=${doc.id}'), icon: const Icon(Icons.visibility_outlined, size: 16), label: Text(l.p2iInspect)),
                    ],
                  ),
                ]),
                PdfNovaCapsLabel(l.p2iFormat),
                IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_format(false), const SizedBox(width: 10), _format(true)]),
                ),
                PdfNovaCapsLabel(
                  l.p2iResolution,
                  trailing: Text(l.p2iResolutionSub, style: PType.labelSm.copyWith(color: c.textSecondary)),
                ),
                for (final (dpi, label, sub) in [
                  (96.0, l.p2iScreen, l.p2iScreenSub),
                  (150.0, l.p2iStandard, l.p2iStandardSub),
                  (300.0, l.p2iPrint, l.p2iPrintSub),
                  (600.0, l.p2iArchival, l.p2iArchivalSub),
                ]) ...[
                  PdfNovaChoiceCard(title: '$label • ${dpi.round()} DPI', subtitle: '${px(dpi)} • $sub', selected: _dpi == dpi, onTap: () => setState(() => _dpi = dpi)),
                  const SizedBox(height: PSpace.sm),
                ],
                const SizedBox(height: PSpace.sm),
                _card([
                  if (!_png) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(l.p2iFidelity, style: PType.titleSm.copyWith(color: c.textPrimary)),
                        ),
                        Text('$_quality%', style: PType.titleSm.copyWith(color: c.brandStrong)),
                      ],
                    ),
                    Slider(value: _quality.toDouble(), min: 40, max: 100, divisions: 12, label: '$_quality', onChanged: (v) => setState(() => _quality = v.round())),
                    Row(
                      children: [
                        Expanded(
                          child: Text(l.p2iSmaller, style: PType.labelSm.copyWith(color: c.textSecondary)),
                        ),
                        Text(l.p2iSharper, style: PType.labelSm.copyWith(color: c.textSecondary)),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  Text(l.p2iColor, style: PType.labelMd.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 6),
                  PdfNovaSegmented<bool>(
                    value: _gray,
                    onChanged: (v) => setState(() => _gray = v),
                    segments: [(value: false, label: 'sRGB', icon: null), (value: true, label: l.p2iGrayscale, icon: null)],
                  ),
                  const SizedBox(height: 12),
                  PdfNovaSwitchRow(title: l.p2iZip, subtitle: l.p2iZipSub, value: _zip, onChanged: (v) => setState(() => _zip = v), tinted: false),
                  StitchTile(
                    icon: Icons.collections_outlined,
                    title: l.p2iAssetsOnly,
                    subtitle: l.p2iAssetsOnlySub,
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/extract-images?doc=${doc.id}'),
                  ),
                ]),
                PdfNovaCapsLabel(
                  l.p2iPages,
                  trailing: TextButton(onPressed: () => setState(() => _which = _Which.all), child: Text(l.p2iSelectAll(count))),
                ),
                Text(
                  l.commonPages(chosen.length),
                  style: PType.labelMd.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                PdfNovaScrollCue(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final (w, t) in [
                          (_Which.all, l.commonAllPages),
                          if (widget.currentPage != null) (_Which.current, l.p2iCurrent(widget.currentPage!)),
                          (_Which.selected, l.p2iSelectedN(_which == _Which.selected ? chosen.length : 0)),
                          (_Which.odd, l.cropOdd),
                          if (count > 1) (_Which.even, l.cropEven),
                        ])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: PdfNovaFilterChip(label: t, selected: _which == w, onTap: () => setState(() => _which = w)),
                          ),
                      ],
                    ),
                  ),
                ),
                if (_which == _Which.selected) ...[
                  const SizedBox(height: PSpace.sm),
                  TextField(
                    controller: _range,
                    onChanged: (_) => setState(() {}),
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,\- ]'))],
                    keyboardType: TextInputType.visiblePassword,
                    decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-3, 5', errorText: error, helperText: l.p2iTapHint),
                  ),
                ],
                const SizedBox(height: PSpace.md),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 130, childAspectRatio: .66, mainAxisSpacing: 12, crossAxisSpacing: 10),
                  itemCount: shown,
                  itemBuilder: (_, i) =>
                      PageTile(doc: pdf, page: i + 1, label: context.l10n.pageShort((i + 1).toString().padLeft(2, '0')), selected: chosen.contains(i + 1), onTap: () => _toggle(i + 1, count, chosen)),
                ),
                if (shown < count) TextButton(onPressed: () => setState(() => _showAll = true), child: Text(l.p2iShowAll(count))),
                PdfNovaCapsLabel(l.p2iDestination),
                PdfNovaChoiceCard(
                  title: where == null ? l.settingsSaveLocationAppOnly : '$where/${OutputFolder.images.dirName}',
                  subtitle: l.p2iDestinationSub,
                  icon: Icons.folder_outlined,
                  selected: false,
                  trailingIcon: Icons.edit_outlined,
                  onTap: () => showSaveLocationSheet(context, ref),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
