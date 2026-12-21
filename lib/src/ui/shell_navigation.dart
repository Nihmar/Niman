/// The shell's tab navigation (issue #100, split out of `shell.dart`):
/// the same destinations in the two shapes the layouts need — a bar
/// along the bottom of a phone, a rail down the side of a wide window —
/// in the order and with the ones hidden the library's
/// [NavigationLayout] says (#536), and without the ones whose feature the
/// library has off (#1109).
///
/// Both live here, against the one-class-per-file habit, precisely
/// because they are one thing said twice: a destination added to one and
/// forgotten in the other is the bug this file exists to make obvious.
/// [shellDestinations] goes further and makes it impossible — one list,
/// read by both.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/strings.dart';

/// The command a destination runs on a key, if any.
AppCommand? tabCommandOf(ShellTab tab) => switch (tab) {
  ShellTab.files => AppCommand.tabFiles,
  ShellTab.todo => AppCommand.tabTodo,
  ShellTab.search => AppCommand.tabSearch,
  ShellTab.quickNote => AppCommand.tabQuickNote,
  ShellTab.settings => AppCommand.tabSettings,
  ShellTab.home => AppCommand.tabHome,
  ShellTab.study => AppCommand.tabStudy,
  ShellTab.shelf => AppCommand.tabShelf,
  ShellTab.journal => AppCommand.tabJournal,
};

/// [destination]'s label, with the key that selects it when a keyboard is
/// there to press it (#712): the rail's tooltip.
String railTooltip(ShellDestination destination) {
  final command = tabCommandOf(destination.tab);
  return tooltipWithKeys(
    destination.label,
    command == null ? null : AppKeyMap.current.value.bindingOf(command),
  );
}

/// The app tabs: the bottom navigation bar on the narrow layout, the
/// fixed left rail on the wide layout (T-PP-14).
///
/// The enum's order is the bodies' slots, which never move; where a tab
/// sits in the bar is the [NavigationLayout]'s business.
enum ShellTab {
  /// The note tree plus the note-open stack (T-UI-02).
  files,

  /// Reserved tab for the todo section (T-UI-10).
  todo,

  /// Full-text search (M3 T-M3-05); the SearchScreen tab.
  search,

  /// The scratch quick note at the library root (T-UI-10).
  quickNote,

  /// The library settings (the pushed SettingsScreen on wide screens).
  settings,

  /// The library's Home (#535): its tiles and action buttons.
  home,

  /// The decks to study (#533).
  study,

  /// The Shelf (#1523): the library's books and the OPDS catalogs.
  shelf,

  /// The journal's calendar. Last in the enum, which is the bodies' slots.
  journal,
}

/// The destinations that are content, not a place of their own on a wide
/// window (#712): Home, Todo, the Journal and the Books are pinned in a pane,
/// with the tree, the panes and the dock beside them. A phone keeps each as a
/// whole destination.
const Set<ShellTab> contentTabs = {
  ShellTab.home,
  ShellTab.todo,
  ShellTab.journal,
  ShellTab.shelf,
};

/// The feature [tab] belongs to (#1109), or null for a destination that is
/// core: Files, and Settings, the way back to the switch that turned the
/// rest off.
LibraryFeature? featureOfTab(ShellTab tab) => switch (tab) {
  ShellTab.files || ShellTab.settings => null,
  ShellTab.todo => LibraryFeature.todo,
  ShellTab.search => LibraryFeature.search,
  ShellTab.quickNote => LibraryFeature.quickNote,
  ShellTab.home => LibraryFeature.home,
  ShellTab.study => LibraryFeature.kindFlashcards,
  ShellTab.shelf => LibraryFeature.readers,
  ShellTab.journal => LibraryFeature.journal,
};

/// One destination, as both shapes draw it.
///
/// `name` is the key suffix, so the same destination is `tab-files` in
/// the bar and `rail-files` in the rail: one name, two shapes, and a test
/// that names either one cannot drift onto the other. It is also the name
/// a [NavigationLayout] keeps it by.
typedef ShellDestination = ({
  ShellTab tab,
  String name,
  IconData icon,
  IconData selectedIcon,
  String label,
});

/// Every destination, in the default order.
///
/// Built per call rather than held as a constant: the labels come from
/// the current language, which changes under a running app.
List<ShellDestination> shellDestinations() => <ShellDestination>[
  (
    tab: ShellTab.home,
    name: 'home',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    label: AppStrings.tabHome,
  ),
  (
    tab: ShellTab.files,
    name: 'files',
    icon: Icons.folder_outlined,
    selectedIcon: Icons.folder,
    label: AppStrings.tabFiles,
  ),
  (
    tab: ShellTab.todo,
    name: 'todo',
    icon: Icons.check_box_outlined,
    selectedIcon: Icons.check_box,
    label: AppStrings.todoTitle,
  ),
  (
    tab: ShellTab.journal,
    name: 'journal',
    icon: Icons.calendar_today_outlined,
    selectedIcon: Icons.calendar_today,
    label: AppStrings.paletteGroupJournal,
  ),
  (
    tab: ShellTab.shelf,
    name: 'shelf',
    icon: Icons.collections_bookmark_outlined,
    selectedIcon: Icons.collections_bookmark,
    label: AppStrings.tabShelf,
  ),
  (
    tab: ShellTab.study,
    name: 'study',
    icon: Icons.style_outlined,
    selectedIcon: Icons.style,
    label: AppStrings.tabStudy,
  ),
  (
    tab: ShellTab.search,
    name: 'search',
    icon: Icons.search,
    selectedIcon: Icons.search,
    label: AppStrings.tabSearch,
  ),
  (
    tab: ShellTab.quickNote,
    name: 'quicknote',
    icon: Icons.edit_outlined,
    selectedIcon: Icons.edit,
    label: AppStrings.quickNoteTitle,
  ),
  (
    tab: ShellTab.settings,
    name: 'settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    label: AppStrings.tabSettings,
  ),
];

/// The destination [tab] is, for its icon and its label.
ShellDestination destinationOf(ShellTab tab) =>
    shellDestinations().firstWhere((d) => d.tab == tab);

/// Settings cannot be hidden: it is the way back to the switch that
/// hid the rest.
const Set<String> lockedDestinations = {'settings'};

/// The destinations a layout that never placed them hides: the box in the
/// title bar and **New** are the way to Search and to the quick note, and
/// Settings → Navigation shows them off, to turn on.
const Set<String> hiddenByDefault = {'search', 'quicknote'};

/// One destination as [placedDestinations] places it.
///
/// A destination is shown when it is neither `hidden` — what Navigation
/// says — nor `off`, its feature being off in the library (#1109). The two
/// are kept apart so that turning a feature off writes nothing to the
/// layout: turning it on again restores the order and the visibility the
/// user had.
typedef PlacedShellDestination = ({
  ShellDestination destination,
  bool hidden,
  bool off,
});

/// The destinations as [layout] places them, the hidden ones and the ones
/// whose feature is off included, for the settings that edit it.
List<PlacedShellDestination> placedDestinations(
  NavigationLayout layout, {
  Features features = const Features(),
}) {
  final all = {for (final d in shellDestinations()) d.name: d};
  final placed = layout.place(
    all.keys.toList(),
    locked: lockedDestinations,
    hiddenByDefault: hiddenByDefault,
  );
  bool off(String name) => switch (featureOfTab(all[name]!.tab)) {
    final feature? => !features.isOn(feature),
    null => false,
  };
  // A bar needs two destinations (`NavigationBar` asserts it, #667): a
  // layout that hides all but Settings — a file edited by hand, a build
  // that dropped one — shows the first hidden ones back. One whose feature
  // is off is not among them; Files and Settings are core, so there are
  // always two to count on.
  var missing =
      minShownDestinations -
      placed.where((p) => !p.hidden && !off(p.name)).length;
  return [
    for (final p in placed)
      (
        destination: all[p.name]!,
        hidden: p.hidden && (off(p.name) || missing-- <= 0),
        off: off(p.name),
      ),
  ];
}

/// [layout] with the destination called [name] hidden, the others as they
/// are: what Settings → Navigation's switch writes, and the rail's *Hide from
/// the rail*.
NavigationLayout hidingDestination(
  NavigationLayout layout,
  String name, {
  Features features = const Features(),
}) => layout.keep([
  for (final placed in placedDestinations(layout, features: features))
    (
      name: placed.destination.name,
      hidden: placed.hidden || placed.destination.name == name,
    ),
]);

/// The fewest destinations the bar and the rail show.
const int minShownDestinations = 2;

/// The destinations [layout] shows, in its order.
List<ShellDestination> visibleDestinations(
  NavigationLayout layout, {
  Features features = const Features(),
}) => [
  for (final placed in placedDestinations(layout, features: features))
    if (!placed.hidden && !placed.off) placed.destination,
];

/// What cannot be a start (#706): Settings, and the quick note — a note,
/// not a place.
const Set<ShellTab> _notStarts = {ShellTab.settings, ShellTab.quickNote};

/// The destinations [layout] shows that the app can open on, in its
/// order: what the Navigation area offers as the start.
List<ShellDestination> startDestinations(
  NavigationLayout layout, {
  Features features = const Features(),
}) => [
  for (final d in visibleDestinations(layout, features: features))
    if (!_notStarts.contains(d.tab)) d,
];

/// The destination [layout] opens on (#706): its start when that is shown
/// and can be one; Files otherwise, as before a start could be chosen;
/// and with Files hidden too, the first shown that can be. Null when no
/// destination shown can be a start.
ShellTab? startDestination(
  NavigationLayout layout, {
  Features features = const Features(),
}) {
  final starts = startDestinations(layout, features: features);
  for (final d in starts) {
    if (d.name == layout.start) return d.tab;
  }
  for (final d in starts) {
    if (d.tab == ShellTab.files) return d.tab;
  }
  return starts.firstOrNull?.tab;
}

/// The name of the destination [layout] opens on, for the settings that
/// show it; null when none can be a start.
String? startLabel(
  NavigationLayout layout, {
  Features features = const Features(),
}) {
  final start = startDestination(layout, features: features);
  for (final d in shellDestinations()) {
    if (d.tab == start) return d.label;
  }
  return null;
}

/// The bottom tab bar.
///
/// Shown by the tab shell only: an open note is a page, not a tab
/// (issue #73, item 1), so the bar no longer sits under it — going
/// anywhere else is back, and back lands where the note was opened
/// from.
final class ShellTabBar extends StatelessWidget {
  /// Creates the bar over [destinations] with [current] selected.
  const new({
    required this.destinations,
    required this.current,
    required this.onDestinationSelected,
    super.key,
  });

  /// The destinations shown, in order ([visibleDestinations]).
  final List<ShellDestination> destinations;

  /// The current tab. The shell does not show the bar while it is a
  /// hidden one (it is a page then); should it be, nothing is current
  /// and the first destination takes the selection the bar must have.
  final ShellTab current;

  /// Reports a tap; the shell decides what it means.
  final ValueChanged<ShellTab> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final index = destinations.indexWhere((d) => d.tab == current);
    return NavigationBar(
      key: const Key('shell-tabs'),
      selectedIndex: index < 0 ? 0 : index,
      onDestinationSelected: (i) => onDestinationSelected(destinations[i].tab),
      destinations: [
        for (final destination in destinations)
          NavigationDestination(
            key: Key('tab-${destination.name}'),
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
            label: destination.label,
          ),
      ],
    );
  }
}
