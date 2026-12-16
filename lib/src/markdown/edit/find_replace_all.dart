/// What Replace all writes (#1359, #1394): one edit over the matches of the
/// note, built from the buffer's own pieces.
library;

import 'package:niman/src/markdown/edit/edit_step.dart';
import 'package:niman/src/markdown/edit/find_matcher.dart';
import 'package:niman/src/markdown/edit/find_replacement.dart';
import 'package:niman/src/markdown/source_buffer.dart';

/// The edit that replaces every one of a list of matches.
///
/// One edit over the span from the first match to the last, built from the
/// buffer's own pieces (the note is not joined), and so one undo step however
/// many matches there were. The step is one hunk a match — what each was, what
/// replaced it, the unchanged text between — handed over as it is: the span is
/// neither copied nor compared to find what changed (#1359).
final class ReplaceAllEdit {
  /// The edit that replaces the matches `[starts[i], ends[i])` of [buffer] —
  /// at least one, in note order — with what [matcher] makes of [template]
  /// for each, and where the caret [caretWas] goes: moved by the matches
  /// before it.
  ///
  /// A match the note's guard keeps from being changed is left as it is
  /// (#1535); with none left the edit changes nothing.
  factory of(
    SourceBuffer buffer,
    List<int> allStarts,
    List<int> allEnds,
    FindMatcher matcher,
    String template, {
    required int caretWas,
  }) {
    final (starts, ends) = matchesTheGuardAllows(buffer, allStarts, allEnds);
    if (starts.isEmpty) return ReplaceAllEdit._(0, 0, '', const [], caretWas);
    var caret = caretWas;
    final first = starts.first;
    final out = StringBuffer();
    final hunks = <EditHunk>[];
    var at = first;
    // The line a pattern's replacement is read in, for its groups and what it
    // looks around at: the matches come in order, so a line is read once.
    var lineIndex = -1;
    var lineText = '';
    var lineBase = 0;
    // What the query matched, as the note spells it: the query itself when
    // the search is literal and by case, the note's own text when it is not.
    final spelled = matcher.options.caseSensitive && !matcher.options.regex;
    final eol = buffer.eol;
    for (var match = 0; match < starts.length; match++) {
      var replacement = template;
      if (matcher.multiline) {
        replacement = matcher.replacementIn(
          buffer,
          starts[match],
          ends[match],
          template,
        );
      } else if (!matcher.replacesAlike) {
        if (lineIndex < 0 || starts[match] > lineBase + lineText.length) {
          lineIndex = buffer.lineOf(starts[match]);
          lineText = buffer.lineAt(lineIndex);
          lineBase = buffer.offsetOfLine(lineIndex);
        }
        replacement = matcher.replacementFor(
          lineText,
          starts[match] - lineBase,
          ends[match] - lineBase,
          template,
        );
      }
      replacement = withLineEnding(replacement, eol);
      if (ends[match] <= caretWas) {
        caret += replacement.length - (ends[match] - starts[match]);
      }
      final gap = buffer.substring(at, starts[match]);
      out
        ..write(gap)
        ..write(replacement);
      hunks.add(
        EditHunk(
          gap: gap.length,
          removed: spelled && !matcher.multiline
              ? matcher.query
              : buffer.substring(starts[match], ends[match]),
          inserted: replacement,
        ),
      );
      at = ends[match];
    }
    return ReplaceAllEdit._(first, at, out.toString(), hunks, caret);
  }

  const new _(this.start, this.end, this.text, this.hunks, this.caret);

  /// Where the edit starts: the first match.
  final int start;

  /// Where it ends: the end of the last match.
  final int end;

  /// What takes the place of `[start, end)`.
  final String text;

  /// One hunk a match.
  final List<EditHunk> hunks;

  /// Where the caret goes.
  final int caret;
}

/// The matches `[starts[i], ends[i])` of [buffer] its guard lets be changed
/// (#1535): all of them for a note with none.
(List<int>, List<int>) matchesTheGuardAllows(
  SourceBuffer buffer,
  List<int> starts,
  List<int> ends,
) {
  if (buffer.guard == null) return (starts, ends);
  final kept = [
    for (var i = 0; i < starts.length; i++)
      if (buffer.allows(starts[i], ends[i])) i,
  ];
  return ([for (final i in kept) starts[i]], [for (final i in kept) ends[i]]);
}
