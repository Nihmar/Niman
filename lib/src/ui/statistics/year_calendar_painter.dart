import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:niman/src/journal/journal_insights.dart';

/// Where each day of a year is drawn: a column a week, a row a weekday.
@immutable
final class YearShape {
  /// The shape of [year], weeks starting on [firstDayIndex] as Material counts
  /// it, under months' names [head] tall: it takes the [room] there is, and is
  /// wider where its days would get too small to point at.
  factory({
    required int year,
    required int firstDayIndex,
    required double room,
    required double head,
  }) {
    final first = journalWeekStart(DateTime(year), firstDayIndex);
    final weeks = _days(first, DateTime(year, 12, 31)) ~/ 7 + 1;
    final pitch = min(max(room / weeks, 16), 22).toDouble();
    return YearShape._(year, first, weeks, pitch, head);
  }

  const new _(this.year, this._first, this._weeks, this._pitch, this.head);

  /// The year drawn.
  final int year;

  /// The height the months' names take.
  final double head;

  final DateTime _first;
  final int _weeks;
  final double _pitch;

  static const double _gap = 3;

  /// The whole days between two dates, whatever the clocks did meanwhile.
  static int _days(DateTime from, DateTime to) => DateTime.utc(
    to.year,
    to.month,
    to.day,
  ).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

  /// The room it takes.
  Size get size => Size(_weeks * _pitch, head + 7 * _pitch - _gap);

  /// The square of [day], a day of the year.
  Rect cellOf(DateTime day) {
    final index = _days(_first, day);
    return Rect.fromLTWH(
      index ~/ 7 * _pitch,
      head + index % 7 * _pitch,
      _pitch - _gap,
      _pitch - _gap,
    );
  }

  /// The day at [spot], null for one outside the year.
  DateTime? dayAt(Offset spot) {
    final row = ((spot.dy - head) / _pitch).floor();
    final column = (spot.dx / _pitch).floor();
    if (row < 0 || row > 6 || column < 0) return null;
    final day = DateTime(
      _first.year,
      _first.month,
      _first.day + column * 7 + row,
    );
    return day.year == year ? day : null;
  }

  @override
  bool operator ==(Object other) =>
      other is YearShape &&
      year == other.year &&
      _first == other._first &&
      _pitch == other._pitch &&
      head == other.head;

  @override
  int get hashCode => Object.hash(year, _first, _pitch, head);
}

/// The colours of a day with nothing, then with one, two, three and four or
/// more kinds of thing done: one colour, from the page's to its fullest.
List<Color> activitySteps(ColorScheme colors) {
  final empty = colors.surfaceContainerHighest;
  return [
    empty,
    for (final part in const [0.3, 0.55, 0.8, 1.0])
      Color.lerp(empty, colors.primary, part)!,
  ];
}

/// Draws the year, and names its months to a screen reader.
final class YearCalendarPainter extends CustomPainter {
  /// Draws [shape], each day in the step of its [kinds].
  const new({
    required this.shape,
    required this.kinds,
    required this.today,
    required this.marked,
    required this.steps,
    required this.mark,
    required this.months,
    required this.monthStyle,
    required this.scaler,
    required this.direction,
    required this.spoken,
  });

  /// Where the days are.
  final YearShape shape;

  /// How many kinds of thing a day holds.
  final int Function(DateTime day) kinds;

  /// The day it is: those after it are drawn fainter.
  final DateTime today;

  /// The day whose details are shown.
  final DateTime? marked;

  /// The colours, by number of kinds.
  final List<Color> steps;

  /// The colour of the line around [marked].
  final Color mark;

  /// The months' names.
  final List<String> months;

  /// How the names are written.
  final TextStyle monthStyle;

  /// The size of the text.
  final TextScaler scaler;

  /// The direction of the text.
  final TextDirection direction;

  /// What a screen reader says of each month.
  final List<String> spoken;

  @override
  void paint(Canvas canvas, Size size) {
    for (var month = 1; month <= 12; month++) {
      TextPainter(
          text: TextSpan(text: months[month - 1], style: monthStyle),
          textDirection: direction,
          textScaler: scaler,
        )
        ..layout()
        ..paint(
          canvas,
          Offset(shape.cellOf(DateTime(shape.year, month)).left, 0),
        )
        ..dispose();
    }
    final fill = Paint();
    for (
      var day = DateTime(shape.year);
      day.year == shape.year;
      day = DateTime(day.year, day.month, day.day + 1)
    ) {
      final step = steps[min(kinds(day), steps.length - 1)];
      final cell = RRect.fromRectAndRadius(
        shape.cellOf(day),
        const Radius.circular(3),
      );
      fill.color = day.isAfter(today) ? step.withValues(alpha: 0.4) : step;
      canvas.drawRRect(cell, fill);
      if (day == marked) {
        canvas.drawRRect(
          cell,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = mark,
        );
      }
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (var month = 1; month <= 12; month++)
          CustomPainterSemantics(
            rect: Rect.fromLTRB(
              shape.cellOf(DateTime(shape.year, month)).left,
              0,
              shape.cellOf(DateTime(shape.year, month + 1, 0)).right,
              size.height,
            ),
            properties: SemanticsProperties(
              label: spoken[month - 1],
              textDirection: direction,
            ),
          ),
      ];

  // The page draws it again only when something it shows has changed.
  @override
  bool shouldRepaint(YearCalendarPainter oldDelegate) => true;

  @override
  bool shouldRebuildSemantics(YearCalendarPainter oldDelegate) => true;
}
