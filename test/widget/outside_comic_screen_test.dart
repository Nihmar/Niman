// A comic opened from outside any library is read on the book's own screen
// (#1420, #281): by the comic pane, in the look kept on this device
// (`OutsideComicLook`), with its place and the choice made for it kept there
// under the comic's own key. What needs a library is greyed: no links to a
// place. With a library open, *Add to library* keeps the comic's extension and
// carries the place and the choice into the library's reading.json.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/comic/comic_choice.dart';
import 'package:niman/src/comic/comic_look.dart';
import 'package:niman/src/comic/comic_looks.dart';
import 'package:niman/src/comic/comic_options.dart';
import 'package:niman/src/comic/comic_session.dart';
import 'package:niman/src/library/book_into_library.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/reading/outside_book_key.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/comic_pane.dart';
import 'package:niman/src/ui/outside_book.dart';
import 'package:niman/src/ui/outside_book_add.dart';
import 'package:niman/src/ui/outside_book_screen.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/comic_builder.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_window_controller.dart';

void main() {
  late Directory dir;
  late Directory library;
  late OutsideBooks places;
  late BuildContext home;
  late List<String> opened;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_outside_comic_');
    library = Directory(p.join(dir.path, 'library'))..createSync();
    places = OutsideBooks(() async => p.join(dir.path, 'device'));
    opened = [];
    // One page to a view, whatever the screen: the pages are counted alone.
    ComicLooks.apply(const ComicLook(spreads: ComicSpreads.never));
  });
  // The worker lets go of the archive a moment after its pane is gone; on
  // Windows the folder cannot be removed while it holds it.
  tearDown(() async {
    ComicLooks.clearOverride();
    ComicLooks.reset();
    for (var i = 0; i < 60; i++) {
      try {
        dir.deleteSync(recursive: true);
        return;
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
  });

  /// A comic [name] of five upright pages.
  String comic(String name) => writeTestComic(p.join(dir.path, name), {
    for (var i = 0; i < 5; i++) 'p$i.png': testPng(40, 60),
  }).path;

  Future<void> real(WidgetTester tester, [int millis = 100]) async {
    await tester.runAsync(
      () => Future<void>.delayed(Duration(milliseconds: millis)),
    );
    await tester.pump();
  }

  /// Waits, in real time, until [done]: the key is read on an isolate.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 150 && !done(); i++) {
      await real(tester, 40);
    }
    await tester.pumpAndSettle();
  }

  ComicPaneState? pane(WidgetTester tester) =>
      find.byType(ComicPane).evaluate().isEmpty
      ? null
      : tester.state<ComicPaneState>(find.byType(ComicPane));

  bool read(WidgetTester tester) => pane(tester)?.session != null;

  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          windowControllerProvider.overrideWithValue(FakeWindowController()),
          librarySessionProvider.overrideWithValue(FakeLibrarySession()),
          outsideBookProvider.overrideWithValue(
            OutsideBook(
              places: places,
              cacheDir: () async => p.join(dir.path, 'cache'),
              comicCache: () async => p.join(dir.path, 'comic-cache'),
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

  AddOutsideBook adder() => OutsideBookAdd(
    root: () => library.path,
    defaultFolder: () async => 'assets',
    pickFolder: (context, current) async => 'Books',
    open: opened.add,
  ).add;

  /// Opens [path] over the home and waits until it is read.
  Future<void> open(
    WidgetTester tester,
    String path, {
    String? name,
    AddOutsideBook? onAddToLibrary,
  }) async {
    unawaited(
      openOutsideBook(home, path, name: name, onAddToLibrary: onAddToLibrary),
    );
    await tester.pump();
    await until(tester, () => read(tester));
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    // The pane let go: its place was handed to the device's file.
    await real(tester, 200);
  }

  /// What the device keeps for the comic at [path], read as it is written.
  Future<({BookLocation? place, ComicChoice choice})> kept(
    WidgetTester tester,
    String path, {
    bool Function(BookLocation? place, ComicChoice choice)? until,
  }) async {
    late ({BookLocation? place, ComicChoice choice}) state;
    await tester.runAsync(() async {
      final key = await outsideBookKey(path);
      for (var i = 0; i < 100; i++) {
        state = (
          place: await places.read(key),
          choice: await places.comicChoice(key),
        );
        if (until == null || until(state.place, state.choice)) break;
        await Future<void>.delayed(const Duration(milliseconds: 30));
      }
    });
    return state;
  }

  /// A test that lets its screen go at its end, and the comic's worker with
  /// it: the test waits until the worker has let go of the archive.
  void comicTest(String name, Future<void> Function(WidgetTester tester) body) {
    testWidgets(name, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.runAsync(ComicSession.closed);
      await tester.pump();
    });
  }

  comicTest('it opens the comic, named by its file, over what showed', (
    tester,
  ) async {
    await pumpHome(tester);
    await open(tester, comic('story.cbz'));
    expect(find.byType(ComicPane), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('outside-book-title'))).data,
      'story',
    );
    expect(find.byKey(const Key('comic-look-button')), findsOneWidget);
    expect(find.byKey(const Key('outside-book-add')), findsNothing);
    await back(tester);
    expect(find.text('home'), findsOneWidget);
    expect(find.byType(ComicPane), findsNothing);
  });

  comicTest('what needs a library is greyed: no link to a place', (
    tester,
  ) async {
    await pumpHome(tester);
    await open(tester, comic('story.cbz'));
    expect(
      tester
          .widget<IconButton>(find.byKey(const Key('place-link-button')))
          .onPressed,
      isNull,
    );
    expect(pane(tester)!.widget.positions, isNull);
    await back(tester);
  });

  comicTest('it opens where it was left, found by the comic and not its '
      'name or its folder', (tester) async {
    await pumpHome(tester);
    final first = comic('story.cbz');
    await open(tester, first);
    expect(pane(tester)!.page, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(pane(tester)!.page, 3);
    await back(tester);
    final place = await kept(
      tester,
      first,
      until: (place, _) => place is PdfLocation && place.page == 3,
    );
    expect((place.place! as PdfLocation).page, 3);

    // The same pages, called something else, are the same comic.
    final copy = File(p.join(dir.path, 'cache-7731.cbz'))
      ..writeAsBytesSync(File(first).readAsBytesSync());
    await open(tester, copy.path);
    expect(pane(tester)!.page, 3);
    await back(tester);
  });

  comicTest("its look is the device's over the library's, and goes with the "
      'screen', (tester) async {
    await tester.runAsync(
      () => places.writeComicLook(
        const ComicLook(direction: ComicDirection.rightToLeft),
      ),
    );
    ComicLooks.apply(const ComicLook(spreads: ComicSpreads.never));
    await pumpHome(tester);
    await open(tester, comic('story.cbz'));
    expect(ComicLooks.look.direction, ComicDirection.rightToLeft);
    await back(tester);
    // After the frame: the comics under the screen listen to the look.
    await tester.pump();
    expect(ComicLooks.look.direction, ComicDirection.leftToRight);
  });

  comicTest('its look sheet sets the device’s comics, and a choice for '
      'this comic is kept by its key', (tester) async {
    await pumpHome(tester);
    final path = comic('story.cbz');
    await open(tester, path);
    await tester.tap(find.byKey(const Key('comic-look-button')));
    await tester.pump();
    // The device's look is read on an isolate, in real time.
    for (var i = 0; i < 150; i++) {
      if (find.byKey(const Key('comic-look-mode')).evaluate().isNotEmpty) break;
      await real(tester, 40);
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('comic-look-sheet')), findsOneWidget);
    // The device's comics, said so: there is no library.
    expect(find.text(AppStrings.comicScopeDevice), findsOneWidget);
    expect(find.text(AppStrings.comicScopeLibrary), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('comic-look-direction')),
        matching: find.text(AppStrings.comicDirectionRtl),
      ),
    );
    await tester.pumpAndSettle();
    // The pane follows at once.
    expect(pane(tester)!.choice.direction, ComicDirection.rightToLeft);
    var now = await kept(
      tester,
      path,
      until: (_, choice) => choice.direction != null,
    );
    expect(now.choice.direction, ComicDirection.rightToLeft);

    await tester.ensureVisible(find.byKey(const Key('comic-look-reset')));
    await tester.tap(find.byKey(const Key('comic-look-reset')));
    await tester.pumpAndSettle();
    expect(pane(tester)!.choice.isEmpty, isTrue);
    now = await kept(tester, path, until: (_, choice) => choice.isEmpty);
    expect(now.choice.isEmpty, isTrue);

    // The device's own look, over every comic opened from outside.
    await tester.ensureVisible(find.byKey(const Key('comic-look-scope')));
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('comic-look-scope')),
        matching: find.text(AppStrings.comicScopeDevice),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('comic-look-mode')),
        matching: find.text(AppStrings.comicModeStream),
      ),
    );
    await tester.pumpAndSettle();
    await until(tester, () => ComicLooks.look.mode == ComicMode.stream);
    expect(ComicLooks.look.mode, ComicMode.stream);
    final stored = await tester.runAsync(places.storedComicLook);
    expect(stored?.mode, ComicMode.stream);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await back(tester);
  });

  group('adding it to the library', () {
    final add = find.byKey(const Key('outside-book-add'));

    Future<void> tapAdd(WidgetTester tester) async {
      await tester.tap(add);
      await tester.pump();
      for (var i = 0; i < 100 && find.text('home').evaluate().isEmpty; i++) {
        await real(tester, 40);
      }
      await tester.pumpAndSettle();
    }

    comicTest('keeps its extension, and carries its place and its '
        'choice', (tester) async {
      await pumpHome(tester);
      final path = comic('story.cbz');
      final key = await tester.runAsync(() => outsideBookKey(path));
      await tester.runAsync(() async {
        await places.write(key!, const PdfLocation(page: 4));
        await places.setComicChoice(
          key,
          const ComicChoice(
            mode: ComicMode.stream,
            direction: ComicDirection.rightToLeft,
          ),
        );
      });
      await open(tester, path, onAddToLibrary: adder());
      expect(pane(tester)!.page, 4);
      expect(pane(tester)!.choice.mode, ComicMode.stream);
      await tapAdd(tester);

      final copy = File(p.join(library.path, 'Books', 'story.cbz'));
      expect(copy.existsSync(), isTrue);
      expect(copy.readAsBytesSync(), File(path).readAsBytesSync());
      expect(opened, ['Books/story.cbz']);
      final reading = ReadingPositions(library.path);
      final carried = await tester.runAsync(
        () async => (
          place: await reading.read('Books/story.cbz'),
          choice: await reading.comicChoice('Books/story.cbz'),
        ),
      );
      expect((carried!.place! as PdfLocation).page, 4);
      expect(
        carried.choice,
        const ComicChoice(
          mode: ComicMode.stream,
          direction: ComicDirection.rightToLeft,
        ),
      );
      expect(find.byType(OutsideBookScreen), findsNothing);
    });

    comicTest('a comic never read carries nothing, and is still added', (
      tester,
    ) async {
      await pumpHome(tester);
      await open(tester, comic('story.cbz'), onAddToLibrary: adder());
      await tapAdd(tester);
      final reading = ReadingPositions(library.path);
      final carried = await tester.runAsync(
        () async => (
          place: await reading.read('Books/story.cbz'),
          choice: await reading.comicChoice('Books/story.cbz'),
        ),
      );
      expect(carried!.choice.isEmpty, isTrue);
      expect(opened, ['Books/story.cbz']);
    });

    comicTest('goes by the extension of the name a share gave', (tester) async {
      await pumpHome(tester);
      await open(
        tester,
        comic('17-cache.cbz'),
        name: 'Orion 01.CBR',
        onAddToLibrary: adder(),
      );
      await tapAdd(tester);
      expect(
        File(p.join(library.path, 'Books', bookFileName('x', 'Orion 01.CBR')))
            .existsSync(),
        isTrue,
      );
      expect(opened, ['Books/Orion 01.cbr']);
    });
  });
}
