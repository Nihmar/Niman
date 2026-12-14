/// The bar a reader's find opens above its pages (#1472, #1498): the text to
/// find, where the current hit is among the hits, the way to the next and the
/// previous, the list of every hit where the reader has one, and closing it.
/// A PDF's and a book's share it, so the two search alike.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/ui/strings.dart';

/// What the bar shows of a search, and what it asks of it.
///
/// A search has more hits than it counts when it stopped at a limit:
/// [truncated] says so, and the bar writes the count with a `+`.
abstract interface class ReaderFindSource implements Listenable {
  /// How many hits there are so far.
  int get count;

  /// The hit being shown, from 1; 0 while none is.
  int get current;

  /// Whether the search stopped at its limit, with more hits to come.
  bool get truncated;

  /// Whether the document is still being searched.
  bool get searching;

  /// Whether the text searched is not empty.
  bool get hasQuery;

  /// Searches for [text]; an empty text clears the hits.
  void find(String text);

  /// Goes to the next hit, wrapping to the first.
  void next();

  /// Goes to the previous hit, wrapping to the last.
  void previous();
}

/// The find bar of a reader, over [source]; [onClose] puts it away, and
/// [onList], where there is one, opens the list of every hit.
final class ReaderFindBar extends StatefulWidget {
  /// The bar for [source].
  const new({
    required this.source,
    required this.onClose,
    this.onList,
    this.initialText,
    super.key,
  });

  /// The search it shows and drives.
  final ReaderFindSource source;

  /// Called when the bar is closed.
  final VoidCallback onClose;

  /// Opens the list of every hit; null where the reader has none.
  final VoidCallback? onList;

  /// The text the bar opens with, which the reader is already searching for
  /// (#1510): a hit of the library search opens the book on its words. The
  /// keyboard is not raised for it.
  final String? initialText;

  @override
  State<ReaderFindBar> createState() => _ReaderFindBarState();
}

final class _ReaderFindBarState extends State<ReaderFindBar> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initialText,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String _status(ReaderFindSource source) {
    if (!source.hasQuery) return '';
    if (source.count == 0) {
      return source.searching ? '...' : AppStrings.searchNoMatches;
    }
    final more = source.truncated ? '+' : '';
    final busy = source.searching ? '...' : '';
    return '${source.current} / ${source.count}$more$busy';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final source = widget.source;
    return Material(
      color: theme.colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: ListenableBuilder(
          listenable: source,
          builder: (context, _) => Row(
            children: [
              Expanded(
                child: CallbackShortcuts(
                  bindings: {
                    const SingleActivator(LogicalKeyboardKey.escape):
                        widget.onClose,
                  },
                  child: TextField(
                    key: const Key('reader-find-field'),
                    controller: _text,
                    autofocus: widget.initialText == null,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: AppStrings.editorFindHint,
                      isDense: true,
                      border: InputBorder.none,
                    ),
                    onChanged: source.find,
                    onSubmitted: (_) => source.next(),
                  ),
                ),
              ),
              Text(
                _status(source),
                key: const Key('reader-find-status'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (widget.onList case final list?)
                IconButton(
                  key: const Key('reader-find-list'),
                  tooltip: AppStrings.readerFindListTooltip,
                  icon: const Icon(Icons.list),
                  visualDensity: VisualDensity.compact,
                  onPressed: source.count == 0 ? null : list,
                ),
              IconButton(
                key: const Key('reader-find-previous'),
                tooltip: AppStrings.editorFindPreviousTooltip,
                icon: const Icon(Icons.keyboard_arrow_up),
                visualDensity: VisualDensity.compact,
                onPressed: source.count == 0 ? null : source.previous,
              ),
              IconButton(
                key: const Key('reader-find-next'),
                tooltip: AppStrings.editorFindNextTooltip,
                icon: const Icon(Icons.keyboard_arrow_down),
                visualDensity: VisualDensity.compact,
                onPressed: source.count == 0 ? null : source.next,
              ),
              IconButton(
                key: const Key('reader-find-close'),
                tooltip: AppStrings.editorFindCloseTooltip,
                icon: const Icon(Icons.close),
                visualDensity: VisualDensity.compact,
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
