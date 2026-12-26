/// The whiteboards queued for the index (#1612, #1614): no schema bump, the
/// table made where it is missing like the Shelf's books, and SQLite's
/// triggers keep it in step with the canvas rows of `notes`.
library;

import 'package:drift/drift.dart';

/// The table keeping each `.canvas` file's reading state.
const String whiteboardIndexTable = 'whiteboard_index';

/// A whiteboard waiting to be read.
const int whiteboardWaiting = 0;

/// A whiteboard whose links, words and tags are in the index.
///
/// Any other state is one to read: a whiteboard read by a version that put less
/// of it in the index has the number of that version (1: the links alone), and
/// is read again. What the index keeps of a whiteboard grows with this number.
/// A negative one is being read (`WhiteboardQueue.take`).
const int whiteboardRead = 2;

const String _isWhiteboard =
    "is_dir = 0 AND lower(substr(name, -7)) = '.canvas'";
const String _newIsWhiteboard =
    "NEW.is_dir = 0 AND lower(substr(NEW.name, -7)) = '.canvas'";
const String _oldIsWhiteboard =
    "OLD.is_dir = 0 AND lower(substr(OLD.name, -7)) = '.canvas'";

const String _createTable =
    'CREATE TABLE IF NOT EXISTS $whiteboardIndexTable ( '
    'id INTEGER NOT NULL PRIMARY KEY, '
    'state INTEGER NOT NULL DEFAULT $whiteboardWaiting)';

const String _addTrigger =
    'CREATE TRIGGER IF NOT EXISTS whiteboard_index_add AFTER INSERT ON notes '
    'WHEN $_newIsWhiteboard BEGIN '
    'INSERT OR IGNORE INTO $whiteboardIndexTable (id, state) '
    'VALUES (NEW.id, $whiteboardWaiting); END';
const String _dropTrigger =
    'CREATE TRIGGER IF NOT EXISTS whiteboard_index_drop AFTER DELETE ON notes '
    'WHEN $_oldIsWhiteboard BEGIN '
    'DELETE FROM $whiteboardIndexTable WHERE id = OLD.id; END';
const String _changeTrigger =
    'CREATE TRIGGER IF NOT EXISTS whiteboard_index_change AFTER UPDATE OF '
    'path, name, is_dir, size, modified, created ON notes '
    'WHEN ($_oldIsWhiteboard) OR ($_newIsWhiteboard) BEGIN '
    'DELETE FROM $whiteboardIndexTable WHERE id = OLD.id '
    'AND NOT ($_newIsWhiteboard); '
    'UPDATE $whiteboardIndexTable SET state = $whiteboardWaiting '
    'WHERE id = OLD.id; '
    'INSERT OR IGNORE INTO $whiteboardIndexTable (id, state) '
    'SELECT NEW.id, $whiteboardWaiting WHERE $_newIsWhiteboard; END';
const String _fill =
    'INSERT OR IGNORE INTO $whiteboardIndexTable (id, state) '
    'SELECT id, $whiteboardWaiting FROM notes WHERE $_isWhiteboard';

/// Whether the file has the queue.
Future<bool> hasWhiteboardIndex(DatabaseConnectionUser db) async {
  final rows = await db
      .customSelect(
        "SELECT 1 FROM sqlite_master WHERE type = 'table' "
        "AND name = '$whiteboardIndexTable'",
      )
      .get();
  return rows.isNotEmpty;
}

/// Makes the queue and its triggers on a file whose `notes` is empty: a new
/// one. Each statement is a no-op where its object exists.
Future<void> createWhiteboardIndex(DatabaseConnectionUser db) async {
  for (final statement in [
    _createTable,
    _addTrigger,
    _dropTrigger,
    _changeTrigger,
  ]) {
    await db.customStatement(statement);
  }
}

/// Makes the queue and its triggers on a file from before them, and queues
/// every whiteboard it holds, in one transaction, so no write falls between
/// the two; nothing where they are. The rows on hand are read once in the life
/// of a file: finding the whiteboards among them reads all of them.
Future<void> ensureWhiteboardIndex(GeneratedDatabase db) async {
  if (await hasWhiteboardIndex(db)) return;
  await db.transaction(() async {
    if (await hasWhiteboardIndex(db)) return;
    await createWhiteboardIndex(db);
    await db.customStatement(_fill);
  });
}
