/// Tag-list and tag→note queries (design.md: search/tag_repo.dart).
///
/// Tags are answered from `tags`/`note_tags` — never from FTS — for the
/// tag list (counts) and for `#tag` searches. Path order for tag results,
/// so the same note folder grouping applies everywhere.
library;

import 'package:drift/drift.dart'
    show BooleanExpressionOperators, CustomExpression, OrderingTerm, Variable;
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/tag_counts.dart';
import 'package:niman/src/search/note_scan.dart' show textFilesSql;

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

/// The notes of a tag with what one frontmatter field holds in each: what a
/// kanban board over a tag query asks for (#1489). Notes alone: a whiteboard
/// has tags (#1614) but no property for a column to be written in.
abstract interface class TagFieldSource {
  /// The first [limit] notes carrying [tag] (normalized, no `#`), in path
  /// order, each with the first value of the frontmatter [field] (any
  /// case) or null when the note has none; and how many notes carry the tag
  /// in all, which is more than the list when it was cut.
  Future<({List<({Note note, String? value})> notes, int total})>
  notesWithTagField(String tag, String field, {int limit});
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

  /// The tag's notes, cut at [limit] *notes* (a list-valued field has several
  /// rows, which must not eat the limit), then the field's rows of those
  /// notes alone, by the `(key, value, note_id)` index: the first value (in
  /// value order) is the one kept. The tag's notes are counted only when the
  /// list was cut.
  @override
  Future<({List<({Note note, String? value})> notes, int total})>
  notesWithTagField(
    String tag,
    String field, {
    int limit = tagNotesLimit,
  }) async {
    final found =
        await (_db.select(_db.notes)
              ..where(
                (n) =>
                    n.id.isInQuery(
                      _db.selectOnly(_db.noteTags)
                        ..addColumns([_db.noteTags.noteId])
                        ..where(_db.noteTags.tag.equals(tag)),
                    ) &
                    CustomExpression<bool>(textFilesSql()),
              )
              ..orderBy([(n) => OrderingTerm.asc(n.path)])
              ..limit(limit + 1))
            .get();
    final cut = found.length > limit;
    final notes = cut ? found.sublist(0, limit) : found;
    var total = notes.length;
    if (cut) {
      final row = await _db
          .customSelect(
            'SELECT count(DISTINCT note_id) AS c FROM note_tags '
            'JOIN notes ON notes.id = note_tags.note_id '
            'WHERE tag = ? AND ${textFilesSql()}',
            variables: [Variable.withString(tag)],
            readsFrom: {_db.noteTags, _db.notes},
          )
          .getSingle();
      total = row.read<int>('c');
    }
    final values = <int, String>{};
    if (notes.isNotEmpty) {
      final fields = _db.frontmatterFields;
      final rows =
          await (_db.select(fields)
                ..where(
                  (f) =>
                      f.key.equals(field.trim().toLowerCase()) &
                      f.noteId.isIn([for (final n in notes) n.id]),
                )
                ..orderBy([(f) => OrderingTerm.asc(f.value)]))
              .get();
      for (final row in rows) {
        values.putIfAbsent(row.noteId, () => row.value);
      }
    }
    return (
      notes: [for (final n in notes) (note: n, value: values[n.id])],
      total: total,
    );
  }
}
