import 'package:flutter/foundation.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/ui/shelf/catalog_downloads.dart';
import 'package:niman/src/ui/shelf/catalog_row_state.dart';

/// What the rows of a catalog ask of the library's downloads, answered as a
/// test plays them (#1521): the state of each book by its entry id, and what
/// each button does. With nothing set, a book is as its entry says and no
/// button has anything to do.
final class FakeCatalogDownloads extends ChangeNotifier
    implements CatalogDownloads {
  /// The state of a book, by its entry's id.
  final Map<String, CatalogRowState> states = {};

  /// What **Download** does, when the test lets it do anything.
  void Function(Catalog catalog, OpdsEntry entry, OpdsAcquisition format)?
  onDownload;

  /// What **Read** does for a book, by its entry's id, when the test sets it.
  final Map<String, VoidCallback> reads = {};

  /// What **Read online** does for a book, by its entry's id, when the test
  /// sets it.
  final Map<String, VoidCallback> readOnlines = {};

  /// The books whose **Cancel** was pressed.
  final List<String> cancelled = [];

  /// Tells the rows the answers changed.
  void changed() => notifyListeners();

  @override
  CatalogRowState stateOf(Catalog catalog, OpdsEntry entry) =>
      states[entry.id] ?? CatalogRowState.of(entry);

  @override
  VoidCallback? downloadOf(
    Catalog catalog,
    OpdsEntry entry,
    OpdsAcquisition format,
  ) {
    final start = onDownload;
    return start == null ? null : () => start(catalog, entry, format);
  }

  @override
  VoidCallback? cancelOf(Catalog catalog, OpdsEntry entry) =>
      () => cancelled.add(entry.id);

  @override
  VoidCallback? readOf(Catalog catalog, OpdsEntry entry) => reads[entry.id];

  @override
  VoidCallback? readOnlineOf(Catalog catalog, OpdsEntry entry) =>
      readOnlines[entry.id];
}
