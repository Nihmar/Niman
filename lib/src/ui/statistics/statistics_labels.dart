/// The names of the Statistics page's numbers, how they are written, and the
/// feature each belongs to (#1576).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/activity/activity_history.dart';
import 'package:niman/src/activity/activity_rules.dart';
import 'package:niman/src/activity/statistic.dart';
import 'package:niman/src/activity/statistics_period.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/ui/date_text.dart';
import 'package:niman/src/ui/strings.dart';

/// What [statistic] is called.
String statisticLabel(Statistic statistic) => switch (statistic) {
  Statistic.tasks => AppStrings.statisticsTasks,
  Statistic.journal => AppStrings.statisticsJournal,
  Statistic.books => AppStrings.statisticsBooks,
  Statistic.reading => AppStrings.statisticsReading,
  Statistic.study => AppStrings.statisticsStudy,
  Statistic.cards => AppStrings.statisticsCards,
  Statistic.words => AppStrings.statisticsWords,
  Statistic.notes => AppStrings.statisticsNotes,
};

/// [count] of [statistic] as it is read: `2,140`, `42 min`, `1 h 20 min`,
/// `96 h`. From ten hours up the minutes say nothing.
String statisticValue(BuildContext context, Statistic statistic, int count) {
  if (!statistic.isTime) {
    return MaterialLocalizations.of(context).formatDecimal(count);
  }
  final (hours, minutes) = (count ~/ 60, count % 60);
  if (hours == 0) return AppStrings.flashcardsMinutes(minutes);
  final whole = AppStrings.statisticsHours(hours);
  return hours >= 10 || minutes == 0
      ? whole
      : '$whole ${AppStrings.flashcardsMinutes(minutes)}';
}

/// What a switch of the recording is called, and what it records.
(String, String) activityKindText(ActivityKind kind) => switch (kind) {
  ActivityKind.reading => (
    AppStrings.statisticsReading,
    AppStrings.statisticsReadingHint,
  ),
  ActivityKind.study => (AppStrings.tabStudy, AppStrings.statisticsStudyHint),
  ActivityKind.words => (
    AppStrings.statisticsWords,
    AppStrings.statisticsWordsHint,
  ),
};

/// Whether the library has anything to record [kind] of: with the readers off
/// nothing is read in Niman.
bool activityKindOffered(ActivityKind kind, Features features) =>
    switch (kind) {
      ActivityKind.reading => features.isOn(LibraryFeature.readers),
      ActivityKind.study => features.isOn(LibraryFeature.kindFlashcards),
      ActivityKind.words => true,
    };

/// The numbers the page shows: the ones of a feature that is on, and among
/// those the record keeps, the ones it is let keep or has kept already.
Set<Statistic> shownStatistics(
  Features features,
  ActivityRules rules,
  ActivityHistory history,
) => {
  for (final statistic in Statistic.values)
    if (switch (statistic) {
          Statistic.tasks => features.isOn(LibraryFeature.todo),
          Statistic.journal => features.isOn(LibraryFeature.journal),
          Statistic.books => features.isOn(LibraryFeature.readers),
          _ => activityKindOffered(statistic.kind!, features),
        } &&
        (statistic.kind == null ||
            rules.records(statistic.kind!) ||
            history.has(statistic)))
      statistic,
};

/// What [period] is called: `2026`, `December 2026`, `Dec 21 – Dec 27, 2026`.
String periodLabel(BuildContext context, StatisticsPeriod period) {
  final words = MaterialLocalizations.of(context);
  return switch (period.span) {
    StatisticsSpan.year => words.formatYear(period.start),
    StatisticsSpan.month => words.formatMonthYear(period.start),
    StatisticsSpan.week =>
      '${words.formatShortMonthDay(period.start)} – '
          '${words.formatShortDate(period.last)}',
  };
}

/// What the bar of [part] is called in a [span]: a month's name, a week's
/// days of the month, a day.
String partLabel(StatisticsSpan span, DayRange part) {
  final (:start, :end) = part;
  switch (span) {
    case StatisticsSpan.year:
      return AppStrings.monthNamesShort[start.month - 1];
    case StatisticsSpan.week:
      return dateText(start, weekday: true, month: false);
    case StatisticsSpan.month:
      final last = DateTime(end.year, end.month, end.day - 1).day;
      return last == start.day ? '$last' : '${start.day}–$last';
  }
}
