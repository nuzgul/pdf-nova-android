// Responsive text audit: the main screens in the six languages, on a small, a standard and a large phone, at the
// default and larger system text sizes. Fails on any word broken across two lines ("Unlimite|d") and on any
// layout overflow.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:paperly/core/billing/entitlement_service.dart';
import 'package:paperly/core/providers.dart';
import 'package:paperly/features/files/files_screen.dart';
import 'package:paperly/features/home/home_screen.dart';
import 'package:paperly/features/premium/premium_screen.dart';
import 'package:paperly/features/settings/settings_screen.dart';
import 'package:paperly/features/tools/tools_screen.dart';

import 'screen_harness.dart';

class _NoPlay implements InAppPurchase {
  @override
  Future<bool> isAvailable() async => false;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _locales = ['en', 'fr', 'ar', 'es', 'de', 'it'];
const _phones = <(String, Size, double)>[
  ('small 320dp', Size(320, 640), 1.0),
  ('small 320dp, text 130%', Size(320, 640), 1.3),
  ('standard 360dp', Size(360, 780), 1.0),
  ('standard 360dp, text 130%', Size(360, 780), 1.3),
  ('standard 360dp, text 160%', Size(360, 780), 1.6),
  ('large 412dp', Size(412, 915), 1.0),
];

void main() {
  setUpAll(loadRealFonts);
  final screens = <String, Widget Function()>{
    'Home': () => const HomeScreen(),
    'Files': () => const FilesScreen(),
    'Tools': () => const ToolsScreen(),
    'Settings': () => const SettingsScreen(),
    'Premium': () => const PremiumScreen(),
  };
  for (final MapEntry(key: name, value: build) in screens.entries) {
    testWidgets('$name: no word broken across lines, no overflow, in every language and size', (t) async {
      final problems = <String>[];
      for (final loc in _locales) {
        for (final (phone, size, scale) in _phones) {
          await pumpScreen(
            t,
            build(),
            size: Size(size.width, name == 'Premium' || name == 'Settings' ? 3200 : size.height),
            textScale: scale,
            locale: Locale(loc),
            overrides: [
              if (name == 'Premium') ...[
                entitlementServiceProvider.overrideWith((ref) => EntitlementService(ref.watch(databaseProvider), iap: _NoPlay())),
                entitlementProvider.overrideWith((ref) => Stream.value(Entitlement.free)),
                premiumProductsProvider.overrideWith((ref) async => const <ProductDetails>[]),
              ],
            ],
          );
          final error = t.takeException();
          if (error != null) problems.add('[$loc, $phone] ${error.toString().split('\n').first}');
          for (final b in midWordBreaks(t)) {
            problems.add('[$loc, $phone] $b');
          }
          await closeScreen(t);
        }
      }
      expect(problems, isEmpty, reason: problems.take(40).join('\n'));
    });
  }
}
