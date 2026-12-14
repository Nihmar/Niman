// #1521: browsing a catalog — the trail of feeds, Back, the search that
// replaces the search, the next page, and answers that cross.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/opds/opds_facet.dart';
import 'package:niman/src/opds/opds_facet_group.dart';
import 'package:niman/src/opds/opds_failure.dart';
import 'package:niman/src/ui/shelf/catalog_browse_controller.dart';

import '../fakes/fake_catalog_feeds.dart';

Uri _u(String path) => Uri.parse('https://books.test$path');

void main() {
  late FakeCatalogFeeds feeds;
  late CatalogBrowseController controller;

  setUp(() {
    feeds = FakeCatalogFeeds(
      catalogFeed(
        '/opds',
        searchable: true,
        entries: [catalogFolder('/opds/authors', 'Authors')],
      ),
    );
    feeds.answers[_u('/opds/authors')] = catalogFeed(
      '/opds/authors',
      entries: [catalogFolder('/opds/svevo', 'Italo Svevo')],
    );
    feeds.answers[_u('/opds/svevo')] = catalogFeed(
      '/opds/svevo',
      entries: [catalogBook('b1', 'Senilita')],
      next: '/opds/svevo?page=2',
    );
    feeds.answers[_u('/opds/svevo?page=2')] = catalogFeed(
      '/opds/svevo?page=2',
      entries: [catalogBook('b2', 'Una vita')],
    );
    controller = CatalogBrowseController(feeds: feeds, rootTitle: 'Home');
  });

  tearDown(() => controller.dispose());

  test(
    'reads the root, and walks down and back up one step at a time',
    () async {
      await controller.load();
      expect(controller.atRoot, isTrue);
      expect(controller.current.entries.single.title, 'Authors');

      await controller.open(controller.current.entries.single);
      await controller.open(controller.current.entries.single);
      expect(
        [for (final l in controller.levels) l.title],
        ['Home', 'Authors', 'Italo Svevo'],
      );
      expect(controller.current.entries.single.title, 'Senilita');

      expect(controller.back(), isTrue);
      expect(controller.current.title, 'Authors');
      controller.backTo(0);
      expect(controller.atRoot, isTrue);
      expect(controller.back(), isFalse, reason: 'the root has no way up');
    },
  );

  test('the next page is read once, and added to the list', () async {
    await controller.load();
    await controller.open(controller.current.entries.single);
    await controller.open(controller.current.entries.single);
    expect(controller.current.hasMore, isTrue);

    await Future.wait([controller.loadMore(), controller.loadMore()]);
    expect(
      [for (final e in controller.current.entries) e.title],
      ['Senilita', 'Una vita'],
    );
    expect(controller.current.hasMore, isFalse);
    expect(
      feeds.asked.where((u) => u == _u('/opds/svevo?page=2')),
      hasLength(1),
    );
  });

  test('a page that fails says so, and a retry reads it again', () async {
    await controller.load();
    await controller.open(controller.current.entries.single);
    await controller.open(controller.current.entries.single);
    feeds.answers[_u('/opds/svevo?page=2')] = const OpdsNetworkFailure('down');
    await controller.loadMore();
    expect(controller.current.moreFailure, isA<OpdsNetworkFailure>());
    expect(controller.current.entries, hasLength(1));

    feeds.answers[_u('/opds/svevo?page=2')] = catalogFeed(
      '/opds/svevo?page=2',
      entries: [catalogBook('b2', 'Una vita')],
    );
    await controller.loadMore();
    expect(controller.current.moreFailure, isNull);
    expect(controller.current.entries, hasLength(2));
  });

  test(
    'a feed that fails keeps its failure for the screen to explain',
    () async {
      feeds.answers[_u('/opds/authors')] = const OpdsAuthFailure(
        'no',
        status: 401,
      );
      await controller.load();
      await controller.open(controller.current.entries.single);
      expect(controller.current.failure, isA<OpdsAuthFailure>());
      expect(controller.current.loading, isFalse);
    },
  );

  test('a search replaces the search it is made from', () async {
    feeds.searches['svevo'] = catalogFeed(
      '/s1',
      entries: [catalogBook('b1', 'Senilita')],
      searchable: true,
    );
    feeds.searches['zeno'] = catalogFeed(
      '/s2',
      entries: [catalogBook('b3', 'La coscienza di Zeno')],
    );
    await controller.load();
    expect(controller.canSearch, isTrue);

    await controller.search('svevo');
    expect(controller.levels, hasLength(2));
    await controller.search(' zeno ');
    expect(controller.levels, hasLength(2), reason: 'one search on the trail');
    expect(controller.current.title, '\u201czeno\u201d');
    expect(controller.current.entries.single.title, 'La coscienza di Zeno');
    expect(feeds.searched, ['svevo', 'zeno']);

    await controller.search('   ');
    expect(
      controller.levels,
      hasLength(2),
      reason: 'nothing typed, nothing sought',
    );
  });

  test('a facet narrows the feed on screen in the same step', () async {
    final facet = OpdsFacet(title: 'Italian', url: _u('/opds/it'));
    feeds.answers[_u('/opds/it')] = catalogFeed(
      '/opds/it',
      entries: [catalogBook('b9', 'Cuore')],
    );
    final withFacets = FakeCatalogFeeds(
      catalogFeed(
        '/opds',
        facets: [
          OpdsFacetGroup(name: 'Language', facets: [facet]),
        ],
      ),
    )..answers.addAll(feeds.answers);
    final other = CatalogBrowseController(feeds: withFacets, rootTitle: 'Home');
    addTearDown(other.dispose);
    await other.load();
    expect(other.current.facets.single.facets.single.title, 'Italian');

    await other.selectFacet(facet);
    expect(other.levels, hasLength(1));
    expect(other.current.entries.single.title, 'Cuore');
  });

  test(
    'two reads of one feed: the later one counts, whichever comes back last',
    () async {
      feeds.hold(_u('/opds'));
      final first = controller.load();
      final second = controller.load();
      expect(feeds.waiting(_u('/opds')), 2);

      final newer = catalogFeed('/opds', entries: [catalogBook('n', 'Newer')]);
      final older = catalogFeed('/opds', entries: [catalogBook('o', 'Older')]);
      // The second answer comes back first, the first one after it.
      feeds.release(_u('/opds'), newer, index: 1);
      await second;
      feeds.release(_u('/opds'), older);
      await first;

      expect(controller.current.entries.single.title, 'Newer');
      expect(controller.current.loading, isFalse);
    },
  );

  test(
    'a page that was on its way when the feed was read again is dropped',
    () async {
      await controller.load();
      await controller.open(controller.current.entries.single);
      await controller.open(controller.current.entries.single);
      feeds.hold(_u('/opds/svevo?page=2'));
      final more = controller.loadMore();
      expect(feeds.waiting(_u('/opds/svevo?page=2')), 1);

      // Read again: the first page replaces the list.
      await controller.load();
      feeds.release(
        _u('/opds/svevo?page=2'),
        catalogFeed('/x', entries: [catalogBook('b2', 'Una vita')]),
      );
      await more;
      expect(
        [for (final e in controller.current.entries) e.title],
        ['Senilita'],
      );
    },
  );

  test('an answer for a step that was left is dropped', () async {
    await controller.load();
    feeds.hold(_u('/opds/authors'));
    final opening = controller.open(controller.current.entries.single);
    expect(controller.levels, hasLength(2));
    controller.back();
    feeds.release(_u('/opds/authors'), feeds.answers[_u('/opds/authors')]!);
    await opening;
    expect(controller.atRoot, isTrue);
    expect(controller.current.entries.single.title, 'Authors');
  });

  test('reopening swaps the connection and reads the step again', () async {
    await controller.load();
    final other = FakeCatalogFeeds(
      catalogFeed('/opds', entries: [catalogBook('x', 'Fresh')]),
    );
    await controller.reopen(other);
    expect(feeds.closed, isTrue);
    expect(controller.current.entries.single.title, 'Fresh');
  });
}
