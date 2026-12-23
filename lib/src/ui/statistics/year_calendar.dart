import 'package:flutter/material.dart';
import 'package:niman/src/activity/activity_history.dart';
import 'package:niman/src/activity/statistic.dart';
import 'package:niman/src/activity/statistics_period.dart';
import 'package:niman/src/ui/statistics/statistics_labels.dart';
import 'package:niman/src/ui/statistics/year_calendar_painter.dart';
import 'package:niman/src/ui/strings.dart';

/// The days of a year, a column a week, fuller where more kinds of thing were
/// done (#1576). A day pointed at or tapped says what it holds underneath; a
/// screen reader has a line for each month.
final class YearCalendar extends StatefulWidget {
  /// The calendar of [year], counting [shown], up to [today].
  const new({
    required this.history,
    required this.year,
    required this.shown,
    required this.today,
    super.key,
  });

  /// What is counted.
  final ActivityHistory history;

  /// The year shown.
  final StatisticsPeriod year;

  /// The numbers of the page.
  final Set<Statistic> shown;

  /// The day it is.
  final DateTime today;

  @override
  State<YearCalendar> createState() => _YearCalendarState();
}

final class _YearCalendarState extends State<YearCalendar> {
  final ScrollController _scroll = ScrollController();

  DateTime? _tapped;
  DateTime? _pointed;

  /// The year the scroll was last put in place for.
  int? _placed;

  @override
  void didUpdateWidget(YearCalendar old) {
    super.didUpdateWidget(old);
    if (old.year != widget.year) _tapped = _pointed = null;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Where the year does not fit, it opens on today, a past one on its start.
  void _place(YearShape shape) {
    final year = widget.year.start.year;
    if (_placed == year) return;
    _placed = year;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final at = _scroll.position;
      final wanted = widget.year.holds(widget.today)
          ? shape.cellOf(widget.today).right - at.viewportDimension
          : 0.0;
      at.jumpTo(wanted.clamp(0.0, at.maxScrollExtent));
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final months = theme.textTheme.bodySmall!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final shape = YearShape(
          year: widget.year.start.year,
          firstDayIndex: widget.year.firstDayIndex,
          room: box.maxWidth,
          head: scaler.scale(months.fontSize ?? 12) * 1.7,
        );
        _place(shape);
        final day = _pointed ?? _tapped;
        DateTime? at(Offset spot) {
          final day = shape.dayAt(spot);
          return day == null || day.isAfter(widget.today) ? null : day;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              child: MouseRegion(
                onHover: (event) {
                  final day = at(event.localPosition);
                  if (day != _pointed) setState(() => _pointed = day);
                },
                onExit: (_) => setState(() => _pointed = null),
                child: GestureDetector(
                  onTapUp: (details) =>
                      setState(() => _tapped = at(details.localPosition)),
                  child: CustomPaint(
                    key: const Key('statistics-year'),
                    size: shape.size,
                    painter: YearCalendarPainter(
                      shape: shape,
                      kinds: _kinds,
                      today: widget.today,
                      marked: day,
                      steps: activitySteps(theme.colorScheme),
                      mark: theme.colorScheme.onSurface,
                      months: AppStrings.monthNamesShort,
                      monthStyle: months,
                      scaler: scaler,
                      direction: Directionality.of(context),
                      spoken: _spoken(context),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    day == null
                        ? AppStrings.statisticsActiveDays(
                            _active(widget.year.start, widget.year.end),
                          )
                        : _said(context, day),
                    key: const Key('statistics-day'),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(width: 16),
                _Legend(style: months),
              ],
            ),
          ],
        );
      },
    );
  }

  int _kinds(DateTime day) => widget.history.kindsOn(day, among: widget.shown);

  int _active(DateTime start, DateTime end) =>
      widget.history.activeDays(start, end, among: widget.shown);

  /// Each month and its active days: the calendar for who cannot see it.
  List<String> _spoken(BuildContext context) {
    final words = MaterialLocalizations.of(context);
    return [
      for (final (:start, :end) in widget.year.parts)
        [
          words.formatMonthYear(start),
          AppStrings.statisticsActiveDays(_active(start, end)),
        ].join('. '),
    ];
  }

  String _said(BuildContext context, DateTime day) {
    final done = [
      for (final statistic in widget.shown)
        if (widget.history.on(day, statistic) case final count when count > 0)
          [
            statisticLabel(statistic),
            statisticValue(context, statistic, count),
          ].join(': '),
    ];
    final said = done.isEmpty ? AppStrings.statisticsNothing : done.join(' · ');
    return '${MaterialLocalizations.of(context).formatMediumDate(day)} — $said';
  }
}

/// *Less*, the steps, *More*.
final class _Legend extends StatelessWidget {
  const new({required this.style});

  final TextStyle style;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppStrings.statisticsLess, style: style),
        const SizedBox(width: 6),
        for (final step in activitySteps(Theme.of(context).colorScheme))
          Container(
            width: 12,
            height: 12,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              color: step,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        const SizedBox(width: 6),
        Text(AppStrings.statisticsMore, style: style),
      ],
    ),
  );
}
