/// Writing what a builder made of a fence back in the note it is in.
library;

import 'package:niman/src/editor/diagram_starters.dart';
import 'package:niman/src/editor/note_fence.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/surface_controller.dart';

/// Puts [body] where [fence]'s body is, one undo step, the caret on the line
/// after the closing fence.
void replaceFenceBody(
  MarkdownSurfaceController surface,
  NoteFence fence,
  String body,
) {
  final buffer = surface.buffer;
  final close = fence.close;
  // An empty fence has no line to write over: the body goes before its end.
  final empty = fence.bodyStart >= fence.bodyEnd(buffer.lineCount);
  final last = fence.bodyEnd(buffer.lineCount) - 1;
  final start = empty
      ? buffer.offsetOfLine(fence.open) + buffer.lineLengthAt(fence.open)
      : buffer.offsetOfLine(fence.bodyStart);
  final end = empty
      ? start
      : buffer.offsetOfLine(last) + buffer.lineLengthAt(last);
  final written = empty ? '\n$body' : body;
  var caret = start + written.length;
  if (close != null) {
    caret += 1 + buffer.lineLengthAt(close);
    if (close + 1 < buffer.lineCount) caret += 1;
  }
  surface.replaceRange(start, end, written, caret: SelectionModel.at(caret));
}

/// Adds [body] as a new fence called [language] below [fence] (the end of the
/// note when it is gone from where it was), one undo step.
void addFenceBelow(
  MarkdownSurfaceController surface,
  NoteFence? fence,
  String body, {
  String language = 'mermaid',
}) {
  final buffer = surface.buffer;
  final line = fence == null
      ? buffer.lineCount - 1
      : (fence.close ?? buffer.lineCount - 1);
  surface
    ..placeCaret(buffer.offsetOfLine(line) + buffer.lineLengthAt(line))
    ..applyLineCommand(
      (text, selection) => insertDrawnFence(
        text: text,
        selection: selection,
        body: body,
        language: language,
      ),
      context: 1,
    );
}
