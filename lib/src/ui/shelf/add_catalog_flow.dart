import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/shelf/catalog_actions.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';

/// **Add catalog** from the palette (#1520): the dialog over whatever is on
/// screen, with no Shelf needed — the tab starts hidden and is offered once
/// a catalog is added.
Future<void> addCatalogFlow(
  BuildContext context,
  LibrarySession session,
) async {
  final catalogs = ShelfCatalogs(session);
  try {
    await CatalogActions(session: session, catalogs: catalogs).add(context);
  } finally {
    catalogs.dispose();
  }
}
