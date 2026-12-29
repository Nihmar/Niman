/// Picks a day of a story (#1595): the year typed, the month from its
/// calendar's and the day from the days it has, in any calendar
/// of the project. What it answers is always the main calendar's day.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/projects/story/story_text.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for a day, starting from [initial] or from one the project is about;
/// null when it was given up.
///
/// [calendars] are the ways to read it: the first is the main one, unless
/// [reading] is another to start in. [onNewCalendar] makes one, once the dialog
/// is closed.
Future<StoryDate?> showStoryDateDialog(
  BuildContext context, {
  required String title,
  required ProjectCalendars calendars,
  StoryDate? initial,
  StoryCalendar? reading,
  VoidCallback? onNewCalendar,
}) async {
  var make = false;
  final picked = await showDialog<StoryDate>(
    context: context,
    builder: (context) => _StoryDateDialog(
      title: title,
      calendars: calendars,
      initial: initial,
      reading: reading,
      onNewCalendar: onNewCalendar == null
          ? null
          : () {
              make = true;
              Navigator.pop(context);
            },
    ),
  );
  if (make) onNewCalendar!();
  return picked;
}

final class _StoryDateDialog extends StatefulWidget {
  const new({
    required this.title,
    required this.calendars,
    required this.initial,
    required this.reading,
    required this.onNewCalendar,
  });

  final String title;
  final ProjectCalendars calendars;
  final StoryDate? initial;
  final StoryCalendar? reading;
  final VoidCallback? onNewCalendar;

  @override
  State<_StoryDateDialog> createState() => _StoryDateDialogState();
}

final class _StoryDateDialogState extends State<_StoryDateDialog> {
  late StoryCalendar _calendar = widget.reading ?? widget.calendars.main;

  /// The day picked, of [_calendar]. One of the note's that no calendar has
  /// starts from the first day there is.
  late StoryDate _date = _start();
  late final TextEditingController _year = TextEditingController(
    text: '${_date.year}',
  );
  late final TextEditingController _time = TextEditingController(
    text: _date.time,
  );

  StoryDate _start() {
    final now = DateTime.now();
    final main = widget.calendars.main;
    final from =
        widget.initial ??
        widget.calendars.near?.at(null) ??
        (main.isReal
            ? StoryDate(now.year, now.month, now.day)
            : const StoryDate(1, 1, 1));
    return widget.calendars.inCalendar(from, _calendar) ??
        StoryDate(from.year, 1, 1, minutes: from.minutes);
  }

  @override
  void dispose() {
    _year.dispose();
    _time.dispose();
    super.dispose();
  }

  /// Goes to [month] of [year], on the day there is nearest to the one picked.
  void _goTo(int year, int month, {bool typed = false}) {
    final months = _calendar.monthCount;
    final to = month < 1
        ? (year - 1, months)
        : month > months
        ? (year + 1, 1)
        : (year, month);
    final days = _calendar.daysIn(to.$1, to.$2);
    setState(() {
      _date = StoryDate(
        to.$1,
        to.$2,
        _date.day > days ? days : _date.day,
        minutes: _date.minutes,
      );
      if (!typed) _year.text = '${_date.year}';
    });
  }

  void _read(StoryCalendar calendar) {
    final day = widget.calendars.fromCalendar(_date, _calendar);
    final there = day == null
        ? null
        : widget.calendars.inCalendar(day, calendar);
    setState(() {
      _calendar = calendar;
      _date = there ?? StoryDate(_date.year, 1, 1, minutes: _date.minutes);
      _year.text = '${_date.year}';
    });
  }

  static final RegExp _clock = RegExp(r'^(\d{1,2})[:.](\d{2})$');

  /// The minutes typed; null for none, and -1 for what is no time.
  int? get _minutes {
    final text = _time.text.trim();
    if (text.isEmpty) return null;
    final match = _clock.firstMatch(text);
    if (match == null) return -1;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    return hour > 23 || minute > 59 ? -1 : hour * 60 + minute;
  }

  StoryDate? get _answer {
    final minutes = _minutes;
    // A year there is no going to is not the one of [_date].
    if (minutes == -1 || int.tryParse(_year.text.trim()) != _date.year) {
      return null;
    }
    return widget.calendars.fromCalendar(_date.at(minutes), _calendar);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final answer = _answer;
    final calendars = widget.calendars.all;
    return AlertDialog(
      key: const Key('story-date'),
      title: Text(widget.title),
      scrollable: true,
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (calendars.length > 1 || widget.onNewCalendar != null)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: MenuChoiceButton<int>(
                  key: const Key('story-date-calendar'),
                  value: calendars.indexWhere(
                    (calendar) => calendar.path == _calendar.path,
                  ),
                  options: [
                    for (final (at, calendar) in calendars.indexed)
                      (at, storyCalendarName(calendar)),
                    if (widget.onNewCalendar != null)
                      (-1, '${AppStrings.storyNewCalendar}…'),
                  ],
                  itemKey: (at) => Key('story-date-calendar-$at'),
                  onChanged: (at) =>
                      at < 0 ? widget.onNewCalendar!() : _read(calendars[at]),
                ),
              ),
            Row(
              children: [
                IconButton(
                  key: const Key('story-date-before'),
                  icon: const Icon(Icons.chevron_left),
                  tooltip: MaterialLocalizations.of(context)
                      .previousMonthTooltip,
                  onPressed: () => _goTo(_date.year, _date.month - 1),
                ),
                Expanded(
                  child: Center(
                    child: MenuChoiceButton<int>(
                      key: const Key('story-date-month'),
                      value: _date.month,
                      menuMaxHeight: 360,
                      options: [
                        for (var it = 1; it <= _calendar.monthCount; it++)
                          (it, storyMonthName(_calendar, it)),
                      ],
                      itemKey: (month) => Key('story-date-month-$month'),
                      onChanged: (month) => _goTo(_date.year, month),
                    ),
                  ),
                ),
                SizedBox(
                  width: 78,
                  child: TextField(
                    key: const Key('story-date-year'),
                    controller: _year,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                    ),
                    maxLength: 6,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      labelText: AppStrings.statisticsYear,
                      counterText: '',
                      isDense: true,
                    ),
                    onChanged: (text) {
                      final year = int.tryParse(text.trim());
                      if (year == null || year.abs() > 99999) {
                        setState(() {});
                      } else {
                        _goTo(year, _date.month, typed: true);
                      }
                    },
                  ),
                ),
                IconButton(
                  key: const Key('story-date-after'),
                  icon: const Icon(Icons.chevron_right),
                  tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
                  onPressed: () => _goTo(_date.year, _date.month + 1),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _days(theme),
            const SizedBox(height: 8),
            TextField(
              key: const Key('story-date-time'),
              controller: _time,
              keyboardType: TextInputType.datetime,
              decoration: InputDecoration(
                labelText: AppStrings.storyTime,
                hintText: '14:30',
                isDense: true,
              ),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (_answer case final day?) Navigator.pop(context, day);
              },
            ),
            const SizedBox(height: 12),
            // The day in every calendar: what is saved is the first.
            if (answer != null)
              for (final calendar in calendars)
                if (widget.calendars.inCalendar(answer, calendar)
                    case final there?)
                  Text(
                    calendars.length == 1
                        ? storyDateText(calendar, there)
                        : '${storyCalendarName(calendar)}: '
                              '${storyDateText(calendar, there)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionCancel),
        ),
        FilledButton(
          key: const Key('story-date-ok'),
          onPressed: answer == null
              ? null
              : () => Navigator.pop(context, answer),
          child: Text(AppStrings.actionOk),
        ),
      ],
    );
  }

  /// The days of the month, a week a row; seven a row in a calendar that has
  /// no weeks, or has very long ones.
  Widget _days(ThemeData theme) {
    final weeks = _calendar.weekLength >= 2 && _calendar.weekLength <= 10;
    final across = weeks ? _calendar.weekLength : 7;
    final first = _calendar.dayOf(StoryDate(_date.year, _date.month, 1));
    final skip = weeks && first != null ? _calendar.weekdayOf(first) : 0;
    final cells = [
      for (var it = 0; it < skip; it++) const SizedBox.shrink(),
      for (var day = 1; day <= _calendar.daysIn(_date.year, _date.month); day++)
        _day(theme, day),
    ];
    while (cells.length % across != 0) {
      cells.add(const SizedBox.shrink());
    }
    TableRow row(List<Widget> children) => TableRow(children: children);
    return Table(
      children: [
        if (weeks)
          row([
            for (var day = 0; day < across; day++)
              Tooltip(
                message: storyWeekdayName(_calendar, day),
                child: Text(
                  storyWeekdayName(_calendar, day),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  softWrap: false,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ]),
        for (var at = 0; at < cells.length; at += across)
          row(cells.sublist(at, at + across)),
      ],
    );
  }

  Widget _day(ThemeData theme, int day) {
    final picked = day == _date.day;
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: picked,
      child: InkWell(
        key: Key('story-date-day-$day'),
        customBorder: const StadiumBorder(),
        onTap: () => setState(
          () => _date = StoryDate(
            _date.year,
            _date.month,
            day,
            minutes: _date.minutes,
          ),
        ),
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: picked
              ? ShapeDecoration(
                  color: scheme.primary,
                  shape: const StadiumBorder(),
                )
              : null,
          child: Text(
            '$day',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: picked ? scheme.onPrimary : null,
            ),
          ),
        ),
      ),
    );
  }
}
