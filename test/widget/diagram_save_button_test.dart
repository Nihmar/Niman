// The Save as image button of a drawn diagram: offered in the read view and
// in live, where the note lends a way to save, with a menu of the formats;
// the file named from the note and the diagram.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/diagrams/diagram_image.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/diagram_edit_scope.dart';
import 'package:niman/src/markdown/render/diagram_save_scope.dart';
import 'package:niman/src/markdown/render/diagram_view.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/ui/note_diagram_save.dart';

import 'diagram_note_rig.dart';

const String _note =
    'Intro\n\n'
    '```mermaid\nflowchart TD\n  A["Start"] --> B["End"]\n```\n\n'
    '```mermaid\nsequenceDiagram\n  A->>B: hi\n```\n\n'
    '```mermaid\npie title Pets\n  "Dogs" : 3\n```\n\n'
    'Outro\n';

Finder _key(String key) => find.byKey(Key(key));

/// One call of the saver.
typedef _Saved = ({String notePath, String stem, DiagramSaveRequest request});

/// Shows [_note] as [mode] — or in a read view with [read] — with saving
/// offered when [saving]; the saver's calls land in the list returned.
Future<List<_Saved>> _pump(
  WidgetTester tester, {
  MarkdownSurfaceMode mode = MarkdownSurfaceMode.live,
  bool read = false,
  bool saving = true,
  String note = _note,
}) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final saved = <_Saved>[];
  final buffer = SourceBuffer.fromText(note);
  final surface = MarkdownSurfaceController(buffer);
  Future<void> saver({
    required String notePath,
    required String stem,
    required DiagramSaveRequest request,
  }) async {
    saved.add((notePath: notePath, stem: stem, request: request));
  }

  final save = NoteDiagramSave(
    saver: () => saving ? saver : null,
    notePath: () => '/library/Plans/Week.md',
    readBuffer: () => buffer,
    editorBuffer: () => surface.buffer,
  );
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) {
            return DiagramSaveScope(
              onSave: !save.offered
                  ? null
                  : read
                  ? save.requestFromRead
                  : save.requestFromEditor,
              child: read
                  ? MarkdownReadView(
                      buffer: buffer,
                      parser: ReadParser(),
                      mathCache: MathCache(),
                    )
                  : MarkdownSurface(
                      buffer: buffer,
                      mode: mode,
                      theme: noteTheme,
                      showLineNumbers: false,
                      mathCache: MathCache(),
                      surface: surface,
                    ),
            );
          },
        ),
      ),
    ),
  );
  await tester.pump();
  return saved;
}

Future<void> _pick(WidgetTester tester, int diagram, String format) async {
  await tester.tap(_key('diagram-save').at(diagram));
  await tester.pumpAndSettle();
  expect(_key('diagram-save-svg'), findsOneWidget);
  expect(_key('diagram-save-png'), findsOneWidget);
  expect(_key('diagram-save-jpg'), findsOneWidget);
  await tester.tap(_key('diagram-save-$format'));
  await tester.pumpAndSettle();
}

void main() {
  for (final read in [true, false]) {
    group(read ? 'in the read view' : 'in live', () {
      testWidgets('every diagram carries it', (tester) async {
        await _pump(tester, read: read);
        expect(find.byType(BlockDiagramView), findsNWidgets(3));
        expect(_key('diagram-save'), findsNWidgets(3));
      });

      testWidgets('a format picked saves the diagram, named by its number', (
        tester,
      ) async {
        final saved = await _pump(tester, read: read);
        await _pick(tester, 1, 'png');
        expect(saved, hasLength(1));
        final call = saved.single;
        expect(call.notePath, '/library/Plans/Week.md');
        expect(call.stem, 'Week - Diagram 2');
        expect(call.request.format, DiagramImageFormat.png);
        expect(call.request.fenceLine, 7);
        expect(call.request.source, startsWith('sequenceDiagram'));
        final context = tester.element(find.byType(BlockDiagramView).first);
        expect(call.request.background, Theme.of(context).colorScheme.surface);
      });

      testWidgets('a diagram with a title is named by it', (tester) async {
        final saved = await _pump(tester, read: read);
        await _pick(tester, 2, 'svg');
        expect(saved.single.stem, 'Week - Pets');
        expect(saved.single.request.format, DiagramImageFormat.svg);
      });

      testWidgets('numbered as the view draws them, code fences left out', (
        tester,
      ) async {
        // A fence in indented code and an empty one are code to the view.
        const note =
            '    ```mermaid\n    flowchart TD\n\n'
            '```mermaid\n```\n\n'
            '```mermaid\nflowchart TD\n  A --> B\n```\n\n'
            '```mermaid\nsequenceDiagram\n  A->>B: hi\n```\n';
        final saved = await _pump(tester, read: read, note: note);
        expect(_key('diagram-save'), findsNWidgets(2));
        await _pick(tester, 0, 'svg');
        await _pick(tester, 1, 'svg');
        expect(
          [for (final call in saved) call.stem],
          ['Week - Diagram 1', 'Week - Diagram 2'],
        );
      });

      testWidgets('no way to save, no button', (tester) async {
        await _pump(tester, read: read, saving: false);
        expect(find.byType(BlockDiagramView), findsNWidgets(3));
        expect(_key('diagram-save'), findsNothing);
        expect(_key('diagram-full-screen'), findsNWidgets(3));
      });
    });
  }

  testWidgets('the source mode draws no diagram, so no button', (tester) async {
    await _pump(tester, mode: MarkdownSurfaceMode.source);
    expect(find.byType(BlockDiagramView), findsNothing);
    expect(_key('diagram-save'), findsNothing);
  });

  testWidgets('Edit grows the row on its left: Save and Full screen stay', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<Map<String, Offset>> places({required bool edit}) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DiagramEditScope(
              onEdit: (_) {},
              child: DiagramSaveScope(
                onSave: (_) {},
                child: BlockDiagramView(
                  // A flowchart has a builder, a Gantt chart has none.
                  source: edit
                      ? 'flowchart TD\n  A --> B'
                      : 'gantt\n  dateFormat YYYY-MM-DD\n'
                            '  section S\n  Task : a1, 2026-01-05, 5d',
                  theme: noteTheme,
                  fenceLine: 0,
                ),
              ),
            ),
          ),
        ),
      );
      return {
        for (final key in ['diagram-save', 'diagram-full-screen'])
          key: tester.getCenter(_key(key)),
      };
    }

    final without = await places(edit: false);
    expect(_key('diagram-edit'), findsNothing);
    final withEdit = await places(edit: true);
    expect(_key('diagram-edit'), findsOneWidget);
    // Each control the same distance from the block's right edge.
    expect(withEdit['diagram-save']!.dx, without['diagram-save']!.dx);
    expect(
      withEdit['diagram-full-screen']!.dx,
      without['diagram-full-screen']!.dx,
    );
    expect(
      tester.getCenter(_key('diagram-edit')).dx,
      lessThan(withEdit['diagram-save']!.dx),
    );
    expect(
      withEdit['diagram-save']!.dx,
      lessThan(withEdit['diagram-full-screen']!.dx),
    );
  });
}
