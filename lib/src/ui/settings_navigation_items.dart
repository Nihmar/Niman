/// The lines of the one list Settings → Navigation is: each section's title,
/// then its destinations, and where a line dropped among them lands.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/ui/navigation_sections.dart';
import 'package:niman/src/ui/shell_navigation.dart';

/// One line of the list.
@immutable
sealed class NavigationItem {
  const new();
}

/// The title of [section].
final class NavigationTitleItem extends NavigationItem {
  /// The title of [section].
  const new(this.section);

  /// The section it opens.
  final NavigationSection section;
}

/// The line that stands in an empty [section].
final class NavigationEmptyItem extends NavigationItem {
  /// The line of [section].
  const new(this.section);

  /// The section with nothing in it.
  final NavigationSection section;
}

/// A [destination] of [section].
final class NavigationPlaceItem extends NavigationItem {
  /// The row of [destination].
  const new(this.section, this.destination);

  /// Where it stands.
  final NavigationSection section;

  /// What it is.
  final ShellDestination destination;
}

/// The title over what has its feature off.
final class NavigationOffTitleItem extends NavigationItem {
  /// The title.
  const new();
}

/// A [destination] whose feature is off in the library.
final class NavigationOffItem extends NavigationItem {
  /// The row of [destination].
  const new(this.destination);

  /// What it is.
  final ShellDestination destination;
}

/// The lines of [sections], from top to bottom.
List<NavigationItem> navigationItems(NavigationSections sections) => [
  for (final section in NavigationSection.values) ...[
    NavigationTitleItem(section),
    if (sections[section].isEmpty) NavigationEmptyItem(section),
    for (final d in sections[section]) NavigationPlaceItem(section, d),
  ],
  if (sections.off.isNotEmpty) ...[
    const NavigationOffTitleItem(),
    for (final d in sections.off) NavigationOffItem(d),
  ],
];

/// Where the line at [from] of [items] lands when it is dropped at [to],
/// counted without it: the section whose title is the last above it, after
/// the destinations between the two. Above every title it is first in the
/// bar; below the ones whose feature is off, last among the hidden.
({NavigationSection section, int index}) navigationDrop(
  List<NavigationItem> items, {
  required int from,
  required int to,
}) {
  final above = [...items]..removeAt(from);
  var section = NavigationSection.values.first;
  var index = 0;
  for (final item in above.take(to)) {
    switch (item) {
      case NavigationTitleItem():
        section = item.section;
        index = 0;
      case NavigationPlaceItem():
        index++;
      case NavigationEmptyItem():
      case NavigationOffTitleItem():
      case NavigationOffItem():
        break;
    }
  }
  return (section: section, index: index);
}
