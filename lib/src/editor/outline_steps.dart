/// Moving through a note by its headings and by its line numbers (#1395):
/// the next and the previous heading of the outline the editor already
/// holds, where the caret goes to on a heading, and what a typed `line` or
/// `line:column` means.
///
/// Pure functions over the outline and the buffer: nothing here reads the
/// note but the lines it is asked about.
library;

import 'dart:math' as math;

import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/markdown/line_syntax.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The first heading of [entries] — in line order — below [line], or null.
OutlineEntry? headingAfter(List<OutlineEntry> entries, int line) {
  final at = _firstAfter(entries, line);
  return at < entries.length ? entries[at] : null;
}

/// The last heading of [entries] above [line], or null.
OutlineEntry? headingBefore(List<OutlineEntry> entries, int line) {
  final at = _firstAfter(entries, line - 1);
  return at > 0 ? entries[at - 1] : null;
}

/// The index of the first entry whose line is greater than [line].
int _firstAfter(List<OutlineEntry> entries, int line) {
  var low = 0;
  var high = entries.length;
  while (low < high) {
    final mid = (low + high) >> 1;
    if (entries[mid].line <= line) {
      low = mid + 1;
    } else {
      high = mid;
    }
  }
  return low;
}

/// Where the text of the heading on [line] of [buffer] starts, as an offset
/// into the note: past its `#`s and the space after them.
int headingTextOffset(SourceBuffer buffer, int line) {
  final text = buffer.lineAt(line);
  final marker = LineSyntax.headingMarkerOf(text);
  var at = marker == null ? 0 : marker.$1 + marker.$2;
  while (at < text.length && LineSyntax.isSpace(text.codeUnitAt(at))) {
    at++;
  }
  return buffer.offsetOfLine(line) + at;
}

/// A place a writer typed in Go to line: a line, and a column when there is
/// one, both counted from 1.
typedef LineTarget = ({int line, int? column});

/// What [input] asks for — `12` or `12:5` — or null when it is neither.
///
/// A number too long to be a line reads as the largest one, so the clamping
/// of [lineTargetOffset] answers it rather than a refusal.
LineTarget? parseLineTarget(String input) {
  final match = RegExp(r'^\s*(\d+)\s*(?::\s*(\d*)\s*)?$').firstMatch(input);
  if (match == null) return null;
  final column = match[2];
  return (
    line: _number(match[1]!),
    column: column == null || column.isEmpty ? null : _number(column),
  );
}

int _number(String digits) => int.tryParse(digits) ?? _largest;

/// Far above any note's lines or any line's length.
const int _largest = 1 << 40;

/// The offset in [buffer] that [target] names, clamped into the note: the
/// last line when there are fewer, the line's end when it is shorter than
/// the column, and the first line or column for a zero.
int lineTargetOffset(SourceBuffer buffer, LineTarget target) {
  final line = math.min(math.max(target.line, 1), buffer.lineCount) - 1;
  final column = math.max(target.column ?? 1, 1) - 1;
  return buffer.offsetOfLine(line) +
      math.min(column, buffer.lineLengthAt(line));
}

/// [target] as the note will take it: the line and, when one was asked for,
/// the column [lineTargetOffset] lands on, both counted from 1 — what the
/// field shows a number too big or too small turns into.
LineTarget clampedLineTarget(SourceBuffer buffer, LineTarget target) {
  final offset = lineTargetOffset(buffer, target);
  final line = buffer.lineOf(offset);
  return (
    line: line + 1,
    column: target.column == null
        ? null
        : offset - buffer.offsetOfLine(line) + 1,
  );
}
