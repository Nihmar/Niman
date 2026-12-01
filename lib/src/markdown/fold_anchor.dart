/// A fold a note's tab remembers (#1396): the line that was folded and a hash
/// of what the line said, so the fold can be put back — and put right when the
/// note was changed outside the app meanwhile.
library;

import 'package:flutter/foundation.dart';

/// One folded line: where it stood and what it said, as a number.
///
/// Two integers a fold, so a note folded all through, whatever its length,
/// costs the workspace a few bytes a heading and nothing is left out for
/// their count. The end of the folded range is not kept: it comes from the
/// note's blocks when the fold is put back, so a fold never hides more or less
/// than what the line opens now.
@immutable
final class FoldAnchor {
  /// The anchor of the line [line] whose text hashes to [hash] ([hashOf]).
  const new({required this.line, required this.hash});

  /// The anchor of line [line], which says [text].
  factory of(int line, String text) =>
      FoldAnchor(line: line, hash: hashOf(text));

  /// Reads one written by [toJson]; null when it is not one.
  static FoldAnchor? fromJson(Object? json) {
    if (json is! Map) return null;
    final line = json['l'];
    final hash = json['h'];
    if (line is! int || line < 0 || hash is! int) return null;
    return FoldAnchor(line: line, hash: hash);
  }

  /// How much of a line's text is hashed: enough to tell lines apart, and a
  /// bound on what one fold reads of a very long line.
  static const int textLimit = 80;

  /// A hash of [text] — a line's — that is the same on every run and every
  /// device: FNV-1a, 32 bits, over the first [textLimit] units of the line
  /// trimmed, never cut through a surrogate pair.
  static int hashOf(String text) {
    final line = text.trim();
    var end = line.length < textLimit ? line.length : textLimit;
    if (end < line.length && end > 0) {
      final last = line.codeUnitAt(end - 1);
      if (last >= 0xD800 && last <= 0xDBFF) end--;
    }
    var hash = 0x811C9DC5;
    for (var at = 0; at < end; at++) {
      hash = ((hash ^ line.codeUnitAt(at)) * 0x01000193) & 0xFFFFFFFF;
    }
    return hash;
  }

  /// The line that was folded, counted from 0.
  final int line;

  /// What it said, as [hashOf] makes of it.
  final int hash;

  /// The stored form.
  Map<String, Object> toJson() => {'l': line, 'h': hash};

  @override
  bool operator ==(Object other) =>
      other is FoldAnchor && other.line == line && other.hash == hash;

  @override
  int get hashCode => Object.hash(line, hash);

  @override
  String toString() => 'FoldAnchor($line, $hash)';
}

/// How far from its old line a fold's text is looked for when the note was
/// changed behind the app's back: a few screens, no more, so a line that went
/// elsewhere is a fold dropped rather than one put on a line that only reads
/// alike. The most a fold reads is therefore `2 * window + 1` lines.
const int foldRelocationWindow = 60;

/// Where [anchor] stands in a note of [lineCount] lines whose line [lineAt]
/// reads, or null when it no longer does.
///
/// The line itself when it still says the same; else the line [hint] lines
/// further on — where the fold before it was found to have gone, since an
/// edit above moves them all alike — when that says it; else the nearest line
/// within [window] that does, the one below first. A line in [taken] belongs to
/// another anchor already and is passed over.
int? relocateFold(
  FoldAnchor anchor, {
  required int lineCount,
  required String Function(int line) lineAt,
  Set<int> taken = const <int>{},
  int window = foldRelocationWindow,
  int hint = 0,
}) {
  bool says(int line) =>
      line >= 0 &&
      line < lineCount &&
      !taken.contains(line) &&
      FoldAnchor.hashOf(lineAt(line)) == anchor.hash;
  if (says(anchor.line)) return anchor.line;
  if (hint != 0 && hint.abs() <= window && says(anchor.line + hint)) {
    return anchor.line + hint;
  }
  for (var distance = 1; distance <= window; distance++) {
    if (says(anchor.line + distance)) return anchor.line + distance;
    if (says(anchor.line - distance)) return anchor.line - distance;
  }
  return null;
}
