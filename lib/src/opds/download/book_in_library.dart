/// A catalog entry whose book is in the library (#1521).
library;

import 'package:meta/meta.dart';
import 'package:niman/src/opds/download/book_origin.dart';

/// A book of the library and the catalog entry it was taken from.
@immutable
final class BookInLibrary {
  /// The file at [path] (library-relative, slash-separated), taken from
  /// [origin].
  const new({required this.path, required this.origin});

  /// Where the file is.
  final String path;

  /// What it was taken from.
  final BookOrigin origin;

  @override
  bool operator ==(Object other) =>
      other is BookInLibrary && other.path == path && other.origin == origin;

  @override
  int get hashCode => Object.hash(path, origin);

  @override
  String toString() => 'BookInLibrary($path)';
}
