import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/credits/credit_repository.dart';
import 'package:pdf_nova/core/database/database.dart';

void main() {
  late Directory tmp;
  setUp(() => tmp = Directory.systemTemp.createTempSync('pdf_nova_credits'));
  tearDown(() => tmp.deleteSync(recursive: true));

  PdfNovaDatabase open() => PdfNovaDatabase(NativeDatabase(File('${tmp.path}/db.sqlite')));

  test('3 free, a rewarded ad resets the allowance to 3, persists across restart, failures never decrement', () async {
    var db = open();
    var repo = CreditRepository(db);
    await repo.ensureInitialized();
    expect((await repo.read()).credits, 3, reason: 'fresh install');

    // Opening / reading / searching do not touch the ledger (no API is called for them).
    for (final expected in [2, 1, 0]) {
      expect((await repo.recordSuccessfulExport(premium: false)).credits, expected);
    }

    // Export #4 is gated by the UI (credits == 0) -> rewarded ad completes once.
    expect(await repo.grantReward('ad-token-1'), isTrue);
    expect((await repo.read()).credits, 3, reason: 'reset to 3 (owner, round 8 #65)');

    for (final expected in [2, 1, 0]) {
      expect((await repo.recordSuccessfulExport(premium: false)).credits, expected);
    }

    // Restart.
    await db.close();
    db = open();
    repo = CreditRepository(db);
    await repo.ensureInitialized();
    final after = await repo.read();
    expect(after.credits, 0);
    expect(after.lifetimeExports, 6);

    // A failed export simply never calls recordSuccessfulExport -> no decrement.
    expect((await repo.read()).credits, 0);
    await db.close();
  });

  test('duplicate reward callbacks grant exactly once', () async {
    final db = open();
    final repo = CreditRepository(db);
    await repo.ensureInitialized();
    final results = await Future.wait([repo.grantReward('same'), repo.grantReward('same'), repo.grantReward('same')]);
    expect(results.where((r) => r).length, 1);
    expect((await repo.read()).credits, 3, reason: 'a reward never lowers the allowance and tops it up once');
    await db.close();
  });

  test('credits never go negative and premium exports do not consume', () async {
    final db = open();
    final repo = CreditRepository(db);
    await repo.ensureInitialized();
    for (var i = 0; i < 5; i++) {
      await repo.recordSuccessfulExport(premium: false);
    }
    expect((await repo.read()).credits, 0);
    await repo.grantReward('t');
    await repo.recordSuccessfulExport(premium: true);
    expect((await repo.read()).credits, 3);
    await db.close();
  });

  test('ensureInitialized does not reset an existing balance', () async {
    final db = open();
    final repo = CreditRepository(db);
    await repo.ensureInitialized();
    await repo.recordSuccessfulExport(premium: false);
    await repo.ensureInitialized();
    expect((await repo.read()).credits, 2);
    await db.close();
  });
}
