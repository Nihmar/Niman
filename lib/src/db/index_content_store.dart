/// Content-derived index rows: FTS, tags, links, fields and stems.
/// Everything the index derives from a note's parsed text, written and
/// repaired behind the indexer's orchestration.
library;

import 'dart:async';

import 'package:drift/drift.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/dangling_link_store.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_columns.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/index_note_content.dart';
import 'package:niman/src/db/index_scan.dart';
import 'package:niman/src/db/link_edge.dart';
import 'package:niman/src/db/notes_fts.dart';
import 'package:niman/src/db/stem_state.dart';
import 'package:niman/src/db/whiteboard_index_table.dart';
import 'package:niman/src/frontmatter/field_worth.dart';
import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stem_languages.dart';
import 'package:niman/src/whiteboard/whiteboard_links.dart';
import 'package:path/path.dart' as p;

/// A link edge whose target is resolved later than it was parsed: the note
/// that wrote it, the target text as written, and the link form.
///
/// A directory-at-a-time scan defers every edge it writes to the end of
/// the walk (#302), so a link resolves against the whole final tree —
/// including a note a later directory introduces, and a rename whose
/// pairing is only known once the old home has been walked.
typedef QueuedLink = ({int fromNote, String target, LinkKind kind});

/// Writes and repairs the content-derived rows of the notes index (#51).
///
/// Owned by the indexer facade, which calls [applyContent] after the
/// notes rows of a batch are written.
final class IndexContentStore {
  /// Creates the store over the given [IndexDatabase].
  new(this._db, this._dao)
    : _log = const AppLogger(name: 'indexer'),
      dangling = DanglingLinkStore(_db);

  final IndexDatabase _db;

  final NoteDao _dao;

  final AppLogger _log;

  /// The links waiting for a note not made yet (#974). The stems this store
  /// writes are reported to it; whoever finishes a write settles them with
  /// [DanglingLinkStore.flush].
  final DanglingLinkStore dangling;

  /// What the index remembers of the languages its stems were made with.
  late final StemState stemState = StemState(_db);

  /// The library's languages the notes are read with and stemmed in (#1508);
  /// none leaves a note without stems unless it names its own language.
  Set<StemLanguage> get stemLanguages => _stemLanguages;
  Set<StemLanguage> _stemLanguages = const {};
  String _signature = '';

  set stemLanguages(Set<StemLanguage> languages) {
    _stemLanguages = languages;
    _signature = stemSignature(languages);
  }

  /// How many notes' content rows are written per chunk transaction
  /// (T-M3-09: a big backfill must not hold frames for its whole run).
  static const _contentChunk = 64;

  /// One row's stem text, or null for directories. Every file gets a stem
  /// (not just `.md`): `![[…]]` embeds reference attachments by bare name,
  /// and the resolver answers those through the same index.
  static String? _stemFor(String name, [bool isDir = false]) =>
      isDir ? null : noteStem(name);

  /// Makes the file stem of note [noteId] match its current [name]: deletes
  /// the `source = 'file'` row (a rename moves it) and inserts the row for
  /// the new name when the row is a file.
  ///
  /// The alias rows (`source = 'alias'`) are left alone: the frontmatter
  /// that derives them does not change when a note is renamed, and the note
  /// keeps its id, so `[[nickname]]` must keep resolving (#352). Deleting
  /// them here dropped every alias of a renamed note — the rename-pair path
  /// skips the content pass, so nothing rewrote them.
  Future<void> replaceFileStems(
    int noteId,
    String name, {
    bool isDir = false,
  }) => _db.batch((batch) {
    batch.deleteWhere(
      _db.noteStems,
      (s) => s.noteId.equals(noteId) & s.source.equals('file'),
    );
    final stem = _addFileStem(batch, noteId, name, isDir: isDir);
    if (stem != null) dangling.came(stem);
  });

  /// Adds the file stems of the rows just made for [files], which have none.
  Future<void> addFileStems(List<({int id, String name})> files) async {
    for (var at = 0; at < files.length; at += _stemChunk) {
      await _db.batch((batch) {
        for (final file in files.skip(at).take(_stemChunk)) {
          final stem = _addFileStem(batch, file.id, file.name);
          if (stem != null) dangling.came(stem);
        }
      });
    }
  }

  /// How many stems go to the database in one message.
  static const _stemChunk = 500;

  /// Adds the file stem of note [noteId] unless it is there; answers it.
  String? _addFileStem(
    Batch batch,
    int noteId,
    String name, {
    bool isDir = false,
  }) {
    final stem = _stemFor(name, isDir);
    if (stem == null) return null;
    batch.insert(
      _db.noteStems,
      NoteStemsCompanion.insert(stem: stem, noteId: noteId, source: 'file'),
      mode: InsertMode.insertOrIgnore,
    );
    dangling.appeared(stem);
    return stem;
  }

  /// Deletes the row at [path] and all under it ([NoteDao.deleteSubtree]),
  /// and has the uses of the files among them asked about again: another
  /// file of the name may be the one they name now (#1579). So have the
  /// whiteboards that name any of them (#1612).
  Future<int> prune(String path) async {
    await dangling.whiteboards.going(path);
    await dangling.filesGo(path);
    return await _dao.deleteSubtree(path);
  }

  /// Whether every md note has a content row (`notes_fts.rowid`
  /// = `notes.id`, same for tags/links — they are written together).
  ///
  /// The word index has the whiteboards too, written when they are read from
  /// their queue (`whiteboard_queue.dart`) and not by a scan, so their rows are
  /// counted apart: there are few of them (#1614).
  ///
  /// Count-based; the join runs only when the counts differ. The mismatch
  /// is the migration case: a v7-era index has the tree but no content
  /// rows, and an unchanged rescan must still build them once.
  Future<bool> contentIndexComplete() async {
    final whiteboards = await dangling.whiteboards.exists
        ? '(SELECT count(*) FROM $whiteboardIndexTable AS w '
              'JOIN notes_fts_docsize AS d ON d.id = w.id)'
        : '0';
    final rows = await _db
        .customSelect(
          'SELECT (SELECT count(*) FROM notes WHERE is_dir = 0 '
          "AND lower(substr(name, -3)) = '.md') AS notes, "
          '(SELECT count(*) FROM notes_fts) - $whiteboards AS fts, '
          '(SELECT count(*) FROM notes WHERE is_dir = 0) AS files, '
          "(SELECT count(*) FROM note_stems WHERE source = 'file') AS stems, "
          '(SELECT count(*) FROM notes WHERE is_dir = 0 '
          "AND lower(substr(name, -3)) <> '.md' "
          'AND (title IS NOT NULL OR date IS NOT NULL '
          'OR pinned <> 0)) AS stray',
        )
        .getSingle();
    // `stray` counts frontmatter recorded against a file that is not a
    // note — impossible now, but an index written before that was fixed
    // can hold some. Counting it here is what gets the repair pass run on
    // a library where nothing else changed: the no-write exit is skipped
    // until the rows are clean.
    return rows.read<int>('notes') == rows.read<int>('fts') &&
        rows.read<int>('files') == rows.read<int>('stems') &&
        rows.read<int>('stray') == 0;
  }

  /// How many paths fit in one `IN (...)` — under SQLite's variable limit
  /// with room to spare.
  static const _pathChunk = 400;

  /// The subset of [rels] whose notes have no `notes_fts` row — the content
  /// rows a v7-era index is missing. Checked in chunks, so a scan repairs
  /// them a directory (or a batch) at a time and never holds a whole
  /// library's missing paths in memory (#302).
  Future<List<String>> missingFtsAmong(Iterable<String> rels) async {
    final all = rels.toList(growable: false);
    if (all.isEmpty) return const [];
    final out = <String>[];
    for (var i = 0; i < all.length; i += _pathChunk) {
      final end = i + _pathChunk < all.length ? i + _pathChunk : all.length;
      final chunk = all.sublist(i, end);
      final placeholders = List.filled(chunk.length, '?').join(', ');
      final rows = await _db
          .customSelect(
            'SELECT notes.path FROM notes LEFT JOIN notes_fts '
            'ON notes.id = notes_fts.rowid WHERE notes_fts.rowid IS NULL '
            'AND notes.path IN ($placeholders)',
            variables: [for (final rel in chunk) Variable<String>(rel)],
          )
          .get();
      out.addAll([for (final row in rows) row.read<String>('path')]);
    }
    return out;
  }

  /// The one-time repairs an index written before a rule existed owes: file
  /// stems missing since embeds made them worth having (T-M3-09), and
  /// frontmatter recorded against a file that is not a note.
  ///
  /// Answers whether either wrote. Paged, so repairing a library never
  /// holds it in memory (#302); a full scan calls this once, at its end.
  Future<bool> repairDerivedRows() async {
    final stems = await _repairMissingFileStems();
    final stray = await _clearNonNoteFrontmatter();
    return stems || stray;
  }

  /// Writes the missing file stems (every file without one) — the one-time
  /// repair when non-`.md` files gained stems (embeds) after an older index
  /// was built. One page at a time: at a million attachments the repair
  /// used to hold them all before writing the first stem (#302).
  Future<bool> _repairMissingFileStems() async {
    var wrote = false;
    while (true) {
      final rows = await _db
          .customSelect(
            'SELECT notes.id, notes.name FROM notes LEFT JOIN note_stems '
            "ON note_stems.note_id = notes.id AND note_stems.source = 'file' "
            'WHERE note_stems.note_id IS NULL AND notes.is_dir = 0 LIMIT '
            '$_contentChunk',
          )
          .get();
      if (rows.isEmpty) break;
      _log.info('contents: writing ${rows.length} missing file stem(s)');
      // A written row leaves the result set, so the next query pages on its
      // own however many there are.
      await _db.transaction(() async {
        for (final row in rows) {
          await replaceFileStems(row.read<int>('id'), row.read<String>('name'));
        }
      });
      wrote = true;
      if (rows.length < _contentChunk) break;
      await Future<void>.delayed(Duration.zero);
    }
    return wrote;
  }

  /// Clears frontmatter the index should never have recorded: the known
  /// fields on a row that is not a Markdown note, and its field rows.
  ///
  /// A one-time repair, like the missing file stems above. `rescanFiles`
  /// used to read whatever it was handed, so pinning a `todo.txt` — which
  /// wrote a YAML block into it — came back as `pinned` on that row and
  /// put the file in the tree's pinned block. The write path is fixed;
  /// this takes back what it already recorded.
  /// Answers whether anything was cleared.
  Future<bool> _clearNonNoteFrontmatter() async {
    const nonNote = "is_dir = 0 AND lower(substr(name, -3)) <> '.md'";
    final fixed = await _db.customUpdate(
      'UPDATE notes SET title = NULL, date = NULL, pinned = 0 '
      'WHERE $nonNote AND (title IS NOT NULL OR date IS NOT NULL '
      'OR pinned <> 0)',
      updates: {_db.notes},
    );
    if (fixed == 0) return false;
    _log.info('contents: cleared frontmatter on $fixed non-note row(s)');
    await _db.customStatement(
      'DELETE FROM frontmatter_fields WHERE note_id IN '
      '(SELECT id FROM notes WHERE $nonNote)',
    );
    return true;
  }

  /// Writes the content-derived rows — `notes_fts` (its five columns),
  /// `note_tags` (+ the `tags` table) and the resolved `note_links` edges
  /// — for changed notes. Runs after the notes rows of the batch are
  /// written, so links pointing at notes indexed later in the same walk
  /// resolve; [paired] rels keep their existing rows (their content did
  /// not change — the rename only moved the path), but their link edges are
  /// written again when one of their links reads from the note's folder
  /// ([LinkPaths.dependsOnLocation]): the note may have moved to another
  /// one (#491).
  ///
  /// With [pendingLink] set, the link edges are handed to it instead of
  /// resolved here: the caller collects them and writes them once its tree
  /// is final. The note's stale edges are still dropped now.
  ///
  /// Answers whether a note's title, date or pin changed (#760): the tree
  /// draws all three — the title as the row's name, the date at its right,
  /// the pin in the pinned block — so a save that changed one has moved
  /// what the tree draws, not only the note's size and time.
  Future<bool> applyContent(
    Map<String, NoteContent> contents, {
    required Set<String> paired,
    bool repair = true,
    void Function(QueuedLink link)? pendingLink,
  }) async {
    // Notes only. FTS, tags, links and frontmatter fields are all derived
    // from Markdown, and the completeness check counts `.md` rows, so a
    // non-note that reached here would be indexed and then permanently
    // look like a missing row to the repair pass.
    final items = <(Note, NoteContent)>[];
    // A paired note keeps its rows, and with them the edges it resolved
    // from its old folder: the ones that read from its folder are written
    // again, and only those notes (the cost is the move's, not the
    // library's).
    final moved = <(Note, NoteContent)>[];
    final rows = await _dao.byPaths(contents.keys);
    for (final c in contents.values) {
      if (!isNoteFile(p.basename(c.rel))) continue;
      final isPaired = paired.contains(c.rel);
      if (isPaired && !_anyDependsOnLocation(c)) continue;
      if (rows[c.rel] case final row?) {
        (isPaired ? moved : items).add((row, c));
      }
    }

    // One-time repairs, before the early return: an index built before
    // files gained stems (embeds — `![[foo.png]]` by bare name) has every
    // FTS row but no attachment stems, so an unchanged rescan must still
    // write the missing ones. Sitting after the `items.isEmpty` return it
    // never ran — content rows were complete, nothing else was rewritten
    // (T-M3-09 device report: `![[…]]` images stayed placeholders).
    // A directory-at-a-time scan asks for them once, not per directory.
    if (repair) await repairDerivedRows();
    if (items.isEmpty && moved.isEmpty) return false;
    // The rows were read before the write: what the tree draws now.
    final drawn = items.any((item) => _drawsDifferently(item.$1, item.$2));

    // Link targets resolve once per pass — one stems lookup per distinct
    // stem and one notes lookup, via [LinkResolver.resolveBatch] — instead
    // of two queries per link (the per-link queries dominated the content
    // pass: hundreds of notes × a dozen links each). When the caller defers
    // the edges there is nothing to resolve yet.
    final edges = await LinkEdges.of(LinkResolver(_db), [
      if (pendingLink == null)
        for (final (row, c) in [...items, ...moved]) ..._queriesOf(c, row.path),
    ]);

    // Chunked writes: each chunk its own transaction with a yield between
    // chunks, so a large backfill leaves frames free (typing stays
    // responsive) — and a partial pass is repaired by the completeness
    // check on the next scan.
    for (var i = 0; i < items.length; i += _contentChunk) {
      final end = i + _contentChunk < items.length
          ? i + _contentChunk
          : items.length;
      await _db.transaction(() async {
        for (final (row, c) in items.sublist(i, end)) {
          await _writeContentRow(row, c, edges, pendingLink);
        }
      });
      if (end < items.length) await Future<void>.delayed(Duration.zero);
    }
    for (var i = 0; i < moved.length; i += _contentChunk) {
      final end = i + _contentChunk < moved.length
          ? i + _contentChunk
          : moved.length;
      await _db.transaction(() async {
        for (final (row, c) in moved.sublist(i, end)) {
          await _db.batch(
            (batch) => _writeLinks(batch, row, c, edges, pendingLink),
          );
        }
      });
      if (end < moved.length) await Future<void>.delayed(Duration.zero);
    }
    return drawn;
  }

  /// Whether [c] gives [row] another title, date or pin than the one the
  /// tree draws now (#760) — the three fields [writeFields] puts on the row.
  static bool _drawsDifferently(Note row, NoteContent c) =>
      row.title != c.fields['title']?.first ||
      row.pinned != c.pinned ||
      !_sameSecond(row.date, c.date);

  /// Whether [a] and [b] are the same second: the index keeps seconds, and
  /// the stored date comes back local where the parsed one may be UTC.
  static bool _sameSecond(DateTime? a, DateTime? b) {
    if (a == null || b == null) return a == b;
    return a.millisecondsSinceEpoch ~/ 1000 == b.millisecondsSinceEpoch ~/ 1000;
  }

  /// Everything [c] names, asked as written in the note at [from], with the
  /// kind its edge is written under: the links, the embeds and images, which
  /// a rename or move has to find the note by as well (#507), the pictures in
  /// HTML (#1579), and the notes and files in properties (#1588, #1579).
  static Iterable<(LinkQuery, LinkKind)> _queriesOf(
    NoteContent c,
    String from,
  ) sync* {
    for (final link in c.links.followedBy(c.embeds)) {
      final query = linkQueryOf(link, from);
      if (query == null) continue;
      yield (query, link is WikiLink ? LinkKind.wiki : LinkKind.md);
    }
    for (final src in c.images) {
      final query = fileQueryOf(src, LinkKind.html, from);
      if (query != null) yield (query, LinkKind.html);
    }
    for (final link in c.propertyLinks) {
      final query = fileQueryOf(link.target, link.kind, from);
      if (query != null) yield (query, link.kind);
    }
  }

  /// Whether anything [c] names is read from the note's folder (#491), so
  /// that moving the note can change what it is: the paired/moved note the
  /// edges are written again for.
  static bool _anyDependsOnLocation(NoteContent c) => _queriesOf(c, c.rel).any(
    (asked) => LinkPaths.dependsOnLocation(
      asked.$1.target,
      markdown: asked.$1.markdown,
    ),
  );

  /// The content-derived rows of one note within a chunk transaction:
  /// FTS (its five columns), file + alias stems, tags, and the resolved
  /// link edges from the batched resolution map (or the caller's pending
  /// sink, when it defers them).
  ///
  /// One message to the database's isolate, not one for each of the some
  /// thirty statements: the messages were a third of a first scan.
  Future<void> _writeContentRow(
    Note row,
    NoteContent c,
    LinkEdges edges,
    void Function(QueuedLink link)? pendingLink,
  ) async {
    await _db.batch((batch) {
      _writeWords(batch, row.id, c.columns);
      // The file stem (and the alias stems) are content-derived too: a
      // v7-era restore has no stems at all, so the content pass adds the
      // one that is missing instead of relying on the insert path alone. The
      // file is where it was, and only read again: no path of a whiteboard
      // names another file for it (#1612).
      _addFileStem(batch, row.id, row.name);
      _writeAliasStems(batch, row.id, c);
      _writeTags(
        batch,
        row.id,
        frontmatter: c.frontmatterTags,
        inline: c.inlineTags,
      );
      _writeAnchors(batch, row.id, c);
      _writeFields(
        batch,
        row.id,
        fields: c.fields,
        date: c.date,
        pinned: c.pinned,
        words: Value(c.words),
        openTasks: Value(c.openTasks),
      );
      _writeLinks(batch, row, c, edges, pendingLink);
    });
    await _noteStale(row.id, c.columns);
  }

  /// Rewrites the rows of note [noteId] in the word index and in the stem table
  /// to [columns] (null leaves them deleted).
  void _writeWords(Batch batch, int noteId, IndexColumns? columns) {
    batch.customStatement('DELETE FROM notes_fts WHERE rowid = ?', [noteId]);
    if (columns != null) {
      batch.customStatement(
        'INSERT INTO notes_fts (rowid, ${notesFtsColumns.join(', ')}) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        <Object?>[
          noteId,
          columns.title,
          columns.aliases,
          columns.headings,
          columns.tags,
          columns.body,
        ],
      );
    }
    _writeStems(batch, noteId, columns);
  }

  void _writeStems(Batch batch, int noteId, IndexColumns? columns) {
    batch.customStatement('DELETE FROM stems_fts WHERE rowid = ?', [noteId]);
    final stems = columns?.stems;
    if (stems == null) return;
    batch.customStatement(
      'INSERT INTO stems_fts (rowid, ${stemsFtsColumns.join(', ')}) '
      'VALUES (?, ?, ?, ?)',
      <Object?>[noteId, stems.title, stems.headings, stems.body],
    );
  }

  /// Rewrites the row of note [noteId] in the stem table to the stems of
  /// [columns] (none leaves it deleted).
  ///
  /// A note read before the languages changed carries the signature it was
  /// read with: written all the same, and recorded as stale so that the pass
  /// that makes the stems again makes this note's too.
  Future<void> writeStems(int noteId, IndexColumns columns) async {
    await _db.batch((batch) => _writeStems(batch, noteId, columns));
    await _noteStale(noteId, columns);
  }

  Future<void> _noteStale(int noteId, IndexColumns columns) async {
    if (columns.signature == _signature) return;
    await stemState.stale(noteId, _signature);
  }

  /// Rewrites the heading and block-id rows of note [noteId] to match [c]
  /// (#844, #845), and its row of the word index they are searched through.
  ///
  /// The word index holds the headings and the ids as words (`headings`
  /// joined by line breaks, `blocks` as each id and its first words), so a
  /// search names the notes to read the rows of: an indexed lookup however
  /// many notes the library has.
  void _writeAnchors(Batch batch, int noteId, NoteContent c) {
    batch
      ..deleteWhere(_db.noteHeadings, (h) => h.noteId.equals(noteId))
      ..deleteWhere(_db.noteBlocks, (b) => b.noteId.equals(noteId))
      ..customStatement('DELETE FROM note_anchors_fts WHERE rowid = ?', [
        noteId,
      ]);
    if (c.headings.isEmpty && c.blocks.isEmpty) return;
    for (final heading in c.headings) {
      batch.insert(
        _db.noteHeadings,
        NoteHeadingsCompanion.insert(
          noteId: noteId,
          line: heading.line,
          level: heading.level,
          heading: heading.text,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
    for (final block in c.blocks) {
      batch.insert(
        _db.noteBlocks,
        NoteBlocksCompanion.insert(
          noteId: noteId,
          blockId: block.id,
          line: block.line,
          excerpt: block.excerpt,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
    batch.customStatement(
      'INSERT INTO note_anchors_fts (rowid, headings, blocks) '
      'VALUES (?, ?, ?)',
      <Object?>[
        noteId,
        [for (final heading in c.headings) heading.text].join('\n'),
        [for (final block in c.blocks) '${block.id} ${block.excerpt}']
            .join('\n'),
      ],
    );
  }

  /// Writes the known frontmatter fields onto the note row itself and the
  /// whole block into `frontmatter_fields` (T-M4-02).
  ///
  /// The three known ones are on the row because the tree renders them per
  /// visible row; the table holds every key, including those three, and is
  /// what a `key = value` filter reads. A note whose block was removed —
  /// or never parsed — writes them back as null/false, so a title that is
  /// gone stops overriding the filename.
  Future<void> writeFields(
    int noteId, {
    required Map<String, List<String>> fields,
    required DateTime? date,
    required bool pinned,
  }) => _db.batch(
    (batch) =>
        _writeFields(batch, noteId, fields: fields, date: date, pinned: pinned),
  );

  /// [words] and [openTasks] are what the note's text counts, left as they are
  /// by a write that has read the frontmatter alone.
  void _writeFields(
    Batch batch,
    int noteId, {
    required Map<String, List<String>> fields,
    required DateTime? date,
    required bool pinned,
    Value<int?> words = const Value.absent(),
    Value<int?> openTasks = const Value.absent(),
  }) {
    batch
      ..update(
        _db.notes,
        NotesCompanion(
          title: Value(fields['title']?.first),
          date: Value(date),
          pinned: Value(pinned),
          words: words,
          openTasks: openTasks,
        ),
        where: (t) => t.id.equals(noteId),
      )
      ..deleteWhere(_db.frontmatterFields, (f) => f.noteId.equals(noteId));
    for (final entry in fields.entries) {
      for (final value in entry.value) {
        batch.insert(
          _db.frontmatterFields,
          FrontmatterFieldsCompanion.insert(
            noteId: noteId,
            key: entry.key,
            value: value,
            number: Value(fieldNumber(value)),
            day: Value(fieldDay(value)),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    }
  }

  /// Rewrites the `note_stems` alias rows (source `alias`) of note
  /// [noteId] to match [c]'s frontmatter aliases — the same index the
  /// resolver reads, so `[[alias]]` resolves by alias from M3 on.
  void _writeAliasStems(Batch batch, int noteId, NoteContent c) {
    batch.deleteWhere(
      _db.noteStems,
      (s) => s.noteId.equals(noteId) & s.source.equals('alias'),
    );
    for (final alias in c.aliases) {
      final stem = alias.toLowerCase();
      batch.insert(
        _db.noteStems,
        NoteStemsCompanion.insert(stem: stem, noteId: noteId, source: 'alias'),
        mode: InsertMode.insertOrIgnore,
      );
      dangling.appeared(stem);
    }
  }

  /// Rewrites the `note_tags` rows (and the `tags` table) of note
  /// [noteId] to match its [frontmatter] and [inline] tags.
  void _writeTags(
    Batch batch,
    int noteId, {
    required Iterable<String> inline,
    Iterable<String> frontmatter = const [],
  }) {
    batch.deleteWhere(_db.noteTags, (t) => t.noteId.equals(noteId));
    for (final (tags, isFrontmatter) in [
      (frontmatter, true),
      (inline, false),
    ]) {
      for (final tag in tags) {
        batch
          ..insert(
            _db.tags,
            TagsCompanion.insert(name: tag),
            mode: InsertMode.insertOrIgnore,
          )
          ..insert(
            _db.noteTags,
            NoteTagsCompanion.insert(
              tag: tag,
              noteId: noteId,
              isFrontmatter: isFrontmatter,
            ),
            mode: InsertMode.insertOrIgnore,
          );
      }
    }
  }

  /// Rewrites the resolved `note_links` edges of note [note] to match
  /// what [c] names: links that resolve to another indexed note or file, and
  /// uses that resolve to a file, become edges; external URLs, anchors and
  /// self-links are skipped, and a dead link is kept in `dangling_links` for
  /// the note that answers it later (#974). [edges] is what the batch
  /// resolved them to, by the rules of the single-target path.
  ///
  /// With [pendingLink] the edges are handed over unresolved, after the
  /// note's stale ones are dropped: the caller resolves them against a
  /// tree it has finished building. Either way the note's queued edges are
  /// dropped too — a leftover from a scan that never finished would
  /// resolve against content the note no longer has.
  void _writeLinks(
    Batch batch,
    Note note,
    NoteContent c,
    LinkEdges edges,
    void Function(QueuedLink link)? pendingLink,
  ) => _writeLinkQueries(
    batch,
    note,
    _queriesOf(c, note.path),
    edges,
    pendingLink,
  );

  /// Writes the rows of the whiteboard at [note]: the edges of its file cards,
  /// of its group backgrounds and of the links of its text cards (#1612), and
  /// its words and tags (#1614). [root] is the absolute path of the library.
  Future<void> writeWhiteboard(
    Note note,
    WhiteboardContent content, {
    required String root,
  }) async {
    final asked = [for (final link in content.links) (link.query, link.kind)];
    final edges = await LinkEdges.of(LinkResolver(_db), asked, root: root);
    final columns = content.columns;
    await _db.transaction(() async {
      await _db.batch((batch) {
        _writeWords(batch, note.id, columns);
        _writeTags(batch, note.id, inline: content.tags);
        batch.update(
          _db.notes,
          NotesCompanion(openTasks: Value(content.openTasks)),
          where: (t) => t.id.equals(note.id),
        );
        _writeLinkQueries(batch, note, asked, edges, null);
      });
      if (columns != null) await _noteStale(note.id, columns);
    });
  }

  void _writeLinkQueries(
    Batch batch,
    Note note,
    Iterable<(LinkQuery, LinkKind)> queries,
    LinkEdges edges,
    void Function(QueuedLink link)? pendingLink,
  ) {
    final noteId = note.id;
    batch
      ..deleteWhere(_db.noteLinks, (l) => l.fromNote.equals(noteId))
      ..deleteWhere(_db.pendingLinks, (l) => l.noteId.equals(noteId));
    dangling.forget(batch, noteId);
    for (final (query, kind) in queries) {
      if (pendingLink != null) {
        pendingLink((fromNote: noteId, target: query.target, kind: kind));
        continue;
      }
      // A dead link is an edge once its target is made (#974), and a use of a
      // file is one again when the file comes back (#1579).
      final waits = edges.waiting(query, kind, fromNote: noteId);
      if (waits != null) dangling.keep(batch, waits);
      final target = edges.target(query, kind, fromNote: noteId);
      if (target == null) continue;
      batch.insert(
        _db.noteLinks,
        NoteLinksCompanion.insert(
          fromNote: noteId,
          toNote: target.id,
          kind: kind.name,
        ),
        mode: InsertMode.insertOrIgnore,
      );
    }
  }
}
