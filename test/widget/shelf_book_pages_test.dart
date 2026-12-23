// A library book's page in the Shelf (#1524), over a real file and index: how
// a tap of the grid and the Reading row's button get there, what its buttons
// do, and what is typed on it as it is left.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/gestures.dart' show kSecondaryButton;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/core/name_sort_key.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/shelf/covers/book_covers.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/ui/shelf/book/local_book_page.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_host.dart';
import 'package:niman/src/ui/shelf/shelf_back.dart';
import 'package:niman/src/ui/shelf/shelf_library_page.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:path/path.dart' as p;

import '../fakes/cover_pictures.dart';
import '../fakes/epub_builder.dart';
import '../fakes/shelf_fixture.dart';
import '../fakes/shelf_place_host.dart';
import '../fakes/shell_harness.dart' show useFakeFilePicker;

const _wide = Size(1400, 900);
const _phone = Size(400, 800);

const _note = 'Zeno - Annotation.md';
const _place = EpubLocation(chapter: 'OEBPS/c1.xhtml', line: 1);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late ShelfFixture fx;
  late UnsavedTracker unsaved;
  late ShelfBack back;
  late List<String> opened;
  late List<(String, String)> places;
  late StreamController<void> index;
  late IndexDatabase db;

  final page = find.byType(LocalBookPage);
  final grid = find.byType(ShelfLibraryPage);
  final review = find.byKey(const Key('local-book-review'));

  Finder tile(String path) => find.byKey(Key('shelf-book-$path'));

  Future<void> addBook(
    IndexDatabase db,
    String name,
    String title,
    String author,
  ) async {
    final file = writeTestEpub(
      p.join(fx.dir.path, name),
      chapters: [(path: 'c1.xhtml', body: '<p>Text.</p>')],
      title: title,
      metadata: '<dc:creator>$author</dc:creator>',
    );
    final stat = file.statSync();
    await db
        .into(db.notes)
        .insert(
          NotesCompanion.insert(
            path: name,
            parent: 0,
            name: name,
            nameKey: nameSortKey(name),
            isDir: false,
            size: stat.size,
            modified: stat.modified,
            created: stat.modified,
          ),
        );
    await fx.session.seedFile(name);
  }

  /// Turns both event loops until [done]; the landing is awaited, not a time.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    final deadline = DateTime.now().add(const Duration(seconds: 30));
    while (!done()) {
      if (DateTime.now().isAfter(deadline)) fail('it never came');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// The Shelf over three books, one of them begun, with their titles read.
  Future<void> boot(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    opened = [];
    places = [];
    back = ShelfBack();
    unsaved = UnsavedTracker();
    addTearDown(unsaved.dispose);
    index = StreamController<void>.broadcast();
    addTearDown(index.close);
    db = IndexDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    final holds = FileHolds();
    await tester.runAsync(() async {
      fx = await ShelfFixture.open();
      await addBook(db, 'Dragon.epub', 'The Dragon', 'Bruce Lee');
      await addBook(db, 'Mockingbird.epub', 'Mockingbird', 'Lee');
      await addBook(db, 'Zeno.epub', 'Zeno', 'Italo Svevo');
      await ReadingPositions(fx.dir.path)
          .write('Dragon.epub', _place, progress: 0.5);
    });
    addTearDown(() => tester.runAsync(fx.dispose));
    final shelf = fx.session.shelf = LibraryShelf(
      root: fx.dir.path,
      db: db,
      indexChanges: index.stream,
      holds: holds,
      covers: BookCovers(
        root: fx.dir.path,
        holds: holds,
        cacheDirectory: () async =>
            Directory(p.join(fx.dir.path, '.covers'))..createSync(),
      ),
    );
    addTearDown(shelf.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ShelfPlaceHost(
            column: size == _wide,
            session: fx.session,
            openFile: opened.add,
            back: back,
            host: ShelfBookHost(
              openPlace: (path, at) => places.add((path, at)),
              unsaved: unsaved,
            ),
          ),
        ),
      ),
    );
    await until(
      tester,
      () =>
          find.text('Zeno').evaluate().isNotEmpty &&
          find.text('Bruce Lee').evaluate().isNotEmpty &&
          find.text('Lee').evaluate().isNotEmpty,
    );
  }

  /// Opens the page of the book at [path] from the grid, read through.
  Future<void> openPage(WidgetTester tester, String path) async {
    await tester.ensureVisible(tile(path));
    await tester.tap(tile(path));
    await tester.pumpAndSettle();
    expect(page, findsOneWidget);
    await until(
      tester,
      () => tester.widget<TextField>(review).enabled ?? false,
    );
  }

  /// Where this device's files are, for the drafts of the books.
  void deviceFolder(WidgetTester tester) {
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => p.join(fx.dir.path, '.device'),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );
  }

  /// Has the index see the book [name] as it is now.
  Future<void> indexTold(WidgetTester tester, String name) async {
    // What the library's index does with the book it is told of. Not under
    // runAsync alone: a query of the page may be before it in the queue.
    final stat = File(p.join(fx.dir.path, name)).statSync();
    var indexed = false;
    unawaited(
      (db.update(db.notes)..where((note) => note.path.equals(name)))
          .write(
            NotesCompanion(
              size: Value(stat.size),
              modified: Value(stat.modified),
            ),
          )
          .then((_) => indexed = true),
    );
    await until(tester, () => indexed);
    index.add(null);
  }

  /// Ends a test whose books changed: one may still be being read, or about to
  /// be told of on a timer, which is not to outlive it.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    fx.session.shelf!.dispose();
    await tester.pump();
  }

  testWidgets(
    'a book of the grid opens beside the column, and Back closes it',
    (tester) async {
      await boot(tester, _wide);
      await openPage(tester, 'Zeno.epub');
      expect(grid, findsNothing);
      expect(find.byKey(const Key('shelf-column')), findsOneWidget);
      expect(opened, isEmpty);

      expect(back.take(), isTrue);
      await tester.pumpAndSettle();
      expect(page, findsNothing);
      expect(grid, findsOneWidget);
      expect(back.take(), isFalse);

      await openPage(tester, 'Zeno.epub');
      await tester.tap(find.byKey(const Key('shelf-column-all')));
      await tester.pumpAndSettle();
      expect(page, findsNothing);
    },
  );

  for (final size in [_wide, _phone]) {
    testWidgets('a book edited from its page says so there and in the grid, '
        '${size.width.round()} wide', (tester) async {
      await boot(tester, size);
      deviceFolder(tester);
      await openPage(tester, 'Zeno.epub');
      if (size == _phone) {
        await tester.tap(find.byKey(const Key('local-book-menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('local-book-menu-edit')));
      } else {
        await tester.tap(find.byKey(const Key('local-book-edit-details')));
      }
      final title = find.byKey(const Key('details-title'));
      await until(tester, () => title.evaluate().isNotEmpty);
      await tester.enterText(title, 'The Conscience');
      final year = find.byKey(const Key('details-year'));
      await tester.ensureVisible(year);
      await tester.enterText(year, '1923');
      final about = find.byKey(const Key('details-description'));
      await tester.ensureVisible(about);
      await tester.enterText(about, 'He quits smoking.');
      await tester.pump();
      await tester.tap(find.byKey(const Key('details-save')));
      await until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);

      await indexTold(tester, 'Zeno.epub');
      Finder onPage(String text) =>
          find.descendant(of: page, matching: find.textContaining(text));
      await until(
        tester,
        () =>
            onPage('The Conscience').evaluate().isNotEmpty &&
            onPage('1923').evaluate().isNotEmpty &&
            onPage('He quits smoking.').evaluate().isNotEmpty,
      );
      expect(back.take() || size == _phone, isTrue);
      if (size == _phone) await tester.pageBack();
      await tester.pumpAndSettle();
      await until(
        tester,
        () => find
            .descendant(of: grid, matching: find.text('The Conscience'))
            .evaluate()
            .isNotEmpty,
      );
      await close(tester);
    });

    testWidgets('a cover set from the page is the one of the grid, '
        '${size.width.round()} wide', (tester) async {
      await boot(tester, size);
      deviceFolder(tester);
      final picture = File(p.join(fx.dir.path, 'photo.jpg'))
        ..writeAsBytesSync(solidJpeg(30, 48));
      useFakeFilePicker().file = picture.path;
      final image = find.byKey(const Key('book-cover-image'));
      expect(image, findsNothing);

      await openPage(tester, 'Zeno.epub');
      if (size == _phone) {
        await tester.tap(find.byKey(const Key('local-book-menu')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('local-book-menu-cover')));
      } else {
        await tester.tap(find.byKey(const Key('local-book-set-cover')));
      }
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('set-cover-choose')));
      await until(
        tester,
        () => find.byKey(const Key('set-cover-new')).evaluate().isNotEmpty,
      );
      await tester.tap(find.byKey(const Key('set-cover-set')));
      await until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);

      await indexTold(tester, 'Zeno.epub');
      await until(
        tester,
        () => find.descendant(of: page, matching: image).evaluate().isNotEmpty,
      );
      expect(back.take() || size == _phone, isTrue);
      if (size == _phone) await tester.pageBack();
      await tester.pumpAndSettle();
      // The only book of the grid that has a picture.
      await until(
        tester,
        () => find.descendant(of: grid, matching: image).evaluate().isNotEmpty,
      );
      await close(tester);
    });
  }

  testWidgets('on a phone it is pushed, and gone once the book is opened', (
    tester,
  ) async {
    await boot(tester, _phone);
    await openPage(tester, 'Zeno.epub');
    expect(grid, findsNothing);
    await tester.tap(find.byKey(const Key('local-book-open')));
    await tester.pumpAndSettle();
    expect(opened, ['Zeno.epub']);
    expect(page, findsNothing);
    expect(grid, findsOneWidget);
  });

  testWidgets('the Reading row reads at once, and its button opens the page', (
    tester,
  ) async {
    await boot(tester, _wide);
    await tester.tap(find.byKey(const Key('shelf-reading-about-Dragon.epub')));
    await tester.pumpAndSettle();
    expect(page, findsOneWidget);
    expect(opened, isEmpty);
  });

  testWidgets("an author's name shows that author's books, not a namesake's", (
    tester,
  ) async {
    await boot(tester, _wide);
    await openPage(tester, 'Mockingbird.epub');
    await tester.tap(find.byKey(const Key('local-book-authors')));
    await until(
      tester,
      () =>
          tile('Mockingbird.epub').evaluate().isNotEmpty &&
          tile('Dragon.epub').evaluate().isEmpty,
    );
    expect(page, findsNothing);
    expect(tile('Zeno.epub'), findsNothing);

    // A book opened from there goes back there, by any Back.
    for (final leave in <Future<void> Function()>[
      () => tester.tap(find.byKey(const Key('catalog-back'))),
      () async => expect(back.leavePage(), isTrue),
    ]) {
      await openPage(tester, 'Mockingbird.epub');
      await leave();
      await tester.pumpAndSettle();
      expect(tile('Mockingbird.epub'), findsOneWidget);
      expect(tile('Zeno.epub'), findsNothing);
    }
    expect(back.leavePage(), isFalse);
  });

  testWidgets('read again forgets the place and opens the book', (
    tester,
  ) async {
    await boot(tester, _wide);
    await openPage(tester, 'Dragon.epub');
    await tester.tap(find.byKey(const Key('local-book-read-again')));
    await until(tester, () => opened.isNotEmpty);
    expect(opened, ['Dragon.epub']);
    final entry = await tester.runAsync(
      () => ReadingPositions(fx.dir.path).read('Dragon.epub'),
    );
    expect(entry, isNull);
    // The Shelf gathers what changed before it says so; closed, it does not.
    fx.session.shelf!.dispose();
  });

  testWidgets('the stars go to the companion note, whose editors are told', (
    tester,
  ) async {
    await boot(tester, _wide);
    final told = <Set<String>>[];
    final listening = unsaved.diskChanges.listen(told.add);
    addTearDown(listening.cancel);
    await tester.runAsync(
      () => fx.session.seedFile(
        _note,
        content: '---\nannotates: "[[Zeno.epub]]"\n---\n\nFine.\n',
      ),
    );
    await openPage(tester, 'Zeno.epub');
    expect(tester.widget<TextField>(review).controller!.text, 'Fine.');
    await tester.tap(find.byKey(const Key('local-book-star-4')));
    await until(tester, () => told.isNotEmpty);
    expect(told.single, {p.join(fx.dir.path, _note)});
    final note = await fx.session.readNote(_note);
    expect(note, contains('rating: 4'));
    expect(note, contains('Fine.'));

    await tester.tap(find.byKey(const Key('local-book-open-note')));
    await tester.pumpAndSettle();
    expect(opened, [_note]);
  });

  testWidgets('the menu and the selection write through the same notes', (
    tester,
  ) async {
    await boot(tester, _wide);
    final place = tester
        .state<ShelfPlaceHostState>(find.byType(ShelfPlaceHost))
        .place;
    String note(String name) =>
        p.url.join(defaultAnnotationsFolder, '$name - Annotation.md');
    final told = <Set<String>>[];
    final listening = unsaved.diskChanges.listen(told.add);
    addTearDown(listening.cancel);

    await tester.tap(tile('Zeno.epub'), buttons: kSecondaryButton);
    // Whether the book takes a change is read from its file first.
    final star = find.byKey(const Key('local-book-star-4'));
    await until(tester, () => star.evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    await tester.tap(star);
    await until(tester, () => !place.bookActions.busy.value);
    expect(await fx.session.readNote(note('Zeno')), contains('rating: 4'));

    place.selection.start('Zeno.epub');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('selection-bar-all')));
    await until(tester, () => place.selection.marks.length == 3);
    await tester.tap(find.byKey(const Key('selection-bar-markRead')));
    await until(tester, () => !place.selection.selecting);
    for (final name in ['Dragon', 'Mockingbird', 'Zeno']) {
      expect(await fx.session.readNote(note(name)), contains('finished: '));
    }
    expect(await fx.session.readNote(note('Zeno')), contains('rating: 4'));
    // The editors are told once, of the note that was there.
    expect(told, [
      {p.join(fx.dir.path, note('Zeno'))},
    ]);

    // Back ends a selection before what is under it.
    place.selection.start('Zeno.epub');
    expect(back.take(), isTrue);
    expect(back.take(), isFalse);
  });

  testWidgets('a highlight opens the book at its place', (tester) async {
    await boot(tester, _phone);
    final mark = const Annotation(
      path: 'Zeno.epub',
      place: _place,
      label: 'Chapter 1',
    ).toMarkdown(linkType: LinkType.wikilink);
    await tester.runAsync(
      () => fx.session.seedFile(
        _note,
        content:
            '---\nannotates: "[[Zeno.epub]]"\n---\n\n'
            '$mark',
      ),
    );
    await openPage(tester, 'Zeno.epub');
    final tiled = find.byKey(const Key('local-book-mark-0'));
    await until(tester, () => tiled.evaluate().isNotEmpty);
    await tester.ensureVisible(tiled);
    await tester.tap(tiled);
    await tester.pumpAndSettle();
    expect(places, [('Zeno.epub', _place.toFragment())]);
    expect(opened, isEmpty);
    expect(page, findsNothing);
  });

  testWidgets('a review typed as the page is left is in the note', (
    tester,
  ) async {
    await boot(tester, _wide);
    await openPage(tester, 'Zeno.epub');
    await tester.enterText(review, 'Better the second time.');
    await tester.pump();
    expect(unsaved.unsavedPaths, [p.join(fx.dir.path, 'Zeno.epub')]);

    expect(back.take(), isTrue);
    await until(tester, () => !unsaved.hasUnsaved);
    await openPage(tester, 'Zeno.epub');
    await until(
      tester,
      () =>
          tester.widget<TextField>(review).controller!.text ==
          'Better the second time.',
    );
    expect(find.byKey(const Key('local-book-open-note')), findsOneWidget);
  });
}
