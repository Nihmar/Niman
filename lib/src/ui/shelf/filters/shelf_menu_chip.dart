import 'package:flutter/material.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/shelf/filters/shelf_chip.dart';
import 'package:niman/src/ui/shelf/filters/shelf_choice_row.dart';

/// A chip that opens a list of choices: a menu under a pointer, a sheet under
/// a thumb (#1523). The choice in force is checked.
final class ShelfMenuChip<T> extends StatelessWidget {
  /// A chip reading [label] over [choices], [current] checked; [onClear]
  /// shows a cross that takes the value off.
  ///
  /// The rows' keys are `'$name-0'`, `'$name-1'` and so on, in order.
  const new({
    required this.name,
    required this.label,
    required this.choices,
    required this.current,
    required this.onPicked,
    this.onClear,
    this.title,
    super.key,
  });

  /// The key prefix of the chip and its rows.
  final String name;

  /// What the chip says.
  final String label;

  /// Each value and what it is called, in the list's order.
  final List<(T, String)> choices;

  /// The value in force.
  final T current;

  /// Called with the value picked, even when it is the one in force.
  final ValueChanged<T> onPicked;

  /// Takes the value off; null leaves the chip without a cross.
  final VoidCallback? onClear;

  /// A heading over the sheet's rows.
  final String? title;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (context) => ShelfChip(
      key: Key(name),
      label: label,
      menu: true,
      selected: onClear != null,
      onClear: onClear,
      onTap: () => _open(context),
    ),
  );

  Future<void> _open(BuildContext context) async {
    // The place of the choice, not the value: a value may be null.
    final picked = await showActionSheet<int>(
      context,
      title: title,
      anchor: menuAnchorOf(context),
      items: (sheet) => [
        for (final (index, (value, text)) in choices.indexed)
          ShelfChoiceRow(
            key: Key('$name-$index'),
            label: text,
            checked: value == current,
            onTap: () => Navigator.of(sheet).pop(index),
          ),
      ],
    );
    if (picked != null) onPicked(choices[picked].$1);
  }
}
