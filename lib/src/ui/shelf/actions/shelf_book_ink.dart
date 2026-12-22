import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/shelf/actions/shelf_book_actions.dart';

/// What a press on a book of the Shelf does, on a tile of the grid and on a
/// card of the Reading row alike: a tap opens it or, in a selection, takes
/// it; a hold, a right click and the menu key open its menu.
final class ShelfBookInk extends StatelessWidget {
  /// The surface of [item], opened by [onTap]; without [actions] there is
  /// nothing but the tap.
  const new({
    required this.item,
    required this.onTap,
    required this.actions,
    this.inkKey,
    this.borderRadius,
    this.child,
    super.key,
  });

  /// The book.
  final ShelfItem item;

  /// Opens it.
  final VoidCallback onTap;

  /// The menu and the selection.
  final ShelfBookActions? actions;

  /// The key of the surface pressed.
  final Key? inkKey;

  /// The shape of its ink.
  final BorderRadius? borderRadius;

  /// What it covers.
  final Widget? child;

  static KeyEventResult _key(KeyEvent event, VoidCallback menu) {
    final keys = HardwareKeyboard.instance;
    if (event is! KeyDownEvent ||
        keys.isControlPressed ||
        keys.isAltPressed ||
        keys.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    final asked =
        event.logicalKey == LogicalKeyboardKey.contextMenu ||
        (event.logicalKey == LogicalKeyboardKey.f10 && keys.isShiftPressed);
    if (!asked) return KeyEventResult.ignored;
    menu();
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final actions = this.actions;
    if (actions == null) {
      return InkWell(
        key: inkKey,
        borderRadius: borderRadius,
        onTap: onTap,
        child: child,
      );
    }
    void menu() => actions.openMenu(item, anchor: menuAnchorOf(context));
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _key(event, menu),
      child: InkWell(
        key: inkKey,
        borderRadius: borderRadius,
        // Said by [ShelfBookSemantics], with the hold's name.
        excludeFromSemantics: true,
        onTap: () {
          if (!actions.pressed(item)) onTap();
        },
        onLongPress: () => actions.held(item, anchor: menuAnchorOf(context)),
        onSecondaryTapDown: (details) => actions.openMenu(
          item,
          anchor: menuAnchorAt(details.globalPosition),
          atPointer: true,
        ),
        child: child,
      ),
    );
  }
}
