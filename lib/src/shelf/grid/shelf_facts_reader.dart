/// Gathers what is said of the library's books outside their files (#1523).
library;

import 'dart:async';

import 'package:drift/drift.dart';
import 'package:niman/src/annotations/companion_notes.dart';
import 'package:niman/src/annotations/file_verdict.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/shelf/grid/shelf_companion.dart';
import 'package:niman/src/shelf/grid/shelf_facts.dart';
import 'package:niman/src/shelf/shelf_book_queries.dart';

/// The facts of one library's books, read when asked for and kept until what
/// they come from changes.
///
/// Three things are read: the companion notes from the index, the reading
/// positions and the books' origins from their two small files. Each is the
/// size of what the user did, not of the library.
final class ShelfFactsReader {
  /// The facts of the library at [root] (absolute) over its index [_db].
  new({required this.root, required this._db})
    : _queries = ShelfBookQueries(_db);

  /// The library's absolute path.
  final String root;

  final IndexDatabase _db;
  final ShelfBookQueries _queries;

  Future<({ShelfFacts facts, List<ShelfCompanion> companions})>? _all;

  /// Something the facts come from changed: the next ask reads again.
  void forget() => _all = null;

  /// The facts, with the companion notes they were read from, in path order.
  Future<({ShelfFacts facts, List<ShelfCompanion> companions})> read() {
    final held = _all;
    if (held != null) return held;
    final reading = _all = _readAll();
    // A read that failed is not an answer to keep.
    unawaited(
      reading.then<void>(
        (_) {},
        onError: (Object _) {
          if (identical(_all, reading)) _all = null;
        },
      ),
    );
    return reading;
  }

  Future<({ShelfFacts facts, List<ShelfCompanion> companions})>
  _readAll() async {
    final (entries, origins, notes) = await (
      ReadingPositions(root).entries(),
      BookOrigins(root).all(),
      _companions(),
    ).wait;
    final keys = await _queries.keysOf([
      for (final entry in entries) entry.path,
      ...origins.keys,
      for (final note in notes) note.file,
    ]);
    final companions = <ShelfCompanion>[];
    final finished = <int>{};
    final ratings = <int, int>{};
    final titles = <int, String>{};
    final spoken = <int>{};
    for (final note in notes) {
      final book = keys[note.file];
      if (book == null) continue;
      companions.add(
        ShelfCompanion(
          path: note.note.path,
          size: note.note.size,
          modified: note.note.modified,
          book: book.id,
        ),
      );
      // The first companion is the one the verdict is written to.
      if (!spoken.add(book.id)) continue;
      if (note.verdict.isRead) finished.add(book.id);
      if (note.verdict.rating case final stars?) {
        ratings[book.id] = stars;
        titles[book.id] = book.titleKey;
      }
    }
    final places = <int, double?>{
      for (final entry in entries)
        if (keys[entry.path] case final book?) book.id: entry.progress,
    };
    return (
      facts: ShelfFacts(
        places: places,
        chapters: {
          for (final entry in entries)
            if ((keys[entry.path], entry.chapter) case (
              final book?,
              final chapter?,
            ))
              book.id: chapter,
        },
        opened: places.keys.toList(),
        finished: finished,
        ratings: ratings,
        rated: ratings.keys.toList()
          ..sort((a, b) {
            final stars = ratings[b]!.compareTo(ratings[a]!);
            if (stars != 0) return stars;
            final title = titles[a]!.compareTo(titles[b]!);
            return title != 0 ? title : a.compareTo(b);
          }),
        catalogs: {
          for (final MapEntry(:key, :value) in origins.entries)
            if (keys[key] case final book?) book.id: value.catalogId,
        },
      ),
      companions: companions,
    );
  }

  /// Every companion note, in path order, with the path of the file it names
  /// and what its frontmatter says of it.
  Future<List<({Note note, String file, FileVerdict verdict})>>
  _companions() async {
    final fields = _db.frontmatterFields;
    final notes = _db.notes;
    final declared = _db.selectOnly(fields)
      ..addColumns([fields.noteId])
      ..where(fields.key.equals(CompanionNotes.key));
    final rows =
        await (_db.select(notes).join([
                innerJoin(fields, fields.noteId.equalsExp(notes.id)),
              ])
              ..where(
                notes.id.isInQuery(declared) &
                    fields.key.isIn(const [
                      CompanionNotes.key,
                      FileVerdict.ratingKey,
                      FileVerdict.finishedKey,
                    ]),
              )
              ..orderBy([OrderingTerm.asc(notes.path)]))
            .get();
    final byNote = <int, (Note, Map<String, List<String>>)>{};
    for (final row in rows) {
      final note = row.readTable(notes);
      final field = row.readTable(fields);
      final (_, values) = byNote.putIfAbsent(note.id, () => (note, {}));
      values.putIfAbsent(field.key, () => []).add(field.value);
    }
    final queries = {
      for (final (note, values) in byNote.values)
        for (final value in values[CompanionNotes.key] ?? const <String>[])
          CompanionNotes.queryOf(value, from: note.path),
    };
    final resolved = await LinkResolver(_db).resolveQueries(queries);
    final out = <({Note note, String file, FileVerdict verdict})>[];
    for (final (note, values) in byNote.values) {
      final verdict = FileVerdict.ofFields(values);
      for (final value in values[CompanionNotes.key] ?? const <String>[]) {
        final target = resolved[CompanionNotes.queryOf(value, from: note.path)];
        if (target is! ResolvedNote) continue;
        out.add((note: note, file: target.note.path, verdict: verdict));
      }
    }
    return out;
  }
}
