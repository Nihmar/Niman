// The palette's two modes for moving through a note (#1395): Go to heading,
// the headings filtered as typed and indented by level, and Go to line, a
// `line` or `line:column` with its landing place under the field.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/editor/outline_steps.dart';
import 'package:niman/src/ui/palette/heading_palette.dart';
import 'package:niman/src/ui/palette/line_palette.dart';

const _headings = [
  OutlineEntry(line: 0, level: 1, text: 'Intro'),
  OutlineEntry(line: 8, level: 2, text: 'Install steps'),
  OutlineEntry(line: 20, level: 3, text: 'Install on Linux'),
  OutlineEntry(line: 31, level: 2, text: 'Usage'),
  OutlineEntry(line: 40, level: 1, text: 'Reference'),
];

Future<void> _open(
  WidgetTester tester,
  Future<void> Function(BuildContext) go,
) {
  return tester
      .pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => go(context),
              child: const Text('open'),
            ),
          ),
        ),
      )
      .then((_) => tester.tap(find.text('open')))
      .then((_) => tester.pumpAndSettle());
}

void main() {
  group('Go to heading', () {
    int? picked;
    var asked = false;

    Future<void> show(WidgetTester tester, {int caretLine = 0}) async {
      picked = null;
      asked = false;
      await _open(tester, (context) async {
        picked = await showHeadingPalette(
          context,
          headings: _headings,
          caretLine: caretLine,
        );
        asked = true;
      });
    }

    testWidgets("lists the headings in the note's order, indented by level", (
      tester,
    ) async {
      await show(tester);
      for (var i = 0; i < _headings.length; i++) {
        expect(find.byKey(Key('heading-palette-$i')), findsOneWidget);
      }
      double left(String text) => tester.getTopLeft(find.text(text)).dx;
      expect(left('Install steps'), greaterThan(left('Intro')));
      expect(left('Install on Linux'), greaterThan(left('Install steps')));
      expect(left('Usage'), left('Install steps'));
      expect(left('Reference'), left('Intro'));
    });

    testWidgets('starts on the section the caret is in', (tester) async {
      await show(tester, caretLine: 25);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(picked, 20);
    });

    testWidgets('typing filters, best match first, and Enter picks', (
      tester,
    ) async {
      await show(tester);
      await tester.enterText(find.byType(TextField), 'install');
      await tester.pump();
      expect(find.byKey(const Key('heading-palette-0')), findsOneWidget);
      expect(find.byKey(const Key('heading-palette-1')), findsOneWidget);
      expect(find.byKey(const Key('heading-palette-2')), findsNothing);
      // Filtered, the list is flat: no indent by level.
      expect(
        tester.getTopLeft(find.text('Install on Linux')).dx,
        tester.getTopLeft(find.text('Install steps')).dx,
      );
      await tester.enterText(find.byType(TextField), 'on linux');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(picked, 20);
    });

    testWidgets('the arrows walk the list and wrap', (tester) async {
      await show(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(picked, 40, reason: 'up from the first goes to the last');
    });

    testWidgets('a tap picks the row', (tester) async {
      await show(tester);
      await tester.tap(find.text('Usage'));
      await tester.pumpAndSettle();
      expect(picked, 31);
    });

    testWidgets('nothing typed that matches says so; Esc gives up', (
      tester,
    ) async {
      await show(tester);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump();
      expect(find.byKey(const Key('heading-palette-0')), findsNothing);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(asked, isFalse, reason: 'there is nothing to pick');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(asked, isTrue);
      expect(picked, isNull);
    });

    testWidgets('a note without headings says so', (tester) async {
      await _open(tester, (context) async {
        await showHeadingPalette(context, headings: const [], caretLine: 0);
      });
      expect(find.byKey(const Key('heading-palette-0')), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
    });
  });

  test("the matching puts the better match first, in the note's order", () {
    final found = headingsMatching(_headings, 'install');
    expect(found.map((h) => h.line), [8, 20]);
    expect(headingsMatching(_headings, '').length, _headings.length);
    expect(headingsMatching(_headings, 'us').first.text, 'Usage');
    expect(sectionIndexOf(_headings, 0), 0);
    expect(sectionIndexOf(_headings, 19), 1);
    expect(sectionIndexOf(_headings, 20), 2);
    expect(sectionIndexOf(_headings, 99), 4);
    expect(sectionIndexOf(const [], 5), 0);
  });

  group('Go to line', () {
    LineTarget? picked;

    LineTarget clamp(LineTarget target) =>
        (line: target.line.clamp(1, 50), column: target.column);

    Future<void> show(WidgetTester tester) async {
      picked = null;
      await _open(tester, (context) async {
        picked = await showLinePalette(
          context,
          line: 12,
          lines: 50,
          clamp: clamp,
        );
      });
    }

    testWidgets('says where the caret is until a place is typed', (
      tester,
    ) async {
      await show(tester);
      expect(find.byKey(const Key('line-palette-target')), findsNothing);
      expect(find.textContaining('12'), findsWidgets);
      expect(find.textContaining('50'), findsWidgets);
    });

    testWidgets('shows the line the number lands on, clamped', (tester) async {
      await show(tester);
      await tester.enterText(find.byType(TextField), '400');
      await tester.pump();
      expect(find.byKey(const Key('line-palette-target')), findsOneWidget);
      expect(find.textContaining('50'), findsWidgets);
      expect(
        find.descendant(
          of: find.byKey(const Key('line-palette-target')),
          matching: find.textContaining('400'),
        ),
        findsNothing,
      );
      await tester.enterText(find.byType(TextField), '7:3');
      await tester.pump();
      expect(find.textContaining('7'), findsWidgets);
      expect(find.textContaining('3'), findsWidgets);
    });

    testWidgets('Enter picks what was typed, as typed', (tester) async {
      await show(tester);
      await tester.enterText(find.byType(TextField), '31:4');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(picked, (line: 31, column: 4));
    });

    testWidgets('only digits, a colon and spaces are taken', (tester) async {
      await show(tester);
      await tester.enterText(find.byType(TextField), 'ab12x');
      await tester.pump();
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.controller!.text, '12');
    });

    testWidgets('Enter on nothing typed picks nothing', (tester) async {
      await show(tester);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(picked, isNull);
    });
  });
}
