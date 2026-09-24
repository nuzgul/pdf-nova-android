// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DocumentsTable extends Documents
    with TableInfo<$DocumentsTable, Document> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('application/pdf'),
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta(
    'lastOpenedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _sourceTypeMeta = const VerificationMeta(
    'sourceType',
  );
  @override
  late final GeneratedColumn<String> sourceType = GeneratedColumn<String>(
    'source_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('imported'),
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPageMeta = const VerificationMeta(
    'lastPage',
  );
  @override
  late final GeneratedColumn<int> lastPage = GeneratedColumn<int>(
    'last_page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _encryptedMeta = const VerificationMeta(
    'encrypted',
  );
  @override
  late final GeneratedColumn<bool> encrypted = GeneratedColumn<bool>(
    'encrypted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("encrypted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _contentHashMeta = const VerificationMeta(
    'contentHash',
  );
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
    'content_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    path,
    displayName,
    mimeType,
    sizeBytes,
    pageCount,
    createdAt,
    modifiedAt,
    lastOpenedAt,
    favorite,
    category,
    tags,
    sourceType,
    folderId,
    lastPage,
    encrypted,
    contentHash,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<Document> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(
        _lastOpenedAtMeta,
        lastOpenedAt.isAcceptableOrUnknown(
          data['last_opened_at']!,
          _lastOpenedAtMeta,
        ),
      );
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    if (data.containsKey('source_type')) {
      context.handle(
        _sourceTypeMeta,
        sourceType.isAcceptableOrUnknown(data['source_type']!, _sourceTypeMeta),
      );
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    if (data.containsKey('last_page')) {
      context.handle(
        _lastPageMeta,
        lastPage.isAcceptableOrUnknown(data['last_page']!, _lastPageMeta),
      );
    }
    if (data.containsKey('encrypted')) {
      context.handle(
        _encryptedMeta,
        encrypted.isAcceptableOrUnknown(data['encrypted']!, _encryptedMeta),
      );
    }
    if (data.containsKey('content_hash')) {
      context.handle(
        _contentHashMeta,
        contentHash.isAcceptableOrUnknown(
          data['content_hash']!,
          _contentHashMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Document map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Document(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      )!,
      lastOpenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_opened_at'],
      ),
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      ),
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      )!,
      sourceType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_type'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
      lastPage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_page'],
      )!,
      encrypted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}encrypted'],
      )!,
      contentHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_hash'],
      ),
    );
  }

  @override
  $DocumentsTable createAlias(String alias) {
    return $DocumentsTable(attachedDatabase, alias);
  }
}

class Document extends DataClass implements Insertable<Document> {
  final String id;
  final String path;
  final String displayName;
  final String mimeType;
  final int sizeBytes;
  final int? pageCount;
  final DateTime createdAt;
  final DateTime modifiedAt;
  final DateTime? lastOpenedAt;
  final bool favorite;
  final String? category;
  final String tags;
  final String sourceType;
  final String? folderId;
  final int lastPage;
  final bool encrypted;
  final String? contentHash;
  const Document({
    required this.id,
    required this.path,
    required this.displayName,
    required this.mimeType,
    required this.sizeBytes,
    this.pageCount,
    required this.createdAt,
    required this.modifiedAt,
    this.lastOpenedAt,
    required this.favorite,
    this.category,
    required this.tags,
    required this.sourceType,
    this.folderId,
    required this.lastPage,
    required this.encrypted,
    this.contentHash,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['path'] = Variable<String>(path);
    map['display_name'] = Variable<String>(displayName);
    map['mime_type'] = Variable<String>(mimeType);
    map['size_bytes'] = Variable<int>(sizeBytes);
    if (!nullToAbsent || pageCount != null) {
      map['page_count'] = Variable<int>(pageCount);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['modified_at'] = Variable<DateTime>(modifiedAt);
    if (!nullToAbsent || lastOpenedAt != null) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    }
    map['favorite'] = Variable<bool>(favorite);
    if (!nullToAbsent || category != null) {
      map['category'] = Variable<String>(category);
    }
    map['tags'] = Variable<String>(tags);
    map['source_type'] = Variable<String>(sourceType);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    map['last_page'] = Variable<int>(lastPage);
    map['encrypted'] = Variable<bool>(encrypted);
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    return map;
  }

  DocumentsCompanion toCompanion(bool nullToAbsent) {
    return DocumentsCompanion(
      id: Value(id),
      path: Value(path),
      displayName: Value(displayName),
      mimeType: Value(mimeType),
      sizeBytes: Value(sizeBytes),
      pageCount: pageCount == null && nullToAbsent
          ? const Value.absent()
          : Value(pageCount),
      createdAt: Value(createdAt),
      modifiedAt: Value(modifiedAt),
      lastOpenedAt: lastOpenedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOpenedAt),
      favorite: Value(favorite),
      category: category == null && nullToAbsent
          ? const Value.absent()
          : Value(category),
      tags: Value(tags),
      sourceType: Value(sourceType),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
      lastPage: Value(lastPage),
      encrypted: Value(encrypted),
      contentHash: contentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHash),
    );
  }

  factory Document.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Document(
      id: serializer.fromJson<String>(json['id']),
      path: serializer.fromJson<String>(json['path']),
      displayName: serializer.fromJson<String>(json['displayName']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      pageCount: serializer.fromJson<int?>(json['pageCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      modifiedAt: serializer.fromJson<DateTime>(json['modifiedAt']),
      lastOpenedAt: serializer.fromJson<DateTime?>(json['lastOpenedAt']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      category: serializer.fromJson<String?>(json['category']),
      tags: serializer.fromJson<String>(json['tags']),
      sourceType: serializer.fromJson<String>(json['sourceType']),
      folderId: serializer.fromJson<String?>(json['folderId']),
      lastPage: serializer.fromJson<int>(json['lastPage']),
      encrypted: serializer.fromJson<bool>(json['encrypted']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'path': serializer.toJson<String>(path),
      'displayName': serializer.toJson<String>(displayName),
      'mimeType': serializer.toJson<String>(mimeType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'pageCount': serializer.toJson<int?>(pageCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'modifiedAt': serializer.toJson<DateTime>(modifiedAt),
      'lastOpenedAt': serializer.toJson<DateTime?>(lastOpenedAt),
      'favorite': serializer.toJson<bool>(favorite),
      'category': serializer.toJson<String?>(category),
      'tags': serializer.toJson<String>(tags),
      'sourceType': serializer.toJson<String>(sourceType),
      'folderId': serializer.toJson<String?>(folderId),
      'lastPage': serializer.toJson<int>(lastPage),
      'encrypted': serializer.toJson<bool>(encrypted),
      'contentHash': serializer.toJson<String?>(contentHash),
    };
  }

  Document copyWith({
    String? id,
    String? path,
    String? displayName,
    String? mimeType,
    int? sizeBytes,
    Value<int?> pageCount = const Value.absent(),
    DateTime? createdAt,
    DateTime? modifiedAt,
    Value<DateTime?> lastOpenedAt = const Value.absent(),
    bool? favorite,
    Value<String?> category = const Value.absent(),
    String? tags,
    String? sourceType,
    Value<String?> folderId = const Value.absent(),
    int? lastPage,
    bool? encrypted,
    Value<String?> contentHash = const Value.absent(),
  }) => Document(
    id: id ?? this.id,
    path: path ?? this.path,
    displayName: displayName ?? this.displayName,
    mimeType: mimeType ?? this.mimeType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    pageCount: pageCount.present ? pageCount.value : this.pageCount,
    createdAt: createdAt ?? this.createdAt,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    lastOpenedAt: lastOpenedAt.present ? lastOpenedAt.value : this.lastOpenedAt,
    favorite: favorite ?? this.favorite,
    category: category.present ? category.value : this.category,
    tags: tags ?? this.tags,
    sourceType: sourceType ?? this.sourceType,
    folderId: folderId.present ? folderId.value : this.folderId,
    lastPage: lastPage ?? this.lastPage,
    encrypted: encrypted ?? this.encrypted,
    contentHash: contentHash.present ? contentHash.value : this.contentHash,
  );
  Document copyWithCompanion(DocumentsCompanion data) {
    return Document(
      id: data.id.present ? data.id.value : this.id,
      path: data.path.present ? data.path.value : this.path,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      category: data.category.present ? data.category.value : this.category,
      tags: data.tags.present ? data.tags.value : this.tags,
      sourceType: data.sourceType.present
          ? data.sourceType.value
          : this.sourceType,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
      lastPage: data.lastPage.present ? data.lastPage.value : this.lastPage,
      encrypted: data.encrypted.present ? data.encrypted.value : this.encrypted,
      contentHash: data.contentHash.present
          ? data.contentHash.value
          : this.contentHash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Document(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('displayName: $displayName, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('pageCount: $pageCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('favorite: $favorite, ')
          ..write('category: $category, ')
          ..write('tags: $tags, ')
          ..write('sourceType: $sourceType, ')
          ..write('folderId: $folderId, ')
          ..write('lastPage: $lastPage, ')
          ..write('encrypted: $encrypted, ')
          ..write('contentHash: $contentHash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    path,
    displayName,
    mimeType,
    sizeBytes,
    pageCount,
    createdAt,
    modifiedAt,
    lastOpenedAt,
    favorite,
    category,
    tags,
    sourceType,
    folderId,
    lastPage,
    encrypted,
    contentHash,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Document &&
          other.id == this.id &&
          other.path == this.path &&
          other.displayName == this.displayName &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.pageCount == this.pageCount &&
          other.createdAt == this.createdAt &&
          other.modifiedAt == this.modifiedAt &&
          other.lastOpenedAt == this.lastOpenedAt &&
          other.favorite == this.favorite &&
          other.category == this.category &&
          other.tags == this.tags &&
          other.sourceType == this.sourceType &&
          other.folderId == this.folderId &&
          other.lastPage == this.lastPage &&
          other.encrypted == this.encrypted &&
          other.contentHash == this.contentHash);
}

class DocumentsCompanion extends UpdateCompanion<Document> {
  final Value<String> id;
  final Value<String> path;
  final Value<String> displayName;
  final Value<String> mimeType;
  final Value<int> sizeBytes;
  final Value<int?> pageCount;
  final Value<DateTime> createdAt;
  final Value<DateTime> modifiedAt;
  final Value<DateTime?> lastOpenedAt;
  final Value<bool> favorite;
  final Value<String?> category;
  final Value<String> tags;
  final Value<String> sourceType;
  final Value<String?> folderId;
  final Value<int> lastPage;
  final Value<bool> encrypted;
  final Value<String?> contentHash;
  final Value<int> rowid;
  const DocumentsCompanion({
    this.id = const Value.absent(),
    this.path = const Value.absent(),
    this.displayName = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.favorite = const Value.absent(),
    this.category = const Value.absent(),
    this.tags = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.folderId = const Value.absent(),
    this.lastPage = const Value.absent(),
    this.encrypted = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentsCompanion.insert({
    required String id,
    required String path,
    required String displayName,
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.pageCount = const Value.absent(),
    required DateTime createdAt,
    required DateTime modifiedAt,
    this.lastOpenedAt = const Value.absent(),
    this.favorite = const Value.absent(),
    this.category = const Value.absent(),
    this.tags = const Value.absent(),
    this.sourceType = const Value.absent(),
    this.folderId = const Value.absent(),
    this.lastPage = const Value.absent(),
    this.encrypted = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       path = Value(path),
       displayName = Value(displayName),
       createdAt = Value(createdAt),
       modifiedAt = Value(modifiedAt);
  static Insertable<Document> custom({
    Expression<String>? id,
    Expression<String>? path,
    Expression<String>? displayName,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<int>? pageCount,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? modifiedAt,
    Expression<DateTime>? lastOpenedAt,
    Expression<bool>? favorite,
    Expression<String>? category,
    Expression<String>? tags,
    Expression<String>? sourceType,
    Expression<String>? folderId,
    Expression<int>? lastPage,
    Expression<bool>? encrypted,
    Expression<String>? contentHash,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (path != null) 'path': path,
      if (displayName != null) 'display_name': displayName,
      if (mimeType != null) 'mime_type': mimeType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (pageCount != null) 'page_count': pageCount,
      if (createdAt != null) 'created_at': createdAt,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (favorite != null) 'favorite': favorite,
      if (category != null) 'category': category,
      if (tags != null) 'tags': tags,
      if (sourceType != null) 'source_type': sourceType,
      if (folderId != null) 'folder_id': folderId,
      if (lastPage != null) 'last_page': lastPage,
      if (encrypted != null) 'encrypted': encrypted,
      if (contentHash != null) 'content_hash': contentHash,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentsCompanion copyWith({
    Value<String>? id,
    Value<String>? path,
    Value<String>? displayName,
    Value<String>? mimeType,
    Value<int>? sizeBytes,
    Value<int?>? pageCount,
    Value<DateTime>? createdAt,
    Value<DateTime>? modifiedAt,
    Value<DateTime?>? lastOpenedAt,
    Value<bool>? favorite,
    Value<String?>? category,
    Value<String>? tags,
    Value<String>? sourceType,
    Value<String?>? folderId,
    Value<int>? lastPage,
    Value<bool>? encrypted,
    Value<String?>? contentHash,
    Value<int>? rowid,
  }) {
    return DocumentsCompanion(
      id: id ?? this.id,
      path: path ?? this.path,
      displayName: displayName ?? this.displayName,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      pageCount: pageCount ?? this.pageCount,
      createdAt: createdAt ?? this.createdAt,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      favorite: favorite ?? this.favorite,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      sourceType: sourceType ?? this.sourceType,
      folderId: folderId ?? this.folderId,
      lastPage: lastPage ?? this.lastPage,
      encrypted: encrypted ?? this.encrypted,
      contentHash: contentHash ?? this.contentHash,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    if (sourceType.present) {
      map['source_type'] = Variable<String>(sourceType.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (lastPage.present) {
      map['last_page'] = Variable<int>(lastPage.value);
    }
    if (encrypted.present) {
      map['encrypted'] = Variable<bool>(encrypted.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DocumentsCompanion(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('displayName: $displayName, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('pageCount: $pageCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('favorite: $favorite, ')
          ..write('category: $category, ')
          ..write('tags: $tags, ')
          ..write('sourceType: $sourceType, ')
          ..write('folderId: $folderId, ')
          ..write('lastPage: $lastPage, ')
          ..write('encrypted: $encrypted, ')
          ..write('contentHash: $contentHash, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FoldersTable extends Folders with TableInfo<$FoldersTable, Folder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoldersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'folders';
  @override
  VerificationContext validateIntegrity(
    Insertable<Folder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Folder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Folder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $FoldersTable createAlias(String alias) {
    return $FoldersTable(attachedDatabase, alias);
  }
}

class Folder extends DataClass implements Insertable<Folder> {
  final String id;
  final String name;
  final DateTime createdAt;
  const Folder({required this.id, required this.name, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  FoldersCompanion toCompanion(bool nullToAbsent) {
    return FoldersCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
    );
  }

  factory Folder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Folder(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Folder copyWith({String? id, String? name, DateTime? createdAt}) => Folder(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
  );
  Folder copyWithCompanion(FoldersCompanion data) {
    return Folder(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Folder(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Folder &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt);
}

class FoldersCompanion extends UpdateCompanion<Folder> {
  final Value<String> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const FoldersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoldersCompanion.insert({
    required String id,
    required String name,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<Folder> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoldersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return FoldersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoldersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES documents (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    page,
    label,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;
  final String documentId;
  final int page;
  final String label;
  final DateTime createdAt;
  const Bookmark({
    required this.id,
    required this.documentId,
    required this.page,
    required this.label,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['document_id'] = Variable<String>(documentId);
    map['page'] = Variable<int>(page);
    map['label'] = Variable<String>(label);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      documentId: Value(documentId),
      page: Value(page),
      label: Value(label),
      createdAt: Value(createdAt),
    );
  }

  factory Bookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      documentId: serializer.fromJson<String>(json['documentId']),
      page: serializer.fromJson<int>(json['page']),
      label: serializer.fromJson<String>(json['label']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'documentId': serializer.toJson<String>(documentId),
      'page': serializer.toJson<int>(page),
      'label': serializer.toJson<String>(label),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Bookmark copyWith({
    int? id,
    String? documentId,
    int? page,
    String? label,
    DateTime? createdAt,
  }) => Bookmark(
    id: id ?? this.id,
    documentId: documentId ?? this.documentId,
    page: page ?? this.page,
    label: label ?? this.label,
    createdAt: createdAt ?? this.createdAt,
  );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      page: data.page.present ? data.page.value : this.page,
      label: data.label.present ? data.label.value : this.label,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('page: $page, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, documentId, page, label, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.page == this.page &&
          other.label == this.label &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<String> documentId;
  final Value<int> page;
  final Value<String> label;
  final Value<DateTime> createdAt;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.page = const Value.absent(),
    this.label = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required String documentId,
    required int page,
    this.label = const Value.absent(),
    required DateTime createdAt,
  }) : documentId = Value(documentId),
       page = Value(page),
       createdAt = Value(createdAt);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<String>? documentId,
    Expression<int>? page,
    Expression<String>? label,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (page != null) 'page': page,
      if (label != null) 'label': label,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<String>? documentId,
    Value<int>? page,
    Value<String>? label,
    Value<DateTime>? createdAt,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      page: page ?? this.page,
      label: label ?? this.label,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('page: $page, ')
          ..write('label: $label, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SavedSignaturesTable extends SavedSignatures
    with TableInfo<$SavedSignaturesTable, SavedSignature> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedSignaturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, path, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_signatures';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedSignature> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedSignature map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedSignature(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SavedSignaturesTable createAlias(String alias) {
    return $SavedSignaturesTable(attachedDatabase, alias);
  }
}

class SavedSignature extends DataClass implements Insertable<SavedSignature> {
  final String id;
  final String kind;
  final String path;
  final DateTime createdAt;
  const SavedSignature({
    required this.id,
    required this.kind,
    required this.path,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['path'] = Variable<String>(path);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SavedSignaturesCompanion toCompanion(bool nullToAbsent) {
    return SavedSignaturesCompanion(
      id: Value(id),
      kind: Value(kind),
      path: Value(path),
      createdAt: Value(createdAt),
    );
  }

  factory SavedSignature.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedSignature(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      path: serializer.fromJson<String>(json['path']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'path': serializer.toJson<String>(path),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SavedSignature copyWith({
    String? id,
    String? kind,
    String? path,
    DateTime? createdAt,
  }) => SavedSignature(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    path: path ?? this.path,
    createdAt: createdAt ?? this.createdAt,
  );
  SavedSignature copyWithCompanion(SavedSignaturesCompanion data) {
    return SavedSignature(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      path: data.path.present ? data.path.value : this.path,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedSignature(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('path: $path, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, path, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedSignature &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.path == this.path &&
          other.createdAt == this.createdAt);
}

class SavedSignaturesCompanion extends UpdateCompanion<SavedSignature> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String> path;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SavedSignaturesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.path = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedSignaturesCompanion.insert({
    required String id,
    required String kind,
    required String path,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       path = Value(path),
       createdAt = Value(createdAt);
  static Insertable<SavedSignature> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? path,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (path != null) 'path': path,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedSignaturesCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String>? path,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SavedSignaturesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      path: path ?? this.path,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedSignaturesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('path: $path, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ToolHistoryTable extends ToolHistory
    with TableInfo<$ToolHistoryTable, ToolHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ToolHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _toolIdMeta = const VerificationMeta('toolId');
  @override
  late final GeneratedColumn<String> toolId = GeneratedColumn<String>(
    'tool_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedAtMeta = const VerificationMeta('usedAt');
  @override
  late final GeneratedColumn<DateTime> usedAt = GeneratedColumn<DateTime>(
    'used_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, toolId, usedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tool_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<ToolHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tool_id')) {
      context.handle(
        _toolIdMeta,
        toolId.isAcceptableOrUnknown(data['tool_id']!, _toolIdMeta),
      );
    } else if (isInserting) {
      context.missing(_toolIdMeta);
    }
    if (data.containsKey('used_at')) {
      context.handle(
        _usedAtMeta,
        usedAt.isAcceptableOrUnknown(data['used_at']!, _usedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_usedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ToolHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ToolHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      toolId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tool_id'],
      )!,
      usedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}used_at'],
      )!,
    );
  }

  @override
  $ToolHistoryTable createAlias(String alias) {
    return $ToolHistoryTable(attachedDatabase, alias);
  }
}

class ToolHistoryData extends DataClass implements Insertable<ToolHistoryData> {
  final int id;
  final String toolId;
  final DateTime usedAt;
  const ToolHistoryData({
    required this.id,
    required this.toolId,
    required this.usedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tool_id'] = Variable<String>(toolId);
    map['used_at'] = Variable<DateTime>(usedAt);
    return map;
  }

  ToolHistoryCompanion toCompanion(bool nullToAbsent) {
    return ToolHistoryCompanion(
      id: Value(id),
      toolId: Value(toolId),
      usedAt: Value(usedAt),
    );
  }

  factory ToolHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ToolHistoryData(
      id: serializer.fromJson<int>(json['id']),
      toolId: serializer.fromJson<String>(json['toolId']),
      usedAt: serializer.fromJson<DateTime>(json['usedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'toolId': serializer.toJson<String>(toolId),
      'usedAt': serializer.toJson<DateTime>(usedAt),
    };
  }

  ToolHistoryData copyWith({int? id, String? toolId, DateTime? usedAt}) =>
      ToolHistoryData(
        id: id ?? this.id,
        toolId: toolId ?? this.toolId,
        usedAt: usedAt ?? this.usedAt,
      );
  ToolHistoryData copyWithCompanion(ToolHistoryCompanion data) {
    return ToolHistoryData(
      id: data.id.present ? data.id.value : this.id,
      toolId: data.toolId.present ? data.toolId.value : this.toolId,
      usedAt: data.usedAt.present ? data.usedAt.value : this.usedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ToolHistoryData(')
          ..write('id: $id, ')
          ..write('toolId: $toolId, ')
          ..write('usedAt: $usedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, toolId, usedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ToolHistoryData &&
          other.id == this.id &&
          other.toolId == this.toolId &&
          other.usedAt == this.usedAt);
}

class ToolHistoryCompanion extends UpdateCompanion<ToolHistoryData> {
  final Value<int> id;
  final Value<String> toolId;
  final Value<DateTime> usedAt;
  const ToolHistoryCompanion({
    this.id = const Value.absent(),
    this.toolId = const Value.absent(),
    this.usedAt = const Value.absent(),
  });
  ToolHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String toolId,
    required DateTime usedAt,
  }) : toolId = Value(toolId),
       usedAt = Value(usedAt);
  static Insertable<ToolHistoryData> custom({
    Expression<int>? id,
    Expression<String>? toolId,
    Expression<DateTime>? usedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (toolId != null) 'tool_id': toolId,
      if (usedAt != null) 'used_at': usedAt,
    });
  }

  ToolHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? toolId,
    Value<DateTime>? usedAt,
  }) {
    return ToolHistoryCompanion(
      id: id ?? this.id,
      toolId: toolId ?? this.toolId,
      usedAt: usedAt ?? this.usedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (toolId.present) {
      map['tool_id'] = Variable<String>(toolId.value);
    }
    if (usedAt.present) {
      map['used_at'] = Variable<DateTime>(usedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ToolHistoryCompanion(')
          ..write('id: $id, ')
          ..write('toolId: $toolId, ')
          ..write('usedAt: $usedAt')
          ..write(')'))
        .toString();
  }
}

class $CreditStateTable extends CreditState
    with TableInfo<$CreditStateTable, CreditStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creditsMeta = const VerificationMeta(
    'credits',
  );
  @override
  late final GeneratedColumn<int> credits = GeneratedColumn<int>(
    'credits',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lifetimeExportsMeta = const VerificationMeta(
    'lifetimeExports',
  );
  @override
  late final GeneratedColumn<int> lifetimeExports = GeneratedColumn<int>(
    'lifetime_exports',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hasSeenInitialInterstitialMeta =
      const VerificationMeta('hasSeenInitialInterstitial');
  @override
  late final GeneratedColumn<bool> hasSeenInitialInterstitial =
      GeneratedColumn<bool>(
        'has_seen_initial_interstitial',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("has_seen_initial_interstitial" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _exportsSinceInterstitialMeta =
      const VerificationMeta('exportsSinceInterstitial');
  @override
  late final GeneratedColumn<int> exportsSinceInterstitial =
      GeneratedColumn<int>(
        'exports_since_interstitial',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _lastInterstitialAtMeta =
      const VerificationMeta('lastInterstitialAt');
  @override
  late final GeneratedColumn<DateTime> lastInterstitialAt =
      GeneratedColumn<DateTime>(
        'last_interstitial_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    credits,
    lifetimeExports,
    hasSeenInitialInterstitial,
    exportsSinceInterstitial,
    lastInterstitialAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credit_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<CreditStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('credits')) {
      context.handle(
        _creditsMeta,
        credits.isAcceptableOrUnknown(data['credits']!, _creditsMeta),
      );
    } else if (isInserting) {
      context.missing(_creditsMeta);
    }
    if (data.containsKey('lifetime_exports')) {
      context.handle(
        _lifetimeExportsMeta,
        lifetimeExports.isAcceptableOrUnknown(
          data['lifetime_exports']!,
          _lifetimeExportsMeta,
        ),
      );
    }
    if (data.containsKey('has_seen_initial_interstitial')) {
      context.handle(
        _hasSeenInitialInterstitialMeta,
        hasSeenInitialInterstitial.isAcceptableOrUnknown(
          data['has_seen_initial_interstitial']!,
          _hasSeenInitialInterstitialMeta,
        ),
      );
    }
    if (data.containsKey('exports_since_interstitial')) {
      context.handle(
        _exportsSinceInterstitialMeta,
        exportsSinceInterstitial.isAcceptableOrUnknown(
          data['exports_since_interstitial']!,
          _exportsSinceInterstitialMeta,
        ),
      );
    }
    if (data.containsKey('last_interstitial_at')) {
      context.handle(
        _lastInterstitialAtMeta,
        lastInterstitialAt.isAcceptableOrUnknown(
          data['last_interstitial_at']!,
          _lastInterstitialAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CreditStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CreditStateData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      credits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credits'],
      )!,
      lifetimeExports: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lifetime_exports'],
      )!,
      hasSeenInitialInterstitial: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}has_seen_initial_interstitial'],
      )!,
      exportsSinceInterstitial: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exports_since_interstitial'],
      )!,
      lastInterstitialAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_interstitial_at'],
      ),
    );
  }

  @override
  $CreditStateTable createAlias(String alias) {
    return $CreditStateTable(attachedDatabase, alias);
  }
}

class CreditStateData extends DataClass implements Insertable<CreditStateData> {
  final int id;
  final int credits;
  final int lifetimeExports;
  final bool hasSeenInitialInterstitial;
  final int exportsSinceInterstitial;
  final DateTime? lastInterstitialAt;
  const CreditStateData({
    required this.id,
    required this.credits,
    required this.lifetimeExports,
    required this.hasSeenInitialInterstitial,
    required this.exportsSinceInterstitial,
    this.lastInterstitialAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['credits'] = Variable<int>(credits);
    map['lifetime_exports'] = Variable<int>(lifetimeExports);
    map['has_seen_initial_interstitial'] = Variable<bool>(
      hasSeenInitialInterstitial,
    );
    map['exports_since_interstitial'] = Variable<int>(exportsSinceInterstitial);
    if (!nullToAbsent || lastInterstitialAt != null) {
      map['last_interstitial_at'] = Variable<DateTime>(lastInterstitialAt);
    }
    return map;
  }

  CreditStateCompanion toCompanion(bool nullToAbsent) {
    return CreditStateCompanion(
      id: Value(id),
      credits: Value(credits),
      lifetimeExports: Value(lifetimeExports),
      hasSeenInitialInterstitial: Value(hasSeenInitialInterstitial),
      exportsSinceInterstitial: Value(exportsSinceInterstitial),
      lastInterstitialAt: lastInterstitialAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastInterstitialAt),
    );
  }

  factory CreditStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditStateData(
      id: serializer.fromJson<int>(json['id']),
      credits: serializer.fromJson<int>(json['credits']),
      lifetimeExports: serializer.fromJson<int>(json['lifetimeExports']),
      hasSeenInitialInterstitial: serializer.fromJson<bool>(
        json['hasSeenInitialInterstitial'],
      ),
      exportsSinceInterstitial: serializer.fromJson<int>(
        json['exportsSinceInterstitial'],
      ),
      lastInterstitialAt: serializer.fromJson<DateTime?>(
        json['lastInterstitialAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'credits': serializer.toJson<int>(credits),
      'lifetimeExports': serializer.toJson<int>(lifetimeExports),
      'hasSeenInitialInterstitial': serializer.toJson<bool>(
        hasSeenInitialInterstitial,
      ),
      'exportsSinceInterstitial': serializer.toJson<int>(
        exportsSinceInterstitial,
      ),
      'lastInterstitialAt': serializer.toJson<DateTime?>(lastInterstitialAt),
    };
  }

  CreditStateData copyWith({
    int? id,
    int? credits,
    int? lifetimeExports,
    bool? hasSeenInitialInterstitial,
    int? exportsSinceInterstitial,
    Value<DateTime?> lastInterstitialAt = const Value.absent(),
  }) => CreditStateData(
    id: id ?? this.id,
    credits: credits ?? this.credits,
    lifetimeExports: lifetimeExports ?? this.lifetimeExports,
    hasSeenInitialInterstitial:
        hasSeenInitialInterstitial ?? this.hasSeenInitialInterstitial,
    exportsSinceInterstitial:
        exportsSinceInterstitial ?? this.exportsSinceInterstitial,
    lastInterstitialAt: lastInterstitialAt.present
        ? lastInterstitialAt.value
        : this.lastInterstitialAt,
  );
  CreditStateData copyWithCompanion(CreditStateCompanion data) {
    return CreditStateData(
      id: data.id.present ? data.id.value : this.id,
      credits: data.credits.present ? data.credits.value : this.credits,
      lifetimeExports: data.lifetimeExports.present
          ? data.lifetimeExports.value
          : this.lifetimeExports,
      hasSeenInitialInterstitial: data.hasSeenInitialInterstitial.present
          ? data.hasSeenInitialInterstitial.value
          : this.hasSeenInitialInterstitial,
      exportsSinceInterstitial: data.exportsSinceInterstitial.present
          ? data.exportsSinceInterstitial.value
          : this.exportsSinceInterstitial,
      lastInterstitialAt: data.lastInterstitialAt.present
          ? data.lastInterstitialAt.value
          : this.lastInterstitialAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditStateData(')
          ..write('id: $id, ')
          ..write('credits: $credits, ')
          ..write('lifetimeExports: $lifetimeExports, ')
          ..write('hasSeenInitialInterstitial: $hasSeenInitialInterstitial, ')
          ..write('exportsSinceInterstitial: $exportsSinceInterstitial, ')
          ..write('lastInterstitialAt: $lastInterstitialAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    credits,
    lifetimeExports,
    hasSeenInitialInterstitial,
    exportsSinceInterstitial,
    lastInterstitialAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditStateData &&
          other.id == this.id &&
          other.credits == this.credits &&
          other.lifetimeExports == this.lifetimeExports &&
          other.hasSeenInitialInterstitial == this.hasSeenInitialInterstitial &&
          other.exportsSinceInterstitial == this.exportsSinceInterstitial &&
          other.lastInterstitialAt == this.lastInterstitialAt);
}

class CreditStateCompanion extends UpdateCompanion<CreditStateData> {
  final Value<int> id;
  final Value<int> credits;
  final Value<int> lifetimeExports;
  final Value<bool> hasSeenInitialInterstitial;
  final Value<int> exportsSinceInterstitial;
  final Value<DateTime?> lastInterstitialAt;
  const CreditStateCompanion({
    this.id = const Value.absent(),
    this.credits = const Value.absent(),
    this.lifetimeExports = const Value.absent(),
    this.hasSeenInitialInterstitial = const Value.absent(),
    this.exportsSinceInterstitial = const Value.absent(),
    this.lastInterstitialAt = const Value.absent(),
  });
  CreditStateCompanion.insert({
    this.id = const Value.absent(),
    required int credits,
    this.lifetimeExports = const Value.absent(),
    this.hasSeenInitialInterstitial = const Value.absent(),
    this.exportsSinceInterstitial = const Value.absent(),
    this.lastInterstitialAt = const Value.absent(),
  }) : credits = Value(credits);
  static Insertable<CreditStateData> custom({
    Expression<int>? id,
    Expression<int>? credits,
    Expression<int>? lifetimeExports,
    Expression<bool>? hasSeenInitialInterstitial,
    Expression<int>? exportsSinceInterstitial,
    Expression<DateTime>? lastInterstitialAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (credits != null) 'credits': credits,
      if (lifetimeExports != null) 'lifetime_exports': lifetimeExports,
      if (hasSeenInitialInterstitial != null)
        'has_seen_initial_interstitial': hasSeenInitialInterstitial,
      if (exportsSinceInterstitial != null)
        'exports_since_interstitial': exportsSinceInterstitial,
      if (lastInterstitialAt != null)
        'last_interstitial_at': lastInterstitialAt,
    });
  }

  CreditStateCompanion copyWith({
    Value<int>? id,
    Value<int>? credits,
    Value<int>? lifetimeExports,
    Value<bool>? hasSeenInitialInterstitial,
    Value<int>? exportsSinceInterstitial,
    Value<DateTime?>? lastInterstitialAt,
  }) {
    return CreditStateCompanion(
      id: id ?? this.id,
      credits: credits ?? this.credits,
      lifetimeExports: lifetimeExports ?? this.lifetimeExports,
      hasSeenInitialInterstitial:
          hasSeenInitialInterstitial ?? this.hasSeenInitialInterstitial,
      exportsSinceInterstitial:
          exportsSinceInterstitial ?? this.exportsSinceInterstitial,
      lastInterstitialAt: lastInterstitialAt ?? this.lastInterstitialAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (credits.present) {
      map['credits'] = Variable<int>(credits.value);
    }
    if (lifetimeExports.present) {
      map['lifetime_exports'] = Variable<int>(lifetimeExports.value);
    }
    if (hasSeenInitialInterstitial.present) {
      map['has_seen_initial_interstitial'] = Variable<bool>(
        hasSeenInitialInterstitial.value,
      );
    }
    if (exportsSinceInterstitial.present) {
      map['exports_since_interstitial'] = Variable<int>(
        exportsSinceInterstitial.value,
      );
    }
    if (lastInterstitialAt.present) {
      map['last_interstitial_at'] = Variable<DateTime>(
        lastInterstitialAt.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditStateCompanion(')
          ..write('id: $id, ')
          ..write('credits: $credits, ')
          ..write('lifetimeExports: $lifetimeExports, ')
          ..write('hasSeenInitialInterstitial: $hasSeenInitialInterstitial, ')
          ..write('exportsSinceInterstitial: $exportsSinceInterstitial, ')
          ..write('lastInterstitialAt: $lastInterstitialAt')
          ..write(')'))
        .toString();
  }
}

class $RewardGrantsTable extends RewardGrants
    with TableInfo<$RewardGrantsTable, RewardGrant> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RewardGrantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grantedAtMeta = const VerificationMeta(
    'grantedAt',
  );
  @override
  late final GeneratedColumn<DateTime> grantedAt = GeneratedColumn<DateTime>(
    'granted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [token, amount, grantedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reward_grants';
  @override
  VerificationContext validateIntegrity(
    Insertable<RewardGrant> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('granted_at')) {
      context.handle(
        _grantedAtMeta,
        grantedAt.isAcceptableOrUnknown(data['granted_at']!, _grantedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_grantedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {token};
  @override
  RewardGrant map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RewardGrant(
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      grantedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}granted_at'],
      )!,
    );
  }

  @override
  $RewardGrantsTable createAlias(String alias) {
    return $RewardGrantsTable(attachedDatabase, alias);
  }
}

class RewardGrant extends DataClass implements Insertable<RewardGrant> {
  final String token;
  final int amount;
  final DateTime grantedAt;
  const RewardGrant({
    required this.token,
    required this.amount,
    required this.grantedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['token'] = Variable<String>(token);
    map['amount'] = Variable<int>(amount);
    map['granted_at'] = Variable<DateTime>(grantedAt);
    return map;
  }

  RewardGrantsCompanion toCompanion(bool nullToAbsent) {
    return RewardGrantsCompanion(
      token: Value(token),
      amount: Value(amount),
      grantedAt: Value(grantedAt),
    );
  }

  factory RewardGrant.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RewardGrant(
      token: serializer.fromJson<String>(json['token']),
      amount: serializer.fromJson<int>(json['amount']),
      grantedAt: serializer.fromJson<DateTime>(json['grantedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'token': serializer.toJson<String>(token),
      'amount': serializer.toJson<int>(amount),
      'grantedAt': serializer.toJson<DateTime>(grantedAt),
    };
  }

  RewardGrant copyWith({String? token, int? amount, DateTime? grantedAt}) =>
      RewardGrant(
        token: token ?? this.token,
        amount: amount ?? this.amount,
        grantedAt: grantedAt ?? this.grantedAt,
      );
  RewardGrant copyWithCompanion(RewardGrantsCompanion data) {
    return RewardGrant(
      token: data.token.present ? data.token.value : this.token,
      amount: data.amount.present ? data.amount.value : this.amount,
      grantedAt: data.grantedAt.present ? data.grantedAt.value : this.grantedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RewardGrant(')
          ..write('token: $token, ')
          ..write('amount: $amount, ')
          ..write('grantedAt: $grantedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(token, amount, grantedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RewardGrant &&
          other.token == this.token &&
          other.amount == this.amount &&
          other.grantedAt == this.grantedAt);
}

class RewardGrantsCompanion extends UpdateCompanion<RewardGrant> {
  final Value<String> token;
  final Value<int> amount;
  final Value<DateTime> grantedAt;
  final Value<int> rowid;
  const RewardGrantsCompanion({
    this.token = const Value.absent(),
    this.amount = const Value.absent(),
    this.grantedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RewardGrantsCompanion.insert({
    required String token,
    required int amount,
    required DateTime grantedAt,
    this.rowid = const Value.absent(),
  }) : token = Value(token),
       amount = Value(amount),
       grantedAt = Value(grantedAt);
  static Insertable<RewardGrant> custom({
    Expression<String>? token,
    Expression<int>? amount,
    Expression<DateTime>? grantedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (token != null) 'token': token,
      if (amount != null) 'amount': amount,
      if (grantedAt != null) 'granted_at': grantedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RewardGrantsCompanion copyWith({
    Value<String>? token,
    Value<int>? amount,
    Value<DateTime>? grantedAt,
    Value<int>? rowid,
  }) {
    return RewardGrantsCompanion(
      token: token ?? this.token,
      amount: amount ?? this.amount,
      grantedAt: grantedAt ?? this.grantedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (grantedAt.present) {
      map['granted_at'] = Variable<DateTime>(grantedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RewardGrantsCompanion(')
          ..write('token: $token, ')
          ..write('amount: $amount, ')
          ..write('grantedAt: $grantedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PremiumStateTable extends PremiumState
    with TableInfo<$PremiumStateTable, PremiumStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PremiumStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPremiumMeta = const VerificationMeta(
    'isPremium',
  );
  @override
  late final GeneratedColumn<bool> isPremium = GeneratedColumn<bool>(
    'is_premium',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_premium" IN (0, 1))',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, isPremium, productId, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'premium_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<PremiumStateData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('is_premium')) {
      context.handle(
        _isPremiumMeta,
        isPremium.isAcceptableOrUnknown(data['is_premium']!, _isPremiumMeta),
      );
    } else if (isInserting) {
      context.missing(_isPremiumMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PremiumStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PremiumStateData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      isPremium: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_premium'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PremiumStateTable createAlias(String alias) {
    return $PremiumStateTable(attachedDatabase, alias);
  }
}

class PremiumStateData extends DataClass
    implements Insertable<PremiumStateData> {
  final int id;
  final bool isPremium;
  final String? productId;
  final DateTime updatedAt;
  const PremiumStateData({
    required this.id,
    required this.isPremium,
    this.productId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['is_premium'] = Variable<bool>(isPremium);
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PremiumStateCompanion toCompanion(bool nullToAbsent) {
    return PremiumStateCompanion(
      id: Value(id),
      isPremium: Value(isPremium),
      productId: productId == null && nullToAbsent
          ? const Value.absent()
          : Value(productId),
      updatedAt: Value(updatedAt),
    );
  }

  factory PremiumStateData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PremiumStateData(
      id: serializer.fromJson<int>(json['id']),
      isPremium: serializer.fromJson<bool>(json['isPremium']),
      productId: serializer.fromJson<String?>(json['productId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'isPremium': serializer.toJson<bool>(isPremium),
      'productId': serializer.toJson<String?>(productId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PremiumStateData copyWith({
    int? id,
    bool? isPremium,
    Value<String?> productId = const Value.absent(),
    DateTime? updatedAt,
  }) => PremiumStateData(
    id: id ?? this.id,
    isPremium: isPremium ?? this.isPremium,
    productId: productId.present ? productId.value : this.productId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PremiumStateData copyWithCompanion(PremiumStateCompanion data) {
    return PremiumStateData(
      id: data.id.present ? data.id.value : this.id,
      isPremium: data.isPremium.present ? data.isPremium.value : this.isPremium,
      productId: data.productId.present ? data.productId.value : this.productId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PremiumStateData(')
          ..write('id: $id, ')
          ..write('isPremium: $isPremium, ')
          ..write('productId: $productId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, isPremium, productId, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PremiumStateData &&
          other.id == this.id &&
          other.isPremium == this.isPremium &&
          other.productId == this.productId &&
          other.updatedAt == this.updatedAt);
}

class PremiumStateCompanion extends UpdateCompanion<PremiumStateData> {
  final Value<int> id;
  final Value<bool> isPremium;
  final Value<String?> productId;
  final Value<DateTime> updatedAt;
  const PremiumStateCompanion({
    this.id = const Value.absent(),
    this.isPremium = const Value.absent(),
    this.productId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PremiumStateCompanion.insert({
    this.id = const Value.absent(),
    required bool isPremium,
    this.productId = const Value.absent(),
    required DateTime updatedAt,
  }) : isPremium = Value(isPremium),
       updatedAt = Value(updatedAt);
  static Insertable<PremiumStateData> custom({
    Expression<int>? id,
    Expression<bool>? isPremium,
    Expression<String>? productId,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (isPremium != null) 'is_premium': isPremium,
      if (productId != null) 'product_id': productId,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PremiumStateCompanion copyWith({
    Value<int>? id,
    Value<bool>? isPremium,
    Value<String?>? productId,
    Value<DateTime>? updatedAt,
  }) {
    return PremiumStateCompanion(
      id: id ?? this.id,
      isPremium: isPremium ?? this.isPremium,
      productId: productId ?? this.productId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (isPremium.present) {
      map['is_premium'] = Variable<bool>(isPremium.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PremiumStateCompanion(')
          ..write('id: $id, ')
          ..write('isPremium: $isPremium, ')
          ..write('productId: $productId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $AiHistoryTable extends AiHistory
    with TableInfo<$AiHistoryTable, AiHistoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _featureMeta = const VerificationMeta(
    'feature',
  );
  @override
  late final GeneratedColumn<String> feature = GeneratedColumn<String>(
    'feature',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, documentId, feature, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiHistoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    }
    if (data.containsKey('feature')) {
      context.handle(
        _featureMeta,
        feature.isAcceptableOrUnknown(data['feature']!, _featureMeta),
      );
    } else if (isInserting) {
      context.missing(_featureMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiHistoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiHistoryData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      ),
      feature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feature'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AiHistoryTable createAlias(String alias) {
    return $AiHistoryTable(attachedDatabase, alias);
  }
}

class AiHistoryData extends DataClass implements Insertable<AiHistoryData> {
  final int id;
  final String? documentId;
  final String feature;
  final DateTime createdAt;
  const AiHistoryData({
    required this.id,
    this.documentId,
    required this.feature,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || documentId != null) {
      map['document_id'] = Variable<String>(documentId);
    }
    map['feature'] = Variable<String>(feature);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AiHistoryCompanion toCompanion(bool nullToAbsent) {
    return AiHistoryCompanion(
      id: Value(id),
      documentId: documentId == null && nullToAbsent
          ? const Value.absent()
          : Value(documentId),
      feature: Value(feature),
      createdAt: Value(createdAt),
    );
  }

  factory AiHistoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiHistoryData(
      id: serializer.fromJson<int>(json['id']),
      documentId: serializer.fromJson<String?>(json['documentId']),
      feature: serializer.fromJson<String>(json['feature']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'documentId': serializer.toJson<String?>(documentId),
      'feature': serializer.toJson<String>(feature),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  AiHistoryData copyWith({
    int? id,
    Value<String?> documentId = const Value.absent(),
    String? feature,
    DateTime? createdAt,
  }) => AiHistoryData(
    id: id ?? this.id,
    documentId: documentId.present ? documentId.value : this.documentId,
    feature: feature ?? this.feature,
    createdAt: createdAt ?? this.createdAt,
  );
  AiHistoryData copyWithCompanion(AiHistoryCompanion data) {
    return AiHistoryData(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      feature: data.feature.present ? data.feature.value : this.feature,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiHistoryData(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('feature: $feature, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, documentId, feature, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiHistoryData &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.feature == this.feature &&
          other.createdAt == this.createdAt);
}

class AiHistoryCompanion extends UpdateCompanion<AiHistoryData> {
  final Value<int> id;
  final Value<String?> documentId;
  final Value<String> feature;
  final Value<DateTime> createdAt;
  const AiHistoryCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.feature = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AiHistoryCompanion.insert({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    required String feature,
    required DateTime createdAt,
  }) : feature = Value(feature),
       createdAt = Value(createdAt);
  static Insertable<AiHistoryData> custom({
    Expression<int>? id,
    Expression<String>? documentId,
    Expression<String>? feature,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (feature != null) 'feature': feature,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AiHistoryCompanion copyWith({
    Value<int>? id,
    Value<String?>? documentId,
    Value<String>? feature,
    Value<DateTime>? createdAt,
  }) {
    return AiHistoryCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      feature: feature ?? this.feature,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (feature.present) {
      map['feature'] = Variable<String>(feature.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiHistoryCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('feature: $feature, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$PaperlyDatabase extends GeneratedDatabase {
  _$PaperlyDatabase(QueryExecutor e) : super(e);
  $PaperlyDatabaseManager get managers => $PaperlyDatabaseManager(this);
  late final $DocumentsTable documents = $DocumentsTable(this);
  late final $FoldersTable folders = $FoldersTable(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $SavedSignaturesTable savedSignatures = $SavedSignaturesTable(
    this,
  );
  late final $SettingsTable settings = $SettingsTable(this);
  late final $ToolHistoryTable toolHistory = $ToolHistoryTable(this);
  late final $CreditStateTable creditState = $CreditStateTable(this);
  late final $RewardGrantsTable rewardGrants = $RewardGrantsTable(this);
  late final $PremiumStateTable premiumState = $PremiumStateTable(this);
  late final $AiHistoryTable aiHistory = $AiHistoryTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    documents,
    folders,
    bookmarks,
    savedSignatures,
    settings,
    toolHistory,
    creditState,
    rewardGrants,
    premiumState,
    aiHistory,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'documents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bookmarks', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$DocumentsTableCreateCompanionBuilder = DocumentsCompanion Function({
  required String id,
  required String path,
  required String displayName,
  Value<String> mimeType,
  Value<int> sizeBytes,
  Value<int?> pageCount,
  required DateTime createdAt,
  required DateTime modifiedAt,
  Value<DateTime?> lastOpenedAt,
  Value<bool> favorite,
  Value<String?> category,
  Value<String> tags,
  Value<String> sourceType,
  Value<String?> folderId,
  Value<int> lastPage,
  Value<bool> encrypted,
  Value<String?> contentHash,
  Value<int> rowid,
});
typedef $$DocumentsTableUpdateCompanionBuilder = DocumentsCompanion Function({
  Value<String> id,
  Value<String> path,
  Value<String> displayName,
  Value<String> mimeType,
  Value<int> sizeBytes,
  Value<int?> pageCount,
  Value<DateTime> createdAt,
  Value<DateTime> modifiedAt,
  Value<DateTime?> lastOpenedAt,
  Value<bool> favorite,
  Value<String?> category,
  Value<String> tags,
  Value<String> sourceType,
  Value<String?> folderId,
  Value<int> lastPage,
  Value<bool> encrypted,
  Value<String?> contentHash,
  Value<int> rowid,
});

final class $$DocumentsTableReferences
    extends BaseReferences<_$PaperlyDatabase, $DocumentsTable, Document> {
  $$DocumentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BookmarksTable, List<Bookmark>>
  _bookmarksRefsTable(_$PaperlyDatabase db) => MultiTypedResultKey.fromTable(
    db.bookmarks,
    aliasName: 'documents__id__bookmarks__document_id',
  );

  $$BookmarksTableProcessedTableManager get bookmarksRefs {
    final manager = $$BookmarksTableTableManager(
      $_db,
      $_db.bookmarks,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_bookmarksRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DocumentsTableFilterComposer
    extends Composer<_$PaperlyDatabase, $DocumentsTable> {
  $$DocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPage => $composableBuilder(
    column: $table.lastPage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get encrypted => $composableBuilder(
    column: $table.encrypted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> bookmarksRefs(
    Expression<bool> Function($$BookmarksTableFilterComposer f) f,
  ) {
    final $$BookmarksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableFilterComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentsTableOrderingComposer
    extends Composer<_$PaperlyDatabase, $DocumentsTable> {
  $$DocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folderId => $composableBuilder(
    column: $table.folderId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPage => $composableBuilder(
    column: $table.lastPage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get encrypted => $composableBuilder(
    column: $table.encrypted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DocumentsTableAnnotationComposer
    extends Composer<_$PaperlyDatabase, $DocumentsTable> {
  $$DocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumn<String> get sourceType => $composableBuilder(
    column: $table.sourceType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get folderId =>
      $composableBuilder(column: $table.folderId, builder: (column) => column);

  GeneratedColumn<int> get lastPage =>
      $composableBuilder(column: $table.lastPage, builder: (column) => column);

  GeneratedColumn<bool> get encrypted =>
      $composableBuilder(column: $table.encrypted, builder: (column) => column);

  GeneratedColumn<String> get contentHash => $composableBuilder(
    column: $table.contentHash,
    builder: (column) => column,
  );

  Expression<T> bookmarksRefs<T extends Object>(
    Expression<T> Function($$BookmarksTableAnnotationComposer a) f,
  ) {
    final $$BookmarksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bookmarks,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BookmarksTableAnnotationComposer(
            $db: $db,
            $table: $db.bookmarks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentsTableTableManager
    extends
        RootTableManager<
          _$PaperlyDatabase,
          $DocumentsTable,
          Document,
          $$DocumentsTableFilterComposer,
          $$DocumentsTableOrderingComposer,
          $$DocumentsTableAnnotationComposer,
          $$DocumentsTableCreateCompanionBuilder,
          $$DocumentsTableUpdateCompanionBuilder,
          (Document, $$DocumentsTableReferences),
          Document,
          PrefetchHooks Function({bool bookmarksRefs})
        > {
  $$DocumentsTableTableManager(_$PaperlyDatabase db, $DocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> modifiedAt = const Value.absent(),
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<int> lastPage = const Value.absent(),
                Value<bool> encrypted = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentsCompanion(
                id: id,
                path: path,
                displayName: displayName,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                pageCount: pageCount,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                lastOpenedAt: lastOpenedAt,
                favorite: favorite,
                category: category,
                tags: tags,
                sourceType: sourceType,
                folderId: folderId,
                lastPage: lastPage,
                encrypted: encrypted,
                contentHash: contentHash,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String path,
                required String displayName,
                Value<String> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
                required DateTime createdAt,
                required DateTime modifiedAt,
                Value<DateTime?> lastOpenedAt = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<String?> category = const Value.absent(),
                Value<String> tags = const Value.absent(),
                Value<String> sourceType = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<int> lastPage = const Value.absent(),
                Value<bool> encrypted = const Value.absent(),
                Value<String?> contentHash = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentsCompanion.insert(
                id: id,
                path: path,
                displayName: displayName,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                pageCount: pageCount,
                createdAt: createdAt,
                modifiedAt: modifiedAt,
                lastOpenedAt: lastOpenedAt,
                favorite: favorite,
                category: category,
                tags: tags,
                sourceType: sourceType,
                folderId: folderId,
                lastPage: lastPage,
                encrypted: encrypted,
                contentHash: contentHash,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentsTable, Document>(table),
                  $$DocumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bookmarksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (bookmarksRefs) db.bookmarks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (bookmarksRefs)
                    await $_getPrefetchedData<
                      Document,
                      $DocumentsTable,
                      Bookmark
                    >(
                      currentTable: table,
                      referencedTable: $$DocumentsTableReferences
                          ._bookmarksRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DocumentsTableReferences(
                            db,
                            table,
                            p0,
                          ).bookmarksRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.documentId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$PaperlyDatabase,
      $DocumentsTable,
      Document,
      $$DocumentsTableFilterComposer,
      $$DocumentsTableOrderingComposer,
      $$DocumentsTableAnnotationComposer,
      $$DocumentsTableCreateCompanionBuilder,
      $$DocumentsTableUpdateCompanionBuilder,
      (Document, $$DocumentsTableReferences),
      Document,
      PrefetchHooks Function({bool bookmarksRefs})
    >;
typedef $$FoldersTableCreateCompanionBuilder = FoldersCompanion Function({
  required String id,
  required String name,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$FoldersTableUpdateCompanionBuilder = FoldersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

class $$FoldersTableFilterComposer
    extends Composer<_$PaperlyDatabase, $FoldersTable> {
  $$FoldersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FoldersTableOrderingComposer
    extends Composer<_$PaperlyDatabase, $FoldersTable> {
  $$FoldersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FoldersTableAnnotationComposer
    extends Composer<_$PaperlyDatabase, $FoldersTable> {
  $$FoldersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$FoldersTableTableManager
    extends
        RootTableManager<
          _$PaperlyDatabase,
          $FoldersTable,
          Folder,
          $$FoldersTableFilterComposer,
          $$FoldersTableOrderingComposer,
          $$FoldersTableAnnotationComposer,
          $$FoldersTableCreateCompanionBuilder,
          $$FoldersTableUpdateCompanionBuilder,
          (Folder, BaseReferences<_$PaperlyDatabase, $FoldersTable, Folder>),
          Folder,
          PrefetchHooks Function()
        > {
  $$FoldersTableTableManager(_$PaperlyDatabase db, $FoldersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoldersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoldersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoldersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoldersCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => FoldersCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoldersTable, Folder>(table),
                  BaseReferences<_$PaperlyDatabase, $FoldersTable, Folder>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FoldersTableProcessedTableManager =
    ProcessedTableManager<
      _$PaperlyDatabase,
      $FoldersTable,
      Folder,
      $$FoldersTableFilterComposer,
      $$FoldersTableOrderingComposer,
      $$FoldersTableAnnotationComposer,
      $$FoldersTableCreateCompanionBuilder,
      $$FoldersTableUpdateCompanionBuilder,
      (Folder, BaseReferences<_$PaperlyDatabase, $FoldersTable, Folder>),
      Folder,
      PrefetchHooks Function()
    >;
typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  required String documentId,
  required int page,
  Value<String> label,
  required DateTime createdAt,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<String> documentId,
  Value<int> page,
  Value<String> label,
  Value<DateTime> createdAt,
});

final class $$BookmarksTableReferences
    extends BaseReferences<_$PaperlyDatabase, $BookmarksTable, Bookmark> {
  $$BookmarksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DocumentsTable _documentIdTable(_$PaperlyDatabase db) =>
      db.documents.createAlias('bookmarks__document_id__documents__id');

  $$DocumentsTableProcessedTableManager get documentId {
    final $_column = $_itemColumn<String>('document_id')!;

    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BookmarksTableFilterComposer
    extends Composer<_$PaperlyDatabase, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DocumentsTableFilterComposer get documentId {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$PaperlyDatabase, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentsTableOrderingComposer get documentId {
    final $$DocumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableOrderingComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$PaperlyDatabase, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DocumentsTableAnnotationComposer get documentId {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$PaperlyDatabase,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Bookmark, $$BookmarksTableReferences),
          Bookmark,
          PrefetchHooks Function({bool documentId})
        > {
  $$BookmarksTableTableManager(_$PaperlyDatabase db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> documentId = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                documentId: documentId,
                page: page,
                label: label,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String documentId,
                required int page,
                Value<String> label = const Value.absent(),
                required DateTime createdAt,
              }) => BookmarksCompanion.insert(
                id: id,
                documentId: documentId,
                page: page,
                label: label,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, Bookmark>(table),
                  $$BookmarksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (documentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.documentId,
                        referencedTable: $$BookmarksTableReferences
                            ._documentIdTable(db),
                        referencedColumn: $$BookmarksTableReferences
                            ._documentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$PaperlyDatabase,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, $$BookmarksTableReferences),
      Bookmark,
      PrefetchHooks Function({bool documentId})
    >;
typedef $$SavedSignaturesTableCreateCompanionBuilder =
    SavedSignaturesCompanion Function({
      required String id,
      required String kind,
      required String path,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$SavedSignaturesTableUpdateCompanionBuilder =
    SavedSignaturesCompanion Function({
      Value<String> id,
      Value<String> kind,
      Value<String> path,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$SavedSignaturesTableFilterComposer
    extends Composer<_$PaperlyDatabase, $SavedSignaturesTable> {
  $$SavedSignaturesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavedSignaturesTableOrderingComposer
    extends Composer<_$PaperlyDatabase, $SavedSignaturesTable> {
  $$SavedSignaturesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavedSignaturesTableAnnotationComposer
    extends Composer<_$PaperlyDatabase, $SavedSignaturesTable> {
  $$SavedSignaturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$SavedSignaturesTableTableManager
    extends
        RootTableManager<
          _$PaperlyDatabase,
          $SavedSignaturesTable,
          SavedSignature,
          $$SavedSignaturesTableFilterComposer,
          $$SavedSignaturesTableOrderingComposer,
          $$SavedSignaturesTableAnnotationComposer,
          $$SavedSignaturesTableCreateCompanionBuilder,
          $$SavedSignaturesTableUpdateCompanionBuilder,
          (
            SavedSignature,
            BaseReferences<
              _$PaperlyDatabase,
              $SavedSignaturesTable,
              SavedSignature
            >,
          ),
          SavedSignature,
          PrefetchHooks Function()
        > {
  $$SavedSignaturesTableTableManager(
    _$PaperlyDatabase db,
    $SavedSignaturesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedSignaturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedSignaturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedSignaturesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedSignaturesCompanion(
                id: id,
                kind: kind,
                path: path,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String kind,
                required String path,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => SavedSignaturesCompanion.insert(
                id: id,
                kind: kind,
                path: path,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedSignaturesTable, SavedSignature>(table),
                  BaseReferences<
                    _$PaperlyDatabase,
                    $SavedSignaturesTable,
                    SavedSignature
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedSignaturesTableProcessedTableManager =
    ProcessedTableManager<
      _$PaperlyDatabase,
      $SavedSignaturesTable,
      SavedSignature,
      $$SavedSignaturesTableFilterComposer,
      $$SavedSignaturesTableOrderingComposer,
      $$SavedSignaturesTableAnnotationComposer,
      $$SavedSignaturesTableCreateCompanionBuilder,
      $$SavedSignaturesTableUpdateCompanionBuilder,
      (
        SavedSignature,
        BaseReferences<
          _$PaperlyDatabase,
          $SavedSignaturesTable,
          SavedSignature
        >,
      ),
      SavedSignature,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$PaperlyDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$PaperlyDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$PaperlyDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$PaperlyDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$PaperlyDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$PaperlyDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$PaperlyDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$PaperlyDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$PaperlyDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$ToolHistoryTableCreateCompanionBuilder =
    ToolHistoryCompanion Function({
      Value<int> id,
      required String toolId,
      required DateTime usedAt,
    });
typedef $$ToolHistoryTableUpdateCompanionBuilder =
    ToolHistoryCompanion Function({
      Value<int> id,
      Value<String> toolId,
      Value<DateTime> usedAt,
    });

class $$ToolHistoryTableFilterComposer
    extends Composer<_$PaperlyDatabase, $ToolHistoryTable> {
  $$ToolHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toolId => $composableBuilder(
    column: $table.toolId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ToolHistoryTableOrderingComposer
    extends Composer<_$PaperlyDatabase, $ToolHistoryTable> {
  $$ToolHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toolId => $composableBuilder(
    column: $table.toolId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get usedAt => $composableBuilder(
    column: $table.usedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ToolHistoryTableAnnotationComposer
    extends Composer<_$PaperlyDatabase, $ToolHistoryTable> {
  $$ToolHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get toolId =>
      $composableBuilder(column: $table.toolId, builder: (column) => column);

  GeneratedColumn<DateTime> get usedAt =>
      $composableBuilder(column: $table.usedAt, builder: (column) => column);
}

class $$ToolHistoryTableTableManager
    extends
        RootTableManager<
          _$PaperlyDatabase,
          $ToolHistoryTable,
          ToolHistoryData,
          $$ToolHistoryTableFilterComposer,
          $$ToolHistoryTableOrderingComposer,
          $$ToolHistoryTableAnnotationComposer,
          $$ToolHistoryTableCreateCompanionBuilder,
          $$ToolHistoryTableUpdateCompanionBuilder,
          (
            ToolHistoryData,
            BaseReferences<
              _$PaperlyDatabase,
              $ToolHistoryTable,
              ToolHistoryData
            >,
          ),
          ToolHistoryData,
          PrefetchHooks Function()
        > {
  $$ToolHistoryTableTableManager(_$PaperlyDatabase db, $ToolHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ToolHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ToolHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ToolHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> toolId = const Value.absent(),
            Value<DateTime> usedAt = const Value.absent(),
          }) => ToolHistoryCompanion(id: id, toolId: toolId, usedAt: usedAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String toolId,
                required DateTime usedAt,
              }) => ToolHistoryCompanion.insert(
                id: id,
                toolId: toolId,
                usedAt: usedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ToolHistoryTable, ToolHistoryData>(table),
                  BaseReferences<
                    _$PaperlyDatabase,
                    $ToolHistoryTable,
                    ToolHistoryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ToolHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$PaperlyDatabase,
      $ToolHistoryTable,
      ToolHistoryData,
      $$ToolHistoryTableFilterComposer,
      $$ToolHistoryTableOrderingComposer,
      $$ToolHistoryTableAnnotationComposer,
      $$ToolHistoryTableCreateCompanionBuilder,
      $$ToolHistoryTableUpdateCompanionBuilder,
      (
        ToolHistoryData,
        BaseReferences<_$PaperlyDatabase, $ToolHistoryTable, ToolHistoryData>,
      ),
      ToolHistoryData,
      PrefetchHooks Function()
    >;
typedef $$CreditStateTableCreateCompanionBuilder =
    CreditStateCompanion Function({
      Value<int> id,
      required int credits,
      Value<int> lifetimeExports,
      Value<bool> hasSeenInitialInterstitial,
      Value<int> exportsSinceInterstitial,
      Value<DateTime?> lastInterstitialAt,
    });
typedef $$CreditStateTableUpdateCompanionBuilder =
    CreditStateCompanion Function({
      Value<int> id,
      Value<int> credits,
      Value<int> lifetimeExports,
      Value<bool> hasSeenInitialInterstitial,
      Value<int> exportsSinceInterstitial,
      Value<DateTime?> lastInterstitialAt,
    });

class $$CreditStateTableFilterComposer
    extends Composer<_$PaperlyDatabase, $CreditStateTable> {
  $$CreditStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lifetimeExports => $composableBuilder(
    column: $table.lifetimeExports,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hasSeenInitialInterstitial => $composableBuilder(
    column: $table.hasSeenInitialInterstitial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exportsSinceInterstitial => $composableBuilder(
    column: $table.exportsSinceInterstitial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastInterstitialAt => $composableBuilder(
    column: $table.lastInterstitialAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CreditStateTableOrderingComposer
    extends Composer<_$PaperlyDatabase, $CreditStateTable> {
  $$CreditStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get credits => $composableBuilder(
    column: $table.credits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lifetimeExports => $composableBuilder(
    column: $table.lifetimeExports,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hasSeenInitialInterstitial => $composableBuilder(
    column: $table.hasSeenInitialInterstitial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exportsSinceInterstitial => $composableBuilder(
    column: $table.exportsSinceInterstitial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastInterstitialAt => $composableBuilder(
    column: $table.lastInterstitialAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CreditStateTableAnnotationComposer
    extends Composer<_$PaperlyDatabase, $CreditStateTable> {
  $$CreditStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get credits =>
      $composableBuilder(column: $table.credits, builder: (column) => column);

  GeneratedColumn<int> get lifetimeExports => $composableBuilder(
    column: $table.lifetimeExports,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hasSeenInitialInterstitial => $composableBuilder(
    column: $table.hasSeenInitialInterstitial,
    builder: (column) => column,
  );

  GeneratedColumn<int> get exportsSinceInterstitial => $composableBuilder(
    column: $table.exportsSinceInterstitial,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastInterstitialAt => $composableBuilder(
    column: $table.lastInterstitialAt,
    builder: (column) => column,
  );
}

class $$CreditStateTableTableManager
    extends
        RootTableManager<
          _$PaperlyDatabase,
          $CreditStateTable,
          CreditStateData,
          $$CreditStateTableFilterComposer,
          $$CreditStateTableOrderingComposer,
          $$CreditStateTableAnnotationComposer,
          $$CreditStateTableCreateCompanionBuilder,
          $$CreditStateTableUpdateCompanionBuilder,
          (
            CreditStateData,
            BaseReferences<
              _$PaperlyDatabase,
              $CreditStateTable,
              CreditStateData
            >,
          ),
          CreditStateData,
          PrefetchHooks Function()
        > {
  $$CreditStateTableTableManager(_$PaperlyDatabase db, $CreditStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> credits = const Value.absent(),
                Value<int> lifetimeExports = const Value.absent(),
                Value<bool> hasSeenInitialInterstitial = const Value.absent(),
                Value<int> exportsSinceInterstitial = const Value.absent(),
                Value<DateTime?> lastInterstitialAt = const Value.absent(),
              }) => CreditStateCompanion(
                id: id,
                credits: credits,
                lifetimeExports: lifetimeExports,
                hasSeenInitialInterstitial: hasSeenInitialInterstitial,
                exportsSinceInterstitial: exportsSinceInterstitial,
                lastInterstitialAt: lastInterstitialAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int credits,
                Value<int> lifetimeExports = const Value.absent(),
                Value<bool> hasSeenInitialInterstitial = const Value.absent(),
                Value<int> exportsSinceInterstitial = const Value.absent(),
                Value<DateTime?> lastInterstitialAt = const Value.absent(),
              }) => CreditStateCompanion.insert(
                id: id,
                credits: credits,
                lifetimeExports: lifetimeExports,
                hasSeenInitialInterstitial: hasSeenInitialInterstitial,
                exportsSinceInterstitial: exportsSinceInterstitial,
                lastInterstitialAt: lastInterstitialAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CreditStateTable, CreditStateData>(table),
                  BaseReferences<
                    _$PaperlyDatabase,
                    $CreditStateTable,
                    CreditStateData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CreditStateTableProcessedTableManager =
    ProcessedTableManager<
      _$PaperlyDatabase,
      $CreditStateTable,
      CreditStateData,
      $$CreditStateTableFilterComposer,
      $$CreditStateTableOrderingComposer,
      $$CreditStateTableAnnotationComposer,
      $$CreditStateTableCreateCompanionBuilder,
      $$CreditStateTableUpdateCompanionBuilder,
      (
        CreditStateData,
        BaseReferences<_$PaperlyDatabase, $CreditStateTable, CreditStateData>,
      ),
      CreditStateData,
      PrefetchHooks Function()
    >;
typedef $$RewardGrantsTableCreateCompanionBuilder =
    RewardGrantsCompanion Function({
      required String token,
      required int amount,
      required DateTime grantedAt,
      Value<int> rowid,
    });
typedef $$RewardGrantsTableUpdateCompanionBuilder =
    RewardGrantsCompanion Function({
      Value<String> token,
      Value<int> amount,
      Value<DateTime> grantedAt,
      Value<int> rowid,
    });

class $$RewardGrantsTableFilterComposer
    extends Composer<_$PaperlyDatabase, $RewardGrantsTable> {
  $$RewardGrantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RewardGrantsTableOrderingComposer
    extends Composer<_$PaperlyDatabase, $RewardGrantsTable> {
  $$RewardGrantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get grantedAt => $composableBuilder(
    column: $table.grantedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RewardGrantsTableAnnotationComposer
    extends Composer<_$PaperlyDatabase, $RewardGrantsTable> {
  $$RewardGrantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get grantedAt =>
      $composableBuilder(column: $table.grantedAt, builder: (column) => column);
}

class $$RewardGrantsTableTableManager
    extends
        RootTableManager<
          _$PaperlyDatabase,
          $RewardGrantsTable,
          RewardGrant,
          $$RewardGrantsTableFilterComposer,
          $$RewardGrantsTableOrderingComposer,
          $$RewardGrantsTableAnnotationComposer,
          $$RewardGrantsTableCreateCompanionBuilder,
          $$RewardGrantsTableUpdateCompanionBuilder,
          (
            RewardGrant,
            BaseReferences<_$PaperlyDatabase, $RewardGrantsTable, RewardGrant>,
          ),
          RewardGrant,
          PrefetchHooks Function()
        > {
  $$RewardGrantsTableTableManager(
    _$PaperlyDatabase db,
    $RewardGrantsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RewardGrantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RewardGrantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RewardGrantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> token = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> grantedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RewardGrantsCompanion(
                token: token,
                amount: amount,
                grantedAt: grantedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String token,
                required int amount,
                required DateTime grantedAt,
                Value<int> rowid = const Value.absent(),
              }) => RewardGrantsCompanion.insert(
                token: token,
                amount: amount,
                grantedAt: grantedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RewardGrantsTable, RewardGrant>(table),
                  BaseReferences<
                    _$PaperlyDatabase,
                    $RewardGrantsTable,
                    RewardGrant
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RewardGrantsTableProcessedTableManager =
    ProcessedTableManager<
      _$PaperlyDatabase,
      $RewardGrantsTable,
      RewardGrant,
      $$RewardGrantsTableFilterComposer,
      $$RewardGrantsTableOrderingComposer,
      $$RewardGrantsTableAnnotationComposer,
      $$RewardGrantsTableCreateCompanionBuilder,
      $$RewardGrantsTableUpdateCompanionBuilder,
      (
        RewardGrant,
        BaseReferences<_$PaperlyDatabase, $RewardGrantsTable, RewardGrant>,
      ),
      RewardGrant,
      PrefetchHooks Function()
    >;
typedef $$PremiumStateTableCreateCompanionBuilder =
    PremiumStateCompanion Function({
      Value<int> id,
      required bool isPremium,
      Value<String?> productId,
      required DateTime updatedAt,
    });
typedef $$PremiumStateTableUpdateCompanionBuilder =
    PremiumStateCompanion Function({
      Value<int> id,
      Value<bool> isPremium,
      Value<String?> productId,
      Value<DateTime> updatedAt,
    });

class $$PremiumStateTableFilterComposer
    extends Composer<_$PaperlyDatabase, $PremiumStateTable> {
  $$PremiumStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPremium => $composableBuilder(
    column: $table.isPremium,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PremiumStateTableOrderingComposer
    extends Composer<_$PaperlyDatabase, $PremiumStateTable> {
  $$PremiumStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPremium => $composableBuilder(
    column: $table.isPremium,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get productId => $composableBuilder(
    column: $table.productId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PremiumStateTableAnnotationComposer
    extends Composer<_$PaperlyDatabase, $PremiumStateTable> {
  $$PremiumStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get isPremium =>
      $composableBuilder(column: $table.isPremium, builder: (column) => column);

  GeneratedColumn<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PremiumStateTableTableManager
    extends
        RootTableManager<
          _$PaperlyDatabase,
          $PremiumStateTable,
          PremiumStateData,
          $$PremiumStateTableFilterComposer,
          $$PremiumStateTableOrderingComposer,
          $$PremiumStateTableAnnotationComposer,
          $$PremiumStateTableCreateCompanionBuilder,
          $$PremiumStateTableUpdateCompanionBuilder,
          (
            PremiumStateData,
            BaseReferences<
              _$PaperlyDatabase,
              $PremiumStateTable,
              PremiumStateData
            >,
          ),
          PremiumStateData,
          PrefetchHooks Function()
        > {
  $$PremiumStateTableTableManager(
    _$PaperlyDatabase db,
    $PremiumStateTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PremiumStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PremiumStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PremiumStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> isPremium = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PremiumStateCompanion(
                id: id,
                isPremium: isPremium,
                productId: productId,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required bool isPremium,
                Value<String?> productId = const Value.absent(),
                required DateTime updatedAt,
              }) => PremiumStateCompanion.insert(
                id: id,
                isPremium: isPremium,
                productId: productId,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PremiumStateTable, PremiumStateData>(table),
                  BaseReferences<
                    _$PaperlyDatabase,
                    $PremiumStateTable,
                    PremiumStateData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PremiumStateTableProcessedTableManager =
    ProcessedTableManager<
      _$PaperlyDatabase,
      $PremiumStateTable,
      PremiumStateData,
      $$PremiumStateTableFilterComposer,
      $$PremiumStateTableOrderingComposer,
      $$PremiumStateTableAnnotationComposer,
      $$PremiumStateTableCreateCompanionBuilder,
      $$PremiumStateTableUpdateCompanionBuilder,
      (
        PremiumStateData,
        BaseReferences<_$PaperlyDatabase, $PremiumStateTable, PremiumStateData>,
      ),
      PremiumStateData,
      PrefetchHooks Function()
    >;
typedef $$AiHistoryTableCreateCompanionBuilder = AiHistoryCompanion Function({
  Value<int> id,
  Value<String?> documentId,
  required String feature,
  required DateTime createdAt,
});
typedef $$AiHistoryTableUpdateCompanionBuilder = AiHistoryCompanion Function({
  Value<int> id,
  Value<String?> documentId,
  Value<String> feature,
  Value<DateTime> createdAt,
});

class $$AiHistoryTableFilterComposer
    extends Composer<_$PaperlyDatabase, $AiHistoryTable> {
  $$AiHistoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AiHistoryTableOrderingComposer
    extends Composer<_$PaperlyDatabase, $AiHistoryTable> {
  $$AiHistoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AiHistoryTableAnnotationComposer
    extends Composer<_$PaperlyDatabase, $AiHistoryTable> {
  $$AiHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get documentId => $composableBuilder(
    column: $table.documentId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get feature =>
      $composableBuilder(column: $table.feature, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AiHistoryTableTableManager
    extends
        RootTableManager<
          _$PaperlyDatabase,
          $AiHistoryTable,
          AiHistoryData,
          $$AiHistoryTableFilterComposer,
          $$AiHistoryTableOrderingComposer,
          $$AiHistoryTableAnnotationComposer,
          $$AiHistoryTableCreateCompanionBuilder,
          $$AiHistoryTableUpdateCompanionBuilder,
          (
            AiHistoryData,
            BaseReferences<_$PaperlyDatabase, $AiHistoryTable, AiHistoryData>,
          ),
          AiHistoryData,
          PrefetchHooks Function()
        > {
  $$AiHistoryTableTableManager(_$PaperlyDatabase db, $AiHistoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> documentId = const Value.absent(),
                Value<String> feature = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => AiHistoryCompanion(
                id: id,
                documentId: documentId,
                feature: feature,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> documentId = const Value.absent(),
                required String feature,
                required DateTime createdAt,
              }) => AiHistoryCompanion.insert(
                id: id,
                documentId: documentId,
                feature: feature,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiHistoryTable, AiHistoryData>(table),
                  BaseReferences<
                    _$PaperlyDatabase,
                    $AiHistoryTable,
                    AiHistoryData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AiHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$PaperlyDatabase,
      $AiHistoryTable,
      AiHistoryData,
      $$AiHistoryTableFilterComposer,
      $$AiHistoryTableOrderingComposer,
      $$AiHistoryTableAnnotationComposer,
      $$AiHistoryTableCreateCompanionBuilder,
      $$AiHistoryTableUpdateCompanionBuilder,
      (
        AiHistoryData,
        BaseReferences<_$PaperlyDatabase, $AiHistoryTable, AiHistoryData>,
      ),
      AiHistoryData,
      PrefetchHooks Function()
    >;

class $PaperlyDatabaseManager {
  final _$PaperlyDatabase _db;
  $PaperlyDatabaseManager(this._db);
  $$DocumentsTableTableManager get documents =>
      $$DocumentsTableTableManager(_db, _db.documents);
  $$FoldersTableTableManager get folders =>
      $$FoldersTableTableManager(_db, _db.folders);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$SavedSignaturesTableTableManager get savedSignatures =>
      $$SavedSignaturesTableTableManager(_db, _db.savedSignatures);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$ToolHistoryTableTableManager get toolHistory =>
      $$ToolHistoryTableTableManager(_db, _db.toolHistory);
  $$CreditStateTableTableManager get creditState =>
      $$CreditStateTableTableManager(_db, _db.creditState);
  $$RewardGrantsTableTableManager get rewardGrants =>
      $$RewardGrantsTableTableManager(_db, _db.rewardGrants);
  $$PremiumStateTableTableManager get premiumState =>
      $$PremiumStateTableTableManager(_db, _db.premiumState);
  $$AiHistoryTableTableManager get aiHistory =>
      $$AiHistoryTableTableManager(_db, _db.aiHistory);
}
