/// Finding a fence in a note's lines, to reopen it in its builder (#1415) or
/// its editor (#1599).
library;

/// One fence of a note: where it opens and closes, and its body.
final class NoteFence {
  /// A fence opening on line [open] (0-based), closing on [close] (null when
  /// it is never closed), with [body] between them; [language] is what it is
  /// called, lowercased.
  const new({
    required this.open,
    required this.close,
    required this.body,
    required this.language,
  });

  /// The word after the opening marks, lowercased; empty for none.
  final String language;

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

/// The fence called [language] opening on line [open] of a note of [lineCount]
/// lines read by [lineAt], or null when that line is not the opening of one at
/// the start of its line. Any fence, for no [language].
NoteFence? noteFenceAt(
  String Function(int line) lineAt,
  int lineCount,
  int open, {
  String? language,
}) {
  if (open < 0 || open >= lineCount) return null;
  final opening = _fenceMarker(lineAt(open));
  if (opening == null) return null;
  final name = opening.info.toLowerCase();
  if (language != null && name != language) return null;
  final body = <String>[];
  for (var line = open + 1; line < lineCount; line++) {
    final text = lineAt(line);
    final marker = _fenceMarker(text);
    if (marker != null &&
        marker.char == opening.char &&
        marker.length >= opening.length &&
        marker.info.isEmpty) {
      return NoteFence(
        open: open,
        close: line,
        body: body.join('\n'),
        language: name,
      );
    }
    body.add(text);
  }
  return NoteFence(
    open: open,
    close: null,
    body: body.join('\n'),
    language: name,
  );
}

/// The `mermaid` fence opening on line [open], as [noteFenceAt] finds one.
NoteFence? mermaidFenceAt(
  String Function(int line) lineAt,
  int lineCount,
  int open,
) => noteFenceAt(lineAt, lineCount, open, language: 'mermaid');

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
    if (marker.info.toLowerCase() == 'mermaid') {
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
