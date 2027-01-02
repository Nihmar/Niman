/// The folder picker's folders as the tree they are, where a pointer is: the
/// rows that are open, and how one looks.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// Which of the folders are on screen: those whose parents are all open.
final class FolderPickerTree {
  /// The tree over [paths], library-relative; [root] says that the library
  /// itself is the first row, with the folders under it.
  new(Iterable<String> paths, {required this.root}) {
    reset(paths);
  }

  /// Whether the library root is a row.
  final bool root;

  List<String> _paths = const [];
  final Set<String> _parents = {};
  final Set<String> _open = {};

  /// Takes [paths] as the folders there are; what is open stays open.
  void reset(Iterable<String> paths) {
    // By folder and not by letter: `A B` sorts between `A` and `A/x`, and a
    // folder's own come right after it.
    _paths = [...paths]..sort(_byFolder);
    _parents
      ..clear()
      ..addAll([for (final path in _paths) parentOf(path)]);
  }

  static int _byFolder(String a, String b) {
    final one = a.split('/');
    final two = b.split('/');
    for (var i = 0; i < one.length && i < two.length; i++) {
      final order = one[i].toLowerCase().compareTo(two[i].toLowerCase());
      if (order != 0) return order;
      final exact = one[i].compareTo(two[i]);
      if (exact != 0) return exact;
    }
    return one.length - two.length;
  }

  /// The folder [path] is in; the library root is `''`.
  static String parentOf(String path) {
    final cut = path.lastIndexOf('/');
    return cut < 0 ? '' : path.substring(0, cut);
  }

  /// The rows on screen, in order.
  List<String> get rows {
    final rows = <String>[if (root) ''];
    // A closed folder's own are skipped whole: they follow it.
    String? closed;
    for (final path in _paths) {
      if (closed != null && path.startsWith('$closed/')) continue;
      closed = _open.contains(path) ? null : path;
      rows.add(path);
    }
    return rows;
  }

  /// How deep [path]'s row stands.
  int depthOf(String path) =>
      path.isEmpty ? 0 : '/'.allMatches(path).length + (root ? 1 : 0);

  /// Whether [path] has folders in it. The library root is always open.
  bool hasFolders(String path) => path.isNotEmpty && _parents.contains(path);

  /// Whether [path]'s folders are on screen.
  bool isOpen(String path) => _open.contains(path);

  /// Opens or closes [path].
  void setOpen(String path, {required bool open}) =>
      open && hasFolders(path) ? _open.add(path) : _open.remove(path);

  /// Opens what [path] is in, so its row is on screen.
  void reveal(String path) {
    for (var at = parentOf(path); at.isNotEmpty; at = parentOf(at)) {
      _open.add(at);
    }
  }
}

/// One folder's row: the arrow that opens it, its icon and its name.
final class FolderPickerTreeRow extends StatelessWidget {
  /// The row reading [label]; [open] is null for a folder with none in it.
  const new({
    required this.label,
    required this.depth,
    required this.selected,
    required this.open,
    required this.root,
    required this.onTap,
    required this.onToggle,
    this.marked = false,
    super.key,
  });

  /// A row's height.
  static const double height = 28;

  /// The room a level is set in by.
  static const double _indent = 18;

  /// The folder's name, or its path in a filtered list.
  final String label;

  /// How deep it stands.
  final int depth;

  /// Whether it is the choice.
  final bool selected;

  /// Whether its folders are on screen; null when it has none.
  final bool? open;

  /// Whether it is the library itself.
  final bool root;

  /// Whether it is where the thing being moved is now.
  final bool marked;

  /// A click on the row.
  final VoidCallback onTap;

  /// A click on the arrow.
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final open = this.open;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected
            ? scheme.primary.withValues(alpha: 0.16)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: 4 + depth * _indent,
              end: 8,
            ),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 22,
                  child: open == null
                      ? null
                      : InkWell(
                          onTap: onToggle,
                          borderRadius: BorderRadius.circular(4),
                          child: Icon(
                            open ? Icons.expand_more : Icons.chevron_right,
                            size: 18,
                            semanticLabel: open
                                ? MaterialLocalizations.of(context)
                                      .expandedIconTapHint
                                : MaterialLocalizations.of(context)
                                      .collapsedIconTapHint,
                          ),
                        ),
                ),
                Icon(
                  root ? Icons.home_outlined : Icons.folder_outlined,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    root ? AppStrings.libraryRoot : label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                if (marked)
                  Icon(Icons.check, size: 16, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
