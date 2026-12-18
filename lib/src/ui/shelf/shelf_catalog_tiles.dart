import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/shelf/catalog_menu_button.dart';
import 'package:niman/src/ui/strings.dart';

/// The library's catalogs as rows, and **Add catalog** under them (#1523):
/// the Catalogs page of a phone, and of a wide window whose column is out of
/// sight. A catalog's own menu edits or removes it.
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
            trailing: CatalogMenuButton(
              catalog: catalog,
              onEdit: onEdit,
              onRemove: onRemove,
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
