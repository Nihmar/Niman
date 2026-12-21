/// What the phone's bar and its More sheet get from a layout: one pure
/// function, read by the bar, by More and by the settings that choose the bar.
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
};

/// The quick note, which the bar holds only when the user puts it there.
const String quickNoteName = 'quicknote';

/// The most places the bar holds, More not counted.
const int maxBarPlaces = 4;

/// The phone's places, shared out.
typedef PhonePlan = ({List<ShellDestination> bar, List<ShellDestination> more});

/// The destinations [layout] shows, as the phone gets them, in its order.
///
/// - `bar`: the places named by [NavigationLayout.bar] that are shown, at
///   most [maxBarPlaces], not filled up. Without a choice, the first four
///   shown places. Files when that leaves nothing, so the bar is never only
///   More.
/// - `more`: the shown places the bar does not hold.
///
/// What is in neither — Search, Settings, the quick note, a hidden place —
/// opens as a page with a back arrow.
PhonePlan phonePlan(
  NavigationLayout layout, {
  Features features = const Features(),
}) {
  final shown = _offered(layout, features);
  final chosen = layout.bar;
  var bar = [
    for (final d in shown)
      if (chosen == null
          ? barPlaces.contains(d.name)
          : chosen.contains(d.name) &&
                (barPlaces.contains(d.name) || d.name == quickNoteName))
        d,
  ].take(maxBarPlaces).toList();
  if (bar.isEmpty) bar = [destinationOf(ShellTab.files)];
  return (
    bar: bar,
    more: [
      for (final d in shown)
        if (barPlaces.contains(d.name) && !bar.contains(d)) d,
    ],
  );
}

/// The places the settings offer for the bar: every shown place, and the quick
/// note, in the layout's order.
List<ShellDestination> barChoices(
  NavigationLayout layout, {
  Features features = const Features(),
}) => [
  for (final d in _offered(layout, features))
    if (barPlaces.contains(d.name) || d.name == quickNoteName) d,
];

/// The shown destinations, and the quick note whether it is shown or not: the
/// rail leaves it out until it is turned on, and the bar has a choice of its
/// own for it.
List<ShellDestination> _offered(NavigationLayout layout, Features features) => [
  for (final placed in placedDestinations(layout, features: features))
    if (!placed.off &&
        (!placed.hidden || placed.destination.name == quickNoteName))
      placed.destination,
];

/// [layout] with [name] in the phone's bar, or out of it. Putting a fifth in
/// changes nothing. A choice that is the default one is kept as none.
NavigationLayout withBarPlace(
  NavigationLayout layout,
  String name, {
  required bool inBar,
  Features features = const Features(),
}) {
  final current = [
    for (final d in phonePlan(layout, features: features).bar) d.name,
  ];
  if (inBar == current.contains(name)) return layout;
  if (inBar && current.length >= maxBarPlaces) return layout;
  // The stored choice is the base, so a name this build does not know, or
  // one hidden for now, keeps its place in it.
  final base = layout.bar ?? current;
  final next = inBar
      ? [...base, name]
      : [
          for (final n in base)
            if (n != name) n,
        ];
  final byDefault = layout.withBar(null);
  final defaults = [
    for (final d in phonePlan(byDefault, features: features).bar) d.name,
  ];
  final shown = [
    for (final d in barChoices(layout, features: features))
      if (next.contains(d.name)) d.name,
  ];
  return layout.withBar(
    shown.length == defaults.length &&
            shown.every(defaults.contains) &&
            next.every(shown.contains)
        ? null
        : next,
  );
}
