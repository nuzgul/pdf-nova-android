import 'dart:convert';

import '../settings/app_settings.dart';

/// What a recent search was: typed words, a tool that was opened, or a document that was opened.
enum RecentKind { query, tool, document }

/// One entry of the local search history. Only what the user typed, a tool id, or a document id + its name are
/// kept: never text read from inside documents.
class RecentSearch {
  const RecentSearch(this.kind, this.value, {this.label});
  final RecentKind kind;
  final String value; // the query, the tool id or the document id
  final String? label; // a document's name when it was opened

  Map<String, String> toJson() => {'k': kind.name, 'v': value, 'l': ?label};

  static RecentSearch? fromJson(Object? j) {
    if (j is! Map) return null;
    final kind = RecentKind.values.where((k) => k.name == j['k']).firstOrNull;
    final v = j['v'];
    if (kind == null || v is! String || v.trim().isEmpty) return null;
    return RecentSearch(kind, v, label: j['l'] is String ? j['l'] as String : null);
  }

  @override
  bool operator ==(Object other) => other is RecentSearch && other.kind == kind && (kind == RecentKind.query ? other.value.toLowerCase() == value.toLowerCase() : other.value == value);

  @override
  int get hashCode => Object.hash(kind, kind == RecentKind.query ? value.toLowerCase() : value);
}

/// Newest first, no duplicates, at most [max] entries.
List<RecentSearch> addRecent(List<RecentSearch> list, RecentSearch item, {int max = 10}) {
  if (item.value.trim().isEmpty) return list;
  return [item, ...list.where((e) => e != item)].take(max).toList();
}

/// Local, private search history (kept in the app's settings table; wiped with "Delete all local data").
class SearchHistoryStore {
  SearchHistoryStore(this._repo);
  final SettingsRepository _repo;
  static const _key = 'searchHistory';

  Future<List<RecentSearch>> load() async {
    try {
      final raw = await _repo.readValue(_key);
      if (raw == null || raw.isEmpty) return const [];
      return [for (final j in jsonDecode(raw) as List) ?RecentSearch.fromJson(j)];
    } on FormatException {
      return const [];
    }
  }

  Future<void> save(List<RecentSearch> list) => _repo.writeValue(_key, jsonEncode([for (final e in list) e.toJson()]));
}
