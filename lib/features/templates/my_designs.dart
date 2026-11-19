import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' show PdfPageFormat;
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';
import 'package:uuid/uuid.dart';

import '../../core/conversion/conversion_provider.dart' show DocFormat, LocalOfficeConversionProvider;
import '../../core/design_system/design_system.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/files/document_repository.dart' show DocumentRepository;
import '../../core/pdf/pdf_ops.dart' show renderPageBgra;
import '../../core/pdf/pdf_tools.dart' show addLetterhead;
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import 'template_catalog.dart';
import '../../core/pdf/image_pdf.dart' show decodeImageChecked;

/// Pro (round 8 #63): the user's own designs (a letterhead or page background from a PDF, a picture or a Word
/// document), kept on the phone and used like the built-in templates: Create PDF draws a template's editable fields
/// over the design, Letterhead places it behind a document's pages. A design is `<id>.pdf` (its first page is the
/// design) + `<id>.json` (name, and where text fits on it: [top] / [bottom]).
class MyDesign {
  const MyDesign({required this.id, required this.name, required this.path, required this.createdAt, this.top = defaultTop, this.bottom = defaultBottom});
  final String id;
  final String name;
  final String path;
  final DateTime createdAt;

  /// Where a template's text goes on an A4 page over this design: points from the top and from the bottom edge
  /// (the design's largest blank band, see [contentArea]).
  final double top, bottom;

  static const defaultTop = 40.0, defaultBottom = 44.0; // the templates' own margins

  Map<String, Object?> toJson() => {'id': id, 'name': name, 'createdAt': createdAt.toIso8601String(), 'top': top, 'bottom': bottom};

  static MyDesign fromJson(Map<String, Object?> j, String path) => MyDesign(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    path: path,
    createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
    top: (j['top'] as num?)?.toDouble() ?? defaultTop,
    bottom: (j['bottom'] as num?)?.toDouble() ?? defaultBottom,
  );
}

/// What My designs imports: PDF, pictures, Word.
const myDesignExtensions = ['pdf', 'png', 'jpg', 'jpeg', 'webp', 'docx'];

/// The designs, in the app's private storage (never uploaded).
class MyDesignStore {
  MyDesignStore({Directory? root}) : _root = root;
  final Directory? _root;

  Future<Directory> _dir() async => Directory(p.join((_root ?? await getApplicationSupportDirectory()).path, 'my_designs')).create(recursive: true);

  /// Newest first.
  Future<List<MyDesign>> list() async {
    final out = <MyDesign>[];
    await for (final f in (await _dir()).list()) {
      if (f is! File || !f.path.endsWith('.json')) continue;
      final pdf = '${f.path.substring(0, f.path.length - 5)}.pdf';
      try {
        if (File(pdf).existsSync()) out.add(MyDesign.fromJson((jsonDecode(await f.readAsString()) as Map).cast(), pdf));
      } catch (_) {
        // unreadable entry: skipped
      }
    }
    return out..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// [file] (PDF, picture or DOCX) as a new design called [name].
  Future<MyDesign> import(File file, String name) async {
    final pdf = await designPdfFrom(file);
    final area = await contentArea(pdf);
    final id = const Uuid().v4();
    final dir = await _dir();
    final path = p.join(dir.path, '$id.pdf');
    await File(path).writeAsBytes(pdf, flush: true);
    final d = MyDesign(id: id, name: name.trim().isEmpty ? 'Design' : name.trim(), path: path, createdAt: DateTime.now(), top: area.top, bottom: area.bottom);
    await File(p.join(dir.path, '$id.json')).writeAsString(jsonEncode(d.toJson()), flush: true);
    return d;
  }

  Future<void> rename(MyDesign d, String name) async {
    if (name.trim().isEmpty) return;
    final r = MyDesign(id: d.id, name: name.trim(), path: d.path, createdAt: d.createdAt, top: d.top, bottom: d.bottom);
    await File(p.join((await _dir()).path, '${d.id}.json')).writeAsString(jsonEncode(r.toJson()), flush: true);
  }

  /// The entry first (the design leaves the list), then its PDF.
  Future<void> delete(MyDesign d) async {
    final dir = (await _dir()).path;
    final entry = File(p.join(dir, '${d.id}.json'));
    if (await entry.exists()) await entry.delete();
    try {
      await File(p.join(dir, '${d.id}.pdf')).delete();
    } on FileSystemException {
      // already gone, or still open somewhere (Windows): an unlisted file, never shown again
    }
  }
}

final myDesignStoreProvider = Provider((ref) => MyDesignStore());
final myDesignsProvider = FutureProvider<List<MyDesign>>((ref) => ref.watch(myDesignStoreProvider).list());

/// [file] as a design PDF: a PDF as it is (its first page is used), a picture as one page of its own proportions
/// (A4 wide, so it sits on the page like the Letterhead tool's picture), a Word document converted on the phone.
Future<Uint8List> designPdfFrom(File file) async {
  final ext = p.extension(file.path).toLowerCase().replaceFirst('.', '');
  if (!myDesignExtensions.contains(ext)) throw const PdfNovaFailure(FailureKind.unsupportedFile);
  final Uint8List pdf;
  if (ext == 'docx') {
    pdf = await const LocalOfficeConversionProvider().convert(file, DocFormat.docx, DocFormat.pdf);
  } else if (ext == 'pdf') {
    pdf = await file.readAsBytes();
  } else {
    final bytes = await file.readAsBytes();
    pdf = await Isolate.run(() {
      final im = decodeImageChecked(bytes);
      if (im == null) throw const PdfNovaFailure(FailureKind.unsupportedFile);
      final data = ext == 'png' || ext == 'jpg' || ext == 'jpeg' ? bytes : img.encodePng(im);
      final w = PdfPageFormat.a4.width;
      final doc = pw.Document(compress: true)
        ..addPage(
          pw.Page(
            pageFormat: PdfPageFormat(w, w * im.height / im.width),
            margin: pw.EdgeInsets.zero,
            build: (_) => pw.Image(pw.MemoryImage(data), fit: pw.BoxFit.fill),
          ),
        );
      return doc.save();
    });
  }
  // Readable, not protected, at least one page: a design is opened again at every use.
  try {
    final d = await PdfDocument.openData(pdf);
    final empty = d.pages.isEmpty;
    await d.dispose();
    if (empty) throw const PdfNovaFailure(FailureKind.corruptPdf);
  } on PdfPasswordException {
    throw const PdfNovaFailure(FailureKind.encryptedPdf);
  } on PdfNovaFailure {
    rethrow;
  } catch (_) {
    throw const PdfNovaFailure(FailureKind.corruptPdf);
  }
  return pdf;
}

/// Where a template's text fits over [designPdf] on an A4 page: the largest band of blank rows (light and even
/// across the middle 80 % of the width: a frame's sides don't count) once the design is placed like a letterhead
/// (page width, from the top; stretched when it is nearly A4). Bands under 30 % of the page (a full-page picture,
/// a filled Word page) keep the templates' own margins.
Future<({double top, double bottom})> contentArea(Uint8List designPdf) async {
  const fallback = (top: MyDesign.defaultTop, bottom: MyDesign.defaultBottom);
  final doc = await PdfDocument.openData(designPdf);
  try {
    final page = doc.pages.first;
    final im = await renderPageBgra(page, 72 * 120 / page.width);
    const a4 = 842.0 / 595.0;
    final pageRows = (im.width * a4).round();
    final stretched = ((im.height / im.width) / a4 - 1).abs() < .03;
    bool blank(int row) {
      final y = stretched ? row * im.height ~/ pageRows : row;
      if (y >= im.height) return true; // below the design
      var lo = 255, hi = 0;
      for (var x = im.width ~/ 10; x < im.width * 9 ~/ 10; x++) {
        final o = (y * im.width + x) * 4;
        final lum = (im.bgra[o] + im.bgra[o + 1] + im.bgra[o + 2]) ~/ 3;
        if (lum < lo) lo = lum;
        if (lum > hi) hi = lum;
      }
      return lo > 200 && hi - lo < 24;
    }

    var (best, bestEnd, start) = (0, 0, -1);
    for (var r = 0; r <= pageRows; r++) {
      if (r < pageRows && blank(r)) {
        if (start < 0) start = r;
      } else if (start >= 0) {
        if (r - start > best) (best, bestEnd) = (r - start, r);
        start = -1;
      }
    }
    if (best < pageRows * .3) return fallback;
    final pt = 842.0 / pageRows;
    final top = (bestEnd - best) * pt, bottom = (pageRows - bestEnd) * pt;
    return (top: top < 1 ? MyDesign.defaultTop : (top + 14).clamp(MyDesign.defaultTop, 842.0), bottom: bottom < 1 ? MyDesign.defaultBottom : (bottom + 14).clamp(MyDesign.defaultBottom, 842.0));
  } finally {
    await doc.dispose();
  }
}

/// [pdf] (a template rendered for [design], see [MyDesign.top]) with the design behind every page.
Future<Uint8List> onDesign(Uint8List pdf, MyDesign design) async {
  final tmp = await Directory.systemTemp.createTemp('pdfnova_design_');
  try {
    final f = File(p.join(tmp.path, 'page.pdf'));
    await f.writeAsBytes(pdf, flush: true);
    return await addLetterhead(f.path, letterheadPdf: await File(design.path).readAsBytes());
  } finally {
    try {
      await tmp.delete(recursive: true);
    } on FileSystemException {
      // still held on Windows; the OS temp cleaner takes it
    }
  }
}

/// What a Free user sees instead of My designs.
Future<void> showMyDesignsProOffer(BuildContext context) async {
  final l = context.l10n;
  final go = await showPdfNovaConfirm(
    context,
    title: l.myDesignsProTitle,
    message: l.myDesignsProBody,
    confirmLabel: l.tplUpgrade,
    cancelLabel: l.aiConsentNotNow,
    icon: Icons.workspace_premium_outlined,
  );
  if (go && context.mounted) unawaited(context.push('/premium'));
}

// ------------------------------------------------------------------------------------------------ screen

/// My designs: import (PDF, picture, Word), rename, delete. [pick] (Letterhead): a tap returns the design; otherwise
/// a tap asks which kind of document to create on it (the editor of that category's Minimal template).
class MyDesignsScreen extends ConsumerStatefulWidget {
  const MyDesignsScreen({super.key, this.pick = false});
  final bool pick;
  @override
  ConsumerState<MyDesignsScreen> createState() => _MyDesignsScreenState();
}

class _MyDesignsScreenState extends ConsumerState<MyDesignsScreen> {
  bool _busy = false;

  Future<void> _import() async {
    final l = context.l10n;
    final picked = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: myDesignExtensions);
    if (picked.isEmpty || !mounted) return;
    final f = picked.first;
    final repo = ref.read(documentRepositoryProvider);
    final dest = File(p.join((await repo.workDir()).path, DocumentRepository.sanitizeFileName(f.name)));
    setState(() => _busy = true);
    try {
      final sink = dest.openWrite();
      await sink.addStream(f.readAsByteStream());
      await sink.close();
      await repo.discardTemp([f.path]);
      await ref.read(myDesignStoreProvider).import(dest, p.basenameWithoutExtension(f.name));
      ref.invalidate(myDesignsProvider);
      if (mounted) showPdfNovaSnack(context, l.myDesignsImported);
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(l, e));
    } finally {
      if (await dest.exists()) await dest.delete();
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rename(MyDesign d) async {
    final l = context.l10n;
    final ctrl = TextEditingController(text: d.name);
    final name = await showPdfNovaSheet<String>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.drive_file_rename_outline_rounded,
        title: l.myDesignsRenameTitle,
        child: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(hintText: l.myDesignsNameHint),
          inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'[\\/:*?"<>|]'))],
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        primary: PdfNovaPrimaryButton(label: l.commonSave, onPressed: () => Navigator.pop(ctx, ctrl.text)),
      ),
    );
    // Not disposed here: the sheet still animates out with it (as renameDocument).
    if (name == null || name.trim().isEmpty) return;
    await ref.read(myDesignStoreProvider).rename(d, name);
    ref.invalidate(myDesignsProvider);
  }

  Future<void> _delete(MyDesign d) async {
    final l = context.l10n;
    final ok = await showPdfNovaConfirm(context, title: l.myDesignsDeleteTitle, message: l.myDesignsDeleteBody(d.name), confirmLabel: l.commonDelete, destructive: true);
    if (!ok) return;
    await ref.read(myDesignStoreProvider).delete(d);
    ref.invalidate(myDesignsProvider);
  }

  /// Which document to create on [d]: the categories of the built-in templates.
  Future<void> _create(MyDesign d) async {
    final l = context.l10n;
    final c = context.pc;
    final cat = await showPdfNovaSheet<TemplateCategory>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.note_add_outlined,
        title: l.myDesignsUseAs,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .55),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final cat in TemplateCategory.values)
                ListTile(
                  dense: true,
                  leading: Icon(templateCategoryIcon(cat), color: c.brandInk),
                  title: Text(templateCategoryName(l, cat), style: PType.titleSm.copyWith(color: c.textPrimary)),
                  onTap: () => Navigator.pop(ctx, cat),
                ),
            ],
          ),
        ),
      ),
    );
    if (cat != null && mounted) unawaited(context.push('/create/edit?id=${cat.name}.${TemplateStyle.minimal.name}&design=${d.id}'));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final premium = ref.watch(isPremiumProvider);
    final designs = premium ? ref.watch(myDesignsProvider) : const AsyncValue<List<MyDesign>>.data([]);
    final list = designs.value ?? const <MyDesign>[];
    final importButton = PdfNovaPrimaryButton(label: l.myDesignsImport, icon: Icons.upload_file_rounded, loading: _busy, onPressed: _busy ? null : _import);
    return Scaffold(
      appBar: PdfNovaFlowHeader(title: l.myDesigns),
      body: !premium
          ? PdfNovaEmptyState(
              icon: Icons.workspace_premium_outlined,
              title: l.myDesignsProTitle,
              message: l.myDesignsProBody,
              actions: [PdfNovaPrimaryButton(label: l.tplUpgrade, onPressed: () => context.push('/premium'))],
            )
          : designs.isLoading && list.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : list.isEmpty
          ? PdfNovaEmptyState(icon: Icons.collections_bookmark_outlined, title: l.myDesignsEmpty, message: l.myDesignsEmptyBody, actions: [importButton])
          : ListView.separated(
              padding: const EdgeInsets.all(PSpace.margin),
              itemCount: list.length,
              separatorBuilder: (_, _) => const SizedBox(height: PSpace.gutterSm),
              itemBuilder: (context, i) {
                final d = list[i];
                return Material(
                  color: c.card,
                  borderRadius: BorderRadius.circular(PRadius.card),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(PRadius.card),
                    onTap: () => widget.pick ? Navigator.of(context).pop(d) : _create(d),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          SizedBox(width: 48, height: 64, child: _DesignThumb(design: d)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: PType.titleSm.copyWith(color: c.textPrimary),
                                ),
                                Text(widget.pick ? l.letterheadMyDesignSub : l.myDesignsUseAs, maxLines: 2, style: PType.bodySm.copyWith(color: c.textSecondary)),
                              ],
                            ),
                          ),
                          PopupMenuButton<bool>(
                            tooltip: MaterialLocalizations.of(context).showMenuTooltip,
                            onSelected: (rename) => rename ? _rename(d) : _delete(d),
                            itemBuilder: (_) => [
                              PopupMenuItem(value: true, child: Text(l.docActionRename)),
                              PopupMenuItem(
                                value: false,
                                child: Text(l.docActionDelete, style: TextStyle(color: c.error)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: premium && list.isNotEmpty
          ? SafeArea(
              child: Padding(padding: const EdgeInsets.fromLTRB(PSpace.margin, PSpace.sm, PSpace.margin, PSpace.md), child: importButton),
            )
          : null,
    );
  }
}

/// First page of a design, on white.
class _DesignThumb extends StatefulWidget {
  const _DesignThumb({required this.design});
  final MyDesign design;
  @override
  State<_DesignThumb> createState() => _DesignThumbState();
}

class _DesignThumbState extends State<_DesignThumb> {
  // From memory: no file handle stays open on the design (it can be deleted while shown).
  late final Future<PdfDocument> _doc = File(widget.design.path).readAsBytes().then((b) => PdfDocument.openData(b));

  @override
  void dispose() {
    _doc.then((d) => d.dispose(), onError: (_) {});
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: context.pc.border),
      borderRadius: BorderRadius.circular(4),
    ),
    child: FutureBuilder<PdfDocument>(
      future: _doc,
      builder: (context, snap) =>
          snap.data == null ? Icon(Icons.description_outlined, color: context.pc.textTertiary) : PdfPageView(document: snap.data!, pageNumber: 1, maximumDpi: 72, decoration: const BoxDecoration()),
    ),
  );
}
