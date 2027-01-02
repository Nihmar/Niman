/// A submenu in a popup menu (`showMenu`), which has none of its own.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/menu_row.dart';
import 'package:niman/src/ui/pointer_menu.dart';

/// One row of a submenu: what it says, and what the popup answers with.
typedef PopupSubmenuItem = ({
  Key key,
  IconData icon,
  String label,
  String value,
});

/// A popup's row that opens more of them beside it, under the pointer, with a
/// click or with the right arrow.
///
/// Not Flutter's `SubmenuButton`: outside a menu of its own family that one is
/// a menu bar's, which opens over the rows under it, shows no arrow, and
/// closes at the click that follows the hover.
final class PopupSubmenu extends PopupMenuEntry<String> {
  /// The row called [label], holding [entries].
  const new({
    required this.icon,
    required this.label,
    required this.entries,
    required this.open,
    super.key,
  });

  /// The row's icon.
  final IconData icon;

  /// The row's name.
  final String label;

  /// What it opens.
  final List<PopupSubmenuItem> entries;

  /// The key of the popup's submenu that is open, shared by its rows.
  final ValueNotifier<Key?> open;

  @override
  double get height => pointerDenseItemHeight;

  @override
  bool represents(String? value) => false;

  @override
  State<PopupSubmenu> createState() => _PopupSubmenuState();
}

final class _PopupSubmenuState extends State<PopupSubmenu> {
  final MenuController _menu = MenuController();
  final FocusNode _row = FocusNode();
  final FocusNode _first = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.open.addListener(_follow);
  }

  @override
  void dispose() {
    widget.open.removeListener(_follow);
    _row.dispose();
    _first.dispose();
    super.dispose();
  }

  void _follow() {
    if (widget.open.value != widget.key) return _menu.close();
    if (!_menu.isOpen) _menu.open();
  }

  /// Opens it from the keyboard's row, and goes in.
  void _enter() {
    widget.open.value = widget.key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _first.requestFocus();
    });
  }

  void _leave() {
    widget.open.value = null;
    _row.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final (into, out) = rtl
        ? (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight)
        : (LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft);
    return MenuAnchor(
      controller: _menu,
      style: const MenuStyle(alignment: AlignmentDirectional.topEnd),
      alignmentOffset: const Offset(0, -4),
      onClose: () {
        if (widget.open.value == widget.key) widget.open.value = null;
      },
      menuChildren: [
        for (final (index, entry) in widget.entries.indexed)
          CallbackShortcuts(
            bindings: {SingleActivator(out): _leave},
            child: MenuItemButton(
              key: entry.key,
              focusNode: index == 0 ? _first : null,
              leadingIcon: Icon(entry.icon),
              onPressed: () => Navigator.of(context).pop(entry.value),
              child: Text(entry.label),
            ),
          ),
      ],
      child: CallbackShortcuts(
        bindings: {SingleActivator(into): _enter},
        child: Semantics(
          button: true,
          child: InkWell(
            focusNode: _row,
            onTap: _enter,
            onHover: (over) {
              if (over) widget.open.value = widget.key;
            },
            child: Container(
              height: widget.height,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: MenuRow(icon: widget.icon, label: widget.label),
                  ),
                  Icon(
                    rtl ? Icons.chevron_left : Icons.chevron_right,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
