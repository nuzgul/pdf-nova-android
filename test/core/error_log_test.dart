import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/errors/error_log.dart';

void main() {
  test('records the error type and stack lines, never the message; stays bounded', () async {
    final dir = await Directory.systemTemp.createTemp('error_log');
    addTearDown(() {
      ErrorLog.file = null;
      return dir.delete(recursive: true);
    });
    expect(await ErrorLog.recent(), isNull, reason: 'not recording');

    ErrorLog.file = File('${dir.path}/errors.log');
    expect(await ErrorLog.recent(), isNull, reason: 'nothing recorded yet');
    ErrorLog.record(const FileSystemException('/storage/secret contract.pdf'), StackTrace.current);
    final log = (await ErrorLog.recent())!;
    expect(log, contains('FileSystemException'));
    expect(log, isNot(contains('secret contract')));

    for (var i = 0; i < 120; i++) { // ~600 bytes each: past the 32 KB trim point
      ErrorLog.record(StateError('x'), StackTrace.current);
    }
    expect(ErrorLog.file!.lengthSync(), lessThan(40 * 1024));
    expect((await ErrorLog.recent(maxChars: 500))!.length, 500);
  }, timeout: const Timeout(Duration(minutes: 2))); // flushed writes are slow when the whole suite runs
}
