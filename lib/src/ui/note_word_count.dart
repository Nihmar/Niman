import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The note's word count in the status row — or, for a note with a `goal:`
/// (#1471), its progress towards it: a thin bar and `count / goal`, a check
/// once the goal is reached.
final class NoteWordCount extends StatelessWidget {
  /// Shows [count], and the progress towards [goal] when there is one.
  const new({required this.count, required this.goal, this.style, super.key});

  /// How many words the note has.
  final int count;

  /// The words the note's `goal:` asks for, or null.
  final int? goal;

  /// The status row's label style.
  final TextStyle? style;

  /// How wide the progress bar is.
  static const double barWidth = 36;

  @override
  Widget build(BuildContext context) {
    final goal = this.goal;
    if (goal == null) return Text(AppStrings.wordCount(count), style: style);
    final theme = Theme.of(context);
    final reached = count >= goal;
    final colour = reached ? theme.colorScheme.primary : style?.color;
    return Tooltip(
      message: AppStrings.wordGoalTooltip(count, goal),
      child: Row(
        key: const Key('word-goal'),
        mainAxisSize: MainAxisSize.min,
        children: [
          if (reached) ...[
            Icon(Icons.check_circle_outline, size: 14, color: colour),
            const SizedBox(width: 4),
          ],
          SizedBox(
            width: barWidth,
            child: LinearProgressIndicator(
              value: math.min(1, count / goal),
              minHeight: 3,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 6),
          Text('$count / $goal', style: style?.copyWith(color: colour)),
        ],
      ),
    );
  }
}
