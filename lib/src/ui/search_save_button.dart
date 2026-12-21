import 'package:flutter/material.dart';
import 'package:niman/src/ui/search_memory.dart';
import 'package:niman/src/ui/strings.dart';

/// The bookmark in the search bar (#1462): outline while the box's query is
/// not saved, filled once it is, and a tap saves it or takes it out. Off
/// while the box is empty, and in its place all the same, so nothing on the
/// row moves under a thumb already on it.
final class SearchSaveButton extends StatelessWidget {
  /// A button for the query in [query], saved in [memory].
  const new({
    required this.query,
    required this.memory,
    this.dense = true,
    super.key,
  });

  /// The query box's text.
  final TextEditingController query;

  /// Where the saved searches are kept.
  final SearchMemory memory;

  /// Whether the button is drawn compact: not in an app bar's row of icons.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([query, memory]),
      builder: (context, _) {
        final text = query.text.trim();
        final saved = memory.isSavedQuery(text);
        return IconButton(
          key: const Key('search-save'),
          tooltip: saved
              ? AppStrings.searchUnsaveQuery
              : AppStrings.searchSaveQuery,
          isSelected: saved,
          icon: const Icon(Icons.bookmark_border),
          selectedIcon: const Icon(Icons.bookmark),
          style: dense
              ? const ButtonStyle(visualDensity: VisualDensity.compact)
              : null,
          onPressed: text.isEmpty ? null : () => memory.toggleSaved(text),
        );
      },
    );
  }
}
