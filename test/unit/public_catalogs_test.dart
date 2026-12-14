// The catalogs offered ready to add (#1527): the list is data, and each entry
// has real answers of its server in test/fixtures/opds/ that this client
// reads: navigation opens, books are listed, an EPUB is offered straight and
// with no DRM, and the search says where it goes.
// The XML bodies are written as adjacent literals.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/settings/library_config_repo.dart';
import 'package:niman/src/opds/catalog/catalog.dart';
import 'package:niman/src/opds/catalog/catalog_access.dart';
import 'package:niman/src/opds/catalog/catalog_address.dart';
import 'package:niman/src/opds/catalog/catalog_probe.dart';
import 'package:niman/src/opds/catalog/catalog_probe_result.dart';
import 'package:niman/src/opds/catalog/catalog_service.dart';
import 'package:niman/src/opds/catalog/public_catalog.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_feed.dart';
import 'package:niman/src/opds/opds_feed_parser.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:niman/src/opds/opds_search_description.dart';
import 'package:niman/src/opds/opds_search_template.dart';
import 'package:niman/src/ui/shelf/catalog_feeds.dart';
import 'package:niman/src/ui/shelf/public_catalogs.dart';
import 'package:path/path.dart' as p;

import '../fakes/fake_catalog_secret_store.dart';
import '../fakes/fake_opds_server.dart';

/// The fixtures of one catalog: its root, a page of books, the OpenSearch
/// description (null when the catalog's own is dead) and a page of results.
typedef _Fixtures = ({
  String root,
  String books,
  String? description,
  String results,
  String booksAt,
  String resultsAt,
});

/// One line per entry of the list: adding a catalog adds its fixtures here.
const Map<String, _Fixtures> _fixtures = {
  'gutenberg': (
    root: 'gutenberg-root.xml',
    books: 'gutenberg-book.xml',
    description: null,
    results: 'gutenberg-search.xml',
    booksAt: 'https://www.gutenberg.org/ebooks/345.opds',
    resultsAt: 'https://www.gutenberg.org/ebooks/search.opds/?query=dracula',
  ),
  'textos': (
    root: 'textos-root.xml',
    books: 'textos-popular.xml',
    description: 'textos-opensearch.xml',
    results: 'textos-search.xml',
    booksAt: 'https://www.textos.info/populares.atom',
    resultsAt: 'https://www.textos.info/busqueda.atom&query=kafka',
  ),
  'wolnelektury': (
    root: 'wolnelektury-root.xml',
    books: 'wolnelektury-books.xml',
    description: 'wolnelektury-opensearch.xml',
    results: 'wolnelektury-search.xml',
    booksAt: 'https://wolnelektury.pl/opds/kind/liryka/',
    resultsAt: 'https://wolnelektury.pl/opds/search/?q=dante',
  ),
};

String _text(String name) =>
    File(p.join('test', 'fixtures', 'opds', name)).readAsStringSync();

OpdsFeed _read(String name, String url) => OpdsFeedParser.parse(
  File(p.join('test', 'fixtures', 'opds', name)).readAsBytesSync(),
  Uri.parse(url),
);

void main() {
  group('the list', () {
    test('is short, with an entry apiece in the fixtures below', () {
      expect(publicCatalogs, isNotEmpty);
      expect(publicCatalogs.length, lessThanOrEqualTo(8));
      expect({for (final c in publicCatalogs) c.id}, _fixtures.keys.toSet());
    });

    test('has one id, one name and one https address apiece', () {
      expect({
        for (final c in publicCatalogs) c.id,
      }, hasLength(publicCatalogs.length));
      expect({
        for (final c in publicCatalogs) c.name,
      }, hasLength(publicCatalogs.length));
      for (final catalog in publicCatalogs) {
        final address = CatalogAddress.parse(catalog.address);
        expect(address.uri.scheme, 'https', reason: catalog.id);
        expect(address.uri.userInfo, isEmpty, reason: catalog.id);
        expect(catalog.name.trim(), isNotEmpty);
        expect(catalog.about().trim(), isNotEmpty, reason: catalog.id);
        expect(catalog.languages.every((l) => l.length == 2), isTrue);
      }
    });

    test('names Standard Ebooks nowhere: it wants an account', () {
      expect(
        publicCatalogs.where((c) => c.address.contains('standardebooks')),
        isEmpty,
      );
    });
  });

  for (final catalog in publicCatalogs) {
    final fixtures = _fixtures[catalog.id];
    if (fixtures == null) continue;
    group(catalog.name, () {
      final root = _read(fixtures.root, catalog.address);

      test('opens: its root has doors to feeds on its own host', () {
        final doors = root.entries.where((e) => e.isNavigation).toList();
        expect(doors, isNotEmpty);
        final host = Uri.parse(catalog.address).host;
        for (final door in doors) {
          expect(
            door.navigation!.url.host,
            endsWith(host.replaceFirst('www.', '')),
          );
        }
        expect(root.title, isNotEmpty);
      });

      test('lists books, each with an EPUB offered straight and no DRM', () {
        final feed = _read(fixtures.books, fixtures.booksAt);
        final books = feed.entries.where((e) => e.isAcquisition).toList();
        expect(books, isNotEmpty);
        for (final book in books) {
          expect(book.title, isNotEmpty);
          expect(book.isProtected, isFalse, reason: book.title);
          final epubs = book.openable.where((a) => a.format == OpdsFormat.epub);
          expect(epubs, isNotEmpty, reason: book.title);
          expect(epubs.first.isIndirect, isFalse);
          expect(epubs.first.url.scheme, anyOf('http', 'https'));
        }
      });

      test('can be searched, and the search goes to its own host', () {
        expect(root.isSearchable, isTrue);
        final host = Uri.parse(catalog.address).host.replaceFirst('www.', '');
        final description = fixtures.description;
        if (description == null) {
          // Gutenberg's own description answers 404 (checked 2026-12-14): the
          // entry carries the search that does answer.
          expect(root.searchDescription, isNotNull);
          expect(catalog.search, isNotNull);
          return;
        }
        final template = OpdsSearchDescription.parse(_text(description)).best;
        expect(template, isNotNull);
        final address = template!.expand('kafka', root.url);
        expect(address.host, endsWith(host));
        expect(address.toString(), contains('kafka'));
      });

      test('answers a search with books, or with doors to them', () {
        final feed = _read(fixtures.results, fixtures.resultsAt);
        expect(feed.entries, isNotEmpty);
        expect(
          feed.entries.every((e) => e.isAcquisition || e.isNavigation),
          isTrue,
        );
      });
    });
  }

  group('textos.info', () {
    test('its sections are rel http://opds-spec.org/subsection', () {
      final root = _read(
        'textos-root.xml',
        'https://www.textos.info/catalogo.atom',
      );
      final titles = {
        for (final e in root.entries)
          if (e.isNavigation) e.title,
      };
      expect(titles, containsAll(['Autores', 'T\u00edtulos', 'Etiquetas']));
      final authors = _read(
        'textos-authors.xml',
        'https://www.textos.info/autores.atom',
      );
      expect(authors.entries.every((e) => e.isNavigation), isTrue);
    });

    test('a page says its totals, and an EPUB, a MOBI and a PDF', () {
      final feed = _read(
        'textos-popular.xml',
        'https://www.textos.info/populares.atom',
      );
      expect(feed.totalResults, greaterThan(feed.entries.length));
      expect(feed.hasNext, isTrue);
      final book = feed.entries.first;
      expect(book.acquisitions.map((a) => a.format), [
        OpdsFormat.epub,
        OpdsFormat.mobi,
        OpdsFormat.pdf,
      ]);
      expect(book.openable.map((a) => a.format), [
        OpdsFormat.epub,
        OpdsFormat.pdf,
      ]);
      expect(book.language, 'es');
    });
  });

  group('Wolne Lektury', () {
    test('a book is a book though it links to its page', () {
      final feed = _read(
        'wolnelektury-books.xml',
        'https://wolnelektury.pl/opds/kind/liryka/',
      );
      for (final entry in feed.entries) {
        expect(entry.isAcquisition, isTrue);
        expect(entry.navigation, isNotNull, reason: 'it links to its page');
        expect(entry.authors, isNotEmpty);
      }
    });

    test('its search template has fields the client leaves out', () {
      final template = OpdsSearchDescription.parse(
        _text('wolnelektury-opensearch.xml'),
      ).best!;
      expect(
        template
            .expand('dante', Uri.parse('https://wolnelektury.pl/opds/'))
            .toString(),
        'https://wolnelektury.pl/opds/search/?q=dante',
      );
    });
  });

  group(
    'Ebooks libres et gratuits (not offered: its server answers in 4 to 40 s)',
    () {
      test(
        'is read: doors with no relation, inline icons, the old namespace',
        () {
          final root = _read(
            'ebooksgratuits-root.xml',
            'https://www.ebooksgratuits.com/opds/index.php',
          );
          expect(root.entries.every((e) => e.isNavigation), isTrue);
          expect(root.entries.first.thumbnail!.isData, isTrue);
          expect(root.searchDescription!.path, '/opds/opensearch.xml');
          final books = _read(
            'ebooksgratuits-books.xml',
            'https://www.ebooksgratuits.com/opds/feed.php',
          );
          expect(books.totalResults, greaterThan(100));
          expect(books.entries.first.openable.first.format, OpdsFormat.epub);
          final template = OpdsSearchDescription.parse(
            _text('ebooksgratuits-opensearch.xml'),
          ).best!;
          expect(
            template.expand('verne', books.url).toString(),
            'https://www.ebooksgratuits.com/opds/feed.php?mode=search&query=verne',
          );
        },
      );
    },
  );

  group('each goes through the probe and the service like any catalog', () {
    for (final catalog in publicCatalogs) {
      test(catalog.name, () async {
        final fixtures = _fixtures[catalog.id]!;
        final server = await FakeOpdsServer.start((r) {
          r.response.headers.contentType = ContentType.parse(
            'application/atom+xml;profile=opds-catalog',
          );
          r.response.add(utf8.encode(_text(fixtures.root)));
        });
        addTearDown(server.close);
        final lib = await Directory.systemTemp.createTemp('niman_public_');
        addTearDown(() => lib.delete(recursive: true));
        final service = CatalogService(
          libraryPath: lib.path,
          config: LibraryConfigRepo(lib.path),
          secrets: FakeCatalogSecretStore(),
          prober: const CatalogProbe(timeout: Duration(seconds: 5)),
        );
        final result = await service.probe('${server.url('/')}');
        expect(result, isA<CatalogFound>(), reason: '$result');
        final found = result as CatalogFound;
        expect(found.credentialsNeeded, isFalse);
        expect(found.searchable, isTrue);
        final added = await service.add(found, name: catalog.name);
        expect(added.name, catalog.name);
        expect(added.user, isEmpty);
        expect(await service.list(), [added]);
      });
    }

    test('one already in the library is told by its address', () async {
      final lib = await Directory.systemTemp.createTemp('niman_public_');
      addTearDown(() => lib.delete(recursive: true));
      final service = CatalogService(
        libraryPath: lib.path,
        config: LibraryConfigRepo(lib.path),
        secrets: FakeCatalogSecretStore(),
      );
      final entry = publicCatalogs.first;
      final found = CatalogFound(
        address: CatalogAddress.parse(entry.address),
        title: 'x',
        credentialsNeeded: false,
        searchable: true,
      );
      expect(entry.isInAny(await service.list()), isFalse);
      await service.add(found, name: 'Mine');
      expect(entry.isInAny(await service.list()), isTrue);
      final other = publicCatalogs.last;
      expect(other.isInAny(await service.list()), isFalse);
    });
  });

  group('which catalog is which', () {
    final gutenberg = publicCatalogs.firstWhere((c) => c.id == 'gutenberg');
    Catalog at(String url, {String name = 'x'}) =>
        Catalog(id: 'c1', name: name, url: url);

    test('by the address it is kept at, however it was added', () {
      expect(
        gutenberg.isIn(at('https://www.gutenberg.org/ebooks.opds/')),
        isTrue,
      );
      expect(
        publicCatalogOf(
          at('https://www.gutenberg.org/ebooks.opds/', name: 'Mine'),
        ),
        same(gutenberg),
      );
    });

    test('never by the host: another catalog on the server is another', () {
      expect(
        gutenberg.isIn(at('https://www.gutenberg.org/other.opds')),
        isFalse,
      );
      expect(gutenberg.isIn(at('https://www.gutenberg.org/')), isFalse);
      expect(
        gutenberg.isIn(at('http://www.gutenberg.org/ebooks.opds/')),
        isFalse,
      );
      expect(publicCatalogOf(at('https://example.org/opds')), isNull);
    });

    test('and by an address the list vouches for', () {
      const entry = PublicCatalog(
        id: 'x',
        name: 'X',
        address: 'https://x.example/opds/v1',
        alsoAt: ['https://x.example/opds/v2'],
        about: _about,
      );
      expect(entry.isIn(at('https://x.example/opds/v1')), isTrue);
      expect(entry.isIn(at('https://x.example/opds/v2')), isTrue);
      expect(entry.isIn(at('https://x.example/opds/v3')), isFalse);
    });
  });

  group('a catalog whose own search description is dead', () {
    test('Project Gutenberg has a search of its own to fall back on', () {
      final gutenberg = publicCatalogs.firstWhere((c) => c.id == 'gutenberg');
      expect(
        gutenberg.search!
            .expand('dante', Uri.parse(gutenberg.address))
            .toString(),
        'https://www.gutenberg.org/ebooks/search.opds/?query=dante',
      );
    });

    test(
      'every fallback is a template with a place for the terms, on its host',
      () {
        for (final catalog in publicCatalogs) {
          final search = catalog.search;
          if (search == null) continue;
          expect(search.hasSearchTerms, isTrue, reason: catalog.id);
          expect(
            search.expand('x', Uri.parse(catalog.address)).host,
            Uri.parse(catalog.address).host,
          );
        }
      },
    );

    test('is searched with it, however the catalog was added', () async {
      final server = await FakeOpdsServer.start((r) {
        switch (r.uri.path) {
          case '/osd':
            r.response.statusCode = HttpStatus.notFound;
          case '/find':
            r.response.headers.contentType = ContentType.parse(
              'application/atom+xml',
            );
            r.response.write(
              '<feed xmlns="http://www.w3.org/2005/Atom"><title>found '
              '${r.uri.queryParameters['query']}</title></feed>',
            );
          default:
            r.response.headers.contentType = ContentType.parse(
              'application/atom+xml',
            );
            r.response.write(
              '<feed xmlns="http://www.w3.org/2005/Atom"><title>root</title>'
              '<link rel="search" type="application/opensearchdescription+xml" '
              'href="/osd"/></feed>',
            );
        }
      });
      addTearDown(server.close);
      final known = [
        PublicCatalog(
          id: 'x',
          name: 'X',
          address: '${server.url('/opds')}',
          search: const OpdsSearchTemplate('/find?query={searchTerms}'),
          about: _about,
        ),
      ];
      // A catalog the user typed in by hand, under a name of their own.
      final byHand = Catalog(
        id: 'zz',
        name: 'Mine',
        url: '${server.url('/opds')}',
      );
      final feeds = OpdsCatalogFeeds(
        byHand,
        const CatalogAccess(),
        among: known,
      );
      addTearDown(feeds.close);
      final root = await feeds.root();
      expect((await feeds.search(root, 'dante')).title, 'found dante');

      // Another catalog on the same server has no such fallback.
      final other = OpdsCatalogFeeds(
        Catalog(id: 'o', name: 'o', url: '${server.url('/elsewhere')}'),
        const CatalogAccess(),
        among: known,
      );
      addTearDown(other.close);
      await expectLater(
        other.search(await other.root(), 'dante'),
        throwsA(isA<OpdsNotFound>()),
      );
    });
  });

  test('a PublicCatalog is not a Catalog: it keeps no account', () {
    const entry = PublicCatalog(
      id: 'x',
      name: 'X',
      address: 'x.example/opds',
      about: _about,
    );
    expect(entry.languages, isEmpty);
  });
}

String _about() => 'x';
