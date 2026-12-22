/// The menu of a place on the wide rail: what its rows run (#536).
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/navigation_refusal_text.dart';
import 'package:niman/src/ui/navigation_sections.dart';
import 'package:niman/src/ui/rail/rail_place_menu.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';
import 'package:niman/src/ui/shell_tab_switch.dart';

/// Opens the menu of a place and carries out its rows.
final class ShellPlaceMenu {
  /// The menu of [controller]'s places. *Open* is [open]'s own move, which
  /// the rail's tap makes; *Open beside* goes through [tabs] where the window
  /// has [room] for two panes; *Hide from the rail* writes the layout as
  /// Settings does and [refresh]es what the shell places.
  new({
    required this.controller,
    required this.nav,
    required this.tabs,
    required this.openPlace,
    required this.room,
    required this.refresh,
    required this.mounted,
  });

  /// The open library, whose layout is written.
  final LibrarySession controller;

  /// Where the shell is: the places on the rail.
  final ShellNavigationState nav;

  /// The moves between places, *Open beside* among them.
  final ShellTabSwitch tabs;

  /// What a tap on a place's item does.
  final void Function(ShellTab tab) openPlace;

  /// Whether the window can split into two panes.
  final bool Function() room;

  /// Reads the layout again and places it.
  final Future<void> Function() refresh;

  /// Whether the shell is still up.
  final bool Function() mounted;

  /// Opens the menu of [tab] from its rail item [item].
  void open(BuildContext item, ShellTab tab) => unawaited(_open(item, tab));

  Future<void> _open(BuildContext item, ShellTab tab) async {
    final destination = destinationOf(tab);
    final choice = await showRailPlaceMenu(
      item,
      destination: destination,
      offer: (
        beside: contentTabs.contains(tab),
        canBeside: nav.beside == tab || room(),
        hide: !lockedDestinations.contains(destination.name),
        hideRefused: switch (_hidden(_layout, destination.name).refused) {
          final refusal? => navigationRefusalText(refusal, destination.label),
          null => null,
        },
      ),
    );
    if (choice == null || !mounted()) return;
    switch (choice) {
      case RailPlaceChoice.open:
        openPlace(tab);
      case RailPlaceChoice.beside:
        tabs.openBeside(tab);
      case RailPlaceChoice.hide:
        await _hide(destination.name);
    }
  }

  /// The layout the rail was placed by.
  NavigationLayout get _layout => nav.layout ?? const NavigationLayout();

  /// [layout] with [name] hidden, as Settings → Navigation hides it.
  NavigationMove _hidden(NavigationLayout layout, String name) =>
      moveDestination(
        layout,
        name,
        to: NavigationSection.hidden,
        features: controller.librarySettings.features.value,
      );

  /// Takes [name] off the rail, through the write Settings → Navigation
  /// makes: this device's layout when it has one, else the library's.
  Future<void> _hide(String name) async {
    final ops = controller.ops;
    if (ops == null) return;
    final navigation = await ops.navigation;
    final layout =
        navigation.device ?? navigation.library ?? const NavigationLayout();
    await ops.setNavigation(
      _hidden(layout, name).layout,
      onDevice: navigation.device != null,
    );
    controller.notify();
    if (mounted()) await refresh();
  }
}
