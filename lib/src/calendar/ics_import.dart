/// Importing an `.ics` file into `calendar.txt` (#1491): the events it holds
/// as the lines this file writes, a rule as `rec:` where it maps and as the
/// days it falls on where it does not, and what that came to.
///
/// The import only ever adds events, through the writer every Add event goes
/// through: a line nobody touched keeps its bytes, an event the file already
/// has is not written twice, and a day with no line gets one in date order.
///
/// Pure Dart, no I/O: [planIcsImport] turns the file's text into the events
/// to write, [applyIcsImport] writes them into a parsed `calendar.txt`.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/calendar/calendar_file.dart';
import 'package:niman/src/calendar/calendar_recurrence.dart';
import 'package:niman/src/calendar/calendar_splice.dart';
import 'package:niman/src/calendar/calendar_writer.dart';
import 'package:niman/src/calendar/ics_parse.dart';
import 'package:niman/src/calendar/ics_rule.dart';
import 'package:niman/src/core/recurrence/recurrence_bounds.dart';

/// One event to write on one day.
typedef IcsPlanned = ({DateTime day, CalendarEventDraft draft});

/// What an import comes to.
@immutable
final class IcsImportReport {
  /// A report; see the fields.
  const new({
    this.imported = 0,
    this.duplicates = 0,
    this.recurring = 0,
    this.expandedEvents = 0,
    this.expandedLines = 0,
    this.unsupported = 0,
    this.skipped = 0,
  });

  /// The events written.
  final int imported;

  /// The events the file already had, left out.
  final int duplicates;

  /// Of those, the events written with a `rec:` of their own.
  final int recurring;

  /// The repeating events whose rule has no `rec:`, written as the days
  /// they fall on.
  final int expandedEvents;

  /// The events those became.
  final int expandedLines;

  /// The repeating events whose rule could not be read at all, written on
  /// their first day only.
  final int unsupported;

  /// The events with no start, or with nothing to say, left out.
  final int skipped;

  /// This report with [other]'s numbers added.
  IcsImportReport operator +(IcsImportReport other) => IcsImportReport(
    imported: imported + other.imported,
    duplicates: duplicates + other.duplicates,
    recurring: recurring + other.recurring,
    expandedEvents: expandedEvents + other.expandedEvents,
    expandedLines: expandedLines + other.expandedLines,
    unsupported: unsupported + other.unsupported,
    skipped: skipped + other.skipped,
  );
}

/// The events [IcsPlan] writes and the counts that are known before.
@immutable
final class IcsPlan {
  /// A plan of [events] and what planning left aside in [report].
  const new(this.events, this.report);

  /// The events to write, in file order.
  final List<IcsPlanned> events;

  /// What planning counted: recurring, expanded, unsupported, skipped.
  final IcsImportReport report;
}

/// How far ahead of today, or of the first day, a rule with no end is
/// expanded when it has no `rec:`.
const int icsExpandDays = 366;

/// The most days one rule is expanded into.
const int icsExpandCap = 500;

/// What importing the `.ics` [text] writes, planned on the day [today].
IcsPlan planIcsImport(String text, {required DateTime today}) {
  final calendar = parseIcs(text);
  final planned = <IcsPlanned>[];
  // The days a changed occurrence takes out of its series, by UID.
  final replaced = <String, List<DateTime>>{};
  for (final event in calendar.events) {
    final id = event.recurrenceId;
    if (id != null && event.uid.isNotEmpty) {
      (replaced[event.uid] ??= <DateTime>[]).add(id);
    }
  }
  var report = IcsImportReport(skipped: calendar.unreadable);
  for (final event in calendar.events) {
    final one = _plan(event, replaced[event.uid] ?? const [], today);
    planned.addAll(one.events);
    report += one.report;
  }
  return IcsPlan(planned, report);
}

IcsPlan _plan(IcsEvent event, List<DateTime> replaced, DateTime today) {
  final start = event.start!;
  final text = _eventText(event.summary);
  final draft = _draft(event, text);
  if (draft == null) {
    return const IcsPlan([], IcsImportReport(skipped: 1));
  }
  final multiDay = _allDayDays(event);
  if (multiDay.length > 1) {
    return IcsPlan([
      for (final day in multiDay) (day: day, draft: draft),
    ], const IcsImportReport());
  }
  final rule = event.rule == null
      ? null
      : IcsRule.parse(event.rule!, dateOf: (v) => parseIcsStamp(v)?.day);
  if (event.rule == null || event.recurrenceId != null) {
    return IcsPlan([(day: start.day, draft: draft)], const IcsImportReport());
  }
  if (rule == null) {
    return IcsPlan([
      (day: start.day, draft: draft),
    ], const IcsImportReport(unsupported: 1));
  }
  final except = {...event.except, ...replaced};
  final mapped = rule.recurrenceFor(start.day);
  if (mapped != null) {
    // A count is an end: the day of its last occurrence.
    var until = rule.until;
    if (rule.count != null) {
      final days = rule.days(
        start.day,
        limit: DateTime(start.day.year + 100),
        cap: rule.count!,
      );
      until = days.last;
    }
    final recurrence = CalendarRecurrence(
      rule: mapped,
      bounds: RecurrenceBounds(until: until, except: except),
    );
    return IcsPlan([
      (day: start.day, draft: draft.withRecurrence(recurrence)),
    ], const IcsImportReport());
  }
  final first = start.day.isAfter(today) ? start.day : today;
  final limit = DateTime(first.year, first.month, first.day + icsExpandDays);
  final days = [
    for (final day in rule.days(start.day, limit: limit, cap: icsExpandCap))
      if (!except.contains(day)) day,
  ];
  return IcsPlan([
    for (final day in days) (day: day, draft: draft),
  ], IcsImportReport(expandedEvents: 1, expandedLines: days.length));
}

/// The days of an all-day event that spans several: its end is the day
/// after its last.
List<DateTime> _allDayDays(IcsEvent event) {
  final start = event.start!;
  final end = event.end;
  if (start.minutes != null || end == null || end.minutes != null) {
    return [start.day];
  }
  final days = <DateTime>[];
  var day = start.day;
  while (day.isBefore(end.day) && days.length < icsExpandCap) {
    days.add(day);
    day = DateTime(day.year, day.month, day.day + 1);
  }
  return days.isEmpty ? [start.day] : days;
}

CalendarEventDraft? _draft(IcsEvent event, String text) {
  final start = event.start!;
  final at = start.minutes;
  if (text.isEmpty && at == null) return null;
  final end = event.end;
  // An event that ends another day is written with its start alone.
  final endMinutes =
      at != null &&
          end?.minutes != null &&
          end!.day == start.day &&
          end.minutes! > at
      ? end.minutes
      : null;
  final lead = event.reminderLeadMinutes;
  final reminder = at != null && lead != null && lead <= at ? at - lead : null;
  return CalendarEventDraft(
    text: text,
    startMinutes: at,
    endMinutes: endMinutes,
    reminderMinutes: reminder,
  );
}

/// [summary] as an event's text: without the `.` and `;` that would close
/// it early, which a title such as `Dr. Smith` is full of.
String _eventText(String summary) => summary
    .replaceAllMapped(RegExp(r'[.;](?=\s|$)'), (m) => m[0] == ';' ? ',' : '')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// [file] with the events of [plan] added, and what it came to: the plan's
/// own counts, the events written and those the file already held.
(CalendarFileContent, IcsImportReport) applyIcsImport(
  CalendarFileContent file,
  IcsPlan plan,
) {
  var next = file;
  var imported = 0;
  var recurring = 0;
  var duplicates = 0;
  for (final item in plan.events) {
    final body = calendarEventAsText(item.draft);
    if (body.isEmpty) continue;
    if (_has(next, item.day, body)) {
      duplicates++;
      continue;
    }
    next = addCalendarEvent(next, item.day, draft: item.draft);
    imported++;
    if (item.draft.recurrence != null) recurring++;
  }
  final report =
      plan.report +
      IcsImportReport(
        imported: imported,
        duplicates: duplicates,
        recurring: recurring,
      );
  return (next, report);
}

/// Whether [file] has an event that reads [body] on [day].
bool _has(CalendarFileContent file, DateTime day, String body) {
  final found = findCalendarDayLine(file, day);
  if (found == null) return false;
  return found.line.events.any((event) => event.raw.trim() == body);
}
