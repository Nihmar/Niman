/// The month of the Journal's column: the calendar over the shared
/// controller, its marks for entries and for events.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/theme_tokens.dart';
import 'package:niman/src/ui/journal/journal_calendar.dart';
import 'package:niman/src/ui/journal/journal_controller.dart';
import 'package:niman/src/ui/journal/journal_live.dart';

/// The calendar of [controller]'s month, a day picked by a tap.
///
/// The days with an event are worked out for the month on screen when the
/// month, or the calendar file, changes — not on every build.
final class JournalMonth extends StatefulWidget {
  /// The month of [controller], its days [cell] wide at most.
  ///
  /// [eventDaysIn] gives the days of a range with an event, null for a
  /// library without the calendar; [calendarChanged] fires when the file
  /// does. [isShown] and [shownChanges] say when the column is on screen.
  const new({
    required this.controller,
    required this.onDay,
    this.eventDaysIn,
    this.calendarChanged,
    this.isShown,
    this.shownChanges,
    this.cell = 36,
    super.key,
  });

  /// The journal's state.
  final JournalController controller;

  /// Called with the day tapped.
  final ValueChanged<DateTime> onDay;

  /// The days from the first date to the second (inclusive) with an event.
  final Set<DateTime> Function(DateTime from, DateTime to)? eventDaysIn;

  /// Fires when the calendar file changes.
  final Listenable? calendarChanged;

  /// Whether the column is on screen; null for one that always is.
  final bool Function()? isShown;

  /// Fires when [isShown] may have changed.
  final Listenable? shownChanges;

  /// A day's side at most.
  final double cell;

  @override
  State<JournalMonth> createState() => _JournalMonthState();
}

final class _JournalMonthState extends State<JournalMonth> {
  int _fileVersion = 0;
  DateTime? _month;
  int _cachedVersion = -1;
  Set<DateTime> _eventDays = const {};

  /// What the grid follows: the journal's state and the calendar file.
  late Listenable _follows = _merge();

  Listenable _merge() =>
      Listenable.merge([widget.controller, widget.calendarChanged]);

  void _fileChanged() => _fileVersion++;

  @override
  void initState() {
    super.initState();
    widget.calendarChanged?.addListener(_fileChanged);
  }

  @override
  void didUpdateWidget(covariant JournalMonth oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.calendarChanged != widget.calendarChanged ||
        oldWidget.controller != widget.controller) {
      oldWidget.calendarChanged?.removeListener(_fileChanged);
      widget.calendarChanged?.addListener(_fileChanged);
      _follows = _merge();
    }
  }

  @override
  void dispose() {
    widget.calendarChanged?.removeListener(_fileChanged);
    super.dispose();
  }

  /// The days of [month] with an event, kept until the month or the file
  /// changes.
  Set<DateTime> _eventDaysOf(DateTime month) {
    if (_month != month || _cachedVersion != _fileVersion) {
      _month = month;
      _cachedVersion = _fileVersion;
      _eventDays =
          widget.eventDaysIn?.call(
            month,
            DateTime(month.year, month.month + 1, 0),
          ) ??
          const <DateTime>{};
    }
    return _eventDays;
  }

  @override
  Widget build(BuildContext context) => JournalLive(
    listenable: _follows,
    isShown: widget.isShown,
    shownChanges: widget.shownChanges,
    builder: (context) {
      final journal = widget.controller;
      return JournalCalendar(
        header: false,
        fixedRows: true,
        cell: widget.cell,
        month: journal.month,
        entries: journal.daySet,
        daysWithEvents: _eventDaysOf(journal.month),
        eventColour: Theme.of(context).extension<SyntaxColors>()?.calendarTime,
        today: journal.today,
        selected: journal.selected,
        onDay: widget.onDay,
        onMonth: journal.showMonth,
      );
    },
  );
}
