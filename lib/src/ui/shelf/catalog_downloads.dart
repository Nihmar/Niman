import 'package:flutter/foundation.dart';
import 'package:niman/src/opds/opds_acquisition.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/ui/shelf/catalog_row_state.dart';

/// The seam the download engine plugs into (#1521): what a catalog row
/// says about a book that is in the library or on its way, and what
/// **Download** does.
///
/// The engine is written apart. Until it is wired, [NoCatalogDownloads]
/// answers: every offered book is *Download*, and the action is not there,
/// so the button stays disabled.
abstract interface class CatalogDownloads implements Listenable {
  /// The state of [entry]'s row.
  CatalogRowState stateOf(OpdsEntry entry);

  /// What **Download** does for [format] of [entry], or null while it
  /// cannot be done: the button is disabled, never faked.
  VoidCallback? downloadOf(OpdsEntry entry, OpdsAcquisition format);

  /// What **Cancel** does for [entry]'s running download, or null.
  VoidCallback? cancelOf(OpdsEntry entry);

  /// What **Read** does for [entry] once it is in the library, or null.
  VoidCallback? readOf(OpdsEntry entry);
}

/// No download engine yet: the row's own state, and no action.
final class NoCatalogDownloads extends ChangeNotifier
    implements CatalogDownloads {
  /// The default, until the engine is wired.
  new();

  @override
  CatalogRowState stateOf(OpdsEntry entry) => CatalogRowState.of(entry);

  @override
  VoidCallback? downloadOf(OpdsEntry entry, OpdsAcquisition format) => null;

  @override
  VoidCallback? cancelOf(OpdsEntry entry) => null;

  @override
  VoidCallback? readOf(OpdsEntry entry) => null;
}
