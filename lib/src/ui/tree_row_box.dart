import 'package:flutter/material.dart';

/// The check box a row or a tile wears while the selection is on, or by the
/// desktop's setting (#1549): `check_box` marked, `check_box_outline_blank`
/// not, in a slot of the size it is given, so the row's other parts keep
/// their places whether it is marked or not.
///
/// A tap on it marks or lets go and nothing else; the row's own tap is
/// behind it. It tells a reader of the screen what it is and whether it is
/// checked, under the row's name.
final class TreeRowBox extends StatelessWidget {
  /// A box for the row named [label], [marked] or not.
  const new({
    required this.marked,
    required this.label,
    required this.onToggle,
    required this.width,
    required this.height,
    this.iconSize = 22,
    super.key,
  });

  /// Whether the row is marked.
  final bool marked;

  /// The row's name, which the box is the check box of.
  final String label;

  /// Marks the row, or lets it go.
  final VoidCallback onToggle;

  /// The slot's size.
  final double width;

  /// The slot's height.
  final double height;

  /// The glyph's size.
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      checked: marked,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onToggle,
        child: SizedBox(
          width: width,
          height: height,
          child: Center(
            child: ExcludeSemantics(
              child: Icon(
                marked ? Icons.check_box : Icons.check_box_outline_blank,
                size: iconSize,
                color: marked ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
