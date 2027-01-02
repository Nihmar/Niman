/// The day page's card for the day's entry: its first words when it exists,
/// and the button that opens it or starts it. Where a pointer is the whole row
/// is that button.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/journal/journal_day_section.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/strings.dart';

/// The entry's card. Its height is the same whether the entries have been
/// read, the day has one or not, and its words have arrived: nothing under
/// it moves.
final class JournalDayEntry extends StatelessWidget {
  /// The card of a day that [hasEntry] or not; [loaded] says whether the
  /// days with an entry are known yet.
  ///
  /// [text] is the entry's first words, null until they are read;
  /// [onPressed] opens the entry, or makes it.
  const new({
    required this.loaded,
    required this.hasEntry,
    required this.text,
    required this.onPressed,
    super.key,
  });

  /// The card's height: two lines of text at the size they are read at, and
  /// the button beside them.
  static double heightOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(40) + 28;

  /// Whether the days with an entry have been read.
  final bool loaded;

  /// Whether the day has an entry.
  final bool hasEntry;

  /// The entry's first words, once read.
  final String? text;

  /// Opens the day's entry, or makes it.
  final VoidCallback onPressed;

  /// The pointer's row, as tall whatever it holds.
  Widget _row(ThemeData theme, String body) {
    final quiet = theme.colorScheme.onSurfaceVariant;
    return SizedBox(
      key: const Key('journal-page-entry'),
      height: 36,
      child: !loaded
          ? null
          : Material(
              type: MaterialType.transparency,
              child: InkWell(
                key: Key(hasEntry ? 'journal-page-open' : 'journal-page-write'),
                onTap: onPressed,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    spacing: 10,
                    children: [
                      Icon(
                        hasEntry
                            ? Icons.menu_book_outlined
                            : Icons.edit_outlined,
                        size: 18,
                        color: quiet,
                      ),
                      Expanded(
                        child: Text(
                          body,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: hasEntry ? null : quiet,
                          ),
                        ),
                      ),
                      Text(
                        hasEntry
                            ? AppStrings.journalOpenEntry
                            : AppStrings.actionCreate,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: quiet,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = switch ((loaded, hasEntry)) {
      (false, _) => '',
      (true, true) => text ?? '',
      (true, false) => AppStrings.journalNoEntry,
    };
    if (pointerDense(theme)) return _row(theme, body);
    return Container(
      key: const Key('journal-page-entry'),
      height: heightOf(context),
      padding: const EdgeInsets.fromLTRB(16, 0, 10, 0),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: hasEntry ? null : scheme.onSurfaceVariant,
              ),
            ),
          ),
          if (loaded) ...[
            const SizedBox(width: 12),
            if (hasEntry)
              JournalSectionButton(
                key: const Key('journal-page-open'),
                icon: Icons.menu_book_outlined,
                label: AppStrings.journalOpenEntry,
                onPressed: onPressed,
              )
            else
              JournalSectionButton(
                key: const Key('journal-page-write'),
                icon: Icons.edit_outlined,
                label: AppStrings.actionCreate,
                onPressed: onPressed,
              ),
          ],
        ],
      ),
    );
  }
}
