import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/activity/activity_history.dart';
import 'package:niman/src/activity/activity_rules.dart';
import 'package:niman/src/activity/activity_totals.dart';
import 'package:niman/src/activity/file_activity.dart';
import 'package:niman/src/activity/library_activity.dart';
import 'package:niman/src/activity/statistics_period.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/week_start.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/statistics/activity_goals_view.dart';
import 'package:niman/src/ui/statistics/record_question.dart';
import 'package:niman/src/ui/statistics/statistics_bars.dart';
import 'package:niman/src/ui/statistics/statistics_header.dart';
import 'package:niman/src/ui/statistics/statistics_labels.dart';
import 'package:niman/src/ui/statistics/statistics_totals.dart';
import 'package:niman/src/ui/statistics/year_calendar.dart';
import 'package:niman/src/ui/strings.dart';

/// Counts what a library's files say.
typedef FileActivityReader = Future<FileActivity> Function(
  LibrarySession session,
  Features features,
);

/// The Statistics page (#1576): a week, a month or a year of what was done in
/// the library.
///
/// It counts when it comes on screen, and keeps the result until it comes back
/// or the app does. The first time it asks what may be recorded.
final class StatisticsView extends StatefulWidget {
  /// The page of [session]'s library; [tab] says which place is on screen and
  /// [isShown] whether this one is, beside the notes too.
  const new({
    required this.session,
    required this.tab,
    required this.isShown,
    this.readFiles = FileActivity.read,
    this.now = DateTime.now,
    super.key,
  });

  /// The open library.
  final LibrarySession session;

  /// The place on screen.
  final ValueListenable<ShellTab> tab;

  /// Whether the page is on screen, asked when [tab] changes.
  final bool Function() isShown;

  /// Counts the files; a test hands its own.
  final FileActivityReader readFiles;

  /// The clock.
  final DateTime Function() now;

  @override
  State<StatisticsView> createState() => _StatisticsViewState();
}

final class _StatisticsViewState extends State<StatisticsView> {
  static const AppLogger _log = AppLogger(name: 'statistics');

  late final LibraryActivity? _activity =
      widget.session.librarySettings.activity;
  late final ValueListenable<Features> _features =
      widget.session.librarySettings.features;
  late final AppLifecycleListener _life;

  StatisticsSpan _span = StatisticsSpan.year;

  /// A day of the stretch shown; null for the one that holds today, which
  /// goes on with it.
  DateTime? _at;

  /// What was counted; null until it has been.
  ActivityHistory? _history;

  /// The count last begun: one that ends after it is not the page's.
  int _counting = 0;

  bool _shown = false;
  bool _asking = false;

  ActivityRules get _rules => _activity?.rules.value ?? const ActivityRules();

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onResume: () {
        if (_shown) unawaited(_count());
      },
    );
    widget.tab.addListener(_placeChanged);
    _activity?.rules.addListener(_rulesChanged);
    _features.addListener(_featuresChanged);
    AppWeekStart.revision.addListener(_redraw);
    // The question needs the page to be up.
    WidgetsBinding.instance.addPostFrameCallback((_) => _placeChanged());
  }

  @override
  void didUpdateWidget(StatisticsView old) {
    super.didUpdateWidget(old);
    if (old.tab == widget.tab) return;
    old.tab.removeListener(_placeChanged);
    widget.tab.addListener(_placeChanged);
  }

  @override
  void dispose() {
    _life.dispose();
    widget.tab.removeListener(_placeChanged);
    _activity?.rules.removeListener(_rulesChanged);
    _features.removeListener(_featuresChanged);
    AppWeekStart.revision.removeListener(_redraw);
    super.dispose();
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  void _placeChanged() {
    if (!mounted) return;
    final shown = widget.isShown();
    if (shown == _shown) return;
    _shown = shown;
    if (!shown) return;
    unawaited(_count());
    _askFirst();
  }

  void _rulesChanged() {
    _redraw();
    // The settings of a library just opened may come after its page.
    if (_shown) _askFirst();
  }

  void _featuresChanged() {
    _redraw();
    if (_shown) unawaited(_count());
  }

  Future<void> _count() async {
    final counting = ++_counting;
    final ActivityHistory history;
    try {
      final (files, recorded) = await (
        widget.readFiles(widget.session, _features.value),
        _activity?.days() ?? Future.value(const <DateTime, ActivityTotals>{}),
      ).wait;
      history = ActivityHistory.of(files, recorded);
    } on Object catch (error) {
      // A file held by something else, a library that is closing: the page
      // keeps what it had, and counts again when it comes back.
      _log.warning('the statistics could not be counted: $error');
      return;
    }
    if (!mounted || counting != _counting) return;
    setState(() => _history = history);
  }

  /// Asks what to record, in a library that was never asked.
  void _askFirst() {
    if (_rules.enabled && _rules.choice == null) unawaited(_ask());
  }

  Future<void> _ask() async {
    final activity = _activity;
    if (activity == null || _asking) return;
    _asking = true;
    try {
      final kinds = await askWhatToRecord(
        context,
        choice: _rules.choice,
        features: _features.value,
      );
      if (kinds != null) await activity.choose(kinds);
    } finally {
      _asking = false;
    }
  }

  DateTime get _today =>
      JournalSettings(dayStartHour: _rules.dayStartHour).today(widget.now());

  StatisticsPeriod _period(StatisticsSpan span, DateTime day) =>
      StatisticsPeriod.of(span, day, firstDayIndex: AppWeekStart.firstDayIndex);

  void _show(StatisticsSpan span, DateTime day) => setState(() {
    _span = span;
    // Back on today's stretch, the page follows today again.
    _at = _period(span, day).holds(_today) ? null : day;
  });

  @override
  Widget build(BuildContext context) {
    final today = _today;
    final period = _period(_span, _at ?? today);
    final history = _history;
    final first = history?.first;
    return ListView(
      key: const Key('statistics-page'),
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatisticsHeader(
                  title: isWideShell(context),
                  period: period,
                  // From a year gone by to its last month and week, from
                  // today's to today's.
                  onSpan: (span) =>
                      _show(span, period.holds(today) ? today : period.last),
                  onPrevious: first != null && first.isBefore(period.start)
                      ? () => _show(_span, period.previous.start)
                      : null,
                  onNext: period.end.isAfter(today)
                      ? null
                      : () => _show(_span, period.next.start),
                  onGoals: switch (_activity) {
                    null => null,
                    final activity => () => unawaited(
                      showGoals(
                        context,
                        activity: activity,
                        features: _features.value,
                      ),
                    ),
                  },
                  onRecorded: _activity == null
                      ? null
                      : () => unawaited(_ask()),
                ),
                const SizedBox(height: 24),
                if (history != null) ..._counted(context, history, period),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _counted(
    BuildContext context,
    ActivityHistory history,
    StatisticsPeriod period,
  ) {
    final theme = Theme.of(context);
    final shown = shownStatistics(_features.value, _rules, history);
    final since = {
      for (final statistic in shown)
        if (statistic.kind case final kind?)
          statistic: ?_rules.choice?.since[kind],
    };
    return [
      StatisticsTotals(
        totals: {
          for (final statistic in shown)
            statistic: history.total(statistic, period.start, period.end),
        },
        since: since,
      ),
      for (final goal in goalsOf(
        period,
        rules: _rules,
        history: history,
        shown: shown,
        today: _today,
      )) ...[
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: GoalBar(goal, day: period.start),
          ),
        ),
      ],
      const SizedBox(height: 24),
      if (period.span == StatisticsSpan.year) ...[
        YearCalendar(
          history: history,
          year: period,
          shown: shown,
          today: _today,
        ),
        const SizedBox(height: 24),
      ],
      StatisticsBars(
        history: history,
        period: period,
        shown: shown,
        since: since,
        today: _today,
      ),
      const SizedBox(height: 16),
      Text(
        [
          AppStrings.statisticsFromFiles,
          if (shown.any((statistic) => statistic.kind != null))
            AppStrings.statisticsFromRecord,
        ].join(' '),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    ];
  }
}
