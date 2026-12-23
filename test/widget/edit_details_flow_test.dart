// Editing what a book of the library says of itself (the Shelf's page): the
// form, what it takes and what it offers, and what is written into the book,
// over a real library and its index.
//
// XML is written in pieces, and a space between two would be text of the
// book: its literals run on without one.
// ignore_for_file: missing_whitespace_between_adjacent_strings
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/details/epub_details.dart';
import 'package:niman/src/epub/details/epub_details_read.dart';
import 'package:niman/src/epub/draft/epub_draft.dart';
import 'package:niman/src/library/library_preferences.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/shelf/book_kind.dart';
import 'package:niman/src/shelf/library_shelf.dart';
import 'package:niman/src/shelf/shelf_book.dart';
import 'package:niman/src/ui/shelf/details/edit_details_flow.dart';
import 'package:niman/src/ui/shelf/rewrite/open_book_rewrite.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../fakes/epub_library.dart';

final class _Preferences implements LibraryPreferences {
  const new(this.shelf);

  @override
  final LibraryShelf shelf;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// What the flow asks of a session: the library's folder, its operations and
/// what its books have.
final class _Session implements LibrarySession {
  const new(this._library, this.librarySettings);

  final EpubTestLibrary _library;

  @override
  final LibraryPreferences librarySettings;

  @override
  String? get root => _library.root.path;

  @override
  NoteOperations? get ops => _library.ops;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const String _metadata =
    '<dc:identifier id="uid">urn:isbn:9788807900000</dc:identifier>\n'
    '<dc:creator id="a">Italo Svevo</dc:creator>\n'
    '<meta refines="#a" property="file-as">Svevo, Italo</meta>\n'
    '<dc:creator id="b">Livia Veneziani</dc:creator>\n'
    '<dc:publisher>Cappelli</dc:publisher>\n'
    '<dc:date>1923-05-01</dc:date>\n'
    '<dc:language>en</dc:language>\n'
    '<dc:subject>Novel</dc:subject>\n'
    '<dc:subject>Trieste, city</dc:subject>\n';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late EpubTestLibrary lib;

  Finder key(String name) => find.byKey(Key(name));
  final save = key('details-save');
  final error = key('details-error');

  /// Turns both event loops until [done]; what happened is awaited, no time.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    final deadline = DateTime.now().add(const Duration(seconds: 60));
    while (!done()) {
      if (DateTime.now().isAfter(deadline)) fail('it never came');
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  void write(String name, String title, String metadata) => writeTestEpub(
    p.join(lib.root.path, 'Books', name),
    chapters: [(path: 'ch1.xhtml', body: '<p>$title.</p>')],
    title: title,
    metadata: metadata,
  );

  /// The form of a book that says [metadata], in a library with two more.
  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(1000, 900),
    double textScale = 1,
    double keyboard = 0,
    BookKind kind = BookKind.epub,
    String metadata = _metadata,
    bool fromReader = false,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..viewInsets = FakeViewPadding(bottom: keyboard);
    addTearDown(tester.view.reset);
    late LibraryShelf shelf;
    await tester.runAsync(() async {
      lib = await EpubTestLibrary.make();
      write('Dune.epub', 'Zeno', metadata);
      write(
        'Love.epub',
        'Love',
        '<dc:creator id="g">Gabriel García Márquez</dc:creator>'
            '<meta refines="#g" property="file-as">García Márquez, Gabriel'
            '</meta><dc:publisher>Mondadori</dc:publisher>'
            '<meta name="calibre:series" content="Macondo Saga"/>',
      );
      write(
        'Wind.epub',
        'Wind',
        '<dc:publisher>Mondo</dc:publisher>'
            '<meta name="calibre:series" content="Macondo Nights"/>',
      );
      await lib.indexer.fullScan(lib.root.path);
      shelf = LibraryShelf(
        root: lib.root.path,
        db: lib.db,
        indexChanges: const Stream.empty(),
      );
      await shelf.want();
      final deadline = DateTime.now().add(const Duration(seconds: 60));
      while ((await shelf.queries.series()).length < 2 ||
          (await shelf.queries.publishers()).length < 2) {
        if (DateTime.now().isAfter(deadline)) fail('the books were never read');
        await Future<void>.delayed(Duration.zero);
      }
    });
    addTearDown(
      () => tester.runAsync(() async {
        shelf.dispose();
        await lib.dispose();
      }),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => unawaited(
                fromReader
                    ? rewriteOpenBook(
                        context,
                        session: _Session(lib, _Preferences(shelf)),
                        path: lib.bookPath,
                        what: BookRewrite.details,
                        drafts: lib.drafts,
                      )
                    : showEditDetailsFlow(
                        context,
                        session: _Session(lib, _Preferences(shelf)),
                        book: ShelfBook(
                          id: 1,
                          path: epubTestRel,
                          kind: kind,
                          title: 'Zeno',
                        ),
                        drafts: lib.drafts,
                      ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    if (kind == BookKind.epub) {
      await until(
        tester,
        () =>
            key('details-title').evaluate().isNotEmpty ||
            error.evaluate().isNotEmpty,
      );
    }
    await tester.pumpAndSettle();
  }

  bool canSave(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(save).enabled;

  String typed(WidgetTester tester, String field) =>
      tester.widget<TextField>(key('details-$field')).controller!.text;

  Future<void> type(WidgetTester tester, String field, String text) async {
    await tester.ensureVisible(key('details-$field'));
    await tester.enterText(key('details-$field'), text);
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String name) async {
    await tester.ensureVisible(key(name));
    await tester.pumpAndSettle();
    await tester.tap(key(name));
    await tester.pumpAndSettle();
  }

  /// Chooses [entry] of the menu of the author at [place].
  Future<void> author(WidgetTester tester, int place, String entry) async {
    await tap(tester, 'details-author-$place-menu');
    await tap(tester, 'details-author-$entry');
  }

  Future<EpubDetails> inBook(WidgetTester tester) async => (await tester
      .runAsync(() => Future.sync(() => readEpubDetailsNow(lib.bookPath))))!;

  /// Saves, and what the book says then.
  Future<EpubDetails> saved(WidgetTester tester) async {
    await tester.tap(save);
    await until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    expect(key('details-title'), findsNothing);
    return await inBook(tester);
  }

  testWidgets('shows what the book says, and writes what changed', (
    tester,
  ) async {
    await open(tester);
    expect(key('edit-details-dialog'), findsOneWidget);
    expect(typed(tester, 'title'), 'Zeno');
    expect(typed(tester, 'author-0'), 'Italo Svevo');
    expect(typed(tester, 'author-1'), 'Livia Veneziani');
    expect(typed(tester, 'year'), '1923');
    expect(typed(tester, 'publisher'), 'Cappelli');
    expect(typed(tester, 'language'), 'en');
    expect(find.text('English'), findsOneWidget);
    expect(find.text('ISBN 9788807900000'), findsOneWidget);
    expect(find.text(AppStrings.epubReviewTrash), findsOneWidget);
    expect(canSave(tester), isFalse);

    // Changed back is not changed.
    await type(tester, 'title', 'Zeno.');
    expect(canSave(tester), isTrue);
    await type(tester, 'title', 'Zeno');
    expect(canSave(tester), isFalse);

    await type(tester, 'title', "Zeno's Conscience");
    await type(tester, 'series', 'Triestine');
    await type(tester, 'number', '2,5');
    await type(tester, 'year', '1930');
    await type(tester, 'language', 'Italiano');
    await type(tester, 'description', 'He quits smoking.\nAgain.');
    final book = await saved(tester);
    expect(find.text(AppStrings.epubDetailsSavedTrash), findsOneWidget);
    expect(book.title, "Zeno's Conscience");
    expect(book.authors.map((a) => a.name), ['Italo Svevo', 'Livia Veneziani']);
    expect(book.authors.first.fileAs, 'Svevo, Italo');
    expect((book.series, book.seriesIndex), ('Triestine', '2.5'));
    expect(book.year, 1930);
    expect(book.publisher, 'Cappelli');
    expect(book.language, 'it');
    expect(book.description, 'He quits smoking.\nAgain.');
  });

  testWidgets('shows what identifies a book without an ISBN', (tester) async {
    await open(
      tester,
      metadata: '<dc:identifier id="uid">urn:uuid:1f-2e</dc:identifier>',
    );
    expect(
      find.text(AppStrings.epubDetailsIdentifier('urn:uuid:1f-2e')),
      findsOneWidget,
    );
  });

  testWidgets('is reached from the book open in the reader', (tester) async {
    await open(tester, fromReader: true);
    expect(typed(tester, 'title'), 'Zeno');
    await type(tester, 'title', 'Conscience');
    expect((await saved(tester)).title, 'Conscience');
  });

  testWidgets('is not saved while something in it is wrong', (tester) async {
    await open(tester);
    Future<void> wrong(String field, String text, String words) async {
      final before = typed(tester, field);
      await type(tester, field, text);
      expect(find.text(words), findsOneWidget, reason: '$field: $text');
      expect(canSave(tester), isFalse, reason: '$field: $text');
      await type(tester, field, before);
      expect(find.text(words), findsNothing);
    }

    // Without a series there is nothing to number.
    expect(tester.widget<TextField>(key('details-number')).enabled, isFalse);
    await type(tester, 'series', 'Saga');
    expect(canSave(tester), isTrue);
    await wrong('title', '  ', AppStrings.epubDetailsTitleMissing);
    await wrong('number', 'two', AppStrings.epubDetailsNumberWrong);
    await wrong('year', '0', AppStrings.epubDetailsYearWrong);
    await wrong(
      'language',
      'very English',
      AppStrings.epubDetailsLanguageWrong,
    );
    expect(canSave(tester), isTrue);
    // Letters do not get in the year at all, nor a fifth digit.
    await type(tester, 'year', 'c. 19234');
    expect(typed(tester, 'year'), '1923');
  });

  group('what the library has', () {
    final offers = key('suggestions');

    Finder offered(String text) =>
        find.descendant(of: offers, matching: find.text(text));

    testWidgets('is offered, and only what is picked is taken', (tester) async {
      await open(tester);
      await type(tester, 'series', 'macondo');
      await until(tester, () => offers.evaluate().isNotEmpty);
      expect(offered('Macondo Saga'), findsOneWidget);
      expect(offered('Macondo Nights'), findsOneWidget);
      // Enter keeps what was typed, and goes on to the next field.
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(typed(tester, 'series'), 'macondo');
      expect(offers, findsNothing);
      expect(
        tester.widget<TextField>(key('details-number')).focusNode?.hasFocus ??
            Focus.of(
              tester.element(
                find.descendant(
                  of: key('details-number'),
                  matching: find.byType(EditableText),
                ),
              ),
            ).hasFocus,
        isTrue,
      );

      await type(tester, 'series', 'saga');
      await until(tester, () => offers.evaluate().isNotEmpty);
      expect(offered('Macondo Nights'), findsNothing);
      await tester.tap(offered('Macondo Saga'));
      await tester.pumpAndSettle();
      expect(typed(tester, 'series'), 'Macondo Saga');
      expect(offers, findsNothing);
      expect((await saved(tester)).series, 'Macondo Saga');
    });

    testWidgets('is picked with the arrows and Enter', (tester) async {
      await open(tester);
      await type(tester, 'publisher', 'mond');
      await until(tester, () => offers.evaluate().isNotEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
      expect(typed(tester, 'publisher'), 'Mondadori');
      expect(offers, findsNothing);
    });

    testWidgets('an author comes with how they are sorted', (tester) async {
      await open(tester);
      await tap(tester, 'details-add-author');
      await type(tester, 'author-2', 'gabriel');
      await until(tester, () => offers.evaluate().isNotEmpty);
      await tester.tap(offered('Gabriel García Márquez'));
      await tester.pumpAndSettle();
      final added = (await saved(tester)).authors.last;
      expect(added.name, 'Gabriel García Márquez');
      expect(added.fileAs, 'García Márquez, Gabriel');
    });

    testWidgets('a language is offered by its own name', (tester) async {
      await open(tester);
      await type(tester, 'language', 'fran');
      await until(tester, () => offers.evaluate().isNotEmpty);
      await tester.tap(offered('Français (fr)'));
      await tester.pumpAndSettle();
      expect(typed(tester, 'language'), 'fr');
      expect(find.text('Français'), findsOneWidget);
    });
  });

  group('the authors', () {
    testWidgets('are added, moved and taken out', (tester) async {
      await open(tester);
      await tap(tester, 'details-add-author');
      // The cursor is in the new one.
      tester.testTextInput.enterText('Ada Lovelace');
      await tester.pump();
      expect(typed(tester, 'author-2'), 'Ada Lovelace');
      await author(tester, 2, 'up');
      await author(tester, 0, 'remove');
      expect(typed(tester, 'author-0'), 'Ada Lovelace');
      expect(typed(tester, 'author-1'), 'Livia Veneziani');
      expect(key('details-author-2'), findsNothing);
      final book = await saved(tester);
      expect(book.authors.map((a) => a.name), [
        'Ada Lovelace',
        'Livia Veneziani',
      ]);
    });

    testWidgets('the first does not go up, nor the last down', (tester) async {
      await open(tester);
      bool enabled(String entry) => tester
          .widget<PopupMenuItem<VoidCallback>>(key('details-author-$entry'))
          .enabled;
      await tap(tester, 'details-author-0-menu');
      expect((enabled('up'), enabled('down')), (false, true));
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();
      await tap(tester, 'details-author-1-menu');
      expect((enabled('up'), enabled('down')), (true, false));
    });

    testWidgets('are sorted as the book says, and that can be changed', (
      tester,
    ) async {
      await open(tester);
      expect(key('details-author-0-sorted'), findsNothing);
      await author(tester, 0, 'sorted');
      expect(typed(tester, 'author-0-sorted'), 'Svevo, Italo');
      await type(tester, 'author-0-sorted', 'Schmitz, Ettore');
      // The other's follows their name.
      await type(tester, 'author-1', 'Livia Svevo');
      expect(key('details-author-1-sorted'), findsNothing);
      final book = await saved(tester);
      expect(book.authors.first.fileAs, 'Schmitz, Ettore');
    });

    testWidgets('one renamed is not left sorted as another', (tester) async {
      await open(
        tester,
        metadata:
            '<dc:creator id="a">Italo Svevo</dc:creator>'
            '<meta refines="#a" property="file-as">Svevo, Italo</meta>'
            '<dc:creator id="b">Voltaire</dc:creator>'
            '<meta refines="#b" property="file-as">Arouet</meta>',
      );
      await type(tester, 'author-0', 'Ettore Schmitz');
      expect(key('details-author-0-sorted'), findsNothing);
      // This one is nothing the name says: who changes it has to see it.
      await type(tester, 'author-1', 'Diderot');
      expect(typed(tester, 'author-1-sorted'), 'Arouet');
      await type(tester, 'author-1-sorted', '');
      final book = await saved(tester);
      expect(book.authors.map((a) => (a.name, a.fileAs)), [
        ('Ettore Schmitz', 'Schmitz, Ettore'),
        ('Diderot', ''),
      ]);
    });
  });

  testWidgets('a subject is a chip, and the one being typed counts', (
    tester,
  ) async {
    await open(tester);
    await tester.ensureVisible(key('details-subject'));
    expect(find.widgetWithText(InputChip, 'Trieste, city'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: key('details-subject-Novel'),
        matching: find.byTooltip(AppStrings.catalogRemove),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Novel'), findsNothing);
    await type(tester, 'subject', 'Smoking');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(InputChip, 'Smoking'), findsOneWidget);
    expect(typed(tester, 'subject'), isEmpty);
    await type(tester, 'subject', 'Doctors');
    expect((await saved(tester)).subjects, [
      'Trieste, city',
      'Smoking',
      'Doctors',
    ]);
  });

  testWidgets('left with changes, it asks', (tester) async {
    await open(tester);
    await tap(tester, 'details-cancel');
    expect(key('details-title'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);

    await tester.tap(find.text('open'));
    await until(tester, () => key('details-title').evaluate().isNotEmpty);
    await tester.pumpAndSettle();
    await type(tester, 'title', 'Other');
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await tester.tap(key('details-keep'));
    await tester.pumpAndSettle();
    expect(typed(tester, 'title'), 'Other');
    await tap(tester, 'details-cancel');
    await tester.tap(key('details-discard'));
    await tester.pumpAndSettle();
    expect(key('details-title'), findsNothing);
    expect((await inBook(tester)).title, 'Zeno');
  });

  testWidgets('a book that cannot be written now is said, and what was typed '
      'stays', (tester) async {
    await open(tester);
    await type(tester, 'title', 'Other');
    // Not awaited under runAsync: it waits its turn after what the form asked.
    var kept = false;
    unawaited(
      lib.drafts
          .write(
            EpubDraft(
              root: lib.root.path,
              path: epubTestRel,
              size: 1,
              modifiedMs: 1,
              chapters: const {
                epubTestOne: DraftChapter(original: 'a\n', edited: 'b\n'),
              },
              savedAt: DateTime.now(),
            ),
          )
          .then((_) => kept = true),
    );
    await until(tester, () => kept);
    await tester.tap(save);
    await until(tester, () => error.evaluate().isNotEmpty);
    expect(tester.widget<Text>(error).data, AppStrings.epubRewriteUnsaved);
    expect(typed(tester, 'title'), 'Other');
    expect(canSave(tester), isTrue);
    expect((await inBook(tester)).title, 'Zeno');
  });

  testWidgets('one changed meanwhile is read again, and takes what was typed '
      'the next time', (tester) async {
    await open(tester);
    await type(tester, 'title', 'Other');
    await tester.runAsync(() async {
      write(
        'Dune.epub',
        'Zeno, revised',
        _metadata.replaceFirst('Cappelli', 'Einaudi'),
      );
    });
    await tester.tap(save);
    await until(tester, () => error.evaluate().isNotEmpty);
    expect(
      tester.widget<Text>(error).data,
      AppStrings.epubRewriteChangedOnDisk,
    );
    expect(typed(tester, 'title'), 'Other');
    expect(typed(tester, 'publisher'), 'Einaudi');
    final book = await saved(tester);
    expect((book.title, book.publisher), ('Other', 'Einaudi'));
  });

  group('on a phone', () {
    for (final (size, scale, keyboard) in [
      (const Size(320, 640), 1.6, 0.0),
      (const Size(320, 640), 1.6, 260.0),
      (const Size(360, 780), 1.0, 0.0),
    ]) {
      testWidgets('it is a page with room for all of it, ${size.width} wide, '
          'text $scale, $keyboard of keyboard', (tester) async {
        await open(
          tester,
          size: size,
          textScale: scale,
          keyboard: keyboard,
          metadata: '$_metadata<dc:subject>${'very long ' * 12}</dc:subject>',
        );
        expect(key('edit-details-page'), findsOneWidget);
        expect(key('edit-details-dialog'), findsNothing);
        await author(tester, 0, 'sorted');
        await type(tester, 'number', '');
        await type(tester, 'language', 'very English');
        await type(tester, 'year', '');
        await tester.ensureVisible(key('details-note'));
        await tester.pumpAndSettle();
        await type(tester, 'language', 'en');
        expect(tester.takeException(), isNull);
        expect(await saved(tester).then((book) => book.year), isNull);
      });
    }

    testWidgets('Back asks too', (tester) async {
      await open(tester, size: const Size(360, 780));
      await type(tester, 'title', 'Other');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.epubEditDiscardTitle), findsOneWidget);
      await tester.tap(key('details-discard'));
      await tester.pumpAndSettle();
      expect(key('edit-details-page'), findsNothing);
    });

    testWidgets('it waits for a book being written', (tester) async {
      await open(tester, size: const Size(360, 780));
      await type(tester, 'title', 'Other');
      await tester.tap(save);
      // The writing waits for real I/O, which these pumps do not turn.
      await tester.pump();
      expect(find.text(AppStrings.epubSaving), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(key('edit-details-page'), findsOneWidget);
      expect(find.text(AppStrings.epubEditDiscardTitle), findsNothing);
      await until(tester, () => find.byType(SnackBar).evaluate().isNotEmpty);
      expect((await inBook(tester)).title, 'Other');
    });
  });

  testWidgets('a book that is no EPUB is asked nothing', (tester) async {
    await open(tester, kind: BookKind.pdf);
    expect(key('edit-details-dialog'), findsNothing);
  });

  testWidgets('one that cannot be read says why, with nothing to fill in', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, 'details-cancel');
    File(lib.bookPath).writeAsBytesSync([1, 2, 3]);
    await tester.tap(find.text('open'));
    await until(tester, () => error.evaluate().isNotEmpty);
    expect(key('details-title'), findsNothing);
    expect(canSave(tester), isFalse);
    await tap(tester, 'details-cancel');
    expect(error, findsNothing);
  });
}
