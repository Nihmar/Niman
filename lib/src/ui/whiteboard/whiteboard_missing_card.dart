import 'package:flutter/material.dart';
import 'package:niman/src/ui/file_family.dart';
import 'package:niman/src/ui/file_icon.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_dashed_box.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/whiteboard/whiteboard_card_header.dart';
import 'package:niman/src/whiteboard/whiteboard_outline.dart';

/// The inside of a card whose file the library does not have (#1609): its
/// name, that it is not found, and a way to look for it.
final class WhiteboardMissingCard extends StatelessWidget {
  /// The card [id] of the file [written], outlined in [border].
  const new({
    required this.id,
    required this.written,
    required this.border,
    required this.full,
    this.onLookFor,
    super.key,
  });

  /// The card's id.
  final String id;

  /// The path the whiteboard has for the file.
  final String written;

  /// The dashes' colour.
  final Color border;

  /// Whether there is room for more than the name.
  final bool full;

  /// Asks where the file is now; null where it cannot be changed.
  final VoidCallback? onLookFor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final note = fileFamilyOf(written) == FileFamily.note;
    return KanbanDashedBox(
      color: border,
      // Clipped rather than overflowing: a card is as small as it was made.
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WhiteboardCardHeader(
              icon: Icons.warning_amber_outlined,
              iconColor: scheme.error,
              title: whiteboardFileName(written),
            ),
            if (full) ...[
              const SizedBox(height: 4),
              Text(
                note
                    ? AppStrings.whiteboardNoteMissing
                    : AppStrings.whiteboardFileMissing,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              TextButton(
                key: Key('whiteboard-look-for-$id'),
                onPressed: onLookFor,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 24),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(AppStrings.whiteboardLookFor),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
