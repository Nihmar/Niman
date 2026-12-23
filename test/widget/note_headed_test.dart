// The head a note scrolls with (`NoteHeaded`): what is done over it reaches
// the note's scroll, and a head that changes size off the pane moves nothing
// on it. The panel it carries in the app is covered by the frontmatter tests.
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/ui/note_headed.dart';

const _head = Key('head');

/// A pane 400 tall of rows 50 tall, under a head [extent] tall.
Widget _pane(
  ScrollController scroll, {
  double? extent = 120,
  int rows = 40,
  Object note = 'a',
  Widget? child,
}) => MaterialApp(
  home: Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 300,
      height: 400,
      child: NoteHeaded(
        note: note,
        scroll: scroll,
        head: extent == null
            ? null
            : Material(
                key: _head,
                color: Colors.amber,
                child: SizedBox(height: extent, child: child),
              ),
        builder: (context, headExtent) => ListView.builder(
          controller: scroll,
          padding: EdgeInsets.only(top: headExtent),
          itemExtent: 50,
          itemCount: rows,
          itemBuilder: (context, index) => Text('row $index'),
        ),
      ),
    ),
  ),
);

void main() {
  late ScrollController scroll;
  setUp(() => scroll = ScrollController());
  tearDown(() => scroll.dispose());

  double topOf(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  testWidgets('the note starts under the head from the first frame', (
    tester,
  ) async {
    await tester.pumpWidget(_pane(scroll));
    expect(topOf(tester, 'row 0'), 120);
    await tester.pumpWidget(_pane(scroll, extent: 90));
    expect(topOf(tester, 'row 0'), 90);
    await tester.pumpWidget(_pane(scroll, extent: null));
    expect(topOf(tester, 'row 0'), 0);
  });

  testWidgets('a head that grows, shrinks or goes off the pane moves no text', (
    tester,
  ) async {
    await tester.pumpWidget(_pane(scroll));
    scroll.jumpTo(500);
    await tester.pump();
    final top = topOf(tester, 'row 10');
    for (final extent in <double?>[200, 60, null, 120]) {
      await tester.pumpWidget(_pane(scroll, extent: extent));
      await tester.pump();
      expect(topOf(tester, 'row 10'), top, reason: 'a head of $extent');
    }
    // Another note's head is no change in this one's.
    await tester.pumpWidget(_pane(scroll, extent: 200, note: 'b'));
    expect(scroll.offset, 500);
  });

  testWidgets('a finger dragged on the head scrolls the note, and a tap is '
      'the head’s', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _pane(
        scroll,
        child: InkWell(onTap: () => taps++, child: const Text('tap')),
      ),
    );
    await tester.tap(find.text('tap'));
    expect(taps, 1);
    await tester.drag(find.byKey(_head), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(scroll.offset, greaterThan(50));
    expect(tester.getTopLeft(find.byKey(_head)).dy, -scroll.offset);
    expect(taps, 1);
    // Where it is drawn is where it is hit.
    await tester.tapAt(Offset(20, 115 - scroll.offset));
    expect(taps, 2);
  });

  testWidgets('a wheel over the head scrolls the note', (tester) async {
    await tester.pumpWidget(_pane(scroll));
    final mouse = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(tester.getCenter(find.byKey(_head)));
    await tester.sendEventToBinding(mouse.scroll(const Offset(0, 70)));
    await tester.pumpAndSettle();
    expect(scroll.offset, 70);
  });

  testWidgets('a field in the head typed into comes back on the pane', (
    tester,
  ) async {
    await tester.pumpWidget(_pane(scroll, child: const TextField()));
    await tester.showKeyboard(find.byType(TextField));
    scroll.jumpTo(300);
    await tester.pump();
    tester.testTextInput.enterText('x');
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(EditableText)).top, isNonNegative);
  });

  testWidgets('a head off the pane is not read by a screen reader', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_pane(scroll, child: const Text('the head')));
    expect(find.semantics.byLabel('the head'), findsOne);
    scroll.jumpTo(300);
    await tester.pump();
    expect(find.semantics.byLabel('the head'), findsNothing);
    scroll.jumpTo(0);
    await tester.pump();
    expect(find.semantics.byLabel('the head'), findsOne);
    semantics.dispose();
  });
}
