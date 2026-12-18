import 'package:flutter/material.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_extra_chips.dart';
import 'package:niman/src/ui/shelf/filters/shelf_kind_chips.dart';
import 'package:niman/src/ui/shelf/filters/shelf_search_field.dart';
import 'package:niman/src/ui/shelf/filters/shelf_sort_menu.dart';
import 'package:niman/src/ui/shelf/filters/shelf_state_chips.dart';
import 'package:niman/src/ui/strings.dart';

/// The Shelf's header in a wide pane: the title, the search and the order,
/// then every filter as a chip (#1523). The read states and the **Catalogs**
/// button are the column's while it stands beside the page, and the header's
/// where it does not.
final class ShelfWideHeader extends StatelessWidget {
  /// The header over [controls], titled [title]. With [columnBeside] it has
  /// no state chips; [onCatalogs] opens the catalogs where the column does
  /// not offer them, and the button is left out while it is null or the
  /// catalogs are off.
  const new({
    required this.title,
    required this.controls,
    this.columnBeside = false,
    this.onCatalogs,
    super.key,
  });

  /// The narrowest page that keeps the title and the search on one row.
  static const double rowMinWidth = 560;

  /// What the **Catalogs** button adds to that, on the same row.
  static const double catalogsExtra = 160;

  /// What the page shows.
  final String title;

  /// What the header shows and changes.
  final ShelfControls controls;

  /// Whether the column stands beside the page.
  final bool columnBeside;

  /// Opens the catalogs.
  final VoidCallback? onCatalogs;

  @override
  Widget build(BuildContext context) {
    final heading = Text(
      title,
      key: const Key('shelf-title'),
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
    final catalogs = columnBeside || !controls.catalogsOn ? null : onCatalogs;
    final end = [
      sort,
      if (catalogs != null) ...[
        const SizedBox(width: 8),
        OutlinedButton.icon(
          key: const Key('shelf-catalogs'),
          icon: const Icon(Icons.cloud_outlined),
          label: Text(AppStrings.shelfCatalogs),
          onPressed: catalogs,
        ),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, box) =>
              box.maxWidth >=
                  rowMinWidth + (catalogs == null ? 0 : catalogsExtra)
              ? Row(
                  children: [
                    Expanded(child: heading),
                    const SizedBox(width: 16),
                    SizedBox(width: 280, child: search),
                    const SizedBox(width: 8),
                    ...end,
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading,
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: search),
                        const SizedBox(width: 8),
                        ...end,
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
            if (!columnBeside) ...[
              ShelfStateChips(controls: controls),
              _Line(),
            ],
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
