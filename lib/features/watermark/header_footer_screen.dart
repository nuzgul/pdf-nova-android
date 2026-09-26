import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/header_footer.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/sf_ops.dart' show Fonts;
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../image_to_pdf/image_to_pdf_screen.dart' show pickImagesToWork;
import '../page_organizer/page_grid.dart';
import '../pdf_editor/editor_workspace.dart' show EditorPageBar;
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';

const _palette = [0xFF171B26, 0xFF6B7280, 0xFF4F46E5, 0xFFDC2626, 0xFF059669];

String hfContentLabel(AppLocalizations l, HfContent c) => switch (c) {
  HfContent.blank => l.hfBlank,
  HfContent.text => l.hfText,
  HfContent.pageNumber => l.hfPageNumber,
  HfContent.pageOfTotal => l.hfPageOfTotalLabel,
  HfContent.totalPages => l.hfTotalPages,
  HfContent.date => l.hfDate,
  HfContent.fileName => l.hfFileName,
  HfContent.image => l.hfImage,
};

/// Header & Footer: left, centre and right zones for the header and the footer, each holding text, a page number,
/// "Page X of Y", the total, the date, the file name or a logo. The preview updates with every change.
/// A header/footer font's name in the picker ("Default", "Arial-compatible", "Times"…).
String hfFontName(AppLocalizations l, HfFont f) => switch (f) {
  HfFont.sans => l.hfFontDefault,
  HfFont.arial => l.hfFontCompatible('Arial'),
  HfFont.helvetica => l.hfFontCompatible('Helvetica'),
  HfFont.serif => 'Times',
  HfFont.georgia => l.hfFontCompatible('Georgia'),
  HfFont.mono => 'Courier',
  HfFont.roboto => 'Roboto',
  HfFont.openSans => 'Open Sans',
  HfFont.lato => 'Lato',
  HfFont.montserrat => 'Montserrat',
};

class HeaderFooterScreen extends ConsumerStatefulWidget {
  const HeaderFooterScreen({super.key, required this.docId});
  final String docId;
  @override
  ConsumerState<HeaderFooterScreen> createState() => _HeaderFooterScreenState();
}

class _HeaderFooterScreenState extends ConsumerState<HeaderFooterScreen> {
  late HeaderFooterSpec _spec = const HeaderFooterSpec(
    footer: [
      HfZone(content: HfContent.fileName),
      HfZone(content: HfContent.pageOfTotal),
      HfZone(content: HfContent.date),
    ],
  );
  bool _header = false; // editing the footer first: that's where most people start
  bool _focus = false; // preview zoomed on the band being edited (top for the header, bottom for the footer)
  int _zone = 1;
  int _previewPage = 0;
  bool _allPages = true;
  final _range = TextEditingController();
  final _text = TextEditingController();
  final _textFocus = FocusNode();
  final _textKey = GlobalKey();

  @override
  void dispose() {
    _range.dispose();
    _text.dispose();
    _textFocus.dispose();
    super.dispose();
  }

  /// After "Text" is chosen: bring its field into view and put the cursor in it (the keyboard opens).
  void _editText() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final field = _textKey.currentContext;
      if (field == null || !mounted) return;
      final still = MediaQuery.disableAnimationsOf(context);
      Scrollable.ensureVisible(field, alignment: .25, duration: still ? Duration.zero : const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
      _textFocus.requestFocus();
    });
  }

  List<HfZone> get _zones => _header ? _spec.header : _spec.footer;
  HfZone get _current => _zones[_zone];

  void _setZone(HfZone z) {
    final zones = [..._zones]..[_zone] = z;
    setState(() {
      _spec = _header ? _spec.copyWith(header: zones) : _spec.copyWith(footer: zones);
      _focus = true;
    });
  }

  void _select({bool? header, int? zone}) {
    setState(() {
      _header = header ?? _header;
      _zone = zone ?? _zone;
      _text.text = _current.text;
      _focus = true;
    });
  }

  Future<void> _pickImage() async {
    final paths = await pickImagesToWork(context, ref);
    if (paths.isEmpty || !mounted) return;
    var bytes = await File(paths.first).readAsBytes();
    final ext = p.extension(paths.first).toLowerCase();
    if (ext != '.png' && ext != '.jpg' && ext != '.jpeg') {
      final decoded = img.decodeImage(bytes); // WEBP → PNG (PDF pictures are JPEG or PNG)
      if (decoded == null) return;
      bytes = img.encodePng(decoded);
    }
    ref.read(documentRepositoryProvider).discardTemp(paths).ignore();
    _setZone(_current.copyWith(content: HfContent.image, image: () => bytes));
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
          Set<int>? pages;
          String? rangeError;
          if (!_allPages) {
            try {
              pages = parsePageSelection(_range.text, count).toSet();
            } on FormatException {
              rangeError = l.rangeSyntax;
            }
          }
          final spec = _spec.copyWith(
            pages: () => pages,
            fileName: doc.displayName,
            dateText: DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.now()),
            pageOfTotal: l.hfPageOfTotal('{page}', '{total}'),
          );
          final preview = _previewPage.clamp(0, count - 1);
          return ToolScaffold(
            toolId: 'header_footer',
            title: l.toolHeaderFooter,
            subtitle: Text(
              doc.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: PType.bodySm.copyWith(color: c.textSecondary),
            ),
            actionLabel: l.designApply,
            actionIcon: Icons.check_rounded,
            canRun: !spec.isEmpty && (_allPages || pages != null),
            unsavedChanges: true,
            run: (progress) async {
              progress.indeterminate(null);
              final files = await loadHfFonts(spec);
              final bytes = await applyHeaderFooter(await File(doc.path).readAsBytes(), await Fonts.load(), spec, password: password, font: files.font, fallback: files.fallback);
              return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} header footer.pdf', sourceType: SourceType.edited, bytes: bytes)]);
            },
            body: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.sm, PSpace.md, 0),
                  child: SizedBox(
                    height: (MediaQuery.sizeOf(context).height * .3).clamp(180.0, 320.0),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: HeaderFooterPreview(pdf: pdf, pageIndex: preview, spec: spec, header: _header, zone: _zone, focused: _focus),
                        ),
                        // Away from the band being looked at: top corner for the footer, bottom corner otherwise.
                        PositionedDirectional(
                          end: 0,
                          top: _focus && !_header ? 0 : null,
                          bottom: _focus && !_header ? null : 0,
                          child: PaperlyIconButton(
                            icon: _focus ? Icons.zoom_out_map_rounded : Icons.zoom_in_rounded,
                            tooltip: _focus ? l.hfShowPage : (_header ? l.hfZoomHeader : l.hfZoomFooter),
                            tinted: true,
                            size: 40,
                            onPressed: () => setState(() => _focus = !_focus),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (count > 1) EditorPageBar(page: preview, count: count, onPage: (v) => setState(() => _previewPage = v)),
                const Divider(height: 1),
                Expanded(child: _controls(l, c, rangeError)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _controls(AppLocalizations l, PaperlyColors c, String? rangeError) {
    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(top: PSpace.md, bottom: 8),
      child: Text(t, style: PType.labelLg.copyWith(color: c.textSecondary)),
    );
    final z = _current;
    return ListView(
      padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.md, PSpace.md, PSpace.lg),
      children: [
        PaperlySegmented<bool>(
          segments: [(value: true, label: l.designHeader, icon: Icons.vertical_align_top_rounded), (value: false, label: l.designFooter, icon: Icons.vertical_align_bottom_rounded)],
          value: _header,
          onChanged: (v) => _select(header: v),
        ),
        const SizedBox(height: PSpace.md),
        Row(
          children: [
            for (final (i, name) in [l.alignLeft, l.alignCenter, l.alignRight].indexed) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: PaperlyCard(
                  selected: i == _zone,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  onTap: () => _select(zone: i),
                  semanticLabel: '$name: ${hfContentLabel(l, _zones[i].content)}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: PType.labelSm.copyWith(color: c.textTertiary)),
                      const SizedBox(height: 2),
                      Text(
                        _zones[i].content == HfContent.text && _zones[i].text.isNotEmpty ? _zones[i].text : hfContentLabel(l, _zones[i].content),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PType.labelLg.copyWith(color: _zones[i].isEmpty ? c.textTertiary : c.textPrimary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        label(l.hfContent),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in HfContent.values)
              PaperlyFilterChip(
                label: hfContentLabel(l, k),
                selected: z.content == k,
                onTap: () {
                  if (k == HfContent.image && z.image == null) {
                    _pickImage();
                    return;
                  }
                  _setZone(z.copyWith(content: k));
                  if (k == HfContent.text) _editText();
                },
              ),
          ],
        ),
        if (z.content == HfContent.text) ...[
          const SizedBox(height: PSpace.md),
          TextField(
            key: _textKey,
            controller: _text,
            focusNode: _textFocus,
            textInputAction: TextInputAction.done,
            onChanged: (v) => _setZone(_current.copyWith(text: v)),
            decoration: InputDecoration(labelText: _header ? l.hfEnterHeaderText : l.hfEnterFooterText, hintText: l.hfTextHint, prefixIcon: const Icon(Icons.edit_note_rounded)),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (token, name) in [('{page}', l.designTokenPage), ('{total}', l.designTokenTotal), ('{date}', l.designTokenDate), ('{filename}', l.designTokenFile)])
                ActionChip(
                  label: Text(name),
                  onPressed: () {
                    _text.text = '${_text.text}${_text.text.isEmpty || _text.text.endsWith(' ') ? '' : ' '}$token';
                    _setZone(_current.copyWith(text: _text.text));
                  },
                ),
            ],
          ),
        ],
        if (z.content == HfContent.image) ...[
          const SizedBox(height: PSpace.md),
          Row(
            children: [
              if (z.image != null)
                Container(
                  height: 48,
                  constraints: const BoxConstraints(maxWidth: 140),
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
                  child: Image.memory(z.image!, fit: BoxFit.contain),
                ),
              const SizedBox(width: PSpace.sm),
              PaperlySecondaryButton(label: z.image == null ? l.hfChooseImage : l.hfChangeImage, icon: Icons.image_outlined, expand: false, onPressed: _pickImage),
            ],
          ),
          label('${l.hfImageSize}: ${_spec.imageHeight.round()} pt'),
          Slider(
            value: _spec.imageHeight,
            min: 12,
            max: 72,
            onChanged: (v) => setState(() => _spec = _spec.copyWith(imageHeight: v)),
          ),
        ],
        label(l.hfFont),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in HfFont.values)
              ChoiceChip(
                label: Text(
                  hfFontName(l, f),
                  style: TextStyle(fontFamily: hfPreviewFamily(f), fontWeight: _spec.bold ? FontWeight.w700 : FontWeight.w400),
                ),
                selected: _spec.font == f,
                onSelected: (_) => setState(() => _spec = _spec.copyWith(font: f)),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: PaperlyFilterChip(
            label: l.hfBold,
            selected: _spec.bold,
            onTap: () => setState(() => _spec = _spec.copyWith(bold: !_spec.bold)),
          ),
        ),
        label('${l.designFontSize}: ${_spec.fontSize.round()} pt'),
        Slider(
          value: _spec.fontSize,
          min: 6,
          max: 24,
          divisions: 18,
          onChanged: (v) => setState(() => _spec = _spec.copyWith(fontSize: v)),
        ),
        label(l.designColor),
        Wrap(
          spacing: 12,
          children: [
            for (final col in _palette)
              Semantics(
                button: true,
                selected: col == _spec.color,
                label: '#${(col & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => _spec = _spec.copyWith(color: col)),
                  child: AnimatedContainer(
                    duration: PMotion.fast,
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Color(col),
                      shape: BoxShape.circle,
                      border: Border.all(color: col == _spec.color ? c.brand : Colors.transparent, width: 3),
                    ),
                    child: col == _spec.color ? const Icon(Icons.check_rounded, color: Colors.white) : null,
                  ),
                ),
              ),
          ],
        ),
        label('${l.hfMargin}: ${_spec.margin.round()} pt'),
        Slider(
          value: _spec.margin,
          min: 8,
          max: 72,
          onChanged: (v) => setState(() => _spec = _spec.copyWith(margin: v)),
        ),
        const SizedBox(height: PSpace.sm),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.commonAllPages), value: _allPages, onChanged: (v) => setState(() => _allPages = v)),
        if (!_allPages)
          TextField(
            controller: _range,
            onChanged: (_) => setState(() {}),
            keyboardType: TextInputType.visiblePassword,
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,\- ]'))],
            decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-3, 5', errorText: rangeError),
          ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.hfSkipFirst),
          subtitle: Text(l.hfSkipFirstBody, style: PType.labelMd.copyWith(color: c.textTertiary)),
          value: _spec.skipFirst,
          onChanged: (v) => setState(() => _spec = _spec.copyWith(skipFirst: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.hfMirror),
          subtitle: Text(l.hfMirrorBody, style: PType.labelMd.copyWith(color: c.textTertiary)),
          value: _spec.mirrorEven,
          onChanged: (v) => setState(() => _spec = _spec.copyWith(mirrorEven: v)),
        ),
      ],
    );
  }
}

/// A page with the header/footer drawn with the export's own layout rules ([hfDrawsFor], [hfBand], [hfPlace]),
/// scaled to fit. The zone being edited is outlined, so an empty zone still shows where its content will go.
///
/// [focused]: the page is shown at full width and scrolled to the band being edited (its top for a header, its
/// bottom for a footer), so the text is large enough to judge while the page width and margins stay visible.
/// The change animates; without [focused] the whole page fits.
class HeaderFooterPreview extends StatelessWidget {
  const HeaderFooterPreview({super.key, required this.pdf, required this.pageIndex, required this.spec, required this.header, required this.zone, this.focused = false});
  final PdfDocument pdf;
  final int pageIndex;
  final HeaderFooterSpec spec;
  final bool header;
  final int zone;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final page = pdf.pages[pageIndex];
    final size = Size(page.width, page.height);
    final draws = hfDrawsFor(spec, pageIndex + 1, pdf.pages.length);
    final family = hfPreviewFamily(spec.font);
    return LayoutBuilder(
      builder: (context, outer) {
        final fit = math.min(outer.maxWidth / size.width, outer.maxHeight / size.height);
        final wide = outer.maxWidth / size.width;
        return TweenAnimationBuilder<double>(
          tween: Tween(end: focused && wide > fit ? 1 : 0),
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 380),
          curve: Curves.easeInOutCubic,
          builder: (context, t, _) {
            final k = fit + (wide - fit) * t;
            final w = size.width * k, h = size.height * k;
            return ClipRect(
              child: OverflowBox(
                minWidth: w,
                maxWidth: w,
                minHeight: h,
                maxHeight: h,
                alignment: Alignment.lerp(Alignment.center, header ? Alignment.topCenter : Alignment.bottomCenter, t)!,
                child: _page(context, c, size, draws, family, k),
              ),
            );
          },
        );
      },
    );
  }

  Widget _page(BuildContext context, PaperlyColors c, Size size, List<HfDraw> draws, String family, double k) {
    Rect s(Rect r) => Rect.fromLTRB(r.left * k, r.top * k, r.right * k, r.bottom * k);
    Rect bandOf(bool h) => hfBand(size, header: h, margin: spec.margin, band: spec.bandHeight(h ? spec.header : spec.footer));
    final band = bandOf(header);
    final third = band.width / 3;
    // A little larger than the zone, so text at its edge isn't under the outline.
    final zoneRect = Rect.fromLTWH(band.left + third * zone, band.top, third, band.height).inflate(6);
    return DecoratedBox(
      decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.card(c)),
      child: ClipRect(
        child: Stack(
          children: [
            Positioned.fill(
              child: PdfPageView(document: pdf, pageNumber: pageIndex + 1, maximumDpi: 96),
            ),
            Positioned.fromRect(
              rect: s(zoneRect),
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.brand.withValues(alpha: .06),
                    border: Border.all(color: c.brand.withValues(alpha: .7)),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            for (final d in draws)
              Positioned.fromRect(
                rect: s(bandOf(d.header)),
                child: Align(
                  alignment: switch (d.zone) {
                    0 => Alignment.centerLeft,
                    2 => Alignment.centerRight,
                    _ => Alignment.center,
                  },
                  child: d.image != null
                      ? ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: bandOf(d.header).width * k / 3, maxHeight: spec.imageHeight * k),
                          child: Image.memory(d.image!, height: spec.imageHeight * k, fit: BoxFit.contain, gaplessPlayback: true),
                        )
                      : Text(
                          d.text!,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.visible,
                          style: TextStyle(fontFamily: family, fontWeight: spec.bold ? FontWeight.w700 : FontWeight.w400, fontSize: spec.fontSize * k, color: Color(spec.color), height: 1.1),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
