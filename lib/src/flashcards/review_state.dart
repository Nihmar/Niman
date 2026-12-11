/// When to show a card again (#533): SM-2's four numbers and the moment
/// they were set. One of these is a card's entry in `.niman/review.json`.
library;

import 'package:meta/meta.dart';

/// A card's review state.
@immutable
final class ReviewState {
  /// A state of ease [ef], [interval] days, [reps] correct reviews in a
  /// row, due on the calendar day [due], set [at].
  const new({
    required this.ef,
    required this.interval,
    required this.reps,
    required this.due,
    required this.at,
    this.first,
    this.lapses = 0,
    this.leech = false,
    this.suspended = false,
    this.buried,
    this.held,
    this.ungraded = false,
  });

  /// The state of a card never graded that is held now, [suspended] or
  /// buried through [today], as of [now] (#1484): out of study before its
  /// first review. The numbers are a new card's.
  factory unreviewed({
    required DateTime today,
    required DateTime now,
    bool suspended = false,
  }) => ReviewState(
    ef: startEase,
    interval: 0,
    reps: 0,
    due: DateTime(today.year, today.month, today.day),
    at: DateTime.utc(1970),
    suspended: suspended,
    buried: suspended ? null : DateTime(today.year, today.month, today.day),
    held: now.toUtc(),
    ungraded: true,
  );

  /// Reads an entry of the file; null for anything that is not one: a
  /// missing field, a field of the wrong type, a date that does not read.
  /// Never throws.
  static ReviewState? fromJson(Object? json) {
    if (json is! Map) return null;
    final ef = json['ef'];
    final interval = json['interval'];
    final reps = json['reps'];
    final due = _dateOf(json['due']);
    if (ef is! num || !ef.isFinite || ef < minEase || ef > 10) return null;
    if (interval is! int || interval < 0 || interval > 36500) return null;
    if (reps is! int || reps < 0 || due == null) return null;
    return ReviewState(
      ef: ef.toDouble(),
      interval: interval,
      reps: reps,
      due: due,
      at: DateTime.tryParse('${json['at']}')?.toUtc() ?? DateTime.utc(1970),
      first: _dateOf(json['first']),
      lapses: switch (json['lapses']) {
        final int n when n > 0 => n,
        _ => 0,
      },
      leech: json['leech'] == true,
      suspended: json['suspended'] == true,
      buried: _dateOf(json['buried']),
      held: DateTime.tryParse('${json['held']}')?.toUtc(),
      ungraded: json['new'] == true,
    );
  }

  /// The ease a new card starts with.
  static const double startEase = 2.5;

  /// The ease no review takes a card under.
  static const double minEase = 1.3;

  /// How easily the card is remembered, the factor an interval grows by.
  final double ef;

  /// The days between the review that set this state and [due].
  final int interval;

  /// The reviews in a row graded above Again.
  final int reps;

  /// The calendar day the card comes back, as a date at midnight.
  final DateTime due;

  /// When the review that set this state happened, in UTC: what the sync
  /// compares to keep the later of two devices' entries.
  final DateTime at;

  /// The calendar day the card was first graded, a date at midnight: what
  /// tells how many new cards a deck has shown today, since the card has a
  /// state from then on. Null for a state written before the field existed
  /// (never counted as a new card of today).
  final DateTime? first;

  /// How many times the card was forgotten after it had been remembered
  /// (graded Again with correct reviews behind it): what makes a leech.
  final int lapses;

  /// Whether the card was forgotten so often ([leechLapses]) that it is
  /// marked a leech (#1484). Kept once set, whatever happens to the card.
  final bool leech;

  /// Whether the card is out of study until it is resumed.
  final bool suspended;

  /// The study day through which the card is buried: out of study that day,
  /// back the next. Null for a card that is not buried.
  final DateTime? buried;

  /// When [suspended] or [buried] last changed, in UTC. With [at] it is what
  /// the sync compares: the review and the hold are merged apart.
  final DateTime? held;

  /// Whether the card was never graded: the state exists only to hold it
  /// (suspended or buried before its first review), and the card is still
  /// new once the hold is gone.
  final bool ungraded;

  /// How many lapses make a leech.
  static const int leechLapses = 8;

  /// Whether the card is out of study on the study day [today], a date at
  /// midnight: suspended, or buried through [today] or later.
  bool isOut(DateTime today) =>
      suspended || (buried != null && !buried!.isBefore(today));

  /// This state suspended ([on]) or resumed, as of [now]. A resume lifts a
  /// burial too.
  ReviewState withSuspended({required bool on, required DateTime now}) =>
      _hold(suspended: on, buried: on ? buried : null, now: now);

  /// This state buried through the study day [today], a date at midnight,
  /// as of [now].
  ReviewState withBuried({required DateTime today, required DateTime now}) =>
      _hold(suspended: suspended, buried: today, now: now);

  ReviewState _hold({
    required bool suspended,
    required DateTime? buried,
    required DateTime now,
  }) => ReviewState(
    ef: ef,
    interval: interval,
    reps: reps,
    due: due,
    at: at,
    first: first,
    lapses: lapses,
    leech: leech,
    suspended: suspended,
    buried: buried,
    held: now.toUtc(),
    ungraded: ungraded,
  );

  /// Whether the card is due on or before [today], a date at midnight.
  bool isDue(DateTime today) => !due.isAfter(today);

  /// The days from [today], a date at midnight, to [due]: negative for a
  /// card overdue.
  int daysUntilDue(DateTime today) => daysBetween(today, due);

  /// The entry as `review.json` holds it.
  Map<String, Object?> toJson() => {
    'ef': ef,
    'interval': interval,
    'reps': reps,
    'due': dateText(due),
    'at': at.toUtc().toIso8601String(),
    if (first != null) 'first': dateText(first!),
    if (lapses > 0) 'lapses': lapses,
    if (leech) 'leech': true,
    if (suspended) 'suspended': true,
    if (buried != null) 'buried': dateText(buried!),
    if (held != null) 'held': held!.toUtc().toIso8601String(),
    if (ungraded) 'new': true,
  };

  @override
  bool operator ==(Object other) =>
      other is ReviewState &&
      other.ef == ef &&
      other.interval == interval &&
      other.reps == reps &&
      other.due == due &&
      other.at == at &&
      other.first == first &&
      other.lapses == lapses &&
      other.leech == leech &&
      other.suspended == suspended &&
      other.buried == buried &&
      other.held == held &&
      other.ungraded == ungraded;

  @override
  int get hashCode => Object.hash(
    ef,
    interval,
    reps,
    due,
    at,
    first,
    lapses,
    leech,
    suspended,
    buried,
    held,
    ungraded,
  );

  @override
  String toString() =>
      'ReviewState(ef $ef, $interval d, $reps reps, due ${dateText(due)})';

  /// [day] as `YYYY-MM-DD`.
  static String dateText(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  /// The whole calendar days from [from] to [to], both dates at midnight:
  /// counted on the calendar, so a daylight saving change is no missing
  /// day.
  static int daysBetween(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  static final RegExp _date = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  static DateTime? _dateOf(Object? text) {
    final match = _date.firstMatch('$text');
    if (match == null) return null;
    final year = int.parse(match[1]!);
    final month = int.parse(match[2]!);
    final day = int.parse(match[3]!);
    final date = DateTime(year, month, day);
    // A day that does not exist (02-30) rolls over: not a date.
    return date.month == month && date.day == day ? date : null;
  }
}
