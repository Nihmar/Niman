/// The formats on offer for one kind of file, as chips (#1548).
library;

import 'package:flutter/material.dart';

/// A group of chips of which one is chosen.
final class ConvertFormatChips<T> extends StatelessWidget {
  /// Chips for [values], named by [label]; [value] is the one chosen and
  /// [onChanged] hears another. [keyPrefix] makes each chip's key.
  const new({
    required this.values,
    required this.value,
    required this.label,
    required this.onChanged,
    required this.keyPrefix,
    super.key,
  });

  /// What can be chosen.
  final List<T> values;

  /// What is chosen.
  final T value;

  /// A choice's name.
  final String Function(T value) label;

  /// A choice was made.
  final ValueChanged<T> onChanged;

  /// The start of each chip's key; the value's name ends it.
  final String keyPrefix;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final each in values)
        ChoiceChip(
          key: Key('$keyPrefix-${(each as Enum).name}'),
          label: Text(label(each)),
          selected: each == value,
          showCheckmark: false,
          onSelected: (_) => onChanged(each),
        ),
    ],
  );
}
