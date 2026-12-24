/// The notes that name a note without linking it, over the index (#1461).
library;

import 'dart:math' as math;

import 'package:drift/drift.dart' show Variable;
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/notes_fts.dart';
import 'package:niman/src/links/note_names.dart';
import 'package:niman/src/links/unlinked_mentions.dart';
import 'package:niman/src/search/note_scan.dart' show textFilesSql;
import 'package:niman/src/search/replace.dart' show ftsPhraseOf;
import 'package:path/path.dart' as p;

/// A note that writes another's name without a link, and the line it does
/// it on.
final class UnlinkedMention {
  /// Creates a mention in the note at [path], said on the line [context].
  const new({required this.path, required this.context});

  /// The library-relative path of the note that names it.
  final String path;

  /// The line the first mention is on, cleaned and cut to a row's width.
  final String context;
}

/// What names a note without linking it: the names looked for, the notes
/// found.
final class UnlinkedMentions {
  /// Creates the answer.
  const new({required this.names, required this.items, this.truncated = false});

  /// Nothing names the note.
  static const UnlinkedMentions none = UnlinkedMentions(
    names: <String>[],
    items: <UnlinkedMention>[],
  );

  /// The names the note answers to: its file name, its title and its aliases
  /// that are long enough to count ([unlinkedNameLength]).
  final List<String> names;

  /// The notes that write one of the names, by path.
  final List<UnlinkedMention> items;

  /// Whether more notes may write it than were looked at.
  final bool truncated;
}

/// Finds the notes that name a note without linking it.
abstract interface class UnlinkedMentionSource {
  /// The notes that write the name of the note at library-relative [path],
  /// its title or an alias of it, in running text and in no link.
  Future<UnlinkedMentions> unlinkedMentionsOf(String path);

  /// The wiki target that names the note at [path] alone, what a link to it
  /// is written with; null when the note is not indexed.
  Future<String?> linkTargetOf(String path);
}

/// [UnlinkedMentionSource] over the full-text index and the notes' files.
final class UnlinkedMentionReader implements UnlinkedMentionSource {
  /// Reads the index [_db]; [_read] reads a few notes off the UI isolate, in
  /// one isolate, and answers for each the line of its first mention of the
  /// names, or null when it writes none (or cannot be read); null reads none.
  new(this._db, {this._read});

  final IndexDatabase _db;
  final Future<List<String?>> Function(List<String> paths, List<String> names)?
  _read;

  /// How many notes the list shows.
  static const int shown = 30;

  /// How many candidates the index offers to read, at most: the full-text
  /// index finds the words, and a note is read to see whether they stand in
  /// running text and in no link.
  static const int candidates = 200;

  /// How many notes one isolate reads: a spawn is paid for a few notes, not
  /// for each.
  static const int batch = 8;

  /// How many of those isolates run at once.
  static const int parallel = 4;

  @override
  Future<UnlinkedMentions> unlinkedMentionsOf(String path) async {
    final target = await NoteDao(_db).find(path);
    if (_read == null || target == null) return UnlinkedMentions.none;
    final names = countedNames(await _namesOf(target));
    final phrases = [for (final n in names) ?ftsPhraseOf(n)];
    if (phrases.isEmpty) return UnlinkedMentions.none;
    final rows = await _db
        .customSelect(
          // Not the whiteboards, whose words are in the index too (#1614): the
          // link offered is written into a note's text.
          'SELECT notes.path AS path FROM notes_fts '
          'JOIN notes ON notes.id = notes_fts.rowid '
          'WHERE notes_fts MATCH ?1 AND notes.id <> ?2 '
          'AND ${textFilesSql()} '
          'ORDER BY $notesBm25 LIMIT ?3',
          variables: [
            Variable.withString(phrases.join(' OR ')),
            Variable.withInt(target.id),
            Variable.withInt(candidates + 1),
          ],
          readsFrom: {_db.notes},
        )
        .get();
    final paths = [for (final row in rows) row.read<String>('path')];
    final found = <UnlinkedMention>[];
    final looking = paths.take(candidates).toList();
    var looked = 0;
    // Waves of a few isolates, each a few notes, in the order the index
    // ranked them: the list is the best matches first, whichever read ends
    // first.
    while (looked < looking.length && found.length < shown) {
      final batches = <List<String>>[];
      for (var at = looked; at < looking.length; at += batch) {
        if (batches.length == parallel) break;
        batches.add(looking.sublist(at, math.min(at + batch, looking.length)));
      }
      final read = _read;
      final answers = await Future.wait([
        for (final one in batches) read(one, names),
      ]);
      for (var i = 0; i < batches.length && found.length < shown; i++) {
        for (var j = 0; j < batches[i].length && found.length < shown; j++) {
          looked++;
          final context = answers[i][j];
          if (context != null) {
            found.add(UnlinkedMention(path: batches[i][j], context: context));
          }
        }
      }
    }
    return UnlinkedMentions(
      names: names,
      items: found,
      truncated: looked < paths.length,
    );
  }

  /// The names the note answers to: its file name, its title, its aliases.
  Future<List<String>> _namesOf(Note note) async {
    final aliases = await _db
        .customSelect(
          "SELECT stem FROM note_stems WHERE note_id = ?1 AND source = 'alias'",
          variables: [Variable.withInt(note.id)],
          readsFrom: {_db.noteStems},
        )
        .get();
    return [
      p.posix.basenameWithoutExtension(note.path),
      ?note.title,
      for (final row in aliases) row.read<String>('stem'),
    ];
  }

  @override
  Future<String?> linkTargetOf(String path) async {
    if (await NoteDao(_db).find(path) == null) return null;
    return await NoteNames(_db).targetOf(path);
  }
}
