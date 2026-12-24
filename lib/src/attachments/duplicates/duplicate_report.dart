/// What a search for duplicates found (#1582).
library;

import 'package:niman/src/attachments/duplicates/duplicate_group.dart';

/// The outcome of one search.
final class DuplicateReport {
  /// The report of [groups], put in order: what frees the most first.
  new({
    required Iterable<DuplicateGroup> groups,
    this.unread = 0,
    this.partial = false,
  }) : groups = List.unmodifiable(
         groups.toList()..sort((a, b) {
           final byGain = b.gain.compareTo(a.gain);
           return byGain != 0
               ? byGain
               : a.files.first.path.compareTo(b.files.first.path);
         }),
       );

  /// The identical files found.
  final List<DuplicateGroup> groups;

  /// How many files were left out: they could not be read, or changed
  /// meanwhile.
  final int unread;

  /// Whether the search was stopped before its end. [groups] is then what had
  /// been found, each group read to its end: the largest files come first.
  final bool partial;

  /// What keeping one of each group frees.
  int get gain => groups.fold(0, (sum, group) => sum + group.gain);
}
