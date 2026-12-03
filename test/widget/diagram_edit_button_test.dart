// The Edit button of a drawn diagram (#1415): offered on a pie, a flowchart
// and a sequence in the read view and in live, and going through the same
// door as the menu's Edit diagram.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/render/diagram_edit_scope.dart';
import 'package:niman/src/markdown/render/diagram_view.dart';
import 'package:niman/src/markdown/surface.dart';

import 'diagram_note_rig.dart';

const String _note =
    'Intro\n\n'
    '```mermaid\nflowchart TD\n  A["Start"] --> B["End"]\n```\n\n'
    '```mermaid\ngantt\n  title Plan\n  dateFormat YYYY-MM-DD\n'
    '  section S\n  Task : a1, 2026-01-05, 5d\n```\n\n'
    '```mermaid\npie\n  "A" : 1\n```\n\n'
    '```mermaid\nsequenceDiagram\n  A->>B: hi\n```\n\n'
    'Outro\n';

Finder _key(String key) => find.byKey(Key(key));

void main() {
  for (final read in [true, false]) {
    group(read ? 'in the read view' : 'in live', () {
      testWidgets('only a pie, a flowchart and a sequence carry it', (
        tester,
      ) async {
        await pumpNote(
          tester,
          MarkdownSurfaceMode.live,
          note: _note,
          caret: 0,
          read: read,
        );
        await settleFrames(tester);
        expect(_key('diagram-full-screen'), findsNWidgets(4));
        expect(_key('diagram-edit'), findsNWidgets(3));
      });

      testWidgets('it reopens its own block, and Save writes it back', (
        tester,
      ) async {
        final rig = await pumpNote(
          tester,
          MarkdownSurfaceMode.live,
          note: _note,
          caret: 0,
          read: read,
        );
        await settleFrames(tester);
        // The third is the pie: the second block the builder opens.
        await tester.tap(_key('diagram-edit').at(1));
        await settleFrames(tester);
        expect(find.text('Edit pie chart'), findsOne);
        await tester.enterText(_key('slice-label-0'), 'Birds');
        await tester.pump();
        await tester.tap(_key('builder-insert'));
        await settleFrames(tester);

        expect(rig.text, contains('"Birds" : 1'));
        expect(rig.text, contains('flowchart TD\n  A["Start"]'));
        expect(rig.edited, read ? 1 : 0);
        expect(rig.surface.undo(), isTrue);
        expect(rig.text, _note);
      });

      testWidgets('a block the builder cannot hold is refused from it', (
        tester,
      ) async {
        const note =
            'Intro\n\n```mermaid\nflowchart TD\n  A --> B\n  '
            'A --> B %% later\n```\n';
        final rig = await pumpNote(
          tester,
          MarkdownSurfaceMode.live,
          note: note,
          caret: 0,
          read: read,
        );
        await settleFrames(tester);
        await tester.tap(_key('diagram-edit'));
        await settleFrames(tester);
        expect(find.textContaining('Line 6:'), findsOne);
        await tester.tap(_key('diagram-edit-as-text'));
        await settleFrames(tester);
        expect(rig.surface.buffer.lineOf(rig.surface.selection.caret), 5);
        expect(rig.editorShown, read ? 1 : 0);
        expect(rig.text, note);
      });
    });
  }

  group('the view alone', () {
    Future<void> pump(
      WidgetTester tester, {
      bool scope = true,
      int? line = 4,
      bool fullScreen = true,
      String source = 'flowchart TD\n  A --> B',
      void Function(int)? onEdit,
    }) async {
      final view = BlockDiagramView(
        source: source,
        theme: noteTheme,
        fenceLine: line,
        fullScreen: fullScreen,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: scope
                ? DiagramEditScope(onEdit: onEdit ?? (_) {}, child: view)
                : view,
          ),
        ),
      );
    }

    testWidgets('it calls back with the line of the fence', (tester) async {
      final lines = <int>[];
      await pump(tester, line: 7, onEdit: lines.add);
      await tester.tap(_key('diagram-edit'));
      expect(lines, [7]);
    });

    testWidgets('no scope, no line, a page or another kind: no button', (
      tester,
    ) async {
      await pump(tester, scope: false);
      expect(_key('diagram-edit'), findsNothing);
      await pump(tester, line: null);
      expect(_key('diagram-edit'), findsNothing);
      await pump(tester, fullScreen: false);
      expect(_key('diagram-edit'), findsNothing);
      await pump(tester, source: 'mindmap\n  root((x))\n    y');
      expect(_key('diagram-edit'), findsNothing);
      await pump(tester);
      expect(_key('diagram-edit'), findsOne);
      expect(find.byTooltip('Edit diagram'), findsOne);
    });
  });
}
