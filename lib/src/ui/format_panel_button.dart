import 'package:flutter/material.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/strings.dart';

/// The format panel's button, pinned at the toolbar row's end (#1413).
///
/// Closed, it is a pilcrow on a bare button; open, the same button is
/// pressed and shows a keyboard, what a tap brings back. Its label — in the
/// tooltip and for a screen reader — says what it does, so the pilcrow is
/// never read as "show formatting marks".
final class FormatPanelButton extends StatelessWidget {
  /// The button for a panel that is [open] or not.
  const new({
    required this.open,
    required this.onPressed,
    this.dense = false,
    super.key,
  });

  /// Whether the panel is open.
  final bool open;

  /// What a tap does.
  final VoidCallback onPressed;

  /// The desktop's dense bar, where the panel is a popover: the glyph is as
  /// large as the bar's icons and stays a pilcrow, there is no keyboard to
  /// go back to.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = dense ? 18.0 : 20.0;
    final label = open && !dense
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
        // The popover's key, where a keyboard is there to press it.
        message: dense
            ? tooltipWithKeys(
                label,
                AppKeyMap.current.value.bindingOf(AppCommand.formatPanel),
              )
            : label,
        excludeFromSemantics: true,
        child: InkWell(
          key: const Key('format-panel-button'),
          // A tap never takes the focus from the editor.
          canRequestFocus: false,
          onTap: onPressed,
          // A thumb's button is the whole 48 dp row, its pill inside.
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 2,
              vertical: dense ? 0 : 6,
            ),
            child: Container(
              alignment: Alignment.center,
              width: dense ? 30 : 44,
              decoration: open
                  ? BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(dense ? 6 : 18),
                    )
                  : null,
              // Material has no pilcrow icon: the glyph, at the icons' size.
              child: open && !dense
                  ? Icon(Icons.keyboard_outlined, size: size, color: color)
                  : Text(
                      '¶',
                      style: TextStyle(fontSize: size, height: 1, color: color),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
