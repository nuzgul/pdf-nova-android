// Add Text font picker (round 11, owner items 10, 12, 13, 16): searchable sheet over FontLibrary with sections
// DOCUMENT FONTS · RECENTLY USED · SANS SERIF · SERIF · MONOSPACE · ARABIC · DISPLAY / HANDWRITING · CUSTOM. Each row
// previews its own face (a few-glyph subset, loaded when the row is built — never at app start); the weight row lists
// the family's REAL faces only, Italic only when an italic face exists; a family that is not in the APK downloads its
// face on first use (cloud → progress → ready). Every change is applied live through [onChanged].
import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/design_system/design_system.dart';
import '../../core/fonts/font_library.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';

/// What Add Text writes with: a library family and one of its real faces.
typedef FontChoice = ({String family, int weight, bool italic});

/// Preview sample (the preview subsets only hold these glyphs, so it is not translated).
const fontSampleLatin = 'The quick brown fox';
const fontSampleArabic = 'نص تجريبي';

String fontWeightLabel(AppLocalizations l, int w) => switch (w) {
  300 => l.editFontLight,
  400 => l.editFontRegular,
  500 => l.fontLibMedium,
  600 => l.fontLibSemiBold,
  700 => l.editBold,
  800 => l.fontLibExtraBold,
  _ => '$w',
};

/// Opens the picker; [onChanged] gets each choice once its face is loaded and registered for the preview.
Future<void> showFontPicker(BuildContext context, {required FontChoice? current, required ValueChanged<FontChoice> onChanged}) => showPdfNovaSheet<void>(
  context,
  builder: (ctx) => SizedBox(
    height: MediaQuery.sizeOf(ctx).height * .72,
    child: FontPicker(current: current, onChanged: onChanged),
  ),
);

class FontPicker extends StatefulWidget {
  const FontPicker({super.key, required this.current, required this.onChanged, this.library});
  final FontChoice? current;
  final ValueChanged<FontChoice> onChanged;
  final FontLibrary? library;

  @override
  State<FontPicker> createState() => _FontPickerState();
}

class _FontPickerState extends State<FontPicker> {
  late final FontLibrary _lib = widget.library ?? FontLibrary.instance;
  late final Future<void> _ready = _lib.load();
  late FontChoice? _choice = widget.current;
  String _query = '';
  final _progress = <String, double>{}; // family → download progress while its face is fetched
  int _requests = 0;

  FontFamilyInfo? get _family => _choice == null ? null : _lib.family(_choice!.family);

  /// Loads (downloads) and registers [fam]'s real face nearest to [weight] / [italic], then applies it.
  Future<void> _select(FontFamilyInfo fam, {int? weight, bool? italic}) async {
    final l = context.l10n;
    final face = fam.face(weight: weight ?? _choice?.weight ?? 400, italic: (italic ?? _choice?.italic ?? false) && fam.hasItalic);
    if (_progress.containsKey(fam.name)) return;
    final mine = ++_requests; // a slower download of an earlier choice must not replace a later one (audit 2026-11-21)
    setState(() => _progress[fam.name] = _lib.isAvailable(face) ? 1 : 0);
    try {
      await _lib.loadFace(face, onProgress: (p) => mounted ? setState(() => _progress[fam.name] = p) : null);
      await _lib.flutterFamily(face);
      final choice = (family: fam.name, weight: face.weight, italic: face.italic);
      unawaited(_lib.markUsed(fam.name));
      if (!mounted || mine != _requests) return;
      setState(() => _choice = choice);
      widget.onChanged(choice);
    } on FontLoadException catch (e) {
      if (mounted) showPdfNovaSnack(context, e.error == FontLoadError.offline ? l.fontLibOffline(fam.name) : l.fontLibIntegrity(fam.name));
    } catch (_) {
      if (mounted) showPdfNovaSnack(context, l.fontLibIntegrity(fam.name));
    } finally {
      if (mounted) setState(() => _progress.remove(fam.name));
    }
  }

  Future<void> _import() async {
    final l = context.l10n;
    // Any file: Android has no reliable MIME type for fonts; the content is validated instead of the extension.
    final picked = await FilePicker.pickFiles(type: FileType.any);
    if (picked.isEmpty || !mounted) return;
    final f = picked.first;
    try {
      final size = f.lengthSync() ?? await f.length() ?? 0;
      if (size > maxFontFileBytes) throw const FontImportException(FontImportError.tooLarge);
      final fam = await _lib.importFont(await f.readAsBytes());
      if (!mounted) return;
      showPdfNovaSnack(context, l.fontLibImported(fam.name));
      await _select(fam);
    } on FontImportException catch (e) {
      if (mounted) {
        showPdfNovaSnack(context, switch (e.error) {
          FontImportError.tooLarge => l.fontLibImportTooLarge,
          FontImportError.collection => l.fontLibImportCollection,
          FontImportError.restrictedLicence => l.fontLibImportRestricted,
          _ => l.fontLibImportInvalid,
        });
      }
    } catch (_) {
      if (mounted) showPdfNovaSnack(context, l.fontLibImportInvalid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        final fam = _family;
        final rows = _rows(l);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, PSpace.sm),
              child: PdfNovaSearchField(hint: l.fontLibSearch, onChanged: (v) => setState(() => _query = v)),
            ),
            if (fam != null) _styleRow(l, c, fam),
            Expanded(
              child: rows.isEmpty
                  ? Center(
                      child: Text(l.fontLibNoResults, style: PType.bodyMd.copyWith(color: c.textTertiary)),
                    )
                  : ListView.builder(padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, PSpace.lg), itemCount: rows.length, itemBuilder: (_, i) => rows[i]),
            ),
          ],
        );
      },
    );
  }

  /// Weight chips (the family's real faces for the current slant) and Italic (only with an italic face).
  Widget _styleRow(AppLocalizations l, PdfNovaColors c, FontFamilyInfo fam) {
    final italic = _choice!.italic;
    final weights = fam.weights(italic: italic);
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: PSpace.margin),
        children: [
          for (final w in weights)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6, bottom: 6),
              child: PdfNovaFilterChip(
                label: fontWeightLabel(l, w),
                selected: _choice!.weight == w,
                onTap: () => _select(fam, weight: w),
              ),
            ),
          if (fam.hasItalic)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6, bottom: 6),
              child: PdfNovaFilterChip(
                label: l.editItalic,
                icon: Icons.format_italic_rounded,
                selected: italic,
                onTap: () => _select(fam, italic: !italic),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _rows(AppLocalizations l) {
    final sections = <(String, List<FontFamilyInfo>, Widget?)>[
      (l.fontLibDocument, _lib.documentFonts, null),
      (l.fontLibRecent, _lib.recent, null),
      (l.fontLibSans, _lib.search('', category: FontCategory.sans), null),
      (l.fontLibSerif, _lib.search('', category: FontCategory.serif), null),
      (l.fontLibMono, _lib.search('', category: FontCategory.mono), null),
      (l.fontLibArabic, _lib.search('', category: FontCategory.arabic), null),
      (l.fontLibDisplay, [..._lib.search('', category: FontCategory.display), ..._lib.search('', category: FontCategory.handwriting)], null),
      (l.fontLibCustom, _lib.customFamilies, TextButton.icon(onPressed: _import, icon: const Icon(Icons.upload_file_rounded, size: 18), label: Text(l.fontLibImport))),
    ];
    final hits = _query.trim().isEmpty ? null : _lib.search(_query).toSet();
    return [
      for (final (title, fams, action) in sections)
        if ([
              for (final f in fams)
                if (hits == null || hits.contains(f)) f,
            ]
            case final shown when shown.isNotEmpty || (action != null && hits == null)) ...[
          PdfNovaCapsLabel(title, trailing: action),
          for (final f in shown) _FontRow(family: f, library: _lib, selected: _choice?.family == f.name, progress: _progress[f.name], onTap: () => _select(f)),
        ],
    ];
  }
}

class _FontRow extends StatelessWidget {
  const _FontRow({required this.family, required this.library, required this.selected, required this.progress, required this.onTap});
  final FontFamilyInfo family;
  final FontLibrary library;
  final bool selected;
  final double? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final sample = family.arabic ? fontSampleArabic : fontSampleLatin;
    final note = family.compatible.isNotEmpty
        ? l.fontLibCompatible(family.compatible.join(' / '))
        : family.similar.isNotEmpty
        ? l.fontLibSimilar(family.similar.join(' / '))
        : null;
    final ready = family.faces.any(library.isAvailable);
    return Semantics(
      button: true,
      selected: selected,
      label: [family.name, ?note, if (!ready) l.fontLibDownload].join(', '),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(PRadius.sm),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      family.name,
                      style: PType.labelMd.copyWith(color: selected ? c.brand : c.textSecondary, fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
                    ),
                    // The row's own face; a quiet placeholder in the UI font until the preview subset is loaded.
                    FutureBuilder<String?>(
                      future: library.previewFamily(family),
                      builder: (_, s) => Text(
                        sample,
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        textDirection: family.arabic ? TextDirection.rtl : TextDirection.ltr,
                        style: s.data == null ? PType.bodyLg.copyWith(color: c.disabled, fontSize: 19) : TextStyle(fontFamily: s.data, fontSize: 21, height: 1.3, color: c.textPrimary),
                      ),
                    ),
                    if (note != null) Text(note, style: PType.labelSm.copyWith(color: c.textTertiary)),
                  ],
                ),
              ),
              const SizedBox(width: PSpace.sm),
              SizedBox.square(
                dimension: 24,
                child: progress != null
                    ? CircularProgressIndicator(strokeWidth: 2.4, value: progress == 0 ? null : progress)
                    : selected
                    ? Icon(Icons.check_rounded, color: c.brand)
                    : ready
                    ? null
                    : Icon(Icons.cloud_download_outlined, size: 20, color: c.textTertiary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
