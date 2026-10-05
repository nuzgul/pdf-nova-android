import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/analytics/analytics.dart';
import '../../core/design_system/design_system.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/files/document_repository.dart';
import '../../core/ocr/ocr_service.dart';
import '../../core/ocr/searchable_pdf.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../image_to_pdf/image_to_pdf_screen.dart' show pickImagesToWork;
import '../page_organizer/page_grid.dart';
import '../scan_review/scan_export_screen.dart' show ocrServiceProvider;
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import 'ocr_language.dart';

enum _OcrProfile { accuracy, balanced, speed }

/// Stitch "OCR text (on device)" / "Searchable PDF" (design_reference/v2/ocr.png, searchable.png). OCR on an
/// existing PDF: extract text (TXT) or add an invisible text layer (searchable PDF); original page content is never
/// rasterised in searchable mode. A one-page test shows what the engine reads (with its confidence) before the
/// whole document is processed.
class OcrScreen extends ConsumerStatefulWidget {
  const OcrScreen({super.key, required this.docId, this.searchable = false});
  final String docId;
  final bool searchable;
  @override
  ConsumerState<OcrScreen> createState() => _OcrScreenState();
}

class _OcrScreenState extends ConsumerState<OcrScreen> {
  late bool _searchable = widget.searchable;
  late OcrLanguage _lang = ocrLanguageFromSetting(ref.read(settingsProvider).ocrLanguage);
  final _range = TextEditingController();
  bool _all = true;
  List<String> _images = const []; // text mode: photos instead of the PDF
  _OcrProfile _profile = _OcrProfile.balanced;
  bool _enhance = true;
  bool _copy = false; // text mode: also copy the result to the clipboard
  int _page = 0; // previewed page
  bool _testing = false;
  ({int page, String text, double? confidence, int words})? _test;
  Object? _testError;
  int? _pageChars; // text-layer characters on the previewed page

  double get _dpi => switch (_profile) {
    _OcrProfile.accuracy => 400,
    _OcrProfile.balanced => 300,
    _OcrProfile.speed => 200,
  };

  @override
  void dispose() {
    _range.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    final paths = await pickImagesToWork(context, ref);
    if (paths.isNotEmpty && mounted) setState(() => _images = paths);
  }

  Future<void> _inspect(PdfDocument pdf) async {
    try {
      final t = await pdf.pages[_page].loadText();
      if (mounted) setState(() => _pageChars = t?.fullText.replaceAll(RegExp(r'\s'), '').length ?? 0);
    } catch (_) {
      if (mounted) setState(() => _pageChars = null);
    }
  }

  /// OCR of the previewed page only, with the current settings.
  Future<void> _testPage(String path, String? password) async {
    setState(() {
      _testing = true;
      _testError = null;
    });
    try {
      final r = await ocrPdf(
        path,
        service: ref.read(ocrServiceProvider),
        language: _lang,
        workDir: await ref.read(documentRepositoryProvider).workDir(),
        password: password,
        onlyPages: [_page],
        skipPagesWithText: false,
        dpi: _dpi,
        enhance: _enhance,
      );
      final po = r.pages.firstOrNull;
      final lines = po?.ocr.lines ?? const <OcrLine>[];
      final conf = [for (final ln in lines) ?ln.confidence];
      if (mounted) {
        setState(() {
          _test = (page: _page, text: po?.ocr.text ?? '', confidence: conf.isEmpty ? null : conf.reduce((a, b) => a + b) / conf.length, words: RegExp(r'\S+').allMatches(po?.ocr.text ?? '').length);
        });
      }
    } catch (e) {
      if (mounted) setState(() => _testError = e);
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Widget _card(List<Widget> children, {Color? color, EdgeInsets padding = const EdgeInsets.all(12)}) {
    final c = context.pc;
    return Container(
      padding: padding,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: color ?? c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: color == null ? PShadow.card(c) : null),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _option(bool on, IconData icon, String title, String sub, VoidCallback onTap, {String? badge}) {
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: on ? c.card : Colors.transparent,
        elevation: on ? 1 : 0,
        shadowColor: Colors.black12,
        borderRadius: BorderRadius.circular(PRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.card),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(color: on ? c.brandStrong : c.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.sm)),
                  child: Icon(icon, size: 18, color: on ? Colors.white : c.textSecondary),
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
                          Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
                          if (badge != null) StitchPill(badge, color: c.successOn, background: c.successTint.withValues(alpha: .5)),
                        ],
                      ),
                      Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 20, color: on ? c.brandStrong : c.outlineVariant),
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
      builder: (context, doc, password) => PdfDocLoader(
        path: doc.path,
        password: password,
        builder: (context, pdf) {
          final count = pdf.pages.length;
          if (_pageChars == null) WidgetsBinding.instance.addPostFrameCallback((_) => _inspect(pdf));
          final photos = !_searchable && _images.isNotEmpty;
          List<int>? pages;
          String? rangeError;
          if (!_all) {
            try {
              pages = parsePageSelection(_range.text, count).map((p) => p - 1).toList();
            } on FormatException {
              rangeError = _range.text.isEmpty ? null : l.rangeSyntax;
            }
          }
          final selected = photos ? _images.length : (_all ? count : (pages?.length ?? 0));
          final test = _test;
          return ToolScaffold(
            toolId: _searchable ? 'searchable_pdf' : 'ocr',
            title: _searchable ? l.toolSearchable : l.toolOcr,
            actionLabel: _searchable ? l.ocrCreateSearchable : l.ocrRun,
            actionIcon: _searchable ? Icons.manage_search_rounded : Icons.bolt_rounded,
            analyticsEvent: AnalyticsEvent.ocrCompleted,
            canRun: photos || _all || pages != null,
            secondaryAction: photos ? null : (label: l.ocrTestPage(_page + 1), icon: Icons.science_outlined, onPressed: _testing ? null : () => _testPage(doc.path, password)),
            run: (progress) async {
              if (photos) {
                final sections = <(String, String)>[];
                for (final (i, path) in _images.indexed) {
                  if (progress.cancelled) throw const PdfNovaFailure(FailureKind.cancelled);
                  progress.report(i, _images.length, label: l.ocrRecognizing);
                  final page = await ref.read(ocrServiceProvider).recognize(path, _lang);
                  if (!page.isEmpty) sections.add((l.ocrPhotoN(i + 1), page.text));
                }
                if (sections.isEmpty) throw const PdfNovaFailure(FailureKind.noTextFound);
                final all = [for (final (h, t) in sections) '--- $h ---\n$t\n'].join('\n');
                if (_copy) await Clipboard.setData(ClipboardData(text: all));
                return ToolOutput([
                  ToolResultFile(name: '${l.ocrPhotos} (OCR).txt', sourceType: SourceType.ocr, bytes: utf8.encode(all)),
                ], details: (context, _) => _TextResult(text: all, sections: sections));
              }
              final work = await ref.read(documentRepositoryProvider).workDir();
              final r = await ocrPdf(
                doc.path,
                service: ref.read(ocrServiceProvider),
                language: _lang,
                workDir: work,
                password: password,
                onlyPages: _all ? null : pages,
                skipPagesWithText: _searchable,
                onProgress: (d, t) => progress.report(d, t, label: l.ocrRecognizing),
                isCancelled: () => progress.cancelled,
                dpi: _dpi,
                enhance: _enhance,
              );
              final recognised = r.pages.where((p) => !p.ocr.isEmpty).toList();
              if (recognised.isEmpty) {
                throw PdfNovaFailure(r.skipped > 0 ? FailureKind.alreadySearchable : FailureKind.noTextFound);
              }
              final base = p.basenameWithoutExtension(doc.displayName);
              if (_searchable) {
                progress.indeterminate(l.ocrAddingLayer);
                // Page by page: a page whose words can't be read back is left without a layer (counted as without
                // text), the others are searchable.
                final layer = await searchableLayer(doc.path, recognised, password: password);
                final bytes = layer.pdf;
                final empty = r.pages.length - layer.pages.length;
                return ToolOutput([
                  ToolResultFile(name: '$base searchable.pdf', sourceType: SourceType.ocr, bytes: bytes),
                ], details: (context, _) => _OcrSummary(recognised: layer.pages.length, skipped: r.skipped, empty: empty, language: ocrLanguageLabel(l, _lang)));
              }
              final text = StringBuffer();
              for (final po in r.pages) {
                text
                  ..writeln('--- ${l.commonPageOf(po.pageIndex + 1, count)} ---')
                  ..writeln(po.ocr.text)
                  ..writeln();
              }
              final all = text.toString();
              if (_copy) await Clipboard.setData(ClipboardData(text: all));
              final sections = [for (final po in recognised) (l.commonPageOf(po.pageIndex + 1, count), po.ocr.text)];
              return ToolOutput([ToolResultFile(name: '$base (OCR).txt', sourceType: SourceType.ocr, bytes: utf8.encode(all))], details: (context, _) => _TextResult(text: all, sections: sections));
            },
            body: ListView(
              padding: const EdgeInsets.all(PSpace.margin),
              children: [
                PdfNovaScrollCue(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final lg in OcrLanguage.values)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: PdfNovaFilterChip(
                              label: ocrLanguageLabel(l, lg),
                              icon: _lang == lg ? Icons.check_circle_outline_rounded : null,
                              selected: _lang == lg,
                              onTap: () => setState(() {
                                _lang = lg;
                                _test = null;
                              }),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(_lang == OcrLanguage.auto ? l.ocrAutoNote : (_lang == OcrLanguage.ar ? l.ocrArabicNote : l.ocrLatinNote), style: PType.labelSm.copyWith(color: c.textTertiary)),
                const SizedBox(height: 12),
                _card(padding: EdgeInsets.zero, [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: count > 1
                              ? () async {
                                  final v = await pickPageSheet(context, pdf, _page);
                                  if (v != null) {
                                    setState(() {
                                      _page = v;
                                      _pageChars = null;
                                      _test = null;
                                    });
                                  }
                                }
                              : null,
                          child: SizedBox(
                            width: 64,
                            height: 84,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(color: c.border),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: PdfPageView(document: pdf, pageNumber: _page + 1, maximumDpi: 40),
                                  ),
                                ),
                                Positioned(
                                  left: 4,
                                  bottom: 4,
                                  child: StitchPill('P. ${(_page + 1).toString().padLeft(2, '0')}', color: Colors.white, background: Colors.black54),
                                ),
                              ],
                            ),
                          ),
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
                                [l.commonPageOf(_page + 1, count), if (_pageChars != null) _pageChars! >= 40 ? l.ocrHasTextLayer : l.ocrScanDetected].join(' • '),
                                style: PType.bodySm.copyWith(color: c.textSecondary),
                              ),
                              const SizedBox(height: 6),
                              StitchPill(l.ocrOnDeviceEngine, icon: Icons.bolt_rounded, color: c.successOn, background: c.successTint.withValues(alpha: .6)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    color: c.container,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      children: [
                        Icon(Icons.lock_outline_rounded, size: 16, color: c.tertiary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(l.ocrNoUpload, style: PType.labelSm.copyWith(color: c.textSecondary)),
                        ),
                      ],
                    ),
                  ),
                ]),
                const SizedBox(height: PSpace.md),
                PdfNovaSegmented<bool>(
                  value: _searchable,
                  onChanged: (v) => setState(() => _searchable = v),
                  segments: [(value: false, label: l.ocrModeText, icon: Icons.text_snippet_outlined), (value: true, label: l.ocrModeSearchable, icon: Icons.manage_search_rounded)],
                ),
                const SizedBox(height: PSpace.md),
                _card([
                  Row(
                    children: [
                      Icon(Icons.tune_rounded, size: 20, color: c.brandStrong),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(l.ocrProfile, style: PType.titleSm.copyWith(color: c.textPrimary)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
                    child: Column(
                      children: [
                        _option(_profile == _OcrProfile.accuracy, Icons.verified_outlined, l.ocrAccuracy, l.ocrAccuracySub, () => setState(() => _profile = _OcrProfile.accuracy)),
                        _option(
                          _profile == _OcrProfile.balanced,
                          Icons.balance_rounded,
                          l.ocrBalanced,
                          l.ocrBalancedSub,
                          () => setState(() => _profile = _OcrProfile.balanced),
                          badge: l.protectRecommended,
                        ),
                        _option(_profile == _OcrProfile.speed, Icons.speed_rounded, l.ocrSpeed, l.ocrSpeedSub, () => setState(() => _profile = _OcrProfile.speed)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.auto_fix_high_rounded, size: 20, color: c.textSecondary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.ocrEnhance, style: PType.titleSm.copyWith(color: c.textPrimary)),
                            Text(l.ocrEnhanceSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      StitchToggle(value: _enhance, onChanged: (v) => setState(() => _enhance = v), semanticLabel: l.ocrEnhance),
                    ],
                  ),
                ]),
                if (!photos) ...[
                  const SizedBox(height: PSpace.md),
                  _card([
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(color: test == null ? c.outline : c.tertiary, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(l.ocrTextLayer, style: PType.titleSm.copyWith(color: c.textPrimary)),
                        ),
                        if (test != null)
                          StitchPill(
                            [if (test.confidence != null) l.ocrConfidence((test.confidence! * 100).round()), l.translateWords(test.words)].join(' • '),
                            color: c.successOn,
                            background: c.successTint.withValues(alpha: .5),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (_testing)
                      const LinearProgressIndicator()
                    else if (_testError != null)
                      Text(failureMessage(l, _testError!), style: PType.bodySm.copyWith(color: c.error))
                    else if (test == null)
                      Text(l.ocrTestHint, style: PType.bodySm.copyWith(color: c.textSecondary))
                    else ...[
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          StitchSmallButton(
                            label: l.ocrCopyAll,
                            icon: Icons.content_copy_rounded,
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: test.text));
                              showPdfNovaSnack(context, l.commonCopied);
                            },
                          ),
                          StitchSmallButton(
                            label: l.commonShare,
                            icon: Icons.ios_share_rounded,
                            onPressed: () => SharePlus.instance.share(ShareParams(text: test.text)),
                          ),
                          if (!_searchable) StitchSmallButton(label: l.ocrModeSearchable, icon: Icons.picture_as_pdf_outlined, onPressed: () => setState(() => _searchable = true)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 120,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(PRadius.sm),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: PdfPageView(document: pdf, pageNumber: test.page + 1, maximumDpi: 72, alignment: Alignment.topCenter),
                              ),
                              Positioned(
                                left: 8,
                                bottom: 8,
                                child: StitchPill(l.ocrRawScan, color: Colors.white, background: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(l.ocrExtracted.toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
                            const SizedBox(height: 6),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 220),
                              child: SingleChildScrollView(
                                child: SelectableText(test.text.isEmpty ? l.ocrNothingRead : test.text, style: PType.bodyMd.copyWith(color: c.textPrimary, height: 1.5)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ]),
                ],
                const SizedBox(height: PSpace.md),
                _card([
                  Row(
                    children: [
                      Icon(Icons.output_rounded, size: 20, color: c.brandStrong),
                      const SizedBox(width: 8),
                      Text(l.ocrOutput, style: PType.titleSm.copyWith(color: c.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _option(_searchable, Icons.layers_outlined, l.ocrEmbedLayer, l.ocrSearchableInfo, () => setState(() => _searchable = true)),
                  _option(!_searchable, Icons.text_snippet_outlined, l.ocrExtractTxt, l.ocrTextInfo, () => setState(() => _searchable = false)),
                  if (!_searchable) ...[
                    PdfNovaSwitchRow(title: l.ocrCopyToo, value: _copy, onChanged: (v) => setState(() => _copy = v), tinted: false),
                    PdfNovaCapsLabel(l.ocrSource),
                    PdfNovaChoiceCard(
                      title: doc.displayName,
                      subtitle: l.commonPages(count),
                      icon: Icons.picture_as_pdf_outlined,
                      selected: _images.isEmpty,
                      onTap: () => setState(() => _images = const []),
                    ),
                    const SizedBox(height: PSpace.sm),
                    PdfNovaChoiceCard(
                      title: l.ocrPhotos,
                      subtitle: _images.isEmpty ? l.ocrPhotosSub : l.ocrPhotosPicked(_images.length),
                      icon: Icons.photo_library_outlined,
                      selected: _images.isNotEmpty,
                      trailingIcon: _images.isEmpty ? Icons.add_photo_alternate_outlined : null,
                      onTap: _pickPhotos,
                    ),
                  ],
                ]),
                if (!photos) ...[
                  const SizedBox(height: PSpace.md),
                  _card([
                    Row(
                      children: [
                        Expanded(
                          child: Text(l.convertPageScope, style: PType.titleSm.copyWith(color: c.textPrimary)),
                        ),
                        Text(
                          l.commonPages(selected),
                          style: PType.labelSm.copyWith(color: c.brandStrong, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    PdfNovaSegmented<bool>(
                      value: _all,
                      onChanged: (v) => setState(() => _all = v),
                      segments: [(value: true, label: l.translateAllPagesN(count), icon: null), (value: false, label: l.designCustomRange, icon: null)],
                    ),
                    if (!_all) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _range,
                        onChanged: (_) => setState(() {}),
                        keyboardType: TextInputType.visiblePassword,
                        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,\- ]'))],
                        decoration: InputDecoration(hintText: '1-3, 5', errorText: rangeError),
                      ),
                    ],
                  ]),
                ],
                const SizedBox(height: PSpace.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.phonelink_lock_outlined, size: 18, color: c.success),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(l.ocrOnDevice, style: PType.bodySm.copyWith(color: c.textSecondary)),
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

class _OcrSummary extends StatelessWidget {
  const _OcrSummary({required this.recognised, required this.skipped, required this.empty, required this.language});
  final String language;
  final int recognised;
  final int skipped;
  final int empty; // pages OCR found no text on: they stay image-only, and the summary says so
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return PdfNovaCard(
      color: c.container,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_rounded, color: c.success),
              const SizedBox(width: 8),
              Expanded(child: Text(l.ocrVerified, style: PType.titleMd)),
            ],
          ),
          const SizedBox(height: 6),
          Text(l.ocrSummary(recognised, skipped), style: PType.bodySm.copyWith(color: c.textSecondary)),
          const SizedBox(height: 4),
          Text('${l.settingsOcrLanguage}: $language', style: PType.bodySm.copyWith(color: c.textSecondary)),
          if (empty > 0) ...[const SizedBox(height: 6), Text(l.ocrPagesWithoutText(empty), style: PType.bodySm.copyWith(color: c.warningOn))],
        ],
      ),
    );
  }
}

/// The recognised text: copy, share, and search with the page (or photo) each match is on.
class _TextResult extends StatefulWidget {
  const _TextResult({required this.text, required this.sections});
  final String text;
  final List<(String, String)> sections; // (page or photo label, text)
  @override
  State<_TextResult> createState() => _TextResultState();
}

class _TextResultState extends State<_TextResult> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final q = _query.trim().toLowerCase();
    final hits = q.isEmpty
        ? const <(String, String)>[]
        : [
            for (final (label, text) in widget.sections)
              for (final line in text.split('\n'))
                if (line.toLowerCase().contains(q)) (label, line.trim()),
          ];
    final words = RegExp(r'\S+').allMatches(widget.sections.map((s) => s.$2).join(' ')).length;
    return PdfNovaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.ocrResult, style: PType.titleMd)),
              IconButton(
                tooltip: l.commonCopy,
                icon: const Icon(Icons.content_copy_rounded),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: widget.text));
                  showPdfNovaSnack(context, l.commonCopied);
                },
              ),
              IconButton(
                tooltip: l.commonShare,
                icon: const Icon(Icons.share_outlined),
                onPressed: () => SharePlus.instance.share(ShareParams(text: widget.text)),
              ),
            ],
          ),
          Text(l.ocrTextStats(words, widget.sections.length), style: PType.bodySm.copyWith(color: c.textSecondary)),
          const SizedBox(height: PSpace.sm),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(isDense: true, prefixIcon: const Icon(Icons.search_rounded), hintText: l.ocrSearchHint),
          ),
          const SizedBox(height: PSpace.sm),
          if (q.isNotEmpty) ...[
            Text(
              l.ocrMatches(hits.length),
              style: PType.labelMd.copyWith(color: c.brand, fontWeight: FontWeight.w600),
            ),
            for (final (label, line) in hits.take(50))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: c.aiTint, borderRadius: BorderRadius.circular(6)),
                      child: Text(label, style: PType.labelSm.copyWith(color: c.brand)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: SelectableText(line, style: PType.bodySm)),
                  ],
                ),
              ),
            const SizedBox(height: PSpace.sm),
          ],
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: SingleChildScrollView(
              child: SelectableText(widget.text, style: PType.bodyMd.copyWith(color: c.textPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}
