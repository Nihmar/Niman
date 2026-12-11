/// Reading an iCalendar (`.ics`) file (#1491): its events, as the file says
/// them — a start, an end, a text, a rule, the days it skips, a reminder.
///
/// Only what `calendar.txt` can hold is kept. Times with a `Z` are UTC and
/// come out on the device's clock; a time with a zone name (`TZID`) or none
/// is read as the clock on the wall, in that place's own time: this file
/// has no time zone database, and `calendar.txt` writes a time as a clock.
///
/// Pure Dart, no I/O.
library;

import 'package:meta/meta.dart';

/// A moment of an event: a day, and the minutes from midnight when it has a
/// time (null for an all-day event), both on the device's calendar.
@immutable
final class IcsStamp {
  /// The moment on [day], [minutes] after midnight, or none.
  const new(this.day, this.minutes);

  /// The date, at midnight.
  final DateTime day;

  /// The minutes from midnight, or null for a date.
  final int? minutes;

  @override
  bool operator ==(Object other) =>
      other is IcsStamp && other.day == day && other.minutes == minutes;

  @override
  int get hashCode => Object.hash(day, minutes);

  @override
  String toString() => 'IcsStamp($day, $minutes)';
}

/// An event of an `.ics` file.
@immutable
final class IcsEvent {
  /// An event; see the fields.
  const new({
    required this.uid,
    required this.summary,
    required this.start,
    this.end,
    this.rule,
    this.except = const <DateTime>[],
    this.recurrenceId,
    this.reminderLeadMinutes,
  });

  /// The `UID`, which ties a changed occurrence to its series.
  final String uid;

  /// The `SUMMARY`, unescaped, on one line.
  final String summary;

  /// When it begins; null for an event with no readable start.
  final IcsStamp? start;

  /// When it ends (a date's end is the day after its last), or null.
  final IcsStamp? end;

  /// The `RRULE` value as written, or null.
  final String? rule;

  /// The days of `EXDATE`.
  final List<DateTime> except;

  /// The day a `RECURRENCE-ID` says this event replaces an occurrence of.
  final DateTime? recurrenceId;

  /// How many minutes before the start the first alarm fires, or null.
  final int? reminderLeadMinutes;
}

/// What a file holds.
@immutable
final class IcsCalendar {
  /// A calendar of [events]; [unreadable] counts the `VEVENT`s with no
  /// readable start.
  const new({required this.events, this.unreadable = 0});

  /// Its events, in file order.
  final List<IcsEvent> events;

  /// The events that could not be read at all.
  final int unreadable;
}

/// The events of the `.ics` [text]; never throws.
IcsCalendar parseIcs(String text) {
  final events = <IcsEvent>[];
  var unreadable = 0;
  List<_Prop>? current;
  var inAlarm = false;
  for (final prop in _properties(text)) {
    final name = prop.name;
    if (name == 'BEGIN') {
      final what = prop.value.toUpperCase();
      if (what == 'VEVENT') current = <_Prop>[];
      if (what == 'VALARM' && current != null) inAlarm = true;
    } else if (name == 'END') {
      final what = prop.value.toUpperCase();
      if (what == 'VALARM') inAlarm = false;
      if (what == 'VEVENT' && current != null) {
        final event = _event(current);
        if (event == null) {
          unreadable++;
        } else {
          events.add(event);
        }
        current = null;
        inAlarm = false;
      }
    } else if (current != null) {
      current.add(
        inAlarm ? _Prop('ALARM-$name', prop.params, prop.value) : prop,
      );
    }
  }
  return IcsCalendar(events: events, unreadable: unreadable);
}

IcsEvent? _event(List<_Prop> props) {
  _Prop? first(String name) {
    for (final prop in props) {
      if (prop.name == name) return prop;
    }
    return null;
  }

  final start = _stamp(first('DTSTART'));
  if (start == null) return null;
  var end = _stamp(first('DTEND'));
  if (end == null) {
    final duration = _minutes(first('DURATION')?.value);
    if (duration != null && duration > 0) end = _plus(start, duration);
  }
  final except = <DateTime>[];
  for (final prop in props) {
    if (prop.name != 'EXDATE') continue;
    for (final part in prop.value.split(',')) {
      final stamp = _stamp(_Prop('EXDATE', prop.params, part));
      if (stamp != null) except.add(stamp.day);
    }
  }
  final trigger = first('ALARM-TRIGGER');
  int? lead;
  if (trigger != null && !(trigger.params['VALUE'] == 'DATE-TIME')) {
    final minutes = _minutes(trigger.value);
    final related = trigger.params['RELATED'];
    if (minutes != null && minutes < 0 && related != 'END') lead = -minutes;
  }
  return IcsEvent(
    uid: first('UID')?.value ?? '',
    summary: _text(first('SUMMARY')?.value ?? ''),
    start: start,
    end: end,
    rule: first('RRULE')?.value,
    except: except,
    recurrenceId: _stamp(first('RECURRENCE-ID'))?.day,
    reminderLeadMinutes: lead,
  );
}

/// [start] plus [minutes].
IcsStamp _plus(IcsStamp start, int minutes) {
  final at = start.minutes;
  if (at == null) {
    return IcsStamp(
      DateTime(
        start.day.year,
        start.day.month,
        start.day.day + minutes ~/ 1440,
      ),
      null,
    );
  }
  final total = at + minutes;
  return IcsStamp(
    DateTime(start.day.year, start.day.month, start.day.day + total ~/ 1440),
    total % 1440,
  );
}

final RegExp _dateTime = RegExp(
  r'^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})?(Z)?)?$',
);

/// The moment an iCalendar date or date-time [value] names (`20261021`,
/// `20261021T090000`, `20261021T070000Z`), or null.
IcsStamp? parseIcsStamp(String value) =>
    _stamp(_Prop('DTSTART', const <String, String>{}, value));

IcsStamp? _stamp(_Prop? prop) {
  if (prop == null) return null;
  final match = _dateTime.firstMatch(prop.value.trim());
  if (match == null) return null;
  final year = int.parse(match[1]!);
  final month = int.parse(match[2]!);
  final day = int.parse(match[3]!);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  if (match[4] == null) return IcsStamp(DateTime(year, month, day), null);
  final hour = int.parse(match[4]!);
  final minute = int.parse(match[5]!);
  if (hour > 23 || minute > 59) return null;
  if (match[7] != null) {
    final local = DateTime.utc(year, month, day, hour, minute).toLocal();
    return IcsStamp(
      DateTime(local.year, local.month, local.day),
      local.hour * 60 + local.minute,
    );
  }
  return IcsStamp(DateTime(year, month, day), hour * 60 + minute);
}

final RegExp _duration = RegExp(
  r'^([+-])?P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$',
);

/// A `DURATION` in whole minutes, negative before; null when unreadable.
int? _minutes(String? value) {
  if (value == null) return null;
  final match = _duration.firstMatch(value.trim());
  if (match == null) return null;
  int part(int group) => int.parse(match[group] ?? '0');
  final total =
      part(2) * 7 * 1440 +
      part(3) * 1440 +
      part(4) * 60 +
      part(5) +
      part(6) ~/ 60;
  return match[1] == '-' ? -total : total;
}

/// [value] as text on one line: the escapes undone, a line break a space.
String _text(String value) {
  final out = StringBuffer();
  for (var i = 0; i < value.length; i++) {
    final c = value[i];
    if (c == r'\' && i + 1 < value.length) {
      final next = value[++i];
      out.write(next == 'n' || next == 'N' ? ' ' : next);
    } else {
      out.write(c);
    }
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}

final class _Prop {
  const new(this.name, this.params, this.value);

  final String name;
  final Map<String, String> params;
  final String value;
}

/// The content lines of [text], unfolded and split into name, parameters
/// and value.
Iterable<_Prop> _properties(String text) sync* {
  final lines = <String>[];
  for (final raw in text.split(RegExp(r'\r\n|\n|\r'))) {
    if (raw.isNotEmpty &&
        (raw[0] == ' ' || raw[0] == '\t') &&
        lines.isNotEmpty) {
      lines[lines.length - 1] += raw.substring(1);
    } else {
      lines.add(raw);
    }
  }
  for (final line in lines) {
    if (line.trim().isEmpty) continue;
    var quoted = false;
    var colon = -1;
    for (var i = 0; i < line.length; i++) {
      final c = line[i];
      if (c == '"') quoted = !quoted;
      if (c == ':' && !quoted) {
        colon = i;
        break;
      }
    }
    if (colon < 1) continue;
    final head = _split(line.substring(0, colon), ';');
    final params = <String, String>{};
    for (final param in head.skip(1)) {
      final eq = param.indexOf('=');
      if (eq > 0) {
        params[param.substring(0, eq).toUpperCase()] = param
            .substring(eq + 1)
            .replaceAll('"', '');
      }
    }
    yield _Prop(head.first.toUpperCase(), params, line.substring(colon + 1));
  }
}

/// [text] split at [separator], outside double quotes.
List<String> _split(String text, String separator) {
  final parts = <String>[];
  var quoted = false;
  var from = 0;
  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (c == '"') quoted = !quoted;
    if (c == separator && !quoted) {
      parts.add(text.substring(from, i));
      from = i + 1;
    }
  }
  parts.add(text.substring(from));
  return parts;
}
