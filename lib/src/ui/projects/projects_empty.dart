import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// What the Projects place shows while the library has none.
final class ProjectsEmpty extends StatelessWidget {
  /// Creates it; [onNew] makes the first.
  const new({required this.onNew, this.onTypes, super.key});

  /// Makes a project.
  final VoidCallback onNew;

  /// Shows the project types; null where they are over it.
  final VoidCallback? onTypes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_tree_outlined,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(AppStrings.projectsEmpty, style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              AppStrings.projectsEmptyHint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              key: const Key('projects-new-first'),
              onPressed: onNew,
              icon: const Icon(Icons.add),
              label: Text(AppStrings.newProjectTitle),
            ),
            if (onTypes case final onTypes?) ...[
              const SizedBox(height: 8),
              TextButton(
                key: const Key('projects-types'),
                onPressed: onTypes,
                child: Text(AppStrings.projectTypesTitle),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
