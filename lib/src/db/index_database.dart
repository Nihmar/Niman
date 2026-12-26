import 'package:drift/drift.dart';
import 'package:niman/src/db/attachments_table.dart' as attachments;
import 'package:niman/src/db/notes_fts.dart';
import 'package:niman/src/db/shelf_books_table.dart' as shelf;
import 'package:niman/src/db/stem_state.dart';
import 'package:niman/src/db/stem_trigrams.dart' as stem_trigrams;
import 'package:niman/src/db/tag_counts.dart' as tag_counts;
import 'package:niman/src/db/whiteboard_index_table.dart' as whiteboard;
import 'package:niman/src/links/link_kind.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

part 'index_database.g.dart';

/// One note file or folder in the library.
///
/// [path] is library-relative, slash-separated. Directory rows are
/// materialized (not derived on the fly) so tree queries stay cheap at
/// scale. [parent] is the parent row id; 0 means the library root.
///
/// Materialized rows are only half of cheap, though: without an index on
/// [parent] every "what is in this folder" is a scan of the whole table,
/// which is a millisecond at a thousand notes and a tenth of a second at
/// a million — per expanded folder, on the frame that opens it (T-M6-01).
/// The folder index covers the picker's "every directory, by path", which
/// otherwise reads a million rows to find a thousand.
@TableIndex(name: 'notes_dir_path', columns: {#isDir, #path})
class Notes extends Table {
  /// Primary key.
  IntColumn get id => integer().autoIncrement()();

  /// Library-relative slash-separated path; unique.
  TextColumn get path => text().unique()();

  /// Parent row id; 0 = library root.
  IntColumn get parent => integer()();

  /// Display name (file or folder name).
  TextColumn get name => text()();

  /// The key the tree orders [name] by: lowercased, diacritics folded, digit
  /// runs padded to compare as numbers (`nameSortKey`, #1070). Written with
  /// every write of [name]; the `notes_tree` index is built on it.
  TextColumn get nameKey => text()();

  /// Whether this row is a directory.
  BoolColumn get isDir => boolean()();

  /// Byte size; 0 for directories.
  IntColumn get size => integer()();

  /// Last modification time as seen on disk.
  DateTimeColumn get modified => dateTime()();

  /// When the file was created (#726), as the file system reports it at
  /// scan time: on Windows the stat's creation time, and where the system
  /// keeps none — Linux and macOS through `dart:io` — the modification
  /// time, so the order reads as "last modified" there.
  DateTimeColumn get created => dateTime()();

  /// Content sha256, hex; files only (directories are null).
  TextColumn get sha256 => text().nullable()();

  /// The frontmatter `title:`, or null when the note has none — then the
  /// filename is the display name.
  ///
  /// It lives on the row rather than only in [FrontmatterFields] because
  /// the tree reads it for every visible row on every paint, and a join
  /// per paint is a cost the tree does not have to pay (T-M4-02).
  TextColumn get title => text().nullable()();

  /// The frontmatter `date:` when it reads as a date, else null.
  DateTimeColumn get date => dateTime().nullable()();

  /// Whether the frontmatter says `pinned: true`.
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();

  /// How many words the note has, as the editor counts them (#1588). Null for
  /// what is not a note, and until the note is read.
  IntColumn get words => integer().nullable()();

  /// How many boxes of the note are still to tick (#1529). Null as [words] is.
  IntColumn get openTasks => integer().nullable()();
}

/// Every frontmatter key of every note: `title`, `tags`, `date`, `pinned`
/// and `aliases` alongside whatever else the note declares.
///
/// One row per (note, key, value) — not per (note, key): a key whose value
/// is a list is one field with several values, and filtering by
/// `projects = alpha` has to match a note that lists alpha among others.
/// Nested maps arrive flattened onto dotted keys (`author.name`), so the
/// table stays two columns wide whatever the block's shape.
///
/// The known keys are also materialized on [Notes]; this table is what
/// makes *any* key filterable (T-M4-03). The primary key answers "the
/// fields of this note"; the index answers the other direction, "the
/// notes whose `status` is `draft`", which is what filtering asks.
///
/// [value] compares without regard to case (`COLLATE NOCASE`, the way the
/// stems do), so "the notes whose `status` is `Draft`" is an equality the
/// index answers: a `lower(value)` over the column could not use it past
/// the key (#1037). The index ends in the note, so counting the notes of a
/// key or a value reads the index alone.
///
/// [number] and [day] are what the value is worth, for the comparisons and
/// the orders of the search (#1598): `fields_key_worth` answers a range of
/// either, the numbers after the days because a day has no number.
@TableIndex(name: 'fields_key_value', columns: {#key, #value, #noteId})
@TableIndex(
  name: 'fields_key_worth',
  columns: {#key, #number, #day, #value, #noteId},
)
class FrontmatterFields extends Table {
  /// The id of the note the field belongs to.
  IntColumn get noteId => integer()();

  /// The key, lowercased; dotted for a nested map's leaf.
  TextColumn get key => text()();

  /// One of the key's values, as text; compared without regard to case.
  TextColumn get value => text().customConstraint('COLLATE NOCASE')();

  /// The number [value] writes; null for any other text (#1598).
  RealColumn get number => real().nullable()();

  /// The day [value] writes, as `dayWorth` counts it; null for any other text.
  IntColumn get day => integer().nullable()();

  @override
  Set<Column> get primaryKey => {noteId, key, value};
}

/// The link-resolution index: one row per note *stem* (filename without
/// `.md`, lowercased) and — from M4 on — per frontmatter alias, both
/// `COLLATE NOCASE` so `[[note]]` and `[[Note]]` share a candidate set.
///
/// Rows are maintained by the indexer on insert/rename/delete; the table is
/// rebuildable from disk by a full rescan. The primary key resolves a
/// link; the index is for the maintenance, which deletes a note's rows by
/// its id — once per re-indexed note, so a scan there is a scan per note.
@TableIndex(name: 'stems_note', columns: {#noteId})
class NoteStems extends Table {
  /// The normalized (lowercased) stem or alias text.
  TextColumn get stem => text().customConstraint('COLLATE NOCASE')();

  /// The id of the note row the stem points at.
  IntColumn get noteId => integer()();

  /// Where the stem came from: `file` (the filename stem) or `alias`
  /// (a frontmatter alias).
  TextColumn get source => text()();

  @override
  Set<Column> get primaryKey => {stem, noteId, source};
}

/// A tag, normalized (lowercased, no leading `#`); the tag name is the key.
class Tags extends Table {
  /// The normalized tag name.
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {name};
}

/// Which note carries which tag, and from where: frontmatter `tags:` or an
/// inline `#tag`. One row per (tag, note, source) — a tag in both sources
/// has two rows, so the counts and the source survive.
@TableIndex(name: 'note_tags_note', columns: {#noteId})
class NoteTags extends Table {
  /// The normalized tag name (see [Tags]).
  TextColumn get tag => text()();

  /// The ids of the note row.
  IntColumn get noteId => integer()();

  /// Whether the tag came from frontmatter (true) or inline `#tag` (false).
  BoolColumn get isFrontmatter => boolean()();

  @override
  Set<Column> get primaryKey => {tag, noteId, isFrontmatter};
}

/// A resolved link edge between two notes; dead links are skipped, so every
/// row points at an existing note. Read in reverse by the rename/move rewrite
/// (`ReferrerDao.pathsOf`, #507) and by "Links to this note"
/// (`ReferrerDao.page`, #842).
///
/// A file that is not a note has its uses here too: the links and embeds of
/// it, the pictures in HTML and the properties that name it (#1579).
///
/// The primary key reads a note's outgoing links; the index reads them the
/// way those two do, which is the direction the key cannot answer.
@TableIndex(name: 'links_to', columns: {#toNote, #fromNote, #kind})
class NoteLinks extends Table {
  /// The id of the note containing the link.
  IntColumn get fromNote => integer()();

  /// The id of the linked note, or of the file.
  IntColumn get toNote => integer()();

  /// How it is named ([LinkKind]): `wiki` (`[[…]]`) or `md` (`[t](p)`),
  /// `propNote` or `propNoteMd` for the same in a property (#1588), and
  /// for a file also `html` (`<img src>`), `prop` or `propWiki` (a
  /// property's value).
  TextColumn get kind => text()();

  @override
  Set<Column> get primaryKey => {fromNote, toNote, kind};
}

/// A link edge a scan has parsed but not resolved yet (#302).
///
/// A directory-at-a-time scan writes a directory's content rows as it
/// walks, but its link edges have to wait for the whole tree: a target may
/// be a note a later directory is about to introduce, or one whose move
/// between folders pairs only at the end. This table is the queue, and it
/// is durable on purpose — a scan that never reached its end (a crash, a
/// killed process) leaves its edges here for the next scan to resolve.
/// Losing them would not be repaired by the content-row check the way a
/// half-written content pass is: the note's FTS row lands with the rest of
/// its content, and a missing edge looks exactly like a note with no
/// links.
///
/// The primary key deletes a note's stale edges before its content pass
/// queues the fresh ones, and its leading column is what the scan pages
/// the queue by (insertion order).
class PendingLinks extends Table {
  /// The id of the note the link is written in.
  IntColumn get noteId => integer()();

  /// The target text as written.
  TextColumn get target => text()();

  /// How the target is named ([LinkKind]), as in [NoteLinks].
  TextColumn get kind => text()();

  @override
  Set<Column> get primaryKey => {noteId, target, kind};
}

/// A link target a note holds that no note answered when the note was
/// indexed (#974): the way back from a note that appears to the links that
/// were waiting for it.
///
/// A dead link has no edge in [NoteLinks], and the note it names may be made
/// later — from the dead link itself, by hand, restored from the trash,
/// synced in. Without a record of the target nothing could tell which notes
/// to look at then, short of reading every note. The record is keyed by
/// [stem], the name a note has to carry to answer the link (`note_stems`),
/// so a note that appears finds its waiting links by an index lookup,
/// whatever the library's size.
///
/// A row is not removed when an edge is made from it: a note that is
/// deleted takes the edges to it along, and made again — restored — it has
/// to find the link still waiting. It goes when the note it belongs to is
/// indexed again, which writes its links anew, or deleted.
///
/// What names a file that is not a note is kept also when the file is there
/// ([found], #1579): a file that moves or is restored gets a new row, and the
/// edges to the old one are gone.
///
/// The primary key deletes a note's rows; the index finds the rows a stem
/// is waited on by. A reserved device name has a row for each stem a note
/// can be indexed under (`LinkPaths.stemVariants`).
@TableIndex(name: 'dangling_stem', columns: {#stem})
class DanglingLinks extends Table {
  /// The id of the note the link is written in.
  IntColumn get noteId => integer()();

  /// The stem a note answers the link by, lowercased.
  TextColumn get stem => text().customConstraint('COLLATE NOCASE')();

  /// The target text as written.
  TextColumn get target => text()();

  /// How the target is named ([LinkKind]), as in [NoteLinks].
  TextColumn get kind => text()();

  /// Whether it names a file and has an edge to it: kept for when the file
  /// goes, and not asked about until then (#1579).
  BoolColumn get found => boolean()();

  @override
  Set<Column> get primaryKey => {noteId, target, kind, stem};
}

/// The headings of a note, one row each: the text a `[[Note#Heading]]` link
/// completes and a `[[##` search lists across the library (#845).
///
/// The primary key reads a note's headings in line order and is what a
/// re-index of the note deletes by; finding a heading by what was typed goes
/// through the `note_anchors_fts` word index, never a scan of this table.
class NoteHeadings extends Table {
  /// The id of the note the heading is in.
  IntColumn get noteId => integer()();

  /// The logical line the heading is on.
  IntColumn get line => integer()();

  /// The heading level, 1..6.
  IntColumn get level => integer()();

  /// The heading text, as the outline reads it.
  TextColumn get heading => text()();

  @override
  Set<Column> get primaryKey => {noteId, line};
}

/// The blocks of a note that end with a ` ^id`, one row each: what a
/// `[[Note#^id]]` link completes and a `[[^^` search lists across the
/// library (#844).
class NoteBlocks extends Table {
  /// The id of the note the block is in.
  IntColumn get noteId => integer()();

  /// The block id, without its `^`.
  TextColumn get blockId => text()();

  /// The line the block starts on.
  IntColumn get line => integer()();

  /// The block's first words, to tell one id from another in a list.
  TextColumn get excerpt => text()();

  @override
  Set<Column> get primaryKey => {noteId, blockId};
}

/// The pragmas an index connection opens with: those of every connection
/// of the app, and incremental auto-vacuum.
///
/// A note rewritten gives its old full-text pages back to the file's free
/// list, and without auto-vacuum the file never shrinks after a big note
/// is shortened or deleted. Incremental, not full: full moves pages at
/// every commit, a save's included; this gives them back when a full scan
/// asks (`PRAGMA incremental_vacuum`, `Indexer.fullScan`). The mode takes
/// on a new file, or on an old one at its next vacuum.
///
/// The timeout comes first: the vacuum mode reads the file, and without one
/// an index another connection holds for a moment would fail to open, and the
/// search that opened it with it.
void indexDatabaseSetup(sqlite3.Database db) {
  db
    ..execute('PRAGMA busy_timeout = 5000')
    ..execute('PRAGMA auto_vacuum = INCREMENTAL')
    ..execute('PRAGMA journal_mode = WAL');
}

/// One library's note index.
///
/// Every table here is derived: deleting the file and rescanning the
/// library reproduces it exactly. That is why it lives in the app's
/// private storage and not in `.niman/` — a cache must be deletable
/// without loss and must never sync (T-ML-03).
///
/// One file per library, named by a digest of the library path (see
/// `libraryIndexFile`), so opening a second library does not scan over
/// the first one's rows. The file is created at the current schema and
/// never migrated: a shape change means deleting it and rescanning,
/// which costs a walk and loses nothing.
@DriftDatabase(
  tables: [
    Notes,
    NoteStems,
    Tags,
    NoteTags,
    NoteLinks,
    FrontmatterFields,
    PendingLinks,
    DanglingLinks,
    NoteHeadings,
    NoteBlocks,
  ],
)
class IndexDatabase extends _$IndexDatabase {
  /// Creates the index on top of [e].
  new(super.e);

  /// v1: M3's tree, stems, tags and links. v2: the frontmatter fields
  /// table and the three known-field columns on `notes` (T-M4-02). v3:
  /// the six indexes the million-note pass showed missing (T-M6-01). v4:
  /// the full-text table keeps its word index and no copy of the text.
  /// v5: the pending link edges a directory-at-a-time scan resolves at the
  /// end of its walk (#302). v6: embeds and images are edges too, so a
  /// rename finds the notes that cite an attachment (#507) — an index
  /// written before holds none for them, and is wiped and rescanned.
  /// v7: the created column, for the tree's date-created order (#726) —
  /// the same wipe and rescan.
  /// v8: the headings and block ids of every note and their word index, for
  /// `[[##` and `[[^^` (#845, #844) — the same wipe and rescan.
  /// v9: `links_to` holds the referrer and the link form beside the target,
  /// so "Links to this note" pages a note's edges in index order (#842) —
  /// the same wipe and rescan.
  /// v10: a heading's text leaves its trailing ` ^id` off (#912), and an
  /// own-line id below another names no block (#915), so the stored
  /// headings, block ids and their word index of an index written before
  /// are stale — the same wipe and rescan.
  /// v11: `dangling_links` keeps the targets no note answered, keyed by the
  /// stem that would, so a note made later finds the links waiting for it
  /// (#974) — an index written before holds none, and is wiped and rescanned.
  ///
  /// v12: the full-text table keeps a prefix index for two, three and four
  /// letters (#1039), so the first keystrokes of a word are a lookup, not an
  /// expansion of the vocabulary; a frontmatter value compares without
  /// regard to case, in an index that ends in the note (#1037) — the same
  /// wipe and rescan.
  /// v13: `name_key`, the tree's name order — case-insensitive, accent-folded,
  /// natural (#1070) — and the `notes_tree` index it is read through. An index
  /// written before has none: wiped and rescanned.
  /// v14: the full-text table splits a note into `title`, `aliases`,
  /// `headings`, `tags` and `body`, so a word in a title or an alias weighs
  /// more than one in the text (#1507) — the same wipe and rescan.
  /// v15: a picture in HTML and a file named in a property are edges, so a
  /// rename finds the notes that use a file that way (#1579) — an index
  /// written before holds none, and is wiped and rescanned.
  /// v16: a note linked to from a property is an edge, and a note has its
  /// words (#1588) — the same wipe and rescan.
  /// v17: a property's value keeps the number or the day it writes, and the
  /// words of a note an index (#1598) — the same wipe and rescan.
  /// v18: a note has its open tasks (#1529) — the same wipe and rescan.
  @override
  int get schemaVersion => 18;

  /// The word index of every note's headings and block ids (#844, #845):
  /// raw SQL like `notes_fts`, one row per note (`rowid` = `notes.id`) whose
  /// `headings` column holds the note's headings and `blocks` its block ids
  /// and their first words. A `[[##term` or `[[^^term` search is a prefix
  /// query on it, cut to a bound, which names the notes to read the rows of
  /// from `note_headings` / `note_blocks` — a lookup in the index of words,
  /// never a scan of the headings of a million notes.
  static const String _createAnchorsFts =
      'CREATE VIRTUAL TABLE IF NOT EXISTS note_anchors_fts USING '
      "fts5(headings, blocks, content = '', contentless_delete = 1, "
      "tokenize = 'unicode61 remove_diacritics 2')";

  /// The tree's order in an index: a folder's children, folders first, by
  /// name key, the name breaking ties — what `NoteDao.children` and `tree`
  /// read in order, without sorting (#1070, #1064). Not a `@TableIndex`:
  /// those cannot say `is_dir DESC`. It also answers the lookup by `parent`.
  static const String _createTreeIndex =
      'CREATE INDEX IF NOT EXISTS notes_tree ON notes '
      '(parent, is_dir DESC, name_key, name)';

  /// The notes by modification time, files apart from folders: what
  /// `NoteDao.recentlyModified` reads newest first.
  static const String _createRecentIndex =
      'CREATE INDEX IF NOT EXISTS notes_recent ON notes (is_dir, modified)';

  /// The notes by creation time, files apart from folders: what a
  /// `created:` filter of the search reads (#1502), as `notes_recent` serves
  /// `modified:`.
  static const String _createCreatedIndex =
      'CREATE INDEX IF NOT EXISTS notes_created ON notes (is_dir, created)';

  /// The notes by name, files apart from folders: what a search of filters
  /// ordered by name pages through (#1506). `notes_tree` has the same key,
  /// but folder by folder; without this one every page sorted every note the
  /// filters pass, a second or more of them at a million notes.
  static const String _createNameIndex =
      'CREATE INDEX IF NOT EXISTS notes_name ON notes (is_dir, name_key)';

  /// The notes by how many words they have, files apart from folders: what
  /// `words:>1000` and `sort:words` of the search read (#1598).
  static const String _createWordsIndex =
      'CREATE INDEX IF NOT EXISTS notes_words ON notes (is_dir, words)';

  /// The notes with a task to do: what `has:task` reads (#1529), a partial
  /// index as [_createPinnedIndex] is. `is_dir` is first, or the planner would
  /// take an index of every note that has it.
  static const String _createTasksIndex =
      'CREATE INDEX IF NOT EXISTS notes_tasks ON notes (is_dir, path) '
      'WHERE open_tasks > 0';

  /// The pinned notes by path: a partial index, one entry per pinned note,
  /// so `FieldRepo.pinnedNotes` reads the few rows it names, not the table
  /// (#1065). The query has to say `pinned = 1` as a literal for the planner
  /// to prove the index covers it.
  static const String _createPinnedIndex =
      'CREATE INDEX IF NOT EXISTS notes_pinned ON notes (path) '
      'WHERE pinned = 1';

  /// Which rows are files and not notes: what `notes_files` holds. A query
  /// has to say it in these words for the planner to prove the index covers
  /// it.
  static const String filesWhere =
      "is_dir = 0 AND lower(substr(name, -3)) <> '.md' "
      "AND lower(substr(name, -7)) <> '.canvas'";

  /// The files that are not notes, the largest first: a partial index, so
  /// the attachments of a library are paged and counted without reading its
  /// notes (#1579). `is_dir` is one value in it, and leads: the planner,
  /// which has no statistics, would take an index that does over one that
  /// does not.
  static const String _createFilesIndex =
      'CREATE INDEX IF NOT EXISTS notes_files ON notes '
      '(is_dir, size DESC, name_key, name) WHERE $filesWhere';

  /// Builds the `notes_recent` index the Home's recently modified tile
  /// (#535) walks, when this file lacks it; nothing when it has it.
  ///
  /// A new or upgraded file gets it as it is created, empty. A file from
  /// before the index gets it here, which the library calls after it is
  /// open and its tree shown (#671): built on open, it held the very first
  /// launch after the update while SQLite sorted every row. Not declared
  /// as a `@TableIndex` either: that is a schema bump, and an upgrade of
  /// this file is a wipe and a full rescan. Until it exists, the tile's
  /// query reads the table, which still answers.
  Future<void> ensureRecentIndex() => customStatement(_createRecentIndex);

  /// Builds the `notes_created` index (#1502) on a file from before it, the
  /// way [ensureRecentIndex] does and for the same reason: not a schema
  /// bump. Until it exists a `created:` filter of the search reads the
  /// table, which still answers.
  Future<void> ensureCreatedIndex() => customStatement(_createCreatedIndex);

  /// Builds the `notes_name` index (#1506) on a file from before it, the way
  /// [ensureRecentIndex] does and for the same reason: not a schema bump.
  /// Until it exists a list by name sorts its notes, which still answers.
  Future<void> ensureNameIndex() => customStatement(_createNameIndex);

  /// Builds the `notes_pinned` index (#1065) on a file from before it, the
  /// way [ensureRecentIndex] does and for the same reason: not a schema
  /// bump. Until it exists the pinned query reads the table, which still
  /// answers.
  Future<void> ensurePinnedIndex() => customStatement(_createPinnedIndex);

  /// Builds the `notes_files` index (#1579) as [filesWhere] has it now, on a
  /// file from before it or from before its rows changed: the whiteboards
  /// left it (#1612). `IF NOT EXISTS` keeps the old one, which would answer
  /// from more rows than a query asks for; one SQLite kept word for word is
  /// left alone.
  Future<void> ensureFilesIndex() async {
    final kept = await customSelect(
      "SELECT sql FROM sqlite_master WHERE type = 'index' "
      "AND name = 'notes_files'",
    ).getSingleOrNull();
    if (kept?.read<String?>('sql') ==
        _createFilesIndex.replaceFirst('IF NOT EXISTS ', '')) {
      return;
    }
    await transaction(() async {
      await customStatement('DROP INDEX IF EXISTS notes_files');
      await customStatement(_createFilesIndex);
    });
  }

  /// Builds the tag counts (#692) on a file from before them, the way
  /// [ensureRecentIndex] builds its index, and for the same reason.
  Future<void> ensureTagCounts() => tag_counts.ensureTagCounts(this);

  /// Builds the trigram index of the names (#1043) on a file from before
  /// it, filled from the stems on hand; nothing when it has it. Until it
  /// exists, a contains lookup of a name answers without it.
  Future<void> ensureStemTrigrams() => stem_trigrams.ensureStemTrigrams(this);

  /// Builds the books of the Shelf (#1522) on a file from before them, filled
  /// from the files on hand; nothing when it has them. Until they exist the
  /// Shelf has no grid to draw.
  Future<void> ensureShelfBooks() => shelf.ensureShelfBooks(this);

  /// Builds the whiteboards' link queue (#1612) on a file from before it;
  /// nothing where it has it. Until it exists whiteboards have no links.
  Future<void> ensureWhiteboards() => whiteboard.ensureWhiteboardIndex(this);

  /// Builds the attachments of the manager (#1580) on a file from before them,
  /// filled from the files on hand; nothing when it has them.
  Future<void> ensureAttachments() => attachments.ensureAttachments(this);

  /// The tables an upgrade drops, dependents before the rows they key on.
  static const List<String> _allTables = [
    'notes_fts',
    'stems_fts',
    indexStateTable,
    stem_trigrams.stemTrigramsTable,
    'note_anchors_fts',
    'note_headings',
    'note_blocks',
    tag_counts.tagCountsTable,
    shelf.shelfAuthorsTable,
    shelf.shelfBooksTable,
    whiteboard.whiteboardIndexTable,
    attachments.attachmentsTable,
    'pending_links',
    'dangling_links',
    'frontmatter_fields',
    'note_links',
    'note_tags',
    'tags',
    'note_stems',
    'notes',
  ];

  /// What a new or upgraded file has besides the drift tables: the word
  /// indexes, the indexes drift cannot say, the counts and the state.
  static Future<void> _createDerivedTables(DatabaseConnectionUser db) async {
    await db.customStatement(createNotesFts);
    await db.customStatement(createStemsFts);
    await db.customStatement(createIndexState);
    await db.customStatement(_createAnchorsFts);
    await db.customStatement(_createRecentIndex);
    await db.customStatement(_createCreatedIndex);
    await db.customStatement(_createNameIndex);
    await db.customStatement(_createWordsIndex);
    await db.customStatement(_createTasksIndex);
    await db.customStatement(_createPinnedIndex);
    await db.customStatement(_createFilesIndex);
    await db.customStatement(_createTreeIndex);
    await tag_counts.createTagCounts(db);
    await stem_trigrams.createStemTrigrams(db);
    await shelf.createShelfBooks(db);
    await whiteboard.createWhiteboardIndex(db);
    await attachments.createAttachments(db);
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createDerivedTables(m.database);
    },
    // Every row here is derived from the notes on disk, so an upgrade is a
    // wipe and a rescan: the file is emptied and recreated at the new
    // shape, and the next full scan — which runs on open anyway — fills
    // it. That costs a walk and loses nothing, and it saves the app a
    // migration chain for a cache. The library's own files are not
    // touched; only this index file is.
    onUpgrade: (m, from, to) async {
      for (final table in _allTables) {
        await m.database.customStatement('DROP TABLE IF EXISTS $table');
      }
      await m.createAll();
      await _createDerivedTables(m.database);
    },
    beforeOpen: (details) async {
      // Belt and braces: an index file that predates the FTS table (or
      // lost it) rebuilds it here rather than failing every search.
      await customStatement(createNotesFts);
      await customStatement(createStemsFts);
      await customStatement(createIndexState);
      await customStatement(_createAnchorsFts);
      // Dropping the old tables freed their pages but kept them in the
      // file: without this, an index that held every note's text stays
      // that size, empty. The vacuum also puts the file on the
      // incremental auto-vacuum the connection asks for, which it can only
      // take up on a vacuum (`indexDatabaseSetup`).
      if (details.hadUpgrade) await customStatement('VACUUM');
    },
  );
}
