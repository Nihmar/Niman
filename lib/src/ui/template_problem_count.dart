import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The template checker's count in the note's status row (T-TPL-09): a mark
/// and how many placeholders are wrong.
final class TemplateProblemCount extends StatelessWidget {
  /// Says there are [count] of them.
  const new(this.count, {super.key});

  /// How many problems the template has.
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.error;
    return Tooltip(
      message: AppStrings.templateProblems(count),
      child: Row(
        key: const Key('template-problems'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: theme.textTheme.labelSmall?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}
