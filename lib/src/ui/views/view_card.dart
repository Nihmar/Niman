import 'package:flutter/material.dart';
import 'package:niman/src/ui/projects/sheet_picture.dart';
import 'package:niman/src/ui/views/view_table.dart';
import 'package:niman/src/views/view_answer.dart';

/// One note of a `view` block as a card (#1599): its picture, what it is
/// called, and its other fields. A press opens the note.
final class ViewCard extends StatelessWidget {
  /// The card of [row].
  const new({
    required this.row,
    required this.answer,
    required this.onOpen,
    required this.picture,
    this.trailing,
    super.key,
  });

  /// The note.
  final ViewRow row;

  /// The answer it is of.
  final ViewAnswer answer;

  /// Opens the note at a path.
  final ValueChanged<String> onOpen;

  /// Finds a picture.
  final ViewPicture picture;

  /// What stands beside the name; null for nothing.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final names = answer.block.fields;
    final trailing = this.trailing;
    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('view-card-${row.path}'),
        onTap: () => onOpen(row.path),
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 10, trailing == null ? 12 : 0, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final cell in row.cells)
                      if (cell.picture case final value?)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SheetPicture(
                            value: value,
                            find: (value) => picture(row, value),
                            height: 120,
                          ),
                        ),
                    Text(
                      row.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    for (final (at, cell) in row.cells.indexed)
                      if (cell.picture == null &&
                          cell.text.isNotEmpty &&
                          names[at].toLowerCase() != 'title')
                        Text(
                          cell.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                          semanticsLabel: '${answer.labels[at]}: ${cell.text}',
                        ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
