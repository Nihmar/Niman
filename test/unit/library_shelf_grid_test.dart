// The Shelf's grid over a real index (#1523): every filter, alone and with
// others, the orders that put some books first, the pages that join up, the
// counts that add up, and what changes when a note or a place does.
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/db/indexer.dart';
import 'package:niman/src/shelf/book_author.dart';
import 'package:niman/src/shelf/book_details.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/grid/library_shelf_grid.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_grid_source.dart';
import 'package:niman/src/shelf/grid/shelf_item.dart';
import 'package:niman/src/shelf/grid/shelf_origin.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/shelf/shelf_book_store.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late IndexDatabase db;
  late Indexer indexer;
  late LibraryShelfGrid grid;

  void write(String path, String text) {
    File(p.joinAll([root.path, ...path.split('/')]))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text);
  }

  void state(String name, Map<String, Object?> entries) =>
      write('.niman/$name.json', jsonEncode(entries));

  Map<String, Object?> place(int day, double? progress) => {
    'page': 1,
    'at': DateTime.utc(2026, 12, day).toIso8601String(),
    'progress': ?progress,
  };

  Map<String, Object?> origin(String catalog) => {
    'catalog': catalog,
    'entry': 'e',
    'url': 'https://books.test/e',
    'at': '2026-12-01T00:00:00Z',
  };

  void companion(String book, String fields, [String body = '']) => write(
    'Annotations/${p.url.basenameWithoutExtension(book)} - Annotation.md',
    '---\nannotates: "[[$book]]"\n$fields---\n\n$body',
  );

  const details = {
    'Books/dune.epub': BookDetails(
      title: 'Dune',
      authors: [BookAuthor('Frank Herbert')],
      series: 'Dune',
      seriesIndex: '1',
      year: 1965,
      chapters: 23,
    ),
    'Books/messiah.epub': BookDetails(
      title: 'A Messiah of Dune',
      authors: [BookAuthor('Frank Herbert')],
      series: 'Dune',
      seriesIndex: '2',
      chapters: 5,
    ),
    'Books/omens.epub': BookDetails(
      title: 'Good Omens',
      authors: [BookAuthor('Terry Pratchett'), BookAuthor('Neil Gaiman')],
      year: 1990,
      chapters: 12,
    ),
    'Books/zola.pdf': BookDetails(
      title: 'Thérèse Raquin',
      authors: [BookAuthor('Émile Zola')],
    ),
    'Comics/1984.cbz': BookDetails(),
  };

  Future<void> scan() async {
    await indexer.fullScan(root.path);
    final store = ShelfBookStore(db);
    for (var job = await store.next(); job != null; job = await store.next()) {
      await store.write(job, details[job.path]!);
    }
    grid.forget();
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('niman_grid_');
    db = IndexDatabase(NativeDatabase.memory());
    indexer = Indexer(db);
    grid = LibraryShelfGrid(root: root.path, db: db);
    for (final path in details.keys) {
      write(path, 'x');
    }
    write('note.md', 'Not a book.');
  });

  tearDown(() async {
    await indexer.close();
    await db.close();
    await root.delete(recursive: true);
  });

  /// Every book that passes, read [limit] at a time.
  Future<List<ShelfItem>> all([
    ShelfFilter filter = ShelfFilter.none,
    ShelfSort sort = ShelfSort.title,
    int limit = 2,
  ]) async {
    final out = <ShelfItem>[];
    ShelfGridCursor? after;
    do {
      final page = await grid.page(
        filter: filter,
        sort: sort,
        after: after,
        limit: limit,
      );
      expect(page.items.length, lessThanOrEqualTo(limit));
      out.addAll(page.items);
      after = page.next;
    } while (after != null);
    return out;
  }

  Future<List<String>> names([
    ShelfFilter filter = ShelfFilter.none,
    ShelfSort sort = ShelfSort.title,
  ]) async {
    final read = [
      for (final limit in [1, 2, 60])
        [for (final item in await all(filter, sort, limit)) item.book.name],
    ];
    // Whatever the size of a page, the books are the same, each once.
    expect(read[1], read[0]);
    expect(read[2], read[0]);
    return read[0];
  }

  /// [names] with the direction chosen, paged small so both pages are read.
  Future<List<String>> namesInDirection(
    ShelfFilter filter,
    ShelfSort sort, {
    required bool descending,
  }) async {
    final out = <String>[];
    ShelfGridCursor? after;
    do {
      final page = await grid.page(
        filter: filter,
        sort: sort,
        descending: descending,
        after: after,
        limit: 2,
      );
      out.addAll([for (final item in page.items) item.book.name]);
      after = page.next;
    } while (after != null);
    return out;
  }

  test('the paths are every book that passes, unpaged', () async {
    companion('Books/zola.pdf', 'rating: 3\n', 'A cold book.\n');
    await scan();
    Future<Set<String>> paths([ShelfFilter filter = ShelfFilter.none]) async =>
        (await grid.paths(filter: filter)).toSet();
    expect(await paths(), details.keys.toSet());
    for (final filter in [
      const ShelfFilter(text: 'dune'),
      const ShelfFilter(kind: BookKind.pdf),
      const ShelfFilter(stars: ShelfFilter.unrated),
      const ShelfFilter(reviewed: true),
      const ShelfFilter(state: ShelfReadState.read),
    ]) {
      expect(await paths(filter), {
        for (final item in await all(filter)) item.book.path,
      }, reason: '$filter');
    }
  });

  const dune = 'Dune';
  const messiah = 'A Messiah of Dune';
  const omens = 'Good Omens';
  const zola = 'Thérèse Raquin';
  const comic = '1984';

  test('with nothing said of the books, they are all unread', () async {
    await scan();
    expect(await names(), [comic, messiah, dune, omens, zola]);
    for (final sort in ShelfSort.values) {
      expect((await names(ShelfFilter.none, sort)).toSet(), hasLength(5));
    }
    final counts = await grid.counts();
    expect(counts.all, 5);
    expect(counts.kinds, {
      BookKind.epub: 3,
      BookKind.pdf: 1,
      BookKind.comic: 1,
    });
    expect(counts.states[ShelfReadState.unread], 5);
    expect((await all()).first.bar, isNull);
  });

  test('by year the newest is first, and those without one last', () async {
    await scan();
    expect(await names(ShelfFilter.none, ShelfSort.year), [
      omens,
      dune,
      comic,
      messiah,
      zola,
    ]);
    expect(
      await names(const ShelfFilter(kind: BookKind.epub), ShelfSort.year),
      [omens, dune, messiah],
    );
  });

  test('by chapters, the most first, and turned over on request', () async {
    await scan();
    expect(await names(ShelfFilter.none, ShelfSort.chapters), [
      dune,
      omens,
      messiah,
      comic,
      zola,
    ]);
    expect(
      await namesInDirection(
        const ShelfFilter(kind: BookKind.epub),
        ShelfSort.chapters,
        descending: false,
      ),
      [messiah, omens, dune],
    );
    expect(
      await namesInDirection(
        ShelfFilter.none,
        ShelfSort.chapters,
        descending: false,
      ),
      [messiah, omens, dune, comic, zola],
      reason: 'the books of no known count are last either way',
    );
    expect(
      await namesInDirection(
        ShelfFilter.none,
        ShelfSort.title,
        descending: true,
      ),
      [zola, omens, dune, messiah, comic],
    );
  });

  test('by the chapters the tile shows: the reader counted them', () async {
    // The spine of the one has 5, and the other's says nothing.
    state('reading', {
      'Books/messiah.epub': {
        ...place(3, 0.1),
        'chapterNumber': 1,
        'chapters': 14,
      },
      'Books/zola.pdf': {...place(4, 0.1), 'chapterNumber': 2, 'chapters': 20},
    });
    await scan();
    const most = [dune, zola, messiah, omens, comic];
    for (final limit in [1, 2, 60]) {
      final read = await all(ShelfFilter.none, ShelfSort.chapters, limit);
      expect([for (final item in read) item.book.name], most);
      expect([for (final item in read) item.chapters], [23, 20, 14, 12, null]);
    }
    expect(
      await namesInDirection(
        ShelfFilter.none,
        ShelfSort.chapters,
        descending: false,
      ),
      [omens, messiah, zola, dune, comic],
    );
    expect(
      await names(const ShelfFilter(kind: BookKind.epub), ShelfSort.chapters),
      [dune, messiah, omens],
    );
  });

  test('finds words in the title, the authors and the file name', () async {
    await scan();
    Future<List<String>> found(String text) => names(ShelfFilter(text: text));
    expect(await found('dune'), [messiah, dune]);
    expect(await found('DUNE mess'), [messiah]);
    expect(await found('frank  herbert'), [messiah, dune]);
    // Not the first author, and neither case nor accents.
    expect(await found('gaiman'), [omens]);
    expect(await found('emile'), [zola]);
    expect(await found('THERESE zola'), [zola]);
    // The name of the file stands for a title only where there is none.
    expect(await found('1984'), [comic]);
    expect(await found('98'), [comic]);
    expect(await found('omens.epub'), isEmpty);
    // What a pattern would read is text.
    expect(await found('%'), isEmpty);
    expect(await found('_'), isEmpty);
  });

  test('filters by kind, author and series', () async {
    await scan();
    expect(await names(const ShelfFilter(kind: BookKind.pdf)), [zola]);
    final authors = await grid.authors();
    expect(
      [for (final author in authors) '${author.name} ${author.books}'],
      ['Neil Gaiman 1', 'Frank Herbert 2', 'Terry Pratchett 1', 'Émile Zola 1'],
    );
    expect((await grid.authors(matching: 'emile')).single.name, 'Émile Zola');
    expect(await grid.authors(limit: 2), hasLength(2));
    final herbert = (await grid.authors(matching: 'herb')).single;
    expect(await names(ShelfFilter(author: herbert)), [messiah, dune]);
    expect(
      await names(ShelfFilter(author: herbert, kind: BookKind.pdf)),
      isEmpty,
    );
    final series = (await grid.series()).single;
    expect((series.name, series.books), (dune, 2));
    // The volumes of a series are in their order, not their titles'.
    expect(await names(ShelfFilter(series: series)), [dune, messiah]);
    expect(await grid.series(matching: 'nope'), isEmpty);
  });

  group('what the reader made of the books', () {
    setUp(() async {
      state('reading', {
        'Books/dune.epub': place(3, 0.4),
        'Books/zola.pdf': place(5, 0.2),
        // At its end, and not said to be read.
        'Comics/1984.cbz': place(4, 1),
        'Books/gone.epub': place(6, 0.5),
      });
      state('books', {
        'Books/omens.epub': origin('home'),
        'Books/zola.pdf': origin('other'),
        'Books/gone.epub': origin('home'),
      });
      companion(
        'Books/zola.pdf',
        'rating: 3\nfinished: 2026-12-05\n',
        'A cold book.\n',
      );
      companion(
        'Books/dune.epub',
        'rating: 5\n',
        '## Page 3\n\n> Spice — [Page 3](../Books/dune.epub#page=3)\n',
      );
      companion('Books/messiah.epub', 'rating: lots\n');
      companion('note.md', 'rating: 5\nfinished: 2026-12-01\n');
      await scan();
    });

    test('each book has one read state, and they add up', () async {
      expect(await names(const ShelfFilter(state: ShelfReadState.reading)), [
        dune,
      ]);
      expect(await names(const ShelfFilter(state: ShelfReadState.read)), [
        zola,
      ]);
      expect(await names(const ShelfFilter(state: ShelfReadState.unread)), [
        comic,
        messiah,
        omens,
      ]);
      expect((await grid.counts()).states, {
        ShelfReadState.reading: 1,
        ShelfReadState.read: 1,
        ShelfReadState.unread: 3,
      });
    });

    test('a tile has its state, its stars and its bar', () async {
      final items = {for (final item in await all()) item.book.name: item};
      expect(items[dune]!.state, ShelfReadState.reading);
      expect((items[dune]!.rating, items[dune]!.bar), (5, 0.4));
      // Read, wherever it is open now.
      expect(items[zola]!.state, ShelfReadState.read);
      expect((items[zola]!.progress, items[zola]!.bar), (0.2, 1));
      expect(items[messiah]!.rating, isNull);
    });

    test(
      'a tile has the chapter its reader is in, over the count of the file',
      () async {
        state('reading', {
          'Books/dune.epub': {
            ...place(3, 0.4),
            'chapterNumber': 7,
            'chapters': 22,
          },
          'Books/zola.pdf': place(2, 0.2),
        });
        grid.forget();
        final items = {for (final item in await all()) item.book.name: item};
        expect(items[dune]!.chapterReached, (at: 7, of: 22));
        expect((items[dune]!.book.chapters, items[dune]!.chapters), (23, 22));
        expect(items[zola]!.chapters, isNull);
        expect(items[messiah]!.chapterReached, isNull);
      },
    );

    test('a tile has the catalog its book came from', () async {
      final items = {for (final item in await all()) item.book.name: item};
      expect(items[omens]!.catalogId, 'home');
      expect(items[zola]!.catalogId, 'other');
      expect(items[dune]!.catalogId, isNull);
      expect(items[messiah]!.catalogId, isNull);
    });

    test('filters by stars', () async {
      expect(await names(const ShelfFilter(stars: ShelfFilter.rated)), [
        dune,
        zola,
      ]);
      expect(await names(const ShelfFilter(stars: 4)), [dune]);
      expect(await names(const ShelfFilter(stars: ShelfFilter.unrated)), [
        comic,
        messiah,
        omens,
      ]);
    });

    test('filters by review and by annotations', () async {
      expect(await names(const ShelfFilter(reviewed: true)), [zola]);
      expect(await names(const ShelfFilter(annotated: true)), [dune]);
      expect(
        await names(const ShelfFilter(reviewed: true, annotated: true)),
        isEmpty,
      );
      // With a filter that leaves books out.
      expect(
        await names(
          const ShelfFilter(reviewed: true, stars: ShelfFilter.unrated),
        ),
        isEmpty,
      );
    });

    test('a book with bookmarks alone has no annotations (#1573)', () async {
      companion(
        'Books/messiah.epub',
        '',
        '> Such\n> — [[Books/messiah.epub#chapter=a.xhtml&bookmark=1|Here]]\n',
      );
      await scan();
      expect(await names(const ShelfFilter(annotated: true)), [dune]);
    });

    test('filters by origin', () async {
      expect(
        await names(const ShelfFilter(origin: ShelfOrigin.catalog('home'))),
        [omens],
      );
      expect(await names(const ShelfFilter(origin: ShelfOrigin.byHand())), [
        comic,
        messiah,
        dune,
      ]);
      expect(
        await names(const ShelfFilter(origin: ShelfOrigin.catalog('no'))),
        isEmpty,
      );
    });

    test('puts the books opened, or with stars, first', () async {
      expect(await names(ShelfFilter.none, ShelfSort.lastRead), [
        zola,
        comic,
        dune,
        messiah,
        omens,
      ]);
      expect(await names(ShelfFilter.none, ShelfSort.rating), [
        dune,
        zola,
        comic,
        messiah,
        omens,
      ]);
    });

    test('turns the orders over on request', () async {
      expect(
        await namesInDirection(
          ShelfFilter.none,
          ShelfSort.lastRead,
          descending: false,
        ),
        [dune, comic, zola, messiah, omens],
      );
      expect(
        await namesInDirection(
          ShelfFilter.none,
          ShelfSort.rating,
          descending: false,
        ),
        [zola, dune, comic, messiah, omens],
      );
      expect(
        await namesInDirection(
          ShelfFilter.none,
          ShelfSort.unread,
          descending: true,
        ),
        [zola, dune, omens, messiah, comic],
      );
    });

    test('puts the books not read first, then those being read', () async {
      expect(await names(ShelfFilter.none, ShelfSort.unread), [
        comic,
        messiah,
        omens,
        dune,
        zola,
      ]);
      // A read state is one of the groups.
      for (final state in ShelfReadState.values) {
        final filter = ShelfFilter(state: state);
        expect(await names(filter, ShelfSort.unread), await names(filter));
      }
      expect(
        await names(const ShelfFilter(kind: BookKind.epub), ShelfSort.unread),
        [messiah, omens, dune],
      );
      expect(await names(const ShelfFilter(text: 'dune'), ShelfSort.unread), [
        messiah,
        dune,
      ]);
      expect(
        await names(
          const ShelfFilter(stars: ShelfFilter.rated),
          ShelfSort.unread,
        ),
        [dune, zola],
      );
      // With filters that leave books out.
      expect(
        await names(
          const ShelfFilter(origin: ShelfOrigin.byHand()),
          ShelfSort.unread,
        ),
        [comic, messiah, dune],
      );
    });

    test('a book marked as read goes among the read ones, by title', () async {
      companion('Comics/1984.cbz', 'finished: 2026-12-06\n');
      companion('Books/dune.epub', 'finished: 2026-12-07\n');
      await scan();
      expect(await names(ShelfFilter.none, ShelfSort.unread), [
        messiah,
        omens,
        comic,
        dune,
        zola,
      ]);
    });

    test('the volumes of a series are in their order in each group', () async {
      final series = (await grid.series()).single;
      expect(await names(ShelfFilter(series: series), ShelfSort.unread), [
        messiah,
        dune,
      ]);
      companion('Books/messiah.epub', 'finished: 2026-12-06\n');
      companion('Books/dune.epub', 'finished: 2026-12-07\n');
      await scan();
      expect(await names(ShelfFilter(series: series), ShelfSort.unread), [
        dune,
        messiah,
      ]);
    });

    test('filters hold in every order, together', () async {
      final herbert = (await grid.authors(matching: 'herb')).single;
      for (final sort in ShelfSort.values) {
        expect((await names(ShelfFilter(author: herbert), sort)).toSet(), {
          dune,
          messiah,
        }, reason: sort.name);
        expect(
          await names(
            ShelfFilter(
              author: herbert,
              state: ShelfReadState.reading,
              stars: 5,
              origin: const ShelfOrigin.byHand(),
              text: 'frank',
              kind: BookKind.epub,
              annotated: true,
            ),
            sort,
          ),
          [dune],
          reason: sort.name,
        );
      }
    });

    test('a note changed is read again once it is said so', () async {
      expect(await names(const ShelfFilter(reviewed: true)), [zola]);
      companion('Books/zola.pdf', 'rating: 1\n');
      companion('Books/messiah.epub', 'finished: 2026-12-06\n', 'Long.\n');
      await scan();
      expect(await names(const ShelfFilter(reviewed: true)), [messiah]);
      expect(await names(const ShelfFilter(state: ShelfReadState.read)), [
        messiah,
      ]);
      expect(await names(const ShelfFilter(stars: 2)), [dune]);
    });

    test('a book renamed keeps what is said of it by path', () async {
      state('reading', {'Books/dune2.epub': place(3, 0.4)});
      await File(p.join(root.path, 'Books', 'dune.epub'))
          .rename(p.join(root.path, 'Books', 'dune2.epub'));
      await indexer.fullScan(root.path);
      grid.forget();
      final reading = await all(
        const ShelfFilter(state: ShelfReadState.reading),
      );
      expect(reading.single.book.path, 'Books/dune2.epub');
    });
  });
}
