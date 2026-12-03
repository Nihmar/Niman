// Shared by the diagram builder's note-level tests (#1415): a note on the
// editor surface in source or live mode, with the Diagram commands over it.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/render/diagram_edit_scope.dart';
import 'package:niman/src/markdown/render/markdown_read_view.dart';
import 'package:niman/src/markdown/render/markdown_theme.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/preview/math_cache.dart';
import 'package:niman/src/ui/note_diagram_edit.dart';
import 'package:niman/src/ui/note_diagram_insert.dart';

const MarkdownTheme noteTheme = MarkdownTheme(
  body: TextStyle(fontSize: 14, height: 1.5, fontFamily: 'monospace'),
  heading1: TextStyle(fontSize: 25),
  heading2: TextStyle(fontSize: 21),
  heading3: TextStyle(fontSize: 18),
  heading4: TextStyle(fontSize: 16),
  heading5: TextStyle(fontSize: 14),
  heading6: TextStyle(fontSize: 13),
  code: TextStyle(fontSize: 14, fontFamily: 'monospace'),
  quote: TextStyle(fontSize: 14),
  tableCell: TextStyle(fontSize: 14),
  tableHeader: TextStyle(fontSize: 14),
  link: TextStyle(fontSize: 14),
  wikilink: TextStyle(fontSize: 14),
  tag: TextStyle(fontSize: 14),
  marker: TextStyle(fontSize: 14),
  codeHighlight: <String, TextStyle>{},
  rule: Color(0xFF888888),
  codeBackground: Color(0xFFEEEEEE),
  quoteBar: Color(0xFFCCCCCC),
  tableBorder: Color(0xFFCCCCCC),
  markerDim: Color(0xFF999999),
  blockSpacing: 10,
  listIndentPerLevel: 22,
  quoteIndentPerLevel: 12,
  codePadding: 8,
  quoteBarWidth: 3,
  ruleThickness: 1,
  tableCellPadding: EdgeInsets.all(4),
  lineHeight: 21,
);

/// A note on screen with the Diagram commands over it.
final class NoteRig {
  new(this.surface, this.insert, this.edit);

  final MarkdownSurfaceController surface;
  final NoteDiagramInsert insert;
  final NoteDiagramEdit edit;

  /// How often the editor was given the focus back.
  int focused = 0;

  /// How often the read pane was told an edit landed.
  int edited = 0;

  /// How often the read pane was left for the editor.
  int editorShown = 0;

  /// Whether the read pane shows the note as it is now.
  bool snapshotCurrent = true;

  /// The note's text.
  String get text => surface.buffer.text;
}

/// Shows [note] in [mode] with the caret at [caret], and the commands over
/// it. With [read] the note is shown in a read view instead, over the same
/// buffer, as the read pane shows it; either way a diagram's Edit button is
/// wired to the commands as the note's panes wire it.
Future<NoteRig> pumpNote(
  WidgetTester tester,
  MarkdownSurfaceMode mode, {
  String note = 'Intro\n\nOutro\n',
  int caret = 5,
  bool read = false,
}) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late final NoteRig rig;
  final buffer = SourceBuffer.fromText(note);
  final surface = MarkdownSurfaceController(buffer, caret: caret);
  late BuildContext noteContext;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            Builder(
              builder: (context) {
                noteContext = context;
                return const SizedBox.shrink();
              },
            ),
            Expanded(
              child: DiagramEditScope(
                onEdit: read
                    ? (line) => unawaited(rig.edit.editFromRead(line))
                    : (line) => unawaited(rig.edit.editFromEditor(line)),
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
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pump();
  final insert = NoteDiagramInsert(
    surface: () => surface,
    canInsert: () => true,
    context: () => noteContext,
    mounted: () => true,
    focus: () => rig.focused++,
  );
  final edit = NoteDiagramEdit(
    insert: insert,
    snapshot: (editor) => rig.snapshotCurrent ? editor : null,
    showEditor: () => rig.editorShown++,
    onEdited: () => rig.edited++,
  );
  return rig = NoteRig(surface, insert, edit);
}

/// The surface keeps a caret blinking, so the frames are given, not awaited.
Future<void> settleFrames(WidgetTester tester) async {
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
