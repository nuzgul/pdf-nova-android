import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/database/database.dart';
import '../../core/files/document_repository.dart' show DocumentRepository;
import '../../core/design_system/design_system.dart';
import '../../core/config/app_config.dart';
import '../../core/pdf/pdf_ops.dart' show pageText, resavePdf;
import '../../core/pdf/pdf_tools.dart' show detectHeadings;
import '../../core/analytics/analytics.dart';
import '../../core/providers.dart';
import '../../core/settings/app_settings.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../premium/profile_sheet.dart';
import '../tools/tool_registry.dart';
import 'password_sheet.dart';

final _docProvider = StreamProvider.autoDispose.family<Document?, String>((ref, id) {
  final db = ref.watch(databaseProvider);
  // Only what the screen shows: the row also changes for the last page read (saved while scrolling) and the open
  // time, which rebuilt the whole viewer mid-scroll (round 23 scroll profile).
  return (db.select(db.documents)..where((t) => t.id.equals(id))).watchSingleOrNull().distinct(
    (a, b) => a?.id == b?.id && a?.path == b?.path && a?.displayName == b?.displayName && a?.encrypted == b?.encrypted && a?.pageCount == b?.pageCount,
  );
});

class PdfViewerScreen extends ConsumerStatefulWidget {
  const PdfViewerScreen({super.key, required this.docId, this.readingMode = false, this.initialPage, this.find});
  final String docId;
  final bool readingMode;
  final int? initialPage;

  /// An AI answer's cited words: searched and highlighted on open (the view stays on [initialPage]).
  final String? find;

  @override
  ConsumerState<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends ConsumerState<PdfViewerScreen> {
  final _controller = PdfViewerController();

  /// Created in onViewerReady: PdfTextSearcher needs an attached controller.
  PdfTextSearcher? _searcher;
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

  Document? _doc;
  String? _password;
  bool _passwordResolved = false;

  /// The page shown. Only the widgets that display it listen (page chip, progress, scrubber, reading view): a page
  /// turn while scrolling no longer rebuilds the whole screen and the PDF view with it.
  final _pageN = ValueNotifier<int>(1);
  int get _page => _pageN.value;
  int _pageCount = 0;
  bool _chrome = true;
  bool _searching = false;
  late bool _reading = widget.readingMode;
  late bool _reflow = widget.readingMode; // reading mode opens on the page's text, reflowed (the PDF is untouched)
  bool _fromReflow = false; // "Original Page" was opened from the reading view: back returns to it
  double _reflowSize = 18;
  double _reflowHeight = 1.6;
  String _reflowFont = 'serif';
  double _reflowMargin = 16; // Stitch margins: compact 8 · normal 16 · wide 32
  List<({String title, int page, int level})>? _headings; // detected once for reading mode
  late ViewerMode _mode = ref.read(settingsProvider).viewerMode;
  Timer? _saveDebounce;
  // The right-edge scrubber covers the page's right edge: shown while scrolling, faded out after 2.5 s idle (QA-004).
  final _scrubberShown = ValueNotifier<bool>(true);
  Timer? _scrubberHide;
  late final DocumentRepository _repo; // read in initState so dispose() never touches ref

  @override
  void initState() {
    super.initState();
    _repo = ref.read(documentRepositoryProvider);
    _init();
  }

  Future<void> _init() async {
    final repo = ref.read(documentRepositoryProvider);
    final d = await repo.byId(widget.docId);
    if (!mounted) return;
    if (d == null) {
      setState(() => _passwordResolved = true);
      return;
    }
    _doc = d;
    _pageN.value = widget.initialPage ?? d.lastPage;
    Analytics.log(AnalyticsEvent.pdfOpened);
    await repo.markOpened(d.id);
    if (!mounted) return;
    if (d.encrypted) {
      final pw = await askPdfPassword(context, d.path);
      if (!mounted) return;
      if (pw == null) {
        Navigator.of(context).maybePop();
        return;
      }
      _password = pw;
    }
    setState(() => _passwordResolved = true);
    _applyReadingMode();
    // The saved lock, applied on open too (it was only applied when the switch was flipped; audit 2026-11-21).
    if (ref.read(settingsProvider).lockOrientation) _lockOrientation(true);
  }

  void _lockOrientation(bool on) {
    final o = MediaQuery.orientationOf(context);
    SystemChrome.setPreferredOrientations(on ? (o == Orientation.portrait ? [DeviceOrientation.portraitUp] : [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]) : []);
  }

  void _applyReadingMode() {
    final s = ref.read(settingsProvider);
    if (_reading && s.keepScreenAwake) {
      WakelockPlus.enable().catchError((_) {});
    } else {
      WakelockPlus.disable().catchError((_) {});
    }
    SystemChrome.setEnabledSystemUIMode(_reading && !_chrome ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
  }

  void _pokeScrubber() {
    _scrubberShown.value = true;
    _scrubberHide?.cancel();
    _scrubberHide = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) _scrubberShown.value = false;
    });
  }

  void _onPageChanged(int? page) {
    if (page == null || page == _page || !mounted) return;
    _pokeScrubber();
    _pageN.value = page;
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 600), () => _repo.saveLastPage(widget.docId, page));
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _scrubberHide?.cancel();
    if (_page > 0) _repo.saveLastPage(widget.docId, _page);
    _pageN.dispose();
    _scrubberShown.dispose();
    _searcher?.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    WakelockPlus.disable().catchError((_) {});
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([]);
    super.dispose();
  }

  // Continuous: pages in a column, each drawn as wide as the widest one, so the zoom that fits the screen fits every
  // page. pdfrx's own layout keeps the pages' sizes: a short portrait document with a landscape page opened zoomed to
  // its height, the landscape page cut on both sides and no way to zoom out to it (device QA round 8, open with).
  PdfPageLayout _verticalLayout(List<PdfPage> pages, PdfViewerParams params) {
    final width = pages.fold(0.0, (m, p) => math.max(m, p.width));
    final rects = <Rect>[];
    var y = params.margin;
    for (final p in pages) {
      final h = p.height * width / p.width;
      rects.add(Rect.fromLTWH(params.margin, y, width, h));
      y += h + params.margin;
    }
    return PdfPageLayout(pageLayouts: rects, documentSize: Size(width + params.margin * 2, y));
  }

  // Horizontal / single page: pages side by side, each fitted to the tallest page.
  PdfPageLayout _horizontalLayout(List<PdfPage> pages, PdfViewerParams params) {
    final height = pages.fold(0.0, (m, p) => math.max(m, p.height)) + params.margin * 2;
    final rects = <Rect>[];
    var x = params.margin;
    for (final p in pages) {
      rects.add(Rect.fromLTWH(x, (height - p.height) / 2, p.width, p.height));
      x += p.width + params.margin;
    }
    return PdfPageLayout(pageLayouts: rects, documentSize: Size(x, height));
  }

  Future<void> _goTo(int page) async {
    if (!_controller.isReady) return;
    await _controller.goToPage(pageNumber: page.clamp(1, _pageCount), anchor: PdfPageAnchor.top, duration: PMotion.of(context, const Duration(milliseconds: 200)));
  }

  Future<void> _jumpToPageDialog() async {
    final l = context.l10n;
    final ctrl = TextEditingController();
    final v = await showPdfNovaSheet<int>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.low_priority_rounded,
        title: l.viewerGoToPage,
        child: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [_asciiDigits],
          decoration: InputDecoration(hintText: '1 – $_pageCount'),
          onSubmitted: (s) => Navigator.pop(ctx, int.tryParse(s)),
        ),
        primary: PdfNovaPrimaryButton(label: l.viewerGo, onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text))),
      ),
    );
    if (v != null) await _goTo(v);
  }

  void _toggleSearch() {
    setState(() => _searching = !_searching);
    if (_searching) {
      _searchFocus.requestFocus();
    } else {
      _searcher?.resetTextSearch();
      _searchCtrl.clear();
    }
  }

  Future<void> _showThumbnails() async {
    if (!_controller.isReady) return;
    final l = context.l10n;
    final doc = _controller.document;
    final page = await showPdfNovaSheet<int>(
      context,
      builder: (ctx) => SizedBox(
        height: MediaQuery.sizeOf(ctx).height * .75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, PSpace.md),
              child: Row(
                children: [
                  Text(l.viewerPages, style: PType.headlineSm),
                  const Spacer(),
                  Text(l.commonPages(_pageCount), style: PType.bodySm),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(PSpace.md, 0, PSpace.md, PSpace.lg),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 140, childAspectRatio: .68, mainAxisSpacing: 12, crossAxisSpacing: 12),
                itemCount: doc.pages.length,
                itemBuilder: (_, i) => _PageThumb(document: doc, pageNumber: i + 1, selected: i + 1 == _page, onTap: () => Navigator.pop(ctx, i + 1)),
              ),
            ),
          ],
        ),
      ),
    );
    if (page != null) await _goTo(page);
  }

  Future<void> _showOutlineAndBookmarks() async {
    if (!_controller.isReady) return;
    final l = context.l10n;
    final outline = await _controller.document.loadOutline();
    if (!mounted) return;
    final repo = ref.read(documentRepositoryProvider);
    final flat = <(int, PdfOutlineNode)>[];
    void walk(List<PdfOutlineNode> nodes, int depth) {
      for (final n in nodes) {
        flat.add((depth, n));
        walk(n.children, depth + 1);
      }
    }

    walk(outline, 0);
    final target = await showPdfNovaSheet<Object>(
      context,
      builder: (ctx) => DefaultTabController(
        length: 2,
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * .7,
          child: Column(
            children: [
              TabBar(
                tabs: [
                  Tab(text: l.viewerBookmarks),
                  Tab(text: l.viewerOutline),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    StreamBuilder<List<Bookmark>>(
                      stream: repo.watchBookmarks(widget.docId),
                      builder: (_, snap) {
                        final b = snap.data ?? const [];
                        if (b.isEmpty) return PdfNovaEmptyState(icon: Icons.bookmark_border_rounded, title: l.viewerNoBookmarks, message: l.viewerNoBookmarksBody);
                        return ListView(
                          children: [
                            for (final bm in b)
                              ListTile(
                                leading: const Icon(Icons.bookmark_rounded),
                                title: Text(l.commonPageOf(bm.page, _pageCount)),
                                trailing: IconButton(tooltip: l.commonDelete, icon: const Icon(Icons.close_rounded), onPressed: () => repo.toggleBookmark(widget.docId, bm.page)),
                                onTap: () => Navigator.pop(ctx, bm.page),
                              ),
                          ],
                        );
                      },
                    ),
                    flat.isEmpty
                        ? PdfNovaEmptyState(icon: Icons.segment_rounded, title: l.viewerNoOutline)
                        : ListView(
                            children: [
                              for (final (depth, n) in flat)
                                ListTile(
                                  contentPadding: EdgeInsetsDirectional.only(start: 16.0 + depth * 16, end: 16),
                                  title: Text(n.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                                  trailing: n.dest == null ? null : Text('${n.dest!.pageNumber}', style: PType.bodySm),
                                  onTap: () => Navigator.pop(ctx, n.dest),
                                ),
                            ],
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (target is int) await _goTo(target);
    if (target is PdfDest) await _controller.goToDest(target);
  }

  /// Digits only, Arabic-Indic (٠-٩) and Persian (۰-۹) ones turned into 0-9: an Arabic keypad typed nothing before.
  static final _asciiDigits = TextInputFormatter.withFunction((_, n) {
    final t = n.text.replaceAllMapped(RegExp('[٠-٩۰-۹]'), (m) {
      final c = m[0]!.codeUnitAt(0);
      return '${c >= 0x6F0 ? c - 0x6F0 : c - 0x660}';
    }).replaceAll(RegExp('[^0-9]'), '');
    return TextEditingValue(text: t, selection: TextSelection.collapsed(offset: t.length));
  });

  Future<void> _print() async {
    final d = _doc;
    if (d == null) return;
    try {
      final pw = _password;
      await Printing.layoutPdf(
        name: d.displayName,
        // Android's print preview can't open a password-protected PDF: it gets an unprotected copy, in memory only.
        onLayout: (_) => pw == null || pw.isEmpty ? File(d.path).readAsBytes() : resavePdf(d.path, password: pw, removeSecurity: true),
      );
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(context.l10n, e));
    }
  }

  Future<void> _chooseMode() async {
    final l = context.l10n;
    final v = await showPdfNovaSheet<ViewerMode>(
      context,
      builder: (ctx) => PdfNovaSheetBody(
        icon: Icons.view_carousel_outlined,
        title: l.settingsViewerMode,
        child: RadioGroup<ViewerMode>(
          groupValue: _mode,
          onChanged: (v) => Navigator.pop(ctx, v),
          child: Column(
            children: [
              RadioListTile(value: ViewerMode.continuous, title: Text(l.viewerContinuous)),
              RadioListTile(value: ViewerMode.horizontal, title: Text(l.viewerHorizontal)),
              RadioListTile(value: ViewerMode.single, title: Text(l.viewerSingle)),
            ],
          ),
        ),
      ),
    );
    if (v == null || v == _mode) return;
    final page = _page;
    setState(() => _mode = v);
    // Layout changes need a relayout, then restore the page.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _controller.invalidate();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await _goTo(page);
    });
  }

  /// Reading mode look: paper palette, and the clean reflow text view with its typeface, size and line spacing.
  Future<void> _readingPrefs() async {
    final l = context.l10n;
    await showPdfNovaSheet<void>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          void set(VoidCallback f) {
            setState(f);
            setSheet(() {});
          }

          final paper = ref.read(settingsProvider).readingPaper;
          Widget chips<T>(List<(T, String)> items, T value, ValueChanged<T> on) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final (v, label) in items) PdfNovaFilterChip(label: label, selected: v == value, onTap: () => set(() => on(v)))],
          );
          return PdfNovaSheetBody(
            icon: Icons.text_fields_rounded,
            title: l.readingPrefs,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PdfNovaCapsLabel(l.readingPaper),
                chips<String>(
                  [('day', l.readingDay), ('sepia', l.readingSepia), ('dusk', l.readingDusk), ('oled', l.readingOled)],
                  paper,
                  (v) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(readingPaper: v)),
                ),
                PdfNovaSwitchRow(title: l.readingReflow, subtitle: l.readingReflowSub, value: _reflow, onChanged: (v) => set(() => _reflow = v)),
                if (_reflow) ...[
                  PdfNovaCapsLabel(l.pnTypeface),
                  chips<String>([('serif', 'Serif'), ('Inter', 'Sans'), ('monospace', 'Mono'), ('wide', l.readingDyslexic)], _reflowFont, (v) => _reflowFont = v),
                  PdfNovaCapsLabel(l.readingTextSize, trailing: Text('${_reflowSize.round()} px')),
                  Slider(value: _reflowSize, min: 12, max: 32, divisions: 20, onChanged: (v) => set(() => _reflowSize = v)),
                  PdfNovaCapsLabel(l.readingLineSpacing),
                  chips<double>([(1.3, '1.3'), (1.6, '1.6'), (1.9, '1.9')], _reflowHeight, (v) => _reflowHeight = v),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _more() async {
    final l = context.l10n;
    final d = _doc;
    if (d == null) return;
    final s = ref.read(settingsProvider);
    final ctl = ref.read(settingsProvider.notifier);
    Widget item(IconData i, String t, VoidCallback f) => ListTile(leading: Icon(i), title: Text(t), minTileHeight: 52, onTap: f);
    await showPdfNovaSheet<void>(
      context,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              item(Icons.edit_note_rounded, l.viewerAnnotate, () {
                Navigator.pop(ctx);
                launchTool(context, ref, toolById('annotate'), docId: d.id);
              }),
              item(Icons.low_priority_rounded, l.viewerGoToPage, () {
                Navigator.pop(ctx);
                _jumpToPageDialog();
              }),
              item(Icons.segment_rounded, '${l.viewerBookmarks} & ${l.viewerOutline}', () {
                Navigator.pop(ctx);
                _showOutlineAndBookmarks();
              }),
              item(Icons.view_carousel_outlined, l.settingsViewerMode, () {
                Navigator.pop(ctx);
                _chooseMode();
              }),
              item(_reading ? Icons.fullscreen_exit_rounded : Icons.menu_book_outlined, _reading ? l.viewerExitReading : l.toolReadingMode, () {
                Navigator.pop(ctx);
                setState(() {
                  _reading = !_reading;
                  _reflow = _reading;
                  _fromReflow = false;
                });
                _applyReadingMode();
              }),
              if (_reading)
                item(Icons.text_fields_rounded, l.readingPrefs, () {
                  Navigator.pop(ctx);
                  _readingPrefs();
                }),
              SwitchListTile(
                secondary: const Icon(Icons.nightlight_outlined),
                title: Text(l.settingsNightReading),
                value: s.nightReading,
                onChanged: (v) {
                  ctl.update((s) => s.copyWith(nightReading: v));
                  Navigator.pop(ctx);
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.screen_lock_rotation_outlined),
                title: Text(l.viewerLockOrientation),
                value: s.lockOrientation,
                onChanged: (v) {
                  ctl.update((s) => s.copyWith(lockOrientation: v));
                  _lockOrientation(v);
                  Navigator.pop(ctx);
                },
              ),
              item(Icons.record_voice_over_outlined, l.toolReadAloud, () {
                Navigator.pop(ctx);
                launchTool(context, ref, toolById('read_aloud').withQuery({'page': '$_page'}), docId: d.id);
              }),
              item(Icons.auto_fix_high_outlined, l.viewerMoreTools, () {
                Navigator.pop(ctx);
                context.go('/tools');
              }),
              item(Icons.print_outlined, l.viewerPrint, () {
                Navigator.pop(ctx);
                _print();
              }),
              item(Icons.save_alt_rounded, l.docActionSaveToDevice, () {
                Navigator.pop(ctx);
                saveCopyToDevice(context, d.path);
              }),
              item(Icons.info_outline_rounded, l.docActionDetails, () {
                Navigator.pop(ctx);
                showDocumentDetails(context, d);
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final docRow = ref.watch(_docProvider(widget.docId)).value;
    if (docRow != null) _doc = docRow;
    final d = _doc;
    final settings = ref.watch(settingsProvider);
    final bookmarks = ref.watch(_bookmarksProvider(widget.docId)).value ?? const <int>{};
    final wide = MediaQuery.sizeOf(context).width >= 840;

    if (!_passwordResolved) {
      return Scaffold(
        backgroundColor: c.pageBackdrop,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (d == null) {
      return Scaffold(
        appBar: PdfNovaFlowHeader(title: l.toolReader),
        body: PdfNovaErrorState(title: l.errTitle, message: l.errFileNotFound),
      );
    }

    final showChrome = _chrome || !_reading;
    if (_reading && _reflow && _headings == null) WidgetsBinding.instance.addPostFrameCallback((_) => _loadHeadings());
    final viewer = PdfViewer.file(
      d.path,
      key: ValueKey('${d.path}|${_mode.name}'),
      controller: _controller,
      initialPageNumber: _page,
      passwordProvider: _password == null ? null : () => _password,
      params: PdfViewerParams(
        backgroundColor: c.pageBackdrop,
        margin: _mode == ViewerMode.continuous ? 12 : 16,
        layoutPages: _mode == ViewerMode.continuous ? _verticalLayout : _horizontalLayout,
        panAxis: PanAxis.free,
        sizeDelegateProvider: const PdfViewerSizeDelegateProviderLegacy(maxScale: 8),
        // Page previews at the screen's own resolution for the fitted page (pdfrx's default is 200 dpi: an A4 page was
        // rendered 1654 px wide for a 1015 px wide screen — 2.65× the pixels to render, upload and cache while
        // scrolling; round 23 scroll profile). Zoomed in past the fit, pdfrx draws sharp real-size tiles on top.
        getPageRenderingScale: (context, page, controller, estimated) {
          final rect = controller.layout.pageLayouts[page.pageNumber - 1];
          final fit = controller.minScale * MediaQuery.devicePixelRatioOf(context) * rect.width / page.width;
          final cap = math.min(2000 / page.width, 2000 / page.height); // pdfrx's own limit for huge pages
          return math.min(math.min(estimated, fit), cap);
        },
        maxImageBytesCachedOnMemory: 48 << 20, // ~12 screen-resolution pages (default 100 MB at 200 dpi)
        // Re-blurred under every visible page on each scroll frame: a tight blur keeps the look at a fraction of the cost.
        pageDropShadow: BoxShadow(color: c.shadow.withValues(alpha: .12), blurRadius: 6, offset: const Offset(0, 2)),
        pagePaintCallbacks: [(canvas, rect, page) => _searcher?.pageTextMatchPaintCallback(canvas, rect, page)],
        matchTextColor: const Color(0x66FDE047),
        activeMatchTextColor: const Color(0x99F59E0B),
        onPageChanged: _onPageChanged,
        onInteractionStart: (_) => _pokeScrubber(),
        onInteractionUpdate: (_) => _pokeScrubber(),
        onViewerReady: (document, controller) {
          _pokeScrubber();
          final first = _searcher == null;
          _searcher ??= _CenteringSearcher(_controller);
          setState(() => _pageCount = document.pages.length);
          final find = widget.find?.trim() ?? '';
          if (first && find.isNotEmpty) {
            setState(() => _searching = true);
            _searchCtrl.text = find;
            _searcher!.startTextSearch(quotePattern(find), goToFirstMatch: false);
          }
          // Only the page count (encrypted files are stored without one): refreshFileInfo also stamped modifiedAt, so
          // every open of a protected file looked like an edit and started a Vault Sync run (audit 2026-11-21).
          if (d.pageCount != document.pages.length) ref.read(documentRepositoryProvider).setPageCount(d.id, document.pages.length);
        },
        onInteractionEnd: _mode == ViewerMode.single
            ? (_) {
                // Snap to the page that is mostly visible (single-page mode).
                if (_controller.isReady && _controller.currentZoom <= _controller.minScale * 1.05) _goTo(_page);
              }
            : null,
        onGeneralTap: (ctx, controller, details) {
          if (details.type == PdfViewerGeneralTapType.doubleTap) {
            // Double tap: zoom in around the finger, again: back to the width fit (QA-006, pdfrx does nothing by default).
            final fit = controller.coverScale;
            controller.zoomOnLocalPosition(localPosition: details.localPosition, newZoom: controller.currentZoom > fit * 1.1 ? fit : fit * 2.5);
            return true;
          }
          if (_reading && details.type == PdfViewerGeneralTapType.tap) {
            setState(() => _chrome = !_chrome);
            _applyReadingMode();
            return true;
          }
          return false;
        },
        loadingBannerBuilder: (ctx, bytes, total) => Center(child: CircularProgressIndicator(value: total != null && total > 0 ? bytes / total : null)),
        errorBannerBuilder: (ctx, error, st, ref) => PdfNovaErrorState(
          title: l.errTitle,
          message: error is PdfPasswordException ? l.errIncorrectPassword : l.errCorruptPdf,
          actions: [PdfNovaSecondaryButton(label: l.commonClose, onPressed: () => Navigator.of(ctx).maybePop())],
        ),
        linkHandlerParams: PdfLinkHandlerParams(
          onLinkTap: (link) async {
            if (link.dest != null) {
              await _controller.goToDest(link.dest);
            } else if (link.url != null && const {'http', 'https', 'mailto', 'tel'}.contains(link.url!.scheme.toLowerCase())) {
              // A PDF's links are untrusted: no file:, content:, intent: or other app hand-offs.
              final ok = await showPdfNovaConfirm(context, title: l.viewerOpenLink, message: link.url.toString(), confirmLabel: l.commonOpen, icon: Icons.link_rounded);
              if (ok) await launchUrl(link.url!, mode: LaunchMode.externalApplication);
            }
          },
        ),
      ),
    );

    final body = Stack(
      children: [
        Positioned.fill(
          // Under the reading view the PDF is hidden: not painted, so its pages aren't rendered for nothing (each
          // reading-mode page turn rendered the hidden page on the single PDFium worker before the next text).
          child: Offstage(
            offstage: _reading && _reflow,
            child: switch (paperFilter(_reading ? settings.readingPaper : 'day', night: settings.nightReading)) {
              final f? => ColorFiltered(colorFilter: f, child: viewer), // purely visual, the file is untouched
              null => viewer,
            },
          ),
        ),
        if (_reading && (_reflow || _fromReflow) && _controller.isReady)
          Positioned.fill(
            child: Offstage(
              offstage: !_reflow,
              child: TickerMode(
                enabled: _reflow,
                child: ValueListenableBuilder<int>(
                  valueListenable: _pageN,
                  builder: (_, page, _) => _ReflowView(
                    page: page,
                    count: _pageCount,
                    text: () => pageText(_controller.document.pages[page - 1]),
                    paper: settings.readingPaper,
                    look: (font: _reflowFont, size: _reflowSize, height: _reflowHeight, margin: _reflowMargin),
                    night: settings.nightReading,
                    notes: bookmarks.length,
                    chapter: _chapterAt(page),
                    docName: d.displayName.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), ''),
                    headings: [
                      for (final h in _headings ?? const <({String title, int page, int level})>[])
                        if (h.page == page - 1) h.title,
                    ],
                    onNotes: _showNotes,
                    onLook: (v) => setState(() {
                      _reflowFont = v.font;
                      _reflowSize = v.size;
                      _reflowHeight = v.height;
                      _reflowMargin = v.margin;
                    }),
                    onPaper: (v) => ref.read(settingsProvider.notifier).update((s) => s.copyWith(readingPaper: v)),
                    onTap: () {
                      setState(() => _chrome = !_chrome);
                      _applyReadingMode();
                    },
                    onPage: (n) {
                      _onPageChanged(n);
                      _goTo(n);
                    },
                    onOriginal: () => setState(() {
                      _reflow = false;
                      _fromReflow = true;
                    }),
                    onReadAloud: () => launchTool(context, ref, toolById('read_aloud').withQuery({'page': '$page'}), docId: d.id),
                    onOutline: _showOutlineAndBookmarks,
                    onNight: () => ref.read(settingsProvider.notifier).update((s) => s.copyWith(nightReading: !s.nightReading)),
                  ),
                ),
              ),
            ),
          ),
        if (_reading && !_reflow && _fromReflow)
          // Just above the action dock, away from the page's heading.
          PositionedDirectional(
            bottom: (showChrome ? 100 : 20) + MediaQuery.paddingOf(context).bottom,
            start: 0,
            end: 0,
            child: Center(
              child: FilledButton.icon(
                key: const Key('backToReading'),
                onPressed: _backToReading,
                style: FilledButton.styleFrom(
                  backgroundColor: c.brandStrong,
                  foregroundColor: c.brandOn,
                  shape: const StadiumBorder(),
                  elevation: 3,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                ),
                icon: const Icon(Icons.chrome_reader_mode_outlined, size: 20),
                label: Text(l.readingBackToReading),
              ),
            ),
          ),
        if (_pageCount > 1 && showChrome && !_reflow && _mode == ViewerMode.continuous)
          PositionedDirectional(
            end: 6,
            top: 24,
            bottom: 120,
            child: ValueListenableBuilder<bool>(
              valueListenable: _scrubberShown,
              builder: (_, shown, child) => AnimatedOpacity(
                opacity: shown ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: IgnorePointer(ignoring: !shown, child: child),
              ),
              child: ValueListenableBuilder<int>(
                valueListenable: _pageN,
                builder: (_, page, _) => _PageScrubber(
                  page: page,
                  count: _pageCount,
                  onJump: (p) {
                    _pokeScrubber();
                    _goTo(p);
                  },
                ),
              ),
            ),
          ),
        if (showChrome && !(_reading && _reflow)) // the reflow view has its own reading bar
          Positioned(
            left: PSpace.md,
            right: PSpace.md,
            bottom: 12,
            child: SafeArea(
              top: false,
              child: _ActionDock(
                onPages: _showThumbnails,
                // Owner round 19: Edit PDF is the main action, on the page being read; Annotate moved to More.
                onEdit: () => launchTool(context, ref, toolById('edit_text').withQuery({'page': '$_page'}), docId: d.id),
                onSign: () => launchTool(context, ref, toolById('sign'), docId: d.id),
                onAsk: () => launchTool(context, ref, toolById('ask_pdf'), docId: d.id),
                onShare: () => shareFiles(context, [d.path]),
              ),
            ),
          ),
      ],
    );

    return PopScope(
      canPop: !_searching && !(_reading && !_reflow && _fromReflow),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_searching) {
          _toggleSearch();
        } else if (_reading && !_reflow && _fromReflow) {
          _backToReading(); // back from the original page returns to the reading view, not out of the document
        }
      },
      child: Scaffold(
        backgroundColor: c.pageBackdrop,
        appBar: showChrome
            ? PreferredSize(
                preferredSize: Size.fromHeight(_reading && _reflow && !_searching ? 64 : 76),
                child: Material(
                  color: c.canvas,
                  elevation: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        if (_reading && _reflow && !_searching)
                          SizedBox(height: 64, child: _readingBar(c))
                        else ...[
                          SizedBox(
                            height: 72,
                            child: _searching ? _searchBar(c) : ValueListenableBuilder<int>(valueListenable: _pageN, builder: (_, page, _) => _titleBar(c, d, bookmarks.contains(page))),
                          ),
                          ValueListenableBuilder<int>(
                            valueListenable: _pageN,
                            builder: (_, page, _) => LinearProgressIndicator(value: _pageCount == 0 ? 0 : page / _pageCount, minHeight: 3, semanticsLabel: l.viewerReadingProgress),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              )
            : null,
        body: wide
            ? Row(
                children: [
                  if (_controller.isReady)
                    SizedBox(
                      width: 132,
                      child: ValueListenableBuilder<int>(
                        valueListenable: _pageN,
                        builder: (_, page, _) => _ThumbRail(controller: _controller, page: page, onTap: _goTo),
                      ),
                    ),
                  Expanded(child: body),
                ],
              )
            : body,
      ),
    );
  }

  void _backToReading() => setState(() {
    _reflow = true;
    _fromReflow = false;
    _chrome = true;
  });

  /// Stitch reading header: back · "PDF NOVA Reading Mode" · more · profile.
  Widget _readingBar(PdfNovaColors c) => Row(
    children: [
      const SizedBox(width: 4),
      PdfNovaIconButton(icon: Icons.arrow_back_rounded, tooltip: MaterialLocalizations.of(context).backButtonTooltip, color: c.textPrimary, onPressed: () => Navigator.of(context).maybePop()),
      const SizedBox(width: 4),
      Expanded(
        child: Text(
          '${AppConfig.appName} ${context.l10n.toolReadingMode}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: PType.headlineSm.copyWith(color: c.textPrimary, letterSpacing: -.2),
        ),
      ),
      PdfNovaIconButton(icon: Icons.more_vert_rounded, tooltip: context.l10n.viewerMore, color: c.textSecondary, onPressed: _more),
      PdfNovaProfileButton(tooltip: context.l10n.profileTooltip, onTap: () => showProfileSheet(context, ref)),
      const SizedBox(width: 8),
    ],
  );

  /// The chapter a page belongs to: the last top-level heading found at or before it.
  String? _chapterAt(int page) {
    final hs = _headings;
    if (hs == null || hs.isEmpty) return null;
    final top = hs.map((h) => h.level).reduce(math.min);
    String? out;
    for (final h in hs) {
      if (h.level == top && h.page <= page - 1) out = h.title;
    }
    return out;
  }

  Future<void> _loadHeadings() async {
    final d = _doc;
    if (d == null || _headings != null) return;
    _headings = const [];
    try {
      final hs = await detectHeadings(d.path, password: _password);
      if (mounted) setState(() => _headings = hs);
    } catch (_) {
      // no structure found: the pill shows the page number
    }
  }

  /// Reading-mode notes: one note per page (kept with the page's bookmark), listed, edited, deleted, opened.
  Future<void> _showNotes() async {
    final l = context.l10n;
    final repo = ref.read(documentRepositoryProvider);
    final note = TextEditingController();
    final existing = (await repo.watchBookmarks(widget.docId).first).where((b) => b.page == _page).firstOrNull;
    note.text = existing?.label ?? '';
    if (!mounted) return;
    final target = await showPdfNovaSheet<int>(
      context,
      builder: (ctx) {
        final c = ctx.pc;
        return SizedBox(
          height: MediaQuery.sizeOf(ctx).height * .72,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, 0, PSpace.margin, PSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.readingNotes, style: PType.headlineSm.copyWith(color: c.textPrimary)),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('noteField'),
                  controller: note,
                  minLines: 2,
                  maxLines: 4,
                  decoration: InputDecoration(labelText: l.readingNoteFor(_page), hintText: l.readingNoteHint),
                ),
                const SizedBox(height: 8),
                PdfNovaPrimaryButton(
                  key: const Key('saveNote'),
                  label: l.readingSaveNote,
                  icon: Icons.edit_note_rounded,
                  onPressed: () async {
                    await repo.saveBookmarkNote(widget.docId, _page, note.text);
                    if (ctx.mounted) showPdfNovaSnack(ctx, l.savedOk);
                  },
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: StreamBuilder<List<Bookmark>>(
                    stream: repo.watchBookmarks(widget.docId),
                    builder: (_, snap) {
                      final list = snap.data ?? const <Bookmark>[];
                      if (list.isEmpty) {
                        return Center(
                          child: Text(
                            l.readingNoNotes,
                            textAlign: TextAlign.center,
                            style: PType.bodyMd.copyWith(color: c.textSecondary),
                          ),
                        );
                      }
                      return ListView(
                        children: [
                          for (final b in list)
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(PRadius.card),
                                onTap: () => Navigator.pop(ctx, b.page),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(b.label.isEmpty ? Icons.bookmark_rounded : Icons.sticky_note_2_outlined, color: c.brandInk),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(l.commonPageOf(b.page, _pageCount), style: PType.titleSm.copyWith(color: c.textPrimary)),
                                            if (b.label.isNotEmpty) Text(b.label, style: PType.bodySm.copyWith(color: c.textSecondary)),
                                          ],
                                        ),
                                      ),
                                      IconButton(tooltip: l.commonDelete, icon: const Icon(Icons.close_rounded), onPressed: () => repo.toggleBookmark(widget.docId, b.page)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    note.dispose();
    if (target != null) await _goTo(target);
  }

  Widget _titleBar(PdfNovaColors c, Document d, bool bookmarked) {
    return Row(
      children: [
        const SizedBox(width: 4),
        PdfNovaIconButton(icon: Icons.arrow_back_rounded, tooltip: MaterialLocalizations.of(context).backButtonTooltip, color: c.textPrimary, onPressed: () => Navigator.of(context).maybePop()),
        // The whole name + page block is the Go to page button: the "x / n" pill alone was a 24 dp target and the 72 dp
        // bar has no room for a 48 dp box around it (premium-ui S3).
        Expanded(
          child: Semantics(
            button: true,
            label: context.l10n.viewerGoToPage,
            child: InkWell(
              key: const Key('viewerGoToPage'),
              onTap: _jumpToPageDialog,
              borderRadius: BorderRadius.circular(PRadius.card),
              child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.description_outlined, size: 18, color: c.brand),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      d.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: PType.titleMd.copyWith(color: c.textPrimary, fontSize: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.pill)),
                    child: Text(
                      '$_page / ${_pageCount == 0 ? '–' : _pageCount}',
                      style: PType.labelLg.copyWith(color: c.textSecondary, fontFeatures: const [FontFeature.tabularFigures()]),
                    ),
                  ),
                  if (d.encrypted) ...[const SizedBox(width: 8), PdfNovaTag(context.l10n.tagEncrypted, icon: Icons.lock_outline_rounded, tone: TagTone.success)],
                ],
              ),
            ],
          ),
            ),
          ),
        ),
        if (_reading) PdfNovaIconButton(icon: Icons.text_fields_rounded, tooltip: context.l10n.readingPrefs, onPressed: _readingPrefs),
        PdfNovaIconButton(icon: Icons.search_rounded, tooltip: context.l10n.commonSearch, onPressed: _toggleSearch),
        PdfNovaIconButton(
          icon: bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          tooltip: bookmarked ? context.l10n.viewerRemoveBookmark : context.l10n.viewerAddBookmark,
          color: c.brand,
          onPressed: () => ref.read(documentRepositoryProvider).toggleBookmark(widget.docId, _page),
        ),
        PdfNovaIconButton(icon: Icons.more_vert_rounded, tooltip: context.l10n.viewerMore, onPressed: _more),
      ],
    );
  }

  /// Only the search bar follows a running search (one notification per page searched): the rest of the viewer
  /// isn't rebuilt 150 times for a 150-page document.
  Widget _searchBar(PdfNovaColors c) {
    final s = _searcher;
    return s == null ? _searchRow(c, null) : ListenableBuilder(listenable: s, builder: (_, _) => _searchRow(c, s));
  }

  Widget _searchRow(PdfNovaColors c, PdfTextSearcher? searcher) {
    final matches = searcher?.matches.length ?? 0;
    final idx = searcher?.currentIndex;
    return Row(
      children: [
        const SizedBox(width: 4),
        PdfNovaIconButton(icon: Icons.close_rounded, tooltip: context.l10n.commonClose, onPressed: _toggleSearch),
        Expanded(
          child: TextField(
            controller: _searchCtrl,
            focusNode: _searchFocus,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: context.l10n.viewerSearchHint,
              isDense: true,
              suffixIcon: searcher?.isSearching ?? false
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : null,
            ),
            onSubmitted: (v) {
              if (v.trim().isEmpty || searcher == null) return;
              if (searcher.pattern == v) {
                searcher.goToNextMatch();
              } else {
                searcher.startTextSearch(v, caseInsensitive: true, goToFirstMatch: true);
              }
            },
          ),
        ),
        Semantics(
          liveRegion: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              matches == 0 ? (_searchCtrl.text.isEmpty || (searcher?.isSearching ?? false) ? '' : context.l10n.viewerNoMatches) : '${(idx ?? 0) + 1} / $matches',
              style: PType.labelLg.copyWith(color: c.textSecondary, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ),
        ),
        PdfNovaIconButton(icon: Icons.keyboard_arrow_up_rounded, tooltip: context.l10n.viewerPrevMatch, onPressed: matches == 0 ? null : searcher!.goToPrevMatch),
        PdfNovaIconButton(icon: Icons.keyboard_arrow_down_rounded, tooltip: context.l10n.viewerNextMatch, onPressed: matches == 0 ? null : searcher!.goToNextMatch),
      ],
    );
  }
}

final _bookmarksProvider = StreamProvider.autoDispose.family<Set<int>, String>((ref, id) => ref.watch(documentRepositoryProvider).watchBookmarks(id).map((l) => {for (final b in l) b.page}));

/// pdfrx stops scrolling once a match is 50 px inside the view, i.e. under the floating action dock or the app bar
/// (QA-005): centre the match instead.
class _CenteringSearcher extends PdfTextSearcher {
  _CenteringSearcher(super.controller);

  @override
  Future<void> goToMatch(PdfPageTextRange match) async {
    await super.goToMatch(match);
    final c = controller;
    if (c == null) return;
    final r = c.calcRectForRectInsidePage(pageNumber: match.pageNumber, rect: match.bounds);
    await c.goTo(c.calcMatrixForClampedToNearestBoundary(c.calcMatrixFor(r.center), viewSize: c.viewSize));
  }
}

/// Right-edge page scrubber ("P. 12 … 48") from the Stitch viewer.
class _PageScrubber extends StatelessWidget {
  const _PageScrubber({required this.page, required this.count, required this.onJump});
  final int page;
  final int count;
  final ValueChanged<int> onJump;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Container(
      width: 44,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: c.barFill, borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: PShadow.card(c)), // pages scroll under it, no blur
      child: Column(
        children: [
          Icon(Icons.unfold_more_rounded, size: 18, color: c.textSecondary),
          Text(context.l10n.pageShort('$page'), style: PType.labelSm.copyWith(color: c.brand)),
          Expanded(
            child: RotatedBox(
              quarterTurns: 1,
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(trackHeight: 4, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7), overlayShape: SliderComponentShape.noOverlay),
                child: Slider(
                  value: page.toDouble().clamp(1, count.toDouble()),
                  min: 1,
                  max: count.toDouble(),
                  semanticFormatterCallback: (v) => context.l10n.commonPageOf(v.round(), count),
                  onChanged: (v) => onJump(v.round()),
                ),
              ),
            ),
          ),
          Text('$count', style: PType.labelSm.copyWith(color: c.textTertiary)),
        ],
      ),
    );
  }
}

class _ActionDock extends StatelessWidget {
  const _ActionDock({required this.onPages, required this.onEdit, required this.onSign, required this.onAsk, required this.onShare});
  final VoidCallback onPages;
  final VoidCallback onEdit;
  final VoidCallback onSign;
  final VoidCallback onAsk;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    Widget btn(IconData i, String label, VoidCallback f, {String? semantics}) => Expanded(
      child: Semantics(
        button: true,
        label: semantics ?? label,
        excludeSemantics: true,
        onTap: f,
        child: InkResponse(
          onTap: f,
          radius: 32,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(i, color: c.textPrimary),
              const SizedBox(height: 2),
              // Shrinks before it truncates: "Partager" at font scale 1.1 on a 393 dp phone.
              PdfNovaFitText(label, minScale: .7, style: PType.labelMd.copyWith(color: c.textSecondary, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: c.barFill, // opaque: page text ghosted through the 85 % glass (Redmi, round 19 screenshot)
            borderRadius: BorderRadius.circular(PRadius.pill),
            border: Border.all(color: c.border),
            boxShadow: PShadow.modal(c),
          ),
          child: Row(
            children: [
              btn(Icons.view_sidebar_outlined, l.viewerPages, onPages),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Semantics(
                  button: true,
                  label: l.viewerEditPdf,
                  excludeSemantics: true,
                  onTap: onEdit,
                  child: Pressable(
                    key: const Key('viewerEditPdf'),
                    onTap: onEdit,
                    borderRadius: BorderRadius.circular(PRadius.pill),
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: PShadow.bloom(c)),
                      child: Row(
                        children: [
                          const Icon(Icons.edit_document, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(l.viewerEditPdf, style: PType.titleMd.copyWith(color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              btn(Icons.draw_outlined, l.qaSign, onSign),
              btn(Icons.smart_toy_outlined, l.viewerDockAi, onAsk, semantics: l.viewerAskAi),
              btn(Icons.ios_share_rounded, l.commonShare, onShare),
            ],
          ),
        ),
      ),
    );
  }
}

class _PageThumb extends StatelessWidget {
  const _PageThumb({required this.document, required this.pageNumber, required this.selected, required this.onTap});
  final PdfDocument document;
  final int pageNumber;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    return Semantics(
      button: true,
      selected: selected,
      label: context.l10n.commonPageOf(pageNumber, document.pages.length),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(PRadius.badge),
                  border: Border.all(color: selected ? c.brand : c.border, width: selected ? 2.5 : 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: PdfPageView(document: document, pageNumber: pageNumber, maximumDpi: 48),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$pageNumber',
              style: PType.labelMd.copyWith(color: selected ? c.brand : c.textSecondary, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tablet: persistent left thumbnail column.
class _ThumbRail extends StatelessWidget {
  const _ThumbRail({required this.controller, required this.page, required this.onTap});
  final PdfViewerController controller;
  final int page;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final doc = controller.document;
    return ColoredBox(
      color: context.pc.canvas,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: doc.pages.length,
        itemExtent: 164,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _PageThumb(document: doc, pageNumber: i + 1, selected: i + 1 == page, onTap: () => onTap(i + 1)),
        ),
      ),
    );
  }
}

/// The viewer's color filter for a reading [paper] (day | sepia | dusk | oled); day keeps the night-reading setting.
ColorFilter? paperFilter(String paper, {bool night = false}) => switch (paper) {
  'sepia' => const ColorFilter.matrix([
    0.95, 0, 0, 0, 0, //
    0, 0.88, 0, 0, 0, //
    0, 0, 0.72, 0, 0, //
    0, 0, 0, 1, 0,
  ]),
  // Warm invert: dims white paper for night reading.
  'dusk' => const ColorFilter.matrix([
    -0.85, 0, 0, 0, 230, //
    0, -0.85, 0, 0, 215, //
    0, 0, -0.85, 0, 190, //
    0, 0, 0, 1, 0,
  ]),
  'oled' => const ColorFilter.matrix([
    -1, 0, 0, 0, 255, //
    0, -1, 0, 0, 255, //
    0, 0, -1, 0, 255, //
    0, 0, 0, 1, 0,
  ]),
  _ => night ? paperFilter('dusk') : null,
};

/// Reading look, kept by the viewer: typeface, size, line spacing and side margins of the reflow view.
typedef _ReadingLook = ({String font, double size, double height, double margin});

/// Paper of the reading canvas (Stitch "Reading Mode" theme configs): background, body text, headings, paragraphs.
({Color bg, Color text, Color heading, Color body, bool dark}) _paperColors(String paper) => switch (paper) {
  'sepia' => (bg: const Color(0xFFFBF0D9), text: const Color(0xFF2C241E), heading: const Color(0xFF1E1712), body: const Color(0xFF322820), dark: false),
  'dusk' => (bg: const Color(0xFF1F232D), text: const Color(0xFFE2E8F0), heading: const Color(0xFFF8FAFC), body: const Color(0xFFCBD5E1), dark: true),
  'oled' => (bg: const Color(0xFF0A0C10), text: const Color(0xFFE6EDF3), heading: Colors.white, body: const Color(0xFFD0D7DE), dark: true),
  _ => (bg: Colors.white, text: const Color(0xFF111827), heading: const Color(0xFF030712), body: const Color(0xFF1F2937), dark: false),
};

/// Stitch "PDF NOVA – Reading Mode" (design_reference/r2/reading_mode.png, screen 4cf3c0d9…): the page's text
/// reflowed on a paper canvas — status pill (chapter · progress · time left), Clean Reflow / Original Page switch,
/// the Reading Preferences card (paper palette, font family, size, leading, margins), the article (chapter
/// overline, headings, drop cap, justified paragraphs) and the floating dock (page slider, Read Aloud, Notes,
/// table of contents, night). The PDF itself is never changed.
class _ReflowView extends StatefulWidget {
  const _ReflowView({
    required this.page,
    required this.count,
    required this.text,
    required this.paper,
    required this.look,
    required this.night,
    required this.notes,
    required this.chapter,
    required this.docName,
    required this.headings,
    required this.onLook,
    required this.onPaper,
    required this.onTap,
    required this.onPage,
    required this.onOriginal,
    required this.onReadAloud,
    required this.onNotes,
    required this.onOutline,
    required this.onNight,
  });
  final int page, count;
  final Future<String> Function() text;
  final String paper;
  final _ReadingLook look;
  final bool night;
  final int notes; // page notes (bookmarks) in this document
  final String? chapter; // the chapter this page belongs to (detected headings), if any
  final String docName;
  final List<String> headings; // headings that start on this page
  final ValueChanged<_ReadingLook> onLook;
  final ValueChanged<String> onPaper;
  final VoidCallback onTap;
  final ValueChanged<int> onPage;
  final VoidCallback onOriginal;
  final VoidCallback onReadAloud;
  final VoidCallback onNotes;
  final VoidCallback onOutline;
  final VoidCallback onNight;

  @override
  State<_ReflowView> createState() => _ReflowViewState();
}

class _ReflowViewState extends State<_ReflowView> {
  bool _prefsOpen = true; // Stitch: the preferences card starts open
  double? _drag; // page slider while dragging
  ({int page, Future<String> text})? _text; // the page's text, read once per page (not on every rebuild)

  Future<String> _pageText() => (_text?.page == widget.page ? _text! : _text = (page: widget.page, text: widget.text())).text;

  static String _norm(String s) => s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final look = widget.look;
    // Night flips a light paper to OLED black (dusk stays dusk).
    final paperKey = widget.night && widget.paper != 'dusk' ? 'oled' : widget.paper;
    final paper = _paperColors(paperKey);
    final dark = paper.dark;
    // App surfaces of the Stitch cards (white on light paper, deep panels on dark paper).
    final card = dark ? const Color(0xFF181B23) : c.card;
    final low = dark ? const Color(0xFF242833) : c.container; // surface-container-low
    final mid = dark ? const Color(0xFF2B303C) : c.surfaceContainer; // surface-container
    final high = dark ? const Color(0xFF353B48) : c.containerHigh; // surface-container-high
    final onCard = dark ? const Color(0xFFE6EDF3) : c.textPrimary;
    final onCardMuted = dark ? const Color(0xFFA5ADBB) : c.textSecondary;
    // The user's accent on every paper (was a fixed lavender on dark paper), lightened until it reads at 4.5:1 there.
    final primary = dark ? PdfNovaColors.readable(c.brand, [card, low, mid, high]) : c.brandInk; // brandInk: brandStrong is a fill (3:1 as text on the dark theme's panels)
    // Text on the paper itself (chapter header, drop cap): the accent made readable on the paper colour.
    final paperAccent = PdfNovaColors.readable(primary, [paper.bg]);
    final progress = widget.count <= 1 ? 1.0 : (widget.page - 1) / (widget.count - 1);
    final shadowSm = [BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 3, offset: const Offset(0, 1))];

    // Segmented row of the preferences card: grid of equal options, the chosen one lifted on white.
    Widget seg<T>(List<(T, Widget)> items, T value, ValueChanged<T> on, {double height = 28, EdgeInsets pad = const EdgeInsets.all(2), Color? bg}) => Container(
      padding: pad,
      decoration: BoxDecoration(color: bg ?? low, borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          for (final (v, w) in items)
            Expanded(
              child: GestureDetector(
                onTap: () => on(v),
                child: AnimatedContainer(
                  duration: PMotion.fast,
                  height: height,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: v == value ? card : Colors.transparent, borderRadius: BorderRadius.circular(6), boxShadow: v == value ? shadowSm : null),
                  child: IconTheme(
                    data: IconThemeData(size: 16, color: v == value ? primary : onCardMuted),
                    child: DefaultTextStyle(
                      style: PType.labelSm.copyWith(color: v == value ? primary : onCardMuted, fontWeight: v == value ? FontWeight.w600 : FontWeight.w500),
                      child: w,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    Widget label(String t) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        t,
        style: PType.labelSm.copyWith(color: onCardMuted, fontWeight: FontWeight.w500),
      ),
    );
    Widget dot(Color color) => Container(
      width: 4,
      height: 4,
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );

    return GestureDetector(
      onTap: widget.onTap,
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        final next = Directionality.of(context) == TextDirection.rtl ? v > 0 : v < 0;
        if (v.abs() > 200) widget.onPage((widget.page + (next ? 1 : -1)).clamp(1, widget.count));
      },
      child: ColoredBox(
        color: paper.bg,
        child: SafeArea(
          top: false,
          child: FutureBuilder<String>(
            key: ValueKey(widget.page),
            future: _pageText(),
            builder: (context, snap) {
              // PDF text breaks lines at the page edge: join them back into paragraphs.
              // Lines that are headings of this page stay on their own, then PDF line breaks (at the page edge) are
              // joined back into paragraphs.
              var raw = (snap.data ?? '').replaceAll('\r', '');
              for (final h in widget.headings) {
                raw = raw.replaceAll(RegExp('^[ \\t]*${RegExp.escape(h.trim())}[ \\t]*\$', multiLine: true), '\n\n${h.trim()}\n\n');
              }
              final text = raw.replaceAll(RegExp(r'(?<![.!?:;»"”])\n(?!\n)'), ' ').trim();
              final words = RegExp(r'\S+').allMatches(text).length;
              final minutes = ((widget.count - widget.page + 1) * words / 230).ceil();
              final family = look.font == 'wide' ? 'OpenDyslexic' : look.font;
              final body = TextStyle(fontFamily: family, fontSize: look.size, height: look.height, color: paper.body);
              final heads = {for (final h in widget.headings) _norm(h)};
              final paragraphs = text.split(RegExp(r'\n+')).where((p) => p.trim().isNotEmpty).toList();
              final firstBody = paragraphs.indexWhere((p) => !heads.contains(_norm(p)));
              // A drop cap opens a section (a heading on this page) or the document.
              final dropCap = (heads.isNotEmpty || widget.page == 1) && firstBody >= 0;
              return Stack(
                children: [
                  ListView(
                    padding: EdgeInsets.fromLTRB(math.min(16, look.margin), 8, math.min(16, look.margin), 150),
                    children: [
                      // Status pill
                      Center(
                        child: Container(
                          key: const Key('readingStatus'),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(color: card.withValues(alpha: .8), borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: shadowSm),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_stories_rounded, size: 15, color: primary),
                              const SizedBox(width: 6),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 210),
                                child: Text(
                                  widget.chapter ?? l.commonPageOf(widget.page, widget.count),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: PType.labelSm.copyWith(color: onCard, fontWeight: FontWeight.w600),
                                ),
                              ),
                              dot(onCardMuted.withValues(alpha: .5)),
                              Text(
                                '${(progress * 100).round()}%',
                                style: PType.labelSm.copyWith(color: onCardMuted, fontWeight: FontWeight.w500),
                              ),
                              dot(onCardMuted.withValues(alpha: .5)),
                              Icon(Icons.schedule_rounded, size: 13, color: onCardMuted),
                              const SizedBox(width: 2),
                              Text(l.readingMinShort(minutes), style: PType.labelSm.copyWith(color: onCardMuted)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Clean Reflow / Original Page
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(color: high.withValues(alpha: .7), borderRadius: BorderRadius.circular(PRadius.pill)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final (on, icon, t) in [(true, Icons.format_align_left_rounded, l.readingCleanReflow), (false, Icons.picture_as_pdf_outlined, l.readingOriginalPage)])
                                GestureDetector(
                                  onTap: on ? null : widget.onOriginal,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    decoration: BoxDecoration(color: on ? card : Colors.transparent, borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: on ? shadowSm : null),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(icon, size: 14, color: on ? primary : onCardMuted),
                                        const SizedBox(width: 4),
                                        Text(
                                          t,
                                          style: PType.labelSm.copyWith(color: on ? primary : onCardMuted, fontWeight: on ? FontWeight.w600 : FontWeight.w500),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Reading Preferences card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: card, borderRadius: BorderRadius.circular(PRadius.card), boxShadow: PShadow.md(c)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.tune_rounded, size: 18, color: primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(l.readingPrefs, style: PType.titleSm.copyWith(color: onCard)),
                                ),
                                Material(
                                  color: mid,
                                  borderRadius: BorderRadius.circular(8),
                                  child: InkWell(
                                    key: const Key('readingPrefsToggle'),
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () => setState(() => _prefsOpen = !_prefsOpen),
                                    child: SizedBox.square(dimension: 28, child: Icon(_prefsOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 16, color: onCardMuted)),
                                  ),
                                ),
                              ],
                            ),
                            if (_prefsOpen) ...[
                              const SizedBox(height: 12),
                              label(l.readingPaper),
                              Row(
                                children: [
                                  for (final (i, (key, name, swatch, check)) in [
                                    ('day', l.readingDay, Colors.white, const Color(0xFF1E293B)),
                                    ('sepia', l.readingSepia, const Color(0xFFFBF0D9), const Color(0xFF4A3B2C)),
                                    ('dusk', l.readingDusk, const Color(0xFF252836), const Color(0xFFE0E2EC)),
                                    ('oled', l.readingOled, const Color(0xFF0A0C10), Colors.white),
                                  ].indexed) ...[
                                    if (i > 0) const SizedBox(width: 8),
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => widget.onPaper(key),
                                        child: Container(
                                          padding: const EdgeInsets.all(6),
                                          decoration: BoxDecoration(color: widget.paper == key ? high : low, borderRadius: BorderRadius.circular(8)),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.stretch,
                                            children: [
                                              Container(
                                                height: 28,
                                                decoration: BoxDecoration(color: swatch, borderRadius: BorderRadius.circular(6), boxShadow: shadowSm),
                                                child: widget.paper == key ? Icon(Icons.check_rounded, size: 14, color: check) : null,
                                              ),
                                              const SizedBox(height: 4),
                                              PdfNovaFitText(
                                                name,
                                                textAlign: TextAlign.center,
                                                style: PType.labelSm.copyWith(
                                                  color: widget.paper == key ? primary : onCardMuted,
                                                  fontWeight: widget.paper == key ? FontWeight.w700 : FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 12),
                              label(l.readingFontFamily),
                              seg<String>(
                                [
                                  ('serif', const Text('Serif', style: TextStyle(fontFamily: 'serif'))),
                                  ('Inter', const Text('Sans')),
                                  ('monospace', const Text('Mono', style: TextStyle(fontFamily: 'monospace'))),
                                  ('wide', Text(l.readingDyslexic, maxLines: 1, overflow: TextOverflow.ellipsis)),
                                ],
                                look.font,
                                (v) => widget.onLook((font: v, size: look.size, height: look.height, margin: look.margin)),
                                bg: mid,
                                pad: const EdgeInsets.all(4),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        label(l.readingSize),
                                        Container(
                                          height: 32,
                                          padding: const EdgeInsets.all(4),
                                          decoration: BoxDecoration(color: low, borderRadius: BorderRadius.circular(8)),
                                          child: Row(
                                            children: [
                                              _small(mid, onCard, 'A-', look.size > 12 ? () => widget.onLook((font: look.font, size: look.size - 1, height: look.height, margin: look.margin)) : null),
                                              Expanded(
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    '${look.size.round()}px',
                                                    style: PType.labelSm.copyWith(color: onCard, fontWeight: FontWeight.w600),
                                                  ),
                                                ),
                                              ),
                                              _small(mid, onCard, 'A+', look.size < 32 ? () => widget.onLook((font: look.font, size: look.size + 1, height: look.height, margin: look.margin)) : null),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        label(l.readingLeading),
                                        seg<double>(
                                          [
                                            for (final h in const [1.3, 1.6, 1.9]) (h, Text('$h', style: const TextStyle(fontSize: 11))),
                                          ],
                                          look.height,
                                          (v) => widget.onLook((font: look.font, size: look.size, height: v, margin: look.margin)),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        label(l.readingMargins),
                                        seg<double>(
                                          [(8.0, const Icon(Icons.format_align_justify_rounded)), (16.0, const Icon(Icons.menu_rounded)), (32.0, const Icon(Icons.density_medium_rounded))],
                                          look.margin,
                                          (v) => widget.onLook((font: look.font, size: look.size, height: look.height, margin: v)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Article (the Margins choice widens or narrows it)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: math.max(0, look.margin - 16)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (widget.chapter != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        widget.chapter!.toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: PType.sectionHeader.copyWith(color: paperAccent, letterSpacing: 1),
                                      ),
                                    ),
                                    if (_norm(widget.docName) != _norm(widget.chapter!)) ...[
                                      dot(paper.text.withValues(alpha: .35)),
                                      Flexible(
                                        child: Text(
                                          widget.docName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: PType.labelSm.copyWith(color: paper.text.withValues(alpha: .7)),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            if (!snap.hasData)
                              const Center(child: CircularProgressIndicator())
                            else if (text.isEmpty)
                              Text(l.readingNoText, style: PType.bodyMd.copyWith(color: paper.text))
                            else
                              SelectionArea(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    for (final (i, para) in paragraphs.indexed)
                                      if (heads.contains(_norm(para)))
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 24),
                                          child: Text(
                                            para.trim(),
                                            style: PType.headlineMd.copyWith(color: paper.heading, fontWeight: FontWeight.w700, letterSpacing: -.3, height: 1.25),
                                          ),
                                        )
                                      else
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 24),
                                          child: dropCap && i == firstBody && para.length > 1 && RegExp(r'^\p{L}', unicode: true).hasMatch(para) && !RegExp('[؀-ۿ]').hasMatch(para)
                                              ? _DropCapParagraph(text: para.trim(), style: body, capColor: paperAccent)
                                              : Text(para.trim(), style: body, textAlign: TextAlign.justify),
                                        ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  // Floating reading dock
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 12,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Container(
                          key: const Key('readingDock'),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: card.withValues(alpha: .98), // the text scrolls under it: 98 % like PdfNovaColors.barFill (95 % ghosted)
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .14), blurRadius: 24, offset: const Offset(0, 8))],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  const SizedBox(width: 4),
                                  Text(
                                    l.readingPg(_drag?.round() ?? widget.page, widget.count),
                                    style: PType.labelSm.copyWith(fontSize: 11, color: onCardMuted, fontWeight: FontWeight.w500),
                                  ),
                                  Expanded(
                                    child: SliderTheme(
                                      data: SliderTheme.of(context).copyWith(
                                        trackHeight: 6,
                                        activeTrackColor: primary,
                                        inactiveTrackColor: high,
                                        thumbColor: primary,
                                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                                        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                                        tickMarkShape: SliderTickMarkShape.noTickMark,
                                      ),
                                      child: Slider(
                                        value: widget.count > 1 ? (_drag ?? widget.page.toDouble()).clamp(1, widget.count.toDouble()) : 1,
                                        min: 1,
                                        max: widget.count > 1 ? widget.count.toDouble() : 2,
                                        divisions: widget.count > 1 ? widget.count - 1 : null,
                                        onChanged: widget.count > 1 ? (v) => setState(() => _drag = v) : null,
                                        onChangeEnd: (v) {
                                          setState(() => _drag = null);
                                          widget.onPage(v.round());
                                        },
                                      ),
                                    ),
                                  ),
                                  Text(
                                    '${(progress * 100).round()}%',
                                    style: PType.labelSm.copyWith(fontSize: 11, color: primary, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(width: 4),
                                ],
                              ),
                              Row(
                                children: [
                                  _dockButton(
                                    key: const Key('readingReadAloud'),
                                    bg: mid,
                                    onTap: widget.onReadAloud,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.volume_up_outlined, size: 18, color: primary),
                                        const SizedBox(width: 6),
                                        Text(
                                          l.aiReadAloud,
                                          style: PType.labelSm.copyWith(color: onCard, fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  _dockButton(
                                    key: const Key('readingNotes'),
                                    onTap: widget.onNotes,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.edit_note_rounded, size: 18, color: onCard),
                                        const SizedBox(width: 4),
                                        Text(
                                          l.readingNotes,
                                          style: PType.labelSm.copyWith(color: onCardMuted, fontWeight: FontWeight.w500),
                                        ),
                                        if (widget.notes > 0) ...[
                                          const SizedBox(width: 4),
                                          Container(
                                            constraints: const BoxConstraints(minWidth: 16),
                                            height: 16,
                                            padding: const EdgeInsets.symmetric(horizontal: 4),
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(8)),
                                            child: Text(
                                              '${widget.notes}',
                                              style: PType.labelSm.copyWith(color: primary.computeLuminance() > .18 ? Colors.black : Colors.white, fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const Spacer(),
                                  Tooltip(
                                    message: l.readingToc,
                                    child: _dockButton(
                                      onTap: widget.onOutline,
                                      square: true,
                                      child: Icon(Icons.format_list_bulleted_rounded, size: 20, color: onCardMuted),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Tooltip(
                                    message: l.readingNightToggle,
                                    child: _dockButton(
                                      key: const Key('readingNight'),
                                      bg: widget.night ? primary.withValues(alpha: .18) : mid,
                                      onTap: widget.onNight,
                                      square: true,
                                      child: Icon(widget.night ? Icons.dark_mode_rounded : Icons.dark_mode_outlined, size: 19, color: widget.night ? primary : onCard),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _dockButton({Key? key, required VoidCallback onTap, required Widget child, Color? bg, bool square = false}) => Material(
    key: key,
    color: bg ?? Colors.transparent,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40, minWidth: 40),
        padding: square ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        child: child,
      ),
    ),
  );

  Widget _small(Color bg, Color fg, String label, VoidCallback? onTap) => Material(
    color: bg,
    borderRadius: BorderRadius.circular(4),
    child: InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: onTap,
      child: SizedBox(
        width: 24,
        height: 24,
        child: Center(
          child: Text(
            label,
            style: PType.labelSm.copyWith(fontSize: 11, color: onTap == null ? fg.withValues(alpha: .3) : fg, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    ),
  );
}

/// A first paragraph whose large initial sits beside its first two lines (Stitch drop cap: 48 px, primary,
/// bold, serif), the rest flowing under it.
class _DropCapParagraph extends StatelessWidget {
  const _DropCapParagraph({required this.text, required this.style, required this.capColor});
  final String text;
  final TextStyle style;
  final Color capColor;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scaler = MediaQuery.textScalerOf(context);
      final capStyle = TextStyle(fontFamily: 'serif', fontSize: (style.fontSize ?? 18) * 2.6, height: 1, color: capColor, fontWeight: FontWeight.w700);
      final cap = (TextPainter(
        text: TextSpan(text: text[0], style: capStyle),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout());
      final rest = text.substring(1);
      final side = box.maxWidth - cap.width - 8;
      final tp = TextPainter(
        text: TextSpan(text: rest, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 2,
      )..layout(maxWidth: side);
      final lines = tp.computeLineMetrics();
      var cut = rest.length;
      if (tp.didExceedMaxLines && lines.length >= 2) {
        final end = tp.getPositionForOffset(Offset(side, lines[0].height + lines[1].height / 2)).offset;
        final boundary = rest.lastIndexOf(' ', end);
        cut = boundary > 0 ? boundary : end;
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 4, end: 8),
                child: Text(text[0], style: capStyle),
              ),
              Expanded(
                child: Text(rest.substring(0, cut), style: style, textAlign: TextAlign.justify),
              ),
            ],
          ),
          if (cut < rest.length) Text(rest.substring(cut).trimLeft(), style: style, textAlign: TextAlign.justify),
        ],
      );
    },
  );
}

/// A cited quote as the page text has it: its words with any spacing or line break between them (an AI quote
/// often spans lines: "Payment terms Pay within 30 days."), case-insensitive.
RegExp quotePattern(String quote) =>
    RegExp(quote.trim().split(RegExp(r'\s+')).map(RegExp.escape).join(r'\s*'), caseSensitive: false);
