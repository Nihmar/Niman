import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/secure_key_store.dart';
import 'package:niman/src/opds/catalog/catalog_secret.dart';
import 'package:path/path.dart' as p;

/// Where a catalog's password lives (#1520): on the device, never in the
/// library's settings, never in the database, never in a log.
abstract interface class CatalogSecretStore {
  /// The secret of catalog [catalogId] of the library at [libraryPath], or
  /// null when this device has none (the catalog came with the sync).
  Future<CatalogSecret?> read(String libraryPath, String catalogId);

  /// Stores [secret] for the catalog, replacing any previous one.
  Future<void> write(
    String libraryPath,
    String catalogId,
    CatalogSecret secret,
  );

  /// Removes the catalog's secret (no-op when there is none).
  Future<void> delete(String libraryPath, String catalogId);
}

/// [CatalogSecretStore] on the OS secure storage, as the sync's password
/// is kept: the same [SecureKeyStore], the macOS login-keychain fallback
/// included.
///
/// One entry per library and catalog under
/// `opds.<normalized library path>.<catalog id>`; its value is the JSON of
/// a [CatalogSecret].
final class SecureCatalogSecretStore implements CatalogSecretStore {
  /// A store over the given storage (the platform's default when omitted).
  new([FlutterSecureStorage storage = const FlutterSecureStorage()])
    : _keys = SecureKeyStore(log: _log, storage: storage);

  final SecureKeyStore _keys;

  static const _log = AppLogger(name: 'opds');

  /// The storage key of the catalog's secret.
  static String keyOf(String libraryPath, String catalogId) =>
      'opds.${p.normalize(libraryPath)}.$catalogId';

  @override
  Future<CatalogSecret?> read(String libraryPath, String catalogId) async {
    final text = await _keys.read(keyOf(libraryPath, catalogId));
    final secret = text == null ? null : CatalogSecret.fromJsonText(text);
    _log.debug(
      'secret: read for catalog $catalogId: '
      '${text == null
          ? 'none'
          : secret == null
          ? 'unreadable'
          : 'present'}',
    );
    return secret;
  }

  @override
  Future<void> write(
    String libraryPath,
    String catalogId,
    CatalogSecret secret,
  ) async {
    await _keys.write(keyOf(libraryPath, catalogId), secret.toJsonText());
    _log.info('secret: stored for catalog $catalogId');
  }

  @override
  Future<void> delete(String libraryPath, String catalogId) async {
    await _keys.delete(keyOf(libraryPath, catalogId));
    _log.info('secret: deleted for catalog $catalogId');
  }
}
