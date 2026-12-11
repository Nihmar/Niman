// The XML bodies are written as adjacent literals, one element a line.
// ignore_for_file: missing_whitespace_between_adjacent_strings

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/opds_acquisition_kind.dart';
import 'package:niman/src/opds/opds_entry.dart';
import 'package:niman/src/opds/opds_entry_kind.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/opds/opds_feed.dart';
import 'package:niman/src/opds/opds_feed_parser.dart';
import 'package:niman/src/opds/opds_format.dart';
import 'package:path/path.dart' as p;

OpdsFeed read(String name, String url) => OpdsFeedParser.parse(
  File(p.join('test', 'fixtures', 'opds', name)).readAsBytesSync(),
  Uri.parse(url),
);

List<OpdsFormat> formats(OpdsEntry entry) => [
  for (final a in entry.acquisitions) a.format,
];

void main() {
  group('Calibre content server', () {
    test('the root is all navigation, found by the links, not the kind', () {
      final feed = read('calibre-root.xml', 'http://calibre.example/opds');
      expect(feed.title, 'calibre Library');
      expect(feed.subtitle, 'Books in your library');
      expect(feed.entries, hasLength(5));
      expect(feed.entries.map((e) => e.kind).toSet(), {
        OpdsEntryKind.navigation,
      });
      expect(feed.hasAcquisitions, isFalse);
      expect(
        feed.entries.first.navigation!.url.toString(),
        'http://calibre.example/opds/navcatalog/4f6e6577657374'
        '?library_id=Calibre_Library',
      );
      expect(
        feed.start,
        Uri.parse('http://calibre.example/opds?library_id=Calibre_Library'),
      );
    });

    test('the search link carries its own template', () {
      final feed = read('calibre-root.xml', 'http://calibre.example/opds');
      expect(feed.isSearchable, isTrue);
      expect(feed.searchDescription, isNull);
      expect(
        feed.searchTemplate!.expand('left hand', feed.url).toString(),
        'http://calibre.example/opds/search/left%20hand'
        '?library_id=Calibre_Library',
      );
    });

    test('a page of books: formats, covers, pagination', () {
      final feed = read(
        'calibre-newest.xml',
        'http://calibre.example/opds/navcatalog/4f6e6577657374',
      );
      expect(feed.hasAcquisitions, isTrue);
      expect(feed.entries.every((e) => e.isAcquisition), isTrue);
      expect(feed.next.toString(), endsWith('&offset=25'));
      expect(feed.last.toString(), endsWith('&offset=50'));
      expect(feed.first, isNotNull);
      expect(feed.up, isNotNull);
      expect(feed.previous, isNull);
      expect(feed.hasNext, isTrue);

      final book = feed.entries[0];
      expect(book.title, 'The Left Hand of Darkness');
      expect(book.authors, ['Ursula K. Le Guin']);
      expect(formats(book), [OpdsFormat.epub, OpdsFormat.azw3, OpdsFormat.pdf]);
      expect(book.openable.map((a) => a.format), [
        OpdsFormat.epub,
        OpdsFormat.pdf,
      ]);
      expect(book.acquisitions.first.link.length, 412873);
      expect(
        book.acquisitions.first.url.toString(),
        'http://calibre.example/get/epub/17/Calibre_Library',
      );
      expect(book.cover!.url.path, '/get/cover/17/Calibre_Library');
      expect(book.thumbnail!.url.path, '/get/thumb/17/Calibre_Library');
      expect(book.issued, DateTime.utc(1969, 3));
      expect(book.summary, contains('SERIES: Hainish Cycle [4.0]'));
      expect(book.summary, contains('A lone human envoy'));
    });

    test('a comic is a CBZ, a MOBI is listed and not openable', () {
      final feed = read(
        'calibre-newest.xml',
        'http://calibre.example/opds/navcatalog/4f6e6577657374',
      );
      final comic = feed.entries[1];
      expect(comic.authors, ['Brian K. Vaughan & Fiona Staples']);
      expect(formats(comic), [OpdsFormat.cbz]);
      expect(comic.openable, hasLength(1));
      final mobi = feed.entries[2];
      expect(formats(mobi), [OpdsFormat.mobi]);
      expect(mobi.openable, isEmpty);
      expect(mobi.isProtected, isFalse);
    });
  });

  group('Calibre-Web', () {
    test('index entries have no rel at all and are still navigation', () {
      final feed = read('calibre-web-index.xml', 'https://cw.example/opds/');
      expect(feed.entries, hasLength(5));
      expect(feed.entries.every((e) => e.isNavigation), isTrue);
      expect(feed.entries.first.navigation!.rel, isNull);
      expect(feed.entries.first.navigation!.url.path, '/opds/books');
    });

    test('both search forms are read', () {
      final feed = read('calibre-web-index.xml', 'https://cw.example/opds/');
      expect(feed.searchDescription.toString(), 'https://cw.example/opds/osd');
      expect(
        feed.searchTemplate!.expand('a/b', feed.url).toString(),
        'https://cw.example/opds/search/a%2Fb',
      );
    });

    test('a page of books, with next and previous', () {
      final feed = read('calibre-web-books.xml', 'https://cw.example/opds/new');
      expect(feed.next.toString(), 'https://cw.example/opds/new?offset=90');
      expect(feed.previous.toString(), 'https://cw.example/opds/new?offset=30');
      expect(feed.first.toString(), 'https://cw.example/opds/new');
      expect(feed.entries.every((e) => e.isAcquisition), isTrue);
    });

    test('formats come from the type, the title tells KF8 from Mobipocket', () {
      final feed = read('calibre-web-books.xml', 'https://cw.example/opds/new');
      expect(formats(feed.entries[0]), [
        OpdsFormat.epub,
        OpdsFormat.epub,
        OpdsFormat.azw3,
      ]);
      expect(formats(feed.entries[1]), [OpdsFormat.cbz, OpdsFormat.cbr]);
      expect(feed.entries[1].openable, hasLength(2));
      expect(formats(feed.entries[2]), [OpdsFormat.pdf, OpdsFormat.fb2]);
      expect(feed.entries[2].openable.single.format, OpdsFormat.pdf);
    });

    test('metadata: publisher, language, category, several authors', () {
      final feed = read('calibre-web-books.xml', 'https://cw.example/opds/new');
      final book = feed.entries[0];
      expect(book.publisher, 'Ballantine Books');
      expect(book.language, 'eng');
      expect(book.categories, ['Science Fiction']);
      expect(book.summary, contains('A lone astronaut'));
      expect(book.cover!.url.toString(), 'https://cw.example/opds/cover/41');
      expect(
        book.thumbnail!.url.toString(),
        'https://cw.example/opds/cover/41',
      );
      expect(feed.entries[1].authors, ['Alan Moore', 'Dave Gibbons']);
      expect(feed.entries[2].summary, isNull);
    });
  });

  group('Kavita', () {
    test('the root: a Kavita feed with xmlns="" on its children', () {
      final feed = read(
        'kavita-root.xml',
        'https://kavita.example/api/opds/KEY',
      );
      expect(feed.title, 'Kavita');
      expect(feed.entries, hasLength(7));
      expect(feed.entries.every((e) => e.isNavigation), isTrue);
      expect(feed.entries[1].title, 'Recently Added');
      expect(feed.entries[1].navigation!.url.path, endsWith('/recently-added'));
      expect(feed.searchDescription!.path, endsWith('/search'));
      expect(feed.searchTemplate, isNull);
    });

    test('pages: prev is the previous page, the OpenSearch totals read', () {
      final feed = read(
        'kavita-recently-added.xml',
        'https://kavita.example/api/opds/KEY/recently-added?pageNumber=2',
      );
      expect(feed.previous.toString(), endsWith('?pageNumber=1'));
      expect(feed.next.toString(), endsWith('?pageNumber=3'));
      expect(feed.updated, DateTime.utc(2026, 12, 10, 21, 2, 11));
      expect(feed.totalResults, 130);
      expect(feed.itemsPerPage, 20);
      expect(feed.startIndex, 21);
    });

    test('chapters are acquisitions; the page stream is not one', () {
      final feed = read(
        'kavita-recently-added.xml',
        'https://kavita.example/api/opds/KEY/recently-added?pageNumber=2',
      );
      expect(feed.entries, hasLength(4));
      expect(feed.entries.every((e) => e.isAcquisition), isTrue);
      expect(feed.entries.map((e) => e.acquisitions.length), everyElement(1));
      expect(feed.entries.map((e) => formats(e).single), [
        OpdsFormat.cbz,
        OpdsFormat.cbr,
        OpdsFormat.epub,
        OpdsFormat.pdf,
      ]);
      expect(feed.entries.every((e) => e.openable.length == 1), isTrue);
      final saga = feed.entries.first;
      expect(saga.title, 'Saga - Volume 1');
      expect(saga.acquisitions.single.kind, OpdsAcquisitionKind.openAccess);
      expect(saga.acquisitions.single.url.path, endsWith('/Saga%20v01.cbz'));
      expect(saga.language, 'en');
      expect(saga.authors, ['Brian K. Vaughan']);
      expect(saga.cover!.url.path, '/api/image/chapter-cover');
      expect(saga.thumbnail, isNotNull);
    });
  });

  group('Komga', () {
    test('the catalog: kind=navigation links with subsection', () {
      final feed = read(
        'komga-catalog.xml',
        'https://komga.example.org/opds/v1.2/catalog',
      );
      expect(feed.entries, hasLength(9));
      expect(feed.entries.every((e) => e.isNavigation), isTrue);
      expect(
        feed.entries.first.summary,
        'Continue reading your in progress books',
      );
      expect(
        feed.searchDescription.toString(),
        'https://komga.example.org/opds/v1.2/search',
      );
      // The OPDS 2.0 alternate is not a search and not navigation.
      expect(feed.links.where((l) => l.rel == 'alternate'), hasLength(1));
    });

    test('a series lists its books: the extension settles a generic type', () {
      final feed = read(
        'komga-series.xml',
        'https://komga.example.org/opds/v1.2/series/0F4RVT1N2K9Z8',
      );
      expect(feed.entries, hasLength(5));
      expect(feed.entries.map((e) => formats(e).single), [
        OpdsFormat.cbz,
        OpdsFormat.cbr,
        OpdsFormat.epub,
        OpdsFormat.pdf,
        OpdsFormat.cb7,
      ]);
      expect(feed.entries.every((e) => e.openable.length == 1), isTrue);
      expect(feed.previous.toString(), contains('page=0'));
      expect(feed.next.toString(), contains('page=2'));
    });

    test('markup left in a description by the server is cleaned', () {
      final feed = read(
        'komga-series.xml',
        'https://komga.example.org/opds/v1.2/series/0F4RVT1N2K9Z8',
      );
      final summary = feed.entries.first.summary!;
      expect(summary, startsWith('cbz - 88.4 MiB'));
      expect(summary, contains('\n\nWhen two soldiers'));
      expect(summary, isNot(contains('<br')));
      expect(
        feed.entries.first.thumbnail!.url.path,
        endsWith('/thumbnail/small'),
      );
      expect(feed.entries.first.cover!.url.path, endsWith('/thumbnail'));
    });

    test('a list of series is navigation with a next page', () {
      final feed = read(
        'komga-all-series.xml',
        'https://komga.example.org/opds/v1.2/series',
      );
      expect(feed.entries.map((e) => e.title), ['Saga', 'Persepolis']);
      expect(feed.entries.every((e) => e.isNavigation), isTrue);
      expect(feed.hasNext, isTrue);
    });
  });

  group('Jellyfin plugin', () {
    test('the root: entries with no rel and no kind are navigation', () {
      final feed = read('jellyfin-root.xml', 'https://jelly.example.org/opds');
      expect(feed.entries, hasLength(4));
      expect(feed.entries.every((e) => e.isNavigation), isTrue);
      expect(feed.entries.first.navigation!.rel, isNull);
      expect(feed.updated!.isUtc, isTrue);
    });

    test('the letters are subsections', () {
      final feed = read(
        'jellyfin-alphabetical.xml',
        'https://jelly.example.org/opds/books',
      );
      expect(feed.entries.map((e) => e.title), ['All', 'A', 'B']);
      expect(feed.entries.every((e) => e.isNavigation), isTrue);
    });

    test('an acquisition feed labelled kind=navigation holds publications', () {
      final feed = read(
        'jellyfin-books.xml',
        'https://jelly.example.org/opds/books/letter/A',
      );
      final selfType = feed.links.firstWhere((l) => l.rel == 'self').type;
      expect(selfType, contains('kind=navigation'));
      expect(feed.entries, hasLength(4));
      expect(feed.entries.every((e) => e.isAcquisition), isTrue);
      expect(feed.hasAcquisitions, isTrue);
    });

    test('formats from the types the plugin writes', () {
      final feed = read(
        'jellyfin-books.xml',
        'https://jelly.example.org/opds/books/letter/A',
      );
      expect(feed.entries.map((e) => formats(e).single), [
        OpdsFormat.epub,
        OpdsFormat.cbz,
        OpdsFormat.pdf,
        OpdsFormat.other,
      ]);
      expect(feed.entries.last.openable, isEmpty);
    });

    test('covers, a plain-text summary, an entry without a cover', () {
      final feed = read(
        'jellyfin-books.xml',
        'https://jelly.example.org/opds/books/letter/A',
      );
      final first = feed.entries.first;
      expect(first.summary, 'A novel of a world of scholars.');
      expect(first.authors, ['Neal Stephenson']);
      expect(first.cover!.url.path, startsWith('/opds/cover/'));
      expect(first.thumbnail, isNotNull);
      expect(first.acquisitions.single.link.length, 1834221);
      expect(feed.entries[1].summary, isNull);
      expect(feed.entries[2].summary, isNull);
      expect(feed.entries.last.cover, isNull);
      expect(feed.entries.last.preview, isNull);
    });

    test('search: a description and a template, both on every page', () {
      final feed = read(
        'jellyfin-books.xml',
        'https://jelly.example.org/opds/books/letter/A',
      );
      expect(feed.searchDescription!.path, '/opds/osd');
      expect(
        feed.searchTemplate!.expand('hail mary', feed.url).toString(),
        'https://jelly.example.org/opds/search/hail%20mary',
      );
    });
  });

  group('Project Gutenberg', () {
    test('the root: subsections with inline thumbnails', () {
      final feed = read(
        'gutenberg-root.xml',
        'https://www.gutenberg.org/ebooks.opds/',
      );
      expect(feed.title, 'Project Gutenberg');
      expect(feed.entries.map((e) => e.title), ['Popular', 'Latest', 'Random']);
      expect(feed.entries.every((e) => e.isNavigation), isTrue);
      expect(feed.entries.first.thumbnail!.isData, isTrue);
      expect(feed.entries.first.navigation!.rel, 'subsection');
      expect(
        feed.searchDescription.toString(),
        'https://www.gutenberg.org/catalog/osd-books.xml',
      );
      expect(feed.itemsPerPage, 25);
      expect(feed.startIndex, 1);
    });

    test('a list of books is navigation, one feed per book', () {
      final feed = read(
        'gutenberg-popular.xml',
        'https://www.gutenberg.org/ebooks/search.opds/?sort_order=downloads',
      );
      expect(feed.entries, hasLength(5));
      expect(feed.entries.every((e) => e.isNavigation), isTrue);
      expect(feed.entries.first.title, 'Pride and Prejudice');
      expect(feed.entries.first.summary, 'Jane Austen');
      expect(
        feed.entries.first.navigation!.url.toString(),
        'https://www.gutenberg.org/ebooks/1342.opds',
      );
      expect(
        feed.next.toString(),
        'https://www.gutenberg.org/ebooks/search.opds/'
        '?sort_order=downloads&start_index=26',
      );
    });

    test('search results: the same shape', () {
      final feed = read(
        'gutenberg-search.xml',
        'https://www.gutenberg.org/ebooks/search.opds/?query=dracula',
      );
      expect(feed.entries.every((e) => e.isNavigation), isTrue);
      expect(feed.entries.where((e) => e.title == 'Dracula'), hasLength(4));
    });

    test('a book: acquisitions beat the related feeds', () {
      final feed = read(
        'gutenberg-book.xml',
        'https://www.gutenberg.org/ebooks/345.opds',
      );
      expect(feed.entries, hasLength(2));
      expect(feed.entries.every((e) => e.isAcquisition), isTrue);
      expect(feed.entries.every((e) => e.navigation == null), isTrue);
      final noImages = feed.entries[0];
      expect(formats(noImages), [OpdsFormat.epub, OpdsFormat.mobi]);
      expect(
        noImages.openable.single.url.toString(),
        'https://www.gutenberg.org/ebooks/345.epub.noimages',
      );
      final images = feed.entries[1];
      expect(formats(images), [
        OpdsFormat.epub,
        OpdsFormat.epub,
        OpdsFormat.mobi,
        OpdsFormat.mobi,
      ]);
      expect(images.openable, hasLength(2));
    });

    test('a book: metadata and a description cleaned from XHTML', () {
      final feed = read(
        'gutenberg-book.xml',
        'https://www.gutenberg.org/ebooks/345.opds',
      );
      final book = feed.entries.first;
      expect(book.authors, ['Stoker, Bram']);
      expect(book.language, 'en');
      expect(book.categories, contains('Horror tales'));
      expect(book.issued, DateTime.utc(1995, 10));
      expect(
        book.cover!.url.toString(),
        'https://www.gutenberg.org/cache/epub/345/pg345.cover.medium.jpg',
      );
      expect(book.preview!.url.path, endsWith('cover.small.jpg'));
      expect(book.summary, contains('Gothic horror novel'));
      expect(book.summary, contains('Title: Dracula'));
      expect(book.summary, isNot(contains('<')));
    });
  });

  group('Standard Ebooks', () {
    test('the root tells acquisition from navigation entry by entry', () {
      final feed = read(
        'standardebooks-root.xml',
        'https://standardebooks.org/feeds/opds',
      );
      expect(feed.entries, hasLength(5));
      // New releases and the crawlable feed are lists of publications, but
      // the root only holds doors to them.
      expect(feed.entries.every((e) => e.isNavigation), isTrue);
      expect(
        feed.entries.first.navigation!.rel,
        'http://opds-spec.org/sort/new',
      );
      expect(
        feed.entries.last.navigation!.rel,
        'http://opds-spec.org/crawlable',
      );
      expect(
        feed.searchDescription.toString(),
        'https://standardebooks.org/opensearch',
      );
    });

    test('a release: the kepub is an EPUB by its name, XHTML is other', () {
      final feed = read(
        'standardebooks-new-releases.xml',
        'https://standardebooks.org/feeds/opds/new-releases',
      );
      expect(feed.entries, hasLength(2));
      expect(feed.entries.every((e) => e.isAcquisition), isTrue);
      final book = feed.entries.first;
      expect(formats(book), [
        OpdsFormat.epub,
        OpdsFormat.epub,
        OpdsFormat.epub,
        OpdsFormat.azw3,
        OpdsFormat.other,
      ]);
      expect(
        book.acquisitions.every(
          (a) => a.kind == OpdsAcquisitionKind.openAccess,
        ),
        isTrue,
      );
      expect(book.openable, hasLength(3));
      expect(book.acquisitions.first.link.length, 301402);
    });

    test('a release: metadata, the alternate link is ignored', () {
      final feed = read(
        'standardebooks-new-releases.xml',
        'https://standardebooks.org/feeds/opds/new-releases',
      );
      final book = feed.entries.first;
      expect(book.title, 'The Picture of Dorian Gray');
      expect(book.authors, ['Oscar Wilde']);
      expect(book.language, 'en-GB');
      expect(book.publisher, 'Standard Ebooks');
      expect(book.issued, DateTime.utc(2026, 12, 8, 16, 12, 30));
      expect(book.summary, startsWith('A young man sells his soul'));
      expect(book.categories, containsAll(['Gothic fiction', 'Horror']));
      expect(book.cover!.url.path, endsWith('/downloads/cover.jpg'));
      expect(book.thumbnail!.url.path, endsWith('/cover-thumbnail.jpg'));
      expect(book.navigation, isNull);
      expect(feed.up.toString(), 'https://standardebooks.org/feeds/opds');
    });
  });

  group('OPDS specification examples', () {
    final feed = read(
      'opds-spec-facets-and-drm.xml',
      'https://cat.example/sci-fi/english',
    );

    test('facets are grouped, with the active one and the counts', () {
      expect(feed.facetGroups.map((g) => g.name), [
        'Categories',
        'Language',
        '',
      ]);
      final categories = feed.facetGroups[0];
      expect(categories.facets.map((f) => f.title), [
        'Science-Fiction',
        'Romance',
        'Thrillers',
      ]);
      expect(categories.active!.title, 'Science-Fiction');
      expect(categories.facets.map((f) => f.count), [null, 600, 1200]);
      expect(
        categories.facets[1].url.toString(),
        'https://cat.example/romance',
      );
      expect(feed.facetGroups[1].active!.title, 'English');
      expect(feed.facetGroups[1].facets.last.count, 40);
      expect(feed.facetGroups[2].active, isNull);
    });

    test('totals and pages', () {
      expect(feed.totalResults, 5);
      expect(feed.itemsPerPage, 5);
      expect(
        feed.previous.toString(),
        'https://cat.example/sci-fi/english?page=1',
      );
      expect(feed.next.toString(), 'https://cat.example/sci-fi/english?page=3');
    });

    test('an open access entry offers three formats, two openable', () {
      final entry = feed.entries[0];
      expect(entry.acquisitions.map((a) => a.kind).toSet(), {
        OpdsAcquisitionKind.openAccess,
      });
      expect(formats(entry), [
        OpdsFormat.epub,
        OpdsFormat.pdf,
        OpdsFormat.mobi,
      ]);
      expect(entry.openable, hasLength(2));
      expect(entry.isProtected, isFalse);
      expect(entry.language, 'en');
      expect(entry.issued, DateTime.utc(2019, 4, 2));
      expect(entry.thumbnail!.type, 'image/png');
    });

    test('Adobe ADEPT, by the link type or by the indirect acquisition', () {
      final entry = feed.entries[1];
      expect(entry.isProtected, isTrue);
      expect(entry.acquisitions.map((a) => a.isProtected), [true, true]);
      expect(entry.acquisitions[1].isIndirect, isTrue);
      expect(entry.acquisitions[1].format, OpdsFormat.epub);
      expect(entry.openable, isEmpty);
    });

    test('Readium LCP is protected, and the EPUB behind it is named', () {
      final entry = feed.entries[2];
      expect(entry.isProtected, isTrue);
      expect(entry.acquisitions.single.format, OpdsFormat.epub);
      expect(entry.openable, isEmpty);
    });

    test('protection found in a nested indirect acquisition', () {
      final entry = feed.entries[3];
      expect(entry.isProtected, isTrue);
      expect(entry.acquisitions.single.kind, OpdsAcquisitionKind.buy);
      expect(entry.acquisitions.single.format, OpdsFormat.pdf);
      expect(entry.acquisitions.single.indirectTypes, [
        'application/vnd.adobe.adept+xml',
        'application/pdf',
      ]);
    });

    test('a bundle is not a book Niman can take as it is', () {
      final entry = feed.entries[4];
      expect(entry.isProtected, isFalse);
      expect(entry.acquisitions.single.format, OpdsFormat.epub);
      expect(entry.acquisitions.single.isIndirect, isTrue);
      expect(entry.openable, isEmpty);
    });

    test('a sample can be taken, a purchase cannot', () {
      final entry = feed.entries[5];
      expect(entry.acquisitions.map((a) => a.kind), [
        OpdsAcquisitionKind.sample,
        OpdsAcquisitionKind.buy,
      ]);
      expect(entry.openable.single.kind, OpdsAcquisitionKind.sample);
    });

    test('an entry with nothing to open, and an HTML summary', () {
      final entry = feed.entries[6];
      expect(entry.kind, OpdsEntryKind.other);
      expect(entry.navigation, isNull);
      expect(entry.acquisitions, isEmpty);
      expect(entry.summary, 'A note with markup and\na break & an entity.');
    });
  });

  group('documents that are not feeds', () {
    test('an entry document comes back as a feed of one entry', () {
      const xml =
          '<entry xmlns="http://www.w3.org/2005/Atom">'
          '<id>urn:x</id><title>One</title>'
          '<link rel="http://opds-spec.org/acquisition" '
          'type="application/epub+zip" href="/one.epub"/></entry>';
      final feed = OpdsFeedParser.parse(
        xml.codeUnits,
        Uri.parse('https://cat.example/entry/1'),
      );
      expect(
        feed.entries.single.openable.single.url.toString(),
        'https://cat.example/one.epub',
      );
    });

    test('a byte order mark and unescaped non-ASCII text are fine', () {
      const xml =
          '\uFEFF<feed xmlns="http://www.w3.org/2005/Atom">'
          '<title>Bibliothèque</title></feed>';
      final feed = OpdsFeedParser.parse(
        utf8.encode(xml),
        Uri.parse('https://cat.example/'),
      );
      expect(feed.title, 'Bibliothèque');
    });

    test('HTML, text and other XML are refused with a parse failure', () {
      for (final body in [
        '<html><body>Login</body></html>',
        'not xml at all',
        '<rss version="2.0"/>',
        '',
      ]) {
        expect(
          () => OpdsFeedParser.parse(body.codeUnits, Uri.parse('https://x/')),
          throwsA(isA<OpdsParseFailure>()),
          reason: body,
        );
      }
    });

    test('a link with no href is dropped, a relative one resolves', () {
      const xml =
          '<feed xmlns="http://www.w3.org/2005/Atom"><title>t</title>'
          '<link rel="next"/><link rel="start" href="../root"/></feed>';
      final feed = OpdsFeedParser.parse(
        xml.codeUnits,
        Uri.parse('https://cat.example/a/b/c'),
      );
      expect(feed.next, isNull);
      expect(feed.start.toString(), 'https://cat.example/a/root');
      expect(feed.links, hasLength(1));
    });

    test('parsing on a background isolate gives the same feed', () async {
      final bytes = File('test/fixtures/opds/komga-series.xml')
          .readAsBytesSync();
      final url = Uri.parse('https://komga.example.org/opds/v1.2/series/x');
      final here = OpdsFeedParser.parse(bytes, url);
      final there = await OpdsFeedParser.parseInBackground(bytes, url);
      expect(
        there.entries.map((e) => e.title),
        here.entries.map((e) => e.title),
      );
      expect(there.entries.first.openable.single.format, OpdsFormat.cbz);
      expect(there.next, here.next);
    });
  });
}
