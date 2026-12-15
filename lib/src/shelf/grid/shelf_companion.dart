/// A companion note as the Shelf reads it from the index (#1523).
library;

import 'package:meta/meta.dart';

/// A note that says something of a book (`CompanionNotes`), with what tells
/// whether its text changed.
@immutable
final class ShelfCompanion {
  /// The note at library-relative [path], [size] bytes long and written at
  /// [modified], the companion of the [book] of that id.
  const new({
    required this.path,
    required this.size,
    required this.modified,
    required this.book,
  });

  /// The note's library-relative path.
  final String path;

  /// Its size in the index.
  final int size;

  /// Its time in the index.
  final DateTime modified;

  /// The id of the book it speaks of.
  final int book;
}
