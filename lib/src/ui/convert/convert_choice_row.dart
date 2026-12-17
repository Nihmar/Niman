/// One answer of the Convert dialog, drawn as a row of a radio group (#1548):
/// the whole row is the target, for a finger and for the keyboard, and it says
/// to a screen reader which of the group it is and whether it is the one.
library;

import 'package:flutter/material.dart';

/// A choice among several: a title, a line under it, and the mark of whether
/// it is the one chosen.
final class ConvertChoiceRow extends StatelessWidget {
  /// A row titled [title], chosen when [selected]; [onTap] chooses it.
  const new({
    required this.title,
    required this.selected,
    required this.onTap,
    this.detail,
    this.trailing,
    super.key,
  });

  /// What the choice is.
  final String title;

  /// The line under the title.
  final String? detail;

  /// Whether it is the one chosen.
  final bool selected;

  /// Chooses it.
  final VoidCallback onTap;

  /// What closes the row: the sign that it can be changed.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final detail = this.detail;
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: title,
      hint: detail,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2, right: 14),
                  child: Icon(
                    selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 20,
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.bodyLarge),
                      if (detail != null)
                        Text(
                          detail,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
