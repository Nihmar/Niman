// #1523: the Shelf grid's controller: its first page, filter and order
// changes, refreshes that coalesce, a page asked for while one is being
// read, a failure and the dispose.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/shelf/grid/shelf_grid_source.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/shelf/grid/shelf_sort.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';

import '../fakes/fake_shelf_grid_source.dart';

void main() {
  late ChangeNotifier changed;
  late FakeShelfGridSource source;
  late ShelfGridController controller;
  var asked = 0;

  List<String> paths() => [for (final item in controller.items) item.book.path];

  void build({int books = 150, bool hold = false}) {
    changed = ChangeNotifier();
    source = FakeShelfGridSource([
      for (var i = 0; i < books; i++) fakeShelfItem(i),
    ], hold: hold);
    asked = 0;
    controller = ShelfGridController(
      source: () async {
        asked++;
        return source;
      },
      changed: changed,
    );
  }

  tearDown(() {
    controller.dispose();
    changed.dispose();
  });

  test('reads the first page and the counts', () async {
    build();
    expect(controller.isLoading, isTrue);
    await pumpEventQueue();
    expect(controller.isLoading, isFalse);
    expect(controller.items, hasLength(ShelfGridController.pageSize));
    expect(controller.hasMore, isTrue);
    expect(controller.counts.all, 150);
    expect(controller.hasFailed, isFalse);
  });

  test('the Reading row is the books begun, apart from the filter', () async {
    build(books: 0);
    source.books = [
      fakeShelfItem(0, state: ShelfReadState.reading, progress: 0.4),
      fakeShelfItem(1, state: ShelfReadState.read),
      fakeShelfItem(2),
    ];
    changed.notifyListeners();
    await pumpEventQueue();
    expect([for (final i in controller.reading) i.book.name], ['Book 000']);
    controller.filter = const ShelfFilter(text: 'Book 002');
    await pumpEventQueue();
    expect(controller.items, hasLength(1));
    expect(controller.reading, hasLength(1));
  });

  test(
    'the paths are every book under the filter, not only those read',
    () async {
      build();
      await pumpEventQueue();
      expect(controller.library, source);
      expect(await controller.paths(), hasLength(150));
      controller.filter = const ShelfFilter(text: 'Book 00');
      expect(await controller.paths(), hasLength(10));
    },
  );

  test('no source: nothing to show, no failure', () async {
    changed = ChangeNotifier();
    controller = ShelfGridController(
      source: () async => null,
      changed: changed,
    );
    await pumpEventQueue();
    expect(controller.items, isEmpty);
    expect(controller.isLoading, isFalse);
    expect(controller.hasFailed, isFalse);
  });

  test('loadMore appends the next page until there is no more', () async {
    build();
    await pumpEventQueue();
    await controller.loadMore();
    expect(controller.items, hasLength(120));
    await controller.loadMore();
    expect(controller.items, hasLength(150));
    expect(controller.hasMore, isFalse);
    final calls = source.calls.length;
    await controller.loadMore();
    expect(source.calls, hasLength(calls));
    expect(paths().toSet(), hasLength(150));
  });

  test('a filter keeps the old books until its page lands', () async {
    build();
    await pumpEventQueue();
    source.hold = true;
    controller.filter = const ShelfFilter(text: 'Book 00');
    expect(controller.isLoading, isTrue);
    expect(controller.items, hasLength(60));
    await pumpEventQueue();
    source.calls.last.completer.complete(source.answerFor(source.calls.last));
    await pumpEventQueue();
    expect(controller.items, hasLength(10));
    expect(controller.isLoading, isFalse);
    expect(controller.hasMore, isFalse);
  });

  test('the same filter or order asks nothing', () async {
    build();
    await pumpEventQueue();
    final calls = source.calls.length;
    controller
      ..filter = ShelfFilter.none
      ..sort = ShelfSort.lastRead;
    await pumpEventQueue();
    expect(source.calls, hasLength(calls));
  });

  test('an older answer arriving last is dropped', () async {
    build(hold: true);
    await pumpEventQueue();
    controller.filter = const ShelfFilter(text: 'Book 00');
    await pumpEventQueue();
    controller.filter = const ShelfFilter(text: 'Book 01');
    await pumpEventQueue();
    expect(source.calls, hasLength(3));
    final [first, second, third] = source.calls;
    third.completer.complete(source.answerFor(third));
    await pumpEventQueue();
    first.completer.complete(source.answerFor(first));
    second.completer.complete(source.answerFor(second));
    await pumpEventQueue();
    expect(controller.items, hasLength(10));
    expect(controller.items.first.book.name, startsWith('Book 01'));
    expect(controller.filter.text, 'Book 01');
  });

  test('a new order asks with it', () async {
    build();
    await pumpEventQueue();
    controller.sort = ShelfSort.title;
    await pumpEventQueue();
    expect(source.calls.last.sort, ShelfSort.title);
    expect(source.calls.last.descending, isFalse);
    expect(controller.sort, ShelfSort.title);
  });

  test('the direction asks again, and a new order starts its own', () async {
    build();
    await pumpEventQueue();
    controller.sort = ShelfSort.title;
    await pumpEventQueue();
    controller.descending = true;
    await pumpEventQueue();
    expect(source.calls.last.sort, ShelfSort.title);
    expect(source.calls.last.descending, isTrue);
    expect(controller.descending, isTrue);
    final calls = source.calls.length;
    controller.descending = true;
    await pumpEventQueue();
    expect(
      source.calls,
      hasLength(calls),
      reason: 'the same direction asks nothing',
    );
    controller.sort = ShelfSort.chapters;
    await pumpEventQueue();
    expect(controller.descending, isTrue);
    controller.descending = false;
    await pumpEventQueue();
    controller.sort = ShelfSort.title;
    await pumpEventQueue();
    expect(controller.descending, isFalse);
  });

  test('changed reads again as many books as are loaded, in one go', () async {
    build();
    await pumpEventQueue();
    await controller.loadMore();
    final before = source.calls.length;
    source.books = [...source.books, fakeShelfItem(150)];
    changed.notifyListeners();
    await pumpEventQueue();
    expect(source.calls, hasLength(before + 1));
    expect(source.calls.last.limit, 120);
    expect(source.calls.last.after, isNull);
    expect(controller.items, hasLength(120));
    expect(controller.hasMore, isTrue);
  });

  test('a refresh never reads less than a page', () async {
    build(books: 5);
    await pumpEventQueue();
    changed.notifyListeners();
    await pumpEventQueue();
    expect(source.calls.last.limit, ShelfGridController.pageSize);
  });

  test('a run of changes is one refresh and one more after it', () async {
    build();
    await pumpEventQueue();
    source.hold = true;
    final before = source.calls.length;
    for (var i = 0; i < 6; i++) {
      changed.notifyListeners();
      await pumpEventQueue();
    }
    expect(source.calls, hasLength(before + 1));
    source.calls.last.completer.complete(source.answerFor(source.calls.last));
    await pumpEventQueue();
    expect(source.calls, hasLength(before + 2));
    source.calls.last.completer.complete(source.answerFor(source.calls.last));
    await pumpEventQueue();
    expect(source.calls, hasLength(before + 2));
  });

  test('changed while the first page is read reads once more', () async {
    build(hold: true);
    await pumpEventQueue();
    changed.notifyListeners();
    await pumpEventQueue();
    expect(source.calls, hasLength(1));
    source.calls.first.completer.complete(source.answerFor(source.calls.first));
    await pumpEventQueue();
    expect(source.calls, hasLength(2));
  });

  test('loadMore while a read runs does nothing', () async {
    build();
    await pumpEventQueue();
    source.hold = true;
    changed.notifyListeners();
    await pumpEventQueue();
    final calls = source.calls.length;
    await controller.loadMore();
    expect(source.calls, hasLength(calls));
  });

  test(
    'a page whose refresh overlapped it duplicates and skips nothing',
    () async {
      build();
      await pumpEventQueue();
      source.hold = true;
      final more = controller.loadMore();
      await pumpEventQueue();
      final page = source.calls.last;
      source.books = [fakeShelfItem(-1, title: 'Book new'), ...source.books];
      changed.notifyListeners();
      await pumpEventQueue();
      final refresh = source.calls.last;
      expect(refresh, isNot(same(page)));
      page.completer.complete(source.answerFor(page));
      await more;
      expect(controller.items, hasLength(60));
      refresh.completer.complete(source.answerFor(refresh));
      await pumpEventQueue();
      expect(controller.items, hasLength(60));
      expect(paths().toSet(), hasLength(60));
      expect(controller.items.first.book.name, 'Book new');
      source.hold = false;
      await controller.loadMore();
      expect(paths().toSet(), hasLength(controller.items.length));
      expect(controller.items, hasLength(120));
    },
  );

  test('loadMore is one at a time', () async {
    build();
    await pumpEventQueue();
    source.hold = true;
    final a = controller.loadMore();
    final b = controller.loadMore();
    await pumpEventQueue();
    expect(source.calls.where((c) => c.after != null), hasLength(1));
    source.calls.last.completer.complete(source.answerFor(source.calls.last));
    await Future.wait([a, b]);
    expect(controller.items, hasLength(120));
  });

  test('an empty page with no next ends the list', () async {
    build();
    await pumpEventQueue();
    source.hold = true;
    final more = controller.loadMore();
    await pumpEventQueue();
    source.calls.last.completer.complete(const ShelfGridPage([]));
    await more;
    expect(controller.items, hasLength(60));
    expect(controller.hasMore, isFalse);
  });

  test('an empty page with a next goes on to the next', () async {
    build();
    await pumpEventQueue();
    source.hold = true;
    final more = controller.loadMore();
    await pumpEventQueue();
    source.calls.last.completer.complete(
      const ShelfGridPage([], next: ShelfGridCursor(ranked: 100)),
    );
    await pumpEventQueue();
    final next = source.calls.last;
    expect(next.after?.ranked, 100);
    next.completer.complete(source.answerFor(next));
    await more;
    expect(controller.items, hasLength(110));
  });

  test('a failure keeps the books, and retry asks again', () async {
    build();
    await pumpEventQueue();
    source.failWith = StateError('index closed');
    changed.notifyListeners();
    await pumpEventQueue();
    expect(controller.hasFailed, isTrue);
    expect(controller.items, hasLength(60));
    final calls = source.calls.length;
    await controller.loadMore();
    expect(source.calls, hasLength(calls));
    source.failWith = null;
    controller.retry();
    await pumpEventQueue();
    expect(controller.hasFailed, isFalse);
    expect(controller.items, hasLength(60));
  });

  test('a first read that fails shows nothing and retries', () async {
    changed = ChangeNotifier();
    source = FakeShelfGridSource([fakeShelfItem(0)])
      ..failWith = StateError('x');
    controller = ShelfGridController(
      source: () async => source,
      changed: changed,
    );
    await pumpEventQueue();
    expect(controller.hasFailed, isTrue);
    expect(controller.isLoading, isFalse);
    expect(controller.items, isEmpty);
    source.failWith = null;
    controller.retry();
    expect(controller.isLoading, isTrue);
    await pumpEventQueue();
    expect(controller.items, hasLength(1));
    expect(controller.hasFailed, isFalse);
  });

  test(
    'a filter changed while a read runs does not lose the Reading row',
    () async {
      build(hold: true);
      source.books = [fakeShelfItem(0, state: ShelfReadState.reading)];
      await pumpEventQueue();
      controller.filter = const ShelfFilter(text: 'Book 00');
      await pumpEventQueue();
      for (final call in source.calls) {
        call.completer.complete(source.answerFor(call));
      }
      await pumpEventQueue();
      expect(controller.reading, hasLength(1));
      changed.notifyListeners();
      controller.sort = ShelfSort.title;
      await pumpEventQueue();
      for (final call in source.calls.skip(2)) {
        if (!call.completer.isCompleted) {
          call.completer.complete(source.answerFor(call));
        }
      }
      await pumpEventQueue();
      expect(controller.reading, hasLength(1));
    },
  );

  test('a failed page is asked again by retry, the books staying', () async {
    build();
    await pumpEventQueue();
    source.failWith = StateError('gone');
    await controller.loadMore();
    expect(controller.hasFailed, isTrue);
    expect(controller.items, hasLength(60));
    source.failWith = null;
    controller.retry();
    expect(controller.items, hasLength(60));
    await pumpEventQueue();
    expect(controller.hasFailed, isFalse);
    expect(controller.items, hasLength(120));
    expect(paths().toSet(), hasLength(120));
  });

  group('another library', () {
    late FakeShelfGridSource other;
    FakeShelfGridSource? answering;

    void swap() {
      changed = ChangeNotifier();
      source = FakeShelfGridSource([
        for (var i = 0; i < 80; i++) fakeShelfItem(i),
      ]);
      other = FakeShelfGridSource([
        fakeShelfItem(500, state: ShelfReadState.reading),
        fakeShelfItem(501),
      ], hold: true);
      answering = source;
      controller = ShelfGridController(
        source: () async => answering,
        changed: changed,
      );
    }

    test('drops the filter, the books and the row at once', () async {
      swap();
      await pumpEventQueue();
      controller
        ..sort = ShelfSort.title
        ..filter = const ShelfFilter(text: 'Book 00');
      await pumpEventQueue();
      final tops = controller.firstPages;
      answering = other;
      changed.notifyListeners();
      await pumpEventQueue();
      expect(controller.filter, ShelfFilter.none);
      expect(controller.sort, ShelfSort.title);
      expect(controller.items, isEmpty);
      expect(controller.reading, isEmpty);
      expect(controller.counts.all, 0);
      expect(controller.isLoading, isTrue);
      expect(other.calls.single.filter, ShelfFilter.none);
      other.calls.single.completer.complete(
        other.answerFor(other.calls.single),
      );
      await pumpEventQueue();
      expect(controller.items, hasLength(2));
      expect(controller.reading, hasLength(1));
      expect(controller.firstPages, tops + 1);
    });

    test('no library clears too', () async {
      swap();
      await pumpEventQueue();
      answering = null;
      changed.notifyListeners();
      await pumpEventQueue();
      expect(controller.items, isEmpty);
      expect(controller.reading, isEmpty);
      expect(controller.isLoading, isFalse);
    });
  });

  test('a new filter, a new order: a first page, back at the top', () async {
    build();
    await pumpEventQueue();
    final tops = controller.firstPages;
    changed.notifyListeners();
    await pumpEventQueue();
    expect(controller.firstPages, tops);
    controller.sort = ShelfSort.title;
    await pumpEventQueue();
    expect(controller.firstPages, tops + 1);
  });

  test('nothing happens after dispose', () async {
    build(hold: true);
    await pumpEventQueue();
    var notified = 0;
    controller
      ..addListener(() => notified++)
      ..dispose();
    source.calls.first.completer.complete(source.answerFor(source.calls.first));
    changed.notifyListeners();
    await pumpEventQueue();
    expect(notified, 0);
    expect(source.calls, hasLength(1));
    expect(asked, 1);
    // The tear-down disposes it again, as the page's State would not.
    controller = ShelfGridController(
      source: () async => null,
      changed: changed,
    );
  });
}
