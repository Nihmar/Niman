/// The frieze of today's holiday, hung from the top edge of the Home: on a
/// phone in its bar, on a desktop beside its title.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/ui/holidays/holiday_art.dart';
import 'package:niman/src/ui/holidays/holiday_decorations.dart';

/// The frieze's own size, which it repeats by.
const Rect _frieze = Rect.fromLTWH(0, 0, 200, 46);

/// The least room a frieze is hung in: under it there is none.
const double _least = 150;

/// The frieze in the width it is given, over and over to the end side of it;
/// nothing where it does not fit, or on a day like any other.
final class HolidayFrieze extends StatelessWidget {
  /// Hangs [copies] at most.
  const new({this.copies = 1000, super.key});

  /// How many times it is repeated at most.
  final int copies;

  @override
  Widget build(BuildContext context) => HolidayBuilder(
    builder: (context, holiday) {
      if (holiday == null) return const SizedBox.shrink();
      return LayoutBuilder(
        builder: (context, box) {
          final room = box.maxWidth;
          if (room < _least) return const SizedBox.shrink();
          final scale = math.min(1, room / _frieze.width).toDouble();
          final across = math.min(copies, room ~/ (_frieze.width * scale));
          return Align(
            alignment: copies == 1
                ? Alignment.topCenter
                : AlignmentDirectional.topEnd,
            child: SizedBox(
              key: const Key('holiday-frieze'),
              width: across * _frieze.width * scale,
              height: _frieze.height * scale,
              child: HolidayArt(
                name: holidayFriezeFile(holiday, AppLanguages.resolved),
                window: _frieze,
                scale: scale,
                moves: holiday.big,
              ),
            ),
          );
        },
      );
    },
  );
}

/// The Home's name in a phone's bar, with the frieze between it and the
/// buttons at the end.
final class HolidayBarTitle extends StatelessWidget {
  /// The bar's [title], in a bar [height] tall.
  const new({required this.title, required this.height, super.key});

  /// The Home's name.
  final String title;

  /// The bar's height: the frieze hangs from its top edge.
  final double height;

  /// Between the name and the frieze.
  static const double _gap = 12;

  @override
  Widget build(BuildContext context) => HolidayBuilder(
    builder: (context, holiday) => holiday == null
        ? Text(title)
        : SizedBox(
            height: height,
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth - _gap),
                    child: Text(title),
                  ),
                  const SizedBox(width: _gap),
                  const Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: HolidayFrieze(copies: 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
  );
}

/// [child], the wide Home's title line, with the frieze after it: hung from
/// the pane's top edge, [above] over the line.
final class HolidayTitleLine extends StatelessWidget {
  /// Hangs the frieze after [child].
  const new({required this.child, required this.above, super.key});

  /// The title, the day and the way into editing.
  final Widget child;

  /// How far the pane's top edge is.
  final double above;

  @override
  Widget build(BuildContext context) => HolidayBuilder(
    builder: (context, holiday) => holiday == null
        ? child
        : LayoutBuilder(
            builder: (context, box) => Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth),
                  child: child,
                ),
                Expanded(
                  child: SizedBox(
                    height: _frieze.height - above,
                    child: OverflowBox(
                      alignment: Alignment.bottomCenter,
                      minHeight: _frieze.height,
                      maxHeight: _frieze.height,
                      child: const Padding(
                        padding: EdgeInsetsDirectional.only(start: 20),
                        child: HolidayFrieze(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
  );
}
