import 'package:flutter/material.dart';
import 'package:niman/src/views/view_answer.dart';

/// What happens in a project as a `view` block shows it (#1600): the days one
/// after the other on a line, each with its scenes and events under it. A press
/// opens one; the timeline of the project is where they are moved.
final class ViewTimeline extends StatelessWidget {
  /// The days of [answer].
  const new({required this.answer, required this.onOpen, super.key});

  /// What happens, in order: the day and the name of each.
  final ViewAnswer answer;

  /// Opens the note at a path.
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final days = <(String, List<ViewRow>)>[];
    for (final row in answer.rows) {
      final day = row.cells.first.text;
      if (days.lastOrNull case (final last, final rows) when last == day) {
        rows.add(row);
      } else {
        days.add((day, [row]));
      }
    }
    final width = MediaQuery.textScalerOf(context).scale(132);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (day, rows) in days)
            SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    day,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.circle, size: 10, color: scheme.primary),
                      const Expanded(child: Divider(height: 18)),
                    ],
                  ),
                  for (final row in rows)
                    InkWell(
                      key: Key('view-day-${row.path}'),
                      onTap: () => onOpen(row.path),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                          top: 4,
                          bottom: 4,
                          end: 10,
                        ),
                        child: Text(
                          row.cells.last.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
