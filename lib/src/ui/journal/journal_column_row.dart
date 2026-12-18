/// One of the latest entries in the Journal's column: a book, the day, and
/// the entry's first words when there is room for them.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/templates/engine.dart';

/// A row that opens the day's entry when pressed.
final class JournalColumnRow extends StatelessWidget {
  /// The row of [day]'s entry, [height] tall.
  ///
  /// [summary] is its first words, null or empty until they are read;
  /// [selected] marks the entry on screen. [onMenu], when given, opens its
  /// menu at a right click's global position (#619).
  const new({
    required this.day,
    required this.summary,
    required this.height,
    required this.selected,
    required this.onPressed,
    this.onMenu,
    super.key,
  });

  /// The row's corner radius.
  static const double radius = 6;

  /// The entry's day.
  final DateTime day;

  /// The entry's first words.
  final String? summary;

  /// The row's height: a pointer's or a thumb's.
  final double height;

  /// Whether this is the day the journal is on.
  final bool selected;

  /// Opens the entry.
  final VoidCallback onPressed;

  /// Opens the entry's menu at a right click's position; null offers none.
  final void Function(Offset position)? onMenu;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shape = BorderRadius.circular(radius);
    final date = formatDateTime(day, 'ddd D MMM');
    final words = summary;
    return Semantics(
      button: true,
      selected: selected,
      excludeSemantics: true,
      label: words == null || words.isEmpty ? date : '$date, $words',
      onTap: onPressed,
      child: GestureDetector(
        onSecondaryTapUp: switch (onMenu) {
          final menu? => (details) => menu(details.globalPosition),
          null => null,
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Material(
            color: selected
                ? scheme.primary.withValues(alpha: 0.16)
                : Colors.transparent,
            borderRadius: shape,
            child: InkWell(
              borderRadius: shape,
              onTap: onPressed,
              child: SizedBox(
                height: height,
                child: Row(
                  children: [
                    const SizedBox(width: 10),
                    Icon(
                      Icons.menu_book_outlined,
                      size: 18,
                      color: selected
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      date,
                      maxLines: 1,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: selected ? FontWeight.w600 : null,
                      ),
                    ),
                    if (words != null && words.isNotEmpty)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8, right: 10),
                          child: Text(
                            words,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
