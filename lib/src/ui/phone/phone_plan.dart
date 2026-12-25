/// What the phone's bar and its More sheet get from a layout: one pure
/// function, read by the bar, by More and by the sections of Settings →
/// Navigation (`navigation_sections.dart`).
library;

import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/shell_navigation.dart';

/// The places the bar can hold, by name: the destinations that are somewhere to
/// be, rather than something done from one.
const Set<String> barPlaces = {
  'home',
  'files',
  'todo',
  'journal',
  'shelf',
  'study',
  'projects',
};

/// The quick note, which the bar holds only when the user puts it there.
const String quickNoteName = 'quicknote';

/// Whether the destination called [name] can stand in the bar at all: Search
/// has the magnifier on every place, and Settings is under More.
bool canStandInBar(String name) =>
    barPlaces.contains(name) || name == quickNoteName;

/// The most places the bar holds, More not counted.
const int maxBarPlaces = 4;

/// The phone's places, shared out.
typedef PhonePlan = ({List<ShellDestination> bar, List<ShellDestination> more});

/// The destinations [layout] shows, as the phone gets them, in its order.
///
/// - `bar`: the places named by [NavigationLayout.bar] that are shown, at
///   most [maxBarPlaces], not filled up. Without a choice, the first four
///   shown places. Files when that leaves nothing, so the bar is never only
///   More. The quick note is there when it is chosen, whether the rail shows
///   it or not.
/// - `more`: everything else shown, Settings among it.
///
/// What is in neither is hidden, or has its feature off; opened anyway, it is
/// a page with a back arrow, as what is under More is.
PhonePlan phonePlan(
  NavigationLayout layout, {
  Features features = const Features(),
}) {
  final placed = placedDestinations(layout, features: features);
  final chosen = layout.bar;
  bool stands(PlacedShellDestination place) {
    final name = place.destination.name;
    if (place.off) return false;
    if (chosen == null) return !place.hidden && barPlaces.contains(name);
    if (!chosen.contains(name)) return false;
    return name == quickNoteName || (!place.hidden && barPlaces.contains(name));
  }

  var bar = [
    for (final place in placed)
      if (stands(place)) place.destination,
  ].take(maxBarPlaces).toList();
  if (bar.isEmpty) bar = [destinationOf(ShellTab.files)];
  final names = {for (final d in bar) d.name};
  return (
    bar: bar,
    more: [
      for (final place in placed)
        if (!place.hidden &&
            !place.off &&
            !names.contains(place.destination.name))
          place.destination,
    ],
  );
}
