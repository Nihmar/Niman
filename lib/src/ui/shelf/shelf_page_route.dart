import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/core/host_platform.dart';

/// The route of a page of the Shelf over the shell: a book's, a catalog's,
/// the list of them.
///
/// It covers what the shell hears the mouse's side buttons over, so on a
/// desktop the back button is heard here, and does what the page's own arrow
/// does. A phone's is the system's Back already.
final class ShelfPageRoute extends MaterialPageRoute<void> {
  /// The route of the page [builder] builds.
  new({required WidgetBuilder builder})
    : super(
        builder: HostPlatform.isDesktop
            ? (context) => _MouseBack(child: Builder(builder: builder))
            : builder,
      );
}

final class _MouseBack extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (event) {
      if (event.buttons & kBackMouseButton != 0) {
        Navigator.of(context).maybePop();
      }
    },
    child: child,
  );
}
