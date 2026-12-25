// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'index_database.dart';

// ignore_for_file: type=lint
class $NotesTable extends Notes with TableInfo<$NotesTable, Note> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _parentMeta = const VerificationMeta('parent');
  @override
  late final GeneratedColumn<int> parent = GeneratedColumn<int>(
    'parent',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _nameKeyMeta = const VerificationMeta(
    'nameKey',
  );
  @override
  late final GeneratedColumn<String> nameKey = GeneratedColumn<String>(
    'name_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDirMeta = const VerificationMeta('isDir');
  @override
  late final GeneratedColumn<bool> isDir = GeneratedColumn<bool>(
    'is_dir',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_dir" IN (0, 1))',
    ),
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modifiedMeta = const VerificationMeta(
    'modified',
  );
  @override
  late final GeneratedColumn<DateTime> modified = GeneratedColumn<DateTime>(
    'modified',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdMeta = const VerificationMeta(
    'created',
  );
  @override
  late final GeneratedColumn<DateTime> created = GeneratedColumn<DateTime>(
    'created',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
    'pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _wordsMeta = const VerificationMeta('words');
  @override
  late final GeneratedColumn<int> words = GeneratedColumn<int>(
    'words',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _openTasksMeta = const VerificationMeta(
    'openTasks',
  );
  @override
  late final GeneratedColumn<int> openTasks = GeneratedColumn<int>(
    'open_tasks',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    path,
    parent,
    name,
    nameKey,
    isDir,
    size,
    modified,
    created,
    sha256,
    title,
    date,
    pinned,
    words,
    openTasks,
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
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('parent')) {
      context.handle(
        _parentMeta,
        parent.isAcceptableOrUnknown(data['parent']!, _parentMeta),
      );
    } else if (isInserting) {
      context.missing(_parentMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_key')) {
      context.handle(
        _nameKeyMeta,
        nameKey.isAcceptableOrUnknown(data['name_key']!, _nameKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_nameKeyMeta);
    }
    if (data.containsKey('is_dir')) {
      context.handle(
        _isDirMeta,
        isDir.isAcceptableOrUnknown(data['is_dir']!, _isDirMeta),
      );
    } else if (isInserting) {
      context.missing(_isDirMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(
        _modifiedMeta,
        modified.isAcceptableOrUnknown(data['modified']!, _modifiedMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('created')) {
      context.handle(
        _createdMeta,
        created.isAcceptableOrUnknown(data['created']!, _createdMeta),
      );
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('pinned')) {
      context.handle(
        _pinnedMeta,
        pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta),
      );
    }
    if (data.containsKey('words')) {
      context.handle(
        _wordsMeta,
        words.isAcceptableOrUnknown(data['words']!, _wordsMeta),
      );
    }
    if (data.containsKey('open_tasks')) {
      context.handle(
        _openTasksMeta,
        openTasks.isAcceptableOrUnknown(data['open_tasks']!, _openTasksMeta),
      );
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
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      parent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parent'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_key'],
      )!,
      isDir: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_dir'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      modified: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified'],
      )!,
      created: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      ),
      pinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pinned'],
      )!,
      words: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}words'],
      ),
      openTasks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}open_tasks'],
      ),
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class Note extends DataClass implements Insertable<Note> {
  /// Primary key.
  final int id;

  /// Library-relative slash-separated path; unique.
  final String path;

  /// Parent row id; 0 = library root.
  final int parent;

  /// Display name (file or folder name).
  final String name;

  /// The key the tree orders [name] by: lowercased, diacritics folded, digit
  /// runs padded to compare as numbers (`nameSortKey`, #1070). Written with
  /// every write of [name]; the `notes_tree` index is built on it.
  final String nameKey;

  /// Whether this row is a directory.
  final bool isDir;

  /// Byte size; 0 for directories.
  final int size;

  /// Last modification time as seen on disk.
  final DateTime modified;

  /// When the file was created (#726), as the file system reports it at
  /// scan time: on Windows the stat's creation time, and where the system
  /// keeps none — Linux and macOS through `dart:io` — the modification
  /// time, so the order reads as "last modified" there.
  final DateTime created;

  /// Content sha256, hex; files only (directories are null).
  final String? sha256;

  /// The frontmatter `title:`, or null when the note has none — then the
  /// filename is the display name.
  ///
  /// It lives on the row rather than only in [FrontmatterFields] because
  /// the tree reads it for every visible row on every paint, and a join
  /// per paint is a cost the tree does not have to pay (T-M4-02).
  final String? title;

  /// The frontmatter `date:` when it reads as a date, else null.
  final DateTime? date;

  /// Whether the frontmatter says `pinned: true`.
  final bool pinned;

  /// How many words the note has, as the editor counts them (#1588). Null for
  /// what is not a note, and until the note is read.
  final int? words;

  /// How many boxes of the note are still to tick (#1529). Null as [words] is.
  final int? openTasks;
  const Note({
    required this.id,
    required this.path,
    required this.parent,
    required this.name,
    required this.nameKey,
    required this.isDir,
    required this.size,
    required this.modified,
    required this.created,
    this.sha256,
    this.title,
    this.date,
    required this.pinned,
    this.words,
    this.openTasks,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['path'] = Variable<String>(path);
    map['parent'] = Variable<int>(parent);
    map['name'] = Variable<String>(name);
    map['name_key'] = Variable<String>(nameKey);
    map['is_dir'] = Variable<bool>(isDir);
    map['size'] = Variable<int>(size);
    map['modified'] = Variable<DateTime>(modified);
    map['created'] = Variable<DateTime>(created);
    if (!nullToAbsent || sha256 != null) {
      map['sha256'] = Variable<String>(sha256);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || date != null) {
      map['date'] = Variable<DateTime>(date);
    }
    map['pinned'] = Variable<bool>(pinned);
    if (!nullToAbsent || words != null) {
      map['words'] = Variable<int>(words);
    }
    if (!nullToAbsent || openTasks != null) {
      map['open_tasks'] = Variable<int>(openTasks);
    }
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      path: Value(path),
      parent: Value(parent),
      name: Value(name),
      nameKey: Value(nameKey),
      isDir: Value(isDir),
      size: Value(size),
      modified: Value(modified),
      created: Value(created),
      sha256: sha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(sha256),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      date: date == null && nullToAbsent ? const Value.absent() : Value(date),
      pinned: Value(pinned),
      words: words == null && nullToAbsent
          ? const Value.absent()
          : Value(words),
      openTasks: openTasks == null && nullToAbsent
          ? const Value.absent()
          : Value(openTasks),
    );
  }

  factory Note.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Note(
      id: serializer.fromJson<int>(json['id']),
      path: serializer.fromJson<String>(json['path']),
      parent: serializer.fromJson<int>(json['parent']),
      name: serializer.fromJson<String>(json['name']),
      nameKey: serializer.fromJson<String>(json['nameKey']),
      isDir: serializer.fromJson<bool>(json['isDir']),
      size: serializer.fromJson<int>(json['size']),
      modified: serializer.fromJson<DateTime>(json['modified']),
      created: serializer.fromJson<DateTime>(json['created']),
      sha256: serializer.fromJson<String?>(json['sha256']),
      title: serializer.fromJson<String?>(json['title']),
      date: serializer.fromJson<DateTime?>(json['date']),
      pinned: serializer.fromJson<bool>(json['pinned']),
      words: serializer.fromJson<int?>(json['words']),
      openTasks: serializer.fromJson<int?>(json['openTasks']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'path': serializer.toJson<String>(path),
      'parent': serializer.toJson<int>(parent),
      'name': serializer.toJson<String>(name),
      'nameKey': serializer.toJson<String>(nameKey),
      'isDir': serializer.toJson<bool>(isDir),
      'size': serializer.toJson<int>(size),
      'modified': serializer.toJson<DateTime>(modified),
      'created': serializer.toJson<DateTime>(created),
      'sha256': serializer.toJson<String?>(sha256),
      'title': serializer.toJson<String?>(title),
      'date': serializer.toJson<DateTime?>(date),
      'pinned': serializer.toJson<bool>(pinned),
      'words': serializer.toJson<int?>(words),
      'openTasks': serializer.toJson<int?>(openTasks),
    };
  }

  Note copyWith({
    int? id,
    String? path,
    int? parent,
    String? name,
    String? nameKey,
    bool? isDir,
    int? size,
    DateTime? modified,
    DateTime? created,
    Value<String?> sha256 = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<DateTime?> date = const Value.absent(),
    bool? pinned,
    Value<int?> words = const Value.absent(),
    Value<int?> openTasks = const Value.absent(),
  }) => Note(
    id: id ?? this.id,
    path: path ?? this.path,
    parent: parent ?? this.parent,
    name: name ?? this.name,
    nameKey: nameKey ?? this.nameKey,
    isDir: isDir ?? this.isDir,
    size: size ?? this.size,
    modified: modified ?? this.modified,
    created: created ?? this.created,
    sha256: sha256.present ? sha256.value : this.sha256,
    title: title.present ? title.value : this.title,
    date: date.present ? date.value : this.date,
    pinned: pinned ?? this.pinned,
    words: words.present ? words.value : this.words,
    openTasks: openTasks.present ? openTasks.value : this.openTasks,
  );
  Note copyWithCompanion(NotesCompanion data) {
    return Note(
      id: data.id.present ? data.id.value : this.id,
      path: data.path.present ? data.path.value : this.path,
      parent: data.parent.present ? data.parent.value : this.parent,
      name: data.name.present ? data.name.value : this.name,
      nameKey: data.nameKey.present ? data.nameKey.value : this.nameKey,
      isDir: data.isDir.present ? data.isDir.value : this.isDir,
      size: data.size.present ? data.size.value : this.size,
      modified: data.modified.present ? data.modified.value : this.modified,
      created: data.created.present ? data.created.value : this.created,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      title: data.title.present ? data.title.value : this.title,
      date: data.date.present ? data.date.value : this.date,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      words: data.words.present ? data.words.value : this.words,
      openTasks: data.openTasks.present ? data.openTasks.value : this.openTasks,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Note(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('parent: $parent, ')
          ..write('name: $name, ')
          ..write('nameKey: $nameKey, ')
          ..write('isDir: $isDir, ')
          ..write('size: $size, ')
          ..write('modified: $modified, ')
          ..write('created: $created, ')
          ..write('sha256: $sha256, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('pinned: $pinned, ')
          ..write('words: $words, ')
          ..write('openTasks: $openTasks')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    path,
    parent,
    name,
    nameKey,
    isDir,
    size,
    modified,
    created,
    sha256,
    title,
    date,
    pinned,
    words,
    openTasks,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Note &&
          other.id == this.id &&
          other.path == this.path &&
          other.parent == this.parent &&
          other.name == this.name &&
          other.nameKey == this.nameKey &&
          other.isDir == this.isDir &&
          other.size == this.size &&
          other.modified == this.modified &&
          other.created == this.created &&
          other.sha256 == this.sha256 &&
          other.title == this.title &&
          other.date == this.date &&
          other.pinned == this.pinned &&
          other.words == this.words &&
          other.openTasks == this.openTasks);
}

class NotesCompanion extends UpdateCompanion<Note> {
  final Value<int> id;
  final Value<String> path;
  final Value<int> parent;
  final Value<String> name;
  final Value<String> nameKey;
  final Value<bool> isDir;
  final Value<int> size;
  final Value<DateTime> modified;
  final Value<DateTime> created;
  final Value<String?> sha256;
  final Value<String?> title;
  final Value<DateTime?> date;
  final Value<bool> pinned;
  final Value<int?> words;
  final Value<int?> openTasks;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.path = const Value.absent(),
    this.parent = const Value.absent(),
    this.name = const Value.absent(),
    this.nameKey = const Value.absent(),
    this.isDir = const Value.absent(),
    this.size = const Value.absent(),
    this.modified = const Value.absent(),
    this.created = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.pinned = const Value.absent(),
    this.words = const Value.absent(),
    this.openTasks = const Value.absent(),
  });
  NotesCompanion.insert({
    this.id = const Value.absent(),
    required String path,
    required int parent,
    required String name,
    required String nameKey,
    required bool isDir,
    required int size,
    required DateTime modified,
    required DateTime created,
    this.sha256 = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.pinned = const Value.absent(),
    this.words = const Value.absent(),
    this.openTasks = const Value.absent(),
  }) : path = Value(path),
       parent = Value(parent),
       name = Value(name),
       nameKey = Value(nameKey),
       isDir = Value(isDir),
       size = Value(size),
       modified = Value(modified),
       created = Value(created);
  static Insertable<Note> custom({
    Expression<int>? id,
    Expression<String>? path,
    Expression<int>? parent,
    Expression<String>? name,
    Expression<String>? nameKey,
    Expression<bool>? isDir,
    Expression<int>? size,
    Expression<DateTime>? modified,
    Expression<DateTime>? created,
    Expression<String>? sha256,
    Expression<String>? title,
    Expression<DateTime>? date,
    Expression<bool>? pinned,
    Expression<int>? words,
    Expression<int>? openTasks,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (path != null) 'path': path,
      if (parent != null) 'parent': parent,
      if (name != null) 'name': name,
      if (nameKey != null) 'name_key': nameKey,
      if (isDir != null) 'is_dir': isDir,
      if (size != null) 'size': size,
      if (modified != null) 'modified': modified,
      if (created != null) 'created': created,
      if (sha256 != null) 'sha256': sha256,
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (pinned != null) 'pinned': pinned,
      if (words != null) 'words': words,
      if (openTasks != null) 'open_tasks': openTasks,
    });
  }

  NotesCompanion copyWith({
    Value<int>? id,
    Value<String>? path,
    Value<int>? parent,
    Value<String>? name,
    Value<String>? nameKey,
    Value<bool>? isDir,
    Value<int>? size,
    Value<DateTime>? modified,
    Value<DateTime>? created,
    Value<String?>? sha256,
    Value<String?>? title,
    Value<DateTime?>? date,
    Value<bool>? pinned,
    Value<int?>? words,
    Value<int?>? openTasks,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      path: path ?? this.path,
      parent: parent ?? this.parent,
      name: name ?? this.name,
      nameKey: nameKey ?? this.nameKey,
      isDir: isDir ?? this.isDir,
      size: size ?? this.size,
      modified: modified ?? this.modified,
      created: created ?? this.created,
      sha256: sha256 ?? this.sha256,
      title: title ?? this.title,
      date: date ?? this.date,
      pinned: pinned ?? this.pinned,
      words: words ?? this.words,
      openTasks: openTasks ?? this.openTasks,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (parent.present) {
      map['parent'] = Variable<int>(parent.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameKey.present) {
      map['name_key'] = Variable<String>(nameKey.value);
    }
    if (isDir.present) {
      map['is_dir'] = Variable<bool>(isDir.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (modified.present) {
      map['modified'] = Variable<DateTime>(modified.value);
    }
    if (created.present) {
      map['created'] = Variable<DateTime>(created.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (words.present) {
      map['words'] = Variable<int>(words.value);
    }
    if (openTasks.present) {
      map['open_tasks'] = Variable<int>(openTasks.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('path: $path, ')
          ..write('parent: $parent, ')
          ..write('name: $name, ')
          ..write('nameKey: $nameKey, ')
          ..write('isDir: $isDir, ')
          ..write('size: $size, ')
          ..write('modified: $modified, ')
          ..write('created: $created, ')
          ..write('sha256: $sha256, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('pinned: $pinned, ')
          ..write('words: $words, ')
          ..write('openTasks: $openTasks')
          ..write(')'))
        .toString();
  }
}

class $NoteStemsTable extends NoteStems
    with TableInfo<$NoteStemsTable, NoteStem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteStemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stemMeta = const VerificationMeta('stem');
  @override
  late final GeneratedColumn<String> stem = GeneratedColumn<String>(
    'stem',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'COLLATE NOCASE',
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [stem, noteId, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_stems';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteStem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('stem')) {
      context.handle(
        _stemMeta,
        stem.isAcceptableOrUnknown(data['stem']!, _stemMeta),
      );
    } else if (isInserting) {
      context.missing(_stemMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stem, noteId, source};
  @override
  NoteStem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteStem(
      stem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stem'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $NoteStemsTable createAlias(String alias) {
    return $NoteStemsTable(attachedDatabase, alias);
  }
}

class NoteStem extends DataClass implements Insertable<NoteStem> {
  /// The normalized (lowercased) stem or alias text.
  final String stem;

  /// The id of the note row the stem points at.
  final int noteId;

  /// Where the stem came from: `file` (the filename stem) or `alias`
  /// (a frontmatter alias).
  final String source;
  const NoteStem({
    required this.stem,
    required this.noteId,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['stem'] = Variable<String>(stem);
    map['note_id'] = Variable<int>(noteId);
    map['source'] = Variable<String>(source);
    return map;
  }

  NoteStemsCompanion toCompanion(bool nullToAbsent) {
    return NoteStemsCompanion(
      stem: Value(stem),
      noteId: Value(noteId),
      source: Value(source),
    );
  }

  factory NoteStem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteStem(
      stem: serializer.fromJson<String>(json['stem']),
      noteId: serializer.fromJson<int>(json['noteId']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stem': serializer.toJson<String>(stem),
      'noteId': serializer.toJson<int>(noteId),
      'source': serializer.toJson<String>(source),
    };
  }

  NoteStem copyWith({String? stem, int? noteId, String? source}) => NoteStem(
    stem: stem ?? this.stem,
    noteId: noteId ?? this.noteId,
    source: source ?? this.source,
  );
  NoteStem copyWithCompanion(NoteStemsCompanion data) {
    return NoteStem(
      stem: data.stem.present ? data.stem.value : this.stem,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteStem(')
          ..write('stem: $stem, ')
          ..write('noteId: $noteId, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(stem, noteId, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteStem &&
          other.stem == this.stem &&
          other.noteId == this.noteId &&
          other.source == this.source);
}

class NoteStemsCompanion extends UpdateCompanion<NoteStem> {
  final Value<String> stem;
  final Value<int> noteId;
  final Value<String> source;
  final Value<int> rowid;
  const NoteStemsCompanion({
    this.stem = const Value.absent(),
    this.noteId = const Value.absent(),
    this.source = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteStemsCompanion.insert({
    required String stem,
    required int noteId,
    required String source,
    this.rowid = const Value.absent(),
  }) : stem = Value(stem),
       noteId = Value(noteId),
       source = Value(source);
  static Insertable<NoteStem> custom({
    Expression<String>? stem,
    Expression<int>? noteId,
    Expression<String>? source,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stem != null) 'stem': stem,
      if (noteId != null) 'note_id': noteId,
      if (source != null) 'source': source,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteStemsCompanion copyWith({
    Value<String>? stem,
    Value<int>? noteId,
    Value<String>? source,
    Value<int>? rowid,
  }) {
    return NoteStemsCompanion(
      stem: stem ?? this.stem,
      noteId: noteId ?? this.noteId,
      source: source ?? this.source,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stem.present) {
      map['stem'] = Variable<String>(stem.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteStemsCompanion(')
          ..write('stem: $stem, ')
          ..write('noteId: $noteId, ')
          ..write('source: $source, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  /// The normalized tag name.
  final String name;
  const Tag({required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(name: Value(name));
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(name: serializer.fromJson<String>(json['name']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'name': serializer.toJson<String>(name)};
  }

  Tag copyWith({String? name}) => Tag(name: name ?? this.name);
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(name: data.name.present ? data.name.value : this.name);
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => name.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Tag && other.name == this.name);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> name;
  final Value<int> rowid;
  const TagsCompanion({
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TagsCompanion.insert({
    required String name,
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Tag> custom({
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TagsCompanion copyWith({Value<String>? name, Value<int>? rowid}) {
    return TagsCompanion(name: name ?? this.name, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteTagsTable extends NoteTags with TableInfo<$NoteTagsTable, NoteTag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteTagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isFrontmatterMeta = const VerificationMeta(
    'isFrontmatter',
  );
  @override
  late final GeneratedColumn<bool> isFrontmatter = GeneratedColumn<bool>(
    'is_frontmatter',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_frontmatter" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [tag, noteId, isFrontmatter];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteTag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    } else if (isInserting) {
      context.missing(_tagMeta);
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('is_frontmatter')) {
      context.handle(
        _isFrontmatterMeta,
        isFrontmatter.isAcceptableOrUnknown(
          data['is_frontmatter']!,
          _isFrontmatterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_isFrontmatterMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tag, noteId, isFrontmatter};
  @override
  NoteTag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteTag(
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      isFrontmatter: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_frontmatter'],
      )!,
    );
  }

  @override
  $NoteTagsTable createAlias(String alias) {
    return $NoteTagsTable(attachedDatabase, alias);
  }
}

class NoteTag extends DataClass implements Insertable<NoteTag> {
  /// The normalized tag name (see [Tags]).
  final String tag;

  /// The ids of the note row.
  final int noteId;

  /// Whether the tag came from frontmatter (true) or inline `#tag` (false).
  final bool isFrontmatter;
  const NoteTag({
    required this.tag,
    required this.noteId,
    required this.isFrontmatter,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tag'] = Variable<String>(tag);
    map['note_id'] = Variable<int>(noteId);
    map['is_frontmatter'] = Variable<bool>(isFrontmatter);
    return map;
  }

  NoteTagsCompanion toCompanion(bool nullToAbsent) {
    return NoteTagsCompanion(
      tag: Value(tag),
      noteId: Value(noteId),
      isFrontmatter: Value(isFrontmatter),
    );
  }

  factory NoteTag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteTag(
      tag: serializer.fromJson<String>(json['tag']),
      noteId: serializer.fromJson<int>(json['noteId']),
      isFrontmatter: serializer.fromJson<bool>(json['isFrontmatter']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tag': serializer.toJson<String>(tag),
      'noteId': serializer.toJson<int>(noteId),
      'isFrontmatter': serializer.toJson<bool>(isFrontmatter),
    };
  }

  NoteTag copyWith({String? tag, int? noteId, bool? isFrontmatter}) => NoteTag(
    tag: tag ?? this.tag,
    noteId: noteId ?? this.noteId,
    isFrontmatter: isFrontmatter ?? this.isFrontmatter,
  );
  NoteTag copyWithCompanion(NoteTagsCompanion data) {
    return NoteTag(
      tag: data.tag.present ? data.tag.value : this.tag,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      isFrontmatter: data.isFrontmatter.present
          ? data.isFrontmatter.value
          : this.isFrontmatter,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteTag(')
          ..write('tag: $tag, ')
          ..write('noteId: $noteId, ')
          ..write('isFrontmatter: $isFrontmatter')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tag, noteId, isFrontmatter);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteTag &&
          other.tag == this.tag &&
          other.noteId == this.noteId &&
          other.isFrontmatter == this.isFrontmatter);
}

class NoteTagsCompanion extends UpdateCompanion<NoteTag> {
  final Value<String> tag;
  final Value<int> noteId;
  final Value<bool> isFrontmatter;
  final Value<int> rowid;
  const NoteTagsCompanion({
    this.tag = const Value.absent(),
    this.noteId = const Value.absent(),
    this.isFrontmatter = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteTagsCompanion.insert({
    required String tag,
    required int noteId,
    required bool isFrontmatter,
    this.rowid = const Value.absent(),
  }) : tag = Value(tag),
       noteId = Value(noteId),
       isFrontmatter = Value(isFrontmatter);
  static Insertable<NoteTag> custom({
    Expression<String>? tag,
    Expression<int>? noteId,
    Expression<bool>? isFrontmatter,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tag != null) 'tag': tag,
      if (noteId != null) 'note_id': noteId,
      if (isFrontmatter != null) 'is_frontmatter': isFrontmatter,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteTagsCompanion copyWith({
    Value<String>? tag,
    Value<int>? noteId,
    Value<bool>? isFrontmatter,
    Value<int>? rowid,
  }) {
    return NoteTagsCompanion(
      tag: tag ?? this.tag,
      noteId: noteId ?? this.noteId,
      isFrontmatter: isFrontmatter ?? this.isFrontmatter,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (isFrontmatter.present) {
      map['is_frontmatter'] = Variable<bool>(isFrontmatter.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteTagsCompanion(')
          ..write('tag: $tag, ')
          ..write('noteId: $noteId, ')
          ..write('isFrontmatter: $isFrontmatter, ')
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
  static const VerificationMeta _fromNoteMeta = const VerificationMeta(
    'fromNote',
  );
  @override
  late final GeneratedColumn<int> fromNote = GeneratedColumn<int>(
    'from_note',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toNoteMeta = const VerificationMeta('toNote');
  @override
  late final GeneratedColumn<int> toNote = GeneratedColumn<int>(
    'to_note',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  @override
  List<GeneratedColumn> get $columns => [fromNote, toNote, kind];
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
    if (data.containsKey('from_note')) {
      context.handle(
        _fromNoteMeta,
        fromNote.isAcceptableOrUnknown(data['from_note']!, _fromNoteMeta),
      );
    } else if (isInserting) {
      context.missing(_fromNoteMeta);
    }
    if (data.containsKey('to_note')) {
      context.handle(
        _toNoteMeta,
        toNote.isAcceptableOrUnknown(data['to_note']!, _toNoteMeta),
      );
    } else if (isInserting) {
      context.missing(_toNoteMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fromNote, toNote, kind};
  @override
  NoteLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteLink(
      fromNote: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}from_note'],
      )!,
      toNote: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_note'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $NoteLinksTable createAlias(String alias) {
    return $NoteLinksTable(attachedDatabase, alias);
  }
}

class NoteLink extends DataClass implements Insertable<NoteLink> {
  /// The id of the note containing the link.
  final int fromNote;

  /// The id of the linked note, or of the file.
  final int toNote;

  /// How it is named ([LinkKind]): `wiki` (`[[…]]`) or `md` (`[t](p)`),
  /// `propNote` or `propNoteMd` for the same in a property (#1588), and
  /// for a file also `html` (`<img src>`), `prop` or `propWiki` (a
  /// property's value).
  final String kind;
  const NoteLink({
    required this.fromNote,
    required this.toNote,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['from_note'] = Variable<int>(fromNote);
    map['to_note'] = Variable<int>(toNote);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  NoteLinksCompanion toCompanion(bool nullToAbsent) {
    return NoteLinksCompanion(
      fromNote: Value(fromNote),
      toNote: Value(toNote),
      kind: Value(kind),
    );
  }

  factory NoteLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteLink(
      fromNote: serializer.fromJson<int>(json['fromNote']),
      toNote: serializer.fromJson<int>(json['toNote']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fromNote': serializer.toJson<int>(fromNote),
      'toNote': serializer.toJson<int>(toNote),
      'kind': serializer.toJson<String>(kind),
    };
  }

  NoteLink copyWith({int? fromNote, int? toNote, String? kind}) => NoteLink(
    fromNote: fromNote ?? this.fromNote,
    toNote: toNote ?? this.toNote,
    kind: kind ?? this.kind,
  );
  NoteLink copyWithCompanion(NoteLinksCompanion data) {
    return NoteLink(
      fromNote: data.fromNote.present ? data.fromNote.value : this.fromNote,
      toNote: data.toNote.present ? data.toNote.value : this.toNote,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteLink(')
          ..write('fromNote: $fromNote, ')
          ..write('toNote: $toNote, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(fromNote, toNote, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteLink &&
          other.fromNote == this.fromNote &&
          other.toNote == this.toNote &&
          other.kind == this.kind);
}

class NoteLinksCompanion extends UpdateCompanion<NoteLink> {
  final Value<int> fromNote;
  final Value<int> toNote;
  final Value<String> kind;
  final Value<int> rowid;
  const NoteLinksCompanion({
    this.fromNote = const Value.absent(),
    this.toNote = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteLinksCompanion.insert({
    required int fromNote,
    required int toNote,
    required String kind,
    this.rowid = const Value.absent(),
  }) : fromNote = Value(fromNote),
       toNote = Value(toNote),
       kind = Value(kind);
  static Insertable<NoteLink> custom({
    Expression<int>? fromNote,
    Expression<int>? toNote,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fromNote != null) 'from_note': fromNote,
      if (toNote != null) 'to_note': toNote,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteLinksCompanion copyWith({
    Value<int>? fromNote,
    Value<int>? toNote,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return NoteLinksCompanion(
      fromNote: fromNote ?? this.fromNote,
      toNote: toNote ?? this.toNote,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fromNote.present) {
      map['from_note'] = Variable<int>(fromNote.value);
    }
    if (toNote.present) {
      map['to_note'] = Variable<int>(toNote.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteLinksCompanion(')
          ..write('fromNote: $fromNote, ')
          ..write('toNote: $toNote, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FrontmatterFieldsTable extends FrontmatterFields
    with TableInfo<$FrontmatterFieldsTable, FrontmatterField> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FrontmatterFieldsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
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
    $customConstraints: 'COLLATE NOCASE',
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<double> number = GeneratedColumn<double>(
    'number',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [noteId, key, value, number, day];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'frontmatter_fields';
  @override
  VerificationContext validateIntegrity(
    Insertable<FrontmatterField> instance, {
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
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId, key, value};
  @override
  FrontmatterField map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FrontmatterField(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}number'],
      ),
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      ),
    );
  }

  @override
  $FrontmatterFieldsTable createAlias(String alias) {
    return $FrontmatterFieldsTable(attachedDatabase, alias);
  }
}

class FrontmatterField extends DataClass
    implements Insertable<FrontmatterField> {
  /// The id of the note the field belongs to.
  final int noteId;

  /// The key, lowercased; dotted for a nested map's leaf.
  final String key;

  /// One of the key's values, as text; compared without regard to case.
  final String value;

  /// The number [value] writes; null for any other text (#1598).
  final double? number;

  /// The day [value] writes, as `dayWorth` counts it; null for any other text.
  final int? day;
  const FrontmatterField({
    required this.noteId,
    required this.key,
    required this.value,
    this.number,
    this.day,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<int>(noteId);
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    if (!nullToAbsent || number != null) {
      map['number'] = Variable<double>(number);
    }
    if (!nullToAbsent || day != null) {
      map['day'] = Variable<int>(day);
    }
    return map;
  }

  FrontmatterFieldsCompanion toCompanion(bool nullToAbsent) {
    return FrontmatterFieldsCompanion(
      noteId: Value(noteId),
      key: Value(key),
      value: Value(value),
      number: number == null && nullToAbsent
          ? const Value.absent()
          : Value(number),
      day: day == null && nullToAbsent ? const Value.absent() : Value(day),
    );
  }

  factory FrontmatterField.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FrontmatterField(
      noteId: serializer.fromJson<int>(json['noteId']),
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      number: serializer.fromJson<double?>(json['number']),
      day: serializer.fromJson<int?>(json['day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<int>(noteId),
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'number': serializer.toJson<double?>(number),
      'day': serializer.toJson<int?>(day),
    };
  }

  FrontmatterField copyWith({
    int? noteId,
    String? key,
    String? value,
    Value<double?> number = const Value.absent(),
    Value<int?> day = const Value.absent(),
  }) => FrontmatterField(
    noteId: noteId ?? this.noteId,
    key: key ?? this.key,
    value: value ?? this.value,
    number: number.present ? number.value : this.number,
    day: day.present ? day.value : this.day,
  );
  FrontmatterField copyWithCompanion(FrontmatterFieldsCompanion data) {
    return FrontmatterField(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      number: data.number.present ? data.number.value : this.number,
      day: data.day.present ? data.day.value : this.day,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FrontmatterField(')
          ..write('noteId: $noteId, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('number: $number, ')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(noteId, key, value, number, day);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FrontmatterField &&
          other.noteId == this.noteId &&
          other.key == this.key &&
          other.value == this.value &&
          other.number == this.number &&
          other.day == this.day);
}

class FrontmatterFieldsCompanion extends UpdateCompanion<FrontmatterField> {
  final Value<int> noteId;
  final Value<String> key;
  final Value<String> value;
  final Value<double?> number;
  final Value<int?> day;
  final Value<int> rowid;
  const FrontmatterFieldsCompanion({
    this.noteId = const Value.absent(),
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.number = const Value.absent(),
    this.day = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FrontmatterFieldsCompanion.insert({
    required int noteId,
    required String key,
    required String value,
    this.number = const Value.absent(),
    this.day = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       key = Value(key),
       value = Value(value);
  static Insertable<FrontmatterField> custom({
    Expression<int>? noteId,
    Expression<String>? key,
    Expression<String>? value,
    Expression<double>? number,
    Expression<int>? day,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (number != null) 'number': number,
      if (day != null) 'day': day,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FrontmatterFieldsCompanion copyWith({
    Value<int>? noteId,
    Value<String>? key,
    Value<String>? value,
    Value<double?>? number,
    Value<int?>? day,
    Value<int>? rowid,
  }) {
    return FrontmatterFieldsCompanion(
      noteId: noteId ?? this.noteId,
      key: key ?? this.key,
      value: value ?? this.value,
      number: number ?? this.number,
      day: day ?? this.day,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (number.present) {
      map['number'] = Variable<double>(number.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FrontmatterFieldsCompanion(')
          ..write('noteId: $noteId, ')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('number: $number, ')
          ..write('day: $day, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingLinksTable extends PendingLinks
    with TableInfo<$PendingLinksTable, PendingLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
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
  @override
  List<GeneratedColumn> get $columns => [noteId, target, kind];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<PendingLink> instance, {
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
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId, target, kind};
  @override
  PendingLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PendingLink(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
    );
  }

  @override
  $PendingLinksTable createAlias(String alias) {
    return $PendingLinksTable(attachedDatabase, alias);
  }
}

class PendingLink extends DataClass implements Insertable<PendingLink> {
  /// The id of the note the link is written in.
  final int noteId;

  /// The target text as written.
  final String target;

  /// How the target is named ([LinkKind]), as in [NoteLinks].
  final String kind;
  const PendingLink({
    required this.noteId,
    required this.target,
    required this.kind,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<int>(noteId);
    map['target'] = Variable<String>(target);
    map['kind'] = Variable<String>(kind);
    return map;
  }

  PendingLinksCompanion toCompanion(bool nullToAbsent) {
    return PendingLinksCompanion(
      noteId: Value(noteId),
      target: Value(target),
      kind: Value(kind),
    );
  }

  factory PendingLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PendingLink(
      noteId: serializer.fromJson<int>(json['noteId']),
      target: serializer.fromJson<String>(json['target']),
      kind: serializer.fromJson<String>(json['kind']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<int>(noteId),
      'target': serializer.toJson<String>(target),
      'kind': serializer.toJson<String>(kind),
    };
  }

  PendingLink copyWith({int? noteId, String? target, String? kind}) =>
      PendingLink(
        noteId: noteId ?? this.noteId,
        target: target ?? this.target,
        kind: kind ?? this.kind,
      );
  PendingLink copyWithCompanion(PendingLinksCompanion data) {
    return PendingLink(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      target: data.target.present ? data.target.value : this.target,
      kind: data.kind.present ? data.kind.value : this.kind,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PendingLink(')
          ..write('noteId: $noteId, ')
          ..write('target: $target, ')
          ..write('kind: $kind')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(noteId, target, kind);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PendingLink &&
          other.noteId == this.noteId &&
          other.target == this.target &&
          other.kind == this.kind);
}

class PendingLinksCompanion extends UpdateCompanion<PendingLink> {
  final Value<int> noteId;
  final Value<String> target;
  final Value<String> kind;
  final Value<int> rowid;
  const PendingLinksCompanion({
    this.noteId = const Value.absent(),
    this.target = const Value.absent(),
    this.kind = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingLinksCompanion.insert({
    required int noteId,
    required String target,
    required String kind,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       target = Value(target),
       kind = Value(kind);
  static Insertable<PendingLink> custom({
    Expression<int>? noteId,
    Expression<String>? target,
    Expression<String>? kind,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (target != null) 'target': target,
      if (kind != null) 'kind': kind,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingLinksCompanion copyWith({
    Value<int>? noteId,
    Value<String>? target,
    Value<String>? kind,
    Value<int>? rowid,
  }) {
    return PendingLinksCompanion(
      noteId: noteId ?? this.noteId,
      target: target ?? this.target,
      kind: kind ?? this.kind,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingLinksCompanion(')
          ..write('noteId: $noteId, ')
          ..write('target: $target, ')
          ..write('kind: $kind, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DanglingLinksTable extends DanglingLinks
    with TableInfo<$DanglingLinksTable, DanglingLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DanglingLinksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stemMeta = const VerificationMeta('stem');
  @override
  late final GeneratedColumn<String> stem = GeneratedColumn<String>(
    'stem',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'COLLATE NOCASE',
  );
  static const VerificationMeta _targetMeta = const VerificationMeta('target');
  @override
  late final GeneratedColumn<String> target = GeneratedColumn<String>(
    'target',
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
  static const VerificationMeta _foundMeta = const VerificationMeta('found');
  @override
  late final GeneratedColumn<bool> found = GeneratedColumn<bool>(
    'found',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("found" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [noteId, stem, target, kind, found];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dangling_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<DanglingLink> instance, {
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
    if (data.containsKey('stem')) {
      context.handle(
        _stemMeta,
        stem.isAcceptableOrUnknown(data['stem']!, _stemMeta),
      );
    } else if (isInserting) {
      context.missing(_stemMeta);
    }
    if (data.containsKey('target')) {
      context.handle(
        _targetMeta,
        target.isAcceptableOrUnknown(data['target']!, _targetMeta),
      );
    } else if (isInserting) {
      context.missing(_targetMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('found')) {
      context.handle(
        _foundMeta,
        found.isAcceptableOrUnknown(data['found']!, _foundMeta),
      );
    } else if (isInserting) {
      context.missing(_foundMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId, target, kind, stem};
  @override
  DanglingLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DanglingLink(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      stem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stem'],
      )!,
      target: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      found: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}found'],
      )!,
    );
  }

  @override
  $DanglingLinksTable createAlias(String alias) {
    return $DanglingLinksTable(attachedDatabase, alias);
  }
}

class DanglingLink extends DataClass implements Insertable<DanglingLink> {
  /// The id of the note the link is written in.
  final int noteId;

  /// The stem a note answers the link by, lowercased.
  final String stem;

  /// The target text as written.
  final String target;

  /// How the target is named ([LinkKind]), as in [NoteLinks].
  final String kind;

  /// Whether it names a file and has an edge to it: kept for when the file
  /// goes, and not asked about until then (#1579).
  final bool found;
  const DanglingLink({
    required this.noteId,
    required this.stem,
    required this.target,
    required this.kind,
    required this.found,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<int>(noteId);
    map['stem'] = Variable<String>(stem);
    map['target'] = Variable<String>(target);
    map['kind'] = Variable<String>(kind);
    map['found'] = Variable<bool>(found);
    return map;
  }

  DanglingLinksCompanion toCompanion(bool nullToAbsent) {
    return DanglingLinksCompanion(
      noteId: Value(noteId),
      stem: Value(stem),
      target: Value(target),
      kind: Value(kind),
      found: Value(found),
    );
  }

  factory DanglingLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DanglingLink(
      noteId: serializer.fromJson<int>(json['noteId']),
      stem: serializer.fromJson<String>(json['stem']),
      target: serializer.fromJson<String>(json['target']),
      kind: serializer.fromJson<String>(json['kind']),
      found: serializer.fromJson<bool>(json['found']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<int>(noteId),
      'stem': serializer.toJson<String>(stem),
      'target': serializer.toJson<String>(target),
      'kind': serializer.toJson<String>(kind),
      'found': serializer.toJson<bool>(found),
    };
  }

  DanglingLink copyWith({
    int? noteId,
    String? stem,
    String? target,
    String? kind,
    bool? found,
  }) => DanglingLink(
    noteId: noteId ?? this.noteId,
    stem: stem ?? this.stem,
    target: target ?? this.target,
    kind: kind ?? this.kind,
    found: found ?? this.found,
  );
  DanglingLink copyWithCompanion(DanglingLinksCompanion data) {
    return DanglingLink(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      stem: data.stem.present ? data.stem.value : this.stem,
      target: data.target.present ? data.target.value : this.target,
      kind: data.kind.present ? data.kind.value : this.kind,
      found: data.found.present ? data.found.value : this.found,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DanglingLink(')
          ..write('noteId: $noteId, ')
          ..write('stem: $stem, ')
          ..write('target: $target, ')
          ..write('kind: $kind, ')
          ..write('found: $found')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(noteId, stem, target, kind, found);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DanglingLink &&
          other.noteId == this.noteId &&
          other.stem == this.stem &&
          other.target == this.target &&
          other.kind == this.kind &&
          other.found == this.found);
}

class DanglingLinksCompanion extends UpdateCompanion<DanglingLink> {
  final Value<int> noteId;
  final Value<String> stem;
  final Value<String> target;
  final Value<String> kind;
  final Value<bool> found;
  final Value<int> rowid;
  const DanglingLinksCompanion({
    this.noteId = const Value.absent(),
    this.stem = const Value.absent(),
    this.target = const Value.absent(),
    this.kind = const Value.absent(),
    this.found = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DanglingLinksCompanion.insert({
    required int noteId,
    required String stem,
    required String target,
    required String kind,
    required bool found,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       stem = Value(stem),
       target = Value(target),
       kind = Value(kind),
       found = Value(found);
  static Insertable<DanglingLink> custom({
    Expression<int>? noteId,
    Expression<String>? stem,
    Expression<String>? target,
    Expression<String>? kind,
    Expression<bool>? found,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (stem != null) 'stem': stem,
      if (target != null) 'target': target,
      if (kind != null) 'kind': kind,
      if (found != null) 'found': found,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DanglingLinksCompanion copyWith({
    Value<int>? noteId,
    Value<String>? stem,
    Value<String>? target,
    Value<String>? kind,
    Value<bool>? found,
    Value<int>? rowid,
  }) {
    return DanglingLinksCompanion(
      noteId: noteId ?? this.noteId,
      stem: stem ?? this.stem,
      target: target ?? this.target,
      kind: kind ?? this.kind,
      found: found ?? this.found,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (stem.present) {
      map['stem'] = Variable<String>(stem.value);
    }
    if (target.present) {
      map['target'] = Variable<String>(target.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (found.present) {
      map['found'] = Variable<bool>(found.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DanglingLinksCompanion(')
          ..write('noteId: $noteId, ')
          ..write('stem: $stem, ')
          ..write('target: $target, ')
          ..write('kind: $kind, ')
          ..write('found: $found, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteHeadingsTable extends NoteHeadings
    with TableInfo<$NoteHeadingsTable, NoteHeading> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteHeadingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineMeta = const VerificationMeta('line');
  @override
  late final GeneratedColumn<int> line = GeneratedColumn<int>(
    'line',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _headingMeta = const VerificationMeta(
    'heading',
  );
  @override
  late final GeneratedColumn<String> heading = GeneratedColumn<String>(
    'heading',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [noteId, line, level, heading];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_headings';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteHeading> instance, {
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
    if (data.containsKey('line')) {
      context.handle(
        _lineMeta,
        line.isAcceptableOrUnknown(data['line']!, _lineMeta),
      );
    } else if (isInserting) {
      context.missing(_lineMeta);
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('heading')) {
      context.handle(
        _headingMeta,
        heading.isAcceptableOrUnknown(data['heading']!, _headingMeta),
      );
    } else if (isInserting) {
      context.missing(_headingMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId, line};
  @override
  NoteHeading map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteHeading(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      line: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      heading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}heading'],
      )!,
    );
  }

  @override
  $NoteHeadingsTable createAlias(String alias) {
    return $NoteHeadingsTable(attachedDatabase, alias);
  }
}

class NoteHeading extends DataClass implements Insertable<NoteHeading> {
  /// The id of the note the heading is in.
  final int noteId;

  /// The logical line the heading is on.
  final int line;

  /// The heading level, 1..6.
  final int level;

  /// The heading text, as the outline reads it.
  final String heading;
  const NoteHeading({
    required this.noteId,
    required this.line,
    required this.level,
    required this.heading,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<int>(noteId);
    map['line'] = Variable<int>(line);
    map['level'] = Variable<int>(level);
    map['heading'] = Variable<String>(heading);
    return map;
  }

  NoteHeadingsCompanion toCompanion(bool nullToAbsent) {
    return NoteHeadingsCompanion(
      noteId: Value(noteId),
      line: Value(line),
      level: Value(level),
      heading: Value(heading),
    );
  }

  factory NoteHeading.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteHeading(
      noteId: serializer.fromJson<int>(json['noteId']),
      line: serializer.fromJson<int>(json['line']),
      level: serializer.fromJson<int>(json['level']),
      heading: serializer.fromJson<String>(json['heading']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<int>(noteId),
      'line': serializer.toJson<int>(line),
      'level': serializer.toJson<int>(level),
      'heading': serializer.toJson<String>(heading),
    };
  }

  NoteHeading copyWith({int? noteId, int? line, int? level, String? heading}) =>
      NoteHeading(
        noteId: noteId ?? this.noteId,
        line: line ?? this.line,
        level: level ?? this.level,
        heading: heading ?? this.heading,
      );
  NoteHeading copyWithCompanion(NoteHeadingsCompanion data) {
    return NoteHeading(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      line: data.line.present ? data.line.value : this.line,
      level: data.level.present ? data.level.value : this.level,
      heading: data.heading.present ? data.heading.value : this.heading,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteHeading(')
          ..write('noteId: $noteId, ')
          ..write('line: $line, ')
          ..write('level: $level, ')
          ..write('heading: $heading')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(noteId, line, level, heading);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteHeading &&
          other.noteId == this.noteId &&
          other.line == this.line &&
          other.level == this.level &&
          other.heading == this.heading);
}

class NoteHeadingsCompanion extends UpdateCompanion<NoteHeading> {
  final Value<int> noteId;
  final Value<int> line;
  final Value<int> level;
  final Value<String> heading;
  final Value<int> rowid;
  const NoteHeadingsCompanion({
    this.noteId = const Value.absent(),
    this.line = const Value.absent(),
    this.level = const Value.absent(),
    this.heading = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteHeadingsCompanion.insert({
    required int noteId,
    required int line,
    required int level,
    required String heading,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       line = Value(line),
       level = Value(level),
       heading = Value(heading);
  static Insertable<NoteHeading> custom({
    Expression<int>? noteId,
    Expression<int>? line,
    Expression<int>? level,
    Expression<String>? heading,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (line != null) 'line': line,
      if (level != null) 'level': level,
      if (heading != null) 'heading': heading,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteHeadingsCompanion copyWith({
    Value<int>? noteId,
    Value<int>? line,
    Value<int>? level,
    Value<String>? heading,
    Value<int>? rowid,
  }) {
    return NoteHeadingsCompanion(
      noteId: noteId ?? this.noteId,
      line: line ?? this.line,
      level: level ?? this.level,
      heading: heading ?? this.heading,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (line.present) {
      map['line'] = Variable<int>(line.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (heading.present) {
      map['heading'] = Variable<String>(heading.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteHeadingsCompanion(')
          ..write('noteId: $noteId, ')
          ..write('line: $line, ')
          ..write('level: $level, ')
          ..write('heading: $heading, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NoteBlocksTable extends NoteBlocks
    with TableInfo<$NoteBlocksTable, NoteBlock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteBlocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _blockIdMeta = const VerificationMeta(
    'blockId',
  );
  @override
  late final GeneratedColumn<String> blockId = GeneratedColumn<String>(
    'block_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lineMeta = const VerificationMeta('line');
  @override
  late final GeneratedColumn<int> line = GeneratedColumn<int>(
    'line',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _excerptMeta = const VerificationMeta(
    'excerpt',
  );
  @override
  late final GeneratedColumn<String> excerpt = GeneratedColumn<String>(
    'excerpt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [noteId, blockId, line, excerpt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_blocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteBlock> instance, {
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
    if (data.containsKey('block_id')) {
      context.handle(
        _blockIdMeta,
        blockId.isAcceptableOrUnknown(data['block_id']!, _blockIdMeta),
      );
    } else if (isInserting) {
      context.missing(_blockIdMeta);
    }
    if (data.containsKey('line')) {
      context.handle(
        _lineMeta,
        line.isAcceptableOrUnknown(data['line']!, _lineMeta),
      );
    } else if (isInserting) {
      context.missing(_lineMeta);
    }
    if (data.containsKey('excerpt')) {
      context.handle(
        _excerptMeta,
        excerpt.isAcceptableOrUnknown(data['excerpt']!, _excerptMeta),
      );
    } else if (isInserting) {
      context.missing(_excerptMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {noteId, blockId};
  @override
  NoteBlock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteBlock(
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      blockId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}block_id'],
      )!,
      line: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line'],
      )!,
      excerpt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}excerpt'],
      )!,
    );
  }

  @override
  $NoteBlocksTable createAlias(String alias) {
    return $NoteBlocksTable(attachedDatabase, alias);
  }
}

class NoteBlock extends DataClass implements Insertable<NoteBlock> {
  /// The id of the note the block is in.
  final int noteId;

  /// The block id, without its `^`.
  final String blockId;

  /// The line the block starts on.
  final int line;

  /// The block's first words, to tell one id from another in a list.
  final String excerpt;
  const NoteBlock({
    required this.noteId,
    required this.blockId,
    required this.line,
    required this.excerpt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['note_id'] = Variable<int>(noteId);
    map['block_id'] = Variable<String>(blockId);
    map['line'] = Variable<int>(line);
    map['excerpt'] = Variable<String>(excerpt);
    return map;
  }

  NoteBlocksCompanion toCompanion(bool nullToAbsent) {
    return NoteBlocksCompanion(
      noteId: Value(noteId),
      blockId: Value(blockId),
      line: Value(line),
      excerpt: Value(excerpt),
    );
  }

  factory NoteBlock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteBlock(
      noteId: serializer.fromJson<int>(json['noteId']),
      blockId: serializer.fromJson<String>(json['blockId']),
      line: serializer.fromJson<int>(json['line']),
      excerpt: serializer.fromJson<String>(json['excerpt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'noteId': serializer.toJson<int>(noteId),
      'blockId': serializer.toJson<String>(blockId),
      'line': serializer.toJson<int>(line),
      'excerpt': serializer.toJson<String>(excerpt),
    };
  }

  NoteBlock copyWith({
    int? noteId,
    String? blockId,
    int? line,
    String? excerpt,
  }) => NoteBlock(
    noteId: noteId ?? this.noteId,
    blockId: blockId ?? this.blockId,
    line: line ?? this.line,
    excerpt: excerpt ?? this.excerpt,
  );
  NoteBlock copyWithCompanion(NoteBlocksCompanion data) {
    return NoteBlock(
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      blockId: data.blockId.present ? data.blockId.value : this.blockId,
      line: data.line.present ? data.line.value : this.line,
      excerpt: data.excerpt.present ? data.excerpt.value : this.excerpt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteBlock(')
          ..write('noteId: $noteId, ')
          ..write('blockId: $blockId, ')
          ..write('line: $line, ')
          ..write('excerpt: $excerpt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(noteId, blockId, line, excerpt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteBlock &&
          other.noteId == this.noteId &&
          other.blockId == this.blockId &&
          other.line == this.line &&
          other.excerpt == this.excerpt);
}

class NoteBlocksCompanion extends UpdateCompanion<NoteBlock> {
  final Value<int> noteId;
  final Value<String> blockId;
  final Value<int> line;
  final Value<String> excerpt;
  final Value<int> rowid;
  const NoteBlocksCompanion({
    this.noteId = const Value.absent(),
    this.blockId = const Value.absent(),
    this.line = const Value.absent(),
    this.excerpt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoteBlocksCompanion.insert({
    required int noteId,
    required String blockId,
    required int line,
    required String excerpt,
    this.rowid = const Value.absent(),
  }) : noteId = Value(noteId),
       blockId = Value(blockId),
       line = Value(line),
       excerpt = Value(excerpt);
  static Insertable<NoteBlock> custom({
    Expression<int>? noteId,
    Expression<String>? blockId,
    Expression<int>? line,
    Expression<String>? excerpt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (noteId != null) 'note_id': noteId,
      if (blockId != null) 'block_id': blockId,
      if (line != null) 'line': line,
      if (excerpt != null) 'excerpt': excerpt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoteBlocksCompanion copyWith({
    Value<int>? noteId,
    Value<String>? blockId,
    Value<int>? line,
    Value<String>? excerpt,
    Value<int>? rowid,
  }) {
    return NoteBlocksCompanion(
      noteId: noteId ?? this.noteId,
      blockId: blockId ?? this.blockId,
      line: line ?? this.line,
      excerpt: excerpt ?? this.excerpt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (blockId.present) {
      map['block_id'] = Variable<String>(blockId.value);
    }
    if (line.present) {
      map['line'] = Variable<int>(line.value);
    }
    if (excerpt.present) {
      map['excerpt'] = Variable<String>(excerpt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteBlocksCompanion(')
          ..write('noteId: $noteId, ')
          ..write('blockId: $blockId, ')
          ..write('line: $line, ')
          ..write('excerpt: $excerpt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$IndexDatabase extends GeneratedDatabase {
  _$IndexDatabase(QueryExecutor e) : super(e);
  $IndexDatabaseManager get managers => $IndexDatabaseManager(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $NoteStemsTable noteStems = $NoteStemsTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $NoteTagsTable noteTags = $NoteTagsTable(this);
  late final $NoteLinksTable noteLinks = $NoteLinksTable(this);
  late final $FrontmatterFieldsTable frontmatterFields =
      $FrontmatterFieldsTable(this);
  late final $PendingLinksTable pendingLinks = $PendingLinksTable(this);
  late final $DanglingLinksTable danglingLinks = $DanglingLinksTable(this);
  late final $NoteHeadingsTable noteHeadings = $NoteHeadingsTable(this);
  late final $NoteBlocksTable noteBlocks = $NoteBlocksTable(this);
  late final Index notesDirPath = Index(
    'notes_dir_path',
    'CREATE INDEX notes_dir_path ON notes (is_dir, path)',
  );
  late final Index stemsNote = Index(
    'stems_note',
    'CREATE INDEX stems_note ON note_stems (note_id)',
  );
  late final Index noteTagsNote = Index(
    'note_tags_note',
    'CREATE INDEX note_tags_note ON note_tags (note_id)',
  );
  late final Index linksTo = Index(
    'links_to',
    'CREATE INDEX links_to ON note_links (to_note, from_note, kind)',
  );
  late final Index fieldsKeyValue = Index(
    'fields_key_value',
    'CREATE INDEX fields_key_value ON frontmatter_fields ("key", value, note_id)',
  );
  late final Index fieldsKeyWorth = Index(
    'fields_key_worth',
    'CREATE INDEX fields_key_worth ON frontmatter_fields ("key", number, day, value, note_id)',
  );
  late final Index danglingStem = Index(
    'dangling_stem',
    'CREATE INDEX dangling_stem ON dangling_links (stem)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    notes,
    noteStems,
    tags,
    noteTags,
    noteLinks,
    frontmatterFields,
    pendingLinks,
    danglingLinks,
    noteHeadings,
    noteBlocks,
    notesDirPath,
    stemsNote,
    noteTagsNote,
    linksTo,
    fieldsKeyValue,
    fieldsKeyWorth,
    danglingStem,
  ];
}

typedef $$NotesTableCreateCompanionBuilder = NotesCompanion Function({
  Value<int> id,
  required String path,
  required int parent,
  required String name,
  required String nameKey,
  required bool isDir,
  required int size,
  required DateTime modified,
  required DateTime created,
  Value<String?> sha256,
  Value<String?> title,
  Value<DateTime?> date,
  Value<bool> pinned,
  Value<int?> words,
  Value<int?> openTasks,
});
typedef $$NotesTableUpdateCompanionBuilder = NotesCompanion Function({
  Value<int> id,
  Value<String> path,
  Value<int> parent,
  Value<String> name,
  Value<String> nameKey,
  Value<bool> isDir,
  Value<int> size,
  Value<DateTime> modified,
  Value<DateTime> created,
  Value<String?> sha256,
  Value<String?> title,
  Value<DateTime?> date,
  Value<bool> pinned,
  Value<int?> words,
  Value<int?> openTasks,
});

class $$NotesTableFilterComposer
    extends Composer<_$IndexDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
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

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parent => $composableBuilder(
    column: $table.parent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDir => $composableBuilder(
    column: $table.isDir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get words => $composableBuilder(
    column: $table.words,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openTasks => $composableBuilder(
    column: $table.openTasks,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotesTableOrderingComposer
    extends Composer<_$IndexDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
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

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parent => $composableBuilder(
    column: $table.parent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDir => $composableBuilder(
    column: $table.isDir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modified => $composableBuilder(
    column: $table.modified,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get created => $composableBuilder(
    column: $table.created,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pinned => $composableBuilder(
    column: $table.pinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get words => $composableBuilder(
    column: $table.words,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openTasks => $composableBuilder(
    column: $table.openTasks,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotesTableAnnotationComposer
    extends Composer<_$IndexDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get parent =>
      $composableBuilder(column: $table.parent, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameKey =>
      $composableBuilder(column: $table.nameKey, builder: (column) => column);

  GeneratedColumn<bool> get isDir =>
      $composableBuilder(column: $table.isDir, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<DateTime> get modified =>
      $composableBuilder(column: $table.modified, builder: (column) => column);

  GeneratedColumn<DateTime> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<int> get words =>
      $composableBuilder(column: $table.words, builder: (column) => column);

  GeneratedColumn<int> get openTasks =>
      $composableBuilder(column: $table.openTasks, builder: (column) => column);
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$IndexDatabase,
          $NotesTable,
          Note,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (Note, BaseReferences<_$IndexDatabase, $NotesTable, Note>),
          Note,
          PrefetchHooks Function()
        > {
  $$NotesTableTableManager(_$IndexDatabase db, $NotesTable table)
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
                Value<int> id = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<int> parent = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> nameKey = const Value.absent(),
                Value<bool> isDir = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<DateTime> modified = const Value.absent(),
                Value<DateTime> created = const Value.absent(),
                Value<String?> sha256 = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<DateTime?> date = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int?> words = const Value.absent(),
                Value<int?> openTasks = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                path: path,
                parent: parent,
                name: name,
                nameKey: nameKey,
                isDir: isDir,
                size: size,
                modified: modified,
                created: created,
                sha256: sha256,
                title: title,
                date: date,
                pinned: pinned,
                words: words,
                openTasks: openTasks,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String path,
                required int parent,
                required String name,
                required String nameKey,
                required bool isDir,
                required int size,
                required DateTime modified,
                required DateTime created,
                Value<String?> sha256 = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<DateTime?> date = const Value.absent(),
                Value<bool> pinned = const Value.absent(),
                Value<int?> words = const Value.absent(),
                Value<int?> openTasks = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                path: path,
                parent: parent,
                name: name,
                nameKey: nameKey,
                isDir: isDir,
                size: size,
                modified: modified,
                created: created,
                sha256: sha256,
                title: title,
                date: date,
                pinned: pinned,
                words: words,
                openTasks: openTasks,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, Note>(table),
                  BaseReferences<_$IndexDatabase, $NotesTable, Note>(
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

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$IndexDatabase,
      $NotesTable,
      Note,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (Note, BaseReferences<_$IndexDatabase, $NotesTable, Note>),
      Note,
      PrefetchHooks Function()
    >;
typedef $$NoteStemsTableCreateCompanionBuilder = NoteStemsCompanion Function({
  required String stem,
  required int noteId,
  required String source,
  Value<int> rowid,
});
typedef $$NoteStemsTableUpdateCompanionBuilder = NoteStemsCompanion Function({
  Value<String> stem,
  Value<int> noteId,
  Value<String> source,
  Value<int> rowid,
});

class $$NoteStemsTableFilterComposer
    extends Composer<_$IndexDatabase, $NoteStemsTable> {
  $$NoteStemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteStemsTableOrderingComposer
    extends Composer<_$IndexDatabase, $NoteStemsTable> {
  $$NoteStemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteStemsTableAnnotationComposer
    extends Composer<_$IndexDatabase, $NoteStemsTable> {
  $$NoteStemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get stem =>
      $composableBuilder(column: $table.stem, builder: (column) => column);

  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);
}

class $$NoteStemsTableTableManager
    extends
        RootTableManager<
          _$IndexDatabase,
          $NoteStemsTable,
          NoteStem,
          $$NoteStemsTableFilterComposer,
          $$NoteStemsTableOrderingComposer,
          $$NoteStemsTableAnnotationComposer,
          $$NoteStemsTableCreateCompanionBuilder,
          $$NoteStemsTableUpdateCompanionBuilder,
          (
            NoteStem,
            BaseReferences<_$IndexDatabase, $NoteStemsTable, NoteStem>,
          ),
          NoteStem,
          PrefetchHooks Function()
        > {
  $$NoteStemsTableTableManager(_$IndexDatabase db, $NoteStemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteStemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteStemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteStemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> stem = const Value.absent(),
                Value<int> noteId = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteStemsCompanion(
                stem: stem,
                noteId: noteId,
                source: source,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String stem,
                required int noteId,
                required String source,
                Value<int> rowid = const Value.absent(),
              }) => NoteStemsCompanion.insert(
                stem: stem,
                noteId: noteId,
                source: source,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteStemsTable, NoteStem>(table),
                  BaseReferences<_$IndexDatabase, $NoteStemsTable, NoteStem>(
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

typedef $$NoteStemsTableProcessedTableManager =
    ProcessedTableManager<
      _$IndexDatabase,
      $NoteStemsTable,
      NoteStem,
      $$NoteStemsTableFilterComposer,
      $$NoteStemsTableOrderingComposer,
      $$NoteStemsTableAnnotationComposer,
      $$NoteStemsTableCreateCompanionBuilder,
      $$NoteStemsTableUpdateCompanionBuilder,
      (NoteStem, BaseReferences<_$IndexDatabase, $NoteStemsTable, NoteStem>),
      NoteStem,
      PrefetchHooks Function()
    >;
typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  required String name,
  Value<int> rowid,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<String> name,
  Value<int> rowid,
});

class $$TagsTableFilterComposer extends Composer<_$IndexDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TagsTableOrderingComposer
    extends Composer<_$IndexDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$IndexDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$IndexDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, BaseReferences<_$IndexDatabase, $TagsTable, Tag>),
          Tag,
          PrefetchHooks Function()
        > {
  $$TagsTableTableManager(_$IndexDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => TagsCompanion(name: name, rowid: rowid),
          createCompanionCallback: ({
            required String name,
            Value<int> rowid = const Value.absent(),
          }) => TagsCompanion.insert(name: name, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTable, Tag>(table),
                  BaseReferences<_$IndexDatabase, $TagsTable, Tag>(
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

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$IndexDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, BaseReferences<_$IndexDatabase, $TagsTable, Tag>),
      Tag,
      PrefetchHooks Function()
    >;
typedef $$NoteTagsTableCreateCompanionBuilder = NoteTagsCompanion Function({
  required String tag,
  required int noteId,
  required bool isFrontmatter,
  Value<int> rowid,
});
typedef $$NoteTagsTableUpdateCompanionBuilder = NoteTagsCompanion Function({
  Value<String> tag,
  Value<int> noteId,
  Value<bool> isFrontmatter,
  Value<int> rowid,
});

class $$NoteTagsTableFilterComposer
    extends Composer<_$IndexDatabase, $NoteTagsTable> {
  $$NoteTagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFrontmatter => $composableBuilder(
    column: $table.isFrontmatter,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteTagsTableOrderingComposer
    extends Composer<_$IndexDatabase, $NoteTagsTable> {
  $$NoteTagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFrontmatter => $composableBuilder(
    column: $table.isFrontmatter,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteTagsTableAnnotationComposer
    extends Composer<_$IndexDatabase, $NoteTagsTable> {
  $$NoteTagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<bool> get isFrontmatter => $composableBuilder(
    column: $table.isFrontmatter,
    builder: (column) => column,
  );
}

class $$NoteTagsTableTableManager
    extends
        RootTableManager<
          _$IndexDatabase,
          $NoteTagsTable,
          NoteTag,
          $$NoteTagsTableFilterComposer,
          $$NoteTagsTableOrderingComposer,
          $$NoteTagsTableAnnotationComposer,
          $$NoteTagsTableCreateCompanionBuilder,
          $$NoteTagsTableUpdateCompanionBuilder,
          (NoteTag, BaseReferences<_$IndexDatabase, $NoteTagsTable, NoteTag>),
          NoteTag,
          PrefetchHooks Function()
        > {
  $$NoteTagsTableTableManager(_$IndexDatabase db, $NoteTagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteTagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteTagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteTagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tag = const Value.absent(),
                Value<int> noteId = const Value.absent(),
                Value<bool> isFrontmatter = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteTagsCompanion(
                tag: tag,
                noteId: noteId,
                isFrontmatter: isFrontmatter,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tag,
                required int noteId,
                required bool isFrontmatter,
                Value<int> rowid = const Value.absent(),
              }) => NoteTagsCompanion.insert(
                tag: tag,
                noteId: noteId,
                isFrontmatter: isFrontmatter,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteTagsTable, NoteTag>(table),
                  BaseReferences<_$IndexDatabase, $NoteTagsTable, NoteTag>(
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

typedef $$NoteTagsTableProcessedTableManager =
    ProcessedTableManager<
      _$IndexDatabase,
      $NoteTagsTable,
      NoteTag,
      $$NoteTagsTableFilterComposer,
      $$NoteTagsTableOrderingComposer,
      $$NoteTagsTableAnnotationComposer,
      $$NoteTagsTableCreateCompanionBuilder,
      $$NoteTagsTableUpdateCompanionBuilder,
      (NoteTag, BaseReferences<_$IndexDatabase, $NoteTagsTable, NoteTag>),
      NoteTag,
      PrefetchHooks Function()
    >;
typedef $$NoteLinksTableCreateCompanionBuilder = NoteLinksCompanion Function({
  required int fromNote,
  required int toNote,
  required String kind,
  Value<int> rowid,
});
typedef $$NoteLinksTableUpdateCompanionBuilder = NoteLinksCompanion Function({
  Value<int> fromNote,
  Value<int> toNote,
  Value<String> kind,
  Value<int> rowid,
});

class $$NoteLinksTableFilterComposer
    extends Composer<_$IndexDatabase, $NoteLinksTable> {
  $$NoteLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get fromNote => $composableBuilder(
    column: $table.fromNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toNote => $composableBuilder(
    column: $table.toNote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteLinksTableOrderingComposer
    extends Composer<_$IndexDatabase, $NoteLinksTable> {
  $$NoteLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get fromNote => $composableBuilder(
    column: $table.fromNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toNote => $composableBuilder(
    column: $table.toNote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteLinksTableAnnotationComposer
    extends Composer<_$IndexDatabase, $NoteLinksTable> {
  $$NoteLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get fromNote =>
      $composableBuilder(column: $table.fromNote, builder: (column) => column);

  GeneratedColumn<int> get toNote =>
      $composableBuilder(column: $table.toNote, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$NoteLinksTableTableManager
    extends
        RootTableManager<
          _$IndexDatabase,
          $NoteLinksTable,
          NoteLink,
          $$NoteLinksTableFilterComposer,
          $$NoteLinksTableOrderingComposer,
          $$NoteLinksTableAnnotationComposer,
          $$NoteLinksTableCreateCompanionBuilder,
          $$NoteLinksTableUpdateCompanionBuilder,
          (
            NoteLink,
            BaseReferences<_$IndexDatabase, $NoteLinksTable, NoteLink>,
          ),
          NoteLink,
          PrefetchHooks Function()
        > {
  $$NoteLinksTableTableManager(_$IndexDatabase db, $NoteLinksTable table)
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
                Value<int> fromNote = const Value.absent(),
                Value<int> toNote = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteLinksCompanion(
                fromNote: fromNote,
                toNote: toNote,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int fromNote,
                required int toNote,
                required String kind,
                Value<int> rowid = const Value.absent(),
              }) => NoteLinksCompanion.insert(
                fromNote: fromNote,
                toNote: toNote,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteLinksTable, NoteLink>(table),
                  BaseReferences<_$IndexDatabase, $NoteLinksTable, NoteLink>(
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

typedef $$NoteLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$IndexDatabase,
      $NoteLinksTable,
      NoteLink,
      $$NoteLinksTableFilterComposer,
      $$NoteLinksTableOrderingComposer,
      $$NoteLinksTableAnnotationComposer,
      $$NoteLinksTableCreateCompanionBuilder,
      $$NoteLinksTableUpdateCompanionBuilder,
      (NoteLink, BaseReferences<_$IndexDatabase, $NoteLinksTable, NoteLink>),
      NoteLink,
      PrefetchHooks Function()
    >;
typedef $$FrontmatterFieldsTableCreateCompanionBuilder =
    FrontmatterFieldsCompanion Function({
      required int noteId,
      required String key,
      required String value,
      Value<double?> number,
      Value<int?> day,
      Value<int> rowid,
    });
typedef $$FrontmatterFieldsTableUpdateCompanionBuilder =
    FrontmatterFieldsCompanion Function({
      Value<int> noteId,
      Value<String> key,
      Value<String> value,
      Value<double?> number,
      Value<int?> day,
      Value<int> rowid,
    });

class $$FrontmatterFieldsTableFilterComposer
    extends Composer<_$IndexDatabase, $FrontmatterFieldsTable> {
  $$FrontmatterFieldsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FrontmatterFieldsTableOrderingComposer
    extends Composer<_$IndexDatabase, $FrontmatterFieldsTable> {
  $$FrontmatterFieldsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FrontmatterFieldsTableAnnotationComposer
    extends Composer<_$IndexDatabase, $FrontmatterFieldsTable> {
  $$FrontmatterFieldsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<double> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);
}

class $$FrontmatterFieldsTableTableManager
    extends
        RootTableManager<
          _$IndexDatabase,
          $FrontmatterFieldsTable,
          FrontmatterField,
          $$FrontmatterFieldsTableFilterComposer,
          $$FrontmatterFieldsTableOrderingComposer,
          $$FrontmatterFieldsTableAnnotationComposer,
          $$FrontmatterFieldsTableCreateCompanionBuilder,
          $$FrontmatterFieldsTableUpdateCompanionBuilder,
          (
            FrontmatterField,
            BaseReferences<
              _$IndexDatabase,
              $FrontmatterFieldsTable,
              FrontmatterField
            >,
          ),
          FrontmatterField,
          PrefetchHooks Function()
        > {
  $$FrontmatterFieldsTableTableManager(
    _$IndexDatabase db,
    $FrontmatterFieldsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FrontmatterFieldsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FrontmatterFieldsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FrontmatterFieldsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> noteId = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<double?> number = const Value.absent(),
                Value<int?> day = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FrontmatterFieldsCompanion(
                noteId: noteId,
                key: key,
                value: value,
                number: number,
                day: day,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int noteId,
                required String key,
                required String value,
                Value<double?> number = const Value.absent(),
                Value<int?> day = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FrontmatterFieldsCompanion.insert(
                noteId: noteId,
                key: key,
                value: value,
                number: number,
                day: day,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FrontmatterFieldsTable, FrontmatterField>(table),
                  BaseReferences<
                    _$IndexDatabase,
                    $FrontmatterFieldsTable,
                    FrontmatterField
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FrontmatterFieldsTableProcessedTableManager =
    ProcessedTableManager<
      _$IndexDatabase,
      $FrontmatterFieldsTable,
      FrontmatterField,
      $$FrontmatterFieldsTableFilterComposer,
      $$FrontmatterFieldsTableOrderingComposer,
      $$FrontmatterFieldsTableAnnotationComposer,
      $$FrontmatterFieldsTableCreateCompanionBuilder,
      $$FrontmatterFieldsTableUpdateCompanionBuilder,
      (
        FrontmatterField,
        BaseReferences<
          _$IndexDatabase,
          $FrontmatterFieldsTable,
          FrontmatterField
        >,
      ),
      FrontmatterField,
      PrefetchHooks Function()
    >;
typedef $$PendingLinksTableCreateCompanionBuilder =
    PendingLinksCompanion Function({
      required int noteId,
      required String target,
      required String kind,
      Value<int> rowid,
    });
typedef $$PendingLinksTableUpdateCompanionBuilder =
    PendingLinksCompanion Function({
      Value<int> noteId,
      Value<String> target,
      Value<String> kind,
      Value<int> rowid,
    });

class $$PendingLinksTableFilterComposer
    extends Composer<_$IndexDatabase, $PendingLinksTable> {
  $$PendingLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingLinksTableOrderingComposer
    extends Composer<_$IndexDatabase, $PendingLinksTable> {
  $$PendingLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingLinksTableAnnotationComposer
    extends Composer<_$IndexDatabase, $PendingLinksTable> {
  $$PendingLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);
}

class $$PendingLinksTableTableManager
    extends
        RootTableManager<
          _$IndexDatabase,
          $PendingLinksTable,
          PendingLink,
          $$PendingLinksTableFilterComposer,
          $$PendingLinksTableOrderingComposer,
          $$PendingLinksTableAnnotationComposer,
          $$PendingLinksTableCreateCompanionBuilder,
          $$PendingLinksTableUpdateCompanionBuilder,
          (
            PendingLink,
            BaseReferences<_$IndexDatabase, $PendingLinksTable, PendingLink>,
          ),
          PendingLink,
          PrefetchHooks Function()
        > {
  $$PendingLinksTableTableManager(_$IndexDatabase db, $PendingLinksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> noteId = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingLinksCompanion(
                noteId: noteId,
                target: target,
                kind: kind,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int noteId,
                required String target,
                required String kind,
                Value<int> rowid = const Value.absent(),
              }) => PendingLinksCompanion.insert(
                noteId: noteId,
                target: target,
                kind: kind,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingLinksTable, PendingLink>(table),
                  BaseReferences<
                    _$IndexDatabase,
                    $PendingLinksTable,
                    PendingLink
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$IndexDatabase,
      $PendingLinksTable,
      PendingLink,
      $$PendingLinksTableFilterComposer,
      $$PendingLinksTableOrderingComposer,
      $$PendingLinksTableAnnotationComposer,
      $$PendingLinksTableCreateCompanionBuilder,
      $$PendingLinksTableUpdateCompanionBuilder,
      (
        PendingLink,
        BaseReferences<_$IndexDatabase, $PendingLinksTable, PendingLink>,
      ),
      PendingLink,
      PrefetchHooks Function()
    >;
typedef $$DanglingLinksTableCreateCompanionBuilder =
    DanglingLinksCompanion Function({
      required int noteId,
      required String stem,
      required String target,
      required String kind,
      required bool found,
      Value<int> rowid,
    });
typedef $$DanglingLinksTableUpdateCompanionBuilder =
    DanglingLinksCompanion Function({
      Value<int> noteId,
      Value<String> stem,
      Value<String> target,
      Value<String> kind,
      Value<bool> found,
      Value<int> rowid,
    });

class $$DanglingLinksTableFilterComposer
    extends Composer<_$IndexDatabase, $DanglingLinksTable> {
  $$DanglingLinksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get found => $composableBuilder(
    column: $table.found,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DanglingLinksTableOrderingComposer
    extends Composer<_$IndexDatabase, $DanglingLinksTable> {
  $$DanglingLinksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stem => $composableBuilder(
    column: $table.stem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get target => $composableBuilder(
    column: $table.target,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get found => $composableBuilder(
    column: $table.found,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DanglingLinksTableAnnotationComposer
    extends Composer<_$IndexDatabase, $DanglingLinksTable> {
  $$DanglingLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get stem =>
      $composableBuilder(column: $table.stem, builder: (column) => column);

  GeneratedColumn<String> get target =>
      $composableBuilder(column: $table.target, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get found =>
      $composableBuilder(column: $table.found, builder: (column) => column);
}

class $$DanglingLinksTableTableManager
    extends
        RootTableManager<
          _$IndexDatabase,
          $DanglingLinksTable,
          DanglingLink,
          $$DanglingLinksTableFilterComposer,
          $$DanglingLinksTableOrderingComposer,
          $$DanglingLinksTableAnnotationComposer,
          $$DanglingLinksTableCreateCompanionBuilder,
          $$DanglingLinksTableUpdateCompanionBuilder,
          (
            DanglingLink,
            BaseReferences<_$IndexDatabase, $DanglingLinksTable, DanglingLink>,
          ),
          DanglingLink,
          PrefetchHooks Function()
        > {
  $$DanglingLinksTableTableManager(
    _$IndexDatabase db,
    $DanglingLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DanglingLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DanglingLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DanglingLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> noteId = const Value.absent(),
                Value<String> stem = const Value.absent(),
                Value<String> target = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<bool> found = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DanglingLinksCompanion(
                noteId: noteId,
                stem: stem,
                target: target,
                kind: kind,
                found: found,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int noteId,
                required String stem,
                required String target,
                required String kind,
                required bool found,
                Value<int> rowid = const Value.absent(),
              }) => DanglingLinksCompanion.insert(
                noteId: noteId,
                stem: stem,
                target: target,
                kind: kind,
                found: found,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DanglingLinksTable, DanglingLink>(table),
                  BaseReferences<
                    _$IndexDatabase,
                    $DanglingLinksTable,
                    DanglingLink
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DanglingLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$IndexDatabase,
      $DanglingLinksTable,
      DanglingLink,
      $$DanglingLinksTableFilterComposer,
      $$DanglingLinksTableOrderingComposer,
      $$DanglingLinksTableAnnotationComposer,
      $$DanglingLinksTableCreateCompanionBuilder,
      $$DanglingLinksTableUpdateCompanionBuilder,
      (
        DanglingLink,
        BaseReferences<_$IndexDatabase, $DanglingLinksTable, DanglingLink>,
      ),
      DanglingLink,
      PrefetchHooks Function()
    >;
typedef $$NoteHeadingsTableCreateCompanionBuilder =
    NoteHeadingsCompanion Function({
      required int noteId,
      required int line,
      required int level,
      required String heading,
      Value<int> rowid,
    });
typedef $$NoteHeadingsTableUpdateCompanionBuilder =
    NoteHeadingsCompanion Function({
      Value<int> noteId,
      Value<int> line,
      Value<int> level,
      Value<String> heading,
      Value<int> rowid,
    });

class $$NoteHeadingsTableFilterComposer
    extends Composer<_$IndexDatabase, $NoteHeadingsTable> {
  $$NoteHeadingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get heading => $composableBuilder(
    column: $table.heading,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteHeadingsTableOrderingComposer
    extends Composer<_$IndexDatabase, $NoteHeadingsTable> {
  $$NoteHeadingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get heading => $composableBuilder(
    column: $table.heading,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteHeadingsTableAnnotationComposer
    extends Composer<_$IndexDatabase, $NoteHeadingsTable> {
  $$NoteHeadingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<int> get line =>
      $composableBuilder(column: $table.line, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<String> get heading =>
      $composableBuilder(column: $table.heading, builder: (column) => column);
}

class $$NoteHeadingsTableTableManager
    extends
        RootTableManager<
          _$IndexDatabase,
          $NoteHeadingsTable,
          NoteHeading,
          $$NoteHeadingsTableFilterComposer,
          $$NoteHeadingsTableOrderingComposer,
          $$NoteHeadingsTableAnnotationComposer,
          $$NoteHeadingsTableCreateCompanionBuilder,
          $$NoteHeadingsTableUpdateCompanionBuilder,
          (
            NoteHeading,
            BaseReferences<_$IndexDatabase, $NoteHeadingsTable, NoteHeading>,
          ),
          NoteHeading,
          PrefetchHooks Function()
        > {
  $$NoteHeadingsTableTableManager(_$IndexDatabase db, $NoteHeadingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteHeadingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteHeadingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteHeadingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> noteId = const Value.absent(),
                Value<int> line = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<String> heading = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteHeadingsCompanion(
                noteId: noteId,
                line: line,
                level: level,
                heading: heading,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int noteId,
                required int line,
                required int level,
                required String heading,
                Value<int> rowid = const Value.absent(),
              }) => NoteHeadingsCompanion.insert(
                noteId: noteId,
                line: line,
                level: level,
                heading: heading,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteHeadingsTable, NoteHeading>(table),
                  BaseReferences<
                    _$IndexDatabase,
                    $NoteHeadingsTable,
                    NoteHeading
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NoteHeadingsTableProcessedTableManager =
    ProcessedTableManager<
      _$IndexDatabase,
      $NoteHeadingsTable,
      NoteHeading,
      $$NoteHeadingsTableFilterComposer,
      $$NoteHeadingsTableOrderingComposer,
      $$NoteHeadingsTableAnnotationComposer,
      $$NoteHeadingsTableCreateCompanionBuilder,
      $$NoteHeadingsTableUpdateCompanionBuilder,
      (
        NoteHeading,
        BaseReferences<_$IndexDatabase, $NoteHeadingsTable, NoteHeading>,
      ),
      NoteHeading,
      PrefetchHooks Function()
    >;
typedef $$NoteBlocksTableCreateCompanionBuilder = NoteBlocksCompanion Function({
  required int noteId,
  required String blockId,
  required int line,
  required String excerpt,
  Value<int> rowid,
});
typedef $$NoteBlocksTableUpdateCompanionBuilder = NoteBlocksCompanion Function({
  Value<int> noteId,
  Value<String> blockId,
  Value<int> line,
  Value<String> excerpt,
  Value<int> rowid,
});

class $$NoteBlocksTableFilterComposer
    extends Composer<_$IndexDatabase, $NoteBlocksTable> {
  $$NoteBlocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blockId => $composableBuilder(
    column: $table.blockId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get excerpt => $composableBuilder(
    column: $table.excerpt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteBlocksTableOrderingComposer
    extends Composer<_$IndexDatabase, $NoteBlocksTable> {
  $$NoteBlocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blockId => $composableBuilder(
    column: $table.blockId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get excerpt => $composableBuilder(
    column: $table.excerpt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteBlocksTableAnnotationComposer
    extends Composer<_$IndexDatabase, $NoteBlocksTable> {
  $$NoteBlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<String> get blockId =>
      $composableBuilder(column: $table.blockId, builder: (column) => column);

  GeneratedColumn<int> get line =>
      $composableBuilder(column: $table.line, builder: (column) => column);

  GeneratedColumn<String> get excerpt =>
      $composableBuilder(column: $table.excerpt, builder: (column) => column);
}

class $$NoteBlocksTableTableManager
    extends
        RootTableManager<
          _$IndexDatabase,
          $NoteBlocksTable,
          NoteBlock,
          $$NoteBlocksTableFilterComposer,
          $$NoteBlocksTableOrderingComposer,
          $$NoteBlocksTableAnnotationComposer,
          $$NoteBlocksTableCreateCompanionBuilder,
          $$NoteBlocksTableUpdateCompanionBuilder,
          (
            NoteBlock,
            BaseReferences<_$IndexDatabase, $NoteBlocksTable, NoteBlock>,
          ),
          NoteBlock,
          PrefetchHooks Function()
        > {
  $$NoteBlocksTableTableManager(_$IndexDatabase db, $NoteBlocksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteBlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteBlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteBlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> noteId = const Value.absent(),
                Value<String> blockId = const Value.absent(),
                Value<int> line = const Value.absent(),
                Value<String> excerpt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NoteBlocksCompanion(
                noteId: noteId,
                blockId: blockId,
                line: line,
                excerpt: excerpt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int noteId,
                required String blockId,
                required int line,
                required String excerpt,
                Value<int> rowid = const Value.absent(),
              }) => NoteBlocksCompanion.insert(
                noteId: noteId,
                blockId: blockId,
                line: line,
                excerpt: excerpt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteBlocksTable, NoteBlock>(table),
                  BaseReferences<_$IndexDatabase, $NoteBlocksTable, NoteBlock>(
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

typedef $$NoteBlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$IndexDatabase,
      $NoteBlocksTable,
      NoteBlock,
      $$NoteBlocksTableFilterComposer,
      $$NoteBlocksTableOrderingComposer,
      $$NoteBlocksTableAnnotationComposer,
      $$NoteBlocksTableCreateCompanionBuilder,
      $$NoteBlocksTableUpdateCompanionBuilder,
      (NoteBlock, BaseReferences<_$IndexDatabase, $NoteBlocksTable, NoteBlock>),
      NoteBlock,
      PrefetchHooks Function()
    >;

class $IndexDatabaseManager {
  final _$IndexDatabase _db;
  $IndexDatabaseManager(this._db);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$NoteStemsTableTableManager get noteStems =>
      $$NoteStemsTableTableManager(_db, _db.noteStems);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$NoteTagsTableTableManager get noteTags =>
      $$NoteTagsTableTableManager(_db, _db.noteTags);
  $$NoteLinksTableTableManager get noteLinks =>
      $$NoteLinksTableTableManager(_db, _db.noteLinks);
  $$FrontmatterFieldsTableTableManager get frontmatterFields =>
      $$FrontmatterFieldsTableTableManager(_db, _db.frontmatterFields);
  $$PendingLinksTableTableManager get pendingLinks =>
      $$PendingLinksTableTableManager(_db, _db.pendingLinks);
  $$DanglingLinksTableTableManager get danglingLinks =>
      $$DanglingLinksTableTableManager(_db, _db.danglingLinks);
  $$NoteHeadingsTableTableManager get noteHeadings =>
      $$NoteHeadingsTableTableManager(_db, _db.noteHeadings);
  $$NoteBlocksTableTableManager get noteBlocks =>
      $$NoteBlocksTableTableManager(_db, _db.noteBlocks);
}
