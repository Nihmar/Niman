import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/ui/shelf/catalog_actions.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs.dart';
import 'package:niman/src/ui/shelf/shelf_catalogs_body.dart';
import 'package:niman/src/ui/shelf/shelf_page_closing.dart';
import 'package:niman/src/ui/strings.dart';

/// The **Catalogs** page of a phone, and of a tablet held upright (#1523,
/// mockup T3): the library's catalogs and **Add catalog**, pushed from the
/// Shelf's **Catalogs** button. It closes with the feature: with the
/// catalogs off there is nothing to list.
final class ShelfCatalogsPage extends StatefulWidget {
  /// The page over [catalogs]; [onOpen] opens a catalog.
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
  State<ShelfCatalogsPage> createState() => _ShelfCatalogsPageState();
}

final class _ShelfCatalogsPageState extends State<ShelfCatalogsPage> {
  bool _closing = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.catalogs,
      builder: (context, _) {
        if (!widget.catalogs.enabled && !_closing) {
          _closing = true;
          closeShelfPage(context);
        }
        return Scaffold(
          appBar: AppBar(title: Text(AppStrings.shelfCatalogs)),
          body: ListView(
            key: const Key('shelf-catalogs-page'),
            children: [
              ShelfCatalogsBody(
                catalogs: widget.catalogs,
                actions: widget.actions,
                onOpen: widget.onOpen,
              ),
            ],
          ),
        );
      },
    );
  }
}
