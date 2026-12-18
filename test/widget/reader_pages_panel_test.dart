// The pages of a PDF or a comic in the reader's own panel, which they share
// with its contents: a grid beside the text that stays open and follows the
// reading, over the text where there is no room, a sheet for a thumb; the two
// parts swap in the one panel.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';
import 'package:niman/src/ui/reader_contents/reader_pages.dart';

/// A pane that reads nothing, with the two buttons a reader's row has.
final class _Pane extends StatefulWidget {
  const new({required this.pages, this.withContents = true, super.key});

  final int pages;
  final bool withContents;

  @override
  State<_Pane> createState() => _PaneState();
}

final class _PaneState extends State<_Pane> {
  final List<int> picked = [];
  final List<int> entries = [];
  final FocusNode text = FocusNode(debugLabel: 'text');
  final List<int> built = [];

  late final ReaderContents contents =
      ReaderContents(onPick: entries.add, onLeave: text.requestFocus)
        ..load([
          if (widget.withContents)
            for (var i = 0; i < 5; i++)
              ReaderContentsEntry(title: 'Chapter $i', at: '${i + 1}'),
        ])
        ..loadPages(
          ReaderPages(
            count: widget.pages,
            onPick: picked.add,
            cellKey: 'page-',
            sheetKey: 'pages-sheet',
            thumbnail: (context, page, box) {
              built.add(page);
              return SizedBox.fromSize(size: box);
            },
          ),
        );

  @override
  void dispose() {
    contents.dispose();
    text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ReaderContentsScope(
    contents: contents,
    child: Column(
      children: [
        Expanded(
          child: ReaderContentsHost(
            child: Focus(
              focusNode: text,
              autofocus: true,
              child: const SizedBox.expand(key: Key('text')),
            ),
          ),
        ),
        Builder(
          builder: (inner) => Row(
            children: [
              IconButton(
                key: const Key('contents-button'),
                isSelected:
                    ReaderContentsScope.partOf(inner) ==
                    ReaderPanelPart.contents,
                icon: const Icon(Icons.toc),
                onPressed: () => contents.press(context),
              ),
              IconButton(
                key: const Key('pages-button'),
                isSelected:
                    ReaderContentsScope.partOf(inner) == ReaderPanelPart.pages,
                icon: const Icon(Icons.grid_view_outlined),
                onPressed: () => contents.pressPages(context),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

void main() {
  setUp(ReaderContents.forget);

  Finder pagesPanel() => find.byKey(const Key('reader-pages'));
  Finder contentsPanel() => find.byKey(const Key('reader-contents'));
  Finder cell(int page) => find.byKey(Key('page-$page'));
  Finder pagesButton() => find.byKey(const Key('pages-button'));
  Finder contentsButton() => find.byKey(const Key('contents-button'));
  Finder grid() => find.byKey(const Key('reader-pages-grid'));

  bool lit(WidgetTester tester, Finder button) =>
      tester.widget<IconButton>(button).isSelected ?? false;

  /// The cells whose picture is outlined as the page being read.
  List<int> outlined(WidgetTester tester) => [
    for (final element
        in find.byWidgetPredicate((w) => w.key is Key).evaluate())
      if (element.widget.key case ValueKey<String>(:final value)
          when value.startsWith('page-'))
        if (find
            .descendant(
              of: find.byWidget(element.widget),
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is DecoratedBox &&
                    widget.decoration is BoxDecoration &&
                    ((widget.decoration as BoxDecoration).border as Border?)
                            ?.top
                            .width ==
                        2,
              ),
            )
            .evaluate()
            .isNotEmpty)
          int.parse(value.substring(5)),
  ];

  bool inView(WidgetTester tester, int page) {
    if (cell(page).evaluate().isEmpty) return false;
    final view = tester.getRect(grid());
    final at = tester.getRect(cell(page));
    return at.top >= view.top - 0.5 && at.bottom <= view.bottom + 0.5;
  }

  Future<_PaneState> pump(
    WidgetTester tester, {
    int pages = 200,
    Size size = const Size(1200, 700),
    bool pointer = true,
    bool withContents = true,
    Key? key,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          visualDensity: pointer
              ? VisualDensity.compact
              : VisualDensity.standard,
        ),
        home: Scaffold(
          body: _Pane(pages: pages, withContents: withContents, key: key),
        ),
      ),
    );
    return tester.state<_PaneState>(find.byType(_Pane));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('beside the text', () {
    testWidgets('the button opens the pages, lit, and closes them', (
      tester,
    ) async {
      final pane = await pump(tester);
      expect(pagesPanel(), findsNothing);
      expect(lit(tester, pagesButton()), isFalse);

      await tap(tester, pagesButton());
      expect(tester.getSize(pagesPanel()).width, ReaderContents.width);
      expect(
        tester.getRect(find.byKey(const Key('text'))).right,
        tester.getRect(pagesPanel()).left,
        reason: 'the text gives the room, and is not covered',
      );
      expect(lit(tester, pagesButton()), isTrue);
      expect(lit(tester, contentsButton()), isFalse);

      await tap(tester, pagesButton());
      expect(pagesPanel(), findsNothing);
      expect(lit(tester, pagesButton()), isFalse);
      expect(pane.text.hasFocus, isTrue);
    });

    testWidgets('builds the thumbnails as they come into view', (tester) async {
      final pane = await pump(tester);
      pane.contents.page.value = 120;
      await tap(tester, pagesButton());
      expect(cell(120), findsOneWidget);
      expect(cell(0), findsNothing);
      expect(pane.built.toSet().length, lessThan(40));
      expect(pane.built, isNot(contains(0)));
    });

    testWidgets('outlines the page being read', (tester) async {
      final pane = await pump(tester, pages: 30);
      pane.contents.page.value = 4;
      await tap(tester, pagesButton());
      expect(outlined(tester), [4]);
      pane.contents.page.value = 5;
      await tester.pump();
      expect(outlined(tester), [5]);
      expect(find.text('6 / 30'), findsOneWidget);
    });

    testWidgets('a click goes to the page, and the panel stays', (
      tester,
    ) async {
      final pane = await pump(tester, pages: 30);
      await tap(tester, pagesButton());
      await tap(tester, cell(3));
      expect(pane.picked, [3]);
      expect(pagesPanel(), findsOneWidget);
      expect(pane.text.hasFocus, isTrue, reason: 'the keys turn the pages');
    });

    testWidgets('its own button and Esc close or leave it as the contents '
        'do', (tester) async {
      final pane = await pump(tester, pages: 30);
      await tap(tester, pagesButton());
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(pagesPanel(), findsOneWidget, reason: 'beside, Esc only leaves');
      expect(pane.text.hasFocus, isTrue);

      await tap(tester, find.byKey(const Key('reader-pages-close')));
      expect(pagesPanel(), findsNothing);
    });

    testWidgets('follows the reading when it leaves the view', (tester) async {
      final pane = await pump(tester);
      pane.contents.page.value = 10;
      await tap(tester, pagesButton());
      expect(inView(tester, 10), isTrue);
      final before = tester.getRect(cell(10));

      pane.contents.page.value = 11;
      await tester.pumpAndSettle();
      expect(tester.getRect(cell(10)), before, reason: 'it was in view');

      pane.contents.page.value = 150;
      await tester.pumpAndSettle();
      expect(inView(tester, 150), isTrue);
    });

    testWidgets('is not moved under a pointer, and catches up after', (
      tester,
    ) async {
      final pane = await pump(tester);
      pane.contents.page.value = 10;
      await tap(tester, pagesButton());
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(cell(10)));
      await tester.pumpAndSettle();

      pane.contents.page.value = 150;
      await tester.pumpAndSettle();
      expect(inView(tester, 10), isTrue);
      expect(inView(tester, 150), isFalse);

      await mouse.moveTo(tester.getCenter(find.byKey(const Key('text'))));
      await tester.pumpAndSettle();
      expect(inView(tester, 150), isTrue);
    });
  });

  group('one panel for both parts', () {
    testWidgets('the other button swaps what it shows, the lit one closes it', (
      tester,
    ) async {
      await pump(tester, pages: 30);
      await tap(tester, contentsButton());
      expect(contentsPanel(), findsOneWidget);
      expect(lit(tester, contentsButton()), isTrue);
      expect(lit(tester, pagesButton()), isFalse);
      final at = tester.getRect(contentsPanel());

      await tap(tester, pagesButton());
      expect(contentsPanel(), findsNothing);
      expect(pagesPanel(), findsOneWidget);
      expect(tester.getRect(pagesPanel()), at, reason: 'the same place');
      expect(lit(tester, pagesButton()), isTrue);
      expect(lit(tester, contentsButton()), isFalse);

      await tap(tester, contentsButton());
      expect(contentsPanel(), findsOneWidget);
      expect(pagesPanel(), findsNothing);

      await tap(tester, contentsButton());
      expect(contentsPanel(), findsNothing);
      expect(pagesPanel(), findsNothing);
    });

    testWidgets('beside the text the reader keeps the keyboard: from the '
        'filter it goes back to the text on a swap', (tester) async {
      final pane = await pump(tester, pages: 30);
      await tap(tester, contentsButton());
      expect(pane.text.hasFocus, isFalse, reason: 'the filter has it');
      await tap(tester, pagesButton());
      expect(pane.text.hasFocus, isTrue);
      await tap(tester, pagesButton());
      await tap(tester, pagesButton());
      expect(pane.text.hasFocus, isTrue, reason: 'opened, it takes none');
    });

    testWidgets('the text is not moved by a swap', (tester) async {
      final pane = await pump(tester, pages: 30);
      await tap(tester, contentsButton());
      final text = tester.getRect(find.byKey(const Key('text')));
      await tap(tester, pagesButton());
      expect(tester.getRect(find.byKey(const Key('text'))), text);
      expect(pane.contents.showing, ReaderPanelPart.pages);
    });

    testWidgets('the next file opened has the part it was left on', (
      tester,
    ) async {
      await pump(tester, pages: 30);
      await tap(tester, pagesButton());
      await pump(tester, pages: 40, key: const Key('another'));
      expect(pagesPanel(), findsOneWidget);
      expect(contentsPanel(), findsNothing);
    });

    testWidgets('a file with no contents shows the pages left open', (
      tester,
    ) async {
      await pump(tester, pages: 30);
      await tap(tester, contentsButton());
      await pump(
        tester,
        pages: 30,
        withContents: false,
        key: const Key('another'),
      );
      expect(pagesPanel(), findsOneWidget, reason: 'the part it has');
    });
  });

  group('without the room beside the text', () {
    testWidgets('a pointer has it over the text, closed by a pick', (
      tester,
    ) async {
      final pane = await pump(tester, pages: 30, size: const Size(700, 700));
      await tap(tester, pagesButton());
      expect(pagesPanel(), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const Key('text'))).width,
        700,
        reason: 'over the text, which keeps its width',
      );
      expect(lit(tester, pagesButton()), isTrue);

      await tap(tester, cell(2));
      expect(pane.picked, [2]);
      expect(pagesPanel(), findsNothing);
    });

    testWidgets('over the text it takes the keyboard, for Esc', (tester) async {
      final pane = await pump(tester, pages: 30, size: const Size(700, 700));
      await tap(tester, pagesButton());
      expect(pane.text.hasFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(pagesPanel(), findsNothing);
    });

    testWidgets('a thumb has the sheet, and a pick closes it', (tester) async {
      final pane = await pump(
        tester,
        pages: 30,
        size: const Size(700, 700),
        pointer: false,
      );
      await tap(tester, pagesButton());
      expect(find.byKey(const Key('pages-sheet')), findsOneWidget);
      expect(pagesPanel(), findsNothing);
      await tap(tester, cell(4));
      expect(find.byKey(const Key('pages-sheet')), findsNothing);
      expect(pane.picked, [4]);
    });

    testWidgets('the sheet opens on the page being read', (tester) async {
      final pane = await pump(
        tester,
        pages: 90,
        size: const Size(400, 800),
        pointer: false,
      );
      pane.contents.page.value = 59;
      await tap(tester, pagesButton());
      expect(cell(59), findsOneWidget);
      expect(cell(0), findsNothing);
    });
  });
}
