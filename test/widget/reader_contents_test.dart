// The contents of a book or a PDF in the reader's own pane: a panel beside
// the text that follows the reading, the same over the text where there is
// no room for both, a sheet for a thumb, with a filter the keyboard drives.
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_row.dart';
import 'package:niman/src/ui/strings.dart';

/// A pane that reads nothing, with a button where a reader's row is.
final class _Pane extends StatefulWidget {
  const new(this.entries, {this.at = -1, this.foot = 0, super.key});

  final List<ReaderContentsEntry> entries;
  final int at;
  final double foot;

  @override
  State<_Pane> createState() => _PaneState();
}

final class _PaneState extends State<_Pane> {
  final List<int> picked = [];
  final FocusNode text = FocusNode(debugLabel: 'text');
  int moves = 0;

  late final ReaderContents contents = ReaderContents(
    onPick: picked.add,
    onLeave: text.requestFocus,
    onMoves: () => moves++,
  )..load(widget.entries, at: widget.at);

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
            foot: widget.foot,
            child: Focus(
              focusNode: text,
              autofocus: true,
              child: const SizedBox.expand(key: Key('text')),
            ),
          ),
        ),
        Builder(
          builder: (inner) => IconButton(
            key: const Key('button'),
            isSelected: ReaderContentsScope.shownOf(inner),
            icon: const Icon(Icons.toc),
            onPressed: () => contents.press(context),
          ),
        ),
      ],
    ),
  );
}

void main() {
  setUp(ReaderContents.forget);

  List<ReaderContentsEntry> chapters(int count) => [
    for (var i = 0; i < count; i++)
      ReaderContentsEntry(
        title: 'Chapter ${i + 1}',
        depth: i % 10 == 0 ? 0 : 1,
        at: '${i * 100 ~/ count}%',
      ),
  ];

  Finder panel() => find.byKey(const Key('reader-contents'));
  Finder row(int index) => find.byKey(Key('reader-contents-$index'));
  Finder button() => find.byKey(const Key('button'));
  Finder filter() => find.byKey(const Key('reader-contents-filter'));

  String count(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const Key('reader-contents-count'))).data!;

  /// The rows on screen: those laid out past its edge do not count.
  bool inView(WidgetTester tester, int index) {
    if (row(index).evaluate().isEmpty) return false;
    final list = tester.getRect(find.byKey(const Key('reader-contents-list')));
    final at = tester.getRect(row(index));
    return at.top >= list.top - 0.5 && at.bottom <= list.bottom + 0.5;
  }

  Color? fill(WidgetTester tester, int index) => tester
      .widget<Material>(
        find.descendant(of: row(index), matching: find.byType(Material)),
      )
      .color;

  bool ringed(WidgetTester tester, int index) {
    final shape =
        tester
                .widget<Material>(
                  find.descendant(
                    of: row(index),
                    matching: find.byType(Material),
                  ),
                )
                .shape!
            as RoundedRectangleBorder;
    return shape.side != BorderSide.none;
  }

  Future<_PaneState> pump(
    WidgetTester tester,
    List<ReaderContentsEntry> entries, {
    Size size = const Size(1200, 700),
    int at = -1,
    double foot = 0,
    bool pointer = true,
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
          body: _Pane(entries, key: key, at: at, foot: foot),
        ),
      ),
    );
    return tester.state<_PaneState>(find.byType(_Pane));
  }

  Future<void> press(WidgetTester tester) async {
    await tester.tap(button());
    await tester.pumpAndSettle();
  }

  group('beside the text', () {
    testWidgets('the button opens it, says so, and closes it', (tester) async {
      final pane = await pump(tester, chapters(60));
      expect(panel(), findsNothing);
      expect(tester.widget<IconButton>(button()).isSelected, isFalse);

      await press(tester);
      expect(tester.getSize(panel()).width, ReaderContents.width);
      expect(
        tester.getRect(find.byKey(const Key('text'))).right,
        tester.getRect(panel()).left,
        reason: 'the text gives the room, and is not covered',
      );
      expect(tester.widget<IconButton>(button()).isSelected, isTrue);
      expect(pane.moves, 1);

      await press(tester);
      expect(panel(), findsNothing);
      expect(tester.widget<IconButton>(button()).isSelected, isFalse);
      expect(pane.moves, 2);
      expect(pane.text.hasFocus, isTrue);
    });

    testWidgets('its own button closes it', (tester) async {
      await pump(tester, chapters(3));
      await press(tester);
      await tester.tap(find.byKey(const Key('reader-contents-close')));
      await tester.pumpAndSettle();
      expect(panel(), findsNothing);
    });

    testWidgets('opens at the entry being read, which is marked', (
      tester,
    ) async {
      await pump(tester, chapters(60), at: 40);
      await press(tester);
      expect(inView(tester, 40), isTrue);
      expect(inView(tester, 37), isTrue, reason: 'with those before it');
      expect(row(0), findsNothing, reason: 'the rest is not built');
      expect(fill(tester, 40), isNot(Colors.transparent));
      expect(fill(tester, 39), Colors.transparent);
      expect(count(tester), '41 / 60');
    });

    testWidgets('the list goes up and down from where it opened', (
      tester,
    ) async {
      await pump(tester, chapters(60), at: 40);
      await press(tester);
      await tester.scrollUntilVisible(row(0), -200, scrollable: _list());
      expect(inView(tester, 0), isTrue);
      await tester.scrollUntilVisible(row(59), 200, scrollable: _list());
      expect(inView(tester, 59), isTrue);
    });

    testWidgets('a pick goes there, and it stays', (tester) async {
      final pane = await pump(tester, chapters(60), at: 0);
      await press(tester);
      await tester.tap(row(4));
      await tester.pumpAndSettle();
      expect(pane.picked, [4]);
      expect(panel(), findsOneWidget);
      expect(pane.text.hasFocus, isTrue, reason: 'the keys scroll the text');
    });

    testWidgets('an entry with no place is off', (tester) async {
      final pane = await pump(tester, const [
        ReaderContentsEntry(title: 'Nowhere', enabled: false),
        ReaderContentsEntry(title: 'Somewhere'),
      ]);
      await press(tester);
      await tester.tap(row(0));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(pane.picked, isNot(contains(0)));
    });

    testWidgets('follows the reading, moving only when it has to', (
      tester,
    ) async {
      final pane = await pump(tester, chapters(60), at: 20);
      await press(tester);
      final before = tester.getRect(row(22));

      pane.contents.current.value = 22;
      await tester.pumpAndSettle();
      expect(fill(tester, 22), isNot(Colors.transparent));
      expect(fill(tester, 20), Colors.transparent);
      expect(tester.getRect(row(22)), before, reason: 'it was in view');

      pane.contents.current.value = 55;
      await tester.pumpAndSettle();
      expect(inView(tester, 55), isTrue);
      expect(count(tester), '56 / 60');
    });

    testWidgets('is not moved under a pointer', (tester) async {
      final pane = await pump(tester, chapters(60), at: 20);
      await press(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(row(20)));
      await tester.pumpAndSettle();

      pane.contents.current.value = 55;
      await tester.pumpAndSettle();
      expect(inView(tester, 20), isTrue);
      expect(inView(tester, 55), isFalse);

      await mouse.moveTo(tester.getCenter(find.byKey(const Key('text'))));
      pane.contents.current.value = 54;
      await tester.pumpAndSettle();
      expect(inView(tester, 54), isTrue);
    });

    testWidgets('catches up once the pointer has left', (tester) async {
      final pane = await pump(tester, chapters(60), at: 10);
      await press(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(row(10)));
      addTearDown(mouse.removePointer);
      await tester.pump();
      pane.contents.current.value = 50;
      await tester.pumpAndSettle();
      expect(inView(tester, 50), isFalse);
      await mouse.moveTo(tester.getCenter(find.byKey(const Key('text'))));
      await tester.pumpAndSettle();
      expect(inView(tester, 50), isTrue);
    });

    testWidgets('a row holds its title in the bold the system asks for', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(boldText: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pump(tester, chapters(5), at: 1);
      await press(tester);
      final metrics = tester
          .widget<ReaderContentsRow>(find.byType(ReaderContentsRow).first)
          .metrics;
      expect(metrics.bold, isTrue);
    });

    testWidgets('keeps clear of what covers its bottom', (tester) async {
      final pane = await pump(tester, chapters(60), at: 10, foot: 80);
      await press(tester);
      pane.contents.current.value = 59;
      await tester.pumpAndSettle();
      final list = tester.getRect(
        find.byKey(const Key('reader-contents-list')),
      );
      expect(tester.getRect(row(59)).bottom, closeTo(list.bottom - 80, 0.5));
    });

    testWidgets('a long title has two lines, and the same height once read', (
      tester,
    ) async {
      final title = List.filled(30, 'words').join(' ');
      final pane = await pump(tester, [
        const ReaderContentsEntry(title: 'Short', at: '0%'),
        ReaderContentsEntry(title: title, at: '50%'),
      ], at: 0);
      await press(tester);
      final before = tester.getRect(row(1));
      expect(before.height, greaterThan(tester.getSize(row(0)).height));
      pane.contents.current.value = 1;
      await tester.pumpAndSettle();
      expect(tester.getRect(row(1)), before);
    });

    testWidgets('the next file opened has it as it was left', (tester) async {
      await pump(tester, chapters(3));
      await press(tester);
      await pump(tester, chapters(5), key: const Key('another'));
      expect(panel(), findsOneWidget);
      await press(tester);
      await pump(tester, chapters(5), key: const Key('a third'));
      expect(panel(), findsNothing);
    });

    testWidgets('a file without contents has none', (tester) async {
      await pump(tester, chapters(3));
      await press(tester);
      await pump(tester, const [], key: const Key('another'));
      expect(panel(), findsNothing);
    });
  });

  group('its editing', () {
    final edit = find.byKey(const Key('reader-contents-edit'));

    testWidgets('a file that has none has no button for it', (tester) async {
      await pump(tester, chapters(3));
      await press(tester);
      expect(edit, findsNothing);
    });

    testWidgets('is in the head, or off with the reason', (tester) async {
      final pane = await pump(tester, chapters(3));
      var edits = 0;
      await press(tester);
      pane.contents.edit = (run: () => edits++, reason: null);
      await tester.pumpAndSettle();
      expect(
        tester.widget<IconButton>(edit).tooltip,
        AppStrings.epubContentsEdit,
      );
      await tester.tap(edit);
      expect(edits, 1);
      pane.contents.edit = (run: null, reason: 'Signed.');
      await tester.pumpAndSettle();
      expect(tester.widget<IconButton>(edit).onPressed, isNull);
      expect(tester.widget<IconButton>(edit).tooltip, 'Signed.');
    });

    testWidgets('takes the place of the sheet', (tester) async {
      final pane = await pump(
        tester,
        chapters(3),
        size: const Size(400, 800),
        pointer: false,
      );
      var edits = 0;
      pane.contents.edit = (run: () => edits++, reason: null);
      await press(tester);
      await tester.tap(edit);
      await tester.pumpAndSettle();
      expect(edits, 1);
      expect(find.byKey(const Key('reader-contents-sheet')), findsNothing);
      expect(pane.picked, isEmpty);
    });

    testWidgets('no contents show when asked for, where they can be given', (
      tester,
    ) async {
      // Left open by the file before: it is not opened with nothing in it.
      await pump(tester, chapters(3));
      await press(tester);
      final pane = await pump(tester, const [], key: const Key('another'));
      final contents = pane.contents;
      expect(contents.canShow(ReaderPanelPart.contents), isFalse);
      expect(contents.offers, isFalse);
      var edits = 0;
      contents.edit = (run: () => edits++, reason: null);
      await tester.pumpAndSettle();
      expect(contents.canShow(ReaderPanelPart.contents), isTrue);
      expect(contents.offers, isFalse);
      expect(panel(), findsNothing);

      await press(tester);
      expect(find.text(AppStrings.epubContentsNone), findsOneWidget);
      expect(contents.offers, isTrue);
      await press(tester);
      expect(panel(), findsNothing);
      expect(contents.offers, isFalse);
      await press(tester);
      expect(filter(), findsNothing);
      await tester.tap(find.byKey(const Key('reader-contents-give')));
      expect(edits, 1);
      // Given some, the panel lists them.
      contents.load(chapters(2));
      await tester.pumpAndSettle();
      expect(row(1), findsOneWidget);
      expect(find.text(AppStrings.epubContentsNone), findsNothing);

      contents.load(const []);
      await tester.pumpAndSettle();
      await press(tester);
      expect(find.text(AppStrings.epubContentsNone), findsOneWidget);
      contents.edit = (run: null, reason: 'Signed.');
      await tester.pumpAndSettle();
      expect(panel(), findsNothing);
      expect(contents.offers, isFalse);
    });
  });

  group('the filter', () {
    testWidgets('has the keyboard, and finds whatever the accents', (
      tester,
    ) async {
      await pump(tester, const [
        ReaderContentsEntry(title: 'Part one'),
        ReaderContentsEntry(title: "L'Été noir", depth: 1),
        ReaderContentsEntry(title: 'Winter', depth: 1),
      ], at: 0);
      await press(tester);
      expect(tester.widget<TextField>(filter()).focusNode!.hasFocus, isTrue);
      await tester.enterText(filter(), 'ETE no');
      await tester.pumpAndSettle();
      expect(row(1), findsOneWidget);
      expect(row(0), findsNothing);
      expect(row(2), findsNothing);
      expect(count(tester), '1 / 3');
    });

    testWidgets('leaves the keys to an input method composing a word', (
      tester,
    ) async {
      await pump(tester, chapters(60), at: 10);
      await press(tester);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '4',
          selection: TextSelection.collapsed(offset: 1),
          composing: TextRange(start: 0, end: 1),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(filter()).controller!.text, '4');
    });

    testWidgets('says when nothing matches', (tester) async {
      await pump(tester, chapters(3));
      await press(tester);
      await tester.enterText(filter(), 'zzz');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('reader-contents-none')), findsOneWidget);
      expect(count(tester), '0 / 3');
    });

    testWidgets('Enter goes to the first found, and stays for the next', (
      tester,
    ) async {
      final pane = await pump(tester, chapters(60), at: 0);
      await press(tester);
      await tester.enterText(filter(), 'chapter 4');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await tester.pumpAndSettle();
      expect(pane.picked, [3, 39]);
      expect(tester.widget<TextField>(filter()).focusNode!.hasFocus, isTrue);
    });

    testWidgets('the arrows move from the entry being read', (tester) async {
      final pane = await pump(tester, chapters(60), at: 20);
      await press(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(ringed(tester, 21), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(ringed(tester, 19), isTrue);
      expect(ringed(tester, 21), isFalse);
      expect(pane.picked, isEmpty);

      for (var i = 0; i < 40; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(ringed(tester, 59), isTrue);
      expect(inView(tester, 59), isTrue, reason: 'the list went along');
    });

    testWidgets('Esc clears it, back at the entry read, then goes to the '
        'text', (tester) async {
      final pane = await pump(tester, chapters(60), at: 40);
      await press(tester);
      await tester.enterText(filter(), 'chapter 1');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(filter()).controller!.text, isEmpty);
      expect(inView(tester, 40), isTrue);
      expect(pane.text.hasFocus, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(pane.text.hasFocus, isTrue);
      expect(panel(), findsOneWidget, reason: 'it stays while reading');
    });
  });

  group('with no room for both', () {
    const narrow = Size(700, 700);

    testWidgets('it is over the text, and a pick closes it', (tester) async {
      final pane = await pump(tester, chapters(60), size: narrow, at: 0);
      final text = tester.getRect(find.byKey(const Key('text')));
      await press(tester);
      expect(panel(), findsOneWidget);
      expect(tester.getRect(find.byKey(const Key('text'))), text);
      expect(tester.widget<IconButton>(button()).isSelected, isTrue);
      await tester.tap(row(3));
      await tester.pumpAndSettle();
      expect(pane.picked, [3]);
      expect(panel(), findsNothing);
      expect(pane.text.hasFocus, isTrue);
      expect(pane.moves, 0, reason: 'the text did not move');
    });

    testWidgets('a click on the text, and Esc, close it', (tester) async {
      final pane = await pump(tester, chapters(60), size: narrow);
      await press(tester);
      await tester.tapAt(const Offset(40, 300));
      await tester.pumpAndSettle();
      expect(panel(), findsNothing);
      await press(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(panel(), findsNothing);
      expect(pane.text.hasFocus, isTrue);
    });

    testWidgets('a panel beside the text is not left over a narrowed one', (
      tester,
    ) async {
      await pump(tester, chapters(60));
      await press(tester);
      await pump(tester, chapters(60), size: narrow);
      await tester.pumpAndSettle();
      expect(panel(), findsNothing);
      expect(tester.widget<IconButton>(button()).isSelected, isFalse);
      await pump(tester, chapters(60));
      await tester.pumpAndSettle();
      expect(panel(), findsOneWidget);
    });

    testWidgets('a pane narrower than the panel leaves some text bare', (
      tester,
    ) async {
      await pump(tester, chapters(60), size: const Size(280, 700));
      await press(tester);
      expect(tester.getRect(panel()).left, 48);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
  });

  group('for a thumb', () {
    testWidgets('a sheet, at the entry being read, with the filter', (
      tester,
    ) async {
      final pane = await pump(
        tester,
        chapters(60),
        size: const Size(400, 800),
        at: 40,
        pointer: false,
      );
      await press(tester);
      expect(panel(), findsNothing);
      expect(find.byKey(const Key('reader-contents-sheet')), findsOneWidget);
      expect(inView(tester, 40), isTrue);
      expect(tester.getSize(row(40)).height, greaterThanOrEqualTo(48));
      expect(
        tester.widget<TextField>(filter()).focusNode!.hasFocus,
        isFalse,
        reason: 'the keyboard does not cover the list unasked',
      );
      await tester.enterText(filter(), '12');
      await tester.pumpAndSettle();
      await tester.tap(row(11));
      await tester.pumpAndSettle();
      expect(pane.picked, [11]);
      expect(find.byKey(const Key('reader-contents-sheet')), findsNothing);
    });

    testWidgets('a phone on its side has the sheet, wide as it is', (
      tester,
    ) async {
      await pump(
        tester,
        chapters(60),
        size: const Size(900, 400),
        pointer: false,
      );
      await press(tester);
      expect(panel(), findsNothing);
      expect(find.byKey(const Key('reader-contents-sheet')), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('on its side, the keyboard leaves the filter and the list', (
      tester,
    ) async {
      await pump(
        tester,
        chapters(60),
        size: const Size(800, 360),
        pointer: false,
      );
      await press(tester);
      expect(find.byKey(const Key('reader-contents-count')), findsOneWidget);
      await tester.showKeyboard(filter());
      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpAndSettle();
      // A column too high for its room throws.
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('reader-contents-count')), findsNothing);
      expect(tester.getRect(filter()).bottom, lessThan(160));
      expect(tester.widget<TextField>(filter()).focusNode!.hasFocus, isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('a tablet with the room has the panel', (tester) async {
      await pump(
        tester,
        chapters(60),
        size: const Size(1200, 800),
        pointer: false,
      );
      await press(tester);
      expect(panel(), findsOneWidget);
      expect(
        tester.widget<TextField>(filter()).focusNode!.hasFocus,
        isFalse,
        reason: 'no keyboard on screen unasked',
      );
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });
}

Finder _list() => find.descendant(
  of: find.byKey(const Key('reader-contents-list')),
  matching: find.byType(Scrollable),
);
