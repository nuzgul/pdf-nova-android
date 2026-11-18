import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/image_pdf.dart';
import '../../core/providers.dart';
import '../../core/settings/app_settings.dart' show DefaultPageFormat;
import '../../core/utilities/l10n_x.dart';
import '../tools/tool_scaffold.dart';

/// Copies picked images (content:// on Android) into the private work dir. Returns local paths.
Future<List<String>> pickImagesToWork(BuildContext context, WidgetRef ref) async {
  final files = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp']);
  if (files.isEmpty) return const [];
  final work = await ref.read(documentRepositoryProvider).workDir();
  final out = <String>[];
  for (final f in files) {
    final dest = File(p.join(work.path, '${const Uuid().v4()}${p.extension(f.name).toLowerCase()}'));
    final sink = dest.openWrite();
    await sink.addStream(f.readAsByteStream());
    await sink.close();
    out.add(dest.path);
  }
  await ref.read(documentRepositoryProvider).discardTemp(files.map((f) => f.path));
  return out;
}

class _Img {
  _Img(this.path);
  final String path;
  int turns = 0;
}

class ImageToPdfScreen extends ConsumerStatefulWidget {
  const ImageToPdfScreen({super.key, this.initialPaths = const []});
  final List<String> initialPaths;
  @override
  ConsumerState<ImageToPdfScreen> createState() => _ImageToPdfScreenState();
}

class _ImageToPdfScreenState extends ConsumerState<ImageToPdfScreen> {
  late final _images = [for (final p in widget.initialPaths) _Img(p)];
  final _name = TextEditingController(text: 'Images');
  late PaperSize _paper = ref.read(settingsProvider).defaultPageFormat == DefaultPageFormat.letter ? PaperSize.letter : PaperSize.a4;
  PageOrientation _orientation = PageOrientation.auto;
  double _margin = 24;
  ImageFit _fit = ImageFit.contain;
  int _quality = 85;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPaths.isEmpty) WidgetsBinding.instance.addPostFrameCallback((_) => _add());
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final paths = await pickImagesToWork(context, ref);
      if (mounted) setState(() => _images.addAll(paths.map(_Img.new)));
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(context.l10n, e));
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    Widget seg<T>(String label, T value, List<(T, String)> options, ValueChanged<T> onChanged) => Padding(
      padding: const EdgeInsets.only(bottom: PSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: PType.labelLg.copyWith(color: c.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final (v, t) in options) PdfNovaFilterChip(label: t, selected: v == value, onTap: () => onChanged(v))],
          ),
        ],
      ),
    );
    return ToolScaffold(
      toolId: 'image_to_pdf',
      title: l.toolImageToPdf,
      subtitle: Text(l.imgCount(_images.length), style: PType.bodySm.copyWith(color: c.textSecondary)),
      actionLabel: l.imgCreate,
      actionIcon: Icons.picture_as_pdf_outlined,
      canRun: _images.isNotEmpty,
      run: (progress) async {
        final bytes = await imagesToPdf(
          [for (final i in _images) ImageInput(i.path, quarterTurns: i.turns)],
          ImagePdfOptions(paper: _paper, orientation: _orientation, marginPt: _margin, fit: _fit, jpegQuality: _quality),
          onProgress: (d, t) => progress.report(d, t),
        );
        final name = _name.text.trim().isEmpty ? 'Images' : _name.text.trim();
        return ToolOutput([ToolResultFile(name: '$name.pdf', sourceType: SourceType.converted, bytes: bytes)]);
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          if (_images.isEmpty)
            // No fixed height: the state view scrolls internally, so a small box silently clipped the button.
            PdfNovaEmptyState(
              icon: Icons.add_photo_alternate_outlined,
              title: l.imgEmpty,
              message: l.imgEmptyBody,
              actions: [PdfNovaPrimaryButton(label: l.imgAdd, icon: Icons.add_rounded, expand: false, loading: _picking, onPressed: _add)],
            )
          else ...[
            SizedBox(
              height: 176,
              child: PdfNovaScrollCue(
                child: ReorderableListView.builder(
                  proxyDecorator: pdfNovaLift(inset: const EdgeInsetsDirectional.only(end: 10), radius: PRadius.sm),
                  scrollDirection: Axis.horizontal,
                  buildDefaultDragHandles: false,
                  itemCount: _images.length,
                  onReorderItem: (a, b) => setState(() => _images.insert(b, _images.removeAt(a))),
                  footer: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 4),
                    child: SizedBox(
                      width: 96,
                      child: PdfNovaCard(
                        onTap: _add,
                        semanticLabel: l.imgAdd,
                        child: Center(child: Icon(Icons.add_rounded, color: c.brand, size: 32)),
                      ),
                    ),
                  ),
                  itemBuilder: (_, i) {
                    final im = _images[i];
                    return ReorderableDelayedDragStartListener(
                      key: ValueKey(im),
                      index: i,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 10),
                        child: SizedBox(
                          width: 110,
                          child: Column(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(PRadius.sm),
                                  child: RotatedBox(
                                    quarterTurns: im.turns,
                                    child: Image.file(File(im.path), fit: BoxFit.cover, cacheWidth: 240, width: double.infinity),
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('${i + 1}', style: PType.labelLg.copyWith(color: c.textSecondary)),
                                  PdfNovaIconButton(icon: Icons.rotate_right_rounded, tooltip: l.organizeRotateRight, size: 32, onPressed: () => setState(() => im.turns = (im.turns + 1) % 4)),
                                  PdfNovaIconButton(icon: Icons.close_rounded, tooltip: l.mergeRemove, size: 32, onPressed: () => setState(() => _images.removeAt(i))),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Text(l.imgReorderHint, style: PType.bodySm.copyWith(color: c.textTertiary)),
          ],
          const SizedBox(height: PSpace.lg),
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.outputName, suffixText: '.pdf'),
          ),
          const SizedBox(height: PSpace.lg),
          seg(l.imgPaper, _paper, [
            (PaperSize.a4, 'A4'),
            (PaperSize.letter, 'Letter'),
            (PaperSize.legal, 'Legal'),
            (PaperSize.a5, 'A5'),
            (PaperSize.fitImage, l.imgFitImage),
          ], (v) => setState(() => _paper = v)),
          if (_paper != PaperSize.fitImage)
            seg(l.imgOrientation, _orientation, [
              (PageOrientation.auto, l.imgAuto),
              (PageOrientation.portrait, l.imgPortrait),
              (PageOrientation.landscape, l.imgLandscape),
            ], (v) => setState(() => _orientation = v)),
          seg(l.imgMargin, _margin, [(0.0, l.imgNone), (12.0, l.imgSmall), (24.0, l.imgMedium), (48.0, l.imgLarge)], (v) => setState(() => _margin = v)),
          seg(l.imgFit, _fit, [(ImageFit.contain, l.imgFitContain), (ImageFit.cover, l.imgFitCover), (ImageFit.fill, l.imgFitStretch)], (v) => setState(() => _fit = v)),
          seg(l.imgQuality, _quality, [(95, l.imgQualityHigh), (85, l.imgQualityBalanced), (65, l.imgQualitySmall)], (v) => setState(() => _quality = v)),
        ],
      ),
    );
  }
}
