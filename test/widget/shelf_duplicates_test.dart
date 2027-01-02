// The Shelf's duplicates: where they open from and stand, in the pane and on a
// phone; what a card says; the question before a book is kept; the books that
// are no duplicates, and back.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/attachments/attachment.dart';
import 'package:niman/src/attachments/attachment_kind.dart';
import 'package:niman/src/attachments/duplicates/duplicate_stop.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/duplicates/book_duplicates.dart';
import 'package:niman/src/shelf/duplicates/book_likeness.dart';
import 'package:niman/src/shelf/grid/shelf_read_state.dart';
import 'package:niman/src/ui/column_row.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_host.dart';
import 'package:niman/src/ui/shelf/duplicates/shelf_duplicates.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/strings.dart';

import '../fakes/fake_shelf_grid_source.dart';
import '../fakes/fake_shelf_timers.dart';
import '../fakes/shelf_fixture.dart';
import '../fakes/shelf_place_host.dart';

const _desktop = Size(1400, 900);
const _phone = Size(400, 800);

BookDuplicate _book(
  int id,
  String path, {
  double? progress,
  String? content,
  bool annotated = false,
  bool noted = false,
  String title = 'Dune',
}) {
  final kind = BookKind.of(path)!;
  return BookDuplicate(
    item: fakeShelfItem(
      id,
      path: path,
      kind: kind,
      title: title,
      authors: const ['Frank Herbert'],
      progress: progress,
      state: progress == null ? ShelfReadState.unread : ShelfReadState.reading,
    ),
    file: Attachment(
      id: id,
      path: path,
      kind: AttachmentKind.other,
      isBook: true,
      uses: 0,
      size: 1200000,
      modified: DateTime(2026, 5, 4),
    ),
    noted: noted || annotated,
    annotated: annotated,
    content: content,
  );
}

/// Groups given by the test.
final class _Source implements BookDuplicatesSource {
  new(this.groups);

  List<BookDuplicates> groups;
  List<BooksSetAside> aside = [];
  int waiting = 0;
  int searches = 0;
  Object? failWith;

  @override
  Future<BookDuplicatesFound?> find({required DuplicateStop stop}) async {
    searches++;
    if (failWith case final error?) throw StateError('$error');
    return (groups: [...groups], aside: [...aside], waiting: waiting);
  }

  @override
  Future<String?> setAside(BookDuplicates group) async {
    groups.remove(group);
    aside.add((key: 'k', books: [for (final one in group.books) one.book]));
    _last = group;
    return 'k';
  }

  late BookDuplicates _last;

  @override
  Future<void> takeBack(String key) async {
    aside.removeWhere((group) => group.key == key);
    groups.add(_last);
  }
}

void main() {
  late ShelfFixture fx;
  late _Source source;
  late ShelfBack back;
  late List<(List<String>, String)> kept;

  Finder key(String name) => find.byKey(Key(name));
  final list = key('shelf-duplicates');
  final question = key('keep-book');

  setUp(() {
    back = ShelfBack();
    kept = [];
    source = _Source([
      BookDuplicates([
        _book(1, 'Books/dune.epub', content: 'x'),
        _book(2, 'New/dune.epub', content: 'x'),
      ], BookLikeness.identical),
      BookDuplicates([
        _book(3, 'a.epub', title: 'Emma', progress: 0.4, annotated: true),
        _book(4, 'b.pdf', title: 'Emma', progress: 0.9),
      ], BookLikeness.title),
    ]);
  });

  Future<void> boot(WidgetTester tester, Size size, {bool trash = true}) async {
    fx = (await tester.runAsync(ShelfFixture.open))!;
    addTearDown(() => tester.runAsync(fx.dispose));
    await fx.session.ops!.setTrashEnabled(enabled: trash);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ShelfPlaceHost(
            session: fx.session,
            openFile: (_) {},
            grid: () async => FakeShelfGridSource([fakeShelfItem(9)]),
            twice: () async => source,
            column: size == _desktop,
            back: back,
            host: ShelfBookHost(
              openPlace: (_, _) {},
              keepOne: (context, group, path) async {
                kept.add(([for (final file in group.files) file.path], path));
                source.groups.removeWhere(
                  (group) => group.books.any((book) => book.path == path),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String name) async {
    await tester.ensureVisible(key(name));
    await tester.pumpAndSettle();
    await tester.tap(key(name));
    await tester.pumpAndSettle();
  }

  testWidgets('a row of the column opens them in the pane, and Back and the '
      'other rows leave them', (tester) async {
    await boot(tester, _desktop);
    expect(source.searches, 0);
    bool selected(String name) =>
        tester.widget<ColumnRow>(key('shelf-column-$name')).selected;
    await tap(tester, 'shelf-column-duplicates');
    expect(list, findsOneWidget);
    expect(selected('duplicates'), isTrue);
    expect(selected('all'), isFalse);
    expect(key('book-likeness-identical'), findsOneWidget);
    expect(key('book-likeness-title'), findsOneWidget);

    expect(back.take(), isTrue);
    await tester.pumpAndSettle();
    expect(list, findsNothing);
    expect(selected('all'), isTrue);

    await tap(tester, 'shelf-column-duplicates');
    await tap(tester, 'shelf-column-read');
    expect(list, findsNothing);
    expect(source.searches, 1);
  });

  testWidgets('on a phone the last chip opens them on a page', (tester) async {
    await boot(tester, _phone);
    await tap(tester, 'shelf-duplicates-open');
    expect(list, findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.textContaining('EPUB · 1.2 MB · '), findsNWidgets(3));
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(list, findsNothing);
  });

  testWidgets('identical files: the one picked is kept once it is '
      'confirmed', (tester) async {
    await boot(tester, _desktop);
    await tap(tester, 'shelf-column-duplicates');
    await tap(tester, 'book-duplicate-Books/dune.epub');
    await tap(tester, 'book-duplicates-keep-New/dune.epub');
    expect(question, findsOneWidget);
    expect(key('keep-book-differs'), findsNothing);
    await tester.tap(find.text(AppStrings.actionCancel));
    await tester.pumpAndSettle();
    expect(kept, isEmpty);

    await tap(tester, 'book-duplicates-keep-New/dune.epub');
    await tap(tester, 'keep-book-confirm');
    final (paths, path) = kept.single;
    expect(paths.toSet(), {'Books/dune.epub', 'New/dune.epub'});
    expect(path, 'Books/dune.epub');
    expect(key('book-likeness-identical'), findsNothing);
    expect(key('book-likeness-title'), findsOneWidget);
  });

  testWidgets('files that differ: the question says what may not fit and '
      'what is lost', (tester) async {
    await boot(tester, _desktop);
    await tap(tester, 'shelf-column-duplicates');
    await tap(tester, 'book-duplicates-keep-a.epub');
    expect(key('keep-book-differs'), findsOneWidget);
    expect(key('keep-book-lost-b.pdf'), findsOneWidget);
    expect(key('keep-book-lost-a.epub'), findsNothing);
    expect(key('keep-book-notes'), findsNothing);
  });

  testWidgets('two books with a note each: the question says that the stars '
      'of one alone are shown', (tester) async {
    source.groups = [
      BookDuplicates([
        _book(1, 'a.epub', content: 'x', noted: true),
        _book(2, 'b.epub', content: 'x', noted: true),
      ], BookLikeness.identical),
    ];
    await boot(tester, _desktop);
    await tap(tester, 'shelf-column-duplicates');
    await tap(tester, 'book-duplicates-keep-a.epub');
    expect(find.text(AppStrings.shelfKeepNotes), findsOneWidget);
  });

  testWidgets('with the trash off nothing can be taken away', (tester) async {
    await boot(tester, _desktop, trash: false);
    await tap(tester, 'shelf-column-duplicates');
    expect(key('shelf-duplicates-trash-off'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(key('book-duplicates-keep-a.epub'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('a group that is none goes under the others, and comes back from '
      'there or from the notice', (tester) async {
    await boot(tester, _desktop);
    await tap(tester, 'shelf-column-duplicates');
    await tap(tester, 'book-duplicates-not-a.epub');
    expect(key('book-likeness-title'), findsNothing);
    await tester.tap(find.text(AppStrings.actionUndo));
    await tester.pumpAndSettle();
    expect(key('book-likeness-title'), findsOneWidget);
    expect(key('shelf-duplicates-aside'), findsNothing);

    await tap(tester, 'book-duplicates-not-a.epub');
    await tap(tester, 'shelf-duplicates-aside');
    await tap(tester, 'shelf-duplicates-again-a.epub');
    expect(key('book-likeness-title'), findsOneWidget);
  });

  testWidgets('with none it says so, and how many books were not looked '
      'into', (tester) async {
    source
      ..groups = []
      ..waiting = 7;
    await boot(tester, _desktop);
    await tap(tester, 'shelf-column-duplicates');
    expect(key('shelf-duplicates-none'), findsOneWidget);
    expect(find.text(AppStrings.shelfDuplicatesWaiting(7)), findsOneWidget);
  });

  test('they follow the library while somebody looks, one search for many '
      'changes, and a failure is tried again', () async {
    final changed = ChangeNotifier();
    final timers = FakeShelfTimers();
    final duplicates = ShelfDuplicates(
      source: () async => source,
      changed: changed,
      trash: () async => true,
      keep: null,
      timer: timers.call,
    );
    changed.notifyListeners();
    expect(timers.pending, isEmpty);

    void look() {}
    duplicates
      ..addListener(look)
      ..look();
    await pumpEventQueue();
    expect(source.searches, 1);
    expect(duplicates.canKeep, isFalse);
    duplicates.look();
    await pumpEventQueue();
    expect(source.searches, 1);

    changed
      ..notifyListeners()
      ..notifyListeners();
    expect(timers.delays, [ShelfDuplicates.follow]);
    source.failWith = 'no index';
    timers.fireNext();
    await pumpEventQueue();
    expect(source.searches, 2);
    expect(duplicates.hasFailed, isTrue);

    source.failWith = null;
    duplicates.look();
    await pumpEventQueue();
    expect(duplicates.hasFailed, isFalse);
    duplicates.dispose();
    changed.dispose();
  });
}
