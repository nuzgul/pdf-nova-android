import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdfrx/pdfrx.dart' show PdfDocument, PdfPageView;
import 'package:path/path.dart' as p;
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/conversion/conversion_provider.dart';
import '../../core/conversion/web_to_pdf.dart';
import '../../core/database/database.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/pdf_ops.dart' show PageSpec, reorganizePdf;
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../ai/cloud_gate.dart' show CloudNotConfiguredCard;
import '../files/document_actions.dart';
import '../viewer/password_sheet.dart';
import '../page_organizer/page_grid.dart' show PdfDocLoader;
import '../pdf_editor/editor_workspace.dart' show EditorInfoBar;
import '../scan_review/scan_export_screen.dart' show scanOcrProvider;
import '../tools/tool_scaffold.dart';
import '../../core/pdf/sf_ops.dart';

/// Web page → PDF (Stitch "Web Page to PDF", design_reference/v2/web_to_pdf.png). The phone downloads the page
/// itself; nothing goes through PDF NOVA's servers, and sign-ins, paywalls or site restrictions are never bypassed
/// (the page prints as the site serves it to this phone). A preview renders the real PDF before it is saved.
class WebToPdfScreen extends ConsumerStatefulWidget {
  const WebToPdfScreen({super.key});
  @override
  ConsumerState<WebToPdfScreen> createState() => _WebToPdfScreenState();
}

class _WebToPdfScreenState extends ConsumerState<WebToPdfScreen> {
  final _url = TextEditingController();
  bool _letter = false;
  bool _landscape = false;
  int _marginMils = 500;
  bool _stampSource = false;
  bool _reader = true;
  bool _hideBanners = true;
  bool _expand = true;
  bool _light = false;
  bool _guides = true;
  bool _loading = false;
  Object? _error;
  ({String key, Uint8List pdf, String? title, String path, Duration took})? _preview;
  int _page = 0;

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  String _key(Uri uri) => '$uri|$_letter|$_landscape|$_marginMils|$_reader|$_hideBanners|$_expand|$_light';

  Future<({Uint8List pdf, String? title})> _fetch(Uri uri) async {
    final p = _preview;
    if (p != null && p.key == _key(uri)) return (pdf: p.pdf, title: p.title);
    return webPageToPdf(
      uri,
      letter: _letter,
      landscape: _landscape,
      marginMils: _marginMils,
      script: webCaptureScript(reader: _reader, hideBanners: _hideBanners, expand: _expand, light: _light),
    );
  }

  Future<void> _loadPreview(Uri uri) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final sw = Stopwatch()..start();
    try {
      final r = await _fetch(uri);
      final dir = (await ref.read(documentRepositoryProvider).tempFiles()).dir('work');
      await dir.create(recursive: true);
      final f = File(p.join(dir.path, 'web_preview_${DateTime.now().microsecondsSinceEpoch}.pdf'));
      await f.writeAsBytes(r.pdf);
      if (mounted) {
        setState(() {
          _preview = (key: _key(uri), pdf: r.pdf, title: r.title, path: f.path, took: sw.elapsed);
          _page = 0;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _card(List<Widget> children) {
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _head(IconData icon, String title, {String? trailing}) {
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.brandStrong),
          const SizedBox(width: 8),
          Expanded(
            child: Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
          ),
          if (trailing != null)
            Text(
              trailing,
              style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
            ),
        ],
      ),
    );
  }

  Widget _toggle(IconData icon, String title, String sub, bool value, ValueChanged<bool> on, {String? badge}) {
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
            child: Icon(icon, size: 18, color: c.textSecondary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                    if (badge != null) StitchPill(badge, color: c.successOn, background: c.successTint.withValues(alpha: .5)),
                  ],
                ),
                Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StitchToggle(value: value, onChanged: on, semanticLabel: title),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final uri = parseWebUrl(_url.text);
    final preview = _preview;
    final fresh = preview != null && uri != null && preview.key == _key(uri);
    Widget choice(String label, bool on, VoidCallback tap, {String? sub, IconData? icon}) => Expanded(
      child: Material(
        color: on ? c.brandStrong : c.surfaceContainer.withValues(alpha: .7),
        borderRadius: BorderRadius.circular(PRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.card),
          onTap: tap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Column(
              children: [
                if (icon != null) Icon(icon, size: 18, color: on ? Colors.white : c.textSecondary),
                PdfNovaFitText(
                  label,
                  style: PType.labelMd.copyWith(color: on ? Colors.white : c.textPrimary, fontWeight: FontWeight.w600),
                ),
                if (sub != null) PdfNovaFitText(sub, style: PType.labelSm.copyWith(color: on ? Colors.white70 : c.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
    return ToolScaffold(
      toolId: 'web_to_pdf',
      title: l.toolWebToPdf,
      actionLabel: l.webConvertSave,
      actionIcon: Icons.picture_as_pdf_outlined,
      canRun: uri != null && !_loading,
      secondaryAction: (label: l.translatePreview, icon: Icons.visibility_outlined, onPressed: uri == null || _loading ? null : () => _loadPreview(uri)),
      run: (progress) async {
        final locale = Localizations.localeOf(context).toLanguageTag();
        progress.indeterminate(l.webDownloading);
        final r = await _fetch(uri!);
        var pdf = r.pdf;
        if (_stampSource) {
          final when = DateFormat.yMMMd(locale).add_Hm().format(DateTime.now());
          final spec = DesignSpec(kind: DesignKind.watermark, text: '${uri.toString()} • $when', position: MarkPosition.bottomLeft, fontSize: 7, color: 0xFF6B7280, opacity: .9, angle: 0);
          pdf = await applyDesign(pdf, await Fonts.load(), spec);
        }
        final name = DocumentRepository.sanitizeFileName(r.title ?? uri.host);
        return ToolOutput([ToolResultFile(name: '$name.pdf', sourceType: SourceType.converted, bytes: pdf)]);
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: c.tertiary, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: PdfNovaFitText(
                    l.webEngine,
                    maxLines: 3,
                    style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.cloud_done_outlined, size: 16, color: c.brandStrong),
                const SizedBox(width: 4),
                Flexible(
                  flex: 2,
                  child: PdfNovaFitText(l.webHttps, maxLines: 2, style: PType.labelSm.copyWith(color: c.textSecondary)),
                ),
              ],
            ),
          ),
          const SizedBox(height: PSpace.md),
          _card([
            Row(
              children: [
                Icon(Icons.link_rounded, size: 20, color: c.brandStrong),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l.webAddress, style: PType.titleSm.copyWith(color: c.textPrimary)),
                ),
                if (_loading)
                  StitchPill(l.webLoading)
                else if (fresh)
                  StitchPill(
                    l.webLoaded((preview.took.inMilliseconds / 1000).toStringAsFixed(1)),
                    icon: Icons.check_circle_outline_rounded,
                    color: c.successOn,
                    background: c.successTint.withValues(alpha: .5),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _url,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    decoration: InputDecoration(
                      hintText: l.webHint,
                      prefixIcon: Icon(Icons.lock_outline_rounded, size: 18, color: c.brandStrong),
                      errorText: _url.text.isNotEmpty && uri == null ? l.webInvalidUrl : null,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                // A clear, labelled action: renders the page as the PDF will be, before anything is saved.
                FilledButton.icon(
                  key: const Key('webLivePreview'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48), padding: const EdgeInsets.symmetric(horizontal: 14)),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: Text(l.webLivePreview),
                  onPressed: uri == null || _loading ? null : () => _loadPreview(uri),
                ),
              ],
            ),
            if (uri != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.public_rounded, size: 14, color: c.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      uri.host,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.bodySm.copyWith(color: c.textSecondary),
                    ),
                  ),
                  if (fresh) PdfDocLoader(path: preview.path, builder: (context, pdf) => StitchPill(l.commonPages(pdf.pages.length))),
                ],
              ),
            ],
          ]),
          if (_error != null) ...[const SizedBox(height: PSpace.md), PdfNovaNoteCard(title: l.errTitle, body: failureMessage(l, _error!), icon: Icons.error_outline_rounded, tone: TagTone.error)],
          if (_loading) ...[const SizedBox(height: PSpace.md), const LinearProgressIndicator()],
          if (preview != null) ...[
            const SizedBox(height: PSpace.md),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
              child: PdfDocLoader(
                path: preview.path,
                builder: (context, pdf) {
                  final n = pdf.pages.length;
                  final page = pdf.pages[_page.clamp(0, n - 1)];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        color: c.container,
                        padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 4, 6),
                        child: Row(
                          children: [
                            for (final col in const [Color(0xFFFF5F57), Color(0xFFFEBC2E), Color(0xFF28C840)])
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsetsDirectional.only(end: 4),
                                decoration: BoxDecoration(color: col, shape: BoxShape.circle),
                              ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                fresh ? l.webLivePreview : l.webPreviewStale,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.labelMd.copyWith(color: fresh ? c.textSecondary : c.warningOn),
                              ),
                            ),
                            IconButton(
                              tooltip: l.editPrevPage,
                              visualDensity: VisualDensity.compact,
                              onPressed: _page > 0 ? () => setState(() => _page--) : null,
                              icon: const Icon(Icons.chevron_left_rounded, size: 18),
                            ),
                            Text(
                              l.commonPageOf(_page.clamp(0, n - 1) + 1, n),
                              style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                            ),
                            IconButton(
                              tooltip: l.editNextPage,
                              visualDensity: VisualDensity.compact,
                              onPressed: _page < n - 1 ? () => setState(() => _page++) : null,
                              icon: const Icon(Icons.chevron_right_rounded, size: 18),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 460),
                            child: AspectRatio(
                              aspectRatio: page.width / page.height,
                              child: LayoutBuilder(
                                builder: (context, box) {
                                  final inset = _marginMils / 1000 * 72 * box.maxWidth / page.width;
                                  return Stack(
                                    children: [
                                      Positioned.fill(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            border: Border.all(color: c.border),
                                          ),
                                          child: PdfPageView(document: pdf, pageNumber: page.pageNumber, maximumDpi: 110),
                                        ),
                                      ),
                                      if (_guides && inset > 0)
                                        Positioned.fill(
                                          child: Padding(
                                            padding: EdgeInsets.all(inset),
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(border: Border.all(color: c.brand.withValues(alpha: .5))),
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            _toggle(Icons.visibility_outlined, l.webGuides, l.webGuidesSub, _guides, (v) => setState(() => _guides = v)),
          ],
          const SizedBox(height: PSpace.md),
          _card([
            _head(Icons.filter_vintage_outlined, l.webCaptureMode),
            Row(
              children: [
                choice(l.webReader, _reader, () => setState(() => _reader = true), sub: l.webReaderSub, icon: Icons.menu_book_outlined),
                const SizedBox(width: 8),
                choice(l.webExact, !_reader, () => setState(() => _reader = false), sub: l.webExactSub, icon: Icons.web_outlined),
              ],
            ),
            PdfNovaCapsLabel(l.webCleansing),
            _toggle(Icons.cookie_outlined, l.webBanners, l.webBannersSub, _hideBanners, (v) => setState(() => _hideBanners = v)),
            _toggle(Icons.contrast_rounded, l.webLight, l.webLightSub, _light, (v) => setState(() => _light = v)),
            _toggle(Icons.unfold_more_rounded, l.webExpand, l.webExpandSub, _expand, (v) => setState(() => _expand = v)),
          ]),
          const SizedBox(height: PSpace.md),
          _card([
            _head(Icons.print_outlined, l.webLayout, trailing: l.webIso),
            Text(l.imgPaper, style: PType.labelMd.copyWith(color: c.textSecondary)),
            const SizedBox(height: 6),
            Row(children: [choice('A4', !_letter, () => setState(() => _letter = false)), const SizedBox(width: 8), choice('US Letter', _letter, () => setState(() => _letter = true))]),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.webMarginWidth, style: PType.labelMd.copyWith(color: c.textSecondary)),
                      const SizedBox(height: 6),
                      for (final (mils, t) in [(250, l.webMarginNarrow), (500, l.webMarginNormal), (0, l.webMarginNone)])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Material(
                            color: _marginMils == mils ? c.card : c.container,
                            borderRadius: BorderRadius.circular(PRadius.sm),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(PRadius.sm),
                              onTap: () => setState(() => _marginMils = mils),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        t,
                                        style: PType.labelMd.copyWith(
                                          color: _marginMils == mils ? c.brandStrong : c.textSecondary,
                                          fontWeight: _marginMils == mils ? FontWeight.w600 : FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    if (_marginMils == mils) Icon(Icons.check_rounded, size: 14, color: c.brandStrong),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.webOrientation, style: PType.labelMd.copyWith(color: c.textSecondary)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          choice(l.webPortrait, !_landscape, () => setState(() => _landscape = false), icon: Icons.stay_current_portrait_rounded),
                          const SizedBox(width: 6),
                          choice(l.webLandscape, _landscape, () => setState(() => _landscape = true), icon: Icons.stay_current_landscape_rounded),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Material(
              color: c.container,
              borderRadius: BorderRadius.circular(PRadius.card),
              child: InkWell(
                borderRadius: BorderRadius.circular(PRadius.card),
                onTap: () => setState(() => _stampSource = !_stampSource),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(4, 6, 12, 6),
                  child: Row(
                    children: [
                      Checkbox(value: _stampSource, onChanged: (v) => setState(() => _stampSource = v ?? false)),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.webStampSource, style: PType.titleSm.copyWith(color: c.textPrimary)),
                            Text(l.webStampSourceSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ]),
          const SizedBox(height: PSpace.md),
          PdfNovaNoteCard(title: l.webPrivacyTitle, body: l.webPrivacy, icon: Icons.shield_outlined),
          const SizedBox(height: PSpace.sm),
          PdfNovaNoteCard(title: l.webLimitsTitle, body: l.webLimits, icon: Icons.info_outline_rounded, tone: TagTone.warning),
        ],
      ),
    );
  }
}

// What PDF NOVA Cloud can convert, asked once per screen (null = only on-device conversions).
final cloudConversionProvider = FutureProvider.autoDispose<CloudOfficeConversionProvider?>((ref) async => ref.watch(settingsProvider.select((s) => s.offlineMode)) ? null : connectCloudConversion());

/// Office ↔ PDF. On-device when possible (no upload; what the result keeps is stated before converting); PDF NOVA
/// Cloud for legacy formats and high fidelity when the server offers it, only after explicit consent to upload.
class OfficeConvertScreen extends ConsumerStatefulWidget {
  const OfficeConvertScreen({super.key, this.fromPdf = false, this.excelOnly = false, this.docId});
  final bool fromPdf;

  /// The Excel → PDF tool: same screen and engine, spreadsheets only.
  final bool excelOnly;
  final String? docId;
  @override
  ConsumerState<OfficeConvertScreen> createState() => _OfficeConvertScreenState();

  static String fidelityNote(AppLocalizations l, Fidelity f, DocFormat to) => switch (f) {
    Fidelity.basic when to == DocFormat.xlsx => l.convertFidelityTables,
    Fidelity.basic => l.convertFidelityBasic,
    Fidelity.layout when to == DocFormat.pptx => l.convertFidelityLayoutPptx,
    Fidelity.layout when to == DocFormat.pdf => l.convertFidelityLayoutPdf,
    Fidelity.layout => l.convertFidelityLayoutDocx,
    Fidelity.high => l.convertFidelityHigh,
  };
}

class _OfficeConvertScreenState extends ConsumerState<OfficeConvertScreen> {
  List<String> get _accepted => widget.excelOnly ? const ['xlsx', 'xls', 'ods'] : officeInputExtensions;
  late final _local = LocalOfficeConversionProvider(scanOcr: ref.read(scanOcrProvider));
  File? _file;
  String? _name;
  String? _docId; // library document (PDF → other formats links to the other converters)
  int? _pageCount;
  bool _encrypted = false;
  DocFormat _target = DocFormat.docx;
  bool _useCloud = false;
  bool _allPages = true; // PDF → Office: or only [_range]
  final _range = TextEditingController();
  String? _version; // "1.7" from the PDF header
  bool _ocr = true; // scanned pages read with on-device OCR (PDF → Word / Excel)
  String? _handover; // png / jpg / pdfa / txt: those targets continue in their own tool

  @override
  void dispose() {
    _range.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.docId != null) {
      ref.read(documentRepositoryProvider).byId(widget.docId!).then((Document? d) {
        if (mounted && d != null) {
          _pageCount = d.pageCount;
          _set(File(d.path), d.displayName, encrypted: d.encrypted, docId: d.id);
        }
      });
    }
  }

  void _set(File f, String name, {bool encrypted = false, String? docId}) {
    setState(() {
      _file = f;
      _name = name;
      _docId = docId;
      _encrypted = encrypted;
      _useCloud = false;
      _version = null;
      _allPages = true;
      _range.clear();
    });
    _readVersion();
  }

  Future<void> _pick() async {
    if (widget.fromPdf) {
      final docs = await pickDocuments(context, ref);
      if (docs.isNotEmpty) {
        _pageCount = docs.first.pageCount;
        _set(File(docs.first.path), docs.first.displayName, encrypted: docs.first.encrypted, docId: docs.first.id);
      }
      return;
    }
    final picked = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: _accepted);
    if (picked.isEmpty || !mounted) return;
    final f = picked.first;
    final dest = File(p.join((await ref.read(documentRepositoryProvider).workDir()).path, DocumentRepository.sanitizeFileName(f.name)));
    final sink = dest.openWrite();
    await sink.addStream(f.readAsByteStream());
    await sink.close();
    await ref.read(documentRepositoryProvider).discardTemp([f.path]);
    if (mounted) _set(dest, f.name);
  }

  Future<bool> _consent() async {
    if (ref.read(settingsProvider).cloudConversionConsent) return true;
    final l = context.l10n;
    final ok = await showPdfNovaConfirm(
      context,
      title: l.convertConsentTitle,
      message: l.convertConsentBody,
      confirmLabel: l.aiConsentAllow,
      cancelLabel: l.aiConsentNotNow,
      icon: Icons.cloud_upload_outlined,
    );
    if (ok) ref.read(settingsProvider.notifier).update((s) => s.copyWith(cloudConversionConsent: true));
    return ok;
  }

  /// "%PDF-1.7" → "1.7" (read from the file header; null if it isn't one).
  Future<void> _readVersion() async {
    final f = _file;
    if (f == null || !widget.fromPdf) return;
    try {
      final raf = await f.open();
      final head = String.fromCharCodes(await raf.read(16));
      await raf.close();
      final m = RegExp(r'%PDF-(\d\.\d)').firstMatch(head);
      if (mounted) setState(() => _version = m?.group(1));
    } on FileSystemException {
      // unreadable header: no version pill
    }
  }

  /// Every page as a thumbnail; tapping one adds or removes it from the pages to convert.
  Widget _pageStrip(PdfDocument pdf, List<int>? rangePages) {
    final c = context.pc;
    final n = pdf.pages.length;
    final chosen = _allPages ? {for (var i = 1; i <= n; i++) i} : {...?rangePages};
    return SizedBox(
      height: 132,
      child: PdfNovaScrollCue(
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: n,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final on = chosen.contains(i + 1);
            return SizedBox(
              width: 84,
              child: Material(
                color: c.card,
                borderRadius: BorderRadius.circular(PRadius.card),
                child: InkWell(
                  borderRadius: BorderRadius.circular(PRadius.card),
                  onTap: () => setState(() {
                    final next = {...chosen};
                    on ? next.remove(i + 1) : next.add(i + 1);
                    _allPages = next.length == n;
                    _range.text = _allPages ? '' : formatPageList([...next]..sort());
                  }),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(PRadius.card),
                      border: Border.all(color: on ? c.brandStrong : c.border, width: on ? 1.5 : 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                context.l10n.pageShort('${i + 1}'),
                                style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w700),
                              ),
                            ),
                            Icon(on ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 14, color: on ? c.brandStrong : c.outlineVariant),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Opacity(
                            opacity: on ? 1 : .4,
                            child: PdfPageView(document: pdf, pageNumber: i + 1, maximumDpi: 40),
                          ),
                        ),
                      ],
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
    final remote = ref.watch(cloudConversionProvider).value;
    final handover = widget.fromPdf ? _handover : null;
    final from = _file == null ? null : (widget.fromPdf ? DocFormat.pdf : formatOf(_name ?? _file!.path));
    final to = widget.fromPdf ? _target : DocFormat.pdf;
    final localFid = from == null ? null : _local.capability(from, to);
    final remoteFid = from == null ? null : remote?.capability(from, to);
    final cloud = handover == null && remoteFid != null && (_useCloud || localFid == null);
    final fidelity = cloud ? remoteFid : localFid;
    // Would work with PDF NOVA Cloud, but it isn't configured in this build.
    final needsCloud = from != null && fidelity == null && to == DocFormat.pdf && CloudOfficeConversionProvider.cloudOnlyFormats.contains(from);
    List<int>? rangePages;
    if (widget.fromPdf && !_allPages && _file != null) {
      try {
        rangePages = parsePageSelection(_range.text, _pageCount ?? 9999);
      } on FormatException {
        rangePages = null;
      }
    }
    final targetName = switch (handover) {
      'png' => l.convertPng,
      'jpg' => l.convertJpeg,
      'pdfa' => l.toolPdfA,
      'txt' => l.convertPlainText,
      _ => switch (_target) {
        DocFormat.xlsx => l.convertExcel,
        DocFormat.pptx => l.convertPowerPoint,
        _ => l.convertWord,
      },
    };
    Widget formatCard({
      required bool selected,
      required IconData icon,
      required Color tint,
      required Color ink,
      required String title,
      required String sub,
      String? badge,
      required VoidCallback onTap,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(PRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.card),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PRadius.card),
              border: Border.all(color: selected ? c.brandStrong : c.border, width: selected ? 2 : 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(PRadius.card)),
                  child: Icon(icon, size: 22, color: ink),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                          if (badge != null) StitchPill(badge, color: c.successOn, background: c.successTint.withValues(alpha: .5)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 22, color: selected ? c.brandStrong : c.outlineVariant),
              ],
            ),
          ),
        ),
      ),
    );
    Widget imageTile(String key, IconData icon, String title, String sub) => Expanded(
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(PRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.card),
          onTap: () => setState(() => _handover = key),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PRadius.card),
              border: Border.all(color: _handover == key ? c.brandStrong : c.border, width: _handover == key ? 2 : 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                      child: Icon(icon, size: 18, color: c.brandStrong),
                    ),
                    const Spacer(),
                    Icon(_handover == key ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: _handover == key ? c.brandStrong : c.outlineVariant),
                  ],
                ),
                const SizedBox(height: 8),
                Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
        ),
      ),
    );
    // The note moves under the heading when both don't fit (small phone, large text; round 8 #70).
    Widget section(String title, String trailing) => Padding(
      padding: const EdgeInsets.fromLTRB(2, PSpace.md, 2, PSpace.sm),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        children: [
          Text(title.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
          Text(
            trailing,
            style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
    return ToolScaffold(
      toolId: widget.fromPdf ? 'pdf_to_office' : (widget.excelOnly ? 'excel_to_pdf' : 'office_to_pdf'),
      title: widget.fromPdf ? l.toolPdfToOffice : l.toolOfficeToPdf,
      actionLabel: handover != null ? l.convertContinueTo(targetName) : (widget.fromPdf ? l.convertTo(targetName) : l.convertRun),
      actionIcon: handover != null ? Icons.arrow_forward_rounded : (cloud ? Icons.cloud_sync_outlined : Icons.bolt_rounded),
      canRun: handover != null ? _docId != null : _file != null && fidelity != null && (!widget.fromPdf || _allPages || (rangePages?.isNotEmpty ?? false)),
      onAction: handover == null
          ? null
          : () async => context.push(switch (handover) {
              'png' => '/pdf-to-image?doc=$_docId&format=png',
              'jpg' => '/pdf-to-image?doc=$_docId',
              'pdfa' => '/pdfa?doc=$_docId',
              _ => '/pdf-to-text?doc=$_docId',
            }),
      run: (progress) async {
        final provider = cloud ? remote! : (_ocr ? _local : const LocalOfficeConversionProvider());
        String? password;
        if (_encrypted) {
          if (cloud) throw const PdfNovaFailure(FailureKind.encryptedPdf, detail: 'unlock before cloud conversion');
          if (!mounted) throw const PdfNovaFailure(FailureKind.cancelled);
          password = await askPdfPassword(context, _file!.path);
          if (password == null) throw const PdfNovaFailure(FailureKind.cancelled);
        }
        if (cloud && !await _consent()) throw const PdfNovaFailure(FailureKind.cancelled); // declined upload: nothing sent
        progress.indeterminate(cloud ? l.convertUploading : l.convertConverting);
        // A page range: those pages become a temporary PDF first (unlocked), which is what gets converted.
        var input = _file!;
        File? tmp;
        if (widget.fromPdf && !_allPages) {
          final picked = await reorganizePdf(_file!.path, [for (final n in rangePages!) PageSpec(n)], password: password);
          tmp = File(p.join((await ref.read(documentRepositoryProvider).workDir()).path, 'range_${DateTime.now().microsecondsSinceEpoch}.pdf'));
          await tmp.writeAsBytes(picked);
          input = tmp;
          password = null;
        }
        try {
          final bytes = await provider.convert(input, from!, to, password: password, onProgress: (d, t) => progress.report(d, t));
          final base = p.basenameWithoutExtension(_name ?? 'document');
          return ToolOutput([ToolResultFile(name: '$base.${to.name}', sourceType: SourceType.converted, bytes: bytes)]);
        } finally {
          try {
            await tmp?.delete();
          } on FileSystemException {
            // temp file; purged later
          }
        }
      },
      body: ListView(
        padding: const EdgeInsets.all(PSpace.margin),
        children: [
          // No file yet: one compact, centred upload button instead of a big panel (owner, round 8 #52–53).
          if (_file == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: PSpace.sm),
              child: Column(
                children: [
                  FilledButton.tonalIcon(
                    key: const Key('convert-choose'),
                    onPressed: _pick,
                    style: FilledButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 18)),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(widget.fromPdf ? l.convertUploadPdf : (widget.excelOnly ? l.convertChooseExcel : l.convertChooseWord)),
                  ),
                  if (!widget.fromPdf) ...[
                    const SizedBox(height: 6),
                    Text(l.convertAccepted(_accepted.map((e) => e.toUpperCase()).join(', ')), textAlign: TextAlign.center, style: PType.bodySm.copyWith(color: c.textSecondary)),
                  ],
                ],
              ),
            )
          else
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: _file == null ? c.container : c.errorTint, borderRadius: BorderRadius.circular(PRadius.card)),
                      child: Icon(
                        _file == null ? Icons.upload_file_rounded : (widget.fromPdf ? Icons.picture_as_pdf_outlined : Icons.description_outlined),
                        size: 26,
                        color: _file == null ? c.textSecondary : c.error,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_file != null && widget.fromPdf)
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (_version != null) StitchPill(l.convertPdfVersion(_version!)),
                                StitchPill(
                                  _encrypted ? l.tagEncrypted : l.convertReadable,
                                  icon: _encrypted ? Icons.lock_outline_rounded : Icons.verified_outlined,
                                  color: _encrypted ? c.warningOn : c.successOn,
                                  background: _encrypted ? c.warningTint : c.successTint.withValues(alpha: .5),
                                ),
                              ],
                            ),
                          const SizedBox(height: 4),
                          Text(
                            _name ?? (widget.fromPdf ? l.compareChoose : l.convertChooseOffice),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.titleSm.copyWith(color: c.textPrimary),
                          ),
                          Text(
                            [if (_pageCount != null) l.commonPages(_pageCount!), if (_file != null) formatBytes(_file!.lengthSync())].join(' • '),
                            style: PType.bodySm.copyWith(color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(onPressed: _pick, icon: const Icon(Icons.sync_alt_rounded, size: 18), label: Text(_file == null ? l.convertChoose : l.convertChange)),
                  ],
                ),
                if (!widget.fromPdf && _file == null) ...[
                  const SizedBox(height: 6),
                  Text(l.convertAccepted(_accepted.map((e) => e.toUpperCase()).join(', ')), style: PType.bodySm.copyWith(color: c.textSecondary)),
                ],
                if (from != null) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      StitchPill(
                        cloud ? l.convertCloudHigh : l.convertOnDeviceEngine,
                        icon: cloud ? Icons.cloud_outlined : Icons.verified_user_outlined,
                        color: c.successOn,
                        background: c.successTint.withValues(alpha: .5),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: PSpace.md),
          PdfNovaSegmented<bool>(
            value: widget.fromPdf,
            onChanged: (v) {
              if (v != widget.fromPdf) context.pushReplacement(v ? '/convert?dir=from_pdf${_docId == null ? '' : '&doc=$_docId'}' : '/convert');
            },
            segments: [(value: true, label: l.convertTabFromPdf, icon: Icons.transform_rounded), (value: false, label: l.convertTabToPdf, icon: Icons.note_add_outlined)],
          ),
          if (widget.fromPdf) ...[
            section(l.convertOfficeFormats, l.convertEditable),
            for (final (t, name, sub, icon, tint, ink, badge) in [
              (DocFormat.docx, l.convertWord, l.convertWordSub, Icons.description_outlined, c.brandStrong, Colors.white, _ocr ? l.convertOcrBadge : null),
              (DocFormat.xlsx, l.convertExcel, l.convertExcelSub, Icons.table_chart_outlined, c.successTint.withValues(alpha: .6), c.successOn, null),
              (DocFormat.pptx, l.convertPowerPoint, l.convertPowerPointSub, Icons.slideshow_outlined, c.brandTint, c.brandStrong, null),
            ])
              formatCard(
                selected: _handover == null && _target == t,
                icon: icon,
                tint: tint,
                ink: ink,
                title: name,
                sub: sub,
                badge: badge,
                onTap: () => setState(() {
                  _target = t;
                  _handover = null;
                }),
              ),
            section(l.convertImagesSection, l.convertRasterize),
            Row(
              children: [
                imageTile('png', Icons.image_outlined, l.convertPng, l.convertPngSub),
                const SizedBox(width: 8),
                imageTile('jpg', Icons.photo_library_outlined, l.convertJpeg, l.convertJpegSub),
              ],
            ),
            section(l.convertArchival, l.convertComplianceData),
            formatCard(
              selected: _handover == 'pdfa',
              icon: Icons.verified_user_outlined,
              tint: c.brandTint,
              ink: c.brandStrong,
              title: l.toolPdfA,
              sub: l.toolPdfASub,
              badge: 'ISO 19005',
              onTap: () => setState(() => _handover = 'pdfa'),
            ),
            formatCard(
              selected: _handover == 'txt',
              icon: Icons.text_fields_rounded,
              tint: c.container,
              ink: c.textPrimary,
              title: l.convertPlainText,
              sub: l.toolPdfToTextSub,
              onTap: () => setState(() => _handover = 'txt'),
            ),
            formatCard(
              selected: false,
              icon: Icons.table_rows_outlined,
              tint: c.container,
              ink: c.textPrimary,
              title: l.convertCsv,
              sub: l.convertCsvSub,
              onTap: () => _docId == null ? _pick() : context.push('/tables?doc=$_docId'),
            ),
            if (handover == null) ...[
              section(l.convertPageScope, _pageCount == null ? '' : l.convertPagesDetected(_pageCount!)),
              PdfNovaSegmented<bool>(
                value: _allPages,
                onChanged: (v) => setState(() => _allPages = v),
                segments: [(value: true, label: _pageCount == null ? l.commonAllPages : l.translateAllPagesN(_pageCount!), icon: null), (value: false, label: l.designCustomRange, icon: null)],
              ),
              if (!_allPages) ...[
                const SizedBox(height: PSpace.sm),
                TextField(
                  controller: _range,
                  keyboardType: TextInputType.visiblePassword,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(hintText: '1-3, 5', errorText: _range.text.isNotEmpty && rangePages == null ? l.rangeSyntax : null),
                ),
              ],
              if (_file != null && !_encrypted) ...[
                const SizedBox(height: PSpace.sm),
                SizedBox(
                  height: 132,
                  child: PdfDocLoader(path: _file!.path, builder: (context, pdf) => _pageStrip(pdf, rangePages)),
                ),
              ],
            ],
          ],
          if (from != null && handover == null) ...[
            section(l.convertEngineConfig, ''),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PdfNovaChoiceCard(
                    title: l.convertOnDevice,
                    subtitle: localFid == null ? l.convertEngineLocalNone : l.convertEngineLocalSub,
                    icon: Icons.phonelink_lock_outlined,
                    selected: !cloud && localFid != null,
                    enabled: localFid != null,
                    onTap: () => setState(() => _useCloud = false),
                  ),
                  const SizedBox(height: PSpace.sm),
                  // No conversion server in this build: say so in one line instead of showing a greyed-out "feature".
                  if (remoteFid == null)
                    EditorInfoBar(icon: Icons.cloud_off_outlined, text: l.convertEngineCloudNone)
                  else
                    PdfNovaChoiceCard(title: l.convertCloudHigh, subtitle: l.convertEngineCloudSub, icon: Icons.cloud_outlined, selected: cloud, onTap: () => setState(() => _useCloud = true)),
                  if (widget.fromPdf && !cloud && _target != DocFormat.pptx) ...[
                    const SizedBox(height: PSpace.sm),
                    PdfNovaSwitchRow(title: l.convertOcr, subtitle: l.convertOcrSub, value: _ocr, onChanged: (v) => setState(() => _ocr = v), tinted: false),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: PSpace.md),
          if (needsCloud)
            CloudNotConfiguredCard(message: l.convertNeedsCloud)
          else if (handover == null && from != null && fidelity == null)
            EditorInfoBar(icon: Icons.block_rounded, text: l.convertUnsupported, warning: true)
          else if (handover == null && fidelity != null)
            PdfNovaNoteCard(title: cloud ? l.convertCloudHigh : l.convertOnDeviceTitle, body: OfficeConvertScreen.fidelityNote(l, fidelity, to), icon: cloud ? Icons.cloud_outlined : Icons.shield_outlined),
          if (cloud) ...[const SizedBox(height: PSpace.sm), EditorInfoBar(icon: Icons.shield_outlined, text: l.convertPrivacy)],
          if (!widget.fromPdf) ...[
            PdfNovaCapsLabel(l.convertOtherTools),
            for (final (name, sub, icon, route) in [
              (l.toolImageToPdf, l.toolImageToPdfSub, Icons.photo_library_outlined, '/image-to-pdf'),
              (l.toolWebToPdf, l.toolWebToPdfSub, Icons.public_outlined, '/web-to-pdf'),
              (l.toolTextToPdf, l.toolTextToPdfSub, Icons.description_outlined, '/text-to-pdf'),
            ]) ...[
              PdfNovaChoiceCard(title: name, subtitle: sub, icon: icon, selected: false, trailingIcon: Icons.chevron_right_rounded, onTap: () => context.push(route)),
              const SizedBox(height: PSpace.sm),
            ],
          ],
        ],
      ),
    );
  }
}
