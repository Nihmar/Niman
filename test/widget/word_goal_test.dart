// A word-count goal per note (#1471): the `goal:` of the properties shows as
// progress next to the word count in the status row.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/render/source_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/ui/note_editor_options.dart';
import 'package:niman/src/ui/note_frontmatter_head.dart';
import 'package:niman/src/ui/note_services.dart';
import 'package:niman/src/ui/note_view.dart';

int? _goal(String text) => wordGoalOf(SourceBuffer.fromText(text));

Widget _app(String note, {String? library, String path = '/notes/goal.md'}) =>
    MaterialApp(
      home: Scaffold(
        body: NoteView(
          path: path,
          options: const NoteEditorOptions(
            showLineNumbers: false,
            autofocusEditor: false,
          ),
          services: NoteServices(
            readNote: (_) async => note,
            writeNote: (_, _) async {},
            libraryRoot: library,
            // Not the machine's: a paste would wait for its answer for ever.
            readClipboardFiles: () async => const [],
            readClipboardHtml: () async => null,
          ),
        ),
      ),
    );

void main() {
  setUp(() => NoteView.statsDelayOverride = Duration.zero);
  tearDown(() => NoteView.statsDelayOverride = null);

  group('the goal a note asks for', () {
    test('is the whole number its `goal:` holds', () {
      expect(_goal('---\ngoal: 1500\n---\n\ntext\n'), 1500);
      expect(_goal('---\ntitle: a\nGoal: "800"\n---\n'), 800);
      expect(_goal('---\ngoal: 1,500\n---\n'), 1500);
    });

    test('is none without one, or when it is not a positive number', () {
      expect(_goal('text\n'), isNull);
      expect(_goal('---\ntitle: a\n---\n'), isNull);
      expect(_goal('---\ngoal: lots\n---\n'), isNull);
      expect(_goal('---\ngoal: 0\n---\n'), isNull);
      expect(_goal('---\ngoal: -5\n---\n'), isNull);
      expect(_goal('---\ngoal: 12.5\n---\n'), isNull);
      expect(_goal('goal: 100\n'), isNull, reason: 'not in the properties');
    });
  });

  group('the words written are told to the activity record (#1576)', () {
    late int written;
    setUp(() {
      written = 0;
      final events = ActivityFeed.events.listen((event) {
        if (event is WordsWritten) written += event.words;
      });
      addTearDown(events.cancel);
    });

    Future<MarkdownSourceViewState> open(
      WidgetTester tester, {
      String? library,
      String path = '/notes/goal.md',
    }) async {
      await tester.pumpWidget(
        _app('one two three\n', library: library, path: path),
      );
      await tester.pumpAndSettle();
      return tester.state<MarkdownSourceViewState>(
        find.byType(MarkdownSourceView),
      );
    }

    testWidgets('typed, not pasted, and not lost by a cut and a paste', (
      tester,
    ) async {
      String? clipboard = 'a pasted sentence';
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String?;
          }
          return call.method == 'Clipboard.getData'
              ? <String, dynamic>{'text': clipboard}
              : null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      final view = await open(tester, library: '/notes')
        ..replaceText(0, 0, 'four five six ');
      expect(written, 3);
      view.placeCaret(0);
      await view.editor.typing.paste();
      expect(view.widget.buffer.text, startsWith('a pasted sentencefour'));
      expect(written, 3);
      view.undo();
      expect(written, 3);
      view.select(const SelectionModel(anchor: 0, extent: 9));
      await view.editor.typing.cutSelection();
      expect(clipboard, 'four five');
      expect(written, 1);
      await view.editor.typing.paste();
      expect(written, 3);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('of a note of the library only, and no todo.txt', (
      tester,
    ) async {
      for (final (library, path) in [
        (null, '/notes/a.md'),
        ('/other', '/notes/b.md'),
        ('/notes', '/notes/todo.txt'),
      ]) {
        final view = await open(tester, library: library, path: path)
          ..replaceText(0, 0, 'four ');
        expect(view.widget.buffer.text, startsWith('four '));
        expect(written, 0, reason: path);
        await tester.pumpWidget(const SizedBox());
      }
    });
  });

  testWidgets('a note with a goal shows its progress', (tester) async {
    await tester.pumpWidget(_app('---\ngoal: 400\n---\n\none two three\n'));
    await tester.pump();
    await tester.pump();
    final goal = find.byKey(const Key('word-goal'));
    expect(goal, findsOneWidget);
    expect(
      find.descendant(of: goal, matching: find.textContaining(' / 400')),
      findsOneWidget,
    );
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline), findsNothing);
  });

  testWidgets('a note with no goal shows its count as ever', (tester) async {
    await tester.pumpWidget(_app('one two three\n'));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('word-goal')), findsNothing);
    expect(find.textContaining('words'), findsWidgets);
  });

  testWidgets('the goal reached is marked, and follows the edits', (
    tester,
  ) async {
    await tester.pumpWidget(_app('---\ngoal: 6\n---\n\none two three\n'));
    await tester.pump();
    await tester.pump();
    expect(find.byIcon(Icons.check_circle_outline), findsNothing);
    final view = tester.state<MarkdownSourceViewState>(
      find.byType(MarkdownSourceView),
    );
    final buffer = view.widget.buffer;
    final end = buffer.length - 1;
    view.replaceText(end, end, ' four five six seven');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
    // Take the goal away: the plain count comes back.
    view.replaceText(
      buffer.text.indexOf('goal: 6'),
      buffer.text.indexOf('goal: 6') + 7,
      'tags: x',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('word-goal')), findsNothing);
  });
}
