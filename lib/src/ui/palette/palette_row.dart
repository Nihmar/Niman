import 'package:flutter/material.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/rail/rail_item.dart' show railTint;

/// One row of the palette's list: highlighted while selected.
final class PaletteRow extends StatelessWidget {
  /// A row showing [child], [selected] or not.
  const new({
    required this.selected,
    required this.onTap,
    required this.onHover,
    required this.child,
    this.anchor,
    super.key,
  });

  /// Whether this is the row ↵ runs.
  final bool selected;

  /// The key the selected row carries, for the list to scroll to it.
  final GlobalKey? anchor;

  /// The row was tapped.
  final VoidCallback onTap;

  /// The pointer moved on this row: not the row under a pointer at rest, as
  /// one does when the arrows scroll the list, or the palette opens there.
  final VoidCallback onHover;

  /// What the row shows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      key: anchor,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Material(
        color: selected ? railTint(theme.colorScheme) : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        // Not the ink's own hover, nor `onEnter`: both also tell of a row that
        // scrolled under the pointer, which took the selection from the arrows.
        child: MouseRegion(
          onHover: (_) => onHover(),
          child: InkWell(
            borderRadius: BorderRadius.circular(6),
            // The field keeps the keyboard: a row that took the focus left
            // the arrows and Alt+P doing nothing until Tab put it back.
            canRequestFocus: false,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: thumbDense(theme) ? thumbTarget : 0,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  heightFactor: 1,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
