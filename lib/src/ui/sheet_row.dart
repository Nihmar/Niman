/// The phone's smaller sheet row: an icon beside its name, in the sheet's
/// lower two-column block. The New sheet and the More sheet share it.
library;

import 'package:flutter/material.dart';

/// One row of a phone sheet: [leading] beside [label], with optional
/// [trailing] at the right, tapped to run [onTap].
final class SheetRow extends StatelessWidget {
  /// The row of [label], tapped to run [onTap]; [actionKey] is the key the
  /// row is found by.
  const new({
    required this.leading,
    required this.label,
    required this.onTap,
    this.actionKey,
    this.trailing,
    this.labelStyle,
    super.key,
  });

  /// The glyph before the label.
  final Widget leading;

  /// The row's name.
  final String label;

  /// Runs when the row is tapped.
  final VoidCallback onTap;

  /// The key of the row's ink well, where not the widget's own key.
  final Key? actionKey;

  /// What sits at the right, or null.
  final Widget? trailing;

  /// The label's style, or the theme's body text.
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      key: actionKey,
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            children: [
              leading,
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle ?? theme.textTheme.bodyMedium,
                ),
              ),
              if (trailing case final trailing?) ...[
                const SizedBox(width: 8),
                trailing,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
