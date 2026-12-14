import 'package:meta/meta.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';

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

  /// Whether [catalog] is this one: the same address as it is kept.
  bool isIn(Catalog catalog) => catalog.url == _kept;

  String get _kept => CatalogAddress.parse(address).uri.toString();

  /// Whether any of [catalogs] is this one.
  bool isInAny(Iterable<Catalog> catalogs) => catalogs.any(isIn);
}
