import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/shelf/grid/shelf_counts.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/shelf/filters/shelf_compact_header.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_wide_header.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/shelf/shelf_shape.dart';

/// The top of the library's page of the Shelf: its title, the search, the
/// filters and the order (#1523).
///
/// It knows no controller, session or index: it is handed the filters and the
/// order and says what the user changes. In a wide pane it lays everything
/// out as chips, leaving out the read states and the **Catalogs** button
/// while the column beside the page offers them; on a phone and on a tablet
/// held upright the search opens over the title's row and the rest is behind
/// the **Filters** button. The platform's Back closes an open search first.
final class ShelfHeader extends StatefulWidget {
  /// The header over [filter] and [sort], their changes reported by
  /// [onFilter] and [onSort]; [counts] are the numbers on the chips, and
  /// [title] names what the page shows, in a wide pane.
  ///
  /// [catalogs] feed the origin menu. [catalogsOn] says the library's
  /// catalogs are on; [onCatalogs] opens them and is set where the column
  /// is not there to do so. [columnBeside] says the column stands beside the
  /// page. [authors] and [series] find the names the pickers list.
  /// [libraryName] heads the read states of a phone's header, where the
  /// catalogs are on; empty, it has none.
  const new({
    required this.title,
    required this.filter,
    required this.onFilter,
    required this.sort,
    required this.onSort,
    required this.descending,
    required this.onDescending,
    required this.counts,
    required this.catalogs,
    required this.catalogsOn,
    required this.authors,
    required this.series,
    this.libraryName = '',
    this.columnBeside = false,
    this.onCatalogs,
    this.onDuplicates,
    this.back,
    this.onBack,
    super.key,
  });

  /// What the page shows, as the column names it.
  final String title;

  /// The library's name.
  final String libraryName;

  /// Whether the column stands beside the page, offering the read states and
  /// the catalogs.
  final bool columnBeside;

  /// The filters now.
  final ShelfFilter filter;

  /// Takes the filters chosen.
  final ValueChanged<ShelfFilter> onFilter;

  /// The order now.
  final ShelfSort sort;

  /// Takes the order chosen.
  final ValueChanged<ShelfSort> onSort;

  /// Whether the order runs the other way round.
  final bool descending;

  /// Takes the direction chosen.
  final ValueChanged<bool> onDescending;

  /// The library's books counted.
  final ShelfCounts counts;

  /// The library's catalogs.
  final List<Catalog> catalogs;

  /// Whether the library's catalogs are on.
  final bool catalogsOn;

  /// Opens the catalogs, where there is no column.
  final VoidCallback? onCatalogs;

  /// Opens the books that are there twice, where there is no column.
  final VoidCallback? onDuplicates;

  /// Where the header offers to take the system's Back: while the search is
  /// open it closes and empties it. Without one, the header's own pop
  /// handler does, which is right only where no other one shares the route.
  final ShelfBack? back;

  /// Goes back from the page, where the header's title row holds the way
  /// back (a phone's page); null where it does not.
  final VoidCallback? onBack;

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
  void initState() {
    super.initState();
    widget.back?.search = _take;
  }

  @override
  void dispose() {
    _release(widget.back);
    super.dispose();
  }

  void _release(ShelfBack? back) {
    if (back != null && back.search == _take) back.search = null;
  }

  // Back on an open search does what its close button does.
  bool _take() {
    if (!_searching || ShelfShape.inPane(context) || !_shown) return false;
    _close();
    return true;
  }

  // A tab that is not the one shown stays mounted under a disabled
  // [TickerMode]: its search must not hold the Back of the one that is.
  bool get _shown => TickerMode.valuesOf(context).enabled;

  void _close() {
    if (widget.filter.text.isNotEmpty) {
      widget.onFilter(widget.filter.copyWith(text: ''));
    }
    setState(() => _searching = false);
  }

  @override
  void didUpdateWidget(ShelfHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.back != widget.back) {
      _release(oldWidget.back);
      widget.back?.search = _take;
    }
    // A text the filters hold is never hidden behind a closed search.
    if (widget.filter.text.isNotEmpty && !_searching) _searching = true;
  }

  // The box has emptied the text itself.
  void _closeBox() => setState(() => _searching = false);

  @override
  Widget build(BuildContext context) {
    final controls = ShelfControls(
      filter: widget.filter,
      onFilter: widget.onFilter,
      sort: widget.sort,
      onSort: widget.onSort,
      descending: widget.descending,
      onDescending: widget.onDescending,
      counts: widget.counts,
      catalogs: widget.catalogs,
      catalogsOn: widget.catalogsOn,
      authors: widget.authors,
      series: widget.series,
      onDuplicates: widget.onDuplicates,
    );
    if (ShelfShape.inPane(context)) {
      return ShelfWideHeader(
        title: widget.title,
        controls: controls,
        columnBeside: widget.columnBeside,
        onCatalogs: widget.onCatalogs,
      );
    }
    return PopScope(
      canPop: !_searching || !_shown,
      onPopInvokedWithResult: (didPop, _) {
        // The shell asks through [ShelfHeader.back] first; this is for a
        // route with nobody else to ask.
        if (!didPop && widget.back == null) _close();
      },
      child: ShelfCompactHeader(
        controls: controls,
        libraryName: widget.libraryName,
        onCatalogs: widget.onCatalogs,
        onBack: widget.onBack,
        searching: _searching,
        onSearch: () => setState(() => _searching = true),
        onClose: _closeBox,
      ),
    );
  }
}
