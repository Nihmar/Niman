/// Where a chapter's changed paragraphs are (#1535), for the editor's
/// previous and next change: a paragraph is a run of lines between blank
/// ones, and it is changed when one of its lines is. The lines say it
/// themselves — `ChapterMarks.isChangedLine`, the test the words drawn as
/// changed start from — so nothing is diffed a second time, and only the
/// lines between the caret and the change found are looked at.
library;

/// The changed paragraphs of a text of [lineCount] lines.
final class ChangedParagraphs {
  /// Looks at the lines through [lineAt], and asks [isChanged] of the ones
  /// that have words.
  const new({
    required this.lineCount,
    required this.lineAt,
    required this.isChanged,
  });

  /// How many lines the text has.
  final int lineCount;

  /// The text of a line.
  final String Function(int line) lineAt;

  /// Whether a line is not the chapter's as it was.
  final bool Function(int line) isChanged;

  bool _blank(int line) => lineAt(line).trim().isEmpty;

  /// The first line of the first changed paragraph, or null.
  int? get first => _from(0);

  /// The first line of the last changed paragraph, or null.
  int? get last => _upTo(lineCount - 1);

  /// The first line of the first changed paragraph after the one [line] is
  /// in, or null.
  int? after(int line) {
    var at = line.clamp(0, lineCount);
    while (at < lineCount && !_blank(at)) {
      at++;
    }
    return _from(at);
  }

  /// The first line of the last changed paragraph before the one [line] is
  /// in, or null.
  int? before(int line) {
    var at = line.clamp(0, lineCount - 1);
    if (at < 0) return null;
    while (at > 0 && !_blank(at) && !_blank(at - 1)) {
      at--;
    }
    return _upTo(at - 1);
  }

  int? _from(int from) {
    var at = from;
    while (at < lineCount) {
      if (_blank(at)) {
        at++;
        continue;
      }
      final start = at;
      var changed = false;
      while (at < lineCount && !_blank(at)) {
        changed = changed || isChanged(at);
        at++;
      }
      if (changed) return start;
    }
    return null;
  }

  int? _upTo(int from) {
    var at = from;
    while (at >= 0) {
      if (_blank(at)) {
        at--;
        continue;
      }
      var changed = false;
      while (at >= 0 && !_blank(at)) {
        changed = changed || isChanged(at);
        at--;
      }
      if (changed) return at + 1;
    }
    return null;
  }
}
