/// Choosing which stretches of a note to show under a search result: where
/// the typed words are most, and closest.
library;

import 'package:niman/src/search/passage_matcher.dart';

/// A stretch of text, from `start` up to `end`.
typedef PassageSpan = ({int start, int end});

/// How far apart the first and the last word of a passage may start: about a
/// line and a half of a result, so the words that make it are all in view.
const int passageWindow = 90;

/// How many passages are picked at most.
const int passageLimit = 20;

/// The text a passage shows on each side of its words at most
/// (`excerptRadius` in `search_excerpt.dart`) and at least.
const int _padMost = 40;
const int _padLeast = 20;

/// How much text a passage shows in all, words included, when it can.
const int _passageWidth = 160;

/// The marks of [hits] (sorted by where they start): each hit, those that
/// overlap one another made one — a phrase and the words in it are one
/// mark.
List<PassageSpan> marksOf(List<PassageHit> hits) {
  final marks = <PassageSpan>[];
  for (final hit in hits) {
    if (marks.isNotEmpty && hit.start < marks.last.end) {
      if (hit.end > marks.last.end) {
        marks[marks.length - 1] = (start: marks.last.start, end: hit.end);
      }
    } else {
      marks.add((start: hit.start, end: hit.end));
    }
  }
  return marks;
}

/// The passages of a text [textLength] long that [hits] (sorted by where
/// they start, of [needleCount] needles) make best, at most [limit]: the
/// best first, the others in the order they are in the text.
///
/// A passage is the words that start within [window] of one another. One
/// that has more of the different needles is better; among those, one with
/// more occurrences; among those, the one whose words are closer; then the
/// earlier one. Two passages never share text.
List<PassageSpan> pickPassages(
  List<PassageHit> hits,
  int needleCount,
  int textLength, {
  int window = passageWindow,
  int limit = passageLimit,
}) {
  final count = hits.length;
  if (count == 0) return const [];
  // The best window starting at each hit, as the room it takes in the list
  // (`last`: its last hit), how many different needles it holds and how
  // many occurrences.
  final last = List<int>.filled(count, 0);
  final distinct = List<int>.filled(count, 0);
  final inside = List<int>.filled(needleCount, 0);
  var different = 0;
  var to = 0;
  for (var from = 0; from < count; from++) {
    if (to < from) to = from;
    while (to < count && hits[to].start - hits[from].start <= window) {
      if (inside[hits[to].needle]++ == 0) different++;
      to++;
    }
    last[from] = to - 1;
    distinct[from] = different;
    if (--inside[hits[from].needle] == 0) different--;
  }
  final order = List<int>.generate(count, (i) => i)
    ..sort((a, b) {
      var byThat = distinct[b].compareTo(distinct[a]);
      if (byThat != 0) return byThat;
      byThat = (last[b] - b).compareTo(last[a] - a);
      if (byThat != 0) return byThat;
      byThat = (hits[last[a]].end - hits[a].start).compareTo(
        hits[last[b]].end - hits[b].start,
      );
      return byThat != 0 ? byThat : a.compareTo(b);
    });
  final picked = <PassageSpan>[];
  for (final from in order) {
    if (picked.length == limit) break;
    var end = 0;
    for (var i = from; i <= last[from]; i++) {
      if (hits[i].end > end) end = hits[i].end;
    }
    final room = ((_passageWidth - (end - hits[from].start)) ~/ 2).clamp(
      _padLeast,
      _padMost,
    );
    final span = (
      start: hits[from].start - room < 0 ? 0 : hits[from].start - room,
      end: end + room > textLength ? textLength : end + room,
    );
    if (picked.every((p) => span.start >= p.end || span.end <= p.start)) {
      picked.add(span);
    }
  }
  final rest = picked.sublist(1)..sort((a, b) => a.start.compareTo(b.start));
  return [picked.first, ...rest];
}
