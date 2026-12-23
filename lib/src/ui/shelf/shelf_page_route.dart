import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/core/host_platform.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';

/// The route of a page of the Shelf over the shell: a book's, a catalog's,
/// the list of them.
///
/// It covers what the shell hears Back's key and the mouse's side buttons
/// over, so they are heard here, and do what the page's own arrow does.
final class ShelfPageRoute extends MaterialPageRoute<void> {
  /// The route of the page [builder] builds.
  new({required WidgetBuilder builder})
    : super(
        builder: (_) => _RouteBack(child: Builder(builder: builder)),
      );
}

final class _RouteBack extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  static void _back(BuildContext context) => Navigator.of(context).maybePop();

  // With nothing focused the shell hears the key, and asks the page on top.
  static KeyEventResult _key(BuildContext context, KeyEvent event) {
    final back = AppKeyMap.current.value.bindingOf(AppCommand.noteBack);
    if (event is! KeyDownEvent ||
        back == null ||
        !back.accepts(event, HardwareKeyboard.instance)) {
      return KeyEventResult.ignored;
    }
    _back(context);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: (_, event) => _key(context, event),
    child: Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        // A phone's button is the system's Back already.
        if (HostPlatform.isDesktop && event.buttons & kBackMouseButton != 0) {
          _back(context);
        }
      },
      child: child,
    ),
  );
}
