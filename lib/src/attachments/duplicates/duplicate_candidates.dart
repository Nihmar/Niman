/// The files that can have a twin, off the index alone (#1582).
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:niman/src/attachments/attachment_kind.dart';
import 'package:niman/src/db/attachments_table.dart';

/// A length more than one file has, and how many have it.
typedef SharedSize = ({int size, int files});

/// The questions about sizes the search for duplicates asks the index.
final class DuplicateCandidates {
  /// Asks [_db], which must have the table (`ensureAttachments`).
  const new(this._db);

  final DatabaseConnectionUser _db;

  /// The lengths more than one attachment has, the largest first. Empty files
  /// are all alike and free nothing.
  Future<List<SharedSize>> sizes() async {
    final rows = await _db
        .customSelect(
          'SELECT size, count(*) AS files FROM $attachmentsTable '
          'WHERE size > 0 GROUP BY size HAVING count(*) > 1 '
          'ORDER BY size DESC',
        )
        .get();
    return [
      for (final row in rows)
        (size: row.read<int>('size'), files: row.read<int>('files')),
    ];
  }

  /// The library-relative paths of the files of each of [sizes].
  Future<Map<int, List<String>>> paths(Iterable<int> sizes) async {
    final rows = await _db
        .customSelect(
          pathsQuery,
          variables: [Variable.withString(jsonEncode(sizes.toList()))],
        )
        .get();
    final out = <int, List<String>>{};
    for (final row in rows) {
      (out[row.read<int>('size')] ??= []).add(row.read<String>('path'));
    }
    return out;
  }

  /// [paths]' statement. Every kind is named so that the index by kind and
  /// size answers it, there being none by size alone.
  static final String pathsQuery =
      'SELECT a.size, n.path FROM $attachmentsTable AS a '
      'CROSS JOIN notes AS n ON n.id = a.id '
      'WHERE a.kind IN '
      '(${AttachmentKind.values.map((kind) => kind.stored).join(', ')}) '
      'AND a.size IN (SELECT value FROM json_each(?)) '
      'ORDER BY a.id';
}
