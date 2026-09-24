import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/design_system/design_system.dart';
import '../../core/providers.dart';
import '../../core/tts/sentences.dart';
import '../../core/utilities/l10n_x.dart';
import '../page_organizer/page_grid.dart';
import '../tools/tool_document.dart';

const _speeds = [0.75, 1.0, 1.25, 1.5, 2.0];

/// Read Aloud with the device's text-to-speech engine: sentence-by-sentence, highlighted on the page.
/// Nothing leaves the device. Pages without a text layer point to OCR instead of pretending to read.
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
      builder: (context, pdf) => _Reader(pdf: pdf, docId: doc.id, title: doc.displayName, initialPage: initialPage.clamp(0, pdf.pages.length - 1)),
    ),
  );
}

class _Reader extends ConsumerStatefulWidget {
  const _Reader({required this.pdf, required this.docId, required this.title, required this.initialPage});
  final PdfDocument pdf;
  final String docId;
  final String title;
  final int initialPage;
  @override
  ConsumerState<_Reader> createState() => _ReaderState();
}

class _ReaderState extends ConsumerState<_Reader> {
  final _tts = FlutterTts();
  late int _page = widget.initialPage;
  PdfPageText? _text;
  List<(int, int)> _sentences = const [];
  int _sentence = 0;
  (int, int)? _word; // absolute offsets in page text
  bool _playing = false;
  bool _loading = true;
  int _run = 0; // generation: bumps on stop/seek so stale completions are ignored

  @override
  void initState() {
    super.initState();
    _tts.awaitSpeakCompletion(true);
    _tts.setProgressHandler((text, start, end, word) {
      if (!mounted || _sentences.isEmpty) return;
      final base = _sentences[_sentence].$1;
      setState(() => _word = (base + start, base + end));
    });
    _loadPage(_page);
  }

  @override
  void dispose() {
    _run++;
    _tts.stop();
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> _loadPage(int page, {bool autoplay = false}) async {
    setState(() {
      _loading = true;
      _page = page;
      _sentence = 0;
      _word = null;
    });
    PdfPageText? text;
    try {
      text = await widget.pdf.pages[page].loadStructuredText();
    } catch (_) {
      text = null;
    }
    if (!mounted) return;
    setState(() {
      _text = text;
      _sentences = text == null ? const [] : splitSentences(text.fullText);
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
    unawaited(WakelockPlus.enable());
    await _tts.setSpeechRate(ref.read(settingsProvider).ttsRate / 2); // plugin doubles it on Android: 0.5 == normal
    String? lang;
    while (mounted && run == _run) {
      final (s, e) = _sentences[_sentence];
      final sentence = _text!.fullText.substring(s, e);
      final want = speechLanguageFor(sentence, _preferredLang);
      if (want != lang) {
        lang = want;
        final ok = await _tts.isLanguageAvailable(want);
        if (ok != true && mounted) showPaperlySnack(context, context.l10n.readNoVoice(want));
        await _tts.setLanguage(want);
      }
      await _tts.speak(sentence);
      if (!mounted || run != _run) return;
      if (_sentence < _sentences.length - 1) {
        setState(() {
          _sentence++;
          _word = null;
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
    WakelockPlus.disable();
    if (mounted) setState(() => _playing = false);
  }

  Future<void> _seek(int sentence) async {
    final wasPlaying = _playing;
    await _pause();
    setState(() {
      _sentence = sentence.clamp(0, _sentences.length - 1);
      _word = null;
    });
    if (wasPlaying) _play();
  }

  Future<void> _goPage(int page) async {
    final wasPlaying = _playing;
    await _pause();
    await _loadPage(page, autoplay: wasPlaying);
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

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.pc;
    final rate = ref.watch(settingsProvider).ttsRate;
    final page = widget.pdf.pages[_page];
    final hasText = _sentences.isNotEmpty;
    final current = hasText ? _sentences[_sentence] : null;
    return Scaffold(
      appBar: PaperlyFlowHeader(
        title: l.toolReadAloud,
        subtitle: Text(
          '${widget.title} • ${l.commonPageOf(_page + 1, widget.pdf.pages.length)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: PType.bodySm.copyWith(color: c.textSecondary),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(PSpace.md),
              child: Center(
                child: AspectRatio(
                  aspectRatio: page.width / page.height,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final size = Size(box.maxWidth, box.maxHeight);
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(color: Colors.white, boxShadow: PShadow.modal(c)),
                              child: PdfPageView(document: widget.pdf, pageNumber: _page + 1, maximumDpi: 200),
                            ),
                          ),
                          if (current != null)
                            for (final r in _rectsFor(current.$1, current.$2, size))
                              Positioned.fromRect(
                                rect: r.inflate(1),
                                child: IgnorePointer(child: ColoredBox(color: c.brand.withValues(alpha: .16))),
                              ),
                          if (_word != null)
                            for (final r in _rectsFor(_word!.$1, _word!.$2, size))
                              Positioned.fromRect(
                                rect: r.inflate(1.5),
                                child: IgnorePointer(child: ColoredBox(color: const Color(0xFFFDE047).withValues(alpha: .55))),
                              ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(PSpace.md, PSpace.md, PSpace.md, PSpace.sm),
            decoration: BoxDecoration(
              color: c.card,
              boxShadow: PShadow.modal(c),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(PRadius.sheet)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                        PaperlySecondaryButton(label: l.toolOcr, icon: Icons.document_scanner_outlined, onPressed: () => context.push('/ocr?doc=${widget.docId}&searchable=1')),
                      ],
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 96),
                      child: SingleChildScrollView(
                        child: Semantics(liveRegion: true, child: Text(_text!.fullText.substring(current!.$1, current.$2), style: PType.bodyLg.copyWith(height: 1.45))),
                      ),
                    ),
                  const SizedBox(height: PSpace.sm),
                  if (hasText)
                    Text(
                      l.readSentenceOf(_sentence + 1, _sentences.length),
                      textAlign: TextAlign.center,
                      style: PType.labelMd.copyWith(color: c.textTertiary),
                    ),
                  const SizedBox(height: PSpace.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      PaperlyIconButton(icon: Icons.first_page_rounded, tooltip: l.editPrevPage, onPressed: _page > 0 ? () => _goPage(_page - 1) : null),
                      PaperlyIconButton(icon: Icons.skip_previous_rounded, tooltip: l.readPrevSentence, onPressed: hasText && _sentence > 0 ? () => _seek(_sentence - 1) : null),
                      PaperlyIconButton(
                        icon: _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        tooltip: _playing ? l.readPause : l.readPlay,
                        filled: true,
                        size: 64,
                        onPressed: hasText ? (_playing ? _pause : _play) : null,
                      ),
                      PaperlyIconButton(icon: Icons.skip_next_rounded, tooltip: l.readNextSentence, onPressed: hasText && _sentence < _sentences.length - 1 ? () => _seek(_sentence + 1) : null),
                      PaperlyIconButton(icon: Icons.last_page_rounded, tooltip: l.editNextPage, onPressed: _page < widget.pdf.pages.length - 1 ? () => _goPage(_page + 1) : null),
                    ],
                  ),
                  const SizedBox(height: PSpace.sm),
                  SizedBox(
                    height: 44,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.speed_rounded, size: 18, color: c.textSecondary),
                          const SizedBox(width: 8),
                          for (final sp in _speeds)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: PaperlyFilterChip(
                                label: '${sp}x'.replaceAll('.0x', 'x'),
                                selected: (rate - sp).abs() < .01,
                                onTap: () async {
                                  ref.read(settingsProvider.notifier).update((s) => s.copyWith(ttsRate: sp));
                                  if (_playing) {
                                    await _pause();
                                    _play();
                                  }
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
