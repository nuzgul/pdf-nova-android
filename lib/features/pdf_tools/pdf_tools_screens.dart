import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/errors/paperly_failure.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/pdf_tools.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart' show pickDocuments;
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import '../viewer/password_sheet.dart';

String _base(Document d) => p.basenameWithoutExtension(d.displayName);

Widget _subtitle(BuildContext context, Document d) => Text(
  d.displayName,
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
  style: PType.bodySm.copyWith(color: context.pc.textSecondary),
);

/// Icon + explanation card used on every tool's configure page.
class ToolInfoCard extends StatelessWidget {
  const ToolInfoCard(this.icon, this.text, {super.key, this.color});
  final IconData icon;
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return PaperlyCard(
      color: c.aiTint,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color ?? c.brand),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: PType.bodyMd.copyWith(color: c.textSecondary)),
          ),
        ],
      ),
    );
  }
}

Widget _label(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.only(top: PSpace.lg, bottom: 8),
  child: Text(text, style: PType.labelLg.copyWith(color: context.pc.textSecondary)),
);

// ---------------------------------------------------------------------------------------------------------------
// Insert pages

enum _InsertKind { blank, pdf, scan }

class InsertPagesScreen extends ConsumerStatefulWidget {
  const InsertPagesScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<InsertPagesScreen> createState() => _InsertPagesScreenState();
}

class _InsertPagesScreenState extends ConsumerState<InsertPagesScreen> {
  int? _after; // pages before the insertion point; null = after the last page
  _InsertKind _kind = _InsertKind.blank;
  int _blankCount = 1;
  Document? _other;
  final _range = TextEditingController();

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
      builder: (context, doc, password) {
        final count = doc.pageCount ?? 1;
        final after = (_after ?? count).clamp(0, count);
        List<int>? pages;
        var rangeOk = true;
        if (_kind == _InsertKind.pdf && _range.text.trim().isNotEmpty) {
          try {
            pages = parsePageSelection(_range.text, _other?.pageCount ?? 9999);
          } on FormatException {
            rangeOk = false;
          }
        }
        return ToolScaffold(
          toolId: 'insert_pages',
          title: l.toolInsertPages,
          subtitle: _subtitle(context, doc),
          actionLabel: _kind == _InsertKind.scan ? l.insertScanAction : l.insertAction,
          actionIcon: _kind == _InsertKind.scan ? Icons.document_scanner_outlined : Icons.add_box_outlined,
          canRun: _kind != _InsertKind.pdf || (_other != null && rangeOk),
          // Scanner in insert mode: its export puts the new pages at this position (ScanExportScreen).
          onAction: _kind == _InsertKind.scan
              ? () async => context.pushReplacement(Uri(path: '/scanner', queryParameters: {'insertInto': doc.id, 'at': '$after'}).toString())
              : null,
          run: (progress) async {
            progress.indeterminate(null);
            String? otherPassword;
            if (_kind == _InsertKind.pdf && _other!.encrypted) {
              if (!context.mounted) throw const PaperlyFailure(FailureKind.cancelled);
              otherPassword = await askPdfPassword(context, _other!.path);
              if (otherPassword == null) throw const PaperlyFailure(FailureKind.cancelled);
            }
            final bytes = await insertPages(doc.path, after, [
              if (_kind == _InsertKind.blank) InsertBlank(_blankCount) else InsertPdf(_other!.path, password: otherPassword, pages: pages),
            ], password: password);
            return ToolOutput([ToolResultFile(name: '${_base(doc)} edited.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              _label(context, l.insertPosition),
              DropdownButtonFormField<int>(
                initialValue: after,
                items: [
                  DropdownMenuItem(value: 0, child: Text(l.insertAtStart)),
                  for (var i = 1; i <= count; i++) DropdownMenuItem(value: i, child: Text(l.insertAfterPage(i))),
                ],
                onChanged: (v) => setState(() => _after = v),
              ),
              _label(context, l.insertWhat),
              PaperlySegmented<_InsertKind>(
                value: _kind,
                onChanged: (v) => setState(() => _kind = v),
                segments: [
                  (value: _InsertKind.blank, label: l.insertBlank, icon: Icons.note_add_outlined),
                  (value: _InsertKind.pdf, label: l.insertFromPdf, icon: Icons.picture_as_pdf_outlined),
                  (value: _InsertKind.scan, label: l.insertScan, icon: Icons.document_scanner_outlined),
                ],
              ),
              const SizedBox(height: PSpace.md),
              switch (_kind) {
                _InsertKind.blank => Row(
                  children: [
                    Expanded(
                      child: Text(l.insertBlankCount(_blankCount), style: PType.titleMd.copyWith(color: c.textPrimary)),
                    ),
                    PaperlyIconButton(icon: Icons.remove_rounded, tooltip: '−', onPressed: _blankCount > 1 ? () => setState(() => _blankCount--) : null),
                    PaperlyIconButton(icon: Icons.add_rounded, tooltip: '+', onPressed: _blankCount < 50 ? () => setState(() => _blankCount++) : null),
                  ],
                ),
                _InsertKind.pdf => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PaperlyCard(
                      onTap: () async {
                        final picked = await pickDocuments(context, ref);
                        if (picked.isNotEmpty) setState(() => _other = picked.first);
                      },
                      child: Row(
                        children: [
                          Icon(Icons.picture_as_pdf_outlined, color: c.brand),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(_other?.displayName ?? l.insertChoosePdf, style: PType.titleMd, maxLines: 2, overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: PSpace.sm),
                    TextField(
                      controller: _range,
                      decoration: InputDecoration(labelText: l.insertWhichPages, hintText: '1-3, 5', errorText: rangeOk ? null : l.rangeSyntax),
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
                _InsertKind.scan => ToolInfoCard(Icons.document_scanner_outlined, l.insertScanInfo),
              },
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Remove blank pages

class RemoveBlankPagesScreen extends ConsumerStatefulWidget {
  const RemoveBlankPagesScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<RemoveBlankPagesScreen> createState() => _RemoveBlankPagesScreenState();
}

class _RemoveBlankPagesScreenState extends ConsumerState<RemoveBlankPagesScreen> {
  List<int>? _blank; // detected (0-based)
  final _remove = <int>{};
  (int, int)? _progress;
  PdfDocument? _pdf;

  Future<void> _scan(Document doc, String? password) async {
    _pdf ??= await openForProcessing(doc.path, password: password);
    final found = await findBlankPages(doc.path, password: password, onProgress: (d, t) => mounted ? setState(() => _progress = (d, t)) : null);
    if (mounted) {
      setState(() {
        _blank = found;
        _remove
          ..clear()
          ..addAll(found);
      });
    }
  }

  @override
  void dispose() {
    _pdf?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        if (_blank == null && _progress == null) {
          _progress = (0, doc.pageCount ?? 1);
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _scan(doc, password).catchError((Object e) {
              if (mounted) showPaperlySnack(this.context, failureMessage(l, e));
            }),
          );
        }
        final count = doc.pageCount ?? 0;
        return ToolScaffold(
          toolId: 'remove_blank',
          title: l.toolRemoveBlank,
          subtitle: _subtitle(context, doc),
          actionLabel: l.blankAction(_remove.length),
          actionIcon: Icons.delete_sweep_outlined,
          canRun: _remove.isNotEmpty && _remove.length < count,
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await reorganizePdf(doc.path, [
              for (var i = 0; i < count; i++)
                if (!_remove.contains(i)) PageSpec(i + 1),
            ], password: password);
            return ToolOutput([ToolResultFile(name: '${_base(doc)} edited.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              if (_blank == null) ...[
                Text(l.blankScanning, style: PType.labelLg.copyWith(color: c.textSecondary)),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: _progress == null || _progress!.$2 == 0 ? null : _progress!.$1 / _progress!.$2),
              ] else if (_blank!.isEmpty)
                PaperlyEmptyState(icon: Icons.check_circle_outline_rounded, title: l.blankNone)
              else ...[
                ToolInfoCard(Icons.delete_sweep_outlined, l.blankFound(_blank!.length)),
                const SizedBox(height: PSpace.md),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final i in _blank!)
                      GestureDetector(
                        onTap: () => setState(() => _remove.contains(i) ? _remove.remove(i) : _remove.add(i)),
                        child: SizedBox(
                          width: 96,
                          child: Column(
                            children: [
                              Container(
                                height: 128,
                                decoration: BoxDecoration(
                                  border: Border.all(color: _remove.contains(i) ? c.error : c.border, width: 2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    if (_pdf != null) PdfPageView(document: _pdf!, pageNumber: i + 1, maximumDpi: 48),
                                    if (_remove.contains(i))
                                      Container(
                                        color: c.error.withValues(alpha: .12),
                                        child: Icon(Icons.delete_outline_rounded, color: c.error),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(l.commonPageOf(i + 1, count), style: PType.labelSm.copyWith(color: c.textSecondary)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Grayscale / black & white

class RecolorScreen extends ConsumerStatefulWidget {
  const RecolorScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<RecolorScreen> createState() => _RecolorScreenState();
}

class _RecolorScreenState extends ConsumerState<RecolorScreen> {
  bool _bw = false;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => ToolScaffold(
        toolId: 'grayscale',
        title: l.toolGrayscale,
        subtitle: _subtitle(context, doc),
        actionLabel: l.recolorAction,
        actionIcon: Icons.filter_b_and_w_outlined,
        run: (progress) async {
          final work = await ref.read(documentRepositoryProvider).workDir();
          final bytes = await recolorPdf(doc.path, blackAndWhite: _bw, workDir: work, password: password, onProgress: (d, t) => progress.report(d, t));
          return ToolOutput([ToolResultFile(name: '${_base(doc)} ${_bw ? 'B&W' : 'gray'}.pdf', sourceType: SourceType.edited, bytes: bytes)]);
        },
        body: ListView(
          padding: const EdgeInsets.all(PSpace.margin),
          children: [
            PaperlySegmented<bool>(
              value: _bw,
              onChanged: (v) => setState(() => _bw = v),
              segments: [(value: false, label: l.recolorGray, icon: Icons.tonality_rounded), (value: true, label: l.recolorBw, icon: Icons.contrast_rounded)],
            ),
            const SizedBox(height: PSpace.md),
            ToolInfoCard(Icons.info_outline_rounded, l.recolorInfo),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Resize pages

class ResizePagesScreen extends ConsumerStatefulWidget {
  const ResizePagesScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<ResizePagesScreen> createState() => _ResizePagesScreenState();
}

class _ResizePagesScreenState extends ConsumerState<ResizePagesScreen> {
  PaperFormat _format = PaperFormat.a4;
  double _margin = 0;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => ToolScaffold(
        toolId: 'resize_pages',
        title: l.toolResizePages,
        subtitle: _subtitle(context, doc),
        actionLabel: l.resizeAction,
        actionIcon: Icons.aspect_ratio_rounded,
        run: (progress) async {
          progress.indeterminate(null);
          final bytes = await resizePages(doc.path, _format, marginPt: _margin, password: password);
          return ToolOutput([ToolResultFile(name: '${_base(doc)} ${_format.name.toUpperCase()}.pdf', sourceType: SourceType.edited, bytes: bytes)]);
        },
        body: ListView(
          padding: const EdgeInsets.all(PSpace.margin),
          children: [
            _label(context, l.resizeSize),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f in PaperFormat.values)
                  PaperlyFilterChip(
                    label: switch (f) {
                      PaperFormat.letter => 'Letter',
                      PaperFormat.legal => 'Legal',
                      _ => f.name.toUpperCase(),
                    },
                    selected: _format == f,
                    onTap: () => setState(() => _format = f),
                  ),
              ],
            ),
            _label(context, l.resizeMargin),
            Wrap(
              spacing: 8,
              children: [
                for (final (m, label) in [(0.0, l.marginNone), (28.35, l.marginSmall), (56.7, l.marginLarge)])
                  PaperlyFilterChip(label: label, selected: _margin == m, onTap: () => setState(() => _margin = m)),
              ],
            ),
            const SizedBox(height: PSpace.lg),
            ToolInfoCard(Icons.info_outline_rounded, l.resizeInfo),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Extract images

class ExtractImagesScreen extends ConsumerWidget {
  const ExtractImagesScreen({super.key, required this.docId});
  final String docId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ToolDocument(
      docId: docId,
      builder: (context, doc, password) => ToolScaffold(
        toolId: 'extract_images',
        title: l.toolExtractImages,
        subtitle: _subtitle(context, doc),
        actionLabel: l.extractImagesAction,
        actionIcon: Icons.collections_outlined,
        run: (progress) async {
          progress.indeterminate(null);
          final images = await extractImages(doc.path, password: password);
          if (images.isEmpty) throw const PaperlyFailure(FailureKind.noTextFound, detail: 'no images');
          return ToolOutput([
            for (final (i, im) in images.indexed)
              ToolResultFile(name: '${_base(doc)} p${im.page + 1} image ${i + 1}.${im.png ? 'png' : 'jpg'}', sourceType: SourceType.converted, bytes: im.bytes),
          ]);
        },
        body: ListView(padding: const EdgeInsets.all(PSpace.margin), children: [ToolInfoCard(Icons.collections_outlined, l.extractImagesInfo)]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Table of contents

class TocScreen extends ConsumerStatefulWidget {
  const TocScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<TocScreen> createState() => _TocScreenState();
}

class _TocScreenState extends ConsumerState<TocScreen> {
  List<TocEntry>? _entries;
  int _pages = 1;

  Future<void> _load(Document doc, String? password) async {
    final r = await readToc(await File(doc.path).readAsBytes(), password: password);
    if (mounted) {
      setState(() {
        _entries = [...r.entries];
        _pages = r.pageCount;
      });
    }
  }

  void _edit(int i, TocEntry e) => setState(() => _entries![i] = e);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        if (_entries == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_entries == null) {
              _entries = const [];
              _load(doc, password).catchError((Object e) {
                if (mounted) showPaperlySnack(this.context, failureMessage(l, e));
              });
            }
          });
        }
        final entries = _entries ?? const <TocEntry>[];
        return ToolScaffold(
          toolId: 'toc',
          title: l.toolToc,
          subtitle: _subtitle(context, doc),
          actionLabel: l.tocAction,
          actionIcon: Icons.save_outlined,
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await writeToc(await File(doc.path).readAsBytes(), entries, password: password);
            return ToolOutput([ToolResultFile(name: '${_base(doc)} edited.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              if (entries.isEmpty) ToolInfoCard(Icons.toc_rounded, l.tocEmpty),
              for (final (i, e) in entries.indexed)
                Padding(
                  key: ObjectKey(e),
                  padding: EdgeInsetsDirectional.only(start: 20.0 * e.level, bottom: 8),
                  child: PaperlyCard(
                    padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                initialValue: e.title,
                                decoration: InputDecoration(labelText: l.tocTitle, border: InputBorder.none),
                                onChanged: (v) => _entries![i] = _entries![i].copyWith(title: v),
                              ),
                            ),
                            SizedBox(
                              width: 88,
                              child: DropdownButtonFormField<int>(
                                initialValue: e.page.clamp(0, _pages - 1),
                                decoration: InputDecoration(labelText: l.tocPage, border: InputBorder.none),
                                items: [for (var p = 0; p < _pages; p++) DropdownMenuItem(value: p, child: Text('${p + 1}'))],
                                onChanged: (v) => _edit(i, e.copyWith(page: v)),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              tooltip: l.tocOutdent,
                              icon: const Icon(Icons.format_indent_decrease_rounded),
                              onPressed: e.level > 0 ? () => _edit(i, e.copyWith(level: e.level - 1)) : null,
                            ),
                            IconButton(
                              tooltip: l.tocIndent,
                              icon: const Icon(Icons.format_indent_increase_rounded),
                              onPressed: i > 0 && e.level <= entries[i - 1].level && e.level < 3 ? () => _edit(i, e.copyWith(level: e.level + 1)) : null,
                            ),
                            IconButton(
                              tooltip: l.tocMoveUp,
                              icon: const Icon(Icons.arrow_upward_rounded),
                              onPressed: i > 0 ? () => setState(() => _entries!.insert(i - 1, _entries!.removeAt(i))) : null,
                            ),
                            IconButton(
                              tooltip: l.tocMoveDown,
                              icon: const Icon(Icons.arrow_downward_rounded),
                              onPressed: i < entries.length - 1 ? () => setState(() => _entries!.insert(i + 1, _entries!.removeAt(i))) : null,
                            ),
                            IconButton(
                              tooltip: l.commonDelete,
                              icon: Icon(Icons.delete_outline_rounded, color: c.error),
                              onPressed: () => setState(() => _entries!.removeAt(i)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: PSpace.sm),
              PaperlySecondaryButton(
                label: l.tocAdd,
                icon: Icons.add_rounded,
                onPressed: _entries == null
                    ? null
                    : () => setState(() => _entries!.add(TocEntry(l.tocNewEntry(entries.length + 1), entries.isEmpty ? 0 : entries.last.page, 0))),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Letterhead

class LetterheadScreen extends ConsumerStatefulWidget {
  const LetterheadScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<LetterheadScreen> createState() => _LetterheadScreenState();
}

class _LetterheadScreenState extends ConsumerState<LetterheadScreen> {
  Document? _pdf;
  String? _image; // picked picture (private copy)
  String? _imageName;
  bool _firstOnly = false;

  Future<void> _pickImage() async {
    final picked = await FilePicker.pickFiles(type: FileType.image);
    if (picked.isEmpty) return;
    final f = picked.first;
    final dest = File(p.join((await ref.read(documentRepositoryProvider).workDir()).path, DocumentRepository.sanitizeFileName(f.name)));
    final sink = dest.openWrite();
    await sink.addStream(f.readAsByteStream());
    await sink.close();
    await ref.read(documentRepositoryProvider).discardTemp([f.path]);
    if (mounted) {
      setState(() {
        _image = dest.path;
        _imageName = f.name;
        _pdf = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => ToolScaffold(
        toolId: 'letterhead',
        title: l.toolLetterhead,
        subtitle: _subtitle(context, doc),
        actionLabel: l.letterheadAction,
        actionIcon: Icons.branding_watermark_outlined,
        canRun: _pdf != null || _image != null,
        run: (progress) async {
          progress.indeterminate(null);
          String? lp;
          if (_pdf != null && _pdf!.encrypted) {
            if (!context.mounted) throw const PaperlyFailure(FailureKind.cancelled);
            lp = await askPdfPassword(context, _pdf!.path);
            if (lp == null) throw const PaperlyFailure(FailureKind.cancelled);
          }
          final bytes = await addLetterhead(
            doc.path,
            letterheadPdf: _pdf == null ? null : await File(_pdf!.path).readAsBytes(),
            letterheadPassword: lp,
            imageBytes: _image == null ? null : await File(_image!).readAsBytes(),
            firstPageOnly: _firstOnly,
            password: password,
          );
          return ToolOutput([ToolResultFile(name: '${_base(doc)} letterhead.pdf', sourceType: SourceType.edited, bytes: bytes)]);
        },
        body: ListView(
          padding: const EdgeInsets.all(PSpace.margin),
          children: [
            PaperlyCard(
              onTap: () async {
                final picked = await pickDocuments(context, ref);
                if (picked.isNotEmpty) {
                  setState(() {
                    _pdf = picked.first;
                    _image = null;
                  });
                }
              },
              selected: _pdf != null,
              child: Row(
                children: [
                  Icon(Icons.picture_as_pdf_outlined, color: c.brand),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(_pdf?.displayName ?? l.letterheadChoosePdf, style: PType.titleMd, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
            const SizedBox(height: PSpace.sm),
            PaperlyCard(
              onTap: _pickImage,
              selected: _image != null,
              child: Row(
                children: [
                  Icon(Icons.image_outlined, color: c.brand),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(_imageName ?? l.letterheadChooseImage, style: PType.titleMd, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
            const SizedBox(height: PSpace.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.letterheadFirstOnly),
              value: _firstOnly,
              onChanged: (v) => setState(() => _firstOnly = v),
            ),
            ToolInfoCard(Icons.info_outline_rounded, l.letterheadInfo),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// PDF/A

class PdfAScreen extends ConsumerWidget {
  const PdfAScreen({super.key, required this.docId});
  final String docId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ToolDocument(
      docId: docId,
      builder: (context, doc, password) => ToolScaffold(
        toolId: 'pdfa',
        title: l.toolPdfA,
        subtitle: _subtitle(context, doc),
        actionLabel: l.pdfaAction,
        actionIcon: Icons.inventory_2_outlined,
        run: (progress) async {
          final bytes = await archiveCopy(doc.path, password: password, title: _base(doc), onProgress: (d, t) => progress.report(d, t));
          return ToolOutput([ToolResultFile(name: '${_base(doc)} PDF-A.pdf', sourceType: SourceType.converted, bytes: bytes)]);
        },
        body: ListView(padding: const EdgeInsets.all(PSpace.margin), children: [ToolInfoCard(Icons.inventory_2_outlined, l.pdfaInfo)]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Find and replace

class FindReplaceScreen extends ConsumerStatefulWidget {
  const FindReplaceScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<FindReplaceScreen> createState() => _FindReplaceScreenState();
}

class _FindReplaceScreenState extends ConsumerState<FindReplaceScreen> {
  final _find = TextEditingController(), _replace = TextEditingController();
  bool _matchCase = false, _searching = false;
  ({int found, int replaceable, List<int> pages})? _matches;

  @override
  void dispose() {
    _find.dispose();
    _replace.dispose();
    super.dispose();
  }

  Future<void> _search(Document doc, String? password) async {
    if (_find.text.isEmpty) return;
    setState(() => _searching = true);
    try {
      final m = await findMatches(doc.path, _find.text, matchCase: _matchCase, password: password);
      if (mounted) setState(() => _matches = m);
    } catch (e) {
      if (mounted) showPaperlySnack(context, failureMessage(context.l10n, e));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        final m = _matches;
        return ToolScaffold(
          toolId: 'find_replace',
          title: l.toolFindReplace,
          subtitle: _subtitle(context, doc),
          actionLabel: l.replaceAction,
          actionIcon: Icons.find_replace_rounded,
          canRun: m != null && m.replaceable > 0,
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await replaceText(doc.path, _find.text, _replace.text, matchCase: _matchCase, password: password);
            final replaced = m!.replaceable;
            return ToolOutput(
              [ToolResultFile(name: '${_base(doc)} edited.pdf', sourceType: SourceType.edited, bytes: bytes)],
              details: (context, _) => Padding(
                padding: const EdgeInsets.only(top: PSpace.md),
                child: ToolInfoCard(Icons.check_circle_outline_rounded, l.replaceDone(replaced)),
              ),
            );
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              TextField(
                controller: _find,
                decoration: InputDecoration(labelText: l.findLabel, prefixIcon: const Icon(Icons.search_rounded)),
                onChanged: (_) => setState(() => _matches = null),
                onSubmitted: (_) => _search(doc, password),
              ),
              const SizedBox(height: PSpace.sm),
              TextField(
                controller: _replace,
                decoration: InputDecoration(labelText: l.replaceLabel, prefixIcon: const Icon(Icons.edit_outlined)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.matchCase),
                value: _matchCase,
                onChanged: (v) => setState(() {
                  _matchCase = v;
                  _matches = null;
                }),
              ),
              PaperlySecondaryButton(
                label: l.findCountAction,
                icon: Icons.search_rounded,
                onPressed: _searching || _find.text.isEmpty ? null : () => _search(doc, password),
              ),
              if (_searching) const Padding(padding: EdgeInsets.all(PSpace.md), child: LinearProgressIndicator()),
              if (m != null) ...[
                const SizedBox(height: PSpace.md),
                if (m.found == 0)
                  Text(l.findNone, style: PType.bodyMd.copyWith(color: c.textSecondary))
                else ...[
                  ToolInfoCard(Icons.find_in_page_outlined, l.findCount(m.found, m.pages.length)),
                  if (m.replaceable < m.found) ...[
                    const SizedBox(height: PSpace.sm),
                    ToolInfoCard(Icons.info_outline_rounded, l.findSplit(m.found - m.replaceable), color: c.warning),
                  ],
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}
