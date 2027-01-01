import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The Replace button of the Search screen, in the query bar or the column's
/// header. With nothing to replace it stays in its place, disabled, so nothing
/// beside it moves.
final class SearchReplaceButton extends StatelessWidget {
  /// A button that calls [onPressed], or is disabled when it is null.
  const new({required this.onPressed, super.key});

  /// Replaces the query's words across the matching notes, or null.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('search-replace'),
    tooltip: AppStrings.replaceTooltip,
    icon: const Icon(Icons.find_replace),
    style: const ButtonStyle(visualDensity: VisualDensity.compact),
    onPressed: onPressed,
  );
}
