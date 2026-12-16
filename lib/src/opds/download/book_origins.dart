/// Where each downloaded book of a library came from (#1521), in
/// `<library>/.niman/books.json`: one entry per file, by its library-relative
/// path, holding the catalog, the OPDS entry and the address it was taken
/// from, and when.
///
/// It is the library's and it syncs, merged entry by entry (`mergeBooksJson`):
/// two devices that download two books never conflict. It is what makes a
/// catalog's row read "In the library" and a book's tile say which catalog it
/// came from. The file itself is a file of the library like any other.
///
/// An entry follows its file when the file or a folder above it is moved or
/// renamed, and goes when the library sees the file leave
/// (`LibraryStateFile.removed`: only an observed deletion drops an entry,
/// since one the sync brought may be for a file that has not arrived yet).
/// Nothing is cached here: a read opens the file afresh. `BookOriginIndex`
/// is the reader for a page of rows.
library;

import 'dart:async';

import 'package:niman/src/core/library_state_file.dart';
import 'package:niman/src/opds/download/book_origin.dart';

/// The origins of the library at [root].
final class BookOrigins {
  /// The origins of the library whose absolute path is [root].
  const new(this.root);

  /// The library's absolute path.
  final String root;

  /// The file, library-relative: one of the sync's library state files.
  static const String filePath = '.niman/books.json';

  static final StreamController<String> _changed =
      StreamController<String>.broadcast();

  /// The root of a library whose origins this app just changed: a download
  /// recorded, a file moved or gone. A copy the sync brings is not told here;
  /// `BookOriginIndex` notices that by the file itself.
  static Stream<String> get changes => _changed.stream;

  LibraryStateFile get _state => LibraryStateFile(root, filePath);

  /// Records that the file at [path], library-relative, came from [origin].
  /// A file taken again from another entry (the same book found in two
  /// catalogs) keeps the later origin.
  Future<void> record(String path, BookOrigin origin) async {
    final wrote = await _state.update((entries) {
      final before = entries[path];
      entries[path] = {
        if (before is Map) ...before.cast<String, Object?>(),
        ...origin.toJson(),
      };
      return true;
    });
    if (wrote) _changed.add(root);
  }

  /// Where the file at [path], library-relative, came from; null when it was
  /// not taken from a catalog, or the entry does not read.
  Future<BookOrigin?> originOf(String path) async =>
      BookOrigin.fromJson((await _state.read([path]))[path]);

  /// Where each of [paths] came from; the ones that were not taken from a
  /// catalog are left out. One read, whatever the number: a grid of tiles
  /// asks once.
  Future<Map<String, BookOrigin>> originsOf(Iterable<String> paths) async {
    final read = await _state.read(paths);
    return {
      for (final MapEntry(:key, :value) in read.entries)
        key: ?BookOrigin.fromJson(value),
    };
  }

  /// Where every file that came from a catalog came from, by path: the files
  /// named, there or not.
  Future<Map<String, BookOrigin>> all() async => {
    for (final MapEntry(:key, :value) in (await _state.readAll()).entries)
      key: ?BookOrigin.fromJson(value),
  };

  /// Carries the entries of [from] to [to], both library-relative: a file
  /// renamed or moved, or a folder and every file under it.
  Future<void> moved(String from, String to) async {
    if (await _state.moved(from, to)) _changed.add(root);
  }

  /// Drops the entries of [paths], library-relative, and of the books under
  /// them: the files the library saw leave. See [LibraryStateFile.removed]
  /// for why only an observed deletion drops an entry.
  Future<void> removed(Iterable<String> paths) async {
    if (await _state.removed(paths)) _changed.add(root);
  }
}
