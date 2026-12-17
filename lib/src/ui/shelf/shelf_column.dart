import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/shelf/shelf_catalog_tiles.dart';
import 'package:niman/src/ui/strings.dart';

/// The Shelf's column on a wide window (#1523, mockup D1): **In the
/// library**, and under **Catalogs** each catalog with **Add catalog**.
/// Without the catalogs feature there is only the library.
final class ShelfColumn extends StatelessWidget {
  /// The column over [catalogs]; [selectedId] is the catalog on screen, and
  /// none means the library's page.
  const new({
    required this.catalogs,
    required this.catalogsOn,
    required this.onLibrary,
    required this.onOpen,
    required this.onAdd,
    required this.onEdit,
    required this.onRemove,
    this.books = 0,
    this.selectedId,
    super.key,
  });

  /// The column's width.
  static const double width = 248;

  /// How many books the library has, said beside **In the library**; none
  /// says nothing.
  final int books;

  /// The library's catalogs.
  final List<Catalog> catalogs;

  /// Whether the library has the catalogs on.
  final bool catalogsOn;

  /// The catalog on screen, if any.
  final String? selectedId;

  /// **In the library**.
  final VoidCallback onLibrary;

  /// A catalog opened.
  final ValueChanged<Catalog> onOpen;

  /// **Add catalog**.
  final VoidCallback onAdd;

  /// A catalog's **Edit**.
  final ValueChanged<Catalog> onEdit;

  /// A catalog's **Remove**.
  final ValueChanged<Catalog> onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: ListView(
        key: const Key('shelf-column'),
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            key: const Key('shelf-library'),
            dense: pointerDense(theme),
            selected: selectedId == null,
            leading: const Icon(Icons.menu_book_outlined),
            title: Text(AppStrings.shelfInLibrary),
            trailing: books == 0 ? null : Text('$books'),
            onTap: onLibrary,
          ),
          if (catalogsOn) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                AppStrings.shelfCatalogs,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            ShelfCatalogTiles(
              catalogs: catalogs,
              selectedId: selectedId,
              onOpen: onOpen,
              onAdd: onAdd,
              onEdit: onEdit,
              onRemove: onRemove,
            ),
          ],
        ],
      ),
    );
  }
}
