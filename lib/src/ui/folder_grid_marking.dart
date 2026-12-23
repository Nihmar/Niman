import 'dart:math' as math;

import 'package:niman/src/ui/row_marking.dart';

/// The grid's tiles marked by a press or a key: ranges in the order the tiles
/// are read in, line by line, of the folder shown.
final class FolderGridMarking extends RowMarking {
  /// Marks the tiles of [paths], [cursor] being the focused one.
  new({
    required this.paths,
    required this.cursor,
    required super.marks,
    required super.selectedPath,
  });

  /// The tiles' paths, in their order.
  final List<String> Function() paths;

  /// The index of the focused tile, or null: where a range starts when none
  /// has.
  final int? Function() cursor;

  @override
  void extendTo(int index, {bool add = false}) {
    final marks = this.marks();
    final paths = this.paths();
    if (marks == null || index < 0 || index >= paths.length) return;
    final cursor = this.cursor();
    final from =
        _indexOf(paths, marks.anchor) ??
        (cursor != null && cursor < paths.length ? cursor : null) ??
        _indexOf(paths, selectedPath()) ??
        0;
    marks.range(
      paths.sublist(math.min(from, index), math.max(from, index) + 1),
      from: paths[from],
      add: add,
    );
  }

  @override
  void selectAll() {
    final paths = this.paths();
    if (paths.isEmpty) return;
    final at = _indexOf(paths, marks()?.anchor) ?? cursor();
    marks()?.range(
      paths,
      from: at != null && at < paths.length ? paths[at] : paths.first,
    );
  }

  @override
  void whenShown(String path, void Function() then) {
    if (paths().contains(path)) then();
  }

  static int? _indexOf(List<String> paths, String? path) {
    final at = path == null ? -1 : paths.indexOf(path);
    return at < 0 ? null : at;
  }
}
