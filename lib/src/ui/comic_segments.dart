/// A titled row of exclusive choices, for the comic's look sheet (#1420).
library;

import 'package:flutter/material.dart';

/// One value of a [ComicSegments] row, and what it reads as.
typedef ComicSegment<T> = (T value, String label);

/// A [title] over a row of [options], one of them [value]; a null
/// [onChanged] leaves the row in its place, disabled.
final class ComicSegments<T> extends StatelessWidget {
  /// The row of [options] picking among them.
  const new({
    required this.title,
    required this.options,
    required this.value,
    required this.onChanged,
    this.detail,
    super.key,
  });

  /// What the row sets.
  final String title;

  /// What the value amounts to, at the end of the title's line; null for
  /// nothing.
  final String? detail;

  /// Every value offered, in order.
  final List<ComicSegment<T>> options;

  /// The value that is picked now.
  final T value;

  /// Called with the value picked; null disables the row.
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              if (detail case final detail?)
                Expanded(
                  child: Text(
                    detail,
                    textAlign: TextAlign.end,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SegmentedButton<T>(
            showSelectedIcon: false,
            segments: [
              for (final (option, label) in options)
                ButtonSegment<T>(
                  value: option,
                  label: Text(
                    label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            selected: {value},
            onSelectionChanged: onChanged == null
                ? null
                : (picked) => onChanged(picked.single),
          ),
        ],
      ),
    );
  }
}
