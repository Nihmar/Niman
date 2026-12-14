// What a PDF's row gives to move through it (#1472): the find bar over a
// search, the contents sheet, the pages grid shared with the comic's.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/pages_sheet.dart';
import 'package:niman/src/ui/pdf_contents.dart';
import 'package:niman/src/ui/pdf_contents_sheet.dart';
import 'package:niman/src/ui/pdf_reader_buttons.dart';
import 'package:niman/src/ui/reader_find_bar.dart';

/// A search that records what the bar asks of it.
final class _Search extends ChangeNotifier implements ReaderFindSource {
  @override
  int count = 0;
  @override
  int current = 0;
  @override
  bool searching = false;
  @override
  bool truncated = false;
  @override
  String query = '';
  final List<String> asked = [];
  int nexts = 0;
  int previouses = 0;

  void update(void Function() change) {
    change();
    notifyListeners();
  }

  @override
  void find(String text) {
    asked.add(text);
    query = text;
    notifyListeners();
  }

  @override
  void next() => nexts++;

  @override
  void previous() => previouses++;
}

Widget app(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  group('the find bar', () {
    testWidgets('asks for the text typed, and walks the hits', (tester) async {
      final search = _Search();
      var closed = false;
      await tester.pumpWidget(
        app(ReaderFindBar(source: search, onClose: () => closed = true)),
      );
      await tester.enterText(
        find.byKey(const Key('reader-find-field')),
        'wolf',
      );
      expect(search.asked, ['wolf']);
      // No hit yet: the arrows are off.
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('reader-find-next')))
            .onPressed,
        isNull,
      );

      search.update(
        () => search
          ..count = 12
          ..current = 3,
      );
      await tester.pump();
      expect(find.text('3 / 12'), findsOneWidget);
      await tester.tap(find.byKey(const Key('reader-find-next')));
      await tester.tap(find.byKey(const Key('reader-find-previous')));
      expect(search.nexts, 1);
      expect(search.previouses, 1);

      await tester.tap(find.byKey(const Key('reader-find-close')));
      expect(closed, isTrue);
    });

    testWidgets('says what is searched, when the reader was sent to another '
        'word (#1510)', (tester) async {
      final search = _Search()..query = 'spice';
      await tester.pumpWidget(
        app(ReaderFindBar(source: search, onClose: () {})),
      );
      TextField field() =>
          tester.widget<TextField>(find.byKey(const Key('reader-find-field')));
      expect(field().controller!.text, 'spice');
      expect(field().autofocus, isFalse, reason: 'no keyboard is raised');

      search.update(() => search.query = 'silk');
      await tester.pump();
      expect(field().controller!.text, 'silk');
      expect(search.asked, isEmpty, reason: 'it is searched already');

      final other = _Search()..query = 'salt';
      await tester.pumpWidget(
        app(ReaderFindBar(source: other, onClose: () {})),
      );
      expect(field().controller!.text, 'salt');
      search.update(() => search.query = 'pepper');
      await tester.pump();
      expect(field().controller!.text, 'salt');
    });

    testWidgets('opened by hand, it takes the keyboard', (tester) async {
      await tester.pumpWidget(
        app(ReaderFindBar(source: _Search(), onClose: () {})),
      );
      final field = tester.widget<TextField>(
        find.byKey(const Key('reader-find-field')),
      );
      expect(field.controller!.text, isEmpty);
      expect(field.autofocus, isTrue);
    });

    testWidgets('says so while the document is still searched', (tester) async {
      final search = _Search();
      await tester.pumpWidget(
        app(ReaderFindBar(source: search, onClose: () {})),
      );
      await tester.enterText(find.byKey(const Key('reader-find-field')), 'x');
      search.update(() => search.searching = true);
      await tester.pump();
      expect(
        tester.widget<Text>(find.byKey(const Key('reader-find-status'))).data,
        '...',
      );
      search.update(
        () => search
          ..searching = true
          ..count = 2
          ..current = 1,
      );
      await tester.pump();
      expect(find.text('1 / 2...'), findsOneWidget);
    });
  });

  group('the contents sheet', () {
    final entries = [
      const PdfContentsEntry(title: 'Part', depth: 0, page: 1),
      const PdfContentsEntry(title: 'Chapter', depth: 1, page: 5),
      const PdfContentsEntry(title: 'Nowhere', depth: 1, page: null),
    ];

    Future<void> open(WidgetTester tester, void Function(int?) picked) async {
      tester.view.physicalSize = const Size(500, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  picked(await showPdfContents(context, entries, 6)),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('marks the entry being read and goes to a tap', (tester) async {
      int? page;
      await open(tester, (value) => page = value);
      expect(find.byKey(const Key('pdf-contents')), findsOneWidget);
      expect(
        tester
            .widget<ListTile>(find.byKey(const Key('pdf-contents-1')))
            .selected,
        isTrue,
      );
      await tester.tap(find.byKey(const Key('pdf-contents-0')));
      await tester.pumpAndSettle();
      expect(page, 1);
    });

    testWidgets('an entry that goes to no page is off', (tester) async {
      await open(tester, (_) {});
      expect(
        tester
            .widget<ListTile>(find.byKey(const Key('pdf-contents-2')))
            .enabled,
        isFalse,
      );
    });
  });

  group('the pages grid', () {
    testWidgets('lists the pages and a tap picks one from 0', (tester) async {
      tester.view.physicalSize = const Size(500, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      int? picked;
      await tester.pumpWidget(
        app(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async => picked = await showPagesSheet(
                context,
                title: 'Pages',
                pageCount: 30,
                current: 4,
                sheetKey: 'pdf-pages-sheet',
                cellKey: 'pdf-page-',
                thumbnail: (context, page, box) => SizedBox.fromSize(size: box),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pdf-pages-sheet')), findsOneWidget);
      // Opens near the page being read, not at the top.
      expect(find.byKey(const Key('pdf-page-4')), findsOneWidget);
      await tester.tap(find.byKey(const Key('pdf-page-4')));
      await tester.pumpAndSettle();
      expect(picked, 4);
    });
  });

  group('the buttons', () {
    testWidgets('are off until the PDF can answer them', (tester) async {
      await tester.pumpWidget(
        app(
          const PdfReaderButtons(onFind: null, onContents: null, onPages: null),
        ),
      );
      for (final key in ['find', 'contents', 'pages']) {
        expect(
          tester
              .widget<IconButton>(find.byKey(Key('pdf-$key-button')))
              .onPressed,
          isNull,
        );
      }
    });

    testWidgets('the contents button hands its place to the sheet', (
      tester,
    ) async {
      var opened = 0;
      await tester.pumpWidget(
        app(
          PdfReaderButtons(
            onFind: () {},
            onContents: (_) => opened++,
            onPages: () {},
            finding: true,
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('pdf-contents-button')));
      expect(opened, 1);
      expect(
        tester
            .widget<IconButton>(find.byKey(const Key('pdf-find-button')))
            .isSelected,
        isTrue,
      );
    });
  });
}
