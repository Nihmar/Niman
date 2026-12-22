// The column a reader's panel takes in the side panel's place: who holds it
// (the last claim of the file on stage, with its panel beside the text), and
// where the panel stands, in the column or in its own pane.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/reader_contents/reader_column.dart';
import 'package:niman/src/ui/reader_contents/reader_column_panel.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/reader_contents/reader_contents_pane.dart';

/// A reader with a panel of two entries, in a pane of [path], and a column to
/// the right of it where the shell would draw the island.
final class _Window extends StatelessWidget {
  const new({
    required this.column,
    required this.contents,
    this.path = '/a.pdf',
    this.nested,
  });

  final ReaderColumn column;
  final ReaderContents contents;
  final String path;

  /// A second reader over the first, as the editor is over its book.
  final ReaderContents? nested;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: ReaderColumnScope(
          column: column,
          child: ReaderColumnFile(
            path: path,
            child: ReaderContentsScope(
              contents: contents,
              child: ReaderContentsHost(
                child: nested == null
                    ? const SizedBox.expand(key: Key('text'))
                    : ReaderContentsScope(
                        contents: nested!,
                        child: const ReaderContentsHost(
                          child: SizedBox.expand(key: Key('over')),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
      ListenableBuilder(
        listenable: column,
        builder: (context, _) => switch (column.held) {
          final claim? => ReaderColumnPanel(claim: claim),
          null => const SizedBox(key: Key('dock'), width: 100),
        },
      ),
    ],
  );
}

void main() {
  setUp(ReaderContents.forget);

  late ReaderColumn column;
  late bool enabled;
  late double across;
  late String? active;
  late bool open;

  ReaderContents contents() => ReaderContents(onPick: (_) {}, onLeave: () {})
    ..load([
      for (var i = 0; i < 3; i++) ReaderContentsEntry(title: 'Chapter $i'),
    ]);

  setUp(() {
    enabled = true;
    across = 1000;
    active = '/a.pdf';
    open = false;
    column = ReaderColumn()
      ..bind(
        enabled: () => enabled,
        across: () => across,
        active: () => active,
        open: () => open,
      );
  });
  tearDown(() => column.dispose());

  final panel = find.byKey(const Key('reader-contents'));
  final island = find.byKey(const Key('reader-island'));
  final dock = find.byKey(const Key('dock'));

  Future<ReaderContents> pump(
    WidgetTester tester, {
    ReaderContents? nested,
    String path = '/a.pdf',
  }) async {
    final reader = contents();
    addTearDown(reader.dispose);
    tester.view
      ..physicalSize = const Size(1400, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(visualDensity: VisualDensity.compact),
        home: Scaffold(
          body: _Window(
            column: column,
            contents: reader,
            nested: nested,
            path: path,
          ),
        ),
      ),
    );
    return reader;
  }

  Future<void> press(WidgetTester tester, ReaderContents reader) async {
    unawaited(reader.press(tester.element(find.byType(Scaffold))));
    await tester.pumpAndSettle();
  }

  testWidgets("a panel beside the text is the column's, not the pane's", (
    tester,
  ) async {
    final reader = await pump(tester);
    await tester.pumpAndSettle();
    expect(column.held, isNull);
    expect(dock, findsOne);

    await press(tester, reader);
    expect(column.held?.contents, same(reader));
    expect(island, findsOne);
    expect(panel, findsOne, reason: 'once, in the column');
    expect(dock, findsNothing);
    expect(
      tester.getRect(find.byKey(const Key('text'))).right,
      tester.getRect(island).left,
      reason: 'the pane is all that is left of the column',
    );
  });

  testWidgets('the room is judged by the width the shell gives, not the '
      "pane's", (tester) async {
    final reader = await pump(tester);
    across = ReaderContents.width + ReaderContents.minTextWidth - 1;
    await tester.pumpAndSettle();
    await press(tester, reader);
    expect(column.held, isNull, reason: 'a pane 1 short of it');
    expect(island, findsNothing);
    expect(panel, findsOne, reason: 'over the text, as a pointer has it');

    await press(tester, reader);
    across += 1;
    // The shell asks as it builds, and the panel is fitted to the answer.
    expect(column.held, isNull);
    await press(tester, reader);
    expect(column.held?.contents, same(reader));
    expect(island, findsOne);
  });

  testWidgets("with the column not enabled the panel is the pane's own, flat "
      'beside the text', (tester) async {
    enabled = false;
    final reader = await pump(tester);
    await tester.pumpAndSettle();
    await press(tester, reader);
    expect(column.held, isNull);
    expect(island, findsNothing);
    expect(panel, findsOne);
    expect(dock, findsOne);
    // The window made wide for the column: it moves there.
    enabled = true;
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('another file on stage holds nothing', (tester) async {
    final reader = await pump(tester);
    await press(tester, reader);
    expect(column.held, isNotNull);
    active = '/b.pdf';
    expect(column.held, isNull);
    active = null;
    expect(column.held, isNull);
  });

  testWidgets('the last claim of the file is the one that holds the column: '
      'a reader over its book', (tester) async {
    final over = contents();
    addTearDown(over.dispose);
    final reader = await pump(tester, nested: over);
    await tester.pumpAndSettle();
    await press(tester, reader);
    expect(
      column.held,
      isNull,
      reason: 'the editor is over the book: its panel is what would hold',
    );
    await press(tester, over);
    expect(column.held?.contents, same(over));
    expect(island, findsOne);
  });

  testWidgets('a reader gone lets the column go', (tester) async {
    final reader = await pump(tester);
    await press(tester, reader);
    expect(column.held, isNotNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(column.held, isNull);
  });

  testWidgets('closing the panel from the column puts it away', (tester) async {
    final reader = await pump(tester);
    await press(tester, reader);
    reader.close();
    await tester.pumpAndSettle();
    expect(column.held, isNull);
    expect(panel, findsNothing);
    expect(dock, findsOne);
    expect(reader.beside, isFalse);
  });

  group('with the side panel open', () {
    setUp(() => open = true);

    testWidgets('the panel is there without being asked for', (tester) async {
      final reader = await pump(tester);
      await tester.pumpAndSettle();
      expect(column.held?.contents, same(reader));
      expect(island, findsOne);
      expect(panel, findsOne);
      expect(dock, findsNothing);
    });

    testWidgets('shut by the reader it stays shut, for the next file too, and '
        'the file keeps the column', (tester) async {
      final reader = await pump(tester);
      await tester.pumpAndSettle();
      reader.close();
      await tester.pumpAndSettle();
      expect(column.held, isNull);
      expect(column.reader?.contents, same(reader));

      final next = contents();
      addTearDown(next.dispose);
      next.fit(1000, phone: false, unasked: true);
      expect(next.beside, isFalse);
    });

    testWidgets('its place is kept while the file is read', (tester) async {
      final reader = await pump(tester);
      reader.expect(coming: true);
      await tester.pumpAndSettle();
      expect(column.held?.contents, same(reader));
      expect(island, findsOne);
      expect(panel, findsNothing);

      reader.load([const ReaderContentsEntry(title: 'One')]);
      await tester.pumpAndSettle();
      expect(panel, findsOne);
    });

    testWidgets('a file that turns out to have no contents gives it back', (
      tester,
    ) async {
      final reader = await pump(tester);
      reader.expect(coming: true);
      await tester.pumpAndSettle();
      expect(island, findsOne);
      reader.load(const []);
      await tester.pumpAndSettle();
      expect(column.held, isNull);
      expect(island, findsNothing);
      expect(reader.offers, isFalse);
    });

    test('a pane of its own does not open one by itself', () {
      final reader = contents()..fit(1000, phone: false);
      addTearDown(reader.dispose);
      expect(reader.beside, isFalse);
    });
  });

  testWidgets("a file's contents that arrive after the frame are told", (
    tester,
  ) async {
    final reader = ReaderContents(onPick: (_) {}, onLeave: () {});
    addTearDown(reader.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: _Window(column: column, contents: reader),
        ),
      ),
    );
    await tester.pumpAndSettle();
    var told = 0;
    column.addListener(() => told++);
    reader.load([const ReaderContentsEntry(title: 'One')]);
    expect(told, 0, reason: 'not while a widget may be building');
    await tester.pump();
    expect(told, greaterThan(0));
  });
}
