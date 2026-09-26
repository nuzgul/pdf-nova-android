import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/ai/ai_models.dart';

/// A study set the user chose to keep: stays on the phone (app-private storage), never uploaded.
class StudySet {
  const StudySet({required this.id, required this.docId, required this.docName, required this.kind, required this.createdAt, required this.items, this.scope = ''});
  final String id;
  final String docId;
  final String docName;
  final StudyKind kind;
  final DateTime createdAt;
  final List<StudyItem> items;
  final String scope; // e.g. "Pages 3–7", for the list

  Map<String, Object?> toJson() => {
    'id': id,
    'docId': docId,
    'docName': docName,
    'kind': kind.name,
    'createdAt': createdAt.toIso8601String(),
    'scope': scope,
    'items': [for (final i in items) i.toJson()],
  };

  static StudySet? fromJson(Map<String, Object?> j) {
    final kind = StudyKind.values.where((k) => k.name == j['kind']).firstOrNull;
    if (kind == null) return null;
    return StudySet(
      id: j['id'] as String,
      docId: j['docId'] as String? ?? '',
      docName: j['docName'] as String? ?? '',
      kind: kind,
      createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
      scope: j['scope'] as String? ?? '',
      items: [for (final i in (j['items'] as List? ?? const [])) StudyItem.fromJson((i as Map).cast())],
    );
  }
}

/// Saved study sets, one JSON file each under the app's support directory.
class StudySetStore {
  StudySetStore({Directory? root}) : _root = root;
  final Directory? _root;

  Future<Directory> _dir() async => Directory(p.join((_root ?? await getApplicationSupportDirectory()).path, 'study_sets')).create(recursive: true);

  Future<StudySet> save({required String docId, required String docName, required StudyKind kind, required List<StudyItem> items, String scope = ''}) async {
    final set = StudySet(id: const Uuid().v4(), docId: docId, docName: docName, kind: kind, createdAt: DateTime.now(), items: items, scope: scope);
    final f = File(p.join((await _dir()).path, '${set.id}.json'));
    await f.writeAsString(jsonEncode(set.toJson()), flush: true);
    return set;
  }

  /// Newest first; [docId] limits to one document.
  Future<List<StudySet>> list({String? docId}) async {
    final out = <StudySet>[];
    await for (final f in (await _dir()).list()) {
      if (f is! File || !f.path.endsWith('.json')) continue;
      try {
        final s = StudySet.fromJson((jsonDecode(await f.readAsString()) as Map).cast());
        if (s != null && (docId == null || s.docId == docId)) out.add(s);
      } catch (_) {
        // unreadable file: skip it
      }
    }
    return out..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> delete(String id) async {
    final f = File(p.join((await _dir()).path, '$id.json'));
    if (await f.exists()) await f.delete();
  }
}
