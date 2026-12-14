import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/shell_navigation.dart';

/// Offers, once, to show a destination that starts hidden (#533, #1523):
/// the Study after a deck is made, the Shelf after a catalog is added.
///
/// Once means while the layout has never placed [name]: the offer writes it
/// in, hidden, and the action turns it on. A layout that places it already
/// — shown, hidden by hand, offered before — is not asked again, so the
/// offer needs no setting of its own. [key] names the snack bar and its
/// action (`<key>`, `<key>-show`).
Future<void> offerDestination(
  BuildContext context,
  LibrarySession session, {
  required String name,
  required String key,
  required String body,
  required String action,
}) async {
  final ops = session.ops;
  if (ops == null) return;
  final navigation = await ops.navigation;
  final onDevice = navigation.device != null;
  final layout =
      navigation.device ?? navigation.library ?? const NavigationLayout();
  if (layout.order.contains(name)) return;
  final placed = placedDestinations(layout);
  NavigationLayout withDestination({required bool hidden}) => layout.keep([
    for (final p in placed)
      (
        name: p.destination.name,
        hidden: p.destination.name == name ? hidden : p.hidden,
      ),
  ]);
  await ops.setNavigation(withDestination(hidden: true), onDevice: onDevice);
  session.notify();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      key: Key(key),
      // An action would keep it up until it is dismissed by hand.
      persist: false,
      content: Text(body),
      action: SnackBarAction(
        key: Key('$key-show'),
        label: action,
        onPressed: () async {
          await ops.setNavigation(
            withDestination(hidden: false),
            onDevice: onDevice,
          );
          session.notify();
        },
      ),
    ),
  );
}
