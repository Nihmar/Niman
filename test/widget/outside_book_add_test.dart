// A book opened from outside any library is added to the open one from the
// screen's own bar (#281): the folder is asked, the file copied there under
// its name, its place carried into the library's reading.json, and the book
// opened in the library once the screen is gone. It is offered only where
// there is a library, and a failure leaves the screen as it was.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/library/book_into_library.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/outside_book_key.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/outside_book.dart';
import 'package:niman/src/ui/outside_book_add.dart';
import 'package:niman/src/ui/outside_book_screen.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_window_controller.dart';

void main() {
  late Directory dir;
  late Directory library;
  late OutsideBooks places;
  late BuildContext home;

  /// What the question answered, what it was started on, and the books the
  /// library was asked to open — with whether the outside screen was still on
  /// the navigator's stack (it plays its exit as the book is opened).
  late String? chosen;
  late List<String> startedOn;
  late List<({String path, bool stacked})> opened;
  late List<String> indexed;

  final add = find.byKey(const Key('outside-book-add'));
  const location = EpubLocation(chapter: 'one.xhtml', line: 3, fraction: 0.5);

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_outside_add_');
    library = Directory(p.join(dir.path, 'library'))..createSync();
    places = OutsideBooks(() async => p.join(dir.path, 'device'));
    chosen = 'Books';
    startedOn = [];
    opened = [];
    indexed = [];
  });
  tearDown(() {
    EpubLooks.clearOverride();
    EpubLooks.reset();
    dir.deleteSync(recursive: true);
  });

  /// A one-chapter book [name] saying [words].
  String book(String name, String words, {String? under}) => writeTestEpub(
    p.join(under ?? dir.path, name),
    chapters: [(path: 'one.xhtml', body: '<p>$words</p>')],
    title: name,
    metadata: '<dc:identifier>id-$name</dc:identifier>',
  ).path;

  Future<void> real(WidgetTester tester, [int millis = 100]) async {
    await tester.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: millis)),
    );
    await tester.pump();
  }

  /// Waits, in real time, until [done]: the key is read on an isolate.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 100 && !done(); i++) {
      await real(tester, 40);
    }
    await tester.pumpAndSettle();
  }

  bool read(WidgetTester tester) =>
      find.byType(EpubPane).evaluate().isNotEmpty &&
      tester.state<EpubPaneState>(find.byType(EpubPane)).document != null;

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          windowControllerProvider.overrideWithValue(FakeWindowController()),
          librarySessionProvider.overrideWithValue(FakeLibrarySession()),
          outsideBookProvider.overrideWithValue(
            OutsideBook(
              places: places,
              cacheDir: () async => p.join(dir.path, 'cache'),
            ),
          ),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              home = context;
              return const Scaffold(body: Text('home'));
            },
          ),
        ),
      ),
    );
  }

  /// The way the shell adds books to [library], with the question answered
  /// by [chosen] and the copy by [copy].
  AddOutsideBook adder({BookCopier copy = addBookToLibrary}) => OutsideBookAdd(
    root: () => library.path,
    defaultFolder: () async => 'assets',
    pickFolder: (context, current) async {
      startedOn.add(current);
      return chosen;
    },
    open: (path) =>
        opened.add((path: path, stacked: Navigator.of(home).canPop())),
    wrote: (root, path) async => indexed.add(path),
    copy: copy,
  ).add;

  /// Opens [path] over the home, adding through [onAddToLibrary], and waits
  /// until it is read.
  Future<void> open(
    WidgetTester tester,
    String path, {
    String? name,
    bool consume = false,
    AddOutsideBook? onAddToLibrary,
  }) async {
    unawaited(
      openOutsideBook(
        home,
        path,
        name: name,
        consume: consume,
        onAddToLibrary: onAddToLibrary,
      ),
    );
    await tester.pump();
    await until(tester, () => read(tester));
  }

  /// Taps the button, and lets the real work behind it finish.
  Future<void> tapAdd(WidgetTester tester) async {
    await tester.tap(add);
    await tester.pump();
    for (var i = 0; i < 100; i++) {
      await real(tester, 40);
      if (find.text('home').evaluate().isNotEmpty ||
          find
              .byKey(const Key('outside-book-add-failed'))
              .evaluate()
              .isNotEmpty ||
          startedOn.isNotEmpty && chosen == null) {
        break;
      }
    }
    await tester.pumpAndSettle();
  }

  Future<void> deleted(WidgetTester tester, String path) async {
    for (var i = 0; i < 50 && File(path).existsSync(); i++) {
      await real(tester, 20);
    }
  }

  Future<BookLocation?> carried(WidgetTester tester, String path) async {
    final reading = ReadingPositions(library.path);
    BookLocation? where;
    await tester.runAsync(() async => where = await reading.read(path));
    return where;
  }

  testWidgets('it is offered only where the opener gives a way', (
    tester,
  ) async {
    await pumpHome(tester);
    await open(tester, book('none.epub', 'Words.'));
    expect(add, findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await open(tester, book('some.epub', 'Words.'), onAddToLibrary: adder());
    expect(add, findsOneWidget);
    expect(tester.widget<IconButton>(add).tooltip, AppStrings.addBookToLibrary);
    expect(
      tester.widget<IconButton>(add).icon,
      isA<Icon>().having(
        (icon) => icon.icon,
        'icon',
        Icons.library_add_outlined,
      ),
    );
    expect(tester.widget<IconButton>(add).onPressed, isNotNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  });

  testWidgets('it asks the folder, starting on the attachments folder, and '
      'copies the book there under its name', (tester) async {
    await pumpHome(tester);
    final own = book('Dune.epub', 'Spice.');
    await open(tester, own, onAddToLibrary: adder());
    await tapAdd(tester);

    expect(startedOn, ['assets']);
    final copy = File(p.join(library.path, 'Books', 'Dune.epub'));
    expect(copy.existsSync(), isTrue);
    expect(copy.readAsBytesSync(), File(own).readAsBytesSync());
    expect(File(own).existsSync(), isTrue, reason: 'the user’s own file');
  });

  testWidgets('it carries the place into the library and opens the book '
      'there, once the screen is gone', (tester) async {
    await pumpHome(tester);
    final own = book('Dune.epub', 'Spice.');
    final key = await tester.runAsync(() => outsideBookKey(own));
    await tester.runAsync(() => places.write(key!, location));
    await open(tester, own, onAddToLibrary: adder());
    await tapAdd(tester);

    expect(await carried(tester, 'Books/Dune.epub'), location);
    expect(opened, [(path: 'Books/Dune.epub', stacked: false)]);
    expect(find.byType(OutsideBookScreen), findsNothing);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a book never read carries no place, and is still added', (
    tester,
  ) async {
    await pumpHome(tester);
    await open(tester, book('Dune.epub', 'Spice.'), onAddToLibrary: adder());
    await tapAdd(tester);

    expect(await carried(tester, 'Books/Dune.epub'), isNull);
    expect(opened.map((o) => o.path), ['Books/Dune.epub']);
  });

  testWidgets('the top of the library is a folder too', (tester) async {
    await pumpHome(tester);
    chosen = '';
    await open(tester, book('Dune.epub', 'Spice.'), onAddToLibrary: adder());
    await tapAdd(tester);

    expect(File(p.join(library.path, 'Dune.epub')).existsSync(), isTrue);
    expect(opened.map((o) => o.path), ['Dune.epub']);
  });

  testWidgets('a copy a share made is deleted once it is in the library, '
      'and goes by the name the share gave', (tester) async {
    await pumpHome(tester);
    final cache = Directory(p.join(dir.path, 'share'))..createSync();
    final copy = book('1700000000-Dune.epub', 'Spice.', under: cache.path);
    await open(
      tester,
      copy,
      name: 'Dune.epub',
      consume: true,
      onAddToLibrary: adder(),
    );
    await tapAdd(tester);
    await deleted(tester, copy);

    expect(File(copy).existsSync(), isFalse);
    expect(File(p.join(library.path, 'Books', 'Dune.epub')).existsSync(), true);
    expect(opened.map((o) => o.path), ['Books/Dune.epub']);
  });

  testWidgets('a name another book holds is made free', (tester) async {
    await pumpHome(tester);
    Directory(p.join(library.path, 'Books')).createSync();
    File(p.join(library.path, 'Books', 'Dune.epub')).writeAsStringSync('else');
    await open(tester, book('Dune.epub', 'Spice.'), onAddToLibrary: adder());
    await tapAdd(tester);

    expect(
      File(p.join(library.path, 'Books', 'Dune.epub')).readAsStringSync(),
      'else',
    );
    expect(
      File(p.join(library.path, 'Books', 'Dune_1.epub')).existsSync(),
      true,
    );
    expect(opened.map((o) => o.path), ['Books/Dune_1.epub']);
    expect(indexed, [
      p.join(library.path, 'Books', 'Dune_1.epub'),
    ], reason: 'told to the index, not left to the watcher');
  });

  testWidgets('the same book already at that name is used, not copied again', (
    tester,
  ) async {
    await pumpHome(tester);
    final own = book('Dune.epub', 'Spice.');
    Directory(p.join(library.path, 'Books')).createSync();
    File(own).copySync(p.join(library.path, 'Books', 'Dune.epub'));
    final before = File(p.join(library.path, 'Books', 'Dune.epub')).statSync();
    await open(tester, own, onAddToLibrary: adder());
    await tapAdd(tester);

    expect(opened.map((o) => o.path), ['Books/Dune.epub']);
    final names = [
      for (final file in Directory(p.join(library.path, 'Books')).listSync())
        p.basename(file.path),
    ];
    expect(names, ['Dune.epub'], reason: 'no second copy, no leftover');
    expect(indexed, [
      p.join(library.path, 'Books', 'Dune.epub'),
    ], reason: 'a first copy the watcher missed is found now (#1431)');
    expect(
      File(p.join(library.path, 'Books', 'Dune.epub')).statSync().modified,
      before.modified,
    );
  });

  testWidgets('a failed copy says so and leaves the screen as it was', (
    tester,
  ) async {
    await pumpHome(tester);
    final own = book('Dune.epub', 'Spice.');
    await open(
      tester,
      own,
      onAddToLibrary: adder(
        copy: ({
          required libraryRoot,
          required folder,
          required source,
          required fileName,
        }) async => throw const FileSystemException('No space left'),
      ),
    );
    await tapAdd(tester);

    expect(find.text(AppStrings.addBookFailed('Dune.epub')), findsOneWidget);
    expect(find.byType(OutsideBookScreen), findsOneWidget);
    expect(find.byType(EpubPane), findsOneWidget);
    expect(opened, isEmpty);
    expect(File(own).existsSync(), isTrue);
    expect(
      tester.widget<IconButton>(add).onPressed,
      isNotNull,
      reason: 'it can be tried again',
    );
    expect(await carried(tester, 'Books/Dune.epub'), isNull);
  });

  testWidgets('a failed copy of a share’s copy keeps the file', (tester) async {
    await pumpHome(tester);
    final own = book('Dune.epub', 'Spice.');
    await open(
      tester,
      own,
      consume: true,
      onAddToLibrary: adder(
        copy: ({
          required libraryRoot,
          required folder,
          required source,
          required fileName,
        }) async => throw const FileSystemException('No space left'),
      ),
    );
    await tapAdd(tester);
    await real(tester, 200);

    expect(File(own).existsSync(), isTrue, reason: 'still being read');
    expect(find.byType(OutsideBookScreen), findsOneWidget);
  });

  testWidgets('a dismissed question adds nothing and leaves the screen', (
    tester,
  ) async {
    await pumpHome(tester);
    chosen = null;
    await open(tester, book('Dune.epub', 'Spice.'), onAddToLibrary: adder());
    await tapAdd(tester);

    expect(startedOn, ['assets']);
    expect(Directory(p.join(library.path, 'Books')).existsSync(), isFalse);
    expect(opened, isEmpty);
    expect(find.byType(OutsideBookScreen), findsOneWidget);
  });
}
