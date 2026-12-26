/// The holiday decorations as they are now: what the user keeps of them, and
/// the holiday of today.
library;

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/core/calendar_days.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/recurrence/recurrence_dates.dart';
import 'package:niman/src/core/resume_observer.dart';
import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/holidays/holiday_choices.dart';
import 'package:niman/src/holidays/holiday_dates.dart';
import 'package:niman/src/library/app_preferences.dart';

/// The choices in force on this device, for every place that decorates.
abstract final class HolidayDecorations {
  /// What the user keeps; null, and nothing decorated, until it is [load]ed.
  static final ValueNotifier<HolidayChoices?> choices = ValueNotifier(null);

  /// The choices, or the ones as shipped before they are loaded.
  static HolidayChoices get kept => choices.value ?? const HolidayChoices();

  /// The clock; a test sets its own.
  static DateTime Function() now = DateTime.now;

  static AppPreferences? _kept;

  /// Loads the choices kept in [preferences], where later ones go.
  static Future<void> load(AppPreferences preferences) async {
    _kept = preferences;
    choices.value = HolidayChoices.fromJson(await preferences.holidays);
  }

  /// Puts [next] in force and keeps it.
  static Future<void> keep(HolidayChoices next) async {
    choices.value = next;
    await _kept?.setHolidays(next.toJson());
  }

  /// The holiday to decorate for now, or null.
  static Holiday? get today {
    final choices = HolidayDecorations.choices.value;
    if (choices == null || !choices.shown) return null;
    final language = AppLanguages.resolved;
    return holidayOf(
      now(),
      language,
      isOn: (holiday) => choices.isOn(holiday, language),
    )?.holiday;
  }

  /// Whether the drawings are still to move today.
  static bool get moves {
    final choices = HolidayDecorations.choices.value;
    return choices != null && choices.motion && choices.played != _day;
  }

  /// Says that the drawings have moved: they stand still until tomorrow.
  static Future<void> moved() async {
    if (choices.value case final value? when value.played != _day) {
      await keep(value.copyWith(played: _day));
    }
  }

  static String get _day => formatIsoDate(now());
}

/// Builds with the holiday of today, and again when it changes: at midnight,
/// with the language, or in the settings.
final class HolidayBuilder extends StatefulWidget {
  /// Builds by [builder].
  const new({required this.builder, super.key});

  /// Builds for a holiday, or for none.
  final Widget Function(BuildContext context, Holiday? holiday) builder;

  @override
  State<HolidayBuilder> createState() => _HolidayBuilderState();
}

final class _HolidayBuilderState extends State<HolidayBuilder> {
  static final Listenable _changes = Listenable.merge([
    HolidayDecorations.choices,
    AppLanguages.revision,
  ]);

  late final ResumeObserver _resumed = ResumeObserver(_look);
  Holiday? _holiday;
  Timer? _midnight;

  @override
  void initState() {
    super.initState();
    _holiday = HolidayDecorations.today;
    _wait();
    _changes.addListener(_look);
    WidgetsBinding.instance.addObserver(_resumed);
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _changes.removeListener(_look);
    WidgetsBinding.instance.removeObserver(_resumed);
    super.dispose();
  }

  void _look() {
    _wait();
    final holiday = HolidayDecorations.today;
    if (holiday != _holiday) setState(() => _holiday = holiday);
  }

  /// Looks again when the day is over; a device that slept through it looks
  /// as it comes back.
  void _wait() {
    _midnight?.cancel();
    _midnight = null;
    if (!(HolidayDecorations.choices.value?.shown ?? false)) return;
    final now = HolidayDecorations.now();
    _midnight = Timer(addCalendarDays(now, 1).difference(now), _look);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _holiday);
}
