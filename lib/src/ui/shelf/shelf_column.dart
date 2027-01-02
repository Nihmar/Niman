/// The Books place's left column: the library's own books under a heading
/// that names the library, their read states each with how many it holds and
/// the **Duplicates**, then the catalogs under theirs and **Add catalog**. A
/// row sets what the page beside it shows; the selected one is the row the
/// page shows exactly, and none is when the header's chips make another mix.
///
/// The four states stand before the books are counted, their counts' places
/// reserved; the counts arrive under them without moving a row.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/ui/column_header.dart';
import 'package:niman/src/ui/column_row.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/shelf/catalog_menu_button.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filter_labels.dart';
import 'package:niman/src/ui/shelf/shelf_library_heading.dart';
import 'package:niman/src/ui/shelf/shelf_place.dart';
import 'package:niman/src/ui/strings.dart';

/// The column of the Books place.
final class ShelfColumn extends StatelessWidget {
  /// The column over [place], [headerHeight] tall at its head — the panes'
  /// tab row's, so the two rules meet. [onPicked] hears a row pressed, for a
  /// column that lies over the page and closes with the pick.
  const new({
    required this.place,
    required this.headerHeight,
    this.onPicked,
    super.key,
  });

  /// The Shelf's state.
  final ShelfPlace place;

  /// The header's height.
  final double headerHeight;

  /// Called after a row opened something.
  final VoidCallback? onPicked;

  @override
  Widget build(BuildContext context) {
    final height = thumbDense(Theme.of(context)) ? 48.0 : 34.0;
    return Column(
      children: [
        ColumnHeader(
          name: 'shelf',
          title: AppStrings.tabShelf,
          height: headerHeight,
        ),
        const Divider(height: 1),
        Expanded(
          child: ListenableBuilder(
            listenable: Listenable.merge([place, place.grid]),
            builder: (context, _) => _rows(context, height),
          ),
        ),
      ],
    );
  }

  Widget _rows(BuildContext context, double height) {
    final theme = Theme.of(context);
    final counts = place.grid.counts;
    final catalogs = place.catalogs;
    final open = place.openCatalog;
    // With no catalogs there is one collection and nothing to tell apart.
    final inset = catalogs.enabled ? 14.0 : 0.0;
    return ListView(
      key: const Key('shelf-column'),
      padding: const EdgeInsets.symmetric(vertical: 6),
      children: [
        if (catalogs.enabled) ShelfLibraryHeading(name: place.libraryName),
        for (final state in <ShelfReadState?>[null, ...ShelfReadState.values])
          ColumnRow(
            key: Key('shelf-column-${state?.name ?? 'all'}'),
            icon: _icons[state]!,
            label: state == null
                ? AppStrings.shelfAll
                : ShelfLabels.state(state),
            count: state == null ? counts.all : counts.states[state],
            height: height,
            inset: inset,
            selected: place.showsState(state),
            onPressed: () => _show(() => place.showState(state)),
          ),
        ColumnRow(
          key: const Key('shelf-column-duplicates'),
          icon: Icons.file_copy_outlined,
          label: AppStrings.attachmentsDuplicates,
          count: null,
          height: height,
          inset: inset,
          selected: place.showsDuplicates,
          onPressed: () => _show(place.openDuplicates),
        ),
        if (catalogs.enabled) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              AppStrings.shelfCatalogs,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          if (catalogs.catalogs.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                AppStrings.shelfNoCatalogs,
                key: const Key('shelf-no-catalogs'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final catalog in catalogs.catalogs)
            ColumnRow(
              key: Key('catalog-${catalog.id}'),
              icon: Icons.cloud_outlined,
              label: catalog.name,
              count: null,
              height: height,
              selected: open?.id == catalog.id,
              onPressed: () => _show(() => place.showCatalog(catalog)),
              trailing: CatalogMenuButton(
                catalog: catalog,
                onEdit: (catalog) => unawaited(place.edit(catalog)),
                onRemove: (catalog) => unawaited(place.remove(catalog)),
              ),
            ),
          ColumnRow(
            key: const Key('shelf-add-catalog'),
            icon: Icons.add,
            label: AppStrings.shelfAddCatalog,
            count: null,
            height: height,
            selected: false,
            onPressed: () => unawaited(_add()),
          ),
        ],
      ],
    );
  }

  static const Map<ShelfReadState?, IconData> _icons = {
    null: Icons.collections_bookmark_outlined,
    ShelfReadState.reading: Icons.visibility_outlined,
    ShelfReadState.unread: Icons.book_outlined,
    ShelfReadState.read: Icons.task_alt_outlined,
  };

  void _show(VoidCallback open) {
    open();
    onPicked?.call();
  }

  Future<void> _add() async {
    if (await place.add()) onPicked?.call();
  }
}
