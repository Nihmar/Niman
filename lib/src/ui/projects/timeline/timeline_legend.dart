/// What the looks of a timeline's cards mean (#1596, #1597).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/projects/project_sections.dart';
import 'package:niman/src/projects/timeline.dart';
import 'package:niman/src/ui/projects/timeline/timeline_card.dart';
import 'package:niman/src/ui/strings.dart';

/// What the colours of a timeline mean.
final class TimelineLegend extends StatelessWidget {
  /// The legend of the rails, or, with [rows], of the rows; [lead] is what the
  /// cards told from one's point of view are called, null for none.
  const new(this.timeline, {this.rows = false, this.lead, super.key});

  /// The timeline: in one that tells no story every card is alike.
  final ProjectTimeline timeline;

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
    final events = [
      if (timeline.story)
        for (final kind in timeline.happening.keys)
          if (kind != sceneNoteType) timeline.names[kind] ?? kind,
    ];
    return Wrap(
      spacing: 14,
      children: [
        if (!rows && timeline.story)
          entry(scheme.outOfOrder, AppStrings.timelineOutOfOrder),
        if (lead case final lead? when rows) ...[
          entry(scheme.outline, lead),
          entry(scheme.outline, AppStrings.timelinePresent, hollow: true),
        ],
        if (events.isNotEmpty)
          entry(scheme.happening, events.join(', '), hollow: true),
      ],
    );
  }
}
