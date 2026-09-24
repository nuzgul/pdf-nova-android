import 'package:drift/drift.dart';

import '../config/app_config.dart';
import '../database/database.dart';

class CreditSnapshot {
  const CreditSnapshot({required this.credits, required this.lifetimeExports, required this.hasSeenInitialInterstitial, required this.exportsSinceInterstitial, this.lastInterstitialAt});
  final int credits;
  final int lifetimeExports;
  final bool hasSeenInitialInterstitial;
  final int exportsSinceInterstitial;
  final DateTime? lastInterstitialAt;
}

/// Free-operation ledger. Rules (docs/ADS.md):
/// - fresh install = 3 credits; reading/searching/bookmarking/opening never touch this;
/// - one credit is consumed only AFTER an export was successfully written ([recordSuccessfulExport]);
/// - a rewarded ad grants +2 exactly once per completion token ([grantReward] is idempotent).
/// Premium users bypass the ledger entirely (callers check entitlement first).
class CreditRepository {
  CreditRepository(this._db);
  final PaperlyDatabase _db;

  static const _row = 1;

  Future<void> ensureInitialized() => _db.transaction(() async {
        final existing = await (_db.select(_db.creditState)..where((t) => t.id.equals(_row))).getSingleOrNull();
        if (existing == null) {
          await _db.into(_db.creditState).insert(CreditStateCompanion.insert(id: const Value(_row), credits: AppConfig.freeCreditsOnInstall));
        }
      });

  Stream<CreditSnapshot> watch() => (_db.select(_db.creditState)..where((t) => t.id.equals(_row))).watchSingleOrNull().map(_toSnapshot);

  Future<CreditSnapshot> read() async => _toSnapshot(await (_db.select(_db.creditState)..where((t) => t.id.equals(_row))).getSingleOrNull());

  CreditSnapshot _toSnapshot(CreditStateData? r) => r == null
      ? const CreditSnapshot(credits: AppConfig.freeCreditsOnInstall, lifetimeExports: 0, hasSeenInitialInterstitial: false, exportsSinceInterstitial: 0)
      : CreditSnapshot(
          credits: r.credits,
          lifetimeExports: r.lifetimeExports,
          hasSeenInitialInterstitial: r.hasSeenInitialInterstitial,
          exportsSinceInterstitial: r.exportsSinceInterstitial,
          lastInterstitialAt: r.lastInterstitialAt,
        );

  /// Call once the output file is durably written. Never below zero: if two exports raced past the
  /// pre-check, the user keeps the second result rather than losing work.
  // ponytail: clamp instead of reservation; switch to reserve/refund if parallel exports become a real flow.
  Future<CreditSnapshot> recordSuccessfulExport({required bool premium}) async {
    await ensureInitialized();
    await _db.transaction(() async {
      final r = await (_db.select(_db.creditState)..where((t) => t.id.equals(_row))).getSingle();
      await (_db.update(_db.creditState)..where((t) => t.id.equals(_row))).write(CreditStateCompanion(
        credits: Value(premium ? r.credits : (r.credits - 1).clamp(0, 1 << 30)),
        lifetimeExports: Value(r.lifetimeExports + 1),
        exportsSinceInterstitial: Value(r.exportsSinceInterstitial + 1),
      ));
    });
    return read();
  }

  /// Grants [amount] credits for a verified rewarded-ad completion. Returns false for a duplicate token.
  Future<bool> grantReward(String token, {int amount = AppConfig.creditsPerReward}) async {
    await ensureInitialized();
    return _db.transaction(() async {
      final dup = await (_db.select(_db.rewardGrants)..where((t) => t.token.equals(token))).getSingleOrNull();
      if (dup != null) return false;
      await _db.into(_db.rewardGrants).insert(RewardGrantsCompanion.insert(token: token, amount: amount, grantedAt: DateTime.now()));
      final r = await (_db.select(_db.creditState)..where((t) => t.id.equals(_row))).getSingle();
      await (_db.update(_db.creditState)..where((t) => t.id.equals(_row))).write(CreditStateCompanion(credits: Value(r.credits + amount)));
      return true;
    });
  }

  Future<void> markInterstitialShown(DateTime at) async {
    await ensureInitialized();
    await (_db.update(_db.creditState)..where((t) => t.id.equals(_row))).write(CreditStateCompanion(
      hasSeenInitialInterstitial: const Value(true),
      exportsSinceInterstitial: const Value(0),
      lastInterstitialAt: Value(at),
    ));
  }
}
