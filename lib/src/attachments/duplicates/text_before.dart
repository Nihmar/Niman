/// A text as it was before a change (#1582).
library;

import 'dart:math' as math;

/// What a change replaced in a text: enough to have the old one back from the
/// new one, without keeping either whole. A picture can be in thousands of
/// notes.
final class TextBefore {
  const new _(this._start, this._old, this._new);

  /// The change from [before] to [after].
  factory of(String before, String after) {
    final most = math.min(before.length, after.length);
    var start = 0;
    while (start < most &&
        before.codeUnitAt(start) == after.codeUnitAt(start)) {
      start++;
    }
    var end = 0;
    while (end < most - start &&
        before.codeUnitAt(before.length - 1 - end) ==
            after.codeUnitAt(after.length - 1 - end)) {
      end++;
    }
    return TextBefore._(
      start,
      before.substring(start, before.length - end),
      after.substring(start, after.length - end),
    );
  }

  final int _start;
  final String _old;
  final String _new;

  /// The text as it was, of [after]; null when it is not the text the change
  /// made.
  String? from(String after) {
    final end = _start + _new.length;
    return end <= after.length && after.startsWith(_new, _start)
        ? after.replaceRange(_start, end, _old)
        : null;
  }
}
