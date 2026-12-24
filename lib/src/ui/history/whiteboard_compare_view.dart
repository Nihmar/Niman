/// The comparison of two whiteboard versions (#1608): which cards and arrows
/// were added, removed and changed, as cards and not as lines of JSON.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_compare.dart';
import 'package:niman/src/whiteboard/whiteboard_document.dart';
import 'package:path/path.dart' as p;

/// The comparison of the whiteboard texts [oldText] and [newText].
final class WhiteboardCompareView extends StatelessWidget {
  /// Shows the differences between [oldText] and [newText].
  const new({required this.oldText, required this.newText, super.key});

  /// The older version's text.
  final String oldText;

  /// The newer version's text.
  final String newText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final comparison = WhiteboardComparison.compare(oldText, newText);
    if (comparison == null) {
      return Center(
        key: const Key('whiteboard-compare-unparsed'),
        child: Text(AppStrings.whiteboardUnreadable),
      );
    }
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
    final names = <String, String>{};
    final oldDoc = WhiteboardDocument.parse(oldText);
    final newDoc = WhiteboardDocument.parse(newText);
    for (final node in [...oldDoc.nodes, ...newDoc.nodes]) {
      names[node.id] = _nameOf(node);
    }
    return ListView(
      key: const Key('whiteboard-compare'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (comparison.cards.isNotEmpty)
          _heading(context, AppStrings.whiteboardCards),
        for (final change in comparison.cards)
          _CardChangeRow(
            key: Key('whiteboard-compare-card-${change.id}'),
            change: change,
            theme: theme,
          ),
        if (comparison.edges.isNotEmpty) ...[
          const SizedBox(height: 12),
          _heading(context, AppStrings.whiteboardArrows),
          for (final change in comparison.edges)
            ListTile(
              key: Key('whiteboard-compare-edge-${change.id}'),
              dense: true,
              leading: Icon(
                _icon(change.kind),
                color: _color(theme, change.kind),
              ),
              title: Text(
                '${names[change.edge.fromNode] ?? change.edge.fromNode} → '
                '${names[change.edge.toNode] ?? change.edge.toNode}',
              ),
              subtitle: Text(
                [
                  _label(change.kind),
                  if (change.edge.label case final label? when label.isNotEmpty)
                    label,
                  if (change.fields.isNotEmpty) change.fields.join(', '),
                ].join(' · '),
              ),
            ),
        ],
      ],
    );
  }

  static Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w600),
    ),
  );

  static String _nameOf(WhiteboardNode node) {
    if (node.isText) {
      final line = (node.text ?? '').split('\n').first.trim();
      if (line.isNotEmpty) return line;
    }
    if (node.isFile) {
      final file = node.file ?? '';
      if (file.isNotEmpty) return p.posix.basenameWithoutExtension(file);
    }
    if (node.isLink) return node.url ?? node.id;
    if (node.isGroup) return node.label ?? node.id;
    return node.id;
  }
}

final class _CardChangeRow extends StatelessWidget {
  const new({required this.change, required this.theme, super.key});

  final WhiteboardCardChange change;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final node = change.node;
    final title = WhiteboardCompareView._nameOf(node);
    final details = <String>[
      _label(change.kind),
      if (node.type.isNotEmpty) node.type,
      if (change.fields.isNotEmpty) change.fields.join(', '),
    ];
    final text = node.isText ? (node.text ?? '') : '';
    return ListTile(
      dense: true,
      leading: Icon(_icon(change.kind), color: _color(theme, change.kind)),
      title: Text(title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(details.join(' · ')),
          if (text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                text,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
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
