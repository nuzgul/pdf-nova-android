import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/ai/doc_index.dart';
import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart' show SourceType;
import '../../core/pdf/sf_ops.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../conversion/simple_tools.dart' show textToPdf;
import '../files/save_location.dart';
import '../pdf_editor/editor_workspace.dart' show EditorPageBar;
import 'ai_assistant_screen.dart' show cloudAiProvider;
import 'cloud_gate.dart';

enum _Scope { text, page, document }

const translateLanguages = ['en', 'fr', 'ar', 'es', 'de', 'it'];

String languageName(AppLocalizations l, String code) => switch (code) {
  'en' => l.langEnglish,
  'fr' => l.langFrench,
  'ar' => l.langArabic,
  'es' => l.langSpanish,
  'de' => l.langGerman,
  _ => l.langItalian,
};

/// Translate pasted text, one page, or the whole document into EN/FR/AR/ES/DE/IT with Cloud AI.
/// Without a configured cloud model the screen says so plainly and sends nothing.
class TranslateScreen extends ConsumerStatefulWidget {
  const TranslateScreen({super.key, this.docId});
  final String? docId;
  @override
  ConsumerState<TranslateScreen> createState() => _TranslateScreenState();
}

class _TranslateScreenState extends ConsumerState<TranslateScreen> {
  final _text = TextEditingController();
  Document? _doc;
  AiCorpus? _corpus;
  (int, int)? _ocr; // scanned pages being read: done, total
  late _Scope _scope = widget.docId == null ? _Scope.text : _Scope.document;
  int _page = 0;
  late String _target = _defaultTarget();
  bool _busy = false;
  String? _result;
  Object? _error;

  String _defaultTarget() {
    final ui = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return translateLanguages.contains(ui) ? ui : 'en';
  }

  @override
  void initState() {
    super.initState();
    if (widget.docId != null) WidgetsBinding.instance.addPostFrameCallback((_) => _loadDoc());
  }

  @override
  void dispose() {
    _text.dispose();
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

  String get _source => switch (_scope) {
    _Scope.text => _text.text.trim(),
    _Scope.page => (_corpus?.pageTexts.first.elementAtOrNull(_page) ?? '').trim(),
    _Scope.document => (_corpus?.pageTexts.first ?? const <String>[]).join('\n\n').trim(),
  };

  Future<void> _translate() async {
    final l = context.l10n;
    final source = _source;
    if (source.isEmpty) {
      showPaperlySnack(context, _scope == _Scope.text ? l.translateHintText : l.aiNoTextBody);
      return;
    }
    final provider = await requireCloud(context, ref);
    if (provider == null || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
      _result = null;
    });
    try {
      final out = await provider.translate(source, targetLanguage: _target);
      if (mounted) setState(() => _result = out);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveAsPdf() async {
    final l = context.l10n;
    final text = _result;
    if (text == null) return;
    try {
      final bytes = await textToPdf(text, await Fonts.load());
      final base = _doc == null ? 'Translation' : _doc!.displayName.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), '');
      final doc = await ref.read(documentRepositoryProvider).saveBytes(bytes, '$base (${_target.toUpperCase()}).pdf', sourceType: SourceType.converted);
      final savedTo = mounted ? await publishSaved(context, ref, [doc]) : null;
      if (mounted) showPaperlySnack(context, savedTo == null ? l.successSavedToLibrary : l.successSavedTo(savedTo));
    } catch (e) {
      if (mounted) showPaperlySnack(context, failureMessage(l, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final configured = ref.watch(cloudAiProvider) != null;
    final pages = _corpus?.pageTexts.first.length ?? 0;
    return Scaffold(
      appBar: PaperlyFlowHeader(
        title: l.toolTranslate,
        titleBadge: PaperlyAiBadge(label: l.badgeAi),
        subtitle: _doc == null
            ? null
            : Text(
                _doc!.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PType.bodySm.copyWith(color: c.textSecondary),
              ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(PSpace.md),
        children: [
          if (!configured) ...[CloudNotConfiguredCard(message: l.translateNotConfigured), const SizedBox(height: PSpace.md)],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PaperlyFilterChip(label: l.translateScopeText, icon: Icons.notes_rounded, selected: _scope == _Scope.text, onTap: () => setState(() => _scope = _Scope.text)),
              if (widget.docId != null) ...[
                PaperlyFilterChip(label: l.translateScopePage, icon: Icons.insert_drive_file_outlined, selected: _scope == _Scope.page, onTap: () => setState(() => _scope = _Scope.page)),
                PaperlyFilterChip(label: l.translateScopeDocument, icon: Icons.description_outlined, selected: _scope == _Scope.document, onTap: () => setState(() => _scope = _Scope.document)),
              ],
            ],
          ),
          const SizedBox(height: PSpace.md),
          if (_scope == _Scope.text)
            TextField(
              controller: _text,
              minLines: 4,
              maxLines: 10,
              decoration: InputDecoration(hintText: l.translateHintText, alignLabelWithHint: true),
            )
          else if (_corpus == null && _error == null)
            _ocr == null ? const LinearProgressIndicator() : OcrProgress(_ocr!.$1, _ocr!.$2)
          else if (_scope == _Scope.page && pages > 0)
            EditorPageBar(page: _page.clamp(0, pages - 1), count: pages, onPage: (v) => setState(() => _page = v)),
          const SizedBox(height: PSpace.md),
          Text(l.translateTo, style: PType.labelLg.copyWith(color: c.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final code in translateLanguages) PaperlyFilterChip(label: languageName(l, code), selected: _target == code, onTap: () => setState(() => _target = code))],
          ),
          const SizedBox(height: PSpace.lg),
          PaperlyPrimaryButton(label: l.translateAction, icon: Icons.translate_rounded, onPressed: _busy || !configured ? null : _translate),
          if (_busy) ...[
            const SizedBox(height: PSpace.md),
            Text(l.translateWorking, style: PType.labelMd.copyWith(color: c.textSecondary)),
            const SizedBox(height: 6),
            const LinearProgressIndicator(),
          ],
          if (_error != null) ...[const SizedBox(height: PSpace.md), Text(failureMessage(l, _error!), style: PType.bodyMd.copyWith(color: c.error))],
          if (_result != null) ...[
            const SizedBox(height: PSpace.lg),
            PaperlyCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(_result!, textDirection: _target == 'ar' ? TextDirection.rtl : TextDirection.ltr, style: PType.bodyLg.copyWith(height: 1.5)),
                  const SizedBox(height: PSpace.sm),
                  Text(l.aiGeneratedNote, style: PType.labelSm.copyWith(color: c.textTertiary)),
                  const SizedBox(height: PSpace.sm),
                  Wrap(
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: () => Clipboard.setData(ClipboardData(text: _result!)).then((_) => mounted ? showPaperlySnack(this.context, l.commonCopied) : null),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: Text(l.commonCopy),
                      ),
                      TextButton.icon(
                        onPressed: () => SharePlus.instance.share(ShareParams(text: _result!)),
                        icon: const Icon(Icons.ios_share_rounded, size: 18),
                        label: Text(l.commonShare),
                      ),
                      TextButton.icon(onPressed: _saveAsPdf, icon: const Icon(Icons.picture_as_pdf_outlined, size: 18), label: Text(l.translateSaveAsPdf)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
