/// The holiday decorations' rows in Look and reading, and the page of days.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/holidays/holiday_dates.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/date_text.dart';
import 'package:niman/src/ui/holidays/holiday_decorations.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_rows.dart';
import 'package:niman/src/ui/settings_rows_section.dart';
import 'package:niman/src/ui/strings.dart';

/// How many of the days are decorated.
String holidayDaysValue() {
  final choices = HolidayDecorations.kept;
  final on = Holiday.values.where(
    (holiday) => choices.isOn(holiday, AppLanguages.resolved),
  );
  return AppStrings.holidaysDaysValue(on.length, Holiday.values.length);
}

/// Whether the Home is decorated, whether the drawings move, and on which days.
final class HolidaySettingsSection extends StatelessWidget {
  /// The section, whose page of days opens over [controller]'s library.
  const new({required this.controller, super.key});

  /// The session the settings are of.
  final LibrarySession controller;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: HolidayDecorations.choices,
    builder: (context, _, _) {
      final choices = HolidayDecorations.kept;
      return SettingsRowsSection(
        title: AppStrings.holidaysTitle,
        scope: SettingsScope.device,
        rows: [
          HighlightRow(
            key: SettingsKeys.holidays,
            child: SettingsSwitchRow(
              title: AppStrings.holidaysShownTitle,
              description: AppStrings.holidaysShownSubtitle,
              value: choices.shown,
              onChanged: (on) => unawaited(
                HolidayDecorations.keep(choices.copyWith(shown: on)),
              ),
            ),
          ),
          HighlightRow(
            key: SettingsKeys.holidayMotion,
            child: SettingsSwitchRow(
              title: AppStrings.holidaysMotionTitle,
              description: AppStrings.holidaysMotionSubtitle,
              value: choices.motion,
              onChanged: (on) => unawaited(
                HolidayDecorations.keep(choices.copyWith(motion: on)),
              ),
            ),
          ),
          HighlightRow(
            key: SettingsKeys.holidayDays,
            child: SettingsValueRow(
              title: AppStrings.holidaysDaysTitle,
              subtitle: AppStrings.holidaysDaysSubtitle,
              value: holidayDaysValue(),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) =>
                      HolidayDaysScreen(controller: controller),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// The days, each with its switch and the next time it comes: everyone's, the
/// ones of the language in use, and the others'.
final class HolidayDaysScreen extends StatelessWidget {
  /// The page, over [controller]'s library.
  const new({required this.controller, super.key});

  /// The session the settings are of.
  final LibrarySession controller;

  @override
  Widget build(BuildContext context) {
    final language = AppLanguages.resolved;
    bool mine(Holiday holiday) =>
        holiday.languages?.contains(language) ?? false;
    final groups = {
      AppStrings.holidaysForEveryone: Holiday.values.where(
        (holiday) => holiday.languages == null,
      ),
      AppStrings.holidaysForLanguage: Holiday.values.where(mine),
      AppStrings.holidaysOthers: Holiday.values.where(
        (holiday) => holiday.languages != null && !mine(holiday),
      ),
    };
    return SettingsAreaShell(
      title: AppStrings.holidaysDaysTitle,
      controller: controller,
      library: true,
      body: ValueListenableBuilder(
        valueListenable: HolidayDecorations.choices,
        builder: (context, _, _) => ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            for (final MapEntry(key: title, value: days) in groups.entries)
              if (days.isNotEmpty) ...[
                SettingsSection(title),
                for (final holiday in days) _row(holiday, language),
              ],
          ],
        ),
      ),
    );
  }

  Widget _row(Holiday holiday, AppLanguage language) {
    final choices = HolidayDecorations.kept;
    return SettingsSwitchRow(
      key: Key('holiday-${holiday.id}'),
      title: AppStrings.holidayName(holiday),
      description: _when(holiday, language),
      value: choices.isOn(holiday, language),
      onChanged: (on) =>
          unawaited(HolidayDecorations.keep(choices.withDay(holiday, on: on))),
    );
  }

  /// When [holiday] comes next, or null past the end of its table.
  static String? _when(Holiday holiday, AppLanguage language) {
    final span = nextHolidaySpan(holiday, language, HolidayDecorations.now());
    if (span == null) return null;
    final (holiday: _, :first, :last, day: _) = span;
    return first == last
        ? dateText(first)
        : '${dateText(first)} – ${dateText(last)}';
  }
}
