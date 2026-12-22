/// The navigation as Settings → Navigation shows it: each destination once,
/// in the phone's bar, under More or hidden, and what moving one makes of the
/// library's [NavigationLayout].
///
/// The page, its menu and the rail's *Hide from the rail* all write through
/// [moveDestination], so a move means the same wherever it is asked.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/phone/phone_plan.dart';
import 'package:niman/src/ui/shell_navigation.dart';

/// Where a destination ends up.
enum NavigationSection {
  /// A place of the phone's bar.
  bar,

  /// A tile of the phone's More sheet.
  more,

  /// In neither, and not on the rail; the command palette still opens it.
  hidden,
}

/// Why a move is refused.
enum NavigationRefusal {
  /// The bar holds [maxBarPlaces] already.
  barFull,

  /// The bar would be left with nothing.
  lastInBar,

  /// Search and Settings cannot stand in the bar.
  notInBar,

  /// Settings cannot be hidden.
  alwaysShown,
}

/// What a move gives: the layout it makes, or the one it was asked of when it
/// changes nothing or is refused.
typedef NavigationMove = ({
  NavigationLayout layout,
  NavigationRefusal? refused,
});

/// The destinations of a layout, shared out among the sections.
@immutable
final class NavigationSections {
  const new _({
    required this.bar,
    required this.more,
    required this.hidden,
    required this.off,
  });

  /// The sections of [layout]: what the bar and the More sheet show, then
  /// what neither does.
  factory of(NavigationLayout layout, {Features features = const Features()}) {
    final plan = phonePlan(layout, features: features);
    final shown = {
      for (final d in plan.bar) d.name,
      for (final d in plan.more) d.name,
    };
    final placed = placedDestinations(layout, features: features);
    return NavigationSections._(
      bar: plan.bar,
      more: plan.more,
      hidden: [
        for (final p in placed)
          if (!p.off && !shown.contains(p.destination.name)) p.destination,
      ],
      off: [
        for (final p in placed)
          if (p.off) p.destination,
      ],
    );
  }

  /// The places in the phone's bar.
  final List<ShellDestination> bar;

  /// What the More sheet shows, Settings included.
  final List<ShellDestination> more;

  /// What neither shows.
  final List<ShellDestination> hidden;

  /// What has its feature off in the library: in no section, and nothing is
  /// written for it.
  final List<ShellDestination> off;

  /// The destinations of [section], in order.
  List<ShellDestination> operator [](NavigationSection section) =>
      switch (section) {
        NavigationSection.bar => bar,
        NavigationSection.more => more,
        NavigationSection.hidden => hidden,
      };

  /// The section that holds the destination called [name]; null for one whose
  /// feature is off, and for a name this build does not know.
  NavigationSection? sectionOf(String name) {
    for (final section in NavigationSection.values) {
      if (this[section].any((d) => d.name == name)) return section;
    }
    return null;
  }
}

/// [layout] with the destination called [name] moved to [to], at [index] of
/// that section counted without it.
///
/// Without an [index] a place goes last in the bar, first among the hidden,
/// and under More nearest to where it was: first from the bar, last — before
/// Settings, when that closes the section — from the hidden.
///
/// The order written is the sections one after the other, so the page, the
/// bar, More and the rail read the same from top to bottom. The bar is
/// written as the names in it, or not at all when the default rule gives the
/// same ones: no other place moves into it by itself.
NavigationMove moveDestination(
  NavigationLayout layout,
  String name, {
  required NavigationSection to,
  int? index,
  Features features = const Features(),
}) {
  final sections = NavigationSections.of(layout, features: features);
  final from = sections.sectionOf(name);
  if (from == null) return (layout: layout, refused: null);
  final refused = _refusal(sections, name, from: from, to: to);
  if (refused != null) return (layout: layout, refused: refused);

  final names = {
    for (final section in NavigationSection.values)
      section: [for (final d in sections[section]) d.name],
  };
  final was = names[from]!.indexOf(name);
  names[from]!.removeAt(was);
  final target = names[to]!;
  final at = (index ?? (from == to ? was : _landing(target, from, to))).clamp(
    0,
    target.length,
  );
  if (from == to && at == was) return (layout: layout, refused: null);
  target.insert(at, name);

  final placed = placedDestinations(layout, features: features);
  final bar = names[NavigationSection.bar]!;
  final hidden = names[NavigationSection.hidden]!.toSet();
  for (final p in placed) {
    final other = p.destination.name;
    // What its feature leaves out keeps the choice it had, and so does a
    // quick note that is in the bar and not on the rail, until it is moved.
    if (p.hidden &&
        (p.off ||
            (other == quickNoteName && other != name && bar.contains(other)))) {
      hidden.add(other);
    }
  }
  final next = layout.keep([
    for (final n in _order(placed, names, moved: name))
      (name: n, hidden: hidden.contains(n)),
  ]);
  return (
    layout: next.withBar(_bar(next, bar, sections, features)),
    refused: null,
  );
}

NavigationRefusal? _refusal(
  NavigationSections sections,
  String name, {
  required NavigationSection from,
  required NavigationSection to,
}) {
  if (from == to) return null;
  if (to == NavigationSection.bar) {
    if (!canStandInBar(name)) return NavigationRefusal.notInBar;
    if (sections.bar.length >= maxBarPlaces) return NavigationRefusal.barFull;
  }
  if (to == NavigationSection.hidden && lockedDestinations.contains(name)) {
    return NavigationRefusal.alwaysShown;
  }
  if (from == NavigationSection.bar && sections.bar.length == 1) {
    return NavigationRefusal.lastInBar;
  }
  return null;
}

/// Where a place lands in [target], coming from [from] with no index.
int _landing(
  List<String> target,
  NavigationSection from,
  NavigationSection to,
) => switch (to) {
  NavigationSection.bar => target.length,
  NavigationSection.hidden => 0,
  NavigationSection.more when from == NavigationSection.bar => 0,
  NavigationSection.more =>
    target.isNotEmpty && lockedDestinations.contains(target.last)
        ? target.length - 1
        : target.length,
};

/// The sections one after the other, with what has its feature off after the
/// destination it followed: the nearest before it that has not [moved].
List<String> _order(
  List<PlacedShellDestination> placed,
  Map<NavigationSection, List<String>> names, {
  required String moved,
}) {
  final order = [
    for (final section in NavigationSection.values) ...names[section]!,
  ];
  String? before;
  for (final p in placed) {
    final name = p.destination.name;
    if (name == moved) continue;
    if (p.off) {
      order.insert(before == null ? 0 : order.indexOf(before) + 1, name);
    }
    before = name;
  }
  return order;
}

/// The choice of the bar to keep with [next]: null when the default is what
/// [bar] holds. The names of the choice that this build does not know, and the
/// ones whose feature is off, stay in it.
List<String>? _bar(
  NavigationLayout next,
  List<String> bar,
  NavigationSections before,
  Features features,
) {
  final known = {for (final d in shellDestinations()) d.name};
  final off = {for (final d in before.off) d.name};
  final kept = [
    for (final name in next.bar ?? const <String>[])
      if (!known.contains(name) || off.contains(name)) name,
  ];
  if (kept.isNotEmpty) return [...bar, ...kept];
  final byDefault = phonePlan(next.withBar(null), features: features).bar;
  return listEquals([for (final d in byDefault) d.name], bar) ? null : bar;
}
