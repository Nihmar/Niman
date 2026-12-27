// Replacing words in the whole book from its pane (#1537): the panel opens
// from the find bar, from the list of hits on a phone and from the editor,
// lists every hit with a tick, and puts the chosen ones in the book's edits,
// which the review then saves. Over a real library and index.
//
// XHTML is written in pieces, and a space between two would be a word
// of the book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/ui/epub_edit/epub_editor.dart';
import 'package:niman/src/ui/epub_edit/replace/epub_replace_controller.dart';
import 'package:niman/src/ui/epub_edit/replace/epub_replace_row.dart';
import 'package:niman/src/ui/epub_find.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/epub_read_aloud_engine.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/epub_library.dart';
import '../fakes/epub_pane_closing.dart';
import '../fakes/zip_inspect.dart';

/// A few frames, in place of `pumpAndSettle`: the editor's caret blinks for
/// ever.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> until(WidgetTester tester, bool Function() done) async {
  final clock = Stopwatch()..start();
  while (!done()) {
    if (clock.elapsed > const Duration(minutes: 1)) fail('it never came');
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 20));
  }
  await settle(tester);
}

Finder key(String name) => find.byKey(Key(name));

void main() {
  late EpubTestLibrary lib;
  final engine = ReadAloudEngine.platform;

  /// Four hits of "quokka" in two chapters, one of them beside a formula: its
  /// paragraph cannot be edited.
  void makeBook({bool signed = false}) => writeTestEpub(
    lib.bookPath,
    files: {
      if (signed) 'META-INF/signatures.xml': const [1, 2],
    },
    nav:
        '<ol><li><a href="ch1.xhtml">The island</a></li>'
        '<li><a href="ch2.xhtml">The mainland</a></li></ol>',
    chapters: [
      (
        path: 'ch1.xhtml',
        body:
            '<p>A quokka is small.</p><p>Nothing here.</p>'
            '<p>The <i>quokka</i> eats grass.</p>',
      ),
      (
        path: 'ch2.xhtml',
        body:
            '<p>No Quokka lives here.</p>'
            '<p>A quokka of <math xmlns="http://www.w3.org/1998/Math/MathML">'
            '<mi>x</mi></math> kilos.</p>',
      ),
    ],
  );

  setUp(() async {
    ReadAloudEngine.platform = null;
    lib = await EpubTestLibrary.make();
    makeBook();
  });
  tearDown(() async {
    await lib.dispose();
    EpubLooks.reset();
    ReadAloudEngine.platform = engine;
  });

  void screen(WidgetTester tester, Size size) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  /// The size of the system's text.
  final textScale = ValueNotifier<double>(1);

  Future<EpubPaneState> open(WidgetTester tester) async {
    await tester.runAsync(
      () => tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => ValueListenableBuilder(
            valueListenable: textScale,
            builder: (context, scale, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            child: child,
          ),
          home: Scaffold(
            body: EpubPane(
              path: lib.bookPath,
              cacheDir: () async => p.join(lib.root.path, '.cache'),
              positions: lib.positions,
              drafts: lib.drafts,
              saveSeams: () async => lib.seams,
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

  EpubReplaceController panel(EpubPaneState state) =>
      state.edit.replace.controller!;

  /// Opens the find bar with Ctrl+F and finds [query].
  Future<void> findWords(WidgetTester tester, String query) async {
    await tester.tap(find.textContaining('Nothing here'));
    await settle(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await settle(tester);
    await tester.enterText(key('reader-find-field'), query);
    await tester.pump(epubFindDelay * 2);
    await until(
      tester,
      () => tester
          .widget<Text>(key('reader-find-status'))
          .data!
          .contains(RegExp(r'/ \d+$')),
    );
  }

  /// Waits for the hits, and for what cannot be edited among them: the
  /// formula's paragraph of the second chapter.
  Future<void> listed(WidgetTester tester, EpubPaneState state) => until(
    tester,
    () => panel(state).hits.length == 4 && panel(state).lockOf(3) != null,
  );

  Future<EpubPaneState> fromFindBar(WidgetTester tester) async {
    screen(tester, const Size(1000, 800));
    final state = await open(tester);
    await findWords(tester, 'quokka');
    await tester.tap(key('reader-find-replace'));
    await listed(tester, state);
    return state;
  }

  EpubEditorState editor(WidgetTester tester) =>
      tester.state<EpubEditorState>(find.byType(EpubEditor));

  Future<void> loaded(WidgetTester tester) => until(
    tester,
    () => tester.any(find.byType(EpubEditor)) && editor(tester).editing != null,
  );

  FilledButton button(WidgetTester tester) =>
      tester.widget<FilledButton>(key('epub-replace-run'));

  group('from the find bar', () {
    testEpubPane('lists every hit of the words found, all ticked', (
      tester,
    ) async {
      final state = await fromFindBar(tester);
      expect(key('epub-replace-panel'), findsOneWidget);
      expect(find.text('4 hits in 2 chapters · 3 chosen'), findsOneWidget);
      expect(find.byType(EpubReplaceRow), findsNWidgets(4));
      expect(find.text('Replace the 3 chosen'), findsOneWidget);
      expect(
        tester.widget<TextField>(key('epub-replace-find')).controller!.text,
        'quokka',
      );
      // The locked one is there, unticked, and says why.
      final locked = tester.widget<EpubReplaceRow>(key('epub-replace-hit-3'));
      expect(locked.chosen, isFalse);
      expect(locked.onChanged, isNull);
      expect(find.textContaining(AppStrings.epubLockFormula), findsOneWidget);
      expect(state.edit.session, isNull, reason: 'nothing changed yet');
    });

    testEpubPane('a row says what it becomes, and its tick', (tester) async {
      final handle = tester.ensureSemantics();
      final state = await fromFindBar(tester);
      await tester.enterText(key('epub-replace-with'), 'wombat');
      await tester.pump();
      expect(
        tester.getSemantics(key('epub-replace-hit-0')),
        matchesSemantics(
          label: 'The island\nA quokka is small.\n“quokka” becomes “wombat”',
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(state.edit.replace.controller, isNotNull);
      handle.dispose();
    });

    testEpubPane('a tick taken off stays off while the new words change, and '
        'comes back with new words to find', (tester) async {
      final state = await fromFindBar(tester);
      await tester.tap(key('epub-replace-hit-0'));
      await tester.pump();
      expect(find.text('4 hits in 2 chapters · 2 chosen'), findsOneWidget);
      await tester.enterText(key('epub-replace-with'), 'wombat');
      await tester.pump();
      expect(panel(state).isChosen(0), isFalse);

      await tester.tap(key('epub-replace-all'));
      await tester.pump();
      expect(panel(state).chosen, 3);
      await tester.tap(key('epub-replace-all'));
      await tester.pump();
      expect(panel(state).chosen, 0);
      expect(button(tester).onPressed, isNull);

      await tester.enterText(key('epub-replace-find'), 'here');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await until(tester, () => !panel(state).searching);
      expect(find.text('2 hits in 2 chapters · 2 chosen'), findsOneWidget);
    });

    testEpubPane('the case and whole words narrow the hits', (tester) async {
      final state = await fromFindBar(tester);
      await tester.tap(key('epub-replace-case'));
      await until(tester, () => !panel(state).searching);
      expect(panel(state).hits.length, 3);
      await tester.enterText(key('epub-replace-find'), 'quokk');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await until(tester, () => !panel(state).searching);
      expect(panel(state).hits.length, 3);
      await tester.tap(key('epub-replace-word'));
      await until(tester, () => !panel(state).searching);
      expect(find.text(AppStrings.searchNoMatches), findsWidgets);
      expect(button(tester).onPressed, isNull);
    });

    testEpubPane('Esc closes it, nothing changed, the words still found', (
      tester,
    ) async {
      final state = await fromFindBar(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(key('epub-replace-panel'), findsNothing);
      expect(key('reader-find-field'), findsOneWidget);
      expect(state.edit.session, isNull);
      expect(state.edit.editing, isFalse);
    });

    testEpubPane('a book that cannot be edited has it greyed, with why', (
      tester,
    ) async {
      screen(tester, const Size(1000, 800));
      makeBook(signed: true);
      await open(tester);
      await findWords(tester, 'quokka');
      final replace = tester.widget<IconButton>(key('reader-find-replace'));
      expect(replace.onPressed, isNull);
      expect(replace.tooltip, AppStrings.epubEditSigned);
    });

    testEpubPane('Ctrl+H opens it on nothing to find', (tester) async {
      screen(tester, const Size(1000, 800));
      final state = await open(tester);
      await tester.tap(find.textContaining('Nothing here'));
      await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
      await settle(tester);
      expect(key('epub-replace-panel'), findsOneWidget);
      expect(panel(state).query, isEmpty);
      expect(button(tester).onPressed, isNull);
    });
  });

  group('replacing', () {
    testEpubPane('opens the editor on the first one, one undo a chapter, and '
        'saves with the review', (tester) async {
      final state = await fromFindBar(tester);
      final before = File(lib.bookPath).readAsBytesSync();
      await tester.tap(key('epub-replace-hit-0'));
      await tester.enterText(key('epub-replace-with'), 'wombat');
      await tester.pump();
      await tester.tap(key('epub-replace-run'));
      await loaded(tester);
      expect(key('epub-replace-panel'), findsNothing);
      expect(find.text('Replaced: 2.'), findsOneWidget);
      expect(editor(tester).file, epubTestOne);
      final session = state.edit.session!;
      expect(session.chapter(epubTestOne)!.text, contains('*wombat* eats'));
      expect(session.chapter(epubTestOne)!.text, contains('A quokka is'));
      expect(session.chapter(epubTestTwo)!.text, contains('No wombat lives'));
      expect(session.chapter(epubTestTwo)!.text, contains('A quokka of'));
      expect(File(lib.bookPath).readAsBytesSync(), before);

      await tester.tap(key('epub-edit-save'));
      await until(tester, () => tester.any(key('review-list')));
      expect(find.textContaining('2 paragraphs changed'), findsWidgets);
      await tester.tap(key('review-save'));
      await until(tester, () => !tester.any(find.byType(EpubEditor)));

      final contents = ZipInspection.read(lib.bookPath).contents;
      String saved(String file) => utf8.decode(contents[file]!);
      expect(saved(epubTestOne), contains('<i>wombat</i> eats grass.'));
      expect(saved(epubTestOne), contains('A quokka is small.'));
      expect(saved(epubTestTwo), contains('No wombat lives here.'));
      final trashed = Directory(p.join(lib.root.path, '.trash'))
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.epub'))
          .toList();
      expect(trashed, hasLength(1));
      expect(trashed.single.readAsBytesSync(), before);
    });

    testEpubPane('what cannot be replaced is said, and the panel stays', (
      tester,
    ) async {
      final state = await fromFindBar(tester);
      // The whole of a paragraph, to nothing.
      await tester.enterText(key('epub-replace-find'), 'Nothing here.');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await until(
        tester,
        () => !panel(state).searching && panel(state).hits.length == 1,
      );
      await tester.tap(key('epub-replace-run'));
      await until(tester, () => panel(state).message != null);
      expect(
        panel(state).message,
        'Not replaced: 1 (nothing would be left of the paragraph)',
      );
      expect(key('epub-replace-message'), findsOneWidget);
      expect(state.edit.editing, isFalse);
      expect(state.edit.session!.editing, isFalse);
      expect(state.edit.session!.hasChanges, isFalse);
    });

    testEpubPane('a book that changed on disk is read again and says so', (
      tester,
    ) async {
      final state = await fromFindBar(tester);
      File(lib.bookPath)
          .setLastModifiedSync(DateTime.now().add(const Duration(minutes: 3)));
      await tester.tap(key('epub-replace-run'));
      await until(
        tester,
        () =>
            panel(state).message == AppStrings.epubEditBookChanged &&
            !panel(state).searching &&
            panel(state).canReplace,
      );
      expect(panel(state).hits.length, 4);
      expect(state.edit.editing, isFalse);
    });
  });

  group('from the editor', () {
    testEpubPane(
      'searches the text as it is edited, and stays in its chapter',
      (tester) async {
        screen(tester, const Size(1400, 900));
        final state = await open(tester);
        unawaited(state.edit.begin());
        await loaded(tester);
        await tester.runAsync(() => state.edit.session!.open(epubTestTwo));
        await tester.tap(key('epub-edit-more'));
        await settle(tester);
        await tester.tap(key('epub-edit-replace-book'));
        await settle(tester);
        await tester.enterText(key('epub-replace-find'), 'quokka');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await listed(tester, state);

        // A word written meanwhile is a hit too, the tick taken off kept.
        await tester.tap(key('epub-replace-hit-1'));
        await tester.pump();
        editor(tester).editing!.surface.replaceRange(0, 0, 'My quokka. ');
        await until(
          tester,
          () => panel(state).hits.length == 5 && !panel(state).searching,
        );
        expect(panel(state).isChosen(2), isFalse);
        expect(panel(state).isChosen(0), isTrue);

        await tester.enterText(key('epub-replace-with'), 'wombat');
        await tester.pump();
        await tester.tap(key('epub-replace-run'));
        await until(tester, () => state.edit.replace.controller == null);
        expect(editor(tester).file, epubTestOne);
        final editing = editor(tester).editing!;
        expect(editing.text, startsWith('My wombat. A wombat is small.'));
        expect(editing.text, contains('*quokka*'));
        // One step takes the chapter's back.
        editing.surface.undo();
        await tester.pump();
        expect(editing.text, startsWith('My quokka. A quokka is small.'));
      },
    );
  });

  testEpubPane('a book written just before it is opened is the same book', (
    tester,
  ) async {
    // A time to come stands for a file so new that its time alone does not
    // say whether it was written again.
    File(lib.bookPath)
        .setLastModifiedSync(DateTime.now().add(const Duration(hours: 1)));
    final state = await fromFindBar(tester);
    await tester.enterText(key('epub-replace-with'), 'wombat');
    await tester.pump();
    await tester.tap(key('epub-replace-run'));
    await until(
      tester,
      () => state.edit.editing || panel(state).message != null,
    );
    expect(state.edit.replace.controller?.message, isNull);
    await loaded(tester);
    expect(
      state.edit.session!.chapter(epubTestOne)!.text,
      contains('A wombat is small.'),
    );
  });

  group('on a phone', () {
    testEpubPane('is a page from the list of hits, large text and all', (
      tester,
    ) async {
      screen(tester, const Size(360, 740));
      final state = await open(tester);
      await findWords(tester, 'quokka');
      expect(key('reader-find-replace'), findsNothing);
      await tester.tap(key('reader-find-list'));
      await settle(tester);
      await tester.tap(key('reader-find-replace'));
      await listed(tester, state);
      expect(key('epub-find-results'), findsNothing);
      expect(key('epub-replace-panel'), findsNothing);
      expect(key('epub-replace-run').hitTestable(), findsOneWidget);
      await tester.enterText(key('epub-replace-with'), 'wombat');
      textScale.value = 2;
      addTearDown(() => textScale.value = 1);
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(key('epub-replace-run').hitTestable(), findsOneWidget);
      textScale.value = 1;
      await tester.pump();
      await tester.tap(key('epub-replace-run'));
      await loaded(tester);
      expect(key('epub-replace-run'), findsNothing);
      expect(
        state.edit.session!.chapter(epubTestOne)!.text,
        contains('A wombat is small.'),
      );
    });

    testEpubPane('the close button gives the book back', (tester) async {
      screen(tester, const Size(360, 740));
      final state = await open(tester);
      await findWords(tester, 'quokka');
      await tester.tap(key('reader-find-list'));
      await settle(tester);
      await tester.tap(key('reader-find-replace'));
      await listed(tester, state);
      await tester.tap(key('epub-replace-close'));
      await until(tester, () => state.edit.replace.controller == null);
      expect(key('epub-replace-run'), findsNothing);
      expect(key('reader-find-field'), findsOneWidget);
    });
  });
}
