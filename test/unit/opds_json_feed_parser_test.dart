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
import 'package:niman/src/opds/opds_page_stream.dart';
import 'package:path/path.dart' as p;

OpdsFeed read(String name, String url, {String? type}) => OpdsFeedParser.parse(
  File(p.join('test', 'fixtures', 'opds', name)).readAsBytesSync(),
  Uri.parse(url),
  contentType: type,
);

OpdsFeed parse(Object json, {String? type}) => OpdsFeedParser.parse(
  utf8.encode(jsonEncode(json)),
  Uri.parse('https://cat.example/opds/v2/root'),
  contentType: type,
);

OpdsEntry onlyEntry(Object? publication) => parse({
  'metadata': {'title': 'Feed'},
  'publications': [publication],
}).entries.single;

List<String> titles(OpdsFeed feed) => [for (final e in feed.entries) e.title];

void main() {
  group('Readium test feed', () {
    final feed = read(
      'readium-home.json',
      'https://test.opds.io/2.0/home.json',
    );

    test('the document is told by its first character, not its type', () {
      expect(feed.title, 'OPDS 2.0 Test Catalog');
      expect(feed.id, 'https://test.opds.io/2.0/home.json');
      expect(feed.entries, isNotEmpty);
    });

    test('navigation, groups and publications come in the document order', () {
      expect(titles(feed).take(3), [
        'Explore (Navigation Feed)',
        'French Books (Publications Feed)',
        'Third Link',
      ]);
      final classics = titles(feed).indexOf('French Classics');
      expect(classics, greaterThan(7));
      expect(feed.entries[classics].isNavigation, isTrue);
      expect(
        feed.entries[classics].navigation!.url.toString(),
        'https://test.opds.io/2.0/publications.json',
      );
      expect(feed.entries[classics + 1].title, 'Voyage au centre de la Terre');
      expect(titles(feed).last, 'Jane Eyre');
    });

    test('a group with no self link adds its entries and no header', () {
      expect(titles(feed), isNot(contains('More Navigation')));
      expect(titles(feed), containsAll(['French Books', 'English Books']));
    });

    test('links to one address are all rows, each with an id of its own', () {
      final ids = [for (final e in feed.entries) e.id];
      expect(ids.toSet(), hasLength(ids.length));
      final third = feed.entries.firstWhere((e) => e.title == 'Third Link');
      final fourth = feed.entries.firstWhere((e) => e.title == 'Fourth Link');
      expect(third.navigation!.url, fourth.navigation!.url);
    });

    test('a publication is filled as the Atom parser fills it', () {
      final book = feed.entries.firstWhere((e) => e.title == 'Moby-Dick');
      expect(book.isAcquisition, isTrue);
      expect(book.id, 'http://www.feedbooks.com/book/54/moby-dick');
      expect(book.authors, ['Herman Melville']);
      expect(book.language, 'en');
      expect(book.publisher, 'Feedbooks');
      expect(book.issued, DateTime.utc(1851));
      expect(book.updated, DateTime.utc(2018, 4, 23, 23, 18));
      expect(book.summary, startsWith('Moby-Dick is an 1851 novel'));
      final file = book.acquisitions.single;
      expect(file.kind, OpdsAcquisitionKind.openAccess);
      expect(file.format, OpdsFormat.epub);
      expect(file.url.toString(), 'https://test.opds.io/assets/moby/file.epub');
      expect(file.isOpenable, isTrue);
      expect(book.openable, hasLength(1));
    });

    test('the cover is the larger picture and the thumbnail the smaller', () {
      final book = feed.entries.firstWhere((e) => e.title == 'Moby-Dick');
      expect(book.cover!.url.path, '/assets/moby/normal.jpg');
      expect(book.thumbnail!.url.path, '/assets/moby/small.jpg');
      expect(book.preview, book.thumbnail);
    });

    test('categories are the subjects', () {
      final book = feed.entries.firstWhere(
        (e) => e.title == 'Voyage au centre de la Terre',
      );
      expect(book.categories, isNotEmpty);
      expect(book.categories.every((c) => c.isNotEmpty), isTrue);
    });
  });

  group('Open Library', () {
    const root = 'https://openlibrary.org/opds/';
    final feed = read('openlibrary-root.json', root);

    test('the search is a templated link with the terms in query', () {
      expect(feed.isSearchable, isTrue);
      expect(feed.searchDescription, isNull);
      expect(
        feed.searchTemplate!.expand('war and peace', feed.url).toString(),
        'https://openlibrary.org/opds/search?query=war%20and%20peace',
      );
    });

    test('facets keep their groups, counts and the active one', () {
      expect(feed.facetGroups.map((g) => g.name), ['Access', 'Language']);
      final access = feed.facetGroups.first;
      expect(access.active!.title, 'Everything');
      expect(
        access.facets.map((f) => f.title),
        [
          'Everything',
          'Open Access',
          'Borrow',
          'Borrow',
        ].take(access.facets.length),
      );
      final language = feed.facetGroups.last;
      expect(language.active!.title, 'All');
      expect(language.facets[1].count, 1);
      expect(language.facets[2].count, 352);
    });

    test('a group with a self link is a row named as the group', () {
      final trending = feed.entries.firstWhere(
        (e) => e.title == 'Trending Books',
      );
      expect(trending.isNavigation, isTrue);
      final at = feed.entries.indexOf(trending);
      expect(feed.entries[at + 1].kind, isNot(OpdsEntryKind.navigation));
    });

    test(
      'a work whose files are behind other documents is listed, not offered',
      () {
        final work = feed.entries.firstWhere(
          (e) => e.title == 'The courage to be yourself',
        );
        expect(work.kind, OpdsEntryKind.other);
        expect(work.acquisitions, isEmpty);
        expect(work.navigation, isNull);
        expect(work.authors, ['Sue Patton Thoele']);
        expect(work.language, 'en');
        expect(work.categories, hasLength(3));
        expect(work.summary, startsWith('Sue Patton Thoele continues'));
        expect(work.summary, isNot(contains('<p>')));
        expect(work.id, contains('work=OL1844074W'));
      },
    );

    test('two pictures of one size make a cover and no thumbnail', () {
      final work = feed.entries.firstWhere(
        (e) => e.title == 'The courage to be yourself',
      );
      expect(work.cover, isNotNull);
      expect(work.thumbnail, isNull);
    });

    test('a page of results has its totals and its page links', () {
      final page = read(
        'openlibrary-search.json',
        'https://openlibrary.org/opds/search?query=dracula',
      );
      expect(page.title, 'Search Results');
      expect(page.totalResults, 11);
      expect(page.itemsPerPage, 3);
      expect(page.startIndex, 1);
      expect(page.next, isNotNull);
      expect(page.first, isNotNull);
      expect(page.last, isNotNull);
      expect(page.hasNext, isTrue);
      expect(page.entries, hasLength(2));
    });

    test(
      'an edition says its file, and its type behind it is not a detour',
      () {
        final page = read(
          'openlibrary-edition.json',
          'https://openlibrary.org/opds/books/OL37044817M',
          type: 'application/opds-publication+json',
        );
        final file = page.entries.single.acquisitions.single;
        expect(file.format, OpdsFormat.epub);
        expect(file.indirectTypes, isEmpty);
        expect(file.isOpenable, isTrue);
        expect(file.url.host, 'standardebooks.org');
      },
    );
  });

  group('a single publication', () {
    test('reads as a feed of one entry, told by its media type', () {
      final feed = read(
        'openlibrary-edition.json',
        'https://openlibrary.org/opds/books/OL37044817M',
        type: 'application/opds-publication+json; charset=utf-8',
      );
      expect(feed.entries, hasLength(1));
      expect(feed.title, 'Dracula');
      expect(feed.entries.single.title, 'Dracula');
      expect(feed.entries.single.authors, ['Bram Stoker']);
    });

    test('and by its content when the server says application/json', () {
      final feed = read(
        'openlibrary-edition.json',
        'https://openlibrary.org/opds/books/OL37044817M',
        type: 'application/json',
      );
      expect(feed.entries.single.isAcquisition, isTrue);
    });

    test('a publication with no file and no pictures is still one', () {
      final feed = read(
        'openlibrary-work.json',
        'https://openlibrary.org/opds/search?work=OL1844074W',
        type: 'application/opds-publication+json',
      );
      expect(feed.entries.single.kind, OpdsEntryKind.other);
    });
  });

  group('Komga', () {
    const root = 'https://komga.example.org/opds/v2/catalog';
    final feed = read('komga2-catalog.json', root);

    test('the groups are flattened, a self link naming each', () {
      expect(titles(feed), [
        'Recommended',
        'Browse',
        'Collections',
        'Libraries',
        'Comics',
        'Novels',
        'Keep Reading',
        'Moon Tales 1',
        'The Lantern',
        'On Deck',
        'Moon Tales 2',
        'Latest Books',
        'Latest Series',
        'Moon Tales',
        'Lantern',
      ]);
    });

    test('a book in two groups is listed once, where it first comes', () {
      final ids = [
        for (final e in feed.entries)
          if (e.isAcquisition) e.id,
      ];
      expect(ids, hasLength(3));
      expect(ids.toSet(), hasLength(3));
      // "Latest Books" lists the three again: its row stays, with no books.
      final latest = titles(feed).indexOf('Latest Books');
      expect(feed.entries[latest].isNavigation, isTrue);
      expect(feed.entries[latest + 1].title, 'Latest Series');
    });

    test('ids are the identifier, else the self link', () {
      final lantern = feed.entries.firstWhere((e) => e.title == 'The Lantern');
      expect(lantern.id, 'urn:isbn:9780000000002');
      final comic = feed.entries.firstWhere((e) => e.title == 'Moon Tales 1');
      expect(comic.id, 'https://komga.example.org/opds/v2/books/0K1A/manifest');
    });

    test('a comic offers its file and says its pages are a manifest', () {
      final comic = feed.entries.firstWhere((e) => e.title == 'Moon Tales 1');
      expect(comic.acquisitions, hasLength(1));
      expect(comic.acquisitions.single.format, OpdsFormat.cbz);
      expect(comic.acquisitions.single.kind, OpdsAcquisitionKind.generic);
      expect(comic.acquisitions.single.isOpenable, isTrue);
      final stream = comic.pageStream! as OpdsPageManifest;
      expect(
        stream.url.toString(),
        'https://komga.example.org/opds/v2/books/0K1A/manifest',
      );
      expect(comic.cover!.url.path, endsWith('/books/0K1A/thumbnail'));
    });

    test('a book is no comic: it has no manifest of pictures', () {
      final novel = feed.entries.firstWhere((e) => e.title == 'The Lantern');
      expect(novel.pageStream, isNull);
      expect(novel.acquisitions.single.format, OpdsFormat.epub);
    });

    test('the search is the templated link', () {
      expect(
        feed.searchTemplate!.expand('moon', feed.url).toString(),
        'https://komga.example.org/opds/v2/search?query=moon',
      );
    });

    test('a series page has its paging, and the tag that is on', () {
      final page = read(
        'komga2-series.json',
        'https://komga.example.org/opds/v2/series/0A1B2C',
      );
      expect(page.totalResults, 3);
      expect(page.itemsPerPage, 2);
      expect(page.startIndex, 1);
      expect(page.next.toString(), endsWith('?page=1'));
      expect(page.facetGroups.single.name, 'Tag');
      expect(page.facetGroups.single.active!.title, 'moon');
      expect(page.entries, hasLength(2));
    });
  });

  group('what servers get wrong', () {
    test('a title as a language map, an author as a string or an object', () {
      final entry = onlyEntry({
        'metadata': {
          'title': {'fr': 'Le titre', 'en': 'The title'},
          'author': 'Anne',
          'language': 'it',
          'publisher': {'name': 'Casa'},
          'subject': 'Poems',
        },
        'links': [
          {
            'rel': ['http://opds-spec.org/acquisition/open-access'],
            'href': 'https://cat.example/a.epub',
            'type': 'application/epub+zip',
          },
        ],
      });
      expect(entry.title, 'The title');
      expect(entry.authors, ['Anne']);
      expect(entry.language, 'it');
      expect(entry.publisher, 'Casa');
      expect(entry.categories, ['Poems']);
      expect(entry.acquisitions.single.kind, OpdsAcquisitionKind.openAccess);
    });

    test('authors as a mixed list, empty names left out', () {
      final entry = onlyEntry({
        'metadata': {
          'title': 'T',
          'author': [
            'A',
            {'name': 'B', 'sortAs': 'B'},
            {'name': ''},
            7,
            {
              'name': {'en': 'C'},
            },
          ],
        },
      });
      expect(entry.authors, ['A', 'B', 'C']);
    });

    test('a rel that lists several finds the acquisition among them', () {
      final entry = onlyEntry({
        'metadata': {'title': 'T'},
        'links': [
          {
            'rel': ['alternate', 'http://opds-spec.org/acquisition'],
            'href': 'https://cat.example/b.pdf',
            'type': 'application/pdf',
          },
        ],
      });
      final file = entry.acquisitions.single;
      expect(file.kind, OpdsAcquisitionKind.generic);
      expect(file.link.rel, 'http://opds-spec.org/acquisition');
      expect(file.format, OpdsFormat.pdf);
    });

    test('missing fields give a bare entry, never an error', () {
      final feed = parse({
        'publications': [
          <String, Object?>{},
          'not an object',
          {'metadata': 'no', 'links': 'no', 'images': 'no'},
        ],
        'navigation': [
          {'title': 'no href'},
          {'href': ''},
          'x',
        ],
        'groups': ['x', <String, Object?>{}],
        'facets': ['x', <String, Object?>{}],
      });
      expect(feed.title, '');
      expect(feed.entries.where((e) => e.isNavigation), isEmpty);
      expect(feed.facetGroups, isEmpty);
    });

    test('a link with no title takes the address host for a name', () {
      final feed = parse({
        'metadata': {'title': 'F'},
        'navigation': [
          {'href': '/more', 'type': 'application/opds+json'},
        ],
      });
      expect(feed.entries.single.title, 'cat.example');
      expect(feed.entries.single.navigation!.url.path, '/more');
    });

    test('a navigation link to a picture or a web page is no row', () {
      final feed = parse({
        'metadata': {'title': 'F'},
        'navigation': [
          {'href': '/a.png', 'type': 'image/png', 'title': 'a'},
          {'href': '/b.html', 'type': 'text/html', 'title': 'b'},
          {'href': '/c', 'type': 'application/opds+json', 'title': 'c'},
        ],
      });
      expect(titles(feed), ['c']);
    });

    test('dates that are not dates are nothing', () {
      final entry = onlyEntry({
        'metadata': {'title': 'T', 'published': 'long ago', 'modified': 5},
      });
      expect(entry.issued, isNull);
      expect(entry.updated, isNull);
    });

    test('a description is plain text, HTML or not', () {
      expect(
        onlyEntry({
          'metadata': {
            'title': 'T',
            'description': '<p>One</p><p>Two &amp; three</p>',
          },
        }).summary,
        'One\n\nTwo & three',
      );
      expect(
        onlyEntry({
          'metadata': {'title': 'T', 'description': 'Fish & chips\nand more'},
        }).summary,
        'Fish & chips\nand more',
      );
    });

    test('an acquisition behind a protection is protected, as in 1.2', () {
      final entry = onlyEntry({
        'metadata': {'title': 'T'},
        'links': [
          {
            'rel': 'http://opds-spec.org/acquisition/borrow',
            'href': 'https://cat.example/lcp',
            'type': 'application/vnd.readium.lcp.license.v1.0+json',
            'properties': {
              'indirectAcquisition': [
                {
                  'type': 'application/epub+zip',
                  'child': [
                    {'type': 'application/vnd.adobe.adept+xml'},
                  ],
                },
              ],
            },
          },
        ],
      });
      final file = entry.acquisitions.single;
      expect(file.isProtected, isTrue);
      expect(file.isOpenable, isFalse);
      expect(file.kind, OpdsAcquisitionKind.borrow);
      expect(file.indirectTypes, [
        'application/epub+zip',
        'application/vnd.adobe.adept+xml',
      ]);
      expect(entry.isProtected, isTrue);
    });

    test(
      'a file behind a bundle is indirect, and its format is the one behind',
      () {
        final entry = onlyEntry({
          'metadata': {'title': 'T'},
          'links': [
            {
              'rel': 'http://opds-spec.org/acquisition',
              'href': 'https://cat.example/zip',
              'type': 'application/zip',
              'properties': {
                'indirectAcquisition': [
                  {'type': 'application/epub+zip'},
                ],
              },
            },
          ],
        });
        final file = entry.acquisitions.single;
        expect(file.format, OpdsFormat.epub);
        expect(file.isIndirect, isTrue);
        expect(file.isOpenable, isFalse);
      },
    );

    test('a templated acquisition has no address to fetch', () {
      final entry = onlyEntry({
        'metadata': {'title': 'T'},
        'links': [
          {
            'rel': 'http://opds-spec.org/acquisition',
            'href': 'https://cat.example/get{?format}',
            'templated': true,
          },
        ],
      });
      expect(entry.acquisitions, isEmpty);
    });
  });

  group('ids', () {
    test(
      'the identifier, else the self link, else the file, else the title',
      () {
        String id(Map<String, Object?> publication) =>
            onlyEntry(publication).id;
        expect(
          id({
            'metadata': {'title': 'T', 'identifier': 'urn:uuid:1'},
            'links': [
              {'rel': 'self', 'href': '/p/1'},
            ],
          }),
          'urn:uuid:1',
        );
        expect(
          id({
            'metadata': {'title': 'T'},
            'links': [
              {'rel': 'self', 'href': '/p/1'},
            ],
          }),
          'https://cat.example/p/1',
        );
        expect(
          id({
            'metadata': {'title': 'T'},
            'links': [
              {
                'rel': 'http://opds-spec.org/acquisition',
                'href': '/f.epub',
                'type': 'application/epub+zip',
              },
            ],
          }),
          'https://cat.example/f.epub',
        );
        expect(
          id({
            'metadata': {'title': 'Only a title'},
          }),
          'Only a title',
        );
      },
    );

    test('a publication listed twice is listed once, wherever it is', () {
      final book = {
        'metadata': {'title': 'Twice', 'identifier': 'urn:x:1'},
      };
      final feed = parse({
        'metadata': {'title': 'F'},
        'publications': [book],
        'groups': [
          {
            'metadata': {'title': 'G'},
            'links': [
              {'rel': 'self', 'href': '/g'},
            ],
            'publications': [
              book,
              {
                'metadata': {'title': 'Other', 'identifier': 'urn:x:2'},
              },
            ],
          },
        ],
      });
      expect(titles(feed), ['Twice', 'G', 'Other']);
    });
  });

  group('the rest of a feed', () {
    test('page links, start and up, and a title and subtitle', () {
      final feed = parse({
        'metadata': {
          'title': 'F',
          'subTitle': 'sub',
          'modified': '2026-01-02T03:04:05Z',
          'numberOfItems': 100,
          'itemsPerPage': 20,
          'currentPage': 3,
        },
        'links': [
          {'rel': 'self', 'href': '/self'},
          {'rel': 'next', 'href': '/next'},
          {'rel': 'previous', 'href': '/previous'},
          {
            'rel': ['first'],
            'href': '/first',
          },
          {'rel': 'last', 'href': '/last'},
          {'rel': 'start', 'href': '/start'},
          {'rel': 'up', 'href': '/up'},
        ],
      });
      expect(feed.id, 'https://cat.example/self');
      expect(feed.subtitle, 'sub');
      expect(feed.updated, DateTime.utc(2026, 1, 2, 3, 4, 5));
      expect(feed.next!.path, '/next');
      expect(feed.previous!.path, '/previous');
      expect(feed.first!.path, '/first');
      expect(feed.last!.path, '/last');
      expect(feed.start!.path, '/start');
      expect(feed.up!.path, '/up');
      expect(feed.totalResults, 100);
      expect(feed.itemsPerPage, 20);
      expect(feed.startIndex, 41);
    });

    test('an OpenSearch description is a search too', () {
      final feed = parse({
        'metadata': {'title': 'F'},
        'links': [
          {
            'rel': 'search',
            'href': '/osd.xml',
            'type': 'application/opensearchdescription+xml',
          },
        ],
      });
      expect(feed.searchTemplate, isNull);
      expect(feed.searchDescription!.path, '/osd.xml');
      expect(feed.isSearchable, isTrue);
    });

    test('a search link whose template has no place for the terms is none', () {
      final feed = parse({
        'metadata': {'title': 'F'},
        'links': [
          {'rel': 'search', 'href': '/s{?limit}', 'templated': true},
        ],
      });
      expect(feed.isSearchable, isFalse);
    });

    test('an empty feed is a feed', () {
      final feed = parse({
        'metadata': {'title': 'Nothing'},
        'links': <Object?>[],
        'publications': <Object?>[],
      });
      expect(feed.title, 'Nothing');
      expect(feed.entries, isEmpty);
    });

    test('a BOM and leading space before the brace are fine', () {
      final feed = OpdsFeedParser.parse(
        utf8.encode('\uFEFF  \n{"metadata":{"title":"B"}}'),
        Uri.parse('https://cat.example/'),
      );
      expect(feed.title, 'B');
    });
  });

  group('what is not a feed', () {
    void refuses(List<int> bytes) => expect(
      () => OpdsFeedParser.parse(bytes, Uri.parse('https://cat.example/')),
      throwsA(isA<OpdsParseFailure>()),
    );

    test('broken JSON', () => refuses(utf8.encode('{"metadata": ')));

    test('a JSON list', () => refuses(utf8.encode('[1, 2]')));

    test('an object with nothing of a feed in it', () {
      refuses(utf8.encode('{"error": "nope"}'));
    });

    test('an authentication document', () {
      refuses(
        File(p.join('test', 'fixtures', 'opds', 'komga2-authentication.json'))
            .readAsBytesSync(),
      );
    });

    test('text', () => refuses(utf8.encode('hello')));
  });

  group('the Atom feeds are read as before', () {
    test('a feed whose type says JSON is still read by what it is', () {
      final feed = OpdsFeedParser.parse(
        File(p.join('test', 'fixtures', 'opds', 'komga-series.xml'))
            .readAsBytesSync(),
        Uri.parse('https://komga.example/opds/v1.2/series/1'),
        contentType: 'application/json',
      );
      expect(feed.entries, isNotEmpty);
    });
  });
}
