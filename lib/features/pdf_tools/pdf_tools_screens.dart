import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/image_pdf.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/pdf_ops.dart';
import '../../core/pdf/letterhead_gen.dart';
import '../../core/pdf/pdf_tools.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../files/document_actions.dart' show pickDocuments, shareFiles;
import '../image_to_pdf/image_to_pdf_screen.dart' show pickImagesToWork;
import '../page_organizer/page_grid.dart' show PdfDocLoader;
import '../pdf_editor/editor_workspace.dart' show colorSwatches;
import '../templates/my_designs.dart' show MyDesign, showMyDesignsProOffer;
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import '../tools/workspace_ui.dart' show PinchZoomArea, PreviewFirstLayout;
import '../viewer/password_sheet.dart';

String _base(Document d) => p.basenameWithoutExtension(d.displayName);

/// The files zipped off the UI isolate (Extract Images: a whole document's pictures).
Future<Uint8List> _zipBytes(List<({String name, Uint8List bytes})> files) => Isolate.run(() {
      final archive = Archive();
      for (final f in files) {
        archive.add(ArchiveFile.bytes(f.name, f.bytes));
      }
      return Uint8List.fromList(ZipEncoder().encodeBytes(archive));
    });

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
    return PdfNovaCard(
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

// ---------------------------------------------------------------------------------------------------------------
// Insert pages

enum _InsertKind { blank, pdf, images, scan }

enum _Where { start, before, after, end }

/// Stitch "Insert Pages" (design_reference/v2/insert_pages.png): the document, the source tiles (blank, another
/// PDF with its pages to tick, camera scan, photos), the placement track with its four positions, the integration
/// rule (conform to the document's page size) and Reset / Insert. The original is only read.
class InsertPagesScreen extends ConsumerStatefulWidget {
  const InsertPagesScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<InsertPagesScreen> createState() => _InsertPagesScreenState();
}

class _InsertPagesScreenState extends ConsumerState<InsertPagesScreen> {
  _Where _where = _Where.end;
  int _pageNo = 1; // for before/after
  _InsertKind _kind = _InsertKind.blank;
  int _blankCount = 1;
  BlankStyle _style = BlankStyle.plain;
  Document? _other;
  // A password-protected PDF to insert: asked when it is picked, so its real page count drives the label, the range
  // check and "match page size" (audit 2026-11-21: "Insert 0 pages", size match skipped, range unchecked).
  String? _otherPassword;
  int? _otherPages;
  List<String> _images = const [];
  final _range = TextEditingController();
  bool _conform = false; // inserted pages take the size of the page they follow

  @override
  void dispose() {
    _range.dispose();
    super.dispose();
  }

  int _after(int count) => switch (_where) {
    _Where.start => 0,
    _Where.before => (_pageNo - 1).clamp(0, count),
    _Where.after => _pageNo.clamp(0, count),
    _Where.end => count,
  };

  Widget _track(PdfDocument pdf, int after, int inserted) {
    final l = context.l10n;
    final c = context.pc;
    final count = pdf.pages.length;
    Widget page(int n) => SizedBox(
      width: 56,
      child: Column(
        children: [
          SizedBox(
            height: 72,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: c.border),
                borderRadius: BorderRadius.circular(4),
              ),
              child: PdfPageView(document: pdf, pageNumber: n, maximumDpi: 36),
            ),
          ),
          const SizedBox(height: 2),
          Text(context.l10n.pageShort('$n'), style: PType.labelSm.copyWith(color: c.textSecondary)),
        ],
      ),
    );
    final block = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.pill)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.south_rounded, size: 14, color: Colors.white),
              const SizedBox(width: 4),
              Text(
                inserted > 0 ? '+$inserted' : '+?',
                style: PType.labelMd.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        Container(width: 2, height: 22, color: c.brandStrong),
        Text(
          after == 0 ? l.insertAtStart : l.insertAfterN(after),
          style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PdfNovaHScroll(
          children: [
            if (after > 2)
              Center(
                child: Text('…', style: PType.titleMd.copyWith(color: c.textTertiary)),
              ),
            for (var n = math.max(1, after - 1); n <= after; n++) page(n),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: block),
            for (var n = after + 1; n <= math.min(count, after + 2); n++) page(n),
            if (after + 2 < count)
              Center(
                child: Text('…', style: PType.titleMd.copyWith(color: c.textTertiary)),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(inserted > 0 ? l.insertResult(inserted, count + inserted) : l.insertResultScan, style: PType.bodySm.copyWith(color: c.textSecondary)),
      ],
    );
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
          final after = _after(count);
          final like = pdf.pages[(after - 1).clamp(0, count - 1)]; // the page the new ones follow
          List<int>? pages;
          var rangeOk = true;
          if (_kind == _InsertKind.pdf && _range.text.trim().isNotEmpty) {
            try {
              pages = parsePageSelection(_range.text, _otherPages ?? _other?.pageCount ?? 9999);
            } on FormatException {
              rangeOk = false;
            }
          }
          final inserted = switch (_kind) {
            _InsertKind.blank => _blankCount,
            _InsertKind.pdf => _other == null ? 0 : (pages?.length ?? _otherPages ?? _other!.pageCount ?? 0),
            _InsertKind.images => _images.length,
            _InsertKind.scan => 0,
          };

          Widget caps(String text, {Widget? trailing}) => Row(
            children: [
              Expanded(
                child: Text(text.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
              ),
              ?trailing,
            ],
          );

          Widget card(List<Widget> children) => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          );

          Widget source(_InsertKind k, IconData icon, String title, String sub) {
            final on = _kind == k;
            return Semantics(
              button: true,
              selected: on,
              child: Material(
                color: on ? c.brandStrong : c.card,
                borderRadius: BorderRadius.circular(PRadius.card),
                elevation: on ? 1 : .5,
                child: InkWell(
                  borderRadius: BorderRadius.circular(PRadius.card),
                  onTap: () => setState(() => _kind = k),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(color: on ? Colors.white.withValues(alpha: .18) : c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
                          child: Icon(icon, size: 20, color: on ? Colors.white : c.brandInk),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.titleSm.copyWith(color: on ? Colors.white : c.textPrimary),
                              ),
                              Text(
                                sub,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.labelSm.copyWith(color: on ? Colors.white.withValues(alpha: .85) : c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          Widget place(_Where w, String title, String trailing, {bool stepper = false}) {
            final on = _where == w;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Semantics(
                button: true,
                selected: on,
                child: Material(
                  color: on ? c.brandTint.withValues(alpha: .6) : c.surfaceContainer.withValues(alpha: .5),
                  borderRadius: BorderRadius.circular(PRadius.sm),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(PRadius.sm),
                    onTap: () => setState(() => _where = w),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Row(
                        children: [
                          Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 18, color: on ? c.brandInk : c.textSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              title,
                              style: PType.labelMd.copyWith(color: on ? c.brandInk : c.textPrimary, fontWeight: on ? FontWeight.w600 : FontWeight.w500),
                            ),
                          ),
                          if (stepper)
                            Container(
                              decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: l.editPrevPage,
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.remove_rounded, size: 16),
                                    onPressed: _pageNo > 1
                                        ? () => setState(() {
                                            _where = w;
                                            _pageNo--;
                                          })
                                        : null,
                                  ),
                                  Text(
                                    '${_pageNo.clamp(1, count)}',
                                    style: PType.labelMd.copyWith(color: c.brandInk, fontWeight: FontWeight.w700),
                                  ),
                                  IconButton(
                                    tooltip: l.editNextPage,
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.add_rounded, size: 16),
                                    onPressed: _pageNo < count
                                        ? () => setState(() {
                                            _where = w;
                                            _pageNo++;
                                          })
                                        : null,
                                  ),
                                ],
                              ),
                            )
                          else
                            Text(
                              trailing,
                              style: PType.labelSm.copyWith(color: on ? c.brandInk : c.textSecondary, fontWeight: FontWeight.w600),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          final picked = pages?.toSet();
          final Widget detail = switch (_kind) {
            _InsertKind.blank => card([
              Row(
                children: [
                  Expanded(
                    child: Text(l.insertBlankCount(_blankCount), style: PType.titleSm.copyWith(color: c.textPrimary)),
                  ),
                  PdfNovaIconButton(icon: Icons.remove_rounded, tooltip: '−', onPressed: _blankCount > 1 ? () => setState(() => _blankCount--) : null),
                  PdfNovaIconButton(icon: Icons.add_rounded, tooltip: '+', onPressed: _blankCount < 50 ? () => setState(() => _blankCount++) : null),
                ],
              ),
              const SizedBox(height: 8),
              StitchSegmented<BlankStyle>(
                value: _style,
                onChanged: (v) => setState(() => _style = v),
                segments: [
                  (value: BlankStyle.plain, label: l.insertPlain, icon: Icons.crop_portrait_rounded),
                  (value: BlankStyle.lined, label: l.insertLined, icon: Icons.format_align_justify_rounded),
                  (value: BlankStyle.grid, label: l.insertGrid, icon: Icons.grid_4x4_rounded),
                ],
              ),
            ]),
            _InsertKind.pdf => card([
              Row(
                children: [
                  Icon(Icons.snippet_folder_outlined, size: 20, color: c.brandInk),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _other?.displayName ?? l.insertChoosePdf,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.titleSm.copyWith(color: c.textPrimary),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final got = await pickDocuments(context, ref);
                      if (got.isEmpty || !context.mounted) return;
                      String? pw;
                      int? pages;
                      if (got.first.encrypted) {
                        pw = await askPdfPassword(context, got.first.path);
                        if (pw == null) return;
                        try {
                          final d = await PdfDocument.openFile(got.first.path, passwordProvider: passwordOnce(pw), firstAttemptByEmptyPassword: pw.isEmpty);
                          pages = d.pages.length;
                          await d.dispose();
                        } catch (_) {
                          pages = null; // the run reports what is wrong with the file
                        }
                      }
                      if (!context.mounted) return;
                      setState(() {
                        _other = got.first;
                        _otherPassword = pw;
                        _otherPages = pages;
                        _range.clear();
                      });
                    },
                    child: Text(_other == null ? l.insertChoose : l.insertChange),
                  ),
                ],
              ),
              if (_other case final o?) ...[
                Row(
                  children: [
                    Expanded(
                      child: PdfNovaRollingText(l.insertSelectedOf(inserted, o.pageCount ?? inserted), value: inserted, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ),
                    TextButton(onPressed: () => setState(_range.clear), child: Text(l.selectAll)),
                  ],
                ),
                // Thumbnails to tick (not for password-protected files: their password is asked when inserting).
                if (!o.encrypted)
                  SizedBox(
                    height: 132,
                    child: PdfDocLoader(
                      path: o.path,
                      builder: (context, other) => PdfNovaScrollCue(
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (var n = 1; n <= other.pages.length; n++)
                              () {
                                final on = picked == null || picked.contains(n);
                                void toggle() {
                                  final sel = picked == null ? {for (var i = 1; i <= other.pages.length; i++) i} : {...picked};
                                  on ? sel.remove(n) : sel.add(n);
                                  if (sel.isEmpty) return; // at least one page
                                  _range.text = sel.length == other.pages.length ? '' : formatPageList(sel.toList()..sort());
                                  setState(() {});
                                }

                                return Padding(
                                  padding: const EdgeInsetsDirectional.only(end: 8),
                                  child: Semantics(
                                    button: true,
                                    selected: on,
                                    label: l.commonPageN(n),
                                    onTap: toggle,
                                    excludeSemantics: true,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(PRadius.sm),
                                      onTap: toggle,
                                      child: SizedBox(
                                        width: 84,
                                        child: Column(
                                          children: [
                                            Expanded(
                                              child: Stack(
                                                fit: StackFit.expand,
                                                children: [
                                                  DecoratedBox(
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius: BorderRadius.circular(PRadius.sm),
                                                      border: Border.all(color: on ? c.brandStrong : c.border, width: on ? 2 : 1),
                                                    ),
                                                    child: Padding(
                                                      padding: const EdgeInsets.all(2),
                                                      child: PdfPageView(document: other, pageNumber: n, maximumDpi: 40),
                                                    ),
                                                  ),
                                                  Positioned(
                                                    top: 4,
                                                    right: 4,
                                                    child: Container(
                                                      width: 20,
                                                      height: 20,
                                                      decoration: BoxDecoration(
                                                        color: on ? c.brandStrong : c.card,
                                                        shape: BoxShape.circle,
                                                        border: Border.all(color: on ? c.brandStrong : c.outlineVariant),
                                                      ),
                                                      child: Icon(on ? Icons.check_rounded : Icons.add_rounded, size: 14, color: on ? Colors.white : c.outline),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(context.l10n.pageShort('$n'), style: PType.labelSm.copyWith(color: on ? c.textPrimary : c.textSecondary)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }(),
                          ],
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: _range,
                  keyboardType: TextInputType.visiblePassword,
                  decoration: InputDecoration(labelText: l.insertWhichPages, hintText: '1-3, 5', errorText: rangeOk ? null : l.rangeSyntax, isDense: true),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ]),
            _InsertKind.images => card([
              Row(
                children: [
                  Icon(Icons.photo_library_outlined, size: 20, color: c.brandInk),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_images.isEmpty ? l.insertChooseImages : l.insertImagesChosen(_images.length), style: PType.titleSm.copyWith(color: c.textPrimary)),
                        Text(l.insertImagesSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final got = await pickImagesToWork(context, ref);
                      if (got.isNotEmpty) setState(() => _images = got);
                    },
                    child: Text(_images.isEmpty ? l.insertChoose : l.insertChange),
                  ),
                ],
              ),
              if (_images.isNotEmpty) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 72,
                  child: PdfNovaScrollCue(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final path in _images)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(PRadius.sm),
                              child: Image.file(File(path), width: 56, height: 72, fit: BoxFit.cover, cacheWidth: 160),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ]),
            _InsertKind.scan => ToolInfoCard(Icons.document_scanner_outlined, l.insertScanInfo),
          };

          return ToolScaffold(
            toolId: 'insert_pages',
            unsavedChanges: _kind != _InsertKind.blank || _blankCount != 1 || _where != _Where.end || _style != BlankStyle.plain || _other != null || _images.isNotEmpty,
            title: l.toolInsertPages,
            actionLabel: _kind == _InsertKind.scan ? l.insertScanAction : l.insertActionN(inserted),
            actionIcon: _kind == _InsertKind.scan ? Icons.document_scanner_outlined : Icons.post_add_rounded,
            canRun: switch (_kind) {
              _InsertKind.blank => true,
              _InsertKind.pdf => _other != null && rangeOk,
              _InsertKind.images => _images.isNotEmpty,
              _InsertKind.scan => true,
            },
            secondaryAction: (
              label: l.recolorReset,
              icon: Icons.restart_alt_rounded,
              onPressed: () => setState(() {
                _where = _Where.end;
                _pageNo = 1;
                _kind = _InsertKind.blank;
                _blankCount = 1;
                _style = BlankStyle.plain;
                _other = null;
                _images = const [];
                _range.clear();
                _conform = false;
              }),
            ),
            // Scanner in insert mode: its export puts the new pages at this position (ScanExportScreen).
            onAction: _kind == _InsertKind.scan ? () async => context.pushReplacement(Uri(path: '/scanner', queryParameters: {'insertInto': doc.id, 'at': '$after'}).toString()) : null,
            run: (progress) async {
              progress.indeterminate(null);
              String? otherPassword = _otherPassword;
              if (_kind == _InsertKind.pdf && _other!.encrypted && otherPassword == null) {
                if (!context.mounted) throw const PdfNovaFailure(FailureKind.cancelled);
                otherPassword = await askPdfPassword(context, _other!.path);
                if (otherPassword == null) throw const PdfNovaFailure(FailureKind.cancelled);
              }
              File? tmp, conformed;
              try {
                final InsertItem item;
                switch (_kind) {
                  case _InsertKind.blank:
                    item = InsertBlank(_blankCount, style: _style);
                  case _InsertKind.pdf:
                    item = InsertPdf(_other!.path, password: otherPassword, pages: pages);
                  case _InsertKind.images:
                    final bytes = await imagesToPdf([for (final p in _images) ImageInput(p)], const ImagePdfOptions(), onProgress: (d, t) => progress.report(d, t));
                    tmp = File(p.join((await ref.read(documentRepositoryProvider).workDir()).path, 'insert_${DateTime.now().microsecondsSinceEpoch}.pdf'));
                    await tmp.writeAsBytes(bytes);
                    item = InsertPdf(tmp.path);
                  case _InsertKind.scan:
                    throw const PdfNovaFailure(FailureKind.cancelled);
                }
                var bytes = await insertPages(doc.path, after, [item], password: password);
                if (_conform && _kind != _InsertKind.blank && inserted > 0) {
                  // Integration rule: the new pages are scaled (proportions kept) onto the size of the page they follow.
                  conformed = File(p.join((await ref.read(documentRepositoryProvider).workDir()).path, 'conform_${DateTime.now().microsecondsSinceEpoch}.pdf'));
                  await conformed.writeAsBytes(bytes);
                  bytes = await resizePages(conformed.path, null, custom: (like.width, like.height), pages: {for (var i = after; i < after + inserted; i++) i});
                }
                return ToolOutput([ToolResultFile(name: '${_base(doc)} edited.pdf', sourceType: SourceType.edited, bytes: bytes)]);
              } finally {
                for (final f in [tmp, conformed]) {
                  try {
                    await f?.delete();
                  } on FileSystemException {
                    // temp file; purged later
                  }
                }
              }
            },
            body: ListView(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
              children: [
                card([
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Icon(Icons.picture_as_pdf_outlined, size: 20, color: c.brandInk),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.titleSm.copyWith(color: c.textPrimary),
                            ),
                            Text(
                              '${l.commonPages(count)} • ${formatBytes(doc.sizeBytes)} • ${(like.width / _mmPt).round()} × ${(like.height / _mmPt).round()} mm',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.bodySm.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0xFF85F8C4).withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.pill)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.verified_outlined, size: 14, color: Color(0xFF002114)),
                            const SizedBox(width: 2),
                            Text(
                              l.aiReady,
                              style: PType.labelSm.copyWith(color: const Color(0xFF002114), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.lock_reset_rounded, size: 14, color: c.tertiary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(l.originalsUntouched, style: PType.labelSm.copyWith(color: c.textSecondary)),
                      ),
                    ],
                  ),
                ]),
                const SizedBox(height: 16),
                caps(l.insertWhat),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 3.3 / MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6),
                  children: [
                    source(_InsertKind.blank, Icons.note_add_outlined, l.insertBlankPage, l.insertBlankSub),
                    source(_InsertKind.pdf, Icons.layers_outlined, l.insertFromPdfTitle, l.insertFromPdfSub),
                    source(_InsertKind.scan, Icons.document_scanner_outlined, l.insertCameraScan, l.insertCameraScanSub),
                    source(_InsertKind.images, Icons.photo_library_outlined, l.insertGallery, 'JPG, PNG, WEBP'),
                  ],
                ),
                const SizedBox(height: 12),
                detail,
                const SizedBox(height: 16),
                card([
                  caps(
                    l.insertTrack,
                    trailing: Text(after == 0 ? l.insertAtStart : l.commonPageOf(after, count), style: PType.labelSm.copyWith(color: c.textSecondary)),
                  ),
                  const SizedBox(height: 10),
                  _track(pdf, after, inserted),
                  const SizedBox(height: 10),
                  place(_Where.start, l.insertAtStart, l.insertIndex(1)),
                  place(_Where.after, l.insertAfter, '', stepper: true),
                  place(_Where.end, l.insertAtEnd, l.insertAfterN(count)),
                  place(_Where.before, l.insertBefore, '', stepper: true),
                ]),
                const SizedBox(height: 12),
                card([
                  caps(l.insertRules),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.insertConform, style: PType.titleSm.copyWith(color: _kind == _InsertKind.blank ? c.textTertiary : c.textPrimary)),
                            Text(_kind == _InsertKind.blank ? l.insertConformBlank : l.insertConformSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      StitchToggle(value: _conform || _kind == _InsertKind.blank, onChanged: _kind == _InsertKind.blank ? (_) {} : (v) => setState(() => _conform = v), semanticLabel: l.insertConform),
                    ],
                  ),
                ]),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Remove blank pages

/// Stitch "Remove Blank Pages" (design_reference/v2/remove_blank.png): what was found with a one-tap select, the
/// detection sensitivity (three levels + a noise tolerance), the candidate pages as cards (kept or marked, ink
/// share, inspect), the impact and the data-safety options. Nothing is deleted until the user applies; the
/// removed pages can also be saved apart.
class RemoveBlankPagesScreen extends ConsumerStatefulWidget {
  const RemoveBlankPagesScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<RemoveBlankPagesScreen> createState() => _RemoveBlankPagesScreenState();
}

class _RemoveBlankPagesScreenState extends ConsumerState<RemoveBlankPagesScreen> {
  List<PageInk>? _stats;
  BlankSensitivity _sens = BlankSensitivity.smart;
  double _tolerance = 15; // noise / bleed tolerance in % (15 = the level's own threshold)
  final _remove = <int>{};
  (int, int)? _progress;
  PdfDocument? _pdf;
  bool _saveRemoved = false;
  bool _showAll = false; // every page, not only the candidates

  /// The ink threshold in force: the level's own at 15 % tolerance, none at 0 %, up to 2.7 × at 40 %.
  double get _maxInk => _sens.maxInk * _tolerance / 15;

  bool _isBlank(PageInk p) => p.ink <= _maxInk && p.textChars <= _sens.maxText;

  List<PageInk> get _candidates => [
    for (final st in _stats ?? const <PageInk>[])
      if (_isBlank(st)) st,
  ];

  void _reselect() => _remove
    ..clear()
    ..addAll(_candidates.map((st) => st.page));

  Future<void> _scan(Document doc, String? password) async {
    _pdf ??= await openForProcessing(doc.path, password: password);
    final stats = await pageInkStats(doc.path, password: password, onProgress: (d, t) {
      // Screen left: abort the page loop (pageInkStats disposes its document in `finally`); the caller ignores it.
      if (!mounted) throw StateError('Remove Blank Pages scan cancelled');
      setState(() => _progress = (d, t));
    });
    if (mounted) {
      setState(() {
        _stats = stats;
        _reselect();
      });
    }
  }

  @override
  void dispose() {
    _pdf?.dispose();
    super.dispose();
  }

  Future<void> _inspect(PageInk st, int count) => showPdfNovaSheet<void>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.find_in_page_outlined,
      title: context.l10n.commonPageOf(st.page + 1, count),
      message: '${context.l10n.blankInk((st.ink * 100).toStringAsFixed(2))} • ${context.l10n.blankChars(st.textChars)}',
      child: _pdf == null
          ? null
          : ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .55),
              child: AspectRatio(
                aspectRatio: _pdf!.pages[st.page].width / _pdf!.pages[st.page].height,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: ctx.pc.border),
                  ),
                  child: PdfPageView(document: _pdf!, pageNumber: st.page + 1, maximumDpi: 150),
                ),
              ),
            ),
    ),
  );

  Widget _pageCard(PageInk st, int count) {
    final l = context.l10n;
    final c = context.pc;
    final removing = _remove.contains(st.page);
    final blank = _isBlank(st);
    return Semantics(
      button: true,
      selected: removing,
      label: '${l.commonPageOf(st.page + 1, count)}, ${removing ? l.blankMarkedRemove : l.blankKeep}',
      excludeSemantics: true,
      onTap: () => setState(() => removing ? _remove.remove(st.page) : _remove.add(st.page)),
      child: Material(
        color: removing ? c.errorTint.withValues(alpha: .5) : c.card,
        borderRadius: BorderRadius.circular(PRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.card),
          onTap: () => setState(() => removing ? _remove.remove(st.page) : _remove.add(st.page)),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PRadius.card),
              border: Border.all(color: removing ? c.error.withValues(alpha: .5) : c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.commonPageN(st.page + 1),
                        style: PType.labelMd.copyWith(color: removing ? c.error : c.textPrimary, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Icon(removing ? Icons.check_box_rounded : Icons.check_circle_outline_rounded, size: 20, color: removing ? c.error : c.tertiary),
                  ],
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(PRadius.sm),
                      border: Border.all(color: c.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (_pdf != null) PdfPageView(document: _pdf!, pageNumber: st.page + 1, maximumDpi: 48),
                        if (removing)
                          Container(
                            color: Colors.white.withValues(alpha: .82),
                            alignment: Alignment.center,
                            padding: const EdgeInsets.all(6),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(color: c.errorTint, shape: BoxShape.circle),
                                  child: Icon(Icons.delete_sweep_outlined, size: 22, color: c.error),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  l.blankMarked,
                                  textAlign: TextAlign.center,
                                  style: PType.labelSm.copyWith(color: c.error, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        if (blank)
                          Positioned(
                            right: 4,
                            bottom: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                              decoration: BoxDecoration(color: c.warningTint, borderRadius: BorderRadius.circular(4)),
                              child: Text(
                                l.blankTag,
                                style: PType.labelSm.copyWith(color: c.warningOn, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.blankInk((st.ink * 100).toStringAsFixed(2)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PType.labelSm.copyWith(color: removing ? c.error : c.textSecondary),
                      ),
                    ),
                    InkWell(
                      onTap: () => _inspect(st, count),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        child: Text(
                          l.blankInspect,
                          style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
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
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        if (_stats == null && _progress == null) {
          _progress = (0, doc.pageCount ?? 1);
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _scan(doc, password).catchError((Object e) {
              if (mounted) showPdfNovaSnack(this.context, failureMessage(l, e));
            }),
          );
        }
        final count = _stats?.length ?? doc.pageCount ?? 0;
        final candidates = _candidates;
        final shown = _showAll ? (_stats ?? const <PageInk>[]) : candidates;
        final allMarked = candidates.isNotEmpty && candidates.every((st) => _remove.contains(st.page));

        Widget card(List<Widget> children) => Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        );

        Widget level(BlankSensitivity s, String title, String sub, {String? badge}) {
          final on = _sens == s;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              button: true,
              selected: on,
              child: Material(
                color: on ? c.brandTint.withValues(alpha: .6) : c.surfaceContainer.withValues(alpha: .5),
                borderRadius: BorderRadius.circular(PRadius.sm),
                child: InkWell(
                  borderRadius: BorderRadius.circular(PRadius.sm),
                  onTap: () => setState(() {
                    _sens = s;
                    _reselect();
                  }),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 18, color: on ? c.brandInk : c.textSecondary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(title, style: PType.titleSm.copyWith(color: on ? c.brandInk : c.textPrimary)),
                                  if (badge != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                      decoration: BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.pill)),
                                      child: Text(
                                        badge.toUpperCase(),
                                        style: PType.labelSm.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                ],
                              ),
                              Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '< ${(s.maxInk * _tolerance / 15 * 100).toStringAsFixed(2)}%',
                          style: PType.labelSm.copyWith(color: on ? c.brandInk : c.textSecondary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        Widget option(IconData icon, String title, String sub, bool value, ValueChanged<bool>? onChanged) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(icon, size: 18, color: c.textSecondary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                    ),
                    Text(sub, style: PType.labelSm.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              Checkbox(
                value: value,
                onChanged: onChanged == null ? null : (v) => onChanged(v ?? false),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                activeColor: c.brandStrong,
              ),
            ],
          ),
        );

        Widget stat(String label, String value, String sub) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm)),
            child: Column(
              children: [
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: PType.labelSm.copyWith(color: c.textSecondary),
                ),
                Text(
                  value,
                  textAlign: TextAlign.center,
                  style: PType.titleSm.copyWith(color: c.textPrimary),
                ),
                Text(
                  sub,
                  textAlign: TextAlign.center,
                  style: PType.labelSm.copyWith(color: c.tertiary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        );

        return ToolScaffold(
          toolId: 'remove_blank',
          title: l.toolRemoveBlank,
          actionLabel: l.blankAction(_remove.length),
          actionIcon: Icons.auto_delete_outlined,
          canRun: _remove.isNotEmpty && _remove.length < count,
          secondaryAction: (label: MaterialLocalizations.of(context).cancelButtonLabel, icon: Icons.close_rounded, onPressed: () => Navigator.of(context).maybePop()),
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await reorganizePdf(doc.path, [
              for (var i = 0; i < count; i++)
                if (!_remove.contains(i)) PageSpec(i + 1),
            ], password: password);
            final removed = _saveRemoved ? await reorganizePdf(doc.path, [for (final i in _remove.toList()..sort()) PageSpec(i + 1)], password: password) : null;
            return ToolOutput([
              ToolResultFile(name: '${_base(doc)} edited.pdf', sourceType: SourceType.edited, bytes: bytes),
              if (removed != null) ToolResultFile(name: '${_base(doc)} removed pages.pdf', sourceType: SourceType.split, bytes: removed),
            ]);
          },
          body: ListView(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
            children: [
              card([
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.card)),
                      child: Icon(Icons.description_outlined, size: 26, color: c.brandInk),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.titleSm.copyWith(color: c.textPrimary),
                          ),
                          Text('${l.commonPages(count)} • ${formatBytes(doc.sizeBytes)}', style: PType.bodySm.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (_stats == null) ...[
                  Text(l.blankScanning, style: PType.labelMd.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(value: _progress == null || _progress!.$2 == 0 ? null : _progress!.$1 / _progress!.$2),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(color: candidates.isEmpty ? c.successTint : c.warningTint.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
                    child: Row(
                      children: [
                        Icon(candidates.isEmpty ? Icons.check_circle_outline_rounded : Icons.warning_amber_rounded, size: 20, color: candidates.isEmpty ? c.successOn : c.warningOn),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            candidates.isEmpty ? l.blankNone : l.blankFoundShort(candidates.length),
                            style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (candidates.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    PdfNovaPrimaryButton(
                      label: allMarked ? l.blankKeepAll : l.blankSelectAll(candidates.length),
                      icon: Icons.select_all_rounded,
                      onPressed: () => setState(() => allMarked ? _remove.removeAll(candidates.map((st) => st.page)) : _remove.addAll(candidates.map((st) => st.page))),
                    ),
                  ],
                ],
              ]),
              if (_stats != null) ...[
                const SizedBox(height: 12),
                card([
                  Row(
                    children: [
                      Icon(Icons.auto_awesome_outlined, size: 20, color: c.brandInk),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(l.blankSensitivity, style: PType.titleSm.copyWith(color: c.textPrimary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  level(BlankSensitivity.strict, l.blankStrict, l.blankStrictSub),
                  level(BlankSensitivity.smart, l.blankSmart, l.blankSmartSub, badge: l.protectRecommended),
                  level(BlankSensitivity.aggressive, l.blankAggressive, l.blankAggressiveSub),
                  Row(
                    children: [
                      Icon(Icons.filter_alt_outlined, size: 18, color: c.textSecondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l.blankTolerance,
                          style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        '${_tolerance.round()}%',
                        style: PType.labelMd.copyWith(color: c.brandInk, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 6,
                      activeTrackColor: c.brandStrong,
                      inactiveTrackColor: c.surfaceContainer,
                      thumbColor: c.brandStrong,
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
                    ),
                    child: Slider(
                      value: _tolerance,
                      max: 40,
                      divisions: 40,
                      onChanged: (v) => setState(() {
                        _tolerance = v;
                        _reselect();
                      }),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(l.blankTolMin, style: PType.labelSm.copyWith(color: c.textSecondary)),
                      ),
                      Text(l.blankTolMid, style: PType.labelSm.copyWith(color: c.textSecondary)),
                      Expanded(
                        child: Text(
                          l.blankTolMax,
                          textAlign: TextAlign.end,
                          style: PType.labelSm.copyWith(color: c.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ]),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Flexible(
                      child: Text(l.blankCandidates, style: PType.titleSm.copyWith(color: c.textPrimary)),
                    ),
                    const SizedBox(width: 8),
                    StitchBadge(l.blankShowing(shown.length, count), tone: StitchBadgeTone.neutral, pill: true),
                    const Spacer(),
                    TextButton.icon(onPressed: () => setState(() => _showAll = !_showAll), icon: const Icon(Icons.tune_rounded, size: 16), label: Text(_showAll ? l.blankOnlyBlank : l.blankAllPages)),
                  ],
                ),
                if (shown.isEmpty)
                  PdfNovaNoteCard(title: l.blankNone, icon: Icons.check_circle_outline_rounded, tone: TagTone.success)
                else ...[
                  Text(l.blankReviewHint, style: PType.bodySm.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 8),
                  LayoutBuilder(
                    builder: (context, box) => GridView.count(
                      crossAxisCount: box.maxWidth >= 560 ? 4 : 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: .78 / MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
                      children: [for (final st in shown) _pageCard(st, count)],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.savings_outlined, color: c.tertiary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(l.blankImpact, style: PType.titleSm.copyWith(color: c.textPrimary)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          stat(l.blankPagesCut, l.blankCutOf(_remove.length, count), count == 0 ? '' : '−${(_remove.length * 100 / count).round()}%'),
                          const SizedBox(width: 8),
                          stat(l.blankCleanTotal, l.commonPages(count - _remove.length), ''),
                          const SizedBox(width: 8),
                          stat(l.blankThreshold, '< ${(_maxInk * 100).toStringAsFixed(2)}%', l.blankInkWord),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                card([
                  Row(
                    children: [
                      Icon(Icons.shield_outlined, size: 20, color: c.brandInk),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(l.blankSafety, style: PType.titleSm.copyWith(color: c.textPrimary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  option(Icons.copy_all_outlined, l.blankSaveCopy, l.originalsUntouched, true, null),
                  option(Icons.inventory_2_outlined, l.blankSaveRemoved, l.blankSaveRemovedSub, _saveRemoved, (v) => setState(() => _saveRemoved = v)),
                ]),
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

/// Stitch "Grayscale & B&W" (design_reference/v2/grayscale.png): the document, a split proof preview (original |
/// converted, drag the divider, zoom), estimated size / colour / ink coverage, five conversion modes (grayscale,
/// B&W, colour-blind, halftone, auto document), fine-tuning (threshold, show-through removal, contrast,
/// brightness, stamps, invert) and the pages to convert. Text stays searchable; the original is untouched.
class RecolorScreen extends ConsumerStatefulWidget {
  const RecolorScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<RecolorScreen> createState() => _RecolorScreenState();
}

enum _RecolorScope { all, current, range }

class _RecolorScreenState extends ConsumerState<RecolorScreen> {
  RecolorSpec _spec = defaultRecolor;
  int _page = 0;
  ({Uint8List jpeg, double ink})? _preview;
  int _previewRun = 0;
  double _split = .5; // compare divider (0 = all converted, 1 = all original)
  double _zoom = 1;
  _RecolorScope _scope = _RecolorScope.all;
  final _range = TextEditingController();
  bool _chosen = false; // a mode / setting was tapped: Apply slides in (owner, round 9 #6 / #34)

  @override
  void dispose() {
    _range.dispose();
    super.dispose();
  }

  Future<void> _refresh(Document doc, String? password) async {
    final run = ++_previewRun;
    try {
      final r = await recolorPreview(doc.path, _page, _spec, password: password);
      if (mounted && run == _previewRun) setState(() => _preview = r);
    } catch (_) {
      // the preview is optional; converting reports real errors
    }
  }

  void _update(Document doc, String? password, RecolorSpec spec) {
    setState(() {
      _spec = spec;
      _chosen = true;
    });
    _refresh(doc, password);
  }

  String _modeName(AppLocalizations l, RecolorMode m) => switch (m) {
    RecolorMode.gray => l.recolorGray,
    RecolorMode.bw => l.recolorBw,
    RecolorMode.auto => l.recolorAuto,
    RecolorMode.colorBlind => l.recolorColorBlind,
    RecolorMode.dither => l.recolorDither,
  };

  Set<int>? _pages(int count) => switch (_scope) {
    _RecolorScope.all => null,
    _RecolorScope.current => {_page},
    _RecolorScope.range => () {
      try {
        return {for (final n in parsePageSelection(_range.text, count)) n - 1};
      } on FormatException {
        return <int>{};
      }
    }(),
  };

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
          if (_preview == null && _previewRun == 0) WidgetsBinding.instance.addPostFrameCallback((_) => _refresh(doc, password));
          final s = _spec;
          final count = pdf.pages.length;
          final page = pdf.pages[_page.clamp(0, count - 1)];
          final pages = _pages(count);
          final converting = pages?.length ?? count;
          final rangeError = _scope == _RecolorScope.range && _range.text.trim().isNotEmpty && (pages?.isEmpty ?? false);
          // Estimate: the 60 dpi preview JPEG scaled to 200 dpi (pixels × 11; JPEG grows ≈ half as fast).
          final est = _preview == null ? null : _preview!.jpeg.length * 11.1 * .5 * converting + (count - converting) * doc.sizeBytes / count;
          final saved = est == null || doc.sizeBytes == 0 ? null : ((1 - est / doc.sizeBytes) * 100).round();
          final crisp = s.mode == RecolorMode.bw || s.mode == RecolorMode.dither;

          Widget card(List<Widget> children, {EdgeInsets padding = const EdgeInsets.all(12)}) => Container(
            padding: padding,
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          );

          Widget slider(String name, String value, double v, double min, double max, RecolorSpec Function(double) make, {String? low, String? high, String? note}) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    value,
                    style: PType.labelMd.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 6,
                  activeTrackColor: c.brandStrong,
                  inactiveTrackColor: c.surfaceContainer,
                  thumbColor: c.brandStrong,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
                ),
                child: Slider(
                  value: v.clamp(min, max),
                  min: min,
                  max: max,
                  onChanged: (x) => setState(() {
                    _spec = make(x);
                    _chosen = true;
                  }),
                  onChangeEnd: (_) => _refresh(doc, password),
                ),
              ),
              if (low != null)
                Row(
                  children: [
                    Expanded(
                      child: Text(low, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ),
                    Text(high!, style: PType.labelSm.copyWith(color: c.textSecondary)),
                  ],
                ),
              if (note != null) Text(note, style: PType.labelSm.copyWith(color: c.textSecondary)),
              const SizedBox(height: 8),
            ],
          );

          Widget check(String title, String sub, bool v, ValueChanged<bool> f) => InkWell(
            onTap: () => f(!v),
            borderRadius: BorderRadius.circular(PRadius.sm),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                        ),
                        Text(sub, style: PType.labelSm.copyWith(color: c.textSecondary)),
                      ],
                    ),
                  ),
                  StitchToggle(value: v, onChanged: f, semanticLabel: title),
                ],
              ),
            ),
          );

          // A third of a small phone: a long word shrinks a little instead of breaking (round 8 #70).
          Widget stat(String caps, String value, String sub, {Color? subColor}) => Expanded(
            child: Column(
              children: [
                PdfNovaFitText(
                  caps.toUpperCase(),
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: PType.labelSm.copyWith(color: c.textSecondary, letterSpacing: .4),
                ),
                const SizedBox(height: 4),
                PdfNovaFitText(
                  value,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: PType.titleMd.copyWith(color: c.brandInk),
                ),
                PdfNovaFitText(
                  sub,
                  maxLines: 3,
                  textAlign: TextAlign.center,
                  style: PType.labelSm.copyWith(color: subColor ?? c.textSecondary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );

          final preview = Center(
            child: AspectRatio(
              aspectRatio: page.width / page.height,
              child: LayoutBuilder(
                builder: (context, box) {
                  final w = box.maxWidth;
                  final original = Transform.scale(
                    scale: _zoom,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(color: Colors.white),
                      child: PdfPageView(document: pdf, pageNumber: _page + 1, maximumDpi: 72),
                    ),
                  );
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(PRadius.sm),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        original,
                        if (_preview != null)
                          ClipRect(
                            clipper: _RightOf(_split),
                            child: Transform.scale(
                              scale: _zoom,
                              child: Image.memory(_preview!.jpeg, fit: BoxFit.fill, gaplessPlayback: true),
                            ),
                          ),
                        Positioned(left: 6, top: 6, child: _tag(l.recolorOriginal)),
                        Positioned(right: 6, top: 6, child: _tag(_modeName(l, s.mode))),
                        Positioned(
                          left: w * _split - 1,
                          top: 0,
                          bottom: 0,
                          width: 2,
                          child: ColoredBox(color: c.brandStrong),
                        ),
                        Positioned(
                          left: w * _split - 16,
                          top: 0,
                          bottom: 0,
                          width: 32,
                          child: Semantics(
                            slider: true,
                            label: l.recolorCompare,
                            value: '${(_split * 100).round()}%',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onHorizontalDragUpdate: (d) => setState(() => _split = (_split + d.delta.dx / w).clamp(0.0, 1.0)),
                              child: Center(
                                child: Container(
                                  width: 22,
                                  height: 34,
                                  decoration: BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.pill)),
                                  child: const Icon(Icons.code_rounded, size: 16, color: Colors.white),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );

          return ToolScaffold(
            toolId: 'grayscale',
            title: l.toolGrayscale,
            actionLabel: l.recolorApply(converting),
            actionIcon: Icons.check_rounded,
            canRun: !rangeError && converting > 0,
            // Opening, turning pages, zooming or dragging the compare divider is not a choice (round 9 #6).
            dirty: _chosen,
            secondaryAction: (label: MaterialLocalizations.of(context).cancelButtonLabel, icon: Icons.close_rounded, onPressed: () => Navigator.of(context).maybePop()),
            run: (progress) async {
              final work = await ref.read(documentRepositoryProvider).workDir();
              final bytes = await recolorPdf(doc.path, spec: s, pages: pages, workDir: work, password: password, onProgress: (d, t) => progress.report(d, t));
              final tag = switch (s.mode) {
                RecolorMode.gray => 'gray',
                RecolorMode.bw => 'B&W',
                RecolorMode.auto => 'clean',
                RecolorMode.colorBlind => 'gray CB',
                RecolorMode.dither => 'halftone',
              };
              return ToolOutput([ToolResultFile(name: '${_base(doc)} $tag.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            // Live proof first, navigator floating under the page, settings below (owner, round 8 #48 / #3).
            focusable: true,
            body: PreviewFirstLayout(
              page: _page,
              count: count,
              onPage: (v) {
                setState(() => _page = v);
                _refresh(doc, password);
              },
              preview: preview,
              settings: [
                // The zoom controls (48 dp targets, #69) move under the title when both don't fit (#70).
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runSpacing: 4,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.preview_outlined, size: 18, color: c.brandInk),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(l.recolorProof, style: PType.titleSm.copyWith(color: c.textPrimary)),
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: l.woZoomOut,
                            icon: const Icon(Icons.remove_rounded, size: 16),
                            onPressed: _zoom > 1 ? () => setState(() => _zoom = math.max(1, _zoom - .5)) : null,
                          ),
                          Text('${(_zoom * 100).round()}%', style: PType.labelSm.copyWith(color: c.textPrimary)),
                          IconButton(
                            tooltip: l.woZoomIn,
                            icon: const Icon(Icons.add_rounded, size: 16),
                            onPressed: _zoom < 3 ? () => setState(() => _zoom = math.min(3, _zoom + .5)) : null,
                          ),
                          TextButton(onPressed: () => setState(() => _zoom = 1), child: Text(l.recolorFit)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                card([
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Icon(Icons.picture_as_pdf_outlined, color: c.brandInk),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    doc.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: PType.titleSm.copyWith(color: c.textPrimary),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                StitchBadge(l.commonPages(count), tone: StitchBadgeTone.neutral),
                              ],
                            ),
                            Text(l.recolorOriginalInfo(formatBytes(doc.sizeBytes)), style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l.recolorChangeFile,
                        style: IconButton.styleFrom(backgroundColor: c.surfaceContainer.withValues(alpha: .6)),
                        icon: Icon(Icons.swap_horiz_rounded, size: 20, color: c.textSecondary),
                        onPressed: () async {
                          final d = (await pickDocuments(context, ref)).firstOrNull;
                          if (d != null && context.mounted) context.pushReplacement('/grayscale?doc=${d.id}');
                        },
                      ),
                    ],
                  ),
                ]),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      stat(
                        l.recolorEstSize,
                        est == null ? '…' : '~${formatBytes(est.round())}',
                        saved == null ? '' : (saved >= 0 ? l.recolorSaved(saved) : l.recolorLarger(-saved)),
                        subColor: saved != null && saved >= 0 ? c.tertiary : c.warningOn,
                      ),
                      stat(l.recolorColour, crisp ? l.recolorOneBit : l.recolorGrayShort, l.recolorFromColour),
                      stat(l.recolorInk, _preview == null ? '…' : '~${(_preview!.ink * 100).round()}%', l.recolorInkSub),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(l.recolorMode, style: PType.titleSm.copyWith(color: c.textPrimary)),
                    ),
                    Text(l.recolorModesCount(RecolorMode.values.length), style: PType.labelSm.copyWith(color: c.textSecondary)),
                  ],
                ),
                const SizedBox(height: 8),
                for (final (m, icon, sub) in [
                  (RecolorMode.gray, Icons.gradient_rounded, l.recolorGraySub),
                  (RecolorMode.bw, Icons.contrast_rounded, l.recolorBwSub),
                  (RecolorMode.colorBlind, Icons.visibility_outlined, l.recolorColorBlindSub),
                  (RecolorMode.dither, Icons.grain_rounded, l.recolorDitherSub),
                  (RecolorMode.auto, Icons.auto_fix_high_rounded, l.recolorAutoSub),
                ]) ...[
                  Semantics(
                    button: true,
                    selected: s.mode == m,
                    child: Material(
                      color: c.card,
                      borderRadius: BorderRadius.circular(PRadius.card),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(PRadius.card),
                        onTap: () => _update(doc, password, s.copyWith(mode: m)),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(PRadius.card),
                            border: Border.all(color: s.mode == m ? c.brandStrong : c.border, width: s.mode == m ? 2 : 1),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(icon, size: 20, color: s.mode == m ? c.brandInk : c.textPrimary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_modeName(l, m), style: PType.titleSm.copyWith(color: c.textPrimary)),
                                    const SizedBox(height: 2),
                                    Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                                  ],
                                ),
                              ),
                              Icon(
                                s.mode == m ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                                size: 18,
                                color: s.mode == m ? c.brandStrong : c.textSecondary.withValues(alpha: .3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 8),
                card([
                  Row(
                    children: [
                      Icon(Icons.tune_rounded, size: 20, color: c.brandInk),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(l.recolorFineTune, style: PType.titleSm.copyWith(color: c.textPrimary)),
                      ),
                      TextButton(
                        onPressed: () => _update(doc, password, RecolorSpec(mode: s.mode)),
                        child: Text(l.recolorReset),
                      ),
                    ],
                  ),
                  if (s.mode == RecolorMode.bw)
                    slider(
                      l.recolorThreshold,
                      s.threshold < .86 ? l.recolorLighter : (s.threshold > .9 ? l.recolorDarker : l.recolorBalanced),
                      s.threshold,
                      .80,
                      .96,
                      (v) => s.copyWith(threshold: v),
                      low: l.recolorLighterEnd,
                      high: l.recolorDarkerEnd,
                    ),
                  slider(l.recolorBleed, l.recolorBleedValue((s.bleed * 100).round()), s.bleed, 0, 1, (v) => s.copyWith(bleed: v), note: l.recolorBleedSub),
                  slider(l.recolorContrast, '${s.contrast >= 0 ? '+' : ''}${(s.contrast * 100).round()}%', s.contrast, -.5, .5, (v) => s.copyWith(contrast: v)),
                  slider(l.recolorBrightness, '${s.brightness >= 0 ? '+' : ''}${(s.brightness * 100).round()}%', s.brightness, -.3, .3, (v) => s.copyWith(brightness: v)),
                  check(l.recolorStamps, l.recolorStampsSub, s.preserveStamps, (v) => _update(doc, password, s.copyWith(preserveStamps: v))),
                  check(l.recolorInvert, l.recolorInvertSub, s.invert, (v) => _update(doc, password, s.copyWith(invert: v))),
                ]),
                const SizedBox(height: 12),
                card([
                  Row(
                    children: [
                      Icon(Icons.filter_none_rounded, size: 20, color: c.textSecondary),
                      const SizedBox(width: 8),
                      Text(
                        l.recolorApplyTo,
                        style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<_RecolorScope>(
                            isExpanded: true,
                            value: _scope,
                            items: [
                              DropdownMenuItem(
                                value: _RecolorScope.all,
                                child: Text(l.recolorAllPages(count), overflow: TextOverflow.ellipsis),
                              ),
                              DropdownMenuItem(
                                value: _RecolorScope.current,
                                child: Text(l.recolorCurrentPage(_page + 1), overflow: TextOverflow.ellipsis),
                              ),
                              DropdownMenuItem(
                                value: _RecolorScope.range,
                                child: Text(l.replaceScopePages, overflow: TextOverflow.ellipsis),
                              ),
                            ],
                            onChanged: (v) => setState(() => _scope = v ?? _RecolorScope.all),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_scope == _RecolorScope.range)
                    TextField(
                      controller: _range,
                      keyboardType: TextInputType.visiblePassword,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-5, 12', errorText: rangeError ? l.rangeSyntax : null),
                    ),
                ]),
                const SizedBox(height: 12),
                Text(l.recolorInfo, style: PType.labelSm.copyWith(color: c.textSecondary)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _tag(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(color: Colors.black.withValues(alpha: .55), borderRadius: BorderRadius.circular(4)),
    child: Text(text, style: PType.labelSm.copyWith(color: Colors.white)),
  );
}

/// Keeps the part right of [fraction] (the converted side of the compare view).
class _RightOf extends CustomClipper<Rect> {
  const _RightOf(this.fraction);
  final double fraction;
  @override
  Rect getClip(Size size) => Rect.fromLTRB(size.width * fraction, 0, size.width, size.height);
  @override
  bool shouldReclip(_RightOf old) => old.fraction != fraction;
}

// ---------------------------------------------------------------------------------------------------------------
// Resize pages

const _mmPt = 72 / 25.4;

enum _PaperFamily { iso, northAmerica, architectural, custom }

enum _ResizeScope { all, current, range }

/// Stitch "Resize Pages" (design_reference/v2/resize.png): the document with page stepping, the target canvas
/// simulator with its stats, format families and cards (ISO, North America, Architectural, custom mm), orientation,
/// content scaling with a manual zoom, a 3 × 3 anchor with auto-centre and mirror gutter, margins and scope.
class ResizePagesScreen extends ConsumerStatefulWidget {
  const ResizePagesScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<ResizePagesScreen> createState() => _ResizePagesScreenState();
}

class _ResizePagesScreenState extends ConsumerState<ResizePagesScreen> {
  PaperFormat? _format = PaperFormat.a4; // null: original size (or custom when [_family] is custom)
  _PaperFamily _family = _PaperFamily.iso;
  final _w = TextEditingController(text: '210'), _h = TextEditingController(text: '297');
  final _range = TextEditingController();
  double _margin = 0;
  int _orientation = 0; // 0 as page, 1 portrait, 2 landscape
  int _scale = 0; // 0 fit, 1 fill, 2 100 %
  double _zoom = 1; // manual zoom on top of the scaling (0.5–2)
  (double, double) _anchor = (.5, .5); // where the content sits in the free space
  bool _mirror = false; // flip the horizontal anchor on even pages
  _ResizeScope _scope = _ResizeScope.all;
  int _page = 0;

  bool _chosen = false; // a real choice was made: Apply slides in (owner, round 9 #6 / #34)

  bool get _custom => _family == _PaperFamily.custom;

  /// A format, orientation, scaling, anchor or margin choice (tapping the preselected one too); turning pages,
  /// switching a format family tab or the page scope is not.
  void _choose(VoidCallback f) => setState(() {
    f();
    _chosen = true;
  });

  @override
  void dispose() {
    _w.dispose();
    _h.dispose();
    _range.dispose();
    super.dispose();
  }

  (double, double)? get _customPt {
    final w = double.tryParse(_w.text.replaceAll(',', '.')), h = double.tryParse(_h.text.replaceAll(',', '.'));
    if (w == null || h == null || w < 20 || h < 20 || w > 2000 || h > 2000) return null;
    return (w * _mmPt, h * _mmPt);
  }

  String _formatLabel(PaperFormat? f) => switch (f) {
    null => context.l10n.resizeOriginal,
    PaperFormat.letter => 'US Letter',
    PaperFormat.legal => 'US Legal',
    PaperFormat.b5 => 'B5 (JIS)',
    PaperFormat.tabloid => 'Tabloid',
    PaperFormat.executive => 'Executive',
    PaperFormat.halfLetter => 'Half Letter',
    PaperFormat.archA => 'Arch A',
    PaperFormat.archB => 'Arch B',
    PaperFormat.archC => 'Arch C',
    PaperFormat.archD => 'Arch D',
    _ => f.name.toUpperCase(),
  };

  String _tagline(AppLocalizations l, PaperFormat? f) => switch (f) {
    null => l.resizeTagOriginal,
    PaperFormat.a4 => l.resizeTagA4,
    PaperFormat.a3 || PaperFormat.tabloid => l.resizeTagPoster,
    PaperFormat.a5 || PaperFormat.halfLetter => l.resizeTagPocket,
    PaperFormat.b5 => l.resizeTagJournal,
    PaperFormat.letter => l.resizeTagLetter,
    PaperFormat.legal => l.resizeTagLegal,
    PaperFormat.executive => l.resizeTagMemo,
    _ => l.resizeTagPlans,
  };

  String _dims(double w, double h, {bool inches = false}) =>
      inches ? '${(w / 72).toStringAsFixed(w % 72 == 0 ? 0 : 1)} × ${(h / 72).toStringAsFixed(h % 72 == 0 ? 0 : 1)} in' : '${(w / _mmPt).round()} × ${(h / _mmPt).round()} mm';

  /// Target sheet and content box (points, as displayed) for a page of [pw]×[ph].
  ((double, double), (double, double)) _layout(double pw, double ph) {
    final base = _custom ? (_customPt ?? (pw, ph)) : (_format == null ? (pw, ph) : (_format!.width, _format!.height));
    final landscape = switch (_orientation) {
      1 => false,
      2 => true,
      _ => pw > ph,
    };
    final (w, h) = base;
    final (tw, th) = landscape == (w > h) ? (w, h) : (h, w);
    final fit = math.min((tw - 2 * _margin) / pw, (th - 2 * _margin) / ph);
    final content = switch (_scale) {
      1 => ((tw - 2 * _margin) * _zoom, (th - 2 * _margin) * _zoom),
      2 => (pw * _zoom, ph * _zoom),
      _ => (pw * fit * _zoom, ph * fit * _zoom),
    };
    return ((tw, th), content);
  }

  Set<int>? _pages(int count) => switch (_scope) {
    _ResizeScope.all => null,
    _ResizeScope.current => {_page},
    _ResizeScope.range => () {
      try {
        return {for (final n in parsePageSelection(_range.text, count)) n - 1};
      } on FormatException {
        return <int>{};
      }
    }(),
  };

  Widget _preview(PdfDocument pdf) {
    final c = context.pc;
    final page = pdf.pages[_page.clamp(0, pdf.pages.length - 1)];
    final ((tw, th), (cw, ch)) = _layout(page.width, page.height);
    final ax = _mirror && _page.isOdd ? 1 - _anchor.$1 : _anchor.$1;
    return Center(
      child: AspectRatio(
        aspectRatio: tw / th,
        child: LayoutBuilder(
          builder: (context, box) {
            final k = box.maxWidth / tw;
            return DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: PShadow.md(c),
                border: Border.all(color: c.brandStrong.withValues(alpha: .5)),
              ),
              child: ClipRect(
                child: Padding(
                  padding: EdgeInsets.all(_margin * k),
                  child: OverflowBox(
                    alignment: Alignment(ax * 2 - 1, _anchor.$2 * 2 - 1),
                    minWidth: 0,
                    minHeight: 0,
                    maxWidth: double.infinity,
                    maxHeight: double.infinity,
                    child: SizedBox(
                      width: cw * k,
                      height: ch * k,
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: SizedBox(
                          width: page.width,
                          height: page.height,
                          child: PdfPageView(document: pdf, pageNumber: page.pageNumber, maximumDpi: 120),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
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
          final page = pdf.pages[_page.clamp(0, count - 1)];
          // The margins must leave room for the page: 20 mm with a large margin scaled the content to nothing (audit
          // 2026-11-21).
          final customOk = !_custom || (_customPt != null && math.min(_customPt!.$1, _customPt!.$2) > 2 * _margin + 36);
          final pages = _pages(count);
          final n = pages?.length ?? count;
          final rangeError = _scope == _ResizeScope.range && _range.text.trim().isNotEmpty && n == 0;
          final name = _custom ? '${_w.text}x${_h.text}mm' : (_format == null ? 'resized' : _formatLabel(_format));
          final ((tw, th), (cw, _)) = _layout(page.width, page.height);
          final shift = ((th / tw) / (page.height / page.width) - 1) * 100;
          final inches = _family == _PaperFamily.northAmerica || _family == _PaperFamily.architectural;
          final formats = switch (_family) {
            _PaperFamily.iso => <PaperFormat?>[PaperFormat.a4, null, PaperFormat.a3, PaperFormat.a5, PaperFormat.b5],
            _PaperFamily.northAmerica => <PaperFormat?>[PaperFormat.letter, PaperFormat.legal, PaperFormat.tabloid, PaperFormat.executive, PaperFormat.halfLetter],
            _PaperFamily.architectural => <PaperFormat?>[PaperFormat.archA, PaperFormat.archB, PaperFormat.archC, PaperFormat.archD],
            _PaperFamily.custom => const <PaperFormat?>[],
          };

          Widget card(List<Widget> children) => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          );

          Widget head(IconData icon, String title, {Widget? trailing}) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Icon(icon, size: 18, color: c.brandInk),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                ),
                ?trailing,
              ],
            ),
          );

          // A third of a small phone: a long word shrinks a little instead of breaking (round 8 #70).
          Widget stat(String label, String value, {Color? color}) => Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.sm)),
              child: Column(
                children: [
                  PdfNovaFitText(
                    label,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    style: PType.labelSm.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: 2),
                  PdfNovaFitText(
                    value,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    style: PType.titleSm.copyWith(color: color ?? c.textPrimary),
                  ),
                ],
              ),
            ),
          );

          Widget choice(int v, IconData icon, String title, String sub, {String? badge}) {
            final on = _scale == v;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Semantics(
                button: true,
                selected: on,
                child: Material(
                  color: c.surfaceContainer.withValues(alpha: on ? .8 : .5),
                  borderRadius: BorderRadius.circular(PRadius.card),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(PRadius.card),
                    onTap: () => _choose(() => _scale = v),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm)),
                            child: Icon(icon, size: 22, color: on ? c.brandInk : c.textSecondary),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(title, style: PType.titleSm.copyWith(color: on ? c.brandInk : c.textPrimary)),
                                    if (badge != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                        decoration: BoxDecoration(color: const Color(0xFF85F8C4).withValues(alpha: .7), borderRadius: BorderRadius.circular(4)),
                                        child: Text(
                                          badge,
                                          style: PType.labelSm.copyWith(color: const Color(0xFF002114), fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                  ],
                                ),
                                Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: on ? c.brandInk : c.outlineVariant),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          Widget toggle(String title, String sub, bool v, ValueChanged<bool> f) => Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .5), borderRadius: BorderRadius.circular(PRadius.sm)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      Text(sub, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                StitchToggle(value: v, onChanged: f, semanticLabel: title),
              ],
            ),
          );

          return ToolScaffold(
            toolId: 'resize_pages',
            unsavedChanges:
                (_format, _family, _margin, _orientation, _scale, _zoom, _anchor, _mirror, _w.text, _h.text) != (PaperFormat.a4, _PaperFamily.iso, 0.0, 0, 0, 1.0, (.5, .5), false, '210', '297'),
            title: l.toolResizePages,
            actionLabel: l.resizeApply(n),
            actionIcon: Icons.aspect_ratio_rounded,
            canRun: customOk && !rangeError && n > 0,
            dirty: _chosen,
            secondaryAction: (
              label: l.recolorReset,
              icon: Icons.replay_rounded,
              onPressed: () => setState(() {
                _family = _PaperFamily.iso;
                _format = PaperFormat.a4;
                _margin = 0;
                _orientation = 0;
                _scale = 0;
                _zoom = 1;
                _anchor = (.5, .5);
                _mirror = false;
                _scope = _ResizeScope.all;
              }),
            ),
            run: (progress) async {
              progress.indeterminate(null);
              final bytes = await resizePages(
                doc.path,
                _custom ? null : _format,
                custom: _custom ? _customPt : null,
                marginPt: _margin,
                orientation: _orientation,
                scale: _scale,
                zoom: _zoom,
                anchor: _anchor,
                mirror: _mirror,
                pages: pages,
                password: password,
              );
              return ToolOutput([ToolResultFile(name: '${_base(doc)} $name.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            // The target page first, navigator floating under it, settings below (owner, round 8 #48 / #3).
            focusable: true,
            body: PreviewFirstLayout(
              page: _page,
              count: count,
              onPage: (v) => setState(() => _page = v),
              preview: _preview(pdf),
              settings: [
                card([
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Icon(Icons.description_outlined, size: 20, color: c.brandInk),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.titleSm.copyWith(color: c.textPrimary),
                            ),
                            Text(
                              '${l.commonPages(count)} • ${l.resizeCurrent(_dims(page.width, page.height))}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.bodySm.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ]),
                const SizedBox(height: 12),
                card([
                  head(Icons.aspect_ratio_rounded, l.resizeSimulator),
                  Row(
                    children: [
                      stat(l.resizeAspectShift, shift.abs() < .5 ? l.resizeNoShift : '${shift > 0 ? '+' : ''}${shift.toStringAsFixed(1)}%', color: c.brandStrong),
                      const SizedBox(width: 8),
                      stat(l.resizeTargetSize, _dims(tw, th)),
                      const SizedBox(width: 8),
                      stat(l.resizeScaleFactor, _scale == 1 ? l.resizeFill : '${(cw / page.width * 100).toStringAsFixed(1)}%', color: c.tertiary),
                    ],
                  ),
                ]),
                const SizedBox(height: 12),
                card([
                  head(Icons.straighten_rounded, l.resizeTargetFormat),
                  SizedBox(
                    height: 36,
                    child: PdfNovaScrollCue(
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          for (final (f, label) in [
                            (_PaperFamily.iso, l.resizeFamilyIso),
                            (_PaperFamily.northAmerica, l.resizeFamilyNa),
                            (_PaperFamily.architectural, l.resizeFamilyArch),
                            (_PaperFamily.custom, l.resizeCustom),
                          ])
                            Padding(
                              padding: const EdgeInsetsDirectional.only(end: 6),
                              child: Semantics(
                                button: true,
                                selected: _family == f,
                                child: Material(
                                  color: _family == f ? c.brandStrong : c.surfaceContainer.withValues(alpha: .6),
                                  borderRadius: BorderRadius.circular(PRadius.pill),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(PRadius.pill),
                                    onTap: () => (f == _PaperFamily.custom ? _choose : setState)(() => _family = f),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      child: Text(
                                        label,
                                        style: PType.labelMd.copyWith(color: _family == f ? Colors.white : c.textSecondary, fontWeight: _family == f ? FontWeight.w600 : FontWeight.w500),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_custom)
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _w,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) => _choose(() {}),
                            decoration: InputDecoration(labelText: l.resizeWidth, suffixText: 'mm', errorText: _customPt == null ? l.resizeCustomRange : null, errorMaxLines: 2),
                          ),
                        ),
                        const SizedBox(width: PSpace.sm),
                        Expanded(
                          child: TextField(
                            controller: _h,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            onChanged: (_) => _choose(() {}),
                            decoration: InputDecoration(labelText: l.resizeHeight, suffixText: 'mm'),
                          ),
                        ),
                      ],
                    )
                  else
                    // The 2:1 tiles grow when a small phone or large text needs it (round 8 #70).
                    PdfNovaGridRows(
                      columns: 2,
                      aspect: 2.05,
                      children: [
                        for (final f in formats)
                          Semantics(
                            button: true,
                            selected: _format == f,
                            child: Material(
                              color: _format == f ? c.brandTint.withValues(alpha: .5) : c.surfaceContainer.withValues(alpha: .5),
                              borderRadius: BorderRadius.circular(PRadius.card),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(PRadius.card),
                                onTap: () => _choose(() => _format = f),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _formatLabel(f),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: PType.titleSm.copyWith(color: _format == f ? c.brandInk : c.textPrimary),
                                            ),
                                          ),
                                          Icon(
                                            _format == f ? Icons.check_circle_outline_rounded : Icons.radio_button_unchecked_rounded,
                                            size: 18,
                                            color: _format == f ? c.brandStrong : c.outlineVariant,
                                          ),
                                        ],
                                      ),
                                      Text(
                                        f == null ? _dims(page.width, page.height) : _dims(f.width, f.height, inches: inches),
                                        style: PType.labelSm.copyWith(color: c.textPrimary),
                                      ),
                                      Text(
                                        _tagline(l, f),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: PType.labelSm.copyWith(color: c.textSecondary),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  Text(l.webOrientation.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 6),
                  StitchSegmented<int>(
                    value: _orientation,
                    onChanged: (v) => _choose(() => _orientation = v),
                    segments: [
                      (value: 0, label: l.resizeAsPage, icon: null),
                      (value: 1, label: l.webPortrait, icon: Icons.crop_portrait_rounded),
                      (value: 2, label: l.webLandscape, icon: Icons.crop_landscape_rounded),
                    ],
                  ),
                ]),
                const SizedBox(height: 12),
                card([
                  head(Icons.photo_size_select_large_rounded, l.resizeScaling),
                  choice(0, Icons.fit_screen_outlined, l.resizeFit, l.resizeFitSub, badge: l.protectRecommended),
                  choice(1, Icons.open_in_full_rounded, l.resizeFill, l.resizeFillSub),
                  choice(2, Icons.crop_rounded, l.resizeCenter, l.resizeCenterSub),
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .5), borderRadius: BorderRadius.circular(PRadius.sm)),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                l.resizeZoom,
                                style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                              ),
                            ),
                            Text(
                              '${(_zoom * 100).round()}%',
                              style: PType.labelMd.copyWith(color: c.brandInk, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 6,
                            activeTrackColor: c.brandStrong,
                            inactiveTrackColor: c.containerHigh,
                            thumbColor: c.brandStrong,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
                          ),
                          child: Slider(value: _zoom, min: .5, max: 2, divisions: 30, onChanged: (v) => _choose(() => _zoom = (v * 20).roundToDouble() / 20)),
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(l.resizeZoomMin, style: PType.labelSm.copyWith(color: c.textSecondary)),
                            ),
                            Text(l.resizeZoomMax, style: PType.labelSm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                card([
                  head(
                    Icons.grid_view_rounded,
                    l.resizeAnchor,
                    trailing: Text(
                      _anchor == (.5, .5) ? l.resizeAnchorCenter : l.resizeAnchorCustom,
                      style: PType.labelSm.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 132,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .6), borderRadius: BorderRadius.circular(PRadius.card)),
                        child: GridView.count(
                          crossAxisCount: 3,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 4,
                          crossAxisSpacing: 4,
                          children: [
                            for (final y in const [0.0, .5, 1.0])
                              for (final x in const [0.0, .5, 1.0])
                                Semantics(
                                  button: true,
                                  selected: _anchor == (x, y),
                                  label: '${[l.cropTop, l.resizeAnchorMiddle, l.cropBottom][(y * 2).round()]} / ${[l.alignLeft, l.alignCenter, l.alignRight][(x * 2).round()]}',
                                  excludeSemantics: true,
                                  onTap: () => _choose(() => _anchor = (x, y)),
                                  child: Material(
                                    color: _anchor == (x, y) ? c.brandStrong : c.card,
                                    borderRadius: BorderRadius.circular(PRadius.sm),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(PRadius.sm),
                                      onTap: () => _choose(() => _anchor = (x, y)),
                                      child: _anchor == (x, y) ? const Icon(Icons.adjust_rounded, size: 16, color: Colors.white) : null,
                                    ),
                                  ),
                                ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          children: [
                            toggle(l.resizeAutoCenter, l.resizeAutoCenterSub, _anchor == (.5, .5), (v) => _choose(() => _anchor = v ? (.5, .5) : (0, 0))),
                            const SizedBox(height: 8),
                            toggle(l.resizeMirror, l.resizeMirrorSub, _mirror, (v) => _choose(() => _mirror = v)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(l.resizeMargin.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 6),
                  StitchSegmented<double>(
                    value: _margin,
                    onChanged: (v) => _choose(() => _margin = v),
                    segments: [(value: 0.0, label: l.marginNone, icon: null), (value: 28.35, label: l.marginSmall, icon: null), (value: 56.7, label: l.marginLarge, icon: null)],
                  ),
                ]),
                const SizedBox(height: 12),
                card([
                  head(Icons.tune_rounded, l.cropScopeEngine),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .5), borderRadius: BorderRadius.circular(PRadius.sm)),
                    child: Row(
                      children: [
                        Icon(Icons.layers_outlined, size: 20, color: c.textSecondary),
                        const SizedBox(width: 8),
                        Text(
                          l.cropScope,
                          style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<_ResizeScope>(
                              isExpanded: true,
                              value: _scope,
                              items: [
                                DropdownMenuItem(
                                  value: _ResizeScope.all,
                                  child: Text('${l.cropAllPages} (1–$count)', overflow: TextOverflow.ellipsis),
                                ),
                                DropdownMenuItem(
                                  value: _ResizeScope.current,
                                  child: Text('${l.cropThisPage} (${_page + 1})', overflow: TextOverflow.ellipsis),
                                ),
                                DropdownMenuItem(
                                  value: _ResizeScope.range,
                                  child: Text(l.designCustomRange, overflow: TextOverflow.ellipsis),
                                ),
                              ],
                              onChanged: (v) => setState(() => _scope = v ?? _ResizeScope.all),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_scope == _ResizeScope.range) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _range,
                      keyboardType: TextInputType.visiblePassword,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-5, 12', errorText: rangeError ? l.rangeSyntax : null),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: c.surfaceContainer.withValues(alpha: .5), borderRadius: BorderRadius.circular(PRadius.sm)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.verified_outlined, size: 20, color: c.iris),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l.resizeVector,
                                style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                              ),
                              Text(l.resizeInfo, style: PType.labelSm.copyWith(color: c.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 14, color: c.tertiary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(l.originalsUntouched, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Extract images

typedef _Asset = ({Uint8List bytes, bool png, int page, int w, int h});

enum _ImgFormat { original, png, jpg }

enum _ImgFilter { all, photos, graphics, large }

/// Stitch "Extract images" (design_reference/v2/extract_images.png). Lists the images embedded in the PDF (photos,
/// logos, scans: raster images only) with a preview, size and page; filters, then exports the chosen ones as
/// separate files or one ZIP, in their own format or re-encoded. Vector drawings and text aren't images; whole pages
/// go through PDF to JPG/PNG.
class ExtractImagesScreen extends ConsumerStatefulWidget {
  const ExtractImagesScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<ExtractImagesScreen> createState() => _ExtractImagesScreenState();
}

class _ExtractImagesScreenState extends ConsumerState<ExtractImagesScreen> {
  static const _small = 100; // px: spacers, bullets and tiny icons
  List<_Asset>? _assets;
  Object? _error;
  final _selected = <int>{};
  _ImgFormat _format = _ImgFormat.original;
  _ImgFilter _filter = _ImgFilter.all;
  bool _skipSmall = true;
  bool _zip = true;
  bool _started = false;

  bool _isSmall(_Asset a) => a.w < _small && a.h < _small;

  bool _matches(_Asset a) => switch (_filter) {
    _ImgFilter.all => true,
    _ImgFilter.photos => !a.png,
    _ImgFilter.graphics => a.png,
    _ImgFilter.large => a.w * a.h >= 1000000,
  };

  /// Every image the size threshold keeps (the filters only narrow what is shown).
  List<int> get _kept => [
    for (final (i, a) in (_assets ?? const <_Asset>[]).indexed)
      if (!_skipSmall || !_isSmall(a)) i,
  ];

  List<int> get _visible => [
    for (final i in _kept)
      if (_matches(_assets![i])) i,
  ];

  Future<void> _load(Document doc, String? password) async {
    try {
      final found = await extractImages(doc.path, password: password);
      if (!mounted) return;
      setState(() {
        _assets = found;
        _selected
          ..clear()
          ..addAll(_kept);
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  String _name(Document doc, int i) {
    final a = _assets![i];
    final ext = switch (_format) {
      _ImgFormat.original => a.png ? 'png' : 'jpg',
      _ImgFormat.png => 'png',
      _ImgFormat.jpg => 'jpg',
    };
    final onPage = _assets!.take(i + 1).where((x) => x.page == a.page).length;
    return '${_base(doc)} p${a.page + 1} image $onPage.$ext';
  }

  Future<Uint8List> _bytes(_Asset a) async {
    final png = switch (_format) {
      _ImgFormat.original => a.png,
      _ImgFormat.png => true,
      _ImgFormat.jpg => false,
    };
    return png == a.png ? a.bytes : await reencodeImage(a.bytes, png: png);
  }

  void _zoom(List<_Asset> list, int start) => showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      clipBehavior: Clip.antiAlias,
      insetPadding: const EdgeInsets.all(16),
      child: Stack(
        children: [
          PageView(
            controller: PageController(initialPage: start),
            children: [for (final a in list) InteractiveViewer(maxScale: 6, child: Image.memory(a.bytes, fit: BoxFit.contain))],
          ),
          PositionedDirectional(
            top: 4,
            end: 4,
            child: IconButton.filledTonal(tooltip: ctx.l10n.commonClose, icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(ctx)),
          ),
        ],
      ),
    ),
  );

  Future<void> _share(Document doc, List<int> chosen) async {
    final l = context.l10n;
    try {
      final dir = (await ref.read(documentRepositoryProvider).tempFiles()).dir('work');
      await dir.create(recursive: true);
      final paths = <String>[];
      for (final i in chosen) {
        final f = File(p.join(dir.path, DocumentRepository.sanitizeFileName(_name(doc, i))));
        await f.writeAsBytes(await _bytes(_assets![i]));
        paths.add(f.path);
      }
      if (mounted) await shareFiles(context, paths);
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(l, e));
    }
  }

  Widget _card(Document doc, int i, _Asset a) {
    final l = context.l10n;
    final c = context.pc;
    final on = _selected.contains(i);
    final name = _name(doc, i).substring(_base(doc).length + 1);
    return Semantics(
      selected: on,
      button: true,
      label: '${a.png ? 'PNG' : 'JPG'} ${a.w}×${a.h}, ${l.extractImagesPage(a.page + 1)}',
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(PRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => on ? _selected.remove(i) : _selected.add(i)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PRadius.card),
              border: Border.all(color: on ? c.brandStrong : c.border, width: on ? 2 : 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(
                        color: c.container,
                        child: Image.memory(a.bytes, fit: BoxFit.cover, cacheWidth: 360, gaplessPlayback: true),
                      ),
                      PositionedDirectional(
                        top: 8,
                        start: 8,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: on ? c.brandStrong : c.card.withValues(alpha: .85),
                            borderRadius: BorderRadius.circular(6),
                            border: on ? null : Border.all(color: c.outlineVariant),
                          ),
                          child: on ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
                        ),
                      ),
                      PositionedDirectional(
                        top: 4,
                        end: 4,
                        child: IconButton(
                          tooltip: l.extractImagesZoom,
                          style: IconButton.styleFrom(backgroundColor: c.card.withValues(alpha: .85), minimumSize: const Size(32, 32), padding: EdgeInsets.zero),
                          icon: Icon(Icons.zoom_in_rounded, size: 18, color: c.textPrimary),
                          onPressed: () => _zoom([a], 0),
                        ),
                      ),
                      PositionedDirectional(
                        bottom: 6,
                        start: 6,
                        end: 6,
                        child: Row(
                          children: [
                            StitchPill(a.png ? 'PNG' : 'JPG', color: c.textPrimary, background: c.card.withValues(alpha: .9)),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: StitchPill('${a.w}×${a.h}', color: c.textPrimary, background: c.card.withValues(alpha: .9)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PType.titleSm.copyWith(color: c.textPrimary),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(l.extractImagesPage(a.page + 1), style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ),
                          Text(formatBytes(a.bytes.length), style: PType.bodySm.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value, {Color? color}) {
    final c = context.pc;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm)),
        child: Column(
          children: [
            Text(label, style: PType.labelSm.copyWith(color: c.textSecondary)),
            PdfNovaFitText(value, style: PType.titleSm.copyWith(color: color ?? c.textPrimary)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        if (!_started) {
          _started = true;
          WidgetsBinding.instance.addPostFrameCallback((_) => _load(doc, password));
        }
        final assets = _assets;
        final kept = _kept;
        final visible = _visible;
        final chosen = [
          for (final i in kept)
            if (_selected.contains(i)) i,
        ];
        final hidden = (assets?.length ?? 0) - kept.length;
        final total = chosen.fold<int>(0, (s, i) => s + assets![i].bytes.length);
        final keptAssets = [for (final i in kept) assets![i]];
        final sides = [for (final a in keptAssets) a.w < a.h ? a.w : a.h]..sort();
        final median = sides.isEmpty ? 0 : sides[sides.length ~/ 2];
        int count(_ImgFilter f) {
          final was = _filter;
          _filter = f;
          final n = kept.where((i) => _matches(assets![i])).length;
          _filter = was;
          return n;
        }

        return ToolScaffold(
          toolId: 'extract_images',
          title: l.toolExtractImages,
          actionLabel: l.extractImagesExport(chosen.length),
          actionIcon: Icons.download_rounded,
          canRun: chosen.isNotEmpty,
          bottomLeading: chosen.isEmpty
              ? null
              : Semantics(
                  button: true,
                  label: l.commonShare,
                  child: Material(
                    color: c.surfaceContainer,
                    borderRadius: BorderRadius.circular(PRadius.card),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(PRadius.card),
                      onTap: () => _share(doc, chosen),
                      child: SizedBox(width: 48, height: 48, child: Icon(Icons.share_outlined, size: 22, color: c.textPrimary)),
                    ),
                  ),
                ),
          bottomExtra: chosen.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsets.only(bottom: PSpace.sm),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(color: c.tertiary, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: PdfNovaRollingText(l.extractImagesSelected(chosen.length, formatBytes(total)), value: chosen.length, style: PType.labelMd.copyWith(color: c.textPrimary)),
                      ),
                      TextButton(onPressed: () => _zoom([for (final i in chosen) assets![i]], 0), child: Text(l.extractImagesPreviewAll)),
                    ],
                  ),
                ),
          run: (progress) async {
            final files = <({String name, Uint8List bytes})>[];
            for (final (n, i) in chosen.indexed) {
              progress.report(n + 1, chosen.length);
              files.add((name: _name(doc, i), bytes: await _bytes(assets![i])));
            }
            if (_zip && files.length > 1) {
              return ToolOutput([ToolResultFile(name: '${_base(doc)} images.zip', sourceType: SourceType.converted, bytes: await _zipBytes(files))]);
            }
            return ToolOutput([for (final f in files) ToolResultFile(name: f.name, sourceType: SourceType.converted, bytes: f.bytes)]);
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sheet)),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.sm)),
                          child: const Icon(Icons.photo_library_outlined, size: 20, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doc.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.titleSm.copyWith(color: c.textPrimary),
                              ),
                              Text(
                                docMeta(context, doc),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.bodySm.copyWith(color: c.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StitchPill(
                          assets == null ? (_error == null ? l.extractImagesScanning : l.errTitle) : l.extractImagesReady,
                          icon: assets == null ? null : Icons.check_circle_outline_rounded,
                          color: assets == null ? c.textSecondary : c.successOn,
                          background: assets == null ? c.surfaceContainer : c.successTint.withValues(alpha: .6),
                        ),
                      ],
                    ),
                    if (assets != null && assets.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _stat(l.extractImagesStatFound, l.extractImagesAssets(kept.length)),
                          const SizedBox(width: 8),
                          _stat(l.extractImagesStatVolume, formatBytes(keptAssets.fold<int>(0, (s, a) => s + a.bytes.length))),
                          const SizedBox(width: 8),
                          _stat(
                            l.extractImagesStatQuality,
                            median >= 1200
                                ? l.extractImagesHighRes
                                : median >= 500
                                ? l.extractImagesStandardRes
                                : l.extractImagesLowRes,
                            color: c.successOn,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: PSpace.md),
              if (_error != null)
                PdfNovaNoteCard(title: l.errTitle, body: failureMessage(l, _error!), icon: Icons.error_outline_rounded, tone: TagTone.error)
              else if (assets == null)
                const Padding(
                  padding: EdgeInsets.all(PSpace.xl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (assets.isEmpty)
                PdfNovaNoteCard(title: l.extractImagesNone, body: l.extractImagesNoneBody, icon: Icons.hide_image_outlined, tone: TagTone.warning)
              else ...[
                Row(
                  children: [
                    StitchSmallButton(label: l.selectAll, icon: Icons.done_all_rounded, onPressed: () => setState(() => _selected.addAll(visible))),
                    const SizedBox(width: 8),
                    StitchSmallButton(label: l.selectNone, onPressed: () => setState(() => _selected.removeAll(visible))),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.extractImagesAvailable(visible.length),
                        textAlign: TextAlign.end,
                        style: PType.labelMd.copyWith(color: c.textSecondary),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                PdfNovaScrollCue(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final (f, t) in [
                          (_ImgFilter.all, l.extractImagesAll(count(_ImgFilter.all))),
                          (_ImgFilter.photos, l.extractImagesPhotos(count(_ImgFilter.photos))),
                          (_ImgFilter.graphics, l.extractImagesGraphics(count(_ImgFilter.graphics))),
                          (_ImgFilter.large, l.extractImagesLarge(count(_ImgFilter.large))),
                        ])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: PdfNovaFilterChip(label: t, selected: _filter == f, onTap: () => setState(() => _filter = f)),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 220, mainAxisSpacing: 12, crossAxisSpacing: 12, mainAxisExtent: 222),
                  itemCount: visible.length,
                  itemBuilder: (_, k) => _card(doc, visible[k], assets[visible[k]]),
                ),
              ],
              const SizedBox(height: PSpace.md),
              PdfNovaSection(
                icon: Icons.tune_rounded,
                title: l.extractImagesSettings,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bolt_rounded, size: 14, color: _format == _ImgFormat.jpg ? c.textSecondary : c.successOn),
                    const SizedBox(width: 2),
                    Text(
                      _format == _ImgFormat.jpg ? l.extractImagesReencoded : l.extractImagesLossless,
                      style: PType.labelSm.copyWith(color: _format == _ImgFormat.jpg ? c.textSecondary : c.successOn, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                children: [
                  Text(l.extractImagesFormat, style: PType.labelMd.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 6),
                  PdfNovaSegmented<_ImgFormat>(
                    value: _format,
                    onChanged: (v) => setState(() => _format = v),
                    segments: [
                      (value: _ImgFormat.original, label: l.extractImagesOriginal, icon: null),
                      (value: _ImgFormat.png, label: l.extractImagesAllPng, icon: null),
                      (value: _ImgFormat.jpg, label: l.extractImagesAllJpg, icon: null),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(l.extractImagesPackaging, style: PType.labelMd.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 6),
                  PdfNovaChoiceCard(title: l.extractImagesZip, subtitle: l.extractImagesZipSub, trailingIcon: Icons.folder_zip_outlined, selected: _zip, onTap: () => setState(() => _zip = true)),
                  const SizedBox(height: 8),
                  PdfNovaChoiceCard(
                    title: l.extractImagesSeparate,
                    subtitle: l.extractImagesSeparateSub,
                    trailingIcon: Icons.photo_library_outlined,
                    selected: !_zip,
                    onTap: () => setState(() => _zip = false),
                  ),
                  const SizedBox(height: 8),
                  PdfNovaSwitchRow(
                    title: l.extractImagesSkipSmall,
                    subtitle: hidden > 0 ? '${l.extractImagesSkipSmallSub} • ${l.extractImagesHidden(hidden)}' : l.extractImagesSkipSmallSub,
                    value: _skipSmall,
                    onChanged: (v) => setState(() {
                      _skipSmall = v;
                      if (v) _selected.removeWhere((i) => _isSmall(assets![i]));
                    }),
                  ),
                ],
              ),
              const SizedBox(height: PSpace.md),
              PdfNovaNoteCard(title: l.extractImagesEmbeddedTitle, body: l.extractImagesInfo, icon: Icons.info_outline_rounded),
              const SizedBox(height: PSpace.sm),
              PdfNovaSecondaryButton(label: l.extractImagesWholePages, icon: Icons.image_outlined, onPressed: () => context.push('/pdf-to-image?doc=${doc.id}')),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------------------------------------------
// Table of contents & bookmarks

final _tocBookmarksProvider = StreamProvider.autoDispose.family<List<Bookmark>, String>((ref, id) => ref.watch(documentRepositoryProvider).watchBookmarks(id));

class _TocRow {
  _TocRow(this.id, this.e);
  final int id; // stable while titles are typed
  TocEntry e;
}

/// The PDF outline (saved into the file) and PDF NOVA's own page bookmarks (kept in the app) side by side. Outline
/// entries are renamed, re-paged, indented, moved, deleted or added; a page bookmark can become an outline entry.
/// Nothing is invented: entries only come from the file or from the user.
class TocScreen extends ConsumerStatefulWidget {
  const TocScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<TocScreen> createState() => _TocScreenState();
}

class _TocScreenState extends ConsumerState<TocScreen> {
  List<_TocRow>? _rows;
  int _pages = 1;
  int _nextId = 0;
  int? _open; // row id whose editor is expanded
  bool _collapsed = false;
  bool _bookmarksTab = false;
  String _query = '';
  final _closed = <int>{}; // chapters (row ids) whose sub-entries are folded
  bool _detecting = false;
  String? _loadedToc; // the outline as read from the file (unsaved-changes check)

  static String _tocSig(List<_TocRow> rows) => [for (final r in rows) '${r.e.title}\u0001${r.e.page}\u0001${r.e.level}'].join('\n');

  /// "Auto-detect from headings": adds the headings found in the text (larger or numbered bold runs) that the
  /// outline doesn't have yet. Nothing is invented; every entry is a line of the document.
  Future<void> _detect(Document doc, String? password) async {
    final l = context.l10n;
    setState(() => _detecting = true);
    try {
      final found = await detectHeadings(doc.path, password: password);
      if (!mounted) return;
      final have = {for (final r in _rows!) '${r.e.page}:${r.e.title.trim()}'};
      final fresh = [
        for (final h in found)
          if (!have.contains('${h.page}:${h.title}')) h,
      ];
      if (fresh.isEmpty) {
        showPdfNovaSnack(context, found.isEmpty ? l.tocDetectNone : l.tocDetectNoNew);
        return;
      }
      setState(() {
        _rows!.addAll([for (final h in fresh) _TocRow(_nextId++, TocEntry(h.title, h.page.clamp(0, _pages - 1), h.level))]);
        // Reading order, existing entries first on a page. List.sort is not stable above 32 rows: a chapter and its
        // first section on one page could swap and nest wrongly (audit 2026-11-21), so the old order breaks ties.
        final order = {for (final (i, r) in _rows!.indexed) r: i};
        _rows!.sort((a, b) => a.e.page != b.e.page ? a.e.page.compareTo(b.e.page) : order[a]!.compareTo(order[b]!));
        _bookmarksTab = false;
      });
      showPdfNovaSnack(context, l.tocDetected(fresh.length));
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(l, e));
    } finally {
      if (mounted) setState(() => _detecting = false);
    }
  }

  Future<void> _load(Document doc, String? password) async {
    final r = await readToc(await File(doc.path).readAsBytes(), password: password);
    if (mounted) {
      setState(() {
        _rows = [for (final e in r.entries) _TocRow(_nextId++, e)];
        _loadedToc = _tocSig(_rows!);
        _pages = r.pageCount;
      });
    }
  }

  void _add(String title, int page, {int level = 0}) => setState(() {
    final row = _TocRow(_nextId++, TocEntry(title, page.clamp(0, _pages - 1), level));
    _rows!.add(row);
    _open = row.id;
    _bookmarksTab = false;
    _query = '';
  });

  Widget _editor(BuildContext context, Document doc, int i) {
    final l = context.l10n;
    final c = context.pc;
    final rows = _rows!;
    final row = rows[i];
    final e = row.e;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 8, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: ValueKey('toc-title-${row.id}'),
                  initialValue: e.title,
                  decoration: InputDecoration(labelText: l.tocTitle, prefixIcon: const Icon(Icons.edit_outlined, size: 18)),
                  onChanged: (v) => row.e = row.e.copyWith(title: v),
                  onFieldSubmitted: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 92,
                child: DropdownButtonFormField<int>(
                  initialValue: e.page.clamp(0, _pages - 1),
                  decoration: InputDecoration(labelText: l.tocPage),
                  items: [for (var p = 0; p < _pages; p++) DropdownMenuItem(value: p, child: Text('${p + 1}'))],
                  onChanged: (v) => setState(() => row.e = row.e.copyWith(page: v)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.end,
            children: [
              IconButton(
                tooltip: l.tocOpenPage,
                icon: Icon(Icons.open_in_new_rounded, color: c.brand),
                onPressed: () => context.push('/viewer?doc=${doc.id}&page=${e.page + 1}'),
              ),
              IconButton(
                tooltip: l.tocOutdent,
                icon: const Icon(Icons.format_indent_decrease_rounded),
                onPressed: e.level > 0 ? () => setState(() => row.e = e.copyWith(level: e.level - 1)) : null,
              ),
              IconButton(
                tooltip: l.tocIndent,
                icon: const Icon(Icons.format_indent_increase_rounded),
                onPressed: i > 0 && e.level <= rows[i - 1].e.level && e.level < 3 ? () => setState(() => row.e = e.copyWith(level: e.level + 1)) : null,
              ),
              IconButton(tooltip: l.tocMoveUp, icon: const Icon(Icons.arrow_upward_rounded), onPressed: i > 0 ? () => setState(() => rows.insert(i - 1, rows.removeAt(i))) : null),
              IconButton(tooltip: l.tocMoveDown, icon: const Icon(Icons.arrow_downward_rounded), onPressed: i < rows.length - 1 ? () => setState(() => rows.insert(i + 1, rows.removeAt(i))) : null),
              IconButton(
                tooltip: l.commonDelete,
                icon: Icon(Icons.delete_outline_rounded, color: c.error),
                onPressed: () => setState(() {
                  rows.removeAt(i);
                  _open = null;
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _outline(BuildContext context, Document doc, Set<int> marked) {
    final l = context.l10n;
    final c = context.pc;
    final rows = _rows ?? const <_TocRow>[];
    final q = _query.trim().toLowerCase();
    // A sub-entry is hidden when everything is collapsed or when its chapter (the last level-0 row above) is folded.
    final visible = <int>[];
    int? chapter;
    for (final (i, r) in rows.indexed) {
      if (r.e.level == 0) chapter = r.id;
      final folded = r.e.level > 0 && (_collapsed || (chapter != null && _closed.contains(chapter)));
      if (q.isNotEmpty ? r.e.title.toLowerCase().contains(q) : (!folded || r.id == _open)) visible.add(i);
    }
    bool hasChildren(int i) => i + 1 < rows.length && rows[i + 1].e.level > rows[i].e.level;
    final canDrag = q.isEmpty && visible.length == rows.length;
    Widget row(int n) {
      final i = visible[n];
      final r = rows[i];
      final open = _open == r.id;
      final top = r.e.level == 0;
      return Padding(
        key: ValueKey('toc-row-${r.id}'),
        padding: EdgeInsetsDirectional.only(start: 18.0 * r.e.level, bottom: 8),
        child: Container(
          decoration: BoxDecoration(
            color: top ? c.card : c.surfaceContainer.withValues(alpha: .5),
            borderRadius: BorderRadius.circular(PRadius.card),
            border: open ? Border.all(color: c.brandStrong.withValues(alpha: .4)) : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (canDrag)
                    ReorderableDragStartListener(
                      index: n,
                      child: Semantics(
                        label: l.tocReorder,
                        child: SizedBox(
                          width: 32,
                          height: 44,
                          child: Icon(Icons.drag_indicator_rounded, size: top ? 20 : 16, color: c.outline),
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: 12),
                  if (top && hasChildren(i))
                    InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => setState(() => _closed.contains(r.id) ? _closed.remove(r.id) : _closed.add(r.id)),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(_closed.contains(r.id) ? Icons.chevron_right_rounded : Icons.expand_more_rounded, size: 18, color: c.textSecondary),
                      ),
                    ),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _open = open ? null : r.id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                        child: Text(
                          r.e.title.isEmpty ? '—' : r.e.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: (top ? PType.titleSm : PType.bodySm).copyWith(color: c.textPrimary),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: c.surfaceContainer, borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      context.l10n.pageShort('${r.e.page + 1}'),
                      style: PType.labelSm.copyWith(color: c.textSecondary, fontWeight: FontWeight.w600),
                    ),
                  ),
                  IconButton(
                    tooltip: l.tocBookmarkPage,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(marked.contains(r.e.page) ? Icons.star_rounded : Icons.star_outline_rounded, size: 18, color: marked.contains(r.e.page) ? c.iris : c.outlineVariant),
                    onPressed: () => ref.read(documentRepositoryProvider).toggleBookmark(doc.id, r.e.page + 1),
                  ),
                  IconButton(
                    tooltip: l.commonEdit,
                    visualDensity: VisualDensity.compact,
                    style: open ? IconButton.styleFrom(backgroundColor: c.surfaceContainer) : null,
                    icon: Icon(Icons.more_vert_rounded, size: 18, color: open ? c.brandInk : c.textSecondary),
                    onPressed: () => setState(() => _open = open ? null : r.id),
                  ),
                ],
              ),
              if (open) _editor(context, doc, i),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(l.tocOutline, style: PType.titleSm.copyWith(color: c.textPrimary)),
              ),
              if (rows.any((r) => r.e.level > 0))
                TextButton.icon(
                  onPressed: () => setState(() {
                    _collapsed = !_collapsed;
                    _closed.clear();
                  }),
                  icon: Icon(_collapsed ? Icons.unfold_more_rounded : Icons.unfold_less_rounded, size: 14),
                  label: Text(_collapsed ? l.tocExpandAll : l.tocCollapseAll),
                ),
            ],
          ),
        ),
        if (rows.isEmpty) ToolInfoCard(Icons.toc_rounded, l.tocEmpty) else if (visible.isEmpty) Text(l.tocNoMatch, style: PType.bodyMd.copyWith(color: c.textSecondary)),
        ReorderableListView.builder(
          proxyDecorator: pdfNovaLift(inset: const EdgeInsets.only(bottom: 8)),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: visible.length,
          itemBuilder: (context, n) => row(n),
          onReorderItem: (from, to) => setState(() => rows.insert(to, rows.removeAt(from))),
        ),
      ],
    );
  }

  Widget _bookmarks(BuildContext context, Document doc, List<Bookmark> marks) {
    final l = context.l10n;
    final c = context.pc;
    final q = _query.trim().toLowerCase();
    final shown = [
      for (final b in marks)
        if (q.isEmpty || b.label.toLowerCase().contains(q) || '${b.page}'.contains(q)) b,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PdfNovaCapsLabel(l.tocPageBookmarks),
        if (marks.isEmpty) ToolInfoCard(Icons.bookmark_border_rounded, l.tocNoBookmarks),
        for (final b in shown)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: PdfNovaCard(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
              child: Row(
                children: [
                  Icon(Icons.bookmark_rounded, color: c.brand, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      b.label.isEmpty ? l.commonPageOf(b.page, _pages) : b.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: PType.bodyMd.copyWith(color: c.textPrimary),
                    ),
                  ),
                  IconButton(tooltip: l.tocOpenPage, icon: const Icon(Icons.open_in_new_rounded), onPressed: () => context.push('/viewer?doc=${doc.id}&page=${b.page}')),
                  IconButton(
                    tooltip: l.tocAddToOutline,
                    icon: Icon(Icons.playlist_add_rounded, color: c.brand),
                    onPressed: _rows == null ? null : () => _add(b.label.isEmpty ? l.tocNewEntry(_rows!.length + 1) : b.label, b.page - 1),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        if (_rows == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_rows == null) {
              _rows = [];
              _load(doc, password).catchError((Object e) {
                if (mounted) showPdfNovaSnack(this.context, failureMessage(l, e));
              });
            }
          });
        }
        final rows = _rows ?? const <_TocRow>[];
        final marks = ref.watch(_tocBookmarksProvider(doc.id)).value ?? const <Bookmark>[];
        final marked = {for (final b in marks) b.page - 1}; // bookmarks are 1-based, outline pages 0-based
        final c = context.pc;
        return ToolScaffold(
          toolId: 'toc',
          unsavedChanges: _rows != null && _tocSig(_rows!) != _loadedToc,
          title: l.toolToc,
          actionLabel: l.tocAction,
          actionIcon: Icons.check_rounded,
          run: (progress) async {
            progress.indeterminate(null);
            final bytes = await writeToc(await File(doc.path).readAsBytes(), [for (final r in rows) r.e], password: password);
            return ToolOutput([ToolResultFile(name: '${_base(doc)} edited.pdf', sourceType: SourceType.edited, bytes: bytes)]);
          },
          body: ListView(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.card(c)),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: Icon(Icons.description_outlined, size: 22, color: c.brandInk),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doc.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.titleSm.copyWith(color: c.textPrimary),
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: l.commonPages(_pages)),
                                const TextSpan(text: '  •  '),
                                TextSpan(
                                  text: l.tocChapters(rows.where((r) => r.e.level == 0).length),
                                  style: TextStyle(color: c.brandInk, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            style: PType.bodySm.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    Material(
                      color: c.surfaceContainer.withValues(alpha: .6),
                      borderRadius: BorderRadius.circular(PRadius.sm),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(PRadius.sm),
                        onTap: _rows == null ? null : () => _add(l.tocNewEntry(rows.length + 1), rows.isEmpty ? 0 : rows.last.e.page),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_rounded, size: 16, color: c.brandInk),
                              const SizedBox(width: 2),
                              Text(l.tocAddShort, style: PType.labelMd.copyWith(color: c.brandInk)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              StitchSegmented<bool>(
                value: _bookmarksTab,
                onChanged: (v) => setState(() => _bookmarksTab = v),
                segments: [
                  (value: false, label: '${l.tocOutlineShort} (${rows.length})', icon: Icons.bookmarks_outlined),
                  (value: true, label: '${l.tocPageBookmarks} (${marks.length})', icon: Icons.star_outline_rounded),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: l.tocSearchHint,
                  prefixIcon: Icon(Icons.search_rounded, size: 20, color: c.textSecondary),
                ),
              ),
              if (_bookmarksTab) _bookmarks(context, doc, marks) else _outline(context, doc, marked),
              const SizedBox(height: PSpace.sm),
              if (!_bookmarksTab) ...[
                PdfNovaSecondaryButton(
                  label: _detecting ? l.tocDetecting : l.tocDetect,
                  icon: Icons.auto_awesome_outlined,
                  onPressed: _rows == null || _detecting ? null : () => _detect(doc, password),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _rows == null ? null : () => _add(l.tocNewEntry(rows.length + 1), rows.isEmpty ? 0 : rows.last.e.page),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l.tocAdd),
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
// Letterhead

enum _LhSource { header, frame, pdf, image, design }

/// Stitch "Letterhead & Frame" tab (design_reference/v2/stamps_letterhead.png): built-in letterheads (a header
/// banner with the organisation's name, a geometric frame) or the user's own letterhead PDF / picture, placed behind
/// the content of each page.
class LetterheadScreen extends ConsumerStatefulWidget {
  const LetterheadScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<LetterheadScreen> createState() => _LetterheadScreenState();
}

class _LetterheadScreenState extends ConsumerState<LetterheadScreen> {
  _LhSource _source = _LhSource.header;
  Document? _pdf;
  String? _image; // picked picture (private copy)
  String? _imageName;
  MyDesign? _design; // from My designs (Pro, round 8 #63)
  bool _firstOnly = false;
  final _org = TextEditingController();
  final _tagline = TextEditingController();
  int _color = 0xFF3525CD;
  int _page = 0; // previewed page
  // Live preview (owner, round 8 #48): the real letterhead page (generated, or the chosen PDF) drawn behind the page.
  PdfDocument? _lhDoc;
  Object? _lhWanted;
  Timer? _lhTimer;

  @override
  void dispose() {
    _org.dispose();
    _tagline.dispose();
    _lhTimer?.cancel();
    _lhDoc?.dispose();
    super.dispose();
  }

  /// What the preview's letterhead layer is made from; a change rebuilds it (debounced while typing).
  Object get _lhKey => (_source, _org.text.trim(), _tagline.text.trim(), _color, _pdf?.path, _design?.id);

  Future<void> _loadLetterhead(Object key, PdfPage first) async {
    PdfDocument? next;
    try {
      switch (_source) {
        case _LhSource.header || _LhSource.frame:
          final bytes = await generateLetterhead(
            _source == _LhSource.header ? LetterheadStyle.header : LetterheadStyle.frame,
            await Fonts.load(),
            width: first.width,
            height: first.height,
            title: _org.text.trim(),
            subtitle: _tagline.text.trim(),
            color: _color,
          );
          next = await PdfDocument.openData(bytes);
        case _LhSource.pdf:
          // A protected letterhead asks for its password when applied; the preview shows the page alone.
          if (_pdf != null && !_pdf!.encrypted) next = await PdfDocument.openFile(_pdf!.path);
        case _LhSource.design:
          if (_design != null) next = await PdfDocument.openFile(_design!.path);
        case _LhSource.image:
          break;
      }
    } on Object {
      next = null; // an unreadable letterhead: the page alone (applying reports the real error)
    }
    if (!mounted || key != _lhWanted) {
      await next?.dispose();
      return;
    }
    final old = _lhDoc;
    setState(() => _lhDoc = next);
    await old?.dispose();
  }

  /// The page as it will look: letterhead behind (scaled to the page width, from the top, like the export), the
  /// page's own content drawn over it on a transparent background.
  Widget _letterheadPreview(PdfDocument pdf) {
    final page = pdf.pages[_page];
    final lh = _lhDoc;
    final behind = _firstOnly && _page > 0
        ? null
        : switch (_source) {
            _LhSource.image => _image == null ? null : Image.file(File(_image!), width: double.infinity, fit: BoxFit.fitWidth, alignment: Alignment.topCenter),
            _ when lh != null && lh.pages.isNotEmpty => AspectRatio(
              aspectRatio: lh.pages.first.width / lh.pages.first.height,
              child: PdfPageView(document: lh, pageNumber: 1, maximumDpi: 150, decoration: const BoxDecoration()),
            ),
            _ => null,
          };
    return PinchZoomArea(
      child: Center(
        child: AspectRatio(
          aspectRatio: page.width / page.height,
          child: DecoratedBox(
            key: const ValueKey('letterhead-preview'),
            decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.md(context.pc)),
            child: ClipRect(
              child: Stack(
                children: [
                  if (behind != null) Positioned.fill(child: Align(alignment: Alignment.topCenter, child: behind)),
                  Positioned.fill(child: _ClearPage(page: page)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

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
        _source = _LhSource.image;
      });
    }
  }

  bool get _ready => switch (_source) {
    _LhSource.header => _org.text.trim().isNotEmpty,
    _LhSource.frame => true,
    _LhSource.pdf => _pdf != null,
    _LhSource.image => _image != null,
    _LhSource.design => _design != null,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    Widget option(_LhSource? s, IconData icon, String title, String sub, {VoidCallback? onTap, Widget? badge}) {
      final on = s != null && _source == s;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: on ? c.brandTint.withValues(alpha: .5) : c.container,
          borderRadius: BorderRadius.circular(PRadius.card),
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.card),
            onTap: onTap ?? () => setState(() => _source = s!),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.card,
                      borderRadius: BorderRadius.circular(PRadius.sm),
                      border: Border.all(color: c.border),
                    ),
                    child: Icon(icon, size: 20, color: on ? c.brandInk : c.textSecondary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ?badge,
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: PType.titleSm.copyWith(color: c.textPrimary),
                        ),
                        Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                      ],
                    ),
                  ),
                  Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: on ? c.brandInk : c.outlineVariant),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => PdfDocLoader(
        path: doc.path,
        password: password,
        builder: (context, pdf) {
          _page = _page.clamp(0, pdf.pages.length - 1);
          final key = _lhKey;
          if (key != _lhWanted) {
            _lhWanted = key;
            _lhTimer?.cancel();
            _lhTimer = Timer(const Duration(milliseconds: 250), () => _loadLetterhead(key, pdf.pages.first));
          }
          return ToolScaffold(
            toolId: 'letterhead',
            unsavedChanges: _pdf != null || _image != null || _design != null || _org.text.trim().isNotEmpty || _tagline.text.trim().isNotEmpty,
            title: l.toolLetterhead,
            actionLabel: l.letterheadAction,
            actionIcon: Icons.branding_watermark_outlined,
            canRun: _ready,
            dirty: _ready, // nothing to apply until a letterhead is chosen or named (owner, round 8 #4, round 9 #6)
            focusable: true,
            run: (progress) async {
              progress.indeterminate(null);
              String? lp;
              Uint8List? letterhead;
              switch (_source) {
                case _LhSource.pdf:
                  if (_pdf!.encrypted) {
                    if (!context.mounted) throw const PdfNovaFailure(FailureKind.cancelled);
                    lp = await askPdfPassword(context, _pdf!.path);
                    if (lp == null) throw const PdfNovaFailure(FailureKind.cancelled);
                  }
                  letterhead = await File(_pdf!.path).readAsBytes();
                case _LhSource.header || _LhSource.frame:
                  final src = await openForProcessing(doc.path, password: password);
                  final (w, h) = (src.pages.first.width, src.pages.first.height);
                  await src.dispose();
                  letterhead = await generateLetterhead(
                    _source == _LhSource.header ? LetterheadStyle.header : LetterheadStyle.frame,
                    await Fonts.load(),
                    width: w,
                    height: h,
                    title: _org.text.trim(),
                    subtitle: _tagline.text.trim(),
                    color: _color,
                  );
                case _LhSource.design:
                  letterhead = await File(_design!.path).readAsBytes();
                case _LhSource.image:
                  break;
              }
              final bytes = await addLetterhead(
                doc.path,
                letterheadPdf: letterhead,
                letterheadPassword: lp,
                imageBytes: _source == _LhSource.image ? await File(_image!).readAsBytes() : null,
                firstPageOnly: _firstOnly,
                password: password,
              );
              return ToolOutput([ToolResultFile(name: '${_base(doc)} letterhead.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            // Live preview first (side page navigation on the canvas), settings below (owner, round 9 #2–5).
            body: PreviewFirstLayout(
              page: _page,
              count: pdf.pages.length,
              onPage: (v) => setState(() => _page = v),
              preview: _letterheadPreview(pdf),
              settings: [
                ToolDocHeader(doc: doc),
                const SizedBox(height: PSpace.md),
                PdfNovaSegmented<int>(
                  value: 1,
                  onChanged: (v) {
                    if (v == 0) context.pushReplacement('/design?type=stamp&doc=${doc.id}');
                  },
                  segments: [(value: 0, label: l.designAuditStamps, icon: Icons.approval_outlined), (value: 1, label: l.designLetterheadFrame, icon: Icons.branding_watermark_outlined)],
                ),
                const SizedBox(height: PSpace.md),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.palette_outlined, size: 18, color: c.brandInk),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(l.letterheadPreset, style: PType.titleSm.copyWith(color: c.textPrimary)),
                          ),
                          if (_ready)
                            StitchPill(_firstOnly ? l.letterheadAppliedFirst : l.letterheadAppliedAll, icon: Icons.check_rounded, color: c.successOn, background: c.successTint.withValues(alpha: .5)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      option(_LhSource.header, Icons.view_day_outlined, l.letterheadHeader, l.letterheadHeaderSub),
                      if (_source == _LhSource.header) ...[
                        TextField(
                          controller: _org,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(hintText: l.letterheadOrgHint, prefixIcon: const Icon(Icons.apartment_rounded, size: 18)),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _tagline,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(hintText: l.letterheadTaglineHint, prefixIcon: const Icon(Icons.short_text_rounded, size: 18)),
                        ),
                        const SizedBox(height: 8),
                      ],
                      option(_LhSource.frame, Icons.crop_free_rounded, l.letterheadFrame, l.letterheadFrameSub),
                      if (_source == _LhSource.header || _source == _LhSource.frame) ...[
                        // The app's shared compact colour row + "More colours" (owner, round 8 #11, round 9 #13).
                        colorSwatches(context, _color, (v) => setState(() => _color = v), palette: const [0xFF3525CD, 0xFF171B26, 0xFF059669, 0xFFDC2626, 0xFF6B7280]),
                        const SizedBox(height: 10),
                      ],
                      option(
                        _LhSource.pdf,
                        Icons.picture_as_pdf_outlined,
                        _pdf?.displayName ?? l.letterheadChoosePdf,
                        l.letterheadPdfSub,
                        onTap: () async {
                          final picked = await pickDocuments(context, ref);
                          if (picked.isNotEmpty) {
                            setState(() {
                              _pdf = picked.first;
                              _source = _LhSource.pdf;
                            });
                          }
                        },
                      ),
                      option(_LhSource.image, Icons.image_outlined, _imageName ?? l.letterheadChooseImage, l.letterheadImageSub, onTap: _image == null ? _pickImage : null),
                      // Pro: a letterhead saved in My designs (Free: the Pro offer).
                      option(
                        _LhSource.design,
                        Icons.collections_bookmark_outlined,
                        _design?.name ?? l.myDesigns,
                        l.letterheadMyDesignSub,
                        badge: ref.watch(isPremiumProvider) ? null : const PdfNovaTierPill(pro: true, label: 'PRO'),
                        onTap: () async {
                          if (!ref.read(isPremiumProvider)) return showMyDesignsProOffer(context);
                          final d = await context.push<MyDesign>('/create/designs?pick=1');
                          if (d != null && mounted) {
                            setState(() {
                              _design = d;
                              _source = _LhSource.design;
                            });
                          }
                        },
                      ),
                      option(
                        null,
                        Icons.water_drop_outlined,
                        l.letterheadWatermark,
                        l.letterheadWatermarkSub,
                        badge: Text(l.toolWatermark.toUpperCase(), style: PType.micro.copyWith(color: c.brandInk)),
                        onTap: () => context.pushReplacement('/design?type=watermark&doc=${doc.id}'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: PSpace.md),
                PdfNovaSwitchRow(title: l.letterheadFirstOnly, value: _firstOnly, onChanged: (v) => setState(() => _firstOnly = v)),
                const SizedBox(height: PSpace.sm),
                PdfNovaNoteCard(title: l.toolLetterhead, body: l.letterheadInfo, icon: Icons.info_outline_rounded),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// A page drawn on a transparent background (its content only), so what lies behind it shows through where the
/// page itself paints nothing, as a letterhead placed behind the content does in the saved PDF.
class _ClearPage extends StatefulWidget {
  const _ClearPage({required this.page});
  final PdfPage page;
  @override
  State<_ClearPage> createState() => _ClearPageState();
}

class _ClearPageState extends State<_ClearPage> {
  ui.Image? _image;
  Size? _size;

  @override
  void didUpdateWidget(_ClearPage old) {
    super.didUpdateWidget(old);
    if (old.page != widget.page) _size = null;
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Future<void> _render(Size size) async {
    if (size.isEmpty || size == _size) return;
    _size = size;
    final page = widget.page;
    final shot = await page.render(fullWidth: size.width, fullHeight: size.height, backgroundColor: 0x00000000);
    if (shot == null) return;
    try {
      final image = await shot.createImage();
      if (!mounted || size != _size || page != widget.page) {
        image.dispose();
        return;
      }
      final old = _image;
      setState(() => _image = image);
      old?.dispose();
    } finally {
      shot.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Up to 200 dpi, like the other page previews.
      final k = math.min(MediaQuery.devicePixelRatioOf(context), 200 / 72 * widget.page.width / math.max(1, box.maxWidth));
      _render(Size((box.maxWidth * k).roundToDouble(), (box.maxHeight * k).roundToDouble()));
      return RawImage(image: _image, fit: BoxFit.fill);
    },
  );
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
/// Find and replace

enum _ReplaceScope { all, current, pages }

typedef _Hit = ({int page, Rect rect, String before, String match, String after});

/// Stitch "Find & Replace" (design_reference/v2/find_replace.png): document card, Find / Replace card with case chips
/// and a 2 × 2 grid of search parameters, the page preview (highlighted original or replaced text, match stepping),
/// the scope of replacement with occurrences by page, and "Review Each" / "Replace All" at the bottom. Matches are
/// counted as you type; text runs keep their font, size and colour; the original stays untouched.
class FindReplaceScreen extends ConsumerStatefulWidget {
  const FindReplaceScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<FindReplaceScreen> createState() => _FindReplaceScreenState();
}

class _FindReplaceScreenState extends ConsumerState<FindReplaceScreen> {
  final _find = TextEditingController(), _replace = TextEditingController(), _range = TextEditingController();
  bool _matchCase = false, _wholeWord = false, _regex = false, _comments = false, _searching = false, _showReplaced = false;
  bool _badPattern = false;
  ReplaceCase _case = ReplaceCase.matchOriginal;
  _ReplaceScope _scope = _ReplaceScope.all;
  ({int found, int replaceable, List<int> pages})? _matches;
  int _commentCount = 0;
  List<_Hit> _hits = const [];
  int _current = 0;
  Timer? _debounce;
  int _generation = 0;
  final _previewKey = GlobalKey();

  @override
  void dispose() {
    _debounce?.cancel();
    _find.dispose();
    _replace.dispose();
    _range.dispose();
    super.dispose();
  }

  /// Search again shortly after typing stops or an option changes.
  void _changed(Document doc, String? password, PdfDocument pdf) {
    _debounce?.cancel();
    _generation++; // a search still running for the previous text drops its results
    setState(() {
      _matches = null;
      _hits = const [];
      _current = 0;
      _commentCount = 0;
      _badPattern = false;
    });
    if (_find.text.isEmpty) return;
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(doc, password, pdf));
  }

  Future<void> _search(Document doc, String? password, PdfDocument pdf) async {
    if (_find.text.isEmpty) return;
    final gen = ++_generation;
    RegExp re;
    try {
      re = findPattern(_find.text, matchCase: _matchCase, wholeWord: _wholeWord, regex: _regex);
    } on FormatException {
      setState(() => _badPattern = true);
      return;
    }
    setState(() => _searching = true);
    try {
      final hits = <_Hit>[];
      for (final (i, page) in pdf.pages.indexed) {
        final text = await page.loadStructuredText();
        final size = Size(page.width, page.height);
        final full = text.fullText;
        await for (final m in text.allMatches(re)) {
          Rect? r;
          for (final f in m.enumerateFragmentBoundingRects()) {
            final fr = f.bounds.toRect(page: page, scaledPageSize: size);
            r = r == null ? fr : r.expandToInclude(fr);
          }
          if (r == null) continue;
          hits.add((
            page: i,
            rect: r,
            before: full.substring(math.max(0, m.start - 60), m.start).replaceAll(RegExp(r'\s+'), ' '),
            match: full.substring(m.start, m.end),
            after: full.substring(m.end, math.min(full.length, m.end + 60)).replaceAll(RegExp(r'\s+'), ' '),
          ));
        }
      }
      final counts = await findMatches(doc.path, _find.text, matchCase: _matchCase, wholeWord: _wholeWord, regex: _regex, password: password);
      final comments = _comments ? (await commentMatches(await File(doc.path).readAsBytes(), re.pattern, caseSensitive: _matchCase, password: password)).count : 0;
      if (mounted && gen == _generation) {
        setState(() {
          _hits = hits;
          _matches = counts;
          _commentCount = comments;
          _current = 0;
        });
      }
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(context.l10n, e));
    } finally {
      if (mounted && gen == _generation) setState(() => _searching = false);
    }
  }

  Set<int>? _rangePages(int count) {
    try {
      return {for (final n in parsePageSelection(_range.text, count)) n - 1};
    } on FormatException {
      return null;
    }
  }

  Widget _pageImage(PdfDocument pdf) {
    final c = context.pc;
    final hit = _hits[_current];
    final page = pdf.pages[hit.page];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 320),
      child: Center(
        child: AspectRatio(
          aspectRatio: page.width / page.height,
          child: LayoutBuilder(
            builder: (context, box) {
              final k = box.maxWidth / page.width;
              Rect scaled(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k).inflate(1.5);
              return Stack(
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4), boxShadow: PShadow.card(c)),
                      child: PdfPageView(document: pdf, pageNumber: hit.page + 1, maximumDpi: 150),
                    ),
                  ),
                  for (final (i, h) in _hits.indexed)
                    if (h.page == hit.page)
                      Positioned.fromRect(
                        rect: scaled(h.rect),
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDE68A).withValues(alpha: i == _current ? .7 : .45),
                              border: i == _current ? Border.all(color: c.brand.withValues(alpha: .9), width: 2) : null,
                            ),
                          ),
                        ),
                      ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// The match in its sentence: amber highlight (Stitch), with the replacement shown above it or in its place.
  Widget _contextText() {
    final c = context.pc;
    final hit = _hits[_current];
    final replaced = adaptCase(hit.match, _replace.text, _case);
    return Text.rich(
      TextSpan(
        style: PType.bodySm.copyWith(color: c.textSecondary, height: 1.6),
        children: [
          TextSpan(text: '…${hit.before}'),
          if (_showReplaced)
            TextSpan(
              text: replaced,
              style: TextStyle(color: c.successOn, backgroundColor: c.successTint, fontWeight: FontWeight.w600),
            )
          else ...[
            TextSpan(
              text: ' ${hit.match} ',
              style: const TextStyle(color: Color(0xFF451A03), backgroundColor: Color(0xFFFDE68A), fontWeight: FontWeight.w600),
            ),
            if (_replace.text.isNotEmpty)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xFF283044), borderRadius: BorderRadius.circular(6)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.arrow_forward_rounded, size: 12, color: Color(0xFF68DBA9)),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          replaced,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PType.labelSm.copyWith(color: const Color(0xFFEEF0FF)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
          TextSpan(text: '${hit.after}…'),
        ],
      ),
    );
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
          final m = _matches;
          final hits = _hits;
          final count = pdf.pages.length;
          final byPage = <int, int>{};
          for (final h in hits) {
            byPage[h.page] = (byPage[h.page] ?? 0) + 1;
          }
          final rangePages = _scope == _ReplaceScope.pages ? _rangePages(count) : null;
          final rangeError = _scope == _ReplaceScope.pages && _range.text.trim().isNotEmpty && rangePages == null;
          final inRange = rangePages == null ? 0 : hits.where((h) => rangePages.contains(h.page)).length;
          final canRun =
              hits.isNotEmpty &&
              switch (_scope) {
                _ReplaceScope.all => (m?.replaceable ?? 0) > 0,
                _ReplaceScope.current => true,
                _ReplaceScope.pages => inRange > 0,
              };
          void changed() => _changed(doc, password, pdf);
          Widget card(List<Widget> children, {double gap = 12}) => Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(16), boxShadow: PShadow.card(c)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, w) in children.indexed) ...[if (i > 0) SizedBox(height: gap), w],
              ],
            ),
          );
          Widget param(String label, bool on, VoidCallback onTap) => Semantics(
            button: true,
            toggled: on,
            label: label,
            excludeSemantics: true,
            onTap: onTap,
            child: Material(
              color: on ? c.brandStrong : c.container,
              borderRadius: BorderRadius.circular(PRadius.input),
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(PRadius.input),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 40),
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: PType.labelSm.copyWith(color: on ? Colors.white : c.textSecondary, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Icon(on ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 18, color: on ? Colors.white : c.textSecondary.withValues(alpha: .4)),
                    ],
                  ),
                ),
              ),
            ),
          );
          Widget scopeRow(_ReplaceScope s, String title, String subtitle, IconData icon, {String? badge}) {
            final on = _scope == s;
            return Semantics(
              button: true,
              selected: on,
              child: Material(
                color: on ? c.brandTint.withValues(alpha: .4) : c.card,
                borderRadius: BorderRadius.circular(PRadius.input),
                child: InkWell(
                  onTap: () => setState(() => _scope = s),
                  borderRadius: BorderRadius.circular(PRadius.input),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(color: on ? c.brandStrong : c.surfaceContainer, shape: BoxShape.circle),
                          child: on
                              ? Center(
                                  child: Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    title,
                                    style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: on ? FontWeight.w600 : FontWeight.w500),
                                  ),
                                  if (badge != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                      decoration: BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.pill)),
                                      child: Text(
                                        badge.toUpperCase(),
                                        style: PType.labelSm.copyWith(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: .6),
                                      ),
                                    ),
                                ],
                              ),
                              Text(subtitle, style: PType.bodySm.copyWith(color: c.textSecondary)),
                            ],
                          ),
                        ),
                        Icon(icon, size: 20, color: on ? c.brandInk : c.textSecondary),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          final findField = TextField(
            controller: _find,
            textInputAction: TextInputAction.search,
            style: PType.bodyMd.copyWith(color: c.textPrimary),
            decoration: InputDecoration(
              isDense: true,
              hintText: l.findLabel,
              prefixIcon: Icon(Icons.search_rounded, size: 20, color: c.textSecondary),
              suffixIcon: _find.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                      icon: Icon(Icons.close_rounded, size: 18, color: c.textSecondary),
                      onPressed: () {
                        _find.clear();
                        changed();
                      },
                    ),
              errorText: _badPattern ? l.findRegexInvalid : null,
            ),
            onChanged: (_) => changed(),
            onSubmitted: (_) {
              _debounce?.cancel();
              _search(doc, password, pdf);
            },
          );
          final replaceField = TextField(
            controller: _replace,
            style: PType.bodyMd.copyWith(color: c.textPrimary),
            decoration: InputDecoration(
              isDense: true,
              hintText: l.replaceLabel,
              prefixIcon: Icon(Icons.find_replace_rounded, size: 20, color: c.iris),
            ),
            onChanged: (_) => setState(() {}),
          );
          Widget fieldLabel(String text, {Widget? trailing}) => Row(
            children: [
              Expanded(
                child: Text(text, style: PType.labelMd.copyWith(color: c.textSecondary)),
              ),
              ?trailing,
            ],
          );

          return ToolScaffold(
            toolId: 'find_replace',
            unsavedChanges: _find.text.trim().isNotEmpty,
            title: l.toolFindReplace,
            actionLabel: switch (_scope) {
              _ReplaceScope.all => l.replaceActionAll(m?.replaceable ?? 0),
              _ReplaceScope.current => l.replaceActionCurrent,
              _ReplaceScope.pages => l.replaceActionPages(inRange),
            },
            actionIcon: Icons.published_with_changes_rounded,
            canRun: canRun,
            secondaryAction: (
              label: l.findReviewEach,
              icon: Icons.rule_rounded,
              onPressed: hits.isEmpty
                  ? null
                  : () {
                      // Step through the matches one by one: current-match scope, preview in view.
                      setState(() => _scope = _ReplaceScope.current);
                      final ctx = _previewKey.currentContext;
                      if (ctx != null) Scrollable.ensureVisible(ctx, duration: PMotion.of(ctx, PMotion.base));
                    },
            ),
            confirm: _scope == _ReplaceScope.current
                ? null
                : () => showPdfNovaConfirm(
                    context,
                    title: l.replaceConfirmTitle(_scope == _ReplaceScope.all ? m!.replaceable : inRange),
                    message: l.replaceConfirmBody(_scope == _ReplaceScope.all ? byPage.length : rangePages!.intersection(byPage.keys.toSet()).length),
                    confirmLabel: l.replaceConfirmAction,
                    icon: Icons.find_replace_rounded,
                  ),
            run: (progress) async {
              progress.indeterminate(null);
              final hit = hits[_current];
              final onPages = _scope == _ReplaceScope.pages ? rangePages : null;
              final res = await replaceTextCounted(
                doc.path,
                _find.text,
                _replace.text,
                matchCase: _matchCase,
                wholeWord: _wholeWord,
                regex: _regex,
                caseMode: _case,
                pages: onPages,
                only: _scope == _ReplaceScope.current ? (page: hit.page, rect: hit.rect) : null,
                password: password,
              );
              var bytes = res.pdf;
              var commentsReplaced = 0;
              if (_comments && _scope != _ReplaceScope.current) {
                final pattern = findPattern(_find.text, matchCase: _matchCase, wholeWord: _wholeWord, regex: _regex).pattern, with0 = _replace.text, mode = _case;
                final r = await commentMatches(bytes, pattern, caseSensitive: _matchCase, replace: (match) => adaptCase(match, with0, mode), pages: onPages);
                if (r.bytes != null) bytes = r.bytes!;
                commentsReplaced = r.count;
              }
              // The real count: a match split across two text runs is not replaced.
              final replaced = res.count;
              if (replaced == 0 && commentsReplaced == 0) throw const PdfNovaFailure(FailureKind.noTextFound, detail: 'nothing replaced');
              return ToolOutput(
                [ToolResultFile(name: '${_base(doc)} edited.pdf', sourceType: SourceType.edited, bytes: bytes)],
                details: (context, _) => Padding(
                  padding: const EdgeInsets.only(top: PSpace.md),
                  child: ToolInfoCard(Icons.check_circle_outline_rounded, [l.replaceDone(replaced), if (commentsReplaced > 0) l.findCommentsCount(commentsReplaced)].join(' · ')),
                ),
              );
            },
            body: ListView(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, 8, PSpace.margin, 24),
              children: [
                ToolDocHeader(doc: doc, status: m == null ? null : l.findIndexed, statusTone: TagTone.success),
                const SizedBox(height: 12),
                card([
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      fieldLabel(
                        l.findLabel,
                        trailing: _searching
                            ? const SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2))
                            : m == null
                            ? null
                            : Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.pill)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        hits.isEmpty ? l.findNone : l.findCount(hits.length, byPage.length),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                      const SizedBox(height: 4),
                      findField,
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      fieldLabel(l.replaceLabel),
                      const SizedBox(height: 4),
                      replaceField,
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final (mode, label) in [
                            (ReplaceCase.matchOriginal, l.replaceCaseMatch),
                            (ReplaceCase.asTyped, l.replaceCaseAsTyped),
                            (ReplaceCase.upper, l.replaceCaseUpper),
                            (ReplaceCase.title, l.replaceCaseTitle),
                          ])
                            Semantics(
                              button: true,
                              selected: _case == mode,
                              child: Material(
                                color: _case == mode ? c.containerHigh : c.surfaceContainer,
                                borderRadius: BorderRadius.circular(PRadius.sm),
                                child: InkWell(
                                  onTap: () => setState(() => _case = mode),
                                  borderRadius: BorderRadius.circular(PRadius.sm),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    child: Text(
                                      label,
                                      style: PType.labelSm.copyWith(color: _case == mode ? c.textPrimary : c.textSecondary, fontWeight: _case == mode ? FontWeight.w600 : FontWeight.w500),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.findSearchParams.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
                      const SizedBox(height: 6),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 6,
                        childAspectRatio: 4.1 / MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.6),
                        children: [
                          param(l.findWholeWord, _wholeWord, () {
                            _wholeWord = !_wholeWord;
                            changed();
                          }),
                          param(l.matchCase, _matchCase, () {
                            _matchCase = !_matchCase;
                            changed();
                          }),
                          param(l.findRegex, _regex, () {
                            _regex = !_regex;
                            changed();
                          }),
                          param(l.findIncludeComments, _comments, () {
                            _comments = !_comments;
                            changed();
                          }),
                        ],
                      ),
                    ],
                  ),
                ]),
                if (m != null && hits.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  if (m.replaceable < m.found) ...[ToolInfoCard(Icons.info_outline_rounded, l.findSplit(m.found - m.replaceable), color: c.warning), const SizedBox(height: 12)],
                  KeyedSubtree(
                    key: _previewKey,
                    child: card(gap: 8, [
                      Row(
                        children: [
                          Text(l.findPagePreview, style: PType.titleSm.copyWith(color: c.textPrimary)),
                          const SizedBox(width: 6),
                          StitchBadge(l.commonPageOf(hits[_current].page + 1, count), tone: StitchBadgeTone.neutral),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(color: c.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.pill)),
                                child: Text(
                                  _showReplaced ? l.findCurrentReplaced : l.findCurrentOriginal,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PType.labelSm.copyWith(color: c.textSecondary),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      StitchSegmented<bool>(
                        value: _showReplaced,
                        onChanged: (v) => setState(() => _showReplaced = v),
                        segments: [(value: false, label: l.findShowOriginal, icon: null), (value: true, label: l.findShowReplaced, icon: null)],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: c.canvas, borderRadius: BorderRadius.circular(PRadius.input)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsetsDirectional.fromSTEB(12, 2, 4, 2),
                              decoration: BoxDecoration(color: c.card.withValues(alpha: .9), borderRadius: BorderRadius.circular(PRadius.input), boxShadow: PShadow.card(c)),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(color: c.brandStrong, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      l.findMatchOf(_current + 1, hits.length),
                                      style: PType.labelSm.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: l.findPrev,
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(Icons.keyboard_arrow_up_rounded, color: c.textSecondary),
                                    onPressed: _current > 0 ? () => setState(() => _current--) : null,
                                  ),
                                  IconButton(
                                    tooltip: l.findNext,
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(Icons.keyboard_arrow_down_rounded, color: c.textSecondary),
                                    onPressed: _current < hits.length - 1 ? () => setState(() => _current++) : null,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            _contextText(),
                            const SizedBox(height: 8),
                            _pageImage(pdf),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(l.findMatchOf(_current + 1, hits.length), style: PType.labelSm.copyWith(color: c.textSecondary.withValues(alpha: .75))),
                          ),
                          Text(l.commonPageOf(hits[_current].page + 1, count), style: PType.labelSm.copyWith(color: c.textSecondary)),
                        ],
                      ),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  card([
                    Row(
                      children: [
                        Expanded(
                          child: Text(l.replaceScope, style: PType.titleSm.copyWith(color: c.textPrimary)),
                        ),
                        Text(l.replaceBatch, style: PType.labelSm.copyWith(color: c.brandInk)),
                      ],
                    ),
                    Column(
                      children: [
                        scopeRow(_ReplaceScope.all, l.replaceScopeAll, l.findCount(m.replaceable, byPage.length), Icons.auto_fix_high_rounded, badge: l.replaceRecommended),
                        const SizedBox(height: 6),
                        scopeRow(_ReplaceScope.current, l.replaceScopeCurrent, '${l.findMatchOf(_current + 1, hits.length)} • ${l.commonPageN(hits[_current].page + 1)}', Icons.pin_drop_outlined),
                        const SizedBox(height: 6),
                        scopeRow(_ReplaceScope.pages, l.replaceScopePages, l.replaceScopePagesSub, Icons.layers_outlined),
                        if (_scope == _ReplaceScope.pages) ...[
                          const SizedBox(height: 8),
                          TextField(
                            controller: _range,
                            keyboardType: TextInputType.visiblePassword,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-5, 12', errorText: rangeError ? l.rangeSyntax : null),
                          ),
                        ],
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: c.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.input)),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_box_rounded, size: 20, color: c.brandInk),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.findBackupTitle,
                                  style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 2),
                                Text(l.originalsUntouched, style: PType.bodySm.copyWith(color: c.textSecondary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_comments && _commentCount > 0) ToolInfoCard(Icons.comment_outlined, l.findCommentsCount(_commentCount)),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l.findByPage.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
                        const SizedBox(height: 6),
                        for (final e in byPage.entries) ...[
                          Builder(
                            builder: (context) {
                              final on = hits[_current].page == e.key;
                              final first = hits.firstWhere((h) => h.page == e.key);
                              return Material(
                                color: c.container,
                                borderRadius: BorderRadius.circular(PRadius.sm),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(PRadius.sm),
                                  onTap: () => setState(() => _current = hits.indexWhere((h) => h.page == e.key)),
                                  child: Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Row(
                                      children: [
                                        Container(
                                          constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                                          padding: const EdgeInsets.symmetric(horizontal: 4),
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(color: on ? c.brandStrong : c.surfaceContainer, borderRadius: BorderRadius.circular(4)),
                                          child: Text(
                                            'P${e.key + 1}',
                                            style: PType.labelSm.copyWith(color: on ? Colors.white : c.textPrimary, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '${first.before.trim()} ${first.match}'.trim(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: PType.bodySm.copyWith(color: c.textPrimary, fontWeight: on ? FontWeight.w600 : FontWeight.w500),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(color: on ? c.brandStrong : c.containerHigh, borderRadius: BorderRadius.circular(4)),
                                          child: Text(
                                            l.findPageMatches(e.value),
                                            style: PType.labelSm.copyWith(color: on ? Colors.white : c.textPrimary, fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 6),
                        ],
                      ],
                    ),
                  ]),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
