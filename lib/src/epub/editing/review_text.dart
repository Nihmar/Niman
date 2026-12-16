/// A block of a chapter's Markdown as the review shows it (#1535): its words,
/// and which of them are not in the block it is compared with.
library;

import 'package:niman/src/epub/edit/chapter_diff.dart';

/// A stretch of text, and whether it is the part that differs.
typedef ReviewSegment = ({String text, bool marked});

final RegExp _token = RegExp(
  r'\s+|[\p{L}\p{N}]+|[^\s\p{L}\p{N}]',
  unicode: true,
);

/// [markdown] as plain words: no heading marks, no quote bar, no list marker,
/// no emphasis, a link as its text, a hard break as a space.
String reviewPlain(String markdown) => markdown
    .replaceAll('\\\n', ' ')
    .replaceAllMapped(
      RegExp(r'!?\[([^\]]*)\]\((?:<[^>]*>|[^)]*)\)'),
      (m) => m[1]!,
    )
    .replaceAllMapped(
      RegExp(r'(^|\n)\s{0,3}(?:#{1,6}\s+|>\s?|[-*+]\s+|\d+[.)]\s+)'),
      (m) => m[1]!,
    )
    .replaceAll(RegExp('[*_~`]+'), '')
    .replaceAllMapped(RegExp(r'\\([\\`*_{}\[\]()#+\-.!|<>~])'), (m) => m[1]!)
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// [text] cut in segments, those that are not in [other] marked. Compared
/// word by word, the words of the two in order.
List<ReviewSegment> reviewSegments(String text, String other) {
  final mine = [for (final m in _token.allMatches(text)) m[0]!];
  final theirs = [
    for (final m in _token.allMatches(other))
      if (m[0]!.trim().isNotEmpty) m[0]!,
  ];
  final words = [
    for (final (i, t) in mine.indexed)
      if (t.trim().isNotEmpty) i,
  ];
  final ids = <String, int>{};
  int id(String word) => ids.putIfAbsent(word, () => ids.length);
  final kept = <int>{
    for (final (_, j) in diffMatches(
      [for (final t in theirs) id(t)],
      [for (final i in words) id(mine[i])],
    ))
      words[j],
  };
  final out = <ReviewSegment>[];
  for (final (i, token) in mine.indexed) {
    // A space between two marked words is marked with them.
    final marked = token.trim().isEmpty
        ? out.isNotEmpty &&
              out.last.marked &&
              i + 1 < mine.length &&
              !kept.contains(i + 1) &&
              mine[i + 1].trim().isNotEmpty
        : !kept.contains(i);
    if (out.isNotEmpty && out.last.marked == marked) {
      out[out.length - 1] = (text: out.last.text + token, marked: marked);
    } else {
      out.add((text: token, marked: marked));
    }
  }
  return out;
}

/// [segments] cut to what is near the marked ones: [context] characters
/// either side of each, with an ellipsis where text was left out. Text with
/// nothing marked is cut to its first `context * 2` characters.
List<ReviewSegment> reviewExcerpt(
  List<ReviewSegment> segments, {
  int context = 60,
}) {
  final total = segments.fold(0, (sum, s) => sum + s.text.length);
  if (total <= context * 3) return segments;
  if (!segments.any((s) => s.marked)) {
    final text = segments.map((s) => s.text).join();
    return [(text: '${text.substring(0, context * 2)}…', marked: false)];
  }
  final out = <ReviewSegment>[];
  for (final (i, segment) in segments.indexed) {
    if (segment.marked) {
      out.add(segment);
      continue;
    }
    final text = segment.text;
    final first = i == 0;
    final last = i == segments.length - 1;
    final String cut;
    if (first && last) {
      cut = text;
    } else if (first) {
      cut = text.length > context
          ? '…${text.substring(text.length - context)}'
          : text;
    } else if (last) {
      cut = text.length > context ? '${text.substring(0, context)}…' : text;
    } else if (text.length > context * 2) {
      cut =
          '${text.substring(0, context)}…'
          '${text.substring(text.length - context)}';
    } else {
      cut = text;
    }
    out.add((text: cut, marked: false));
  }
  return out;
}
