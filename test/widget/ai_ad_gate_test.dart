// Round 8 #66 / #19: free AI = two rewarded ads per use ("Ad 1 / 2", "Ad 2 / 2"; only the SDK's reward counts),
// except Ask PDF and AI Study (Pro offer, nothing sent). Pro: every AI tool, no ads.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/ads/consent_service.dart';
import 'package:pdf_nova/core/ads/rewards.dart';
import 'package:pdf_nova/core/ai/ai_models.dart';
import 'package:pdf_nova/core/ai/ai_service.dart';
import 'package:pdf_nova/core/ai/doc_index.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/files/document_repository.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/ai/ai_assistant_screen.dart';
import 'package:pdf_nova/features/ai/cloud_gate.dart';
import 'package:pdf_nova/features/ai/study_screen.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';
import 'package:pdfrx/pdfrx.dart';

import 'screen_harness.dart';

/// The cloud model as a test sees it: every call is recorded; only what these tests need returns a result.
class _FakeCloud implements AiProvider {
  final calls = <String>[];
  @override
  String get label => 'Fake cloud';
  @override
  bool get isCloud => true;
  @override
  Future<String> translate(String text, {required String targetLanguage, String? register}) async {
    calls.add('translate');
    return 'Bonjour';
  }

  @override
  Future<DocumentSummary> summarize(AiCorpus corpus, {int doc = 0, required String locale}) async {
    calls.add('summarize');
    return const DocumentSummary(type: DocType.generic, fields: [], overview: 'A short test document.', generated: true, pageCount: 1);
  }

  @override
  dynamic noSuchMethod(Invocation i) {
    calls.add('${i.memberName}');
    throw UnimplementedError();
  }
}

class _Consent extends ConsentService {
  @override
  bool get canRequestAds => true;
  @override
  Future<void> gatherAndInitialize() async {}
}

const _consented = AppSettings(onboardingDone: true, aiConsent: true);

/// A button that asks [requireCloud] for one action and, when allowed, sends it (a translation).
Future<(_FakeCloud, TestAdProvider)> _probe(WidgetTester t, {bool premium = false, bool proOnly = false, TestAdProvider? adProvider}) async {
  final cloud = _FakeCloud(), ads = adProvider ?? TestAdProvider();
  await t.binding.setSurfaceSize(const Size(412, 900));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        cloudAiProvider.overrideWithValue(cloud),
        adProviderProvider.overrideWithValue(ads),
        consentServiceProvider.overrideWithValue(_Consent()),
        isPremiumProvider.overrideWithValue(premium),
        initialSettingsProvider.overrideWithValue(_consented),
      ],
      child: MaterialApp(
        theme: buildPdfNovaTheme(Brightness.light),
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => Center(
              child: TextButton(
                onPressed: () async {
                  final p = await requireCloud(context, ref, proOnly: proOnly);
                  await p?.translate('Hello', targetLanguage: 'fr');
                },
                child: const Text('Go'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return (cloud, ads);
}

/// A rewarded ad that stays on screen (the full-screen ad Activity) until [close] completes.
class _HeldAds extends TestAdProvider {
  Completer<void>? close;
  @override
  Future<RewardOutcome> showRewarded({RewardKind kind = RewardKind.documents, SsvOptions? ssv}) async {
    final r = await super.showRewarded(kind: kind, ssv: ssv);
    await close?.future;
    return r;
  }
}

Future<void> _tap(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await t.pumpAndSettle();
}

/// Real-clock rounds (PDFium reads the page on its worker) until [until] shows up, then lets a sheet or dialog
/// finish sliding in so a tap lands on it.
Future<void> _idle(WidgetTester t, Finder until, {int rounds = 150}) async {
  for (var i = 0; i < rounds && until.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump(const Duration(milliseconds: 60));
  }
  await t.pump(const Duration(milliseconds: 600));
}

/// Pumps [screen] for a free user who already allowed PDF NOVA AI, with one one-page text PDF in the library.
Future<(_FakeCloud, TestAdProvider)> _screen(WidgetTester t, Widget Function(String docId) screen) async {
  final cloud = _FakeCloud(), ads = TestAdProvider();
  final bytes = await (pw.Document()..addPage(pw.Page(build: (_) => pw.Text('Invoice total 120 EUR, due on 12 March 2026.')))).save();
  late String id;
  await pumpScreen(
    t,
    Builder(builder: (_) => screen(id)),
    size: const Size(412, 900),
    settings: _consented,
    ads: ads,
    overrides: [cloudAiProvider.overrideWithValue(cloud)],
    seed: (db, repo) async => id = (await repo.saveBytes(bytes, 'invoice.pdf', sourceType: SourceType.imported)).id,
  );
  return (cloud, ads);
}

void main() {
  group('requireCloud', () {
    testWidgets('Pro: no ads, the action is sent at once', (t) async {
      final (cloud, ads) = await _probe(t, premium: true);
      await _tap(t, 'Go');
      expect(ads.rewardedShows, 0);
      expect(find.text('Ad 1 of 2'), findsNothing);
      expect(cloud.calls, ['translate']);
    });

    testWidgets('Pro: a Pro-only tool (Ask PDF, AI Study) is sent without ads or offer', (t) async {
      final (cloud, ads) = await _probe(t, premium: true, proOnly: true);
      await _tap(t, 'Go');
      expect(ads.rewardedShows, 0);
      expect(cloud.calls, ['translate']);
    });

    testWidgets('Free: Ad 1 / 2, then Ad 2 / 2, both earned, then sent exactly once', (t) async {
      final (cloud, ads) = await _probe(t);
      await _tap(t, 'Go');
      expect(find.text('Ad 1 of 2'), findsOneWidget);
      expect(ads.rewardedShows, 0, reason: 'each ad is started by the user');
      await _tap(t, 'Watch ad');
      expect(find.text('Ad 2 of 2'), findsOneWidget);
      expect(cloud.calls, isEmpty, reason: 'one ad does not unlock the action');
      await _tap(t, 'Watch ad');
      expect(find.text('Ad 2 of 2'), findsNothing, reason: 'the sheet closed');
      expect(ads.rewardedShows, 2);
      expect(cloud.calls, ['translate']);
    });

    // Honor 2026-10-30: the sheet was sometimes gone after an ad (stray input as the ad closes; the device runner's
    // repeated BACK), and an unlock earned then was thrown away with its two ads.
    testWidgets('Free: Back while the second ad is on screen does not lose the unlock', (t) async {
      final held = _HeldAds();
      final (cloud, _) = await _probe(t, adProvider: held);
      await _tap(t, 'Go');
      await _tap(t, 'Watch ad');
      held.close = Completer();
      await t.tap(find.text('Watch ad'));
      await t.pump();
      await t.binding.handlePopRoute(); // stray BACK as the ad closes
      await t.pump(const Duration(seconds: 1));
      held.close!.complete();
      await t.pump(const Duration(seconds: 1));
      expect(cloud.calls, ['translate'], reason: 'the earned unlock is used');
    });

    testWidgets('Free: an unlock earned after its sheet was closed serves the next action, no new ads', (t) async {
      final held = _HeldAds();
      final (cloud, _) = await _probe(t, adProvider: held);
      await _tap(t, 'Go');
      await _tap(t, 'Watch ad');
      held.close = Completer();
      await t.tap(find.text('Watch ad'));
      await t.pump();
      Navigator.of(t.element(find.byType(PdfNovaProgressView)), rootNavigator: true).pop(); // dragged away
      await t.pump(const Duration(seconds: 1));
      held.close!.complete();
      await t.pump(const Duration(seconds: 1));
      expect(cloud.calls, isEmpty);
      await _tap(t, 'Go');
      expect(find.text('Ad 1 of 2'), findsNothing);
      expect(held.rewardedShows, 2);
      expect(cloud.calls, ['translate']);
    });

    testWidgets('Free: the second ad closed early or unavailable → nothing sent, honest message', (t) async {
      final (cloud, ads) = await _probe(t);
      await _tap(t, 'Go');
      await _tap(t, 'Watch ad');
      ads.next = const RewardDismissed();
      await _tap(t, 'Watch ad');
      expect(find.text('Ad closed early'), findsOneWidget);
      expect(find.textContaining('nothing was sent'), findsOneWidget);
      expect(find.text('Ad 2 of 2'), findsOneWidget, reason: 'the earned first ad still counts in this sheet');
      ads.next = const RewardUnavailable('no_fill');
      await _tap(t, 'Try again');
      expect(find.text('Ad 2 of 2'), findsNothing, reason: 'no ad to show is a free pass: the sheet closed');
      expect(ads.rewardedShows, 3);
      expect(cloud.calls, ['translate']);
    });

    testWidgets('Free: a Pro-only tool shows the Pro offer, no ads, nothing sent', (t) async {
      final (cloud, ads) = await _probe(t, proOnly: true);
      await _tap(t, 'Go');
      expect(find.text('Ask PDF and AI Study are Pro'), findsOneWidget);
      await _tap(t, 'Close');
      expect(ads.rewardedShows, 0);
      expect(cloud.calls, isEmpty);
    });
  });

  group('AI screens (free user, PDF NOVA AI allowed)', () {
    const tts = MethodChannel('flutter_tts'); // Listen / stop on dispose
    setUpAll(() async {
      Pdfrx.pdfiumModulePath = File('build/native_assets/windows/pdfium.dll').absolute.path;
      await pdfrxInitialize();
      await loadRealFonts(); // test-font squares overflow rows real text fits in
    });
    setUp(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(tts, (_) async => 1));
    tearDown(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(tts, null));

    testWidgets('Summarize: two earned ads, then one summary request', (t) async {
      final (cloud, ads) = await _screen(t, (id) => AiAssistantScreen(docIds: [id], task: AiTask.summary));
      await _idle(t, find.text('Ad 1 of 2'));
      expect(find.text('Ad 1 of 2'), findsOneWidget, reason: 'opening Summarize = one AI use');
      expect(cloud.calls, isEmpty);
      await t.tap(find.text('Watch ad'));
      await _idle(t, find.text('Ad 2 of 2'));
      expect(cloud.calls, isEmpty);
      await t.tap(find.text('Watch ad'));
      await _idle(t, find.text('A short test document.'));
      expect(ads.rewardedShows, 2);
      expect(cloud.calls, ['summarize']);
      await closeScreen(t);
    });

    testWidgets('Ask PDF: a question shows the Pro offer, nothing is sent, the question stays', (t) async {
      final (cloud, ads) = await _screen(t, (id) => AiAssistantScreen(docIds: [id]));
      final input = find.byType(TextField);
      await _idle(t, find.byWidgetPredicate((w) => w is TextField && (w.enabled ?? true)));
      await t.enterText(input, 'What is the total?');
      await t.tap(find.byIcon(Icons.arrow_upward_rounded));
      await _idle(t, find.text('Ask PDF and AI Study are Pro'));
      expect(find.text('Ask PDF and AI Study are Pro'), findsOneWidget);
      await t.tap(find.text('Close'));
      await _idle(t, find.text('nothing'), rounds: 5);
      expect(find.text('Ask PDF and AI Study are Pro'), findsNothing);
      expect(ads.rewardedShows, 0);
      expect(cloud.calls, isEmpty);
      expect(t.widget<TextField>(input).controller!.text, 'What is the total?');
      await closeScreen(t);
    });

    testWidgets('AI Study: Generate shows the Pro offer, nothing is sent', (t) async {
      final (cloud, ads) = await _screen(t, (id) => StudyScreen(docId: id));
      final generate = find.widgetWithText(PdfNovaPrimaryButton, 'Generate');
      await _idle(t, find.byWidgetPredicate((w) => w is PdfNovaPrimaryButton && w.label == 'Generate' && w.onPressed != null));
      await t.tap(generate);
      await _idle(t, find.text('Ask PDF and AI Study are Pro'));
      expect(find.text('Ask PDF and AI Study are Pro'), findsOneWidget);
      await t.tap(find.text('Close'));
      await _idle(t, find.text('nothing'), rounds: 5);
      expect(find.text('Ask PDF and AI Study are Pro'), findsNothing);
      expect(ads.rewardedShows, 0);
      expect(cloud.calls, isEmpty);
      await closeScreen(t);
    });
  });
}
