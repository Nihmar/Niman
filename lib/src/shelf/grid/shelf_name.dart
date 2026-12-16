/// An author or a series the Shelf's books are filtered by (#1523).
library;

import 'package:meta/meta.dart';

/// A name with the key the index finds its books by. Two spellings of one key
/// (`Italo Svevo`, `Svevo, Italo`) are the same name.
@immutable
final class ShelfName {
  /// The [name] kept under [key]; [books] is how many books have it, when it
  /// comes from a list of them.
  const new(this.name, this.key, {this.books = 0});

  /// The name as a book writes it.
  final String name;

  /// The key in the index.
  final String key;

  /// How many books have it.
  final int books;

  @override
  bool operator ==(Object other) => other is ShelfName && other.key == key;

  @override
  int get hashCode => key.hashCode;

  @override
  String toString() => 'ShelfName($name, $books)';
}
