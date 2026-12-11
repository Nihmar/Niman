/// Tag-list and tag→note queries (design.md: search/tag_repo.dart).
///
/// Tags are answered from `tags`/`note_tags` — never from FTS — for the
/// tag list (counts) and for `#tag` searches. Path order for tag results,
/// so the same note folder grouping applies everywhere.
library;

import 'package:drift/drift.dart'
    show BooleanExpressionOperators, OrderingTerm, Variable, leftOuterJoin;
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
}

/// The notes of a tag with what one frontmatter field holds in each: what a
/// kanban board over a tag query asks for (#1489).
abstract interface class TagFieldSource {
  /// The first [limit] notes carrying [tag] (normalized, no `#`), in path
  /// order, each with the first value of the frontmatter [field] (any
  /// case) or null when the note has none.
  Future<List<({Note note, String? value})>> notesWithTagField(
    String tag,
    String field, {
    int limit,
  });
}

/// The tag side of the search data (T-M3-04/T-M3-06).
final class TagRepo implements TagSource, TagFieldSource {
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

  /// The tag's notes joined to the field's rows: one statement, the tag's
  /// notes read through `note_tags` and the field by the `(key, value,
  /// note_id)` index. A list-valued field gives a row a value; the first
  /// (in value order) is the one kept.
  @override
  Future<List<({Note note, String? value})>> notesWithTagField(
    String tag,
    String field, {
    int limit = tagNotesLimit,
  }) async {
    final notes = _db.notes;
    final fields = _db.frontmatterFields;
    final query =
        _db.select(notes).join([
            leftOuterJoin(
              fields,
              fields.noteId.equalsExp(notes.id) &
                  fields.key.equals(field.trim().toLowerCase()),
            ),
          ])
          ..where(
            notes.id.isInQuery(
              _db.selectOnly(_db.noteTags)
                ..addColumns([_db.noteTags.noteId])
                ..where(_db.noteTags.tag.equals(tag)),
            ),
          )
          ..orderBy([
            OrderingTerm.asc(notes.path),
            OrderingTerm.asc(fields.value),
          ])
          ..limit(limit);
    final seen = <int>{};
    return [
      for (final row in await query.get())
        if (seen.add(row.readTable(notes).id))
          (
            note: row.readTable(notes),
            value: row.readTableOrNull(fields)?.value,
          ),
    ];
  }
}
