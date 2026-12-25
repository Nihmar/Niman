import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/ui/projects/sheet_picture.dart';
import 'package:niman/src/views/view_answer.dart';

/// Finds the file of the picture a value of a row names.
typedef ViewPicture = Future<String?> Function(ViewRow row, String value);

/// What [group] is headed.
String viewGroupName(ViewGroup group) => group.name.isEmpty ? '—' : group.name;

/// The notes of a `view` block as a table (#1599): a row for each, a column for
/// each field, and a line over the rows of each value it groups by. A press on
/// a row opens its note. Wider than the note, it scrolls sideways.
final class ViewTable extends StatelessWidget {
  /// The table of [answer].
  const new({
    required this.answer,
    required this.onOpen,
    required this.picture,
    super.key,
  });

  /// The notes.
  final ViewAnswer answer;

  /// Opens the note at a path.
  final ValueChanged<String> onOpen;

  /// Finds a picture.
  final ViewPicture picture;

  /// How narrow a column is at least.
  static const double _least = 108;

  /// How much wider than the others the first is.
  static const double _first = 1.6;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final grouped = answer.block.group != null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = answer.labels.length;
        final width = math.max(
          constraints.maxWidth,
          _least * (columns - 1 + _first),
        );
        final unit = width / (columns - 1 + _first);
        Widget line(List<Widget> cells) => Row(
          children: [
            for (final (at, cell) in cells.indexed)
              SizedBox(
                width: at == 0 ? unit * _first : unit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: cell,
                ),
              ),
          ],
        );
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                line([
                  for (final label in answer.labels)
                    Text(
                      label,
                      style: muted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ]),
                // A column for each: a note with two values is in two groups.
                for (final group in answer.groups)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (grouped)
                        Container(
                          color: scheme.surfaceContainer,
                          padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                          child: Text(
                            '${viewGroupName(group)} · ${group.count}',
                            style: theme.textTheme.labelLarge,
                          ),
                        ),
                      for (final row in group.rows)
                        InkWell(
                          key: Key('view-row-${row.path}'),
                          onTap: () => onOpen(row.path),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: scheme.outlineVariant),
                              ),
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 40),
                              child: line([
                                for (final cell in row.cells) _cell(row, cell),
                              ]),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _cell(ViewRow row, ViewCell cell) => switch (cell.picture) {
    final value? => Align(
      alignment: AlignmentDirectional.centerStart,
      child: SheetPicture(
        value: value,
        find: (value) => picture(row, value),
        height: 40,
      ),
    ),
    null => Text(cell.text, maxLines: 2, overflow: TextOverflow.ellipsis),
  };
}
