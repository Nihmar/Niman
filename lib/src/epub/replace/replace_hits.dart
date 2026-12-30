/// The hits of a replace in the whole book (#1537): every one there is, found
/// off the UI isolate.
///
/// The reader's find stops at `bookFindLimit`; a replace that stopped would
/// leave words of the book as they were without a word, so this one has no
/// limit, and keeps its hits as numbers rather than as objects.
library;

import 'dart:typed_data';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/replace/replace_chapter.dart';
import 'package:niman/src/markdown/edit/find_matcher.dart';
import 'package:niman/src/markdown/edit/find_options.dart';

/// Every hit of a query, in reading order.
final class ReplaceHits {
  /// Hit `i` is the characters `[starts[i], ends[i])` of leaf `leaves[i]` of
  /// its chapter; the hits of chapter `c` are `[firsts[c], firsts[c + 1])`.
  const new({
    required this.firsts,
    required this.leaves,
    required this.starts,
    required this.ends,
  });

  /// No hits.
  static final ReplaceHits none = ReplaceHits(
    firsts: Int32List(1),
    leaves: Int32List(0),
    starts: Int32List(0),
    ends: Int32List(0),
  );

  /// Where each chapter's hits start, and where the last one's end.
  final Int32List firsts;

  /// The leaf each hit is in, counted in its chapter.
  final Int32List leaves;

  /// Where each hit starts in its leaf's text.
  final Int32List starts;

  /// Where each hit ends.
  final Int32List ends;

  /// How many hits there are.
  int get length => leaves.length;

  /// How many chapters have one.
  int get chapterCount {
    var count = 0;
    for (var c = 0; c + 1 < firsts.length; c++) {
      if (firsts[c + 1] > firsts[c]) count++;
    }
    return count;
  }

  /// The chapter hit [index] is in.
  int chapterOf(int index) {
    var low = 0;
    var high = firsts.length - 1;
    while (high - low > 1) {
      final middle = (low + high) >> 1;
      if (firsts[middle] <= index) {
        low = middle;
      } else {
        high = middle;
      }
    }
    return low;
  }
}

/// The hits of [query] in [chapters], here.
ReplaceHits findToReplace(
  List<ReplaceChapter> chapters,
  String query, {
  FindOptions options = const FindOptions(),
}) {
  final matcher = FindMatcher(query, options);
  final firsts = Int32List(chapters.length + 1);
  final leaves = <int>[];
  final starts = <int>[];
  final ends = <int>[];
  for (var c = 0; c < chapters.length; c++) {
    final text = chapters[c].text;
    for (var leaf = 0; leaf < text.count; leaf++) {
      // The limit is the matcher's, on all it was given: none here.
      matcher.matchLine(text.paragraph(leaf), 0, starts, ends, limit: 1 << 50);
      while (leaves.length < starts.length) {
        leaves.add(leaf);
      }
    }
    firsts[c + 1] = starts.length;
  }
  return ReplaceHits(
    firsts: firsts,
    leaves: Int32List.fromList(leaves),
    starts: Int32List.fromList(starts),
    ends: Int32List.fromList(ends),
  );
}

/// [findToReplace], on an isolate.
Future<ReplaceHits> findToReplaceInBackground(
  List<ReplaceChapter> chapters,
  String query, {
  FindOptions options = const FindOptions(),
}) => runApart(() => findToReplace(chapters, query, options: options));
