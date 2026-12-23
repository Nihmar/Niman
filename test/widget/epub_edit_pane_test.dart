// A book of a library is edited in its pane (#1535): the command in the
// book's sheet, greyed with its reason where the book cannot be edited, the
// editor over the reader with Read | Edit, Edit from here and the caret's
// place, the locked blocks, several chapters, and the draft across a restart.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/draft/epub_drafts.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/reading/outside_books.dart';
import 'package:niman/src/reading/outside_place.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/ui/epub_edit/epub_edit_host.dart';
import 'package:niman/src/ui/epub_edit/epub_editor.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/epub_pane_closing.dart';

/// A few frames, in place of `pumpAndSettle`: the editor's caret blinks for
/// ever, and a frame is always scheduled.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late Directory dir;
  late Directory device;
  final engine = ReadAloudEngine.platform;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('niman_epub_edit_');
    device = Directory.systemTemp.createTempSync('niman_epub_device_');
    ReadAloudEngine.platform = null;
  });
  tearDown(() {
    dir.deleteSync(recursive: true);
    device.deleteSync(recursive: true);
    EpubLooks.reset();
    ReadAloudEngine.platform = engine;
  });

  File book({Map<String, List<int>> files = const {}}) => writeTestEpub(
    p.join(dir.path, 'novel.epub'),
    files: files,
    nav:
        '<ol><li><a href="one.xhtml">Chapter one</a></li>'
        '<li><a href="two.xhtml">Chapter two</a></li></ol>',
    chapters: [
      (
        path: 'one.xhtml',
        body:
            '<h1>Chapter one</h1><p>It begins here.</p>'
            '<p>A <math xmlns="http://www.w3.org/1998/Math/MathML">'
            '<mi>x</mi></math> formula stays.</p>'
            '<p>It goes on and on.</p>',
      ),
      (path: 'two.xhtml', body: '<h1>Chapter two</h1><p>Second story.</p>'),
    ],
  );

  Widget pane(String path, {OutsidePlace? outside, bool library = true}) =>
      MaterialApp(
        home: Scaffold(
          body: EpubPane(
            key: const ValueKey('pane'),
            path: path,
            cacheDir: () async => p.join(dir.path, 'cache'),
            positions: library ? ReadingPositions(dir.path) : null,
            outside: outside,
            drafts: EpubDrafts(() async => device.path),
          ),
        ),
      );

  /// Real time: the book is read, checked and its draft read on isolates,
  /// and what they answer is handled by the next frame. It waits for as long
  /// as that takes, the test's own time limit its only end.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    while (!done()) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
    await settle(tester);
  }

  /// The draft files this device holds.
  List<FileSystemEntity> kept() {
    final folder = Directory(p.join(device.path, EpubDrafts.folderName));
    return folder.existsSync() ? folder.listSync() : const [];
  }

  EpubPaneState paneState(WidgetTester tester) =>
      tester.state<EpubPaneState>(find.byType(EpubPane));

  Future<EpubPaneState> open(
    WidgetTester tester,
    String path, {
    OutsidePlace? outside,
    bool library = true,
  }) async {
    await tester.runAsync(
      () => tester.pumpWidget(pane(path, outside: outside, library: library)),
    );
    final state = paneState(tester);
    await until(
      tester,
      () =>
          state.document != null &&
          state.edit.command.reason != AppStrings.epubEditChecking,
    );
    return state;
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('epub-more-button')));
    await settle(tester);
  }

  Future<EpubEditorState> editor(WidgetTester tester) async {
    await until(
      tester,
      () =>
          tester.any(find.byType(EpubEditor)) &&
          tester.state<EpubEditorState>(find.byType(EpubEditor)).editing !=
              null,
    );
    return tester.state<EpubEditorState>(find.byType(EpubEditor));
  }

  Future<EpubEditorState> startEditing(WidgetTester tester) async {
    await openSheet(tester);
    await tester.tap(find.byKey(const Key('epub-book-edit')));
    await settle(tester);
    return await editor(tester);
  }

  group('the command', () {
    testEpubPane('a signed book keeps it greyed, with the reason', (
      tester,
    ) async {
      final file = book(
        files: {
          'META-INF/signatures.xml': const [1, 2],
        },
      );
      await open(tester, file.path);
      await openSheet(tester);
      final tile = tester.widget<ListTile>(
        find.byKey(const Key('epub-book-edit')),
      );
      expect(tile.enabled, isFalse);
      expect(find.text(AppStrings.epubEditAction), findsOneWidget);
      expect(find.text(AppStrings.epubEditSigned), findsOneWidget);
    });

    testEpubPane('what is not of its text can be changed until the text is', (
      tester,
    ) async {
      final state = await open(tester, book().path);
      expect(state.edit.rewriteOf(null), isNull);
      expect(state.edit.rewriteOf((_) {})!.run, isNotNull);
      final at = await startEditing(tester);
      expect(state.edit.rewriteBar, AppStrings.epubRewriteUnsaved);
      at.editing!.surface.replaceRange(0, 0, 'Prologue. ');
      await tester.tap(find.text(AppStrings.noteModeRead));
      await until(tester, () => state.edit.session?.hasChanges ?? false);
      // Read again, it has a draft, which is of the file as it is.
      final command = state.edit.rewriteOf((_) {})!;
      expect(command.run, isNull);
      expect(command.reason, AppStrings.epubRewriteUnsaved);
      unawaited(state.edit.discard());
      await until(tester, () => state.edit.rewriteBar == null);
    });

    testEpubPane('a signed book takes no change of its details either', (
      tester,
    ) async {
      final file = book(
        files: {
          'META-INF/signatures.xml': const [1, 2],
        },
      );
      final state = await open(tester, file.path);
      expect(state.edit.rewriteBar, AppStrings.epubEditSigned);
    });

    testEpubPane('a protected book says so', (tester) async {
      final file = book(
        files: {
          'META-INF/rights.xml': const [1],
        },
      );
      await open(tester, file.path);
      await openSheet(tester);
      expect(find.text(AppStrings.epubEditProtected), findsOneWidget);
    });

    testEpubPane('a book from outside any library says to add it first', (
      tester,
    ) async {
      final file = book();
      final place = OutsidePlace(OutsideBooks(() async => dir.path), 'id:x');
      await tester.runAsync(
        () =>
            tester.pumpWidget(pane(file.path, outside: place, library: false)),
      );
      final state = paneState(tester);
      await until(tester, () => state.document != null);
      await openSheet(tester);
      expect(
        tester
            .widget<ListTile>(find.byKey(const Key('epub-book-edit')))
            .enabled,
        isFalse,
      );
      expect(find.text(AppStrings.epubEditNeedsLibrary), findsOneWidget);
    });

    testEpubPane('a book that can be edited has it pressable', (tester) async {
      final file = book();
      await open(tester, file.path);
      await openSheet(tester);
      expect(
        tester
            .widget<ListTile>(find.byKey(const Key('epub-book-edit')))
            .enabled,
        isTrue,
      );
    });
  });

  group('the editor', () {
    testEpubPane('opens over the book, and Read goes back to it', (
      tester,
    ) async {
      final file = book();
      final state = await open(tester, file.path);
      final reading = state.edit;
      expect(find.byType(EpubEditor), findsNothing);
      await startEditing(tester);
      expect(reading.editing, isTrue);
      expect(find.byKey(const Key('epub-edit-mode')), findsOneWidget);
      expect(find.textContaining('It begins here.'), findsOneWidget);
      // Save is in its place, and greyed until the review comes.
      final save = tester.widget<FilledButton>(
        find.byKey(const Key('epub-edit-save')),
      );
      expect(save.onPressed, isNull);
      await tester.tap(find.text(AppStrings.noteModeRead));
      await settle(tester);
      expect(find.byType(EpubEditor), findsNothing);
      expect(reading.editing, isFalse);
    });

    testEpubPane('Edit from here puts the caret at that place', (tester) async {
      final file = book();
      final state = await open(tester, file.path);
      final markdown = state.document!.markdown.split('\n');
      final line = markdown.indexWhere((l) => l.contains('It goes on'));
      await tester.runAsync(() => state.edit.begin(line: line, column: 6));
      final at = await editor(tester);
      final editing = at.editing!;
      final caret = editing.surface.selection.extent;
      final inChapter = editing.buffer.lineOf(caret);
      expect(editing.buffer.lineAt(inChapter), contains('It goes on'));
      expect(editing.buffer.columnOf(caret), 6);
    });

    testEpubPane('paragraphs added above do not move where it opens', (
      tester,
    ) async {
      final file = book();
      final state = await open(tester, file.path);
      final at = await startEditing(tester);
      at.editing!.surface.replaceRange(0, 0, 'One.\n\nTwo.\n\nThree.\n\n');
      await tester.tap(find.text(AppStrings.noteModeRead));
      await settle(tester);

      final markdown = state.document!.markdown.split('\n');
      final line = markdown.indexWhere((l) => l.contains('It goes on'));
      // The draft's write, still to end, needs the frames to go on.
      unawaited(state.edit.begin(line: line));
      final editing = (await editor(tester)).editing!;
      final caret = editing.surface.selection.extent;
      expect(
        editing.buffer.lineAt(editing.buffer.lineOf(caret)),
        contains('It goes on'),
      );
    });

    testEpubPane('the contents show beside it, and go to a chapter', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(ReaderContents.forget);
      await open(tester, book().path);
      final at = await startEditing(tester);
      await tester.tap(find.byKey(const Key('epub-edit-more')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('epub-edit-contents')));
      await settle(tester);
      expect(find.byKey(const Key('reader-contents')), findsOneWidget);
      await tester.tap(find.byKey(const Key('reader-contents-1')));
      await until(tester, () => at.file.endsWith('two.xhtml'));
      // Beside the text it stays, to go on from.
      expect(find.byKey(const Key('reader-contents')), findsOneWidget);
    });

    testEpubPane('a locked block shows with its lock', (tester) async {
      final file = book();
      await open(tester, file.path);
      final at = await startEditing(tester);
      final editing = at.editing!;
      final line = editing.guard.blocks.single.first;
      expect(editing.lockOf(line), isNotNull);
      expect(find.byIcon(Icons.lock_outline), findsWidgets);
    });

    testEpubPane('leaving puts the reader at the place being written', (
      tester,
    ) async {
      final file = book();
      final state = await open(tester, file.path);
      final markdown = state.document!.markdown.split('\n');
      final line = markdown.indexWhere((l) => l.contains('It goes on'));
      await tester.runAsync(() => state.edit.begin(line: line));
      final at = await editor(tester);
      expect(at.file, endsWith('one.xhtml'));
      await tester.tap(find.text(AppStrings.noteModeRead));
      await settle(tester);
      expect(state.edit.editing, isFalse);
    });

    testEpubPane('a chapter that cannot be opened leaves the one that is', (
      tester,
    ) async {
      final file = book();
      await open(tester, file.path);
      final state = await startEditing(tester);
      final first = state.editing;
      final named = state.file;
      // Another copy of the book came, a sync's: not the one being edited.
      file.writeAsBytesSync([...file.readAsBytesSync(), 0, 0]);
      await tester.tap(find.byKey(const Key('epub-edit-more')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('epub-edit-next')));
      await until(
        tester,
        () => tester.any(find.text(AppStrings.epubEditBookChanged)),
      );
      expect(state.editing, same(first));
      expect(state.file, named);
    });

    testEpubPane('the next chapter opens from the menu, the draft of both', (
      tester,
    ) async {
      final file = book();
      final state = await open(tester, file.path);
      final at = await startEditing(tester);
      at.editing!.surface.replaceRange(0, 0, 'Prologue. ');
      await tester.tap(find.byKey(const Key('epub-edit-more')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('epub-edit-next')));
      await settle(tester);
      await until(
        tester,
        () =>
            tester
                .state<EpubEditorState>(find.byType(EpubEditor))
                .file
                .endsWith('two.xhtml') &&
            tester
                    .state<EpubEditorState>(find.byType(EpubEditor))
                    .editing
                    ?.chapter
                    .file
                    .endsWith('two.xhtml') ==
                true,
      );
      final two = tester.state<EpubEditorState>(find.byType(EpubEditor));
      two.editing!.surface.replaceRange(0, 0, 'Part two. ');
      await until(tester, () => state.edit.session!.changedParagraphs == 2);
      expect(state.edit.session!.changedParagraphs, 2);
    });
  });

  group('Cancel', () {
    /// Writes a paragraph into the chapter and waits for it to be counted.
    Future<EpubEditHost> write(WidgetTester tester, EpubEditorState at) async {
      final host = tester.state<EpubPaneState>(find.byType(EpubPane)).edit;
      at.editing!.surface.replaceRange(0, 0, 'Prologue. ');
      await until(tester, () => host.session!.changedParagraphs == 1);
      return host;
    }

    testEpubPane('with nothing changed it leaves at once', (tester) async {
      await open(tester, book().path);
      await startEditing(tester);
      expect(find.byKey(const Key('epub-edit-cancel')), findsOneWidget);
      await tester.tap(find.byKey(const Key('epub-edit-cancel')));
      await settle(tester);
      expect(find.byKey(const Key('epub-edit-leave')), findsNothing);
      expect(find.byType(EpubEditor), findsNothing);
      expect(kept(), isEmpty);
    });

    testEpubPane('with changes it asks, and Continue goes on editing', (
      tester,
    ) async {
      await open(tester, book().path);
      final at = await startEditing(tester);
      final host = await write(tester, at);
      await tester.tap(find.byKey(const Key('epub-edit-cancel')));
      await settle(tester);
      expect(find.byKey(const Key('epub-edit-leave')), findsOneWidget);
      expect(find.text(AppStrings.epubEditLeaveTitle), findsOneWidget);
      await tester.tap(find.byKey(const Key('epub-edit-leave-stay')));
      await settle(tester);
      expect(find.byKey(const Key('epub-edit-leave')), findsNothing);
      expect(find.byType(EpubEditor), findsOneWidget);
      expect(host.session!.changedParagraphs, 1);
    });

    testEpubPane('Esc on the question goes on editing and discards nothing', (
      tester,
    ) async {
      await open(tester, book().path);
      final at = await startEditing(tester);
      final host = await write(tester, at);
      await tester.tap(find.byKey(const Key('epub-edit-cancel')));
      await settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(find.byKey(const Key('epub-edit-leave')), findsNothing);
      expect(find.byType(EpubEditor), findsOneWidget);
      expect(host.session!.changedParagraphs, 1);
      expect(at.editing!.text, startsWith('Prologue. '));
    });

    testEpubPane('Keep leaves, and the draft stays', (tester) async {
      await open(tester, book().path);
      final at = await startEditing(tester);
      final host = await write(tester, at);
      await tester.tap(find.byKey(const Key('epub-edit-cancel')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('epub-edit-leave-keep')));
      await until(tester, () => !host.editing);
      expect(find.byType(EpubEditor), findsNothing);
      expect(find.text(AppStrings.epubEditStrip(1)), findsOneWidget);
      await until(tester, () => kept().isNotEmpty);
    });

    testEpubPane('Discard leaves, and the draft is gone', (tester) async {
      await open(tester, book().path);
      final at = await startEditing(tester);
      final host = await write(tester, at);
      await until(tester, () => kept().isNotEmpty);
      await tester.tap(find.byKey(const Key('epub-edit-cancel')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('epub-edit-leave-discard')));
      await until(tester, () => !host.editing && kept().isEmpty);
      expect(find.byType(EpubEditor), findsNothing);
      expect(find.byKey(const Key('epub-edit-strip')), findsNothing);
      expect(host.session!.changedParagraphs, 0);
    });

    testEpubPane('Esc in the editor leaves keeping the draft, as ever', (
      tester,
    ) async {
      await open(tester, book().path);
      final at = await startEditing(tester);
      final host = await write(tester, at);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await until(tester, () => !host.editing);
      expect(find.byKey(const Key('epub-edit-leave')), findsNothing);
      expect(find.text(AppStrings.epubEditStrip(1)), findsOneWidget);
    });

    testEpubPane('on a phone the close button is the Cancel', (tester) async {
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await open(tester, book().path);
      await startEditing(tester);
      expect(find.byKey(const Key('epub-edit-cancel')), findsNothing);
      // Nothing changed: it leaves at once.
      await tester.tap(find.byKey(const Key('epub-edit-close')));
      await settle(tester);
      expect(find.byType(EpubEditor), findsNothing);

      final at = await startEditing(tester);
      await write(tester, at);
      await tester.tap(find.byKey(const Key('epub-edit-close')));
      await settle(tester);
      expect(find.byKey(const Key('epub-edit-leave')), findsOneWidget);
      await tester.tap(find.byKey(const Key('epub-edit-leave-stay')));
      await settle(tester);
      expect(find.byType(EpubEditor), findsOneWidget);
    });
  });

  group('the changes', () {
    /// The caret's line, and the file it is in.
    ({String file, String line}) caret(WidgetTester tester) {
      final at = tester.state<EpubEditorState>(find.byType(EpubEditor));
      final editing = at.editing!;
      final line = editing.buffer.lineOf(editing.surface.selection.extent);
      return (file: at.file, line: editing.buffer.lineAt(line));
    }

    /// Taps the button [key], scrolling the toolbar to it first: a phone's
    /// does not hold them all.
    Future<void> press(WidgetTester tester, String key) async {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.tap(find.byKey(Key(key)));
      await settle(tester);
    }

    /// Waits until the caret is in [file], on a line holding [text].
    Future<void> until_(WidgetTester tester, String file, String text) => until(
      tester,
      () =>
          tester.any(find.byType(EpubEditor)) &&
          tester.state<EpubEditorState>(find.byType(EpubEditor)).editing !=
              null &&
          caret(tester).file.endsWith(file) &&
          caret(tester).line.contains(text),
    );

    Future<EpubEditHost> changeTwoChapters(WidgetTester tester) async {
      final host = (await open(tester, book().path)).edit;
      final one = await startEditing(tester);
      final line = one.editing!.buffer.lineAt;
      final goes = [
        for (var i = 0; i < one.editing!.buffer.lineCount; i++) line(i),
      ].indexWhere((l) => l.contains('It goes on'));
      final at = one.editing!.buffer.offsetOfLine(goes);
      one.editing!.surface.replaceRange(at, at, 'Really. ');
      await until(tester, () => host.session!.changedParagraphs == 1);
      await press(tester, 'epub-edit-more');
      await tester.tap(find.byKey(const Key('epub-edit-next')));
      await until(tester, () => one.file.endsWith('two.xhtml'));
      await until(tester, () => one.editing?.chapter.file == one.file);
      final two = one.editing!;
      final story = two.buffer.text.indexOf('Second');
      two.surface.replaceRange(story, story, 'The ');
      await until(tester, () => host.session!.changedParagraphs == 2);
      // Back to the top of chapter one.
      await press(tester, 'epub-edit-more');
      await tester.tap(find.byKey(const Key('epub-edit-previous')));
      await until_(tester, 'one.xhtml', 'Chapter one');
      return host;
    }

    testEpubPane('are greyed, not hidden, while nothing is changed', (
      tester,
    ) async {
      await open(tester, book().path);
      await startEditing(tester);
      for (final key in [
        'epub-edit-previous-change',
        'epub-edit-next-change',
      ]) {
        final button = tester.widget<InkWell>(find.byKey(Key(key)));
        expect(button.onTap, isNull, reason: key);
      }
    });

    testEpubPane('the buttons of the toolbar walk the changes, round', (
      tester,
    ) async {
      await changeTwoChapters(tester);
      await press(tester, 'epub-edit-next-change');
      await until_(tester, 'one.xhtml', 'Really. It goes on');
      await press(tester, 'epub-edit-next-change');
      await until_(tester, 'two.xhtml', 'The Second');
      // Past the last of the book: round to the first.
      await press(tester, 'epub-edit-next-change');
      await until_(tester, 'one.xhtml', 'Really. It goes on');
      await press(tester, 'epub-edit-previous-change');
      await until_(tester, 'two.xhtml', 'The Second');
      await press(tester, 'epub-edit-previous-change');
      await until_(tester, 'one.xhtml', 'Really. It goes on');
    });

    testEpubPane('a roomy bar has them beside what it says of the changes', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(ReaderContents.forget);
      await changeTwoChapters(tester);
      expect(find.byKey(const Key('epub-edit-status')), findsOneWidget);
      expect(find.byType(IconButton), findsWidgets);
      await press(tester, 'epub-edit-next-change');
      await until_(tester, 'one.xhtml', 'Really. It goes on');
      await press(tester, 'epub-edit-next-change');
      await until_(tester, 'two.xhtml', 'The Second');
    });

    testEpubPane('on a phone they are in the toolbar over the keyboard', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await changeTwoChapters(tester);
      await press(tester, 'epub-edit-next-change');
      await until_(tester, 'one.xhtml', 'Really. It goes on');
    });
  });

  group('the draft', () {
    testEpubPane('shows over the book once the editing is left', (
      tester,
    ) async {
      final file = book();
      final state = await open(tester, file.path);
      final at = await startEditing(tester);
      at.editing!.surface.replaceRange(0, 0, 'Prologue. ');
      await tester.tap(find.text(AppStrings.noteModeRead));
      await until(tester, () => state.edit.session!.changedParagraphs == 1);
      expect(find.byKey(const Key('epub-edit-strip')), findsOneWidget);
      expect(find.text(AppStrings.epubEditStrip(1)), findsOneWidget);
    });

    testEpubPane('survives closing the app: the book opens offering to go on', (
      tester,
    ) async {
      final file = book();
      await open(tester, file.path);
      final at = await startEditing(tester);
      at.editing!.surface.replaceRange(0, 0, 'Prologue. ');
      await until(tester, () => kept().isNotEmpty);
      // The app is closed: the pane goes.
      await closeEpubPane(tester);
      final again = await open(tester, file.path);
      await until(
        tester,
        () => (again.edit.session?.changedParagraphs ?? 0) == 1,
      );
      expect(find.text(AppStrings.epubEditStrip(1)), findsOneWidget);
      await tester.tap(find.byKey(const Key('epub-edit-continue')));
      await settle(tester);
      final back = await editor(tester);
      expect(back.editing!.text, startsWith('Prologue. '));
      expect(back.editing!.restored, isTrue);
    });

    testEpubPane('discarded, it is gone', (tester) async {
      final file = book();
      await open(tester, file.path);
      final at = await startEditing(tester);
      at.editing!.surface.replaceRange(0, 0, 'Prologue. ');
      await tester.tap(find.text(AppStrings.noteModeRead));
      await until(tester, () => kept().isNotEmpty);
      await tester.tap(find.byKey(const Key('epub-edit-discard')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('epub-edit-discard-confirm')));
      await until(
        tester,
        () =>
            kept().isEmpty &&
            !tester.any(find.byKey(const Key('epub-edit-strip'))),
      );
      expect(find.byKey(const Key('epub-edit-strip')), findsNothing);
      expect(kept(), isEmpty);
    });
  });
}
