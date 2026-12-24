/// Files of the library with the same content (#1582).
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/attachments/attachment.dart';

/// Two or more identical files.
@immutable
final class DuplicateGroup {
  /// The group of [files], put in the order they are proposed in: the most
  /// used first, then the oldest, then the one with the shortest path.
  new(Iterable<Attachment> files)
    : files = List.unmodifiable(files.toList()..sort(_byWorth));

  /// The identical files, the one to keep unless another is picked first.
  final List<Attachment> files;

  /// The length of each, in bytes.
  int get size => files.first.size;

  /// What keeping one frees.
  int get gain => size * (files.length - 1);

  static int _byWorth(Attachment a, Attachment b) {
    final byUses = b.uses.compareTo(a.uses);
    if (byUses != 0) return byUses;
    final byAge = a.modified.compareTo(b.modified);
    if (byAge != 0) return byAge;
    final byLength = a.path.length.compareTo(b.path.length);
    return byLength != 0 ? byLength : a.path.compareTo(b.path);
  }

  @override
  bool operator ==(Object other) =>
      other is DuplicateGroup && listEquals(other.files, files);

  @override
  int get hashCode => Object.hashAll(files);
}
