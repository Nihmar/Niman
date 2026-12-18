import 'package:flutter/material.dart';
import 'package:niman/src/ui/column_header.dart';
import 'package:niman/src/ui/strings.dart';

/// The line over the Search column, as tall as the panes' tab row beside it:
/// its name, the tools the screen has — replace and the bookmark of a saved
/// search — and a ✕ that closes the column.
final class SearchColumnHeader extends StatelessWidget {
  /// The header [height] tall. [onReplace] is null while there is nothing to
  /// replace: the button keeps its place, disabled. [save] is the screen's
  /// bookmark, [onClose] gives the left column back.
  const new({
    required this.height,
    required this.onReplace,
    required this.save,
    required this.onClose,
    super.key,
  });

  /// The row's height.
  final double height;

  /// Replaces the query's words across the matching notes, or null.
  final VoidCallback? onReplace;

  /// The button that saves the query.
  final Widget save;

  /// Closes the column.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    const compact = ButtonStyle(visualDensity: VisualDensity.compact);
    return ColumnHeader(
      name: 'search',
      title: AppStrings.tabSearch,
      height: height,
      tools: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            key: const Key('search-replace'),
            tooltip: AppStrings.replaceTooltip,
            icon: const Icon(Icons.find_replace),
            style: compact,
            onPressed: onReplace,
          ),
          save,
          IconButton(
            key: const Key('search-close'),
            tooltip:
                '${AppStrings.searchCloseTooltip} (${AppStrings.keyEscape})',
            icon: const Icon(Icons.close),
            style: compact,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
