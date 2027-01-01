// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $NotesTable extends Notes with TableInfo<$NotesTable, Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isFragmentMeta = const VerificationMeta(
    'isFragment',
  );
  @override
  late final GeneratedColumn<bool> isFragment = GeneratedColumn<bool>(
    'is_fragment',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_fragment" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _coverImagePathMeta = const VerificationMeta(
    'coverImagePath',
  );
  @override
  late final GeneratedColumn<String> coverImagePath = GeneratedColumn<String>(
    'cover_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notebookIdMeta = const VerificationMeta(
    'notebookId',
  );
  @override
  late final GeneratedColumn<String> notebookId = GeneratedColumn<String>(
    'notebook_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cursorOffsetMeta = const VerificationMeta(
    'cursorOffset',
  );
  @override
  late final GeneratedColumn<int> cursorOffset = GeneratedColumn<int>(
    'cursor_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _scrollOffsetMeta = const VerificationMeta(
    'scrollOffset',
  );
  @override
  late final GeneratedColumn<double> scrollOffset = GeneratedColumn<double>(
    'scroll_offset',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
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
  static const VerificationMeta _lastOpenedAtMeta = const VerificationMeta(
    'lastOpenedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastOpenedAt = GeneratedColumn<DateTime>(
    'last_opened_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    content,
    isFragment,
    isPinned,
    isArchived,
    coverImagePath,
    notebookId,
    cursorOffset,
    scrollOffset,
    createdAt,
    updatedAt,
    lastOpenedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Note> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('is_fragment')) {
      context.handle(
        _isFragmentMeta,
        isFragment.isAcceptableOrUnknown(data['is_fragment']!, _isFragmentMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('cover_image_path')) {
      context.handle(
        _coverImagePathMeta,
        coverImagePath.isAcceptableOrUnknown(
          data['cover_image_path']!,
          _coverImagePathMeta,
        ),
      );
    }
    if (data.containsKey('notebook_id')) {
      context.handle(
        _notebookIdMeta,
        notebookId.isAcceptableOrUnknown(data['notebook_id']!, _notebookIdMeta),
      );
    }
    if (data.containsKey('cursor_offset')) {
      context.handle(
        _cursorOffsetMeta,
        cursorOffset.isAcceptableOrUnknown(
          data['cursor_offset']!,
          _cursorOffsetMeta,
        ),
      );
    }
    if (data.containsKey('scroll_offset')) {
      context.handle(
        _scrollOffsetMeta,
        scrollOffset.isAcceptableOrUnknown(
          data['scroll_offset']!,
          _scrollOffsetMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('last_opened_at')) {
      context.handle(
        _lastOpenedAtMeta,
        lastOpenedAt.isAcceptableOrUnknown(
          data['last_opened_at']!,
          _lastOpenedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastOpenedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Note map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Note(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      isFragment: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_fragment'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      coverImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_image_path'],
      ),
      notebookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notebook_id'],
      ),
      cursorOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cursor_offset'],
      )!,
      scrollOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scroll_offset'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      lastOpenedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_opened_at'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class Note extends DataClass implements Insertable<Note> {
  final String id;
  final String title;
  final String content;
  final bool isFragment;
  final bool isPinned;
  final bool isArchived;
  final String? coverImagePath;
  final String? notebookId;
  final int cursorOffset;
  final double scrollOffset;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastOpenedAt;
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.isFragment,
    required this.isPinned,
    required this.isArchived,
    this.coverImagePath,
    this.notebookId,
    required this.cursorOffset,
    required this.scrollOffset,
    required this.createdAt,
    required this.updatedAt,
    required this.lastOpenedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['is_fragment'] = Variable<bool>(isFragment);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['is_archived'] = Variable<bool>(isArchived);
    if (!nullToAbsent || coverImagePath != null) {
      map['cover_image_path'] = Variable<String>(coverImagePath);
    }
    if (!nullToAbsent || notebookId != null) {
      map['notebook_id'] = Variable<String>(notebookId);
    }
    map['cursor_offset'] = Variable<int>(cursorOffset);
    map['scroll_offset'] = Variable<double>(scrollOffset);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['last_opened_at'] = Variable<DateTime>(lastOpenedAt);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      title: Value(title),
      content: Value(content),
      isFragment: Value(isFragment),
      isPinned: Value(isPinned),
      isArchived: Value(isArchived),
      coverImagePath: coverImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImagePath),
      notebookId: notebookId == null && nullToAbsent
          ? const Value.absent()
          : Value(notebookId),
      cursorOffset: Value(cursorOffset),
      scrollOffset: Value(scrollOffset),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      lastOpenedAt: Value(lastOpenedAt),
    );
  }

  factory Note.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Note(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      isFragment: serializer.fromJson<bool>(json['isFragment']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      coverImagePath: serializer.fromJson<String?>(json['coverImagePath']),
      notebookId: serializer.fromJson<String?>(json['notebookId']),
      cursorOffset: serializer.fromJson<int>(json['cursorOffset']),
      scrollOffset: serializer.fromJson<double>(json['scrollOffset']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      lastOpenedAt: serializer.fromJson<DateTime>(json['lastOpenedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'isFragment': serializer.toJson<bool>(isFragment),
      'isPinned': serializer.toJson<bool>(isPinned),
      'isArchived': serializer.toJson<bool>(isArchived),
      'coverImagePath': serializer.toJson<String?>(coverImagePath),
      'notebookId': serializer.toJson<String?>(notebookId),
      'cursorOffset': serializer.toJson<int>(cursorOffset),
      'scrollOffset': serializer.toJson<double>(scrollOffset),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'lastOpenedAt': serializer.toJson<DateTime>(lastOpenedAt),
    };
  }

  Note copyWith({
    String? id,
    String? title,
    String? content,
    bool? isFragment,
    bool? isPinned,
    bool? isArchived,
    Value<String?> coverImagePath = const Value.absent(),
    Value<String?> notebookId = const Value.absent(),
    int? cursorOffset,
    double? scrollOffset,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastOpenedAt,
  }) => Note(
    id: id ?? this.id,
    title: title ?? this.title,
    content: content ?? this.content,
    isFragment: isFragment ?? this.isFragment,
    isPinned: isPinned ?? this.isPinned,
    isArchived: isArchived ?? this.isArchived,
    coverImagePath: coverImagePath.present
        ? coverImagePath.value
        : this.coverImagePath,
    notebookId: notebookId.present ? notebookId.value : this.notebookId,
    cursorOffset: cursorOffset ?? this.cursorOffset,
    scrollOffset: scrollOffset ?? this.scrollOffset,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
  );
  Note copyWithCompanion(NotesCompanion data) {
    return Note(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      isFragment: data.isFragment.present
          ? data.isFragment.value
          : this.isFragment,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      coverImagePath: data.coverImagePath.present
          ? data.coverImagePath.value
          : this.coverImagePath,
      notebookId: data.notebookId.present
          ? data.notebookId.value
          : this.notebookId,
      cursorOffset: data.cursorOffset.present
          ? data.cursorOffset.value
          : this.cursorOffset,
      scrollOffset: data.scrollOffset.present
          ? data.scrollOffset.value
          : this.scrollOffset,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      lastOpenedAt: data.lastOpenedAt.present
          ? data.lastOpenedAt.value
          : this.lastOpenedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Note(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('isFragment: $isFragment, ')
          ..write('isPinned: $isPinned, ')
          ..write('isArchived: $isArchived, ')
          ..write('coverImagePath: $coverImagePath, ')
          ..write('notebookId: $notebookId, ')
          ..write('cursorOffset: $cursorOffset, ')
          ..write('scrollOffset: $scrollOffset, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    content,
    isFragment,
    isPinned,
    isArchived,
    coverImagePath,
    notebookId,
    cursorOffset,
    scrollOffset,
    createdAt,
    updatedAt,
    lastOpenedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note &&
          other.id == this.id &&
          other.title == this.title &&
          other.content == this.content &&
          other.isFragment == this.isFragment &&
          other.isPinned == this.isPinned &&
          other.isArchived == this.isArchived &&
          other.coverImagePath == this.coverImagePath &&
          other.notebookId == this.notebookId &&
          other.cursorOffset == this.cursorOffset &&
          other.scrollOffset == this.scrollOffset &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.lastOpenedAt == this.lastOpenedAt);
}

class NotesCompanion extends UpdateCompanion<Note> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> content;
  final Value<bool> isFragment;
  final Value<bool> isPinned;
  final Value<bool> isArchived;
  final Value<String?> coverImagePath;
  final Value<String?> notebookId;
  final Value<int> cursorOffset;
  final Value<double> scrollOffset;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime> lastOpenedAt;
  final Value<int> rowid;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.isFragment = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.coverImagePath = const Value.absent(),
    this.notebookId = const Value.absent(),
    this.cursorOffset = const Value.absent(),
    this.scrollOffset = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.lastOpenedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotesCompanion.insert({
    required String id,
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.isFragment = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.coverImagePath = const Value.absent(),
    this.notebookId = const Value.absent(),
    this.cursorOffset = const Value.absent(),
    this.scrollOffset = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    required DateTime lastOpenedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       lastOpenedAt = Value(lastOpenedAt);
  static Insertable<Note> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? content,
    Expression<bool>? isFragment,
    Expression<bool>? isPinned,
    Expression<bool>? isArchived,
    Expression<String>? coverImagePath,
    Expression<String>? notebookId,
    Expression<int>? cursorOffset,
    Expression<double>? scrollOffset,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? lastOpenedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (isFragment != null) 'is_fragment': isFragment,
      if (isPinned != null) 'is_pinned': isPinned,
      if (isArchived != null) 'is_archived': isArchived,
      if (coverImagePath != null) 'cover_image_path': coverImagePath,
      if (notebookId != null) 'notebook_id': notebookId,
      if (cursorOffset != null) 'cursor_offset': cursorOffset,
      if (scrollOffset != null) 'scroll_offset': scrollOffset,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (lastOpenedAt != null) 'last_opened_at': lastOpenedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotesCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? content,
    Value<bool>? isFragment,
    Value<bool>? isPinned,
    Value<bool>? isArchived,
    Value<String?>? coverImagePath,
    Value<String?>? notebookId,
    Value<int>? cursorOffset,
    Value<double>? scrollOffset,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime>? lastOpenedAt,
    Value<int>? rowid,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      isFragment: isFragment ?? this.isFragment,
      isPinned: isPinned ?? this.isPinned,
      isArchived: isArchived ?? this.isArchived,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      notebookId: notebookId ?? this.notebookId,
      cursorOffset: cursorOffset ?? this.cursorOffset,
      scrollOffset: scrollOffset ?? this.scrollOffset,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (isFragment.present) {
      map['is_fragment'] = Variable<bool>(isFragment.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (coverImagePath.present) {
      map['cover_image_path'] = Variable<String>(coverImagePath.value);
    }
    if (notebookId.present) {
      map['notebook_id'] = Variable<String>(notebookId.value);
    }
    if (cursorOffset.present) {
      map['cursor_offset'] = Variable<int>(cursorOffset.value);
    }
    if (scrollOffset.present) {
      map['scroll_offset'] = Variable<double>(scrollOffset.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (lastOpenedAt.present) {
      map['last_opened_at'] = Variable<DateTime>(lastOpenedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('isFragment: $isFragment, ')
          ..write('isPinned: $isPinned, ')
          ..write('isArchived: $isArchived, ')
          ..write('coverImagePath: $coverImagePath, ')
          ..write('notebookId: $notebookId, ')
          ..write('cursorOffset: $cursorOffset, ')
          ..write('scrollOffset: $scrollOffset, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('lastOpenedAt: $lastOpenedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteVersionsTable extends NoteVersions
    with TableInfo<$NoteVersionsTable, NoteVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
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
    noteId,
    title,
    content,
    summary,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteVersion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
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
  NoteVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteVersion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $NoteVersionsTable createAlias(String alias) {
    return $NoteVersionsTable(attachedDatabase, alias);
  }
}

class NoteVersion extends DataClass implements Insertable<NoteVersion> {
  final String id;
  final String noteId;
  final String title;
  final String content;
  final String summary;
  final DateTime createdAt;
  const NoteVersion({
    required this.id,
    required this.noteId,
    required this.title,
    required this.content,
    required this.summary,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['note_id'] = Variable<String>(noteId);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['summary'] = Variable<String>(summary);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  NoteVersionsCompanion toCompanion(bool nullToAbsent) {
    return NoteVersionsCompanion(
      id: Value(id),
      noteId: Value(noteId),
      title: Value(title),
      content: Value(content),
      summary: Value(summary),
      createdAt: Value(createdAt),
    );
  }

  factory NoteVersion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteVersion(
      id: serializer.fromJson<String>(json['id']),
      noteId: serializer.fromJson<String>(json['noteId']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      summary: serializer.fromJson<String>(json['summary']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'noteId': serializer.toJson<String>(noteId),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'summary': serializer.toJson<String>(summary),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  NoteVersion copyWith({
    String? id,
    String? noteId,
    String? title,
    String? content,
    String? summary,
    DateTime? createdAt,
  }) => NoteVersion(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    title: title ?? this.title,
    content: content ?? this.content,
    summary: summary ?? this.summary,
    createdAt: createdAt ?? this.createdAt,
  );
  NoteVersion copyWithCompanion(NoteVersionsCompanion data) {
    return NoteVersion(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      summary: data.summary.present ? data.summary.value : this.summary,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteVersion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('summary: $summary, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, noteId, title, content, summary, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteVersion &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.title == this.title &&
          other.content == this.content &&
          other.summary == this.summary &&
          other.createdAt == this.createdAt);
}

class NoteVersionsCompanion extends UpdateCompanion<NoteVersion> {
  final Value<String> id;
  final Value<String> noteId;
  final Value<String> title;
  final Value<String> content;
  final Value<String> summary;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const NoteVersionsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.summary = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteVersionsCompanion.insert({
    required String id,
    required String noteId,
    required String title,
    required String content,
    this.summary = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       noteId = Value(noteId),
       title = Value(title),
       content = Value(content),
       createdAt = Value(createdAt);
  static Insertable<NoteVersion> custom({
    Expression<String>? id,
    Expression<String>? noteId,
    Expression<String>? title,
    Expression<String>? content,
    Expression<String>? summary,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (summary != null) 'summary': summary,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteVersionsCompanion copyWith({
    Value<String>? id,
    Value<String>? noteId,
    Value<String>? title,
    Value<String>? content,
    Value<String>? summary,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return NoteVersionsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      title: title ?? this.title,
      content: content ?? this.content,
      summary: summary ?? this.summary,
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
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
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
    return (StringBuffer('NoteVersionsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('summary: $summary, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnnotationsTable extends Annotations
    with TableInfo<$AnnotationsTable, Annotation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnnotationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quoteTextMeta = const VerificationMeta(
    'quoteText',
  );
  @override
  late final GeneratedColumn<String> quoteText = GeneratedColumn<String>(
    'quote_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _commentTextMeta = const VerificationMeta(
    'commentText',
  );
  @override
  late final GeneratedColumn<String> commentText = GeneratedColumn<String>(
    'comment_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startOffsetMeta = const VerificationMeta(
    'startOffset',
  );
  @override
  late final GeneratedColumn<int> startOffset = GeneratedColumn<int>(
    'start_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _endOffsetMeta = const VerificationMeta(
    'endOffset',
  );
  @override
  late final GeneratedColumn<int> endOffset = GeneratedColumn<int>(
    'end_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _convertedNoteIdMeta = const VerificationMeta(
    'convertedNoteId',
  );
  @override
  late final GeneratedColumn<String> convertedNoteId = GeneratedColumn<String>(
    'converted_note_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  List<GeneratedColumn> get $columns => [
    id,
    noteId,
    quoteText,
    commentText,
    startOffset,
    endOffset,
    convertedNoteId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'annotations';
  @override
  VerificationContext validateIntegrity(
    Insertable<Annotation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('quote_text')) {
      context.handle(
        _quoteTextMeta,
        quoteText.isAcceptableOrUnknown(data['quote_text']!, _quoteTextMeta),
      );
    }
    if (data.containsKey('comment_text')) {
      context.handle(
        _commentTextMeta,
        commentText.isAcceptableOrUnknown(
          data['comment_text']!,
          _commentTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_commentTextMeta);
    }
    if (data.containsKey('start_offset')) {
      context.handle(
        _startOffsetMeta,
        startOffset.isAcceptableOrUnknown(
          data['start_offset']!,
          _startOffsetMeta,
        ),
      );
    }
    if (data.containsKey('end_offset')) {
      context.handle(
        _endOffsetMeta,
        endOffset.isAcceptableOrUnknown(data['end_offset']!, _endOffsetMeta),
      );
    }
    if (data.containsKey('converted_note_id')) {
      context.handle(
        _convertedNoteIdMeta,
        convertedNoteId.isAcceptableOrUnknown(
          data['converted_note_id']!,
          _convertedNoteIdMeta,
        ),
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
  Annotation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Annotation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      quoteText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quote_text'],
      )!,
      commentText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}comment_text'],
      )!,
      startOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_offset'],
      )!,
      endOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_offset'],
      )!,
      convertedNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}converted_note_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AnnotationsTable createAlias(String alias) {
    return $AnnotationsTable(attachedDatabase, alias);
  }
}

class Annotation extends DataClass implements Insertable<Annotation> {
  final String id;
  final String noteId;
  final String quoteText;
  final String commentText;
  final int startOffset;
  final int endOffset;
  final String? convertedNoteId;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Annotation({
    required this.id,
    required this.noteId,
    required this.quoteText,
    required this.commentText,
    required this.startOffset,
    required this.endOffset,
    this.convertedNoteId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['note_id'] = Variable<String>(noteId);
    map['quote_text'] = Variable<String>(quoteText);
    map['comment_text'] = Variable<String>(commentText);
    map['start_offset'] = Variable<int>(startOffset);
    map['end_offset'] = Variable<int>(endOffset);
    if (!nullToAbsent || convertedNoteId != null) {
      map['converted_note_id'] = Variable<String>(convertedNoteId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AnnotationsCompanion toCompanion(bool nullToAbsent) {
    return AnnotationsCompanion(
      id: Value(id),
      noteId: Value(noteId),
      quoteText: Value(quoteText),
      commentText: Value(commentText),
      startOffset: Value(startOffset),
      endOffset: Value(endOffset),
      convertedNoteId: convertedNoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(convertedNoteId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Annotation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Annotation(
      id: serializer.fromJson<String>(json['id']),
      noteId: serializer.fromJson<String>(json['noteId']),
      quoteText: serializer.fromJson<String>(json['quoteText']),
      commentText: serializer.fromJson<String>(json['commentText']),
      startOffset: serializer.fromJson<int>(json['startOffset']),
      endOffset: serializer.fromJson<int>(json['endOffset']),
      convertedNoteId: serializer.fromJson<String?>(json['convertedNoteId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'noteId': serializer.toJson<String>(noteId),
      'quoteText': serializer.toJson<String>(quoteText),
      'commentText': serializer.toJson<String>(commentText),
      'startOffset': serializer.toJson<int>(startOffset),
      'endOffset': serializer.toJson<int>(endOffset),
      'convertedNoteId': serializer.toJson<String?>(convertedNoteId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Annotation copyWith({
    String? id,
    String? noteId,
    String? quoteText,
    String? commentText,
    int? startOffset,
    int? endOffset,
    Value<String?> convertedNoteId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Annotation(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    quoteText: quoteText ?? this.quoteText,
    commentText: commentText ?? this.commentText,
    startOffset: startOffset ?? this.startOffset,
    endOffset: endOffset ?? this.endOffset,
    convertedNoteId: convertedNoteId.present
        ? convertedNoteId.value
        : this.convertedNoteId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Annotation copyWithCompanion(AnnotationsCompanion data) {
    return Annotation(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      quoteText: data.quoteText.present ? data.quoteText.value : this.quoteText,
      commentText: data.commentText.present
          ? data.commentText.value
          : this.commentText,
      startOffset: data.startOffset.present
          ? data.startOffset.value
          : this.startOffset,
      endOffset: data.endOffset.present ? data.endOffset.value : this.endOffset,
      convertedNoteId: data.convertedNoteId.present
          ? data.convertedNoteId.value
          : this.convertedNoteId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Annotation(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('quoteText: $quoteText, ')
          ..write('commentText: $commentText, ')
          ..write('startOffset: $startOffset, ')
          ..write('endOffset: $endOffset, ')
          ..write('convertedNoteId: $convertedNoteId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    noteId,
    quoteText,
    commentText,
    startOffset,
    endOffset,
    convertedNoteId,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Annotation &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.quoteText == this.quoteText &&
          other.commentText == this.commentText &&
          other.startOffset == this.startOffset &&
          other.endOffset == this.endOffset &&
          other.convertedNoteId == this.convertedNoteId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AnnotationsCompanion extends UpdateCompanion<Annotation> {
  final Value<String> id;
  final Value<String> noteId;
  final Value<String> quoteText;
  final Value<String> commentText;
  final Value<int> startOffset;
  final Value<int> endOffset;
  final Value<String?> convertedNoteId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AnnotationsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.quoteText = const Value.absent(),
    this.commentText = const Value.absent(),
    this.startOffset = const Value.absent(),
    this.endOffset = const Value.absent(),
    this.convertedNoteId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnnotationsCompanion.insert({
    required String id,
    required String noteId,
    this.quoteText = const Value.absent(),
    required String commentText,
    this.startOffset = const Value.absent(),
    this.endOffset = const Value.absent(),
    this.convertedNoteId = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       noteId = Value(noteId),
       commentText = Value(commentText),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Annotation> custom({
    Expression<String>? id,
    Expression<String>? noteId,
    Expression<String>? quoteText,
    Expression<String>? commentText,
    Expression<int>? startOffset,
    Expression<int>? endOffset,
    Expression<String>? convertedNoteId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (quoteText != null) 'quote_text': quoteText,
      if (commentText != null) 'comment_text': commentText,
      if (startOffset != null) 'start_offset': startOffset,
      if (endOffset != null) 'end_offset': endOffset,
      if (convertedNoteId != null) 'converted_note_id': convertedNoteId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnnotationsCompanion copyWith({
    Value<String>? id,
    Value<String>? noteId,
    Value<String>? quoteText,
    Value<String>? commentText,
    Value<int>? startOffset,
    Value<int>? endOffset,
    Value<String?>? convertedNoteId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AnnotationsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      quoteText: quoteText ?? this.quoteText,
      commentText: commentText ?? this.commentText,
      startOffset: startOffset ?? this.startOffset,
      endOffset: endOffset ?? this.endOffset,
      convertedNoteId: convertedNoteId ?? this.convertedNoteId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (quoteText.present) {
      map['quote_text'] = Variable<String>(quoteText.value);
    }
    if (commentText.present) {
      map['comment_text'] = Variable<String>(commentText.value);
    }
    if (startOffset.present) {
      map['start_offset'] = Variable<int>(startOffset.value);
    }
    if (endOffset.present) {
      map['end_offset'] = Variable<int>(endOffset.value);
    }
    if (convertedNoteId.present) {
      map['converted_note_id'] = Variable<String>(convertedNoteId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnnotationsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('quoteText: $quoteText, ')
          ..write('commentText: $commentText, ')
          ..write('startOffset: $startOffset, ')
          ..write('endOffset: $endOffset, ')
          ..write('convertedNoteId: $convertedNoteId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteLinksTable extends NoteLinks
    with TableInfo<$NoteLinksTable, NoteLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceNoteIdMeta = const VerificationMeta(
    'sourceNoteId',
  );
  @override
  late final GeneratedColumn<String> sourceNoteId = GeneratedColumn<String>(
    'source_note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetNoteIdMeta = const VerificationMeta(
    'targetNoteId',
  );
  @override
  late final GeneratedColumn<String> targetNoteId = GeneratedColumn<String>(
    'target_note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _isSuggestedMeta = const VerificationMeta(
    'isSuggested',
  );
  @override
  late final GeneratedColumn<bool> isSuggested = GeneratedColumn<bool>(
    'is_suggested',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_suggested" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    sourceNoteId,
    targetNoteId,
    label,
    isSuggested,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('source_note_id')) {
      context.handle(
        _sourceNoteIdMeta,
        sourceNoteId.isAcceptableOrUnknown(
          data['source_note_id']!,
          _sourceNoteIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceNoteIdMeta);
    }
    if (data.containsKey('target_note_id')) {
      context.handle(
        _targetNoteIdMeta,
        targetNoteId.isAcceptableOrUnknown(
          data['target_note_id']!,
          _targetNoteIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetNoteIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('is_suggested')) {
      context.handle(
        _isSuggestedMeta,
        isSuggested.isAcceptableOrUnknown(
          data['is_suggested']!,
          _isSuggestedMeta,
        ),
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
  NoteLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteLink(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sourceNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_note_id'],
      )!,
      targetNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_note_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      isSuggested: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_suggested'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $NoteLinksTable createAlias(String alias) {
    return $NoteLinksTable(attachedDatabase, alias);
  }
}

class NoteLink extends DataClass implements Insertable<NoteLink> {
  final String id;
  final String sourceNoteId;
  final String targetNoteId;
  final String label;
  final bool isSuggested;
  final DateTime createdAt;
  const NoteLink({
    required this.id,
    required this.sourceNoteId,
    required this.targetNoteId,
    required this.label,
    required this.isSuggested,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['source_note_id'] = Variable<String>(sourceNoteId);
    map['target_note_id'] = Variable<String>(targetNoteId);
    map['label'] = Variable<String>(label);
    map['is_suggested'] = Variable<bool>(isSuggested);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  NoteLinksCompanion toCompanion(bool nullToAbsent) {
    return NoteLinksCompanion(
      id: Value(id),
      sourceNoteId: Value(sourceNoteId),
      targetNoteId: Value(targetNoteId),
      label: Value(label),
      isSuggested: Value(isSuggested),
      createdAt: Value(createdAt),
    );
  }

  factory NoteLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteLink(
      id: serializer.fromJson<String>(json['id']),
      sourceNoteId: serializer.fromJson<String>(json['sourceNoteId']),
      targetNoteId: serializer.fromJson<String>(json['targetNoteId']),
      label: serializer.fromJson<String>(json['label']),
      isSuggested: serializer.fromJson<bool>(json['isSuggested']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sourceNoteId': serializer.toJson<String>(sourceNoteId),
      'targetNoteId': serializer.toJson<String>(targetNoteId),
      'label': serializer.toJson<String>(label),
      'isSuggested': serializer.toJson<bool>(isSuggested),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  NoteLink copyWith({
    String? id,
    String? sourceNoteId,
    String? targetNoteId,
    String? label,
    bool? isSuggested,
    DateTime? createdAt,
  }) => NoteLink(
    id: id ?? this.id,
    sourceNoteId: sourceNoteId ?? this.sourceNoteId,
    targetNoteId: targetNoteId ?? this.targetNoteId,
    label: label ?? this.label,
    isSuggested: isSuggested ?? this.isSuggested,
    createdAt: createdAt ?? this.createdAt,
  );
  NoteLink copyWithCompanion(NoteLinksCompanion data) {
    return NoteLink(
      id: data.id.present ? data.id.value : this.id,
      sourceNoteId: data.sourceNoteId.present
          ? data.sourceNoteId.value
          : this.sourceNoteId,
      targetNoteId: data.targetNoteId.present
          ? data.targetNoteId.value
          : this.targetNoteId,
      label: data.label.present ? data.label.value : this.label,
      isSuggested: data.isSuggested.present
          ? data.isSuggested.value
          : this.isSuggested,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteLink(')
          ..write('id: $id, ')
          ..write('sourceNoteId: $sourceNoteId, ')
          ..write('targetNoteId: $targetNoteId, ')
          ..write('label: $label, ')
          ..write('isSuggested: $isSuggested, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceNoteId,
    targetNoteId,
    label,
    isSuggested,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteLink &&
          other.id == this.id &&
          other.sourceNoteId == this.sourceNoteId &&
          other.targetNoteId == this.targetNoteId &&
          other.label == this.label &&
          other.isSuggested == this.isSuggested &&
          other.createdAt == this.createdAt);
}

class NoteLinksCompanion extends UpdateCompanion<NoteLink> {
  final Value<String> id;
  final Value<String> sourceNoteId;
  final Value<String> targetNoteId;
  final Value<String> label;
  final Value<bool> isSuggested;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const NoteLinksCompanion({
    this.id = const Value.absent(),
    this.sourceNoteId = const Value.absent(),
    this.targetNoteId = const Value.absent(),
    this.label = const Value.absent(),
    this.isSuggested = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteLinksCompanion.insert({
    required String id,
    required String sourceNoteId,
    required String targetNoteId,
    this.label = const Value.absent(),
    this.isSuggested = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sourceNoteId = Value(sourceNoteId),
       targetNoteId = Value(targetNoteId),
       createdAt = Value(createdAt);
  static Insertable<NoteLink> custom({
    Expression<String>? id,
    Expression<String>? sourceNoteId,
    Expression<String>? targetNoteId,
    Expression<String>? label,
    Expression<bool>? isSuggested,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceNoteId != null) 'source_note_id': sourceNoteId,
      if (targetNoteId != null) 'target_note_id': targetNoteId,
      if (label != null) 'label': label,
      if (isSuggested != null) 'is_suggested': isSuggested,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteLinksCompanion copyWith({
    Value<String>? id,
    Value<String>? sourceNoteId,
    Value<String>? targetNoteId,
    Value<String>? label,
    Value<bool>? isSuggested,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return NoteLinksCompanion(
      id: id ?? this.id,
      sourceNoteId: sourceNoteId ?? this.sourceNoteId,
      targetNoteId: targetNoteId ?? this.targetNoteId,
      label: label ?? this.label,
      isSuggested: isSuggested ?? this.isSuggested,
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
    if (sourceNoteId.present) {
      map['source_note_id'] = Variable<String>(sourceNoteId.value);
    }
    if (targetNoteId.present) {
      map['target_note_id'] = Variable<String>(targetNoteId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (isSuggested.present) {
      map['is_suggested'] = Variable<bool>(isSuggested.value);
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
    return (StringBuffer('NoteLinksCompanion(')
          ..write('id: $id, ')
          ..write('sourceNoteId: $sourceNoteId, ')
          ..write('targetNoteId: $targetNoteId, ')
          ..write('label: $label, ')
          ..write('isSuggested: $isSuggested, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotebooksTable extends Notebooks
    with TableInfo<$NotebooksTable, Notebook> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotebooksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _coverImagePathMeta = const VerificationMeta(
    'coverImagePath',
  );
  @override
  late final GeneratedColumn<String> coverImagePath = GeneratedColumn<String>(
    'cover_image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  List<GeneratedColumn> get $columns => [
    id,
    name,
    description,
    coverImagePath,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notebooks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Notebook> instance, {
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
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('cover_image_path')) {
      context.handle(
        _coverImagePathMeta,
        coverImagePath.isAcceptableOrUnknown(
          data['cover_image_path']!,
          _coverImagePathMeta,
        ),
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
  Notebook map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Notebook(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      coverImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_image_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NotebooksTable createAlias(String alias) {
    return $NotebooksTable(attachedDatabase, alias);
  }
}

class Notebook extends DataClass implements Insertable<Notebook> {
  final String id;
  final String name;
  final String description;
  final String? coverImagePath;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Notebook({
    required this.id,
    required this.name,
    required this.description,
    this.coverImagePath,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    if (!nullToAbsent || coverImagePath != null) {
      map['cover_image_path'] = Variable<String>(coverImagePath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NotebooksCompanion toCompanion(bool nullToAbsent) {
    return NotebooksCompanion(
      id: Value(id),
      name: Value(name),
      description: Value(description),
      coverImagePath: coverImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImagePath),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Notebook.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Notebook(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      coverImagePath: serializer.fromJson<String?>(json['coverImagePath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'coverImagePath': serializer.toJson<String?>(coverImagePath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Notebook copyWith({
    String? id,
    String? name,
    String? description,
    Value<String?> coverImagePath = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Notebook(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    coverImagePath: coverImagePath.present
        ? coverImagePath.value
        : this.coverImagePath,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Notebook copyWithCompanion(NotebooksCompanion data) {
    return Notebook(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      coverImagePath: data.coverImagePath.present
          ? data.coverImagePath.value
          : this.coverImagePath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Notebook(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('coverImagePath: $coverImagePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, description, coverImagePath, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Notebook &&
          other.id == this.id &&
          other.name == this.name &&
          other.description == this.description &&
          other.coverImagePath == this.coverImagePath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class NotebooksCompanion extends UpdateCompanion<Notebook> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> description;
  final Value<String?> coverImagePath;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NotebooksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.coverImagePath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotebooksCompanion.insert({
    required String id,
    required String name,
    this.description = const Value.absent(),
    this.coverImagePath = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Notebook> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? coverImagePath,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (coverImagePath != null) 'cover_image_path': coverImagePath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotebooksCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? description,
    Value<String?>? coverImagePath,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return NotebooksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (coverImagePath.present) {
      map['cover_image_path'] = Variable<String>(coverImagePath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotebooksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('coverImagePath: $coverImagePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScannedPagesTable extends ScannedPages
    with TableInfo<$ScannedPagesTable, ScannedPage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScannedPagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notebookIdMeta = const VerificationMeta(
    'notebookId',
  );
  @override
  late final GeneratedColumn<String> notebookId = GeneratedColumn<String>(
    'notebook_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalImagePathMeta = const VerificationMeta(
    'originalImagePath',
  );
  @override
  late final GeneratedColumn<String> originalImagePath =
      GeneratedColumn<String>(
        'original_image_path',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _processedImagePathMeta =
      const VerificationMeta('processedImagePath');
  @override
  late final GeneratedColumn<String> processedImagePath =
      GeneratedColumn<String>(
        'processed_image_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extractedTextMeta = const VerificationMeta(
    'extractedText',
  );
  @override
  late final GeneratedColumn<String> extractedText = GeneratedColumn<String>(
    'extracted_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _linkedNoteIdMeta = const VerificationMeta(
    'linkedNoteId',
  );
  @override
  late final GeneratedColumn<String> linkedNoteId = GeneratedColumn<String>(
    'linked_note_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageNumberMeta = const VerificationMeta(
    'pageNumber',
  );
  @override
  late final GeneratedColumn<int> pageNumber = GeneratedColumn<int>(
    'page_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _languageCodeMeta = const VerificationMeta(
    'languageCode',
  );
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
    'language_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('en'),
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
  List<GeneratedColumn> get $columns => [
    id,
    notebookId,
    originalImagePath,
    processedImagePath,
    thumbnailPath,
    extractedText,
    linkedNoteId,
    pageNumber,
    languageCode,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scanned_pages';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScannedPage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('notebook_id')) {
      context.handle(
        _notebookIdMeta,
        notebookId.isAcceptableOrUnknown(data['notebook_id']!, _notebookIdMeta),
      );
    }
    if (data.containsKey('original_image_path')) {
      context.handle(
        _originalImagePathMeta,
        originalImagePath.isAcceptableOrUnknown(
          data['original_image_path']!,
          _originalImagePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalImagePathMeta);
    }
    if (data.containsKey('processed_image_path')) {
      context.handle(
        _processedImagePathMeta,
        processedImagePath.isAcceptableOrUnknown(
          data['processed_image_path']!,
          _processedImagePathMeta,
        ),
      );
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
      );
    }
    if (data.containsKey('extracted_text')) {
      context.handle(
        _extractedTextMeta,
        extractedText.isAcceptableOrUnknown(
          data['extracted_text']!,
          _extractedTextMeta,
        ),
      );
    }
    if (data.containsKey('linked_note_id')) {
      context.handle(
        _linkedNoteIdMeta,
        linkedNoteId.isAcceptableOrUnknown(
          data['linked_note_id']!,
          _linkedNoteIdMeta,
        ),
      );
    }
    if (data.containsKey('page_number')) {
      context.handle(
        _pageNumberMeta,
        pageNumber.isAcceptableOrUnknown(data['page_number']!, _pageNumberMeta),
      );
    }
    if (data.containsKey('language_code')) {
      context.handle(
        _languageCodeMeta,
        languageCode.isAcceptableOrUnknown(
          data['language_code']!,
          _languageCodeMeta,
        ),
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
  ScannedPage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScannedPage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      notebookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notebook_id'],
      ),
      originalImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_image_path'],
      )!,
      processedImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}processed_image_path'],
      ),
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
      extractedText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extracted_text'],
      )!,
      linkedNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}linked_note_id'],
      ),
      pageNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_number'],
      )!,
      languageCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language_code'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ScannedPagesTable createAlias(String alias) {
    return $ScannedPagesTable(attachedDatabase, alias);
  }
}

class ScannedPage extends DataClass implements Insertable<ScannedPage> {
  final String id;
  final String? notebookId;
  final String originalImagePath;
  final String? processedImagePath;
  final String? thumbnailPath;
  final String extractedText;
  final String? linkedNoteId;
  final int pageNumber;
  final String languageCode;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ScannedPage({
    required this.id,
    this.notebookId,
    required this.originalImagePath,
    this.processedImagePath,
    this.thumbnailPath,
    required this.extractedText,
    this.linkedNoteId,
    required this.pageNumber,
    required this.languageCode,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || notebookId != null) {
      map['notebook_id'] = Variable<String>(notebookId);
    }
    map['original_image_path'] = Variable<String>(originalImagePath);
    if (!nullToAbsent || processedImagePath != null) {
      map['processed_image_path'] = Variable<String>(processedImagePath);
    }
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    map['extracted_text'] = Variable<String>(extractedText);
    if (!nullToAbsent || linkedNoteId != null) {
      map['linked_note_id'] = Variable<String>(linkedNoteId);
    }
    map['page_number'] = Variable<int>(pageNumber);
    map['language_code'] = Variable<String>(languageCode);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ScannedPagesCompanion toCompanion(bool nullToAbsent) {
    return ScannedPagesCompanion(
      id: Value(id),
      notebookId: notebookId == null && nullToAbsent
          ? const Value.absent()
          : Value(notebookId),
      originalImagePath: Value(originalImagePath),
      processedImagePath: processedImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(processedImagePath),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      extractedText: Value(extractedText),
      linkedNoteId: linkedNoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedNoteId),
      pageNumber: Value(pageNumber),
      languageCode: Value(languageCode),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ScannedPage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScannedPage(
      id: serializer.fromJson<String>(json['id']),
      notebookId: serializer.fromJson<String?>(json['notebookId']),
      originalImagePath: serializer.fromJson<String>(json['originalImagePath']),
      processedImagePath: serializer.fromJson<String?>(
        json['processedImagePath'],
      ),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      extractedText: serializer.fromJson<String>(json['extractedText']),
      linkedNoteId: serializer.fromJson<String?>(json['linkedNoteId']),
      pageNumber: serializer.fromJson<int>(json['pageNumber']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'notebookId': serializer.toJson<String?>(notebookId),
      'originalImagePath': serializer.toJson<String>(originalImagePath),
      'processedImagePath': serializer.toJson<String?>(processedImagePath),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'extractedText': serializer.toJson<String>(extractedText),
      'linkedNoteId': serializer.toJson<String?>(linkedNoteId),
      'pageNumber': serializer.toJson<int>(pageNumber),
      'languageCode': serializer.toJson<String>(languageCode),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ScannedPage copyWith({
    String? id,
    Value<String?> notebookId = const Value.absent(),
    String? originalImagePath,
    Value<String?> processedImagePath = const Value.absent(),
    Value<String?> thumbnailPath = const Value.absent(),
    String? extractedText,
    Value<String?> linkedNoteId = const Value.absent(),
    int? pageNumber,
    String? languageCode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ScannedPage(
    id: id ?? this.id,
    notebookId: notebookId.present ? notebookId.value : this.notebookId,
    originalImagePath: originalImagePath ?? this.originalImagePath,
    processedImagePath: processedImagePath.present
        ? processedImagePath.value
        : this.processedImagePath,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
    extractedText: extractedText ?? this.extractedText,
    linkedNoteId: linkedNoteId.present ? linkedNoteId.value : this.linkedNoteId,
    pageNumber: pageNumber ?? this.pageNumber,
    languageCode: languageCode ?? this.languageCode,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ScannedPage copyWithCompanion(ScannedPagesCompanion data) {
    return ScannedPage(
      id: data.id.present ? data.id.value : this.id,
      notebookId: data.notebookId.present
          ? data.notebookId.value
          : this.notebookId,
      originalImagePath: data.originalImagePath.present
          ? data.originalImagePath.value
          : this.originalImagePath,
      processedImagePath: data.processedImagePath.present
          ? data.processedImagePath.value
          : this.processedImagePath,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      extractedText: data.extractedText.present
          ? data.extractedText.value
          : this.extractedText,
      linkedNoteId: data.linkedNoteId.present
          ? data.linkedNoteId.value
          : this.linkedNoteId,
      pageNumber: data.pageNumber.present
          ? data.pageNumber.value
          : this.pageNumber,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScannedPage(')
          ..write('id: $id, ')
          ..write('notebookId: $notebookId, ')
          ..write('originalImagePath: $originalImagePath, ')
          ..write('processedImagePath: $processedImagePath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('extractedText: $extractedText, ')
          ..write('linkedNoteId: $linkedNoteId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('languageCode: $languageCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    notebookId,
    originalImagePath,
    processedImagePath,
    thumbnailPath,
    extractedText,
    linkedNoteId,
    pageNumber,
    languageCode,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScannedPage &&
          other.id == this.id &&
          other.notebookId == this.notebookId &&
          other.originalImagePath == this.originalImagePath &&
          other.processedImagePath == this.processedImagePath &&
          other.thumbnailPath == this.thumbnailPath &&
          other.extractedText == this.extractedText &&
          other.linkedNoteId == this.linkedNoteId &&
          other.pageNumber == this.pageNumber &&
          other.languageCode == this.languageCode &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ScannedPagesCompanion extends UpdateCompanion<ScannedPage> {
  final Value<String> id;
  final Value<String?> notebookId;
  final Value<String> originalImagePath;
  final Value<String?> processedImagePath;
  final Value<String?> thumbnailPath;
  final Value<String> extractedText;
  final Value<String?> linkedNoteId;
  final Value<int> pageNumber;
  final Value<String> languageCode;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ScannedPagesCompanion({
    this.id = const Value.absent(),
    this.notebookId = const Value.absent(),
    this.originalImagePath = const Value.absent(),
    this.processedImagePath = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.extractedText = const Value.absent(),
    this.linkedNoteId = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScannedPagesCompanion.insert({
    required String id,
    this.notebookId = const Value.absent(),
    required String originalImagePath,
    this.processedImagePath = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.extractedText = const Value.absent(),
    this.linkedNoteId = const Value.absent(),
    this.pageNumber = const Value.absent(),
    this.languageCode = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       originalImagePath = Value(originalImagePath),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ScannedPage> custom({
    Expression<String>? id,
    Expression<String>? notebookId,
    Expression<String>? originalImagePath,
    Expression<String>? processedImagePath,
    Expression<String>? thumbnailPath,
    Expression<String>? extractedText,
    Expression<String>? linkedNoteId,
    Expression<int>? pageNumber,
    Expression<String>? languageCode,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (notebookId != null) 'notebook_id': notebookId,
      if (originalImagePath != null) 'original_image_path': originalImagePath,
      if (processedImagePath != null)
        'processed_image_path': processedImagePath,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (extractedText != null) 'extracted_text': extractedText,
      if (linkedNoteId != null) 'linked_note_id': linkedNoteId,
      if (pageNumber != null) 'page_number': pageNumber,
      if (languageCode != null) 'language_code': languageCode,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScannedPagesCompanion copyWith({
    Value<String>? id,
    Value<String?>? notebookId,
    Value<String>? originalImagePath,
    Value<String?>? processedImagePath,
    Value<String?>? thumbnailPath,
    Value<String>? extractedText,
    Value<String?>? linkedNoteId,
    Value<int>? pageNumber,
    Value<String>? languageCode,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ScannedPagesCompanion(
      id: id ?? this.id,
      notebookId: notebookId ?? this.notebookId,
      originalImagePath: originalImagePath ?? this.originalImagePath,
      processedImagePath: processedImagePath ?? this.processedImagePath,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      extractedText: extractedText ?? this.extractedText,
      linkedNoteId: linkedNoteId ?? this.linkedNoteId,
      pageNumber: pageNumber ?? this.pageNumber,
      languageCode: languageCode ?? this.languageCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (notebookId.present) {
      map['notebook_id'] = Variable<String>(notebookId.value);
    }
    if (originalImagePath.present) {
      map['original_image_path'] = Variable<String>(originalImagePath.value);
    }
    if (processedImagePath.present) {
      map['processed_image_path'] = Variable<String>(processedImagePath.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (extractedText.present) {
      map['extracted_text'] = Variable<String>(extractedText.value);
    }
    if (linkedNoteId.present) {
      map['linked_note_id'] = Variable<String>(linkedNoteId.value);
    }
    if (pageNumber.present) {
      map['page_number'] = Variable<int>(pageNumber.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScannedPagesCompanion(')
          ..write('id: $id, ')
          ..write('notebookId: $notebookId, ')
          ..write('originalImagePath: $originalImagePath, ')
          ..write('processedImagePath: $processedImagePath, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('extractedText: $extractedText, ')
          ..write('linkedNoteId: $linkedNoteId, ')
          ..write('pageNumber: $pageNumber, ')
          ..write('languageCode: $languageCode, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TextBlocksTable extends TextBlocks
    with TableInfo<$TextBlocksTable, TextBlock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TextBlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scannedPageIdMeta = const VerificationMeta(
    'scannedPageId',
  );
  @override
  late final GeneratedColumn<String> scannedPageId = GeneratedColumn<String>(
    'scanned_page_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockTypeMeta = const VerificationMeta(
    'blockType',
  );
  @override
  late final GeneratedColumn<String> blockType = GeneratedColumn<String>(
    'block_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('paragraph'),
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _xMeta = const VerificationMeta('x');
  @override
  late final GeneratedColumn<double> x = GeneratedColumn<double>(
    'x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _yMeta = const VerificationMeta('y');
  @override
  late final GeneratedColumn<double> y = GeneratedColumn<double>(
    'y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<double> width = GeneratedColumn<double>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<double> height = GeneratedColumn<double>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.1),
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _convertedNoteIdMeta = const VerificationMeta(
    'convertedNoteId',
  );
  @override
  late final GeneratedColumn<String> convertedNoteId = GeneratedColumn<String>(
    'converted_note_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderIndexMeta = const VerificationMeta(
    'orderIndex',
  );
  @override
  late final GeneratedColumn<int> orderIndex = GeneratedColumn<int>(
    'order_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    scannedPageId,
    blockType,
    content,
    x,
    y,
    width,
    height,
    confidence,
    convertedNoteId,
    orderIndex,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'text_blocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<TextBlock> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('scanned_page_id')) {
      context.handle(
        _scannedPageIdMeta,
        scannedPageId.isAcceptableOrUnknown(
          data['scanned_page_id']!,
          _scannedPageIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scannedPageIdMeta);
    }
    if (data.containsKey('block_type')) {
      context.handle(
        _blockTypeMeta,
        blockType.isAcceptableOrUnknown(data['block_type']!, _blockTypeMeta),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('x')) {
      context.handle(_xMeta, x.isAcceptableOrUnknown(data['x']!, _xMeta));
    }
    if (data.containsKey('y')) {
      context.handle(_yMeta, y.isAcceptableOrUnknown(data['y']!, _yMeta));
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    }
    if (data.containsKey('converted_note_id')) {
      context.handle(
        _convertedNoteIdMeta,
        convertedNoteId.isAcceptableOrUnknown(
          data['converted_note_id']!,
          _convertedNoteIdMeta,
        ),
      );
    }
    if (data.containsKey('order_index')) {
      context.handle(
        _orderIndexMeta,
        orderIndex.isAcceptableOrUnknown(data['order_index']!, _orderIndexMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TextBlock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TextBlock(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      scannedPageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scanned_page_id'],
      )!,
      blockType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}block_type'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      x: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}x'],
      )!,
      y: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}y'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      convertedNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}converted_note_id'],
      ),
      orderIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}order_index'],
      )!,
    );
  }

  @override
  $TextBlocksTable createAlias(String alias) {
    return $TextBlocksTable(attachedDatabase, alias);
  }
}

class TextBlock extends DataClass implements Insertable<TextBlock> {
  final String id;
  final String scannedPageId;

  /// heading | paragraph | list | drawing | marginal_annotation | handwritten | printed
  final String blockType;
  final String content;
  final double x;
  final double y;
  final double width;
  final double height;
  final double confidence;
  final String? convertedNoteId;
  final int orderIndex;
  const TextBlock({
    required this.id,
    required this.scannedPageId,
    required this.blockType,
    required this.content,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.confidence,
    this.convertedNoteId,
    required this.orderIndex,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['scanned_page_id'] = Variable<String>(scannedPageId);
    map['block_type'] = Variable<String>(blockType);
    map['content'] = Variable<String>(content);
    map['x'] = Variable<double>(x);
    map['y'] = Variable<double>(y);
    map['width'] = Variable<double>(width);
    map['height'] = Variable<double>(height);
    map['confidence'] = Variable<double>(confidence);
    if (!nullToAbsent || convertedNoteId != null) {
      map['converted_note_id'] = Variable<String>(convertedNoteId);
    }
    map['order_index'] = Variable<int>(orderIndex);
    return map;
  }

  TextBlocksCompanion toCompanion(bool nullToAbsent) {
    return TextBlocksCompanion(
      id: Value(id),
      scannedPageId: Value(scannedPageId),
      blockType: Value(blockType),
      content: Value(content),
      x: Value(x),
      y: Value(y),
      width: Value(width),
      height: Value(height),
      confidence: Value(confidence),
      convertedNoteId: convertedNoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(convertedNoteId),
      orderIndex: Value(orderIndex),
    );
  }

  factory TextBlock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TextBlock(
      id: serializer.fromJson<String>(json['id']),
      scannedPageId: serializer.fromJson<String>(json['scannedPageId']),
      blockType: serializer.fromJson<String>(json['blockType']),
      content: serializer.fromJson<String>(json['content']),
      x: serializer.fromJson<double>(json['x']),
      y: serializer.fromJson<double>(json['y']),
      width: serializer.fromJson<double>(json['width']),
      height: serializer.fromJson<double>(json['height']),
      confidence: serializer.fromJson<double>(json['confidence']),
      convertedNoteId: serializer.fromJson<String?>(json['convertedNoteId']),
      orderIndex: serializer.fromJson<int>(json['orderIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'scannedPageId': serializer.toJson<String>(scannedPageId),
      'blockType': serializer.toJson<String>(blockType),
      'content': serializer.toJson<String>(content),
      'x': serializer.toJson<double>(x),
      'y': serializer.toJson<double>(y),
      'width': serializer.toJson<double>(width),
      'height': serializer.toJson<double>(height),
      'confidence': serializer.toJson<double>(confidence),
      'convertedNoteId': serializer.toJson<String?>(convertedNoteId),
      'orderIndex': serializer.toJson<int>(orderIndex),
    };
  }

  TextBlock copyWith({
    String? id,
    String? scannedPageId,
    String? blockType,
    String? content,
    double? x,
    double? y,
    double? width,
    double? height,
    double? confidence,
    Value<String?> convertedNoteId = const Value.absent(),
    int? orderIndex,
  }) => TextBlock(
    id: id ?? this.id,
    scannedPageId: scannedPageId ?? this.scannedPageId,
    blockType: blockType ?? this.blockType,
    content: content ?? this.content,
    x: x ?? this.x,
    y: y ?? this.y,
    width: width ?? this.width,
    height: height ?? this.height,
    confidence: confidence ?? this.confidence,
    convertedNoteId: convertedNoteId.present
        ? convertedNoteId.value
        : this.convertedNoteId,
    orderIndex: orderIndex ?? this.orderIndex,
  );
  TextBlock copyWithCompanion(TextBlocksCompanion data) {
    return TextBlock(
      id: data.id.present ? data.id.value : this.id,
      scannedPageId: data.scannedPageId.present
          ? data.scannedPageId.value
          : this.scannedPageId,
      blockType: data.blockType.present ? data.blockType.value : this.blockType,
      content: data.content.present ? data.content.value : this.content,
      x: data.x.present ? data.x.value : this.x,
      y: data.y.present ? data.y.value : this.y,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      convertedNoteId: data.convertedNoteId.present
          ? data.convertedNoteId.value
          : this.convertedNoteId,
      orderIndex: data.orderIndex.present
          ? data.orderIndex.value
          : this.orderIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TextBlock(')
          ..write('id: $id, ')
          ..write('scannedPageId: $scannedPageId, ')
          ..write('blockType: $blockType, ')
          ..write('content: $content, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('confidence: $confidence, ')
          ..write('convertedNoteId: $convertedNoteId, ')
          ..write('orderIndex: $orderIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    scannedPageId,
    blockType,
    content,
    x,
    y,
    width,
    height,
    confidence,
    convertedNoteId,
    orderIndex,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TextBlock &&
          other.id == this.id &&
          other.scannedPageId == this.scannedPageId &&
          other.blockType == this.blockType &&
          other.content == this.content &&
          other.x == this.x &&
          other.y == this.y &&
          other.width == this.width &&
          other.height == this.height &&
          other.confidence == this.confidence &&
          other.convertedNoteId == this.convertedNoteId &&
          other.orderIndex == this.orderIndex);
}

class TextBlocksCompanion extends UpdateCompanion<TextBlock> {
  final Value<String> id;
  final Value<String> scannedPageId;
  final Value<String> blockType;
  final Value<String> content;
  final Value<double> x;
  final Value<double> y;
  final Value<double> width;
  final Value<double> height;
  final Value<double> confidence;
  final Value<String?> convertedNoteId;
  final Value<int> orderIndex;
  final Value<int> rowid;
  const TextBlocksCompanion({
    this.id = const Value.absent(),
    this.scannedPageId = const Value.absent(),
    this.blockType = const Value.absent(),
    this.content = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.confidence = const Value.absent(),
    this.convertedNoteId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TextBlocksCompanion.insert({
    required String id,
    required String scannedPageId,
    this.blockType = const Value.absent(),
    this.content = const Value.absent(),
    this.x = const Value.absent(),
    this.y = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.confidence = const Value.absent(),
    this.convertedNoteId = const Value.absent(),
    this.orderIndex = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       scannedPageId = Value(scannedPageId);
  static Insertable<TextBlock> custom({
    Expression<String>? id,
    Expression<String>? scannedPageId,
    Expression<String>? blockType,
    Expression<String>? content,
    Expression<double>? x,
    Expression<double>? y,
    Expression<double>? width,
    Expression<double>? height,
    Expression<double>? confidence,
    Expression<String>? convertedNoteId,
    Expression<int>? orderIndex,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scannedPageId != null) 'scanned_page_id': scannedPageId,
      if (blockType != null) 'block_type': blockType,
      if (content != null) 'content': content,
      if (x != null) 'x': x,
      if (y != null) 'y': y,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (confidence != null) 'confidence': confidence,
      if (convertedNoteId != null) 'converted_note_id': convertedNoteId,
      if (orderIndex != null) 'order_index': orderIndex,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TextBlocksCompanion copyWith({
    Value<String>? id,
    Value<String>? scannedPageId,
    Value<String>? blockType,
    Value<String>? content,
    Value<double>? x,
    Value<double>? y,
    Value<double>? width,
    Value<double>? height,
    Value<double>? confidence,
    Value<String?>? convertedNoteId,
    Value<int>? orderIndex,
    Value<int>? rowid,
  }) {
    return TextBlocksCompanion(
      id: id ?? this.id,
      scannedPageId: scannedPageId ?? this.scannedPageId,
      blockType: blockType ?? this.blockType,
      content: content ?? this.content,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      confidence: confidence ?? this.confidence,
      convertedNoteId: convertedNoteId ?? this.convertedNoteId,
      orderIndex: orderIndex ?? this.orderIndex,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (scannedPageId.present) {
      map['scanned_page_id'] = Variable<String>(scannedPageId.value);
    }
    if (blockType.present) {
      map['block_type'] = Variable<String>(blockType.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (x.present) {
      map['x'] = Variable<double>(x.value);
    }
    if (y.present) {
      map['y'] = Variable<double>(y.value);
    }
    if (width.present) {
      map['width'] = Variable<double>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<double>(height.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (convertedNoteId.present) {
      map['converted_note_id'] = Variable<String>(convertedNoteId.value);
    }
    if (orderIndex.present) {
      map['order_index'] = Variable<int>(orderIndex.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TextBlocksCompanion(')
          ..write('id: $id, ')
          ..write('scannedPageId: $scannedPageId, ')
          ..write('blockType: $blockType, ')
          ..write('content: $content, ')
          ..write('x: $x, ')
          ..write('y: $y, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('confidence: $confidence, ')
          ..write('convertedNoteId: $convertedNoteId, ')
          ..write('orderIndex: $orderIndex, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttachmentsTable extends Attachments
    with TableInfo<$AttachmentsTable, Attachment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttachmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalNameMeta = const VerificationMeta(
    'originalName',
  );
  @override
  late final GeneratedColumn<String> originalName = GeneratedColumn<String>(
    'original_name',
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
    defaultValue: const Constant('image/jpeg'),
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
  static const VerificationMeta _captionMeta = const VerificationMeta(
    'caption',
  );
  @override
  late final GeneratedColumn<String> caption = GeneratedColumn<String>(
    'caption',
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
    noteId,
    filePath,
    originalName,
    mimeType,
    sizeBytes,
    caption,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attachments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Attachment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('original_name')) {
      context.handle(
        _originalNameMeta,
        originalName.isAcceptableOrUnknown(
          data['original_name']!,
          _originalNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalNameMeta);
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
    if (data.containsKey('caption')) {
      context.handle(
        _captionMeta,
        caption.isAcceptableOrUnknown(data['caption']!, _captionMeta),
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
  Attachment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Attachment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      originalName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_name'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      caption: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}caption'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AttachmentsTable createAlias(String alias) {
    return $AttachmentsTable(attachedDatabase, alias);
  }
}

class Attachment extends DataClass implements Insertable<Attachment> {
  final String id;
  final String noteId;
  final String filePath;
  final String originalName;
  final String mimeType;
  final int sizeBytes;
  final String caption;
  final DateTime createdAt;
  const Attachment({
    required this.id,
    required this.noteId,
    required this.filePath,
    required this.originalName,
    required this.mimeType,
    required this.sizeBytes,
    required this.caption,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['note_id'] = Variable<String>(noteId);
    map['file_path'] = Variable<String>(filePath);
    map['original_name'] = Variable<String>(originalName);
    map['mime_type'] = Variable<String>(mimeType);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['caption'] = Variable<String>(caption);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AttachmentsCompanion toCompanion(bool nullToAbsent) {
    return AttachmentsCompanion(
      id: Value(id),
      noteId: Value(noteId),
      filePath: Value(filePath),
      originalName: Value(originalName),
      mimeType: Value(mimeType),
      sizeBytes: Value(sizeBytes),
      caption: Value(caption),
      createdAt: Value(createdAt),
    );
  }

  factory Attachment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Attachment(
      id: serializer.fromJson<String>(json['id']),
      noteId: serializer.fromJson<String>(json['noteId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      originalName: serializer.fromJson<String>(json['originalName']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      caption: serializer.fromJson<String>(json['caption']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'noteId': serializer.toJson<String>(noteId),
      'filePath': serializer.toJson<String>(filePath),
      'originalName': serializer.toJson<String>(originalName),
      'mimeType': serializer.toJson<String>(mimeType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'caption': serializer.toJson<String>(caption),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Attachment copyWith({
    String? id,
    String? noteId,
    String? filePath,
    String? originalName,
    String? mimeType,
    int? sizeBytes,
    String? caption,
    DateTime? createdAt,
  }) => Attachment(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    filePath: filePath ?? this.filePath,
    originalName: originalName ?? this.originalName,
    mimeType: mimeType ?? this.mimeType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    caption: caption ?? this.caption,
    createdAt: createdAt ?? this.createdAt,
  );
  Attachment copyWithCompanion(AttachmentsCompanion data) {
    return Attachment(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      originalName: data.originalName.present
          ? data.originalName.value
          : this.originalName,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      caption: data.caption.present ? data.caption.value : this.caption,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Attachment(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('filePath: $filePath, ')
          ..write('originalName: $originalName, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('caption: $caption, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    noteId,
    filePath,
    originalName,
    mimeType,
    sizeBytes,
    caption,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Attachment &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.filePath == this.filePath &&
          other.originalName == this.originalName &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.caption == this.caption &&
          other.createdAt == this.createdAt);
}

class AttachmentsCompanion extends UpdateCompanion<Attachment> {
  final Value<String> id;
  final Value<String> noteId;
  final Value<String> filePath;
  final Value<String> originalName;
  final Value<String> mimeType;
  final Value<int> sizeBytes;
  final Value<String> caption;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AttachmentsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.originalName = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.caption = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttachmentsCompanion.insert({
    required String id,
    required String noteId,
    required String filePath,
    required String originalName,
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.caption = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       noteId = Value(noteId),
       filePath = Value(filePath),
       originalName = Value(originalName),
       createdAt = Value(createdAt);
  static Insertable<Attachment> custom({
    Expression<String>? id,
    Expression<String>? noteId,
    Expression<String>? filePath,
    Expression<String>? originalName,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<String>? caption,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (filePath != null) 'file_path': filePath,
      if (originalName != null) 'original_name': originalName,
      if (mimeType != null) 'mime_type': mimeType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (caption != null) 'caption': caption,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttachmentsCompanion copyWith({
    Value<String>? id,
    Value<String>? noteId,
    Value<String>? filePath,
    Value<String>? originalName,
    Value<String>? mimeType,
    Value<int>? sizeBytes,
    Value<String>? caption,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AttachmentsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      filePath: filePath ?? this.filePath,
      originalName: originalName ?? this.originalName,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      caption: caption ?? this.caption,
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
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (originalName.present) {
      map['original_name'] = Variable<String>(originalName.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (caption.present) {
      map['caption'] = Variable<String>(caption.value);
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
    return (StringBuffer('AttachmentsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('filePath: $filePath, ')
          ..write('originalName: $originalName, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('caption: $caption, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EchoScheduleTable extends EchoSchedule
    with TableInfo<$EchoScheduleTable, EchoScheduleData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EchoScheduleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _triggerAtMeta = const VerificationMeta(
    'triggerAt',
  );
  @override
  late final GeneratedColumn<DateTime> triggerAt = GeneratedColumn<DateTime>(
    'trigger_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
    defaultValue: const Constant('Time Capsule'),
  );
  static const VerificationMeta _isCompletedMeta = const VerificationMeta(
    'isCompleted',
  );
  @override
  late final GeneratedColumn<bool> isCompleted = GeneratedColumn<bool>(
    'is_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notificationIdMeta = const VerificationMeta(
    'notificationId',
  );
  @override
  late final GeneratedColumn<int> notificationId = GeneratedColumn<int>(
    'notification_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    noteId,
    triggerAt,
    label,
    isCompleted,
    notificationId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'echo_schedule';
  @override
  VerificationContext validateIntegrity(
    Insertable<EchoScheduleData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('trigger_at')) {
      context.handle(
        _triggerAtMeta,
        triggerAt.isAcceptableOrUnknown(data['trigger_at']!, _triggerAtMeta),
      );
    } else if (isInserting) {
      context.missing(_triggerAtMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    }
    if (data.containsKey('is_completed')) {
      context.handle(
        _isCompletedMeta,
        isCompleted.isAcceptableOrUnknown(
          data['is_completed']!,
          _isCompletedMeta,
        ),
      );
    }
    if (data.containsKey('notification_id')) {
      context.handle(
        _notificationIdMeta,
        notificationId.isAcceptableOrUnknown(
          data['notification_id']!,
          _notificationIdMeta,
        ),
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
  EchoScheduleData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EchoScheduleData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      triggerAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}trigger_at'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      isCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_completed'],
      )!,
      notificationId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}notification_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $EchoScheduleTable createAlias(String alias) {
    return $EchoScheduleTable(attachedDatabase, alias);
  }
}

class EchoScheduleData extends DataClass
    implements Insertable<EchoScheduleData> {
  final String id;
  final String noteId;
  final DateTime triggerAt;
  final String label;
  final bool isCompleted;
  final int notificationId;
  final DateTime createdAt;
  const EchoScheduleData({
    required this.id,
    required this.noteId,
    required this.triggerAt,
    required this.label,
    required this.isCompleted,
    required this.notificationId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['note_id'] = Variable<String>(noteId);
    map['trigger_at'] = Variable<DateTime>(triggerAt);
    map['label'] = Variable<String>(label);
    map['is_completed'] = Variable<bool>(isCompleted);
    map['notification_id'] = Variable<int>(notificationId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  EchoScheduleCompanion toCompanion(bool nullToAbsent) {
    return EchoScheduleCompanion(
      id: Value(id),
      noteId: Value(noteId),
      triggerAt: Value(triggerAt),
      label: Value(label),
      isCompleted: Value(isCompleted),
      notificationId: Value(notificationId),
      createdAt: Value(createdAt),
    );
  }

  factory EchoScheduleData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EchoScheduleData(
      id: serializer.fromJson<String>(json['id']),
      noteId: serializer.fromJson<String>(json['noteId']),
      triggerAt: serializer.fromJson<DateTime>(json['triggerAt']),
      label: serializer.fromJson<String>(json['label']),
      isCompleted: serializer.fromJson<bool>(json['isCompleted']),
      notificationId: serializer.fromJson<int>(json['notificationId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'noteId': serializer.toJson<String>(noteId),
      'triggerAt': serializer.toJson<DateTime>(triggerAt),
      'label': serializer.toJson<String>(label),
      'isCompleted': serializer.toJson<bool>(isCompleted),
      'notificationId': serializer.toJson<int>(notificationId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  EchoScheduleData copyWith({
    String? id,
    String? noteId,
    DateTime? triggerAt,
    String? label,
    bool? isCompleted,
    int? notificationId,
    DateTime? createdAt,
  }) => EchoScheduleData(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    triggerAt: triggerAt ?? this.triggerAt,
    label: label ?? this.label,
    isCompleted: isCompleted ?? this.isCompleted,
    notificationId: notificationId ?? this.notificationId,
    createdAt: createdAt ?? this.createdAt,
  );
  EchoScheduleData copyWithCompanion(EchoScheduleCompanion data) {
    return EchoScheduleData(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      triggerAt: data.triggerAt.present ? data.triggerAt.value : this.triggerAt,
      label: data.label.present ? data.label.value : this.label,
      isCompleted: data.isCompleted.present
          ? data.isCompleted.value
          : this.isCompleted,
      notificationId: data.notificationId.present
          ? data.notificationId.value
          : this.notificationId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EchoScheduleData(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('triggerAt: $triggerAt, ')
          ..write('label: $label, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('notificationId: $notificationId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    noteId,
    triggerAt,
    label,
    isCompleted,
    notificationId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EchoScheduleData &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.triggerAt == this.triggerAt &&
          other.label == this.label &&
          other.isCompleted == this.isCompleted &&
          other.notificationId == this.notificationId &&
          other.createdAt == this.createdAt);
}

class EchoScheduleCompanion extends UpdateCompanion<EchoScheduleData> {
  final Value<String> id;
  final Value<String> noteId;
  final Value<DateTime> triggerAt;
  final Value<String> label;
  final Value<bool> isCompleted;
  final Value<int> notificationId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const EchoScheduleCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.triggerAt = const Value.absent(),
    this.label = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.notificationId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EchoScheduleCompanion.insert({
    required String id,
    required String noteId,
    required DateTime triggerAt,
    this.label = const Value.absent(),
    this.isCompleted = const Value.absent(),
    this.notificationId = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       noteId = Value(noteId),
       triggerAt = Value(triggerAt),
       createdAt = Value(createdAt);
  static Insertable<EchoScheduleData> custom({
    Expression<String>? id,
    Expression<String>? noteId,
    Expression<DateTime>? triggerAt,
    Expression<String>? label,
    Expression<bool>? isCompleted,
    Expression<int>? notificationId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (triggerAt != null) 'trigger_at': triggerAt,
      if (label != null) 'label': label,
      if (isCompleted != null) 'is_completed': isCompleted,
      if (notificationId != null) 'notification_id': notificationId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EchoScheduleCompanion copyWith({
    Value<String>? id,
    Value<String>? noteId,
    Value<DateTime>? triggerAt,
    Value<String>? label,
    Value<bool>? isCompleted,
    Value<int>? notificationId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return EchoScheduleCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      triggerAt: triggerAt ?? this.triggerAt,
      label: label ?? this.label,
      isCompleted: isCompleted ?? this.isCompleted,
      notificationId: notificationId ?? this.notificationId,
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
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (triggerAt.present) {
      map['trigger_at'] = Variable<DateTime>(triggerAt.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (isCompleted.present) {
      map['is_completed'] = Variable<bool>(isCompleted.value);
    }
    if (notificationId.present) {
      map['notification_id'] = Variable<int>(notificationId.value);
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
    return (StringBuffer('EchoScheduleCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('triggerAt: $triggerAt, ')
          ..write('label: $label, ')
          ..write('isCompleted: $isCompleted, ')
          ..write('notificationId: $notificationId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DraftRecoveryTable extends DraftRecovery
    with TableInfo<$DraftRecoveryTable, DraftRecoveryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DraftRecoveryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _contentMeta = const VerificationMeta(
    'content',
  );
  @override
  late final GeneratedColumn<String> content = GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _cursorOffsetMeta = const VerificationMeta(
    'cursorOffset',
  );
  @override
  late final GeneratedColumn<int> cursorOffset = GeneratedColumn<int>(
    'cursor_offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _scrollOffsetMeta = const VerificationMeta(
    'scrollOffset',
  );
  @override
  late final GeneratedColumn<double> scrollOffset = GeneratedColumn<double>(
    'scroll_offset',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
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
  List<GeneratedColumn> get $columns => [
    noteId,
    title,
    content,
    cursorOffset,
    scrollOffset,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'draft_recovery';
  @override
  VerificationContext validateIntegrity(
    Insertable<DraftRecoveryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    }
    if (data.containsKey('cursor_offset')) {
      context.handle(
        _cursorOffsetMeta,
        cursorOffset.isAcceptableOrUnknown(
          data['cursor_offset']!,
          _cursorOffsetMeta,
        ),
      );
    }
    if (data.containsKey('scroll_offset')) {
      context.handle(
        _scrollOffsetMeta,
        scrollOffset.isAcceptableOrUnknown(
          data['scroll_offset']!,
          _scrollOffsetMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {noteId};
  @override
  DraftRecoveryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DraftRecoveryData(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      content: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      cursorOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cursor_offset'],
      )!,
      scrollOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scroll_offset'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DraftRecoveryTable createAlias(String alias) {
    return $DraftRecoveryTable(attachedDatabase, alias);
  }
}

class DraftRecoveryData extends DataClass
    implements Insertable<DraftRecoveryData> {
  final String noteId;
  final String title;
  final String content;
  final int cursorOffset;
  final double scrollOffset;
  final DateTime updatedAt;
  const DraftRecoveryData({
    required this.noteId,
    required this.title,
    required this.content,
    required this.cursorOffset,
    required this.scrollOffset,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<String>(noteId);
    map['title'] = Variable<String>(title);
    map['content'] = Variable<String>(content);
    map['cursor_offset'] = Variable<int>(cursorOffset);
    map['scroll_offset'] = Variable<double>(scrollOffset);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DraftRecoveryCompanion toCompanion(bool nullToAbsent) {
    return DraftRecoveryCompanion(
      noteId: Value(noteId),
      title: Value(title),
      content: Value(content),
      cursorOffset: Value(cursorOffset),
      scrollOffset: Value(scrollOffset),
      updatedAt: Value(updatedAt),
    );
  }

  factory DraftRecoveryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DraftRecoveryData(
      noteId: serializer.fromJson<String>(json['noteId']),
      title: serializer.fromJson<String>(json['title']),
      content: serializer.fromJson<String>(json['content']),
      cursorOffset: serializer.fromJson<int>(json['cursorOffset']),
      scrollOffset: serializer.fromJson<double>(json['scrollOffset']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<String>(noteId),
      'title': serializer.toJson<String>(title),
      'content': serializer.toJson<String>(content),
      'cursorOffset': serializer.toJson<int>(cursorOffset),
      'scrollOffset': serializer.toJson<double>(scrollOffset),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DraftRecoveryData copyWith({
    String? noteId,
    String? title,
    String? content,
    int? cursorOffset,
    double? scrollOffset,
    DateTime? updatedAt,
  }) => DraftRecoveryData(
    noteId: noteId ?? this.noteId,
    title: title ?? this.title,
    content: content ?? this.content,
    cursorOffset: cursorOffset ?? this.cursorOffset,
    scrollOffset: scrollOffset ?? this.scrollOffset,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DraftRecoveryData copyWithCompanion(DraftRecoveryCompanion data) {
    return DraftRecoveryData(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      title: data.title.present ? data.title.value : this.title,
      content: data.content.present ? data.content.value : this.content,
      cursorOffset: data.cursorOffset.present
          ? data.cursorOffset.value
          : this.cursorOffset,
      scrollOffset: data.scrollOffset.present
          ? data.scrollOffset.value
          : this.scrollOffset,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DraftRecoveryData(')
          ..write('noteId: $noteId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('cursorOffset: $cursorOffset, ')
          ..write('scrollOffset: $scrollOffset, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    noteId,
    title,
    content,
    cursorOffset,
    scrollOffset,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DraftRecoveryData &&
          other.noteId == this.noteId &&
          other.title == this.title &&
          other.content == this.content &&
          other.cursorOffset == this.cursorOffset &&
          other.scrollOffset == this.scrollOffset &&
          other.updatedAt == this.updatedAt);
}

class DraftRecoveryCompanion extends UpdateCompanion<DraftRecoveryData> {
  final Value<String> noteId;
  final Value<String> title;
  final Value<String> content;
  final Value<int> cursorOffset;
  final Value<double> scrollOffset;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DraftRecoveryCompanion({
    this.noteId = const Value.absent(),
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.cursorOffset = const Value.absent(),
    this.scrollOffset = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DraftRecoveryCompanion.insert({
    required String noteId,
    this.title = const Value.absent(),
    this.content = const Value.absent(),
    this.cursorOffset = const Value.absent(),
    this.scrollOffset = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       updatedAt = Value(updatedAt);
  static Insertable<DraftRecoveryData> custom({
    Expression<String>? noteId,
    Expression<String>? title,
    Expression<String>? content,
    Expression<int>? cursorOffset,
    Expression<double>? scrollOffset,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (cursorOffset != null) 'cursor_offset': cursorOffset,
      if (scrollOffset != null) 'scroll_offset': scrollOffset,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DraftRecoveryCompanion copyWith({
    Value<String>? noteId,
    Value<String>? title,
    Value<String>? content,
    Value<int>? cursorOffset,
    Value<double>? scrollOffset,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DraftRecoveryCompanion(
      noteId: noteId ?? this.noteId,
      title: title ?? this.title,
      content: content ?? this.content,
      cursorOffset: cursorOffset ?? this.cursorOffset,
      scrollOffset: scrollOffset ?? this.scrollOffset,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (content.present) {
      map['content'] = Variable<String>(content.value);
    }
    if (cursorOffset.present) {
      map['cursor_offset'] = Variable<int>(cursorOffset.value);
    }
    if (scrollOffset.present) {
      map['scroll_offset'] = Variable<double>(scrollOffset.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DraftRecoveryCompanion(')
          ..write('noteId: $noteId, ')
          ..write('title: $title, ')
          ..write('content: $content, ')
          ..write('cursorOffset: $cursorOffset, ')
          ..write('scrollOffset: $scrollOffset, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomThemesTable extends CustomThemes
    with TableInfo<$CustomThemesTable, CustomTheme> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomThemesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _isBuiltInMeta = const VerificationMeta(
    'isBuiltIn',
  );
  @override
  late final GeneratedColumn<bool> isBuiltIn = GeneratedColumn<bool>(
    'is_built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_built_in" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDarkMeta = const VerificationMeta('isDark');
  @override
  late final GeneratedColumn<bool> isDark = GeneratedColumn<bool>(
    'is_dark',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dark" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _primaryBgMeta = const VerificationMeta(
    'primaryBg',
  );
  @override
  late final GeneratedColumn<int> primaryBg = GeneratedColumn<int>(
    'primary_bg',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondaryBgMeta = const VerificationMeta(
    'secondaryBg',
  );
  @override
  late final GeneratedColumn<int> secondaryBg = GeneratedColumn<int>(
    'secondary_bg',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardBgMeta = const VerificationMeta('cardBg');
  @override
  late final GeneratedColumn<int> cardBg = GeneratedColumn<int>(
    'card_bg',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryAccentMeta = const VerificationMeta(
    'primaryAccent',
  );
  @override
  late final GeneratedColumn<int> primaryAccent = GeneratedColumn<int>(
    'primary_accent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondaryAccentMeta = const VerificationMeta(
    'secondaryAccent',
  );
  @override
  late final GeneratedColumn<int> secondaryAccent = GeneratedColumn<int>(
    'secondary_accent',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mutedPinkMeta = const VerificationMeta(
    'mutedPink',
  );
  @override
  late final GeneratedColumn<int> mutedPink = GeneratedColumn<int>(
    'muted_pink',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _warmBrownMeta = const VerificationMeta(
    'warmBrown',
  );
  @override
  late final GeneratedColumn<int> warmBrown = GeneratedColumn<int>(
    'warm_brown',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryTextMeta = const VerificationMeta(
    'primaryText',
  );
  @override
  late final GeneratedColumn<int> primaryText = GeneratedColumn<int>(
    'primary_text',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secondaryTextMeta = const VerificationMeta(
    'secondaryText',
  );
  @override
  late final GeneratedColumn<int> secondaryText = GeneratedColumn<int>(
    'secondary_text',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _borderColorMeta = const VerificationMeta(
    'borderColor',
  );
  @override
  late final GeneratedColumn<int> borderColor = GeneratedColumn<int>(
    'border_color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _highlightColorMeta = const VerificationMeta(
    'highlightColor',
  );
  @override
  late final GeneratedColumn<int> highlightColor = GeneratedColumn<int>(
    'highlight_color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fontFamilyHeadingMeta = const VerificationMeta(
    'fontFamilyHeading',
  );
  @override
  late final GeneratedColumn<String> fontFamilyHeading =
      GeneratedColumn<String>(
        'font_family_heading',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('serif'),
      );
  static const VerificationMeta _fontFamilyBodyMeta = const VerificationMeta(
    'fontFamilyBody',
  );
  @override
  late final GeneratedColumn<String> fontFamilyBody = GeneratedColumn<String>(
    'font_family_body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('sans-serif'),
  );
  static const VerificationMeta _backgroundImagePathMeta =
      const VerificationMeta('backgroundImagePath');
  @override
  late final GeneratedColumn<String> backgroundImagePath =
      GeneratedColumn<String>(
        'background_image_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _backgroundOpacityMeta = const VerificationMeta(
    'backgroundOpacity',
  );
  @override
  late final GeneratedColumn<double> backgroundOpacity =
      GeneratedColumn<double>(
        'background_opacity',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.15),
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
  List<GeneratedColumn> get $columns => [
    id,
    name,
    isBuiltIn,
    isDark,
    primaryBg,
    secondaryBg,
    cardBg,
    primaryAccent,
    secondaryAccent,
    mutedPink,
    warmBrown,
    primaryText,
    secondaryText,
    borderColor,
    highlightColor,
    fontFamilyHeading,
    fontFamilyBody,
    backgroundImagePath,
    backgroundOpacity,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_themes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomTheme> instance, {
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
    if (data.containsKey('is_built_in')) {
      context.handle(
        _isBuiltInMeta,
        isBuiltIn.isAcceptableOrUnknown(data['is_built_in']!, _isBuiltInMeta),
      );
    }
    if (data.containsKey('is_dark')) {
      context.handle(
        _isDarkMeta,
        isDark.isAcceptableOrUnknown(data['is_dark']!, _isDarkMeta),
      );
    }
    if (data.containsKey('primary_bg')) {
      context.handle(
        _primaryBgMeta,
        primaryBg.isAcceptableOrUnknown(data['primary_bg']!, _primaryBgMeta),
      );
    } else if (isInserting) {
      context.missing(_primaryBgMeta);
    }
    if (data.containsKey('secondary_bg')) {
      context.handle(
        _secondaryBgMeta,
        secondaryBg.isAcceptableOrUnknown(
          data['secondary_bg']!,
          _secondaryBgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_secondaryBgMeta);
    }
    if (data.containsKey('card_bg')) {
      context.handle(
        _cardBgMeta,
        cardBg.isAcceptableOrUnknown(data['card_bg']!, _cardBgMeta),
      );
    } else if (isInserting) {
      context.missing(_cardBgMeta);
    }
    if (data.containsKey('primary_accent')) {
      context.handle(
        _primaryAccentMeta,
        primaryAccent.isAcceptableOrUnknown(
          data['primary_accent']!,
          _primaryAccentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryAccentMeta);
    }
    if (data.containsKey('secondary_accent')) {
      context.handle(
        _secondaryAccentMeta,
        secondaryAccent.isAcceptableOrUnknown(
          data['secondary_accent']!,
          _secondaryAccentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_secondaryAccentMeta);
    }
    if (data.containsKey('muted_pink')) {
      context.handle(
        _mutedPinkMeta,
        mutedPink.isAcceptableOrUnknown(data['muted_pink']!, _mutedPinkMeta),
      );
    } else if (isInserting) {
      context.missing(_mutedPinkMeta);
    }
    if (data.containsKey('warm_brown')) {
      context.handle(
        _warmBrownMeta,
        warmBrown.isAcceptableOrUnknown(data['warm_brown']!, _warmBrownMeta),
      );
    } else if (isInserting) {
      context.missing(_warmBrownMeta);
    }
    if (data.containsKey('primary_text')) {
      context.handle(
        _primaryTextMeta,
        primaryText.isAcceptableOrUnknown(
          data['primary_text']!,
          _primaryTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryTextMeta);
    }
    if (data.containsKey('secondary_text')) {
      context.handle(
        _secondaryTextMeta,
        secondaryText.isAcceptableOrUnknown(
          data['secondary_text']!,
          _secondaryTextMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_secondaryTextMeta);
    }
    if (data.containsKey('border_color')) {
      context.handle(
        _borderColorMeta,
        borderColor.isAcceptableOrUnknown(
          data['border_color']!,
          _borderColorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_borderColorMeta);
    }
    if (data.containsKey('highlight_color')) {
      context.handle(
        _highlightColorMeta,
        highlightColor.isAcceptableOrUnknown(
          data['highlight_color']!,
          _highlightColorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_highlightColorMeta);
    }
    if (data.containsKey('font_family_heading')) {
      context.handle(
        _fontFamilyHeadingMeta,
        fontFamilyHeading.isAcceptableOrUnknown(
          data['font_family_heading']!,
          _fontFamilyHeadingMeta,
        ),
      );
    }
    if (data.containsKey('font_family_body')) {
      context.handle(
        _fontFamilyBodyMeta,
        fontFamilyBody.isAcceptableOrUnknown(
          data['font_family_body']!,
          _fontFamilyBodyMeta,
        ),
      );
    }
    if (data.containsKey('background_image_path')) {
      context.handle(
        _backgroundImagePathMeta,
        backgroundImagePath.isAcceptableOrUnknown(
          data['background_image_path']!,
          _backgroundImagePathMeta,
        ),
      );
    }
    if (data.containsKey('background_opacity')) {
      context.handle(
        _backgroundOpacityMeta,
        backgroundOpacity.isAcceptableOrUnknown(
          data['background_opacity']!,
          _backgroundOpacityMeta,
        ),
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
  CustomTheme map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomTheme(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isBuiltIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_built_in'],
      )!,
      isDark: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dark'],
      )!,
      primaryBg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}primary_bg'],
      )!,
      secondaryBg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}secondary_bg'],
      )!,
      cardBg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_bg'],
      )!,
      primaryAccent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}primary_accent'],
      )!,
      secondaryAccent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}secondary_accent'],
      )!,
      mutedPink: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}muted_pink'],
      )!,
      warmBrown: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}warm_brown'],
      )!,
      primaryText: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}primary_text'],
      )!,
      secondaryText: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}secondary_text'],
      )!,
      borderColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}border_color'],
      )!,
      highlightColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}highlight_color'],
      )!,
      fontFamilyHeading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}font_family_heading'],
      )!,
      fontFamilyBody: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}font_family_body'],
      )!,
      backgroundImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}background_image_path'],
      ),
      backgroundOpacity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}background_opacity'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CustomThemesTable createAlias(String alias) {
    return $CustomThemesTable(attachedDatabase, alias);
  }
}

class CustomTheme extends DataClass implements Insertable<CustomTheme> {
  final String id;
  final String name;
  final bool isBuiltIn;
  final bool isDark;
  final int primaryBg;
  final int secondaryBg;
  final int cardBg;
  final int primaryAccent;
  final int secondaryAccent;
  final int mutedPink;
  final int warmBrown;
  final int primaryText;
  final int secondaryText;
  final int borderColor;
  final int highlightColor;
  final String fontFamilyHeading;
  final String fontFamilyBody;
  final String? backgroundImagePath;
  final double backgroundOpacity;
  final DateTime createdAt;
  final DateTime updatedAt;
  const CustomTheme({
    required this.id,
    required this.name,
    required this.isBuiltIn,
    required this.isDark,
    required this.primaryBg,
    required this.secondaryBg,
    required this.cardBg,
    required this.primaryAccent,
    required this.secondaryAccent,
    required this.mutedPink,
    required this.warmBrown,
    required this.primaryText,
    required this.secondaryText,
    required this.borderColor,
    required this.highlightColor,
    required this.fontFamilyHeading,
    required this.fontFamilyBody,
    this.backgroundImagePath,
    required this.backgroundOpacity,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['is_built_in'] = Variable<bool>(isBuiltIn);
    map['is_dark'] = Variable<bool>(isDark);
    map['primary_bg'] = Variable<int>(primaryBg);
    map['secondary_bg'] = Variable<int>(secondaryBg);
    map['card_bg'] = Variable<int>(cardBg);
    map['primary_accent'] = Variable<int>(primaryAccent);
    map['secondary_accent'] = Variable<int>(secondaryAccent);
    map['muted_pink'] = Variable<int>(mutedPink);
    map['warm_brown'] = Variable<int>(warmBrown);
    map['primary_text'] = Variable<int>(primaryText);
    map['secondary_text'] = Variable<int>(secondaryText);
    map['border_color'] = Variable<int>(borderColor);
    map['highlight_color'] = Variable<int>(highlightColor);
    map['font_family_heading'] = Variable<String>(fontFamilyHeading);
    map['font_family_body'] = Variable<String>(fontFamilyBody);
    if (!nullToAbsent || backgroundImagePath != null) {
      map['background_image_path'] = Variable<String>(backgroundImagePath);
    }
    map['background_opacity'] = Variable<double>(backgroundOpacity);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CustomThemesCompanion toCompanion(bool nullToAbsent) {
    return CustomThemesCompanion(
      id: Value(id),
      name: Value(name),
      isBuiltIn: Value(isBuiltIn),
      isDark: Value(isDark),
      primaryBg: Value(primaryBg),
      secondaryBg: Value(secondaryBg),
      cardBg: Value(cardBg),
      primaryAccent: Value(primaryAccent),
      secondaryAccent: Value(secondaryAccent),
      mutedPink: Value(mutedPink),
      warmBrown: Value(warmBrown),
      primaryText: Value(primaryText),
      secondaryText: Value(secondaryText),
      borderColor: Value(borderColor),
      highlightColor: Value(highlightColor),
      fontFamilyHeading: Value(fontFamilyHeading),
      fontFamilyBody: Value(fontFamilyBody),
      backgroundImagePath: backgroundImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(backgroundImagePath),
      backgroundOpacity: Value(backgroundOpacity),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory CustomTheme.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomTheme(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isBuiltIn: serializer.fromJson<bool>(json['isBuiltIn']),
      isDark: serializer.fromJson<bool>(json['isDark']),
      primaryBg: serializer.fromJson<int>(json['primaryBg']),
      secondaryBg: serializer.fromJson<int>(json['secondaryBg']),
      cardBg: serializer.fromJson<int>(json['cardBg']),
      primaryAccent: serializer.fromJson<int>(json['primaryAccent']),
      secondaryAccent: serializer.fromJson<int>(json['secondaryAccent']),
      mutedPink: serializer.fromJson<int>(json['mutedPink']),
      warmBrown: serializer.fromJson<int>(json['warmBrown']),
      primaryText: serializer.fromJson<int>(json['primaryText']),
      secondaryText: serializer.fromJson<int>(json['secondaryText']),
      borderColor: serializer.fromJson<int>(json['borderColor']),
      highlightColor: serializer.fromJson<int>(json['highlightColor']),
      fontFamilyHeading: serializer.fromJson<String>(json['fontFamilyHeading']),
      fontFamilyBody: serializer.fromJson<String>(json['fontFamilyBody']),
      backgroundImagePath: serializer.fromJson<String?>(
        json['backgroundImagePath'],
      ),
      backgroundOpacity: serializer.fromJson<double>(json['backgroundOpacity']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'isBuiltIn': serializer.toJson<bool>(isBuiltIn),
      'isDark': serializer.toJson<bool>(isDark),
      'primaryBg': serializer.toJson<int>(primaryBg),
      'secondaryBg': serializer.toJson<int>(secondaryBg),
      'cardBg': serializer.toJson<int>(cardBg),
      'primaryAccent': serializer.toJson<int>(primaryAccent),
      'secondaryAccent': serializer.toJson<int>(secondaryAccent),
      'mutedPink': serializer.toJson<int>(mutedPink),
      'warmBrown': serializer.toJson<int>(warmBrown),
      'primaryText': serializer.toJson<int>(primaryText),
      'secondaryText': serializer.toJson<int>(secondaryText),
      'borderColor': serializer.toJson<int>(borderColor),
      'highlightColor': serializer.toJson<int>(highlightColor),
      'fontFamilyHeading': serializer.toJson<String>(fontFamilyHeading),
      'fontFamilyBody': serializer.toJson<String>(fontFamilyBody),
      'backgroundImagePath': serializer.toJson<String?>(backgroundImagePath),
      'backgroundOpacity': serializer.toJson<double>(backgroundOpacity),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CustomTheme copyWith({
    String? id,
    String? name,
    bool? isBuiltIn,
    bool? isDark,
    int? primaryBg,
    int? secondaryBg,
    int? cardBg,
    int? primaryAccent,
    int? secondaryAccent,
    int? mutedPink,
    int? warmBrown,
    int? primaryText,
    int? secondaryText,
    int? borderColor,
    int? highlightColor,
    String? fontFamilyHeading,
    String? fontFamilyBody,
    Value<String?> backgroundImagePath = const Value.absent(),
    double? backgroundOpacity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => CustomTheme(
    id: id ?? this.id,
    name: name ?? this.name,
    isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    isDark: isDark ?? this.isDark,
    primaryBg: primaryBg ?? this.primaryBg,
    secondaryBg: secondaryBg ?? this.secondaryBg,
    cardBg: cardBg ?? this.cardBg,
    primaryAccent: primaryAccent ?? this.primaryAccent,
    secondaryAccent: secondaryAccent ?? this.secondaryAccent,
    mutedPink: mutedPink ?? this.mutedPink,
    warmBrown: warmBrown ?? this.warmBrown,
    primaryText: primaryText ?? this.primaryText,
    secondaryText: secondaryText ?? this.secondaryText,
    borderColor: borderColor ?? this.borderColor,
    highlightColor: highlightColor ?? this.highlightColor,
    fontFamilyHeading: fontFamilyHeading ?? this.fontFamilyHeading,
    fontFamilyBody: fontFamilyBody ?? this.fontFamilyBody,
    backgroundImagePath: backgroundImagePath.present
        ? backgroundImagePath.value
        : this.backgroundImagePath,
    backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CustomTheme copyWithCompanion(CustomThemesCompanion data) {
    return CustomTheme(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isBuiltIn: data.isBuiltIn.present ? data.isBuiltIn.value : this.isBuiltIn,
      isDark: data.isDark.present ? data.isDark.value : this.isDark,
      primaryBg: data.primaryBg.present ? data.primaryBg.value : this.primaryBg,
      secondaryBg: data.secondaryBg.present
          ? data.secondaryBg.value
          : this.secondaryBg,
      cardBg: data.cardBg.present ? data.cardBg.value : this.cardBg,
      primaryAccent: data.primaryAccent.present
          ? data.primaryAccent.value
          : this.primaryAccent,
      secondaryAccent: data.secondaryAccent.present
          ? data.secondaryAccent.value
          : this.secondaryAccent,
      mutedPink: data.mutedPink.present ? data.mutedPink.value : this.mutedPink,
      warmBrown: data.warmBrown.present ? data.warmBrown.value : this.warmBrown,
      primaryText: data.primaryText.present
          ? data.primaryText.value
          : this.primaryText,
      secondaryText: data.secondaryText.present
          ? data.secondaryText.value
          : this.secondaryText,
      borderColor: data.borderColor.present
          ? data.borderColor.value
          : this.borderColor,
      highlightColor: data.highlightColor.present
          ? data.highlightColor.value
          : this.highlightColor,
      fontFamilyHeading: data.fontFamilyHeading.present
          ? data.fontFamilyHeading.value
          : this.fontFamilyHeading,
      fontFamilyBody: data.fontFamilyBody.present
          ? data.fontFamilyBody.value
          : this.fontFamilyBody,
      backgroundImagePath: data.backgroundImagePath.present
          ? data.backgroundImagePath.value
          : this.backgroundImagePath,
      backgroundOpacity: data.backgroundOpacity.present
          ? data.backgroundOpacity.value
          : this.backgroundOpacity,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomTheme(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('isDark: $isDark, ')
          ..write('primaryBg: $primaryBg, ')
          ..write('secondaryBg: $secondaryBg, ')
          ..write('cardBg: $cardBg, ')
          ..write('primaryAccent: $primaryAccent, ')
          ..write('secondaryAccent: $secondaryAccent, ')
          ..write('mutedPink: $mutedPink, ')
          ..write('warmBrown: $warmBrown, ')
          ..write('primaryText: $primaryText, ')
          ..write('secondaryText: $secondaryText, ')
          ..write('borderColor: $borderColor, ')
          ..write('highlightColor: $highlightColor, ')
          ..write('fontFamilyHeading: $fontFamilyHeading, ')
          ..write('fontFamilyBody: $fontFamilyBody, ')
          ..write('backgroundImagePath: $backgroundImagePath, ')
          ..write('backgroundOpacity: $backgroundOpacity, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    isBuiltIn,
    isDark,
    primaryBg,
    secondaryBg,
    cardBg,
    primaryAccent,
    secondaryAccent,
    mutedPink,
    warmBrown,
    primaryText,
    secondaryText,
    borderColor,
    highlightColor,
    fontFamilyHeading,
    fontFamilyBody,
    backgroundImagePath,
    backgroundOpacity,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomTheme &&
          other.id == this.id &&
          other.name == this.name &&
          other.isBuiltIn == this.isBuiltIn &&
          other.isDark == this.isDark &&
          other.primaryBg == this.primaryBg &&
          other.secondaryBg == this.secondaryBg &&
          other.cardBg == this.cardBg &&
          other.primaryAccent == this.primaryAccent &&
          other.secondaryAccent == this.secondaryAccent &&
          other.mutedPink == this.mutedPink &&
          other.warmBrown == this.warmBrown &&
          other.primaryText == this.primaryText &&
          other.secondaryText == this.secondaryText &&
          other.borderColor == this.borderColor &&
          other.highlightColor == this.highlightColor &&
          other.fontFamilyHeading == this.fontFamilyHeading &&
          other.fontFamilyBody == this.fontFamilyBody &&
          other.backgroundImagePath == this.backgroundImagePath &&
          other.backgroundOpacity == this.backgroundOpacity &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class CustomThemesCompanion extends UpdateCompanion<CustomTheme> {
  final Value<String> id;
  final Value<String> name;
  final Value<bool> isBuiltIn;
  final Value<bool> isDark;
  final Value<int> primaryBg;
  final Value<int> secondaryBg;
  final Value<int> cardBg;
  final Value<int> primaryAccent;
  final Value<int> secondaryAccent;
  final Value<int> mutedPink;
  final Value<int> warmBrown;
  final Value<int> primaryText;
  final Value<int> secondaryText;
  final Value<int> borderColor;
  final Value<int> highlightColor;
  final Value<String> fontFamilyHeading;
  final Value<String> fontFamilyBody;
  final Value<String?> backgroundImagePath;
  final Value<double> backgroundOpacity;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CustomThemesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isBuiltIn = const Value.absent(),
    this.isDark = const Value.absent(),
    this.primaryBg = const Value.absent(),
    this.secondaryBg = const Value.absent(),
    this.cardBg = const Value.absent(),
    this.primaryAccent = const Value.absent(),
    this.secondaryAccent = const Value.absent(),
    this.mutedPink = const Value.absent(),
    this.warmBrown = const Value.absent(),
    this.primaryText = const Value.absent(),
    this.secondaryText = const Value.absent(),
    this.borderColor = const Value.absent(),
    this.highlightColor = const Value.absent(),
    this.fontFamilyHeading = const Value.absent(),
    this.fontFamilyBody = const Value.absent(),
    this.backgroundImagePath = const Value.absent(),
    this.backgroundOpacity = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomThemesCompanion.insert({
    required String id,
    required String name,
    this.isBuiltIn = const Value.absent(),
    this.isDark = const Value.absent(),
    required int primaryBg,
    required int secondaryBg,
    required int cardBg,
    required int primaryAccent,
    required int secondaryAccent,
    required int mutedPink,
    required int warmBrown,
    required int primaryText,
    required int secondaryText,
    required int borderColor,
    required int highlightColor,
    this.fontFamilyHeading = const Value.absent(),
    this.fontFamilyBody = const Value.absent(),
    this.backgroundImagePath = const Value.absent(),
    this.backgroundOpacity = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       primaryBg = Value(primaryBg),
       secondaryBg = Value(secondaryBg),
       cardBg = Value(cardBg),
       primaryAccent = Value(primaryAccent),
       secondaryAccent = Value(secondaryAccent),
       mutedPink = Value(mutedPink),
       warmBrown = Value(warmBrown),
       primaryText = Value(primaryText),
       secondaryText = Value(secondaryText),
       borderColor = Value(borderColor),
       highlightColor = Value(highlightColor),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<CustomTheme> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? isBuiltIn,
    Expression<bool>? isDark,
    Expression<int>? primaryBg,
    Expression<int>? secondaryBg,
    Expression<int>? cardBg,
    Expression<int>? primaryAccent,
    Expression<int>? secondaryAccent,
    Expression<int>? mutedPink,
    Expression<int>? warmBrown,
    Expression<int>? primaryText,
    Expression<int>? secondaryText,
    Expression<int>? borderColor,
    Expression<int>? highlightColor,
    Expression<String>? fontFamilyHeading,
    Expression<String>? fontFamilyBody,
    Expression<String>? backgroundImagePath,
    Expression<double>? backgroundOpacity,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isBuiltIn != null) 'is_built_in': isBuiltIn,
      if (isDark != null) 'is_dark': isDark,
      if (primaryBg != null) 'primary_bg': primaryBg,
      if (secondaryBg != null) 'secondary_bg': secondaryBg,
      if (cardBg != null) 'card_bg': cardBg,
      if (primaryAccent != null) 'primary_accent': primaryAccent,
      if (secondaryAccent != null) 'secondary_accent': secondaryAccent,
      if (mutedPink != null) 'muted_pink': mutedPink,
      if (warmBrown != null) 'warm_brown': warmBrown,
      if (primaryText != null) 'primary_text': primaryText,
      if (secondaryText != null) 'secondary_text': secondaryText,
      if (borderColor != null) 'border_color': borderColor,
      if (highlightColor != null) 'highlight_color': highlightColor,
      if (fontFamilyHeading != null) 'font_family_heading': fontFamilyHeading,
      if (fontFamilyBody != null) 'font_family_body': fontFamilyBody,
      if (backgroundImagePath != null)
        'background_image_path': backgroundImagePath,
      if (backgroundOpacity != null) 'background_opacity': backgroundOpacity,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomThemesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<bool>? isBuiltIn,
    Value<bool>? isDark,
    Value<int>? primaryBg,
    Value<int>? secondaryBg,
    Value<int>? cardBg,
    Value<int>? primaryAccent,
    Value<int>? secondaryAccent,
    Value<int>? mutedPink,
    Value<int>? warmBrown,
    Value<int>? primaryText,
    Value<int>? secondaryText,
    Value<int>? borderColor,
    Value<int>? highlightColor,
    Value<String>? fontFamilyHeading,
    Value<String>? fontFamilyBody,
    Value<String?>? backgroundImagePath,
    Value<double>? backgroundOpacity,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CustomThemesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      isDark: isDark ?? this.isDark,
      primaryBg: primaryBg ?? this.primaryBg,
      secondaryBg: secondaryBg ?? this.secondaryBg,
      cardBg: cardBg ?? this.cardBg,
      primaryAccent: primaryAccent ?? this.primaryAccent,
      secondaryAccent: secondaryAccent ?? this.secondaryAccent,
      mutedPink: mutedPink ?? this.mutedPink,
      warmBrown: warmBrown ?? this.warmBrown,
      primaryText: primaryText ?? this.primaryText,
      secondaryText: secondaryText ?? this.secondaryText,
      borderColor: borderColor ?? this.borderColor,
      highlightColor: highlightColor ?? this.highlightColor,
      fontFamilyHeading: fontFamilyHeading ?? this.fontFamilyHeading,
      fontFamilyBody: fontFamilyBody ?? this.fontFamilyBody,
      backgroundImagePath: backgroundImagePath ?? this.backgroundImagePath,
      backgroundOpacity: backgroundOpacity ?? this.backgroundOpacity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (isBuiltIn.present) {
      map['is_built_in'] = Variable<bool>(isBuiltIn.value);
    }
    if (isDark.present) {
      map['is_dark'] = Variable<bool>(isDark.value);
    }
    if (primaryBg.present) {
      map['primary_bg'] = Variable<int>(primaryBg.value);
    }
    if (secondaryBg.present) {
      map['secondary_bg'] = Variable<int>(secondaryBg.value);
    }
    if (cardBg.present) {
      map['card_bg'] = Variable<int>(cardBg.value);
    }
    if (primaryAccent.present) {
      map['primary_accent'] = Variable<int>(primaryAccent.value);
    }
    if (secondaryAccent.present) {
      map['secondary_accent'] = Variable<int>(secondaryAccent.value);
    }
    if (mutedPink.present) {
      map['muted_pink'] = Variable<int>(mutedPink.value);
    }
    if (warmBrown.present) {
      map['warm_brown'] = Variable<int>(warmBrown.value);
    }
    if (primaryText.present) {
      map['primary_text'] = Variable<int>(primaryText.value);
    }
    if (secondaryText.present) {
      map['secondary_text'] = Variable<int>(secondaryText.value);
    }
    if (borderColor.present) {
      map['border_color'] = Variable<int>(borderColor.value);
    }
    if (highlightColor.present) {
      map['highlight_color'] = Variable<int>(highlightColor.value);
    }
    if (fontFamilyHeading.present) {
      map['font_family_heading'] = Variable<String>(fontFamilyHeading.value);
    }
    if (fontFamilyBody.present) {
      map['font_family_body'] = Variable<String>(fontFamilyBody.value);
    }
    if (backgroundImagePath.present) {
      map['background_image_path'] = Variable<String>(
        backgroundImagePath.value,
      );
    }
    if (backgroundOpacity.present) {
      map['background_opacity'] = Variable<double>(backgroundOpacity.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomThemesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isBuiltIn: $isBuiltIn, ')
          ..write('isDark: $isDark, ')
          ..write('primaryBg: $primaryBg, ')
          ..write('secondaryBg: $secondaryBg, ')
          ..write('cardBg: $cardBg, ')
          ..write('primaryAccent: $primaryAccent, ')
          ..write('secondaryAccent: $secondaryAccent, ')
          ..write('mutedPink: $mutedPink, ')
          ..write('warmBrown: $warmBrown, ')
          ..write('primaryText: $primaryText, ')
          ..write('secondaryText: $secondaryText, ')
          ..write('borderColor: $borderColor, ')
          ..write('highlightColor: $highlightColor, ')
          ..write('fontFamilyHeading: $fontFamilyHeading, ')
          ..write('fontFamilyBody: $fontFamilyBody, ')
          ..write('backgroundImagePath: $backgroundImagePath, ')
          ..write('backgroundOpacity: $backgroundOpacity, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserPreferencesTable extends UserPreferences
    with TableInfo<$UserPreferencesTable, UserPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesTable(this.attachedDatabase, [this._alias]);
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
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserPreference> instance, {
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  UserPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreference(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserPreferencesTable createAlias(String alias) {
    return $UserPreferencesTable(attachedDatabase, alias);
  }
}

class UserPreference extends DataClass implements Insertable<UserPreference> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const UserPreference({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserPreferencesCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreference(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserPreference copyWith({String? key, String? value, DateTime? updatedAt}) =>
      UserPreference(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  UserPreference copyWithCompanion(UserPreferencesCompanion data) {
    return UserPreference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreference(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreference &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class UserPreferencesCompanion extends UpdateCompanion<UserPreference> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserPreferencesCompanion.insert({
    required String key,
    required String value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<UserPreference> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserPreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserPreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteAppearancesTable extends NoteAppearances
    with TableInfo<$NoteAppearancesTable, NoteAppearance> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteAppearancesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _backgroundImagePathMeta =
      const VerificationMeta('backgroundImagePath');
  @override
  late final GeneratedColumn<String> backgroundImagePath =
      GeneratedColumn<String>(
        'background_image_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _displayModeMeta = const VerificationMeta(
    'displayMode',
  );
  @override
  late final GeneratedColumn<String> displayMode = GeneratedColumn<String>(
    'display_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cover'),
  );
  static const VerificationMeta _placementModeMeta = const VerificationMeta(
    'placementMode',
  );
  @override
  late final GeneratedColumn<String> placementMode = GeneratedColumn<String>(
    'placement_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('full_note'),
  );
  static const VerificationMeta _opacityMeta = const VerificationMeta(
    'opacity',
  );
  @override
  late final GeneratedColumn<double> opacity = GeneratedColumn<double>(
    'opacity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.35),
  );
  static const VerificationMeta _brightnessMeta = const VerificationMeta(
    'brightness',
  );
  @override
  late final GeneratedColumn<double> brightness = GeneratedColumn<double>(
    'brightness',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _blurMeta = const VerificationMeta('blur');
  @override
  late final GeneratedColumn<double> blur = GeneratedColumn<double>(
    'blur',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _saturationMeta = const VerificationMeta(
    'saturation',
  );
  @override
  late final GeneratedColumn<double> saturation = GeneratedColumn<double>(
    'saturation',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _scaleMeta = const VerificationMeta('scale');
  @override
  late final GeneratedColumn<double> scale = GeneratedColumn<double>(
    'scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _offsetXMeta = const VerificationMeta(
    'offsetX',
  );
  @override
  late final GeneratedColumn<double> offsetX = GeneratedColumn<double>(
    'offset_x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _offsetYMeta = const VerificationMeta(
    'offsetY',
  );
  @override
  late final GeneratedColumn<double> offsetY = GeneratedColumn<double>(
    'offset_y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _alignmentMeta = const VerificationMeta(
    'alignment',
  );
  @override
  late final GeneratedColumn<String> alignment = GeneratedColumn<String>(
    'alignment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('center'),
  );
  static const VerificationMeta _overlayColorMeta = const VerificationMeta(
    'overlayColor',
  );
  @override
  late final GeneratedColumn<int> overlayColor = GeneratedColumn<int>(
    'overlay_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _overlayOpacityMeta = const VerificationMeta(
    'overlayOpacity',
  );
  @override
  late final GeneratedColumn<double> overlayOpacity = GeneratedColumn<double>(
    'overlay_opacity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _textColorMeta = const VerificationMeta(
    'textColor',
  );
  @override
  late final GeneratedColumn<int> textColor = GeneratedColumn<int>(
    'text_color',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textSurfaceOpacityMeta =
      const VerificationMeta('textSurfaceOpacity');
  @override
  late final GeneratedColumn<double> textSurfaceOpacity =
      GeneratedColumn<double>(
        'text_surface_opacity',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.0),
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
  List<GeneratedColumn> get $columns => [
    noteId,
    backgroundImagePath,
    displayMode,
    placementMode,
    opacity,
    brightness,
    blur,
    saturation,
    scale,
    offsetX,
    offsetY,
    alignment,
    overlayColor,
    overlayOpacity,
    textColor,
    textSurfaceOpacity,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_appearances';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteAppearance> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('background_image_path')) {
      context.handle(
        _backgroundImagePathMeta,
        backgroundImagePath.isAcceptableOrUnknown(
          data['background_image_path']!,
          _backgroundImagePathMeta,
        ),
      );
    }
    if (data.containsKey('display_mode')) {
      context.handle(
        _displayModeMeta,
        displayMode.isAcceptableOrUnknown(
          data['display_mode']!,
          _displayModeMeta,
        ),
      );
    }
    if (data.containsKey('placement_mode')) {
      context.handle(
        _placementModeMeta,
        placementMode.isAcceptableOrUnknown(
          data['placement_mode']!,
          _placementModeMeta,
        ),
      );
    }
    if (data.containsKey('opacity')) {
      context.handle(
        _opacityMeta,
        opacity.isAcceptableOrUnknown(data['opacity']!, _opacityMeta),
      );
    }
    if (data.containsKey('brightness')) {
      context.handle(
        _brightnessMeta,
        brightness.isAcceptableOrUnknown(data['brightness']!, _brightnessMeta),
      );
    }
    if (data.containsKey('blur')) {
      context.handle(
        _blurMeta,
        blur.isAcceptableOrUnknown(data['blur']!, _blurMeta),
      );
    }
    if (data.containsKey('saturation')) {
      context.handle(
        _saturationMeta,
        saturation.isAcceptableOrUnknown(data['saturation']!, _saturationMeta),
      );
    }
    if (data.containsKey('scale')) {
      context.handle(
        _scaleMeta,
        scale.isAcceptableOrUnknown(data['scale']!, _scaleMeta),
      );
    }
    if (data.containsKey('offset_x')) {
      context.handle(
        _offsetXMeta,
        offsetX.isAcceptableOrUnknown(data['offset_x']!, _offsetXMeta),
      );
    }
    if (data.containsKey('offset_y')) {
      context.handle(
        _offsetYMeta,
        offsetY.isAcceptableOrUnknown(data['offset_y']!, _offsetYMeta),
      );
    }
    if (data.containsKey('alignment')) {
      context.handle(
        _alignmentMeta,
        alignment.isAcceptableOrUnknown(data['alignment']!, _alignmentMeta),
      );
    }
    if (data.containsKey('overlay_color')) {
      context.handle(
        _overlayColorMeta,
        overlayColor.isAcceptableOrUnknown(
          data['overlay_color']!,
          _overlayColorMeta,
        ),
      );
    }
    if (data.containsKey('overlay_opacity')) {
      context.handle(
        _overlayOpacityMeta,
        overlayOpacity.isAcceptableOrUnknown(
          data['overlay_opacity']!,
          _overlayOpacityMeta,
        ),
      );
    }
    if (data.containsKey('text_color')) {
      context.handle(
        _textColorMeta,
        textColor.isAcceptableOrUnknown(data['text_color']!, _textColorMeta),
      );
    }
    if (data.containsKey('text_surface_opacity')) {
      context.handle(
        _textSurfaceOpacityMeta,
        textSurfaceOpacity.isAcceptableOrUnknown(
          data['text_surface_opacity']!,
          _textSurfaceOpacityMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {noteId};
  @override
  NoteAppearance map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteAppearance(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      backgroundImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}background_image_path'],
      ),
      displayMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_mode'],
      )!,
      placementMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}placement_mode'],
      )!,
      opacity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}opacity'],
      )!,
      brightness: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}brightness'],
      )!,
      blur: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}blur'],
      )!,
      saturation: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}saturation'],
      )!,
      scale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}scale'],
      )!,
      offsetX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}offset_x'],
      )!,
      offsetY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}offset_y'],
      )!,
      alignment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alignment'],
      )!,
      overlayColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}overlay_color'],
      ),
      overlayOpacity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}overlay_opacity'],
      )!,
      textColor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}text_color'],
      ),
      textSurfaceOpacity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}text_surface_opacity'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NoteAppearancesTable createAlias(String alias) {
    return $NoteAppearancesTable(attachedDatabase, alias);
  }
}

class NoteAppearance extends DataClass implements Insertable<NoteAppearance> {
  final String noteId;
  final String? backgroundImagePath;

  /// cover | contain | stretch | original
  final String displayMode;

  /// full_note | journal_page
  final String placementMode;
  final double opacity;
  final double brightness;
  final double blur;
  final double saturation;
  final double scale;
  final double offsetX;
  final double offsetY;
  final String alignment;
  final int? overlayColor;
  final double overlayOpacity;
  final int? textColor;
  final double textSurfaceOpacity;
  final DateTime updatedAt;
  const NoteAppearance({
    required this.noteId,
    this.backgroundImagePath,
    required this.displayMode,
    required this.placementMode,
    required this.opacity,
    required this.brightness,
    required this.blur,
    required this.saturation,
    required this.scale,
    required this.offsetX,
    required this.offsetY,
    required this.alignment,
    this.overlayColor,
    required this.overlayOpacity,
    this.textColor,
    required this.textSurfaceOpacity,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<String>(noteId);
    if (!nullToAbsent || backgroundImagePath != null) {
      map['background_image_path'] = Variable<String>(backgroundImagePath);
    }
    map['display_mode'] = Variable<String>(displayMode);
    map['placement_mode'] = Variable<String>(placementMode);
    map['opacity'] = Variable<double>(opacity);
    map['brightness'] = Variable<double>(brightness);
    map['blur'] = Variable<double>(blur);
    map['saturation'] = Variable<double>(saturation);
    map['scale'] = Variable<double>(scale);
    map['offset_x'] = Variable<double>(offsetX);
    map['offset_y'] = Variable<double>(offsetY);
    map['alignment'] = Variable<String>(alignment);
    if (!nullToAbsent || overlayColor != null) {
      map['overlay_color'] = Variable<int>(overlayColor);
    }
    map['overlay_opacity'] = Variable<double>(overlayOpacity);
    if (!nullToAbsent || textColor != null) {
      map['text_color'] = Variable<int>(textColor);
    }
    map['text_surface_opacity'] = Variable<double>(textSurfaceOpacity);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NoteAppearancesCompanion toCompanion(bool nullToAbsent) {
    return NoteAppearancesCompanion(
      noteId: Value(noteId),
      backgroundImagePath: backgroundImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(backgroundImagePath),
      displayMode: Value(displayMode),
      placementMode: Value(placementMode),
      opacity: Value(opacity),
      brightness: Value(brightness),
      blur: Value(blur),
      saturation: Value(saturation),
      scale: Value(scale),
      offsetX: Value(offsetX),
      offsetY: Value(offsetY),
      alignment: Value(alignment),
      overlayColor: overlayColor == null && nullToAbsent
          ? const Value.absent()
          : Value(overlayColor),
      overlayOpacity: Value(overlayOpacity),
      textColor: textColor == null && nullToAbsent
          ? const Value.absent()
          : Value(textColor),
      textSurfaceOpacity: Value(textSurfaceOpacity),
      updatedAt: Value(updatedAt),
    );
  }

  factory NoteAppearance.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteAppearance(
      noteId: serializer.fromJson<String>(json['noteId']),
      backgroundImagePath: serializer.fromJson<String?>(
        json['backgroundImagePath'],
      ),
      displayMode: serializer.fromJson<String>(json['displayMode']),
      placementMode: serializer.fromJson<String>(json['placementMode']),
      opacity: serializer.fromJson<double>(json['opacity']),
      brightness: serializer.fromJson<double>(json['brightness']),
      blur: serializer.fromJson<double>(json['blur']),
      saturation: serializer.fromJson<double>(json['saturation']),
      scale: serializer.fromJson<double>(json['scale']),
      offsetX: serializer.fromJson<double>(json['offsetX']),
      offsetY: serializer.fromJson<double>(json['offsetY']),
      alignment: serializer.fromJson<String>(json['alignment']),
      overlayColor: serializer.fromJson<int?>(json['overlayColor']),
      overlayOpacity: serializer.fromJson<double>(json['overlayOpacity']),
      textColor: serializer.fromJson<int?>(json['textColor']),
      textSurfaceOpacity: serializer.fromJson<double>(
        json['textSurfaceOpacity'],
      ),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<String>(noteId),
      'backgroundImagePath': serializer.toJson<String?>(backgroundImagePath),
      'displayMode': serializer.toJson<String>(displayMode),
      'placementMode': serializer.toJson<String>(placementMode),
      'opacity': serializer.toJson<double>(opacity),
      'brightness': serializer.toJson<double>(brightness),
      'blur': serializer.toJson<double>(blur),
      'saturation': serializer.toJson<double>(saturation),
      'scale': serializer.toJson<double>(scale),
      'offsetX': serializer.toJson<double>(offsetX),
      'offsetY': serializer.toJson<double>(offsetY),
      'alignment': serializer.toJson<String>(alignment),
      'overlayColor': serializer.toJson<int?>(overlayColor),
      'overlayOpacity': serializer.toJson<double>(overlayOpacity),
      'textColor': serializer.toJson<int?>(textColor),
      'textSurfaceOpacity': serializer.toJson<double>(textSurfaceOpacity),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NoteAppearance copyWith({
    String? noteId,
    Value<String?> backgroundImagePath = const Value.absent(),
    String? displayMode,
    String? placementMode,
    double? opacity,
    double? brightness,
    double? blur,
    double? saturation,
    double? scale,
    double? offsetX,
    double? offsetY,
    String? alignment,
    Value<int?> overlayColor = const Value.absent(),
    double? overlayOpacity,
    Value<int?> textColor = const Value.absent(),
    double? textSurfaceOpacity,
    DateTime? updatedAt,
  }) => NoteAppearance(
    noteId: noteId ?? this.noteId,
    backgroundImagePath: backgroundImagePath.present
        ? backgroundImagePath.value
        : this.backgroundImagePath,
    displayMode: displayMode ?? this.displayMode,
    placementMode: placementMode ?? this.placementMode,
    opacity: opacity ?? this.opacity,
    brightness: brightness ?? this.brightness,
    blur: blur ?? this.blur,
    saturation: saturation ?? this.saturation,
    scale: scale ?? this.scale,
    offsetX: offsetX ?? this.offsetX,
    offsetY: offsetY ?? this.offsetY,
    alignment: alignment ?? this.alignment,
    overlayColor: overlayColor.present ? overlayColor.value : this.overlayColor,
    overlayOpacity: overlayOpacity ?? this.overlayOpacity,
    textColor: textColor.present ? textColor.value : this.textColor,
    textSurfaceOpacity: textSurfaceOpacity ?? this.textSurfaceOpacity,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NoteAppearance copyWithCompanion(NoteAppearancesCompanion data) {
    return NoteAppearance(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      backgroundImagePath: data.backgroundImagePath.present
          ? data.backgroundImagePath.value
          : this.backgroundImagePath,
      displayMode: data.displayMode.present
          ? data.displayMode.value
          : this.displayMode,
      placementMode: data.placementMode.present
          ? data.placementMode.value
          : this.placementMode,
      opacity: data.opacity.present ? data.opacity.value : this.opacity,
      brightness: data.brightness.present
          ? data.brightness.value
          : this.brightness,
      blur: data.blur.present ? data.blur.value : this.blur,
      saturation: data.saturation.present
          ? data.saturation.value
          : this.saturation,
      scale: data.scale.present ? data.scale.value : this.scale,
      offsetX: data.offsetX.present ? data.offsetX.value : this.offsetX,
      offsetY: data.offsetY.present ? data.offsetY.value : this.offsetY,
      alignment: data.alignment.present ? data.alignment.value : this.alignment,
      overlayColor: data.overlayColor.present
          ? data.overlayColor.value
          : this.overlayColor,
      overlayOpacity: data.overlayOpacity.present
          ? data.overlayOpacity.value
          : this.overlayOpacity,
      textColor: data.textColor.present ? data.textColor.value : this.textColor,
      textSurfaceOpacity: data.textSurfaceOpacity.present
          ? data.textSurfaceOpacity.value
          : this.textSurfaceOpacity,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteAppearance(')
          ..write('noteId: $noteId, ')
          ..write('backgroundImagePath: $backgroundImagePath, ')
          ..write('displayMode: $displayMode, ')
          ..write('placementMode: $placementMode, ')
          ..write('opacity: $opacity, ')
          ..write('brightness: $brightness, ')
          ..write('blur: $blur, ')
          ..write('saturation: $saturation, ')
          ..write('scale: $scale, ')
          ..write('offsetX: $offsetX, ')
          ..write('offsetY: $offsetY, ')
          ..write('alignment: $alignment, ')
          ..write('overlayColor: $overlayColor, ')
          ..write('overlayOpacity: $overlayOpacity, ')
          ..write('textColor: $textColor, ')
          ..write('textSurfaceOpacity: $textSurfaceOpacity, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    noteId,
    backgroundImagePath,
    displayMode,
    placementMode,
    opacity,
    brightness,
    blur,
    saturation,
    scale,
    offsetX,
    offsetY,
    alignment,
    overlayColor,
    overlayOpacity,
    textColor,
    textSurfaceOpacity,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteAppearance &&
          other.noteId == this.noteId &&
          other.backgroundImagePath == this.backgroundImagePath &&
          other.displayMode == this.displayMode &&
          other.placementMode == this.placementMode &&
          other.opacity == this.opacity &&
          other.brightness == this.brightness &&
          other.blur == this.blur &&
          other.saturation == this.saturation &&
          other.scale == this.scale &&
          other.offsetX == this.offsetX &&
          other.offsetY == this.offsetY &&
          other.alignment == this.alignment &&
          other.overlayColor == this.overlayColor &&
          other.overlayOpacity == this.overlayOpacity &&
          other.textColor == this.textColor &&
          other.textSurfaceOpacity == this.textSurfaceOpacity &&
          other.updatedAt == this.updatedAt);
}

class NoteAppearancesCompanion extends UpdateCompanion<NoteAppearance> {
  final Value<String> noteId;
  final Value<String?> backgroundImagePath;
  final Value<String> displayMode;
  final Value<String> placementMode;
  final Value<double> opacity;
  final Value<double> brightness;
  final Value<double> blur;
  final Value<double> saturation;
  final Value<double> scale;
  final Value<double> offsetX;
  final Value<double> offsetY;
  final Value<String> alignment;
  final Value<int?> overlayColor;
  final Value<double> overlayOpacity;
  final Value<int?> textColor;
  final Value<double> textSurfaceOpacity;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NoteAppearancesCompanion({
    this.noteId = const Value.absent(),
    this.backgroundImagePath = const Value.absent(),
    this.displayMode = const Value.absent(),
    this.placementMode = const Value.absent(),
    this.opacity = const Value.absent(),
    this.brightness = const Value.absent(),
    this.blur = const Value.absent(),
    this.saturation = const Value.absent(),
    this.scale = const Value.absent(),
    this.offsetX = const Value.absent(),
    this.offsetY = const Value.absent(),
    this.alignment = const Value.absent(),
    this.overlayColor = const Value.absent(),
    this.overlayOpacity = const Value.absent(),
    this.textColor = const Value.absent(),
    this.textSurfaceOpacity = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteAppearancesCompanion.insert({
    required String noteId,
    this.backgroundImagePath = const Value.absent(),
    this.displayMode = const Value.absent(),
    this.placementMode = const Value.absent(),
    this.opacity = const Value.absent(),
    this.brightness = const Value.absent(),
    this.blur = const Value.absent(),
    this.saturation = const Value.absent(),
    this.scale = const Value.absent(),
    this.offsetX = const Value.absent(),
    this.offsetY = const Value.absent(),
    this.alignment = const Value.absent(),
    this.overlayColor = const Value.absent(),
    this.overlayOpacity = const Value.absent(),
    this.textColor = const Value.absent(),
    this.textSurfaceOpacity = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       updatedAt = Value(updatedAt);
  static Insertable<NoteAppearance> custom({
    Expression<String>? noteId,
    Expression<String>? backgroundImagePath,
    Expression<String>? displayMode,
    Expression<String>? placementMode,
    Expression<double>? opacity,
    Expression<double>? brightness,
    Expression<double>? blur,
    Expression<double>? saturation,
    Expression<double>? scale,
    Expression<double>? offsetX,
    Expression<double>? offsetY,
    Expression<String>? alignment,
    Expression<int>? overlayColor,
    Expression<double>? overlayOpacity,
    Expression<int>? textColor,
    Expression<double>? textSurfaceOpacity,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (backgroundImagePath != null)
        'background_image_path': backgroundImagePath,
      if (displayMode != null) 'display_mode': displayMode,
      if (placementMode != null) 'placement_mode': placementMode,
      if (opacity != null) 'opacity': opacity,
      if (brightness != null) 'brightness': brightness,
      if (blur != null) 'blur': blur,
      if (saturation != null) 'saturation': saturation,
      if (scale != null) 'scale': scale,
      if (offsetX != null) 'offset_x': offsetX,
      if (offsetY != null) 'offset_y': offsetY,
      if (alignment != null) 'alignment': alignment,
      if (overlayColor != null) 'overlay_color': overlayColor,
      if (overlayOpacity != null) 'overlay_opacity': overlayOpacity,
      if (textColor != null) 'text_color': textColor,
      if (textSurfaceOpacity != null)
        'text_surface_opacity': textSurfaceOpacity,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteAppearancesCompanion copyWith({
    Value<String>? noteId,
    Value<String?>? backgroundImagePath,
    Value<String>? displayMode,
    Value<String>? placementMode,
    Value<double>? opacity,
    Value<double>? brightness,
    Value<double>? blur,
    Value<double>? saturation,
    Value<double>? scale,
    Value<double>? offsetX,
    Value<double>? offsetY,
    Value<String>? alignment,
    Value<int?>? overlayColor,
    Value<double>? overlayOpacity,
    Value<int?>? textColor,
    Value<double>? textSurfaceOpacity,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return NoteAppearancesCompanion(
      noteId: noteId ?? this.noteId,
      backgroundImagePath: backgroundImagePath ?? this.backgroundImagePath,
      displayMode: displayMode ?? this.displayMode,
      placementMode: placementMode ?? this.placementMode,
      opacity: opacity ?? this.opacity,
      brightness: brightness ?? this.brightness,
      blur: blur ?? this.blur,
      saturation: saturation ?? this.saturation,
      scale: scale ?? this.scale,
      offsetX: offsetX ?? this.offsetX,
      offsetY: offsetY ?? this.offsetY,
      alignment: alignment ?? this.alignment,
      overlayColor: overlayColor ?? this.overlayColor,
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
      textColor: textColor ?? this.textColor,
      textSurfaceOpacity: textSurfaceOpacity ?? this.textSurfaceOpacity,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (backgroundImagePath.present) {
      map['background_image_path'] = Variable<String>(
        backgroundImagePath.value,
      );
    }
    if (displayMode.present) {
      map['display_mode'] = Variable<String>(displayMode.value);
    }
    if (placementMode.present) {
      map['placement_mode'] = Variable<String>(placementMode.value);
    }
    if (opacity.present) {
      map['opacity'] = Variable<double>(opacity.value);
    }
    if (brightness.present) {
      map['brightness'] = Variable<double>(brightness.value);
    }
    if (blur.present) {
      map['blur'] = Variable<double>(blur.value);
    }
    if (saturation.present) {
      map['saturation'] = Variable<double>(saturation.value);
    }
    if (scale.present) {
      map['scale'] = Variable<double>(scale.value);
    }
    if (offsetX.present) {
      map['offset_x'] = Variable<double>(offsetX.value);
    }
    if (offsetY.present) {
      map['offset_y'] = Variable<double>(offsetY.value);
    }
    if (alignment.present) {
      map['alignment'] = Variable<String>(alignment.value);
    }
    if (overlayColor.present) {
      map['overlay_color'] = Variable<int>(overlayColor.value);
    }
    if (overlayOpacity.present) {
      map['overlay_opacity'] = Variable<double>(overlayOpacity.value);
    }
    if (textColor.present) {
      map['text_color'] = Variable<int>(textColor.value);
    }
    if (textSurfaceOpacity.present) {
      map['text_surface_opacity'] = Variable<double>(textSurfaceOpacity.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteAppearancesCompanion(')
          ..write('noteId: $noteId, ')
          ..write('backgroundImagePath: $backgroundImagePath, ')
          ..write('displayMode: $displayMode, ')
          ..write('placementMode: $placementMode, ')
          ..write('opacity: $opacity, ')
          ..write('brightness: $brightness, ')
          ..write('blur: $blur, ')
          ..write('saturation: $saturation, ')
          ..write('scale: $scale, ')
          ..write('offsetX: $offsetX, ')
          ..write('offsetY: $offsetY, ')
          ..write('alignment: $alignment, ')
          ..write('overlayColor: $overlayColor, ')
          ..write('overlayOpacity: $overlayOpacity, ')
          ..write('textColor: $textColor, ')
          ..write('textSurfaceOpacity: $textSurfaceOpacity, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteTypographiesTable extends NoteTypographies
    with TableInfo<$NoteTypographiesTable, NoteTypography> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteTypographiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<String> noteId = GeneratedColumn<String>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleFontIdMeta = const VerificationMeta(
    'titleFontId',
  );
  @override
  late final GeneratedColumn<String> titleFontId = GeneratedColumn<String>(
    'title_font_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('libre_baskerville'),
  );
  static const VerificationMeta _bodyFontIdMeta = const VerificationMeta(
    'bodyFontId',
  );
  @override
  late final GeneratedColumn<String> bodyFontId = GeneratedColumn<String>(
    'body_font_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('inter'),
  );
  static const VerificationMeta _fontSizeMeta = const VerificationMeta(
    'fontSize',
  );
  @override
  late final GeneratedColumn<double> fontSize = GeneratedColumn<double>(
    'font_size',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(16.0),
  );
  static const VerificationMeta _fontWeightMeta = const VerificationMeta(
    'fontWeight',
  );
  @override
  late final GeneratedColumn<int> fontWeight = GeneratedColumn<int>(
    'font_weight',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(400),
  );
  static const VerificationMeta _lineSpacingMeta = const VerificationMeta(
    'lineSpacing',
  );
  @override
  late final GeneratedColumn<double> lineSpacing = GeneratedColumn<double>(
    'line_spacing',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.6),
  );
  static const VerificationMeta _letterSpacingMeta = const VerificationMeta(
    'letterSpacing',
  );
  @override
  late final GeneratedColumn<double> letterSpacing = GeneratedColumn<double>(
    'letter_spacing',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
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
  List<GeneratedColumn> get $columns => [
    noteId,
    titleFontId,
    bodyFontId,
    fontSize,
    fontWeight,
    lineSpacing,
    letterSpacing,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_typographies';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteTypography> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('title_font_id')) {
      context.handle(
        _titleFontIdMeta,
        titleFontId.isAcceptableOrUnknown(
          data['title_font_id']!,
          _titleFontIdMeta,
        ),
      );
    }
    if (data.containsKey('body_font_id')) {
      context.handle(
        _bodyFontIdMeta,
        bodyFontId.isAcceptableOrUnknown(
          data['body_font_id']!,
          _bodyFontIdMeta,
        ),
      );
    }
    if (data.containsKey('font_size')) {
      context.handle(
        _fontSizeMeta,
        fontSize.isAcceptableOrUnknown(data['font_size']!, _fontSizeMeta),
      );
    }
    if (data.containsKey('font_weight')) {
      context.handle(
        _fontWeightMeta,
        fontWeight.isAcceptableOrUnknown(data['font_weight']!, _fontWeightMeta),
      );
    }
    if (data.containsKey('line_spacing')) {
      context.handle(
        _lineSpacingMeta,
        lineSpacing.isAcceptableOrUnknown(
          data['line_spacing']!,
          _lineSpacingMeta,
        ),
      );
    }
    if (data.containsKey('letter_spacing')) {
      context.handle(
        _letterSpacingMeta,
        letterSpacing.isAcceptableOrUnknown(
          data['letter_spacing']!,
          _letterSpacingMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {noteId};
  @override
  NoteTypography map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteTypography(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note_id'],
      )!,
      titleFontId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title_font_id'],
      )!,
      bodyFontId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body_font_id'],
      )!,
      fontSize: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}font_size'],
      )!,
      fontWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}font_weight'],
      )!,
      lineSpacing: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}line_spacing'],
      )!,
      letterSpacing: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}letter_spacing'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $NoteTypographiesTable createAlias(String alias) {
    return $NoteTypographiesTable(attachedDatabase, alias);
  }
}

class NoteTypography extends DataClass implements Insertable<NoteTypography> {
  final String noteId;
  final String titleFontId;
  final String bodyFontId;
  final double fontSize;
  final int fontWeight;
  final double lineSpacing;
  final double letterSpacing;
  final DateTime updatedAt;
  const NoteTypography({
    required this.noteId,
    required this.titleFontId,
    required this.bodyFontId,
    required this.fontSize,
    required this.fontWeight,
    required this.lineSpacing,
    required this.letterSpacing,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<String>(noteId);
    map['title_font_id'] = Variable<String>(titleFontId);
    map['body_font_id'] = Variable<String>(bodyFontId);
    map['font_size'] = Variable<double>(fontSize);
    map['font_weight'] = Variable<int>(fontWeight);
    map['line_spacing'] = Variable<double>(lineSpacing);
    map['letter_spacing'] = Variable<double>(letterSpacing);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  NoteTypographiesCompanion toCompanion(bool nullToAbsent) {
    return NoteTypographiesCompanion(
      noteId: Value(noteId),
      titleFontId: Value(titleFontId),
      bodyFontId: Value(bodyFontId),
      fontSize: Value(fontSize),
      fontWeight: Value(fontWeight),
      lineSpacing: Value(lineSpacing),
      letterSpacing: Value(letterSpacing),
      updatedAt: Value(updatedAt),
    );
  }

  factory NoteTypography.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteTypography(
      noteId: serializer.fromJson<String>(json['noteId']),
      titleFontId: serializer.fromJson<String>(json['titleFontId']),
      bodyFontId: serializer.fromJson<String>(json['bodyFontId']),
      fontSize: serializer.fromJson<double>(json['fontSize']),
      fontWeight: serializer.fromJson<int>(json['fontWeight']),
      lineSpacing: serializer.fromJson<double>(json['lineSpacing']),
      letterSpacing: serializer.fromJson<double>(json['letterSpacing']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<String>(noteId),
      'titleFontId': serializer.toJson<String>(titleFontId),
      'bodyFontId': serializer.toJson<String>(bodyFontId),
      'fontSize': serializer.toJson<double>(fontSize),
      'fontWeight': serializer.toJson<int>(fontWeight),
      'lineSpacing': serializer.toJson<double>(lineSpacing),
      'letterSpacing': serializer.toJson<double>(letterSpacing),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  NoteTypography copyWith({
    String? noteId,
    String? titleFontId,
    String? bodyFontId,
    double? fontSize,
    int? fontWeight,
    double? lineSpacing,
    double? letterSpacing,
    DateTime? updatedAt,
  }) => NoteTypography(
    noteId: noteId ?? this.noteId,
    titleFontId: titleFontId ?? this.titleFontId,
    bodyFontId: bodyFontId ?? this.bodyFontId,
    fontSize: fontSize ?? this.fontSize,
    fontWeight: fontWeight ?? this.fontWeight,
    lineSpacing: lineSpacing ?? this.lineSpacing,
    letterSpacing: letterSpacing ?? this.letterSpacing,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  NoteTypography copyWithCompanion(NoteTypographiesCompanion data) {
    return NoteTypography(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      titleFontId: data.titleFontId.present
          ? data.titleFontId.value
          : this.titleFontId,
      bodyFontId: data.bodyFontId.present
          ? data.bodyFontId.value
          : this.bodyFontId,
      fontSize: data.fontSize.present ? data.fontSize.value : this.fontSize,
      fontWeight: data.fontWeight.present
          ? data.fontWeight.value
          : this.fontWeight,
      lineSpacing: data.lineSpacing.present
          ? data.lineSpacing.value
          : this.lineSpacing,
      letterSpacing: data.letterSpacing.present
          ? data.letterSpacing.value
          : this.letterSpacing,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteTypography(')
          ..write('noteId: $noteId, ')
          ..write('titleFontId: $titleFontId, ')
          ..write('bodyFontId: $bodyFontId, ')
          ..write('fontSize: $fontSize, ')
          ..write('fontWeight: $fontWeight, ')
          ..write('lineSpacing: $lineSpacing, ')
          ..write('letterSpacing: $letterSpacing, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    noteId,
    titleFontId,
    bodyFontId,
    fontSize,
    fontWeight,
    lineSpacing,
    letterSpacing,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteTypography &&
          other.noteId == this.noteId &&
          other.titleFontId == this.titleFontId &&
          other.bodyFontId == this.bodyFontId &&
          other.fontSize == this.fontSize &&
          other.fontWeight == this.fontWeight &&
          other.lineSpacing == this.lineSpacing &&
          other.letterSpacing == this.letterSpacing &&
          other.updatedAt == this.updatedAt);
}

class NoteTypographiesCompanion extends UpdateCompanion<NoteTypography> {
  final Value<String> noteId;
  final Value<String> titleFontId;
  final Value<String> bodyFontId;
  final Value<double> fontSize;
  final Value<int> fontWeight;
  final Value<double> lineSpacing;
  final Value<double> letterSpacing;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const NoteTypographiesCompanion({
    this.noteId = const Value.absent(),
    this.titleFontId = const Value.absent(),
    this.bodyFontId = const Value.absent(),
    this.fontSize = const Value.absent(),
    this.fontWeight = const Value.absent(),
    this.lineSpacing = const Value.absent(),
    this.letterSpacing = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteTypographiesCompanion.insert({
    required String noteId,
    this.titleFontId = const Value.absent(),
    this.bodyFontId = const Value.absent(),
    this.fontSize = const Value.absent(),
    this.fontWeight = const Value.absent(),
    this.lineSpacing = const Value.absent(),
    this.letterSpacing = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       updatedAt = Value(updatedAt);
  static Insertable<NoteTypography> custom({
    Expression<String>? noteId,
    Expression<String>? titleFontId,
    Expression<String>? bodyFontId,
    Expression<double>? fontSize,
    Expression<int>? fontWeight,
    Expression<double>? lineSpacing,
    Expression<double>? letterSpacing,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (titleFontId != null) 'title_font_id': titleFontId,
      if (bodyFontId != null) 'body_font_id': bodyFontId,
      if (fontSize != null) 'font_size': fontSize,
      if (fontWeight != null) 'font_weight': fontWeight,
      if (lineSpacing != null) 'line_spacing': lineSpacing,
      if (letterSpacing != null) 'letter_spacing': letterSpacing,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteTypographiesCompanion copyWith({
    Value<String>? noteId,
    Value<String>? titleFontId,
    Value<String>? bodyFontId,
    Value<double>? fontSize,
    Value<int>? fontWeight,
    Value<double>? lineSpacing,
    Value<double>? letterSpacing,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return NoteTypographiesCompanion(
      noteId: noteId ?? this.noteId,
      titleFontId: titleFontId ?? this.titleFontId,
      bodyFontId: bodyFontId ?? this.bodyFontId,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      lineSpacing: lineSpacing ?? this.lineSpacing,
      letterSpacing: letterSpacing ?? this.letterSpacing,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<String>(noteId.value);
    }
    if (titleFontId.present) {
      map['title_font_id'] = Variable<String>(titleFontId.value);
    }
    if (bodyFontId.present) {
      map['body_font_id'] = Variable<String>(bodyFontId.value);
    }
    if (fontSize.present) {
      map['font_size'] = Variable<double>(fontSize.value);
    }
    if (fontWeight.present) {
      map['font_weight'] = Variable<int>(fontWeight.value);
    }
    if (lineSpacing.present) {
      map['line_spacing'] = Variable<double>(lineSpacing.value);
    }
    if (letterSpacing.present) {
      map['letter_spacing'] = Variable<double>(letterSpacing.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteTypographiesCompanion(')
          ..write('noteId: $noteId, ')
          ..write('titleFontId: $titleFontId, ')
          ..write('bodyFontId: $bodyFontId, ')
          ..write('fontSize: $fontSize, ')
          ..write('fontWeight: $fontWeight, ')
          ..write('lineSpacing: $lineSpacing, ')
          ..write('letterSpacing: $letterSpacing, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WallpaperPresetsTable extends WallpaperPresets
    with TableInfo<$WallpaperPresetsTable, WallpaperPreset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WallpaperPresetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _layoutTypeMeta = const VerificationMeta(
    'layoutType',
  );
  @override
  late final GeneratedColumn<String> layoutType = GeneratedColumn<String>(
    'layout_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('cottagecore'),
  );
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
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
  List<GeneratedColumn> get $columns => [
    id,
    name,
    layoutType,
    configJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallpaper_presets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WallpaperPreset> instance, {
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
    if (data.containsKey('layout_type')) {
      context.handle(
        _layoutTypeMeta,
        layoutType.isAcceptableOrUnknown(data['layout_type']!, _layoutTypeMeta),
      );
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_configJsonMeta);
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
  WallpaperPreset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WallpaperPreset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      layoutType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}layout_type'],
      )!,
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $WallpaperPresetsTable createAlias(String alias) {
    return $WallpaperPresetsTable(attachedDatabase, alias);
  }
}

class WallpaperPreset extends DataClass implements Insertable<WallpaperPreset> {
  final String id;
  final String name;
  final String layoutType;
  final String configJson;
  final DateTime createdAt;
  const WallpaperPreset({
    required this.id,
    required this.name,
    required this.layoutType,
    required this.configJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['layout_type'] = Variable<String>(layoutType);
    map['config_json'] = Variable<String>(configJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WallpaperPresetsCompanion toCompanion(bool nullToAbsent) {
    return WallpaperPresetsCompanion(
      id: Value(id),
      name: Value(name),
      layoutType: Value(layoutType),
      configJson: Value(configJson),
      createdAt: Value(createdAt),
    );
  }

  factory WallpaperPreset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WallpaperPreset(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      layoutType: serializer.fromJson<String>(json['layoutType']),
      configJson: serializer.fromJson<String>(json['configJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'layoutType': serializer.toJson<String>(layoutType),
      'configJson': serializer.toJson<String>(configJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WallpaperPreset copyWith({
    String? id,
    String? name,
    String? layoutType,
    String? configJson,
    DateTime? createdAt,
  }) => WallpaperPreset(
    id: id ?? this.id,
    name: name ?? this.name,
    layoutType: layoutType ?? this.layoutType,
    configJson: configJson ?? this.configJson,
    createdAt: createdAt ?? this.createdAt,
  );
  WallpaperPreset copyWithCompanion(WallpaperPresetsCompanion data) {
    return WallpaperPreset(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      layoutType: data.layoutType.present
          ? data.layoutType.value
          : this.layoutType,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WallpaperPreset(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('layoutType: $layoutType, ')
          ..write('configJson: $configJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, layoutType, configJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WallpaperPreset &&
          other.id == this.id &&
          other.name == this.name &&
          other.layoutType == this.layoutType &&
          other.configJson == this.configJson &&
          other.createdAt == this.createdAt);
}

class WallpaperPresetsCompanion extends UpdateCompanion<WallpaperPreset> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> layoutType;
  final Value<String> configJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const WallpaperPresetsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.layoutType = const Value.absent(),
    this.configJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WallpaperPresetsCompanion.insert({
    required String id,
    required String name,
    this.layoutType = const Value.absent(),
    required String configJson,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       configJson = Value(configJson),
       createdAt = Value(createdAt);
  static Insertable<WallpaperPreset> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? layoutType,
    Expression<String>? configJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (layoutType != null) 'layout_type': layoutType,
      if (configJson != null) 'config_json': configJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WallpaperPresetsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? layoutType,
    Value<String>? configJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return WallpaperPresetsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      layoutType: layoutType ?? this.layoutType,
      configJson: configJson ?? this.configJson,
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
    if (layoutType.present) {
      map['layout_type'] = Variable<String>(layoutType.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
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
    return (StringBuffer('WallpaperPresetsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('layoutType: $layoutType, ')
          ..write('configJson: $configJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WallpaperProjectsTable extends WallpaperProjects
    with TableInfo<$WallpaperProjectsTable, WallpaperProject> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WallpaperProjectsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sourceNoteIdMeta = const VerificationMeta(
    'sourceNoteId',
  );
  @override
  late final GeneratedColumn<String> sourceNoteId = GeneratedColumn<String>(
    'source_note_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aspectPresetMeta = const VerificationMeta(
    'aspectPreset',
  );
  @override
  late final GeneratedColumn<String> aspectPreset = GeneratedColumn<String>(
    'aspect_preset',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('9:19.5'),
  );
  static const VerificationMeta _compositionJsonMeta = const VerificationMeta(
    'compositionJson',
  );
  @override
  late final GeneratedColumn<String> compositionJson = GeneratedColumn<String>(
    'composition_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbnailPathMeta = const VerificationMeta(
    'thumbnailPath',
  );
  @override
  late final GeneratedColumn<String> thumbnailPath = GeneratedColumn<String>(
    'thumbnail_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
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
  List<GeneratedColumn> get $columns => [
    id,
    name,
    sourceNoteId,
    aspectPreset,
    compositionJson,
    thumbnailPath,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'wallpaper_projects';
  @override
  VerificationContext validateIntegrity(
    Insertable<WallpaperProject> instance, {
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
    if (data.containsKey('source_note_id')) {
      context.handle(
        _sourceNoteIdMeta,
        sourceNoteId.isAcceptableOrUnknown(
          data['source_note_id']!,
          _sourceNoteIdMeta,
        ),
      );
    }
    if (data.containsKey('aspect_preset')) {
      context.handle(
        _aspectPresetMeta,
        aspectPreset.isAcceptableOrUnknown(
          data['aspect_preset']!,
          _aspectPresetMeta,
        ),
      );
    }
    if (data.containsKey('composition_json')) {
      context.handle(
        _compositionJsonMeta,
        compositionJson.isAcceptableOrUnknown(
          data['composition_json']!,
          _compositionJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_compositionJsonMeta);
    }
    if (data.containsKey('thumbnail_path')) {
      context.handle(
        _thumbnailPathMeta,
        thumbnailPath.isAcceptableOrUnknown(
          data['thumbnail_path']!,
          _thumbnailPathMeta,
        ),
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
  WallpaperProject map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WallpaperProject(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sourceNoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_note_id'],
      ),
      aspectPreset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}aspect_preset'],
      )!,
      compositionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}composition_json'],
      )!,
      thumbnailPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumbnail_path'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WallpaperProjectsTable createAlias(String alias) {
    return $WallpaperProjectsTable(attachedDatabase, alias);
  }
}

class WallpaperProject extends DataClass
    implements Insertable<WallpaperProject> {
  final String id;
  final String name;
  final String? sourceNoteId;
  final String aspectPreset;
  final String compositionJson;
  final String? thumbnailPath;
  final DateTime createdAt;
  final DateTime updatedAt;
  const WallpaperProject({
    required this.id,
    required this.name,
    this.sourceNoteId,
    required this.aspectPreset,
    required this.compositionJson,
    this.thumbnailPath,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || sourceNoteId != null) {
      map['source_note_id'] = Variable<String>(sourceNoteId);
    }
    map['aspect_preset'] = Variable<String>(aspectPreset);
    map['composition_json'] = Variable<String>(compositionJson);
    if (!nullToAbsent || thumbnailPath != null) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WallpaperProjectsCompanion toCompanion(bool nullToAbsent) {
    return WallpaperProjectsCompanion(
      id: Value(id),
      name: Value(name),
      sourceNoteId: sourceNoteId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceNoteId),
      aspectPreset: Value(aspectPreset),
      compositionJson: Value(compositionJson),
      thumbnailPath: thumbnailPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnailPath),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory WallpaperProject.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WallpaperProject(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sourceNoteId: serializer.fromJson<String?>(json['sourceNoteId']),
      aspectPreset: serializer.fromJson<String>(json['aspectPreset']),
      compositionJson: serializer.fromJson<String>(json['compositionJson']),
      thumbnailPath: serializer.fromJson<String?>(json['thumbnailPath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'sourceNoteId': serializer.toJson<String?>(sourceNoteId),
      'aspectPreset': serializer.toJson<String>(aspectPreset),
      'compositionJson': serializer.toJson<String>(compositionJson),
      'thumbnailPath': serializer.toJson<String?>(thumbnailPath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WallpaperProject copyWith({
    String? id,
    String? name,
    Value<String?> sourceNoteId = const Value.absent(),
    String? aspectPreset,
    String? compositionJson,
    Value<String?> thumbnailPath = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => WallpaperProject(
    id: id ?? this.id,
    name: name ?? this.name,
    sourceNoteId: sourceNoteId.present ? sourceNoteId.value : this.sourceNoteId,
    aspectPreset: aspectPreset ?? this.aspectPreset,
    compositionJson: compositionJson ?? this.compositionJson,
    thumbnailPath: thumbnailPath.present
        ? thumbnailPath.value
        : this.thumbnailPath,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WallpaperProject copyWithCompanion(WallpaperProjectsCompanion data) {
    return WallpaperProject(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sourceNoteId: data.sourceNoteId.present
          ? data.sourceNoteId.value
          : this.sourceNoteId,
      aspectPreset: data.aspectPreset.present
          ? data.aspectPreset.value
          : this.aspectPreset,
      compositionJson: data.compositionJson.present
          ? data.compositionJson.value
          : this.compositionJson,
      thumbnailPath: data.thumbnailPath.present
          ? data.thumbnailPath.value
          : this.thumbnailPath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WallpaperProject(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sourceNoteId: $sourceNoteId, ')
          ..write('aspectPreset: $aspectPreset, ')
          ..write('compositionJson: $compositionJson, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    sourceNoteId,
    aspectPreset,
    compositionJson,
    thumbnailPath,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WallpaperProject &&
          other.id == this.id &&
          other.name == this.name &&
          other.sourceNoteId == this.sourceNoteId &&
          other.aspectPreset == this.aspectPreset &&
          other.compositionJson == this.compositionJson &&
          other.thumbnailPath == this.thumbnailPath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class WallpaperProjectsCompanion extends UpdateCompanion<WallpaperProject> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> sourceNoteId;
  final Value<String> aspectPreset;
  final Value<String> compositionJson;
  final Value<String?> thumbnailPath;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WallpaperProjectsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sourceNoteId = const Value.absent(),
    this.aspectPreset = const Value.absent(),
    this.compositionJson = const Value.absent(),
    this.thumbnailPath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WallpaperProjectsCompanion.insert({
    required String id,
    required String name,
    this.sourceNoteId = const Value.absent(),
    this.aspectPreset = const Value.absent(),
    required String compositionJson,
    this.thumbnailPath = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       compositionJson = Value(compositionJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WallpaperProject> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? sourceNoteId,
    Expression<String>? aspectPreset,
    Expression<String>? compositionJson,
    Expression<String>? thumbnailPath,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sourceNoteId != null) 'source_note_id': sourceNoteId,
      if (aspectPreset != null) 'aspect_preset': aspectPreset,
      if (compositionJson != null) 'composition_json': compositionJson,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WallpaperProjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? sourceNoteId,
    Value<String>? aspectPreset,
    Value<String>? compositionJson,
    Value<String?>? thumbnailPath,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WallpaperProjectsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sourceNoteId: sourceNoteId ?? this.sourceNoteId,
      aspectPreset: aspectPreset ?? this.aspectPreset,
      compositionJson: compositionJson ?? this.compositionJson,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (sourceNoteId.present) {
      map['source_note_id'] = Variable<String>(sourceNoteId.value);
    }
    if (aspectPreset.present) {
      map['aspect_preset'] = Variable<String>(aspectPreset.value);
    }
    if (compositionJson.present) {
      map['composition_json'] = Variable<String>(compositionJson.value);
    }
    if (thumbnailPath.present) {
      map['thumbnail_path'] = Variable<String>(thumbnailPath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WallpaperProjectsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sourceNoteId: $sourceNoteId, ')
          ..write('aspectPreset: $aspectPreset, ')
          ..write('compositionJson: $compositionJson, ')
          ..write('thumbnailPath: $thumbnailPath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $NoteVersionsTable noteVersions = $NoteVersionsTable(this);
  late final $AnnotationsTable annotations = $AnnotationsTable(this);
  late final $NoteLinksTable noteLinks = $NoteLinksTable(this);
  late final $NotebooksTable notebooks = $NotebooksTable(this);
  late final $ScannedPagesTable scannedPages = $ScannedPagesTable(this);
  late final $TextBlocksTable textBlocks = $TextBlocksTable(this);
  late final $AttachmentsTable attachments = $AttachmentsTable(this);
  late final $EchoScheduleTable echoSchedule = $EchoScheduleTable(this);
  late final $DraftRecoveryTable draftRecovery = $DraftRecoveryTable(this);
  late final $CustomThemesTable customThemes = $CustomThemesTable(this);
  late final $UserPreferencesTable userPreferences = $UserPreferencesTable(
    this,
  );
  late final $NoteAppearancesTable noteAppearances = $NoteAppearancesTable(
    this,
  );
  late final $NoteTypographiesTable noteTypographies = $NoteTypographiesTable(
    this,
  );
  late final $WallpaperPresetsTable wallpaperPresets = $WallpaperPresetsTable(
    this,
  );
  late final $WallpaperProjectsTable wallpaperProjects =
      $WallpaperProjectsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    notes,
    noteVersions,
    annotations,
    noteLinks,
    notebooks,
    scannedPages,
    textBlocks,
    attachments,
    echoSchedule,
    draftRecovery,
    customThemes,
    userPreferences,
    noteAppearances,
    noteTypographies,
    wallpaperPresets,
    wallpaperProjects,
  ];
}

typedef $$NotesTableCreateCompanionBuilder =
    NotesCompanion Function({
      required String id,
      Value<String> title,
      Value<String> content,
      Value<bool> isFragment,
      Value<bool> isPinned,
      Value<bool> isArchived,
      Value<String?> coverImagePath,
      Value<String?> notebookId,
      Value<int> cursorOffset,
      Value<double> scrollOffset,
      required DateTime createdAt,
      required DateTime updatedAt,
      required DateTime lastOpenedAt,
      Value<int> rowid,
    });
typedef $$NotesTableUpdateCompanionBuilder =
    NotesCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> content,
      Value<bool> isFragment,
      Value<bool> isPinned,
      Value<bool> isArchived,
      Value<String?> coverImagePath,
      Value<String?> notebookId,
      Value<int> cursorOffset,
      Value<double> scrollOffset,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime> lastOpenedAt,
      Value<int> rowid,
    });

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFragment => $composableBuilder(
    column: $table.isFragment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notebookId => $composableBuilder(
    column: $table.notebookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cursorOffset => $composableBuilder(
    column: $table.cursorOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scrollOffset => $composableBuilder(
    column: $table.scrollOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFragment => $composableBuilder(
    column: $table.isFragment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notebookId => $composableBuilder(
    column: $table.notebookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cursorOffset => $composableBuilder(
    column: $table.cursorOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scrollOffset => $composableBuilder(
    column: $table.scrollOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<bool> get isFragment => $composableBuilder(
    column: $table.isFragment,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notebookId => $composableBuilder(
    column: $table.notebookId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cursorOffset => $composableBuilder(
    column: $table.cursorOffset,
    builder: (column) => column,
  );

  GeneratedColumn<double> get scrollOffset => $composableBuilder(
    column: $table.scrollOffset,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastOpenedAt => $composableBuilder(
    column: $table.lastOpenedAt,
    builder: (column) => column,
  );
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          Note,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (Note, BaseReferences<_$AppDatabase, $NotesTable, Note>),
          Note,
          PrefetchHooks Function()
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<bool> isFragment = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<String?> coverImagePath = const Value.absent(),
                Value<String?> notebookId = const Value.absent(),
                Value<int> cursorOffset = const Value.absent(),
                Value<double> scrollOffset = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime> lastOpenedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                title: title,
                content: content,
                isFragment: isFragment,
                isPinned: isPinned,
                isArchived: isArchived,
                coverImagePath: coverImagePath,
                notebookId: notebookId,
                cursorOffset: cursorOffset,
                scrollOffset: scrollOffset,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastOpenedAt: lastOpenedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<bool> isFragment = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<String?> coverImagePath = const Value.absent(),
                Value<String?> notebookId = const Value.absent(),
                Value<int> cursorOffset = const Value.absent(),
                Value<double> scrollOffset = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                required DateTime lastOpenedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                title: title,
                content: content,
                isFragment: isFragment,
                isPinned: isPinned,
                isArchived: isArchived,
                coverImagePath: coverImagePath,
                notebookId: notebookId,
                cursorOffset: cursorOffset,
                scrollOffset: scrollOffset,
                createdAt: createdAt,
                updatedAt: updatedAt,
                lastOpenedAt: lastOpenedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      Note,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (Note, BaseReferences<_$AppDatabase, $NotesTable, Note>),
      Note,
      PrefetchHooks Function()
    >;
typedef $$NoteVersionsTableCreateCompanionBuilder =
    NoteVersionsCompanion Function({
      required String id,
      required String noteId,
      required String title,
      required String content,
      Value<String> summary,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$NoteVersionsTableUpdateCompanionBuilder =
    NoteVersionsCompanion Function({
      Value<String> id,
      Value<String> noteId,
      Value<String> title,
      Value<String> content,
      Value<String> summary,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$NoteVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $NoteVersionsTable> {
  $$NoteVersionsTableFilterComposer({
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

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteVersionsTable> {
  $$NoteVersionsTableOrderingComposer({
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

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteVersionsTable> {
  $$NoteVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$NoteVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteVersionsTable,
          NoteVersion,
          $$NoteVersionsTableFilterComposer,
          $$NoteVersionsTableOrderingComposer,
          $$NoteVersionsTableAnnotationComposer,
          $$NoteVersionsTableCreateCompanionBuilder,
          $$NoteVersionsTableUpdateCompanionBuilder,
          (
            NoteVersion,
            BaseReferences<_$AppDatabase, $NoteVersionsTable, NoteVersion>,
          ),
          NoteVersion,
          PrefetchHooks Function()
        > {
  $$NoteVersionsTableTableManager(_$AppDatabase db, $NoteVersionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteVersionsCompanion(
                id: id,
                noteId: noteId,
                title: title,
                content: content,
                summary: summary,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String noteId,
                required String title,
                required String content,
                Value<String> summary = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => NoteVersionsCompanion.insert(
                id: id,
                noteId: noteId,
                title: title,
                content: content,
                summary: summary,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NoteVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteVersionsTable,
      NoteVersion,
      $$NoteVersionsTableFilterComposer,
      $$NoteVersionsTableOrderingComposer,
      $$NoteVersionsTableAnnotationComposer,
      $$NoteVersionsTableCreateCompanionBuilder,
      $$NoteVersionsTableUpdateCompanionBuilder,
      (
        NoteVersion,
        BaseReferences<_$AppDatabase, $NoteVersionsTable, NoteVersion>,
      ),
      NoteVersion,
      PrefetchHooks Function()
    >;
typedef $$AnnotationsTableCreateCompanionBuilder =
    AnnotationsCompanion Function({
      required String id,
      required String noteId,
      Value<String> quoteText,
      required String commentText,
      Value<int> startOffset,
      Value<int> endOffset,
      Value<String?> convertedNoteId,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AnnotationsTableUpdateCompanionBuilder =
    AnnotationsCompanion Function({
      Value<String> id,
      Value<String> noteId,
      Value<String> quoteText,
      Value<String> commentText,
      Value<int> startOffset,
      Value<int> endOffset,
      Value<String?> convertedNoteId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AnnotationsTableFilterComposer
    extends Composer<_$AppDatabase, $AnnotationsTable> {
  $$AnnotationsTableFilterComposer({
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

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quoteText => $composableBuilder(
    column: $table.quoteText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commentText => $composableBuilder(
    column: $table.commentText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startOffset => $composableBuilder(
    column: $table.startOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endOffset => $composableBuilder(
    column: $table.endOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get convertedNoteId => $composableBuilder(
    column: $table.convertedNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnnotationsTableOrderingComposer
    extends Composer<_$AppDatabase, $AnnotationsTable> {
  $$AnnotationsTableOrderingComposer({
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

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quoteText => $composableBuilder(
    column: $table.quoteText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commentText => $composableBuilder(
    column: $table.commentText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startOffset => $composableBuilder(
    column: $table.startOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endOffset => $composableBuilder(
    column: $table.endOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get convertedNoteId => $composableBuilder(
    column: $table.convertedNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnnotationsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnnotationsTable> {
  $$AnnotationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get quoteText =>
      $composableBuilder(column: $table.quoteText, builder: (column) => column);

  GeneratedColumn<String> get commentText => $composableBuilder(
    column: $table.commentText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get startOffset => $composableBuilder(
    column: $table.startOffset,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endOffset =>
      $composableBuilder(column: $table.endOffset, builder: (column) => column);

  GeneratedColumn<String> get convertedNoteId => $composableBuilder(
    column: $table.convertedNoteId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AnnotationsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnnotationsTable,
          Annotation,
          $$AnnotationsTableFilterComposer,
          $$AnnotationsTableOrderingComposer,
          $$AnnotationsTableAnnotationComposer,
          $$AnnotationsTableCreateCompanionBuilder,
          $$AnnotationsTableUpdateCompanionBuilder,
          (
            Annotation,
            BaseReferences<_$AppDatabase, $AnnotationsTable, Annotation>,
          ),
          Annotation,
          PrefetchHooks Function()
        > {
  $$AnnotationsTableTableManager(_$AppDatabase db, $AnnotationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnnotationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnnotationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnnotationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<String> quoteText = const Value.absent(),
                Value<String> commentText = const Value.absent(),
                Value<int> startOffset = const Value.absent(),
                Value<int> endOffset = const Value.absent(),
                Value<String?> convertedNoteId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnnotationsCompanion(
                id: id,
                noteId: noteId,
                quoteText: quoteText,
                commentText: commentText,
                startOffset: startOffset,
                endOffset: endOffset,
                convertedNoteId: convertedNoteId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String noteId,
                Value<String> quoteText = const Value.absent(),
                required String commentText,
                Value<int> startOffset = const Value.absent(),
                Value<int> endOffset = const Value.absent(),
                Value<String?> convertedNoteId = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AnnotationsCompanion.insert(
                id: id,
                noteId: noteId,
                quoteText: quoteText,
                commentText: commentText,
                startOffset: startOffset,
                endOffset: endOffset,
                convertedNoteId: convertedNoteId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnnotationsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnnotationsTable,
      Annotation,
      $$AnnotationsTableFilterComposer,
      $$AnnotationsTableOrderingComposer,
      $$AnnotationsTableAnnotationComposer,
      $$AnnotationsTableCreateCompanionBuilder,
      $$AnnotationsTableUpdateCompanionBuilder,
      (
        Annotation,
        BaseReferences<_$AppDatabase, $AnnotationsTable, Annotation>,
      ),
      Annotation,
      PrefetchHooks Function()
    >;
typedef $$NoteLinksTableCreateCompanionBuilder =
    NoteLinksCompanion Function({
      required String id,
      required String sourceNoteId,
      required String targetNoteId,
      Value<String> label,
      Value<bool> isSuggested,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$NoteLinksTableUpdateCompanionBuilder =
    NoteLinksCompanion Function({
      Value<String> id,
      Value<String> sourceNoteId,
      Value<String> targetNoteId,
      Value<String> label,
      Value<bool> isSuggested,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$NoteLinksTableFilterComposer
    extends Composer<_$AppDatabase, $NoteLinksTable> {
  $$NoteLinksTableFilterComposer({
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

  ColumnFilters<String> get sourceNoteId => $composableBuilder(
    column: $table.sourceNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetNoteId => $composableBuilder(
    column: $table.targetNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSuggested => $composableBuilder(
    column: $table.isSuggested,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteLinksTable> {
  $$NoteLinksTableOrderingComposer({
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

  ColumnOrderings<String> get sourceNoteId => $composableBuilder(
    column: $table.sourceNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetNoteId => $composableBuilder(
    column: $table.targetNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSuggested => $composableBuilder(
    column: $table.isSuggested,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteLinksTable> {
  $$NoteLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceNoteId => $composableBuilder(
    column: $table.sourceNoteId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get targetNoteId => $composableBuilder(
    column: $table.targetNoteId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<bool> get isSuggested => $composableBuilder(
    column: $table.isSuggested,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$NoteLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteLinksTable,
          NoteLink,
          $$NoteLinksTableFilterComposer,
          $$NoteLinksTableOrderingComposer,
          $$NoteLinksTableAnnotationComposer,
          $$NoteLinksTableCreateCompanionBuilder,
          $$NoteLinksTableUpdateCompanionBuilder,
          (NoteLink, BaseReferences<_$AppDatabase, $NoteLinksTable, NoteLink>),
          NoteLink,
          PrefetchHooks Function()
        > {
  $$NoteLinksTableTableManager(_$AppDatabase db, $NoteLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sourceNoteId = const Value.absent(),
                Value<String> targetNoteId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<bool> isSuggested = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteLinksCompanion(
                id: id,
                sourceNoteId: sourceNoteId,
                targetNoteId: targetNoteId,
                label: label,
                isSuggested: isSuggested,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sourceNoteId,
                required String targetNoteId,
                Value<String> label = const Value.absent(),
                Value<bool> isSuggested = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => NoteLinksCompanion.insert(
                id: id,
                sourceNoteId: sourceNoteId,
                targetNoteId: targetNoteId,
                label: label,
                isSuggested: isSuggested,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NoteLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteLinksTable,
      NoteLink,
      $$NoteLinksTableFilterComposer,
      $$NoteLinksTableOrderingComposer,
      $$NoteLinksTableAnnotationComposer,
      $$NoteLinksTableCreateCompanionBuilder,
      $$NoteLinksTableUpdateCompanionBuilder,
      (NoteLink, BaseReferences<_$AppDatabase, $NoteLinksTable, NoteLink>),
      NoteLink,
      PrefetchHooks Function()
    >;
typedef $$NotebooksTableCreateCompanionBuilder =
    NotebooksCompanion Function({
      required String id,
      required String name,
      Value<String> description,
      Value<String?> coverImagePath,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$NotebooksTableUpdateCompanionBuilder =
    NotebooksCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> description,
      Value<String?> coverImagePath,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$NotebooksTableFilterComposer
    extends Composer<_$AppDatabase, $NotebooksTable> {
  $$NotebooksTableFilterComposer({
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

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotebooksTableOrderingComposer
    extends Composer<_$AppDatabase, $NotebooksTable> {
  $$NotebooksTableOrderingComposer({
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

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotebooksTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotebooksTable> {
  $$NotebooksTableAnnotationComposer({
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

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverImagePath => $composableBuilder(
    column: $table.coverImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NotebooksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotebooksTable,
          Notebook,
          $$NotebooksTableFilterComposer,
          $$NotebooksTableOrderingComposer,
          $$NotebooksTableAnnotationComposer,
          $$NotebooksTableCreateCompanionBuilder,
          $$NotebooksTableUpdateCompanionBuilder,
          (Notebook, BaseReferences<_$AppDatabase, $NotebooksTable, Notebook>),
          Notebook,
          PrefetchHooks Function()
        > {
  $$NotebooksTableTableManager(_$AppDatabase db, $NotebooksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotebooksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotebooksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotebooksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String?> coverImagePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotebooksCompanion(
                id: id,
                name: name,
                description: description,
                coverImagePath: coverImagePath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> description = const Value.absent(),
                Value<String?> coverImagePath = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NotebooksCompanion.insert(
                id: id,
                name: name,
                description: description,
                coverImagePath: coverImagePath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotebooksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotebooksTable,
      Notebook,
      $$NotebooksTableFilterComposer,
      $$NotebooksTableOrderingComposer,
      $$NotebooksTableAnnotationComposer,
      $$NotebooksTableCreateCompanionBuilder,
      $$NotebooksTableUpdateCompanionBuilder,
      (Notebook, BaseReferences<_$AppDatabase, $NotebooksTable, Notebook>),
      Notebook,
      PrefetchHooks Function()
    >;
typedef $$ScannedPagesTableCreateCompanionBuilder =
    ScannedPagesCompanion Function({
      required String id,
      Value<String?> notebookId,
      required String originalImagePath,
      Value<String?> processedImagePath,
      Value<String?> thumbnailPath,
      Value<String> extractedText,
      Value<String?> linkedNoteId,
      Value<int> pageNumber,
      Value<String> languageCode,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ScannedPagesTableUpdateCompanionBuilder =
    ScannedPagesCompanion Function({
      Value<String> id,
      Value<String?> notebookId,
      Value<String> originalImagePath,
      Value<String?> processedImagePath,
      Value<String?> thumbnailPath,
      Value<String> extractedText,
      Value<String?> linkedNoteId,
      Value<int> pageNumber,
      Value<String> languageCode,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ScannedPagesTableFilterComposer
    extends Composer<_$AppDatabase, $ScannedPagesTable> {
  $$ScannedPagesTableFilterComposer({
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

  ColumnFilters<String> get notebookId => $composableBuilder(
    column: $table.notebookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalImagePath => $composableBuilder(
    column: $table.originalImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get processedImagePath => $composableBuilder(
    column: $table.processedImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractedText => $composableBuilder(
    column: $table.extractedText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkedNoteId => $composableBuilder(
    column: $table.linkedNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScannedPagesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScannedPagesTable> {
  $$ScannedPagesTableOrderingComposer({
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

  ColumnOrderings<String> get notebookId => $composableBuilder(
    column: $table.notebookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalImagePath => $composableBuilder(
    column: $table.originalImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get processedImagePath => $composableBuilder(
    column: $table.processedImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractedText => $composableBuilder(
    column: $table.extractedText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkedNoteId => $composableBuilder(
    column: $table.linkedNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScannedPagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScannedPagesTable> {
  $$ScannedPagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get notebookId => $composableBuilder(
    column: $table.notebookId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalImagePath => $composableBuilder(
    column: $table.originalImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get processedImagePath => $composableBuilder(
    column: $table.processedImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extractedText => $composableBuilder(
    column: $table.extractedText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkedNoteId => $composableBuilder(
    column: $table.linkedNoteId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pageNumber => $composableBuilder(
    column: $table.pageNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get languageCode => $composableBuilder(
    column: $table.languageCode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ScannedPagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScannedPagesTable,
          ScannedPage,
          $$ScannedPagesTableFilterComposer,
          $$ScannedPagesTableOrderingComposer,
          $$ScannedPagesTableAnnotationComposer,
          $$ScannedPagesTableCreateCompanionBuilder,
          $$ScannedPagesTableUpdateCompanionBuilder,
          (
            ScannedPage,
            BaseReferences<_$AppDatabase, $ScannedPagesTable, ScannedPage>,
          ),
          ScannedPage,
          PrefetchHooks Function()
        > {
  $$ScannedPagesTableTableManager(_$AppDatabase db, $ScannedPagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScannedPagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScannedPagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScannedPagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> notebookId = const Value.absent(),
                Value<String> originalImagePath = const Value.absent(),
                Value<String?> processedImagePath = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<String> extractedText = const Value.absent(),
                Value<String?> linkedNoteId = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScannedPagesCompanion(
                id: id,
                notebookId: notebookId,
                originalImagePath: originalImagePath,
                processedImagePath: processedImagePath,
                thumbnailPath: thumbnailPath,
                extractedText: extractedText,
                linkedNoteId: linkedNoteId,
                pageNumber: pageNumber,
                languageCode: languageCode,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> notebookId = const Value.absent(),
                required String originalImagePath,
                Value<String?> processedImagePath = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<String> extractedText = const Value.absent(),
                Value<String?> linkedNoteId = const Value.absent(),
                Value<int> pageNumber = const Value.absent(),
                Value<String> languageCode = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ScannedPagesCompanion.insert(
                id: id,
                notebookId: notebookId,
                originalImagePath: originalImagePath,
                processedImagePath: processedImagePath,
                thumbnailPath: thumbnailPath,
                extractedText: extractedText,
                linkedNoteId: linkedNoteId,
                pageNumber: pageNumber,
                languageCode: languageCode,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ScannedPagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScannedPagesTable,
      ScannedPage,
      $$ScannedPagesTableFilterComposer,
      $$ScannedPagesTableOrderingComposer,
      $$ScannedPagesTableAnnotationComposer,
      $$ScannedPagesTableCreateCompanionBuilder,
      $$ScannedPagesTableUpdateCompanionBuilder,
      (
        ScannedPage,
        BaseReferences<_$AppDatabase, $ScannedPagesTable, ScannedPage>,
      ),
      ScannedPage,
      PrefetchHooks Function()
    >;
typedef $$TextBlocksTableCreateCompanionBuilder =
    TextBlocksCompanion Function({
      required String id,
      required String scannedPageId,
      Value<String> blockType,
      Value<String> content,
      Value<double> x,
      Value<double> y,
      Value<double> width,
      Value<double> height,
      Value<double> confidence,
      Value<String?> convertedNoteId,
      Value<int> orderIndex,
      Value<int> rowid,
    });
typedef $$TextBlocksTableUpdateCompanionBuilder =
    TextBlocksCompanion Function({
      Value<String> id,
      Value<String> scannedPageId,
      Value<String> blockType,
      Value<String> content,
      Value<double> x,
      Value<double> y,
      Value<double> width,
      Value<double> height,
      Value<double> confidence,
      Value<String?> convertedNoteId,
      Value<int> orderIndex,
      Value<int> rowid,
    });

class $$TextBlocksTableFilterComposer
    extends Composer<_$AppDatabase, $TextBlocksTable> {
  $$TextBlocksTableFilterComposer({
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

  ColumnFilters<String> get scannedPageId => $composableBuilder(
    column: $table.scannedPageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blockType => $composableBuilder(
    column: $table.blockType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get convertedNoteId => $composableBuilder(
    column: $table.convertedNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TextBlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $TextBlocksTable> {
  $$TextBlocksTableOrderingComposer({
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

  ColumnOrderings<String> get scannedPageId => $composableBuilder(
    column: $table.scannedPageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blockType => $composableBuilder(
    column: $table.blockType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get x => $composableBuilder(
    column: $table.x,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get y => $composableBuilder(
    column: $table.y,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get convertedNoteId => $composableBuilder(
    column: $table.convertedNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TextBlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $TextBlocksTable> {
  $$TextBlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scannedPageId => $composableBuilder(
    column: $table.scannedPageId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get blockType =>
      $composableBuilder(column: $table.blockType, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<double> get x =>
      $composableBuilder(column: $table.x, builder: (column) => column);

  GeneratedColumn<double> get y =>
      $composableBuilder(column: $table.y, builder: (column) => column);

  GeneratedColumn<double> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<double> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get convertedNoteId => $composableBuilder(
    column: $table.convertedNoteId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get orderIndex => $composableBuilder(
    column: $table.orderIndex,
    builder: (column) => column,
  );
}

class $$TextBlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TextBlocksTable,
          TextBlock,
          $$TextBlocksTableFilterComposer,
          $$TextBlocksTableOrderingComposer,
          $$TextBlocksTableAnnotationComposer,
          $$TextBlocksTableCreateCompanionBuilder,
          $$TextBlocksTableUpdateCompanionBuilder,
          (
            TextBlock,
            BaseReferences<_$AppDatabase, $TextBlocksTable, TextBlock>,
          ),
          TextBlock,
          PrefetchHooks Function()
        > {
  $$TextBlocksTableTableManager(_$AppDatabase db, $TextBlocksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TextBlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TextBlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TextBlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> scannedPageId = const Value.absent(),
                Value<String> blockType = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<double> x = const Value.absent(),
                Value<double> y = const Value.absent(),
                Value<double> width = const Value.absent(),
                Value<double> height = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String?> convertedNoteId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TextBlocksCompanion(
                id: id,
                scannedPageId: scannedPageId,
                blockType: blockType,
                content: content,
                x: x,
                y: y,
                width: width,
                height: height,
                confidence: confidence,
                convertedNoteId: convertedNoteId,
                orderIndex: orderIndex,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String scannedPageId,
                Value<String> blockType = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<double> x = const Value.absent(),
                Value<double> y = const Value.absent(),
                Value<double> width = const Value.absent(),
                Value<double> height = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String?> convertedNoteId = const Value.absent(),
                Value<int> orderIndex = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TextBlocksCompanion.insert(
                id: id,
                scannedPageId: scannedPageId,
                blockType: blockType,
                content: content,
                x: x,
                y: y,
                width: width,
                height: height,
                confidence: confidence,
                convertedNoteId: convertedNoteId,
                orderIndex: orderIndex,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TextBlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TextBlocksTable,
      TextBlock,
      $$TextBlocksTableFilterComposer,
      $$TextBlocksTableOrderingComposer,
      $$TextBlocksTableAnnotationComposer,
      $$TextBlocksTableCreateCompanionBuilder,
      $$TextBlocksTableUpdateCompanionBuilder,
      (TextBlock, BaseReferences<_$AppDatabase, $TextBlocksTable, TextBlock>),
      TextBlock,
      PrefetchHooks Function()
    >;
typedef $$AttachmentsTableCreateCompanionBuilder =
    AttachmentsCompanion Function({
      required String id,
      required String noteId,
      required String filePath,
      required String originalName,
      Value<String> mimeType,
      Value<int> sizeBytes,
      Value<String> caption,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$AttachmentsTableUpdateCompanionBuilder =
    AttachmentsCompanion Function({
      Value<String> id,
      Value<String> noteId,
      Value<String> filePath,
      Value<String> originalName,
      Value<String> mimeType,
      Value<int> sizeBytes,
      Value<String> caption,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$AttachmentsTableFilterComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableFilterComposer({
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

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalName => $composableBuilder(
    column: $table.originalName,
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

  ColumnFilters<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AttachmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableOrderingComposer({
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

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalName => $composableBuilder(
    column: $table.originalName,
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

  ColumnOrderings<String> get caption => $composableBuilder(
    column: $table.caption,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AttachmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttachmentsTable> {
  $$AttachmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get caption =>
      $composableBuilder(column: $table.caption, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AttachmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttachmentsTable,
          Attachment,
          $$AttachmentsTableFilterComposer,
          $$AttachmentsTableOrderingComposer,
          $$AttachmentsTableAnnotationComposer,
          $$AttachmentsTableCreateCompanionBuilder,
          $$AttachmentsTableUpdateCompanionBuilder,
          (
            Attachment,
            BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment>,
          ),
          Attachment,
          PrefetchHooks Function()
        > {
  $$AttachmentsTableTableManager(_$AppDatabase db, $AttachmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttachmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttachmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttachmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> originalName = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> caption = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion(
                id: id,
                noteId: noteId,
                filePath: filePath,
                originalName: originalName,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                caption: caption,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String noteId,
                required String filePath,
                required String originalName,
                Value<String> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> caption = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => AttachmentsCompanion.insert(
                id: id,
                noteId: noteId,
                filePath: filePath,
                originalName: originalName,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                caption: caption,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AttachmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttachmentsTable,
      Attachment,
      $$AttachmentsTableFilterComposer,
      $$AttachmentsTableOrderingComposer,
      $$AttachmentsTableAnnotationComposer,
      $$AttachmentsTableCreateCompanionBuilder,
      $$AttachmentsTableUpdateCompanionBuilder,
      (
        Attachment,
        BaseReferences<_$AppDatabase, $AttachmentsTable, Attachment>,
      ),
      Attachment,
      PrefetchHooks Function()
    >;
typedef $$EchoScheduleTableCreateCompanionBuilder =
    EchoScheduleCompanion Function({
      required String id,
      required String noteId,
      required DateTime triggerAt,
      Value<String> label,
      Value<bool> isCompleted,
      Value<int> notificationId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$EchoScheduleTableUpdateCompanionBuilder =
    EchoScheduleCompanion Function({
      Value<String> id,
      Value<String> noteId,
      Value<DateTime> triggerAt,
      Value<String> label,
      Value<bool> isCompleted,
      Value<int> notificationId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$EchoScheduleTableFilterComposer
    extends Composer<_$AppDatabase, $EchoScheduleTable> {
  $$EchoScheduleTableFilterComposer({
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

  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get triggerAt => $composableBuilder(
    column: $table.triggerAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EchoScheduleTableOrderingComposer
    extends Composer<_$AppDatabase, $EchoScheduleTable> {
  $$EchoScheduleTableOrderingComposer({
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

  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get triggerAt => $composableBuilder(
    column: $table.triggerAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EchoScheduleTableAnnotationComposer
    extends Composer<_$AppDatabase, $EchoScheduleTable> {
  $$EchoScheduleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<DateTime> get triggerAt =>
      $composableBuilder(column: $table.triggerAt, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<bool> get isCompleted => $composableBuilder(
    column: $table.isCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notificationId => $composableBuilder(
    column: $table.notificationId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$EchoScheduleTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EchoScheduleTable,
          EchoScheduleData,
          $$EchoScheduleTableFilterComposer,
          $$EchoScheduleTableOrderingComposer,
          $$EchoScheduleTableAnnotationComposer,
          $$EchoScheduleTableCreateCompanionBuilder,
          $$EchoScheduleTableUpdateCompanionBuilder,
          (
            EchoScheduleData,
            BaseReferences<_$AppDatabase, $EchoScheduleTable, EchoScheduleData>,
          ),
          EchoScheduleData,
          PrefetchHooks Function()
        > {
  $$EchoScheduleTableTableManager(_$AppDatabase db, $EchoScheduleTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EchoScheduleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EchoScheduleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EchoScheduleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> noteId = const Value.absent(),
                Value<DateTime> triggerAt = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int> notificationId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EchoScheduleCompanion(
                id: id,
                noteId: noteId,
                triggerAt: triggerAt,
                label: label,
                isCompleted: isCompleted,
                notificationId: notificationId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String noteId,
                required DateTime triggerAt,
                Value<String> label = const Value.absent(),
                Value<bool> isCompleted = const Value.absent(),
                Value<int> notificationId = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => EchoScheduleCompanion.insert(
                id: id,
                noteId: noteId,
                triggerAt: triggerAt,
                label: label,
                isCompleted: isCompleted,
                notificationId: notificationId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EchoScheduleTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EchoScheduleTable,
      EchoScheduleData,
      $$EchoScheduleTableFilterComposer,
      $$EchoScheduleTableOrderingComposer,
      $$EchoScheduleTableAnnotationComposer,
      $$EchoScheduleTableCreateCompanionBuilder,
      $$EchoScheduleTableUpdateCompanionBuilder,
      (
        EchoScheduleData,
        BaseReferences<_$AppDatabase, $EchoScheduleTable, EchoScheduleData>,
      ),
      EchoScheduleData,
      PrefetchHooks Function()
    >;
typedef $$DraftRecoveryTableCreateCompanionBuilder =
    DraftRecoveryCompanion Function({
      required String noteId,
      Value<String> title,
      Value<String> content,
      Value<int> cursorOffset,
      Value<double> scrollOffset,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$DraftRecoveryTableUpdateCompanionBuilder =
    DraftRecoveryCompanion Function({
      Value<String> noteId,
      Value<String> title,
      Value<String> content,
      Value<int> cursorOffset,
      Value<double> scrollOffset,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$DraftRecoveryTableFilterComposer
    extends Composer<_$AppDatabase, $DraftRecoveryTable> {
  $$DraftRecoveryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cursorOffset => $composableBuilder(
    column: $table.cursorOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scrollOffset => $composableBuilder(
    column: $table.scrollOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DraftRecoveryTableOrderingComposer
    extends Composer<_$AppDatabase, $DraftRecoveryTable> {
  $$DraftRecoveryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get content => $composableBuilder(
    column: $table.content,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cursorOffset => $composableBuilder(
    column: $table.cursorOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scrollOffset => $composableBuilder(
    column: $table.scrollOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DraftRecoveryTableAnnotationComposer
    extends Composer<_$AppDatabase, $DraftRecoveryTable> {
  $$DraftRecoveryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get content =>
      $composableBuilder(column: $table.content, builder: (column) => column);

  GeneratedColumn<int> get cursorOffset => $composableBuilder(
    column: $table.cursorOffset,
    builder: (column) => column,
  );

  GeneratedColumn<double> get scrollOffset => $composableBuilder(
    column: $table.scrollOffset,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DraftRecoveryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DraftRecoveryTable,
          DraftRecoveryData,
          $$DraftRecoveryTableFilterComposer,
          $$DraftRecoveryTableOrderingComposer,
          $$DraftRecoveryTableAnnotationComposer,
          $$DraftRecoveryTableCreateCompanionBuilder,
          $$DraftRecoveryTableUpdateCompanionBuilder,
          (
            DraftRecoveryData,
            BaseReferences<
              _$AppDatabase,
              $DraftRecoveryTable,
              DraftRecoveryData
            >,
          ),
          DraftRecoveryData,
          PrefetchHooks Function()
        > {
  $$DraftRecoveryTableTableManager(_$AppDatabase db, $DraftRecoveryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DraftRecoveryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DraftRecoveryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DraftRecoveryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> noteId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> cursorOffset = const Value.absent(),
                Value<double> scrollOffset = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DraftRecoveryCompanion(
                noteId: noteId,
                title: title,
                content: content,
                cursorOffset: cursorOffset,
                scrollOffset: scrollOffset,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String noteId,
                Value<String> title = const Value.absent(),
                Value<String> content = const Value.absent(),
                Value<int> cursorOffset = const Value.absent(),
                Value<double> scrollOffset = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DraftRecoveryCompanion.insert(
                noteId: noteId,
                title: title,
                content: content,
                cursorOffset: cursorOffset,
                scrollOffset: scrollOffset,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DraftRecoveryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DraftRecoveryTable,
      DraftRecoveryData,
      $$DraftRecoveryTableFilterComposer,
      $$DraftRecoveryTableOrderingComposer,
      $$DraftRecoveryTableAnnotationComposer,
      $$DraftRecoveryTableCreateCompanionBuilder,
      $$DraftRecoveryTableUpdateCompanionBuilder,
      (
        DraftRecoveryData,
        BaseReferences<_$AppDatabase, $DraftRecoveryTable, DraftRecoveryData>,
      ),
      DraftRecoveryData,
      PrefetchHooks Function()
    >;
typedef $$CustomThemesTableCreateCompanionBuilder =
    CustomThemesCompanion Function({
      required String id,
      required String name,
      Value<bool> isBuiltIn,
      Value<bool> isDark,
      required int primaryBg,
      required int secondaryBg,
      required int cardBg,
      required int primaryAccent,
      required int secondaryAccent,
      required int mutedPink,
      required int warmBrown,
      required int primaryText,
      required int secondaryText,
      required int borderColor,
      required int highlightColor,
      Value<String> fontFamilyHeading,
      Value<String> fontFamilyBody,
      Value<String?> backgroundImagePath,
      Value<double> backgroundOpacity,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$CustomThemesTableUpdateCompanionBuilder =
    CustomThemesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<bool> isBuiltIn,
      Value<bool> isDark,
      Value<int> primaryBg,
      Value<int> secondaryBg,
      Value<int> cardBg,
      Value<int> primaryAccent,
      Value<int> secondaryAccent,
      Value<int> mutedPink,
      Value<int> warmBrown,
      Value<int> primaryText,
      Value<int> secondaryText,
      Value<int> borderColor,
      Value<int> highlightColor,
      Value<String> fontFamilyHeading,
      Value<String> fontFamilyBody,
      Value<String?> backgroundImagePath,
      Value<double> backgroundOpacity,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CustomThemesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomThemesTable> {
  $$CustomThemesTableFilterComposer({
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

  ColumnFilters<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDark => $composableBuilder(
    column: $table.isDark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get primaryBg => $composableBuilder(
    column: $table.primaryBg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secondaryBg => $composableBuilder(
    column: $table.secondaryBg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cardBg => $composableBuilder(
    column: $table.cardBg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get primaryAccent => $composableBuilder(
    column: $table.primaryAccent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secondaryAccent => $composableBuilder(
    column: $table.secondaryAccent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mutedPink => $composableBuilder(
    column: $table.mutedPink,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get warmBrown => $composableBuilder(
    column: $table.warmBrown,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get primaryText => $composableBuilder(
    column: $table.primaryText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get secondaryText => $composableBuilder(
    column: $table.secondaryText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get borderColor => $composableBuilder(
    column: $table.borderColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get highlightColor => $composableBuilder(
    column: $table.highlightColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fontFamilyHeading => $composableBuilder(
    column: $table.fontFamilyHeading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fontFamilyBody => $composableBuilder(
    column: $table.fontFamilyBody,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backgroundImagePath => $composableBuilder(
    column: $table.backgroundImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get backgroundOpacity => $composableBuilder(
    column: $table.backgroundOpacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CustomThemesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomThemesTable> {
  $$CustomThemesTableOrderingComposer({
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

  ColumnOrderings<bool> get isBuiltIn => $composableBuilder(
    column: $table.isBuiltIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDark => $composableBuilder(
    column: $table.isDark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get primaryBg => $composableBuilder(
    column: $table.primaryBg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secondaryBg => $composableBuilder(
    column: $table.secondaryBg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cardBg => $composableBuilder(
    column: $table.cardBg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get primaryAccent => $composableBuilder(
    column: $table.primaryAccent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secondaryAccent => $composableBuilder(
    column: $table.secondaryAccent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mutedPink => $composableBuilder(
    column: $table.mutedPink,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get warmBrown => $composableBuilder(
    column: $table.warmBrown,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get primaryText => $composableBuilder(
    column: $table.primaryText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get secondaryText => $composableBuilder(
    column: $table.secondaryText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get borderColor => $composableBuilder(
    column: $table.borderColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get highlightColor => $composableBuilder(
    column: $table.highlightColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fontFamilyHeading => $composableBuilder(
    column: $table.fontFamilyHeading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fontFamilyBody => $composableBuilder(
    column: $table.fontFamilyBody,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backgroundImagePath => $composableBuilder(
    column: $table.backgroundImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get backgroundOpacity => $composableBuilder(
    column: $table.backgroundOpacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomThemesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomThemesTable> {
  $$CustomThemesTableAnnotationComposer({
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

  GeneratedColumn<bool> get isBuiltIn =>
      $composableBuilder(column: $table.isBuiltIn, builder: (column) => column);

  GeneratedColumn<bool> get isDark =>
      $composableBuilder(column: $table.isDark, builder: (column) => column);

  GeneratedColumn<int> get primaryBg =>
      $composableBuilder(column: $table.primaryBg, builder: (column) => column);

  GeneratedColumn<int> get secondaryBg => $composableBuilder(
    column: $table.secondaryBg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cardBg =>
      $composableBuilder(column: $table.cardBg, builder: (column) => column);

  GeneratedColumn<int> get primaryAccent => $composableBuilder(
    column: $table.primaryAccent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get secondaryAccent => $composableBuilder(
    column: $table.secondaryAccent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get mutedPink =>
      $composableBuilder(column: $table.mutedPink, builder: (column) => column);

  GeneratedColumn<int> get warmBrown =>
      $composableBuilder(column: $table.warmBrown, builder: (column) => column);

  GeneratedColumn<int> get primaryText => $composableBuilder(
    column: $table.primaryText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get secondaryText => $composableBuilder(
    column: $table.secondaryText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get borderColor => $composableBuilder(
    column: $table.borderColor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get highlightColor => $composableBuilder(
    column: $table.highlightColor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fontFamilyHeading => $composableBuilder(
    column: $table.fontFamilyHeading,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fontFamilyBody => $composableBuilder(
    column: $table.fontFamilyBody,
    builder: (column) => column,
  );

  GeneratedColumn<String> get backgroundImagePath => $composableBuilder(
    column: $table.backgroundImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<double> get backgroundOpacity => $composableBuilder(
    column: $table.backgroundOpacity,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CustomThemesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomThemesTable,
          CustomTheme,
          $$CustomThemesTableFilterComposer,
          $$CustomThemesTableOrderingComposer,
          $$CustomThemesTableAnnotationComposer,
          $$CustomThemesTableCreateCompanionBuilder,
          $$CustomThemesTableUpdateCompanionBuilder,
          (
            CustomTheme,
            BaseReferences<_$AppDatabase, $CustomThemesTable, CustomTheme>,
          ),
          CustomTheme,
          PrefetchHooks Function()
        > {
  $$CustomThemesTableTableManager(_$AppDatabase db, $CustomThemesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomThemesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomThemesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomThemesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isBuiltIn = const Value.absent(),
                Value<bool> isDark = const Value.absent(),
                Value<int> primaryBg = const Value.absent(),
                Value<int> secondaryBg = const Value.absent(),
                Value<int> cardBg = const Value.absent(),
                Value<int> primaryAccent = const Value.absent(),
                Value<int> secondaryAccent = const Value.absent(),
                Value<int> mutedPink = const Value.absent(),
                Value<int> warmBrown = const Value.absent(),
                Value<int> primaryText = const Value.absent(),
                Value<int> secondaryText = const Value.absent(),
                Value<int> borderColor = const Value.absent(),
                Value<int> highlightColor = const Value.absent(),
                Value<String> fontFamilyHeading = const Value.absent(),
                Value<String> fontFamilyBody = const Value.absent(),
                Value<String?> backgroundImagePath = const Value.absent(),
                Value<double> backgroundOpacity = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomThemesCompanion(
                id: id,
                name: name,
                isBuiltIn: isBuiltIn,
                isDark: isDark,
                primaryBg: primaryBg,
                secondaryBg: secondaryBg,
                cardBg: cardBg,
                primaryAccent: primaryAccent,
                secondaryAccent: secondaryAccent,
                mutedPink: mutedPink,
                warmBrown: warmBrown,
                primaryText: primaryText,
                secondaryText: secondaryText,
                borderColor: borderColor,
                highlightColor: highlightColor,
                fontFamilyHeading: fontFamilyHeading,
                fontFamilyBody: fontFamilyBody,
                backgroundImagePath: backgroundImagePath,
                backgroundOpacity: backgroundOpacity,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<bool> isBuiltIn = const Value.absent(),
                Value<bool> isDark = const Value.absent(),
                required int primaryBg,
                required int secondaryBg,
                required int cardBg,
                required int primaryAccent,
                required int secondaryAccent,
                required int mutedPink,
                required int warmBrown,
                required int primaryText,
                required int secondaryText,
                required int borderColor,
                required int highlightColor,
                Value<String> fontFamilyHeading = const Value.absent(),
                Value<String> fontFamilyBody = const Value.absent(),
                Value<String?> backgroundImagePath = const Value.absent(),
                Value<double> backgroundOpacity = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => CustomThemesCompanion.insert(
                id: id,
                name: name,
                isBuiltIn: isBuiltIn,
                isDark: isDark,
                primaryBg: primaryBg,
                secondaryBg: secondaryBg,
                cardBg: cardBg,
                primaryAccent: primaryAccent,
                secondaryAccent: secondaryAccent,
                mutedPink: mutedPink,
                warmBrown: warmBrown,
                primaryText: primaryText,
                secondaryText: secondaryText,
                borderColor: borderColor,
                highlightColor: highlightColor,
                fontFamilyHeading: fontFamilyHeading,
                fontFamilyBody: fontFamilyBody,
                backgroundImagePath: backgroundImagePath,
                backgroundOpacity: backgroundOpacity,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CustomThemesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomThemesTable,
      CustomTheme,
      $$CustomThemesTableFilterComposer,
      $$CustomThemesTableOrderingComposer,
      $$CustomThemesTableAnnotationComposer,
      $$CustomThemesTableCreateCompanionBuilder,
      $$CustomThemesTableUpdateCompanionBuilder,
      (
        CustomTheme,
        BaseReferences<_$AppDatabase, $CustomThemesTable, CustomTheme>,
      ),
      CustomTheme,
      PrefetchHooks Function()
    >;
typedef $$UserPreferencesTableCreateCompanionBuilder =
    UserPreferencesCompanion Function({
      required String key,
      required String value,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$UserPreferencesTableUpdateCompanionBuilder =
    UserPreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$UserPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableFilterComposer({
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

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserPreferencesTable> {
  $$UserPreferencesTableAnnotationComposer({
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

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserPreferencesTable,
          UserPreference,
          $$UserPreferencesTableFilterComposer,
          $$UserPreferencesTableOrderingComposer,
          $$UserPreferencesTableAnnotationComposer,
          $$UserPreferencesTableCreateCompanionBuilder,
          $$UserPreferencesTableUpdateCompanionBuilder,
          (
            UserPreference,
            BaseReferences<
              _$AppDatabase,
              $UserPreferencesTable,
              UserPreference
            >,
          ),
          UserPreference,
          PrefetchHooks Function()
        > {
  $$UserPreferencesTableTableManager(
    _$AppDatabase db,
    $UserPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserPreferencesCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserPreferencesCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserPreferencesTable,
      UserPreference,
      $$UserPreferencesTableFilterComposer,
      $$UserPreferencesTableOrderingComposer,
      $$UserPreferencesTableAnnotationComposer,
      $$UserPreferencesTableCreateCompanionBuilder,
      $$UserPreferencesTableUpdateCompanionBuilder,
      (
        UserPreference,
        BaseReferences<_$AppDatabase, $UserPreferencesTable, UserPreference>,
      ),
      UserPreference,
      PrefetchHooks Function()
    >;
typedef $$NoteAppearancesTableCreateCompanionBuilder =
    NoteAppearancesCompanion Function({
      required String noteId,
      Value<String?> backgroundImagePath,
      Value<String> displayMode,
      Value<String> placementMode,
      Value<double> opacity,
      Value<double> brightness,
      Value<double> blur,
      Value<double> saturation,
      Value<double> scale,
      Value<double> offsetX,
      Value<double> offsetY,
      Value<String> alignment,
      Value<int?> overlayColor,
      Value<double> overlayOpacity,
      Value<int?> textColor,
      Value<double> textSurfaceOpacity,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$NoteAppearancesTableUpdateCompanionBuilder =
    NoteAppearancesCompanion Function({
      Value<String> noteId,
      Value<String?> backgroundImagePath,
      Value<String> displayMode,
      Value<String> placementMode,
      Value<double> opacity,
      Value<double> brightness,
      Value<double> blur,
      Value<double> saturation,
      Value<double> scale,
      Value<double> offsetX,
      Value<double> offsetY,
      Value<String> alignment,
      Value<int?> overlayColor,
      Value<double> overlayOpacity,
      Value<int?> textColor,
      Value<double> textSurfaceOpacity,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$NoteAppearancesTableFilterComposer
    extends Composer<_$AppDatabase, $NoteAppearancesTable> {
  $$NoteAppearancesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backgroundImagePath => $composableBuilder(
    column: $table.backgroundImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayMode => $composableBuilder(
    column: $table.displayMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placementMode => $composableBuilder(
    column: $table.placementMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get opacity => $composableBuilder(
    column: $table.opacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get brightness => $composableBuilder(
    column: $table.brightness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get blur => $composableBuilder(
    column: $table.blur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get saturation => $composableBuilder(
    column: $table.saturation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get offsetX => $composableBuilder(
    column: $table.offsetX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get offsetY => $composableBuilder(
    column: $table.offsetY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alignment => $composableBuilder(
    column: $table.alignment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get overlayColor => $composableBuilder(
    column: $table.overlayColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get overlayOpacity => $composableBuilder(
    column: $table.overlayOpacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get textColor => $composableBuilder(
    column: $table.textColor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get textSurfaceOpacity => $composableBuilder(
    column: $table.textSurfaceOpacity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteAppearancesTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteAppearancesTable> {
  $$NoteAppearancesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backgroundImagePath => $composableBuilder(
    column: $table.backgroundImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayMode => $composableBuilder(
    column: $table.displayMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placementMode => $composableBuilder(
    column: $table.placementMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get opacity => $composableBuilder(
    column: $table.opacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get brightness => $composableBuilder(
    column: $table.brightness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get blur => $composableBuilder(
    column: $table.blur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get saturation => $composableBuilder(
    column: $table.saturation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get scale => $composableBuilder(
    column: $table.scale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get offsetX => $composableBuilder(
    column: $table.offsetX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get offsetY => $composableBuilder(
    column: $table.offsetY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alignment => $composableBuilder(
    column: $table.alignment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get overlayColor => $composableBuilder(
    column: $table.overlayColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get overlayOpacity => $composableBuilder(
    column: $table.overlayOpacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get textColor => $composableBuilder(
    column: $table.textColor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get textSurfaceOpacity => $composableBuilder(
    column: $table.textSurfaceOpacity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteAppearancesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteAppearancesTable> {
  $$NoteAppearancesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get backgroundImagePath => $composableBuilder(
    column: $table.backgroundImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayMode => $composableBuilder(
    column: $table.displayMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get placementMode => $composableBuilder(
    column: $table.placementMode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get opacity =>
      $composableBuilder(column: $table.opacity, builder: (column) => column);

  GeneratedColumn<double> get brightness => $composableBuilder(
    column: $table.brightness,
    builder: (column) => column,
  );

  GeneratedColumn<double> get blur =>
      $composableBuilder(column: $table.blur, builder: (column) => column);

  GeneratedColumn<double> get saturation => $composableBuilder(
    column: $table.saturation,
    builder: (column) => column,
  );

  GeneratedColumn<double> get scale =>
      $composableBuilder(column: $table.scale, builder: (column) => column);

  GeneratedColumn<double> get offsetX =>
      $composableBuilder(column: $table.offsetX, builder: (column) => column);

  GeneratedColumn<double> get offsetY =>
      $composableBuilder(column: $table.offsetY, builder: (column) => column);

  GeneratedColumn<String> get alignment =>
      $composableBuilder(column: $table.alignment, builder: (column) => column);

  GeneratedColumn<int> get overlayColor => $composableBuilder(
    column: $table.overlayColor,
    builder: (column) => column,
  );

  GeneratedColumn<double> get overlayOpacity => $composableBuilder(
    column: $table.overlayOpacity,
    builder: (column) => column,
  );

  GeneratedColumn<int> get textColor =>
      $composableBuilder(column: $table.textColor, builder: (column) => column);

  GeneratedColumn<double> get textSurfaceOpacity => $composableBuilder(
    column: $table.textSurfaceOpacity,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NoteAppearancesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteAppearancesTable,
          NoteAppearance,
          $$NoteAppearancesTableFilterComposer,
          $$NoteAppearancesTableOrderingComposer,
          $$NoteAppearancesTableAnnotationComposer,
          $$NoteAppearancesTableCreateCompanionBuilder,
          $$NoteAppearancesTableUpdateCompanionBuilder,
          (
            NoteAppearance,
            BaseReferences<
              _$AppDatabase,
              $NoteAppearancesTable,
              NoteAppearance
            >,
          ),
          NoteAppearance,
          PrefetchHooks Function()
        > {
  $$NoteAppearancesTableTableManager(
    _$AppDatabase db,
    $NoteAppearancesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteAppearancesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteAppearancesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteAppearancesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> noteId = const Value.absent(),
                Value<String?> backgroundImagePath = const Value.absent(),
                Value<String> displayMode = const Value.absent(),
                Value<String> placementMode = const Value.absent(),
                Value<double> opacity = const Value.absent(),
                Value<double> brightness = const Value.absent(),
                Value<double> blur = const Value.absent(),
                Value<double> saturation = const Value.absent(),
                Value<double> scale = const Value.absent(),
                Value<double> offsetX = const Value.absent(),
                Value<double> offsetY = const Value.absent(),
                Value<String> alignment = const Value.absent(),
                Value<int?> overlayColor = const Value.absent(),
                Value<double> overlayOpacity = const Value.absent(),
                Value<int?> textColor = const Value.absent(),
                Value<double> textSurfaceOpacity = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteAppearancesCompanion(
                noteId: noteId,
                backgroundImagePath: backgroundImagePath,
                displayMode: displayMode,
                placementMode: placementMode,
                opacity: opacity,
                brightness: brightness,
                blur: blur,
                saturation: saturation,
                scale: scale,
                offsetX: offsetX,
                offsetY: offsetY,
                alignment: alignment,
                overlayColor: overlayColor,
                overlayOpacity: overlayOpacity,
                textColor: textColor,
                textSurfaceOpacity: textSurfaceOpacity,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String noteId,
                Value<String?> backgroundImagePath = const Value.absent(),
                Value<String> displayMode = const Value.absent(),
                Value<String> placementMode = const Value.absent(),
                Value<double> opacity = const Value.absent(),
                Value<double> brightness = const Value.absent(),
                Value<double> blur = const Value.absent(),
                Value<double> saturation = const Value.absent(),
                Value<double> scale = const Value.absent(),
                Value<double> offsetX = const Value.absent(),
                Value<double> offsetY = const Value.absent(),
                Value<String> alignment = const Value.absent(),
                Value<int?> overlayColor = const Value.absent(),
                Value<double> overlayOpacity = const Value.absent(),
                Value<int?> textColor = const Value.absent(),
                Value<double> textSurfaceOpacity = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NoteAppearancesCompanion.insert(
                noteId: noteId,
                backgroundImagePath: backgroundImagePath,
                displayMode: displayMode,
                placementMode: placementMode,
                opacity: opacity,
                brightness: brightness,
                blur: blur,
                saturation: saturation,
                scale: scale,
                offsetX: offsetX,
                offsetY: offsetY,
                alignment: alignment,
                overlayColor: overlayColor,
                overlayOpacity: overlayOpacity,
                textColor: textColor,
                textSurfaceOpacity: textSurfaceOpacity,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NoteAppearancesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteAppearancesTable,
      NoteAppearance,
      $$NoteAppearancesTableFilterComposer,
      $$NoteAppearancesTableOrderingComposer,
      $$NoteAppearancesTableAnnotationComposer,
      $$NoteAppearancesTableCreateCompanionBuilder,
      $$NoteAppearancesTableUpdateCompanionBuilder,
      (
        NoteAppearance,
        BaseReferences<_$AppDatabase, $NoteAppearancesTable, NoteAppearance>,
      ),
      NoteAppearance,
      PrefetchHooks Function()
    >;
typedef $$NoteTypographiesTableCreateCompanionBuilder =
    NoteTypographiesCompanion Function({
      required String noteId,
      Value<String> titleFontId,
      Value<String> bodyFontId,
      Value<double> fontSize,
      Value<int> fontWeight,
      Value<double> lineSpacing,
      Value<double> letterSpacing,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$NoteTypographiesTableUpdateCompanionBuilder =
    NoteTypographiesCompanion Function({
      Value<String> noteId,
      Value<String> titleFontId,
      Value<String> bodyFontId,
      Value<double> fontSize,
      Value<int> fontWeight,
      Value<double> lineSpacing,
      Value<double> letterSpacing,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$NoteTypographiesTableFilterComposer
    extends Composer<_$AppDatabase, $NoteTypographiesTable> {
  $$NoteTypographiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titleFontId => $composableBuilder(
    column: $table.titleFontId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bodyFontId => $composableBuilder(
    column: $table.bodyFontId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fontSize => $composableBuilder(
    column: $table.fontSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fontWeight => $composableBuilder(
    column: $table.fontWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lineSpacing => $composableBuilder(
    column: $table.lineSpacing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get letterSpacing => $composableBuilder(
    column: $table.letterSpacing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteTypographiesTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteTypographiesTable> {
  $$NoteTypographiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titleFontId => $composableBuilder(
    column: $table.titleFontId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bodyFontId => $composableBuilder(
    column: $table.bodyFontId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fontSize => $composableBuilder(
    column: $table.fontSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fontWeight => $composableBuilder(
    column: $table.fontWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lineSpacing => $composableBuilder(
    column: $table.lineSpacing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get letterSpacing => $composableBuilder(
    column: $table.letterSpacing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteTypographiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteTypographiesTable> {
  $$NoteTypographiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get titleFontId => $composableBuilder(
    column: $table.titleFontId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bodyFontId => $composableBuilder(
    column: $table.bodyFontId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fontSize =>
      $composableBuilder(column: $table.fontSize, builder: (column) => column);

  GeneratedColumn<int> get fontWeight => $composableBuilder(
    column: $table.fontWeight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lineSpacing => $composableBuilder(
    column: $table.lineSpacing,
    builder: (column) => column,
  );

  GeneratedColumn<double> get letterSpacing => $composableBuilder(
    column: $table.letterSpacing,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$NoteTypographiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteTypographiesTable,
          NoteTypography,
          $$NoteTypographiesTableFilterComposer,
          $$NoteTypographiesTableOrderingComposer,
          $$NoteTypographiesTableAnnotationComposer,
          $$NoteTypographiesTableCreateCompanionBuilder,
          $$NoteTypographiesTableUpdateCompanionBuilder,
          (
            NoteTypography,
            BaseReferences<
              _$AppDatabase,
              $NoteTypographiesTable,
              NoteTypography
            >,
          ),
          NoteTypography,
          PrefetchHooks Function()
        > {
  $$NoteTypographiesTableTableManager(
    _$AppDatabase db,
    $NoteTypographiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteTypographiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteTypographiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteTypographiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> noteId = const Value.absent(),
                Value<String> titleFontId = const Value.absent(),
                Value<String> bodyFontId = const Value.absent(),
                Value<double> fontSize = const Value.absent(),
                Value<int> fontWeight = const Value.absent(),
                Value<double> lineSpacing = const Value.absent(),
                Value<double> letterSpacing = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteTypographiesCompanion(
                noteId: noteId,
                titleFontId: titleFontId,
                bodyFontId: bodyFontId,
                fontSize: fontSize,
                fontWeight: fontWeight,
                lineSpacing: lineSpacing,
                letterSpacing: letterSpacing,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String noteId,
                Value<String> titleFontId = const Value.absent(),
                Value<String> bodyFontId = const Value.absent(),
                Value<double> fontSize = const Value.absent(),
                Value<int> fontWeight = const Value.absent(),
                Value<double> lineSpacing = const Value.absent(),
                Value<double> letterSpacing = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => NoteTypographiesCompanion.insert(
                noteId: noteId,
                titleFontId: titleFontId,
                bodyFontId: bodyFontId,
                fontSize: fontSize,
                fontWeight: fontWeight,
                lineSpacing: lineSpacing,
                letterSpacing: letterSpacing,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NoteTypographiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteTypographiesTable,
      NoteTypography,
      $$NoteTypographiesTableFilterComposer,
      $$NoteTypographiesTableOrderingComposer,
      $$NoteTypographiesTableAnnotationComposer,
      $$NoteTypographiesTableCreateCompanionBuilder,
      $$NoteTypographiesTableUpdateCompanionBuilder,
      (
        NoteTypography,
        BaseReferences<_$AppDatabase, $NoteTypographiesTable, NoteTypography>,
      ),
      NoteTypography,
      PrefetchHooks Function()
    >;
typedef $$WallpaperPresetsTableCreateCompanionBuilder =
    WallpaperPresetsCompanion Function({
      required String id,
      required String name,
      Value<String> layoutType,
      required String configJson,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$WallpaperPresetsTableUpdateCompanionBuilder =
    WallpaperPresetsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> layoutType,
      Value<String> configJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$WallpaperPresetsTableFilterComposer
    extends Composer<_$AppDatabase, $WallpaperPresetsTable> {
  $$WallpaperPresetsTableFilterComposer({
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

  ColumnFilters<String> get layoutType => $composableBuilder(
    column: $table.layoutType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WallpaperPresetsTableOrderingComposer
    extends Composer<_$AppDatabase, $WallpaperPresetsTable> {
  $$WallpaperPresetsTableOrderingComposer({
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

  ColumnOrderings<String> get layoutType => $composableBuilder(
    column: $table.layoutType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WallpaperPresetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WallpaperPresetsTable> {
  $$WallpaperPresetsTableAnnotationComposer({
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

  GeneratedColumn<String> get layoutType => $composableBuilder(
    column: $table.layoutType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WallpaperPresetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WallpaperPresetsTable,
          WallpaperPreset,
          $$WallpaperPresetsTableFilterComposer,
          $$WallpaperPresetsTableOrderingComposer,
          $$WallpaperPresetsTableAnnotationComposer,
          $$WallpaperPresetsTableCreateCompanionBuilder,
          $$WallpaperPresetsTableUpdateCompanionBuilder,
          (
            WallpaperPreset,
            BaseReferences<
              _$AppDatabase,
              $WallpaperPresetsTable,
              WallpaperPreset
            >,
          ),
          WallpaperPreset,
          PrefetchHooks Function()
        > {
  $$WallpaperPresetsTableTableManager(
    _$AppDatabase db,
    $WallpaperPresetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WallpaperPresetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WallpaperPresetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WallpaperPresetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> layoutType = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WallpaperPresetsCompanion(
                id: id,
                name: name,
                layoutType: layoutType,
                configJson: configJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> layoutType = const Value.absent(),
                required String configJson,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => WallpaperPresetsCompanion.insert(
                id: id,
                name: name,
                layoutType: layoutType,
                configJson: configJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WallpaperPresetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WallpaperPresetsTable,
      WallpaperPreset,
      $$WallpaperPresetsTableFilterComposer,
      $$WallpaperPresetsTableOrderingComposer,
      $$WallpaperPresetsTableAnnotationComposer,
      $$WallpaperPresetsTableCreateCompanionBuilder,
      $$WallpaperPresetsTableUpdateCompanionBuilder,
      (
        WallpaperPreset,
        BaseReferences<_$AppDatabase, $WallpaperPresetsTable, WallpaperPreset>,
      ),
      WallpaperPreset,
      PrefetchHooks Function()
    >;
typedef $$WallpaperProjectsTableCreateCompanionBuilder =
    WallpaperProjectsCompanion Function({
      required String id,
      required String name,
      Value<String?> sourceNoteId,
      Value<String> aspectPreset,
      required String compositionJson,
      Value<String?> thumbnailPath,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WallpaperProjectsTableUpdateCompanionBuilder =
    WallpaperProjectsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> sourceNoteId,
      Value<String> aspectPreset,
      Value<String> compositionJson,
      Value<String?> thumbnailPath,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WallpaperProjectsTableFilterComposer
    extends Composer<_$AppDatabase, $WallpaperProjectsTable> {
  $$WallpaperProjectsTableFilterComposer({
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

  ColumnFilters<String> get sourceNoteId => $composableBuilder(
    column: $table.sourceNoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aspectPreset => $composableBuilder(
    column: $table.aspectPreset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get compositionJson => $composableBuilder(
    column: $table.compositionJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WallpaperProjectsTableOrderingComposer
    extends Composer<_$AppDatabase, $WallpaperProjectsTable> {
  $$WallpaperProjectsTableOrderingComposer({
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

  ColumnOrderings<String> get sourceNoteId => $composableBuilder(
    column: $table.sourceNoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aspectPreset => $composableBuilder(
    column: $table.aspectPreset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get compositionJson => $composableBuilder(
    column: $table.compositionJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WallpaperProjectsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WallpaperProjectsTable> {
  $$WallpaperProjectsTableAnnotationComposer({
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

  GeneratedColumn<String> get sourceNoteId => $composableBuilder(
    column: $table.sourceNoteId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aspectPreset => $composableBuilder(
    column: $table.aspectPreset,
    builder: (column) => column,
  );

  GeneratedColumn<String> get compositionJson => $composableBuilder(
    column: $table.compositionJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get thumbnailPath => $composableBuilder(
    column: $table.thumbnailPath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WallpaperProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WallpaperProjectsTable,
          WallpaperProject,
          $$WallpaperProjectsTableFilterComposer,
          $$WallpaperProjectsTableOrderingComposer,
          $$WallpaperProjectsTableAnnotationComposer,
          $$WallpaperProjectsTableCreateCompanionBuilder,
          $$WallpaperProjectsTableUpdateCompanionBuilder,
          (
            WallpaperProject,
            BaseReferences<
              _$AppDatabase,
              $WallpaperProjectsTable,
              WallpaperProject
            >,
          ),
          WallpaperProject,
          PrefetchHooks Function()
        > {
  $$WallpaperProjectsTableTableManager(
    _$AppDatabase db,
    $WallpaperProjectsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WallpaperProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WallpaperProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WallpaperProjectsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> sourceNoteId = const Value.absent(),
                Value<String> aspectPreset = const Value.absent(),
                Value<String> compositionJson = const Value.absent(),
                Value<String?> thumbnailPath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WallpaperProjectsCompanion(
                id: id,
                name: name,
                sourceNoteId: sourceNoteId,
                aspectPreset: aspectPreset,
                compositionJson: compositionJson,
                thumbnailPath: thumbnailPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> sourceNoteId = const Value.absent(),
                Value<String> aspectPreset = const Value.absent(),
                required String compositionJson,
                Value<String?> thumbnailPath = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WallpaperProjectsCompanion.insert(
                id: id,
                name: name,
                sourceNoteId: sourceNoteId,
                aspectPreset: aspectPreset,
                compositionJson: compositionJson,
                thumbnailPath: thumbnailPath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WallpaperProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WallpaperProjectsTable,
      WallpaperProject,
      $$WallpaperProjectsTableFilterComposer,
      $$WallpaperProjectsTableOrderingComposer,
      $$WallpaperProjectsTableAnnotationComposer,
      $$WallpaperProjectsTableCreateCompanionBuilder,
      $$WallpaperProjectsTableUpdateCompanionBuilder,
      (
        WallpaperProject,
        BaseReferences<
          _$AppDatabase,
          $WallpaperProjectsTable,
          WallpaperProject
        >,
      ),
      WallpaperProject,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$NoteVersionsTableTableManager get noteVersions =>
      $$NoteVersionsTableTableManager(_db, _db.noteVersions);
  $$AnnotationsTableTableManager get annotations =>
      $$AnnotationsTableTableManager(_db, _db.annotations);
  $$NoteLinksTableTableManager get noteLinks =>
      $$NoteLinksTableTableManager(_db, _db.noteLinks);
  $$NotebooksTableTableManager get notebooks =>
      $$NotebooksTableTableManager(_db, _db.notebooks);
  $$ScannedPagesTableTableManager get scannedPages =>
      $$ScannedPagesTableTableManager(_db, _db.scannedPages);
  $$TextBlocksTableTableManager get textBlocks =>
      $$TextBlocksTableTableManager(_db, _db.textBlocks);
  $$AttachmentsTableTableManager get attachments =>
      $$AttachmentsTableTableManager(_db, _db.attachments);
  $$EchoScheduleTableTableManager get echoSchedule =>
      $$EchoScheduleTableTableManager(_db, _db.echoSchedule);
  $$DraftRecoveryTableTableManager get draftRecovery =>
      $$DraftRecoveryTableTableManager(_db, _db.draftRecovery);
  $$CustomThemesTableTableManager get customThemes =>
      $$CustomThemesTableTableManager(_db, _db.customThemes);
  $$UserPreferencesTableTableManager get userPreferences =>
      $$UserPreferencesTableTableManager(_db, _db.userPreferences);
  $$NoteAppearancesTableTableManager get noteAppearances =>
      $$NoteAppearancesTableTableManager(_db, _db.noteAppearances);
  $$NoteTypographiesTableTableManager get noteTypographies =>
      $$NoteTypographiesTableTableManager(_db, _db.noteTypographies);
  $$WallpaperPresetsTableTableManager get wallpaperPresets =>
      $$WallpaperPresetsTableTableManager(_db, _db.wallpaperPresets);
  $$WallpaperProjectsTableTableManager get wallpaperProjects =>
      $$WallpaperProjectsTableTableManager(_db, _db.wallpaperProjects);
}
