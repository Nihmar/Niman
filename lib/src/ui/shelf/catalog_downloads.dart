import 'package:flutter/foundation.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/ui/shelf/catalog_row_state.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';

/// What a catalog row says about a book that is in the library or on its
/// way, and what its buttons do (#1521).
///
/// An entry's id means something only inside its [Catalog], so every ask
/// names both. `LibraryCatalogDownloads` answers from the library's own
/// engine; a test answers from a fake.
abstract interface class CatalogDownloads implements Listenable {
  /// The state of [entry]'s row.
  CatalogRowState stateOf(Catalog catalog, OpdsEntry entry);

  /// What **Download** does for [format] of [entry], or null where it cannot
  /// be done: the button is disabled.
  VoidCallback? downloadOf(
    Catalog catalog,
    OpdsEntry entry,
    OpdsAcquisition format,
  );

  /// What **Cancel** does for [entry]'s running download, or null.
  VoidCallback? cancelOf(Catalog catalog, OpdsEntry entry);

  /// What **Read** does for [entry] once it is in the library, or null.
  VoidCallback? readOf(Catalog catalog, OpdsEntry entry);

  /// What **Read online** does for [entry], which the catalog serves page by
  /// page (#1526): opens it in the reader without downloading it. Null where
  /// it cannot be done: the button is disabled.
  VoidCallback? readOnlineOf(Catalog catalog, OpdsEntry entry);
}

/// Makes the answers a Shelf's rows read, given the library's catalogs, what
/// opens a book (which first takes the Shelf's pages away) and what reads a
/// comic online.
typedef CatalogDownloadsFactory = CatalogDownloads Function(
  ShelfCatalogs catalogs,
  ValueChanged<String> open,
  void Function(Catalog catalog, OpdsEntry entry) readOnline,
);
