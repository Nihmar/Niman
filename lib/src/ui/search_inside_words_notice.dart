import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// What the screen shows of a word search that found no whole word (#1504).
enum InsideWords {
  /// Nothing: the results are a search of their own.
  off,

  /// The results are the search's words found inside words, from the index.
  retry,

  /// The index could not say, and no note was read: the scan is offered.
  offer,
}

/// The line over the results of a word search that found no whole word: it
/// was run again inside words by itself, or — [offer] — the index could not
/// answer and reading every note is the user's to ask for (#1504).
final class SearchInsideWordsNotice extends StatelessWidget {
  /// Creates the line; [onSearch] reads the notes, for the [offer].
  const new({required this.offer, required this.onSearch, super.key});

  /// Whether the retry could not be answered by the index.
  final bool offer;

  /// Switches Contains on and runs it.
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      key: const Key('search-inside-words'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: offer
            ? Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(AppStrings.searchNoWholeWords, style: style),
                  TextButton(
                    key: const Key('search-inside-words-scan'),
                    onPressed: onSearch,
                    child: Text(AppStrings.searchInsideWordsScan),
                  ),
                ],
              )
            : Text(AppStrings.searchInsideWords, style: style),
      ),
    );
  }
}
