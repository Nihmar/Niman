import 'dart:math' as math;

import 'package:niman/src/markdown/edit/line_edit.dart';
import 'package:niman/src/markdown/edit/selection_model.dart';
import 'package:niman/src/markdown/source_buffer.dart';

const String _open = '<!--';
const String _close = '-->';

/// How many lines either side of the selection are read looking for the
/// comment around it: a comment longer than that is not found, and the
/// selection is commented as any other text.
const int _reach = 2000;

/// The edit that toggles an HTML comment — `<!-- … -->`, the one comment every
/// Markdown renderer hides — on the selection (#1392): it is wrapped in one,
/// or, when it is inside a comment or is one, the comment's markers are taken
/// off.
///
/// A caret comments the line it is on, from its first character to its last;
/// on an empty line it opens an empty comment with the caret inside. A
/// selection that ends at the start of a line leaves that line out. A text that
/// holds a `-->` cannot be wrapped — the comment would end there — and is left
/// as it is (null). Comments do not nest, so inside one a toggle is always the
/// way out.
LineEdit? toggleCommentEdit(SourceBuffer buffer, SelectionModel selection) {
  final at = selection.clampTo(buffer.length);
  final around = _commentAround(buffer, at);
  if (around != null) return _uncomment(buffer, at, around);
  if (at.isCollapsed) return _commentLine(buffer, at);
  return _commentRange(buffer, at);
}

/// The comment — where its `<!--` starts and its `-->` ends — that holds the
/// selection, or null.
({int start, int end})? _commentAround(SourceBuffer buffer, SelectionModel at) {
  final start = _openerBefore(buffer, at.start);
  if (start != null) {
    final end = _closerAfter(buffer, start);
    if (end != null && end >= at.end) return (start: start, end: end);
  }
  if (!at.isCollapsed) return null;
  // A caret after the closer of a comment that is the whole line: the line is
  // what is commented, wherever the caret is on it.
  final line = buffer.lineOf(at.caret);
  final text = buffer.lineAt(line);
  final lead = text.length - text.trimLeft().length;
  final tail = text.trimRight().length;
  if (tail - lead < _open.length + _close.length) return null;
  if (!text.startsWith(_open, lead) ||
      !text.startsWith(_close, tail - _close.length)) {
    return null;
  }
  final from = buffer.offsetOfLine(line) + lead;
  final end = _closerAfter(buffer, from);
  if (end != buffer.offsetOfLine(line) + tail) return null;
  return (start: from, end: end!);
}

/// Where the `<!--` that is open at [from] starts: the last one before it
/// that no `-->` follows, with `from` inside it or at its start.
int? _openerBefore(SourceBuffer buffer, int from) {
  var line = buffer.lineOf(from);
  var column = from - buffer.offsetOfLine(line);
  final top = math.max(0, line - _reach);
  while (true) {
    final text = buffer.lineAt(line);
    final open = text.lastIndexOf(_open, math.min(column, text.length));
    // A closer counts when it ends before [from].
    final close = column >= _close.length
        ? text.lastIndexOf(
            _close,
            math.min(column - _close.length, text.length),
          )
        : -1;
    if (open > close) return buffer.offsetOfLine(line) + open;
    if (close >= 0 || line == top) return null;
    line--;
    column = buffer.lineLengthAt(line);
  }
}

/// Where the comment opened at [opener] ends, past its `-->`, or null.
int? _closerAfter(SourceBuffer buffer, int opener) {
  var line = buffer.lineOf(opener);
  var column = opener - buffer.offsetOfLine(line) + _open.length;
  final bottom = math.min(buffer.lineCount - 1, line + _reach);
  while (true) {
    final text = buffer.lineAt(line);
    if (column <= text.length) {
      final close = text.indexOf(_close, column);
      if (close >= 0) return buffer.offsetOfLine(line) + close + _close.length;
    }
    if (line == bottom) return null;
    line++;
    column = 0;
  }
}

/// Takes the markers off the comment [around], with the one space either side
/// of the text that writing them left, and the line breaks of markers that
/// stood on lines of their own.
LineEdit? _uncomment(
  SourceBuffer buffer,
  SelectionModel at,
  ({int start, int end}) around,
) {
  final whole = buffer.substring(around.start, around.end);
  var body = whole.substring(_open.length, whole.length - _close.length);
  var head = _open.length;
  final startLine = buffer.lineOf(around.start);
  final endLine = buffer.lineOf(around.end);
  final lineEnd = buffer.offsetOfLine(endLine) + buffer.lineLengthAt(endLine);
  final alone =
      startLine != endLine &&
      buffer
          .substring(buffer.offsetOfLine(startLine), around.start)
          .trim()
          .isEmpty &&
      buffer.substring(around.end, lineEnd).trim().isEmpty;
  if (alone && body.startsWith('\r\n')) {
    body = body.substring(2);
    head += 2;
  } else if (alone && body.startsWith('\n')) {
    body = body.substring(1);
    head += 1;
  } else if (body.startsWith(' ')) {
    body = body.substring(1);
    head += 1;
  }
  if (alone && body.endsWith('\r\n')) {
    body = body.substring(0, body.length - 2);
  } else if (alone && body.endsWith('\n')) {
    body = body.substring(0, body.length - 1);
  } else if (body.endsWith(' ')) {
    body = body.substring(0, body.length - 1);
  }
  int place(int offset) =>
      around.start + (offset - around.start - head).clamp(0, body.length);
  return lineReplacement(
    buffer,
    start: around.start,
    end: around.end,
    text: body,
    selection: SelectionModel(
      anchor: place(at.anchor),
      extent: place(at.extent),
    ),
  );
}

/// The line the caret is on, written inside a comment.
LineEdit? _commentLine(SourceBuffer buffer, SelectionModel at) {
  final line = buffer.lineOf(at.caret);
  final text = buffer.lineAt(line);
  final lineStart = buffer.offsetOfLine(line);
  final lead = text.length - text.trimLeft().length;
  final tail = text.trimRight().length;
  if (lead >= tail) {
    // Nothing on the line: an empty comment, the caret inside it.
    final end = lineStart + text.length;
    return LineEdit(
      start: end,
      end: end,
      text: '$_open  $_close',
      selection: SelectionModel.at(end + _open.length + 1),
    );
  }
  final inner = text.substring(lead, tail);
  if (inner.contains(_close)) return null;
  final column = at.caret - lineStart;
  return lineReplacement(
    buffer,
    start: lineStart + lead,
    end: lineStart + tail,
    text: '$_open $inner $_close',
    selection: SelectionModel.at(
      at.caret +
          (column < lead
              ? 0
              : column <= tail
              ? _open.length + 1
              : _open.length + _close.length + 2),
    ),
  );
}

/// The selected text, written inside a comment and still selected.
LineEdit? _commentRange(SourceBuffer buffer, SelectionModel at) {
  final firstLine = buffer.lineOf(at.start);
  final lastLine = buffer.lineOf(at.end);
  var end = at.end;
  // A selection that ends at the start of a line leaves that line out.
  if (lastLine > firstLine && end == buffer.offsetOfLine(lastLine)) {
    end = buffer.offsetOfLine(lastLine - 1) + buffer.lineLengthAt(lastLine - 1);
  }
  if (end <= at.start) return null;
  final inner = buffer.substring(at.start, end);
  if (inner.contains(_close)) return null;
  int place(int offset) => offset.clamp(at.start, end) + _open.length + 1;
  return lineReplacement(
    buffer,
    start: at.start,
    end: end,
    text: '$_open $inner $_close',
    selection: SelectionModel(
      anchor: place(at.anchor),
      extent: place(at.extent),
    ),
  );
}
