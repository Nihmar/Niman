/// The comparison of two whiteboard versions (#1608): which cards and arrows
/// were added, removed and changed, as cards and not as lines of JSON.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/history/whiteboard_change_words.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_node_words.dart';
import 'package:niman/src/whiteboard/whiteboard_compare.dart';

/// The cards and the arrows of [comparison] that differ, a row each.
final class WhiteboardCompareView extends StatelessWidget {
  /// Shows [comparison].
  const new({required this.comparison, super.key});

  /// What differs between the two versions.
  final WhiteboardComparison comparison;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (comparison.identical) {
      return Center(
        key: const Key('whiteboard-compare-same'),
        child: Text(
          AppStrings.historyNoChanges,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }
    final rows = whiteboardChangeRows(theme, comparison);
    return ListView.builder(
      key: const Key('whiteboard-compare'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: rows.length,
      itemBuilder: (context, index) => rows[index](),
    );
  }
}

/// A row for each card and arrow of [comparison] that differs, built when it is
/// scrolled to: a whiteboard can hold thousands of cards.
List<Widget Function()> whiteboardChangeRows(
  ThemeData theme,
  WhiteboardComparison comparison,
) {
  final WhiteboardComparison(:cards, :edges) = comparison;
  final rows = _ChangeRows(theme, comparison);
  return [
    if (cards.isNotEmpty) () => rows.heading(AppStrings.whiteboardCards),
    for (final change in cards) () => rows.card(change),
    if (edges.isNotEmpty) () => rows.heading(AppStrings.whiteboardArrows),
    for (final change in edges) () => rows.arrow(change),
  ];
}

final class _ChangeRows {
  const new(this.theme, this.comparison);

  final ThemeData theme;
  final WhiteboardComparison comparison;

  Widget heading(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Text(
      text,
      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
    ),
  );

  Widget card(WhiteboardCardChange change) {
    final rewording = whiteboardCardRewording(change);
    return _row(
      key: Key('whiteboard-compare-card-${change.id}'),
      kind: change.kind,
      title: whiteboardNodeTitle(change.node),
      words: whiteboardCardWords(change),
      below: [
        if (rewording != null) ...[
          _said(AppStrings.epubReviewBefore, rewording.before),
          _said(AppStrings.epubReviewAfter, rewording.after),
        ] else if (change.kind != WhiteboardChangeKind.changed &&
            change.node.isText)
          _said(null, change.node.text ?? ''),
      ],
    );
  }

  Widget arrow(WhiteboardEdgeChange change) {
    final label = change.edge.label ?? '';
    final was = change.before?.label ?? '';
    final relabelled = change.fields.contains('label');
    return _row(
      key: Key('whiteboard-compare-edge-${change.id}'),
      kind: change.kind,
      title:
          '${_nameOf(change.edge.fromNode)} → ${_nameOf(change.edge.toNode)}',
      words: whiteboardArrowWords(change),
      below: [
        if (relabelled) ...[
          _said(AppStrings.epubReviewBefore, was),
          _said(AppStrings.epubReviewAfter, label),
        ] else if (label.isNotEmpty)
          _said(null, label),
      ],
    );
  }

  /// The card with [id] by its name; one that is in neither version is only
  /// its id in the file.
  String _nameOf(String id) => switch (comparison.names[id]) {
    final node? => whiteboardNodeTitle(node),
    null => '?',
  };

  Widget _row({
    required Key key,
    required WhiteboardChangeKind kind,
    required String title,
    required List<String> words,
    required List<Widget> below,
  }) => ListTile(
    key: key,
    dense: true,
    leading: Icon(_icon(kind), color: _color(theme, kind)),
    title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(words.isEmpty ? _label(kind) : words.join(' · ')),
        ...below,
      ],
    ),
  );

  /// [text] as it is written, after [when] it was so.
  Widget _said(String? when, String text) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Text.rich(
      TextSpan(
        children: [
          if (when != null)
            TextSpan(
              text: '$when: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          TextSpan(text: text.trim().isEmpty ? '—' : text.trim()),
        ],
      ),
      maxLines: 6,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

String _label(WhiteboardChangeKind kind) => switch (kind) {
  WhiteboardChangeKind.added => AppStrings.epubReviewKindAdded,
  WhiteboardChangeKind.removed => AppStrings.epubReviewKindRemoved,
  WhiteboardChangeKind.changed => AppStrings.epubReviewKindChanged,
};

IconData _icon(WhiteboardChangeKind kind) => switch (kind) {
  WhiteboardChangeKind.added => Icons.add_circle_outline,
  WhiteboardChangeKind.removed => Icons.remove_circle_outline,
  WhiteboardChangeKind.changed => Icons.edit_outlined,
};

Color _color(ThemeData theme, WhiteboardChangeKind kind) => switch (kind) {
  WhiteboardChangeKind.added => theme.colorScheme.primary,
  WhiteboardChangeKind.removed => theme.colorScheme.error,
  WhiteboardChangeKind.changed => theme.colorScheme.tertiary,
};
