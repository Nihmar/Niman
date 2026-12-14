import 'package:flutter/material.dart';
import 'package:niman/src/ui/search_snippet.dart';

/// The room for a word hit's excerpt, two lines whether it has arrived or
/// not (#1044): the row is its final height from the first frame, so
/// nothing slides under the pointer while the excerpts load. While it is on
/// its way a faint bar holds the line.
final class SearchExcerptSlot extends StatelessWidget {
  /// Creates the slot for [snippet], which is empty or null when there is
  /// none; [loading] while it is being read.
  const new({required this.snippet, required this.loading, super.key});

  /// The excerpt, with its matches in `<mark>` tags.
  final String? snippet;

  /// Whether the excerpt is still being read.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final snippet = this.snippet;
    return Stack(
      children: [
        // Two lines of the snippet's own style, drawn as nothing.
        const Opacity(opacity: 0, child: Text('\n', maxLines: 2)),
        if (snippet != null && snippet.isNotEmpty)
          SearchSnippet(snippet)
        else if (loading)
          Positioned(
            left: 0,
            top: 5,
            width: 140,
            height: 8,
            child: DecoratedBox(
              key: const Key('search-excerpt-skeleton'),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurface
                    .withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
      ],
    );
  }
}
