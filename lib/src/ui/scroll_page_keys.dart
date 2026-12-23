/// `Page Up` and `Page Down` for a page that scrolls, from the moment it is
/// on screen.
library;

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Scrolls [controller] a page at a time with the page keys, while [child] is
/// shown and nothing outside it has the keyboard.
///
/// A place just opened has no focus of its own: the shell around it does, so
/// that its shortcuts work and a note opened next gets the keyboard. The keys
/// are taken there as well as from what is inside, and the focus is left where
/// it is.
final class ScrollPageKeys extends StatefulWidget {
  /// The page keys of [child], which [controller] scrolls.
  const new({required this.controller, required this.child, super.key});

  /// How much of the viewport a key goes by; the rest stays for context.
  static const double part = 0.8;

  /// What the keys scroll.
  final ScrollController controller;

  /// The page.
  final Widget child;

  @override
  State<ScrollPageKeys> createState() => _ScrollPageKeysState();
}

final class _ScrollPageKeysState extends State<ScrollPageKeys> {
  // Only says where the page is in the focus tree.
  final FocusNode _node = FocusNode(
    debugLabel: 'Page keys',
    canRequestFocus: false,
    skipTraversal: true,
  );
  bool _shown = true;

  @override
  void initState() {
    super.initState();
    // Before the focused widget: the search box over the page would keep the
    // keys, which move nothing in its one line.
    FocusManager.instance.addEarlyKeyEventHandler(_key);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // A place out of sight stays mounted under a disabled [TickerMode].
    _shown = TickerMode.valuesOf(context).enabled;
  }

  @override
  void dispose() {
    FocusManager.instance.removeEarlyKeyEventHandler(_key);
    _node.dispose();
    super.dispose();
  }

  /// Whether the keyboard is around the page or on something in it, and not
  /// beside it, in a menu or in a dialog.
  bool get _hasKeyboard {
    final primary = FocusManager.instance.primaryFocus;
    if (primary == null) return false;
    if (_node.ancestors.contains(primary)) return true;
    return primary.ancestors.contains(_node) &&
        primary.enclosingScope == _node.enclosingScope;
  }

  KeyEventResult _key(KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final way = switch (event.logicalKey) {
      LogicalKeyboardKey.pageDown => 1,
      LogicalKeyboardKey.pageUp => -1,
      _ => 0,
    };
    final keys = HardwareKeyboard.instance;
    if (way == 0 ||
        !_shown ||
        keys.isControlPressed ||
        keys.isShiftPressed ||
        keys.isAltPressed ||
        keys.isMetaPressed ||
        !widget.controller.hasClients ||
        !_hasKeyboard) {
      return KeyEventResult.ignored;
    }
    final position = widget.controller.position;
    final to =
        position.pixels +
        way * position.viewportDimension * ScrollPageKeys.part;
    widget.controller.jumpTo(
      math.min(
        math.max(to, position.minScrollExtent),
        position.maxScrollExtent,
      ),
    );
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _node, includeSemantics: false, child: widget.child);
}
