import 'package:flutter/foundation.dart';
import 'package:niman/src/attachments/attachment_kind.dart';

/// A file of the library that is not a note, as the index has it (#1580).
@immutable
final class Attachment {
  /// The file of the row [id] at library-relative [path].
  const new({
    required this.id,
    required this.path,
    required this.kind,
    required this.isBook,
    required this.uses,
    required this.size,
    required this.modified,
  });

  /// The id of its row.
  final int id;

  /// Its library-relative path.
  final String path;

  /// What it is.
  final AttachmentKind kind;

  /// Whether the Shelf holds it: a book is read, not used.
  final bool isBook;

  /// How many notes name it.
  final int uses;

  /// Its length in bytes.
  final int size;

  /// When it was last changed.
  final DateTime modified;

  /// Its file name.
  String get name => path.substring(path.lastIndexOf('/') + 1);

  /// The folder it is in, library-relative; empty at the root.
  String get folder {
    final end = path.lastIndexOf('/');
    return end < 0 ? '' : path.substring(0, end);
  }

  @override
  bool operator ==(Object other) =>
      other is Attachment &&
      other.id == id &&
      other.path == path &&
      other.kind == kind &&
      other.isBook == isBook &&
      other.uses == uses &&
      other.size == size &&
      other.modified == modified;

  @override
  int get hashCode => Object.hash(id, path, uses, size, modified);
}
