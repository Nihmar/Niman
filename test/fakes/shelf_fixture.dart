import 'dart:io';

import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/library_books.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:path/path.dart' as p;

import 'fake_catalog_secret_store.dart';
import 'fake_library_session.dart';

/// A library on disk with its catalogs (#1520, #1523): a fake session whose
/// settings hand out a real [CatalogService] over the library's
/// `settings.json`, with the device's secrets in memory.
///
/// The file is real, so what writes it runs under `tester.runAsync`; after
/// the first read the settings are cached and a change that writes nothing
/// — a password, a trusted certificate — is a matter of microtasks.
final class ShelfFixture {
  new _(
    this.dir,
    this.session,
    this.repo,
    this.secrets,
    this.service,
    this.books,
  );

  /// Opens a library in a new folder.
  static Future<ShelfFixture> open() async {
    final dir = await Directory.systemTemp.createTemp('niman_shelf_');
    final session = FakeLibrarySession();
    await session.open(dir.path, create: true);
    final repo = LibraryConfigRepo(dir.path);
    // Read once, here, so that what follows is cached.
    await repo.config;
    final secrets = FakeCatalogSecretStore();
    final service = CatalogService(
      libraryPath: dir.path,
      config: repo,
      secrets: secrets,
    );
    final books = LibraryBooks(
      root: dir.path,
      config: repo,
      catalogs: service,
      wrote: (root, files) async {},
      cacheDirectory: () async => Directory(p.join(dir.path, '.cache')),
      pagesDirectory: () async => Directory(p.join(dir.path, '.pages')),
      places: OutsideBooks(() async => p.join(dir.path, '.device')),
    );
    session
      ..catalogs = service
      ..books = books;
    return ShelfFixture._(dir, session, repo, secrets, service, books);
  }

  /// The library's folder.
  final Directory dir;

  /// The session.
  final FakeLibrarySession session;

  /// The reader of the library's settings.
  final LibraryConfigRepo repo;

  /// The library's downloads, origins and thumbnails.
  final LibraryBooks books;

  /// What the device keeps.
  final FakeCatalogSecretStore secrets;

  /// The catalogs.
  final CatalogService service;

  /// Adds a catalog, as the dialog does once it was found.
  Future<Catalog> addCatalog(
    String name, {
    String url = 'https://books.test/opds',
    String user = '',
    String? password,
  }) => service.add(
    CatalogFound(
      address: CatalogAddress.parse(url),
      title: name,
      credentialsNeeded: user.isNotEmpty,
      searchable: true,
      user: user,
    ),
    name: name,
    password: password,
  );

  /// Waits for the writes the settings have queued: what a test awaits
  /// (under `runAsync`) before it looks at what a change did.
  Future<void> settled() => repo.update((config) => config);

  /// Closes the library and removes its folder.
  Future<void> dispose() async {
    books.dispose();
    await session.close();
    await session.dispose();
    await dir.delete(recursive: true);
  }
}
