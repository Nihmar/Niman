/// A file's bookmarks as the reader's panel lists them (#1573).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show BuildContext;

/// One bookmark: its [name], the first [words] of what it is on, and where
/// that is, as the row's last line says it.
@immutable
final class ReaderBookmark {
  /// A bookmark.
  const new({required this.name, required this.words, required this.at});

  /// Its name.
  final String name;

  /// What it is on, as it begins; empty where there is no text.
  final String words;

  /// Where it is: the chapter, and how far into the file.
  final String at;

  @override
  bool operator ==(Object other) =>
      other is ReaderBookmark &&
      other.name == name &&
      other.words == words &&
      other.at == at;

  @override
  int get hashCode => Object.hash(name, words, at);
}

/// The bookmarks of the file one pane reads: told of when they change.
abstract interface class ReaderBookmarks implements Listenable {
  /// The bookmarks, in the file's order.
  List<ReaderBookmark> get rows;

  /// The first one on screen, by its index; -1 with none.
  ValueListenable<int> get current;

  /// Goes to the bookmark at [index].
  void open(int index);

  /// Asks for a new name of the bookmark at [index].
  Future<void> rename(BuildContext context, int index);

  /// Copies the link to the place of the bookmark at [index].
  Future<void> copyLink(BuildContext context, int index);

  /// Takes the bookmark at [index] away, and offers it back.
  Future<void> remove(BuildContext context, int index);
}
