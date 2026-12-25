/// What the looks of a timeline's cards mean (#1596, #1597).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/projects/timeline/timeline_card.dart';
import 'package:niman/src/ui/strings.dart';

/// What the colours of a timeline mean.
final class TimelineLegend extends StatelessWidget {
  /// The legend of the rails, or, with [rows], of the rows; [lead] is what the
  /// cards told from one's point of view are called, null for none.
  const new({this.rows = false, this.lead, super.key});

  /// Whether it is that of the rows.
  final bool rows;

  /// The point of view.
  final String? lead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget entry(Color color, String text, {bool hollow = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          hollow ? Icons.circle_outlined : Icons.circle,
          size: 10,
          color: color,
        ),
        const SizedBox(width: 5),
        Text(text, style: theme.textTheme.labelSmall),
      ],
    );
    return Wrap(
      spacing: 14,
      children: [
        if (!rows)
          entry(scheme.outOfOrder, AppStrings.timelineOutOfOrder)
        else if (lead case final lead?) ...[
          entry(scheme.outline, lead),
          entry(scheme.outline, AppStrings.timelinePresent, hollow: true),
        ],
        entry(scheme.happening, AppStrings.novelEvent, hollow: true),
      ],
    );
  }
}
