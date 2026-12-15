import 'package:flutter/material.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_extra_chips.dart';
import 'package:niman/src/ui/shelf/filters/shelf_kind_chips.dart';
import 'package:niman/src/ui/shelf/filters/shelf_search_field.dart';
import 'package:niman/src/ui/shelf/filters/shelf_sort_menu.dart';
import 'package:niman/src/ui/shelf/filters/shelf_state_chips.dart';
import 'package:niman/src/ui/strings.dart';

/// The Shelf's header where it has its column: the title, the search and the
/// order, then every filter as a chip (#1523).
final class ShelfWideHeader extends StatelessWidget {
  /// The header over [controls].
  const new({required this.controls, super.key});

  /// The narrowest page that keeps the title and the search on one row.
  static const double rowMinWidth = 560;

  /// What the header shows and changes.
  final ShelfControls controls;

  @override
  Widget build(BuildContext context) {
    final title = Text(
      AppStrings.shelfInLibrary,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.headlineSmall,
    );
    final search = ShelfSearchField(
      text: controls.filter.text,
      onChanged: (text) =>
          controls.onFilter(controls.filter.copyWith(text: text)),
    );
    final sort = ShelfSortMenu(controls: controls);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, box) => box.maxWidth >= rowMinWidth
              ? Row(
                  children: [
                    Expanded(child: title),
                    const SizedBox(width: 16),
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: search,
                      ),
                    ),
                    const SizedBox(width: 8),
                    sort,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: search),
                        const SizedBox(width: 8),
                        sort,
                      ],
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ShelfStateChips(controls: controls),
            _Line(),
            ShelfKindChips(controls: controls),
          ],
        ),
        const SizedBox(height: 4),
        ShelfExtraChips(controls: controls),
      ],
    );
  }
}

final class _Line extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 24,
    margin: const EdgeInsets.symmetric(horizontal: 4),
    color: Theme.of(context).colorScheme.outlineVariant,
  );
}
