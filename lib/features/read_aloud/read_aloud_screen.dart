import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/database/database.dart';
import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/files/document_repository.dart' show SourceType;
import '../../core/ocr/searchable_pdf.dart' show pageTextsWithOcr;
import '../../core/pdf/page_ranges.dart';
import '../../core/tts/audio_export.dart';
import '../../core/tts/sentences.dart';
import '../../core/utilities/l10n_x.dart';
import '../files/document_actions.dart' show shareFiles;
import '../files/save_location.dart';
import '../page_organizer/page_grid.dart';
import '../scan_review/scan_export_screen.dart' show scanOcrProvider;
import '../premium/profile_sheet.dart';
import '../tools/tool_document.dart';
import '../tools/workspace_ui.dart';

const _speeds = [0.75, 1.0, 1.25, 1.5, 2.0];
const _sleepChoices = [0, 15, 30, 60]; // minutes; 0 = off

final _readBookmarksProvider = StreamProvider.autoDispose.family<List<Bookmark>, String>((ref, id) => ref.watch(documentRepositoryProvider).watchBookmarks(id));

/// Stitch "Read aloud" (design_reference/v2/read_aloud.png). Read Aloud with the device's text-to-speech engine: sentence-by-sentence, highlighted on the page; tap the page
/// to jump to a sentence. Voice, speed, pitch, a sleep timer and a page bookmark. Nothing leaves the device. Pages
/// without a text layer point to OCR instead of pretending to read.
class ReadAloudScreen extends StatelessWidget {
  const ReadAloudScreen({super.key, required this.docId, this.initialPage = 0});
  final String docId;
  final int initialPage;
  @override
  Widget build(BuildContext context) => ToolDocument(
    docId: docId,
    builder: (context, doc, password) => PdfDocLoader(
      path: doc.path,
      password: password,
      builder: (context, pdf) => _Reader(pdf: pdf, docId: doc.id, path: doc.path, password: password, title: doc.displayName, initialPage: initialPage.clamp(0, pdf.pages.length - 1)),
    ),
  );
}

class _Reader extends ConsumerStatefulWidget {
  const _Reader({required this.pdf, required this.docId, required this.path, this.password, required this.title, required this.initialPage});
  final PdfDocument pdf;
  final String docId;
  final String path;
  final String? password;
  final String title;
  final int initialPage;
  @override
  ConsumerState<_Reader> createState() => _ReaderState();
}

class _ReaderState extends ConsumerState<_Reader> {
  final _tts = FlutterTts();
  late int _page = widget.initialPage;
  PdfPageText? _text;
  // Scanned pages recognised here (page → text): read at once, no detour through the OCR tool (owner, round 8 #34).
  final _ocrTexts = <int, String>{};
  bool _ocrBusy = false;

  /// What is read on this page: its text layer, else the text OCR found for it in this session.
  String get _fullText {
    final t = _text?.fullText ?? '';
    return t.trim().isNotEmpty ? t : (_ocrTexts[_page] ?? '');
  }
  List<(int, int)> _sentences = const [];
  int _sentence = 0;
  // The word being spoken (absolute offsets in page text). It changes several times a second while reading: only the
  // highlight listens, the screen rebuilds per sentence (round 8 #68).
  final _word = ValueNotifier<(int, int)?>(null);
  bool _playing = false;
  bool _loading = true;
  int _run = 0; // generation: bumps on stop/seek so stale completions are ignored
  double _pitch = 1;
  Map<String, String>? _voice; // chosen engine voice {name, locale}
  Timer? _sleep;
  DateTime? _sleepAt;
  int _sleepMin = 0;
  int _gapMs = 0; // pause between sentences
  bool _keepAwake = true;
  bool _skipMargins = true; // running headers, footers, page numbers
  bool _autoScroll = true;
  bool _pageMode = true; // the page image (default) instead of the live text
  final _exportTexts = <int, String>{}; // page (1-based) → text read for an MP3 export: never extracted / OCR'd twice
  late bool _liveTextTried = hintLearned(context, 'liveText') ?? true; // the live text view was opened once
  final _currentKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    unawaited(WakelockPlus.enabled.then((on) => _wakeBefore = on).catchError((_) => false));
    _tts.awaitSpeakCompletion(true);
    _tts.setProgressHandler((text, start, end, word) {
      if (!mounted || _sentences.isEmpty) return;
      final base = _sentences[_sentence].$1;
      _word.value = (base + start, base + end);
    });
    _loadPage(_page).then((_) => _applyVoiceType());
  }

  /// Whether the screen underneath kept the device awake (the reading view): Read Aloud gives it back as it found it;
  /// disabling it let the reading view time out afterwards (audit 2026-11-21).
  bool _wakeBefore = false;

  void _restoreWake() => unawaited((_wakeBefore ? WakelockPlus.enable() : WakelockPlus.disable()).catchError((_) {}));

  @override
  void dispose() {
    _run++;
    _sleep?.cancel();
    _tts.stop();
    _restoreWake();
    _word.dispose();
    super.dispose();
  }

  /// OCR this page here and read it at once: the text joins the session (Live Text View, playback, MP3 export) and
  /// nothing has to be saved; the OCR cache makes it free the next time. A searchable PDF stays in the OCR tool.
  Future<void> _ocrHere() async {
    final page = _page;
    setState(() => _ocrBusy = true);
    try {
      final got = await pageTextsWithOcr(widget.path, password: widget.password, ocr: ref.read(scanOcrProvider), only: {page});
      if (!mounted || page != _page) return;
      final text = got[page];
      setState(() {
        _ocrTexts[page] = text;
        _sentence = 0;
        _sentences = _fullText.trim().isEmpty ? const [] : splitSentences(_fullText);
      });
      if (text.trim().isEmpty) showPdfNovaSnack(context, context.l10n.readNoText);
    } catch (e) {
      if (mounted) showPdfNovaSnack(context, failureMessage(context.l10n, e));
    } finally {
      if (mounted) setState(() => _ocrBusy = false);
    }
  }

  Future<void> _loadPage(int page, {bool autoplay = false}) async {
    setState(() {
      _loading = true;
      _page = page;
      _sentence = 0;
      _word.value = null;
      // The previous page's sentences go now: "next sentence" during the load indexed them, then a shorter page
      // threw a RangeError (grey screen) and the new page was never read (audit 2026-11-21).
      _text = null;
      _sentences = const [];
    });
    PdfPageText? text;
    try {
      text = await widget.pdf.pages[page].loadStructuredText();
    } catch (_) {
      text = null;
    }
    if (!mounted || page != _page) return; // another page was asked for meanwhile
    setState(() {
      _text = text;
      _sentences = _fullText.trim().isEmpty ? const [] : splitSentences(_fullText);
      _loading = false;
    });
    if (autoplay && _sentences.isNotEmpty) _play();
  }

  String get _preferredLang {
    final code = ref.read(settingsProvider).localeCode ?? Localizations.localeOf(context).languageCode;
    return switch (code) {
      'fr' => 'fr-FR',
      'ar' => 'ar',
      'es' => 'es-ES',
      'de' => 'de-DE',
      'it' => 'it-IT',
      _ => 'en-US',
    };
  }

  Future<void> _play() async {
    if (_sentences.isEmpty) return;
    final run = ++_run;
    setState(() => _playing = true);
    if (_keepAwake) unawaited(WakelockPlus.enable().catchError((_) {}));
    await _tts.setSpeechRate(ref.read(settingsProvider).ttsRate / 2); // plugin doubles it on Android: 0.5 == normal
    await _tts.setPitch(_pitch);
    String? lang;
    while (mounted && run == _run) {
      final (s, e) = _sentences[_sentence];
      final sentence = _fullText.substring(s, e);
      if (_skipMargins && _isMargin((s, e))) {
        if (_sentence < _sentences.length - 1) {
          setState(() => _sentence++);
          continue;
        }
      }
      final want = speechLanguageFor(sentence, _preferredLang);
      if (want != lang) {
        lang = want;
        final ok = await _tts.isLanguageAvailable(want);
        if (ok != true && mounted) showPdfNovaSnack(context, context.l10n.readNoVoice(want));
        await _tts.setLanguage(want);
        final v = _voice;
        if (v != null && (v['locale'] ?? '').toLowerCase().startsWith(want.split('-').first.toLowerCase())) await _tts.setVoice(v);
      }
      await _tts.speak(sentence);
      if (!mounted || run != _run) return;
      if (_gapMs > 0) {
        await Future<void>.delayed(Duration(milliseconds: _gapMs));
        if (!mounted || run != _run) return;
      }
      if (_sentence < _sentences.length - 1) {
        setState(() {
          _sentence++;
          _word.value = null;
        });
      } else if (_page < widget.pdf.pages.length - 1) {
        await _loadPage(_page + 1);
        if (_sentences.isEmpty) break; // next page has no text: stop and say so
      } else {
        break;
      }
    }
    if (mounted && run == _run) _stopUi();
  }

  Future<void> _pause() async {
    _run++;
    await _tts.stop();
    _stopUi();
  }

  void _stopUi() {
    _restoreWake();
    if (mounted) setState(() => _playing = false);
  }

  Future<void> _seek(int sentence) async {
    final wasPlaying = _playing;
    await _pause();
    setState(() {
      _sentence = sentence.clamp(0, _sentences.length - 1);
      _word.value = null;
    });
    if (wasPlaying) _play();
  }

  Future<void> _goPage(int page) async {
    final wasPlaying = _playing;
    await _pause();
    await _loadPage(page, autoplay: wasPlaying);
  }

  /// Settings that the engine only picks up between sentences: restart the current sentence.
  Future<void> _restartIfPlaying() async {
    if (!_playing) return;
    await _pause();
    _play();
  }

  List<Rect> _rectsFor(int start, int end, Size size) {
    final t = _text;
    if (t == null) return const [];
    final page = widget.pdf.pages[_page];
    final out = <Rect>[];
    Rect? line;
    for (var i = start; i < end && i < t.charRects.length; i++) {
      final pr = t.charRects[i];
      if (pr.isEmpty) continue;
      final r = pr.toRect(page: page, scaledPageSize: size);
      if (line != null && (r.center.dy - line.center.dy).abs() < line.height * .6) {
        line = line.expandToInclude(r);
      } else {
        if (line != null) out.add(line);
        line = r;
      }
    }
    if (line != null) out.add(line);
    return out;
  }

  /// Tap on the page: jump to the sentence under the finger.
  void _tapPage(Offset at, Size size) {
    final t = _text;
    if (t == null || _sentences.isEmpty) return;
    final page = widget.pdf.pages[_page];
    for (var i = 0; i < t.charRects.length; i++) {
      final pr = t.charRects[i];
      if (pr.isEmpty || !pr.toRect(page: page, scaledPageSize: size).inflate(3).contains(at)) continue;
      final s = _sentences.indexWhere((x) => i >= x.$1 && i < x.$2);
      if (s >= 0) _seek(s);
      return;
    }
  }

  /// Rough time left on this page at the current speed (about 160 words a minute at 1×).
  int _minutesLeft(double rate) {
    if (_sentences.isEmpty) return 0;
    final words = RegExp(r'\S+').allMatches(_fullText.substring(_sentences[_sentence].$1)).length;
    return (words / (160 * rate)).ceil();
  }

  Future<void> _chooseVoice() async {
    final l = context.l10n;
    final lang = _preferredLang.split('-').first.toLowerCase();
    final voices = await _voicesFor(lang);
    if (!mounted) return;
    // Male / Female only when the engine says which voice is which; otherwise just the voices.
    final gendered = voices.any((v) => v['gender'] != null);
    var type = ref.read(settingsProvider).ttsVoiceType;
    final picked = await showPdfNovaSheet<Map<String, String>>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          final shown = [
            for (final v in voices)
              if (!gendered || type == 'auto' || v['gender'] == type) v,
          ];
          return PdfNovaSheetBody(
            icon: Icons.record_voice_over_outlined,
            title: l.readVoice,
            message: voices.isEmpty ? l.readNoVoices : null,
            child: voices.isEmpty
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (gendered) ...[
                        PdfNovaSegmented<String>(
                          key: const Key('voiceType'),
                          value: type,
                          onChanged: (v) {
                            set(() => type = v);
                            ref.read(settingsProvider.notifier).update((s) => s.copyWith(ttsVoiceType: v));
                          },
                          segments: [(value: 'auto', label: l.readVoiceAuto, icon: null), (value: 'female', label: l.readVoiceFemale, icon: null), (value: 'male', label: l.readVoiceMale, icon: null)],
                        ),
                        const SizedBox(height: 8),
                      ],
                      ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * .45),
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            if (gendered && type == 'auto')
                              ListTile(
                                leading: Icon(_voice == null ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: ctx.pc.brand),
                                title: Text(l.readVoiceDefault),
                                onTap: () => Navigator.pop(ctx, const <String, String>{}),
                              ),
                            for (final v in shown)
                              ListTile(
                                leading: Icon(_voice?['name'] == v['name'] ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: ctx.pc.brand),
                                title: Text(v['name']!, maxLines: 1, overflow: TextOverflow.ellipsis),
                                subtitle: Text([v['locale']!, if (v['gender'] == 'female') l.readVoiceFemale, if (v['gender'] == 'male') l.readVoiceMale].join(' • ')),
                                onTap: () => Navigator.pop(ctx, v),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
    if (picked == null || !mounted) return;
    if (picked.isEmpty) {
      // The system's own voice for the language.
      setState(() => _voice = null);
      await _tts.setLanguage(_preferredLang);
    } else {
      setState(() => _voice = picked);
      await _tts.setVoice({'name': picked['name']!, 'locale': picked['locale']!});
    }
    await _restartIfPlaying();
  }

  /// The engine's voices for a language, with their gender when the engine states it.
  Future<List<Map<String, String>>> _voicesFor(String lang) async {
    try {
      final all = (await _tts.getVoices) as List<dynamic>? ?? const [];
      return [
        for (final v in all)
          if (v is Map && '${v['locale']}'.toLowerCase().startsWith(lang)) {'name': '${v['name']}', 'locale': '${v['locale']}', 'gender': ?voiceGender(v)},
      ]..sort((a, b) => a['name']!.compareTo(b['name']!));
    } catch (_) {
      return const [];
    }
  }

  /// A saved Female / Male preference picks a matching voice when the screen opens (if the engine has one).
  Future<void> _applyVoiceType() async {
    if (!mounted) return;
    final type = ref.read(settingsProvider).ttsVoiceType;
    if (type == 'auto' || _voice != null) return;
    final match = (await _voicesFor(_preferredLang.split('-').first.toLowerCase())).where((v) => v['gender'] == type).firstOrNull;
    if (match == null || !mounted) return;
    setState(() => _voice = match);
    await _tts.setVoice({'name': match['name']!, 'locale': match['locale']!});
  }

  void _setSleep(int minutes) {
    _sleep?.cancel();
    setState(() {
      _sleepMin = minutes;
      _sleep = minutes == 0
          ? null
          : Timer(
              Duration(minutes: minutes),
              () => _pause().then((_) {
                if (mounted) {
                  setState(() {
                    _sleepAt = null;
                    _sleepMin = 0;
                  });
                }
              }),
            );
      _sleepAt = minutes == 0 ? null : DateTime.now().add(Duration(minutes: minutes));
    });
  }

  /// Running headers, footers and bare page numbers: short sentences in the top or bottom 7 % of the page.
  bool _isMargin((int, int) s) {
    final t = _text;
    if (t == null) return false;
    final str = _fullText.substring(s.$1, s.$2).trim();
    if (RegExp(r'^(page|p\.|seite|página|pagina)?\s*\d+(\s*(/|of|de|sur|von|di)\s*\d+)?$', caseSensitive: false).hasMatch(str)) return true;
    if (str.length > 80) return false;
    final page = widget.pdf.pages[_page];
    final rects = _rectsFor(s.$1, s.$2, Size(page.width, page.height));
    return rects.isNotEmpty && rects.every((r) => r.bottom < page.height * .07 || r.top > page.height * .93);
  }

  Widget _card(List<Widget> children, {EdgeInsets padding = const EdgeInsets.all(12)}) {
    final c = context.pc;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(PRadius.sheet), boxShadow: PShadow.card(c)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }

  /// The page's sentences as text: the one being read highlighted (and its word), the others dimmed; tap one to
  /// jump there.
  Widget _textView() {
    final c = context.pc;
    final full = _fullText;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 340),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, s) in _sentences.indexed)
              if (!(_skipMargins && _isMargin(s)))
                Builder(
                  builder: (context) {
                    final str = full.substring(s.$1, s.$2).replaceAll(RegExp(r'\s+'), ' ').trim();
                    final on = i == _sentence;
                    final key = on ? _currentKey : null;
                    Widget sentence((int, int)? w) => on && w != null && w.$1 >= s.$1 && w.$2 <= s.$2
                        ? Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: full.substring(s.$1, w.$1).replaceAll('\n', ' ')),
                                TextSpan(
                                  text: full.substring(w.$1, w.$2),
                                  style: TextStyle(color: Colors.white, backgroundColor: c.brandStrong),
                                ),
                                TextSpan(text: full.substring(w.$2, s.$2).replaceAll('\n', ' ')),
                              ],
                            ),
                            style: PType.bodyLg.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600, height: 1.55),
                          )
                        : Text(
                            str,
                            style: PType.bodyLg.copyWith(
                              color: on ? c.textPrimary : (i < _sentence ? c.brand.withValues(alpha: .7) : c.textSecondary),
                              fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                              height: 1.55,
                            ),
                          );
                    final child = on ? ValueListenableBuilder(valueListenable: _word, builder: (_, w, _) => sentence(w)) : sentence(null);
                    return Padding(
                      key: key,
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(PRadius.sm),
                        onTap: () => _seek(i),
                        child: Container(
                          padding: EdgeInsets.all(on ? 10 : 2),
                          decoration: on
                              ? BoxDecoration(
                                  color: c.brandTint.withValues(alpha: .5),
                                  borderRadius: BorderRadius.circular(PRadius.sm),
                                  border: BorderDirectional(start: BorderSide(color: c.brandStrong, width: 4)),
                                )
                              : null,
                          child: child,
                        ),
                      ),
                    );
                  },
                ),
          ],
        ),
      ),
    );
  }

  Widget _pageView() {
    final c = context.pc;
    final l = context.l10n;
    final page = widget.pdf.pages[_page];
    final current = _sentences.isNotEmpty ? _sentences[_sentence] : null;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 460),
      child: AspectRatio(
        aspectRatio: page.width / page.height,
        child: LayoutBuilder(
          builder: (context, box) {
            final size = Size(box.maxWidth, box.maxHeight);
            return Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: c.border),
                    ),
                    child: PdfPageView(document: widget.pdf, pageNumber: _page + 1, maximumDpi: 200),
                  ),
                ),
                Positioned.fill(
                  child: Semantics(
                    hint: l.readTapHint,
                    child: GestureDetector(behavior: HitTestBehavior.translucent, onTapUp: (d) => _tapPage(d.localPosition, size)),
                  ),
                ),
                if (current != null)
                  for (final r in _rectsFor(current.$1, current.$2, size))
                    Positioned.fromRect(
                      rect: r.inflate(1),
                      child: IgnorePointer(child: ColoredBox(color: c.brand.withValues(alpha: .16))),
                    ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: ValueListenableBuilder(
                      valueListenable: _word,
                      builder: (_, w, _) => Stack(
                        children: [
                          if (w != null)
                            for (final r in _rectsFor(w.$1, w.$2, size))
                              Positioned.fromRect(rect: r.inflate(1.5), child: ColoredBox(color: const Color(0xFFFDE047).withValues(alpha: .55))),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final rate = ref.watch(settingsProvider).ttsRate;
    final hasText = _sentences.isNotEmpty;
    final marked = (ref.watch(_readBookmarksProvider(widget.docId)).value ?? const <Bookmark>[]).any((b) => b.page == _page + 1);
    final left = _minutesLeft(rate);
    final pages = widget.pdf.pages.length;
    if (_autoScroll && _playing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _currentKey.currentContext;
        if (ctx != null && mounted) Scrollable.ensureVisible(ctx, duration: PMotion.of(ctx, PMotion.base), alignment: .3);
      });
    }
    final rateLabel = '${'$rate'.replaceAll('.0', '')}×';
    return Scaffold(
      appBar: PdfNovaFlowHeader(
        title: l.toolReadAloud,
        overline: l.catRead,
        actions: [PdfNovaProfileButton(tooltip: l.profileTooltip, onTap: () => showProfileSheet(context, ref))],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.card,
          border: Border(top: BorderSide(color: c.outlineVariant.withValues(alpha: .3))),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(PSpace.margin, 10, PSpace.margin, 10),
            child: Row(
              children: [
                Expanded(
                  child: PopupMenuButton<int>(
                    tooltip: l.readSleepTimer,
                    initialValue: _sleepAt == null ? 0 : _sleepMin,
                    onSelected: _setSleep,
                    itemBuilder: (_) => [for (final m in _sleepChoices) PopupMenuItem(value: m, child: Text(m == 0 ? l.readSleepOff : l.readSleepMinutes(m)))],
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(color: c.surfaceContainer, borderRadius: BorderRadius.circular(PRadius.card)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bedtime_outlined, size: 20, color: c.brandInk),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(_sleepAt == null ? l.readSleepTimer : l.readSleepAt(TimeOfDay.fromDateTime(_sleepAt!).format(context)), style: PType.titleSm.copyWith(color: c.brandInk)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Semantics(
                  button: true,
                  label: l.tocBookmarkPage,
                  child: Material(
                    color: marked ? c.brandTint : c.surfaceContainer,
                    borderRadius: BorderRadius.circular(PRadius.card),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(PRadius.card),
                      onTap: () => ref.read(documentRepositoryProvider).toggleBookmark(widget.docId, _page + 1),
                      child: SizedBox(width: 48, height: 48, child: Icon(marked ? Icons.bookmark_rounded : Icons.bookmark_add_outlined, color: c.brandInk)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: PdfNovaBackdrop(
        style: DecorStyle.workflow,
        child: MoreBelowHint(
          hintKey: 'read_aloud',
          child: ListView(
            padding: const EdgeInsets.all(PSpace.margin),
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sheet)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(color: c.brandTint, borderRadius: BorderRadius.circular(PRadius.sm)),
                          child: Icon(_playing ? Icons.graphic_eq_rounded : Icons.pause_rounded, size: 18, color: c.brandInk),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '● ${(_playing ? l.readPlaying : l.readPaused).toUpperCase()} • $rateLabel',
                                style: PType.labelSm.copyWith(color: _playing ? c.successOn : c.textSecondary, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PType.titleSm.copyWith(color: c.textPrimary),
                              ),
                            ],
                          ),
                        ),
                        if (hasText)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(l.readRemaining, style: PType.labelSm.copyWith(color: c.textSecondary)),
                              Text(l.readMinutesShort(left), style: PType.titleSm.copyWith(color: c.brandInk)),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        StitchPill(l.commonPageOf(_page + 1, pages), color: c.textPrimary, background: c.card),
                        const SizedBox(width: 8),
                        if (hasText)
                          Expanded(
                            child: Text(l.readSentenceOf(_sentence + 1, _sentences.length), style: PType.bodySm.copyWith(color: c.textSecondary)),
                          )
                        else
                          const Spacer(),
                        Icon(Icons.headphones_rounded, size: 14, color: c.brandInk),
                        const SizedBox(width: 4),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 120),
                          child: Text(
                            _voice?['name'] ?? l.readVoiceDefault,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: PSpace.md),
              _card([
                Row(
                  children: [
                    Icon(_pageMode ? Icons.description_outlined : Icons.menu_book_outlined, size: 18, color: c.brandInk),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text((_pageMode ? l.readPageView : l.readSyncView).toUpperCase(), style: PType.sectionHeader.copyWith(color: c.textSecondary)),
                    ),
                    StitchPill(l.readTapToJump, icon: Icons.touch_app_outlined),
                  ],
                ),
                const SizedBox(height: 10),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.all(PSpace.md),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (!hasText)
                  Column(
                    children: [
                      Text(
                        l.readNoText,
                        textAlign: TextAlign.center,
                        style: PType.bodyMd.copyWith(color: c.textSecondary),
                      ),
                      const SizedBox(height: PSpace.sm),
                      if (_ocrBusy)
                        const Padding(padding: EdgeInsets.all(PSpace.sm), child: Center(child: CircularProgressIndicator()))
                      else
                        PdfNovaSecondaryButton(key: const Key('read-ocr-here'), label: l.toolOcr, icon: Icons.document_scanner_outlined, onPressed: _ocrHere),
                    ],
                  )
                else
                  Semantics(liveRegion: true, child: RepaintBoundary(key: const Key('read-view'), child: _pageMode ? Center(child: _pageView()) : _textView())),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.auto_stories_outlined, size: 14, color: c.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(_autoScroll ? l.readAutoScrollOn : l.readAutoScrollOff, style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ),
                    _Nudge(
                      key: const Key('liveTextNudge'),
                      active: _pageMode && !_liveTextTried,
                      child: TextButton.icon(
                        onPressed: () {
                          if (_pageMode && !_liveTextTried) {
                            _liveTextTried = true;
                            learnHint(context, 'liveText');
                          }
                          setState(() => _pageMode = !_pageMode);
                        },
                        icon: Icon(_pageMode ? Icons.notes_rounded : Icons.open_in_full_rounded, size: 14),
                        label: Text(_pageMode ? l.readSyncView : l.readPageView),
                      ),
                    ),
                  ],
                ),
              ]),
              const SizedBox(height: PSpace.md),
              _card([
                if (hasText) ...[
                  Row(
                    children: [
                      Text(
                        l.readSentenceShort(_sentence + 1),
                        style: PType.labelSm.copyWith(color: c.brandInk, fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Text(l.readMinutesShort(left), style: PType.labelSm.copyWith(color: c.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // One bar per sentence (height from its length); the read part is filled. Tap to jump there.
                  LayoutBuilder(
                    builder: (context, box) {
                      final n = _sentences.length;
                      final maxLen = _sentences.fold<int>(1, (m, s) => s.$2 - s.$1 > m ? s.$2 - s.$1 : m);
                      final bars = n.clamp(1, 48);
                      return GestureDetector(
                        onTapUp: (d) => _seek(((d.localPosition.dx / box.maxWidth) * n).floor().clamp(0, n - 1)),
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.sm)),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              for (var b = 0; b < bars; b++)
                                Builder(
                                  builder: (context) {
                                    final i = (b * n / bars).floor();
                                    final s = _sentences[i];
                                    return Expanded(
                                      child: Center(
                                        child: Container(
                                          width: 3,
                                          height: 8 + 22 * (s.$2 - s.$1) / maxLen,
                                          decoration: BoxDecoration(color: i <= _sentence ? c.brandStrong : c.outlineVariant, borderRadius: BorderRadius.circular(2)),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    PdfNovaIconButton(icon: Icons.first_page_rounded, tooltip: l.editPrevPage, onPressed: _page > 0 ? () => _goPage(_page - 1) : null),
                    PdfNovaIconButton(icon: Icons.skip_previous_rounded, tooltip: l.readPrevSentence, onPressed: hasText && _sentence > 0 ? () => _seek(_sentence - 1) : null),
                    PdfNovaIconButton(
                      icon: _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      tooltip: _playing ? l.readPause : l.readPlay,
                      filled: true,
                      size: 64,
                      onPressed: hasText ? (_playing ? _pause : _play) : null,
                    ),
                    PdfNovaIconButton(icon: Icons.skip_next_rounded, tooltip: l.readNextSentence, onPressed: hasText && _sentence < _sentences.length - 1 ? () => _seek(_sentence + 1) : null),
                    PdfNovaIconButton(icon: Icons.last_page_rounded, tooltip: l.editNextPage, onPressed: _page < pages - 1 ? () => _goPage(_page + 1) : null),
                  ],
                ),
              ]),
              const SizedBox(height: PSpace.md),
              _card([
                Row(
                  children: [
                    Expanded(
                      child: Text(l.readVoiceSpeed, style: PType.titleMd.copyWith(color: c.textPrimary)),
                    ),
                    Icon(Icons.tune_rounded, size: 20, color: c.brandInk),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: c.container, borderRadius: BorderRadius.circular(PRadius.card)),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: c.brandStrong,
                        child: const Icon(Icons.record_voice_over_outlined, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _voice?['name'] ?? l.readVoiceDefault,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: PType.titleSm.copyWith(color: c.textPrimary),
                            ),
                            Text('${_voice?['locale'] ?? _preferredLang} • ${l.readDeviceVoice}', style: PType.bodySm.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      StitchSmallButton(label: l.convertChange, onPressed: _chooseVoice),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(l.readSpeed, style: PType.titleSm.copyWith(color: c.textPrimary)),
                    ),
                    Text(
                      rateLabel,
                      style: PType.labelMd.copyWith(color: c.brandInk, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final (i, sp) in _speeds.indexed) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: Material(
                          color: (rate - sp).abs() < .01 ? c.brandStrong : c.surfaceContainer,
                          borderRadius: BorderRadius.circular(PRadius.sm),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(PRadius.sm),
                            onTap: () async {
                              ref.read(settingsProvider.notifier).update((s) => s.copyWith(ttsRate: sp));
                              await _restartIfPlaying();
                            },
                            child: SizedBox(
                              height: 36,
                              child: Center(
                                child: PdfNovaFitText(
                                  '${sp}x'.replaceAll('.0x', 'x'),
                                  style: PType.labelMd.copyWith(color: (rate - sp).abs() < .01 ? Colors.white : c.textSecondary, fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(l.readPitch, style: PType.labelMd.copyWith(color: c.textSecondary)),
                      ),
                      Text(
                        '${(_pitch * 100).round()}%',
                        style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                Slider(value: _pitch, min: .5, max: 2, divisions: 15, onChanged: (v) => setState(() => _pitch = v), onChangeEnd: (_) => _restartIfPlaying()),
                Row(
                  children: [
                    Expanded(
                      child: Text(l.readPauseBetween, style: PType.labelMd.copyWith(color: c.textSecondary)),
                    ),
                    Text(
                      '$_gapMs ms',
                      style: PType.labelMd.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                Slider(value: _gapMs.toDouble(), min: 0, max: 1500, divisions: 15, onChanged: (v) => setState(() => _gapMs = v.round())),
              ]),
              const SizedBox(height: PSpace.md),
              _card([
                Row(
                  children: [
                    Icon(Icons.smart_toy_outlined, size: 20, color: c.brandInk),
                    const SizedBox(width: 8),
                    Text(l.readEnhancements, style: PType.titleMd.copyWith(color: c.textPrimary)),
                  ],
                ),
                const SizedBox(height: 8),
                for (final (icon, t, sub, v, on) in [
                  (Icons.screen_lock_portrait_outlined, l.readKeepAwake, l.readKeepAwakeSub, _keepAwake, (bool v) => setState(() => _keepAwake = v)),
                  (Icons.filter_list_off_rounded, l.readSkipMargins, l.readSkipMarginsSub, _skipMargins, (bool v) => setState(() => _skipMargins = v)),
                  (Icons.auto_stories_outlined, l.readAutoScroll, l.readAutoScrollSub, _autoScroll, (bool v) => setState(() => _autoScroll = v)),
                ])
                  InkWell(
                    onTap: () => on(!v),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Icon(icon, size: 22, color: c.textSecondary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t, style: PType.titleSm.copyWith(color: c.textPrimary)),
                                Text(sub, style: PType.bodySm.copyWith(color: c.textSecondary)),
                              ],
                            ),
                          ),
                          Checkbox(value: v, onChanged: (x) => on(x ?? false)),
                        ],
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: PSpace.md),
              PdfNovaSecondaryButton(key: const Key('exportMp3'), label: l.readExportMp3, icon: Icons.audio_file_outlined, onPressed: _exportMp3),
            ],
          ),
        ),
      ),
    );
  }

  /// Export as MP3: the chosen pages (text layer, or OCR for scanned pages) are spoken by the phone's voice engine
  /// with the current voice / speed / pitch, encoded to MP3 part by part, previewed, then saved and shared.
  Future<void> _exportMp3() async {
    final l = context.l10n;
    await _pause();
    if (!mounted) return;
    var scope = 0; // 0 this page, 1 all pages, 2 range
    final range = TextEditingController();
    String? status, eta;
    (int, int)? progress;
    File? out;
    var running = false;
    var cancel = false;
    var playing = false;
    var position = 0, duration = 0;
    Timer? ticker;
    final pages = widget.pdf.pages.length;

    var closed = false; // the sheet is gone (a swipe-down closes it even while PopScope blocks Back)
    Future<void> generate(StateSetter sheetSet) async {
      void set(VoidCallback f) {
        if (!closed) sheetSet(f);
      }

      List<int> chosen;
      try {
        chosen = switch (scope) {
          0 => [_page + 1],
          1 => [for (var i = 1; i <= pages; i++) i],
          _ => parsePageSelection(range.text, pages),
        };
      } on FormatException {
        set(() => status = l.rangeSyntax);
        return;
      }
      set(() {
        running = true;
        cancel = false;
        status = null;
        eta = null;
        progress = null;
        out = null;
      });
      try {
        // Page texts: the text layer, or OCR on this phone for scanned pages — only the chosen pages, and each
        // page once per session (a second export reuses them).
        if (_fullText.trim().isNotEmpty) _exportTexts[_page + 1] = _fullText;
        final missing = {
          for (final n in chosen)
            if (!_exportTexts.containsKey(n)) n - 1,
        };
        if (missing.isNotEmpty) {
          final got = await pageTextsWithOcr(
            widget.path,
            password: widget.password,
            ocr: ref.read(scanOcrProvider),
            only: missing,
            onOcr: (d, t) => set(() => status = l.readExportReading(d, t)),
            isCancelled: () => cancel || closed || !mounted,
          );
          for (final i in missing) {
            _exportTexts[i + 1] = got[i];
          }
        }
        final texts = [
          for (final n in chosen)
            if ((_exportTexts[n] ?? '').trim().isNotEmpty) _exportTexts[n]!,
        ];
        if (texts.isEmpty) {
          set(() => status = l.readExportNoText);
          return;
        }
        final dir = await ref.read(documentRepositoryProvider).workDir();
        final file = File('${dir.path}/read_aloud_${DateTime.now().millisecondsSinceEpoch}.mp3');
        final rate = ref.read(settingsProvider).ttsRate;
        final started = DateTime.now();
        DateTime? firstDone; // when the first section was written
        await exportSpeechMp3(
          parts: texts,
          out: file,
          provider: DeviceTtsAudioProvider(_tts),
          languageFor: (t) => speechLanguageFor(t, _preferredLang),
          voice: _voice,
          rate: rate,
          pitch: _pitch,
          onProgress: (d, t) => set(() {
            progress = (d, t);
            status = l.readExportSections(d, t);
            // Remaining time: the pace since the start counts the pipeline's warm-up (too high early on), the pace
            // since the first finished section counts sections that finish in bursts (too low early on): their
            // mean.
            final now = DateTime.now();
            if (d == 1) firstDone = now;
            final from = firstDone;
            final left = from == null || d < 2 ? null : (now.difference(started).inMilliseconds / d + now.difference(from).inMilliseconds / (d - 1)) / 2 * (t - d) / 1000;
            eta = left == null || d >= t ? null : (left < 60 ? l.readExportEtaSec(math.max(5, (left / 5).ceil() * 5)) : l.readExportEtaMin((left / 60).ceil()));
          }),
          cancelled: () => cancel || closed || !mounted,
        );
        if (closed) {
          if (await file.exists()) await file.delete();
          return;
        }
        final st = await AudioPreview.play(file.path);
        await AudioPreview.pause();
        set(() {
          out = file;
          duration = (st['duration'] as int?) ?? 0;
          status = l.readExportReady(_clock(duration), formatBytes(file.lengthSync()));
        });
      } catch (e) {
        if (!cancel) set(() => status = l.readExportFailed);
      } finally {
        set(() {
          running = false;
          eta = null;
        });
      }
    }

    await showPdfNovaSheet<void>(
      context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) {
          final c = ctx.pc;
          Future<void> toggle() async {
            final f = out;
            if (f == null) return;
            final st = playing ? await AudioPreview.pause() : (position > 0 ? await AudioPreview.resume() : await AudioPreview.play(f.path));
            ticker?.cancel();
            set(() => playing = st['playing'] == true);
            if (playing) {
              ticker = Timer.periodic(const Duration(milliseconds: 400), (_) async {
                final s = await AudioPreview.state();
                if (!ctx.mounted) return ticker?.cancel();
                set(() {
                  position = (s['position'] as int?) ?? 0;
                  duration = (s['duration'] as int?) ?? duration;
                  playing = s['playing'] == true;
                });
                if (!playing) ticker?.cancel();
              });
            }
          }

          return PopScope(
            canPop: !running,
            child: PdfNovaSheetBody(
              icon: Icons.audio_file_outlined,
              title: l.readExportTitle,
              message: l.readExportBody,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PdfNovaSegmented<int>(
                    value: scope,
                    onChanged: running ? (_) {} : (v) => set(() => scope = v),
                    segments: [(value: 0, label: l.readExportThisPage, icon: null), (value: 1, label: l.readExportAll, icon: null), (value: 2, label: l.readExportRange, icon: null)],
                  ),
                  if (scope == 2) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: range,
                      enabled: !running,
                      keyboardType: TextInputType.visiblePassword,
                      decoration: InputDecoration(labelText: l.splitRangesLabel, hintText: '1-3, 5'),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.record_voice_over_outlined, size: 16, color: c.textSecondary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${_voice?['name'] ?? l.readVoiceDefault} · ${'${ref.read(settingsProvider).ttsRate}'.replaceAll('.0', '')}×',
                          style: PType.labelMd.copyWith(color: c.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  if (!running && out == null) ...[
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.schedule_rounded, size: 16, color: c.textTertiary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(l.readExportNote, style: PType.labelSm.copyWith(color: c.textTertiary)),
                        ),
                      ],
                    ),
                  ],
                  if (running) ...[const SizedBox(height: 10), LinearProgressIndicator(value: progress == null || progress!.$1 == 0 ? null : progress!.$1 / progress!.$2)],
                  if (running && eta != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      eta!,
                      key: const Key('mp3Eta'),
                      style: PType.labelSm.copyWith(color: c.textSecondary),
                    ),
                  ],
                  if (status != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      status!,
                      key: const Key('mp3Status'),
                      style: PType.bodySm.copyWith(color: c.textPrimary),
                    ),
                  ],
                  if (out != null && !running) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        IconButton.filled(
                          key: const Key('mp3Play'),
                          tooltip: playing ? l.readPreviewPause : l.readPreviewPlay,
                          onPressed: toggle,
                          icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                        ),
                        Expanded(
                          child: Slider(
                            value: duration == 0 ? 0 : (position / duration).clamp(0.0, 1.0),
                            onChanged: (v) async {
                              final ms = (v * duration).round();
                              await AudioPreview.seek(ms);
                              set(() => position = ms);
                            },
                          ),
                        ),
                        Text(_clock(position), style: PType.labelSm.copyWith(color: c.textSecondary)),
                      ],
                    ),
                  ],
                ],
              ),
              primary: out != null && !running
                  ? PdfNovaPrimaryButton(
                      key: const Key('mp3Save'),
                      label: l.readExportSave,
                      icon: Icons.save_alt_rounded,
                      onPressed: () async {
                        final f = out!;
                        await AudioPreview.stop();
                        ticker?.cancel();
                        final repo = ref.read(documentRepositoryProvider);
                        final doc = await repo.importFile(
                          f,
                          displayName: '${widget.title.replaceFirst(RegExp(r'\.pdf$', caseSensitive: false), '')}.mp3',
                          sourceType: SourceType.converted,
                          dedupe: false,
                        );
                        await f.delete().catchError((_) => f);
                        if (!ctx.mounted) return;
                        final savedTo = await publishSaved(ctx, ref, [doc]);
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(savedTo == null ? l.savedOk : l.successSavedTo(savedTo.shown)),
                            action: SnackBarAction(label: l.commonShare, onPressed: () => shareFiles(context, [doc.path])),
                            persist: false, // closes on its own despite the action
                          ),
                        );
                      },
                    )
                  : PdfNovaPrimaryButton(key: const Key('mp3Generate'), label: l.readExportGenerate, icon: Icons.graphic_eq_rounded, loading: running, onPressed: running ? null : () => generate(set)),
              secondary: running ? PdfNovaSecondaryButton(label: l.commonCancel, onPressed: () => set(() => cancel = true)) : null,
            ),
          );
        },
      ),
    );
    closed = true;
    ticker?.cancel();
    await AudioPreview.stop().catchError((_) {});
    range.dispose();
    final left = out;
    if (left != null && await left.exists()) await left.delete();
  }

  static String _clock(int ms) {
    final s = ms ~/ 1000;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }
}

/// Draws the eye to an option the user has not tried yet, in the "More options below" motion language: while
/// [active] the button is a primary control (red, white label) and a soft light sweeps across it with a barely
/// visible lift, three times, then it rests (still red). Once tried, the red eases back to the plain text button
/// for good. No bounce; nothing moves with reduced motion.
class _Nudge extends StatefulWidget {
  const _Nudge({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  State<_Nudge> createState() => _NudgeState();
}

class _NudgeState extends State<_Nudge> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800));

  void _sync() {
    if (widget.active && !MediaQuery.disableAnimationsOf(context)) {
      if (!_c.isAnimating) _c.repeat(count: 3);
    } else {
      _c.reset();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_Nudge old) {
    super.didUpdateWidget(old);
    if (old.active != widget.active) _sync();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.pc;
    final on = widget.active;
    final button = on
        ? TextButtonTheme(
            data: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: c.brandOn, overlayColor: Colors.white),
            ),
            child: widget.child,
          )
        : widget.child;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        // The sweep takes the first 45 % of each cycle; the rest is still.
        final s = (_c.value / .45).clamp(0.0, 1.0);
        final sweeping = on && s > 0 && s < 1;
        return Transform.scale(
          scale: sweeping ? 1 + .035 * math.sin(math.pi * s) : 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: on ? c.brandStrong : c.brandStrong.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(PRadius.pill),
              border: Border.all(color: on ? c.brandStrong : c.border.withValues(alpha: 0)),
              boxShadow: on ? [BoxShadow(color: c.brandStrong.withValues(alpha: .28), blurRadius: 12, offset: const Offset(0, 4), spreadRadius: -3)] : const [],
            ),
            child: Stack(
              children: [
                child!,
                if (sweeping)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Align(
                        alignment: Alignment(-2.6 + 5.2 * Curves.easeInOutSine.transform(s), 0),
                        child: FractionallySizedBox(
                          widthFactor: .4,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: .32), Colors.white.withValues(alpha: 0)])),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
      child: button,
    );
  }
}
