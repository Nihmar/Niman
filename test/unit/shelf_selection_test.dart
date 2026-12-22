// The books of the Shelf selected together: how one is taken and let go, a
// range, every book under the filter, and what stays selected as the grid
// shows something else.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/shelf/grid/shelf_filter.dart';
import 'package:niman/src/ui/shelf/actions/shelf_selection.dart';
import 'package:niman/src/ui/shelf/grid/shelf_grid_controller.dart';

import '../fakes/fake_shelf_grid_source.dart';

void main() {
  late ChangeNotifier changed;
  late FakeShelfGridSource source;
  late ShelfGridController grid;
  late ShelfSelection selection;

  String path(int i) => fakeShelfItem(i).book.path;

  Set<String> selected() => selection.marks.toList().toSet();

  Future<void> build({int books = 10}) async {
    changed = ChangeNotifier();
    source = FakeShelfGridSource([
      for (var i = 0; i < books; i++) fakeShelfItem(i),
    ]);
    grid = ShelfGridController(source: () async => source, changed: changed);
    selection = ShelfSelection(grid);
    await pumpEventQueue();
  }

  tearDown(() {
    selection.dispose();
    grid.dispose();
    changed.dispose();
  });

  test(
    'toggling the first starts it, letting go of the last ends it',
    () async {
      await build();
      expect(selection.selecting, isFalse);
      selection.toggle(path(2));
      expect(selection.selecting, isTrue);
      selection
        ..toggle(path(4))
        ..toggle(path(2));
      expect(selected(), {path(4)});
      selection.toggle(path(4));
      expect(selection.selecting, isFalse);
      expect(selection.takeBack(), isFalse);
    },
  );

  test('Back ends it once', () async {
    await build();
    selection.start(path(1));
    expect(selection.takeBack(), isTrue);
    expect(selected(), isEmpty);
    expect(selection.takeBack(), isFalse);
  });

  test('a range is from the last book pressed, either way', () async {
    await build();
    selection
      ..start(path(5))
      ..extendTo(path(7));
    expect(selected(), {path(5), path(6), path(7)});
    // The end it started from stays: the next range is from there too.
    selection.extendTo(path(3));
    expect(selected(), {for (var i = 3; i <= 7; i++) path(i)});
  });

  test('a range with no start is the book alone', () async {
    await build();
    selection.extendTo(path(3));
    expect(selected(), {path(3)});
  });

  test('all is every book under the filter, those not read yet too', () async {
    await build(books: 150);
    expect(grid.items, hasLength(lessThan(150)));
    await selection.selectAll();
    expect(selection.marks.length, 150);
    selection.end();
    grid.filter = const ShelfFilter(text: 'Book 00');
    await selection.selectAll();
    expect(selection.marks.length, 10);
  });

  test('all of a filter left meanwhile is nothing', () async {
    await build(books: 150);
    final all = selection.selectAll();
    grid.filter = const ShelfFilter(text: 'Book 00');
    await all;
    expect(selection.selecting, isFalse);
  });

  test('a filter keeps the books that pass it', () async {
    await build(books: 150);
    selection
      ..start(path(3))
      ..toggle(path(120));
    grid.filter = const ShelfFilter(text: 'Book 12');
    await pumpEventQueue();
    expect(selected(), {path(120)});
    grid.filter = const ShelfFilter(text: 'Book 00');
    await pumpEventQueue();
    expect(selection.selecting, isFalse);
  });

  test('a book gone goes, one further down than was read stays', () async {
    await build(books: 150);
    selection
      ..start(path(3))
      ..toggle(path(140));
    source.books = [
      for (final item in source.books)
        if (item.book.path != path(3)) item,
    ];
    changed.notifyListeners();
    await pumpEventQueue();
    expect(selected(), {path(140)});
    // A page more is not a reason to look again.
    await grid.loadMore();
    expect(selected(), {path(140)});
  });

  test('another library ends it, whatever its books are called', () async {
    await build();
    selection.start(path(3));
    source = FakeShelfGridSource([fakeShelfItem(3)]);
    changed.notifyListeners();
    await pumpEventQueue();
    expect(selection.selecting, isFalse);
  });
}
