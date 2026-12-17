/// Keeping a library's catalogs.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_id.dart';
import 'package:niman/src/opds/catalog/catalog_list.dart';
import 'package:niman/src/opds/catalog/catalog_probe.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/catalog/catalog_secret.dart';
import 'package:niman/src/opds/catalog/catalog_secret_store.dart';
import 'package:niman/src/opds/opds_credentials.dart';

/// A library's catalogs (#1520): the list in the library's settings, which
/// travels with the sync, and what the device keeps for each — the
/// password and a trusted certificate — in the secure storage.
final class CatalogService {
  /// The catalogs of the library at [libraryPath], listed in `config` and
  /// with their secrets in `secrets` (the OS secure storage when omitted).
  new({
    required this.libraryPath,
    required this._config,
    CatalogSecretStore? secrets,
    this.prober = const CatalogProbe(),
  }) : _secrets = secrets ?? SecureCatalogSecretStore();

  /// The library's absolute path: the secrets are kept per library.
  final String libraryPath;

  /// What tries an address.
  final CatalogProbe prober;

  final LibraryConfigRepo _config;
  final CatalogSecretStore _secrets;
  final StreamController<String> _accountChanges =
      StreamController<String>.broadcast(sync: true);

  /// The id of a catalog whose way in changed: its address, user, password
  /// or trusted certificate was changed here, or it was removed. What kept
  /// something under the old account (an open connection, the thumbnails
  /// fetched with it) lets it go.
  Stream<String> get accountChanges => _accountChanges.stream;

  /// Closes [accountChanges]; the service is not used after.
  void close() => unawaited(_accountChanges.close());

  /// The list, as it changes: after a change here, and after a sync brought
  /// the settings of another device.
  ValueListenable<CatalogList> get changes => _config.catalogs;

  /// The library's catalogs, in the order they were added.
  Future<List<Catalog>> list() async => (await _config.config).catalogs.items;

  /// The catalog [id], or null when there is none.
  Future<Catalog?> byId(String id) async =>
      (await _config.config).catalogs.byId(id);

  /// What the catalog at [typed] is; see [CatalogProbe.probe].
  Future<CatalogProbeResult> probe(
    String typed, {
    String user = '',
    String? password,
    String? trustedFingerprint,
  }) => prober.probe(
    typed,
    user: user,
    password: password,
    trustedFingerprint: trustedFingerprint,
  );

  /// Keeps the catalog [found] as the library's, named [name] (the feed's
  /// own title by default), and returns it.
  ///
  /// The user name and the certificate are the ones it was tried with;
  /// [password] is the one it was tried with too, and stays on this device.
  /// An empty one is kept as it is (a catalog may ask for the account with
  /// the password left blank); null is none given.
  /// The secret is stored first, so the catalog never shows up here
  /// without it.
  Future<Catalog> add(
    CatalogFound found, {
    String? name,
    String? password,
  }) async {
    final taken = {for (final c in await list()) c.id};
    var id = newCatalogId();
    while (taken.contains(id)) {
      id = newCatalogId();
    }
    final uri = found.address.uri;
    final given = name?.trim() ?? '';
    final catalog = Catalog(
      id: id,
      name: given.isNotEmpty
          ? given
          : found.title.trim().isNotEmpty
          ? found.title.trim()
          : uri.host,
      url: uri.toString(),
      user: found.user,
    );
    final secret = CatalogSecret(
      origin: catalog.origin,
      password: catalog.user.isEmpty ? null : password,
      trustedFingerprint: found.trustedFingerprint,
    );
    final stored = !secret.isEmpty;
    if (stored) await _secrets.write(libraryPath, id, secret);
    try {
      await _config.update(
        (config) => config.copyWith(catalogs: config.catalogs.put(catalog)),
      );
    } on Object {
      if (stored) await _secrets.delete(libraryPath, id);
      rethrow;
    }
    return catalog;
  }

  /// Changes the catalog [id]; what is left out stays as it is. Nothing
  /// happens when there is no such catalog (the sync may have removed it).
  ///
  /// [url] is read as a typed address and throws a
  /// [CatalogAddressException] for one that is not. A [password] (an empty
  /// one is a password) or a [trustedFingerprint] replaces the device's. A
  /// catalog that moves to another origin loses the secret that was for the
  /// old one — the password is never sent to a server it was not typed
  /// for — unless the new one is given with it; a catalog left with no user
  /// keeps no password, and one whose user changes does not keep the old
  /// user's: it is the new user's to give.
  Future<void> update(
    String id, {
    String? name,
    String? url,
    String? user,
    String? password,
    String? trustedFingerprint,
  }) async {
    final before = await byId(id);
    if (before == null) return;
    final typed = url == null ? null : CatalogAddress.parse(url);
    final cleanName = name?.trim() ?? '';
    final changed = before.copyWith(
      name: cleanName.isEmpty ? null : cleanName,
      url: typed?.uri.toString(),
      user: user?.trim(),
    );
    await _config.update(
      (config) => config.copyWith(catalogs: config.catalogs.put(changed)),
    );
    final stored = await _secrets.read(libraryPath, id);
    final kept = stored != null && stored.origin == before.origin
        ? stored
        : null;
    final inherited = changed.origin == before.origin ? kept : null;
    final sameAccount = changed.user == before.user ? inherited : null;
    final secret = CatalogSecret(
      origin: changed.origin,
      password: changed.user.isEmpty ? null : password ?? sameAccount?.password,
      trustedFingerprint:
          _nonEmpty(trustedFingerprint) ?? inherited?.trustedFingerprint,
    );
    if (secret.isEmpty) {
      if (stored != null) await _secrets.delete(libraryPath, id);
    } else if (secret != stored) {
      await _secrets.write(libraryPath, id, secret);
    }
    if (url != null ||
        user != null ||
        password != null ||
        trustedFingerprint != null) {
      _announce(id);
    }
  }

  /// Removes the catalog [id] from the library and its secret from the
  /// device.
  Future<void> remove(String id) async {
    await _config.update(
      (config) => config.copyWith(catalogs: config.catalogs.removed(id)),
    );
    await _secrets.delete(libraryPath, id);
    _announce(id);
  }

  void _announce(String id) {
    if (!_accountChanges.isClosed) _accountChanges.add(id);
  }

  /// What this device opens [catalog] with.
  ///
  /// The secret counts only for the origin it was given for: one for
  /// another server (the address was edited elsewhere) is as good as none.
  Future<CatalogAccess> access(Catalog catalog) async {
    final stored = await _secrets.read(libraryPath, catalog.id);
    final secret = stored != null && stored.origin == catalog.origin
        ? stored
        : null;
    final password = secret?.password;
    final user = catalog.user;
    if (user.isEmpty) {
      return CatalogAccess(trustedFingerprint: secret?.trustedFingerprint);
    }
    return CatalogAccess(
      credentials: password == null
          ? null
          : OpdsCredentials(username: user, password: password),
      trustedFingerprint: secret?.trustedFingerprint,
      needsPassword: password == null,
    );
  }

  static String? _nonEmpty(String? value) =>
      value == null || value.isEmpty ? null : value;
}
