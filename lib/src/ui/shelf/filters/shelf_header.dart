import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/shelf/grid/shelf_counts.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/shelf/filters/shelf_compact_header.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_wide_header.dart';
import 'package:niman/src/ui/shelf/shelf_shape.dart';

/// The top of the library's page of the Shelf: its title, the search, the
/// filters and the order (#1523).
///
/// It knows no controller, session or index: it is handed the filters and the
/// order and says what the user changes. Where the Shelf has its column it
/// lays everything out as chips; on a phone and on a tablet held upright the
/// search opens over the title's row and the rest is behind the **Filters**
/// button. The platform's Back closes an open search first.
final class ShelfHeader extends StatefulWidget {
  /// The header over [filter] and [sort], their changes reported by
  /// [onFilter] and [onSort]; [counts] are the numbers on the chips.
  ///
  /// [catalogs] feed the origin menu. [catalogsOn] says the library's
  /// catalogs are on; [onCatalogs] opens them and is set where the column
  /// is not there to do so. [authors] and [series] find the names the
  /// pickers list.
  const new({
    required this.filter,
    required this.onFilter,
    required this.sort,
    required this.onSort,
    required this.counts,
    required this.catalogs,
    required this.catalogsOn,
    required this.authors,
    required this.series,
    this.onCatalogs,
    super.key,
  });

  /// The filters now.
  final ShelfFilter filter;

  /// Takes the filters chosen.
  final ValueChanged<ShelfFilter> onFilter;

  /// The order now.
  final ShelfSort sort;

  /// Takes the order chosen.
  final ValueChanged<ShelfSort> onSort;

  /// The library's books counted.
  final ShelfCounts counts;

  /// The library's catalogs.
  final List<Catalog> catalogs;

  /// Whether the library's catalogs are on.
  final bool catalogsOn;

  /// Opens the catalogs, where there is no column.
  final VoidCallback? onCatalogs;

  /// Finds the authors.
  final ShelfNameLoader authors;

  /// Finds the series.
  final ShelfNameLoader series;

  @override
  State<ShelfHeader> createState() => _ShelfHeaderState();
}

final class _ShelfHeaderState extends State<ShelfHeader> {
  late bool _searching = widget.filter.text.isNotEmpty;

  @override
  void didUpdateWidget(ShelfHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A text the filters hold is never hidden behind a closed search.
    if (widget.filter.text.isNotEmpty && !_searching) _searching = true;
  }

  @override
  Widget build(BuildContext context) {
    final controls = ShelfControls(
      filter: widget.filter,
      onFilter: widget.onFilter,
      sort: widget.sort,
      onSort: widget.onSort,
      counts: widget.counts,
      catalogs: widget.catalogs,
      catalogsOn: widget.catalogsOn,
      authors: widget.authors,
      series: widget.series,
    );
    if (ShelfShape.column(context)) return ShelfWideHeader(controls: controls);
    return PopScope(
      canPop: !_searching,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _searching = false);
      },
      child: ShelfCompactHeader(
        controls: controls,
        onCatalogs: widget.onCatalogs,
        searching: _searching,
        onSearch: () => setState(() => _searching = true),
        onClose: () => setState(() => _searching = false),
      ),
    );
  }
}
