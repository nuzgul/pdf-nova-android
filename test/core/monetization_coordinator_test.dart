import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/ads/monetization_coordinator.dart';
import 'package:pdf_nova/core/config/app_config.dart';

void main() {
  late DateTime now;
  late TestAdProvider ads;
  var premium = false;
  var cfg = const MonetizationConfig();

  MonetizationCoordinator make() => MonetizationCoordinator(ads: ads, config: () => cfg, isPremium: () => premium, now: () => now);
  void wait(int seconds) => now = now.add(Duration(seconds: seconds));

  setUp(() {
    now = DateTime(2026, 9, 25, 10);
    ads = TestAdProvider();
    premium = false;
    cfg = const MonetizationConfig();
  });

  test('count rule: 3rd, 5th, 7th… modification', () {
    expect(
      [
        for (var i = 1; i <= 11; i++)
          if (countRuleDue(i, cfg)) i,
      ],
      [3, 5, 7, 9, 11],
    );
  });

  test('session rule: due after 15 s of foreground time, shown at the next safe transition, once per session', () async {
    final m = make();
    wait(14);
    expect(await m.atSafeTransition('tab'), isFalse, reason: 'not yet 15 s');
    wait(1);
    expect(m.sessionAdDue, isTrue);
    expect(ads.interstitialShows, 0, reason: 'becoming due never shows an ad by itself');
    expect(await m.atSafeTransition('tab'), isTrue);
    wait(600);
    expect(await m.atSafeTransition('tab'), isFalse, reason: 'at most once per session');
    expect(ads.interstitialShows, 1);
  });

  test('background time does not count towards the 15 s', () async {
    final m = make();
    wait(5);
    m.onLifecycle(AppLifecycleState.paused);
    wait(300);
    m.onLifecycle(AppLifecycleState.resumed);
    wait(5);
    expect(m.activeTime.inSeconds, 10);
    expect(await m.atSafeTransition('tab'), isFalse);
    wait(5);
    expect(await m.atSafeTransition('tab'), isTrue);
  });

  test('count rule ads wait for a safe transition and follow the 3/5/7 cadence', () async {
    final m = make()..onLifecycle(AppLifecycleState.resumed);
    // Use up the session ad first so only the count rule is in play.
    wait(30);
    await m.atSafeTransition('tab');
    final shownAfter = <int>[];
    for (var count = 1; count <= 8; count++) {
      wait(40);
      m.onModificationCommitted(count);
      if (await m.atSafeTransition('tool_done')) shownAfter.add(count);
    }
    expect(shownAfter, [3, 5, 7]);
  });

  test("the review sheet holds ads: the 3rd save's interstitial shows after it, not over it", () async {
    final m = make();
    wait(30);
    m.onModificationCommitted(3);
    bool? duringSheet;
    await m.withAdsHeld(() async => duringSheet = await m.atSafeTransition('tab'));
    expect(duringSheet, isFalse);
    expect(ads.interstitialShows, 0);
    expect(await m.atSafeTransition('tool_done'), isTrue, reason: 'still due once the sheet is closed');
  });

  test('premium and disabled config: never, and nothing stays due', () async {
    premium = true;
    final m = make();
    wait(60);
    m.onModificationCommitted(3);
    expect(await m.atSafeTransition('tool_done'), isFalse);
    expect(m.countAdDue, isFalse);
    premium = false;
    cfg = const MonetizationConfig(interstitialEnabled: false);
    m.onModificationCommitted(5);
    expect(await m.atSafeTransition('tool_done'), isFalse);
    expect(ads.interstitialShows, 0);
  });

  test('no interstitial right after a rewarded ad; the due ad waits instead of being lost', () async {
    final m = make();
    wait(30);
    await m.atSafeTransition('tab'); // session ad
    wait(60);
    m.onRewardedShown();
    m.onModificationCommitted(3);
    wait(10);
    expect(await m.atSafeTransition('tool_done'), isFalse);
    expect(m.blockedReason(), 'rewarded cooldown');
    expect(m.countAdDue, isTrue);
    wait(90);
    expect(await m.atSafeTransition('tab'), isTrue);
    expect(m.countAdDue, isFalse);
  });

  test('minimum gap between interstitials keeps the due ad for later', () async {
    final m = make();
    wait(30);
    m.onModificationCommitted(3);
    expect(await m.atSafeTransition('tool_done'), isTrue); // count + session in one ad
    m.onModificationCommitted(5);
    wait(5);
    expect(await m.atSafeTransition('tool_done'), isFalse);
    expect(m.blockedReason(), 'too soon after the last interstitial');
    wait(30);
    expect(await m.atSafeTransition('tab'), isTrue);
  });

  test('ad not loaded yet: nothing shown, still due, preload requested', () async {
    ads.interstitialLoaded = false;
    final m = make();
    wait(30);
    expect(await m.atSafeTransition('tab'), isFalse);
    expect(m.sessionAdDue, isTrue);
    expect(ads.preloads, 1);
    ads.interstitialLoaded = true;
    expect(await m.atSafeTransition('tab'), isTrue);
  });

  test('an OCR shows an interstitial first, whatever is due; not within 30 s of another, for premium or after a rewarded ad', () async {
    final m = make();
    expect(await m.beforeOcr('ocr'), isTrue, reason: 'nothing due, still shown');
    expect(await m.beforeOcr('ocr'), isFalse, reason: 'a second OCR right after: no back-to-back ads');
    expect(await m.atSafeTransition('tool_done'), isFalse, reason: 'no second ad when the OCR finishes');
    wait(31);
    expect(await m.beforeOcr('ocr'), isTrue, reason: 'after the 30 s gap the next OCR shows one again');
    wait(31);
    ads.interstitialLoaded = false;
    expect(await m.beforeOcr('ocr'), isFalse, reason: 'not loaded: OCR is never held up');
    ads.interstitialLoaded = true;
    m.onRewardedShown();
    expect(await m.beforeOcr('ocr'), isFalse);
    wait(91);
    premium = true;
    expect(await m.beforeOcr('ocr'), isFalse);
    expect(ads.interstitialShows, 2);
    expect(ads.ocrInterstitialShows, 2, reason: 'OCR interstitials use their own unit, so AdMob reports them apart');
  });

  test('one ad per action: an OCR over 30 s is not followed by a second ad on Done', () async {
    final m = make();
    final atOpen = m.lastInterstitialAt;
    expect(await m.beforeOcr('ocr'), isTrue);
    wait(60); // long OCR: the 30 s gap is over
    m.onModificationCommitted(3, adShownForIt: m.lastInterstitialAt != atOpen);
    expect(await m.atSafeTransition('tool_done'), isFalse);
    expect(ads.interstitialShows, 1);
    m.onModificationCommitted(5);
    expect(await m.atSafeTransition('tool_done'), isTrue, reason: 'the next action follows the count rule again');
  });

  test('an OCR ad satisfies a count ad that was still due', () async {
    final m = make();
    wait(30);
    await m.atSafeTransition('tab'); // session ad
    m.onModificationCommitted(3);
    wait(5);
    expect(await m.atSafeTransition('tool_done'), isFalse, reason: 'too soon');
    wait(30);
    expect(await m.beforeOcr('ocr'), isTrue);
    expect(m.countAdDue, isFalse);
  });

  test('no interstitial in the first session (onboarding shown at this launch); the panel ad is unaffected', () async {
    final m = MonetizationCoordinator(ads: ads, config: () => cfg, isPremium: () => premium, firstSession: true, now: () => now);
    wait(60);
    m.onModificationCommitted(3);
    expect(await m.atSafeTransition('tab'), isFalse);
    expect(await m.beforeOcr('ocr'), isFalse);
    expect(ads.interstitialShows, 0);
    wait(200);
    expect(m.panelBlockedReason(calm: true), isNull);
  });

  group('compact panel ad (Free plan)', () {
    test('becomes eligible after 3 minutes of foreground use, then 3 minutes after each one', () {
      final m = make();
      wait(179);
      expect(m.panelBlockedReason(calm: true), startsWith('not due'));
      wait(1);
      expect(m.panelBlockedReason(calm: true), isNull);
      m.onPanelShown();
      wait(120);
      expect(m.panelBlockedReason(calm: true), startsWith('not due'));
      wait(60);
      expect(m.panelBlockedReason(calm: true), isNull);
    });

    test('time in the background does not count', () {
      final m = make();
      wait(100);
      m.onLifecycle(AppLifecycleState.paused);
      wait(600);
      expect(m.panelBlockedReason(calm: true), 'in the background');
      m.onLifecycle(AppLifecycleState.resumed);
      wait(79);
      expect(m.panelBlockedReason(calm: true), startsWith('not due'));
      wait(1);
      expect(m.panelBlockedReason(calm: true), isNull);
    });

    test('due during a critical moment: it waits, and appears at the next calm moment', () {
      final m = make();
      wait(200);
      expect(m.panelBlockedReason(calm: false), 'waiting for a calm moment', reason: 'scanner, signing, editing, saving, picker, payment…');
      wait(30);
      expect(m.panelBlockedReason(calm: false), isNotNull);
      expect(m.panelBlockedReason(calm: true), isNull, reason: 'still due once the user is back on a tab, idle');
    });

    test('never right after a full-screen ad', () async {
      final m = make();
      wait(200);
      expect(await m.atSafeTransition('tab'), isTrue, reason: 'the session interstitial');
      expect(m.panelBlockedReason(calm: true), 'just after a full-screen ad');
      wait(61);
      expect(m.panelBlockedReason(calm: true), isNull);
    });

    test('no ad available: the next try waits a minute of use instead of every few seconds', () {
      final m = make();
      wait(200);
      expect(m.panelBlockedReason(calm: true), isNull);
      m.onPanelUnavailable();
      wait(5);
      expect(m.panelBlockedReason(calm: true), startsWith('not due'));
      wait(56);
      expect(m.panelBlockedReason(calm: true), isNull);
    });

    test('Premium: never', () {
      premium = true;
      final m = make();
      wait(3600);
      expect(m.panelBlockedReason(calm: true), 'premium');
    });
  });
}
