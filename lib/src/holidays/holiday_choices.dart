/// What the user keeps of the holiday decorations on this device.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/holidays/holiday.dart';

/// The decorations' switches, and the day they last moved.
@immutable
final class HolidayChoices {
  /// The choices as shipped: everything on, each day by its language.
  const new({
    this.shown = true,
    this.motion = true,
    this.days = const {},
    this.played,
  });

  /// Reads [json] back; anything unreadable is as shipped.
  factory fromJson(String? json) {
    if (json == null) return const HolidayChoices();
    final Object? read;
    try {
      read = jsonDecode(json);
    } on FormatException {
      return const HolidayChoices();
    }
    if (read is! Map) return const HolidayChoices();
    final days = read['days'];
    return HolidayChoices(
      shown: read['shown'] != false,
      motion: read['motion'] != false,
      days: {
        if (days is Map)
          for (final holiday in Holiday.values)
            if (days[holiday.id] case final bool on) holiday: on,
      },
      played: switch (read['played']) {
        final String day => day,
        _ => null,
      },
    );
  }

  /// Whether the Home is decorated at all.
  final bool shown;

  /// Whether the big days move, once a day.
  final bool motion;

  /// The days the user turned on or off; any other follows the language.
  final Map<Holiday, bool> days;

  /// The day the decorations last moved, `2026-12-25`.
  final String? played;

  /// Whether [holiday] is decorated in [language].
  bool isOn(Holiday holiday, AppLanguage language) =>
      days[holiday] ?? holiday.startsOn(language);

  /// These choices with [holiday] turned [on] or off.
  HolidayChoices withDay(Holiday holiday, {required bool on}) =>
      copyWith(days: {...days, holiday: on});

  /// A copy with the given fields replaced.
  HolidayChoices copyWith({
    bool? shown,
    bool? motion,
    Map<Holiday, bool>? days,
    String? played,
  }) => HolidayChoices(
    shown: shown ?? this.shown,
    motion: motion ?? this.motion,
    days: days ?? this.days,
    played: played ?? this.played,
  );

  /// What [HolidayChoices.fromJson] reads.
  String toJson() => jsonEncode({
    'shown': shown,
    'motion': motion,
    'days': {for (final MapEntry(:key, :value) in days.entries) key.id: value},
    'played': ?played,
  });

  @override
  bool operator ==(Object other) =>
      other is HolidayChoices &&
      other.shown == shown &&
      other.motion == motion &&
      other.played == played &&
      mapEquals(other.days, days);

  @override
  int get hashCode => Object.hash(
    shown,
    motion,
    played,
    Object.hashAllUnordered(days.entries.map((e) => (e.key, e.value))),
  );
}
