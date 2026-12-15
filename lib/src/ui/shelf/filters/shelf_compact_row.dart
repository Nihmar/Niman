import 'package:flutter/material.dart';
import 'package:niman/src/ui/shelf/filters/shelf_search_field.dart';

/// The row at the top of the narrow Shelf (#1523): the title and its buttons,
/// or, while the search is open, the search box and its close.
///
/// Both have the one height, so that opening the search moves nothing under
/// it.
final class ShelfCompactRow extends StatelessWidget {
  /// The row; [actions] are the buttons after the title.
  const new({
    required this.title,
    required this.actions,
    required this.searching,
    required this.text,
    required this.onText,
    required this.onClose,
    super.key,
  });

  /// The title.
  final String title;

  /// The buttons at the row's end.
  final List<Widget> actions;

  /// Whether the search box is in place of the title.
  final bool searching;

  /// The text of the search.
  final String text;

  /// Takes the text of the search.
  final ValueChanged<String> onText;

  /// Closes the search.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = _height(context);
    return SizedBox(
      height: height,
      child: searching
          ? Align(
              child: ShelfSearchField(
                text: text,
                onChanged: onText,
                onClose: onClose,
                autofocus: true,
              ),
            )
          : Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
                ...actions,
              ],
            ),
    );
  }

  // Room for the title at the user's text size, and never less than a
  // thumb's button.
  double _height(BuildContext context) {
    final theme = Theme.of(context);
    final lineHeight = MediaQuery.textScalerOf(context)
        .scale((theme.textTheme.headlineSmall?.fontSize ?? 24) * 1.3);
    return lineHeight < 56 ? 56 : lineHeight + 8;
  }
}
