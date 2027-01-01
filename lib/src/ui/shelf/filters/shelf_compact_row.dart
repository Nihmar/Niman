import 'package:flutter/material.dart';
import 'package:niman/src/ui/device_shape.dart';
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
    required this.onBack,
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

  /// Goes back from the page: its arrow starts the row, while the title
  /// shows.
  final VoidCallback? onBack;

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
    // A phone's row stands where the other places have their app bar, and has
    // its measures: the arrow, the title and the last button line up.
    final phone = !isWideShell(context);
    return SizedBox(
      height: height,
      child: searching
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: phone ? 16 : 0),
              child: Align(
                child: ShelfSearchField(
                  text: text,
                  onChanged: onText,
                  onClose: onClose,
                  autofocus: true,
                ),
              ),
            )
          : Row(
              children: [
                SizedBox(width: !phone ? 0 : (onBack == null ? 16 : 4)),
                if (onBack != null) ...[
                  BackButton(
                    key: const Key('hidden-tab-back'),
                    color: theme.colorScheme.onSurface,
                    onPressed: onBack,
                  ),
                  if (phone) const SizedBox(width: 20),
                ],
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: phone
                        ? theme.textTheme.titleLarge
                        : theme.textTheme.headlineSmall,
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
