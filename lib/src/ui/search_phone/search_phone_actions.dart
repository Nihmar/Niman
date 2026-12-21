import 'package:flutter/material.dart';
import 'package:niman/src/ui/search_phone/search_phone_toolbar.dart';
import 'package:niman/src/ui/search_replace_button.dart';
import 'package:niman/src/ui/search_save_button.dart';
import 'package:niman/src/ui/strings.dart';

/// The right of the phone Search page's app bar: Replace, the bookmark of a
/// saved search — as the column's header has them — and the palette's ⚡.
///
/// Replace and the bookmark keep their places, disabled, while there is
/// nothing to replace or to save, and before the page is up.
final class SearchPhoneActions extends StatelessWidget {
  /// The actions of the page that [toolbar] speaks for; [onPalette] opens the
  /// command palette.
  const new({required this.toolbar, required this.onPalette, super.key});

  /// What the page says to the bar.
  final SearchPhoneToolbar toolbar;

  /// Opens the command palette.
  final VoidCallback onPalette;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: toolbar,
      builder: (context, _) {
        final query = toolbar.query;
        final memory = toolbar.memory;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SearchReplaceButton(onPressed: toolbar.replace, dense: false),
            if (query != null && memory != null)
              SearchSaveButton(query: query, memory: memory, dense: false)
            else
              IconButton(
                key: const Key('search-save'),
                tooltip: AppStrings.searchSaveQuery,
                icon: const Icon(Icons.bookmark_border),
                onPressed: null,
              ),
            IconButton(
              key: const Key('search-open-palette'),
              tooltip: AppStrings.commandPaletteTitle,
              icon: const Icon(Icons.bolt_outlined),
              onPressed: onPalette,
            ),
          ],
        );
      },
    );
  }
}
