// The find bar's fields take line breaks (#1468): they grow to a few lines,
// Enter keeps its job and Ctrl+Enter writes the break.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/find_bar.dart';
import 'package:niman/src/markdown/edit/source_find.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface_controller.dart';

Future<(SourceFindController, MarkdownSurfaceController)> _bar(
  WidgetTester tester,
  String note,
) async {
  final surface = MarkdownSurfaceController(SourceBuffer.fromText(note));
  final find = SourceFindController(surface: () => surface);
  addTearDown(find.dispose);
  find.open(replace: true);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ListenableBuilder(
          listenable: find,
          builder: (context, _) => Align(
            alignment: Alignment.topCenter,
            child: FindBar(controller: find, keyPrefix: 'bar'),
          ),
        ),
      ),
    ),
  );
  return (find, surface);
}

void main() {
  testWidgets('a pasted line break grows the field to its lines', (
    tester,
  ) async {
    final (find, _) = await _bar(tester, 'one\ntwo\n');
    final one = tester.getSize(_at('bar-find-input')).height;
    find.findInput.text = 'one\ntwo\nthree';
    await tester.pump();
    final three = tester.getSize(_at('bar-find-input')).height;
    expect(three, greaterThan(one));
    find.findInput.text = List.filled(12, 'x').join('\n');
    await tester.pump();
    // Four lines at most, the rest scrolls.
    expect(tester.getSize(_at('bar-find-input')).height, lessThan(one * 6));
  });

  testWidgets('Enter goes to the next match, Ctrl+Enter writes a break', (
    tester,
  ) async {
    final (find, surface) = await _bar(tester, 'a\nb\nc a\nb\n');
    await tester.tap(_at('bar-find-input'));
    await tester.enterText(_at('bar-find-input'), 'a');
    await tester.pump();
    expect(find.matchCount, 2);
    expect(find.matchIndex, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.matchIndex, 1);
    expect(find.findInput.text, 'a');
    expect(surface.selection.start, 6);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.control);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.control);
    await tester.pump();
    expect(find.findInput.text, 'a\n');
    expect(find.matchCount, 2);
    await tester.enterText(_at('bar-find-input'), 'a\nb');
    await tester.pump();
    expect(find.matchCount, 2);
  });

  testWidgets('Enter in the replacement replaces', (tester) async {
    final (find, surface) = await _bar(tester, 'a\nb\nc\n');
    find.findInput.text = 'a\nb';
    find.search();
    await tester.pump();
    await tester.tap(_at('bar-replace-input'));
    await tester.enterText(_at('bar-replace-input'), 'X');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(surface.buffer.text, 'X\nc\n');
    expect(find.replaceInput.text, 'X');
  });
}

Finder _at(String key) => find.byKey(Key(key));
