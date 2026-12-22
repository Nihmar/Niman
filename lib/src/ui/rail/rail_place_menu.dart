/// The menu of a place on the rail: Open, Open beside, Hide from the rail.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/keyboard_presence.dart';
import 'package:niman/src/ui/menu_row.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/rail/rail_actions.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';

/// What a row of a place's menu asks for.
enum RailPlaceChoice {
  /// Goes to the place, as a tap on its item does.
  open,

  /// Puts the place's page in the second pane.
  beside,

  /// Takes the place off the rail.
  hide,
}

/// Which rows a place's menu holds, and which of them can be used now:
/// `hideRefused` is why the place cannot be hidden, null when it can.
///
/// A row that cannot be used stays where it is, disabled: the others do not
/// move under a pointer already on them.
typedef RailPlaceOffer = ({
  bool beside,
  bool canBeside,
  bool hide,
  String? hideRefused,
});

/// Shows the menu of [destination] at its rail item, and answers the row
/// chosen.
Future<RailPlaceChoice?> showRailPlaceMenu(
  BuildContext item, {
  required ShellDestination destination,
  required RailPlaceOffer offer,
}) {
  final theme = Theme.of(item);
  final hint = theme.textTheme.bodySmall?.copyWith(
    color: theme.colorScheme.onSurfaceVariant,
  );
  final command = tabCommandOf(destination.tab);
  final binding = command == null
      ? null
      : AppKeyMap.current.value.bindingOf(command);
  return showRailMenu<RailPlaceChoice>(
    item,
    items: [
      menuItem<RailPlaceChoice>(
        item,
        key: const Key('rail-menu-open'),
        value: RailPlaceChoice.open,
        child: MenuRow(
          icon: destination.icon,
          label: AppStrings.actionOpen,
          trailing: binding != null && KeyboardPresence.shared.attached
              ? Padding(
                  padding: const EdgeInsetsDirectional.only(start: 24),
                  child: Text(describeActivator(binding), style: hint),
                )
              : null,
        ),
      ),
      if (offer.beside)
        menuItem<RailPlaceChoice>(
          item,
          key: const Key('rail-menu-beside'),
          value: RailPlaceChoice.beside,
          enabled: offer.canBeside,
          child: MenuRow(
            icon: Icons.vertical_split_outlined,
            label: AppStrings.openBeside,
          ),
        ),
      if (offer.hide)
        menuItem<RailPlaceChoice>(
          item,
          key: const Key('rail-menu-hide'),
          value: RailPlaceChoice.hide,
          enabled: offer.hideRefused == null,
          child: MenuRow(
            icon: Icons.close,
            label: AppStrings.railHidePlace,
            subtitle: offer.hideRefused,
          ),
        ),
    ],
  );
}
