/// The replacements of one chapter (#1537), worked out and checked before
/// anything is changed: which edits of its Markdown make the chosen hits read
/// as the replacement, and which hits cannot be replaced and why.
///
/// The chapter is read again with the edits made: its blocks must be the ones
/// it had, and each leaf must say what it said with the hits replaced and the
/// formatting where it was. A leaf that does not is left as it is.
library;

import 'dart:typed_data';

import 'package:niman/src/core/run_apart.dart';
import 'package:niman/src/epub/edit/chapter_diff.dart';
import 'package:niman/src/epub/read_aloud_text.dart';
import 'package:niman/src/epub/replace/replace_leaf.dart';
import 'package:niman/src/epub/replace/replace_reading.dart';
import 'package:niman/src/epub/replace/replace_refusal.dart';
import 'package:niman/src/epub/replace/replace_tree.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/read_block.dart';

/// What to replace in a chapter.
final class ReplaceRequest {
  /// Replaces the hits — hit `i` is the characters `[starts[i], ends[i])` of
  /// leaf `leaves[i]` of [searched] — with [replacement].
  const new({
    required this.markdown,
    required this.searched,
    required this.leaves,
    required this.starts,
    required this.ends,
    required this.replacement,
    this.locked = const [],
  });

  /// The chapter's text as it is now.
  final String markdown;

  /// The leaves' texts as they were searched.
  final List<String> searched;

  /// The leaf each hit is in.
  final Int32List leaves;

  /// Where each hit starts.
  final Int32List starts;

  /// Where each hit ends.
  final Int32List ends;

  /// What each hit becomes: words, not Markdown.
  final String replacement;

  /// The first and last lines of the blocks that cannot be edited.
  final List<(int, int)> locked;
}

/// A stretch of a chapter's text to be written anew.
typedef ReplaceEdit = ({int start, int end, String text});

/// What a chapter's replacements are.
final class ReplacePlan {
  /// The edits, and what was refused.
  const new({
    required this.edits,
    required this.refused,
    required this.replaced,
    required this.at,
  });

  /// The edits of the chapter's text, in order and apart from one another.
  final List<ReplaceEdit> edits;

  /// Why each hit that is not replaced is not, by its place in the request.
  final Map<int, ReplaceRefusal> refused;

  /// How many hits are replaced.
  final int replaced;

  /// Where the first of them is, in the text once edited; null when there is
  /// none.
  final int? at;
}

/// The plan for [request], on an isolate.
Future<ReplacePlan> planReplacementsInBackground(ReplaceRequest request) =>
    runApart(() => planReplacements(request));

/// The plan for [request], here.
ReplacePlan planReplacements(ReplaceRequest request) =>
    _Planner(request).plan();

/// [text] with [edits] made.
String applyReplaceEdits(String text, List<ReplaceEdit> edits) {
  final out = StringBuffer();
  var at = 0;
  for (final edit in edits) {
    out
      ..write(text.substring(at, edit.start))
      ..write(edit.text);
    at = edit.end;
  }
  out.write(text.substring(at));
  return out.toString();
}

/// Where each of the leaves [searched] is among [now], or -1 for one that is
/// not there as it was.
List<int> placeLeaves(List<String> searched, List<String> now) {
  final ids = <String, int>{};
  int idOf(String text) => ids.putIfAbsent(text, () => ids.length);
  final out = List<int>.filled(searched.length, -1);
  final matches = diffMatches(
    [for (final text in searched) idOf(text)],
    [for (final text in now) idOf(text)],
  );
  for (final (was, at) in matches) {
    out[was] = at;
  }
  return out;
}

/// What becomes of one leaf.
final class _Change {
  new(this.leaf, this.hits);

  /// The leaf, in the chapter as it is.
  final int leaf;

  /// The hits still to be replaced in it.
  List<LeafHit> hits;

  /// What it becomes.
  late ReplacedLeaf becomes;
}

final class _Planner {
  new(this.request) : reading = ReplaceReading.of(request.markdown);

  final ReplaceRequest request;
  final ReplaceReading reading;

  /// The replacement as words of one line.
  late final String replacement = request.replacement.replaceAll(
    RegExp(r'[\r\n\t]+'),
    ' ',
  );

  final Map<int, ReplaceRefusal> refused = {};

  /// The place of each leaf that is searched among all that have words.
  late final Map<ReadInline, int> _places = Map.identity()
    ..addEntries([
      for (var i = 0; i < reading.inlines.length; i++)
        MapEntry(reading.inlines[i], i),
    ]);

  late final List<int> _lineStarts = () {
    final out = <int>[0];
    final text = reading.markdown;
    for (var i = text.indexOf('\n'); i >= 0; i = text.indexOf('\n', i + 1)) {
      out.add(i + 1);
    }
    return out;
  }();

  ReplacePlan plan() {
    final byLeaf = <int, List<LeafHit>>{};
    final places = placeLeaves(request.searched, [
      for (final leaf in reading.leaves) leaf.text,
    ]);
    for (var i = 0; i < request.leaves.length; i++) {
      final leaf = places[request.leaves[i]];
      if (leaf < 0) {
        refused[i] = ReplaceRefusal.changed;
      } else if (_isLocked(reading.leaves[leaf])) {
        refused[i] = ReplaceRefusal.locked;
      } else {
        (byLeaf[leaf] ??= []).add((
          index: i,
          start: request.starts[i],
          end: request.ends[i],
        ));
      }
    }
    final changes = [
      for (final leaf in byLeaf.keys.toList()..sort())
        if (_Change(leaf, byLeaf[leaf]!) case final change
            when _work(change, escaped: false))
          change,
    ];
    final kept = _fitting(changes);
    final edits = _editsFor(kept);
    var replaced = 0;
    for (final change in kept) {
      replaced += change.becomes.replaced.length;
    }
    return ReplacePlan(
      edits: edits,
      refused: refused,
      replaced: replaced,
      at: kept.isEmpty
          ? null
          : edits.isEmpty
          ? _offsetOf(reading.leaves[kept.first.leaf].inline.map.positionOf(0)!)
          : edits.first.start,
    );
  }

  bool _isLocked(ReadableLeaf leaf) {
    final first = leaf.node.lines.first.line;
    final last = leaf.node.lines.last.line;
    return request.locked.any((zone) => zone.$1 <= last && zone.$2 >= first);
  }

  /// Works out what [change]'s leaf becomes; false when it stays as it is.
  bool _work(_Change change, {required bool escaped}) {
    final leaf = reading.leaves[change.leaf];
    final becomes = replaceInLeaf(
      text: leaf.inline.text,
      nodes: leaf.inline.nodes,
      hits: change.hits,
      replacement: replacement,
      refuse: (hit, why) => refused[hit.index] = why,
      heading: leaf.node.kind == BlockKind.heading,
      escaped: escaped,
    );
    if (becomes == null) return false;
    change.becomes = becomes;
    return true;
  }

  /// The [changes] that can be made together and read as they should.
  List<_Change> _fitting(List<_Change> changes) {
    var left = changes;
    while (left.isNotEmpty) {
      final after = ReplaceReading.of(
        applyReplaceEdits(reading.markdown, _editsFor(left)),
      );
      if (after.shape != reading.shape ||
          after.inlines.length != reading.inlines.length) {
        if (left.length == 1) return _again(left.single);
        final half = left.length >> 1;
        final first = _fitting(left.sublist(0, half));
        final second = _fitting(left.sublist(half));
        // Each half was read whole; the two leave each other's blocks alone.
        return _holdTogether(first, second);
      }
      final wrong = <_Change>[
        for (final change in left)
          if (!_reads(change, after)) change,
      ];
      if (wrong.isEmpty) return left;
      left = [
        for (final change in left)
          if (!wrong.contains(change) || _retry(change)) change,
      ];
    }
    return left;
  }

  /// A change that alone breaks the chapter, tried once more.
  List<_Change> _again(_Change change) =>
      _retry(change) ? _fitting([change]) : const [];

  /// Works [change] out with every word escaped, or gives it up when that is
  /// what was tried already.
  bool _retry(_Change change) {
    if (!change.becomes.escaped && _work(change, escaped: true)) return true;
    _giveUp(change);
    return false;
  }

  void _giveUp(_Change change) {
    for (final hit in change.hits) {
      refused[hit.index] ??= ReplaceRefusal.unwritable;
    }
  }

  List<_Change> _holdTogether(List<_Change> first, List<_Change> second) {
    final both = [...first, ...second];
    if (first.isEmpty || second.isEmpty) return both;
    final after = ReplaceReading.of(
      applyReplaceEdits(reading.markdown, _editsFor(both)),
    );
    if (after.shape == reading.shape &&
        after.inlines.length == reading.inlines.length &&
        both.every((change) => _reads(change, after))) {
      return both;
    }
    second.forEach(_giveUp);
    return first;
  }

  /// Whether [change]'s leaf reads in [after] as it should.
  bool _reads(_Change change, ReplaceReading after) {
    final leaf = reading.leaves[change.leaf];
    final now = after.inlines[_places[leaf.inline]!];
    if (now.text != change.becomes.text) return false;
    if (canonOfPieces(replacePieces(now.text, now.nodes)) !=
        change.becomes.canon) {
      return false;
    }
    final plain = StringBuffer();
    var at = 0;
    for (final hit in change.becomes.replaced) {
      plain
        ..write(leaf.text.substring(at, hit.start))
        ..write(replacement);
      at = hit.end;
    }
    plain.write(leaf.text.substring(at));
    return _oneSpace('$plain') == _oneSpace(readableText(now));
  }

  static String _oneSpace(String text) =>
      text.replaceAll(RegExp(r'[ \t\r\n]+'), ' ').trim();

  List<ReplaceEdit> _editsFor(List<_Change> changes) => [
    for (final change in changes)
      for (final edit in change.becomes.edits)
        _placed(edit, reading.leaves[change.leaf].inline),
  ];

  /// [edit] of a leaf's text as an edit of the chapter's.
  ReplaceEdit _placed(LeafEdit edit, ReadInline inline) {
    final map = inline.map;
    final text = inline.text;
    int after(int offset) => _offsetOf(map.positionOf(offset - 1)!) + 1;
    bool isEnding(int offset) => text.codeUnitAt(offset) == 0x0A;
    final start = edit.start > 0 && !isEnding(edit.start - 1)
        ? after(edit.start)
        : _offsetOf(map.positionOf(edit.start)!);
    final end = edit.end == edit.start
        ? start
        : edit.end < text.length && !isEnding(edit.end)
        ? _offsetOf(map.positionOf(edit.end)!)
        : after(edit.end);
    return (start: start, end: end, text: edit.text);
  }

  int _offsetOf(({int line, int column}) position) =>
      _lineStarts[position.line] + position.column;
}
