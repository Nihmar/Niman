/// Tag-list and tag→note queries (design.md: search/tag_repo.dart).
///
/// Tags are answered from `tags`/`note_tags` — never from FTS — for the
/// tag list (counts) and for `#tag` searches. Path order for tag results,
/// so the same note folder grouping applies everywhere.
library;

import 'package:drift/drift.dart' show OrderingTerm, Variable;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/tag_counts.dart';

/// A tag with its note count.
final class TagCount {
  /// Creates a tag count.
  const new({required this.name, required this.count});

  /// The normalized tag name.
  final String name;

  /// How many notes carry it (frontmatter or inline; one source per
  /// note-tag row, so a tag in both sources still counts once — the count
  /// is over DISTINCT note ids).
  final int count;
}

/// How many notes a tag lists at once.
///
/// A tag on half a library is a list nobody scrolls and half a library's
/// rows in memory — five seconds and hundreds of megabytes at the
/// million-note gate (T-M6-01). The tag list already shows the real
/// count beside the name; this bounds what opening one costs.
const int tagNotesLimit = 500;

/// The tag data source the UI talks to (T-M3-06): tag list with counts
/// and tag→notes. [TagRepo] is the production implementation over drift;
/// widget tests inject a fake.
abstract interface class TagSource {
  /// Every tag with counts, most used first (ties alphabetical); the
  /// first [limit] of them when given.
  Future<List<TagCount>> tagCounts({int? limit});

  /// The first [limit] notes carrying [tag] (normalized — no `#`), in
  /// path order.
  Future<List<Note>> notesWithTag(String tag, {int limit});

  /// The library-relative paths of every note carrying [tag] or a tag
  /// nested under it (`tag/x`), in path order — what a rename of the tag
  /// rewrites (#1459). Read off the tag index, never from the notes.
  Future<List<String>> pathsUnderTag(String tag);
}

/// The tag side of the search data (T-M3-04/T-M3-06).
final class TagRepo implements TagSource {
  /// Creates the repo over [IndexDatabase].
  new(this._db);

  final IndexDatabase _db;

  @override
  Future<List<TagCount>> tagCounts({int? limit}) async {
    // The counts the index keeps (#692), walked from the top; an index
    // file from before them groups the tag rows until they are built.
    final source = await hasTagCounts(_db)
        ? 'SELECT tag, c FROM $tagCountsTable'
        : 'SELECT tag, count(DISTINCT note_id) AS c FROM note_tags '
              'GROUP BY tag';
    final rows = await _db
        .customSelect(
          '$source ORDER BY c DESC, tag ASC'
          '${limit == null ? '' : ' LIMIT ?'}',
          variables: [if (limit != null) Variable.withInt(limit)],
        )
        .get();
    return [
      for (final row in rows)
        TagCount(name: row.read<String>('tag'), count: row.read<int>('c')),
    ];
  }

  @override
  Future<List<String>> pathsUnderTag(String tag) async {
    // `tag` itself, and the range `tag/` .. `tag0` (`0` follows `/`), which
    // the primary key's leading column serves: no LIKE, no escaping.
    final rows = await _db
        .customSelect(
          'SELECT DISTINCT notes.path FROM note_tags '
          'JOIN notes ON notes.id = note_tags.note_id '
          'WHERE note_tags.tag = ?1 '
          'OR (note_tags.tag >= ?2 AND note_tags.tag < ?3) '
          'ORDER BY notes.path',
          variables: [
            Variable.withString(tag),
            Variable.withString('$tag/'),
            Variable.withString('${tag}0'),
          ],
        )
        .get();
    return [for (final row in rows) row.read<String>('path')];
  }

  @override
  Future<List<Note>> notesWithTag(String tag, {int limit = tagNotesLimit}) {
    return (_db.select(_db.notes)
          ..where(
            (n) => n.id.isInQuery(
              _db.selectOnly(_db.noteTags)
                ..addColumns([_db.noteTags.noteId])
                ..where(_db.noteTags.tag.equals(tag)),
            ),
          )
          ..orderBy([(n) => OrderingTerm.asc(n.path)])
          ..limit(limit))
        .get();
  }
}
