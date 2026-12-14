import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/public_catalog.dart';
import 'package:niman/src/opds/opds_search_template.dart';
import 'package:niman/src/ui/strings.dart';

/// The catalogs offered ready to add (#1527): short, curated, with free and
/// DRM-free books and no account. Each is one entry here, its line in
/// the language files, and its fixture in `test/fixtures/opds/` named in
/// `test/unit/public_catalogs_test.dart`.
final List<PublicCatalog> publicCatalogs = List.unmodifiable([
  PublicCatalog(
    id: 'gutenberg',
    name: 'Project Gutenberg',
    address: 'https://www.gutenberg.org/ebooks.opds/',
    // The description its feeds link to is a 404; this search answers.
    search: const OpdsSearchTemplate(
      'https://www.gutenberg.org/ebooks/search.opds/?query={searchTerms}',
      type: 'application/atom+xml;profile=opds-catalog',
    ),
    about: () => AppStrings.catalogPublicGutenberg,
  ),
  PublicCatalog(
    id: 'textos',
    name: 'textos.info',
    address: 'https://www.textos.info/catalogo.atom',
    languages: const ['es'],
    about: () => AppStrings.catalogPublicTextos,
  ),
  PublicCatalog(
    id: 'wolnelektury',
    name: 'Wolne Lektury',
    address: 'https://wolnelektury.pl/opds/',
    languages: const ['pl'],
    about: () => AppStrings.catalogPublicWolneLektury,
  ),
]);

/// The public catalog [catalog] is, or null: by its address, wherever it came
/// from (the list, the address typed, another device).
PublicCatalog? publicCatalogOf(Catalog catalog, {List<PublicCatalog>? among}) {
  for (final entry in among ?? publicCatalogs) {
    if (entry.isIn(catalog)) return entry;
  }
  return null;
}
