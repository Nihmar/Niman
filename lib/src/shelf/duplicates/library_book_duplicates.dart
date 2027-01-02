/// The search for the duplicate books of one library.
library;

import 'dart:isolate';

import 'package:niman/src/attachments/attachment_queries.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/attachments/duplicates/file_reads.dart';
import 'package:niman/src/attachments/duplicates/held_reads.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/files.dart' show relPath;
import 'package:niman/src/db/attachments_table.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/shelf/duplicates/book_duplicates.dart';
import 'package:niman/src/shelf/duplicates/book_likeness.dart';
import 'package:niman/src/shelf/duplicates/dismissed_books.dart';
import 'package:niman/src/shelf/grid/library_shelf_grid.dart';
import 'package:niman/src/shelf/shelf_book_queries.dart';
import 'package:niman/src/shelf/shelf_book_queue.dart';
import 'package:path/path.dart' as p;

/// Finds the books a library has twice, off its index: nothing is asked
/// before somebody looks at them.
///
/// Of the files only those the index has one fingerprint and one size for are
/// read, whole and once as long as they do not change, to know that they are
/// identical. The rest is what the books say of themselves.
final class LibraryBookDuplicates implements BookDuplicatesSource {
  /// The duplicates of the library at [root] through its index [_db], once it
  /// has the books' tables. [_grid] says what was made of each book, and
  /// [_beside] runs a write for the index to wait for it.
  new({
    required this.root,
    required this._db,
    required this._grid,
    required this._beside,
    FileHolds? holds,
  }) : _queries = ShelfBookQueries(_db),
       _files = AttachmentQueries(_db),
       _holds = holds ?? FileHolds.instance,
       _dismissed = DismissedBooks(root);

  /// The library's absolute path.
  final String root;

  final IndexDatabase _db;
  final LibraryShelfGrid _grid;
  final ShelfBookWrites _beside;
  final ShelfBookQueries _queries;
  final AttachmentQueries _files;
  final FileHolds _holds;
  final DismissedBooks _dismissed;

  /// What was read of each file, by absolute path.
  Map<String, KnownFile> _known = {};

  @override
  Future<BookDuplicatesFound?> find({required DuplicateStop stop}) async {
    await _beside(() => ensureAttachments(_db));
    final rows = await _queries.traits();
    final contents = await _identical(rows, stop);
    if (contents == null) return null;
    final byPath = {for (final row in rows) row.path: row.id};
    final byFingerprint = <String, List<int>>{};
    for (final row in rows) {
      if (row.fingerprint case final fingerprint?) {
        (byFingerprint[fingerprint] ??= []).add(row.id);
      }
    }
    final aside = [
      for (final group in await _dismissed.all())
        if (group.idsIn(byPath, byFingerprint) case final ids
            when ids.length > 1)
          (key: group.key, ids: ids),
    ];
    final alike = await _alike(
      [
        for (final row in rows)
          (
            id: row.id,
            kind: row.kind,
            path: row.path,
            title: row.title,
            authors: row.authors,
            seriesIndex: row.seriesIndex,
            language: row.language,
            identifier: row.identifier,
            content: contents[row.path],
          ),
      ],
      [for (final group in aside) group.ids],
    );
    if (stop.isAsked) return null;

    final shown = await _grid.detailed([
      for (final group in alike) ...group.ids,
      for (final group in aside) ...group.ids,
    ]);
    final files = await _files.byPaths([
      for (final book in shown.values) book.item.book.path,
    ]);
    if (stop.isAsked) return null;
    final groups = <BookDuplicates>[];
    for (final (:ids, :likeness) in alike) {
      final books = [
        for (final id in ids)
          if (shown[id] case (
            :final item,
            :final noted,
            :final reviewed,
            :final annotated,
          ))
            if (files[item.book.path] case final file?)
              BookDuplicate(
                item: item,
                file: file,
                noted: noted,
                reviewed: reviewed,
                annotated: annotated,
                content: contents[item.book.path],
              ),
      ];
      // A book may have gone since the index was first asked.
      if (books.length > 1) groups.add(BookDuplicates(books, likeness));
    }
    final names = {
      for (final group in groups) group: bookWords(group.name).join(' '),
    };
    groups.sort((a, b) {
      final sure = a.likeness.index.compareTo(b.likeness.index);
      return sure != 0 ? sure : names[a]!.compareTo(names[b]!);
    });
    return (
      groups: groups,
      aside: [
        for (final (:key, :ids) in aside)
          if ([for (final id in ids) ?shown[id]?.item.book] case final books
              when books.length > 1)
            (key: key, books: books),
      ],
      waiting: rows.where((row) => row.waiting).length,
    );
  }

  @override
  Future<String?> setAside(BookDuplicates group) => _dismissed.add([
    for (final BookDuplicate(:path, :book) in group.books)
      (path: path, fingerprint: book.fingerprint),
  ]);

  @override
  Future<void> takeBack(String key) => _dismissed.remove(key);

  /// What tells the content of each file with an identical one apart, by
  /// path; null when stopped.
  Future<Map<String, String>?> _identical(
    List<BookRow> rows,
    DuplicateStop stop,
  ) async {
    final alike = <(String, int), List<String>>{};
    for (final row in rows) {
      if (row.fingerprint case final fingerprint?) {
        (alike[(fingerprint, row.size)] ??= []).add(p.join(root, row.path));
      }
    }
    final sets = [
      for (final MapEntry(key: (_, size), value: paths) in alike.entries)
        if (paths.length > 1) (size: size, paths: paths),
    ];
    if (sets.isEmpty) return stop.isAsked ? null : const {};
    final paths = [for (final set in sets) ...set.paths];
    final read = await readHeld<SameSizeRead>(
      paths,
      holds: _holds,
      stop: stop,
      read: (attempt) async {
        final result = await readSameSize(sets, known: _known, stop: attempt);
        // Kept from a read that was stopped too: the next begins from there.
        _known = {for (final path in paths) path: ?result.known[path]};
        return result.stopped ? null : result;
      },
    );
    if (read == null) return null;
    return {
      for (final same in read.same)
        for (final path in same) relPath(path, root): same.first,
    };
  }

  // Static, so that the isolate is given the values alone.
  static Future<List<AlikeBooks>> _alike(
    List<BookTraits> books,
    List<Set<int>> apart,
  ) => Isolate.run(() => findAlike(books, apart: apart));
}
