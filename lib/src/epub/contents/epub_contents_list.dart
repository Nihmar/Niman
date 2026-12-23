import 'package:niman/src/epub/contents/contents_entry.dart';
import 'package:niman/src/epub/contents/contents_lists.dart';
import 'package:niman/src/epub/contents/contents_tree.dart';

/// A book's contents list, read to be edited. Plain data: it crosses
/// isolates.
final class EpubContentsList {
  /// A list.
  const new({
    required this.entries,
    required this.spine,
    required this.digest,
    this.navigation,
    this.differs = false,
  });

  /// Its entries, in order: every one the book writes, the ones the reader
  /// does not show too.
  final List<ContentsEntry> entries;

  /// The files the book is read from, in order.
  final List<String> spine;

  /// What tells the documents the list was read from, by all they hold.
  final String digest;

  /// The navigation document's path in the zip; null when the book has none.
  /// The reader may read it as a chapter too.
  final String? navigation;

  /// Whether the book has two lists, for newer readers and for older ones,
  /// that do not say the same: saving makes them.
  final bool differs;

  /// The list with [entries] in the place of its own.
  EpubContentsList withEntries(List<ContentsEntry> entries) => EpubContentsList(
    entries: entries,
    spine: spine,
    digest: digest,
    navigation: navigation,
    differs: differs,
  );
}

/// Where the entry at [index] of [entries] opens: its own place, or the one
/// of the first entry nested in it that has one, or where it did when it had
/// some. Null when it opens nowhere.
EpubTarget? landingOf(List<ContentsEntry> entries, int index) {
  final entry = entries[index];
  EpubTarget? own(ContentsEntry entry) => switch (entry.place) {
    final place? => (file: place.file, fragment: ''),
    null => entry.target,
  };
  if (own(entry) case final target?) return target;
  final end = branchEnd(entries, index);
  for (var i = index + 1; i < end; i++) {
    if (own(entries[i]) case final target?) return target;
  }
  return entry.opens;
}
