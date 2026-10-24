// Round 8 #64: Free = a reserved ad area at the bottom of Home, Files and Tools, docked above the tab bar (never
// over it), with the page ending above it (nothing scrolls under it). No ad = no slot and no space. Settings and
// Pro: no slot, no reserved space. A cold start's slot asks again when consent arrives.
import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf_nova/app/shell.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart' show NativeTemplateStyle;
import 'package:pdf_nova/core/ads/ad_provider.dart';
import 'package:pdf_nova/core/ads/consent_service.dart';
import 'package:pdf_nova/core/design_system/design_system.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/l10n/generated/app_localizations.dart';

import 'screen_harness.dart' show FakeConsent;

const _h = 760.0;
const _tabs = ['home', 'files', 'tools', 'settings'];

/// Consent as a cold start sees it: not gathered yet, then ready a few seconds later ([ready]).
class _LateConsent extends FakeConsent {
  final ready = ValueNotifier(false);
  @override
  bool get canRequestAds => ready.value;
  @override
  ValueListenable<bool> get adsReady => ready;
}

/// The real provider's rule: no ad request (no ad) while consent does not allow one.
class _ConsentAds extends TestAdProvider {
  _ConsentAds(this.consent) : super(slotFill: true);
  final ConsentService consent;
  @override
  Future<SlotAd?> loadSlotAd(NativeTemplateStyle style, {bool panel = false}) async {
    if (consent.canRequestAds) return super.loadSlotAd(style, panel: panel);
    slotLoads++;
    return null;
  }
}

Future<TestAdProvider> _pump(WidgetTester t, {bool premium = false, bool fill = true, ConsentService? consent, TestAdProvider? provider}) async {
  await t.binding.setSurfaceSize(const Size(360, _h));
  addTearDown(() => t.binding.setSurfaceSize(null));
  final ads = provider ?? TestAdProvider(slotFill: fill);
  Widget page(String name) => Scaffold(
    body: ListView(
      key: Key('page-$name'),
      children: [for (var i = 0; i < 40; i++) SizedBox(height: 60, child: Text('$name $i'))],
    ),
  );
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => PdfNovaShell(navigationShell: shell),
        branches: [
          for (final n in _tabs)
            StatefulShellBranch(
              routes: [GoRoute(path: '/$n', builder: (_, _) => page(n))],
            ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      overrides: [adProviderProvider.overrideWithValue(ads), consentServiceProvider.overrideWithValue(consent ?? FakeConsent()), isPremiumProvider.overrideWithValue(premium)],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildPdfNovaTheme(Brightness.light),
        localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await t.pump();
  await t.pump();
  return ads;
}

final _slot = find.byKey(const Key('ad-slot'));
Rect _dock(WidgetTester t) => t.getRect(find.byType(BackdropFilter).last);
Rect _page(WidgetTester t, String n) => t.getRect(find.byKey(Key('page-$n')));

Future<void> _open(WidgetTester t, String label) async {
  await t.tap(find.text(label));
  await t.pump();
  await t.pump();
}

void main() {
  testWidgets('Free: the slot sits above the tab bar on Home, Files and Tools; the page ends above it', (t) async {
    final ads = await _pump(t);
    for (final (n, label) in [('home', 'Home'), ('files', 'Files'), ('tools', 'Tools')]) {
      if (n != 'home') await _open(t, label);
      expect(_slot, findsOneWidget, reason: n);
      expect(find.byKey(const Key('test-slot-ad')), findsOneWidget, reason: '$n: the ad view itself, no placeholder');
      final slot = t.getRect(_slot);
      expect(slot.height, greaterThan(0));
      expect(slot.bottom, lessThanOrEqualTo(_dock(t).top), reason: '$n: never over the tab bar');
      expect(_page(t, n).bottom, lessThanOrEqualTo(slot.top), reason: '$n: content never under the ad');
      // Scrolled to the very end, the last row is fully above the ad.
      await t.fling(find.byKey(Key('page-$n')), const Offset(0, -4000), 3000);
      await t.pumpAndSettle();
      expect(t.getRect(find.text('$n 39')).bottom, lessThanOrEqualTo(slot.top), reason: n);
    }
    // Settings: no slot and no reserved space (the page runs under the glass dock as designed).
    await _open(t, 'Settings');
    expect(_slot, findsNothing);
    expect(_page(t, 'settings').bottom, _h);
    // Back on a slot tab: the same ad again, not a new request.
    await _open(t, 'Tools');
    expect(_slot, findsOneWidget);
    expect(ads.slotLoads, 1);
  });

  testWidgets('Free cold start: the slot is built before consent, and asks again as soon as ads may be requested', (t) async {
    final consent = _LateConsent();
    final ads = await _pump(t, consent: consent, provider: _ConsentAds(consent));
    expect(_slot, findsNothing, reason: 'no consent yet: no ad, no empty box');
    expect(ads.slotLoads, 1);
    consent.ready.value = true; // consent gathered, SDK initialized
    await t.pump();
    await t.pump();
    expect(ads.slotLoads, 2, reason: 'asked again at once, not only after a return from Settings a minute later');
    expect(_slot, findsOneWidget);
    expect(find.byKey(const Key('test-slot-ad')), findsOneWidget);
  });

  testWidgets('Free with no ad to show: no slot, no empty box, no reserved space', (t) async {
    final ads = await _pump(t, fill: false);
    expect(ads.slotLoads, 1);
    expect(_slot, findsNothing);
    expect(_page(t, 'home').bottom, _h);
  });

  testWidgets('Pro: never a slot, never a request, no reserved space', (t) async {
    final ads = await _pump(t, premium: true);
    for (final (n, label) in [('home', 'Home'), ('files', 'Files'), ('tools', 'Tools')]) {
      if (n != 'home') await _open(t, label);
      expect(_slot, findsNothing, reason: n);
      expect(_page(t, n).bottom, _h, reason: n);
    }
    expect(ads.slotLoads, 0);
  });
}
