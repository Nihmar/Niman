import 'package:flutter/material.dart';
import 'package:niman/src/editor/toolbar_item.dart';

/// The heading strip of the format panel's Paragraph tab (#1413): body text
/// and the six heading levels in one row, the caret's level filled.
///
/// Body is a little wider than the levels, which are named `H1` to `H6`;
/// the full name of each is what a screen reader hears.
final class FormatPanelHeadings extends StatelessWidget {
  /// The strip of [items] (body first, then the levels), pressing through
  /// [actions] and lit by [active].
  const new({
    required this.items,
    required this.actions,
    required this.active,
    this.dense = false,
    super.key,
  });

  /// The controls, in order.
  final List<ToolbarItem> items;

  /// What each control does.
  final Map<ToolbarItem, VoidCallback> actions;

  /// The formats on at the caret.
  final Set<ToolbarItem> active;

  /// Whether the strip is the popover's: 32 px tall, for a pointer.
  final bool dense;

  /// The strip's height: a thumb's target.
  static const double height = 52;

  /// The strip's height in the desktop's popover.
  static const double denseHeight = 32;

  static const double _gap = 4;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: dense ? denseHeight : height,
      child: Row(
        children: [
          for (final (index, item) in items.indexed) ...[
            if (index > 0) const SizedBox(width: _gap),
            Expanded(
              flex: item.headingLevel == null ? 3 : 2,
              child: _cell(context, item),
            ),
          ],
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, ToolbarItem item) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final on = active.contains(item);
    final color = on ? scheme.onPrimaryContainer : scheme.onSurface;
    final level = item.headingLevel;
    return Semantics(
      key: Key('format-panel-${item.id}'),
      button: true,
      toggled: on,
      label: item.label,
      onTap: () => actions[item]?.call(),
      excludeSemantics: true,
      child: Material(
        color: on ? scheme.primaryContainer : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(dense ? 9 : 12),
          side: BorderSide(
            color: on ? scheme.primaryContainer : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          // A tap never takes the focus from the editor.
          canRequestFocus: false,
          onTap: () => actions[item]?.call(),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                level == null ? item.label : 'H$level',
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: level == null ? FontWeight.w600 : FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
