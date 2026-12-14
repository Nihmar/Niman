import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/ui/shelf/catalog_actions.dart';
import 'package:niman/src/ui/shelf/shelf_catalog_tiles.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';

/// The library's catalogs, listed with **Add catalog** under them, and each
/// one's menu to edit or remove it (#1520): what the Catalogs page of a
/// phone and the Catalogs area of the settings both show.
final class ShelfCatalogsBody extends StatelessWidget {
  /// The list of [catalogs], changed through [actions]; [onOpen] opens a
  /// catalog.
  const new({
    required this.catalogs,
    required this.actions,
    required this.onOpen,
    super.key,
  });

  /// The library's catalogs.
  final ShelfCatalogs catalogs;

  /// Adds, edits and removes.
  final CatalogActions actions;

  /// Opens a catalog.
  final ValueChanged<Catalog> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: catalogs,
      builder: (context, _) => ShelfCatalogTiles(
        catalogs: catalogs.catalogs,
        onOpen: onOpen,
        onAdd: () => unawaited(actions.add(context)),
        onEdit: (catalog) => unawaited(actions.edit(context, catalog)),
        onRemove: (catalog) => unawaited(actions.remove(context, catalog)),
      ),
    );
  }
}
