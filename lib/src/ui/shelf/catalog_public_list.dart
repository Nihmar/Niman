import 'package:flutter/material.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/public_catalog.dart';
import 'package:niman/src/ui/dictionaries/dictionary_names.dart';
import 'package:niman/src/ui/strings.dart';

/// The public catalogs offered under the Add catalog dialog's fields
/// (#1527, mockup D4): a name, one line on what each holds and the language
/// of its books, with **Add**, one tap. One the library already has says
/// *Added* in its place, and one being tried shows it.
final class CatalogPublicList extends StatelessWidget {
  /// The rows of [catalogs]; [existing] are the library's own, [adding] is
  /// the id of the one being tried, and [onAdd] adds one.
  const new({
    required this.catalogs,
    required this.existing,
    required this.onAdd,
    this.adding,
    super.key,
  });

  /// What is offered.
  final List<PublicCatalog> catalogs;

  /// The catalogs the library has.
  final List<Catalog> existing;

  /// The id of the catalog being tried, or null.
  final String? adding;

  /// Adds the catalog tapped.
  final ValueChanged<PublicCatalog> onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: const Key('catalog-public'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(AppStrings.catalogPublicTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        for (final catalog in catalogs)
          _Row(
            key: Key('catalog-public-${catalog.id}'),
            catalog: catalog,
            added: catalog.isInAny(existing),
            trying: adding == catalog.id,
            enabled: adding == null,
            onAdd: () => onAdd(catalog),
          ),
      ],
    );
  }
}

final class _Row extends StatelessWidget {
  const new({
    required this.catalog,
    required this.added,
    required this.trying,
    required this.enabled,
    required this.onAdd,
    super.key,
  });

  final PublicCatalog catalog;
  final bool added;
  final bool trying;
  final bool enabled;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final languages = [
      for (final code in catalog.languages) DictionaryNames.native(code),
    ].join(', ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.menu_book_outlined, size: 20, color: muted),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  languages.isEmpty
                      ? catalog.name
                      : '${catalog.name} \u00b7 $languages',
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  catalog.about(),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (added)
            Text(
              AppStrings.catalogPublicAdded,
              key: Key('catalog-public-added-${catalog.id}'),
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            )
          else if (trying)
            SizedBox.square(
              key: Key('catalog-public-trying-${catalog.id}'),
              dimension: 18,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          else
            OutlinedButton(
              key: Key('catalog-public-add-${catalog.id}'),
              onPressed: enabled ? onAdd : null,
              child: Text(AppStrings.catalogAdd),
            ),
        ],
      ),
    );
  }
}
