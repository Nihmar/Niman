/// The time of day and the battery over a book read in full screen (#1414):
/// where the system's status bar is gone, and the reader asked for them on
/// the book's own look (`EpubLook.showClock`, `EpubLook.showBattery`).
///
/// A small line above the hairline of the progress, the clock at one end
/// and the battery at the other, so it never sits over the text. It reads
/// the device's clock and battery, and follows both: a minute passing
/// moves the clock, and a level that cannot be read — a desktop without a
/// battery — leaves the battery out instead of a zero.
library;

import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/material.dart';

/// The battery level, 0 to 100, or null where the device has none to
/// report.
typedef EpubBatteryReading = Future<int?> Function();

/// The clock and the battery of a book in full screen.
final class EpubStatusLine extends StatefulWidget {
  /// A line showing [clock] and [battery] as the reader asked; [now] and
  /// [readBattery] are the device's own, and a test's.
  const new({
    required this.clock,
    required this.battery,
    this.now,
    this.readBattery,
    super.key,
  });

  /// Whether the time of day is shown.
  final bool clock;

  /// Whether the battery is shown.
  final bool battery;

  /// The clock; the device's when null.
  final DateTime Function()? now;

  /// The battery; the device's when null.
  final EpubBatteryReading? readBattery;

  @override
  State<EpubStatusLine> createState() => _EpubStatusLineState();
}

final class _EpubStatusLineState extends State<EpubStatusLine> {
  /// The device's own battery, made once.
  static final Battery _deviceBattery = Battery();

  DateTime _now = DateTime.now();
  int? _level;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = _clock();
    if (widget.battery) unawaited(_read());
    _schedule();
  }

  @override
  void didUpdateWidget(EpubStatusLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The switch flipped while the book is open: the same line, a reading
    // it did not have.
    if (widget.battery && !oldWidget.battery) unawaited(_read());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  DateTime _clock() => (widget.now ?? DateTime.now)();

  /// Reads the level, or leaves the battery out when the device cannot say.
  Future<void> _read() async {
    final read = widget.readBattery;
    int? level;
    try {
      level = read == null ? await _deviceBattery.batteryLevel : await read();
    } on Object {
      level = null;
    }
    if (!mounted || !widget.battery) return;
    setState(() => _level = level);
  }

  /// Moves the clock on the minute, and the battery with it: a minute is as
  /// fine as either reads.
  void _schedule() {
    final now = _clock();
    final next = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    ).add(const Duration(minutes: 1));
    _timer = Timer(next.difference(now), () {
      if (!mounted) return;
      setState(() => _now = _clock());
      if (widget.battery) unawaited(_read());
      _schedule();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final level = _level;
    return Padding(
      key: const Key('epub-status-line'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Row(
        children: [
          if (widget.clock)
            Text(
              key: const Key('epub-status-clock'),
              _time(context, _now),
              style: style,
            ),
          const Spacer(),
          if (widget.battery && level != null) ...[
            Icon(
              _batteryIcon(level),
              size: 14,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              key: const Key('epub-status-battery'),
              '$level%',
              style: style,
            ),
          ],
        ],
      ),
    );
  }

  static String _time(BuildContext context, DateTime now) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay.fromDateTime(now),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  /// The bar of the six that stands for [level], full at 95%.
  static IconData _batteryIcon(int level) {
    if (level >= 95) return Icons.battery_full;
    final bars = ((level * 6.99) / 100).floor().clamp(0, 6);
    return switch (bars) {
      6 => Icons.battery_6_bar,
      5 => Icons.battery_5_bar,
      4 => Icons.battery_4_bar,
      3 => Icons.battery_3_bar,
      2 => Icons.battery_2_bar,
      1 => Icons.battery_1_bar,
      _ => Icons.battery_0_bar,
    };
  }
}
