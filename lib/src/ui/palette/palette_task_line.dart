import 'package:flutter/material.dart';
import 'package:niman/src/search/task_events.dart';
import 'package:niman/src/todo/task_link_label.dart';
import 'package:niman/src/ui/todo_row_timing.dart';

/// One task in the palette: its text, and its due date at the right.
final class PaletteTaskLine extends StatelessWidget {
  /// The line of [hit], a task, its due date read on [today].
  const new({required this.hit, required this.today, super.key});

  /// The task.
  final TaskEventHit hit;

  /// The day the due date is read on.
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final task = hit.task!;
    final due = task.due;
    return Row(
      key: Key('palette-task-${hit.lineIndex}'),
      children: [
        Icon(
          Icons.check_box_outline_blank,
          size: 18,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            taskPlainText(task.description),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        if (due != null) ...[
          const SizedBox(width: 10),
          TodoDueLabel(due: due, today: today),
        ],
      ],
    );
  }
}
