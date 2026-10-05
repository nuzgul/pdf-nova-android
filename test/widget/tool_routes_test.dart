import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/app/router.dart';
import 'package:pdf_nova/core/providers.dart';
import 'package:pdf_nova/core/settings/app_settings.dart';
import 'package:pdf_nova/features/tools/tool_registry.dart';

void main() {
  test('every implemented tool id exists and routes to a real screen', () {
    final c = ProviderContainer(overrides: [initialSettingsProvider.overrideWithValue(const AppSettings(onboardingDone: true))]);
    addTearDown(c.dispose);
    final router = c.read(routerProvider);
    final ids = {for (final t in allTools) t.id};
    expect(implementedTools.difference(ids), isEmpty, reason: 'implementedTools lists unknown ids');
    for (final t in allTools.where((t) => implementedTools.contains(t.id))) {
      final uri = Uri(path: t.route, queryParameters: {...t.query, 'doc': 'x'});
      final m = router.configuration.findMatch(uri);
      expect(m.isError || m.matches.isEmpty, isFalse, reason: '${t.id} → ${t.route} has no route');
    }
  });
}
