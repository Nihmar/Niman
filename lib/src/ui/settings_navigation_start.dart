/// *Opens on* in Settings → Navigation (#706): the destination the app opens
/// on, among the shown ones that can be.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';

/// The row; a chosen start hidden since says which took its place.
final class SettingsNavigationStart extends StatelessWidget {
  /// The start of [layout], [onChanged] told the layout with another.
  const new({
    required this.layout,
    required this.features,
    required this.onChanged,
    super.key,
  });

  /// The layout being edited.
  final NavigationLayout layout;

  /// The library's features.
  final Features features;

  /// Hears the layout with the start changed.
  final ValueChanged<NavigationLayout> onChanged;

  /// The label of the start chosen, when it is not the one in use.
  String? _hiddenStart(ShellTab? start) {
    for (final d in shellDestinations()) {
      if (d.name == layout.start && d.tab != start) return d.label;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final starts = startDestinations(layout, features: features);
    final start = startDestination(layout, features: features);
    String nameOf(ShellTab tab) => starts.firstWhere((d) => d.tab == tab).name;
    return ListTile(
      title: Text(AppStrings.navigationStart),
      subtitle: switch ((
        _hiddenStart(start),
        startLabel(layout, features: features),
      )) {
        (final hidden?, final shown?) => Text(
          AppStrings.navigationStartHidden(hidden, shown),
        ),
        _ => null,
      },
      trailing: start == null
          ? null
          : MenuChoiceButton<ShellTab>(
              key: const Key('navigation-start'),
              value: start,
              options: [for (final d in starts) (d.tab, d.label)],
              itemKey: (tab) => Key('navigation-start-${nameOf(tab)}'),
              // Files is the start a layout without one has.
              onChanged: (tab) => onChanged(
                layout.withStart(tab == ShellTab.files ? null : nameOf(tab)),
              ),
            ),
    );
  }
}
