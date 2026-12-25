import 'package:flutter/material.dart';
import 'package:niman/src/ui/views/view_card.dart';
import 'package:niman/src/ui/views/view_table.dart';
import 'package:niman/src/views/view_answer.dart';

/// The notes of a `view` block as cards (#1599), as many on a line as fit, with
/// a line over the cards of each value it groups by.
final class ViewCards extends StatelessWidget {
  /// The cards of [answer].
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

  static const double _width = 160;
  static const double _gap = 10;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final room = constraints.maxWidth - 24;
      // One card alone has the whole line for its words.
      final across = answer.rows.length == 1
          ? 1
          : ((room + _gap) / (_width + _gap)).floor().clamp(1, 6);
      final width = ((room - _gap * (across - 1)) / across).floorToDouble();
      return Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (at, group) in answer.groups.indexed) ...[
              if (at > 0) const SizedBox(height: 14),
              if (answer.block.group != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '${viewGroupName(group)} · ${group.count}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              Wrap(
                spacing: _gap,
                runSpacing: _gap,
                children: [
                  for (final row in group.rows)
                    SizedBox(
                      width: width,
                      child: ViewCard(
                        row: row,
                        answer: answer,
                        onOpen: onOpen,
                        picture: picture,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      );
    },
  );
}
