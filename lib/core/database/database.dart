import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// Metadata only. Document *contents* (text, OCR output, AI prompts) are never stored here.
class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get path => text()(); // file inside PDF NOVA's private library
  TextColumn get displayName => text()();
  TextColumn get mimeType => text().withDefault(const Constant('application/pdf'))();
  IntColumn get sizeBytes => integer().withDefault(const Constant(0))();
  IntColumn get pageCount => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get modifiedAt => dateTime()();
  DateTimeColumn get lastOpenedAt => dateTime().nullable()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  TextColumn get category => text().nullable()(); // receipts, invoices, contracts, ...
  TextColumn get tags => text().withDefault(const Constant(''))(); // comma separated, user entered
  TextColumn get sourceType => text().withDefault(const Constant('imported'))(); // imported|scan|converted|signed|edited|...
  TextColumn get folderId => text().nullable()();
  IntColumn get lastPage => integer().withDefault(const Constant(1))();
  BoolColumn get encrypted => boolean().withDefault(const Constant(false))();
  TextColumn get contentHash => text().nullable()(); // sha1 of imported bytes, for "already in library" detection

  @override
  Set<Column> get primaryKey => {id};
}

class Folders extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get documentId => text().references(Documents, #id, onDelete: KeyAction.cascade)();
  IntColumn get page => integer()();
  TextColumn get label => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
}

/// Only rows the user explicitly chose to save. Image lives in the private app dir.
class SavedSignatures extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()(); // signature | initials
  TextColumn get path => text()();
  DateTimeColumn get createdAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

class ToolHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get toolId => text()();
  DateTimeColumn get usedAt => dateTime()();
}

/// Single row (id = 1). Mutated only inside transactions by CreditRepository.
class CreditState extends Table {
  IntColumn get id => integer()();
  IntColumn get credits => integer()();
  IntColumn get lifetimeExports => integer().withDefault(const Constant(0))();
  BoolColumn get hasSeenInitialInterstitial => boolean().withDefault(const Constant(false))();
  IntColumn get exportsSinceInterstitial => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastInterstitialAt => dateTime().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Idempotency ledger: one row per rewarded-ad completion token.
class RewardGrants extends Table {
  TextColumn get token => text()();
  IntColumn get amount => integer()();
  DateTimeColumn get grantedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {token};
}

class PremiumState extends Table {
  IntColumn get id => integer()();
  BoolColumn get isPremium => boolean()();
  TextColumn get productId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Privacy-safe: which feature ran on which document, never the prompt or answer.
class AiHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get documentId => text().nullable()();
  TextColumn get feature => text()();
  DateTimeColumn get createdAt => dateTime()();
}

@DriftDatabase(tables: [Documents, Folders, Bookmarks, SavedSignatures, Settings, ToolHistory, CreditState, RewardGrants, PremiumState, AiHistory])
class PdfNovaDatabase extends _$PdfNovaDatabase {
  PdfNovaDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'pdfnova'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(documents, documents.contentHash);
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      // Idempotent, additive: lookups by hash (dedupe), folder and bookmark owner stay O(log n).
      await customStatement('CREATE INDEX IF NOT EXISTS idx_documents_content_hash ON documents (content_hash)');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_documents_folder_id ON documents (folder_id)');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_bookmarks_document_id ON bookmarks (document_id)');
    },
  );
}
