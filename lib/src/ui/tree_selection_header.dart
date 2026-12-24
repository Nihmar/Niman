import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_marks.dart';

/// The button that lets every marked row go (#1549), and ends the selection
/// with them, at the head of its header.
final class TreeSelectionClose extends StatelessWidget {
  /// A button that lets go of [marks]' rows and the selection with them.
  const new({required this.marks, super.key});

  /// The rows marked.
  final TreeMarks marks;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('selection-close'),
      tooltip: AppStrings.selectionCloseTooltip,
      icon: const Icon(Icons.close),
      onPressed: marks.clear,
    );
  }
}

/// How many rows are marked, as the header and the bar say it (#1549).
final class TreeSelectionCount extends StatelessWidget {
  /// The count of [marks], in [style].
  const new({required this.marks, this.style, super.key});

  /// The rows marked.
  final TreeMarks marks;

  /// How the text is drawn; the style it is under when null.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: marks,
      builder: (context, _) => Text(
        AppStrings.treeMarkedCount(marks.length),
        key: const Key('selection-count'),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}

/// The wide layout's header while rows are marked (#1549): the close
/// button and the count over the tree pane's own header, in its place and at
/// its height, so that nothing below it moves.
final class TreeSelectionHeader extends StatelessWidget {
  /// A header [height] tall over [marks], its select-all button running
  /// [onSelectAll].
  const new({
    required this.marks,
    required this.height,
    required this.onSelectAll,
    super.key,
  });

  /// The rows marked.
  final TreeMarks marks;

  /// The height of the header it covers.
  final double height;

  /// Marks every file in the folder the selection is in.
  final VoidCallback onSelectAll;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('selection-header'),
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            const SizedBox(width: 4),
            TreeSelectionClose(marks: marks),
            const SizedBox(width: 4),
            Expanded(
              child: TreeSelectionCount(
                marks: marks,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              key: const Key('selection-select-all'),
              tooltip: AppStrings.selectAllInFolderAction,
              icon: const Icon(Icons.select_all),
              onPressed: onSelectAll,
            ),
          ],
        ),
      ),
    );
  }
}
