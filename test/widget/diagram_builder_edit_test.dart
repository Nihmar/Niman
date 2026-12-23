// Reopening a diagram of the note in its builder (#1415): the block read back
// into the builder, Save as one undo step, what makes it refuse, and the
// note changing under it.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/builder/draft_read.dart';
import 'package:niman/src/diagrams/builder/draft_reader.dart';
import 'package:niman/src/diagrams/builder/draft_writer.dart';
import 'package:niman/src/diagrams/builder/flowchart_draft.dart';
import 'package:niman/src/editor/context_menu_items.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/diagram_builder/draft_issue_message.dart';
import 'package:niman/src/ui/editor_menu.dart';
import 'package:niman/src/ui/palette/command_needs.dart';

import 'diagram_note_rig.dart';

const String _flow = 'flowchart TD\n  A["Start"] --> B["End"]';

/// A note whose fence, on line 2, holds [body].
String _noteOf(String body) => 'Intro\n\n```mermaid\n$body\n```\n\nOutro\n';

/// An offset inside the fence's first body line.
int _inFence(String body) => _noteOf(body).indexOf(body) + 3;

Finder _key(String key) => find.byKey(Key(key));

Future<NoteRig> _open(
  WidgetTester tester,
  MarkdownSurfaceMode mode,
  String body,
) async {
  final rig = await pumpNote(
    tester,
    mode,
    note: _noteOf(body),
    caret: _inFence(body),
  );
  unawaited(rig.edit.editAtCaret());
  await settleFrames(tester);
  return rig;
}

void main() {
  for (final mode in [MarkdownSurfaceMode.source, MarkdownSurfaceMode.live]) {
    group('in $mode', () {
      testWidgets('it opens the block, Save rewrites it as one undo step', (
        tester,
      ) async {
        final rig = await _open(tester, mode, _flow);
        expect(find.text('Edit flowchart'), findsOne);
        expect(find.text('Save'), findsOne);
        expect(find.text('Insert'), findsNothing);
        expect(
          tester.widget<TextField>(_key('step-label-A')).controller!.text,
          'Start',
        );
        await tester.enterText(_key('step-label-A'), 'Begin');
        await tester.pump();
        await tester.tap(_key('builder-insert'));
        await settleFrames(tester);

        final read = readDraft(_flow) as DraftOk;
        final changed = (read.draft as FlowchartDraft).updateStep(
          'A',
          label: 'Begin',
        );
        expect(rig.text, _noteOf(writeDraft(changed)));
        // The caret is on the line after the closing fence.
        expect(
          rig.surface.buffer.lineOf(rig.surface.selection.caret),
          2 + 1 + writeDraft(changed).split('\n').length + 1,
        );
        expect(rig.focused, isPositive);

        expect(rig.surface.undo(), isTrue);
        expect(rig.text, _noteOf(_flow));
        expect(rig.surface.undo(), isFalse);
      });

      testWidgets('a draft left as it was writes nothing', (tester) async {
        final rig = await _open(tester, mode, _flow);
        await tester.tap(_key('builder-insert'));
        await settleFrames(tester);
        expect(rig.text, _noteOf(_flow));
        expect(rig.surface.undo(), isFalse);
      });

      testWidgets('leaving it writes nothing', (tester) async {
        final rig = await _open(tester, mode, _flow);
        await tester.tap(_key('builder-close'));
        await settleFrames(tester);
        expect(rig.text, _noteOf(_flow));
      });
    });
  }

  testWidgets("a block written by hand is saved in the builder's own form", (
    tester,
  ) async {
    const body = 'graph TD\n    A[Start]-->B[End]';
    final rig = await _open(tester, MarkdownSurfaceMode.source, body);
    await tester.enterText(_key('step-label-B'), 'Finish');
    await tester.pump();
    await tester.tap(_key('builder-insert'));
    await settleFrames(tester);
    final draft =
        (readDraft(rig.text.split('```')[1].substring(8)) as DraftOk).draft
            as FlowchartDraft;
    expect(draft.step('B')!.label, 'Finish');
    expect(rig.text, startsWith('Intro\n\n```mermaid\nflowchart TD\n'));
  });

  group('refusing', () {
    const blocks = {
      'a comment in a pie': 'pie\n  %% hi\n  "A" : 1',
      'a longer link': 'flowchart TD\n  A ----> B',
      'an else in a loop':
          'sequenceDiagram\n  loop x\n  A->>B: x\n  else y\n  end',
      'a style of an arrow there is not':
          'flowchart TD\n  A --> B\n  linkStyle 4 stroke:#f00',
      'a created participant':
          'sequenceDiagram\n  A->>B: x\n  create participant C\n  A->>C: y',
    };
    for (final MapEntry(key: name, value: body) in blocks.entries) {
      testWidgets('$name: the builder does not open, the line is named', (
        tester,
      ) async {
        final rig = await _open(tester, MarkdownSurfaceMode.source, body);
        final refusal = readDraft(body) as DraftUnsupported;
        expect(_key('builder-insert'), findsNothing);
        expect(_key('diagram-refusal'), findsOne);
        expect(find.text('This diagram cannot be edited here'), findsOne);
        expect(
          find.text(
            'Line ${2 + 1 + refusal.line}: '
            '${draftIssueMessage(refusal.issue)}',
          ),
          findsOne,
        );
        // Cancel leaves the note and the caret alone.
        await tester.tap(_key('diagram-refusal-cancel'));
        await settleFrames(tester);
        expect(rig.text, _noteOf(body));
        expect(rig.editorShown, 0);
      });
    }

    testWidgets('a comment is said in words, and Edit as text lands on it', (
      tester,
    ) async {
      const body = 'pie\n  %% hi\n  "A" : 1';
      final rig = await _open(tester, MarkdownSurfaceMode.source, body);
      expect(
        find.text('Line 5: It has a comment (a line that starts with %%).'),
        findsOne,
      );
      await tester.tap(_key('diagram-edit-as-text'));
      await settleFrames(tester);
      // `%% hi` is on the note's line 4, counting from 0.
      expect(rig.surface.buffer.lineOf(rig.surface.selection.caret), 4);
      expect(rig.text, _noteOf(body));
      expect(rig.focused, isPositive);
    });

    testWidgets('a block with too many rows is refused for its size', (
      tester,
    ) async {
      final body = StringBuffer('flowchart TD\n');
      for (var i = 0; i < 160; i++) {
        body.writeln('  N$i --> N${i + 1}');
      }
      final rig = await _open(
        tester,
        MarkdownSurfaceMode.source,
        body.toString().trimRight(),
      );
      expect(_key('builder-insert'), findsNothing);
      expect(
        find.textContaining('too many rows to edit comfortably'),
        findsOne,
      );
      await tester.tap(_key('diagram-edit-as-text'));
      await settleFrames(tester);
      // The caret goes to the fence's opening line.
      expect(rig.surface.buffer.lineOf(rig.surface.selection.caret), 2);
    });

    testWidgets('a fence inside a quote is not reached, and says so', (
      tester,
    ) async {
      final rig = await pumpNote(
        tester,
        MarkdownSurfaceMode.source,
        note: '> ```mermaid\n> flowchart TD\n> A --> B\n> ```\n',
      );
      expect(rig.edit.caretInDiagram, isFalse);
      unawaited(rig.edit.editFromEditor(0));
      await settleFrames(tester);
      expect(find.textContaining('inside a quote or a list'), findsOne);
    });
  });

  group('the note changing under the builder', () {
    Future<NoteRig> changedUnder(WidgetTester tester) async {
      final rig = await _open(tester, MarkdownSurfaceMode.source, _flow);
      await tester.enterText(_key('step-label-A'), 'Begin');
      await tester.pump();
      // Sync, or another window, wrote the block meanwhile.
      final start = rig.surface.buffer.offsetOfLine(3);
      rig.surface.replaceRange(
        start,
        start + rig.surface.buffer.lineLengthAt(3),
        '  A --> C',
      );
      await tester.tap(_key('builder-insert'));
      await settleFrames(tester);
      return rig;
    }

    testWidgets('Save does not overwrite: it says so, and discards', (
      tester,
    ) async {
      final rig = await changedUnder(tester);
      expect(find.text('The diagram changed'), findsOne);
      final theirs = rig.text;
      expect(theirs, contains('A --> C'));
      await tester.tap(_key('diagram-changed-discard'));
      await settleFrames(tester);
      expect(rig.text, theirs);
    });

    testWidgets('or adds the result below the block as a new diagram', (
      tester,
    ) async {
      final rig = await changedUnder(tester);
      final theirs = rig.text;
      await tester.tap(_key('diagram-changed-add'));
      await settleFrames(tester);
      expect(
        rig.text,
        startsWith(theirs.substring(0, theirs.indexOf('Outro'))),
      );
      expect(rig.text.split('```mermaid').length, 3);
      expect(rig.text, contains('"Begin"'));
      // Their block stayed as it was, and the new one is below it.
      expect(rig.text.indexOf('A --> C'), lessThan(rig.text.indexOf('Begin')));
      expect(rig.text, endsWith('Outro\n'));
    });
  });

  group('from the read pane', () {
    testWidgets('it edits through the same door, and the pane hears of it', (
      tester,
    ) async {
      final rig = await pumpNote(
        tester,
        MarkdownSurfaceMode.source,
        note: _noteOf(_flow),
        caret: 0,
      );
      unawaited(rig.edit.editFromRead(2));
      await settleFrames(tester);
      await tester.enterText(_key('step-label-B'), 'Finish');
      await tester.pump();
      await tester.tap(_key('builder-insert'));
      await settleFrames(tester);
      expect(rig.text, contains('"Finish"'));
      expect(rig.edited, 1);
      expect(rig.surface.undo(), isTrue);
      expect(rig.text, _noteOf(_flow));
    });

    testWidgets('a pane behind the note opens nothing', (tester) async {
      final rig = await pumpNote(
        tester,
        MarkdownSurfaceMode.source,
        note: _noteOf(_flow),
        caret: 0,
      );
      rig.snapshotCurrent = false;
      unawaited(rig.edit.editFromRead(2));
      await settleFrames(tester);
      expect(_key('builder-insert'), findsNothing);
    });

    testWidgets('Edit as text leaves the pane for the editor, at the line', (
      tester,
    ) async {
      const body = 'flowchart TD\n  A --> B\n  A ----> B';
      final rig = await pumpNote(
        tester,
        MarkdownSurfaceMode.source,
        note: _noteOf(body),
        caret: 0,
      );
      unawaited(rig.edit.editFromRead(2));
      await settleFrames(tester);
      await tester.tap(_key('diagram-edit-as-text'));
      await settleFrames(tester);
      expect(rig.editorShown, 1);
      expect(rig.surface.buffer.lineOf(rig.surface.selection.caret), 5);
    });
  });

  group('where it is offered', () {
    const note =
        'Intro\n\n```mermaid\nflowchart TD\n  A --> B\n```\n\n'
        '```mermaid\ngantt\n  title x\n```\n\n```python\nx = 1\n```\n';

    testWidgets('while the caret is in a pie, flowchart or sequence', (
      tester,
    ) async {
      final rig = await pumpNote(
        tester,
        MarkdownSurfaceMode.source,
        note: note,
      );
      bool at(int line) {
        rig.surface.placeCaret(rig.surface.buffer.offsetOfLine(line));
        return rig.edit.caretInDiagram;
      }

      expect(at(0), isFalse);
      expect(at(2), isTrue);
      expect(at(3), isTrue);
      expect(at(5), isTrue);
      expect(at(6), isFalse);
      // A kind with no builder, and plain code.
      expect(at(8), isFalse);
      expect(at(9), isFalse);
      expect(at(13), isFalse);
    });

    test('the palette waits for the editor and a diagram under the caret', () {
      expect(commandNeeds(AppCommand.editDiagram), {
        CommandNeed.textNote,
        CommandNeed.editorOpen,
        CommandNeed.diagramAtCaret,
      });
      expect(
        commandNeedLabel(CommandNeed.diagramAtCaret),
        'Needs the caret in a pie chart, flowchart or sequence diagram',
      );
    });

    test('the editor menu has Edit diagram only when it is given one', () {
      List<String> ids({VoidCallback? edit}) => [
        for (final section in editorMenu(
          active: const {},
          headingLevel: 0,
          run: (command, {context = 0}) {},
          onImage: () {},
          onFootnote: () {},
          onDiagram: () {},
          onEditDiagram: edit,
        ))
          for (final item in section)
            if (item is ContextMenuAction) item.id,
      ];
      expect(ids(), isNot(contains('menu-edit-diagram')));
      expect(ids(edit: () {}), contains('menu-edit-diagram'));
    });
  });
}
