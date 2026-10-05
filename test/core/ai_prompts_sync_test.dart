import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/ai/ai_models.dart';
import 'package:pdf_nova/core/ai/ai_prompts.dart';

/// The backend (backend/prompts.json) must use exactly the app's task contract, so switching from a developer
/// key to production can't change behaviour. Regenerate with: PDFNOVA_UPDATE_PROMPTS=1 flutter test test/core/ai_prompts_sync_test.dart
void main() {
  test('backend prompts and schemas match the app', () {
    final expected = const JsonEncoder.withIndent('  ').convert({'prompts': aiTaskPrompts, 'schemas': aiSchemas});
    final file = File('backend/prompts.json');
    if (Platform.environment['PDFNOVA_UPDATE_PROMPTS'] == '1') file.writeAsStringSync('$expected\n');
    expect(file.existsSync(), isTrue, reason: 'run with PDFNOVA_UPDATE_PROMPTS=1 to create it');
    expect(file.readAsStringSync().trim(), expected.trim(), reason: 'backend/prompts.json is stale — regenerate it');
    expect(aiTaskPrompts.keys, containsAll(['summarize', 'tasks', 'ask', 'ask_across', 'translate', 'study']));
  });
}
