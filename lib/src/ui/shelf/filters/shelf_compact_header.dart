import 'package:flutter/material.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/shelf/filters/shelf_compact_row.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filters_button.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filters_sheet.dart';
import 'package:niman/src/ui/shelf/filters/shelf_sort_menu.dart';
import 'package:niman/src/ui/shelf/filters/shelf_state_chips.dart';
import 'package:niman/src/ui/shelf/shelf_library_heading.dart';
import 'package:niman/src/ui/strings.dart';

/// The Shelf's header where it has no column (#1523): on a phone the title
/// with its search, catalogs and filters buttons and the state chips; on a
/// tablet held upright the title with the search and the **Catalogs**
/// button, and the state chips with the order and the filters.
final class ShelfCompactHeader extends StatelessWidget {
  /// The header over [controls]; [onCatalogs] opens the catalogs, and the
  /// button is left out while it is null or the catalogs are off. A page
  /// of the phone's has its way back, [onBack], before the title.
  const new({
    required this.controls,
    required this.libraryName,
    required this.onCatalogs,
    required this.onBack,
    required this.searching,
    required this.onSearch,
    required this.onClose,
    super.key,
  });

  /// What the header shows and changes.
  final ShelfControls controls;

  /// The library's name, over the state chips while the catalogs are on;
  /// empty for none.
  final String libraryName;

  /// Opens the catalogs.
  final VoidCallback? onCatalogs;

  /// Goes back from the page, or null where the header is not a page's.
  final VoidCallback? onBack;

  /// Whether the search box is open.
  final bool searching;

  /// Opens the search.
  final VoidCallback onSearch;

  /// Closes the search.
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final tablet = isWideShell(context);
    final inset = tablet ? 0.0 : 16.0;
    final catalogs = controls.catalogsOn ? onCatalogs : null;
    final filters = ShelfFiltersButton(
      on: controls.sheetFilterOn,
      onPressed: () => showShelfFiltersSheet(context, controls),
    );
    final search = IconButton(
      key: const Key('shelf-search-open'),
      tooltip: AppStrings.shelfSearch,
      icon: const Icon(Icons.search),
      onPressed: onSearch,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShelfCompactRow(
          title: AppStrings.tabShelf,
          onBack: onBack,
          searching: searching,
          text: controls.filter.text,
          onText: (text) =>
              controls.onFilter(controls.filter.copyWith(text: text)),
          onClose: onClose,
          actions: [
            search,
            if (catalogs != null && tablet)
              OutlinedButton.icon(
                key: const Key('shelf-catalogs'),
                icon: const Icon(Icons.cloud_outlined),
                label: Text(AppStrings.shelfCatalogs),
                onPressed: catalogs,
              ),
            if (catalogs != null && !tablet)
              IconButton(
                key: const Key('shelf-catalogs'),
                tooltip: AppStrings.shelfCatalogs,
                icon: const Icon(Icons.cloud_outlined),
                onPressed: catalogs,
              ),
            if (!tablet) filters,
          ],
        ),
        if (controls.catalogsOn && libraryName.isNotEmpty)
          ShelfLibraryHeading(
            name: libraryName,
            padding: EdgeInsets.fromLTRB(4 + inset, 4, 4 + inset, 2),
          ),
        if (tablet)
          Row(
            children: [
              Expanded(
                child: ShelfStateChips(controls: controls, scroll: true),
              ),
              const SizedBox(width: 8),
              ShelfSortMenu(controls: controls),
              filters,
            ],
          )
        else
          Padding(
            padding: EdgeInsets.symmetric(horizontal: inset),
            child: ShelfStateChips(controls: controls, scroll: true),
          ),
      ],
    );
  }
}
