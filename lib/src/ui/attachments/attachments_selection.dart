import 'dart:async';

import 'package:niman/src/ui/attachments/attachments_controller.dart';
import 'package:niman/src/ui/tree_marks.dart';

/// The files of the attachment manager selected together, by path: the tree's
/// [TreeMarks], kept to the files listed, with what they take.
///
/// A new filter, or a file deleted or moved, takes what is no longer listed
/// out of the selection; without any file it ends.
final class AttachmentsSelection {
  /// A selection among the files of [list].
  new(this.list) {
    list.addListener(_follow);
    marks.startsSelecting = true;
  }

  /// The files.
  final AttachmentsController list;

  /// The paths selected, and what tells when they change.
  final TreeMarks marks = TreeMarks();

  final Map<String, int> _sizes = {};
  String? _anchor;
  int _landings = 0;
  int _asks = 0;
  bool _disposed = false;

  /// Whether a tap selects.
  bool get selecting => marks.selecting;

  /// Whether the file at [path] is selected.
  bool contains(String path) => marks.contains(path);

  /// What the files selected take, in bytes.
  int get bytes =>
      marks.toList().fold(0, (sum, path) => sum + (_sizes[path] ?? 0));

  void _learn() {
    for (final file in list.files) {
      _sizes[file.path] = file.size;
    }
  }

  /// Starts with the file at [path], or adds it.
  void start(String path) {
    _anchor = path;
    _learn();
    if (selecting) return marks.mark(path);
    _landings = list.landings;
    marks.start(path);
  }

  /// Takes the file at [path], or lets it go.
  void toggle(String path) {
    if (!selecting) return start(path);
    _anchor = path;
    _learn();
    marks.toggle(path);
  }

  /// Takes every file from the last one pressed to that at [path], or only
  /// this when there is no such stretch.
  void extendTo(String path) {
    final from = _anchor;
    start(path);
    final files = list.files;
    final a = files.indexWhere((file) => file.path == from);
    final b = files.indexWhere((file) => file.path == path);
    if (a < 0 || b < 0) return;
    marks.addAll([
      for (final file in files.sublist(a < b ? a : b, (a < b ? b : a) + 1))
        file.path,
    ]);
    // The other end stays: another range is from the same file.
    _anchor = from;
  }

  /// Takes every file listed, those not read yet too.
  Future<void> selectAll() async {
    final (filter, text) = (list.filter, list.text);
    final all = await list.everyOne();
    // Asked of a list that shows something else now.
    if (_disposed || list.filter != filter || list.text != text) return;
    if (all.isEmpty) return;
    for (final (:path, :size) in all) {
      _sizes[path] = size;
    }
    if (!selecting) start(all.first.path);
    marks.addAll([for (final file in all) file.path]);
  }

  /// Ends the selection.
  void end() {
    _anchor = null;
    _sizes.clear();
    marks.clear();
  }

  /// Offers the system's Back or `Esc`: true when it ended the selection.
  bool takeBack() {
    if (!selecting) return false;
    end();
    return true;
  }

  void _follow() {
    if (!selecting || list.landings == _landings) return;
    _landings = list.landings;
    unawaited(_keepListed());
  }

  Future<void> _keepListed() async {
    final ask = ++_asks;
    final listed = list.hasMore
        ? await list.everyOne()
        : [for (final file in list.files) (path: file.path, size: file.size)];
    if (_disposed || ask != _asks) return;
    _sizes
      ..clear()
      ..addAll({for (final (:path, :size) in listed) path: size});
    marks.keepOnly(_sizes.keys.toSet());
  }

  /// Lets go of the list.
  void dispose() {
    _disposed = true;
    list.removeListener(_follow);
    marks.dispose();
  }
}
