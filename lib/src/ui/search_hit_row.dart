import 'package:flutter/material.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/search_repo.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/search_excerpt_slot.dart';
import 'package:niman/src/ui/search_hit_path.dart';
import 'package:niman/src/ui/search_passages.dart';
import 'package:niman/src/ui/search_snippet.dart';

/// One note row of the search results: the hit's title, its path, and its
/// snippet — or, for a word hit that carries none, the excerpt read from
/// the note as the row is built.
final class SearchHitRow extends StatelessWidget {
  /// Creates the row for [hit].
  const new({
    required this.hit,
    required this.current,
    required this.excerpt,
    required this.onTap,
    required this.onLongPress,
    required this.onMenu,
    required this.onNewTab,
    this.passages,
    this.passagesExpanded,
    this.onTogglePassages,
    super.key,
  });

  /// The note the row lists.
  final SearchHit hit;

  /// Whether the row is the hit last opened or stepped to (#712).
  final bool current;

  /// The excerpt being read for a hit without a snippet, or null when
  /// there is none to read.
  final Future<String>? excerpt;

  /// The passages being read for a hit without a snippet (#1505): its best
  /// passage and how many matches it holds, which take the place of
  /// [excerpt] when given.
  final Future<PassageSet?>? passages;

  /// Whether the hit's other passages are open, kept by the list so a row
  /// scrolled away and back is as it was left; null to keep it in the row.
  final bool? passagesExpanded;

  /// Opens or closes the hit's other passages, on a tap on its count.
  final VoidCallback? onTogglePassages;

  /// Opens the hit.
  final VoidCallback onTap;

  /// Opens the hit's menu, as a long press does on a phone.
  final VoidCallback onLongPress;

  /// Opens the hit's menu at the pointer, on a right click.
  final ValueChanged<Rect> onMenu;

  /// Opens the hit in a new tab, on a middle click.
  final VoidCallback onNewTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // A hit's pointer ways in (#712): a right click opens its menu at the
    // pointer, a middle click opens it in a new tab.
    return GestureDetector(
      onSecondaryTapUp: (details) =>
          onMenu(menuAnchorAt(details.globalPosition)),
      onTertiaryTapUp: (_) => onNewTab(),
      child: ListTile(
        key: Key('search-hit-${hit.path}'),
        selected: current,
        selectedTileColor: theme.colorScheme.secondaryContainer,
        title: Text(hit.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: switch ((hit.snippet.isNotEmpty, passages, excerpt)) {
          (true, _, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [SearchHitPath(hit.path), SearchSnippet(hit.snippet)],
          ),
          (_, final passages?, _) => FutureBuilder<PassageSet?>(
            future: passages,
            builder: (context, found) => SearchPassages(
              path: hit.path,
              passages: found.data,
              loading: found.connectionState != ConnectionState.done,
              expanded: passagesExpanded,
              onToggle: onTogglePassages,
            ),
          ),
          (_, _, final excerpt?) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SearchHitPath(hit.path),
              FutureBuilder<String>(
                future: excerpt,
                builder: (context, excerpt) => SearchExcerptSlot(
                  snippet: excerpt.data,
                  loading: excerpt.connectionState != ConnectionState.done,
                ),
              ),
            ],
          ),
          _ => SearchHitPath(hit.path),
        },
        onTap: onTap,
        onLongPress: onLongPress,
      ),
    );
  }
}
