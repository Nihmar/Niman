/// Reading which books of `books.json` are in the library, for an isolate of
/// its own (#1521).
library;

import 'dart:io';

import 'package:niman/src/core/library_state_file.dart';
import 'package:niman/src/opds/download/book_in_library.dart';
import 'package:niman/src/opds/download/book_origin.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:path/path.dart' as p;

/// What `books.json` names: the books whose files are there, and every path
/// in it, there or not.
typedef BooksRead = ({List<BookInLibrary> books, Set<String> candidates});

/// The books named in the `books.json` of the library at [root] whose files
/// are there, the latest taking of each entry, and every path the file names.
BooksRead readBooks(String root) {
  final (:entries, problem: _) = LibraryStateFile.readBlocking(
    root,
    BookOrigins.filePath,
  );
  final candidates = <String>{};
  final newest = <(String, String), BookInLibrary>{};
  for (final MapEntry(:key, :value) in entries.entries) {
    final origin = BookOrigin.fromJson(value);
    if (origin == null) continue;
    candidates.add(key);
    if (!File(p.joinAll([root, ...key.split('/')])).existsSync()) continue;
    final id = (origin.catalogId, origin.entryId);
    final held = newest[id];
    if (held == null || origin.at.isAfter(held.origin.at)) {
      newest[id] = BookInLibrary(path: key, origin: origin);
    }
  }
  return (books: newest.values.toList(), candidates: candidates);
}
