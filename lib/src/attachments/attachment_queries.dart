/// What the attachment manager reads of the files from the index (#1580).
/// Nothing here opens a file, or walks a folder.
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_filter.dart';
import 'package:niman/src/attachments/attachment_kind.dart';
import 'package:niman/src/attachments/attachment_name_match.dart';
import 'package:niman/src/attachments/attachment_order.dart';
import 'package:niman/src/attachments/attachment_page.dart';
import 'package:niman/src/db/attachments_table.dart';

/// The queries over the attachments of one library's index.
final class AttachmentQueries {
  /// Queries [_db], which must have the table (`ensureAttachments`).
  const new(this._db);

  final DatabaseConnectionUser _db;

  static const String _joined =
      'FROM $attachmentsTable AS a CROSS JOIN notes AS n ON n.id = a.id ';

  /// At most [limit] files that pass [filter], with [text] in their name, in
  /// [order], from where the page before ended ([after], its `next`). The
  /// files [except] are left out.
  Future<AttachmentPage> page({
    required AttachmentOrder order,
    AttachmentFilter filter = AttachmentFilter.all,
    String text = '',
    Set<int> except = const {},
    AttachmentCursor? after,
    int limit = 60,
  }) async {
    final column = order.column;
    final direction = order.descending ? 'DESC' : 'ASC';
    final (matching, words) = attachmentNameMatch(text);
    final conditions = [
      ...matching,
      if (after != null)
        '(a.$column, a.id) ${order.descending ? '<' : '>'} (?, ?)',
      if (except.isNotEmpty) _notAmong,
    ];
    final values = [
      ...words,
      if (after != null) ...[Variable(after.key), Variable.withInt(after.id)],
      if (except.isNotEmpty) Variable.withString(jsonEncode(except.toList())),
      // One more than asked for says whether there is a page after.
      Variable.withInt(limit + 1),
    ];
    // By name every row is read, and the first of them kept; else each part
    // is read off its index, from where the page before ended.
    final parts = matching.isEmpty
        ? _parts(filter)
        : [if (_only(filter) case final only?) only else 'TRUE'];
    final from = matching.isEmpty
        ? _joined
        : _joined.replaceFirst(' CROSS JOIN', ' NOT INDEXED CROSS JOIN');
    String read(String part) =>
        'SELECT * FROM (SELECT a.*, n.path $from'
        'WHERE ${[part, ...conditions].join(' AND ')} '
        'ORDER BY a.$column $direction, a.id $direction LIMIT ?)';
    final rows = await _db
        .customSelect(
          'SELECT * FROM (${parts.map(read).join(' UNION ALL ')}) '
          'ORDER BY $column $direction, id $direction LIMIT ?',
          variables: [
            for (final _ in parts) ...values,
            Variable.withInt(limit + 1),
          ],
        )
        .get();
    final shown = rows.take(limit).toList();
    return AttachmentPage(
      [for (final row in shown) _attachment(row)],
      next: rows.length <= limit
          ? null
          : (
              key: shown.last.data[column]! as Object,
              id: shown.last.read<int>('id'),
            ),
    );
  }

  static const String _notAmong =
      'a.id NOT IN (SELECT value FROM json_each(?))';

  /// The conditions whose rows together are what [filter] lists, each read in
  /// every order off an index.
  static List<String> _parts(AttachmentFilter filter) => switch (filter) {
    AttachmentFilter.all => [
      for (final kind in AttachmentKind.values) 'a.kind = ${kind.stored}',
    ],
    _ => [_only(filter)!],
  };

  /// The condition of [filter]; null for every file.
  static String? _only(AttachmentFilter filter) => switch (filter) {
    AttachmentFilter.all => null,
    AttachmentFilter.unused => 'a.uses = 0 AND a.is_book = 0',
    // The groups are found by reading the files, not here.
    AttachmentFilter.duplicates => 'FALSE',
    _ => 'a.kind = ${filter.kind!.stored}',
  };

  /// How many files pass [filter] with [text] in their name, those of
  /// [except] left out, and what they take.
  Future<AttachmentTotal> total({
    AttachmentFilter filter = AttachmentFilter.all,
    String text = '',
    Set<int> except = const {},
  }) async {
    final (matching, words) = attachmentNameMatch(text);
    final conditions = [
      ?_only(filter),
      ...matching,
      if (except.isNotEmpty) _notAmong,
    ];
    final row = await _db
        .customSelect(
          'SELECT count(*) AS files, coalesce(sum(a.size), 0) AS bytes '
          // The file's own row is read only for the digits of its name.
          '${words.isNotEmpty ? _joined : 'FROM $attachmentsTable AS a '}'
          '${conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}'}',
          variables: [
            ...words,
            if (except.isNotEmpty)
              Variable.withString(jsonEncode(except.toList())),
          ],
        )
        .getSingle();
    return (files: row.read<int>('files'), bytes: row.read<int>('bytes'));
  }

  /// The files that pass [filter] with [text] in their name, in no order: what
  /// *Select all* takes.
  Future<List<({String path, int size})>> everyOne({
    AttachmentFilter filter = AttachmentFilter.all,
    String text = '',
    Set<int> except = const {},
  }) async {
    final (matching, words) = attachmentNameMatch(text);
    final conditions = [
      ?_only(filter),
      ...matching,
      if (except.isNotEmpty) _notAmong,
    ];
    final rows = await _db
        .customSelect(
          'SELECT n.path, a.size $_joined'
          '${conditions.isEmpty ? '' : 'WHERE ${conditions.join(' AND ')}'}',
          variables: [
            ...words,
            if (except.isNotEmpty)
              Variable.withString(jsonEncode(except.toList())),
          ],
        )
        .get();
    return [
      for (final row in rows)
        (path: row.read<String>('path'), size: row.read<int>('size')),
    ];
  }

  /// The files at [paths], library-relative, by path; what is no attachment of
  /// the index is left out.
  Future<Map<String, Attachment>> byPaths(Iterable<String> paths) async {
    final rows = await _db
        .customSelect(
          'SELECT a.*, n.path FROM json_each(?) AS i '
          'CROSS JOIN notes AS n ON n.path = i.value '
          'CROSS JOIN $attachmentsTable AS a ON a.id = n.id',
          variables: [Variable.withString(jsonEncode(paths.toSet().toList()))],
        )
        .get();
    return {for (final row in rows) row.read<String>('path'): _attachment(row)};
  }

  /// The notes that use the file [id], by path, at most [limit] of them.
  Future<List<String>> usersOf(int id, {int limit = 100}) async {
    final rows = await _db
        .customSelect(
          'SELECT path FROM notes WHERE id IN '
          '(SELECT from_note FROM note_links WHERE to_note = ?) '
          'ORDER BY path LIMIT ?',
          variables: [Variable.withInt(id), Variable.withInt(limit)],
        )
        .get();
    return [for (final row in rows) row.read<String>('path')];
  }

  /// The files the notes in [folder] use that are not in it, by path.
  Future<List<String>> usedFromOutside(String folder) async {
    // Between these two is all that is in the folder: '0' comes after '/'.
    final within = [Variable('$folder/'), Variable('${folder}0')];
    final rows = await _db
        .customSelect(
          'SELECT DISTINCT f.path FROM notes AS n '
          'CROSS JOIN note_links AS l ON l.from_note = n.id '
          'CROSS JOIN $attachmentsTable AS a ON a.id = l.to_note '
          'CROSS JOIN notes AS f ON f.id = a.id '
          'WHERE n.path > ? AND n.path < ? '
          'AND NOT (f.path > ? AND f.path < ?) ORDER BY f.path',
          variables: [...within, ...within],
        )
        .get();
    return [for (final row in rows) row.read<String>('path')];
  }

  static Attachment _attachment(QueryRow row) => Attachment(
    id: row.read<int>('id'),
    path: row.read<String>('path'),
    kind: AttachmentKind.fromStored(row.read<int>('kind')),
    isBook: row.read<bool>('is_book'),
    uses: row.read<int>('uses'),
    size: row.read<int>('size'),
    modified: DateTime.fromMillisecondsSinceEpoch(
      row.read<int>('modified') * 1000,
    ),
  );
}
