// The Convert dialog (#1548) for each thing it can start from: a note, marked
// notes, a folder, the library, a book, several books, a page, a page that is
// a book, several pages and a mix — on a desktop window and on a phone, and at
// twice the text size.
import 'dart:async';
import 'dart:ui' show CheckedState;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/convert/convert_choices.dart';
import 'package:niman/src/convert/convert_options.dart';
import 'package:niman/src/convert/convert_sources.dart';
import 'package:niman/src/ui/convert/convert_dialog.dart';
import 'package:niman/src/ui/convert/convert_form.dart';
import 'package:niman/src/ui/convert/convert_readers.dart';
import 'package:niman/src/ui/strings.dart';

const String _root = '/lib';

ConvertSources _notes(List<String> paths, {List<String> folders = const []}) =>
    ConvertSources.fromLibrary([
      for (final path in paths) (path: path, isDir: false),
      for (final folder in folders) (path: folder, isDir: true),
    ], root: _root);

void main() {
  late ConvertChoices? answer;
  late Completer<int> counted;
  late List<String> picked;
  late Future<ConvertSourceInfo> Function() book;
  late Future<ConvertSourceInfo?> Function() page;

  setUp(() {
    answer = null;
    picked = [];
    book = () async =>
        (title: 'Dune', authors: ['Frank Herbert'], notes: 12, folders: 2);
    page = () async => null;
  });

  Future<void> open(
    WidgetTester tester,
    ConvertSources sources, {
    bool sheet = false,
    bool pdf = true,
    Size size = const Size(1000, 900),
    double textScale = 1,
    String? folderAnswer,
  }) async {
    // Made in the test's own zone: a completer made before it is completed
    // by no pump.
    counted = Completer<int>();
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Builder(
          builder: (context) => TextButton(
            key: const Key('open'),
            onPressed: () async {
              answer = await showConvertDialog(
                context,
                sources: sources,
                pdfAvailable: pdf,
                readers: ConvertReaders(
                  count: (folders) {
                    picked.addAll(folders);
                    return counted.future;
                  },
                  book: (_) => book(),
                  page: (_) => page(),
                ),
                pickFolder: (current) async => folderAnswer,
                libraryName: 'My notes',
                sheet: sheet,
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    // The spinner of a count that is waited for never settles.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Finder key(String name) => find.byKey(Key(name));

  Future<void> start(WidgetTester tester) async {
    await tester.ensureVisible(key('convert-start'));
    await tester.tap(key('convert-start'));
    await tester.pumpAndSettle();
  }

  group('a note', () {
    testWidgets('asks the format and where, never how', (tester) async {
      await open(tester, _notes(['Trips/Lisbon.md']));
      expect(find.text('Lisbon'), findsOneWidget);
      for (final name in ['html', 'pdf', 'epub', 'markdown']) {
        expect(key('convert-format-note-$name'), findsOneWidget);
      }
      expect(key('convert-how-file'), findsNothing);
      expect(key('convert-where-outside'), findsOneWidget);
      expect(key('convert-where-library'), findsOneWidget);
      expect(key('convert-where-beside'), findsNothing);
      expect(find.text(AppStrings.convertOriginalsStay), findsOneWidget);
      await start(tester);
      expect(answer!.noteFormat, ConvertNoteFormat.pdf);
      expect(answer!.where, ConvertWhere.outside);
      expect(answer!.folder, 'Trips');
    });

    testWidgets('keeps the choice made', (tester) async {
      await open(tester, _notes(['a.md']));
      await tester.tap(key('convert-format-note-epub'));
      await tester.pump();
      await tester.tap(key('convert-where-library'));
      await tester.pump();
      await start(tester);
      expect(answer!.noteFormat, ConvertNoteFormat.epub);
      expect(answer!.where, ConvertWhere.library);
    });

    testWidgets('cancelled answers nothing', (tester) async {
      await open(tester, _notes(['a.md']));
      await tester.tap(key('convert-cancel'));
      await tester.pumpAndSettle();
      expect(answer, isNull);
      expect(key('convert-dialog'), findsNothing);
    });

    testWidgets('a PDF is offered with no engine: it is drawn', (tester) async {
      await open(tester, _notes(['a.md']), pdf: false);
      expect(key('convert-format-note-pdf'), findsOneWidget);
    });
  });

  testWidgets('a long list of left-out files is bounded', (tester) async {
    final sources = ConvertSources.fromLibrary([
      (path: 'a.md', isDir: false),
      for (var i = 0; i < 40; i++) (path: 'p$i.png', isDir: false),
    ], root: _root);
    await open(tester, sources);
    final text = tester.widget<Text>(key('convert-left-out'));
    expect(text.data, contains('+35'));
    expect(text.maxLines, 2);
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.data, isNot(contains('p39.png')));
  });

  group('marked notes', () {
    testWidgets('offer a file a note and a zip; one for an EPUB and a PDF', (
      tester,
    ) async {
      await open(tester, _notes(['a.md', 'Trips/b.md', 'Trips/c.md']));
      expect(find.text(AppStrings.convertKindNotes(3)), findsOneWidget);
      expect(key('convert-how-file'), findsOneWidget);
      expect(key('convert-how-zip'), findsOneWidget);
      // A PDF is what is first chosen, and it can hold them all (#1457).
      expect(find.text(AppStrings.convertHowOnePdf), findsOneWidget);
      await tester.tap(key('convert-format-note-html'));
      await tester.pump();
      expect(key('convert-how-book'), findsNothing);
      await tester.tap(key('convert-format-note-epub'));
      await tester.pump();
      expect(find.text(AppStrings.convertHowBook), findsOneWidget);
      await tester.tap(key('convert-how-book'));
      await tester.pump();
      // Beside the originals only for separate files.
      expect(key('convert-where-beside'), findsNothing);
      await start(tester);
      expect(answer!.how, ConvertHow.book);
    });

    testWidgets('beside the originals, and not for Markdown', (tester) async {
      await open(tester, _notes(['a.md', 'b.md']));
      expect(key('convert-where-beside'), findsOneWidget);
      await tester.tap(key('convert-where-beside'));
      await tester.pump();
      await tester.tap(key('convert-format-note-markdown'));
      await tester.pump();
      expect(key('convert-where-beside'), findsNothing);
      await start(tester);
      expect(answer!.where, ConvertWhere.outside);
    });

    testWidgets('a PDF only where there is an engine', (tester) async {
      await open(tester, _notes(['a.md', 'b.md']), pdf: false);
      expect(key('convert-format-note-pdf'), findsNothing);
    });
  });

  testWidgets('a new folder is promised to a folder, not to marked notes', (
    tester,
  ) async {
    await open(tester, _notes(['a.md', 'b.md']));
    expect(find.text(AppStrings.convertWhereOutsideFiles), findsNothing);
    await start(tester);
    await open(tester, _notes(const [], folders: ['Trips']));
    counted.complete(2);
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.convertWhereOutsideFiles), findsOneWidget);
  });

  group('a folder and the library', () {
    testWidgets('waits for the count, then asks', (tester) async {
      await open(tester, _notes(const [], folders: ['Trips']));
      expect(picked, ['Trips']);
      expect(key('convert-reading'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(key('convert-start')).onPressed,
        isNull,
      );
      counted.complete(24);
      await tester.pumpAndSettle();
      expect(key('convert-reading'), findsNothing);
      expect(find.textContaining('Trips'), findsWidgets);
      expect(find.textContaining('24'), findsWidgets);
      expect(key('convert-how-zip'), findsOneWidget);
      await start(tester);
      expect(answer!.sources.noteCount, 24);
    });

    testWidgets('the library is named', (tester) async {
      await open(tester, _notes(const [], folders: ['']));
      counted.complete(9);
      await tester.pumpAndSettle();
      expect(find.textContaining('My notes'), findsWidgets);
    });

    testWidgets('a folder with no note cannot be converted', (tester) async {
      await open(tester, _notes(const [], folders: ['Empty']));
      counted.complete(0);
      await tester.pumpAndSettle();
      expect(key('convert-no-notes'), findsOneWidget);
      expect(
        tester.widget<FilledButton>(key('convert-start')).onPressed,
        isNull,
      );
    });
  });

  group('books', () {
    ConvertSources books(List<String> files) =>
        ConvertSources.fromFiles(files, root: _root);

    testWidgets('one book: what it is, how it is cut, where it goes', (
      tester,
    ) async {
      await open(tester, books(['/lib/Books/dune.epub']));
      expect(find.textContaining('Dune'), findsWidgets);
      expect(find.text(AppStrings.convertPerChapterDetail(12, 2)), findsOne);
      expect(key('convert-split-chapters'), findsOneWidget);
      expect(key('convert-split-one'), findsOneWidget);
      // Nothing is made outside the app: the book becomes notes.
      expect(key('convert-where-outside'), findsNothing);
      expect(key('convert-where-library'), findsOneWidget);
      expect(key('convert-where-beside'), findsOneWidget);
      expect(key('convert-format-note-html'), findsNothing);
      await tester.tap(key('convert-split-one'));
      await tester.pump();
      await start(tester);
      expect(answer!.split, ConvertSplit.oneNote);
      expect(answer!.where, ConvertWhere.library);
    });

    testWidgets('a book of one chapter starts as one note', (tester) async {
      book = () async =>
          (title: 'Short', authors: <String>[], notes: 1, folders: 0);
      await open(tester, books(['/else/short.epub']));
      await start(tester);
      expect(answer!.split, ConvertSplit.oneNote);
      // From outside the library there is no original to be beside.
      expect(key('convert-where-beside'), findsNothing);
    });

    testWidgets('a book that cannot be converted says why', (tester) async {
      book = () async => throw StateError('no');
      await open(tester, books(['/else/bad.epub']));
      expect(key('convert-problem'), findsOneWidget);
      expect(key('convert-split-chapters'), findsNothing);
      expect(
        tester.widget<FilledButton>(key('convert-start')).onPressed,
        isNull,
      );
    });

    testWidgets('several books: a note a chapter, a folder for each', (
      tester,
    ) async {
      await open(tester, books(['/lib/a.epub', '/lib/b.epub']));
      expect(find.text(AppStrings.convertPerChapterBooks), findsOneWidget);
      expect(find.text(AppStrings.convertKindBooks(2)), findsOneWidget);
      await start(tester);
      expect(answer!.sources.books, hasLength(2));
    });
  });

  group('web pages', () {
    ConvertSources pages(List<String> files) =>
        ConvertSources.fromFiles(files, root: _root);

    testWidgets('one page: a note, an EPUB or a PDF', (tester) async {
      await open(tester, pages(['/else/p.html']));
      expect(key('convert-format-page-note'), findsOneWidget);
      expect(key('convert-format-page-epub'), findsOneWidget);
      expect(key('convert-format-page-pdf'), findsOneWidget);
      expect(key('convert-split-chapters'), findsNothing);
      await tester.tap(key('convert-format-page-pdf'));
      await tester.pump();
      expect(key('convert-where-outside'), findsOneWidget);
      await start(tester);
      expect(answer!.pageFormat, ConvertPageFormat.pdf);
    });

    testWidgets('several pages made files are promised no folder', (
      tester,
    ) async {
      await open(tester, pages(['/else/p.html', '/else/q.html']));
      await tester.tap(key('convert-format-page-epub'));
      await tester.pump();
      expect(find.text(AppStrings.convertWhereOutsideFiles), findsNothing);
      expect(
        find.text(AppStrings.exportDestinationOutsideDetail),
        findsOneWidget,
      );
    });

    testWidgets('a page that is a book is cut, as notes only', (tester) async {
      page = () async =>
          (title: 'A serial', authors: <String>[], notes: 8, folders: 1);
      await open(tester, pages(['/else/serial.html']));
      expect(key('convert-split-chapters'), findsOneWidget);
      await tester.tap(key('convert-format-page-epub'));
      await tester.pump();
      expect(key('convert-split-chapters'), findsNothing);
      await tester.tap(key('convert-format-page-note'));
      await tester.pump();
      expect(key('convert-split-chapters'), findsOneWidget);
      await start(tester);
      expect(answer!.pageIsBook, isTrue);
    });

    testWidgets('several pages are not read for a book', (tester) async {
      page = () async => throw StateError('never asked');
      await open(tester, pages(['/else/p.html', '/else/q.html']));
      expect(key('convert-split-chapters'), findsNothing);
      expect(find.text(AppStrings.convertKindNotes(0)), findsNothing);
      await tester.tap(key('convert-format-page-epub'));
      await tester.pump();
      await start(tester);
      expect(answer!.pageFormat, ConvertPageFormat.epub);
    });

    testWidgets('several pages: no PDF without an engine', (tester) async {
      await open(tester, pages(['/else/p.html', '/else/q.html']), pdf: false);
      expect(key('convert-format-page-pdf'), findsNothing);
    });
  });

  testWidgets('a mix: a format for each kind, and what is left out', (
    tester,
  ) async {
    final sources = ConvertSources.fromLibrary(const [
      (path: 'a.md', isDir: false),
      (path: 'b.md', isDir: false),
      (path: 'Books/c.epub', isDir: false),
      (path: 'Docs/d.html', isDir: false),
      (path: 'Docs/e.png', isDir: false),
    ], root: _root);
    await open(tester, sources);
    expect(find.text(AppStrings.convertKindNotes(2)), findsWidgets);
    expect(find.text(AppStrings.convertKindBooks(1)), findsWidgets);
    expect(find.text(AppStrings.convertKindPages(1)), findsWidgets);
    expect(key('convert-format-note-html'), findsOneWidget);
    expect(key('convert-format-book-note'), findsOneWidget);
    expect(key('convert-format-page-note'), findsOneWidget);
    expect(find.text(AppStrings.convertLeftOut('e.png')), findsOneWidget);
    expect(key('convert-how-zip'), findsNothing);
    expect(key('convert-split-chapters'), findsOneWidget);
    expect(find.text(AppStrings.convertWhereOutsideMixed), findsOneWidget);
    await start(tester);
    expect(answer!.kinds, 3);
  });

  group('the library folder', () {
    testWidgets('is asked for by the chosen row, and kept', (tester) async {
      await open(tester, _notes(['Trips/a.md']), folderAnswer: 'Other');
      await tester.tap(key('convert-where-library'));
      await tester.pump();
      expect(
        find.text(AppStrings.convertWhereLibraryAt('Trips')),
        findsOneWidget,
      );
      // A second tap on the chosen row asks for another folder.
      await tester.tap(key('convert-where-library'));
      await tester.pumpAndSettle();
      expect(
        find.text(AppStrings.convertWhereLibraryAt('Other')),
        findsOneWidget,
      );
      await start(tester);
      expect(answer!.folder, 'Other');
    });

    testWidgets('a dismissed picker changes nothing', (tester) async {
      await open(tester, _notes(['Trips/a.md']));
      await tester.tap(key('convert-where-library'));
      await tester.pump();
      await tester.tap(key('convert-where-library'));
      await tester.pumpAndSettle();
      await start(tester);
      expect(answer!.folder, 'Trips');
    });
  });

  group('on a phone', () {
    testWidgets('is a sheet, with the same choices', (tester) async {
      await open(
        tester,
        _notes(['a.md', 'b.md']),
        sheet: true,
        size: const Size(390, 800),
      );
      expect(key('convert-sheet'), findsOneWidget);
      expect(key('convert-dialog'), findsNothing);
      await tester.tap(key('convert-how-zip'));
      await tester.pump();
      await start(tester);
      expect(answer!.how, ConvertHow.zip);
    });

    for (final sheet in [true, false]) {
      testWidgets(
        'at twice the text size nothing overflows and Convert is reachable'
        ' (${sheet ? 'sheet' : 'dialog'})',
        (tester) async {
          final sources = ConvertSources.fromLibrary(const [
            (path: 'a.md', isDir: false),
            (path: 'b.md', isDir: false),
            (path: 'Books/c.epub', isDir: false),
            (path: 'Docs/d.html', isDir: false),
          ], root: _root);
          await open(
            tester,
            sources,
            sheet: sheet,
            size: const Size(360, 640),
            textScale: 2,
          );
          expect(tester.takeException(), isNull);
          await start(tester);
          expect(answer, isNotNull);
        },
      );
    }
  });

  group('for the keyboard and a screen reader', () {
    testWidgets('a choice is a radio of its group, named and checked', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, _notes(['a.md', 'b.md']));
      final zip = tester
          .getSemantics(key('convert-how-zip'))
          .getSemanticsData();
      final file = tester
          .getSemantics(key('convert-how-file'))
          .getSemanticsData();
      expect(zip.label, AppStrings.convertHowZip);
      expect(zip.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      expect(zip.flagsCollection.isChecked, CheckedState.isFalse);
      expect(file.flagsCollection.isChecked, CheckedState.isTrue);
      handle.dispose();
    });

    testWidgets('Enter on a focused choice chooses it', (tester) async {
      await open(tester, _notes(['a.md', 'b.md']));
      // Tab walks the focus through the dialog to the row.
      for (var step = 0; step < 40; step++) {
        final focused = FocusManager.instance.primaryFocus?.context;
        if (focused != null &&
            find
                .descendant(
                  of: key('convert-how-zip'),
                  matching: find.byWidget(focused.widget),
                )
                .evaluate()
                .isNotEmpty) {
          break;
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await start(tester);
      expect(answer!.how, ConvertHow.zip);
    });
  });
}
