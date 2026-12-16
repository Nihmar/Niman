/// An author of a book, and the key authors are ordered by (#1522).
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/name_sort_key.dart';

/// An author as the book names them.
@immutable
final class BookAuthor {
  /// The author [name], filed as [fileAs] where the book says how.
  const new(this.name, {this.fileAs});

  /// The name as it is read: `Italo Svevo`.
  final String name;

  /// The name as it is filed, when the book says: `Svevo, Italo`.
  final String? fileAs;

  /// What authors are ordered and looked up by: the name as it is filed. A
  /// book that does not say is taken to write the surname last, unless the
  /// name already has its comma.
  String get sortKey {
    final filed = fileAs?.trim() ?? '';
    final written = (filed.isEmpty ? name : filed).trim();
    final words = written.split(_space);
    final turned = filed.isNotEmpty || written.contains(',') || words.length < 2
        ? written
        : '${words.last} ${words.take(words.length - 1).join(' ')}';
    return nameSortKey(turned.replaceAll(',', ' ').split(_space).join(' '));
  }

  static final RegExp _space = RegExp(r'\s+');

  @override
  bool operator ==(Object other) =>
      other is BookAuthor && other.name == name && other.fileAs == fileAs;

  @override
  int get hashCode => Object.hash(name, fileAs);

  @override
  String toString() => fileAs == null ? name : '$name ($fileAs)';
}
