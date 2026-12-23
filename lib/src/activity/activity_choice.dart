import 'package:flutter/foundation.dart';
import 'package:niman/src/activity/activity_totals.dart';

/// A thing the user lets the library record, or not (#1576).
enum ActivityKind {
  /// Minutes read.
  reading({ActivityNumber.read}),

  /// Minutes studied and cards reviewed.
  study({ActivityNumber.study, ActivityNumber.cards}),

  /// Words written and notes created.
  words({ActivityNumber.words, ActivityNumber.notes});

  new(this.numbers);

  /// The numbers it lets be recorded.
  final Set<ActivityNumber> numbers;

  /// The kind [number] is recorded under.
  static ActivityKind of(ActivityNumber number) =>
      values.firstWhere((kind) => kind.numbers.contains(number));
}

/// The answer to *Record your activity in this library?*: what is recorded,
/// and since when. The library's, in its `settings.json`, since the record
/// travels with the library; a library never asked has none.
@immutable
final class ActivityChoice {
  /// The kinds in [on] recorded; [since] holds the day each was first turned
  /// on, kept when it is turned off.
  const new({this.on = const {}, this.since = const {}});

  /// The answer as the settings hold it, null for none.
  static ActivityChoice? fromJson(Object? json) {
    if (json is! Map) return null;
    return ActivityChoice(
      on: {
        for (final kind in ActivityKind.values)
          if (json[kind.name] case {onKey: true}) kind,
      },
      since: {
        for (final kind in ActivityKind.values)
          if (json[kind.name] case {sinceKey: final String day})
            kind: ?DateTime.tryParse(day),
      },
    );
  }

  /// A kind's key for whether it is recorded.
  static const String onKey = 'on';

  /// A kind's key for the day it was first turned on.
  static const String sinceKey = 'since';

  /// What is recorded.
  final Set<ActivityKind> on;

  /// The day each kind was first turned on, at midnight.
  final Map<ActivityKind, DateTime> since;

  /// This answer with exactly [kinds] recorded, from [today] where one never
  /// was before.
  ActivityChoice recording(Set<ActivityKind> kinds, DateTime today) =>
      ActivityChoice(
        on: Set.unmodifiable(kinds),
        since: {for (final kind in kinds) kind: today, ...since},
      );

  /// The answer as the settings hold it: every kind is there, so an answer of
  /// *Not now* is not a library never asked.
  Map<String, Object?> toJson() => {
    for (final kind in ActivityKind.values)
      kind.name: {
        onKey: on.contains(kind),
        if (since[kind] case final day?)
          sinceKey: day.toIso8601String().substring(0, 10),
      },
  };

  @override
  bool operator ==(Object other) =>
      other is ActivityChoice &&
      setEquals(on, other.on) &&
      mapEquals(since, other.since);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(on),
    Object.hashAllUnordered(since.values),
  );
}
