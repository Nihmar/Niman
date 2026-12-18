import 'package:flutter/material.dart';
import 'package:niman/src/ui/palette/palette_chips.dart';
import 'package:niman/src/ui/palette/palette_filter.dart';
import 'package:niman/src/ui/strings.dart';

/// The palette's field, with the chips at its right — under it where the
/// panel is too narrow to hold both, as on a phone.
final class PaletteField extends StatelessWidget {
  /// The field over [controller], the [chips] with [selected] on.
  const new({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.chips,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  /// The width the chips fit beside the field from.
  static const double chipsBeside = 520;

  /// What is typed.
  final TextEditingController controller;

  /// The text changed.
  final ValueChanged<String> onChanged;

  /// Enter, as a field's submit.
  final VoidCallback onSubmitted;

  /// The chips on offer.
  final List<PaletteFilter> chips;

  /// The chip on show.
  final PaletteFilter selected;

  /// A chip was tapped.
  final ValueChanged<PaletteFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      key: const Key('palette-field'),
      controller: controller,
      autofocus: true,
      onChanged: onChanged,
      onSubmitted: (_) => onSubmitted(),
      decoration: InputDecoration(
        hintText: AppStrings.paletteHint,
        prefixIcon: const Icon(Icons.search),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
      ),
    );
    final row = PaletteChips(
      shown: chips,
      selected: selected,
      onSelected: onSelected,
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= chipsBeside
          ? Row(
              children: [
                Expanded(child: field),
                row,
                const SizedBox(width: 10),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                field,
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: row,
                  ),
                ),
              ],
            ),
    );
  }
}
