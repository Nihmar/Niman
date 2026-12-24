/// The whiteboards queued for the link index (#1612): no schema bump, the
/// table made where it is missing like the Shelf's books, and SQLite's
/// triggers keep it in step with the canvas rows of `notes`.
library;

import 'package:drift/drift.dart';

/// The table keeping each `.canvas` file's reading state: 0 waiting, 1 read.
const String whiteboardIndexTable = 'whiteboard_index';

/// A whiteboard waiting to be read for its links.
const int whiteboardWaiting = 0;

/// A whiteboard whose links are in the index.
const int whiteboardRead = 1;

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

const List<String> _statements = [
  _createTable,
  _addTrigger,
  _dropTrigger,
  _changeTrigger,
  _fill,
];

/// Makes the queue and its triggers, and queues every whiteboard of a file
/// from before them. A no-op where they exist.
Future<void> ensureWhiteboardIndex(DatabaseConnectionUser db) async {
  for (final statement in _statements) {
    await db.customStatement(statement);
  }
}
