// A file's bookmarks in the reader's panel and sheet (#1573), beside its
// contents: the switch between the two, the filter, a row's menu.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/reader_contents/reader_bookmarks.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';
import 'package:niman/src/ui/strings.dart';

/// Bookmarks set by the test, what is done with them recorded.
final class _Bookmarks extends ChangeNotifier implements ReaderBookmarks {
  new(this._rows);

  @override
  List<ReaderBookmark> get rows => _rows;
  List<ReaderBookmark> _rows;
  set rows(List<ReaderBookmark> rows) {
    _rows = rows;
    notifyListeners();
  }

  @override
  final ValueNotifier<int> current = ValueNotifier<int>(-1);

  final List<String> done = [];

  @override
  void open(int index) => done.add('open $index');

  @override
  Future<void> rename(BuildContext context, int index) async =>
      done.add('rename $index');

  @override
  Future<void> copyLink(BuildContext context, int index) async =>
      done.add('copy $index');

  @override
  Future<void> remove(BuildContext context, int index) async {
    rows = [...rows]..removeAt(index);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('gone')));
  }

  @override
  void dispose() {
    current.dispose();
    super.dispose();
  }
}

void main() {
  setUp(ReaderContents.forget);

  const chapters = [
    ReaderContentsEntry(title: 'Chapter 1', at: '0%'),
    ReaderContentsEntry(title: 'Chapter 2', at: '50%'),
  ];
  const three = [
    ReaderBookmark(name: 'Start', words: 'It begins', at: 'Chapter 1, 0%'),
    ReaderBookmark(name: 'Café', words: 'They met', at: 'Chapter 1, 20%'),
    ReaderBookmark(name: 'End', words: 'So it went', at: 'Chapter 2, 98%'),
  ];

  Finder row(int index) => find.byKey(Key('reader-bookmark-$index'));
  Finder chapter(int index) => find.byKey(Key('reader-contents-$index'));
  final button = find.byKey(const Key('button'));
  final panel = find.byKey(const Key('reader-contents'));
  final sheet = find.byKey(const Key('reader-contents-sheet'));
  final filter = find.byKey(const Key('reader-bookmarks-filter'));
  final toBookmarks = find.byKey(const Key('reader-panel-bookmarks'));
  final toContents = find.byKey(const Key('reader-panel-contents'));
  final menu = find.byKey(const Key('reader-bookmark-menu'));

  Future<(ReaderContents, _Bookmarks, List<int>)> pump(
    WidgetTester tester, {
    List<ReaderBookmark> bookmarks = three,
    List<ReaderContentsEntry> entries = chapters,
    Size size = const Size(1200, 700),
    bool pointer = true,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final kept = _Bookmarks(bookmarks);
    final picked = <int>[];
    final contents = ReaderContents(onPick: picked.add, onLeave: () {})
      ..load(entries)
      ..bookmarks = kept;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          visualDensity: pointer
              ? VisualDensity.compact
              : VisualDensity.standard,
        ),
        home: Scaffold(
          body: ReaderContentsScope(
            contents: contents,
            child: Column(
              children: [
                const Expanded(
                  child: ReaderContentsHost(child: SizedBox.expand()),
                ),
                Builder(
                  builder: (context) => IconButton(
                    key: const Key('button'),
                    icon: const Icon(Icons.toc),
                    onPressed: () => contents.press(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      contents.dispose();
      kept.dispose();
    });
    await tester.pumpAndSettle();
    return (contents, kept, picked);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('the switch goes from the contents to the bookmarks and back', (
    tester,
  ) async {
    final (contents, _, _) = await pump(tester);
    await tap(tester, button);
    expect(chapter(0), findsOneWidget);
    expect(row(0), findsNothing);

    await tap(tester, toBookmarks);
    expect(contents.showing, ReaderPanelPart.bookmarks);
    expect(row(2), findsOneWidget);
    expect(chapter(0), findsNothing);

    await tap(tester, toContents);
    expect(chapter(0), findsOneWidget);

    // The button of the row puts either away, and brings back the last seen.
    await tap(tester, toBookmarks);
    await tap(tester, button);
    expect(panel, findsNothing);
    await tap(tester, button);
    expect(row(0), findsOneWidget);
  });

  testWidgets('a file without bookmarks to have keeps the plain head', (
    tester,
  ) async {
    final (contents, _, _) = await pump(tester);
    contents.bookmarks = null;
    await tap(tester, button);
    expect(chapter(0), findsOneWidget);
    expect(toBookmarks, findsNothing);
    expect(find.text(AppStrings.outlineTooltip), findsWidgets);
  });

  testWidgets('a pick goes there', (tester) async {
    final (_, kept, picked) = await pump(tester);
    await tap(tester, button);
    await tap(tester, toBookmarks);
    await tap(tester, row(1));
    expect(kept.done, ['open 1']);
    expect(picked, isEmpty);
    expect(panel, findsOneWidget);
  });

  testWidgets('the filter finds by name and by words, whatever the accents', (
    tester,
  ) async {
    final (_, kept, _) = await pump(tester);
    await tap(tester, button);
    await tap(tester, toBookmarks);
    String count() => tester
        .widget<Text>(find.byKey(const Key('reader-bookmarks-count')))
        .data!;
    expect(count(), '3');
    await tester.enterText(filter, 'cafe');
    await tester.pumpAndSettle();
    expect(row(1), findsOneWidget);
    expect(row(0), findsNothing);
    expect(count(), '1 / 3');
    await tester.enterText(filter, 'went');
    await tester.pumpAndSettle();
    expect(row(2), findsOneWidget);
    // The list changing under it keeps what is asked.
    kept.rows = three.sublist(1);
    await tester.pumpAndSettle();
    expect(row(1), findsOneWidget);
    expect(count(), '1 / 2');
    await tester.testTextInput.receiveAction(TextInputAction.go);
    await tester.pumpAndSettle();
    expect(kept.done, ['open 1']);
    await tester.enterText(filter, 'nowhere');
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.searchNoMatches), findsOneWidget);
  });

  testWidgets('none yet says how one is put; the list stays with the last '
      'taken away', (tester) async {
    final (contents, kept, _) = await pump(
      tester,
      bookmarks: three.sublist(0, 1),
    );
    await tap(tester, button);
    await tap(tester, toBookmarks);
    kept.rows = const [];
    await tester.pumpAndSettle();
    expect(contents.showing, ReaderPanelPart.bookmarks);
    expect(find.text(AppStrings.bookmarksEmpty), findsOneWidget);
    expect(filter, findsNothing);
    kept.rows = three;
    await tester.pumpAndSettle();
    expect(row(2), findsOneWidget);
  });

  testWidgets('a file with no contents opens at its bookmarks', (tester) async {
    final (contents, _, _) = await pump(tester, entries: const []);
    // A book's can be given some, or could but for a reason.
    contents.edit = (run: null, reason: 'read only');
    await tester.pump();
    expect(contents.canShow(ReaderPanelPart.contents), isTrue);
    await tap(tester, button);
    expect(row(0), findsOneWidget);
    await tap(tester, toContents);
    expect(find.text(AppStrings.epubContentsNone), findsOneWidget);
    await tap(tester, toBookmarks);
    expect(row(0), findsOneWidget);
    await tap(tester, button);
    expect(panel, findsNothing);
  });

  testWidgets('a file with no contents to have lists its bookmarks alone '
      '(#1574)', (tester) async {
    await pump(tester, entries: const []);
    await tap(tester, button);
    expect(row(0), findsOneWidget);
    expect(find.byKey(const Key('reader-panel-switch')), findsNothing);
    expect(find.text(AppStrings.bookmarks), findsOneWidget);
    await tap(tester, button);
    expect(panel, findsNothing);
  });

  testWidgets("a row's menu is behind its button, a right click and a long "
      'press', (tester) async {
    final (_, kept, _) = await pump(tester);
    await tap(tester, button);
    await tap(tester, toBookmarks);
    await tap(tester, find.byKey(const Key('reader-bookmark-more-1')));
    expect(menu, findsOneWidget);
    final remove = find.byKey(const Key('reader-bookmark-remove'));
    final scheme = Theme.of(tester.element(remove)).colorScheme;
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: remove,
              matching: find.text(AppStrings.actionDelete),
            ),
          )
          .style
          ?.color,
      scheme.error,
    );
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: remove,
              matching: find.byIcon(Icons.delete_outline),
            ),
          )
          .color,
      scheme.error,
    );
    await tap(tester, find.byKey(const Key('reader-bookmark-rename')));
    expect(kept.done, ['rename 1']);

    await tester.tap(row(0), buttons: kSecondaryMouseButton);
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('reader-bookmark-copyLink')));
    expect(kept.done.last, 'copy 0');

    await tester.longPress(row(2));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('reader-bookmark-remove')));
    expect(kept.rows, three.sublist(0, 2));
    expect(kept.done, ['rename 1', 'copy 0'], reason: 'none was opened');
  });

  testWidgets('a menu acts on its own bookmark when a sync changes the list '
      'under it', (tester) async {
    final (_, kept, _) = await pump(tester);
    await tap(tester, button);
    await tap(tester, toBookmarks);
    await tap(tester, find.byKey(const Key('reader-bookmark-more-1')));
    kept.rows = three.sublist(1);
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('reader-bookmark-rename')));
    expect(kept.done, ['rename 0']);

    await tap(tester, find.byKey(const Key('reader-bookmark-more-0')));
    kept.rows = three.sublist(2);
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('reader-bookmark-remove')));
    expect(kept.rows, three.sublist(2), reason: 'it was gone already');
  });

  group('for a thumb', () {
    const phone = Size(400, 800);

    testWidgets('the sheet has both, and a pick closes it', (tester) async {
      final (_, kept, picked) = await pump(tester, size: phone, pointer: false);
      await tap(tester, button);
      expect(sheet, findsOneWidget);
      expect(chapter(1), findsOneWidget);
      await tap(tester, toBookmarks);
      expect(tester.getSize(row(0)).height, greaterThanOrEqualTo(48));
      await tap(tester, row(2));
      expect(sheet, findsNothing);
      expect(kept.done, ['open 2']);
      expect(picked, isEmpty);

      // Opened again where it was left.
      await tap(tester, button);
      expect(row(0), findsOneWidget);
      await tap(tester, toContents);
      await tap(tester, chapter(1));
      expect(picked, [1]);
    });

    testWidgets('one taken away says so over the sheet', (tester) async {
      await pump(tester, size: phone, pointer: false);
      await tap(tester, button);
      await tap(tester, toBookmarks);
      await tap(tester, find.byKey(const Key('reader-bookmark-more-0')));
      await tap(tester, find.byKey(const Key('reader-bookmark-remove')));
      expect(find.text('gone').hitTestable(), findsOneWidget);
      expect(row(1), findsOneWidget);
      expect(row(2), findsNothing);
    });
  });
}
