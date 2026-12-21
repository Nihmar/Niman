import 'package:flutter/material.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/ui/search_excerpt_slot.dart';
import 'package:niman/src/ui/search_hit_path.dart';
import 'package:niman/src/ui/search_passage_group.dart';
import 'package:niman/src/ui/search_snippet.dart';
import 'package:niman/src/ui/strings.dart';

/// What a word hit shows under its title: the path with how many matches
/// the note holds at its right end, the note's best passage, and — when
/// there are other passages and the count is tapped — the others (#1505).
///
/// Nothing here takes room that is not there from the first frame (#1044):
/// the count sits on the path's own line, on the side the line grows from,
/// and the passage has its two lines whether it has come or not. Only the
/// user's tap on the count makes the row taller.
final class SearchPassages extends StatefulWidget {
  /// Creates the lines for the note at [path] and its [passages].
  const new({
    required this.path,
    required this.passages,
    required this.loading,
    this.expanded,
    this.onToggle,
    super.key,
  });

  /// The note's library-relative path.
  final String path;

  /// The note's passages, or null when they have not come or there are none.
  final PassageSet? passages;

  /// Whether they are still being read.
  final bool loading;

  /// Whether the other passages are open, kept by the owner of the list so
  /// a row scrolled away and back is as it was left; null to keep it here.
  final bool? expanded;

  /// Called on a tap on the count, when there are other passages.
  final VoidCallback? onToggle;

  @override
  State<SearchPassages> createState() => _SearchPassagesState();
}

final class _SearchPassagesState extends State<SearchPassages> {
  bool _open = false;

  bool get _expanded => widget.expanded ?? _open;

  void _toggle() {
    widget.onToggle?.call();
    if (widget.expanded == null) setState(() => _open = !_open);
  }

  @override
  Widget build(BuildContext context) {
    final set = widget.passages;
    final present = set != null && set.passages.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SearchHitPath(
          widget.path,
          trailing: present ? _count(Theme.of(context), set) : null,
        ),
        SearchPassageGroup(
          open: present && _expanded && set.passages.length > 1,
          children: [
            SearchExcerptSlot(
              snippet: present ? set.best : null,
              loading: widget.loading,
            ),
            if (present && _expanded)
              for (final passage in set.passages.skip(1))
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 4),
                  child: SearchSnippet(passage),
                ),
          ],
        ),
      ],
    );
  }

  /// The count, which opens the other passages when there are some. It is
  /// one line of the path's own height: a longer touch target would make
  /// every row taller.
  Widget _count(ThemeData theme, PassageSet set) {
    final count = set.count;
    final label = count == null
        ? AppStrings.searchMatchesFurther
        : set.atLeast
        ? AppStrings.searchMatchesAtLeast(count)
        : AppStrings.searchMatches(count);
    final color = theme.colorScheme.primary;
    final text = Text(
      label,
      key: const Key('search-passages-count'),
      style: theme.textTheme.bodySmall?.copyWith(color: color),
    );
    if (set.passages.length < 2) {
      return Padding(padding: const EdgeInsets.only(left: 8), child: text);
    }
    return InkWell(
      key: const Key('search-passages-toggle'),
      borderRadius: BorderRadius.circular(4),
      onTap: _toggle,
      child: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            text,
            Icon(
              _expanded ? Icons.expand_less : Icons.expand_more,
              size: 14,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}
