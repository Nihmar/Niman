// A page standing in for the Shelf's, to hold the Shelf header's filters and
// order the way the real one does, and to say what the header asked of it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/shelf_counts.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_name.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/shelf/filters/shelf_controls.dart';
import 'package:niman/src/ui/shelf/filters/shelf_filter_labels.dart';
import 'package:niman/src/ui/shelf/filters/shelf_header.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';

const ShelfCounts shelfTestCounts = ShelfCounts(
  kinds: {BookKind.epub: 20, BookKind.pdf: 8, BookKind.comic: 6},
  states: {
    ShelfReadState.reading: 3,
    ShelfReadState.unread: 27,
    ShelfReadState.read: 4,
  },
);

const Catalog shelfTestCatalog = Catalog(
  id: 'c1',
  name: 'Home Calibre',
  url: 'http://home.test/opds',
);

const ShelfName shelfTestAuthor = ShelfName(
  'Italo Svevo',
  'svevo italo',
  books: 3,
);

const ShelfName shelfTestSeries = ShelfName('Dune', 'dune', books: 6);

/// What a header changed: every filter and every order it reported.
final class ShelfHeaderLog {
  final List<ShelfFilter> filters = [];
  final List<ShelfSort> sorts = [];
  final List<bool> descendings = [];
  int catalogsOpened = 0;
}

/// The header over a page that keeps what it reports.
final class ShelfHeaderHost extends StatelessWidget {
  const new({
    required this.filter,
    required this.sort,
    required this.descending,
    required this.log,
    this.catalogs = const [shelfTestCatalog],
    this.catalogsOn = true,
    this.onCatalogs = true,
    this.columnBeside = false,
    this.authors,
    this.series,
    this.back,
    super.key,
  });

  /// The page's filters: an edit of them from outside is a write here.
  final ValueNotifier<ShelfFilter> filter;
  final ValueNotifier<ShelfSort> sort;
  final ValueNotifier<bool> descending;
  final ShelfHeaderLog log;
  final List<Catalog> catalogs;
  final bool catalogsOn;
  final bool onCatalogs;
  final bool columnBeside;
  final ShelfNameLoader? authors;
  final ShelfNameLoader? series;
  final ShelfBack? back;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([filter, sort, descending]),
    builder: (context, _) => ShelfHeader(
      title: ShelfLabels.title(filter.value),
      columnBeside: columnBeside,
      filter: filter.value,
      onFilter: (value) {
        log.filters.add(value);
        filter.value = value;
      },
      sort: sort.value,
      onSort: (value) {
        log.sorts.add(value);
        if (value != sort.value) descending.value = value.descending;
        sort.value = value;
      },
      descending: descending.value,
      onDescending: (value) {
        log.descendings.add(value);
        descending.value = value;
      },
      counts: shelfTestCounts,
      catalogs: catalogs,
      catalogsOn: catalogsOn,
      back: back,
      onCatalogs: onCatalogs ? () => log.catalogsOpened++ : null,
      authors: authors ?? (_) async => const [shelfTestAuthor],
      series: series ?? (_) async => const [shelfTestSeries],
    ),
  );
}

/// Pumps [child] in a window of [size], under [textScale].
Future<void> pumpShelfFilters(
  WidgetTester tester,
  Widget child, {
  required Size size,
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

/// The two platforms the density follows: a thumb and a pointer.
final TargetPlatformVariant shelfThumb = TargetPlatformVariant.only(
  TargetPlatform.android,
);
final TargetPlatformVariant shelfPointer = TargetPlatformVariant.only(
  TargetPlatform.windows,
);
