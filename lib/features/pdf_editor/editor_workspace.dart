import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart' show PdfDocument;

import '../../core/errors/pdf_nova_failure.dart';
import '../../core/config/app_config.dart';
import '../../core/database/database.dart' show Document;
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/fonts/font_library.dart';
import '../../core/pdf/exact_text_edit.dart' show ExactMode, ExactOutcome;
import '../../core/pdf/pdf_fonts.dart' show FontMatch, FontNotice, FontResolution;
import '../../core/ocr/editable_ocr.dart' show restoreRecognized;
import '../../core/ocr/ocr_service.dart' show ocrLanguageFromSetting;
import '../../core/pdf/pdfium_edit.dart' show RecognizedLine, TextFit, TextMeasure, TextOverrides, measureRecognized, measureText;
import '../../core/providers.dart' show documentRepositoryProvider, settingsProvider;
import '../../core/pdf/sf_ops.dart' show flattenPdf;
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../image_to_pdf/image_to_pdf_screen.dart';
import '../page_organizer/page_grid.dart';
import '../scan_review/scan_export_screen.dart' show ocrServiceProvider;
import '../tools/document_canvas.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import 'edit_items.dart';
import 'font_picker.dart';
import 'ocr_edit.dart';
import 'page_edit_canvas.dart';

part 'annotate_layout.dart';

enum EditorMode { editor, annotate }

const _deleteMarker = '\u0000delete'; // sheet result for "Delete text" (can't collide with typed text)

const editorPalette = [0xFF171B26, 0xFF3525CD, 0xFFDC2626, 0xFF0E9F6E, 0xFF64748B, 0xFFF59E0B, 0xFFFDE047, 0xFFFFFFFF];

/// Whiteout covers: pure white, off-white paper, light gray (scans), black.
const coverPalette = [0xFFFFFFFF, 0xFFFAF7F0, 0xFFE5E7EB, 0xFF000000];

/// Stitch "Edit PDF (Add & Modify Text)" and the Annotation Studio share this workspace.
class EditorWorkspace extends ConsumerStatefulWidget {
  const EditorWorkspace({super.key, required this.docId, required this.mode, this.initialTool, this.pickImage = false, this.initialPage = 0});
  final String docId;
  final EditorMode mode;
  final CanvasTool? initialTool;
  final bool pickImage; // "Add image" tool entry
  final int initialPage; // 0-based; the viewer's "Edit PDF" opens on the page being read
  @override
  ConsumerState<EditorWorkspace> createState() => _EditorWorkspaceState();
}

class _EditorWorkspaceState extends ConsumerState<EditorWorkspace> {
  final _history = EditHistory();
  late CanvasTool _tool = widget.initialTool ?? (widget.mode == EditorMode.editor ? CanvasTool.editText : CanvasTool.highlight);
  ToolStyle _style = const ToolStyle(fontFamily: 'Inter'); // Add Text writes in a font-library face (round 11)
  late int _page = math.max(0, widget.initialPage);
  String? _selected;
  final _group = <String>{}; // multi-select: objects selected together with _selected (long press)
  // Edit-existing-text state
  final _existing = <int, List<ExistingText>>{};
  /// Pages read with OCR in this session: only these (and pages with an edited recognised line) write the OCR layer on save;
  /// a page merely viewed (restored) must not turn an exact text save into a PDFium rewrite.
  final _ocrRead = <int>{};
  String? _docPath, _password; // the document the existing text was read from (for the inspector's measurements)
  bool _loadingExisting = false;

  /// The document carries a digital signature (round 22): Edit Text says that saving invalidates it.
  bool _signed = false;
  bool _flatten = false; // annotate: burn the annotations into the page on save
  bool _multiply = false; // annotate: marker strokes written with the Multiply blend mode
  bool _palm = true; // annotate: palm rejection, ON by default (owner, round 9 #17); see _palmActive
  bool _stylusSeen = false; // a stylus has touched the Annotate page in this session
  final _viewport = TransformationController(); // pinch-zoom / pan of the page; zooms to the object in focus
  final _foldedHints = <String>{}; // helper texts folded into their corner icon by a touch on the page (round 8 #35)
  // Changed existing text drawn by PDFium as Save will write it (edit id → preview; round 12), rendered shortly after
  // an edit settles (Apply, end of a drag, undo / redo): the canvas otherwise approximates the PDF's font.
  final _textPreviews = <String, TextEditPreview>{};
  final _pictures = <int, List<({int index, Rect view})>>{}; // round 24: each read page's own pictures
  final _previewsRendering = <String>{};
  Timer? _previewTimer;

  /// Off under widget tests (fake time: a background PDFium read there holds up the test's own PDFium work on the one
  /// PDFium worker), as [AmbientMotion.enabledByDefault]; test/e2e/edit_text_round12_test.dart covers the renderer.
  static bool textPreviewsEnabled = !Platform.environment.containsKey('FLUTTER_TEST');

  void _queueTextPreviews() {
    if (!textPreviewsEnabled) return;
    _previewTimer?.cancel();
    _previewTimer = Timer(const Duration(milliseconds: 150), () async {
      if (!mounted) return;
      for (final e in _history.items.whereType<ImageObjectEdit>()) {
        await _renderPicturePreview(e);
      }
      for (final e in _history.items.whereType<TextObjectEdit>()) {
        // A recognised line on a scan is rendered deleted too (the paper grown back) and unchanged (its scanned letters,
        // ready to move live).
        if (e.ocr == null && (e.deleted || !e.changed)) continue;
        await _renderTextPreview(e);
      }
    });
  }

  Future<void> _renderPicturePreview(ImageObjectEdit e) async {
    final path = _docPath, password = _password, key = '${e.id}|${e.previewKey}';
    if (!textPreviewsEnabled || path == null || !mounted || _textPreviews[e.id]?.key == e.previewKey || !_previewsRendering.add(key)) return;
    try {
      final p = await renderPicturePreview(path, e, password: password);
      if (p != null && mounted && path == _docPath) setState(() => _textPreviews[e.id] = p);
    } catch (_) {
      // the outline stays; Save does not depend on the preview
    } finally {
      _previewsRendering.remove(key);
    }
  }

  Future<void> _loadPictures(String path, String? password, int page) async {
    try {
      final pics = await readPictures(path, page, password: password);
      if (mounted && path == _docPath) setState(() => _pictures[page] = pics);
    } catch (_) {
      // no picture editing on this page; text editing does not depend on it
    }
  }

  /// Round 24: a tap on a picture of the PDF selects it as an edit (move / resize with the handles, Replace, delete).
  void _editPicture(({int index, Rect view}) pic) {
    final had = _history.items.whereType<ImageObjectEdit>().where((e) => e.page == _page && e.index == pic.index).firstOrNull;
    final edit = had?.copy(deleted: false) ?? ImageObjectEdit(page: _page, index: pic.index, original: pic.view);
    setState(() {
      had == null ? _history.add(edit) : _history.replace(edit);
      _selected = edit.id;
    });
    _queueTextPreviews();
  }

  /// Round 24: the selected picture of the PDF gets the pixels of another picture, in the same place and size.
  Future<void> _replacePicture(ImageObjectEdit sel) async {
    final paths = await pickImagesToWork(context, ref);
    if (paths.isEmpty || !mounted) return;
    setState(() => _history.replace(sel.copy(replacement: paths.first)));
    _queueTextPreviews();
  }

  Future<void> _renderTextPreview(TextObjectEdit e) async {
    final path = _docPath, password = _password, key = e.previewKey;
    if (!textPreviewsEnabled || path == null || !mounted || _textPreviews[e.previewId]?.key == key || !_previewsRendering.add(key)) return;
    try {
      final p = await renderTextEditPreview(path, e, password: password);
      if (p != null && mounted && path == _docPath) setState(() => _textPreviews[e.previewId] = p);
    } catch (_) {
      // the approximate preview stays; Save verifies the face anyway
    } finally {
      _previewsRendering.remove(key);
    }
  }

  @override
  void initState() {
    super.initState();
    // The font library's catalog (JSON only; faces load when used), so Add Text items preview in their library face.
    unawaited(FontLibrary.instance.load().catchError((Object _) {}));
    if (widget.mode == EditorMode.annotate) _style = _style.copyWith(color: 0xFFFDE047);
    if (widget.pickImage) WidgetsBinding.instance.addPostFrameCallback((_) => _addImage());
  }

  /// The file as the editor opened it. Existing-text edits name the PDF's objects by index, so they can only be written
  /// into that same file: if Vault Sync replaced or renamed it meanwhile (an edit made on another device), Save refuses
  /// instead of applying them to another revision (audit 2026-11-21). The edits stay; the user can reopen the new one.
  FileStat? _openedAs;

  Future<void> _checkUnchanged(String path) async {
    final before = _openedAs;
    if (before == null || !_history.items.any((e) => e is TextObjectEdit || e is ImageObjectEdit)) return;
    final now = await File(path).stat();
    if (now.type == FileSystemEntityType.notFound) throw const PdfNovaFailure(FailureKind.fileNotFound);
    if (now.size != before.size || now.modified != before.modified) {
      throw const PdfNovaFailure(FailureKind.processingFailed, detail: 'document changed since it was opened');
    }
  }

  @override
  void dispose() {
    _previewTimer?.cancel();
    clearExactAttempt();
    _viewport.dispose();
    super.dispose();
  }

  void _setTool(CanvasTool t) {
    setState(() {
      _tool = t;
      _selected = null;
      _style = switch (t) {
        CanvasTool.highlight || CanvasTool.highlighterPen => _style.copyWith(color: 0xFFFDE047),
        CanvasTool.underline || CanvasTool.strikeout => _style.copyWith(color: 0xFFDC2626),
        CanvasTool.stamp => _style.copyWith(color: 0xFF0E9F6E),
        CanvasTool.shape when _style.color == 0xFFFDE047 => _style.copyWith(color: 0xFFDC2626),
        _ when _style.color == 0xFFFDE047 => _style.copyWith(color: 0xFF3525CD),
        _ => _style,
      };
    });
  }

  Future<void> _loadExisting(String path, String? password, double pageWidth) async {
    if (_docPath != path) {
      _textPreviews.clear();
      _signed = false;
      unawaited(
        pdfIsSigned(path, password: password).then((v) {
          if (v && mounted && _docPath == path) setState(() => _signed = true);
        }, onError: (Object _) {}),
      );
    }
    _docPath = path;
    _password = password;
    if (_existing.containsKey(_page) || _loadingExisting) return;
    setState(() => _loadingExisting = true);
    final page = _page;
    try {
      final list = await readTextObjects(path, page, password: password);
      if (!mounted) return;
      // Only visible text (a Searchable PDF's OCR layer leaves the page a scan), twins once, words joined into lines,
      // each line's paragraph alignment and line distance. A page without any: its earlier OCR, if there is one.
      final units = editableTextUnits(list, pageWidth: pageWidth);
      final restored = units.isEmpty ? await _restoredOcr(path, password, page) : null;
      if (!mounted) return;
      setState(() => _existing[page] = restored ?? [for (final o in units) ExistingText(o.index, o.text, o.viewRect, o.style, members: o.members)]);
      // Round 24: the page's pictures, in the background (text editing never waits for them). Off under widget tests,
      // as the previews: a background PDFium read there holds up the test's own PDFium work.
      if (textPreviewsEnabled) unawaited(_loadPictures(path, password, page));
    } catch (e) {
      _existing[page] = const []; // no retry loop; the info bar then offers "Add text"
      if (mounted) showPdfNovaSnack(context, failureMessage(context.l10n, e));
    } finally {
      if (mounted) setState(() => _loadingExisting = false);
    }
  }

  /// A page without visible text that was read before (round 18, owner: "OCR once"): its recognised lines come back
  /// without asking ([restoreRecognized]). Null: never read — the "Make text editable" card stays.
  Future<List<ExistingText>?> _restoredOcr(String path, String? password, int page) async {
    try {
      final r = await restoreRecognized(
        path,
        page,
        service: ref.read(ocrServiceProvider),
        cache: ref.read(editableOcrCacheProvider),
        workDir: await ref.read(documentRepositoryProvider).workDir(),
        fallback: ocrLanguageFromSetting(ref.read(settingsProvider).ocrLanguage),
        password: password,
      );
      return r == null ? null : [for (final ln in r.lines) ExistingText(-(ln.order + 1), ln.text, ln.box, _recognizedStyle(ln), ocr: ln)];
    } catch (_) {
      return null; // the card offers OCR as before
    }
  }

  Future<String?> _askText({String? initial, bool note = false, String? title}) async {
    final l = context.l10n;
    final ctrl = TextEditingController(text: initial);
    return showPdfNovaSheet<String>(
      context,
      // No icon tile over the field: the prompt stays a compact title + field + Done (#43).
      builder: (ctx) => PdfNovaSheetBody(
        title: title ?? (note ? l.editNoteTitle : l.editAddTextTitle),
        child: TextField(
          controller: ctrl,
          autofocus: true,
          minLines: note ? 3 : 1,
          maxLines: 6,
          decoration: InputDecoration(hintText: note ? l.editNoteHint : l.editTextHint),
        ),
        primary: PdfNovaPrimaryButton(label: l.commonDone, onPressed: () => Navigator.pop(ctx, ctrl.text)),
      ),
    );
  }

  TextObjectEdit _editOf(ExistingText t) =>
      _history.items.whereType<TextObjectEdit>().where((e) => e.page == _page && e.index == t.index).firstOrNull ??
      TextObjectEdit(page: _page, index: t.index, original: t.viewRect, originalText: t.text, style: t.style, ocr: t.ocr, members: t.members);

  /// Edit Text → "Make text editable with OCR" (SPEC 14–18): language and pages, recognition with progress and Cancel,
  /// then the recognised lines are outlined on their pages like existing text. Nothing is written to the document
  /// until a line is edited and the document saved.
  Future<void> _makeEditable(String path, String? password, int count, {bool force = false}) async {
    final l = context.l10n;
    final cache = ref.read(editableOcrCacheProvider);
    final req = await showOcrEditSheet(context, pageCount: count, page: _page, language: cache.languageOf(path) ?? ocrLanguageFromSetting(ref.read(settingsProvider).ocrLanguage));
    if (req == null || !mounted) return;
    final res = await runOcrEdit(context, ref, path: path, password: password, pages: req.pages, language: req.language, pageCount: count, force: force);
    if (res == null || !mounted) return;
    final found = {
      for (final e in res.entries)
        if (e.value.lines.isNotEmpty) e.key: e.value.lines,
    };
    if (found.isEmpty) {
      showPdfNovaSnack(context, l.ocrEditNone);
      return;
    }
    setState(() {
      // A new reading numbers its lines afresh: edits of the previous reading's lines (keyed by that order) would apply
      // to other lines (audit 2026-11-21). They go, in one undoable step, with their previews.
      final stale = [
        for (final e in _history.items)
          if (e is TextObjectEdit && e.ocr != null && found.containsKey(e.page)) e,
      ];
      if (stale.isNotEmpty) _history.set([for (final e in _history.items) if (!stale.contains(e)) e]);
      _textPreviews.removeWhere((k, _) => found.keys.any((pg) => k.startsWith('ocr:$pg/')));
      for (final MapEntry(key: page, value: lines) in found.entries) {
        _existing[page] = [for (final ln in lines) ExistingText(-(ln.order + 1), ln.text, ln.box, _recognizedStyle(ln), ocr: ln)];
        _ocrRead.add(page);
      }
      if (!found.containsKey(_page)) {
        _page = found.keys.reduce(math.min);
        _selected = null;
      }
      _tool = CanvasTool.editText;
    });
    showPdfNovaSnack(context, l.ocrEditDone(found.values.fold(0, (n, v) => n + v.length)));
  }

  /// What the inspector shows as "Detected" for a recognised line: the style estimated from the scan, in the face the
  /// line is written in.
  static SourceTextStyle _recognizedStyle(RecognizedLine l) => SourceTextStyle(size: l.size, color: l.argb, font: l.serif ? FontKind.serif : FontKind.sans, bold: l.bold, fontName: l.family);

  /// Edit existing text: the sheet shows what was detected about the original (family, weight / slant, size,
  /// colour) and, once the text changes, which face the replacement will be written in and — when it is longer than
  /// the original box — how to fit it (SPEC §25 / §26 / §28).
  Future<void> _editExisting(ExistingText t) async {
    final l = context.l10n;
    final c = context.pc;
    final cur = _editOf(t);
    final ctrl = TextEditingController(text: cur.text ?? t.text);
    final path = _docPath, password = _password, page = _page;
    final ocr = t.ocr;
    var fit = cur.fit;
    var fitChosen = false; // the user picked Fit / Expand / Wrap by hand (else: exact size unless it would hit a neighbour)
    TextMeasure? m;
    ExactOutcome? exact; // set when Save will write the change with the exact engine (round 22)
    String? family = cur.previewFamily;
    Timer? debounce;
    var seq = 0;
    // Style controls start at the detected values; only the ones moved away from them become overrides.
    final det = t.style;
    final detArgb = det.color | 0xFF000000, detBold = det.weight >= 600 || det.bold;
    var size = cur.overrides.size ?? det.size;
    var argb = cur.overrides.argb ?? detArgb;
    var bold = cur.overrides.bold ?? detBold, italic = cur.overrides.italic ?? det.italic;
    // Recognised lines: serif or sans by hand (round 18: a blurred photo of serif print can read as sans).
    final detSerif = det.font == FontKind.serif;
    var serif = cur.overrides.serif ?? detSerif;
    TextOverrides overrides() => TextOverrides(
      size: (size - det.size).abs() < 1e-6 ? null : size,
      argb: argb == detArgb ? null : argb,
      bold: bold == detBold ? null : bold,
      italic: italic == det.italic ? null : italic,
      serif: ocr == null || serif == detSerif ? null : serif,
    );
    final palette = [
      detArgb,
      for (final col in _styleColours)
        if (col != detArgb) col,
    ];
    final r = await showPdfNovaSheet<(String, TextFit, TextOverrides)>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          void measure([String? _]) {
            debounce?.cancel();
            final text = ctrl.text, ov = overrides();
            if (path == null || text.trim().isEmpty || (text == t.text && ov.isEmpty)) {
              setSheet(() => m = exact = null);
              return;
            }
            debounce = Timer(const Duration(milliseconds: 250), () async {
              final n = ++seq;
              try {
                final res = ocr == null
                    ? await measureText(path, page, t.index, text, members: t.members, overrides: ov, password: password)
                    : await measureRecognized(path, page, ocr, text, overrides: ov, password: password);
                final fam = await previewFamilyFor(res.resolution);
                // Exact size by default (owner, round 11); only a line that would run into the next run on the same
                // line is preselected to Fit — the choice stays visible either way.
                final wanted = !fitChosen && cur.text == null ? (res.width > res.box.width + res.spaceRight - .5 && res.spaceRight < res.width ? TextFit.fit : TextFit.expand) : fit;
                final probe = cur.copy(text: () => text, fit: wanted, overrides: ov);
                final ex = ocr == null ? (await exactAttempt(path, probe, password: password)).report.exact[probe.id] : null;
                if (n == seq && ctx.mounted) {
                  setSheet(() {
                    m = res;
                    exact = ex;
                    family = fam;
                    fit = wanted;
                  });
                }
              } catch (_) {} // the note is advisory; applying still verifies the face
            });
          }

          final note = switch (m?.resolution) {
            null => null,
            // The page's own content is patched: the line's own font, nothing else rewritten.
            _ when exact?.mode == ExactMode.locked => l.editExactLocked,
            _ when exact?.mode == ExactMode.flowed => l.editExactFlowed,
            FontResolution(notice: != FontNotice.failed, :final familyUsed) when ocr != null => l.editFontSubstitute(familyUsed),
            FontResolution(notice: FontNotice.none || FontNotice.reusedEmbedded) => l.editFontOriginal,
            FontResolution(notice: FontNotice.sameFamily, :final familyUsed) => l.editFontSameFamily(familyUsed),
            FontResolution(notice: FontNotice.standardFont || FontNotice.metricCompatible, :final familyUsed) => l.editFontMetric(familyUsed),
            FontResolution(notice: FontNotice.failed) => l.editFontFailed,
            FontResolution(:final familyUsed) => l.editFontSubstitute(familyUsed),
          };
          final longer = m != null && m!.resolution.match != FontMatch.failed && !m!.fits;
          void restyle(VoidCallback f) {
            setSheet(f);
            measure();
          }

          double step(int dir) => ((dir > 0 ? (size * 2 + 1e-6).floor() + 1 : (size * 2 - 1e-6).ceil() - 1) / 2).clamp(6, 96).toDouble();
          // A compact inspector (owner, round 8 #40): no icon tile, title or paragraph above it — what was detected and
          // Delete on one line, the words, the style controls, Apply.
          return SingleChildScrollView(
            key: const Key('textInspector'),
            padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, PSpace.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        key: const Key('detectedFont'),
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: Color(t.style.color | 0xFF000000),
                              shape: BoxShape.circle,
                              border: Border.all(color: c.border),
                            ),
                          ),
                          const SizedBox(width: PSpace.xs),
                          Expanded(
                            child: Text(
                              '${l.editFontDetected(_familyLabel(t.style), _styleLabel(l, t.style), _pt(t.style.size))} · ${_hex(t.style.color)}',
                              style: PType.labelSm.copyWith(color: c.textSecondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // QA / debug builds only (owner, round 11 item 29): what the PDF says and which face the edit resolves
                    // to, behind an icon in this row so the sheet does not grow (shown in a dialog).
                    if (qaDiagnostics)
                      PdfNovaIconButton(
                        key: const Key('textDiagnosticsButton'),
                        icon: Icons.info_outline_rounded,
                        tooltip: 'QA: text diagnostics',
                        size: 36,
                        onPressed: () => showDialog<void>(
                          context: ctx,
                          builder: (_) => AlertDialog(
                            title: const Text('Text diagnostics (QA)'),
                            content: SelectableText(
                              textDiagnostics(t.style, m, t.viewRect).replaceAll(' · ', '\n'),
                              key: const Key('textDiagnostics'),
                              style: PType.labelSm.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                            ),
                          ),
                        ),
                      ),
                    PdfNovaIconButton(
                      key: const Key('deleteText'),
                      icon: Icons.delete_outline_rounded,
                      tooltip: l.editDeleteText,
                      color: c.error,
                      onPressed: () => Navigator.pop(ctx, (_deleteMarker, fit, overrides())),
                    ),
                  ],
                ),
                if (ocr != null)
                  Text(
                    l.ocrEditRecognized,
                    key: const Key('ocrDetected'),
                    style: PType.labelSm.copyWith(color: c.textTertiary),
                  ),
                const SizedBox(height: PSpace.xs),
                TextField(controller: ctrl, autofocus: true, minLines: 1, maxLines: 4, onChanged: measure),
                const SizedBox(height: PSpace.xs),
                Wrap(
                  key: const Key('styleControls'),
                  spacing: PSpace.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l.designFontSize, style: PType.labelSm.copyWith(color: c.textSecondary)),
                        IconButton(
                          key: const Key('sizeDown'),
                          tooltip: l.editSmaller,
                          icon: const Icon(Icons.remove_rounded, size: 18),
                          onPressed: size <= 6 ? null : () => restyle(() => size = step(-1)),
                        ),
                        Text('${_pt(size)} pt', key: const Key('sizeValue'), style: PType.labelMd),
                        IconButton(key: const Key('sizeUp'), tooltip: l.editLarger, icon: const Icon(Icons.add_rounded, size: 18), onPressed: size >= 96 ? null : () => restyle(() => size = step(1))),
                      ],
                    ),
                    FilterChip(key: const Key('boldToggle'), label: Text(l.editBold), selected: bold, showCheckmark: false, onSelected: (v) => restyle(() => bold = v)),
                    FilterChip(key: const Key('italicToggle'), label: Text(l.editItalic), selected: italic, showCheckmark: false, onSelected: (v) => restyle(() => italic = v)),
                    if (ocr != null) FilterChip(key: const Key('serifToggle'), label: Text(l.editSerif), selected: serif, showCheckmark: false, onSelected: (v) => restyle(() => serif = v)),
                  ],
                ),
                Row(
                  children: [
                    Text(l.designColor, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    const SizedBox(width: PSpace.sm),
                    Expanded(child: colorSwatches(ctx, argb, (v) => restyle(() => argb = v), palette: palette)),
                  ],
                ),
                if (!overrides().isEmpty)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton(
                      key: const Key('resetStyle'),
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, visualDensity: VisualDensity.compact),
                      onPressed: () => restyle(() {
                        size = det.size;
                        argb = detArgb;
                        bold = detBold;
                        italic = det.italic;
                      }),
                      child: Text(l.editResetStyle),
                    ),
                  ),
                if (note != null) ...[
                  const SizedBox(height: PSpace.xs),
                  Text(
                    note,
                    key: const Key('fontNote'),
                    style: PType.labelSm.copyWith(color: c.textTertiary),
                  ),
                ],
                if (longer) ...[
                  const SizedBox(height: PSpace.sm),
                  Text(l.editTextLonger, style: PType.labelSm.copyWith(color: c.textSecondary)),
                  const SizedBox(height: PSpace.xs),
                  SegmentedButton<TextFit>(
                    key: const Key('fitChoice'),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: TextFit.fit, label: Text(l.editFitSize)),
                      ButtonSegment(value: TextFit.expand, label: Text(l.editFitExpand)),
                      ButtonSegment(value: TextFit.wrap, label: Text(l.editFitWrap)),
                    ],
                    selected: {fit},
                    onSelectionChanged: (v) => setSheet(() {
                      fit = v.first;
                      fitChosen = true;
                    }),
                  ),
                ],
                const SizedBox(height: PSpace.sm),
                // No face can write this text (and the exact engine can't either): applying it would only be dropped
                // on Save. The sheet already says why (editFontFailed).
                PdfNovaPrimaryButton(
                  label: l.commonApply,
                  onPressed: exact == null && m?.resolution.notice == FontNotice.failed ? null : () => Navigator.pop(ctx, (ctrl.text, fit, overrides())),
                ),
              ],
            ),
          );
        },
      ),
    );
    debounce?.cancel();
    if (r == null || !mounted) return;
    final (text, how, ov) = r;
    // Style-only changes still rewrite the object (with its own text).
    setState(
      () => _history.replace(
        // Text cleared (or only spaces): the line is removed; writing nothing failed the whole Save (audit 2026-11-21).
        text == _deleteMarker || text.trim().isEmpty ? cur.copy(deleted: true) : cur.copy(text: () => text == t.text && ov.isEmpty ? null : text, deleted: false, fit: how, previewFamily: () => family, overrides: ov),
      ),
    );
  }

  /// Colours offered after the detected one: black, dark grey, red, blue, green.
  static const _styleColours = [0xFF000000, 0xFF4B5563, 0xFFDC2626, 0xFF1D4ED8, 0xFF0E9F6E];

  /// Normalised family ("Arial" for "ABCDEE+Arial-BoldMT"), the raw name when there is no better one.
  static String _familyLabel(SourceTextStyle s) => s.family.isNotEmpty ? s.family : (s.fontName.isNotEmpty ? s.fontName : '—');

  /// The weight as the PDF has it (Light / Regular / Medium / SemiBold / Bold …, owner round 11 item 4) plus the slant.
  static String _styleLabel(AppLocalizations l, SourceTextStyle s) {
    final w = switch (s.weight) {
      <= 100 => l.editFontThin,
      200 => l.editFontExtraLight,
      300 => l.editFontLight,
      500 => l.editFontMedium,
      600 => l.editFontSemiBold,
      700 => l.editBold,
      800 => l.editFontExtraBold,
      >= 900 => l.editFontBlack,
      _ => s.bold ? l.editBold : null,
    };
    if (s.italic) return w == null ? l.editItalic : '$w ${l.editItalic}';
    return w ?? l.editFontRegular;
  }

  static String _hex(int argb) => '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  static String _pt(double v) {
    final r = (v * 10).round() / 10;
    return r == r.roundToDouble() ? r.toStringAsFixed(0) : r.toStringAsFixed(1);
  }

  /// Replaces the selected picture's image, keeping its place and width.
  Future<void> _swapImage(ImageItem sel) async {
    final paths = await pickImagesToWork(context, ref);
    if (paths.isEmpty || !mounted) return;
    final size = await _pictureSize(paths.first);
    if (size == null) return;
    if (mounted) setState(() => _history.replace(sel.swapped(paths.first, size.w / size.h)));
  }

  /// Everything added on this page, to find, select or delete an item that is hard to tap.
  void _update(VoidCallback f) => setState(f); // for the Annotate layout extension

  Future<void> _showItems({bool Function(EditItem)? where}) async {
    final l = context.l10n;
    final c = context.pc;
    final items = [
      for (final i in _history.items)
        if (i.page == _page && i is! TextObjectEdit && (where?.call(i) ?? true)) i,
    ];
    final picked = await showPdfNovaSheet<String>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.layers_outlined,
        title: l.editPageItems(items.length),
        message: items.isEmpty ? l.editPageItemsNone : null,
        child: items.isEmpty
            ? null
            : ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .5),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final i in items.reversed)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(_itemIcon(i), color: c.brand),
                        title: Text(_itemLabel(l, i), maxLines: 1, overflow: TextOverflow.ellipsis),
                        onTap: () => Navigator.pop(ctx, i.id),
                        trailing: IconButton(
                          tooltip: l.commonDelete,
                          icon: Icon(Icons.delete_outline_rounded, color: c.error),
                          onPressed: () {
                            setState(() => _history.remove(i.id));
                            Navigator.pop(ctx);
                          },
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
    if (picked != null && mounted) setState(() => _selected = picked);
  }

  static IconData _itemIcon(EditItem i) => switch (i) {
    MarkupItem() => Icons.border_color_outlined,
    InkItem() => Icons.gesture_rounded,
    ShapeItem() => shapeIcon(i.kind),
    NoteItem() => Icons.sticky_note_2_outlined,
    TextItem() => Icons.text_fields_rounded,
    ImageItem() => Icons.image_outlined,
    WhiteoutItem() => Icons.format_color_reset_outlined,
    _ => Icons.layers_outlined,
  };

  static String _itemLabel(AppLocalizations l, EditItem i) => switch (i) {
    MarkupItem(:final kind) => switch (kind) {
      MarkupKind.highlight => l.annHighlight,
      MarkupKind.underline => l.annUnderline,
      MarkupKind.strikeout => l.annStrike,
    },
    InkItem(:final highlighter) => highlighter ? l.annMarker : l.annPen,
    ShapeItem(:final kind) => shapeLabel(l, kind),
    NoteItem(:final text) => '${l.annNote}: $text',
    TextItem(:final text) => text,
    ImageItem() => l.editTabImage,
    WhiteoutItem() => l.toolWhiteout,
    _ => '',
  };

  /// [pictureSize], or null after telling the user why (a picture too large to place, an unreadable file).
  Future<({int w, int h})?> _pictureSize(String path) async {
    try {
      return await pictureSize(path);
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(context.l10n, e));
      return null;
    }
  }

  Future<void> _addImage() async {
    final paths = await pickImagesToWork(context, ref);
    if (paths.isEmpty || !mounted) return;
    final size = await _pictureSize(paths.first);
    if (size == null || !mounted) return;
    final w = 180.0, h = w * size.h / size.w;
    final item = ImageItem(page: _page, box: Rect.fromLTWH(60, 80, w, h), path: paths.first);
    setState(() {
      _history.add(item);
      _selected = item.id; // selected at once: drag to move, handles to resize/rotate
    });
  }

  /// A real change (owner, round 9 #6 / #34): an added object, or an existing text actually moved, retyped, restyled
  /// or deleted. Opening, selecting, switching tools, turning pages, zooming and an inspector closed unchanged leave
  /// it false; undoing back to the start makes it false again. Save and the leave guard follow it.
  bool get _dirty => _history.items.any(editChanges);

  EditItem? get _selectedItem => _history.items.where((i) => i.id == _selected).firstOrNull;

  /// The multi-selection still on this page (empty when nothing is selected).
  Set<String> get _groupNow => _selected == null
      ? const {}
      : {
          for (final i in _history.items)
            if (_group.contains(i.id) && i.page == _page) i.id,
        };

  /// Long press on an object: adds it to the selection, or takes it out again.
  void _toggleGroup(String id) => setState(() {
    if (_selected == null) {
      _group.clear();
      _selected = id;
    } else if (id == _selected) {
      final next = _groupNow.firstOrNull;
      _group.remove(next);
      _selected = next;
    } else if (!_group.remove(id)) {
      _group.add(id);
    }
  });

  /// Focused editing: a selected text box, stamp, picture or shape takes the screen. The editor chrome slides
  /// away, the page grows (and zooms to the object when it is small), a compact toolbar styles it and Done
  /// returns to the editor. Changes are already in the history; Save still writes the PDF.
  /// The object edited in focus (zoomed, its own toolbar). Several selected objects are never in focus: the page zooms
  /// back out so all of them stay visible, and the selection bar moves or deletes them together.
  EditItem? get _focusItem => switch (_selectedItem) {
    final i? when _groupNow.isEmpty && (i is TextItem || i is ImageItem || i is ShapeItem) => i,
    _ => null,
  };

  void _done() => setState(() => _selected = null);

  /// The library family Add Text item [it] is written in: its own, or Inter for the classic sans (the classic serif /
  /// mono keep the standard Times / Courier until a library family is chosen).
  static String? _libraryFamilyOf(TextItem it) => it.family ?? (it.font == FontKind.sans ? 'Inter' : null);

  /// [t] with a left-aligned box fitted to its words as set in its face (centred / right boxes keep their width).
  static TextItem _fitted(TextItem t, {String? text}) {
    if (t.border) return text == null ? t : t.copy(text: text);
    final lines = (text ?? t.text).split('\n');
    final w = lines.map((l) => textItemLineWidth(t, l, t.size)).reduce(math.max) + 8;
    final width = math.max(math.max(40.0, w), t.align == TextAlignKind.left ? 0.0 : t.box.width);
    return t.copy(text: text, box: Rect.fromLTWH(t.box.left, t.box.top, width, lines.length * t.size * 1.25 + 4));
  }

  /// Font picker for Add Text item [it] (null: the style of the next new text). Each choice applies live, its face
  /// already loaded and registered, so the page shows the very bytes the export embeds.
  Future<void> _pickFont(TextItem? it) async {
    final lib = FontLibrary.instance;
    try {
      await lib.load();
    } catch (_) {
      return;
    }
    // DOCUMENT FONTS: the fonts of the pages read so far (Edit Text reads the open page on entry).
    lib.setDocumentFonts([
      for (final page in _existing.values)
        for (final t in page) t.style.fontName,
    ]);
    if (!mounted) return;
    final current = it == null
        ? (family: _style.fontFamily ?? 'Inter', weight: _style.fontWeight ?? 400, italic: _style.fontItalic)
        : (family: _libraryFamilyOf(it) ?? 'Inter', weight: it.fontWeight, italic: it.italic);
    await showFontPicker(
      context,
      current: current,
      onChanged: (c) {
        if (!mounted) return;
        setState(() {
          final sel = _selectedItem;
          if (it == null) {
            _style = _style.copyWith(fontFamily: c.family, fontWeight: c.weight, fontItalic: c.italic);
          } else if (sel is TextItem && sel.id == it.id) {
            _history.replace(_fitted(sel.copy(family: c.family, weight: c.weight, bold: c.weight >= 600, italic: c.italic)));
          }
        });
      },
    );
  }

  /// Bold / Italic of Add Text item [it]. A library family switches to its REAL other face (Bold ↔ Regular, upright ↔
  /// italic) and the button is disabled when there is none; the classic serif / mono toggle as before.
  VoidCallback? _styleToggle(TextItem it, {required bool bold}) {
    final lib = FontLibrary.instance;
    final fam = _libraryFamilyOf(it) == null || !lib.loaded ? null : lib.family(_libraryFamilyOf(it)!);
    if (fam == null) return () => setState(() => _history.replace(bold ? it.copy(bold: !it.bold) : it.copy(italic: !it.italic)));
    final now = fam.face(weight: it.fontWeight, italic: it.italic);
    final next = bold ? fam.face(weight: it.fontWeight >= 600 ? 400 : 700, italic: it.italic) : fam.face(weight: it.fontWeight, italic: !it.italic);
    if (next.key == now.key || (!bold && next.italic == it.italic)) return null;
    return () async {
      final l = context.l10n;
      try {
        await lib.flutterFamily(next); // loads (downloads on first use) and registers the face
      } on FontLoadException catch (e) {
        if (mounted) showPdfNovaSnack(context, e.error == FontLoadError.offline ? l.fontLibOffline(fam.name) : l.fontLibIntegrity(fam.name));
        return;
      }
      final sel = _selectedItem;
      // Applied only to the item as it was when tapped: a Bold whose face loaded after a quicker Italic undid the Italic.
      if (!mounted || sel is! TextItem || sel.id != it.id || sel.fontWeight != it.fontWeight || sel.italic != it.italic || sel.family != it.family) return;
      setState(() => _history.replace(_fitted(sel.copy(family: fam.name, weight: next.weight, bold: next.weight >= 600, italic: next.italic))));
    };
  }

  /// [t] at [size]; its frame scales with it so the whole text stays selectable.
  static TextItem _textSized(TextItem t, double size) {
    final r = size / t.size;
    return t.copy(size: size, box: Rect.fromLTWH(t.box.left, t.box.top, t.box.width * r, t.box.height * r));
  }

  Future<void> _editText(TextItem sel) async {
    final text = await _askText(initial: sel.text, title: context.l10n.editChangeText);
    if (text == null || text.trim().isEmpty || !mounted) return;
    // Left-aligned boxes fit the new words (measured in the item's face); centred / right boxes keep their width.
    setState(() => _history.replace(_fitted(sel, text: text)));
  }

  Future<void> _enterSize(TextItem it) async {
    final l = context.l10n;
    final ctrl = TextEditingController(text: _sizeLabel(it.size));
    double? parse(String v) => double.tryParse(v.replaceAll(',', '.'));
    final v = await showPdfNovaSheet<double>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.format_size_rounded,
        title: l.designFontSize,
        child: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(suffixText: 'pt'),
          onSubmitted: (v) => Navigator.pop(ctx, parse(v)),
        ),
        primary: PdfNovaPrimaryButton(label: l.commonApply, onPressed: () => Navigator.pop(ctx, parse(ctrl.text))),
      ),
    );
    if (v != null && mounted) setState(() => _history.replace(_textSized(it, v.clamp(4, 200).toDouble())));
  }

  static String _sizeLabel(double v) => v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  Future<void> _pickColor(TextItem it) async {
    final l = context.l10n;
    final v = await showPdfNovaSheet<int>(
      context,
      builder: (ctx) => PdfNovaSheetBody(icon: Icons.palette_outlined, title: l.designColor, child: colorSwatches(ctx, it.color, (v) => Navigator.pop(ctx, v))),
    );
    if (v != null && mounted) setState(() => _history.replace(it.copy(color: v)));
  }

  /// Secondary controls of the object in focus.
  Future<void> _moreSheet(EditItem it) async {
    final l = context.l10n;
    Widget tile(String id, IconData icon, String label, {bool? on}) => ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      trailing: on == null ? null : Icon(on ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, color: context.pc.brand),
      onTap: () => Navigator.pop(context, id),
    );
    final a = await showPdfNovaSheet<String>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.more_horiz_rounded,
        title: l.viewerMore,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (it is TextItem) ...[tile('underline', Icons.format_underlined_rounded, l.annUnderline, on: it.underline), tile('strike', Icons.strikethrough_s_rounded, l.annStrike, on: it.strike)],
            if (it is ShapeItem || it is ImageItem) tile('style', Icons.tune_rounded, l.editStyle),
            tile('duplicate', Icons.copy_rounded, l.organizeDuplicate),
            tile('forward', Icons.flip_to_front_rounded, l.editBringForward),
            tile('backward', Icons.flip_to_back_rounded, l.editSendBackward),
          ],
        ),
      ),
    );
    if (!mounted || a == null) return;
    setState(() {
      switch (a) {
        case 'underline' when it is TextItem:
          _history.replace(it.copy(underline: !it.underline));
        case 'strike' when it is TextItem:
          _history.replace(it.copy(strike: !it.strike));
        case 'duplicate':
          _selected = _history.duplicate(it.id).id;
        case 'forward':
          _history.reorder(it.id, 1);
        case 'backward':
          _history.reorder(it.id, -1);
      }
    });
    if (a == 'style') await _styleSheet();
  }

  /// Colour, fill, width and opacity of the shape / picture in focus, in a small sheet over the page.
  Future<void> _styleSheet() => showPdfNovaSheet<void>(
    context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        final it = _selectedItem;
        if (it == null) return const SizedBox.shrink();
        return SafeArea(
          child: _ItemStylePanel(
            item: it,
            history: _history,
            onChanged: () {
              setState(() {});
              setSheet(() {});
            },
            onSwap: it is ImageItem
                ? () {
                    Navigator.pop(ctx);
                    _swapImage(it);
                  }
                : null,
          ),
        );
      },
    ),
  );

  /// The compact toolbar under the page while an object is in focus (delete: the object's X corner).
  Widget _focusBar(EditItem it) {
    final l = context.l10n;
    final c = context.pc;
    void set(EditItem next) => setState(() => _history.replace(next));
    Widget btn(IconData icon, String tip, VoidCallback? f, {bool on = false, Color? color}) => Semantics(
      selected: on,
      child: PdfNovaIconButton(icon: icon, tooltip: tip, tinted: on, color: color ?? (on ? c.brand : c.textSecondary), onPressed: f),
    );
    final tools = <Widget>[
      if (it is TextItem) ...[
        // The font library picker (round 11 #10); the chip shows the family in its own face.
        Semantics(
          button: true,
          label: l.editFont,
          child: InkWell(
            key: const Key('addTextFont'),
            borderRadius: BorderRadius.circular(PRadius.pill),
            onTap: () => _pickFont(it),
            child: Container(
              height: 40,
              constraints: const BoxConstraints(maxWidth: 156),
              padding: const EdgeInsetsDirectional.only(start: 12, end: 4),
              decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.pill)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _libraryFamilyOf(it) ?? (it.font == FontKind.serif ? 'Times' : 'Courier'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.labelLg.copyWith(
                        fontFamily: libraryPreviewStyle(it)?.family ?? fontFamilyFor(it.font),
                        fontWeight: libraryPreviewStyle(it)?.weight ?? FontWeight.w600,
                        fontStyle: libraryPreviewStyle(it)?.style,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_drop_down_rounded, color: c.textSecondary),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
        btn(Icons.remove_rounded, l.editSmaller, it.size > 4 ? () => set(_textSized(it, math.max(4, it.size.roundToDouble() - 1))) : null),
        Semantics(
          button: true,
          label: l.designFontSize,
          child: InkWell(
            borderRadius: BorderRadius.circular(PRadius.input),
            onTap: () => _enterSize(it),
            child: SizedBox(
              width: 46,
              height: 44,
              child: Center(
                child: Text(
                  '${_sizeLabel(it.size)}\npt',
                  textAlign: TextAlign.center,
                  style: PType.labelLg.copyWith(height: 1.1, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ),
        btn(Icons.add_rounded, l.editLarger, it.size < 200 ? () => set(_textSized(it, math.min(200, it.size.roundToDouble() + 1))) : null),
        btn(Icons.format_bold_rounded, l.editBold, _styleToggle(it, bold: true), on: it.fontWeight >= 600),
        btn(Icons.format_italic_rounded, l.editItalic, _styleToggle(it, bold: false), on: it.italic),
        Semantics(
          button: true,
          label: l.designColor,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => _pickColor(it),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: Color(it.color),
                  shape: BoxShape.circle,
                  border: Border.all(color: c.divider, width: 2),
                ),
              ),
            ),
          ),
        ),
        switch (it.align) {
          TextAlignKind.left => btn(Icons.format_align_left_rounded, l.alignLeft, () => set(it.copy(align: TextAlignKind.center))),
          TextAlignKind.center => btn(Icons.format_align_center_rounded, l.alignCenter, () => set(it.copy(align: TextAlignKind.right))),
          TextAlignKind.right => btn(Icons.format_align_right_rounded, l.alignRight, () => set(it.copy(align: TextAlignKind.left))),
        },
        btn(Icons.edit_outlined, l.editChangeText, () => _editText(it)),
      ] else ...[
        btn(Icons.tune_rounded, l.editStyle, _styleSheet),
        if (it is ImageItem) ...[btn(Icons.swap_horiz_rounded, l.editSwapImage, () => _swapImage(it)), btn(Icons.rotate_90_degrees_cw_outlined, l.organizeRotateRight, () => set(it.rotated()))],
        if (it is ImageObjectEdit) btn(Icons.swap_horiz_rounded, l.editSwapImage, () => _replacePicture(it)) else btn(Icons.copy_rounded, l.organizeDuplicate, () => setState(() => _selected = _history.duplicate(it.id).id)),
      ],
      btn(Icons.more_horiz_rounded, l.viewerMore, () => _moreSheet(it)),
    ];
    return Container(
      key: const Key('focusBar'),
      height: 52, // 44 dp buttons, 4 dp above and below (was 60: owner, round 9 #32)
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: Row(
        children: [
          Expanded(
            child: PdfNovaScrollCue(
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: PSpace.sm),
                children: [for (final w in tools) Center(child: w)],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _collapse(bool open, Widget child) => Builder(builder: (context) => AnimatedSize(
    duration: PMotion.size(context, PMotion.base),
    curve: PMotion.curve,
    alignment: Alignment.topCenter,
    child: open ? child : const SizedBox(width: double.infinity),
  ));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    // Every change of the edits rebuilds this screen: render the changed existing text once it settles.
    _queueTextPreviews();
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) => PdfDocLoader(
        path: doc.path,
        password: password,
        builder: (context, pdf) {
          _openedAs ??= File(doc.path).statSync();
          if (_page >= pdf.pages.length) _page = pdf.pages.length - 1;
          if (_tool == CanvasTool.editText) WidgetsBinding.instance.addPostFrameCallback((_) => _loadExisting(doc.path, password, pdf.pages[_page].width));
          final focus = _focusItem;
          final focused = focus != null;
          final existing = _existing[_page];
          // Edit Text only, once the page is known to have no editable text (never while it is being read).
          final offerOcr = !focused && _tool == CanvasTool.editText && !_loadingExisting && existing != null && existing.isEmpty;
          if (widget.mode == EditorMode.annotate && !focused) return _annotateScaffold(context, doc, password, pdf);
          // The tool's helper: a compact line over the page until the first touch on it, then its hand alone in the
          // page's corner (owner, round 8 #35 / #43); the page takes the line's room.
          final hint = switch (_tool) {
            CanvasTool.editText when !offerOcr => _loadingExisting ? l.editLoadingText : ((existing?.any((e) => e.ocr != null) ?? false) ? l.ocrEditHint : l.editExistingHint),
            CanvasTool.text => l.annHintTap,
            _ => null,
          };
          final folded = hint != null && _foldedHints.contains(hint);
          return ToolScaffold(
            unsavedChanges: _dirty,
            // Save slides in with the first real change only (owner, round 9 #6 / #34).
            dirty: _dirty,
            chrome: !focused,
            focusable: true,
            toolId: widget.mode == EditorMode.editor ? 'edit_text' : 'annotate',
            title: widget.mode == EditorMode.editor ? l.toolEditText : l.toolAnnotate,
            // No "document • Page x of y" line: the page counter is on the canvas (owner, round 9 #3 / #4).
            actions: [
              if (!focused) PdfNovaIconButton(icon: Icons.layers_outlined, tooltip: l.editPageItemsTip, onPressed: _showItems),
              // A page read before opens editable at once (round 18); reading it again stays one tap away.
              if (!focused && _tool == CanvasTool.editText && (existing?.any((e) => e.ocr != null) ?? false))
                PdfNovaIconButton(icon: Icons.document_scanner_outlined, tooltip: l.ocrEditRerun, onPressed: () => _makeEditable(doc.path, password, pdf.pages.length, force: true)),
              PdfNovaIconButton(icon: Icons.undo_rounded, tooltip: l.commonUndo, onPressed: _history.canUndo ? () => setState(_history.undo) : null),
              PdfNovaIconButton(icon: Icons.redo_rounded, tooltip: l.commonRedo, onPressed: _history.canRedo ? () => setState(_history.redo) : null),
            ],
            actionLabel: l.editSave,
            actionIcon: Icons.check_circle_outline_rounded,
            bottomExtra: widget.mode == EditorMode.annotate && _dirty
                ? SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.annFlattenOnSave, style: PType.labelLg),
                    subtitle: Text(l.annFlattenOnSaveSub, style: PType.labelSm.copyWith(color: c.textTertiary)),
                    value: _flatten,
                    onChanged: (v) => setState(() => _flatten = v),
                  )
                : null,
            run: (progress) async {
              progress.indeterminate(l.processingSaving);
              await _checkUnchanged(doc.path);
              final flatten = widget.mode == EditorMode.annotate && _flatten;
              // Recognised lines left as they were go into the saved file as its OCR layer (round 18: reopens editable).
              // Only edits that change something: a line opened and applied unchanged stays in the layer (it used to
              // leave the saved file's search text, audit 2026-11-21) and does not force its page to be rewritten.
              final edited = {for (final e in _history.items.whereType<TextObjectEdit>()) if (e.changed) (e.page, e.index)};
              final ocrEditedPages = {for (final e in _history.items.whereType<TextObjectEdit>()) if (e.ocr != null && e.changed) e.page};
              final ocrLayer = {
                for (final MapEntry(key: pg, value: list) in _existing.entries)
                  if (list.any((t) => t.ocr != null) && (_ocrRead.contains(pg) || ocrEditedPages.contains(pg)))
                    pg: [
                      for (final t in list)
                        if (t.ocr != null && !edited.contains((pg, t.index))) t.ocr!,
                    ],
              };
              var bytes = await applyEdits(doc.path, _history.items, password: password, multiplyMarkers: _multiply, inkAsContent: flatten, ocrLayer: ocrLayer);
              if (flatten) bytes = await flattenPdf(bytes);
              final base = p.basenameWithoutExtension(doc.displayName);
              return ToolOutput([ToolResultFile(name: '$base ${widget.mode == EditorMode.editor ? 'edited' : 'annotated'}.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            // Read below ToolScaffold: full-screen focus (owner, round 9 #1 / #24) keeps the page, the edits in progress
            // (the object toolbar, the selection bar) and undo; tool tabs, helpers and the style panel step aside.
            body: Builder(
              builder: (context) {
                final full = DocumentFocus.activeOf(context);
                return Column(
                  children: [
                    _collapse(
                      !focused && !full,
                      Column(
                        children: [
                          _ToolTabs(mode: widget.mode, tool: _tool, onTool: _setTool, onImage: _addImage),
                          // Keyed by its words: a new message eases in and taps its hand again.
                          if (hint != null) _collapse(!folded, EditorInfoBar(key: ValueKey(hint), icon: Icons.touch_app_outlined, text: hint, hint: true)),
                          if (_signed && _tool == CanvasTool.editText) EditorInfoBar(key: const Key('signedWarning'), icon: Icons.verified_user_outlined, text: l.editSignedWarning, warning: true),
                          if (_tool == CanvasTool.whiteout)
                            EditorInfoBar(
                              icon: Icons.warning_amber_rounded,
                              text: l.editWhiteoutWarning,
                              warning: true,
                              action: TextButton(onPressed: () => context.push('/redact?doc=${doc.id}'), child: Text(l.editUseRedact)),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      // The page canvas (owner, round 9 #1–5): side page navigation, "n / N" and the full-screen control
                      // float on it; no navigator row under the page any more.
                      child: DocumentCanvas(
                        page: _page,
                        count: pdf.pages.length,
                        counter: !focused,
                        onPage: focused
                            ? null
                            : (v) => setState(() {
                                _page = v;
                                _selected = null;
                              }),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Padding(
                                padding: const EdgeInsets.all(2), // a hair of margin around the page
                                child: Listener(
                                  onPointerDown: hint == null || folded ? null : (_) => setState(() => _foldedHints.add(hint)),
                                  child: PageEditCanvas(
                                    doc: pdf,
                                    pageIndex: _page,
                                    history: _history,
                                    onChanged: () => setState(() {}),
                                    tool: _tool,
                                    style: _style,
                                    selectedId: _selected,
                                    onSelect: (id) => setState(() {
                                      _selected = id;
                                      _group.clear();
                                    }),
                                    group: _groupNow,
                                    onLongPressItem: _toggleGroup,
                                    onRequestText: ({String? initial, bool note = false}) => _askText(initial: initial, note: note),
                                    existingText: _existing[_page] ?? const [],
                                    onTapExisting: _editExisting,
                                    pictures: _pictures[_page] ?? const [],
                                    onTapPicture: _editPicture,
                                    onDragExisting: _renderTextPreview,
                                    viewport: _viewport,
                                    focusId: focus?.id,
                                    panOffObject: focused,
                                    onTapSelected: (i) {
                                      if (i is TextItem) _editText(i);
                                    },
                                    textPreviews: _textPreviews,
                                  ),
                                ),
                              ),
                            ),
                            if (hint != null && folded && !focused && !full)
                              PositionedDirectional(
                                top: 0,
                                start: 0,
                                child: EditorInfoBar(
                                  icon: Icons.touch_app_outlined,
                                  text: hint,
                                  hint: true,
                                  collapsed: true,
                                  onTap: () => setState(() => _foldedHints.remove(hint)),
                                ),
                              ),
                            if (offerOcr)
                              PositionedDirectional(
                                start: PSpace.md,
                                end: PSpace.md,
                                bottom: PSpace.md,
                                child: Center(child: OcrEditCta(onPressed: () => _makeEditable(doc.path, password, pdf.pages.length))),
                              ),
                            if (full && !focused) PositionedDirectional(start: 6, bottom: 6, child: _undoPill()),
                            PositionedDirectional(
                              end: PSpace.md,
                              bottom: PSpace.md,
                              child: AnimatedSwitcher(
                                duration: PMotion.of(context, PMotion.base),
                                transitionBuilder: (child, a) => ScaleTransition(
                                  scale: a,
                                  child: FadeTransition(opacity: a, child: child),
                                ),
                                child: focused
                                    ? FilledButton.icon(
                                        key: const Key('focusDone'),
                                        onPressed: _done,
                                        style: FilledButton.styleFrom(shape: const StadiumBorder(), padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), elevation: 3),
                                        icon: const Icon(Icons.check_rounded, size: 20),
                                        label: Text(l.commonDone),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (focus != null)
                      _focusBar(focus)
                    else if (_selectedItem case final sel?) ...[
                      if (sel is InkItem || sel is WhiteoutItem) _ItemStylePanel(item: sel, history: _history, onChanged: () => setState(() {})),
                      if (_groupNow case final group)
                        SelectionActions(
                          key: const Key('selectionActions'),
                          label: group.isEmpty ? l.editLongPressMore : l.commonFilesSelected(group.length + 1),
                          // Several objects: they move together and are deleted together by the X (one undo step).
                          onDuplicate: sel is MarkupItem || group.isNotEmpty ? null : () => setState(() => _selected = _history.duplicate(sel.id).id),
                          onForward: group.isNotEmpty ? null : () => setState(() => _history.reorder(sel.id, 1)),
                          onBackward: group.isNotEmpty ? null : () => setState(() => _history.reorder(sel.id, -1)),
                        ),
                    ] else if (!full && _tool != CanvasTool.editText && _tool != CanvasTool.select)
                      _StylePanel(tool: _tool, style: _style, onChange: (s) => setState(() => _style = s), onFont: () => _pickFont(null)),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  /// Undo / redo floating on the page in full-screen focus, where the header that holds them is hidden (owner,
  /// round 9 #24: the edits stay within reach).
  Widget _undoPill() {
    final l = context.l10n;
    final c = context.pc;
    return DecoratedBox(
      key: const Key('focus-undo'),
      decoration: BoxDecoration(color: c.card.withValues(alpha: .98), borderRadius: BorderRadius.circular(PRadius.pill), border: Border.all(color: c.border), boxShadow: PShadow.raised(c)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PdfNovaIconButton(icon: Icons.undo_rounded, tooltip: l.commonUndo, onPressed: _history.canUndo ? () => setState(_history.undo) : null),
          PdfNovaIconButton(icon: Icons.redo_rounded, tooltip: l.commonRedo, onPressed: _history.canRedo ? () => setState(_history.redo) : null),
        ],
      ),
    );
  }
}

/// Technical text-edit diagnostics are for QA / debug builds only (owner, round 11 item 29), never for normal users.
bool get qaDiagnostics => AppConfig.qaDiagnostics;

/// What the selected text's PDF says and which face a replacement resolves to, one line for the QA inspector.
String textDiagnostics(SourceTextStyle s, TextMeasure? m, Rect box) {
  final src = s.source;
  final r = m?.resolution;
  String n(double v) => v.toStringAsFixed(1);
  return [
    'PDF font = ${src == null ? s.fontName : '${src.subset ? 'subset ' : ''}${src.baseFont}${src.embedded ? ' (embedded, ${(src.fontDataLength / 1024).round()} KB)' : ' (not embedded)'}'}',
    'Normalized family = ${s.family}',
    'Font match = ${r == null ? '—' : '${r.label} ${r.familyUsed}${r.reason.isEmpty ? '' : ': ${r.reason}'}'}',
    'Size = ${n(s.size)} pt (Tf ${n(src?.size ?? s.size)})',
    'Weight = ${s.weight}${s.italic ? ' italic' : ''}',
    'Color = #${(s.color & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
    if (src != null) 'Spacing = Tc ${src.charSpacing.toStringAsFixed(2)} Tw ${src.wordSpacing.toStringAsFixed(2)} Tz ${src.horizontalScaling.toStringAsFixed(2)}${src.spacingKnown ? '' : ' (not inferable)'}',
    if (src != null) 'Baseline = (${n(src.baselineX)}, ${n(src.baselineY)}) rot ${n(src.rotation)}°',
    'Bounds = ${n(box.left)}, ${n(box.top)} – ${n(box.right)}, ${n(box.bottom)}',
  ].join(' · ');
}

/// A line over the page (owner, round 8 #9 / #35): compact, centred and non-blocking, eased in once so it is noticed.
/// A [hint] (not a notice) has an icon that moves on its own, a few gentle taps; after the first touch on the page the
/// host shows it [collapsed]: the icon alone, small and faint, in a corner of the page; tapping it ([onTap]) opens the
/// text again.
class EditorInfoBar extends StatefulWidget {
  const EditorInfoBar({super.key, required this.icon, required this.text, this.warning = false, this.action, this.hint = false, this.collapsed = false, this.onTap});
  final IconData icon;
  final String text;
  final bool warning;
  final Widget? action;
  final bool hint, collapsed;
  final VoidCallback? onTap;

  @override
  State<EditorInfoBar> createState() => _EditorInfoBarState();
}

class _EditorInfoBarState extends State<EditorInfoBar> with SingleTickerProviderStateMixin {
  late final _tap = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || !widget.hint) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) _tap.repeat(reverse: true, count: 6); // then still: no endless motion
  }

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final warning = widget.warning;
    final fg = warning ? c.warningOn : c.brand, bg = warning ? c.warningTint : c.aiTint;
    // The hand taps by itself, apart from the bar's own ease-in.
    final icon = AnimatedBuilder(
      animation: _tap,
      builder: (_, child) {
        final v = Curves.easeInOut.transform(_tap.value);
        return Transform.translate(
          offset: Offset(0, 1.5 * v),
          child: Transform.scale(scale: 1 - .14 * v, child: child),
        );
      },
      child: Icon(widget.icon, size: widget.collapsed ? 16 : 13, color: fg),
    );
    if (widget.collapsed) {
      return Semantics(
        button: true,
        label: widget.text,
        excludeSemantics: true,
        onTap: widget.onTap,
        child: GestureDetector(
          key: const Key('editor-hint-chip'),
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.all(10), // 48 dp target around the small chip
            child: Opacity(
              opacity: .7,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: icon,
              ),
            ),
          ),
        ),
      );
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: PMotion.of(context, PMotion.base),
      curve: PMotion.curve,
      builder: (_, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * -4), child: child)),
      child: Center(
        child: Container(
          key: widget.hint ? const Key('editor-hint') : null,
          margin: const EdgeInsets.fromLTRB(PSpace.sm, 2, PSpace.sm, 0),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(PRadius.pill)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  widget.text,
                  textAlign: TextAlign.center,
                  style: PType.labelSm.copyWith(color: fg, fontWeight: FontWeight.w600),
                ),
              ),
              ?widget.action,
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolTabs extends StatelessWidget {
  const _ToolTabs({required this.mode, required this.tool, required this.onTool, required this.onImage});
  final EditorMode mode;
  final CanvasTool tool;
  final ValueChanged<CanvasTool> onTool;
  final VoidCallback onImage;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final tabs = <(CanvasTool?, IconData, String)>[
      if (mode == EditorMode.editor) ...[
        (CanvasTool.editText, Icons.edit_note_rounded, l.editTabEditText),
        (CanvasTool.text, Icons.add_box_outlined, l.editTabAddText),
        (null, Icons.add_photo_alternate_outlined, l.editTabImage),
        (CanvasTool.whiteout, Icons.format_color_reset_outlined, l.editTabErase),
        (CanvasTool.shape, Icons.category_outlined, l.editTabShape),
      ] else ...[
        (CanvasTool.highlight, Icons.border_color_outlined, l.annHighlight),
        (CanvasTool.underline, Icons.format_underlined_rounded, l.annUnderline),
        (CanvasTool.strikeout, Icons.strikethrough_s_rounded, l.annStrike),
        (CanvasTool.pen, Icons.edit_outlined, l.annPen),
        (CanvasTool.highlighterPen, Icons.brush_outlined, l.annMarker),
        (CanvasTool.note, Icons.sticky_note_2_outlined, l.annNote),
        (CanvasTool.text, Icons.text_fields_rounded, l.annTextBox),
        (CanvasTool.shape, Icons.category_outlined, l.editTabShape),
        (CanvasTool.stamp, Icons.approval_outlined, l.annStamp),
        (CanvasTool.whiteout, Icons.format_color_reset_outlined, l.toolWhiteout),
      ],
    ];
    // Compact icon toolbar (owner, round 8 #12): only the tool in use shows its name; the others are 48 dp icons
    // named by their tooltip (long press) and screen-reader label. 48 dp targets in a 50 dp bar, 2 dp under the header
    // (was 4: owner, round 9 #32).
    return Container(
      height: 50,
      margin: const EdgeInsets.fromLTRB(PSpace.sm, 2, PSpace.sm, 0),
      decoration: BoxDecoration(
        color: c.container,
        borderRadius: BorderRadius.circular(PRadius.card),
        border: Border.all(color: c.border.withValues(alpha: .7)),
        boxShadow: PShadow.raised(c),
      ),
      child: PdfNovaScrollCue(
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 2),
          children: [
            for (final (t, icon, label) in tabs)
              Semantics(
                selected: t == tool,
                button: true,
                label: label,
                excludeSemantics: true,
                onTap: () => t == null ? onImage() : onTool(t),
                child: Tooltip(
                  message: label,
                  child: InkWell(
                    key: ValueKey('tool-tab-${t?.name ?? 'image'}'),
                    borderRadius: BorderRadius.circular(PRadius.input),
                    onTap: () => t == null ? onImage() : onTool(t),
                    child: AnimatedContainer(
                      duration: PMotion.of(context, PMotion.fast),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: EdgeInsets.symmetric(horizontal: t == tool ? 12 : 14), // an icon alone: 48 dp wide
                      decoration: BoxDecoration(color: t == tool ? c.card : Colors.transparent, borderRadius: BorderRadius.circular(PRadius.input), boxShadow: t == tool ? PShadow.card(c) : null),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, size: 20, color: t == tool ? c.brand : c.textSecondary),
                          if (t == tool) ...[
                            const SizedBox(width: 6),
                            Text(
                              label,
                              style: PType.labelLg.copyWith(color: c.brand, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class EditorPageBar extends StatelessWidget {
  const EditorPageBar({super.key, required this.page, required this.count, required this.onPage});
  final int page;
  final int count;
  final ValueChanged<int> onPage;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    // At either end the arrow stays as a faint, disabled placeholder so the chip keeps its balance.
    Widget arrow(bool can, IconData icon, String tip, int to) => IconButton(
      tooltip: tip,
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      padding: EdgeInsets.zero,
      icon: Icon(icon, size: 22, color: can ? c.brandInk : c.textTertiary.withValues(alpha: .35)),
      onPressed: can ? () => onPage(to) : null,
    );
    // The chip is drawn 42 dp tall as before; its arrows are 48 dp targets that reach 3 dp past it (round 8 #69).
    return Center(
      child: Stack(
        key: const ValueKey('page-navigator'),
        children: [
          Positioned.fill(
            left: 5,
            right: 5,
            top: 3,
            bottom: 3,
            child: DecoratedBox(
              key: const ValueKey('page-navigator-chip'),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(PRadius.pill),
                border: Border.all(color: c.border),
                boxShadow: PShadow.raised(c),
              ),
            ),
          ),
          Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            arrow(page > 0, Icons.chevron_left_rounded, l.editPrevPage, page - 1),
            Semantics(
              label: l.commonPageOf(page + 1, count),
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  '${page + 1} / $count',
                  style: PType.labelLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()]),
                ),
              ),
            ),
            arrow(page < count - 1, Icons.chevron_right_rounded, l.editNextPage, page + 1),
          ],
          ),
        ],
      ),
    );
  }
}

/// The "More colours" sheet of every colour row: [palette] plus the other named colours of the app (ink, markup,
/// white), as the same small dots in 48 dp targets. The picked colour, or null when dismissed.
Future<int?> pickMoreColor(BuildContext context, int current, List<int> palette) {
  final l = context.l10n;
  return showPdfNovaSheet<int>(
    context,
    builder: (ctx) => PdfNovaSheetBody(
      icon: Icons.colorize_outlined,
      title: l.annCustomColor,
      child: Wrap(
        children: [
          for (final col in {...palette, ..._inkColors, ..._markupColors, ...editorPalette})
            Semantics(
              button: true,
              selected: col == current,
              label: annotateColorName(l, col),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.pop(ctx, col),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Color(col),
                      shape: BoxShape.circle,
                      border: Border.all(color: col == current ? ctx.pc.brand : ctx.pc.divider, width: col == current ? 2 : 1),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

/// Compact colour row (owner, round 8 #11, round 9 #13): small 20 dp dots, 36 dp apart, each inside a 36 × 44 dp tap
/// area that fills the gap (no dead space between targets), named for screen readers,
/// ending with "More colours" ([pickMoreColor]), which shows the colour in use when it is not one of the row's. When
/// the whole row fits, it is all in view; when not, the dots keep the room they had (as many in view as without the
/// entry) and "More colours" is the last item of the scrolling row.
/// [name]: the dots' own names where the shared ones don't fit (Whiteout's paper / scan grey).
Widget colorSwatches(BuildContext context, int selected, ValueChanged<int> onPick, {List<int> palette = editorPalette, double dot = 20, String Function(int color)? name}) {
  final c = context.pc;
  final pad = EdgeInsets.symmetric(horizontal: dot < 36 ? (36 - dot) / 2 : 0, vertical: dot < 44 ? (44 - dot) / 2 : 0);
  final cell = dot + pad.horizontal, height = dot + pad.vertical;
  final other = selected != 0 && !palette.contains(selected); // 0: "none" (no fill / no border), no dot is picked
  final dark = Theme.of(context).brightness == Brightness.dark;
  final dots = [
    for (final col in palette)
      Semantics(
        button: true,
        selected: col == selected,
        label: name?.call(col) ?? annotateColorName(context.l10n, col),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onPick(col),
          child: Padding(
            padding: pad,
            child: AnimatedContainer(
              duration: PMotion.of(context, PMotion.fast),
              width: dot,
              height: dot,
              decoration: BoxDecoration(
                color: Color(col),
                shape: BoxShape.circle,
                // A near-black dot on the dark theme keeps a visible edge (device QA round 8: the ink swatch vanished).
                border: Border.all(color: col == selected ? c.brand : (dark && Color(col).computeLuminance() < .1 ? c.textTertiary : c.divider), width: col == selected ? 2 : 1),
              ),
              child: col == selected ? Icon(Icons.check_rounded, size: dot * .6, color: Color(col).computeLuminance() > .4 ? Colors.black : Colors.white) : null,
            ),
          ),
        ),
      ),
  ];
  final more = Semantics(
    button: true,
    selected: other,
    label: context.l10n.annCustomColor,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => pickMoreColor(context, selected, palette).then((v) {
        if (v != null) onPick(v);
      }),
      child: Padding(
        padding: pad,
        child: Container(
          width: dot,
          height: dot,
          decoration: BoxDecoration(
            color: other ? Color(selected) : c.surfaceContainer,
            shape: BoxShape.circle,
            border: Border.all(color: other ? c.brand : c.divider, width: other ? 2 : 1),
          ),
          child: Icon(Icons.colorize_outlined, size: dot * .55, color: !other || Color(selected).computeLuminance() > .4 ? c.textPrimary : Colors.white),
        ),
      ),
    ),
  );
  return SizedBox(
    height: height,
    child: LayoutBuilder(
      builder: (context, box) => (palette.length + 1) * cell <= box.maxWidth
          ? Row(children: [...dots, more])
          : PdfNovaScrollCue(
              child: ListView(scrollDirection: Axis.horizontal, children: [...dots, more]),
            ),
    ),
  );
}

/// Whiteout cover colours: the shared [colorSwatches] row (owner, round 9 #13) with the covers' own names.
Widget coverSwatches(BuildContext context, int selected, ValueChanged<int> onPick) => colorSwatches(context, selected, onPick, palette: coverPalette, name: (col) => coverColorName(context.l10n, col));

/// White / Paper / Scan grey / Black for the cover palette, the hex code for any other colour.
String coverColorName(AppLocalizations l, int col) => switch (coverPalette.indexOf(col)) {
  0 => l.coverWhite,
  1 => l.coverPaper,
  2 => l.coverGray,
  3 => l.coverBlack,
  _ => annotateColorName(l, col),
};

String shapeLabel(AppLocalizations l, ShapeKind k) => switch (k) {
  ShapeKind.rect => l.annRect,
  ShapeKind.roundRect => l.shapeRoundRect,
  ShapeKind.ellipse => l.annCircle,
  ShapeKind.triangle => l.shapeTriangle,
  ShapeKind.line => l.annLine,
  ShapeKind.arrow => l.annArrow,
  ShapeKind.check => l.shapeCheck,
  ShapeKind.cross => l.shapeCross,
};

IconData shapeIcon(ShapeKind k) => switch (k) {
  ShapeKind.rect => Icons.crop_square_rounded,
  ShapeKind.roundRect => Icons.rounded_corner_rounded,
  ShapeKind.ellipse => Icons.circle_outlined,
  ShapeKind.triangle => Icons.change_history_rounded,
  ShapeKind.line => Icons.horizontal_rule_rounded,
  ShapeKind.arrow => Icons.arrow_right_alt_rounded,
  ShapeKind.check => Icons.check_rounded,
  ShapeKind.cross => Icons.close_rounded,
};

/// "No fill" (0) + the [colorSwatches] row, for closed shapes; Add Image's border ("No border") too. The "none" dot
/// is one of the row's small dots (owner, round 9 #13).
Widget fillSwatches(BuildContext context, int selected, ValueChanged<int> onPick, {List<int> palette = editorPalette, String? noneLabel}) {
  final c = context.pc;
  return Row(
    children: [
      Semantics(
        button: true,
        selected: selected == 0,
        label: noneLabel ?? context.l10n.editNoFill,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onPick(0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12), // a 20 dp dot in a 36 × 44 dp target
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: c.card,
                shape: BoxShape.circle,
                border: Border.all(color: selected == 0 ? c.brand : c.divider, width: selected == 0 ? 2 : 1),
              ),
              child: Icon(Icons.format_color_reset_outlined, size: 13, color: c.textSecondary),
            ),
          ),
        ),
      ),
      Expanded(child: colorSwatches(context, selected, onPick, palette: palette)),
    ],
  );
}

class _StylePanel extends StatelessWidget {
  const _StylePanel({required this.tool, required this.style, required this.onChange, this.onFont});
  final CanvasTool tool;
  final ToolStyle style;
  final ValueChanged<ToolStyle> onChange;
  final VoidCallback? onFont; // Add Text: opens the font library picker for the next text

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final shape = tool == CanvasTool.shape;
    final closed = shape && const {ShapeKind.rect, ShapeKind.roundRect, ShapeKind.ellipse, ShapeKind.triangle}.contains(style.shape);
    final stroke = shape || tool == CanvasTool.pen || tool == CanvasTool.highlighterPen;
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .34),
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: SingleChildScrollView(
        // Tight around the palettes (owner, round 9 #13 / #32): the page keeps the room.
        padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.xs, PSpace.md, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (shape)
              SizedBox(
                height: 48,
                child: PdfNovaScrollCue(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final k in ShapeKind.values)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: PdfNovaFilterChip(
                            label: shapeLabel(l, k),
                            icon: shapeIcon(k),
                            selected: style.shape == k,
                            onTap: () => onChange(style.copyWith(shape: k)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            if (shape) Text(l.editStroke, style: PType.labelMd.copyWith(color: c.textSecondary)),
            if (tool == CanvasTool.whiteout) ...[
              Text(l.editCoverColor, style: PType.labelMd.copyWith(color: c.textSecondary)),
              coverSwatches(context, style.cover, (v) => onChange(style.copyWith(cover: v))),
            ] else
              colorSwatches(context, style.color, (v) => onChange(style.copyWith(color: v))),
            if (closed) ...[Text(l.editFill, style: PType.labelMd.copyWith(color: c.textSecondary)), fillSwatches(context, style.fill, (v) => onChange(style.copyWith(fill: v)))],
            if (stroke) ...[
              Row(
                children: [
                  Text(l.annWidth, style: PType.labelMd),
                  Expanded(
                    child: Slider(
                      value: style.width.clamp(1, 24),
                      min: 1,
                      max: 24,
                      onChanged: (v) => onChange(style.copyWith(width: v)),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  for (final w in const [1.0, 3.0, 6.0, 12.0])
                    PdfNovaFilterChip(
                      label: '${w.round()} pt',
                      selected: style.width == w,
                      onTap: () => onChange(style.copyWith(width: w)),
                    ),
                ],
              ),
            ],
            if (shape)
              Row(
                children: [
                  Text(l.designOpacity, style: PType.labelMd),
                  Expanded(
                    child: Slider(
                      value: style.opacity,
                      min: .1,
                      max: 1,
                      onChanged: (v) => onChange(style.copyWith(opacity: v)),
                    ),
                  ),
                ],
              ),
            if (tool == CanvasTool.text)
              Row(
                children: [
                  if (onFont != null)
                    Flexible(
                      child: Semantics(
                        button: true,
                        label: l.editFont,
                        child: InkWell(
                          key: const Key('addTextToolFont'),
                          borderRadius: BorderRadius.circular(PRadius.pill),
                          onTap: onFont,
                          child: Container(
                            height: 36,
                            padding: const EdgeInsetsDirectional.only(start: 10, end: 2),
                            decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.pill)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.font_download_outlined, size: 16, color: c.brandInk),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    [
                                      style.fontFamily ?? 'Inter',
                                      if ((style.fontWeight ?? 400) != 400) fontWeightLabel(l, style.fontWeight!),
                                      if (style.fontItalic) l.editItalic,
                                    ].join(' · '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: PType.labelMd.copyWith(color: c.textPrimary),
                                  ),
                                ),
                                Icon(Icons.arrow_drop_down_rounded, color: c.textSecondary),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(width: PSpace.sm),
                  Text(l.designFontSize, style: PType.labelMd),
                  Expanded(
                    child: Slider(
                      value: style.fontSize,
                      min: 6,
                      max: 48,
                      divisions: 42,
                      label: '${style.fontSize.round()} pt',
                      onChanged: (v) => onChange(style.copyWith(fontSize: v)),
                    ),
                  ),
                ],
              ),
            if (tool == CanvasTool.stamp)
              SizedBox(
                height: 48,
                child: PdfNovaScrollCue(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final s in const ['APPROVED', 'REJECTED', 'DRAFT', 'CONFIDENTIAL', 'REVIEWED', 'PAID'])
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: PdfNovaFilterChip(
                            label: s,
                            selected: style.stampText == s,
                            onTap: () => onChange(style.copyWith(stampText: s)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            // Add Text's helper is the compact line over the page (#43).
            if (tool != CanvasTool.text) Text(_hint(l, tool), style: PType.labelMd.copyWith(color: c.textTertiary)),
            const SizedBox(height: PSpace.xs),
          ],
        ),
      ),
    );
  }

  static String _hint(AppLocalizations l, CanvasTool t) => switch (t) {
    CanvasTool.highlight || CanvasTool.underline || CanvasTool.strikeout => l.annHintMarkup,
    CanvasTool.pen || CanvasTool.highlighterPen => l.annHintDraw,
    CanvasTool.text || CanvasTool.note || CanvasTool.stamp => l.annHintTap,
    CanvasTool.whiteout => l.annHintWhiteout,
    _ => l.annHintShape,
  };
}

/// Style of the selected shape or ink. Each slider drag is one undo step.
class _ItemStylePanel extends StatelessWidget {
  const _ItemStylePanel({required this.item, required this.history, required this.onChanged, this.onSwap});
  final EditItem item;
  final EditHistory history;
  final VoidCallback onChanged;
  final VoidCallback? onSwap; // pictures: pick another image for the same place

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final it = item;
    void set(EditItem next) {
      history.replace(next);
      onChanged();
    }

    Widget slider(String label, double value, double min, double max, EditItem Function(double) f) => Row(
      children: [
        Text(label, style: PType.labelMd),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChangeStart: (_) => history.beginGesture(),
            onChanged: (v) {
              history.liveReplace(f(v));
              onChanged();
            },
            onChangeEnd: (_) {
              history.endGesture();
              onChanged();
            },
          ),
        ),
      ],
    );

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .3),
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.xs, PSpace.md, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (it is ShapeItem) ...[
              Text(l.editStroke, style: PType.labelMd.copyWith(color: c.textSecondary)),
              colorSwatches(context, it.color, (v) => set(it.copy(color: v))),
              if (it.isClosed) ...[Text(l.editFill, style: PType.labelMd.copyWith(color: c.textSecondary)), fillSwatches(context, it.fill, (v) => set(it.copy(fill: v)))],
              slider(l.annWidth, it.width, 1, 24, (v) => it.copy(width: v)),
              slider(l.designOpacity, it.opacity, .1, 1, (v) => it.copy(opacity: v)),
            ],
            if (it is InkItem) ...[colorSwatches(context, it.color, (v) => set(it.styled(color: v))), slider(l.annWidth, it.width, 1, 24, (v) => it.styled(width: v))],
            if (it is ImageItem) ...[
              slider(l.designOpacity, it.opacity, .1, 1, (v) => it.withOpacity(v)),
              Wrap(
                spacing: 8,
                children: [
                  if (onSwap != null) TextButton.icon(onPressed: onSwap, icon: const Icon(Icons.swap_horiz_rounded, size: 18), label: Text(l.editSwapImage)),
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(l.editImageAspectHint, style: PType.labelSm.copyWith(color: c.textTertiary)),
                  ),
                ],
              ),
            ],
            if (it is WhiteoutItem) ...[Text(l.editCoverColor, style: PType.labelMd.copyWith(color: c.textSecondary)), coverSwatches(context, it.color, (v) => set(it.recolored(v)))],
          ],
        ),
      ),
    );
  }
}

/// Contextual actions for the selected object (editor, annotate). Delete is the object's own corner (ObjectControls).
class SelectionActions extends StatelessWidget {
  const SelectionActions({super.key, this.onDuplicate, this.onForward, this.onBackward, this.onRotate, this.label});
  final VoidCallback? onDuplicate, onForward, onBackward, onRotate;

  /// Short text at the start of the bar (Edit PDF: how many objects are selected, or how to select more).
  final String? label;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: PSpace.sm, vertical: 4),
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.divider)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (label case final t?)
            Expanded(
              child: Text(
                t,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: PType.labelMd.copyWith(color: c.textSecondary),
              ),
            ),
          if (onRotate != null) PdfNovaIconButton(icon: Icons.rotate_90_degrees_cw_outlined, tooltip: l.organizeRotateRight, onPressed: onRotate),
          if (onDuplicate != null) PdfNovaIconButton(icon: Icons.copy_rounded, tooltip: l.organizeDuplicate, onPressed: onDuplicate),
          if (onForward != null) PdfNovaIconButton(icon: Icons.flip_to_front_rounded, tooltip: l.editBringForward, onPressed: onForward),
          if (onBackward != null) PdfNovaIconButton(icon: Icons.flip_to_back_rounded, tooltip: l.editSendBackward, onPressed: onBackward),
        ],
      ),
    );
  }
}
