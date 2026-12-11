// The dock's Markdown check (#1464): the places the tidy would change, each
// with Fix and a click to go to it, and Fix all.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/editor/outline_steps.dart';
import 'package:niman/src/ui/dock/lint_dock_pane.dart';
import 'package:niman/src/ui/note_view_handle.dart';

import '../fakes/fake_library_session.dart';

/// A note whose text the pane reads and rewrites.
final class _Note implements NoteViewHandle {
  new(this.text);

  String text;

  @override
  final ValueNotifier<List<OutlineEntry>> outline = ValueNotifier(const []);

  final List<String> written = <String>[];
  final List<int> jumped = <int>[];
  int lines = 5;

  @override
  bool get canInsert => true;

  @override
  String get currentText => text;

  @override
  ({int line, int column, int lines})? get caretPlace =>
      (line: 1, column: 1, lines: lines);

  @override
  void applyKindEdit(String newText) {
    written.add(newText);
    text = newText;
    outline.value = const [];
  }

  @override
  void goToLine(LineTarget target) => jumped.add(target.line);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

const String _untidy = '# Title\n\n- one\n\n- two\n\nend   \n';

/// Looks at the pane until [finder] is there: the check runs on an isolate,
/// which answers when it does.
Future<void> _until(WidgetTester tester, Finder finder) async {
  for (var turn = 0; turn < 60 && finder.evaluate().isEmpty; turn++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

Future<void> _pump(WidgetTester tester, _Note note) async {
  final session = FakeLibrarySession();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: LintDockPane(note: note, settings: session),
      ),
    ),
  );
  await _until(
    tester,
    find.byWidgetPredicate(
      (widget) =>
          widget.key == const Key('lint-message') ||
          widget.key == const Key('dock-lint') ||
          widget.key == const Key('lint-fix-all'),
    ),
  );
}

void main() {
  testWidgets('lists the places the tidy would change', (tester) async {
    final note = _Note(_untidy);
    await _pump(tester, note);
    expect(find.byKey(const Key('lint-issue-3')), findsOneWidget);
    expect(find.byKey(const Key('lint-issue-6')), findsOneWidget);
    expect(find.byKey(const Key('lint-fix-all')), findsOneWidget);
  });

  testWidgets('a click on a place goes to its line', (tester) async {
    final note = _Note(_untidy);
    await _pump(tester, note);
    await tester.tap(find.byKey(const Key('lint-issue-6')));
    expect(note.jumped, [7]);
  });

  testWidgets('Fix writes that place and leaves the others', (tester) async {
    final note = _Note(_untidy);
    await _pump(tester, note);
    await tester.tap(find.byKey(const Key('lint-fix-3')));
    await tester.pump();
    expect(note.written, ['# Title\n\n- one\n- two\n\nend   \n']);
    await _until(tester, find.byKey(const Key('lint-issue-5')));
    expect(find.byKey(const Key('lint-issue-3')), findsNothing);
    expect(find.byKey(const Key('lint-issue-5')), findsOneWidget);
  });

  testWidgets('Fix all writes the whole tidy, one edit', (tester) async {
    final note = _Note(_untidy);
    await _pump(tester, note);
    await tester.tap(find.byKey(const Key('lint-fix-all')));
    await tester.pump();
    expect(note.written, ['# Title\n\n- one\n- two\n\nend\n']);
    await _until(tester, find.byKey(const Key('lint-message')));
    expect(find.byKey(const Key('lint-message')), findsOneWidget);
  });

  testWidgets('keeps a note’s Windows line ends', (tester) async {
    final note = _Note(_untidy.replaceAll('\n', '\r\n'));
    await _pump(tester, note);
    await tester.tap(find.byKey(const Key('lint-fix-all')));
    await tester.pump();
    expect(note.written.single, contains('\r\n'));
    expect(note.written.single.replaceAll('\r\n', ''), isNot(contains('\n')));
  });

  testWidgets('says a tidy note is tidy', (tester) async {
    final note = _Note('# Title\n\n- one\n- two\n');
    await _pump(tester, note);
    expect(find.byKey(const Key('lint-message')), findsOneWidget);
    expect(find.byKey(const Key('lint-fix-all')), findsNothing);
  });

  testWidgets('does not read a note that is too long', (tester) async {
    final note = _Note(_untidy)..lines = LintDockPane.maxLines + 1;
    await _pump(tester, note);
    expect(find.byKey(const Key('lint-message')), findsOneWidget);
    expect(find.byKey(const Key('lint-fix-all')), findsNothing);
  });

  testWidgets('follows the note as it is edited', (tester) async {
    final note = _Note('# Title\n\n- one\n- two\n');
    await _pump(tester, note);
    expect(find.byKey(const Key('lint-fix-all')), findsNothing);
    note
      ..text = _untidy
      ..outline.value = <OutlineEntry>[
        const OutlineEntry(level: 1, text: 'Title', line: 0),
      ];
    await tester.pump(const Duration(milliseconds: 400));
    await _until(tester, find.byKey(const Key('lint-fix-all')));
    expect(find.byKey(const Key('lint-fix-all')), findsOneWidget);
  });
}
