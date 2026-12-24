import 'package:flutter/foundation.dart';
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

/// The button that marks every file of the folder the selection is in, or —
/// when they are all marked — lets them go. It keeps its place and says by its
/// icon and its tooltip which of the two it does.
final class TreeSelectionFolderButton extends StatelessWidget {
  /// A button that follows [allMarked] and runs [onPressed].
  const new({required this.allMarked, required this.onPressed, super.key});

  /// Whether every file of the folder is marked.
  final ValueListenable<bool> allMarked;

  /// Marks the files, or lets them go.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: allMarked,
    builder: (context, all, _) => IconButton(
      key: const Key('selection-select-all'),
      tooltip: all
          ? AppStrings.deselectInFolderAction
          : AppStrings.selectAllInFolderAction,
      icon: Icon(all ? Icons.deselect : Icons.select_all),
      onPressed: onPressed,
    ),
  );
}

/// The wide layout's header while rows are marked (#1549): the close
/// button and the count over the tree pane's own header, in its place and at
/// its height, so that nothing below it moves.
final class TreeSelectionHeader extends StatelessWidget {
  /// A header [height] tall over [marks], ending with [folderButton].
  const new({
    required this.marks,
    required this.height,
    required this.folderButton,
    super.key,
  });

  /// The rows marked.
  final TreeMarks marks;

  /// The height of the header it covers.
  final double height;

  /// The button over the files of the folder the selection is in.
  final Widget folderButton;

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
            folderButton,
          ],
        ),
      ),
    );
  }
}
