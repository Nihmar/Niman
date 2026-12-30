/// What the library keeps about a file beside the index, dropped once the file
/// has left it.
library;

import 'dart:async';

import 'package:niman/src/epub/epub_book_looks.dart';
import 'package:niman/src/flashcards/review_store.dart';
import 'package:niman/src/opds/download/book_origins.dart';
import 'package:niman/src/reading/reading_positions.dart';

/// Drops the reading positions, review states, book origins and books' own
/// looks of the [removed] files of the library at [root]: those files are ones
/// the library saw leave (#492, #533, #1521).
void forgetRemovedFiles(String root, Set<String> removed) {
  unawaited(ReadingPositions(root).removed(removed));
  unawaited(ReviewStore(root).removed(removed));
  unawaited(BookOrigins(root).removed(removed));
  unawaited(const EpubBookLooks.device().removed(root, removed));
}
