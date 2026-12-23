/// Which hits of a replace in the whole book are chosen (#1537): all of them
/// at first, less the ones the writer leaves out and the ones that stand in
/// text that cannot be edited.
library;

import 'dart:typed_data';

import 'package:niman/src/epub/replace/replace_chapter.dart';
import 'package:niman/src/epub/replace/replace_hits.dart';
import 'package:niman/src/epub/replace/replace_plan.dart';

/// The ticks of the hits of one search, a byte each.
final class ReplaceTicks {
  /// Every one of [count] hits is chosen.
  new(int count) : _state = Uint8List(count), _chosen = count, _free = count;

  static const int _off = 1;
  static const int _locked = 2;

  final Uint8List _state;
  int _chosen;
  int _free;

  /// How many hits are chosen.
  int get chosen => _chosen;

  /// How many could be: the ones that are not locked.
  int get free => _free;

  /// Whether hit [index] is chosen.
  bool operator [](int index) => _state[index] == 0;

  /// Whether the writer left hit [index] out.
  bool isOff(int index) => _state[index] & _off != 0;

  /// Chooses hit [index], or leaves it out.
  void choose(int index, {required bool on}) =>
      _set(index, on ? _state[index] & ~_off : _state[index] | _off);

  /// Chooses every hit that can be, or none.
  void chooseAll({required bool on}) {
    for (var i = 0; i < _state.length; i++) {
      choose(i, on: on);
    }
  }

  /// Hit [index] stands in text that cannot be edited.
  void lock(int index) => _set(index, _state[index] | _locked);

  void _set(int index, int state) {
    final was = _state[index];
    if (was == 0) _chosen--;
    if (was & _locked == 0) _free--;
    _state[index] = state;
    if (state == 0) _chosen++;
    if (state & _locked == 0) _free++;
  }
}

/// Leaves out of [next] the hits left out of [last]: the same query was
/// searched again because the text changed, and the paragraphs that did not
/// have the same hits as before.
void carryTicks({
  required List<ReplaceChapter> from,
  required ReplaceHits last,
  required ReplaceTicks lastTicks,
  required List<ReplaceChapter> to,
  required ReplaceHits next,
  required ReplaceTicks nextTicks,
}) {
  final places = {for (var c = 0; c < to.length; c++) to[c].file: c};
  for (var c = 0; c < from.length; c++) {
    final now = places[from[c].file];
    if (now == null) continue;
    final off = [
      for (var i = last.firsts[c]; i < last.firsts[c + 1]; i++)
        if (lastTicks.isOff(i)) i,
    ];
    if (off.isEmpty) continue;
    final leaves = identical(from[c], to[now])
        ? null
        : placeLeaves(from[c].text.paragraphs, to[now].text.paragraphs);
    final at = {
      for (var i = next.firsts[now]; i < next.firsts[now + 1]; i++)
        (next.leaves[i], next.starts[i]): i,
    };
    for (final i in off) {
      final leaf = leaves == null ? last.leaves[i] : leaves[last.leaves[i]];
      final hit = at[(leaf, last.starts[i])];
      if (hit != null) nextTicks.choose(hit, on: false);
    }
  }
}
