import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../config/app_config.dart';

/// The PDF NOVA mark: the red sheets from the approved wordmark (assets/branding/logo.png, cut by
/// tool/branding/make_logo.py, which also writes the wordmarks and launcher icons from the same artwork).
class PdfNovaBrandMark extends StatelessWidget {
  const PdfNovaBrandMark({super.key, this.size = 40});

  final double size;

  static const _logo = AssetImage('assets/branding/logo.png');

  @override
  Widget build(BuildContext context) {
    final px = (size * (MediaQuery.maybeDevicePixelRatioOf(context) ?? 2)).round().clamp(32, 512);
    return Semantics(
      label: AppConfig.appName,
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: Image(
          image: ResizeImage(_logo, width: px),
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

/// The full "PDF NOVA" wordmark, light or dark artwork to match the current theme ("PDF" is dark or white).
class PdfNovaLogo extends StatelessWidget {
  const PdfNovaLogo({super.key, this.height = 48});

  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final px = (height * 3 * (MediaQuery.maybeDevicePixelRatioOf(context) ?? 2)).round().clamp(64, 1200);
    return Semantics(
      label: AppConfig.appName,
      image: true,
      child: SizedBox(
        height: height,
        child: Image(
          image: ResizeImage(AssetImage('assets/branding/logo_${dark ? 'dark' : 'light'}.png'), width: px),
          filterQuality: FilterQuality.medium,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// Four-point star centred on the origin (the ✦ used by the Upgrade button).
Path sparklePath(double r) {
  final path = Path();
  for (var k = 0; k < 8; k++) {
    final a = -math.pi / 2 + k * math.pi / 4;
    final rr = k.isEven ? r : r * .28;
    final pt = Offset(math.cos(a) * rr, math.sin(a) * rr);
    k == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
  }
  return path..close();
}

/// Cold-start intro over the first screen: the light or dark intro video (the resolved app theme, read once), muted,
/// no controls, covering the whole physical screen edge to edge (status bar, cutout and navigation area included;
/// transparent system bars while it plays): scaled like BoxFit.cover around the centre, so a tall phone crops only
/// the decorative sides, never the logo ([introLogoSafe]); its edge colour = the native splash colour.
/// The assets are already cut to 00:00-00:02.75 with no audio track (owner, round 9 #19); at the end the last frame
/// holds while a short crossfade reveals the app, so the app is reached at 2.75 s + 280 ms at the very latest. If the
/// video can't start, the plain background fades straight into the app. Tapping skips it. It plays once per cold
/// start: the app shell keeps the "done" flag above the navigator, so navigation, theme changes and resume never
/// bring it back.
class PdfNovaVideoIntro extends StatefulWidget {
  const PdfNovaVideoIntro({super.key, required this.onDone});
  final VoidCallback onDone;

  static const length = Duration(milliseconds: 2750);

  /// Crossfade from the last frame into the app.
  static const fade = Duration(milliseconds: 280);

  /// The videos' edge colours (also the native splash colours in pubspec.yaml).
  static const lightBackground = Color(0xFFDEE0E6);
  static const darkBackground = Color(0xFF01040D);

  /// The final logo's horizontal extent in the 720 × 1280 videos, as a fraction of their width (x 80…640 px).
  /// BoxFit.cover keeps it whole up to a 20:9 screen (only ~9 % of each side is cropped there).
  static const introLogoSafe = (left: 80 / 720, right: 640 / 720);

  @override
  State<PdfNovaVideoIntro> createState() => _PdfNovaVideoIntroState();
}

class _PdfNovaVideoIntroState extends State<PdfNovaVideoIntro> with SingleTickerProviderStateMixin {
  late final _out = AnimationController(vsync: this, duration: PdfNovaVideoIntro.fade);
  VideoPlayerController? _video;
  Timer? _guard;
  bool _dark = false;
  bool _showing = false; // the player is ready (before that the plain background shows: no empty texture)

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_video != null || _out.value > 0) return;
    _dark = Theme.of(context).brightness == Brightness.dark;
    final video = _video = VideoPlayerController.asset(
      'assets/intro/intro_${_dark ? 'dark' : 'light'}.mp4',
      videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true), // never takes audio focus from the user's music
    );
    // Not ready within the intro's own length (missing codec, a very slow first launch): don't keep the user waiting
    // on a blank screen.
    _guard = Timer(PdfNovaVideoIntro.length, () => _fail('timeout'));
    video
        .initialize()
        .then((_) async {
          if (!mounted || _out.value > 0) return;
          await video.setVolume(0);
          video.addListener(_tick);
          await video.play();
          if (!mounted || _out.value > 0) return;
          // initialize() completes once the player is ready, i.e. frame 0 is decoded: show it now (polling the
          // position would only report it ~500 ms later and hide the start of the animation).
          setState(() => _showing = true);
          _guard?.cancel();
          // Wall-clock backstop in case playback stalls: the crossfade into the app starts at 2.75 s at the latest.
          _guard = Timer(PdfNovaVideoIntro.length, _finish);
        })
        .catchError((Object e) => _fail(e));
  }

  void _tick() {
    final v = _video!.value;
    if (v.hasError) return _fail(v.errorDescription);
    if (v.isCompleted || v.position >= PdfNovaVideoIntro.length) _finish();
  }

  void _fail(Object? e) {
    if (kDebugMode) debugPrint('PDF NOVA intro video failed: $e');
    _finish();
  }

  void _finish() {
    if (!mounted || _out.isAnimating || _out.value == 1) return;
    _guard?.cancel();
    _video?.removeListener(_tick);
    _video?.pause(); // holds the last frame under the crossfade
    _out.forward().then((_) => widget.onDone());
  }

  @override
  void dispose() {
    _guard?.cancel();
    _video?.dispose();
    _out.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    final size = video?.value.size ?? Size.zero;
    // Only while the intro is on screen; the app's own screens set their system-bar style again afterwards.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (_dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemNavigationBarContrastEnforced: false,
        systemStatusBarContrastEnforced: false,
      ),
      child: GestureDetector(
        onTap: _finish,
        behavior: HitTestBehavior.opaque,
        child: FadeTransition(
          opacity: ReverseAnimation(_out),
          child: ColoredBox(
            color: _dark ? PdfNovaVideoIntro.darkBackground : PdfNovaVideoIntro.lightBackground,
            child: SizedBox.expand(
              child: video == null || !_showing || size.isEmpty
                  ? null
                  : FittedBox(
                      fit: BoxFit.cover,
                      clipBehavior: Clip.hardEdge,
                      child: SizedBox(width: size.width, height: size.height, child: VideoPlayer(video)),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
