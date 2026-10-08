// Round 8 QA tooling: docs/round8/qa/run_r8_coverage.sh's default NAME reaches `flutter test --name` as a valid
// regular expression that picks exactly the coverage flows it promises (it once lost its backslash to bash's quote
// removal: "Unterminated group", exit 64). The ads flow waits for a full-screen ad longer than the runner keeps one up.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('run_r8_coverage.sh: the default NAME is a valid regex picking the six coverage flows, not My designs', () {
    final line = File('docs/round8/qa/run_r8_coverage.sh').readAsLinesSync().singleWhere((l) => l.startsWith(r'NAME=${NAME:-'));
    final word = line.substring(r'NAME=${NAME:-'.length, line.lastIndexOf('}'));
    expect(word, isNot(contains(r'\')), reason: 'bash drops a backslash in \${NAME:-...}, and flutter.bat one passed in NAME');
    final name = RegExp(word);
    final flows = [
      for (final m in RegExp(r"^  testWidgets\('([^']+)'", multiLine: true).allMatches(File('integration_test/round8_device_test.dart').readAsStringSync())) m[1]!,
    ];
    expect(flows.length, greaterThan(15));
    final picked = flows.where(name.hasMatch).map((f) => f.split(RegExp('[:(]')).first.trim()).toList();
    expect(picked, ['camera scan', 'ads', 'open with', '150-page PDF', 'Read Aloud', 'Edit PDF']);
  });

  // Device round 2: the flow checked the interstitial 20 s after Done, but the closer only closes an ad after 36 s
  // and CountingAds counts it when it closes: 0 interstitials read, and the AI step's rewarded ad got RewardBusy.
  test('ads flow: the interstitial is checked once the runner has closed it, and the wait outlasts the closer', () {
    final runner = File('docs/round8/qa/run_r8_coverage.sh').readAsStringSync();
    final closer = runner.substring(runner.indexOf('ad_closer() {'), runner.indexOf('openwith_driver() {'));
    final polls = int.parse(RegExp(r'\$seen -ge (\d+)').firstMatch(closer)![1]!), every = int.parse(RegExp(r'sleep (\d+)').firstMatch(closer)![1]!);
    final flow = File('integration_test/round8_device_test.dart').readAsStringSync();
    final wait = int.parse(RegExp(r'const fullScreenAdSeconds = (\d+);').firstMatch(flow)![1]!);
    expect(wait, greaterThanOrEqualTo(polls * every + 15), reason: 'closed after ${polls * every} s (+ adb / uiautomator time)');
    expect(
      RegExp(r"tap\(find\.text\('Done'\)\.last\);\s*await untilAdsClosed\(t, ads\);[^\n]*\n\s*s\.check\(ads\.interstitials").hasMatch(flow),
      isTrue,
      reason: 'Done, wait for the ad to close, then count it',
    );
    expect(RegExp(r'open\+\+;').allMatches(flow.substring(flow.indexOf('class CountingAds'))).length, 2, reason: 'both full-screen kinds are tracked while open');
  });
}
