/// The Navigation area's "Phone bar" group: which places stand in the phone's
/// bar and which are under More. Each place and the quick note is in or out,
/// four at most, and the order is the list's above.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/app_switch.dart';
import 'package:niman/src/ui/phone/phone_plan.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/strings.dart';

/// The group of switches.
final class SettingsPhoneBar extends StatelessWidget {
  /// The group for [layout], [onChanged] told the layout the user left.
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

  /// Hears the layout with the bar changed.
  final ValueChanged<NavigationLayout> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inBar = {
      for (final d in phonePlan(layout, features: features).bar) d.name,
    };
    return HighlightRow(
      key: SettingsKeys.navigationPhoneBar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              AppStrings.navigationPhoneBar,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              AppStrings.navigationPhoneBarHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final d in barChoices(layout, features: features))
            ListTile(
              key: Key('phone-bar-row-${d.name}'),
              leading: Icon(d.icon),
              title: Text(d.label),
              trailing: AppSwitch(
                key: Key('phone-bar-switch-${d.name}'),
                value: inBar.contains(d.name),
                // Four at most, and one at least: the bar is never only More.
                onChanged: inBar.contains(d.name)
                    ? inBar.length <= 1
                          ? null
                          : (_) => onChanged(
                              withBarPlace(
                                layout,
                                d.name,
                                inBar: false,
                                features: features,
                              ),
                            )
                    : inBar.length >= maxBarPlaces
                    ? null
                    : (_) => onChanged(
                        withBarPlace(
                          layout,
                          d.name,
                          inBar: true,
                          features: features,
                        ),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}
