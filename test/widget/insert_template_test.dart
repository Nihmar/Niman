// Insert template (#1466): a template of the library written at the caret of
// the open note — its questions asked, its placeholders filled in, its
// properties and file directives left out.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/outline_steps.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/templates/insertion.dart';
import 'package:niman/src/ui/insert_template_flow.dart';
import 'package:niman/src/ui/note_view_handle.dart';
import 'package:niman/src/ui/shell_template_flow.dart';

import '../fakes/fake_library_session.dart';

/// The parts of a note an insert reads and writes.
final class _Note implements NoteViewHandle {
  new(this.selectedText);

  @override
  final String selectedText;

  @override
  bool canInsert = true;

  @override
  String? get notePathInLibrary => 'Projects/Plan.md';

  final List<String> inserted = <String>[];
  final List<LineTarget> went = <LineTarget>[];

  /// Where the caret is once the text is in: the end of it, as the editor
  /// leaves it.
  @override
  ({int line, int column, int lines})? caretPlace = (
    line: 3,
    column: 9,
    lines: 9,
  );

  @override
  void goToLine(LineTarget target) => went.add(target);

  @override
  void insertAtCaret(String markdown) => inserted.add(markdown);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  group('what is inserted', () {
    test('is the body, without the properties and the file directives', () {
      const template =
          '---\ntags: [a]\nniman:\n  filename: x\n---\n\n## Notes\n\nbody\n';
      expect(insertableText(template), '## Notes\n\nbody');
    });

    test('is the text as it stands when there are no properties', () {
      expect(insertableText('\n\nsome text\n\n'), 'some text');
      expect(insertableText('a\r\nb\r\n'), 'a\nb');
    });

    test('moves the caret by what is left out', () {
      const template = '---\ntags: [a]\n---\n\n\nabcd\n\n';
      final at = template.indexOf('ab') + 2;
      final made = insertable(template, caret: at);
      expect(made.text, 'abcd');
      expect(made.caret, 2);
      expect(insertable('x\r\ny', caret: 3).caret, 2, reason: 'CRLF is one');
      expect(insertable('text   \n', caret: 8).caret, 4, reason: 'the end');
      expect(insertable('x', caret: null).caret, isNull);
    });

    test('has no caret when the cursor stood in the properties', () {
      const template = '---\ntitle: a\n---\nbody';
      expect(insertable(template, caret: 6).caret, isNull);
    });

    test('puts the caret on the line and column it asks for', () {
      // One line, written in place: back from where the caret was left.
      var place = caretAfterInsert('abcd', 2, endLine: 3, endColumn: 9);
      expect(place, (line: 3, column: 7));
      // Several lines, written on lines of their own.
      place = caretAfterInsert('one\ntwo\nthree', 5, endLine: 8, endColumn: 6);
      expect(place, (line: 7, column: 2));
      place = caretAfterInsert('one\ntwo', 3, endLine: 5, endColumn: 4);
      expect(place, (line: 4, column: 4));
    });

    test('keeps a rule that is not the properties', () {
      expect(insertableText('text\n\n---\n\nmore\n'), 'text\n\n---\n\nmore');
    });
  });

  group('the flow', () {
    late Directory dir;
    late FakeLibrarySession session;
    late GlobalKey<NavigatorState> navigator;
    late List<Route<dynamic>> pushes;
    late ShellTemplateFlow templates;
    late BuildContext context;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('niman_insert_template_');
      session = FakeLibrarySession();
      await session.open(dir.path, create: true);
      final _ = await session.ensureFolder('Templates');
      await session.createNote(
        parentPath: 'Templates',
        name: 'Meeting',
        content:
            '---\ntags: [meeting]\nniman:\n  filename: "{{date}} Meeting"\n'
            '---\n\n## {{title}}\n\nIn {{folder}}: {{selection}}\n',
      );
      navigator = GlobalKey<NavigatorState>();
      pushes = <Route<dynamic>>[];
      templates = ShellTemplateFlow(
        controller: session,
        origin: () => (selected: null, isDir: false, treeVisible: true),
        newItemRule: NewItemRule.fixed(NewItemLocation.libraryRoot),
        guard: (action) => action(),
        opensPreviewOnly: () => false,
        onNoteFiled: ({required path, required preview, required caret}) {},
      );
    });

    tearDown(() async {
      await session.dispose();
      if (dir.existsSync()) await dir.delete(recursive: true);
    });

    Future<void> pumpHost(WidgetTester tester) => tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        navigatorObservers: [_PushLog(pushes)],
        home: Scaffold(
          body: Builder(
            builder: (inner) {
              context = inner;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );

    /// Runs one insert into [note], answering the picker with the template.
    Future<void> insert(
      WidgetTester tester,
      _Note note, {
      String name = 'Meeting',
    }) async {
      final source = (await session.templateSource)!;
      final template = (await source.templates()).singleWhere(
        (t) => t.path == 'Templates/$name.md',
      );
      await tester.runAsync(() async {
        pushes.clear();
        final done = InsertTemplateFlow(templates).run(context, note);
        while (pushes.isEmpty) {
          await Future<void>.delayed(const Duration(milliseconds: 2));
        }
        navigator.currentState!.pop(template);
        await done;
      });
    }

    testWidgets("writes the template at the note's caret", (tester) async {
      await pumpHost(tester);
      final note = _Note('two words');
      await insert(tester, note);
      expect(note.inserted, [
        '## Plan\n\nIn Projects: two words',
      ], reason: 'the open note is the title, its folder the folder');
    });

    testWidgets('puts the caret where {{cursor}} is', (tester) async {
      await session.createNote(
        parentPath: 'Templates',
        name: 'Caret',
        content: '- [ ] {{cursor}}\n- [ ] later\n',
      );
      await pumpHost(tester);
      final note = _Note('')
        // After the two lines are in, the caret is left at the end of them.
        ..caretPlace = (line: 5, column: 12, lines: 9);
      await insert(tester, note, name: 'Caret');
      expect(note.inserted, ['- [ ] \n- [ ] later']);
      expect(note.went, [(line: 4, column: 7)]);
    });

    testWidgets('leaves the caret after the text with no {{cursor}}', (
      tester,
    ) async {
      await pumpHost(tester);
      final note = _Note('');
      await insert(tester, note);
      expect(note.went, isEmpty);
    });

    testWidgets('writes nothing in a note that takes no text', (tester) async {
      await pumpHost(tester);
      final note = _Note('')..canInsert = false;
      final source = (await session.templateSource)!;
      expect(await source.templates(), isNotEmpty);
      pushes.clear();
      await tester.runAsync(
        () => InsertTemplateFlow(templates).run(context, note),
      );
      expect(note.inserted, isEmpty);
      expect(pushes, isEmpty);
    });

    testWidgets('writes nothing when the picker is given up', (tester) async {
      await pumpHost(tester);
      final note = _Note('');
      await tester.runAsync(() async {
        pushes.clear();
        final done = InsertTemplateFlow(templates).run(context, note);
        while (pushes.isEmpty) {
          await Future<void>.delayed(const Duration(milliseconds: 2));
        }
        navigator.currentState!.pop();
        await done;
      });
      expect(note.inserted, isEmpty);
    });
  });
}

/// The routes pushed on the navigator, in order.
final class _PushLog extends NavigatorObserver {
  new(this.pushed);

  final List<Route<dynamic>> pushed;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
  }
}
