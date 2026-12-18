import 'package:flutter/material.dart';
import 'package:niman/src/ui/palette/palette_filter.dart';

/// The chips at the right of the palette's field: All, Notes, Tasks,
/// Commands, the one on show filled. They take a tap and never the focus:
/// the field keeps the keyboard, and Tab moves between them.
final class PaletteChips extends StatelessWidget {
  /// The [shown] chips, [selected] among them; [onSelected] hears a tap.
  const new({
    required this.shown,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// The chips on offer: those of a feature that is off are not.
  final List<PaletteFilter> shown;

  /// The one on show.
  final PaletteFilter selected;

  /// A chip was tapped.
  final ValueChanged<PaletteFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ExcludeFocus(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final filter in shown)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: ChoiceChip(
                key: Key('palette-chip-${filter.name}'),
                label: Text(filter.label),
                selected: filter == selected,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                side: BorderSide(color: scheme.outlineVariant),
                labelStyle: theme.textTheme.labelMedium,
                onSelected: (_) => onSelected(filter),
              ),
            ),
        ],
      ),
    );
  }
}
