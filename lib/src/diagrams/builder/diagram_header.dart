/// A cheap look at a fence's first line, to offer the builder (#1415).
library;

/// Whether [source], a `mermaid` fence's content, starts as one of the kinds
/// with a builder.
///
/// Reads the first word of the first line that has one and nothing else —
/// the diagram view asks on every build. Whether the builder can then hold
/// the block is for `readDraft` to say, when it is opened.
bool sourceHasBuilder(String source) {
  var at = 0;
  while (at < source.length && _isBlank(source.codeUnitAt(at))) {
    at++;
  }
  var end = at;
  while (end < source.length && _isWord(source.codeUnitAt(end))) {
    end++;
  }
  if (end == at) return false;
  return switch (source.substring(at, end).toLowerCase()) {
    'pie' ||
    'flowchart' ||
    'graph' ||
    'sequencediagram' ||
    'mindmap' ||
    'gantt' ||
    'timeline' ||
    'statediagram' ||
    'statediagram-v2' => true,
    _ => false,
  };
}

bool _isBlank(int unit) =>
    unit == 0x20 || unit == 0x09 || unit == 0x0A || unit == 0x0D;

bool _isWord(int unit) =>
    (unit >= 0x41 && unit <= 0x5A) ||
    (unit >= 0x61 && unit <= 0x7A) ||
    (unit >= 0x30 && unit <= 0x39) ||
    unit == 0x5F ||
    unit == 0x2D;
