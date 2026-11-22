import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart' show NativeTemplateStyle, TemplateType;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/ads/monetization_coordinator.dart';
import 'package:pdf_nova/core/ads/rewards.dart';
import 'package:pdf_nova/core/cloud/cloud_client_base.dart' show SecureStore;
import 'package:pdf_nova/core/config/app_config.dart';
import 'package:pdf_nova/core/credits/credit_repository.dart';
import 'package:pdf_nova/core/database/database.dart';

class _Store implements SecureStore {
  final m = <String, String>{};
  @override
  Future<String?> read(String key) async => m[key];
  @override
  Future<void> write(String key, String value) async => m[key] = value;
  @override
  Future<void> delete(String key) async => m.remove(key);
}

/// The Worker of docs/ads/SSV_PROTOCOL.md, in memory: [claims] are the answers to successive claim calls.
class _Server {
  final claims = <Map<String, Object?>>[];
  final paths = <String>[];
  final auths = <String?>[];
  bool offline = false;
  int intentStatus = 200;
  int claimCalls = 0;
  int dropClaims = 0; // the next claims are answered by the server, then the connection drops (answer lost)
  int claimStatus = 200; // an error status for every claim (rate limit, auth) while not 200
  Future<void> Function()? onClaim; // runs before each claim answer (checks "nothing granted yet")

  late final client = MockClient((r) async {
    if (offline) throw http.ClientException('offline');
    paths.add(r.url.path);
    auths.add(r.headers['authorization']);
    switch (r.url.path) {
      case '/v1/rewards/guest':
        return http.Response(jsonEncode({'guestToken': 'guest-1'}), 200);
      case '/v1/rewards/intent':
        if (intentStatus != 200) return http.Response('{}', intentStatus);
        final kind = (jsonDecode(r.body) as Map)['kind'];
        return http.Response(jsonEncode({'nonce': 'nonce-$kind-${paths.length}', 'userId': 'opaque-user', 'expiresAt': 0}), 200);
      case '/v1/rewards/claim':
        await onClaim?.call();
        final answer = claimCalls < claims.length ? claims[claimCalls] : claims.last;
        claimCalls++;
        if (dropClaims > 0) {
          dropClaims--;
          throw http.ClientException('connection reset');
        }
        if (claimStatus != 200) return http.Response('{"error":"rate_limited"}', claimStatus);
        return http.Response(jsonEncode(answer), 200);
    }
    return http.Response('{}', 404);
  });
}

void main() {
  late Directory tmp;
  late PdfNovaDatabase db;
  late CreditRepository credits;
  late _Server server;
  late TestAdProvider ads;
  late DateTime clock;
  var rewardedShown = 0;

  PdfNovaDatabase open() => PdfNovaDatabase(NativeDatabase(File('${tmp.path}/db.sqlite')));

  setUp(() async {
    tmp = Directory.systemTemp.createTempSync('pdf_nova_rewards');
    db = open();
    credits = CreditRepository(db);
    await credits.ensureInitialized();
    for (var i = 0; i < 3; i++) {
      await credits.recordSuccessfulExport(premium: false); // the 3 free operations are used up
    }
    server = _Server();
    ads = TestAdProvider();
    clock = DateTime(2026, 10, 8, 12);
    rewardedShown = 0;
  });
  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  RewardsApi api({String? firebase}) =>
      RewardsApi(idToken: ({forceRefresh = false}) async => firebase, store: _Store(), client: server.client, base: 'https://worker.test');

  RewardedFlow flow({RewardsApi? withApi, bool clientGrant = false}) => RewardedFlow(
    ads: ads,
    api: withApi ?? api(),
    credits: () => credits,
    onRewardedShown: () => rewardedShown++,
    clientGrant: clientGrant,
    wait: (d) async => clock = clock.add(d), // polling advances the fake clock instead of sleeping
    now: () => clock,
  );

  group('AdConfig', () {
    test('production never returns a sample id; dev = sample; qa = real only on a test device', () {
      const allSample = AdConfig.sample;
      final prod = AdConfig.idsFor(AdEnvironment.production, realIds: allSample);
      expect(prod.all, everyElement(isNull), reason: 'a sample id slipped into production is dropped, never served');
      expect(AdConfig.idsFor(AdEnvironment.production).all.where(AdConfig.isSampleId), isEmpty);
      expect(AdConfig.idsFor(AdEnvironment.production).all, everyElement(isNotNull), reason: 'the real ids are filled in');
      expect(AdConfig.idsFor(AdEnvironment.dev).all, everyElement(predicate<String?>(AdConfig.isSampleId)));
      expect(AdConfig.idsFor(AdEnvironment.qa).all, everyElement(predicate<String?>(AdConfig.isSampleId)), reason: 'unregistered phone');
      expect(AdConfig.idsFor(AdEnvironment.qa, testDevice: true).all, AdConfig.real.all);
      expect(AdConfig.clientGrantAllowed, isTrue, reason: 'tests run as a debug (dev) build');
    });

    test('a QA phone registers its own test id with the SDK (real units in test mode)', () {
      AdConfig.qaOwnTestId = null;
      expect(AdConfig.requestTestDeviceIds, AdConfig.testDeviceIds, reason: 'no own id read: only the build list');
      AdConfig.qaOwnTestId = '33BE2250B43518CCDA7DE426D04EE231';
      expect(AdConfig.requestTestDeviceIds, contains('33BE2250B43518CCDA7DE426D04EE231'));
      AdConfig.qaOwnTestId = null;
    });

    test('the manifest app id (Gradle) is the AdConfig app id, never the sample one', () {
      final gradle = File('android/app/build.gradle.kts').readAsStringSync();
      expect(gradle, contains('val realAdmobAppId = "${AdConfig.appId}"'));
      expect(AdConfig.isSampleId(AdConfig.appId), isFalse);
    });
  });

  group('RewardsApi', () {
    test('guest: a guest token is fetched once, kept in secure storage, and sent as "Guest"', () async {
      final store = _Store();
      final a = RewardsApi(idToken: ({forceRefresh = false}) async => null, store: store, client: server.client, base: 'https://worker.test');
      await a.intent(RewardKind.documents);
      await a.intent(RewardKind.ai);
      expect(server.paths.where((p) => p == '/v1/rewards/guest'), hasLength(1));
      expect(store.m[RewardsApi.guestKey], 'guest-1');
      expect(server.auths.last, 'Guest guest-1');
    });

    test('signed in: the Firebase ID token, no guest token', () async {
      await api(firebase: 'firebase-jwt').intent(RewardKind.documents);
      expect(server.paths, ['/v1/rewards/intent']);
      expect(server.auths.single, 'Bearer firebase-jwt');
    });

    test('AI calls carry the identity the unlock was earned under, without any network call', () async {
      final store = _Store();
      final a = RewardsApi(idToken: ({forceRefresh = false}) async => null, store: store, client: server.client, base: 'https://worker.test');
      expect(await a.identityHeaders(), isEmpty, reason: 'no guest token: nothing earned as a guest');
      await a.intent(RewardKind.ai);
      final calls = server.paths.length;
      expect(await a.identityHeaders(), {'authorization': 'Guest guest-1'});
      expect(await api(firebase: 'firebase-jwt').identityHeaders(), {'authorization': 'Bearer firebase-jwt'});
      expect(server.paths, hasLength(calls));
    });
  });

  group('RewardedFlow (qa / production: server-side verification)', () {
    test('documents: SSV options set, credits reset to 3 only after the server says granted', () async {
      server.claims.addAll([
        {'status': 'pending'},
        {'status': 'pending'},
        {'status': 'granted', 'kind': 'documents', 'credits': 3},
      ]);
      server.onClaim = () async => expect((await credits.read()).credits, 0, reason: 'nothing before "granted"');
      final r = await flow().run(RewardKind.documents);
      expect(r.status, RewardStatus.granted);
      expect(ads.lastKind, RewardKind.documents);
      expect(ads.lastSsv?.userId, 'opaque-user');
      expect(ads.lastSsv?.customData, startsWith('nonce-documents'));
      expect(server.claimCalls, 3, reason: 'polled every 1.5 s until granted');
      expect((await credits.read()).credits, 3);
      expect(rewardedShown, 1, reason: 'interstitials pause after a rewarded ad');

      // Persisted: a restart still has the 3 operations.
      await db.close();
      db = open();
      credits = CreditRepository(db);
      expect((await credits.read()).credits, 3);
    });

    test('AI: Ad 1 of 2, Ad 2 of 2, unlock only when the server says unlocked; document credits untouched', () async {
      server.claims.add({'status': 'granted', 'kind': 'ai', 'step': 1, 'unlocked': false});
      final f = flow();
      final first = await f.run(RewardKind.ai);
      expect((first.status, first.step, first.unlocked), (RewardStatus.granted, 1, false));
      expect(f.aiStep, 1, reason: 'the sheet shows "Ad 2 of 2" next');
      server.claims
        ..clear()
        ..add({'status': 'granted', 'kind': 'ai', 'step': 2, 'unlocked': true});
      server.claimCalls = 0;
      final second = await f.run(RewardKind.ai);
      expect((second.status, second.step, second.unlocked), (RewardStatus.granted, 2, true));
      expect(f.aiStep, 0);
      expect(ads.lastKind, RewardKind.ai);
      expect((await credits.read()).credits, 0, reason: 'AI ads never touch document credits');
      // The unlock is taken once; a failed AI call gives it back (the server refunds its own too), once.
      expect(f.takeAiUnlock(), isTrue);
      expect(f.takeAiUnlock(), isFalse);
      f.returnAiUnlock();
      expect(f.takeAiUnlock(), isTrue, reason: 'two watched ads are not lost to a network error');
      f
        ..returnAiUnlock()
        ..returnAiUnlock();
      expect(f.takeAiUnlock(), isTrue);
      expect(f.takeAiUnlock(), isFalse, reason: 'returning twice never makes two unlocks');
    });

    test('offline / server unreachable: nothing granted, no ad shown, credits kept', () async {
      server.offline = true;
      final r = await flow().run(RewardKind.documents);
      expect(r.status, RewardStatus.offline);
      expect(ads.rewardedShows, 0, reason: 'no ad without an intent');
      expect((await credits.read()).credits, 0);
      final noBackend = RewardsApi(idToken: ({forceRefresh = false}) async => null, store: _Store(), client: server.client, base: '');
      expect((await flow(withApi: noBackend).run(RewardKind.documents)).status, RewardStatus.offline);
    });

    test('a 429 / 401 on the claim keeps the verified reward pending: the next try claims it, no new ad', () async {
      // Audit 2026-11-21: any 4xx forgot the nonce; "Check again" then started a new ad and the reward was lost.
      server
        ..claims.add({'status': 'granted', 'kind': 'documents', 'credits': 3})
        ..claimStatus = 429;
      final f = flow();
      expect((await f.run(RewardKind.documents)).status, RewardStatus.verifying);
      expect((await credits.read()).credits, 0);
      server.claimStatus = 200;
      expect((await f.run(RewardKind.documents)).status, RewardStatus.granted, reason: 'the same ad, re-checked');
      expect(ads.rewardedShows, 1, reason: 'no second ad');
      expect((await credits.read()).credits, 3);
    });

    test('server rejected: nothing granted', () async {
      server.claims.add({'status': 'rejected'});
      expect((await flow().run(RewardKind.documents)).status, RewardStatus.rejected);
      expect((await credits.read()).credits, 0);
    });

    test('a lost "granted" answer: the replayed grant of the retry is earned, once', () async {
      server
        ..claims.add({'status': 'granted', 'kind': 'documents', 'credits': 3})
        ..dropClaims = 1; // the server granted, the answer never arrived
      final f = flow();
      expect((await f.run(RewardKind.documents)).status, RewardStatus.offline);
      expect((await credits.read()).credits, 0);
      expect((await f.run(RewardKind.documents)).status, RewardStatus.granted, reason: 'the same ad, re-checked');
      expect(ads.rewardedShows, 1, reason: 'no second ad');
      expect((await credits.read()).credits, 3);
      expect(await credits.grantReward(ads.lastSsv!.customData), isFalse, reason: 'granted once for this nonce');
    });

    test('"claimed" (what an older Worker answers that retry) still earns documents once; AI stays a duplicate', () async {
      server.claims.add({'status': 'claimed'});
      expect((await flow().run(RewardKind.documents)).status, RewardStatus.granted);
      expect((await credits.read()).credits, 3);
      expect((await flow().run(RewardKind.ai)).status, RewardStatus.duplicate, reason: 'no step / unlock to replay');
    });

    test('a repeated grant of one nonce gives nothing twice', () async {
      // The same nonce granted twice (a replayed answer) still grants once on this device.
      server.claims
        ..clear()
        ..add({'status': 'granted', 'kind': 'documents', 'credits': 3});
      server.claimCalls = 0;
      expect((await flow().run(RewardKind.documents)).status, RewardStatus.granted);
      await credits.recordSuccessfulExport(premium: false);
      expect(await credits.grantReward(ads.lastSsv!.customData), isFalse);
    });

    test('no ad to show (no fill, consent, show error): a free pass, no claim, never blocked', () async {
      for (final reason in ['no_fill', 'consent', 'show_failed']) {
        clock = clock.add(const Duration(seconds: 1)); // a later moment: a new pass token
        ads.next = RewardUnavailable(reason);
        final f = flow();
        final docs = await f.run(RewardKind.documents);
        expect(docs.status, RewardStatus.granted, reason: reason);
        expect((await credits.read()).credits, AppConfig.creditsPerReward, reason: reason);
        final ai = await f.run(RewardKind.ai);
        expect((ai.status, ai.unlocked), (RewardStatus.granted, true), reason: '$reason: AI unlocks at once');
        await credits.recordSuccessfulExport(premium: false);
      }
      expect(server.claimCalls, 0, reason: 'no ad was earned, so there is nothing to verify');
    });

    test('ads blocked on the device (network error): 3 document passes and 1 AI pass a day, then the Pro offer (audit ADS-3)', () async {
      ads.next = const RewardUnavailable('network');
      final f = flow(withApi: api()); // one secure store for the whole day
      for (var i = 0; i < RewardedFlow.blockedPassesPerDay; i++) {
        clock = clock.add(const Duration(minutes: 1));
        expect((await f.run(RewardKind.documents)).status, RewardStatus.granted, reason: 'pass ${i + 1}');
      }
      expect((await f.run(RewardKind.documents)).status, RewardStatus.unavailable, reason: 'no unlimited operations behind an ad blocker');
      expect((await f.run(RewardKind.ai)).unlocked, isTrue);
      expect((await f.run(RewardKind.ai)).status, RewardStatus.unavailable);
      clock = clock.add(const Duration(hours: 24));
      expect((await f.run(RewardKind.documents)).status, RewardStatus.granted, reason: 'a day later: passes again');
      ads.next = const RewardUnavailable('no_fill');
      for (var i = 0; i < 5; i++) {
        clock = clock.add(const Duration(seconds: 1));
        expect((await f.run(RewardKind.documents)).status, RewardStatus.granted, reason: 'AdMob with nothing to serve stays a free pass');
      }
    });

    test('another ad on screen (busy) is not a pass', () async {
      ads.next = const RewardBusy();
      expect((await flow().run(RewardKind.documents)).status, RewardStatus.unavailable);
      expect((await credits.read()).credits, 0);
    });

    test('offline before the ad: still nothing granted (the pass needs the server intent first)', () async {
      ads.next = const RewardUnavailable('no_fill');
      server.offline = true;
      expect((await flow().run(RewardKind.documents)).status, RewardStatus.offline);
      expect((await credits.read()).credits, 0);
      expect(ads.rewardedShows, 0);
    });

    test('closed early: nothing granted, no claim', () async {
      ads.next = const RewardDismissed();
      expect((await flow().run(RewardKind.documents)).status, RewardStatus.dismissed);
      expect(server.claimCalls, 0);
      expect((await credits.read()).credits, 0);
    });

    test('still pending after 30 s: "verifying"; checking again re-polls the same ad (no new ad)', () async {
      server.claims.add({'status': 'pending'});
      final f = flow();
      expect((await f.run(RewardKind.documents)).status, RewardStatus.verifying);
      expect(server.claimCalls, 21, reason: 'every 1.5 s for 30 s, then stop (no infinite spinner)');
      server.claims
        ..clear()
        ..add({'status': 'granted', 'kind': 'documents', 'credits': 3});
      server.claimCalls = 0;
      expect((await f.run(RewardKind.documents)).status, RewardStatus.granted);
      expect(ads.rewardedShows, 1);
      expect((await credits.read()).credits, 3);
    });
  });

  test('dev builds (sample units, no SSV): the SDK callback grants, no server call', () async {
    final r = await flow(clientGrant: true).run(RewardKind.documents);
    expect(r.status, RewardStatus.granted);
    expect(server.paths, isEmpty);
    expect((await credits.read()).credits, 3);
  });

  test('Pro: the AdMob provider makes no ad request of any kind', () async {
    final p = AdMobProvider(canRequestAds: () => true, isPremium: () => true);
    await p.preload();
    await p.preloadRewarded(RewardKind.documents);
    expect(await p.loadSlotAd(NativeTemplateStyle(templateType: TemplateType.small)), isNull);
    expect(await p.showRewarded(), isA<RewardUnavailable>());
    expect(await p.showInterstitial(), isFalse);
    // Reaching the SDK in a host test would throw (no platform plugin): getting here proves nothing was requested.
  });

  test('first interstitial after 15 s of active use, background time excluded, only at a safe transition', () async {
    var now = DateTime(2026);
    final ads = TestAdProvider();
    final c = MonetizationCoordinator(ads: ads, config: () => const MonetizationConfig(), isPremium: () => false, now: () => now);
    now = now.add(const Duration(seconds: 10));
    c.onLifecycle(.paused); // screen locked
    now = now.add(const Duration(minutes: 5));
    c.onLifecycle(.resumed);
    expect(c.sessionAdDue, isFalse, reason: '10 s active');
    now = now.add(const Duration(seconds: 5));
    expect(c.sessionAdDue, isTrue, reason: '15 s active');
    expect(ads.interstitialShows, 0, reason: 'being due shows nothing by itself');
    expect(await c.atSafeTransition('tab'), isTrue);
    expect(ads.interstitialShows, 1);
  });
}
