/// The bracket next to the caret and the one it pairs with (#1405): what the
/// source view boxes, and where *Go to matching bracket* goes.
///
/// The search is bounded, so it costs nothing on a huge note: it walks at
/// most [bracketReach] characters from the bracket, and never out of
/// `[lower, upper)` — the block the caret is in, when the view knows it.
/// Nesting is counted per kind: `(` pairs with the `)` that balances it, and
/// the `[` and `{` between them are not looked at.
///
/// Code is told apart from prose by one rule: a bracket in code pairs with
/// every bracket of its window (a fenced block is its own window, and code
/// is written with brackets that nothing else says anything about), a
/// bracket in prose leaves out the ones inside code, an inline span's `(` or
/// a fence's. An escaped bracket counts as any other.
library;

import 'package:niman/src/markdown/source_buffer.dart';

/// How far, in characters, the search for a pair goes from its bracket.
const int bracketReach = 10000;

/// A bracket and what pairs with it: the offsets of the two characters, the
/// partner null when none within reach balances it.
typedef BracketMatch = ({int at, int? partner});

const String _openers = '([{';
const String _closers = ')]}';

/// The bracket next to the caret at [caret] and its partner, or null when
/// no bracket is there.
///
/// The character before the caret is looked at first — the one just typed
/// or stepped over — then the one after it. The search stays in
/// `[lower, upper)`. [inCode] says whether the character at an offset is
/// code; null reads everything as prose.
BracketMatch? matchBracket(
  SourceBuffer buffer,
  int caret, {
  int lower = 0,
  int? upper,
  bool Function(int offset)? inCode,
}) {
  final end = upper ?? buffer.length;
  for (final at in <int>[caret - 1, caret]) {
    if (at < lower || at >= end) continue;
    final bracket = buffer.substring(at, at + 1);
    final opens = _openers.indexOf(bracket);
    final closes = _closers.indexOf(bracket);
    if (opens < 0 && closes < 0) continue;
    // A bracket in code pairs with everything; one in prose, with the
    // prose only.
    final skip = (inCode?.call(at) ?? false) ? null : inCode;
    if (opens >= 0) {
      final close = _closers[opens];
      return (
        at: at,
        partner: _forward(buffer, at, _openers[opens], close, end, skip),
      );
    }
    return (
      at: at,
      partner: _backward(
        buffer,
        at,
        _openers[closes],
        _closers[closes],
        lower,
        skip,
      ),
    );
  }
  return null;
}

/// The closer after the [open] at [at] that balances it, or null.
int? _forward(
  SourceBuffer buffer,
  int at,
  String open,
  String close,
  int upper,
  bool Function(int offset)? skip,
) {
  final stop = at + 1 + bracketReach < upper ? at + 1 + bracketReach : upper;
  if (stop <= at + 1) return null;
  final text = buffer.substring(at + 1, stop);
  var depth = 0;
  for (var i = 0; i < text.length; i++) {
    final char = text[i];
    if (char != open && char != close) continue;
    if (skip != null && skip(at + 1 + i)) continue;
    if (char == open) {
      depth++;
    } else if (depth == 0) {
      return at + 1 + i;
    } else {
      depth--;
    }
  }
  return null;
}

/// The opener before the [close] at [at] that it balances, or null.
int? _backward(
  SourceBuffer buffer,
  int at,
  String open,
  String close,
  int lower,
  bool Function(int offset)? skip,
) {
  final start = at - bracketReach > lower ? at - bracketReach : lower;
  if (start >= at) return null;
  final text = buffer.substring(start, at);
  var depth = 0;
  for (var i = text.length - 1; i >= 0; i--) {
    final char = text[i];
    if (char != open && char != close) continue;
    if (skip != null && skip(start + i)) continue;
    if (char == close) {
      depth++;
    } else if (depth == 0) {
      return start + i;
    } else {
      depth--;
    }
  }
  return null;
}
