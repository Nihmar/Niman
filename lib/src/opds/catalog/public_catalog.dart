import 'package:meta/meta.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/opds_search_template.dart';

/// A public catalog the app offers ready to add (#1527): free, DRM-free
/// books and no account.
@immutable
final class PublicCatalog {
  /// A catalog called [name] at [address], with the [languages] its books
  /// are in (empty for many) and [about], one line on what it holds in the
  /// language of the app.
  const new({
    required this.id,
    required this.name,
    required this.address,
    required this.about,
    this.languages = const [],
    this.alsoAt = const [],
    this.search,
  });

  /// What identifies it in the interface (a key, never shown).
  final String id;

  /// What it is called: a name, not translated.
  final String name;

  /// The root feed's address.
  final String address;

  /// The codes of the languages of its books, or none when it holds many.
  final List<String> languages;

  /// One line on what it holds, in the language in use.
  final String Function() about;

  /// Other addresses the same catalog is known by (its OPDS 2.0 root, say),
  /// each one this list vouches for.
  final List<String> alsoAt;

  /// What to search with when the catalog's own search description does not
  /// answer (Project Gutenberg's is a 404): the server's own search address,
  /// as an OpenSearch template. Used only then; a description that works
  /// wins.
  final OpdsSearchTemplate? search;

  /// Whether [catalog] is this one: it is kept at [address], or at one of
  /// [alsoAt]. The match is by address, as they are kept, and never by host:
  /// another catalog on the same server is another catalog.
  bool isIn(Catalog catalog) =>
      [address, ...alsoAt].any((a) => _kept(a) == catalog.url);

  static String _kept(String address) =>
      CatalogAddress.parse(address).uri.toString();

  /// Whether any of [catalogs] is this one.
  bool isInAny(Iterable<Catalog> catalogs) => catalogs.any(isIn);
}
