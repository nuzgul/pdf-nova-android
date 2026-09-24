import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/analytics/analytics.dart';
import '../../core/design_system/design_system.dart';
import '../../core/errors/paperly_failure.dart';
import '../../core/files/document_repository.dart';
import '../../core/ocr/ocr_service.dart';
import '../../core/ocr/searchable_pdf.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../scan_review/scan_export_screen.dart' show ocrServiceProvider;
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

/// OCR on an existing PDF: extract text (TXT) or add an invisible text layer (searchable PDF).
/// Original page content is never rasterised in searchable mode.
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
        List<int>? pages;
        String? rangeError;
        if (!_all) {
          try {
            pages = parsePageSelection(_range.text, count).map((p) => p - 1).toList();
          } on FormatException {
            rangeError = _range.text.isEmpty ? null : l.rangeSyntax;
          }
        }
        return ToolScaffold(
          toolId: _searchable ? 'searchable_pdf' : 'ocr',
          title: _searchable ? l.toolSearchable : l.toolOcr,
          subtitle: Text(
            doc.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: PType.bodySm.copyWith(color: c.textSecondary),
          ),
          actionLabel: _searchable ? l.ocrCreateSearchable : l.ocrExtractText,
          actionIcon: _searchable ? Icons.manage_search_rounded : Icons.text_snippet_outlined,
          analyticsEvent: AnalyticsEvent.ocrCompleted,
          canRun: _all || pages != null,
          run: (progress) async {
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
            );
            final recognised = r.pages.where((p) => !p.ocr.isEmpty).toList();
            if (recognised.isEmpty) {
              throw PaperlyFailure(r.skipped > 0 ? FailureKind.alreadySearchable : FailureKind.noTextFound);
            }
            final base = p.basenameWithoutExtension(doc.displayName);
            if (_searchable) {
              progress.indeterminate(l.ocrAddingLayer);
              final bytes = await applyTextLayer(doc.path, recognised, password: password);
              await verifySearchable(bytes, recognised, password: password);
              return ToolOutput([
                ToolResultFile(name: '$base searchable.pdf', sourceType: SourceType.ocr, bytes: bytes),
              ], details: (context, _) => _OcrSummary(recognised: recognised.length, skipped: r.skipped, verified: true));
            }
            final text = StringBuffer();
            for (final po in r.pages) {
              text
                ..writeln('--- ${l.commonPageOf(po.pageIndex + 1, count)} ---')
                ..writeln(po.ocr.text)
                ..writeln();
            }
            final all = text.toString();
            return ToolOutput([ToolResultFile(name: '$base (OCR).txt', sourceType: SourceType.ocr, bytes: utf8.encode(all))], details: (context, _) => _TextResult(text: all));
          },
          body: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              PaperlySegmented<bool>(
                value: _searchable,
                onChanged: (v) => setState(() => _searchable = v),
                segments: [(value: false, label: l.ocrModeText, icon: Icons.text_snippet_outlined), (value: true, label: l.ocrModeSearchable, icon: Icons.manage_search_rounded)],
              ),
              const SizedBox(height: PSpace.md),
              PaperlyCard(
                color: c.aiTint,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(_searchable ? Icons.layers_outlined : Icons.content_copy_rounded, color: c.brand),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(_searchable ? l.ocrSearchableInfo : l.ocrTextInfo, style: PType.bodyMd.copyWith(color: c.textSecondary)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PSpace.lg),
              Text(l.settingsOcrLanguage, style: PType.labelLg.copyWith(color: c.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (lg, label) in [(OcrLanguage.auto, l.ocrAuto), (OcrLanguage.en, l.langEnglish), (OcrLanguage.fr, l.langFrench), (OcrLanguage.ar, l.langArabic)])
                    PaperlyFilterChip(label: label, selected: _lang == lg, onTap: () => setState(() => _lang = lg)),
                ],
              ),
              const SizedBox(height: PSpace.md),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.commonAllPages), value: _all, onChanged: (v) => setState(() => _all = v)),
              if (!_all)
                TextField(
                  controller: _range,
                  onChanged: (_) => setState(() {}),
                  keyboardType: TextInputType.visiblePassword,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,\- ]'))],
                  decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-3, 5', errorText: rangeError),
                ),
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
    );
  }
}

class _OcrSummary extends StatelessWidget {
  const _OcrSummary({required this.recognised, required this.skipped, required this.verified});
  final int recognised;
  final int skipped;
  final bool verified;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return PaperlyCard(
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
        ],
      ),
    );
  }
}

class _TextResult extends StatelessWidget {
  const _TextResult({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return PaperlyCard(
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
                  Clipboard.setData(ClipboardData(text: text));
                  showPaperlySnack(context, l.commonCopied);
                },
              ),
            ],
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 260),
            child: SingleChildScrollView(
              child: SelectableText(text, style: PType.bodyMd.copyWith(color: c.textPrimary)),
            ),
          ),
        ],
      ),
    );
  }
}
