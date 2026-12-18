// The find bar of a reader takes the keyboard when it is asked for, whatever
// holds it: `autofocus` did nothing while the book held the focus, and Ctrl+F
// with the bar open did nothing at all. Opened for a hit of the library search
// (#1510), the bar leaves the keyboard where it was.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/file_holds.dart';
import 'package:niman/src/epub/epub_looks.dart';
import 'package:niman/src/ui/epub_pane.dart';
import 'package:niman/src/ui/file_tree_context.dart' show OsLauncher;
import 'package:niman/src/ui/pdf_document_view.dart';
import 'package:niman/src/ui/reader_find_bar.dart';
import 'package:path/path.dart' as p;

import '../fakes/epub_builder.dart';
import '../support/tiny_pdf.dart';

final Finder _field = find.byKey(const Key('reader-find-field'));

/// A search with nothing to say, for the bar alone.
final class _Search extends ChangeNotifier implements ReaderFindSource {
  @override
  int get count => 0;
  @override
  int get current => 0;
  @override
  bool get searching => false;
  @override
  bool get truncated => false;
  @override
  String query = '';
  @override
  void find(String text) {
    query = text;
    notifyListeners();
  }

  @override
  void next() {}
  @override
  void previous() {}
}

FocusNode _fieldNode(WidgetTester tester) =>
    tester.widget<TextField>(_field).focusNode!;

TextEditingController _fieldText(WidgetTester tester) =>
    tester.widget<TextField>(_field).controller!;

Future<void> _ctrlF(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
}

/// Gives the keyboard to the PDF's viewer, as a click on it does: the focus
/// node pdfrx holds is the one its pages are built under.
Future<void> _focusViewer(WidgetTester tester, Finder viewer) async {
  final pages = find.descendant(
    of: viewer,
    matching: find.byWidgetPredicate((widget) => widget is StreamBuilder),
  );
  final node = Focus.maybeOf(tester.element(pages.first));
  expect(node, isNotNull, reason: 'the viewer has a node to focus');
  node!.requestFocus();
  await tester.pump();
  expect(node.hasPrimaryFocus, isTrue);
}

void main() {
  group('the bar alone, with a book that holds the focus', () {
    late FocusNode book;
    late ValueNotifier<bool> open;
    late ReaderFindFocus focus;
    late _Search search;

    setUp(() {
      book = FocusNode(debugLabel: 'book');
      open = ValueNotifier<bool>(false);
      focus = ReaderFindFocus();
      search = _Search();
    });
    tearDown(() {
      book.dispose();
      open.dispose();
      focus.dispose();
      search.dispose();
    });

    Future<void> pump(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: open,
                  builder: (context, shown, _) => shown
                      ? ReaderFindBar(
                          source: search,
                          onClose: () {},
                          focus: focus,
                        )
                      : const SizedBox.shrink(),
                ),
                Expanded(
                  child: Focus(focusNode: book, child: Container()),
                ),
              ],
            ),
          ),
        ),
      );
      book.requestFocus();
      await tester.pump();
      expect(book.hasFocus, isTrue, reason: 'the book holds the keyboard');
    }

    testWidgets('a bar opened by hand takes it from the book', (tester) async {
      await pump(tester);
      focus.raise();
      open.value = true;
      await tester.pump();
      expect(_fieldNode(tester).hasFocus, isTrue);
      expect(book.hasFocus, isFalse);
    });

    testWidgets('asked again with the bar open, it takes it back, the text '
        'selected', (tester) async {
      await pump(tester);
      focus.raise();
      open.value = true;
      await tester.pump();
      await tester.enterText(_field, 'lighthouse');
      book.requestFocus();
      await tester.pump();
      expect(_fieldNode(tester).hasFocus, isFalse);

      focus.raise();
      await tester.pump();
      expect(_fieldNode(tester).hasFocus, isTrue);
      expect(
        _fieldText(tester).selection,
        const TextSelection(baseOffset: 0, extentOffset: 10),
      );
    });

    testWidgets('a bar opened with no request leaves it where it was', (
      tester,
    ) async {
      search.query = 'spice';
      await pump(tester);
      open.value = true;
      await tester.pump();
      expect(_fieldText(tester).text, 'spice');
      expect(_fieldNode(tester).hasFocus, isFalse);
      expect(book.hasFocus, isTrue);
    });
  });

  group('in a book', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('niman_find_focus_'));
    tearDown(() {
      dir.deleteSync(recursive: true);
      EpubLooks.reset();
    });

    Future<void> pump(WidgetTester tester) async {
      final path = writeTestEpub(
        p.join(dir.path, 'novel.epub'),
        chapters: [
          (
            path: 'one.xhtml',
            body: '<h1>Chapter one</h1><p>The lighthouse stood alone.</p>',
          ),
        ],
        nav: '<ol><li><a href="one.xhtml">One</a></li></ol>',
      ).path;
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: EpubPane(
                path: path,
                cacheDir: () async => p.join(dir.path, 'cache'),
              ),
            ),
          ),
        );
        final state = tester.state<EpubPaneState>(find.byType(EpubPane));
        for (var i = 0; i < 250; i++) {
          if (state.document != null || state.failed) break;
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pumpAndSettle();
    }

    testWidgets('Ctrl+F takes the keyboard to the field, and again when the '
        'bar is open', (tester) async {
      await pump(tester);
      await tester.tap(find.textContaining('lighthouse'));
      await tester.pump();
      await _ctrlF(tester);
      await tester.pumpAndSettle();
      expect(_fieldNode(tester).hasFocus, isTrue);

      await tester.enterText(_field, 'stood');
      await tester.tap(find.textContaining('lighthouse'));
      await tester.pump();
      expect(_fieldNode(tester).hasFocus, isFalse, reason: 'the book has it');
      await _ctrlF(tester);
      await tester.pumpAndSettle();
      expect(_fieldNode(tester).hasFocus, isTrue);
      expect(
        _fieldText(tester).selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );

      // The find button does the same.
      _fieldNode(tester).unfocus();
      await tester.pump();
      expect(_fieldNode(tester).hasFocus, isFalse);
      await tester.tap(find.byKey(const Key('epub-find-button')));
      await tester.pumpAndSettle();
      expect(_fieldNode(tester).hasFocus, isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a bar opened for a hit of the library search leaves the '
        'keyboard with the book, and Ctrl+F then takes it', (tester) async {
      final path = writeTestEpub(
        p.join(dir.path, 'hit.epub'),
        chapters: [
          (
            path: 'one.xhtml',
            body: '<h1>Chapter one</h1><p>The lighthouse stood alone.</p>',
          ),
        ],
        nav: '<ol><li><a href="one.xhtml">One</a></li></ol>',
      ).path;
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: EpubPane(
                path: path,
                find: const ['lighthouse'],
                cacheDir: () async => p.join(dir.path, 'cache'),
              ),
            ),
          ),
        );
        final state = tester.state<EpubPaneState>(find.byType(EpubPane));
        for (var i = 0; i < 250; i++) {
          if (state.document != null || state.failed) break;
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pumpAndSettle();
      expect(_fieldText(tester).text, 'lighthouse');
      expect(_fieldNode(tester).hasFocus, isFalse);

      await tester.tap(find.textContaining('lighthouse').first);
      await tester.pump();
      await _ctrlF(tester);
      await tester.pumpAndSettle();
      expect(_fieldNode(tester).hasFocus, isTrue);
      expect(
        _fieldText(tester).selection,
        const TextSelection(baseOffset: 0, extentOffset: 10),
      );
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('in a PDF', () {
    late Directory dir;
    String? noPdfium;

    setUpAll(() async {
      dir = Directory.systemTemp.createTempSync('niman_pdf_find_focus_');
      try {
        await startPdfiumForTests(dir);
      } on Object catch (error) {
        noPdfium = 'pdfium cannot be loaded here: $error';
      }
    });
    tearDownAll(() => dir.deleteSync(recursive: true));

    testWidgets('Ctrl+F takes the keyboard to the field, and again when the '
        'bar is open', (tester) async {
      if (noPdfium case final why?) return markTestSkipped(why);
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final path = p.join(dir.path, 'atlas.pdf');
      File(path).writeAsBytesSync(
        tinyPdf([
          ['the spice road'],
          ['the silk road'],
        ]),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PdfDocumentView(path: path, launcher: const OsLauncher()),
          ),
        ),
      );
      // The find button is on once the PDF is laid out.
      final button = find.byKey(const Key('pdf-find-button'));
      for (var i = 0; i < 600; i++) {
        if (button.evaluate().isNotEmpty &&
            tester.widget<IconButton>(button).onPressed != null) {
          break;
        }
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.widget<IconButton>(button).onPressed, isNotNull);

      // The PDF holds the keyboard: a tap on its page.
      final viewer = find.byKey(const Key('attachment-pdf'));
      await _focusViewer(tester, viewer);
      await _ctrlF(tester);
      await tester.pump();
      expect(_field, findsOneWidget);
      expect(_fieldNode(tester).hasFocus, isTrue);

      await tester.enterText(_field, 'road');
      await _focusViewer(tester, viewer);
      expect(_fieldNode(tester).hasFocus, isFalse);
      await _ctrlF(tester);
      await tester.pump();
      expect(_fieldNode(tester).hasFocus, isTrue);
      expect(
        _fieldText(tester).selection,
        const TextSelection(baseOffset: 0, extentOffset: 4),
      );

      // The file is let go of before it goes, as Windows asks.
      var done = false;
      unawaited(
        FileHolds.instance
            .around([path], () async => File(path).deleteSync())
            .whenComplete(() => done = true),
      );
      while (!done) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
