// Saving the text of a book from its pane (#1535): Save opens the review —
// every change, paragraph by paragraph, each undoable, what it does to the
// notes, the trash — and saving puts the new book in its place and the
// reader on it, at the same place. Over a real library and index.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/reading/book_location.dart';
import 'package:niman/src/ui/epub_edit/epub_editor.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_library.dart';
import '../fakes/epub_pane_closing.dart';

/// A few frames, in place of `pumpAndSettle`: the editor's caret blinks for
/// ever.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late EpubTestLibrary lib;
  late StreamController<Set<String>> changes;
  final engine = ReadAloudEngine.platform;

  setUp(() async {
    ReadAloudEngine.platform = null;
    lib = await EpubTestLibrary.make();
    changes = StreamController<Set<String>>.broadcast();
  });
  tearDown(() async {
    await changes.close();
    await lib.dispose();
    EpubLooks.reset();
    ReadAloudEngine.platform = engine;
  });

  /// The draft files this device holds, read off the disk: the store's own
  /// reads wait in a queue the frames of a test have to pump.
  List<FileSystemEntity> kept() {
    final folder = Directory(p.join(lib.device.path, EpubDrafts.folderName));
    return folder.existsSync() ? folder.listSync() : const [];
  }

  /// Lets what is in flight run: real time, a few frames.
  Future<void> quiet(WidgetTester tester) async {
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  Future<void> until(WidgetTester tester, bool Function() done) async {
    while (!done()) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await settle(tester);
  }

  bool Function() editorLoadedOf(WidgetTester tester) =>
      () =>
          tester.any(find.byType(EpubEditor)) &&
          tester.state<EpubEditorState>(find.byType(EpubEditor)).editing !=
              null;

  /// The editor is open on a text that says [part].
  bool Function() editorSaying(WidgetTester tester, String part) =>
      () =>
          editorLoadedOf(tester)() &&
          (tester
                  .state<EpubEditorState>(find.byType(EpubEditor))
                  .editing
                  ?.text
                  .contains(part) ??
              false);

  Future<EpubPaneState> open(WidgetTester tester) async {
    await tester.runAsync(
      () => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: EpubPane(
              path: lib.bookPath,
              cacheDir: () async => p.join(lib.root.path, '.cache'),
              positions: lib.positions,
              drafts: lib.drafts,
              saveSeams: () async => lib.seams,
              fileChanges: changes.stream,
            ),
          ),
        ),
      ),
    );
    final state = tester.state<EpubPaneState>(find.byType(EpubPane));
    await until(
      tester,
      () =>
          state.document != null &&
          state.edit.command.reason != AppStrings.epubEditChecking,
    );
    return state;
  }

  /// Edits two chapters, as a writer does, and opens the review.
  Future<EpubPaneState> reviewing(WidgetTester tester) async {
    final state = await open(tester);
    await tester.tap(find.byKey(const Key('epub-more-button')));
    await settle(tester);
    // On a phone on its side the sheet is longer than the screen.
    await tester.ensureVisible(find.byKey(const Key('epub-book-edit')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('epub-book-edit')));
    await until(
      tester,
      () =>
          tester.any(find.byType(EpubEditor)) &&
          tester.state<EpubEditorState>(find.byType(EpubEditor)).editing !=
              null,
    );
    final one = tester.state<EpubEditorState>(find.byType(EpubEditor)).editing!;
    one.surface.replaceRange(0, 0, 'A brand new opening paragraph.\n\n');
    final session = state.edit.session!;
    final two = await tester.runAsync(() => session.open(epubTestTwo));
    final q = two!.buffer.text.indexOf('quiet');
    two.surface.replaceRange(q, q, 'very ');
    await until(tester, () => session.changedParagraphs == 2);
    await tester.tap(find.byKey(const Key('epub-edit-save')));
    await until(tester, () => tester.any(find.byKey(const Key('review-list'))));
    return state;
  }

  group('the review', () {
    testEpubPane('says every change, paragraph by paragraph', (tester) async {
      await reviewing(tester);
      expect(find.byKey(const Key('review-title')), findsOneWidget);
      expect(find.textContaining('2 paragraphs changed'), findsWidgets);
      expect(
        find.textContaining('A brand new opening paragraph.'),
        findsWidgets,
      );
      expect(
        find.textContaining('Chapter two, the very quiet one.'),
        findsWidgets,
      );
      expect(find.textContaining(AppStrings.epubReviewTrash), findsOneWidget);
      expect(find.byIcon(Icons.undo), findsWidgets);
      final save = tester.widget<FilledButton>(
        find.byKey(const Key('review-save')),
      );
      expect(save.onPressed, isNotNull);
    });

    testEpubPane('undoes one change: the row goes, the editor follows', (
      tester,
    ) async {
      final state = await reviewing(tester);
      final undo = find.byIcon(Icons.undo).evaluate().length;
      await tester.tap(find.byIcon(Icons.undo).last);
      // The row goes once the review is read again.
      await until(
        tester,
        () =>
            find.byIcon(Icons.undo).evaluate().length == undo - 1 &&
            state.edit.session!.changedParagraphs == 1,
      );
      final two = state.edit.session!.chapter(epubTestTwo)!;
      expect(two.text, isNot(contains('very quiet')));
    });

    testEpubPane('fits a phone on its side, its buttons in sight', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(640, 320)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await lib.dispose();
        lib = await EpubTestLibrary.make(trash: false);
      });
      await reviewing(tester);
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const Key('review-save')).hitTestable(),
        findsOneWidget,
      );
    });

    testEpubPane('a copy that came while it was open is taken after it', (
      tester,
    ) async {
      await reviewing(tester);
      await tester.runAsync(() async => lib.makeBook(c: 'Third, rewritten.'));
      changes.add({lib.bookPath});
      await settle(tester);
      await tester.tap(find.byKey(const Key('review-keep-writing')));
      await until(tester, editorSaying(tester, 'Third, rewritten.'));
      expect(editorSaying(tester, 'A brand new opening paragraph.')(), isTrue);
    });

    testEpubPane('with the trash off asks for the way back to be given up', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await lib.dispose();
        lib = await EpubTestLibrary.make(trash: false);
      });
      await reviewing(tester);
      expect(find.textContaining(AppStrings.epubReviewNoTrash), findsOneWidget);
      FilledButton save() =>
          tester.widget<FilledButton>(find.byKey(const Key('review-save')));
      expect(save().onPressed, isNull);
      await tester.tap(find.byKey(const Key('review-no-way-back')));
      await settle(tester);
      expect(save().onPressed, isNotNull);
    });

    testEpubPane('a chapter that cannot be written is shown, Save greyed', (
      tester,
    ) async {
      final state = await open(tester);
      await tester.tap(find.byKey(const Key('epub-more-button')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('epub-book-edit')));
      await until(
        tester,
        () =>
            tester.any(find.byType(EpubEditor)) &&
            tester.state<EpubEditorState>(find.byType(EpubEditor)).editing !=
                null,
      );
      tester
          .state<EpubEditorState>(find.byType(EpubEditor))
          .editing!
          .surface
          .replaceRange(0, 0, '[a]: http://example.com\n\n');
      await until(tester, () => state.edit.session!.changedParagraphs > 0);
      await tester.tap(find.byKey(const Key('epub-edit-save')));
      await until(
        tester,
        () => tester.any(find.text(AppStrings.epubReviewCannot)),
      );
      expect(find.text(AppStrings.epubReviewCannot), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('review-save')))
            .onPressed,
        isNull,
      );
      await tester.tap(find.byKey(const Key('review-goto-$epubTestOne')));
      await settle(tester);
      expect(find.byKey(const Key('review-list')), findsNothing);
      expect(find.byType(EpubEditor), findsOneWidget);
    });
  });

  group('saving', () {
    testEpubPane('puts the new book in place and the reader on it', (
      tester,
    ) async {
      final state = await reviewing(tester);
      final before = File(lib.bookPath).readAsBytesSync();
      await tester.tap(find.byKey(const Key('review-save')));
      await until(tester, () => !tester.any(find.byType(EpubEditor)));
      await until(
        tester,
        () => tester.any(find.textContaining('A brand new opening paragraph.')),
      );
      expect(state.edit.editing, isFalse);
      expect(
        find.textContaining('A brand new opening paragraph.'),
        findsWidgets,
      );
      expect(File(lib.bookPath).readAsBytesSync(), isNot(before));
      expect(kept(), isEmpty);
      // The old book is in the trash.
      expect(
        Directory(p.join(lib.root.path, '.trash'))
            .listSync()
            .any((f) => f.path.endsWith('.epub')),
        isTrue,
      );
    });

    testEpubPane('the reader stays at the paragraph it was at', (tester) async {
      await tester.runAsync(
        () => lib.positions.write(
          epubTestRel,
          const EpubLocation(chapter: epubTestOne, line: 4),
        ),
      );
      await reviewing(tester);
      await tester.tap(find.byKey(const Key('review-save')));
      await until(tester, () => !tester.any(find.byType(EpubEditor)));
      await quiet(tester);
      final left = await tester.runAsync(() => lib.positions.read(epubTestRel));
      // A paragraph and a blank line went in above: line 4 is line 6.
      expect((left! as EpubLocation).line, 6);
    });

    testEpubPane(
      'a book that changed under the edits goes back to the editor',
      (tester) async {
        await reviewing(tester);
        lib
            .makeBook(c: 'Third, rewritten elsewhere.')
            .setLastModifiedSync(
              DateTime.now().add(const Duration(minutes: 3)),
            );
        await tester.tap(find.byKey(const Key('review-save')));
        await until(tester, editorSaying(tester, 'rewritten elsewhere'));
        expect(find.byType(EpubEditor), findsOneWidget);
        // The writer's paragraph is in the editor, on the new book.
        final editing = tester
            .state<EpubEditorState>(find.byType(EpubEditor))
            .editing;
        expect(editing?.text, contains('A brand new opening paragraph.'));
        expect(editing?.text, contains('rewritten elsewhere'));
        expect(kept(), isNotEmpty);
      },
    );
  });

  group('a book changed from outside', () {
    testEpubPane('is read again, where the reader is', (tester) async {
      final state = await open(tester);
      expect(find.textContaining('rewritten by a sync'), findsNothing);
      lib
          .makeBook(c: 'Third, rewritten by a sync.')
          .setLastModifiedSync(DateTime.now().add(const Duration(minutes: 3)));
      changes.add({lib.bookPath});
      await until(
        tester,
        () => tester.any(find.textContaining('rewritten by a sync')),
      );
      expect(find.textContaining('rewritten by a sync'), findsWidgets);
      expect(state.failed, isFalse);
    });

    testEpubPane('an event for a file that did not change leaves the editor', (
      tester,
    ) async {
      await reviewing(tester);
      await tester.tap(find.byKey(const Key('review-keep-writing')));
      await settle(tester);
      final before = tester
          .state<EpubEditorState>(find.byType(EpubEditor))
          .editing;
      // The watcher also tells of the app's own writes, and of a touch.
      changes.add({lib.bookPath});
      await quiet(tester);
      expect(
        tester.state<EpubEditorState>(find.byType(EpubEditor)).editing,
        same(before),
      );
    });

    testEpubPane('while it is edited, the editor goes through the merge', (
      tester,
    ) async {
      await reviewing(tester);
      await tester.tap(
        find.byKey(const Key('review-back')).evaluate().isEmpty
            ? find.byKey(const Key('review-keep-writing'))
            : find.byKey(const Key('review-back')),
      );
      await settle(tester);
      lib
          .makeBook(c: 'Third, rewritten by a sync.')
          .setLastModifiedSync(DateTime.now().add(const Duration(minutes: 3)));
      changes.add({lib.bookPath});
      await until(tester, editorSaying(tester, 'rewritten by a sync'));
      final editing = tester
          .state<EpubEditorState>(find.byType(EpubEditor))
          .editing;
      expect(editing?.text, contains('A brand new opening paragraph.'));
      expect(editing?.text, contains('rewritten by a sync'));
    });
  });
}
