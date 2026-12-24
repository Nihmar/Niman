import 'package:flutter/material.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_extra_chips.dart';
import 'package:niman/src/ui/shelf/filters/shelf_kind_chips.dart';
import 'package:niman/src/ui/shelf/filters/shelf_sort_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// Opens the Filters sheet over [controls]: what the narrow row has no room
/// for, each choice applied as it is tapped (#1523).
Future<void> showShelfFiltersSheet(
  BuildContext context,
  ShelfControls controls,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => ShelfFiltersSheet(controls: controls),
);

/// The Filters sheet's content: the format, rating, review, highlights,
/// origin, author and series, the order, and **Clear filters**.
///
/// The sheet is its own route and is not rebuilt by the page behind it, so
/// it keeps the filters and the order it applies.
final class ShelfFiltersSheet extends StatefulWidget {
  /// The sheet over [controls].
  const new({required this.controls, super.key});

  /// What the sheet shows and changes, as it stood when it opened.
  final ShelfControls controls;

  @override
  State<ShelfFiltersSheet> createState() => _ShelfFiltersSheetState();
}

final class _ShelfFiltersSheetState extends State<ShelfFiltersSheet> {
  late ShelfFilter _filter = widget.controls.filter;
  late ShelfSort _sort = widget.controls.sort;
  late bool _descending = widget.controls.descending;

  void _onFilter(ShelfFilter filter) {
    setState(() => _filter = filter);
    widget.controls.onFilter(filter);
  }

  void _onSort(ShelfSort sort) {
    setState(() {
      if (sort != _sort) _descending = sort.descending;
      _sort = sort;
    });
    widget.controls.onSort(sort);
  }

  void _onDescending(bool descending) {
    setState(() => _descending = descending);
    widget.controls.onDescending(descending);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controls = ShelfControls(
      filter: _filter,
      onFilter: _onFilter,
      sort: _sort,
      onSort: _onSort,
      descending: _descending,
      onDescending: _onDescending,
      counts: widget.controls.counts,
      catalogs: widget.controls.catalogs,
      catalogsOn: widget.controls.catalogsOn,
      authors: widget.controls.authors,
      series: widget.controls.series,
    );
    return SizedBox(
      width: double.infinity,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  AppStrings.shelfFilters,
                  style: theme.textTheme.titleMedium,
                ),
                TextButton(
                  key: const Key('shelf-clear-filters'),
                  onPressed: _filter.isNone
                      ? null
                      : () => _onFilter(ShelfFilter.none),
                  child: Text(AppStrings.shelfClearFilters),
                ),
              ],
            ),
            _Heading(AppStrings.shelfKind),
            ShelfKindChips(controls: controls),
            const SizedBox(height: 12),
            ShelfExtraChips(controls: controls, dividers: false),
            _Heading(AppStrings.shelfSort),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ShelfSortMenu(controls: controls),
            ),
          ],
        ),
      ),
    );
  }
}

final class _Heading extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}
