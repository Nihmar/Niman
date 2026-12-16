/// One `dc:creator` of a package document, with how the book files it (#1522).
library;

import 'package:meta/meta.dart';

/// A creator of a book as the package names them.
@immutable
final class EpubCreator {
  /// A creator named [name], filed as [fileAs] and with [role] where the
  /// book says.
  const new(this.name, {this.fileAs, this.role});

  /// The name as it is written: `Italo Svevo`.
  final String name;

  /// How the book files the name: `opf:file-as` in EPUB 2, a `file-as`
  /// refinement in EPUB 3: `Svevo, Italo`.
  final String? fileAs;

  /// The MARC relator code of the part they had (`aut`, `ill`, `trl`),
  /// from `opf:role` or a `role` refinement; null when the book says none.
  final String? role;

  @override
  bool operator ==(Object other) =>
      other is EpubCreator &&
      other.name == name &&
      other.fileAs == fileAs &&
      other.role == role;

  @override
  int get hashCode => Object.hash(name, fileAs, role);

  @override
  String toString() => 'EpubCreator($name, fileAs: $fileAs, role: $role)';
}
