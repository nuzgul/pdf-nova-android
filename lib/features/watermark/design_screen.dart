import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/files/document_repository.dart';
import '../../core/pdf/page_numbering.dart';
import '../../core/pdf/page_ranges.dart';
import '../../core/pdf/sf_ops.dart';
import '../../core/providers.dart';
import '../../core/utilities/l10n_x.dart';
import '../../l10n/generated/app_localizations.dart';
import '../page_organizer/page_grid.dart';
import '../pdf_editor/edit_items.dart' show rotationFor;
import '../pdf_editor/editor_workspace.dart' show colorSwatches;
import '../pdf_editor/object_controls.dart';
import '../tools/tool_document.dart';
import '../tools/tool_scaffold.dart';
import '../tools/workspace_ui.dart';

part 'design_layouts.dart';

const _red = 0xFFDC2626, _gray = 0xFF6B7280, _indigo = 0xFF4F46E5, _green = 0xFF059669, _ink = 0xFF171B26, _amber = 0xFFD97706;

enum _Scope { all, skipFirst, firstOnly, custom, current }

enum _StampGroup { all, status, legal, financial, custom }

/// A stamp preset: text, colour, icon and group (Stitch "Audit Stamps" tiles).
typedef _StampPreset = ({String text, int color, IconData icon, _StampGroup group});

const _stampPresets = <_StampPreset>[
  (text: 'APPROVED', color: _green, icon: Icons.check_circle_outline_rounded, group: _StampGroup.status),
  (text: 'RECEIVED', color: _indigo, icon: Icons.move_to_inbox_outlined, group: _StampGroup.status),
  (text: 'REVIEWED', color: _indigo, icon: Icons.fact_check_outlined, group: _StampGroup.status),
  (text: 'REJECTED', color: _red, icon: Icons.cancel_outlined, group: _StampGroup.status),
  (text: 'DRAFT', color: _gray, icon: Icons.draw_outlined, group: _StampGroup.status),
  (text: 'CONFIDENTIAL', color: _red, icon: Icons.lock_outline_rounded, group: _StampGroup.legal),
  (text: 'VOID', color: _red, icon: Icons.block_rounded, group: _StampGroup.legal),
  (text: 'ORIGINAL', color: _green, icon: Icons.verified_outlined, group: _StampGroup.legal),
  (text: 'COPY', color: _gray, icon: Icons.content_copy_rounded, group: _StampGroup.legal),
  (text: 'PAID', color: _green, icon: Icons.paid_outlined, group: _StampGroup.financial),
  (text: 'UNPAID', color: _red, icon: Icons.money_off_rounded, group: _StampGroup.financial),
  (text: 'INVOICED', color: _indigo, icon: Icons.receipt_long_outlined, group: _StampGroup.financial),
  (text: 'DUE', color: _amber, icon: Icons.schedule_rounded, group: _StampGroup.financial),
];

/// Undo / redo snapshot of the stamp being placed.
typedef _Snap = ({String text, String custom, int color, double opacity, double angle, (double, double)? at, MarkPosition position, bool date, bool id});

/// Watermark / Page numbers / Stamps — one screen with three Stitch layouts (design_reference/v2/watermark.png,
/// page_numbers.png, stamps_letterhead.png) and a live preview of any page. Watermark and Page numbers share tabs with
/// Header & Footer (header_footer_screen.dart); Stamps share tabs with Letterhead.
class DesignScreen extends ConsumerStatefulWidget {
  const DesignScreen({super.key, required this.docId, required this.kind});
  final String docId;
  final DesignKind kind;
  @override
  ConsumerState<DesignScreen> createState() => _DesignScreenState();
}

class _DesignScreenState extends ConsumerState<DesignScreen> {
  late DesignKind _kind = widget.kind;
  String _text = '';
  final _custom = TextEditingController();
  MarkPosition _position = MarkPosition.center;
  double _opacity = .22;
  double _angle = 45;
  double _fontSize = 64;
  int _color = _red;
  NumberFormatKind _format = NumberFormatKind.n;
  NumberFont _numberFont = NumberFont.inter;
  double _numberMargin = 42; // 15 mm
  final _startNumber = TextEditingController(text: '1');
  final _pattern = TextEditingController(text: 'REF-{n}');
  final _range = TextEditingController();
  _Scope _scope = _Scope.all;
  bool _stampDate = true;
  bool _isoDate = true;
  bool _stampId = false;
  final _stampIdText = TextEditingController();
  bool _tiled = false;
  bool _underlay = false;
  Uint8List? _logo; // watermark type Logo
  String? _logoName;
  bool _logoMode = false;
  double _logoScale = .4;
  (double, double)? _at; // stamp dragged on the preview
  int _page = 0; // previewed page, 0-based
  _StampGroup _group = _StampGroup.all;
  final _customStamps = <String>[];
  final _undo = <_Snap>[], _redo = <_Snap>[];
  double _logoAspect = 1; // height / width of the logo picture (its object frame on the page)

  /// The user configured something — a preset tapped counts even when it was already the chosen one. With the
  /// settings differing from how the tool opened, this is the dirty state: nothing to apply before (owner, round 9 #6).
  bool _touched = false;

  // Page Numbers over PDF NOVA's own numbering (owner, round 9 #7): found when the tool opens, its settings preloaded,
  // the page previewed without it (the preview draws the numbers being edited) and Apply replaces it.
  bool _detecting = false, _detected = false;
  bool _existing = false;
  bool _foreign = false; // numbers another app drew: a notice only (#8)
  bool _foreignChecked = false;
  String? _base; // work copy of the document without PDF NOVA's numbers

  @override
  void initState() {
    super.initState();
    _defaults(_kind);
    _stampIdText.text = '#${widget.docId.replaceAll(RegExp('[^A-Za-z0-9]'), '').toUpperCase().padRight(8, '0').substring(0, 8)}';
    _opened = _settings;
  }

  late Object _opened;

  /// Everything that changes the output: compared with how the screen opened to know about unsaved changes.
  Object get _settings => (
    _kind, _text, _custom.text, _position, _opacity, _angle, _fontSize, _color, _format, _numberFont, _numberMargin, //
    _startNumber.text, _pattern.text, _range.text, _scope, _stampDate, _isoDate, _stampId, _stampIdText.text, //
    _tiled, _underlay, _logo, _logoMode, _logoScale, _at,
  );

  void _defaults(DesignKind k) {
    _kind = k;
    // Watermark and Stamps open with nothing on the page: a preset, typed text or a logo places one (round 9 #6 / #10).
    _text = '';
    _custom.clear();
    _position = switch (k) {
      DesignKind.watermark => MarkPosition.center,
      DesignKind.stamp => MarkPosition.bottomRight,
      _ => MarkPosition.bottomCenter,
    };
    _opacity = switch (k) {
      DesignKind.watermark => .22,
      DesignKind.stamp => .92,
      _ => 1,
    };
    _angle = switch (k) {
      DesignKind.watermark => 45,
      DesignKind.stamp => 5,
      _ => 0,
    };
    _fontSize = switch (k) {
      DesignKind.watermark => 64,
      DesignKind.stamp => 26,
      _ => 10,
    };
    _color = switch (k) {
      DesignKind.watermark => _red,
      DesignKind.stamp => _green,
      _ => _ink,
    };
    _scope = k == DesignKind.stamp ? _Scope.current : _Scope.all;
    _at = null;
    _numberMargin = 42;
    _format = NumberFormatKind.n;
    _numberFont = NumberFont.inter;
    _startNumber.text = '1';
  }

  @override
  void dispose() {
    for (final c in [_custom, _startNumber, _range, _pattern, _stampIdText]) {
      c.dispose();
    }
    if (_base case final b?) File(b).delete().then((_) {}, onError: (Object _) {}); // the work copy; the temp purge takes a locked one
    super.dispose();
  }

  /// A view change (page, filter tab): never a change of the document.
  void _update(VoidCallback f) => setState(f);

  /// A change of what the tool applies.
  void _change(VoidCallback f) => setState(() {
    _touched = true;
    f();
  });

  _Snap get _snap => (text: _text, custom: _custom.text, color: _color, opacity: _opacity, angle: _angle, at: _at, position: _position, date: _stampDate, id: _stampId);

  void _restore(_Snap s) {
    _text = s.text;
    _custom.text = s.custom;
    _color = s.color;
    _opacity = s.opacity;
    _angle = s.angle;
    _at = s.at;
    _position = s.position;
    _stampDate = s.date;
    _stampId = s.id;
  }

  /// A stamp edit that undo can take back.
  void _edit(VoidCallback f) => setState(() {
    _touched = true;
    _undo.add(_snap);
    if (_undo.length > 50) _undo.removeAt(0);
    _redo.clear();
    f();
  });

  void _undoStep() => setState(() {
    _redo.add(_snap);
    _restore(_undo.removeLast());
  });

  void _redoStep() => setState(() {
    _undo.add(_snap);
    _restore(_redo.removeLast());
  });

  String _date() => _isoDate ? DateFormat('yyyy-MM-dd').format(DateTime.now()) : DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(DateTime.now());

  String get _effectiveText {
    final t = _custom.text.trim().isNotEmpty ? _custom.text.trim() : _text;
    if (_kind != DesignKind.stamp || t.isEmpty) return t;
    final second = [if (_stampDate) _date(), if (_stampId && _stampIdText.text.trim().isNotEmpty) _stampIdText.text.trim()].join(' • ');
    return second.isEmpty ? t : '$t\n$second';
  }

  bool get _usesLogo => _kind == DesignKind.watermark && _logoMode;

  DesignSpec _spec(Set<int>? pages) => DesignSpec(
    kind: _kind,
    text: _effectiveText,
    position: _position,
    fontSize: _fontSize,
    color: _color,
    opacity: _opacity,
    angle: _angle,
    pages: pages,
    numberFormat: _format,
    startPage: pages == null || pages.isEmpty ? 1 : pages.reduce((a, b) => a < b ? a : b),
    startNumber: int.tryParse(_startNumber.text) ?? 1,
    pageWord: context.l10n.designPageWord,
    pageOfTotal: context.l10n.hfPageOfTotal('{page}', '{total}'),
    numberFont: _numberFont,
    numberMargin: _numberMargin,
    tiled: _kind == DesignKind.watermark && _tiled,
    image: _usesLogo ? _logo : null,
    imageScale: _logoScale,
    underlay: _kind == DesignKind.watermark && _underlay,
    at: _kind == DesignKind.pageNumbers ? null : _at,
    customPattern: _pattern.text.contains('{n}') ? _pattern.text : '${_pattern.text}{n}',
    numberingSettings: _kind == DesignKind.pageNumbers ? jsonEncode(_numbering) : null,
  );

  /// The Page Numbers settings stored in the PDF with the numbers ([DesignSpec.numberingSettings]).
  Map<String, Object> get _numbering => {
    'v': 1,
    'position': _position.name,
    'format': _format.name,
    'pattern': _pattern.text,
    'font': _numberFont.name,
    'size': _fontSize,
    'color': _color,
    'opacity': _opacity,
    'start': int.tryParse(_startNumber.text) ?? 1,
    'margin': _numberMargin,
    'scope': _scope.name,
    'range': _range.text,
  };

  /// Preloads stored Page Numbers settings; anything missing or unknown keeps its default.
  void _loadNumbering(String json) {
    final Map<String, dynamic> m;
    try {
      m = jsonDecode(json) as Map<String, dynamic>;
    } on Object {
      return;
    }
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) => values.asNameMap()[name] ?? fallback;
    double number(Object? v, double fallback) => v is num ? v.toDouble() : fallback;
    _position = pick(MarkPosition.values, m['position'], _position);
    _format = pick(NumberFormatKind.values, m['format'], _format);
    _numberFont = pick(NumberFont.values, m['font'], _numberFont);
    _scope = pick(_Scope.values, m['scope'], _scope);
    _fontSize = number(m['size'], _fontSize);
    _opacity = number(m['opacity'], _opacity);
    _numberMargin = number(m['margin'], _numberMargin);
    if (m['color'] case final int v) _color = v;
    if (m['start'] case final int v) _startNumber.text = '$v';
    if (m['pattern'] case final String v when v.isNotEmpty) _pattern.text = v;
    if (m['range'] case final String v) _range.text = v;
  }

  /// Page Numbers: looks for PDF NOVA numbering when the tool opens (owner, round 9 #7). Found: its settings are
  /// preloaded and become the state the tool compares with, and a work copy without the old numbers is what the tool
  /// previews and numbers. A file PDFium can't read this way opens as a fresh one.
  Future<void> _detect(Document doc, String? password) async {
    try {
      final scan = await scanNumbering(doc.path, password: password);
      if (scan.ours) {
        final bytes = await stripNumbering(doc.path, password: password);
        if (bytes != null) {
          final f = File(p.join((await ref.read(documentRepositoryProvider).workDir()).path, 'numbers_${DateTime.now().microsecondsSinceEpoch}.pdf'));
          await f.writeAsBytes(bytes, flush: true);
          _base = f.path;
        }
        if (scan.settings != null) _loadNumbering(scan.settings!);
        _existing = true;
        _opened = _settings;
      }
    } on Object catch (e) {
      debugPrint('[page numbers] detection skipped: $e');
    }
    if (mounted) setState(() => _detected = true);
  }

  Future<void> _pickLogo() async {
    final picked = await FilePicker.pickFiles(type: FileType.image);
    if (picked.isEmpty) return;
    final f = picked.first;
    final b = BytesBuilder(copy: false);
    await for (final chunk in f.readAsByteStream()) {
      b.add(chunk);
    }
    await ref.read(documentRepositoryProvider).discardTemp([f.path]);
    final bytes = b.takeBytes();
    var aspect = 1.0;
    try {
      final im = await decodeImageFromList(bytes);
      aspect = im.height / im.width;
      im.dispose();
    } on Object {
      // not a picture Flutter decodes: the exporter decides; the frame stays square
    }
    if (mounted) {
      _change(() {
        _logo = bytes;
        _logoName = f.name;
        _logoAspect = aspect;
      });
    }
  }

  /// Every page with the decoration, swipeable (Stitch "Preview all" / full canvas).
  void _fullPreview(PdfDocument pdf, DesignSpec spec) => showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      insetPadding: const EdgeInsets.all(12),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: MediaQuery.sizeOf(ctx).height * .8,
        child: Stack(
          children: [
            PageView(
              controller: PageController(initialPage: _page),
              children: [
                // The page number floats in a corner: no "Page x of y" line under the page (owner, round 9 #3).
                for (var i = 0; i < pdf.pages.length; i++)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: _Preview(pdf: pdf, spec: spec, page: i + 1, maxHeight: 2000),
                        ),
                        PositionedDirectional(top: 6, start: 6, child: StitchPill('${i + 1} / ${pdf.pages.length}')),
                      ],
                    ),
                  ),
              ],
            ),
            PositionedDirectional(
              top: 4,
              end: 4,
              child: IconButton.filledTonal(tooltip: ctx.l10n.commonClose, icon: const Icon(Icons.close_rounded), onPressed: () => Navigator.pop(ctx)),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title = switch (_kind) {
      DesignKind.watermark => l.toolWatermark,
      DesignKind.pageNumbers => l.toolPageNumbers,
      DesignKind.stamp => l.toolStamp,
    };
    return ToolDocument(
      docId: widget.docId,
      builder: (context, doc, password) {
        if (_kind == DesignKind.pageNumbers && !_detected) {
          if (!_detecting) {
            _detecting = true;
            _detect(doc, password);
          }
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return PdfDocLoader(
          path: _base ?? doc.path,
          password: password,
          builder: (context, pdf) {
            final count = pdf.pages.length;
            _page = _page.clamp(0, count - 1);
            if (_kind == DesignKind.pageNumbers && !_existing && !_foreignChecked) {
              // Numbers another app drew: a notice, never touched (owner, round 9 #8).
              _foreignChecked = true;
              looksNumbered(pdf).then((v) {
                if (v && mounted) setState(() => _foreign = true);
              }, onError: (Object _) {});
            }
            Set<int>? pages;
            String? rangeError;
            switch (_scope) {
              case _Scope.all:
                pages = null;
              case _Scope.skipFirst:
                pages = {for (var i = 2; i <= count; i++) i};
              case _Scope.firstOnly:
                pages = {1};
              case _Scope.current:
                pages = {_page + 1};
              case _Scope.custom:
                try {
                  pages = parsePageSelection(_range.text, count).toSet();
                } on FormatException {
                  rangeError = l.rangeSyntax;
                }
            }
            final valid =
                (_scope != _Scope.custom || (pages != null && pages.isNotEmpty)) &&
                (pages == null || pages.isNotEmpty) &&
                switch (_kind) {
                  DesignKind.watermark => _usesLogo ? _logo != null : _effectiveText.trim().isNotEmpty,
                  DesignKind.stamp => _effectiveText.trim().isNotEmpty,
                  DesignKind.pageNumbers => int.tryParse(_startNumber.text) != null && (_format != NumberFormatKind.custom || _pattern.text.trim().isNotEmpty),
                };
            final spec = _spec(pages);
            final selected = pages?.length ?? count;
            final changed = _settings != _opened;
            // A stamp or watermark on the page, without the tiles' repeat: the one object the page's controls act on.
            final movable = _kind == DesignKind.stamp || (_kind == DesignKind.watermark && !_tiled);
            return ToolScaffold(
              unsavedChanges: changed,
              // Hidden until a real change (owner, round 9 #6 / #34). Over existing numbering only a different setting
              // counts; elsewhere tapping the preset already chosen is the user's choice too.
              dirty: changed || (_touched && !_existing),
              toolId: switch (_kind) {
                DesignKind.watermark => 'watermark',
                DesignKind.pageNumbers => 'page_numbers',
                DesignKind.stamp => 'stamp',
              },
              title: title,
              actionLabel: switch (_kind) {
                DesignKind.watermark => l.designApplyWatermark,
                DesignKind.pageNumbers => l.designApplyNumbers,
                DesignKind.stamp => l.designBurnIn,
              },
              actionIcon: switch (_kind) {
                DesignKind.watermark => Icons.auto_fix_high_rounded,
                DesignKind.pageNumbers => Icons.format_list_numbered_rounded,
                DesignKind.stamp => Icons.check_rounded,
              },
              canRun: valid,
              secondaryAction: _kind == DesignKind.pageNumbers ? (label: l.designPreviewAll, icon: Icons.preview_outlined, onPressed: () => _fullPreview(pdf, spec)) : null,
              bottomLeading: _kind == DesignKind.stamp
                  ? Container(
                      decoration: BoxDecoration(color: context.pc.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.card)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(tooltip: l.commonUndo, onPressed: _undo.isEmpty ? null : _undoStep, icon: const Icon(Icons.undo_rounded)),
                          IconButton(tooltip: l.commonRedo, onPressed: _redo.isEmpty ? null : _redoStep, icon: const Icon(Icons.redo_rounded)),
                        ],
                      ),
                    )
                  : null,
              run: (progress) async {
                progress.indeterminate(null);
                final fonts = await Fonts.load();
                // Page numbers replace PDF NOVA's earlier ones, never stack on them (owner, round 9 #7): the work copy
                // without them, or — numbering the first pages didn't show — the document stripped now.
                final source = switch (_kind) {
                  DesignKind.pageNumbers when _base != null => await File(_base!).readAsBytes(),
                  DesignKind.pageNumbers => await stripNumbering(doc.path, password: password) ?? await File(doc.path).readAsBytes(),
                  _ => await File(doc.path).readAsBytes(),
                };
                final bytes = await applyDesign(source, fonts, spec, password: password);
                return ToolOutput([ToolResultFile(name: '${p.basenameWithoutExtension(doc.displayName)} ${title.toLowerCase()}.pdf', sourceType: SourceType.edited, bytes: bytes)]);
              },
              // The page first and as big as it gets; page navigation, counter and full screen float on it, the tool's
              // own settings come right under it (owner, round 9 #1–5).
              focusable: true,
              body: PreviewFirstLayout(
                page: _page,
                count: count,
                onPage: (v) => _update(() => _page = v),
                preview: _Preview(
                  pdf: pdf,
                  spec: spec,
                  page: _page + 1,
                  maxHeight: double.infinity,
                  imageAspect: _logoAspect,
                  onDrag: movable ? (at) => _change(() => _at = at) : null,
                  onResize: (f) => _change(() {
                    if (_usesLogo) {
                      _logoScale = (_logoScale * f).clamp(.1, .9);
                    } else {
                      _fontSize = (_fontSize * f).clamp(12.0, _kind == DesignKind.stamp ? 60.0 : 120.0);
                    }
                  }),
                  onTilt: (v) => _change(() => _angle = _kind == DesignKind.stamp ? v.clamp(-30, 30) : v.clamp(-90, 90)),
                  onDelete: () => _change(() {
                    _text = '';
                    _custom.clear();
                    if (_usesLogo) _logo = _logoName = null;
                  }),
                ),
                settings: switch (_kind) {
                  DesignKind.watermark => _watermarkLayout(doc, pdf, spec, selected, rangeError),
                  DesignKind.pageNumbers => _numbersLayout(doc, pdf, spec, selected, rangeError),
                  DesignKind.stamp => _stampLayout(doc, pdf, spec, selected, rangeError),
                },
              ),
            );
          },
        );
      },
    );
  }
}

/// Approximate on-screen preview of one page (same positioning rules as the exporter, scaled to the page).
/// [onDrag]: the stamp / watermark follows the finger (centre as page fractions). With it, the one placed object has
/// the shared [ObjectControls] (owner, round 8 #6, round 9 #16): delete (X, [onDelete]) on the top-right corner, the
/// bottom-right corner scales it about its centre ([onResize], a factor), the stem turns it ([onTilt]), correct at
/// every zoom.
class _Preview extends StatelessWidget {
  const _Preview({required this.pdf, required this.spec, required this.page, this.maxHeight = 360, this.imageAspect = 1, this.onDrag, this.onResize, this.onTilt, this.onDelete});
  final PdfDocument pdf;
  final DesignSpec spec;
  final int page; // 1-based
  final double maxHeight;
  final double imageAspect; // logo height / width
  final ValueChanged<(double, double)>? onDrag;
  final ValueChanged<double>? onResize, onTilt;
  final VoidCallback? onDelete;

  static Alignment _align(MarkPosition p) => switch (p) {
    MarkPosition.topLeft => Alignment.topLeft,
    MarkPosition.topCenter => Alignment.topCenter,
    MarkPosition.topRight => Alignment.topRight,
    MarkPosition.center => Alignment.center,
    MarkPosition.middleLeft => Alignment.centerLeft,
    MarkPosition.middleRight => Alignment.centerRight,
    MarkPosition.bottomLeft => Alignment.bottomLeft,
    MarkPosition.bottomCenter => Alignment.bottomCenter,
    MarkPosition.bottomRight => Alignment.bottomRight,
  };

  /// The mark's unrotated frame in page points, as the preview lays it out at [k] px per point: a logo [image] of
  /// [aspect] (height / width) at its width share of the page, or the text in the inherited style with a stamp's
  /// padding and frame line.
  static Rect _markFrame(BuildContext context, TextDraw m, Size page, double k, {Uint8List? image, double imageScale = .4, double aspect = 1}) {
    final w = page.width * imageScale;
    final size = image != null ? Size(w, w * aspect) : _textFrame(context, m, k);
    final centre = switch (m.at) {
      (final x, final y) => Offset(x * page.width, y * page.height),
      _ => _align(m.position).inscribe(size + Offset(m.margin * 2, m.margin * 2), Offset.zero & page).center,
    };
    return Rect.fromCenter(center: centre, width: size.width, height: size.height);
  }

  static Size _textFrame(BuildContext context, TextDraw m, double k) {
    final tp = TextPainter(
      text: TextSpan(
        text: m.text,
        style: DefaultTextStyle.of(context).style.merge(
          TextStyle(fontFamily: 'Inter', fontSize: m.fontSize * k, height: 1.15, fontWeight: m.bold ? FontWeight.w700 : FontWeight.w400),
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final pad = m.border ? m.fontSize * .5 + 2.4 : 0.0;
    final size = Size(tp.width / k + pad * 2, tp.height / k + pad * 2);
    tp.dispose();
    return size;
  }

  @override
  Widget build(BuildContext context) {
    final pg = pdf.pages[(page - 1).clamp(0, pdf.pages.length - 1)];
    final marks = marksFor(spec, page, pdf.pages.length);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: AspectRatio(
          aspectRatio: pg.width / pg.height,
          child: LayoutBuilder(
            builder: (context, box) {
              final k = box.maxWidth / pg.width; // px per pt
              Widget mark(TextDraw m) => Transform.rotate(
                angle: -m.angle * 3.14159 / 180,
                child: Opacity(
                  opacity: m.opacity.clamp(.05, 1),
                  child: spec.image != null
                      ? Image.memory(spec.image!, width: box.maxWidth * spec.imageScale, gaplessPlayback: true)
                      : Container(
                          padding: m.border ? EdgeInsets.all(m.fontSize * .5 * k) : EdgeInsets.zero,
                          decoration: m.border
                              ? BoxDecoration(
                                  border: Border.all(color: Color(m.color), width: 2.4 * k),
                                )
                              : null,
                          child: Text(
                            m.text,
                            softWrap: false,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: spec.kind != DesignKind.pageNumbers
                                  ? 'Inter'
                                  : switch (spec.numberFont) {
                                      NumberFont.times => 'serif',
                                      NumberFont.courier => 'monospace',
                                      NumberFont.inter => 'Inter',
                                    },
                              fontSize: m.fontSize * k,
                              height: 1.15,
                              color: Color(m.color),
                              fontWeight: m.bold ? FontWeight.w700 : FontWeight.w400,
                            ),
                          ),
                        ),
                ),
              );
              final content = Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(PRadius.sm), boxShadow: PShadow.md(context.pc)),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned.fill(
                      child: PdfPageView(document: pdf, pageNumber: pg.pageNumber, maximumDpi: 200),
                    ),
                    for (final m in marks)
                      if (m.at case (final x, final y))
                        Positioned(
                          left: box.maxWidth * x - box.maxWidth,
                          top: box.maxHeight * y - box.maxHeight,
                          width: box.maxWidth * 2,
                          height: box.maxHeight * 2,
                          child: Center(child: mark(m)),
                        )
                      else
                        Align(
                          alignment: _align(m.position),
                          child: Padding(padding: EdgeInsets.all(m.margin * k), child: mark(m)),
                        ),
                    if (spec.pages?.contains(page) == false) Positioned(left: 8, top: 8, child: StitchPill(context.l10n.designNotInScope, icon: Icons.info_outline_rounded)),
                  ],
                ),
              );
              if (onDrag == null) return PinchZoomArea(child: content);
              void drag(Offset o) => onDrag!(((o.dx / box.maxWidth).clamp(.08, .92), (o.dy / box.maxHeight).clamp(.05, .95)));
              final pageSize = Size(pg.width, pg.height);
              final one = marks.length == 1 ? marks.single : null;
              Widget controls(Matrix4 view) {
                final m = one!, frame = _markFrame(context, m, pageSize, k, image: spec.image, imageScale: spec.imageScale, aspect: imageAspect);
                return ObjectControls(
                  frame: frame,
                  rotation: -m.angle, // the exporter's angle turns counter-clockwise
                  toScreen: (v) => MatrixUtils.transformPoint(view, v * k),
                  toDoc: (l) => MatrixUtils.transformPoint(Matrix4.inverted(view), l) / k,
                  resize: onResize != null,
                  rotate: onTilt != null,
                  onDelete: onDelete,
                  // A mark snapped to a position is pinned where it is first, so it scales and turns about its centre.
                  onStart: (_) {
                    if (m.at == null) onDrag!((frame.center.dx / pageSize.width, frame.center.dy / pageSize.height));
                  },
                  onDrag: (h, p) {
                    final c = frame.center;
                    if (h == ObjectHandle.rotate) {
                      final deg = rotationFor(c, p);
                      return onTilt!(-(deg > 180 ? deg - 360 : deg));
                    }
                    // The corner follows the finger along the diagonal: scale about the centre.
                    final d = frame.bottomRight - c, q = p - c;
                    final along = (q.dx * d.dx + q.dy * d.dy) / d.distanceSquared;
                    if (along > 0) onResize!(along);
                  },
                );
              }

              return PinchZoomArea(onDragStart: drag, onDragUpdate: drag, onTapUp: drag, overlay: one == null ? null : controls, child: content);
            },
          ),
        ),
      ),
    );
  }
}
