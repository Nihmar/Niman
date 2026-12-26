/// The books being read in incognito: reading them leaves no trace in where
/// the library says they were left.
///
/// The mode is of a document, not of the pane that shows it: a pane made
/// again — a tab brought back, a window that changed shape, a book read again
/// after an edit — finds it on, and finds here the place the reader had
/// reached. It is held in memory alone, and ends with the book: its tab
/// closed, the library left, the app gone (`ShellWorkspace`), the screen of a
/// book outside a library closed.
///
/// `ReadingTracker`, which every reader's place goes through, is what heeds
/// it: a place reached meanwhile comes here instead of to its store. The
/// annotations, the highlights and the bookmarks do not pass there, and are
/// written as ever.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_chapter.dart';

/// A document as the readers know it: its library-relative path in the
/// library at `root`, or, with no root, its key in the store it keeps its
/// place in.
typedef ReadingId = ({String? root, String key});

/// A place reached in incognito, with what would have been written of it.
typedef HeldPlace = ({
  BookLocation location,
  double? progress,
  ReadingChapter? chapter,
});

/// Which documents are read in incognito, and where each has got to.
final class IncognitoReading extends ChangeNotifier {
  /// None yet. The app has [shared].
  new();

  /// The app's one.
  static final IncognitoReading shared = IncognitoReading();

  final Map<ReadingId, HeldPlace?> _held = {};

  /// Whether [id] is read in incognito.
  bool isOn(ReadingId id) => _held.containsKey(id);

  /// Where [id] has got to in incognito; null when it is not read so, or has
  /// not moved.
  HeldPlace? held(ReadingId id) => _held[id];

  /// Reads [id] in incognito from here on. The time read is not counted
  /// either: what was counted up to now is closed.
  void start(ReadingId id) {
    if (isOn(id)) return;
    _held[id] = null;
    if (id.root case final root?) ActivityFeed.tell(ReaderLeft(root));
    notifyListeners();
  }

  /// [id] has got to [place]; nothing when it is not read in incognito.
  void hold(ReadingId id, HeldPlace place) {
    if (isOn(id)) _held[id] = place;
  }

  /// Reads [id] normally again. Where it had got to is forgotten.
  void end(ReadingId id) => _endWhere((other) => other == id);

  /// Ends it for the documents of the library at [root] that are not in
  /// [open], their library-relative paths.
  void keepOnly(String root, Set<String> open) =>
      _endWhere((id) => id.root == root && !open.contains(id.key));

  void _endWhere(bool Function(ReadingId id) test) {
    final before = _held.length;
    _held.removeWhere((id, _) => test(id));
    if (_held.length != before) notifyListeners();
  }

  /// Follows a rename or a move, in the library at [root], of [from] to [to]:
  /// a file, or a folder and what is under it.
  void moved(String root, String from, String to) {
    for (final id in _held.keys.toList()) {
      if (id.root != root) continue;
      if (id.key != from && !id.key.startsWith('$from/')) continue;
      final key = '$to${id.key.substring(from.length)}';
      _held[(root: root, key: key)] = _held.remove(id);
    }
  }
}
