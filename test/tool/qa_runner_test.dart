// Round 8 QA tooling: docs/round8/qa/run_r8_coverage.sh's default NAME reaches `flutter test --name` as a valid
// regular expression that picks exactly the coverage flows it promises (it once lost its backslash to bash's quote
// removal: "Unterminated group", exit 64).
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
}
