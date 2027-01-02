/// The books the user said are no duplicates of each other, in
/// `<library>/.niman/book-duplicates.json`: one entry for each time it was
/// said, with the books it was said of.
///
/// It is the library's and it syncs, merged entry by entry as `books.json` is
/// (`mergeBooksJson`). A book is held by its path and by its fingerprint: one
/// renamed is known by what is in it, one written again by where it is.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';
import 'package:niman/src/core/library_state_file.dart';

/// A book as an entry names it.
typedef DismissedBook = ({String path, String? fingerprint});

/// Some books that are no duplicates.
@immutable
final class DismissedGroup {
  /// The entry [key], of [books].
  const new(this.key, this.books);

  /// The entry's key in the file.
  final String key;

  /// The books.
  final List<DismissedBook> books;

  /// The ids of these books among the library's ([byPath], [byFingerprint]):
  /// the book at the same path, or else those with the same content.
  Set<int> idsIn(
    Map<String, int> byPath,
    Map<String, List<int>> byFingerprint,
  ) => {
    for (final (:path, :fingerprint) in books)
      if (byPath[path] case final id?) id else ...?byFingerprint[fingerprint],
  };

  static DismissedGroup? _of(String key, Object? entry) {
    final books = entry is Map ? entry['books'] : null;
    if (books is! List) return null;
    return DismissedGroup(key, [
      for (final book in books)
        if (book case {'path': final String path})
          (
            path: path,
            fingerprint: switch (book['fingerprint']) {
              final String fingerprint => fingerprint,
              _ => null,
            },
          ),
    ]);
  }
}

/// The groups set aside in the library at [root].
final class DismissedBooks {
  /// The groups of the library whose absolute path is [root].
  const new(this.root);

  /// The library's absolute path.
  final String root;

  /// The file, library-relative: one of the sync's library state files.
  static const String filePath = '.niman/book-duplicates.json';

  LibraryStateFile get _state => LibraryStateFile(root, filePath);

  /// Every group, in no order.
  Future<List<DismissedGroup>> all() async => [
    for (final MapEntry(:key, :value) in (await _state.readAll()).entries)
      ?DismissedGroup._of(key, value),
  ];

  /// Sets [books] aside at [now]. The key of the entry, for [remove]; null
  /// when it could not be written.
  Future<String?> add(Iterable<DismissedBook> books, {DateTime? now}) async {
    final sorted = books.toList()..sort((a, b) => a.path.compareTo(b.path));
    final key = sha256
        .convert(utf8.encode([for (final book in sorted) book.path].join('\n')))
        .toString();
    final entry = {
      'at': (now ?? DateTime.now()).toUtc().toIso8601String(),
      'books': [
        for (final (:path, :fingerprint) in sorted)
          {'path': path, 'fingerprint': ?fingerprint},
      ],
    };
    return await _state.update(_put(key, entry)) ? key : null;
  }

  /// Takes the group of [key] back; whether it is gone.
  Future<bool> remove(String key) => _state.update(_drop(key));

  // Static, so that what the isolate is given holds plain values alone.
  static StateChange _put(String key, Object entry) => (entries) {
    entries[key] = entry;
    return true;
  };

  static StateChange _drop(String key) =>
      (entries) => entries.remove(key) != null;
}
