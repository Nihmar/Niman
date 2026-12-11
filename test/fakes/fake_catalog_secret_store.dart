import 'package:niman/src/opds/catalog/catalog_secret.dart';
import 'package:niman/src/opds/catalog/catalog_secret_store.dart';
import 'package:path/path.dart' as p;

/// An in-memory [CatalogSecretStore] for tests.
final class FakeCatalogSecretStore implements CatalogSecretStore {
  /// The stored secrets, by [SecureCatalogSecretStore.keyOf].
  final Map<String, CatalogSecret> secrets = {};

  /// What [write] throws instead of storing, when set.
  Exception? writeFailure;

  String _key(String libraryPath, String catalogId) =>
      SecureCatalogSecretStore.keyOf(p.normalize(libraryPath), catalogId);

  @override
  Future<CatalogSecret?> read(String libraryPath, String catalogId) async =>
      secrets[_key(libraryPath, catalogId)];

  @override
  Future<void> write(
    String libraryPath,
    String catalogId,
    CatalogSecret secret,
  ) async {
    final failure = writeFailure;
    if (failure != null) throw failure;
    secrets[_key(libraryPath, catalogId)] = secret;
  }

  @override
  Future<void> delete(String libraryPath, String catalogId) async {
    secrets.remove(_key(libraryPath, catalogId));
  }
}
