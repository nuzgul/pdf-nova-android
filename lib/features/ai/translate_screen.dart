import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/ai/doc_index.dart';
import '../../core/ai/offline_translation.dart';
import '../../core/ai/translation_tools.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart' show SourceType;
import '../../core/pdf/sf_ops.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../conversion/simple_tools.dart' show bilingualPdf, textToPdf;
import '../files/document_actions.dart' show openDocument, pickDocuments, shareFiles;
import '../files/document_thumbnail.dart';
import '../files/save_location.dart';
import '../premium/profile_sheet.dart';
import '../tools/tool_info_sheet.dart';
import '../tools/tool_registry.dart';
import 'ai_assistant_screen.dart' show cloudAiProvider;
import 'cloud_gate.dart';
import '../tools/workspace_ui.dart';
import '../viewer/password_sheet.dart' show askPdfPassword;
import 'translate_layout.dart';

enum _Scope { text, range, document }

const translateLanguages = ['en', 'fr', 'ar', 'es', 'de', 'it'];

String languageName(AppLocalizations l, String code) => switch (code) {
  'en' => l.langEnglish,
  'fr' => l.langFrench,
  'ar' => l.langArabic,
  'es' => l.langSpanish,
  'de' => l.langGerman,
  _ => l.langItalian,
};

/// Stitch "Translate" (design_reference/v2/translate.png + translate_synth.png): language direction with a
/// detected (or chosen) source, on-device (ML Kit, nothing sent) or cloud processing, register, scope (all
/// pages / range / pasted text), glossary & entity lock, bilingual two-column output, a live per-page preview with
/// read-aloud, and the "Ask across PDFs" shortcut. Without a configured cloud model — or in Offline mode — the screen
/// says so plainly and sends nothing.
class TranslateScreen extends ConsumerStatefulWidget {
  const TranslateScreen({super.key, this.docId});
  final String? docId;
  @override
  ConsumerState<TranslateScreen> createState() => _TranslateScreenState();
}

class _TranslateScreenState extends ConsumerState<TranslateScreen> {
  final _text = TextEditingController();
  final _range = TextEditingController(); // selected pages, "1-3, 5"
  final _glossary = TextEditingController(); // terms kept as written, comma-separated
  Document? _doc;
  final _extraDocs = <Document>[]; // "Ask across PDFs"
  AiCorpus? _corpus;
  (int, int)? _ocr; // scanned pages being read: done, total
  late _Scope _scope = widget.docId == null ? _Scope.text : _Scope.document;
  late String _target = _defaultTarget();
  String? _register; // null: general
  bool _lock = true;
  bool _bilingual = false;
  bool _keepLayout = false; // "Preserve exact layout" (round 20): the PDF itself, translated in place
  Document? _layoutDoc; // its result: the translated copy, shown above the live preview
  List<String> _layoutNotes = const [];
  bool _busy = false;
  String? _result;
  final _resultKey = GlobalKey(); // the result lands far below the button: scrolled into view (QA-012)
  final _scroll = ScrollController();
  String? _resultSource; // what was translated, for the side-by-side view and the bilingual PDF
  bool _sideBySide = false;
  Object? _error;
  int _previewPage = 0;
  final _previews = <int, String>{};
  bool _previewBusy = false;
  FlutterTts? _tts;
  // On-device engine (ML Kit): text never leaves the phone.
  final _offline = OfflineTranslation();
  bool? _onDevice; // null until chosen: on-device when the cloud isn't usable
  String? _from; // source language chosen by the user (null: detected)
  final _models = <String, bool>{}; // language -> model downloaded
  String? _downloading; // language whose model is downloading
  (int, int)? _deviceProgress;

  String _defaultTarget() {
    final ui = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return translateLanguages.contains(ui) ? ui : 'en';
  }

  @override
  void initState() {
    super.initState();
    if (widget.docId != null) WidgetsBinding.instance.addPostFrameCallback((_) => _loadDoc());
    _refreshModels();
  }

  Future<void> _refreshModels() async {
    for (final code in OfflineTranslation.languages) {
      try {
        final ok = await _offline.isDownloaded(code);
        if (mounted) setState(() => _models[code] = ok);
      } catch (_) {
        // ML Kit unavailable (tests, unsupported device): shown as not downloaded
      }
    }
  }

  /// Downloads the models [codes] one after the other; false when one failed.
  Future<bool> _download(List<String> codes) async {
    for (final code in codes) {
      setState(() => _downloading = code);
      var ok = false;
      try {
        ok = await _offline.download(code);
      } catch (_) {
        ok = false;
      }
      if (!mounted) return false;
      setState(() {
        _downloading = null;
        _models[code] = ok;
      });
      if (!ok) {
        showPdfNovaSnack(context, context.l10n.translateModelFailed);
        return false;
      }
    }
    return true;
  }

  Future<void> _manageModels() async {
    final l = context.l10n;
    await showPdfNovaSheet<void>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          final c = ctx.pc;
          return PdfNovaSheetBody(
            icon: Icons.download_for_offline_outlined,
            title: l.translateManageModels,
            message: l.translateModelsBody,
            child: Column(
              children: [
                for (final code in OfflineTranslation.languages)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(languageName(l, code), style: PType.titleSm.copyWith(color: c.textPrimary)),
                        ),
                        if (_downloading == code)
                          const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        else if (code == 'en')
                          StitchBadge(l.translateModelBuiltIn, tone: StitchBadgeTone.neutral)
                        else if (_models[code] == true) ...[
                          StitchBadge(l.translateModelDownloaded, tone: StitchBadgeTone.tertiary),
                          IconButton(
                            tooltip: l.commonDelete,
                            icon: Icon(Icons.delete_outline_rounded, color: c.error),
                            onPressed: () async {
                              await _offline.delete(code).catchError((_) => false);
                              await _refreshModels();
                              set(() {});
                            },
                          ),
                        ] else
                          StitchSmallButton(
                            label: l.translateDownloadModels,
                            icon: Icons.download_rounded,
                            onPressed: _downloading != null
                                ? null
                                : () async {
                                    set(() => _downloading = code);
                                    await _download([code]);
                                    set(() {});
                                  },
                          ),
                      ],
                    ),
                  ),
              ],
            ),
            primary: PdfNovaSecondaryButton(label: l.commonClose, onPressed: () => Navigator.pop(ctx)),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _text.dispose();
    _range.dispose();
    _glossary.dispose();
    _scroll.dispose();
    _tts?.stop();
    super.dispose();
  }

  Future<void> _loadDoc() async {
    final d = await ref.read(documentRepositoryProvider).byId(widget.docId!);
    if (d == null || !mounted) return;
    setState(() => _doc = d);
    try {
      final loaded = await loadCorpus(context, [d], onOcr: (n, t) => mounted ? setState(() => _ocr = (n, t)) : null);
      if (mounted) setState(() => _corpus = loaded?.$1);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  List<String> get _pageTexts => _corpus?.pageTexts.first ?? const <String>[];

  String get _source => switch (_scope) {
    _Scope.text => _text.text.trim(),
    _Scope.range => [for (final n in _rangePages ?? const <int>[]) _pageTexts.elementAtOrNull(n - 1) ?? ''].join('\n\n').trim(),
    _Scope.document => _pageTexts.join('\n\n').trim(),
  };

  List<int>? get _rangePages {
    final n = _pageTexts.length;
    try {
      return n == 0 ? null : parsePageSelection(_range.text, n);
    } on FormatException {
      return null;
    }
  }

  String? get _detected => _from ?? detectLanguage(_scope == _Scope.text ? _text.text : _pageTexts.take(5).join('\n'));

  bool get _device => _onDevice ?? (ref.read(cloudAiProvider) == null);

  /// Locks the glossary and entities, translates (on this phone, or with the cloud AI), puts them back.
  /// On-device: nothing is sent anywhere; missing language models are downloaded first.
  Future<String> _run(String source) async {
    final locked = _lock ? lockTerms(source, _glossary.text.split(',')) : (text: source, locked: const <String>[]);
    if (_device) {
      final from = _detected;
      if (from == null) {
        showPdfNovaSnack(context, context.l10n.translateNeedSource);
        throw const _Cancelled();
      }
      final missing = await _offline.missing(from, _target);
      if (missing.isNotEmpty && !await _download(missing)) throw const _Cancelled();
      final out = await _offline.translate(locked.text, from: from, to: _target, onProgress: (d, t) => mounted ? setState(() => _deviceProgress = (d, t)) : null);
      if (mounted) setState(() => _deviceProgress = null);
      return unlockTerms(out, locked.locked);
    }
    final provider = await requireCloud(context, ref);
    if (provider == null) throw const _Cancelled();
    final String out;
    try {
      out = await provider.translate(locked.text, targetLanguage: _target, register: _register);
    } catch (_) {
      ref.read(rewardedFlowProvider).returnAiUnlock(); // a failed call keeps the two watched ads (no-op for Pro)
      rethrow;
    }
    return unlockTerms(out, locked.locked);
  }

  Future<void> _translate() async {
    final l = context.l10n;
    final source = _source;
    if (source.isEmpty) {
      showPdfNovaSnack(context, _scope == _Scope.text ? l.translateHintText : l.aiNoTextBody);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
      _layoutDoc = null;
    });
    try {
      final out = await _run(source);
      if (mounted) {
        setState(() {
          _result = out;
          _resultSource = source;
        });
        _showResult();
      }
    } on _Cancelled {
      // consent declined / quota reached: the gate already told the user
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// "Preserve exact layout" (round 20): the document's paragraphs translated on this phone and written back in place
  /// ([readLayoutBlocks] / [writeTranslatedLayout]), saved as a new PDF. Scanned pages stay as they are.
  Future<void> _translateLayout() async {
    final l = context.l10n;
    final d = _doc;
    final from = _detected;
    if (d == null) return;
    if (from == null) {
      showPdfNovaSnack(context, l.translateNeedSource);
      return;
    }
    final total = _pageTexts.isNotEmpty ? _pageTexts.length : (d.pageCount ?? 0);
    final pages = _scope == _Scope.range ? [for (final n in _rangePages ?? const <int>[]) n - 1] : [for (var i = 0; i < total; i++) i];
    if (pages.isEmpty) return;
    String? password;
    if (d.encrypted) {
      password = await askPdfPassword(context, d.path);
      if (password == null || !mounted) return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
      _layoutDoc = null;
    });
    try {
      final missing = await _offline.missing(from, _target);
      if (missing.isNotEmpty && !await _download(missing)) return;
      final read = await readLayoutBlocks(d.path, pages, password: password);
      if (read.blocks.isEmpty) {
        if (mounted) showPdfNovaSnack(context, l.translateLayoutNoText);
        return;
      }
      // Each different text once: running headers and footers repeat on every page.
      final unique = {for (final b in read.blocks) b.text}.toList();
      final terms = _glossary.text.split(',');
      final locked = [for (final t in unique) _lock ? lockTerms(t, terms) : (text: t, locked: const <String>[])];
      final out = await _offline.translateAll([for (final x in locked) x.text], from: from, to: _target, onProgress: (n, t) => mounted ? setState(() => _deviceProgress = (n, t)) : null);
      final byText = {for (var i = 0; i < out.length; i++) unique[i]: unlockTerms(out[i], locked[i].locked)};
      final texts = [for (final b in read.blocks) byText[b.text]!];
      final written = await writeTranslatedLayout(d.path, read.blocks, texts, rtl: _target == 'ar', password: password);
      final base = d.displayName.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), '');
      final doc = await ref.read(documentRepositoryProvider).saveBytes(written.pdf, '$base (${_target.toUpperCase()}).pdf', sourceType: SourceType.converted);
      if (!mounted) return;
      final savedTo = await publishSaved(context, ref, [doc]);
      if (!mounted) return;
      setState(() {
        _layoutDoc = doc;
        _layoutNotes = [
          savedTo == null ? l.savedOk : l.successSavedTo(savedTo.shown),
          if (read.textless > 0) l.translateLayoutScansKept(read.textless),
          if (written.written < texts.length) l.translateLayoutKeptOriginal(texts.length - written.written),
        ];
      });
      _showResult();
    } on _Cancelled {
      // the model download said why
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _deviceProgress = null;
        });
      }
    }
  }

  /// Scrolls the result card (above the live preview) into view.
  void _showResult() => WidgetsBinding.instance.addPostFrameCallback((_) async {
    final ctx = _resultKey.currentContext;
    if (ctx != null && ctx.mounted) await Scrollable.ensureVisible(ctx, duration: PMotion.of(ctx, const Duration(milliseconds: 300)), alignment: .05);
  });

  Future<void> _translatePreview() async {
    final source = (_pageTexts.elementAtOrNull(_previewPage) ?? '').trim();
    if (source.isEmpty) {
      showPdfNovaSnack(context, context.l10n.aiNoTextBody);
      return;
    }
    setState(() => _previewBusy = true);
    try {
      final out = await _run(source);
      if (mounted) setState(() => _previews[_previewPage] = out);
    } on _Cancelled {
      // handled by the gate
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(context.l10n, e));
    } finally {
      if (mounted) setState(() => _previewBusy = false);
    }
  }

  Future<void> _speak(String text, String? lang) async {
    final tts = _tts ??= FlutterTts();
    await tts.stop();
    if (lang != null) await tts.setLanguage(lang);
    await tts.speak(text.length > 3800 ? text.substring(0, 3800) : text);
  }

  Future<void> _saveAsPdf() async {
    final l = context.l10n;
    final text = _result;
    if (text == null) return;
    try {
      final bilingual = _bilingual && _resultSource != null;
      final fonts = await Fonts.load();
      final bytes = bilingual
          ? await bilingualPdf(pairParagraphs(_resultSource!, text), fonts, leftTitle: _detected == null ? l.translateOriginal : languageName(l, _detected!), rightTitle: languageName(l, _target))
          : await textToPdf(text, fonts);
      final base = _doc == null ? 'Translation' : _doc!.displayName.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), '');
      final doc = await ref.read(documentRepositoryProvider).saveBytes(bytes, '$base (${bilingual ? '+' : ''}${_target.toUpperCase()}).pdf', sourceType: SourceType.converted);
      final savedTo = mounted ? await publishSaved(context, ref, [doc]) : null;
      if (mounted) showPdfNovaSnack(context, savedTo == null ? l.savedOk : l.successSavedTo(savedTo.shown), actionLabel: l.viewFile, onAction: () => openDocument(context, doc));
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(l, e));
    }
  }

  Future<void> _addAcross() async {
    final picked = await pickDocuments(context, ref, multi: true);
    if (!mounted || picked.isEmpty) return;
    setState(() {
      for (final d in picked) {
        if (d.id != _doc?.id && _extraDocs.every((x) => x.id != d.id)) _extraDocs.add(d);
      }
    });
  }

  void _askAcross() {
    final ids = [?_doc?.id, for (final d in _extraDocs) d.id];
    if (ids.length < 2) {
      showPdfNovaSnack(context, context.l10n.translateAcrossNeedTwo);
      return;
    }
    context.push('/ai/multi?doc=${ids.first}&docs=${ids.skip(1).join(',')}&start=conflicts');
  }

  /// On-device: the models this translation needs, downloaded or not, and the way to get / manage them.
  Widget _modelStatus(String? from) {
    final l = context.l10n;
    final c = context.pc;
    final needed = {?from, _target}.where((code) => code != 'en').toList();
    final missing = needed.where((code) => _models[code] != true).toList();
    return Container(
      key: const Key('modelStatus'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final code in needed)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(_models[code] == true ? Icons.check_circle_rounded : Icons.download_for_offline_outlined, size: 16, color: _models[code] == true ? c.successOn : c.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _downloading == code
                          ? l.translateDownloading(languageName(l, code))
                          : (_models[code] == true ? l.translateModelReady(languageName(l, code)) : l.translateModelMissing(languageName(l, code))),
                      style: PType.labelMd.copyWith(color: c.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          if (_downloading != null) const Padding(padding: EdgeInsets.symmetric(vertical: 4), child: LinearProgressIndicator()),
          if (_deviceProgress case (final d, final t)) Text(l.translateDeviceProgress(d, t), style: PType.labelSm.copyWith(color: c.textSecondary)),
          Wrap(
            spacing: 8,
            children: [
              if (missing.isNotEmpty)
                StitchSmallButton(key: const Key('downloadModels'), label: l.translateDownloadModels, icon: Icons.download_rounded, onPressed: _downloading != null ? null : () => _download(missing)),
              TextButton(onPressed: _manageModels, child: Text(l.translateManageModels)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _card(List<Widget> children, {EdgeInsets padding = const EdgeInsets.all(12), Color? color}) {
    final c = context.pc;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: color ?? c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: color == null ? PShadow.card(c) : null),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  Widget _cardTitle(IconData icon, String title, {Widget? trailing}) {
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.brandInk),
          const SizedBox(width: 8),
          Expanded(
            child: Text(title, style: PType.titleSm.copyWith(color: c.textPrimary)),
          ),
          ?trailing,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final configured = ref.watch(cloudAiProvider) != null;
    final device = _onDevice ?? !configured;
    final ready = device || configured;
    final pages = _pageTexts.length;
    final detected = _detected;
    final tool = allTools.where((t) => t.id == 'translate').firstOrNull;
    final layoutOk = _doc != null && _scope != _Scope.text && device; // in place: a document, on this phone
    final layout = _keepLayout && layoutOk;
    final count = switch (_scope) {
      _Scope.document => pages,
      _Scope.range => _rangePages?.length ?? 0,
      _Scope.text => 0,
    };
    return Scaffold(
      appBar: PdfNovaFlowHeader(
        title: l.toolTranslate,
        overline: categoryTitle(l, ToolCategory.smart),
        actions: [
          if (tool != null) PdfNovaIconButton(icon: Icons.more_vert_rounded, tooltip: l.toolInfoFor(l.toolTranslate), color: c.textSecondary, onPressed: () => showToolInfo(context, ref, tool)),
          PdfNovaProfileButton(tooltip: l.profileTooltip, onTap: () => showProfileSheet(context, ref)),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.card,
          border: Border(top: BorderSide(color: c.outlineVariant.withValues(alpha: .3))),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, 12, PSpace.margin, 12),
            child: Row(
              children: [
                if (_doc != null) ...[
                  Expanded(
                    flex: 2,
                    child: PdfNovaSecondaryButton(label: l.translatePreview, icon: Icons.visibility_outlined, onPressed: _previewBusy || !ready || pages == 0 ? null : _translatePreview),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  flex: 3,
                  child: PdfNovaPrimaryButton(
                    label: _scope == _Scope.text || count == 0 ? l.translateAction : l.translatePagesAction(count),
                    icon: Icons.bolt_rounded,
                    loading: _busy,
                    onPressed: _busy || !ready ? null : (layout ? _translateLayout : _translate),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: PdfNovaBackdrop(
        style: DecorStyle.workflow,
        child: MoreBelowHint(
          hintKey: 'translate',
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              PdfNovaSegmented<bool>(
                value: false,
                onChanged: (v) {
                  if (v) context.push('/ai/multi');
                },
                segments: [(value: false, label: l.translateSingle, icon: Icons.description_outlined), (value: true, label: l.translateAcross, icon: Icons.folder_copy_outlined)],
              ),
              const SizedBox(height: PSpace.md),
              if (_doc != null) ...[
                _card([
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.card)),
                        child: Icon(Icons.picture_as_pdf_outlined, size: 24, color: c.brandInk),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _doc!.displayName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.titleSm.copyWith(color: c.textPrimary),
                            ),
                            Text(
                              [l.commonPages(pages > 0 ? pages : (_doc!.pageCount ?? 0)), if (detected != null) l.translateSourceDetectedName(languageName(l, detected))].join(' • '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.bodySm.copyWith(color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: StitchPill(
                            _corpus == null ? (_error == null ? l.studyReading : l.errTitle) : (device ? l.translateEngineDevice : (configured ? l.translateEngineReady : l.translateEngineOff)),
                            icon: Icons.circle,
                            color: _corpus != null && ready ? c.successOn : c.textSecondary,
                            background: _corpus != null && ready ? c.successTint.withValues(alpha: .6) : c.surfaceContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(device ? Icons.phone_android_rounded : Icons.lock_outline_rounded, size: 14, color: c.tertiary),
                      const SizedBox(width: 4),
                      Text(device ? l.translateStaysHere : l.translateEncrypted, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                  if (_corpus == null && _error == null) ...[const SizedBox(height: 10), _ocr == null ? const LinearProgressIndicator() : OcrProgress(_ocr!.$1, _ocr!.$2)],
                ]),
                const SizedBox(height: PSpace.md),
              ],
              if (!configured && !device) ...[CloudNotConfiguredCard(message: l.translateNotConfigured), const SizedBox(height: PSpace.md)],
              _card([
                _cardTitle(
                  Icons.translate_rounded,
                  l.translateDirection,
                  trailing: Text(l.translateAutoDetecting, style: PType.labelSm.copyWith(color: c.textSecondary)),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
                  child: Row(
                    children: [
                      Expanded(
                        child: PopupMenuButton<String>(
                          key: const Key('translateSource'),
                          tooltip: l.translateSourceLanguage,
                          onSelected: (v) => setState(() => _from = v.isEmpty ? null : v),
                          itemBuilder: (_) => [
                            PopupMenuItem(value: '', child: Text(l.translateSourceAuto)),
                            for (final code in translateLanguages) PopupMenuItem(value: code, child: Text(languageName(l, code))),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                            decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sm), boxShadow: PShadow.card(c)),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: PdfNovaFitText(detected == null ? l.translateAuto : languageName(l, detected), style: PType.titleSm.copyWith(color: c.textPrimary)),
                                    ),
                                    Icon(Icons.arrow_drop_down_rounded, size: 20, color: c.textSecondary),
                                  ],
                                ),
                                Text(_from == null ? l.translateSourceDetected : l.translateSourceLanguage, style: PType.labelSm.copyWith(color: c.textSecondary)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        // Semantic colours in both themes: brand fill + on-brand icon when it can swap, a clearly
                        // outlined neutral button when it cannot (no source language yet, or the same language).
                        child: IconButton(
                          key: const Key('translateSwap'),
                          tooltip: l.translateSwap,
                          onPressed: detected == null || detected == _target ? null : () => setState(() => _target = detected),
                          style: IconButton.styleFrom(
                            minimumSize: const Size(44, 44),
                            backgroundColor: c.brandStrong,
                            foregroundColor: c.brandOn,
                            disabledBackgroundColor: c.card,
                            disabledForegroundColor: c.textTertiary,
                            side: BorderSide(color: detected == null || detected == _target ? c.border : c.brandStrong),
                            shadowColor: c.shadow,
                            elevation: detected == null || detected == _target ? 0 : 2,
                          ),
                          icon: const Icon(Icons.swap_horiz_rounded, size: 22),
                        ),
                      ),
                      Expanded(
                        child: PopupMenuButton<String>(
                          tooltip: l.translateTo,
                          initialValue: _target,
                          onSelected: (v) => setState(() => _target = v),
                          itemBuilder: (_) => [for (final code in translateLanguages) PopupMenuItem(value: code, child: Text(languageName(l, code)))],
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                            decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: PdfNovaFitText(languageName(l, _target), style: PType.titleSm.copyWith(color: c.brandInk)),
                                    ),
                                    Icon(Icons.arrow_drop_down_rounded, size: 20, color: c.brandInk),
                                  ],
                                ),
                                Text(l.translateTargetLanguage, style: PType.labelSm.copyWith(color: c.brandInk)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PdfNovaCapsLabel(l.translateArchitecture),
                PdfNovaChoiceCard(
                  key: const Key('engineDevice'),
                  title: l.translateOnDevice,
                  subtitle: l.translateOnDeviceSub,
                  selected: device,
                  onTap: () => setState(() => _onDevice = true),
                  onInfo: () => _engineInfo(Icons.smartphone_rounded, l.translateOnDevice, l.translateOnDeviceAbout),
                ),
                if (device) ...[const SizedBox(height: 6), _modelStatus(detected)],
                const SizedBox(height: 8),
                PdfNovaChoiceCard(
                  key: const Key('engineCloud'),
                  title: l.translateCloud,
                  subtitle: configured ? l.translateCloudSub : (ref.watch(settingsProvider.select((s) => s.offlineMode)) ? l.offlineModeBlocked : l.translateEngineOff),
                  badge: l.translateHighPrecision,
                  selected: !device && configured,
                  enabled: configured,
                  onTap: () => setState(() => _onDevice = false),
                  onInfo: () => _engineInfo(Icons.cloud_outlined, l.translateCloud, l.translateCloudAbout),
                ),
                PdfNovaCapsLabel(l.translateRegister),
                PdfNovaScrollCue(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final (v, t) in [
                          (null, l.translateRegisterGeneral),
                          ('legal', l.translateRegisterLegal),
                          ('business', l.translateRegisterBusiness),
                          ('academic', l.translateRegisterAcademic),
                          ('technical', l.translateRegisterTechnical),
                        ])
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: Opacity(
                              opacity: device ? .45 : 1,
                              child: PdfNovaFilterChip(
                                label: t,
                                selected: !device && _register == v,
                                onTap: device ? () => showPdfNovaSnack(context, l.translateCloudOnly) : () => setState(() => _register = v),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ]),
              if (_busy) ...[
                const SizedBox(height: PSpace.md),
                Text(layout && _deviceProgress != null ? l.translateDeviceProgress(_deviceProgress!.$1, _deviceProgress!.$2) : l.translateWorking, style: PType.labelMd.copyWith(color: c.textSecondary)),
                const SizedBox(height: 6),
                const LinearProgressIndicator(),
              ],
              if (_error != null) ...[const SizedBox(height: PSpace.md), Text(failureMessage(l, _error!), style: PType.bodyMd.copyWith(color: c.error))],
              if (_result != null) ...[const SizedBox(height: PSpace.md), KeyedSubtree(key: _resultKey, child: _resultCard(detected))],
              if (_layoutDoc != null) ...[const SizedBox(height: PSpace.md), KeyedSubtree(key: _resultKey, child: _layoutCard(_layoutDoc!))],
              if (_doc != null && pages > 0) ...[const SizedBox(height: PSpace.md), _previewCard(pages, detected)],
              const SizedBox(height: PSpace.md),
              _card([
                _cardTitle(
                  Icons.tune_rounded,
                  l.translateScope,
                  trailing: count > 0
                      ? PdfNovaRollingText(
                          l.translatePagesSelected(count),
                          value: count,
                          style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                        )
                      : null,
                ),
                PdfNovaSegmented<_Scope>(
                  value: _scope,
                  onChanged: (v) => setState(() => _scope = v),
                  segments: [
                    if (widget.docId != null) ...[
                      (value: _Scope.document, label: pages > 0 ? l.translateAllPagesN(pages) : l.translateScopeDocument, icon: null),
                      (value: _Scope.range, label: l.translateCustomRange, icon: null),
                    ],
                    (value: _Scope.text, label: l.translateScopeText, icon: null),
                  ],
                ),
                const SizedBox(height: 12),
                if (_scope == _Scope.text)
                  TextField(
                    controller: _text,
                    minLines: 4,
                    maxLines: 10,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(hintText: l.translateHintText, alignLabelWithHint: true),
                  )
                else if (_scope == _Scope.range && pages > 0)
                  TextField(
                    controller: _range,
                    onChanged: (_) => setState(() {}),
                    keyboardType: TextInputType.visiblePassword,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,\- ]'))],
                    decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-3, 5', errorText: _range.text.trim().isNotEmpty && _rangePages == null ? l.rangeSyntax : null),
                  ),
                const SizedBox(height: 4),
                PdfNovaSwitchRow(
                  key: const Key('translateKeepLayout'),
                  title: l.translateKeepLayout,
                  subtitle: !layoutOk ? l.translateLayoutNeeds : (layout ? l.translateLayoutOnSub : l.translateLayoutNote),
                  value: layout,
                  onChanged: layoutOk ? (v) => setState(() => _keepLayout = v) : null,
                  tinted: false,
                ),
                PdfNovaSwitchRow(title: l.translateBilingual, subtitle: l.translateBilingualSub, value: _bilingual && !layout, onChanged: layout ? null : (v) => setState(() => _bilingual = v), tinted: false),
                PdfNovaSwitchRow(title: l.translateLock, subtitle: l.translateLockSub, value: _lock, onChanged: (v) => setState(() => _lock = v), tinted: false),
                if (_lock)
                  TextField(
                    controller: _glossary,
                    decoration: InputDecoration(hintText: l.translateGlossaryHint, prefixIcon: const Icon(Icons.lock_outline_rounded, size: 18)),
                  ),
              ]),
              const SizedBox(height: PSpace.md),
              _acrossCard(),
            ],
          ),
        ),
      ),
    );
  }

  /// The engine's details, in a sheet like a tool's (i).
  Future<void> _engineInfo(IconData icon, String title, String about) => showPdfNovaSheet<void>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: icon,
      title: title,
      message: about,
      primary: PdfNovaSecondaryButton(label: ctx.l10n.commonClose, onPressed: () => Navigator.pop(ctx)),
    ),
  );

  /// "Preserve exact layout" result: the translated copy, its first page, Open / Share.
  Widget _layoutCard(Document doc) {
    final l = context.l10n;
    final c = context.pc;
    return _card([
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            height: 96,
            child: ClipRRect(borderRadius: BorderRadius.circular(PRadius.sm), child: DocumentThumbnail(doc: doc)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(doc.displayName, maxLines: 2, overflow: TextOverflow.ellipsis, style: PType.titleSm.copyWith(color: c.textPrimary)),
                const SizedBox(height: 4),
                for (final n in _layoutNotes) Text(n, style: PType.bodySm.copyWith(color: c.textSecondary)),
                const SizedBox(height: 4),
                Text(l.aiGeneratedNote, style: PType.labelSm.copyWith(color: c.brandInk)),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: PSpace.sm),
      Row(
        children: [
          Expanded(
            child: PdfNovaPrimaryButton(key: const Key('layoutOpen'), label: l.commonOpen, icon: Icons.open_in_new_rounded, onPressed: () => openDocument(context, doc)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: PdfNovaSecondaryButton(label: l.commonShare, icon: Icons.ios_share_rounded, onPressed: () => shareFiles(context, [doc.path])),
          ),
        ],
      ),
    ]);
  }

  Widget _previewCard(int pages, String? detected) {
    final l = context.l10n;
    final c = context.pc;
    final page = _previewPage.clamp(0, pages - 1);
    final source = (_pageTexts.elementAtOrNull(page) ?? '').trim();
    final shown = source.length > 360 ? '${source.substring(0, 360)}…' : source;
    final words = RegExp(r'\S+').allMatches(source).length;
    final translated = _previews[page];
    Widget speak(String text, String? lang, String tip) => IconButton(
      tooltip: tip,
      visualDensity: VisualDensity.compact,
      onPressed: text.isEmpty ? null : () => _speak(text, lang),
      icon: Icon(Icons.volume_up_outlined, size: 18, color: c.textSecondary),
    );
    return _card([
      _cardTitle(
        Icons.splitscreen_outlined,
        l.translateLivePreview,
        trailing: Container(
          decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.pill)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: l.editPrevPage,
                visualDensity: VisualDensity.compact,
                onPressed: page > 0 ? () => setState(() => _previewPage = page - 1) : null,
                icon: const Icon(Icons.chevron_left_rounded, size: 18),
              ),
              Text(
                l.commonPageOf(page + 1, pages),
                style: PType.labelSm.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
              ),
              IconButton(
                tooltip: l.editNextPage,
                visualDensity: VisualDensity.compact,
                onPressed: page < pages - 1 ? () => setState(() => _previewPage = page + 1) : null,
                icon: const Icon(Icons.chevron_right_rounded, size: 18),
              ),
            ],
          ),
        ),
      ),
      Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text('● ${(detected ?? '··').toUpperCase()} • ${l.translateSourceParagraph}', style: PType.labelSm.copyWith(color: c.textSecondary)),
                  ),
                  Text(
                    '● ${_target.toUpperCase()} • ${l.translateOnly}',
                    style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            Container(
              color: c.card,
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 4, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(shown.isEmpty ? l.aiNoTextBody : shown, style: PType.bodyMd.copyWith(color: c.textPrimary, height: 1.5)),
                  Row(
                    children: [
                      Expanded(
                        child: Text(l.translateWords(words), style: PType.labelSm.copyWith(color: c.textSecondary)),
                      ),
                      speak(source, detected, l.translateListenSource),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              color: c.brandTint.withValues(alpha: .35),
              padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 4, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_previewBusy)
                    const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LinearProgressIndicator())
                  else
                    Text(
                      translated ?? l.translatePreviewHint,
                      textDirection: translated != null && _target == 'ar' ? TextDirection.rtl : null,
                      style: translated == null ? PType.bodySm.copyWith(color: c.textSecondary) : PType.bodyMd.copyWith(color: c.textPrimary, height: 1.5),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(translated == null ? '' : l.aiGeneratedNote, style: PType.labelSm.copyWith(color: c.brandInk)),
                      ),
                      speak(translated ?? '', _target, l.translateListenTranslation),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _resultCard(String? detected) {
    final l = context.l10n;
    final c = context.pc;
    return _card([
      if (_resultSource != null) ...[
        PdfNovaSegmented<bool>(
          value: _sideBySide,
          onChanged: (v) => setState(() => _sideBySide = v),
          segments: [(value: false, label: l.translateOnly, icon: Icons.notes_rounded), (value: true, label: l.translateSideBySide, icon: Icons.view_column_outlined)],
        ),
        const SizedBox(height: PSpace.md),
      ],
      if (_sideBySide && _resultSource != null)
        LayoutBuilder(
          builder: (context, box) {
            Widget pane(String label, String text, bool rtl, Color tint) => Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(PRadius.input)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    label,
                    style: PType.labelSm.copyWith(color: c.textTertiary, fontWeight: FontWeight.w600, letterSpacing: .8),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(text, textDirection: rtl ? TextDirection.rtl : null, style: PType.bodyMd.copyWith(height: 1.45)),
                ],
              ),
            );
            final a = pane(l.translateOriginal.toUpperCase(), _resultSource!, RegExp('[؀-ۿ]').hasMatch(_resultSource!), c.container);
            final b = pane(languageName(l, _target).toUpperCase(), _result!, _target == 'ar', c.aiTint);
            return box.maxWidth >= 560
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: a),
                      const SizedBox(width: PSpace.sm),
                      Expanded(child: b),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      a,
                      const SizedBox(height: PSpace.sm),
                      b,
                    ],
                  );
          },
        )
      else
        SelectableText(_result!, textDirection: _target == 'ar' ? TextDirection.rtl : TextDirection.ltr, style: PType.bodyLg.copyWith(height: 1.5)),
      const SizedBox(height: PSpace.sm),
      Text('${l.aiGeneratedNote} ${l.translateOutputText}', style: PType.labelSm.copyWith(color: c.textTertiary)),
      const SizedBox(height: PSpace.sm),
      Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            onPressed: () => Clipboard.setData(ClipboardData(text: _result!)).then((_) => mounted ? showPdfNovaSnack(context, l.commonCopied) : null),
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: Text(l.commonCopy),
          ),
          TextButton.icon(
            onPressed: () => SharePlus.instance.share(ShareParams(text: _result!)),
            icon: const Icon(Icons.ios_share_rounded, size: 18),
            label: Text(l.commonShare),
          ),
          TextButton.icon(
            onPressed: _saveAsPdf,
            icon: Icon(_bilingual ? Icons.view_column_outlined : Icons.picture_as_pdf_outlined, size: 18),
            label: Text(_bilingual && _resultSource != null ? l.translateSaveBilingual : l.translateSaveAsPdf),
          ),
        ],
      ),
    ]);
  }

  Widget _acrossCard() {
    final l = context.l10n;
    final c = context.pc;
    final docs = [?_doc, ..._extraDocs];
    return _card(color: c.container, [
      Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.sm)),
            child: const Icon(Icons.hub_outlined, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.toolMultiAi, style: PType.titleSm.copyWith(color: c.textPrimary)),
                Text(l.translateAcrossSub, style: PType.bodySm.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final d in docs)
            InputChip(
              avatar: Icon(Icons.article_outlined, size: 16, color: c.brandInk),
              label: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(d.displayName, overflow: TextOverflow.ellipsis),
              ),
              onDeleted: d.id == _doc?.id ? null : () => setState(() => _extraDocs.remove(d)),
            ),
          StitchSmallButton(label: l.translateAddPdf, icon: Icons.add_rounded, onPressed: _addAcross),
        ],
      ),
      const SizedBox(height: 12),
      Text(l.translateQueries, style: PType.labelMd.copyWith(color: c.textSecondary)),
      const SizedBox(height: 6),
      Material(
        color: c.card,
        borderRadius: BorderRadius.circular(PRadius.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(PRadius.card),
          onTap: _askAcross,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.forum_outlined, size: 18, color: c.brandInk),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('“${l.aiKeyConflicts}”', style: PType.titleSm.copyWith(color: c.textPrimary)),
                      Text(l.translateConflictsSub(docs.length), style: PType.bodySm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ]);
  }
}

class _Cancelled implements Exception {
  const _Cancelled();
}
