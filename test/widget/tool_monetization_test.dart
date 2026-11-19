// Widget-level acceptance for the credit gate + rewarded ad UX (spec Sections 102–104):
// credits are consumed only after a successful export, rewards are granted only from the ad SDK's
// reward callback, and an early close / no fill never unlocks anything or loses the user's work.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/ads/consent_service.dart';
import 'package:pdf_nova/core/ads/monetization_coordinator.dart';
import 'package:pdf_nova/core/ads/rewards.dart';
import 'package:pdf_nova/core/cloud/cloud_client_base.dart' show SecureStore;
import 'package:pdf_nova/core/config/app_config.dart';
import 'package:pdf_nova/core/credits/credit_repository.dart';
import 'package:pdf_nova/core/database/database.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/errors/pdf_nova_failure.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/tools/tool_scaffold.dart';
import 'screen_harness.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

class _Consent extends ConsentService {
  @override
  bool get canRequestAds => true;
  @override
  Future<void> gatherAndInitialize() async {}
}

class _NoStore implements SecureStore {
  @override
  Future<String?> read(String key) async => null;
  @override
  Future<void> write(String key, String value) async {}
  @override
  Future<void> delete(String key) async {}
}

class _Harness {
  _Harness(this.db, this.ads, this.dir);
  final PdfNovaDatabase db;
  final TestAdProvider ads;
  final Directory dir;
  int runs = 0;
  late final credits = CreditRepository(db);
}

/// [longOcr]: the run shows the OCR interstitial, then takes 60 s (fake clock) as a long OCR would.
Future<_Harness> _pump(
  WidgetTester t, {
  required int credits,
  RewardOutcome? ad,
  bool premium = false,
  bool failRun = false,
  RewardsApi? rewardsApi,
  bool longOcr = false,
}) async {
  final dir = Directory.systemTemp.createTempSync('pdf_nova_widget');
  final db = PdfNovaDatabase(NativeDatabase.memory());
  final h = _Harness(db, TestAdProvider(next: ad ?? const RewardEarned('tok')), dir);
  await t.runAsync(() async {
    await h.credits.ensureInitialized();
    for (var i = 3; i > credits; i--) {
      await h.credits.recordSuccessfulExport(premium: false);
    }
  });
  addTearDown(() => dir.deleteSync(recursive: true));
  var clock = DateTime(2026, 11, 19, 10);
  final coordinator = MonetizationCoordinator(ads: h.ads, config: () => const MonetizationConfig(), isPremium: () => premium, now: () => clock);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        documentRepositoryProvider.overrideWithValue(DocumentRepository(db, rootOverride: dir)),
        adProviderProvider.overrideWithValue(h.ads),
        initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true)), // not the first session: ads on
        consentServiceProvider.overrideWithValue(_Consent()),
        isPremiumProvider.overrideWithValue(premium),
        if (longOcr) monetizationCoordinatorProvider.overrideWithValue(coordinator),
        // A qa / production build: rewards go through the server (SSV), never the SDK callback alone.
        if (rewardsApi != null)
          rewardedFlowProvider.overrideWith((ref) => RewardedFlow(ads: h.ads, api: rewardsApi, credits: () => h.credits, clientGrant: false)),
      ],
      child: MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: ToolScaffold(
          toolId: 'test_tool',
          title: 'Test tool',
          actionLabel: 'Export',
          body: const TextField(key: Key('userInput')),
          run: (p) async {
            h.runs++;
            if (failRun) throw const PdfNovaFailure(FailureKind.processingFailed);
            if (longOcr) {
              await coordinator.beforeOcr('ocr');
              clock = clock.add(const Duration(seconds: 60));
            }
            return const ToolOutput([
              ToolResultFile(name: 'out.txt', sourceType: SourceType.converted, bytes: [104, 105]),
            ]);
          },
        ),
      ),
    ),
  );
  await t.pump();
  return h;
}

/// Pumps while letting real async work (drift, file IO) complete. Real time is involved, so under a busy test
/// runner a fixed number of rounds is flaky: keep going until nothing on screen has changed for 5 rounds.
Future<void> _settle(WidgetTester t) async {
  String snapshot() => find.byType(Text).evaluate().map((e) => (e.widget as Text).data).join('|');
  var last = '', stable = 0;
  for (var i = 0; i < 120 && stable < 5; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    await t.pump(const Duration(milliseconds: 50));
    final now = snapshot();
    final busy = find.byType(PdfNovaProgressView).evaluate().isNotEmpty; // "Saving…" can sit still while IO runs
    stable = now == last && !busy ? stable + 1 : 0;
    last = now;
  }
}

Future<int> _credits(WidgetTester t, _Harness h) async => (await t.runAsync(() => h.credits.read()))!.credits;

/// Unmount first so drift's stream-cancel timers fire inside the test, then close the database.
Future<void> _end(WidgetTester t, _Harness h) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(Duration.zero);
  await t.runAsync(h.db.close);
}

void main() {
  testWidgets('with credits: exports directly, consumes exactly one, shows no ad', (t) async {
    final h = await _pump(t, credits: 3);
    await t.tap(find.text('Export'));
    await _settle(t);
    await pumpUntil(t, () => h.runs == 1);
    expect(h.runs, 1);
    expect(h.ads.rewardedShows, 0);
    await pumpUntil(t, () => find.text('Done!').evaluate().isNotEmpty); // credit is used only after success
    expect(await _credits(t, h), 2);
    await pumpUntil(t, () => find.text('Done!').evaluate().isNotEmpty);
    expect(find.text('Done!'), findsOneWidget);
    await _end(t, h);
  });

  testWidgets('out of credits: the reward resets the allowance to 3, export continues, then one is consumed', (t) async {
    final h = await _pump(t, credits: 0);
    await t.enterText(find.byKey(const Key('userInput')), 'my edits');
    await t.tap(find.text('Export'));
    await _settle(t);
    expect(h.runs, 0, reason: 'nothing runs before the unlock');
    await t.tap(find.textContaining('Watch ad'));
    await _settle(t);
    await pumpUntil(t, () => h.ads.rewardedShows == 1);
    expect(h.ads.rewardedShows, 1);
    await pumpUntil(t, () => find.text('3 document operations unlocked').evaluate().isNotEmpty);
    expect(find.text('3 document operations unlocked'), findsOneWidget);
    await t.tap(find.text('Continue'));
    await _settle(t);
    await pumpUntil(t, () => h.runs == 1);
    expect(h.runs, 1);
    await pumpUntil(t, () => find.text('Done!').evaluate().isNotEmpty); // credit is used only after success
    expect(await _credits(t, h), 2, reason: 'reset to 3 by the reward − 1 export (owner, round 8 #65)');
    await _end(t, h);
  });

  testWidgets('ad closed early: nothing unlocked, nothing exported, input kept', (t) async {
    final h = await _pump(t, credits: 0, ad: const RewardDismissed());
    await t.enterText(find.byKey(const Key('userInput')), 'my edits');
    await t.tap(find.text('Export'));
    await _settle(t);
    await t.tap(find.textContaining('Watch ad'));
    await _settle(t);
    await pumpUntil(t, () => find.text('Ad closed early').evaluate().isNotEmpty);
    expect(find.text('Ad closed early'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await _settle(t);
    expect(h.runs, 0);
    expect(await _credits(t, h), 0);
    await pumpUntil(t, () => find.text('my edits').evaluate().isNotEmpty);
    expect(find.text('my edits'), findsOneWidget, reason: 'the configure screen and user input survive');
    await _end(t, h);
  });

  testWidgets('no ad available: a free pass, the export goes on', (t) async {
    final h = await _pump(t, credits: 0, ad: const RewardUnavailable('no_fill'));
    await t.tap(find.text('Export'));
    await _settle(t);
    await t.tap(find.textContaining('Watch ad'));
    await _settle(t);
    expect(find.text("Ad isn't available right now."), findsNothing);
    await t.tap(find.text('Continue'));
    await _settle(t);
    await pumpUntil(t, () => h.runs == 1);
    expect(h.runs, 1);
    await pumpUntil(t, () => find.text('Done!').evaluate().isNotEmpty); // credit is used only after success
    expect(await _credits(t, h), 2, reason: 'the pass grants like an ad (3), the export used one');
    await _end(t, h);
  });

  testWidgets('offline (qa / production): the ad needs the server, nothing granted, nothing exported', (t) async {
    final offline = RewardsApi(
      idToken: ({forceRefresh = false}) async => 'jwt',
      store: _NoStore(),
      client: MockClient((_) async => throw http.ClientException('offline')),
      base: 'https://worker.test',
    );
    final h = await _pump(t, credits: 0, rewardsApi: offline);
    await t.tap(find.text('Export'));
    await _settle(t);
    await pumpUntil(t, () => find.text('Watch an ad to unlock 3 more document operations').evaluate().isNotEmpty);
    expect(find.text('Watch an ad to unlock 3 more document operations'), findsOneWidget);
    await t.tap(find.textContaining('Watch ad'));
    await _settle(t);
    await pumpUntil(t, () => find.text('Internet connection is required to unlock this operation.').evaluate().isNotEmpty);
    expect(find.text('Internet connection is required to unlock this operation.'), findsOneWidget);
    expect(h.ads.rewardedShows, 0, reason: 'no intent, no ad');
    await t.tap(find.text('Cancel'));
    await _settle(t);
    expect(h.runs, 0);
    expect(await _credits(t, h), 0);
    await _end(t, h);
  });

  testWidgets('failed export never consumes a credit', (t) async {
    final h = await _pump(t, credits: 2, failRun: true);
    await t.tap(find.text('Export'));
    await _settle(t);
    await pumpUntil(t, () => h.runs == 1);
    expect(h.runs, 1);
    await pumpUntil(t, () => find.text('Something went wrong').evaluate().isNotEmpty);
    expect(find.text('Something went wrong'), findsOneWidget);
    await pumpUntil(t, () => find.text('Done!').evaluate().isNotEmpty); // credit is used only after success
    expect(await _credits(t, h), 2);
    await _end(t, h);
  });

  testWidgets('3rd committed export: interstitial only after the result is saved and the user taps Done', (t) async {
    final h = await _pump(t, credits: 1); // two exports already → this one is #3
    await t.tap(find.text('Export'));
    await _settle(t);
    await pumpUntil(t, () => find.text('Done!').evaluate().isNotEmpty);
    expect(find.text('Done!'), findsOneWidget);
    expect(h.ads.interstitialShows, 0, reason: 'never during processing or saving');
    expect(Directory(p.join(h.dir.path, 'library')).listSync(), isNotEmpty, reason: 'saved before any ad');
    // #3 is also a review milestone: Play's review check holds ads for a moment (a due interstitial then waits for
    // the next transition, by design). Tap Done once the hold is over, as a user would after the review sheet.
    final ads = ProviderScope.containerOf(t.element(find.byType(ToolScaffold))).read(monetizationCoordinatorProvider);
    await pumpUntil(t, () => ads.blockedReason() == null);
    await t.ensureVisible(find.text('Done'));
    await t.tap(find.text('Done'));
    await _settle(t);
    await pumpUntil(t, () => h.ads.interstitialShows == 1);
    expect(h.ads.interstitialShows, 1);
    await _end(t, h);
  });

  testWidgets('3rd export after a long OCR with its own ad: no second interstitial on Done', (t) async {
    final h = await _pump(t, credits: 1, longOcr: true);
    await t.tap(find.text('Export'));
    await _settle(t);
    expect(h.ads.interstitialShows, 1, reason: 'the OCR ad');
    await t.ensureVisible(find.text('Done'));
    await t.tap(find.text('Done'));
    await _settle(t);
    expect(h.ads.interstitialShows, 1, reason: 'one ad per action');
    await _end(t, h);
  });

  testWidgets('a failed run is not a modification: no interstitial', (t) async {
    final h = await _pump(t, credits: 1, failRun: true);
    await t.tap(find.text('Export'));
    await _settle(t);
    await pumpUntil(t, () => find.text('Something went wrong').evaluate().isNotEmpty);
    expect(find.text('Something went wrong'), findsOneWidget);
    expect(h.ads.interstitialShows, 0);
    await _end(t, h);
  });

  testWidgets('premium: no gate, no ad, no credit change', (t) async {
    final h = await _pump(t, credits: 0, premium: true);
    await t.tap(find.text('Export'));
    await _settle(t);
    await pumpUntil(t, () => h.runs == 1);
    expect(h.runs, 1);
    expect(h.ads.rewardedShows, 0);
    expect(await _credits(t, h), 0);
    await t.ensureVisible(find.text('Done'));
    await t.tap(find.text('Done'));
    await _settle(t);
    expect(h.ads.interstitialShows, 0, reason: 'premium never sees interstitials');
    await _end(t, h);
  });
}
