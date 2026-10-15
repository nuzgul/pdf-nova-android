// Round 9 #19: the startup intro is the owner's videos cut to 00:00-00:02.75 with no audio track; the crossfade into the
// app starts at 2.75 s at the latest, the player is muted and never takes audio focus, and it plays once per cold start.
// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/app/app.dart';
import 'package:pdf_nova/app/app_lock_gate.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'screen_harness.dart';

Widget _app(Widget child, Brightness b) => MaterialApp(theme: buildPdfNovaTheme(b), home: child);

Color _bg(WidgetTester t) => t.widget<ColoredBox>(find.descendant(of: find.byType(PdfNovaVideoIntro), matching: find.byType(ColoredBox)).first).color;

double _opacity(WidgetTester t) => t.widget<FadeTransition>(find.descendant(of: find.byType(PdfNovaVideoIntro), matching: find.byType(FadeTransition)).first).opacity.value;

/// A player that behaves like the real one: ready at once, reports `completed` 2.75 s after play (unless [stall]).
class _FakePlayer extends VideoPlayerPlatform {
  _FakePlayer({this.stall = false});
  final bool stall;
  final calls = <String>[];
  final assets = <String?>[];
  int created = 0;
  bool? mixWithOthers;
  final _events = StreamController<VideoEvent>();

  @override
  Future<void> init() async {}
  Timer? _end;
  @override
  Future<void> dispose(int playerId) async {
    calls.add('dispose');
    _end?.cancel();
  }

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async => this.mixWithOthers = mixWithOthers;
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    created++;
    assets.add(options.dataSource.asset);
    _events.add(VideoEvent(eventType: VideoEventType.initialized, duration: const Duration(milliseconds: 2750), size: const Size(720, 1280)));
    return created;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events.stream;
  @override
  Future<void> setLooping(int playerId, bool looping) async => calls.add('looping $looping');
  @override
  Future<void> setVolume(int playerId, double volume) async => calls.add('volume $volume');
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> setPreventsDisplaySleepDuringVideoPlayback(int playerId, bool value) async {}
  @override
  Future<void> pause(int playerId) async => calls.add('pause');
  @override
  Future<void> seekTo(int playerId, Duration position) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Future<void> play(int playerId) async {
    calls.add('play');
    if (!stall) _end = Timer(const Duration(milliseconds: 2750), () => _events.add(VideoEvent(eventType: VideoEventType.completed)));
  }

  @override
  Widget buildView(int playerId) => const SizedBox.expand();
}

_FakePlayer _install({bool stall = false}) {
  final old = VideoPlayerPlatform.instance;
  final fake = _FakePlayer(stall: stall);
  VideoPlayerPlatform.instance = fake;
  addTearDown(() => VideoPlayerPlatform.instance = old);
  return fake;
}

void main() {
  for (final b in Brightness.values) {
    testWidgets('$b: intro sits on the matching background and never strands the user when the video fails', (t) async {
      var done = false;
      await t.pumpWidget(_app(PdfNovaVideoIntro(onDone: () => done = true), b));
      expect(_bg(t), b == Brightness.dark ? PdfNovaVideoIntro.darkBackground : PdfNovaVideoIntro.lightBackground);
      // No video plugin in widget tests: initialize() fails, the intro fades straight into the app.
      await t.pump(const Duration(milliseconds: 100));
      await t.pump(const Duration(milliseconds: 400));
      expect(done, isTrue);
    });
  }

  test('the intro is 2.75 s with a 280 ms crossfade, and the shipped videos are cut to it (no audio track)', () {
    expect(PdfNovaVideoIntro.length, const Duration(milliseconds: 2750));
    expect(PdfNovaVideoIntro.fade, const Duration(milliseconds: 280));
    // mp4: the movie header (mvhd) carries timescale + duration; an 'soun' handler would be an audio track.
    for (final name in ['light', 'dark']) {
      final bytes = File('assets/intro/intro_$name.mp4').readAsBytesSync();
      final text = String.fromCharCodes(bytes);
      expect(text.contains('soun'), isFalse, reason: '$name intro has an audio track');
      final at = text.indexOf('mvhd');
      expect(at, greaterThan(0));
      final v = ByteData.sublistView(Uint8List.fromList(bytes.sublist(at + 4, at + 4 + 20)));
      final seconds = v.getUint32(16) / v.getUint32(12); // version 0: flags(4) created(4) modified(4) timescale(4) duration(4)
      expect(seconds, closeTo(2.75, .05), reason: '$name intro length');
    }
  });

  testWidgets('plays the theme\'s video muted without taking audio focus, and the crossfade starts at 2.75 s', (t) async {
    final fake = _install();
    var done = false;
    await t.pumpWidget(_app(PdfNovaVideoIntro(onDone: () => done = true), Brightness.dark));
    await t.pump(); // initialize()
    await t.pump(const Duration(milliseconds: 1));
    expect(fake.assets, ['assets/intro/intro_dark.mp4']);
    expect(fake.mixWithOthers, isTrue, reason: 'never takes audio focus from the user\'s music');
    final play = fake.calls.indexOf('play');
    expect(play, greaterThan(-1));
    expect(fake.calls.lastIndexOf('volume 0.0'), lessThan(play), reason: 'muted before the first frame plays');
    // Playing: nothing fades before 2.75 s.
    await t.pump(const Duration(milliseconds: 2650));
    expect(_opacity(t), 1);
    expect(done, isFalse);
    // At 2.75 s the crossfade starts (the last frame holds underneath), 280 ms later the app is reached.
    await t.pump(const Duration(milliseconds: 150));
    await t.pump(const Duration(milliseconds: 100));
    expect(_opacity(t), lessThan(1));
    expect(done, isFalse);
    await t.pump(const Duration(milliseconds: 300));
    expect(done, isTrue);
  });

  // Round 19 P0: no band above or below the intro on any phone shape; the logo is never cropped.
  for (final (name, w, h) in [('16:9', 360.0, 640.0), ('18:9', 360.0, 720.0), ('19.5:9', 360.0, 780.0), ('20:9', 360.0, 800.0), ('S24 FE 1080x2340', 1080 / 2.625, 2340 / 2.625)]) {
    testWidgets('$name: the video covers the whole screen edge to edge, logo whole, transparent system bars', (t) async {
      _install();
      await t.binding.setSurfaceSize(Size(w, h));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await t.pumpWidget(_app(PdfNovaVideoIntro(onDone: () {}), Brightness.light));
      await t.pump();
      await t.pump(const Duration(milliseconds: 1));
      final r = t.getRect(find.byType(VideoPlayer));
      expect(r.left, lessThanOrEqualTo(0));
      expect(r.top, lessThanOrEqualTo(0));
      expect(r.right, greaterThanOrEqualTo(w - 1e-6));
      expect(r.bottom, greaterThanOrEqualTo(h - 1e-6));
      expect(r.width / r.height, closeTo(720 / 1280, 1e-6), reason: 'never stretched');
      const safe = PdfNovaVideoIntro.introLogoSafe;
      expect(r.left + safe.left * r.width, greaterThanOrEqualTo(0), reason: 'logo cropped on the left');
      expect(r.left + safe.right * r.width, lessThanOrEqualTo(w), reason: 'logo cropped on the right');
      final style = t.widget<AnnotatedRegion<SystemUiOverlayStyle>>(find.descendant(of: find.byType(PdfNovaVideoIntro), matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>))).value;
      expect(style.statusBarColor, Colors.transparent);
      expect(style.systemNavigationBarColor, Colors.transparent);
      await t.pump(const Duration(seconds: 4));
    });
  }

  testWidgets('if playback stalls, the wall-clock backstop still starts the crossfade at 2.75 s (not 3.5 + 0.5)', (t) async {
    _install(stall: true);
    var done = false;
    await t.pumpWidget(_app(PdfNovaVideoIntro(onDone: () => done = true), Brightness.light));
    await t.pump();
    await t.pump(const Duration(milliseconds: 1));
    await t.pump(const Duration(milliseconds: 2700));
    expect(_opacity(t), 1);
    await t.pump(const Duration(milliseconds: 100)); // 2.80 s: the timer fired, the fade is running
    await t.pump(const Duration(milliseconds: 100));
    expect(_opacity(t), lessThan(1));
    await t.pump(const Duration(milliseconds: 300));
    expect(done, isTrue, reason: 'in the app by ~3.1 s at the latest');
  });

  testWidgets('a tap skips it', (t) async {
    final fake = _install();
    var done = false;
    await t.pumpWidget(_app(PdfNovaVideoIntro(onDone: () => done = true), Brightness.light));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.byType(PdfNovaVideoIntro));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(done, isTrue);
    await t.pumpWidget(const SizedBox()); // the player is released (its end-of-video timer goes with it)
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5))); // controller.dispose() resumes on the real loop
    expect(fake.calls.last, 'dispose');
  });

  testWidgets('the real app plays it once per cold start: theme change, navigation and resume never bring it back', (t) async {
    final fake = _install();
    final db = PdfNovaDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await t.binding.setSurfaceSize(const Size(412, 900));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true, themeMode: ThemeMode.light)),
        adProviderProvider.overrideWithValue(TestAdProvider()),
        consentServiceProvider.overrideWithValue(FakeConsent()),
        isPremiumProvider.overrideWithValue(true),
        appLockAuthProvider.overrideWithValue(FakeLock()),
      ],
    );
    addTearDown(container.dispose);
    Future<void> settle([int ms = 600]) async {
      for (var i = 0; i < ms ~/ 100; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await t.pumpWidget(UncontrolledProviderScope(container: container, child: const PdfNovaApp()));
    await settle(600);
    expect(find.byType(PdfNovaVideoIntro), findsOneWidget, reason: 'playing');
    expect(fake.created, 1);
    await settle(3000); // 2.75 s + the fade
    expect(find.byType(PdfNovaVideoIntro), findsNothing);

    // A theme change rebuilds MaterialApp; navigation moves the router; the app goes to the background and back.
    await t.runAsync(() => container.read(settingsProvider.notifier).update((s) => s.copyWith(themeMode: ThemeMode.dark)));
    await settle(600);
    container.read(routerProvider).go('/settings');
    await settle(600);
    container.read(routerProvider).go('/files');
    await settle(600);
    for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await settle(300);
    for (final s in [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await settle(600);
    expect(find.byType(PdfNovaVideoIntro), findsNothing);
    expect(fake.created, 1, reason: 'one player in the whole session');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10)); // the start's own timers run out
  });

  testWidgets('the wordmark follows the theme', (t) async {
    for (final b in Brightness.values) {
      await t.pumpWidget(_app(const PdfNovaLogo(), b));
      await t.pumpAndSettle(); // MaterialApp animates theme changes
      final img = t.widget<Image>(find.byType(Image)).image as ResizeImage;
      expect((img.imageProvider as AssetImage).assetName, 'assets/branding/logo_${b.name}.png');
    }
  });
}
