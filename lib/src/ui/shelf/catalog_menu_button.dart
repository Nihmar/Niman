import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// A catalog's own menu choices.
enum _CatalogChoice { edit, remove }

/// The menu at the end of a catalog's row (#1523): **Edit** and **Remove**.
/// Keys: `catalog-menu-` with the catalog's id, `catalog-edit` and
/// `catalog-remove`.
final class CatalogMenuButton extends StatelessWidget {
  /// The menu of [catalog].
  const new({
    required this.catalog,
    required this.onEdit,
    required this.onRemove,
    super.key,
  });

  /// The catalog the menu is of.
  final Catalog catalog;

  /// **Edit**.
  final ValueChanged<Catalog> onEdit;

  /// **Remove**.
  final ValueChanged<Catalog> onRemove;

  @override
  Widget build(BuildContext context) => PopupMenuButton<_CatalogChoice>(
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
  );
}
