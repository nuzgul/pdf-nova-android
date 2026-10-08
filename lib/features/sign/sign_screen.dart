import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../image_to_pdf/image_to_pdf_screen.dart';
import '../page_organizer/page_grid.dart';
import '../pdf_editor/edit_items.dart';
import '../pdf_editor/editor_workspace.dart';
import '../pdf_editor/page_edit_canvas.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import 'sign_layout.dart';
import 'signature_capture.dart';

enum _SignTab { vault, draw, type, image }

/// Signatures are shown on paper. The ink colours are the signature's own colours on the page (near-black first), so
/// in dark theme what holds ink (the pad, the typed previews, the saved signatures) is drawn in the light theme: the
/// drawn ink had vanished on the dark pad (device QA round 8). Light theme: nothing changes.
class _OnPaper extends ConsumerWidget {
  const _OnPaper({required this.builder});
  final WidgetBuilder builder;
  static final _themes = <PdfNovaAccent, ThemeData>{};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (Theme.of(context).brightness == Brightness.light) return builder(context);
    final accent = ref.watch(settingsProvider.select((s) => s.accent));
    return Theme(data: _themes.putIfAbsent(accent, () => buildPdfNovaTheme(Brightness.light, accent: accent)), child: Builder(builder: builder));
  }
}

/// Stitch "Sign PDF". Image-based e-signature (drawn, typed or imported) placed on the page;
/// NOT a certificate-based digital signature, and the UI says so.
class SignScreen extends ConsumerStatefulWidget {
  const SignScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<SignScreen> createState() => _SignScreenState();
}

class _SignScreenState extends ConsumerState<SignScreen> {
  final _history = EditHistory();
  final _pad = SignaturePadController();
  final _typed = TextEditingController();
  _SignTab _tab = _SignTab.vault;
  int _page = 0;
  String? _selected;
  bool _initials = false;
  late bool _keep = ref.read(settingsProvider).signatureAutoSave; // Auto-save to vault: off unless the user opts in
  bool _cleanBackground = true; // Import image: make white paper transparent
  bool _dateStamp = false;
  int _ink = 0xFF171B26;
  int _typedFont = 0;
  bool _placing = false; // a signature is on the page: preview large, panel slim

  static const _inks = [0xFF171B26, 0xFF1D3FBB, 0xFF3525CD];
  static const _typedStyles = [
    TextStyle(fontFamily: 'serif', fontStyle: FontStyle.italic, fontSize: 44),
    TextStyle(fontFamily: 'Inter', fontStyle: FontStyle.italic, fontWeight: FontWeight.w600, fontSize: 40),
    TextStyle(fontFamily: 'cursive', fontSize: 44),
  ];

  @override
  void dispose() {
    _pad.dispose();
    _typed.dispose();
    super.dispose();
  }

  /// Places a signature image centred on the current page, sized for signature / initials.
  Future<void> _place(String path, {required bool initials, required Size pageSize}) async {
    final image = await decodeImageFromList(await File(path).readAsBytes());
    final ratio = image.width / image.height;
    image.dispose();
    final w = (initials ? 70.0 : 160.0).clamp(20.0, pageSize.width * .8);
    final h = w / ratio;
    final box = Rect.fromCenter(center: Offset(pageSize.width / 2, pageSize.height * .7), width: w, height: h);
    final item = ImageItem(page: _page, box: box, path: path, isSignature: true);
    setState(() {
      _history.add(item);
      if (_dateStamp) {
        final date = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.now());
        _history.add(TextItem(page: _page, box: Rect.fromLTWH(box.left, box.bottom + 4, 140, 14), text: date, size: 10, color: 0xFF4B5563));
      }
      _selected = item.id;
      _placing = true;
    });
  }

  bool get _hasSignature => _history.items.any((i) => i is ImageItem && i.isSignature);

  /// After a delete or undo: with no signature left, go back to the signing layout.
  void _afterRemove() {
    if (!_hasSignature) _placing = false;
  }

  Future<void> _useDrawn(Size pageSize) async {
    final png = await strokesToPng(_pad.strokes, Color(_ink), 3);
    if (png == null || !mounted) return;
    final path = await storeSignature(ref, png, keep: _keep, kind: _initials ? 'initials' : 'signature');
    _pad.clear();
    await _place(path, initials: _initials, pageSize: pageSize);
  }

  Future<void> _useTyped(Size pageSize) async {
    final text = _typed.text.trim();
    if (text.isEmpty) return;
    final png = await typedToPng(text, _typedStyles[_typedFont].copyWith(color: Color(_ink)));
    if (!mounted) return;
    final path = await storeSignature(ref, png, keep: _keep, kind: _initials ? 'initials' : 'signature');
    await _place(path, initials: _initials, pageSize: pageSize);
  }

  Future<void> _import(Size pageSize) async {
    final paths = await pickImagesToWork(context, ref);
    if (paths.isEmpty || !mounted) return;
    final png = await prepareSignatureImage(paths.first, removeBackground: _cleanBackground);
    ref.read(documentRepositoryProvider).discardTemp(paths).ignore();
    if (!mounted) return;
    final path = await storeSignature(ref, png, keep: _keep, kind: _initials ? 'initials' : 'signature');
    await _place(path, initials: _initials, pageSize: pageSize);
  }

  void _addField(String kind, Size pageSize) async {
    final l = context.l10n;
    final c = Offset(pageSize.width / 2, pageSize.height / 2);
    EditItem? item;
    switch (kind) {
      case 'date':
        final date = DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.now());
        item = TextItem(
          page: _page,
          box: Rect.fromCenter(center: c, width: 110, height: 18),
          text: date,
          size: 12,
          color: _ink,
        );
      case 'text':
        final ctrl = TextEditingController();
        final t = await showPdfNovaSheet<String>(
          context,
          builder: (ctx) => PdfNovaSheetBody(
            icon: Icons.text_fields_rounded,
            title: l.editAddTextTitle,
            child: TextField(
              controller: ctrl,
              autofocus: true,
              decoration: InputDecoration(hintText: l.editTextHint),
            ),
            primary: PdfNovaPrimaryButton(label: l.commonDone, onPressed: () => Navigator.pop(ctx, ctrl.text)),
          ),
        );
        if (t == null || t.trim().isEmpty) return;
        item = TextItem(
          page: _page,
          box: Rect.fromCenter(center: c, width: (t.length * 7.0 + 8).clamp(30, pageSize.width * .8), height: 18),
          text: t,
          size: 12,
          color: _ink,
        );
      case 'check':
        item = InkItem(
          page: _page,
          strokes: [
            [c + const Offset(-7, 0), c + const Offset(-2, 6), c + const Offset(8, -7)],
          ],
          color: _ink,
          width: 2.4,
        );
    }
    if (item == null || !mounted) return;
    setState(() {
      _history.add(item!);
      _selected = item.id;
    });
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
          final pg = pdf.pages[_page];
          final pageSize = Size(pg.width, pg.height);
          return ToolScaffold(
            focusable: true,
            toolId: 'sign',
            title: l.toolSign,
            subtitle: Text(
              '${doc.displayName} • ${l.commonPageOf(_page + 1, pdf.pages.length)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.bodySm.copyWith(color: c.textSecondary),
            ),
            unsavedChanges: _history.items.isNotEmpty,
            actions: [
              PdfNovaIconButton(
                icon: Icons.undo_rounded,
                tooltip: l.commonUndo,
                onPressed: _history.canUndo
                    ? () => setState(() {
                        _history.undo();
                        _afterRemove();
                      })
                    : null,
              ),
            ],
            actionLabel: l.signApply,
            actionIcon: Icons.check_circle_outline_rounded,
            canRun: _hasSignature,
            hideActionUntilReady: true, // Apply & save appears once a signature is on the page (owner, round 8 #4)
            // One small centred line; the full explanation is in the tooltip (#46).
            bottomExtra: Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Tooltip(
                message: l.signNotDigital,
                triggerMode: TooltipTriggerMode.tap,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(l.signNotDigitalShort, maxLines: 1, overflow: TextOverflow.ellipsis, style: PType.labelSm.copyWith(color: c.textTertiary)),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.info_outline_rounded, size: 13, color: c.textTertiary),
                  ],
                ),
              ),
            ),
            run: (progress) async {
              progress.indeterminate(l.processingSaving);
              final bytes = await applyEdits(doc.path, _history.items, password: password);
              return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} signed.pdf', sourceType: SourceType.signed, bytes: bytes)]);
            },
            body: SignLayout(
              placing: _placing,
              preview: Padding(
                padding: const EdgeInsets.fromLTRB(PSpace.xs, PSpace.xs, PSpace.xs, 0), // the page as wide as it gets (#44)
                child: Center(
                  child: PageEditCanvas(
                    doc: pdf,
                    pageIndex: _page,
                    history: _history,
                    onChanged: () => setState(_afterRemove), // the X corner may remove the last signature
                    tool: CanvasTool.select,
                    style: const ToolStyle(),
                    selectedId: _selected,
                    onSelect: (id) => setState(() => _selected = id),
                  ),
                ),
              ),
              pageBar: EditorPageBar(
                page: _page,
                count: pdf.pages.length,
                onPage: (v) => setState(() {
                  _page = v;
                  _selected = null;
                }),
              ),
              full: _full(context, pageSize),
              compact: _compact(context, pageSize),
            ),
          );
        },
      ),
    );
  }

  /// Signing panel: the vault of saved signatures, a drawing pad, a typed signature or an imported image. Only the
  /// chosen tab's content takes room: the pad exists while Draw is open, and the panel grows to make space for it.
  /// Kept short so the page stays large (owner, round 8 #44): no grabber, a shorter pad, and one bottom row with the
  /// Initials / Save to Vault / Add Date toggles beside the tab's action.
  Widget _full(BuildContext context, Size pageSize) {
    final l = context.l10n;
    final c = context.pc;
    final dark = Theme.of(context).brightness == Brightness.dark; // ink swatches: the near-black one needs an outline
    final saved = ref.watch(savedSignaturesProvider).value ?? const <SavedSignature>[];
    final defaultId = ref.watch(settingsProvider.select((s) => s.defaultSignatureId));
    final padHeight = (MediaQuery.sizeOf(context).height * .18).clamp(100.0, 170.0);
    Widget option(String title, String subtitle, bool value, ValueChanged<bool> onChanged) => InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(PRadius.input),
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
                    style: PType.labelLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                  ),
                  Text(subtitle, style: PType.labelMd.copyWith(color: c.textTertiary)),
                ],
              ),
            ),
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            ),
          ],
        ),
      ),
    );
    // While a signature is being made: compact toggles instead of standing options (#47), text only so the three
    // usually share one line (a long translation wraps); each tab's action sits at the end of its own first row.
    final toggles = Padding(
      padding: const EdgeInsets.only(top: PSpace.xs),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          PdfNovaFilterChip(label: l.signKindInitials, selected: _initials, onTap: () => setState(() => _initials = !_initials)),
          PdfNovaFilterChip(
            key: const Key('sign-save-vault'),
            label: l.signSaveToVault,
            selected: _keep,
            onTap: () {
              setState(() => _keep = !_keep);
              ref.read(settingsProvider.notifier).update((s) => s.copyWith(signatureAutoSave: _keep));
            },
          ),
          PdfNovaFilterChip(key: const Key('sign-add-date'), label: l.signAddDate, selected: _dateStamp, onTap: () => setState(() => _dateStamp = !_dateStamp)),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, PSpace.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PdfNovaSegmented<_SignTab>(
            value: _tab,
            onChanged: (t) => setState(() => _tab = t),
            segments: [
              (value: _SignTab.vault, label: l.signVault, icon: Icons.lock_outline_rounded),
              (value: _SignTab.draw, label: l.signDrawTab, icon: Icons.gesture_rounded),
              (value: _SignTab.type, label: l.signType, icon: Icons.keyboard_outlined),
              (value: _SignTab.image, label: l.signImageTab, icon: Icons.image_outlined),
            ],
          ),
          const SizedBox(height: PSpace.sm),
          switch (_tab) {
            _SignTab.vault => _vault(context, saved, defaultId, pageSize),
            _SignTab.draw => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _OnPaper(
                  builder: (context) {
                    final c = context.pc;
                    return Container(
                      key: const Key('sign-pad'),
                      height: padHeight,
                      decoration: BoxDecoration(
                        color: c.container,
                        borderRadius: BorderRadius.circular(PRadius.card),
                        border: Border.all(color: c.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          Positioned(left: 20, right: 20, bottom: 36, child: Divider(color: c.textTertiary.withValues(alpha: .5))),
                          Positioned(left: 22, bottom: 40, child: Icon(Icons.close_rounded, size: 16, color: c.textTertiary)),
                          Positioned.fill(
                            child: SignaturePad(controller: _pad, color: Color(_ink), width: 3, semanticLabel: l.signPadLabel),
                          ),
                          // Undo / Clear in the pad's corner: no row of their own (#44).
                          PositionedDirectional(
                            top: 0,
                            end: 0,
                            child: ListenableBuilder(
                              listenable: _pad.empty,
                              builder: (_, _) => Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  PdfNovaIconButton(icon: Icons.undo_rounded, tooltip: l.commonUndo, onPressed: _pad.isEmpty ? null : _pad.undo),
                                  PdfNovaIconButton(icon: Icons.delete_sweep_outlined, tooltip: l.signClear, onPressed: _pad.isEmpty ? null : _pad.clear),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: PSpace.xs),
                Row(
                  children: [
                    for (final ink in _inks)
                      Semantics(
                        selected: ink == _ink,
                        button: true,
                        label: l.signInkColor,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => setState(() => _ink = ink),
                          child: SizedBox.square(
                            dimension: 40,
                            child: Center(
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: Color(ink),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: ink == _ink ? c.brand : (dark ? c.textTertiary : Colors.transparent), width: ink == _ink || !dark ? 3 : 1.5),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    // A long translation shrinks instead of pushing the button off a narrow phone.
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: ListenableBuilder(
                            listenable: _pad.empty,
                            builder: (_, _) => FilledButton(onPressed: _pad.isEmpty ? null : () => _useDrawn(pageSize), child: Text(l.signUse)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                toggles,
              ],
            ),
            _SignTab.type => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _typed,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(hintText: l.signTypeHint),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: PSpace.sm),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: PdfNovaHScroll(
                        children: [
                          for (final (i, st) in _typedStyles.indexed)
                            _OnPaper(
                              builder: (_) => PdfNovaCard(
                                selected: i == _typedFont,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                onTap: () => setState(() => _typedFont = i),
                                child: Text(_typed.text.isEmpty ? l.signKindSignature : _typed.text, maxLines: 1, style: st.copyWith(fontSize: 24, color: Color(_ink))),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 2,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: FilledButton(onPressed: _typed.text.trim().isEmpty ? null : () => _useTyped(pageSize), child: Text(l.signUse)),
                      ),
                    ),
                  ],
                ),
                toggles,
              ],
            ),
            _SignTab.image => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.signImageBody, style: PType.bodySm.copyWith(color: c.textSecondary)),
                option(l.signRemoveBackground, l.signRemoveBackgroundBody, _cleanBackground, (v) => setState(() => _cleanBackground = v)),
                toggles,
                const SizedBox(height: PSpace.xs),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: FilledButton.icon(onPressed: () => _import(pageSize), icon: const Icon(Icons.photo_library_outlined), label: Text(l.signChooseImage)),
                ),
              ],
            ),
          },
        ],
      ),
    );
  }

  /// Placing panel: the signature is on the page; add another one or a field.
  Widget _compact(BuildContext context, Size pageSize) {
    final l = context.l10n;
    final c = context.pc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(PSpace.md, 10, PSpace.md, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PdfNovaHScroll(
            children: [
              FilledButton.tonalIcon(onPressed: () => setState(() => _placing = false), icon: const Icon(Icons.draw_outlined), label: Text(l.signAddSignature)),
              PdfNovaFilterChip(label: l.signFieldDate, icon: Icons.today_outlined, selected: false, onTap: () => _addField('date', pageSize)),
              PdfNovaFilterChip(label: l.signFieldText, icon: Icons.text_fields_rounded, selected: false, onTap: () => _addField('text', pageSize)),
              PdfNovaFilterChip(label: l.signFieldCheck, icon: Icons.check_rounded, selected: false, onTap: () => _addField('check', pageSize)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l.signPlacingHint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: PType.labelSm.copyWith(color: c.textTertiary),
          ),
        ],
      ),
    );
  }

  /// Saved signatures vault: the default one first (marked), then the others, then "Add new".
  Widget _vault(BuildContext context, List<SavedSignature> saved, String? defaultId, Size pageSize) {
    final l = context.l10n;
    final c = context.pc;
    final ordered = [...saved.where((s) => s.id == defaultId), ...saved.where((s) => s.id != defaultId)];
    // 108 dp cards at 100 % text, taller with larger text so "Add new" keeps its two lines (round 8 #70).
    final cardHeight = 92 + MediaQuery.textScalerOf(context).scale(16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The tag moves under the title when both don't fit (small phone, large text; round 8 #70).
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline_rounded, size: 16, color: c.brand),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(l.signVaultTitle, style: PType.titleMd.copyWith(color: c.textPrimary)),
                ),
              ],
            ),
            PdfNovaTag(l.signVaultPrivate, icon: Icons.phonelink_lock_outlined, tone: TagTone.success),
          ],
        ),
        const SizedBox(height: PSpace.sm),
        PdfNovaHScroll(
          spacing: 10,
          children: [
            for (final s in ordered)
              SizedBox(
                width: 132,
                height: cardHeight,
                child: PdfNovaCard(
                  padding: const EdgeInsets.fromLTRB(10, 6, 2, 8),
                  selected: s.id == defaultId,
                  semanticLabel: '${s.kind == 'initials' ? l.signKindInitials : l.signKindSignature}${s.id == defaultId ? ', ${l.signDefault}' : ''}',
                  onTap: () => _place(s.path, initials: s.kind == 'initials', pageSize: pageSize),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              s.id == defaultId ? l.signDefault : (s.kind == 'initials' ? l.signKindInitials : l.signKindSignature),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.labelSm.copyWith(color: s.id == defaultId ? c.brand : c.textSecondary),
                            ),
                          ),
                          SizedBox.square(
                            dimension: 28,
                            child: PopupMenuButton<String>(
                              padding: EdgeInsets.zero,
                              iconSize: 18,
                              tooltip: l.viewerMore,
                              icon: Icon(Icons.more_vert_rounded, color: c.textTertiary),
                              onSelected: (v) async {
                                if (v == 'default') {
                                  ref.read(settingsProvider.notifier).update((st) => st.copyWith(defaultSignatureId: () => s.id));
                                } else {
                                  final ok = await showPdfNovaConfirm(context, title: l.signDeleteSaved, message: l.signDeleteSavedBody, confirmLabel: l.commonDelete, destructive: true);
                                  if (ok) {
                                    await deleteSavedSignature(ref, s);
                                    if (s.id == defaultId) ref.read(settingsProvider.notifier).update((st) => st.copyWith(defaultSignatureId: () => null));
                                  }
                                }
                              },
                              itemBuilder: (_) => [if (s.id != defaultId) PopupMenuItem(value: 'default', child: Text(l.signSetDefault)), PopupMenuItem(value: 'delete', child: Text(l.commonDelete))],
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _OnPaper(
                            builder: (context) => DecoratedBox(
                              decoration: BoxDecoration(color: context.pc.card, borderRadius: BorderRadius.circular(PRadius.sm)),
                              child: Center(
                                child: Image.file(
                                  File(s.path),
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => Icon(Icons.broken_image_outlined, color: c.textTertiary),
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
            SizedBox(
              width: 132,
              height: cardHeight,
              child: PdfNovaCard(
                onTap: () => setState(() => _tab = _SignTab.draw),
                color: c.container,
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PdfNovaIconTile(icon: Icons.add_rounded, size: 34, color: c.brand),
                    const SizedBox(height: 6),
                    PdfNovaFitText(l.signAddNew, style: PType.labelLg.copyWith(fontWeight: FontWeight.w600)),
                    PdfNovaFitText(l.signAddNewBody, style: PType.labelSm.copyWith(color: c.textTertiary)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
