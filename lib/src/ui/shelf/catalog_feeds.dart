import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/catalog/public_catalog.dart';
import 'package:niman/src/opds/opds_client.dart';
import 'package:niman/src/opds/opds_feed.dart';
import 'package:niman/src/ui/shelf/public_catalogs.dart';

/// What browsing a catalog asks of the OPDS client (#1521): its feeds, and
/// a search. A seam so that a test browses a catalog held in memory.
abstract interface class CatalogFeeds {
  /// The catalog's root feed.
  Future<OpdsFeed> root();

  /// The feed at [url].
  Future<OpdsFeed> feed(Uri url);

  /// The result of searching [terms] from [from].
  Future<OpdsFeed> search(OpdsFeed from, String terms);

  /// Lets go of the connection.
  void close();
}

/// Opens [catalog] with what this device holds for it.
typedef CatalogFeedsOpener = CatalogFeeds Function(
  Catalog catalog,
  CatalogAccess access,
);

/// The feeds of a catalog as `OpdsClient` reads them.
final class OpdsCatalogFeeds implements CatalogFeeds {
  /// Reads [catalog] with [access]. When it is one of the public catalogs
  /// ([among], the list by default) that has a search of its own to fall back
  /// on, it searches with that when its description is dead.
  new(Catalog catalog, CatalogAccess access, {List<PublicCatalog>? among})
    : _client = OpdsClient(
        catalog: catalog.uri,
        credentials: access.credentials,
        trustedFingerprint: access.trustedFingerprint,
        fallbackSearch: publicCatalogOf(catalog, among: among)?.search,
      );

  final OpdsClient _client;

  @override
  Future<OpdsFeed> root() => _client.root();

  @override
  Future<OpdsFeed> feed(Uri url) => _client.feed(url);

  @override
  Future<OpdsFeed> search(OpdsFeed from, String terms) =>
      _client.search(from, terms);

  @override
  void close() => _client.close();
}

/// The opener the app uses.
CatalogFeeds openCatalogFeeds(Catalog catalog, CatalogAccess access) =>
    OpdsCatalogFeeds(catalog, access);
