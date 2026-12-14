import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// A catalog's own menu choices.
enum _CatalogChoice { edit, remove }

/// The library's catalogs as rows, and **Add catalog** under them (#1523):
/// the Shelf's column on a wide window and its Catalogs page on a phone.
/// A catalog's own menu edits or removes it.
final class ShelfCatalogTiles extends StatelessWidget {
  /// The rows of [catalogs], [selectedId] being the one shown.
  const new({
    required this.catalogs,
    required this.onOpen,
    required this.onAdd,
    required this.onEdit,
    required this.onRemove,
    this.selectedId,
    super.key,
  });

  /// The catalogs, in the order they were added.
  final List<Catalog> catalogs;

  /// The catalog on screen, if any.
  final String? selectedId;

  /// Opens a catalog.
  final ValueChanged<Catalog> onOpen;

  /// **Add catalog**.
  final VoidCallback onAdd;

  /// A catalog's **Edit**.
  final ValueChanged<Catalog> onEdit;

  /// A catalog's **Remove**.
  final ValueChanged<Catalog> onRemove;

  @override
  Widget build(BuildContext context) {
    final dense = pointerDense(Theme.of(context));
    return Column(
      children: [
        if (catalogs.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              AppStrings.shelfNoCatalogs,
              key: const Key('shelf-no-catalogs'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final catalog in catalogs)
          ListTile(
            key: Key('catalog-${catalog.id}'),
            dense: dense,
            selected: catalog.id == selectedId,
            leading: const Icon(Icons.cloud_outlined),
            title: Text(catalog.name, maxLines: 1),
            onTap: () => onOpen(catalog),
            trailing: PopupMenuButton<_CatalogChoice>(
              key: Key('catalog-menu-${catalog.id}'),
              icon: const Icon(Icons.more_vert),
              onSelected: (choice) => switch (choice) {
                _CatalogChoice.edit => onEdit(catalog),
                _CatalogChoice.remove => onRemove(catalog),
              },
              itemBuilder: (context) => [
                menuItem<_CatalogChoice>(
                  context,
                  key: const Key('catalog-edit'),
                  value: _CatalogChoice.edit,
                  child: Text(AppStrings.catalogEdit),
                ),
                menuItem<_CatalogChoice>(
                  context,
                  key: const Key('catalog-remove'),
                  value: _CatalogChoice.remove,
                  child: Text(AppStrings.catalogRemove),
                ),
              ],
            ),
          ),
        ListTile(
          key: const Key('shelf-add-catalog'),
          dense: dense,
          leading: const Icon(Icons.add),
          title: Text(AppStrings.shelfAddCatalog),
          onTap: onAdd,
        ),
      ],
    );
  }
}
