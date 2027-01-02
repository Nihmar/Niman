import 'package:flutter/foundation.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/shelf/grid/shelf_counts.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';

/// Asks for the names that contain [matching], the most books first.
typedef ShelfNameLoader = Future<List<ShelfName>> Function(String matching);

/// What the Shelf's controls show and change (#1523): handed down to the
/// chips, menus and sheets so each takes one argument, not nine.
@immutable
final class ShelfControls {
  /// The controls over [filter] and [sort], each change reported by
  /// [onFilter] and [onSort]; [counts] are the numbers on the chips.
  const new({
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
    this.onDuplicates,
  });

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

  /// The library's catalogs, for the origin menu.
  final List<Catalog> catalogs;

  /// Whether the library's catalogs are on (`LibraryFeature.catalogs`).
  final bool catalogsOn;

  /// The authors of the library's books.
  final ShelfNameLoader authors;

  /// The series of the library's books.
  final ShelfNameLoader series;

  /// Opens the books that are there twice, from the end of the read states;
  /// null where the column beside the page does.
  final VoidCallback? onDuplicates;

  /// Whether the origin control shows: a book can come from a catalog; one
  /// already chosen stays, so that it can be taken off.
  bool get showsOrigin =>
      (catalogsOn && catalogs.isNotEmpty) || filter.origin != null;

  /// Whether a filter that the chips of the row do not show is on: the state
  /// and the text are on the row, the rest are in the Filters sheet.
  bool get sheetFilterOn =>
      filter.kind != null ||
      filter.stars != null ||
      filter.reviewed ||
      filter.annotated ||
      filter.origin != null ||
      filter.author != null ||
      filter.series != null;
}
