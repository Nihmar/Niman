/// What frames the editor pane of the open note: its find bar above it and
/// the find keys over both (issue #100 moved it out of `note_view.dart`).
library;

import 'package:flutter/widgets.dart';
import 'package:niman/src/editor/find_bar.dart';
import 'package:niman/src/editor/note_column.dart';

/// The editor pane's frame. Purely presentational: everything it reads
/// arrives as constructor params.
final class NoteEditorFrame extends StatelessWidget {
  /// Frames [child], the note, under the bar of [find].
  const new({
    required this.find,
    required this.column,
    required this.onKey,
    required this.child,
    super.key,
  });

  /// The note's find & replace, whose bar shows above the note.
  final FindBarModel find;

  /// Where the note's text sits across the pane.
  final NoteColumn column;

  /// The find keys, for the note and its bar.
  final FocusOnKeyEventCallback onKey;

  /// The note.
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: onKey,
    child: Column(
      children: <Widget>[
        ListenableBuilder(
          listenable: find,
          builder: (context, _) =>
              FindBar(controller: find, column: column, keyPrefix: 'source'),
        ),
        Expanded(child: child),
      ],
    ),
  );
}
