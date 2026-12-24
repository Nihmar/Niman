/// The attachments in the index (#1580): one row for every file of `notes`
/// that is neither a note nor a whiteboard, with what the attachment manager
/// filters and orders by.
///
/// SQLite keeps the rows, through triggers on `notes` and on `note_links`, so
/// every writer of those — a walk, a save, a move, a delete — keeps them
/// without knowing it. `uses` is how many notes name the file, whatever the
/// way: read off `note_links` for every file it was seconds at a million of
/// them (`docs/records/attachments.md`).
///
/// Not a drift table: declaring one is a schema bump, and an upgrade of the
/// index file is a wipe and a full rescan. A new or upgraded file gets the
/// table as it is created, empty; an older one gets it, filled from the rows
/// on hand, behind the tree once the library is open.
library;

import 'package:drift/drift.dart';
import 'package:niman/src/attachments/attachment_kind.dart';

/// The attachments, by the id of their row in `notes`.
const String attachmentsTable = 'attachments';

/// Which rows of [attachmentsTable] no note uses and might be thrown away:
/// what its `unused` indexes hold. A query has to say it in these words for
/// the planner to prove they cover it.
const String attachmentsUnused = 'uses = 0 AND is_book = 0';

const String _createTable =
    'CREATE TABLE IF NOT EXISTS $attachmentsTable ( '
    'id INTEGER NOT NULL PRIMARY KEY, '
    'kind INTEGER NOT NULL, '
    'is_book INTEGER NOT NULL, '
    'uses INTEGER NOT NULL, '
    'size INTEGER NOT NULL, '
    'modified INTEGER NOT NULL, '
    'name_key TEXT NOT NULL)';

/// The orders the manager pages through, for one kind and for the unused; each
/// ends in the id, so a page starts where the one before ended without reading
/// what is before it. Every kind together is the pages of each, merged.
final List<String> _createIndexes = [
  for (final column in ['size', 'modified', 'name_key']) ...[
    _index('kind_$column', 'kind, $column, id'),
    _index('unused_$column', '$column, id', 'WHERE $attachmentsUnused'),
  ],
];

String _index(String name, String columns, [String where = '']) =>
    'CREATE INDEX IF NOT EXISTS attachments_$name ON $attachmentsTable '
    '($columns) $where';

/// Whether [name] ends in one of [extensions], in SQL.
String _endsIn(String name, Set<String> extensions) {
  final byLength = <int, List<String>>{};
  for (final extension in extensions) {
    byLength.putIfAbsent(extension.length, () => []).add("'$extension'");
  }
  return [
    for (final MapEntry(key: length, value: some) in byLength.entries)
      'lower(substr($name, -$length)) IN (${some.join(', ')})',
  ].join(' OR ');
}

/// `AttachmentKind.of`, in SQL.
String _kindOf(String name) {
  final kinds = [
    for (final AttachmentKind(:stored, :extensions) in AttachmentKind.values)
      if (extensions.isNotEmpty)
        'WHEN ${_endsIn(name, extensions)} THEN $stored ',
  ];
  return 'CASE ${kinds.join()}ELSE ${AttachmentKind.other.stored} END';
}

/// A file that is no note and no whiteboard, and not one Niman keeps at the
/// root for itself: the tasks and the events.
String _isAttachment(String row) =>
    "$row.is_dir = 0 AND lower(substr($row.name, -3)) <> '.md' "
    "AND lower(substr($row.name, -7)) <> '.canvas' "
    "AND lower($row.path) NOT IN ('todo.txt', 'done.txt', 'calendar.txt')";

const String _columns = '(id, kind, is_book, uses, size, modified, name_key)';

String _values(String row) =>
    '$row.id, ${_kindOf('$row.name')}, '
    '(${_endsIn('$row.name', AttachmentKind.bookExtensions)}), '
    '(SELECT count(DISTINCT from_note) FROM note_links '
    'WHERE to_note = $row.id), '
    '$row.size, $row.modified, $row.name_key';

final String _createAdd =
    'CREATE TRIGGER IF NOT EXISTS attachments_add AFTER INSERT ON notes '
    'WHEN ${_isAttachment('NEW')} BEGIN '
    'INSERT OR REPLACE INTO $attachmentsTable $_columns '
    'VALUES (${_values('NEW')}); END';

final String _createDrop =
    'CREATE TRIGGER IF NOT EXISTS attachments_drop AFTER DELETE ON notes '
    'WHEN ${_isAttachment('OLD')} BEGIN '
    'DELETE FROM $attachmentsTable WHERE id = OLD.id; END';

/// A row written again: it leaves, joins or stays with what it says now.
final String _createChange =
    'CREATE TRIGGER IF NOT EXISTS attachments_change AFTER UPDATE OF '
    'path, name, name_key, is_dir, size, modified ON notes '
    'WHEN (${_isAttachment('OLD')}) OR (${_isAttachment('NEW')}) BEGIN '
    'DELETE FROM $attachmentsTable WHERE id = OLD.id; '
    'INSERT INTO $attachmentsTable $_columns SELECT ${_values('NEW')} '
    'WHERE ${_isAttachment('NEW')}; END';

/// The first edge from a note to a file adds the note to its uses: a note may
/// name one as an embed and in a property too.
const String _createUse =
    'CREATE TRIGGER IF NOT EXISTS attachments_use AFTER INSERT ON note_links '
    'BEGIN '
    'UPDATE $attachmentsTable SET uses = uses + 1 WHERE id = NEW.to_note '
    'AND (SELECT count(*) FROM note_links WHERE to_note = NEW.to_note '
    'AND from_note = NEW.from_note) = 1; END';

/// The last one gone takes the note off.
const String _createUnuse =
    'CREATE TRIGGER IF NOT EXISTS attachments_unuse AFTER DELETE ON note_links '
    'BEGIN '
    'UPDATE $attachmentsTable SET uses = uses - 1 WHERE id = OLD.to_note '
    'AND NOT EXISTS (SELECT 1 FROM note_links WHERE to_note = OLD.to_note '
    'AND from_note = OLD.from_note); END';

/// Makes the table on a file whose `notes` is empty: a new one. Each statement
/// is a no-op where its object exists.
Future<void> createAttachments(DatabaseConnectionUser db) async {
  await db.customStatement(_createTable);
  await _createKeeping(db);
}

Future<void> _createKeeping(DatabaseConnectionUser db) async {
  for (final statement in [
    ..._createIndexes,
    _createAdd,
    _createDrop,
    _createChange,
    _createUse,
    _createUnuse,
  ]) {
    await db.customStatement(statement);
  }
}

Future<bool> _hasAttachments(DatabaseConnectionUser db) async =>
    (await db
            .customSelect(
              "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?",
              variables: [Variable.withString(attachmentsTable)],
            )
            .get())
        .isNotEmpty;

/// Makes the table on a file from before it, filled from the rows on hand in
/// the same transaction as the triggers, so no write falls between the fill
/// and the keeping; nothing where it is.
Future<void> ensureAttachments(GeneratedDatabase db) async {
  if (await _hasAttachments(db)) return;
  await db.transaction(() async {
    if (await _hasAttachments(db)) return;
    await db.customStatement(_createTable);
    // Filled before the indexes are made: each is then sorted once.
    await db.customStatement(
      'INSERT INTO $attachmentsTable $_columns SELECT ${_values('n')} '
      'FROM notes AS n WHERE ${_isAttachment('n')}',
    );
    await _createKeeping(db);
  });
}
