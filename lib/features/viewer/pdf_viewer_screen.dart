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
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/settings/app_settings.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart';
import '../tools/tool_registry.dart';
import 'password_sheet.dart';

final _docProvider = StreamProvider.autoDispose.family<Document?, String>((ref, id) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.documents)..where((t) => t.id.equals(id))).watchSingleOrNull();
});

class PdfViewerScreen extends ConsumerStatefulWidget {
  const PdfViewerScreen({super.key, required this.docId, this.readingMode = false, this.initialPage});
  final String docId;
  final bool readingMode;
  final int? initialPage;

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
  int _page = 1;
  int _pageCount = 0;
  bool _chrome = true;
  bool _searching = false;
  late bool _reading = widget.readingMode;
  late ViewerMode _mode = ref.read(settingsProvider).viewerMode;
  Timer? _saveDebounce;
  late final _repo = ref.read(documentRepositoryProvider); // usable in dispose()

  @override
  void initState() {
    super.initState();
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
    _page = widget.initialPage ?? d.lastPage;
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
  }

  void _applyReadingMode() {
    final s = ref.read(settingsProvider);
    if (_reading && s.keepScreenAwake) {
      WakelockPlus.enable();
    } else {
      WakelockPlus.disable();
    }
    SystemChrome.setEnabledSystemUIMode(_reading && !_chrome ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
  }

  void _onSearch() {
    if (mounted) setState(() {});
  }

  void _onPageChanged(int? page) {
    if (page == null || page == _page) return;
    setState(() => _page = page);
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 600), () => _repo.saveLastPage(widget.docId, page));
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    if (_page > 0) _repo.saveLastPage(widget.docId, _page);
    _searcher?.removeListener(_onSearch);
    _searcher?.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([]);
    super.dispose();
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
    await _controller.goToPage(pageNumber: page.clamp(1, _pageCount), anchor: PdfPageAnchor.top);
  }

  Future<void> _jumpToPageDialog() async {
    final l = context.l10n;
    final ctrl = TextEditingController();
    final v = await showPaperlySheet<int>(
      context,
      builder: (ctx) => PaperlySheetBody(
        icon: Icons.low_priority_rounded,
        title: l.viewerGoToPage,
        child: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(hintText: '1 – $_pageCount'),
          onSubmitted: (s) => Navigator.pop(ctx, int.tryParse(s)),
        ),
        primary: PaperlyPrimaryButton(label: l.viewerGo, onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text))),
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
    final page = await showPaperlySheet<int>(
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
    final target = await showPaperlySheet<Object>(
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
                        if (b.isEmpty) return PaperlyEmptyState(icon: Icons.bookmark_border_rounded, title: l.viewerNoBookmarks, message: l.viewerNoBookmarksBody);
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
                        ? PaperlyEmptyState(icon: Icons.segment_rounded, title: l.viewerNoOutline)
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

  Future<void> _print() async {
    final d = _doc;
    if (d == null) return;
    try {
      await Printing.layoutPdf(name: d.displayName, onLayout: (_) => File(d.path).readAsBytes());
    } catch (e) {
      if (mounted) showPaperlySnack(context, failureMessage(context.l10n, e));
    }
  }

  Future<void> _chooseMode() async {
    final l = context.l10n;
    final v = await showPaperlySheet<ViewerMode>(
      context,
      builder: (ctx) => PaperlySheetBody(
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

  Future<void> _more() async {
    final l = context.l10n;
    final d = _doc;
    if (d == null) return;
    final s = ref.read(settingsProvider);
    final ctl = ref.read(settingsProvider.notifier);
    Widget item(IconData i, String t, VoidCallback f) => ListTile(leading: Icon(i), title: Text(t), minTileHeight: 52, onTap: f);
    await showPaperlySheet<void>(
      context,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
                setState(() => _reading = !_reading);
                _applyReadingMode();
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
                  final o = MediaQuery.orientationOf(context);
                  SystemChrome.setPreferredOrientations(v ? (o == Orientation.portrait ? [DeviceOrientation.portraitUp] : [DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]) : []);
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
        appBar: PaperlyFlowHeader(title: l.toolReader),
        body: PaperlyErrorState(title: l.errTitle, message: l.errFileNotFound),
      );
    }

    final showChrome = _chrome || !_reading;
    final viewer = PdfViewer.file(
      d.path,
      key: ValueKey('${d.path}|${_mode.name}'),
      controller: _controller,
      initialPageNumber: _page,
      passwordProvider: _password == null ? null : () => _password,
      params: PdfViewerParams(
        backgroundColor: c.pageBackdrop,
        margin: _mode == ViewerMode.continuous ? 12 : 16,
        layoutPages: _mode == ViewerMode.continuous ? null : _horizontalLayout,
        panAxis: PanAxis.free,
        sizeDelegateProvider: const PdfViewerSizeDelegateProviderLegacy(maxScale: 8),
        pageDropShadow: BoxShadow(color: c.shadow.withValues(alpha: .10), blurRadius: 16, offset: const Offset(0, 4)),
        pagePaintCallbacks: [(canvas, rect, page) => _searcher?.pageTextMatchPaintCallback(canvas, rect, page)],
        matchTextColor: const Color(0x66FDE047),
        activeMatchTextColor: const Color(0x99F59E0B),
        onPageChanged: _onPageChanged,
        onViewerReady: (document, controller) {
          _searcher ??= PdfTextSearcher(_controller)..addListener(_onSearch);
          setState(() => _pageCount = document.pages.length);
          if (d.pageCount != document.pages.length) ref.read(documentRepositoryProvider).refreshFileInfo(d.id);
        },
        onInteractionEnd: _mode == ViewerMode.single
            ? (_) {
                // Snap to the page that is mostly visible (single-page mode).
                if (_controller.isReady && _controller.currentZoom <= _controller.minScale * 1.05) _goTo(_page);
              }
            : null,
        onGeneralTap: (ctx, controller, details) {
          if (_reading && details.type == PdfViewerGeneralTapType.tap) {
            setState(() => _chrome = !_chrome);
            _applyReadingMode();
            return true;
          }
          return false;
        },
        loadingBannerBuilder: (ctx, bytes, total) => Center(child: CircularProgressIndicator(value: total != null && total > 0 ? bytes / total : null)),
        errorBannerBuilder: (ctx, error, st, ref) => PaperlyErrorState(
          title: l.errTitle,
          message: error is PdfPasswordException ? l.errIncorrectPassword : l.errCorruptPdf,
          actions: [PaperlySecondaryButton(label: l.commonClose, onPressed: () => Navigator.of(ctx).maybePop())],
        ),
        linkHandlerParams: PdfLinkHandlerParams(
          onLinkTap: (link) async {
            if (link.dest != null) {
              await _controller.goToDest(link.dest);
            } else if (link.url != null) {
              final ok = await showPaperlyConfirm(context, title: l.viewerOpenLink, message: link.url.toString(), confirmLabel: l.commonOpen, icon: Icons.link_rounded);
              if (ok) await launchUrl(link.url!, mode: LaunchMode.externalApplication);
            }
          },
        ),
      ),
    );

    final body = Stack(
      children: [
        Positioned.fill(
          child: settings.nightReading
              ? ColorFiltered(
                  // Warm invert: dims white paper for night reading; purely visual, the file is untouched.
                  colorFilter: const ColorFilter.matrix([
                    -0.85, 0, 0, 0, 230, //
                    0, -0.85, 0, 0, 215, //
                    0, 0, -0.85, 0, 190, //
                    0, 0, 0, 1, 0,
                  ]),
                  child: viewer,
                )
              : viewer,
        ),
        if (_pageCount > 1 && showChrome && _mode == ViewerMode.continuous)
          PositionedDirectional(
            end: 6,
            top: 24,
            bottom: 120,
            child: _PageScrubber(page: _page, count: _pageCount, onJump: _goTo),
          ),
        if (showChrome)
          Positioned(
            left: PSpace.md,
            right: PSpace.md,
            bottom: 12,
            child: SafeArea(
              top: false,
              child: _ActionDock(
                onPages: _showThumbnails,
                onAnnotate: () => launchTool(context, ref, toolById('annotate'), docId: d.id),
                onSign: () => launchTool(context, ref, toolById('sign'), docId: d.id),
                onAsk: () => launchTool(context, ref, toolById('ask_pdf'), docId: d.id),
                onShare: () => shareFiles(context, [d.path]),
              ),
            ),
          ),
      ],
    );

    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _searching) _toggleSearch();
      },
      child: Scaffold(
        backgroundColor: c.pageBackdrop,
        appBar: showChrome
            ? PreferredSize(
                preferredSize: const Size.fromHeight(76),
                child: Material(
                  color: c.canvas,
                  elevation: 0,
                  child: SafeArea(
                    bottom: false,
                    child: Column(
                      children: [
                        SizedBox(height: 72, child: _searching ? _searchBar(c) : _titleBar(c, d, bookmarks.contains(_page))),
                        LinearProgressIndicator(value: _pageCount == 0 ? 0 : _page / _pageCount, minHeight: 3, semanticsLabel: l.viewerReadingProgress),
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
                      child: _ThumbRail(controller: _controller, page: _page, onTap: _goTo),
                    ),
                  Expanded(child: body),
                ],
              )
            : body,
      ),
    );
  }

  Widget _titleBar(PaperlyColors c, Document d, bool bookmarked) {
    return Row(
      children: [
        const SizedBox(width: 4),
        PaperlyIconButton(icon: Icons.arrow_back_rounded, tooltip: MaterialLocalizations.of(context).backButtonTooltip, color: c.textPrimary, onPressed: () => Navigator.of(context).maybePop()),
        Expanded(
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
                  Semantics(
                    button: true,
                    label: context.l10n.viewerGoToPage,
                    child: InkWell(
                      onTap: _jumpToPageDialog,
                      borderRadius: BorderRadius.circular(PRadius.pill),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.pill)),
                        child: Text(
                          '$_page / ${_pageCount == 0 ? '–' : _pageCount}',
                          style: PType.labelLg.copyWith(color: c.textSecondary, fontFeatures: const [FontFeature.tabularFigures()]),
                        ),
                      ),
                    ),
                  ),
                  if (d.encrypted) ...[const SizedBox(width: 8), PaperlyTag(context.l10n.tagEncrypted, icon: Icons.lock_outline_rounded, tone: TagTone.success)],
                ],
              ),
            ],
          ),
        ),
        PaperlyIconButton(icon: Icons.search_rounded, tooltip: context.l10n.commonSearch, onPressed: _toggleSearch),
        PaperlyIconButton(
          icon: bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          tooltip: bookmarked ? context.l10n.viewerRemoveBookmark : context.l10n.viewerAddBookmark,
          color: c.brand,
          onPressed: () => ref.read(documentRepositoryProvider).toggleBookmark(widget.docId, _page),
        ),
        PaperlyIconButton(icon: Icons.more_vert_rounded, tooltip: context.l10n.viewerMore, onPressed: _more),
      ],
    );
  }

  Widget _searchBar(PaperlyColors c) {
    final searcher = _searcher;
    final matches = searcher?.matches.length ?? 0;
    final idx = searcher?.currentIndex;
    return Row(
      children: [
        const SizedBox(width: 4),
        PaperlyIconButton(icon: Icons.close_rounded, tooltip: context.l10n.commonClose, onPressed: _toggleSearch),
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
        PaperlyIconButton(icon: Icons.keyboard_arrow_up_rounded, tooltip: context.l10n.viewerPrevMatch, onPressed: matches == 0 ? null : searcher!.goToPrevMatch),
        PaperlyIconButton(icon: Icons.keyboard_arrow_down_rounded, tooltip: context.l10n.viewerNextMatch, onPressed: matches == 0 ? null : searcher!.goToNextMatch),
      ],
    );
  }
}

final _bookmarksProvider = StreamProvider.autoDispose.family<Set<int>, String>((ref, id) => ref.watch(documentRepositoryProvider).watchBookmarks(id).map((l) => {for (final b in l) b.page}));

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
      decoration: BoxDecoration(color: c.glass, borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: PShadow.card(c)),
      child: Column(
        children: [
          Icon(Icons.unfold_more_rounded, size: 18, color: c.textSecondary),
          Text('P. $page', style: PType.labelSm.copyWith(color: c.brand)),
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
  const _ActionDock({required this.onPages, required this.onAnnotate, required this.onSign, required this.onAsk, required this.onShare});
  final VoidCallback onPages;
  final VoidCallback onAnnotate;
  final VoidCallback onSign;
  final VoidCallback onAsk;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    Widget btn(IconData i, String label, VoidCallback f) => Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: f,
          radius: 32,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(i, color: c.textPrimary),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: PType.labelMd.copyWith(color: c.textSecondary, fontWeight: FontWeight.w600),
              ),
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
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: c.glass,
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
                  label: l.viewerAnnotate,
                  excludeSemantics: true,
                  child: Pressable(
                    onTap: onAnnotate,
                    borderRadius: BorderRadius.circular(PRadius.pill),
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      decoration: BoxDecoration(color: c.brandStrong, borderRadius: BorderRadius.circular(PRadius.pill), boxShadow: PShadow.bloom(c)),
                      child: Row(
                        children: [
                          const Icon(Icons.edit_note_rounded, color: Colors.white),
                          const SizedBox(width: 8),
                          Text(l.viewerAnnotate, style: PType.titleMd.copyWith(color: Colors.white)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              btn(Icons.draw_outlined, l.qaSign, onSign),
              btn(Icons.smart_toy_outlined, l.viewerAskAi, onAsk),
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
