import 'package:flutter/material.dart';

/// What a book's line of origin says, from the id of its catalog: null for no
/// line. A catalog that is no longer there still has a line, which does not
/// name it.
typedef ShelfOriginLabel = String? Function(String catalogId);

/// The small line under a book's author that says where the book came from,
/// in the primary colour: a book put in the folder by hand has none.
final class ShelfOriginLine extends StatelessWidget {
  /// The line saying [text], [fontSize] tall in lines of [height].
  const new({
    required this.text,
    required this.fontSize,
    required this.height,
    super.key,
  });

  /// The line's text.
  final String text;

  /// The text's size.
  final double fontSize;

  /// The line's height, as a multiple of the size.
  final double height;

  /// What the line says for the book of [catalogId] under [label]; null when
  /// there is none to say.
  static String? textOf(String? catalogId, ShelfOriginLabel? label) =>
      catalogId == null ? null : label?.call(catalogId);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      key: const Key('shelf-origin-line'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      strutStyle: StrutStyle(
        fontSize: fontSize,
        height: height,
        forceStrutHeight: true,
      ),
      style: theme.textTheme.bodySmall?.copyWith(
        fontSize: fontSize,
        height: height,
        color: theme.colorScheme.primary,
      ),
    );
  }
}
