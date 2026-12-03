import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The format panel's button, pinned at the toolbar row's end (#1413).
///
/// Closed, it is a pilcrow on a bare button; open, the same button is
/// pressed and shows a keyboard, what a tap brings back. Its label — in the
/// tooltip and for a screen reader — says what it does, so the pilcrow is
/// never read as "show formatting marks".
final class FormatPanelButton extends StatelessWidget {
  /// The button for a panel that is [open] or not.
  const new({required this.open, required this.onPressed, super.key});

  /// Whether the panel is open.
  final bool open;

  /// What a tap does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = open
        ? AppStrings.formatPanelBack
        : AppStrings.formatPanelOpen;
    final color = open
        ? theme.colorScheme.onPrimaryContainer
        : theme.iconTheme.color ?? theme.colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      toggled: open,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: InkWell(
          key: const Key('format-panel-button'),
          // A tap never takes the focus from the editor.
          canRequestFocus: false,
          onTap: onPressed,
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: open
                ? BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(6),
                  )
                : null,
            // Material has no pilcrow icon: the glyph, at the icons' size.
            child: open
                ? Icon(Icons.keyboard_outlined, size: 20, color: color)
                : Text(
                    '¶',
                    style: TextStyle(fontSize: 20, height: 1, color: color),
                  ),
          ),
        ),
      ),
    );
  }
}
