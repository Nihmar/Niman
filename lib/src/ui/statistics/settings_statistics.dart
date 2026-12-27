import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/statistics/activity_goals_view.dart';
import 'package:niman/src/ui/statistics/statistics_labels.dart';
import 'package:niman/src/ui/strings.dart';

/// Settings → Library → Statistics (#1576): what the library records, a
/// switch each, the ones the page asks about, and its goals (#1578).
final class SettingsStatisticsScreen extends StatelessWidget {
  /// The area for [controller]'s library; [highlight] is the row the settings
  /// search landed on.
  const new({required this.controller, this.highlight, super.key});

  /// The session holding the settings.
  final LibrarySession controller;

  /// The row to flash, or null.
  final Key? highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final activity = controller.librarySettings.activity;
    return SettingsAreaShell(
      title: AppStrings.studyStatsTitle,
      controller: controller,
      library: true,
      highlight: highlight,
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          SettingsSection(AppStrings.statisticsRecorded),
          if (activity != null)
            ValueListenableBuilder(
              valueListenable: activity.rules,
              builder: (context, rules, _) {
                final on = rules.choice?.on ?? const <ActivityKind>{};
                return Column(
                  children: [
                    for (final kind in ActivityKind.values)
                      HighlightRow(
                        key: SettingsKeys.recorded(kind),
                        child: SettingsSwitchRow(
                          title: activityKindText(kind).$1,
                          description: activityKindText(kind).$2,
                          value: on.contains(kind),
                          onChanged: (value) => unawaited(
                            activity.choose(
                              value ? {...on, kind} : on.difference({kind}),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(AppStrings.statisticsAskPrivacy, style: muted),
          ),
          if (activity != null) ...[
            SettingsSection(AppStrings.statisticsGoals),
            GoalRows(
              activity: activity,
              features: controller.librarySettings.features.value,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(AppStrings.statisticsGoalsHint, style: muted),
            ),
          ],
        ],
      ),
    );
  }
}
