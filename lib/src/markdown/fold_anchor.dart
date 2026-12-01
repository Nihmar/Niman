/// A fold a note's tab remembers (#1396): the line that was folded and what
/// the line said, so the fold can be put back — and put right when the note
/// was changed outside the app meanwhile.
library;

import 'package:flutter/foundation.dart';

/// One folded line: where it stood and its text.
///
/// The end of the folded range is not kept: it comes from the note's blocks
/// when the fold is put back, so a fold never hides more or less than what
/// the line opens now.
@immutable
final class FoldAnchor {
  /// The anchor of the line [line], which said [text] ([textOf]).
  const new({required this.line, required this.text});

  /// Reads one written by [toJson]; null when it is not one.
  static FoldAnchor? fromJson(Object? json) {
    if (json is! Map) return null;
    final line = json['l'];
    final text = json['t'];
    if (line is! int || line < 0 || text is! String || text.isEmpty) {
      return null;
    }
    return FoldAnchor(line: line, text: text);
  }

  /// How much of a line's text is kept: enough to tell lines apart, not so
  /// much that a note folded all through weighs the workspace down.
  static const int textLimit = 80;

  /// The text an anchor keeps of a line: trimmed, cut at [textLimit] units
  /// without splitting a surrogate pair.
  static String textOf(String line) {
    final text = line.trim();
    if (text.length <= textLimit) return text;
    var end = textLimit;
    final last = text.codeUnitAt(end - 1);
    if (last >= 0xD800 && last <= 0xDBFF) end--;
    return text.substring(0, end);
  }

  /// The line that was folded, counted from 0.
  final int line;

  /// What it said, as [textOf] keeps it.
  final String text;

  /// The stored form.
  Map<String, Object> toJson() => {'l': line, 't': text};

  @override
  bool operator ==(Object other) =>
      other is FoldAnchor && other.line == line && other.text == text;

  @override
  int get hashCode => Object.hash(line, text);

  @override
  String toString() => 'FoldAnchor($line, $text)';
}

/// How far from its old line a fold's text is looked for when the note was
/// changed behind the app's back: a few screens, no more, so a line that went
/// elsewhere is a fold dropped rather than one put on a line that only reads
/// alike.
const int foldRelocationWindow = 60;

/// Where [anchor] stands in a note of [lineCount] lines whose line [lineAt]
/// reads, or null when it no longer does.
///
/// The line itself when it still says the same; else the nearest line within
/// [window] that does, the one below first — what an edit above it moved it
/// to. A line in [taken] belongs to another anchor already and is passed
/// over.
int? relocateFold(
  FoldAnchor anchor, {
  required int lineCount,
  required String Function(int line) lineAt,
  Set<int> taken = const <int>{},
  int window = foldRelocationWindow,
}) {
  bool says(int line) =>
      line >= 0 &&
      line < lineCount &&
      !taken.contains(line) &&
      FoldAnchor.textOf(lineAt(line)) == anchor.text;
  if (says(anchor.line)) return anchor.line;
  for (var distance = 1; distance <= window; distance++) {
    if (says(anchor.line + distance)) return anchor.line + distance;
    if (says(anchor.line - distance)) return anchor.line - distance;
  }
  return null;
}
