import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_nova/core/database/database.dart';

import '../generated_migrations/schema.dart';

/// Every shipped schema migrates to the current one with the user's library intact. Snapshots: drift_schemas/
/// (v1 = v2 without documents.content_hash). On a schema change: bump schemaVersion, then
/// `dart run drift_dev schema dump lib/core/database/database.dart drift_schemas/` and
/// `dart run drift_dev schema generate drift_schemas/ test/generated_migrations/`, and add the step below.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;
  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  for (var from = 1; from < 2; from++) {
    test('schema v$from migrates to the current schema', () async {
      final db = PdfNovaDatabase(await verifier.startAt(from));
      await verifier.migrateAndValidate(db, 2);
      await db.close();
    });
  }

  test('v1 → v2 keeps the documents', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase.execute(
      "INSERT INTO documents (id, path, display_name, created_at, modified_at, favorite, tags) VALUES ('d1', '/lib/a.pdf', 'A.pdf', 1, 2, 1, 'work')",
    );
    final db = PdfNovaDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 2);
    final doc = await db.select(db.documents).getSingle();
    expect((doc.id, doc.displayName, doc.favorite, doc.tags, doc.contentHash), ('d1', 'A.pdf', true, 'work', null));
    await db.close();
  });
}
