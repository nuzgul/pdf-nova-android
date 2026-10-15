import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/design_system.dart';
import '../../core/errors/pdf_nova_failure.dart';
import '../../core/ocr/editable_ocr.dart';
import '../../core/ocr/ocr_service.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../ocr/ocr_language.dart';
import '../scan_review/scan_export_screen.dart' show ocrServiceProvider;

/// Editable OCR results of this app session (see [EditableOcrCache]).
final editableOcrCacheProvider = Provider((ref) => EditableOcrCache());

/// Edit Text's empty state on a page without editable text: what happened and the way forward (SPEC 14).
class OcrEditCta extends StatelessWidget {
  const OcrEditCta({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Container(
      key: const Key('ocrEditCta'),
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(PSpace.md),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(PRadius.sheet),
        border: Border.all(color: c.border),
        boxShadow: PShadow.raised(c),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.document_scanner_outlined, color: c.brand, size: 22),
              const SizedBox(width: PSpace.sm),
              Expanded(
                child: Text(l.ocrEditNoTextTitle, style: PType.titleSm.copyWith(color: c.textPrimary)),
              ),
            ],
          ),
          const SizedBox(height: PSpace.xs),
          Text(l.ocrEditNoTextBody, style: PType.bodySm.copyWith(color: c.textSecondary)),
          const SizedBox(height: PSpace.sm),
          PdfNovaPrimaryButton(key: const Key('ocrEditStart'), label: l.ocrEditAction, icon: Icons.text_snippet_outlined, onPressed: onPressed),
        ],
      ),
    );
  }
}

enum _Scope { current, selected, all }

/// Language and pages to recognise (SPEC 17/18). One-page documents get no page choice. Null when dismissed.
Future<({OcrLanguage language, List<int> pages})?> showOcrEditSheet(BuildContext context, {required int pageCount, required int page, required OcrLanguage language}) {
  var lang = language;
  var scope = _Scope.current;
  final range = TextEditingController(text: '${page + 1}');
  return showPdfNovaSheet(
    context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        final l = ctx.l10n;
        final c = ctx.pc;
        List<int>? pages;
        String? error;
        switch (scope) {
          case _Scope.current:
            pages = [page];
          case _Scope.all:
            pages = [for (var i = 0; i < pageCount; i++) i];
          case _Scope.selected:
            try {
              pages = parsePageSelection(range.text, pageCount).map((p) => p - 1).toList();
            } on FormatException {
              error = l.rangeSyntax;
            }
        }
        return PdfNovaSheetBody(
          icon: Icons.document_scanner_outlined,
          title: l.ocrEditSheetTitle,
          message: l.ocrEditSheetBody,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.ocrEditLanguage, style: PType.labelLg.copyWith(color: c.textSecondary)),
              const SizedBox(height: PSpace.xs),
              OcrLanguagePicker(value: lang, onChanged: (v) => setSheet(() => lang = v)),
              if (pageCount > 1) ...[
                const SizedBox(height: PSpace.md),
                Text(l.ocrEditPages, style: PType.labelLg.copyWith(color: c.textSecondary)),
                const SizedBox(height: PSpace.xs),
                Wrap(
                  key: const Key('ocrEditScope'),
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (s, label) in [(_Scope.current, l.ocrEditScopeCurrent), (_Scope.selected, l.ocrEditScopeSelected), (_Scope.all, l.ocrEditScopeAll)])
                      PdfNovaFilterChip(label: label, selected: scope == s, onTap: () => setSheet(() => scope = s)),
                  ],
                ),
                if (scope == _Scope.selected) ...[
                  const SizedBox(height: PSpace.sm),
                  TextField(
                    key: const Key('ocrEditRange'),
                    controller: range,
                    keyboardType: TextInputType.text,
                    decoration: InputDecoration(hintText: '1-3, 5', errorText: error),
                    onChanged: (_) => setSheet(() {}),
                  ),
                ],
              ],
            ],
          ),
          primary: PdfNovaPrimaryButton(
            key: const Key('ocrEditRun'),
            label: l.ocrEditStart,
            icon: Icons.bolt_rounded,
            onPressed: pages == null || pages.isEmpty ? null : () => Navigator.pop(ctx, (language: lang, pages: pages!)),
          ),
        );
      },
    ),
  );
}

/// Recognises [pages] with a progress dialog ("Recognizing text · Page 4 / 37") and Cancel. Returns null when cancelled
/// or failed (a snack says so); the editor is then left exactly as it was.
Future<Map<int, RecognizedPage>?> runOcrEdit(
  BuildContext context,
  WidgetRef ref, {
  required String path,
  String? password,
  required List<int> pages,
  required OcrLanguage language,
  required int pageCount,
  bool force = false,
}) async {
  final l = context.l10n;
  await ref.read(monetizationCoordinatorProvider).beforeOcr('ocr_edit');
  if (!context.mounted) return null;
  final progress = ValueNotifier((0, pages.length, pages.first));
  var cancelled = false;
  final cancel = Completer<Map<int, RecognizedPage>?>(); // Cancel answers at once; the page being read is dropped
  BuildContext? dialog;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      dialog = ctx;
      return PopScope(
        canPop: false,
        child: AlertDialog(
          key: const Key('ocrEditProgress'),
          content: ValueListenableBuilder(
            valueListenable: progress,
            builder: (ctx, v, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.ocrEditProgress(v.$3 + 1, pageCount), style: PType.titleSm),
                const SizedBox(height: PSpace.md),
                LinearProgressIndicator(value: v.$2 == 0 ? null : (v.$1 + .5) / v.$2),
              ],
            ),
          ),
          actions: [
            TextButton(
              key: const Key('ocrEditCancel'),
              onPressed: () {
                cancelled = true;
                Navigator.pop(ctx);
                if (!cancel.isCompleted) cancel.complete(null);
              },
              child: Text(l.commonCancel),
            ),
          ],
        ),
      );
    },
  );
  try {
    final work = recognizeForEdit(
      path,
      pages,
      service: ref.read(ocrServiceProvider),
      language: language,
      workDir: await ref.read(documentRepositoryProvider).workDir(),
      cache: ref.read(editableOcrCacheProvider),
      password: password,
      onProgress: (d, t, p) => progress.value = (d, t, p < 0 ? progress.value.$3 : p),
      isCancelled: () => cancelled,
      force: force,
    );
    final res = await Future.any([work, cancel.future]);
    if (cancelled) throw const PdfNovaFailure(FailureKind.cancelled);
    return res;
  } catch (e) {
    if (context.mounted) showPdfNovaSnack(context, e is PdfNovaFailure && e.kind == FailureKind.cancelled ? l.ocrEditCancelled : failureMessage(l, e));
    return null;
  } finally {
    final d = dialog;
    if (!cancelled && d != null && d.mounted) Navigator.pop(d);
  }
}
