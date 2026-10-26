import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pdf_nova/core/analytics/analytics.dart';

void main() {
  tearDown(() => Analytics.enabled = false);

  test('off: nothing is counted or sent', () async {
    Analytics.enabled = false;
    Analytics.log(AnalyticsEvent.appOpen);
    expect(Analytics.pending, isEmpty);
    var calls = 0;
    await Analytics.flush(version: '1.0.0+4', baseUrl: 'https://api.test', client: MockClient((_) async => (++calls, http.Response('', 204)).$2));
    expect(calls, 0);
  });

  test('on: counts per event and tool id; free text never becomes a key', () {
    Analytics.enabled = true;
    Analytics.log(AnalyticsEvent.exportCompleted, toolId: 'merge');
    Analytics.log(AnalyticsEvent.exportCompleted, toolId: 'merge');
    Analytics.log(AnalyticsEvent.appOpen);
    Analytics.log(AnalyticsEvent.exportCompleted, toolId: 'My File.pdf');
    expect(Analytics.pending, {'exportCompleted:merge': 2, 'appOpen': 1, 'exportCompleted': 1});
    Analytics.enabled = false;
    expect(Analytics.pending, isEmpty, reason: 'turning it off drops what was counted');
  });

  test('flush posts the version and counts once, then starts over', () async {
    Analytics.enabled = true;
    Analytics.log(AnalyticsEvent.pdfOpened);
    Analytics.log(AnalyticsEvent.purchaseStarted, toolId: 'yearly');
    final sent = <Map<String, dynamic>>[];
    final client = MockClient((r) async {
      expect(r.url.toString(), 'https://api.test/v1/events');
      sent.add(jsonDecode(r.body) as Map<String, dynamic>);
      return http.Response('', 204);
    });
    await Analytics.flush(version: '1.0.0+4', baseUrl: 'https://api.test', client: client);
    await Analytics.flush(version: '1.0.0+4', baseUrl: 'https://api.test', client: client);
    expect(sent, [
      {'v': '1.0.0+4', 'c': {'pdfOpened': 1, 'purchaseStarted:yearly': 1}},
    ]);
    expect(Analytics.pending, isEmpty);
  });

  test('a session never sends more than 60 distinct counters', () {
    Analytics.enabled = true;
    for (var i = 0; i < 80; i++) {
      Analytics.log(AnalyticsEvent.exportCompleted, toolId: 'tool_$i');
    }
    expect(Analytics.pending.length, 60);
  });
}
