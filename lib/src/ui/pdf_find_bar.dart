/// The bar a PDF's find opens above its pages (#1472): the text to find,
/// where the current hit is among the hits, the way to the next and the
/// previous, and closing it.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// What the bar shows of a search, and what it asks of it.
abstract interface class PdfFindSource implements Listenable {
  /// How many hits there are so far.
  int get count;

  /// The hit being shown, from 1; 0 while none is.
  int get current;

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

/// The find bar of a PDF, over [source]; [onClose] puts it away.
final class PdfFindBar extends StatefulWidget {
  /// The bar for [source].
  const new({required this.source, required this.onClose, super.key});

  /// The search it shows and drives.
  final PdfFindSource source;

  /// Called when the bar is closed.
  final VoidCallback onClose;

  @override
  State<PdfFindBar> createState() => _PdfFindBarState();
}

final class _PdfFindBarState extends State<PdfFindBar> {
  final TextEditingController _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String _status(PdfFindSource source) {
    if (!source.hasQuery) return '';
    if (source.count == 0) {
      return source.searching ? '...' : AppStrings.searchNoMatches;
    }
    return '${source.current} / ${source.count}${source.searching ? '...' : ''}';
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
                child: TextField(
                  key: const Key('pdf-find-field'),
                  controller: _text,
                  autofocus: true,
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
              Text(
                _status(source),
                key: const Key('pdf-find-status'),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              IconButton(
                key: const Key('pdf-find-previous'),
                tooltip: AppStrings.editorFindPreviousTooltip,
                icon: const Icon(Icons.keyboard_arrow_up),
                visualDensity: VisualDensity.compact,
                onPressed: source.count == 0 ? null : source.previous,
              ),
              IconButton(
                key: const Key('pdf-find-next'),
                tooltip: AppStrings.editorFindNextTooltip,
                icon: const Icon(Icons.keyboard_arrow_down),
                visualDensity: VisualDensity.compact,
                onPressed: source.count == 0 ? null : source.next,
              ),
              IconButton(
                key: const Key('pdf-find-close'),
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
