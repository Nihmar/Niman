import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/unused/library_texts.dart';
import 'package:niman/src/attachments/unused/unicode_forms.dart';
import 'package:niman/src/attachments/unused/written_forms.dart';
import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/search/note_scan.dart' show textFilesSql;

/// The notes whose text has the name of a file, by the words the index keeps
/// (#1581).
final class NotesNaming {
  /// Looks in the index [_db].
  const new(this._db);

  final DatabaseConnectionUser _db;

  /// The notes looked in one by one for a name with no word the index would
  /// hold: past them, it is not told.
  static const int _mostCandidates = 200;

  /// What [first] looks for, for each of [paths]: the ways to write a name
  /// are hundreds, so they are made on an isolate, for a page together.
  static Future<List<String>> matchesOf(List<String> paths) =>
      runApart(() => [for (final path in paths) _matchOf(path)]);

  /// One whose words have the name of a file, or its folder and its name
  /// without the extension: what its [match] of [matchesOf] says.
  Future<String?> first(String match) async =>
      (await _withWords(match, 1)).firstOrNull?.path;

  /// Every note [first] or [ofStems] may answer for [file]; null when they are
  /// more than [most].
  Future<List<IndexedText>?> every(Attachment file, {required int most}) async {
    final match = (await matchesOf([file.path])).single;
    final found = await _withWords(match, most + 1);
    final rows = await _db
        .customSelect(
          '$_asked SELECT n.path, n.size, n.modified FROM notes AS n '
          'WHERE n.id IN (SELECT d.note_id $_waiting '
          'UNION SELECT f.note_id $_valued) LIMIT ${most + 1}',
          variables: [
            Variable.withString(jsonEncode([_stemForms(file).toList()])),
          ],
        )
        .get();
    final all = {...found, ...rows.map(_text)};
    return all.length > most ? null : [...all];
  }

  /// Those that have the extension of [file], whose name the word index
  /// cannot hold. Null when there is none to look for, or they are too many.
  Future<List<IndexedText>?> withExtension(Attachment file) async {
    final match = extensionMatch(file.name);
    if (match == null) return null;
    final found = await _withWords(match, _mostCandidates + 1);
    return found.length > _mostCandidates ? null : found;
  }

  /// Notes that name one of [files] without its extension where a file is
  /// named — a link that found nothing, the whole value of a property — by
  /// the path of the file.
  Future<Map<String, String>> ofStems(List<Attachment> files) async {
    final rows = await _db
        .customSelect(
          '$_asked SELECT a.file, n.path $_waiting '
          'CROSS JOIN notes AS n ON n.id = d.note_id GROUP BY a.file '
          'UNION ALL SELECT a.file, n.path $_valued '
          'CROSS JOIN notes AS n ON n.id = f.note_id GROUP BY a.file',
          variables: [
            Variable.withString(
              jsonEncode({
                for (final file in files) file.path: _stemForms(file).toList(),
              }),
            ),
          ],
        )
        .get();
    return {
      for (final row in rows)
        row.read<String>('file'): row.read<String>('path'),
    };
  }

  /// The names asked for, and every key a property has: the values are
  /// indexed by it.
  static const String _asked =
      'WITH RECURSIVE asked AS MATERIALIZED '
      '(SELECT i.key AS file, v.value AS name FROM json_each(?) AS i, '
      'json_each(i.value) AS v), keys(key) AS MATERIALIZED '
      '(SELECT min(key) FROM frontmatter_fields UNION ALL '
      'SELECT (SELECT min(f.key) FROM frontmatter_fields AS f '
      'WHERE f.key > keys.key) FROM keys WHERE keys.key IS NOT NULL)';

  static const String _waiting =
      'FROM asked AS a CROSS JOIN dangling_links AS d '
      'ON d.stem = a.name AND d.found = 0';

  static const String _valued =
      'FROM asked AS a CROSS JOIN keys AS k ON k.key IS NOT NULL '
      "AND k.key NOT IN ('title', 'aliases', 'tags') "
      'CROSS JOIN frontmatter_fields AS f '
      'ON f.key = k.key AND f.value = a.name';

  Future<List<IndexedText>> _withWords(String match, int limit) async {
    if (match.isEmpty) return const [];
    final rows = await _db
        .customSelect(
          // The whiteboards are read whole, with the texts the index has no
          // words of (`texts_listed.dart`): a name can be outside a card.
          'SELECT notes.path, notes.size, notes.modified FROM notes_fts AS f '
          'CROSS JOIN notes ON notes.id = f.rowid '
          'WHERE notes_fts MATCH ? AND ${textFilesSql()} LIMIT ?',
          variables: [Variable.withString(match), Variable.withInt(limit)],
        )
        .get();
    return [...rows.map(_text)];
  }

  static IndexedText _text(QueryRow row) => (
    path: row.read<String>('path'),
    size: row.read<int>('size'),
    modified: row.read<int>('modified'),
  );

  static String _matchOf(String path) {
    final parts = path.split('/');
    return [
      ?writtenNameMatch(parts.last),
      if (parts.length > 1)
        ?writtenPathMatch(parts[parts.length - 2], _stemOf(parts.last)),
    ].join(' OR ');
  }

  static String _stemOf(String name) {
    final dot = name.lastIndexOf('.');
    return dot <= 0 ? name : name.substring(0, dot);
  }

  /// What a link or a property may have to name [file]. SQLite compares the
  /// ASCII letters alone without their case.
  static Set<String> _stemForms(Attachment file) {
    final stem = _stemOf(file.name);
    return {
      for (final name in {
        stem,
        file.name,
        if (file.folder.isNotEmpty) '${file.folder}/$stem',
        if (file.folder.isNotEmpty) '${file.folder.split('/').last}/$stem',
      })
        for (final cased in {name, name.toLowerCase(), name.toUpperCase()}) ...{
          cased,
          composed(cased),
          decomposed(cased),
        },
    };
  }
}
