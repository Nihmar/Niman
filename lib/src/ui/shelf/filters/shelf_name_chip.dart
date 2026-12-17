import 'package:flutter/material.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/ui/shelf/filters/shelf_chip.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_name_picker.dart';

/// The chip of an author or a series: it opens the list of names, and once
/// one is chosen it says it and has a cross to take it off (#1523).
final class ShelfNameChip extends StatelessWidget {
  /// A chip called [title] over the names [load] finds, [value] chosen;
  /// [anyLabel] is the picker's row that takes the choice off. Its key is
  /// [name].
  const new({
    required this.name,
    required this.title,
    required this.anyLabel,
    required this.value,
    required this.load,
    required this.onPicked,
    super.key,
  });

  /// The chip's key.
  final String name;

  /// What the chip says while no name is chosen.
  final String title;

  /// The picker's row for no name.
  final String anyLabel;

  /// The name chosen.
  final ShelfName? value;

  /// Finds the names.
  final ShelfNameLoader load;

  /// Called with the name chosen, or null for none.
  final ValueChanged<ShelfName?> onPicked;

  @override
  Widget build(BuildContext context) => ShelfChip(
    key: Key(name),
    label: value?.name ?? title,
    menu: true,
    selected: value != null,
    onClear: value == null ? null : () => onPicked(null),
    onTap: () => showShelfNamePicker(
      context,
      title: title,
      anyLabel: anyLabel,
      current: value,
      load: load,
      onPicked: onPicked,
    ),
  );
}
