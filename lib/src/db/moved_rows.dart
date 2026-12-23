import 'package:niman/src/db/index_change.dart';

/// What a write of the index did to the tree's rows, gathered row by row:
/// what the indexer says of it to those who hold rows (#1132).
///
/// A batch from the watcher used to say "anything may have moved, anywhere"
/// for a file made in one folder, and for the new time of the folder that
/// holds it, which draws nothing. A tree read every page it showed again, and
/// asked after every marked row, twice for each file a conversion wrote.
final class MovedRows {
  /// Nothing moved yet.
  new();

  /// The most folders named: past it, any may have moved. As many reads as
  /// this cost more than reading what is on screen again.
  static const int _most = 500;

  final Set<int> _folders = {};
  bool _tree = false;
  bool _anywhere = false;

  /// A row was added to the folder with id [parent].
  void added(int parent) {
    _folders.add(parent);
    _tree = true;
  }

  /// A row in the folder with id [parent] has a new size or time, and is
  /// drawn as it was: only an order that reads those moves it.
  void timed(int parent) => _folders.add(parent);

  /// A row has a new title, date or pin (#760): one already told of, or one
  /// of the folders with ids [parents].
  void drawn([Iterable<int> parents = const []]) {
    _folders.addAll(parents);
    _tree = true;
  }

  /// A row left the tree, or its place in it: it was removed, renamed, or
  /// moved to another folder.
  void left() {
    _tree = true;
    _anywhere = true;
  }

  /// What the write was to the tree.
  IndexChange get change => _tree ? IndexChange.tree : IndexChange.contents;

  /// The folders whose rows moved, by row id (0 = the root), or null when any
  /// may have. Never named when a row [left].
  Set<int>? get folders =>
      _anywhere || _folders.length > _most ? null : _folders;
}
