// A book opened from outside any library is read on a screen of its own
// (#281): one at a time, in the look kept on the device, with its place kept
// there and nothing that needs a library. Back leaves full screen first and
// then closes the screen; a copy a share made goes with it, a user's own
// file never does.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_look.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/reading/outside_book_key.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/outside_book.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_read_aloud_engine.dart';
import '../fakes/fake_window_controller.dart';

void main() {
  late Directory dir;
  late OutsideBooks places;
  late FakeWindowController window;
  FakeReadAloudEngine? engine;
  late BuildContext home;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_outside_book_');
    places = OutsideBooks(() async => dir.path);
    window = FakeWindowController();
    engine = null;
  });
  tearDown(() {
    EpubLooks.clearOverride();
    EpubLooks.reset();
    dir.deleteSync(recursive: true);
  });

  /// A one-chapter book [name] saying [words].
  String book(String name, String words) => writeTestEpub(
    p.join(dir.path, name),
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
          windowControllerProvider.overrideWithValue(window),
          librarySessionProvider.overrideWithValue(FakeLibrarySession()),
          outsideBookProvider.overrideWithValue(
            OutsideBook(
              places: places,
              cacheDir: () async => p.join(dir.path, 'cache'),
              readAloud: engine,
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

  /// Opens [path] and waits until it is read.
  Future<void> open(
    WidgetTester tester,
    String path, {
    bool consume = false,
    void Function(String path)? onConvert,
  }) async {
    unawaited(
      openOutsideBook(home, path, consume: consume, onConvert: onConvert),
    );
    await tester.pump();
    await until(tester, () => read(tester));
  }

  /// Back, as the system sends it.
  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> deleted(WidgetTester tester, String path) async {
    for (var i = 0; i < 50 && File(path).existsSync(); i++) {
      await real(tester, 20);
    }
  }

  testWidgets('it opens the book, named by its file, over what showed', (
    tester,
  ) async {
    await pumpHome(tester);
    await open(tester, book('dune.epub', 'Spice.'));
    expect(find.text('Spice.'), findsOneWidget);
    expect(find.byKey(const Key('outside-book-title')), findsOneWidget);
    expect(find.text('dune'), findsOneWidget);
    expect(find.byKey(const Key('epub-look-button')), findsOneWidget);
    await back(tester);
    expect(find.text('home'), findsOneWidget);
    expect(find.byType(EpubPane), findsNothing);
  });

  testWidgets('it shows a progress indicator while the key is worked out', (
    tester,
  ) async {
    await pumpHome(tester);
    unawaited(openOutsideBook(home, book('a.epub', 'Words.')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('outside-book-loading')), findsOneWidget);
    await until(tester, () => read(tester));
    expect(find.byKey(const Key('outside-book-loading')), findsNothing);
    await back(tester);
  });

  testWidgets('it keeps the place of the book on the device, by its key', (
    tester,
  ) async {
    await pumpHome(tester);
    final path = book('a.epub', 'Words.');
    await open(tester, path);
    final state = tester.state<EpubPaneState>(find.byType(EpubPane));
    expect(state.widget.outside, isNotNull);
    expect(state.widget.outside!.store, same(places));
    final key = await tester.runAsync(() => outsideBookKey(path));
    expect(state.widget.outside!.key, key);
    expect(state.widget.positions, isNull, reason: 'no library');
    await back(tester);
  });

  testWidgets('another book asked for replaces the one showing', (
    tester,
  ) async {
    await pumpHome(tester);
    final first = book('one.epub', 'First words.');
    final second = book('two.epub', 'Second words.');
    await open(tester, first);
    expect(find.text('First words.'), findsOneWidget);
    unawaited(openOutsideBook(home, second));
    await tester.pump();
    await until(tester, () => find.text('Second words.').evaluate().isNotEmpty);
    expect(find.text('Second words.'), findsOneWidget);
    expect(find.text('First words.'), findsNothing);
    expect(find.byType(EpubPane), findsOneWidget);
    // One screen: a single Back leaves it.
    await back(tester);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a copy a share made is deleted when the book closes', (
    tester,
  ) async {
    await pumpHome(tester);
    final copy = book('copy.epub', 'Shared.');
    await open(tester, copy, consume: true);
    expect(File(copy).existsSync(), isTrue);
    await back(tester);
    await deleted(tester, copy);
    expect(File(copy).existsSync(), isFalse);
  });

  testWidgets('a copy is deleted when another book replaces it', (
    tester,
  ) async {
    await pumpHome(tester);
    final copy = book('copy.epub', 'Shared.');
    final own = book('own.epub', 'Mine.');
    await open(tester, copy, consume: true);
    unawaited(openOutsideBook(home, own));
    await tester.pump();
    await until(tester, () => find.text('Mine.').evaluate().isNotEmpty);
    await deleted(tester, copy);
    expect(File(copy).existsSync(), isFalse);
    expect(File(own).existsSync(), isTrue);
    await back(tester);
  });

  testWidgets("a user's own file stays when the book closes", (tester) async {
    await pumpHome(tester);
    final own = book('own.epub', 'Mine.');
    await open(tester, own);
    await back(tester);
    await real(tester, 200);
    expect(File(own).existsSync(), isTrue);
  });

  testWidgets('the device look is on the book while it shows, and goes '
      'with it', (tester) async {
    await pumpHome(tester);
    await tester.runAsync(
      () => places.writeLook(const EpubLook(font: EpubFont.mono)),
    );
    EpubLooks.apply(const EpubLook(font: EpubFont.serif, textScale: 1.2));
    await open(tester, book('a.epub', 'Words.'));
    expect(EpubLooks.look.font, EpubFont.mono);
    // A library publishing meanwhile does not change the book's look.
    EpubLooks.apply(const EpubLook(font: EpubFont.sans));
    expect(EpubLooks.look.font, EpubFont.mono);
    await back(tester);
    expect(EpubLooks.look, const EpubLook(font: EpubFont.sans));
  });

  testWidgets('it offers no annotating and no link to a place', (tester) async {
    await pumpHome(tester);
    await open(tester, book('a.epub', 'Words.'));
    for (final key in ['annotate-button', 'place-link-button']) {
      expect(
        tester.widget<IconButton>(find.byKey(Key(key))).onPressed,
        isNull,
        reason: key,
      );
    }
    final pane = tester.widget<EpubPane>(find.byType(EpubPane));
    expect(pane.onAnnotate, isNull);
    expect(pane.marks, isNull);
    await back(tester);
  });

  testWidgets('a file that is not a book shows the error of the pane', (
    tester,
  ) async {
    await pumpHome(tester);
    final file = File(p.join(dir.path, 'not-a-book.epub'))
      ..writeAsStringSync('plain text');
    unawaited(openOutsideBook(home, file.path));
    await tester.pump();
    await until(
      tester,
      () =>
          find.byType(EpubPane).evaluate().isNotEmpty &&
          tester.state<EpubPaneState>(find.byType(EpubPane)).failed,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(EpubPane), findsOneWidget);
    await back(tester);
  });

  group('convert', () {
    testWidgets('is offered only when the opener gives a way', (tester) async {
      await pumpHome(tester);
      await open(tester, book('a.epub', 'Words.'));
      await tester.tap(find.byKey(const Key('epub-more-button')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ListTile>(find.byKey(const Key('epub-book-convert')))
            .enabled,
        isFalse,
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await back(tester);
    });

    testWidgets('closes the screen, then hands the book over, copy and all', (
      tester,
    ) async {
      await pumpHome(tester);
      final copy = book('copy.epub', 'Shared.');
      final asked = <String>[];
      await open(tester, copy, consume: true, onConvert: asked.add);
      await tester.tap(find.byKey(const Key('epub-more-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('epub-book-convert')));
      await tester.pumpAndSettle();
      expect(find.text('home'), findsOneWidget);
      expect(asked, [copy]);
      await real(tester, 200);
      expect(File(copy).existsSync(), isTrue, reason: 'the conversion reads');
    });
  });

  group('full screen', () {
    testWidgets('takes the window, and Back leaves it before the screen', (
      tester,
    ) async {
      await pumpHome(tester);
      await open(tester, book('a.epub', 'Words.'));
      await tester.tap(find.byKey(const Key('epub-full-screen-button')));
      await tester.pumpAndSettle();
      expect(window.fullScreen, isTrue);
      await back(tester);
      expect(window.fullScreen, isFalse);
      expect(find.byType(EpubPane), findsOneWidget, reason: 'still reading');
      await back(tester);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('a book replaced gives the window back', (tester) async {
      await pumpHome(tester);
      await open(tester, book('a.epub', 'Words.'));
      await tester.tap(find.byKey(const Key('epub-full-screen-button')));
      await tester.pumpAndSettle();
      expect(window.fullScreen, isTrue);
      unawaited(openOutsideBook(home, book('b.epub', 'Other.')));
      await tester.pump();
      await until(tester, () => find.text('Other.').evaluate().isNotEmpty);
      expect(window.fullScreen, isFalse);
      await back(tester);
    });
  });

  testWidgets('a reading aloud stops when the screen closes', (tester) async {
    engine = FakeReadAloudEngine();
    await pumpHome(tester);
    await open(tester, book('a.epub', 'Words.'));
    await tester.tap(find.byKey(const Key('read-aloud-button')));
    await tester.pumpAndSettle();
    expect(engine!.spoken, isNotEmpty);
    final stops = engine!.stops;
    await back(tester);
    expect(engine!.stops, greaterThan(stops));
    expect(engine!.hides, 1);
  });
}
