import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';

/// One chip of the Shelf's filters (#1523).
///
/// A chip shows that it is on by its colour alone, with no check mark: the
/// chips before it and after it stay where they are when it is tapped. One
/// that opens a menu ends in the menu's arrow; one that carries a value ends
/// in a cross that takes it off.
final class ShelfChip extends StatelessWidget {
  /// A chip reading [label], [selected] when its filter is on.
  const new({
    required this.label,
    required this.onTap,
    this.selected = false,
    this.onClear,
    this.menu = false,
    this.icon,
    super.key,
  });

  /// The widest a chip's words grow before they are cut short.
  static const double maxLabelWidth = 180;

  /// What the chip says.
  final String label;

  /// Called when the chip is tapped.
  final VoidCallback onTap;

  /// Whether the filter is on.
  final bool selected;

  /// Takes the chip's value off; the chip has a cross while it is set.
  final VoidCallback? onClear;

  /// Whether the tap opens a menu.
  final bool menu;

  /// An outline icon before the label.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dense = pointerDense(theme);
    return FilterChip(
      showCheckmark: false,
      selected: selected,
      onSelected: (_) => onTap(),
      onDeleted: onClear,
      deleteIcon: const Icon(Icons.close, size: 18),
      deleteButtonTooltipMessage: AppStrings.actionClear,
      avatar: icon == null ? null : Icon(icon, size: 18),
      label: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxLabelWidth),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            if (menu && onClear == null) ...[
              const SizedBox(width: 2),
              const Icon(Icons.arrow_drop_down, size: 18),
            ],
          ],
        ),
      ),
      visualDensity: dense ? VisualDensity.compact : VisualDensity.standard,
      materialTapTargetSize: dense
          ? MaterialTapTargetSize.shrinkWrap
          : MaterialTapTargetSize.padded,
    );
  }
}
