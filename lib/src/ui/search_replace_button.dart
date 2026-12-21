import 'package:flutter/material.dart';
import 'package:niman/src/ui/strings.dart';

/// The Replace button of the Search screen, wherever the screen puts it: the
/// query bar, the column's header, the phone's app bar. With nothing to
/// replace it stays in its place, disabled, so nothing beside it moves.
final class SearchReplaceButton extends StatelessWidget {
  /// A button that calls [onPressed], or is disabled when it is null. It is
  /// [dense] where a pointer aims and a bar of its own is crowded, and as tall
  /// as any icon button of a bar where it is not.
  const new({required this.onPressed, this.dense = true, super.key});

  /// Replaces the query's words across the matching notes, or null.
  final VoidCallback? onPressed;

  /// Whether the button is drawn compact.
  final bool dense;

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('search-replace'),
    tooltip: AppStrings.replaceTooltip,
    icon: const Icon(Icons.find_replace),
    style: dense
        ? const ButtonStyle(visualDensity: VisualDensity.compact)
        : null,
    onPressed: onPressed,
  );
}
