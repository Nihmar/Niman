import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/tree_marks.dart';

/// The marks of the Notes pane by the folder they are in: which folder the
/// selection header's button is about, and — its value — whether every file of
/// it is marked, so that the button lets them go rather than marks them.
///
/// It looks once a gesture or a change of the tree, not once a frame, and what
/// it reads is held to the size of the selection: a folder is counted only as
/// far as it takes to tell that it holds more files than are marked, and its
/// paths are read only when it does not. One look runs at a time; what changed
/// meanwhile is looked at after it.
final class TreeFolderMarks extends ValueNotifier<bool> {
  /// The folders of [session]'s library, over [marks]; [gridFolder] is the
  /// folder the grid shows, or null while the list holds the pane.
  new({required this.marks, required this.session, required this.gridFolder})
    : super(false);

  /// The rows marked.
  final TreeMarks marks;

  /// The library, whose index says what is in a folder.
  final LibrarySession session;

  /// The folder the grid shows, or null.
  final String? Function() gridFolder;

  StreamSubscription<int>? _tree;
  bool _looking = false;
  bool _again = false;
  bool _disposed = false;

  /// The folder the grid showed at the last look.
  String? _grid;

  /// The folder looked at, the tree's revision then, and how many files it has
  /// — or [_atMost], when it has that many or more.
  String? _folder;
  int _revision = -1;
  int _count = 0;
  int _atMost = 0;

  /// The folder's files, once they were read, and the revision they are of.
  List<String>? _files;
  int _filesRevision = -1;

  /// A file of [_files] that was not marked: while it is not, no other has to
  /// be looked at.
  String? _unmarked;

  /// Starts following the marks and the tree.
  void attach() {
    marks.addListener(refresh);
    _tree = session.treeEvents.listen((_) => refresh());
  }

  /// Stops following them.
  void detach() {
    marks.removeListener(refresh);
    unawaited(_tree?.cancel());
    _tree = null;
  }

  @override
  void dispose() {
    _disposed = true;
    detach();
    super.dispose();
  }

  /// Looks again when the grid shows another folder than at the last look: the
  /// pane is built for much else.
  void settle() {
    if (gridFolder() != _grid) refresh();
  }

  /// Looks again: the marks, the tree or the grid's folder may have changed.
  void refresh() {
    _grid = gridFolder();
    _again = true;
    if (!_looking) unawaited(_look());
  }

  Future<void> _look() async {
    _looking = true;
    while (_again && !_disposed) {
      _again = false;
      var all = false;
      try {
        all = await _allMarked();
      } on Object catch (error) {
        // An index closed under the read: the button marks, as at first.
        const AppLogger(name: 'tree.ui').debug('folder read failed ($error)');
      }
      if (!_again && !_disposed) value = all;
    }
    _looking = false;
  }

  /// The folder the header's button is about: the one the grid shows, or the
  /// one of the last row marked — the row itself, when it is a folder. Null
  /// when there is none.
  Future<String?> folder() async {
    final grid = gridFolder();
    if (grid != null) return grid;
    final place = marks.place;
    if (place == null) return null;
    final note = (await session.tree.byPaths([place]))[place];
    return note != null && note.isDir ? place : parentOf(place);
  }

  /// Whether every file under [folder] is marked, and there is one.
  Future<bool> _allMarked() async {
    final ops = session.ops;
    final folder = marks.headed && ops != null ? await this.folder() : null;
    if (folder == null || ops == null) {
      _folder = null;
      _files = null;
      return false;
    }
    final revision = session.treeRevision;
    if (folder != _folder) _files = null;
    if (folder != _folder ||
        revision != _revision ||
        (_count == _atMost && marks.length >= _count)) {
      // Twice what is marked: a selection made a row at a time is not counted
      // against at each of them.
      final atMost = marks.length * 2 + 256;
      final count = await ops.fileCountUnder(folder, atMost: atMost);
      _folder = folder;
      _revision = revision;
      _count = count;
      _atMost = atMost;
    }
    if (_count == 0 || marks.length < _count) return false;
    final held = _files;
    if (held != null && _filesRevision == revision) return _marked(held);
    final files = await ops.notePathsUnder(folder);
    _files = files;
    _filesRevision = revision;
    _unmarked = null;
    return files.isNotEmpty && _marked(files);
  }

  bool _marked(List<String> files) {
    final unmarked = _unmarked;
    if (unmarked != null && !marks.contains(unmarked)) return false;
    _unmarked = null;
    for (final path in files) {
      if (marks.contains(path)) continue;
      _unmarked = path;
      return false;
    }
    return true;
  }

  /// How many marks are asked of the index at once by [holdsFiles].
  static const int _batch = 200;

  /// The marked files under [folder], at any depth: the marked folders are
  /// left out, and a row that is gone is not.
  Future<List<String>> filesUnder(String folder) async {
    final under = marks.under(folder);
    if (under.isEmpty) return under;
    final notes = await session.tree.byPaths(under);
    return [
      for (final path in under)
        if (!(notes[path]?.isDir ?? false)) path,
    ];
  }

  /// Whether a file under [folder] is marked: what offers to let them go. It
  /// asks the index a few marks at a time and stops at the first file.
  Future<bool> holdsFiles(String folder) async {
    final under = marks.under(folder);
    for (var at = 0; at < under.length; at += _batch) {
      final notes = await session.tree.byPaths(under.skip(at).take(_batch));
      if (notes.values.any((note) => !note.isDir)) return true;
    }
    return false;
  }
}
