// The Shelf as the shell holds it, for a test: its state made once, above
// the page and the column, and disposed with what hosts it.
import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_host.dart';
import 'package:niman/src/ui/shelf/catalog_downloads.dart';
import 'package:niman/src/ui/shelf/catalog_feeds.dart';
import 'package:niman/src/ui/shelf/catalog_probe_fn.dart';
import 'package:niman/src/ui/shelf/catalog_thumbnail.dart';
import 'package:niman/src/ui/shelf/duplicates/shelf_duplicates.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/shelf/shelf_column.dart';
import 'package:niman/src/ui/shelf/shelf_place.dart';
import 'package:niman/src/ui/shelf/shelf_view.dart';

/// Hosts a [ShelfPlace] and its page, with the column beside the page while
/// [column] is set and [shown] says so: what the wide shell does, without
/// the rest of the shell. The page is what a phone shows, alone.
final class ShelfPlaceHost extends StatefulWidget {
  /// The Shelf of [session]; the other arguments are those of [ShelfPlace].
  const new({
    required this.session,
    required this.openFile,
    this.opener = openCatalogFeeds,
    this.probe,
    this.downloads,
    this.thumbnail,
    this.grid,
    this.twice,
    this.back,
    this.host,
    this.column = false,
    this.shown,
    this.onPicked,
    super.key,
  });

  /// The width the column has beside the page.
  static const double columnWidth = 248;

  final LibrarySession session;
  final ValueChanged<String> openFile;
  final CatalogFeedsOpener opener;
  final CatalogProbeFn? probe;
  final CatalogDownloadsFactory? downloads;
  final CatalogThumbnailBuilder? thumbnail;
  final ShelfGridSourceFn? grid;
  final BookDuplicatesSourceFn? twice;
  final ShelfBack? back;
  final ShelfBookHost? host;

  /// Whether there is a column to stand beside the page.
  final bool column;

  /// Whether the column is on screen; always when null.
  final ValueNotifier<bool>? shown;

  /// Hears a row of the column pressed.
  final VoidCallback? onPicked;

  @override
  State<ShelfPlaceHost> createState() => ShelfPlaceHostState();
}

/// The host's State, whose [place] a test reads.
final class ShelfPlaceHostState extends State<ShelfPlaceHost> {
  /// The Shelf's state.
  late final ShelfPlace place = ShelfPlace(
    session: widget.session,
    openFile: widget.openFile,
    context: () => context,
    mounted: () => mounted,
    opener: widget.opener,
    probe: widget.probe,
    downloads: widget.downloads,
    thumbnail: widget.thumbnail,
    grid: widget.grid,
    twice: widget.twice,
    back: widget.back,
    host: widget.host,
  );

  @override
  void dispose() {
    place.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.column) return ShelfView(place: place);
    final shown = widget.shown;
    if (shown == null) return _row(true);
    return ValueListenableBuilder<bool>(
      valueListenable: shown,
      builder: (context, shown, _) => _row(shown),
    );
  }

  Widget _row(bool shown) => Row(
    children: [
      if (shown) ...[
        SizedBox(
          width: ShelfPlaceHost.columnWidth,
          child: ShelfColumn(
            place: place,
            headerHeight: 40,
            onPicked: widget.onPicked,
          ),
        ),
        const VerticalDivider(width: 1),
      ],
      Expanded(
        child: ShelfView(place: place, columnBeside: shown),
      ),
    ],
  );
}
