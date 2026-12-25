import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The `?` of the search box: a button that shows the grammar (#1502).
final class SearchHelpButton extends StatelessWidget {
  /// Creates the button.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: const Key('search-help'),
      tooltip: AppStrings.searchHelpTitle,
      icon: const Icon(Icons.help_outline),
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      onPressed: () => unawaited(showSearchHelp(context)),
    );
  }
}

/// Shows the grammar of the search box.
Future<void> showSearchHelp(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => const _SearchHelp(),
);

/// One row of the grammar: what is typed, and what it asks.
typedef _Row = (String typed, String means);

/// The grammar of the search box, row by row.
final class _SearchHelp extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = <_Row>[
      ('meeting budget', AppStrings.searchHelpWords),
      ('"agenda item"', AppStrings.searchHelpPhrase),
      ('-draft', AppStrings.searchHelpNot),
      ('sea OR mountain', AppStrings.searchHelpOr),
      ('#work', AppStrings.searchHelpTag),
      ('status:draft', AppStrings.searchHelpField),
      ('in:Projects/2026', AppStrings.searchHelpFolder),
      ('modified:>2026-11-01', AppStrings.searchHelpDates),
      ('words:>1000', AppStrings.searchHelpCompare),
      ('sort:-words', AppStrings.searchHelpSort),
      ('has:link', AppStrings.searchHelpLinks),
      ('has:task', AppStrings.searchFilterHasTasks),
      ('type:kanban', AppStrings.searchHelpType),
      ('linksto:[[Note]]', AppStrings.searchHelpLinksTo),
    ];
    return AlertDialog(
      key: const Key('search-help-dialog'),
      title: Text(AppStrings.searchHelpTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (typed, means) in rows)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(
                        typed,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        means,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                AppStrings.searchHelpNotes,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionOk),
        ),
      ],
    );
  }
}
