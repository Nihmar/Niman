/// A row of a form that opens a picker: an icon, what the row sets and, at its
/// end, the value it has (the task's dates, an event's day, a rule).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/form_pair.dart';
import 'package:niman/src/ui/pointer_density.dart';

/// The row; a press anywhere on it opens the picker. Where a pointer is it
/// is one of the form's fields instead: the label on its border, the value in
/// it.
final class FormValueRow extends StatelessWidget {
  /// The row saying [label] and [value]. With no [label] the value says what
  /// it is by itself (*No due date*) and starts the row.
  const new({
    required this.icon,
    required this.value,
    required this.onPressed,
    this.label,
    this.fieldLabel,
    this.buttonKey,
    this.error = false,
    this.trailing,
    super.key,
  });

  /// The row's icon.
  final IconData icon;

  /// What the row sets, or null.
  final String? label;

  /// The field's label where the row has none, or null for [label].
  final String? fieldLabel;

  /// The value set.
  final String value;

  /// Opens the picker; null disables the row, which keeps its place.
  final VoidCallback? onPressed;

  /// The key of the button the row is.
  final Key? buttonKey;

  /// Whether the value is one that cannot be read.
  final bool error;

  /// A control after the value: what takes it back.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = this.label;
    if (pointerDense(theme)) return _field(theme);
    final text = Text(
      value,
      textAlign: label == null ? TextAlign.start : TextAlign.end,
    );
    return Row(
      children: [
        Icon(icon, size: 20, color: scheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: TextButton(
            key: buttonKey,
            onPressed: onPressed,
            style: TextButton.styleFrom(
              alignment: AlignmentDirectional.centerStart,
              foregroundColor: error ? scheme.error : null,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: label == null
                ? text
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          style: TextStyle(
                            color: onPressed == null ? null : scheme.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Flexible(child: text),
                    ],
                  ),
          ),
        ),
        ?trailing,
      ],
    );
  }

  Widget _field(ThemeData theme) {
    final scheme = theme.colorScheme;
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: buttonKey,
          onTap: onPressed,
          borderRadius: BorderRadius.circular(4),
          child: InputDecorator(
            decoration: formFieldFrame(
              label: fieldLabel ?? label,
              enabled: enabled,
              error: error,
              suffix:
                  trailing ??
                  Icon(
                    icon,
                    size: 18,
                    color: enabled
                        ? scheme.onSurfaceVariant
                        : theme.disabledColor,
                  ),
            ),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: error
                    ? scheme.error
                    : enabled
                    ? scheme.onSurface
                    : theme.disabledColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
