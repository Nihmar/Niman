/// The pointer's **Source | Live | Read** switch in the note's status bar:
/// how the note is shown, each way in sight with the one on marked.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// One word for each way the note can be shown.
///
/// Drawn by hand for the reason `NoteModeToggle`, its thumb-sized sister, is.
final class NoteModeSwitch extends StatelessWidget {
  /// The ways a note has: two editors with [onToggleEditorKind], one without
  /// it, and Read beside them while [readable].
  const new({
    required this.showPreview,
    required this.showWysiwyg,
    required this.readable,
    required this.onTogglePreview,
    required this.onToggleEditorKind,
    required this.locked,
    super.key,
  });

  /// Whether the read view is the one on screen.
  final bool showPreview;

  /// Whether the live editor is the note's.
  final bool showWysiwyg;

  /// Whether the note has a read view to go to.
  final bool readable;

  /// Flips the note between its editor and its read view.
  final VoidCallback? onTogglePreview;

  /// Flips the note between its editors; null where the library has one.
  final VoidCallback? onToggleEditorKind;

  /// Whether the note has one way alone — a todo.txt — and the switch is
  /// there but off.
  final bool locked;

  /// Shows the editor asked for, out of the read view if it is there.
  void _edit({required bool wysiwyg}) {
    if (wysiwyg != showWysiwyg) onToggleEditorKind?.call();
    if (showPreview) onTogglePreview?.call();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final halves = [
      if (onToggleEditorKind != null) ...[
        _half(
          context,
          id: 'source',
          label: AppStrings.switchToSourceLabel,
          tooltip: AppStrings.switchToSourceTooltip,
          selected: !showPreview && !showWysiwyg,
          onTap: () => _edit(wysiwyg: false),
        ),
        _half(
          context,
          id: 'live',
          label: AppStrings.switchToWysiwygLabel,
          tooltip: AppStrings.switchToWysiwygTooltip,
          selected: !showPreview && showWysiwyg,
          onTap: () => _edit(wysiwyg: true),
        ),
      ] else
        _half(
          context,
          id: 'edit',
          label: AppStrings.noteModeEdit,
          tooltip: AppStrings.showEditorTooltip,
          selected: !showPreview,
          onTap: () => _edit(wysiwyg: showWysiwyg),
        ),
      if (readable)
        _half(
          context,
          id: 'read',
          label: AppStrings.noteModeRead,
          tooltip: AppStrings.showPreviewTooltip,
          selected: showPreview,
          onTap: () => onTogglePreview?.call(),
        ),
    ];
    return Container(
      key: const Key('note-mode-switch'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(4)),
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: halves),
    );
  }

  Widget _half(
    BuildContext context, {
    required String id,
    required String label,
    required String tooltip,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      enabled: !locked,
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: InkWell(
          key: Key('note-mode-$id'),
          // The one already on is no switch to press.
          onTap: locked || selected ? null : onTap,
          child: Ink(
            color: selected ? scheme.primary.withValues(alpha: 0.14) : null,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: locked
                    ? scheme.onSurface.withValues(alpha: 0.38)
                    : selected
                    ? scheme.primary
                    : scheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w600 : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
