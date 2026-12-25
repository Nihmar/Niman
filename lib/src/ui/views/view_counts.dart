import 'package:flutter/material.dart';
import 'package:niman/src/ui/views/view_table.dart';
import 'package:niman/src/views/view_answer.dart';

/// How many notes of a `view` block have each value (#1599).
final class ViewCounts extends StatelessWidget {
  /// The counts of [answer].
  const new({required this.answer, super.key});

  /// The answer.
  final ViewAnswer answer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 24,
        runSpacing: 12,
        children: [
          for (final group in answer.groups)
            MergeSemantics(
              key: Key('view-count-${group.name}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${group.count}', style: theme.textTheme.headlineSmall),
                  Text(
                    viewGroupName(group),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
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
