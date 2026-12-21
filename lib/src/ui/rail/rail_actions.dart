import 'package:flutter/material.dart';
import 'package:niman/src/ui/new_shell_items.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';
import 'package:niman/src/ui/shell_navigation.dart';

/// What the rail's own items do, apart from going to a place: the shell
/// hands them over, the rail draws and calls them.
@immutable
final class RailActions {
  /// The actions of a rail.
  const new({
    required this.newItems,
    required this.onNewItem,
    required this.onOpenTrash,
    required this.onLibraryMenu,
    this.onPlaceMenu,
  });

  /// Actions that do nothing: a rail drawn only to be looked at.
  static const RailActions none = RailActions(
    newItems: _noItems,
    onNewItem: _ignore,
    onOpenTrash: _nothing,
    onLibraryMenu: _ignoreContext,
  );

  /// Whether these are [none].
  bool get isNone => identical(this, none);

  /// The create menu's entries, read as it opens.
  final List<PopupMenuEntry<NewShellItem>> Function(BuildContext context)
  newItems;

  /// Runs the chosen create action.
  final ValueChanged<NewShellItem> onNewItem;

  /// Opens the trash.
  final VoidCallback onOpenTrash;

  /// Opens the library's menu, from the library item's context.
  final void Function(BuildContext context) onLibraryMenu;

  /// Opens the menu of a place, from its item's context; null where the
  /// places have none.
  final void Function(BuildContext context, ShellTab tab)? onPlaceMenu;

  static List<PopupMenuEntry<NewShellItem>> _noItems(BuildContext _) =>
      const [];
  static void _ignore(NewShellItem _) {}
  static void _nothing() {}
  static void _ignoreContext(BuildContext _) {}
}

/// Where a popover of the rail opens: at the rail's right, level with the top
/// of [context]'s item, so it grows over the panels and never over the rail.
Rect? railPopoverAnchor(BuildContext context) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.attached) return null;
  final item = box.localToGlobal(Offset.zero) & box.size;
  // A thumb's library and New are narrower than the rail, in its middle.
  final right = thumbDense(Theme.of(context))
      ? item.center.dx + RailMetrics.touchWidth / 2
      : item.right;
  return Rect.fromLTWH(right + 4, item.top, 0, 0);
}

/// A menu of [items] at [railPopoverAnchor] of [context], over the panels.
///
/// A desktop's menu should appear, not perform (T-PP-22): the default 300 ms
/// scale reads as skipped frames on this compositor, and 120 ms is a menu
/// that is simply there.
Future<T?> showRailMenu<T>(
  BuildContext context, {
  required List<PopupMenuEntry<T>> items,
}) {
  final anchor = railPopoverAnchor(context);
  final overlay =
      Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
  final at = anchor == null
      ? Rect.fromLTWH(overlay.size.width / 2, overlay.size.height / 3, 0, 0)
      : Rect.fromPoints(
          overlay.globalToLocal(anchor.topLeft),
          overlay.globalToLocal(anchor.bottomRight),
        );
  return showMenu<T>(
    context: context,
    position: RelativeRect.fromRect(at, Offset.zero & overlay.size),
    popUpAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 120),
      curve: Curves.easeOut,
    ),
    items: items,
  );
}
