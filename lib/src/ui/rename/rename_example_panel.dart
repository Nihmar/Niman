import 'package:flutter/material.dart';
import 'package:niman/src/ui/rename/rename_editing.dart';
import 'package:niman/src/ui/rename/rename_words.dart';
import 'package:niman/src/ui/strings.dart';

/// The rules Niman read from the names written by hand.
final class RenameExamplePanel extends StatelessWidget {
  /// What [editing]'s examples say.
  const new({required this.editing, super.key});

  /// The rename.
  final RenameEditing editing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final found = editing.found;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(AppStrings.renameRulesExampleHint),
        if (found == null)
          Text(
            AppStrings.renameRulesExampleNone,
            key: const Key('rename-example-none'),
            style: TextStyle(color: theme.colorScheme.tertiary),
          )
        else if (found.isNotEmpty)
          Card(
            key: const Key('rename-example-found'),
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    AppStrings.renameRulesExampleFound,
                    style: theme.textTheme.titleSmall,
                  ),
                  for (final rule in found)
                    Text.rich(
                      TextSpan(
                        text: '${renameRuleName(rule)}  ',
                        children: [
                          TextSpan(
                            text: renameRuleSays(rule),
                            style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            OutlinedButton(
              key: const Key('rename-example-another'),
              onPressed: editing.canAddExample ? editing.addExample : null,
              child: Text(AppStrings.renameRulesExampleAnother),
            ),
            TextButton(
              key: const Key('rename-example-edit'),
              onPressed: found == null || found.isEmpty
                  ? null
                  : editing.editFound,
              child: Text(AppStrings.renameRulesExampleEdit),
            ),
          ],
        ),
      ],
    );
  }
}
