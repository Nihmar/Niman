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

  /// Whether they may be an author: whose role is clearly another part, as
  /// one who only illustrated, translated or edited the book, is not.
  bool get isAuthor => !_notAuthorRoles.contains(role?.toLowerCase());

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

/// The MARC relator codes of a part that is clearly not an author's.
const Set<String> _notAuthorRoles = {
  'adp', // adapter
  'bkd', // book designer
  'bkp', // book producer
  'clb', // collaborator
  'cov', // cover designer
  'csl', // consultant
  'ctb', // contributor
  'dsr', // designer
  'edt', // editor
  'ill', // illustrator
  'mte', // metal-engraver
  'oth', // other
  'pbl', // publisher
  'pdr', // project director
  'pht', // photographer
  'prt', // printer
  'red', // redactor
  'rev', // reviewer
  'trl', // translator
};
