import 'package:meta/meta.dart';

/// An author of a book, as the form that edits its details has them.
@immutable
final class EpubAuthor {
  /// The author [name], sorted as [fileAs] when it is not empty; [place] is
  /// where the book has them among its creators, null for one it has not.
  const new(this.name, {this.fileAs = '', this.place});

  /// The name as it is read: `Italo Svevo`.
  final String name;

  /// The name as it is sorted, when the book says: `Svevo, Italo`.
  final String fileAs;

  /// Which of the book's creators they are, those who are not authors
  /// counted: how one renamed is told from one taken out and one put in.
  final int? place;

  /// Whether [other] reads the same, wherever the book has them.
  bool saysAs(EpubAuthor other) => other.name == name && other.fileAs == fileAs;

  @override
  bool operator ==(Object other) =>
      other is EpubAuthor && saysAs(other) && other.place == place;

  @override
  int get hashCode => Object.hash(name, fileAs, place);

  @override
  String toString() => 'EpubAuthor($name, fileAs: $fileAs, place: $place)';
}
