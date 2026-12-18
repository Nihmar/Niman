import 'package:flutter/material.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/key_map.dart';
import 'package:niman/src/ui/strings.dart';

/// The palette's last row, set apart: every result of what is typed, listed
/// in the Search column, with the key that opens it.
final class PaletteShowAllLine extends StatelessWidget {
  /// The row, in the column [beside] the note or, on a phone, as the page.
  const new({required this.beside, required this.keys, super.key});

  /// Whether the results open beside the open note.
  final bool beside;

  /// Whether there is a keyboard to show the key of.
  final bool keys;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final key = AppKeyMap.current.value.bindingOf(AppCommand.focusSearch);
    return Row(
      key: const Key('palette-show-all'),
      children: [
        Icon(
          Icons.view_list_outlined,
          size: 18,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            beside
                ? AppStrings.paletteShowAllBeside
                : AppStrings.paletteShowAll,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        if (key != null && keys)
          Text(
            describeActivator(key),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontFamily: 'monospace',
            ),
          ),
      ],
    );
  }
}
