import '../config/app_config.dart';
import '../database/database.dart';

/// Free plan: [AppConfig.freeAiActionsPerDay] cloud AI actions per calendar day (a summary, an answer, a
/// translation, a study set), counted when the action starts. Pro users are never counted (callers check).
/// Kept as two rows of the settings table.
class AiQuota {
  AiQuota(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;
  final PdfNovaDatabase _db;
  final DateTime Function() _now;
  static const _dayKey = 'ai_quota_day', _usedKey = 'ai_quota_used';

  String get _today {
    final d = _now();
    return '${d.year}-${d.month}-${d.day}';
  }

  Future<int> usedToday() async {
    final rows = {
      for (final r in await (_db.select(_db.settings)..where((t) => t.key.isIn([_dayKey, _usedKey]))).get()) r.key: r.value,
    };
    return rows[_dayKey] == _today ? int.tryParse(rows[_usedKey] ?? '') ?? 0 : 0;
  }

  /// Counts one action and returns true, or returns false when today's free actions are used up.
  Future<bool> tryUse({int limit = AppConfig.freeAiActionsPerDay}) => _db.transaction(() async {
    final used = await usedToday();
    if (used >= limit) return false;
    await _db.batch((b) => b.insertAllOnConflictUpdate(_db.settings, [SettingsCompanion.insert(key: _dayKey, value: _today), SettingsCompanion.insert(key: _usedKey, value: '${used + 1}')]));
    return true;
  });
}
