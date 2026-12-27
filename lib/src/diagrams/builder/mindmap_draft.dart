/// The mind map the builder edits (#1585): an outline, each topic as deep
/// as it is indented.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/mind_topic_draft.dart';
import 'package:niman/src/diagrams/builder/rows_draft.dart';

export 'package:niman/src/diagrams/builder/mind_topic_draft.dart';

/// A mind map: its [topics] in the order they are written, the first the
/// root, at depth 0, and each of the others at most one deeper than the one
/// before it.
@immutable
final class MindMapDraft extends RowsDraft {
  /// Creates a mind map.
  const new({
    this.topics = const [],
    this.preamble = const [],
    this.kept = const [],
  });

  /// The topics.
  final List<MindTopicDraft> topics;

  /// The lines kept as written before the header.
  final List<String> preamble;

  /// The lines kept as written between the header and the root.
  final List<String> kept;

  @override
  List<Object> get rows => topics;

  @override
  bool get hasTitle => false;

  @override
  bool get isComplete => topics.isNotEmpty;

  @override
  MindMapDraft withTitle(String title) => this;

  /// Where the topic [id] is, or -1.
  int indexOf(String id) => topics.indexWhere((topic) => topic.id == id);

  @override
  int? rowOf(DraftPart part) {
    final at = part is DraftBox ? indexOf(part.id) : -1;
    return at < 0 ? null : at;
  }

  /// The index past the last topic under the one at [index].
  int endOf(int index) => _endIn(topics, index);

  /// The topic the one at [index] hangs from, or -1 for the root.
  int parentOf(int index) {
    final depth = topics[index].depth;
    return topics.lastIndexWhere((topic) => topic.depth < depth, index);
  }

  /// This map with the lines kept before and after the header changed.
  MindMapDraft withKept({List<String>? preamble, List<String>? kept}) =>
      MindMapDraft(
        topics: topics,
        preamble: preamble ?? this.preamble,
        kept: kept ?? this.kept,
      );

  /// This map with the topic at [index] made [topic].
  MindMapDraft withTopic(int index, MindTopicDraft topic) =>
      _with([...topics]..[index] = topic);

  /// This map with a new topic last under the one at [index], and its id;
  /// the root of an empty map.
  (MindMapDraft, String) addUnder(int index) =>
      topics.isEmpty ? _add(0, 0) : _add(endOf(index), topics[index].depth + 1);

  /// This map with a new topic after the one at [index] and all under it,
  /// as deep as it, and its id; under it where it is the root.
  (MindMapDraft, String) addAfter(int index) =>
      index <= 0 ? addUnder(0) : _add(endOf(index), topics[index].depth);

  (MindMapDraft, String) _add(int at, int depth) {
    var number = topics.length;
    while (indexOf('n$number') >= 0) {
      number++;
    }
    final topic = MindTopicDraft(id: 'n$number', label: '', depth: depth);
    return (_with([...topics]..insert(at, topic)), topic.id);
  }

  @override
  String? textAt(int index) => topics[index].label;

  @override
  MindMapDraft withTextAt(int index, String text) =>
      withTopic(index, topics[index].copyWith(label: text));

  /// Without the topic and all under it. The root stays: a mind map is
  /// what hangs from it.
  @override
  MindMapDraft removeRow(int index) =>
      index == 0 ? this : _with([...topics]..removeRange(index, endOf(index)));

  /// Whether the topic at [index] may go under the one before it.
  bool canIndent(int index) =>
      index > 0 && topics[index - 1].depth >= topics[index].depth;

  /// The topic at [index], with all under it, under the one before it.
  MindMapDraft indent(int index) {
    if (!canIndent(index)) return this;
    final end = endOf(index);
    return _with([
      ...topics.take(index),
      ..._deeper(topics.sublist(index, end), 1),
      ...topics.skip(end),
    ]);
  }

  /// Whether the topic at [index] may leave the one it is under.
  bool canOutdent(int index) => index > 0 && topics[index].depth > 1;

  /// The topic at [index], with all under it, after the one it was under:
  /// the ones that followed it stay where they were.
  MindMapDraft outdent(int index) =>
      canOutdent(index) ? _place(index, _after(parentOf(index)), -1) : this;

  /// Whether the topic [id] may be moved under [parent].
  bool canMoveUnder(String id, String parent) {
    final (from, to) = (indexOf(id), indexOf(parent));
    return from > 0 &&
        to >= 0 &&
        (to < from || to >= endOf(from)) &&
        parentOf(from) != to;
  }

  /// The topic [id], with all under it, last under [parent].
  MindMapDraft moveUnder(String id, String parent) {
    if (!canMoveUnder(id, parent)) return this;
    final (from, to) = (indexOf(id), indexOf(parent));
    return _place(from, _after(to), topics[to].depth + 1 - topics[from].depth);
  }

  /// The id of what stands after the topic at [index] and all under it, or
  /// null at the end.
  String? _after(int index) => topics.elementAtOrNull(endOf(index))?.id;

  /// The topic at [from] with all under it, [by] deeper, before the topic
  /// [before], or at the end.
  MindMapDraft _place(int from, String? before, int by) {
    final end = endOf(from);
    final moved = _deeper(topics.sublist(from, end), by);
    // What it goes before may be itself: then it stays where it is.
    final to = before == topics[from].id
        ? topics.elementAtOrNull(end)?.id
        : before;
    final rest = [...topics]..removeRange(from, end);
    final at = rest.indexWhere((topic) => topic.id == to);
    return _with(rest..insertAll(at < 0 ? rest.length : at, moved));
  }

  /// All under the topic goes with it. It keeps its depth where the place
  /// it is dropped in allows it, and takes the nearest one that is, so no
  /// other topic is left hanging from another.
  @override
  MindMapDraft moveRow(int from, int to) {
    final end = endOf(from);
    if (from == 0 || to == from || (to > from && to < end)) return this;
    final rest = [...topics]..removeRange(from, end);
    final at = math.max(1, to > from ? to + 1 - (end - from) : to);
    final least = at < rest.length ? math.max(1, rest[at].depth) : 1;
    final depth = topics[from].depth.clamp(least, rest[at - 1].depth + 1);
    return _with(
      rest..insertAll(
        at,
        _deeper(topics.sublist(from, end), depth - topics[from].depth),
      ),
    );
  }

  /// Past the topic beside it, and all under that one.
  @override
  MindMapDraft stepRow(int index, {required bool after}) {
    final depth = topics[index].depth;
    if (after) {
      final next = endOf(index);
      if (next >= topics.length || topics[next].depth != depth) return this;
      return _place(index, _after(next), 0);
    }
    final before = topics.lastIndexWhere(
      (topic) => topic.depth <= depth,
      math.max(0, index - 1),
    );
    if (index == 0 || topics[before].depth != depth) return this;
    return _place(index, topics[before].id, 0);
  }

  static int _endIn(List<MindTopicDraft> topics, int index) {
    var end = index + 1;
    while (end < topics.length && topics[end].depth > topics[index].depth) {
      end++;
    }
    return end;
  }

  static List<MindTopicDraft> _deeper(List<MindTopicDraft> topics, int by) => [
    for (final topic in topics)
      if (by == 0) topic else topic.copyWith(depth: topic.depth + by),
  ];

  MindMapDraft _with(List<MindTopicDraft> topics) => MindMapDraft(
    topics: List.unmodifiable(topics),
    preamble: preamble,
    kept: kept,
  );

  @override
  bool operator ==(Object other) =>
      other is MindMapDraft &&
      listEquals(other.topics, topics) &&
      listEquals(other.preamble, preamble) &&
      listEquals(other.kept, kept);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(topics),
    Object.hashAll(preamble),
    Object.hashAll(kept),
  );
}
