/// The wide layout's rail (#170, #1266): one rail for a pointer and a
/// thumb, the library at its head, then **New**, the places, and the trash
/// and Settings at its foot.
///
/// A pointer's items carry their names under the icons, as a thumb's always
/// did; a window too short for them gets icons alone and a narrower rail
/// ([RailMetrics]), and what still does not fit scrolls.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/sync/sync_service.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/rail/rail_actions.dart';
import 'package:niman/src/ui/rail/rail_item.dart';
import 'package:niman/src/ui/rail/rail_library_item.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';
import 'package:niman/src/ui/rail/rail_new_item.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tour/tour_steps.dart';
import 'package:niman/src/ui/tour/tour_targets.dart';

/// The rail over [destinations] with [current] selected.
final class ShellRail extends StatelessWidget {
  /// Creates the rail; the library item is [library]'s name, its sync dot
  /// [sync]'s, and what the items other than the places do is [actions].
  const new({
    required this.destinations,
    required this.current,
    required this.onDestinationSelected,
    this.actions = RailActions.none,
    this.library = '',
    this.sync,
    super.key,
  });

  /// The destinations shown, in order ([visibleDestinations]); Settings
  /// among them.
  final List<ShellDestination> destinations;

  /// The current tab; a hidden one leaves the rail with none selected.
  final ShellTab current;

  /// Reports a tap; the shell decides what it means.
  final ValueChanged<ShellTab> onDestinationSelected;

  /// What **New**, the trash and the library item do.
  final RailActions actions;

  /// The open library's name.
  final String library;

  /// The open library's sync, for the library item's corner.
  final SyncService? sync;

  /// A thumb's rail [height] tall that shows [items], the trash among them:
  /// the names where each place has the room for one, under its head. A 1280
  /// by 800 tablet, its system bars taken off, has to fit all eleven places.
  static RailMetrics _touchMetrics(double height, int items) {
    final each = (height - (8 + 48 + 8 + 56 + 8 + 8)) / items;
    return RailMetrics(
      touch: true,
      labelled: each >= RailMetrics.touchItemLeast,
      touchItem: math.min(each, RailMetrics.touchItemHeight),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final metrics = RailMetrics.of(
      theme,
      windowHeight: MediaQuery.sizeOf(context).height,
      destinations: destinations.length,
    );
    return Container(
      key: const Key('shell-rail'),
      width: metrics.width,
      color: theme.colorScheme.surfaceContainer,
      // What does not fit scrolls, rather than lose the trash and Settings
      // under the overflow (#849).
      child: metrics.touch
          ? LayoutBuilder(
              builder: (context, constraints) => _scrolled(
                _touchMetrics(constraints.maxHeight, destinations.length + 1),
              ),
            )
          : _scrolled(metrics),
    );
  }

  Widget _scrolled(RailMetrics metrics) => CustomScrollView(
    slivers: [
      SliverFillRemaining(hasScrollBody: false, child: _column(metrics)),
    ],
  );

  /// **New**, which the tour points at (#266) on the rail that does
  /// something: not on the one drawn to be looked at.
  Widget _newItem(RailMetrics metrics) {
    final item = RailNewItem(
      metrics: metrics,
      actions: actions,
      tooltip: tooltipWithKeys(
        AppStrings.actionNew,
        AppKeyMap.current.value.bindingOf(AppCommand.newNote),
      ),
    );
    return actions.isNone
        ? item
        : TourTarget(id: TourTargets.create, child: item);
  }

  Widget _column(RailMetrics metrics) {
    final settings = destinations.firstWhere((d) => d.tab == ShellTab.settings);
    final places = [
      for (final d in destinations)
        if (d != settings) d,
    ];
    final touch = metrics.touch;
    // A pointer's items sit [RailMetrics.gap] apart, a thumb's touch.
    Widget spaced(Widget item) => touch
        ? item
        : Padding(
            padding: const EdgeInsets.only(bottom: RailMetrics.gap),
            child: item,
          );
    Widget place(ShellDestination destination, {bool menu = true}) => spaced(
      RailItem(
        metrics: metrics,
        buttonKey: Key('rail-${destination.name}'),
        icon: destination.icon,
        selectedIcon: destination.selectedIcon,
        label: destination.label,
        tooltip: railTooltip(destination),
        selected: current == destination.tab,
        onPressed: (_) => onDestinationSelected(destination.tab),
        onMenu: switch (actions.onPlaceMenu) {
          final open? when menu => (context) => open(context, destination.tab),
          _ => null,
        },
      ),
    );
    final column = Column(
      crossAxisAlignment: touch
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        SizedBox(height: touch ? 8 : 6),
        spaced(
          TourTarget(
            id: TourTargets.library,
            child: RailLibraryItem(
              metrics: metrics,
              library: library,
              sync: sync,
              onPressed: actions.onLibraryMenu,
            ),
          ),
        ),
        if (touch) SizedBox(height: metrics.labelled ? 8 : 6),
        spaced(_newItem(metrics)),
        if (touch) const SizedBox(height: 8),
        for (final destination in places) place(destination),
        const Spacer(),
        spaced(
          RailItem(
            metrics: metrics,
            buttonKey: const Key('rail-trash'),
            icon: Icons.delete_outline,
            selectedIcon: Icons.delete,
            label: AppStrings.trashTitle,
            tooltip: AppStrings.trashTitle,
            onPressed: (_) => actions.onOpenTrash(),
          ),
        ),
        place(settings, menu: false),
        SizedBox(height: touch ? 8 : 2),
      ],
    );
    return touch
        ? column
        : Padding(
            padding: const EdgeInsets.only(left: RailMetrics.margin),
            child: column,
          );
  }
}
