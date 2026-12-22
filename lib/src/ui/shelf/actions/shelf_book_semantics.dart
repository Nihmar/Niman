import 'package:flutter/material.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_actions.dart';
import 'package:niman/src/ui/strings.dart';

/// What a reader of the screen is told of a book of the Shelf: a button, what
/// holding it does, and whether it is selected while there is a selection.
final class ShelfBookSemantics extends StatelessWidget {
  /// Speaks for [item], opened by [onTap]. A [label] stands for everything
  /// the [child] says; without one the child speaks for itself.
  const new({
    required this.item,
    required this.onTap,
    required this.actions,
    required this.child,
    this.label,
    super.key,
  });

  /// The book.
  final ShelfItem item;

  /// Opens it.
  final VoidCallback onTap;

  /// The menu and the selection.
  final ShelfBookActions? actions;

  /// What stands for all the child says.
  final String? label;

  /// What is pressed.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final actions = this.actions;
    if (actions == null) {
      if (label == null) return child;
      return Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: child,
      );
    }
    final marks = actions.selection.marks;
    return ListenableBuilder(
      listenable: marks,
      builder: (context, child) => Semantics(
        button: true,
        label: label,
        excludeSemantics: label != null,
        selected: marks.selecting ? marks.contains(item.book.path) : null,
        onTap: () {
          if (!actions.pressed(item)) onTap();
        },
        onLongPress: () => actions.held(item, anchor: menuAnchorOf(context)),
        onLongPressHint: AppStrings.homeTileActions,
        child: child,
      ),
      child: child,
    );
  }
}
