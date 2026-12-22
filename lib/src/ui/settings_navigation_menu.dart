/// The menu of a row of Settings → Navigation: the moves a drag makes, for
/// whoever cannot drag.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/navigation_refusal_text.dart';
import 'package:niman/src/ui/navigation_sections.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';

/// Shows the moves of [destination] in [layout], from its button: another
/// section, then up and down in its own. One that cannot be made is listed,
/// greyed, with why. Answers the layout the chosen one makes, or null.
Future<NavigationLayout?> showNavigationMenu(
  BuildContext button, {
  required NavigationLayout layout,
  required Features features,
  required ShellDestination destination,
}) {
  final name = destination.name;
  final sections = NavigationSections.of(layout, features: features);
  final from = sections.sectionOf(name);
  if (from == null) return Future.value();
  final rows = sections[from];
  final at = rows.indexWhere((d) => d.name == name);

  Widget row(String key, IconData icon, String label, NavigationMove? move) {
    final refused = move?.refused;
    final enabled = move != null && refused == null;
    return Builder(
      builder: (context) => ListTile(
        key: Key('navigation-move-$key'),
        enabled: enabled,
        leading: Icon(icon),
        title: Text(label),
        subtitle: refused == null
            ? null
            : Text(navigationRefusalText(refused, destination.label)),
        onTap: enabled ? () => Navigator.of(context).pop(move.layout) : null,
      ),
    );
  }

  NavigationMove to(NavigationSection section, {int? index}) => moveDestination(
    layout,
    name,
    to: section,
    index: index,
    features: features,
  );

  return showActionSheet<NavigationLayout>(
    button,
    sheetKey: const Key('navigation-menu'),
    title: destination.label,
    anchor: menuAnchorOf(button),
    items: (_) => [
      for (final section in NavigationSection.values)
        if (section != from)
          row(
            section.name,
            switch (section) {
              NavigationSection.bar => Icons.call_to_action_outlined,
              NavigationSection.more => Icons.more_horiz,
              NavigationSection.hidden => Icons.visibility_off_outlined,
            },
            switch (section) {
              NavigationSection.bar => AppStrings.navigationMoveToBar,
              NavigationSection.more => AppStrings.navigationMoveUnderMore,
              NavigationSection.hidden => AppStrings.homeTileHide,
            },
            to(section),
          ),
      row(
        'up',
        Icons.arrow_upward,
        AppStrings.kanbanMoveUp,
        at == 0 ? null : to(from, index: at - 1),
      ),
      row(
        'down',
        Icons.arrow_downward,
        AppStrings.kanbanMoveDown,
        at == rows.length - 1 ? null : to(from, index: at + 1),
      ),
    ],
  );
}
