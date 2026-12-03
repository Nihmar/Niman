/// Finding a `mermaid` fence in a note's lines, to reopen it in its builder
/// (#1415).
library;

/// One `mermaid` fence of a note: where it opens and closes, and its body.
final class MermaidFence {
  /// A fence opening on line [open] (0-based), closing on [close] (null when
  /// it is never closed), with [body] between them.
  const new({required this.open, required this.close, required this.body});

  /// The line of the opening fence.
  final int open;

  /// The line of the closing fence, or null for a fence that runs to the
  /// end of the note.
  final int? close;

  /// The lines between the fences, joined by `\n`.
  final String body;

  /// The first line of the body.
  int get bodyStart => open + 1;

  /// One past the last line of the body: the closing fence's line, or the
  /// note's line count when there is none.
  int bodyEnd(int lineCount) => close ?? lineCount;
}

final RegExp _marker = RegExp(r'^(`{3,}|~{3,})(.*)$');

/// The fence marker a line is, as its character, its length and what
/// follows it; null for any other line.
///
/// Only a fence at the start of its line: one a quote or a list item holds
/// is the container's, and the builder does not reach into it.
({String char, int length, String info})? _fenceMarker(String line) {
  final match = _marker.firstMatch(line);
  if (match == null) return null;
  final run = match.group(1)!;
  final info = match.group(2)!;
  // A backtick fence's info string cannot hold a backtick.
  if (run.startsWith('`') && info.contains('`')) return null;
  return (char: run[0], length: run.length, info: info.trim());
}

bool _isMermaid(String info) => info.toLowerCase() == 'mermaid';

/// The `mermaid` fence opening on line [open] of a note of [lineCount] lines
/// read by [lineAt], or null when that line is not the opening of one at
/// the start of its line.
MermaidFence? mermaidFenceAt(
  String Function(int line) lineAt,
  int lineCount,
  int open,
) {
  if (open < 0 || open >= lineCount) return null;
  final opening = _fenceMarker(lineAt(open));
  if (opening == null || !_isMermaid(opening.info)) return null;
  final body = <String>[];
  for (var line = open + 1; line < lineCount; line++) {
    final text = lineAt(line);
    final marker = _fenceMarker(text);
    if (marker != null &&
        marker.char == opening.char &&
        marker.length >= opening.length &&
        marker.info.isEmpty) {
      return MermaidFence(open: open, close: line, body: body.join('\n'));
    }
    body.add(text);
  }
  return MermaidFence(open: open, close: null, body: body.join('\n'));
}

/// How far above the caret [mermaidFenceAround] looks for an opening fence:
/// more than a diagram the builder would open has rows.
const int _reach = 2000;

/// The line a `mermaid` fence opens on when line [caret] is inside it —
/// on either fence's line too — or null.
///
/// Looks up from [caret] for the nearest fence line, so a long note costs
/// the length of the diagram and no more.
int? mermaidFenceAround(
  String Function(int line) lineAt,
  int lineCount,
  int caret,
) {
  if (caret < 0 || caret >= lineCount) return null;
  var closing = false;
  for (var line = caret; line >= 0 && caret - line <= _reach; line--) {
    final marker = _fenceMarker(lineAt(line));
    if (marker == null) continue;
    if (_isMermaid(marker.info)) {
      final fence = mermaidFenceAt(lineAt, lineCount, line);
      if (fence == null) return null;
      final end = fence.close ?? lineCount - 1;
      return caret <= end ? line : null;
    }
    // A bare fence line: the closing one of a fence above (when the caret
    // is on it, that fence is the one asked about), or the opening of a
    // code block the caret is in or after.
    if (marker.info.isNotEmpty || closing) return null;
    closing = true;
    if (line != caret) return null;
  }
  return null;
}
