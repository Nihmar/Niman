// Issue #41 in the app: a file a launch asks for opens the way Open file
// opens one (#77) — as its note inside the open library, on its own
// anywhere else, and on its own with no library at all — and every later
// launch brings the window forward.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/app.dart';
import 'package:niman/src/core/launch_args.dart';
import 'package:niman/src/core/launch_requests.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/export/export_files.dart';
import 'package:niman/src/library/library_state.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/todo/todo_source.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/note_view.dart';
import 'package:niman/src/ui/outside_book.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/fake_library_session.dart';
import '../fakes/fake_todo_source.dart';
import '../fakes/fake_window_controller.dart';
import '../fakes/shell_harness.dart';

void main() {
  late FakeLibrarySession controller;
  late FakeFilePicker filePicker;
  late FakeWindowController window;
  late StreamController<LaunchArgs> later;

  setUp(() {
    controller = FakeLibrarySession();
    filePicker = useFakeFilePicker();
    window = FakeWindowController(customTitleBar: true);
    later = StreamController<LaunchArgs>.broadcast();
  });
  tearDown(() => later.close());

  Future<void> pumpApp(WidgetTester tester, {String? startedWith}) async {
    setSurfaceSize(tester, const Size(1400, 900));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          librarySessionProvider.overrideWithValue(controller),
          todoSourceFactoryProvider.overrideWithValue((_) => FakeTodoSource()),
          windowControllerProvider.overrideWithValue(window),
          launchRequestsProvider.overrideWithValue(
            LaunchRequests(file: startedWith, later: later.stream),
          ),
        ],
        child: const NimanApp(),
      ),
    );
    await settle(tester);
  }

  Future<void> launch(WidgetTester tester, String path) async {
    later.add(LaunchArgs(openPath: path));
    await settle(tester);
  }

  final outside = find.byKey(const Key('outside-file-bar'));

  testWidgets('with a library open: a file outside it opens on its own, '
      'one inside it as its note, and each brings the window forward', (
    tester,
  ) async {
    await pumpApp(tester);
    await openLibrary(tester, filePicker);
    await controller.createNote(parentPath: '', name: 'alpha');
    await settle(tester);

    await launch(tester, '/elsewhere/README.md');
    expect(outside, findsOne);
    expect(window.showCalls, 1);
    await tester.tap(
      find.descendant(of: outside, matching: find.byType(BackButton)),
    );
    await settle(tester);

    await launch(tester, '${controller.root}/alpha.md');
    expect(outside, findsNothing);
    expect(
      tester.widget<NoteView>(find.byType(NoteView)).path,
      endsWith('alpha.md'),
    );
    expect(window.showCalls, 2);
  });

  testWidgets('with no library, a later launch’s file opens on its own', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byKey(const Key('open-outside-file')), findsOne);
    await launch(tester, '/elsewhere/draft.md');
    expect(outside, findsOne);
  });

  testWidgets('started with a file and no library to resume, it opens on '
      'its own', (tester) async {
    await pumpApp(tester, startedWith: '/elsewhere/draft.md');
    expect(outside, findsOne);
    expect(
      find.descendant(of: outside, matching: find.text('draft.md')),
      findsOne,
    );
  });

  testWidgets('started with a file while the last library resumes, the '
      'library’s shell takes it', (tester) async {
    controller = FakeLibrarySession(resumePath: '/fake/library');
    await pumpApp(tester, startedWith: '/elsewhere/draft.md');
    // Taken once, by the shell: on its own, over the library.
    expect(outside, findsOne);
    await tester.tap(
      find.descendant(of: outside, matching: find.byType(BackButton)),
    );
    await settle(tester);
    expect(outside, findsNothing);
    expect(noteTree(), findsOne);
  });

  group('a book (#281)', () {
    final dialog = find.byKey(const Key('convert-dialog'));
    final reading = find.byKey(const Key('outside-book-bar'));
    final needsLibrary = find.text(AppStrings.convertNeedsLibrary);
    final addToLibrary = find.byKey(const Key('outside-book-add'));

    late Directory dir;
    late LaunchRequests requests;
    late OutsideBook outsideBook;
    setUp(() => dir = Directory.systemTemp.createTempSync('niman_launch_book'));
    tearDown(() => dir.deleteSync(recursive: true));

    File dune() => writeTestEpub(
      p.join(dir.path, 'Dune.epub'),
      chapters: const [(path: 'one.xhtml', body: '<p>Arrakis</p>')],
    );

    // The book is read on an isolate, and the key of its place on another:
    // real time, as the conversion dialog's is.
    Future<void> real(WidgetTester tester, {bool Function()? until}) async {
      for (var i = 0; i < 40; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 250)),
        );
        await tester.pump();
        if (until?.call() ?? false) break;
      }
      await settle(tester);
    }

    Future<void> pumpBooks(WidgetTester tester, {String? startedWith}) async {
      requests = LaunchRequests(file: startedWith, later: later.stream);
      outsideBook = OutsideBook(
        places: OutsideBooks(() async => dir.path),
        cacheDir: () async => p.join(dir.path, 'cache'),
      );
      setSurfaceSize(tester, const Size(1400, 900));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            librarySessionProvider.overrideWithValue(controller),
            // The machine's search for a print engine is real I/O.
            pdfEngineProvider.overrideWith((ref) => null),
            todoSourceFactoryProvider.overrideWithValue(
              (_) => FakeTodoSource(),
            ),
            windowControllerProvider.overrideWithValue(window),
            launchRequestsProvider.overrideWithValue(requests),
            outsideBookProvider.overrideWithValue(outsideBook),
          ],
          child: const NimanApp(),
        ),
      );
      await settle(tester);
    }

    // The dialog reads the book on an isolate, which a test's fake clock
    // does not wait for: give it the real time to answer, then close it.
    Future<void> closeDialog(WidgetTester tester) async {
      await real(
        tester,
        until: () {
          final start = find.byKey(const Key('convert-start'));
          return start.evaluate().isNotEmpty &&
              tester.widget<FilledButton>(start).onPressed != null;
        },
      );
      await tester.tap(find.text(AppStrings.actionCancel));
      await settle(tester);
    }

    Future<void> read(WidgetTester tester) => real(
      tester,
      until: () =>
          find.byType(EpubPane).evaluate().isNotEmpty &&
          tester.state<EpubPaneState>(find.byType(EpubPane)).document != null,
    );

    testWidgets('with a library open, a later launch’s book outside it is '
        'read on its own, and its file stays', (tester) async {
      await pumpBooks(tester);
      await openLibrary(tester, filePicker);
      final book = dune();

      await launch(tester, book.path);
      await read(tester);
      expect(reading, findsOne);
      expect(dialog, findsNothing);
      expect(window.showCalls, 1);
      final pane = tester.widget<EpubPane>(find.byType(EpubPane));
      expect(pane.outside, isNotNull, reason: 'its place is the device’s');
      expect(pane.positions, isNull);
      expect(book.existsSync(), isTrue);
      expect(addToLibrary, findsOne, reason: 'a library to add it to');
    });

    testWidgets('with the library’s readers off, it is read but not '
        'offered to that library, which would not read it', (tester) async {
      await pumpBooks(tester);
      await openLibrary(tester, filePicker);
      await controller.setFeatures(
        const Features().withSwitch(LibraryFeature.readers, on: false),
      );
      final book = dune();

      await launch(tester, book.path);
      await read(tester);
      expect(reading, findsOne);
      expect(addToLibrary, findsNothing);
    });

    testWidgets('and there it can be converted into notes: the screen goes '
        'and the question is asked', (tester) async {
      await pumpBooks(tester);
      await openLibrary(tester, filePicker);
      final book = dune();
      await launch(tester, book.path);
      await read(tester);

      await tester.tap(find.byKey(const Key('epub-more-button')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('epub-book-convert')));
      await settle(tester);
      expect(reading, findsNothing);
      expect(dialog, findsOne);
      await closeDialog(tester);
      expect(book.existsSync(), isTrue);
    });

    testWidgets('with a library open, a later launch’s book inside it opens '
        'in the library’s own pane', (tester) async {
      await pumpBooks(tester);
      await openLibrary(tester, filePicker);

      await launch(tester, '${controller.root}/Dune.epub');
      expect(reading, findsNothing);
      expect(dialog, findsNothing);
      final pane = tester.widget<EpubPane>(find.byType(EpubPane));
      expect(pane.path, endsWith('Dune.epub'));
      expect(pane.outside, isNull);
      expect(pane.positions, isNotNull, reason: 'a book of the library');
    });

    testWidgets('with no library, a later launch’s book is read on its '
        'own', (tester) async {
      await pumpBooks(tester);
      await launch(tester, dune().path);
      await read(tester);
      expect(reading, findsOne);
      expect(needsLibrary, findsNothing);
      await tester.tap(find.byKey(const Key('epub-more-button')));
      await settle(tester);
      expect(
        tester
            .widget<ListTile>(find.byKey(const Key('epub-book-convert')))
            .enabled,
        isFalse,
        reason: 'no library to convert into',
      );
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);
      expect(addToLibrary, findsNothing, reason: 'none to add it to');
      await tester.tap(
        find.descendant(of: reading, matching: find.byType(BackButton)),
      );
      await settle(tester);
      expect(reading, findsNothing);
      expect(find.byKey(const Key('open-outside-file')), findsOne);
    });

    testWidgets('started with a book and no library to resume, it is read '
        'on its own', (tester) async {
      await pumpBooks(tester, startedWith: dune().path);
      await read(tester);
      expect(reading, findsOne);
      expect(needsLibrary, findsNothing);
    });

    testWidgets('started with a book while the last library resumes, the '
        'shell reads it', (tester) async {
      controller = FakeLibrarySession(resumePath: '/fake/library');
      await pumpBooks(tester, startedWith: dune().path);
      await read(tester);
      expect(reading, findsOne);
      expect(dialog, findsNothing);
      await tester.tap(find.byKey(const Key('epub-more-button')));
      await settle(tester);
      expect(
        tester
            .widget<ListTile>(find.byKey(const Key('epub-book-convert')))
            .enabled,
        isTrue,
        reason: 'a library to convert into',
      );
      await tester.tapAt(const Offset(10, 10));
      await settle(tester);
    });

    testWidgets('a book another app opened Niman with, and no library: read '
        'on its own, its copy deleted when it is closed', (tester) async {
      await pumpBooks(tester);
      final copy = dune();

      requests.openBook((path: copy.path, name: 'Dune.epub', consume: true));
      await settle(tester);
      await read(tester);
      expect(reading, findsOne);
      expect(find.text('Dune'), findsWidgets, reason: 'named as it was sent');
      expect(copy.existsSync(), isTrue);

      await tester.tap(
        find.descendant(of: reading, matching: find.byType(BackButton)),
      );
      await settle(tester);
      for (var i = 0; i < 20 && copy.existsSync(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
      }
      expect(copy.existsSync(), isFalse);
    });

    testWidgets('with a library open it can be converted, and the copy goes '
        'with the conversion, not before', (tester) async {
      await pumpBooks(tester);
      await openLibrary(tester, filePicker);
      final copy = dune();

      requests.openBook((path: copy.path, name: 'Dune.epub', consume: true));
      await settle(tester);
      await read(tester);
      await tester.tap(find.byKey(const Key('epub-more-button')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('epub-book-convert')));
      await settle(tester);
      expect(dialog, findsOne);
      expect(copy.existsSync(), isTrue, reason: 'the dialog reads it');

      await closeDialog(tester);
      for (var i = 0; i < 20 && copy.existsSync(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
      }
      expect(copy.existsSync(), isFalse, reason: 'deleted once, after');
    });

    testWidgets('a book dropped on a library is offered for conversion, as '
        'ever', (tester) async {
      await pumpBooks(tester);
      await openLibrary(tester, filePicker);
      final book = dune();

      requests.openFolder(book.path);
      await settle(tester);
      expect(dialog, findsOne);
      expect(reading, findsNothing);
      await closeDialog(tester);
      expect(book.existsSync(), isTrue);
    });

    testWidgets('a book dropped with no library is read on its own', (
      tester,
    ) async {
      await pumpBooks(tester);

      requests.openFolder(dune().path);
      await settle(tester);
      await read(tester);
      expect(reading, findsOne);
      expect(needsLibrary, findsNothing);
    });
  });

  // The routing only: the outside screen's own pane for a comic is another
  // phase's (#1420), so what is asked of it is what these look at.
  group('a comic (#1420)', () {
    late Directory dir;
    late LaunchRequests requests;
    late OutsideBook outsideBook;
    setUp(
      () => dir = Directory.systemTemp.createTempSync('niman_launch_comic'),
    );
    tearDown(() => dir.deleteSync(recursive: true));

    String comic([String name = 'Saga.cbz']) {
      final file = File(p.join(dir.path, name))..writeAsBytesSync([0x50, 0x4b]);
      return file.path;
    }

    Future<void> pumpComics(WidgetTester tester, {String? startedWith}) async {
      requests = LaunchRequests(file: startedWith, later: later.stream);
      outsideBook = OutsideBook(
        places: OutsideBooks(() async => dir.path),
        cacheDir: () async => p.join(dir.path, 'cache'),
      );
      setSurfaceSize(tester, const Size(1400, 900));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            librarySessionProvider.overrideWithValue(controller),
            // The machine's search for a print engine is real I/O.
            pdfEngineProvider.overrideWith((ref) => null),
            todoSourceFactoryProvider.overrideWithValue(
              (_) => FakeTodoSource(),
            ),
            windowControllerProvider.overrideWithValue(window),
            launchRequestsProvider.overrideWithValue(requests),
            outsideBookProvider.overrideWithValue(outsideBook),
          ],
          child: const NimanApp(),
        ),
      );
      await settle(tester);
    }

    final dialog = find.byKey(const Key('convert-dialog'));

    testWidgets('with no library, a later launch’s comic is read on its '
        'own, with nothing to convert it into or add it to', (tester) async {
      await pumpComics(tester);
      final path = comic();

      later.add(LaunchArgs(openPath: path));
      await settle(tester);

      expect(outsideBook.current?.path, path);
      expect(outsideBook.current?.onConvert, isNull);
      expect(outsideBook.current?.onAddToLibrary, isNull);
      expect(find.byKey(const Key('open-outside-file')), findsNothing);
      expect(File(path).existsSync(), isTrue, reason: 'the user’s own file');
    });

    testWidgets('with a library open, a comic outside it is read, and may be '
        'added to the library, but never converted', (tester) async {
      await pumpComics(tester);
      await openLibrary(tester, filePicker);
      final path = comic('Saga.CBR');

      later.add(LaunchArgs(openPath: path));
      await settle(tester);

      expect(outsideBook.current?.path, path);
      expect(outsideBook.current?.onConvert, isNull);
      expect(outsideBook.current?.onAddToLibrary, isNotNull);
      expect(dialog, findsNothing);
      expect(window.showCalls, 1);
    });

    testWidgets('one dropped on an open library is read, not offered for '
        'conversion', (tester) async {
      await pumpComics(tester);
      await openLibrary(tester, filePicker);
      final path = comic('Akira.cb7');

      // What a drop does with it (`sortDrop` puts it with the files).
      requests.openFile(path);
      await settle(tester);

      expect(outsideBook.current?.path, path);
      expect(outsideBook.current?.onConvert, isNull);
      expect(dialog, findsNothing);
    });

    testWidgets('started with a comic and no library to resume, it is read '
        'on its own', (tester) async {
      await pumpComics(tester, startedWith: comic('Saga.cbt'));
      expect(outsideBook.current?.path, endsWith('Saga.cbt'));
      expect(outsideBook.current?.onAddToLibrary, isNull);
    });
  });
}
