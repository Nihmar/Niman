/// A sorted set of ranges `(key, end)` that moves by a number of lines in one
/// step (#1396): the structure the source view's folds are kept in.
///
/// A fold is a line and the line its range ends at, and an edit that adds or
/// takes lines moves every fold below it. Kept in a sorted list that was a
/// pass over every fold on every keystroke — 77 ms with the 19 000 folds *Fold
/// all* makes of a long note. This is a treap with a lazy shift: moving all
/// the ranges from a line on is a split, a mark on one root and a merge,
/// O(log n); and a node carries the sum of the weights below it, so the
/// number of lines hidden before a line is a walk down the tree, O(log n).
///
/// Nothing here knows what a fold is. The view keeps two kinds in it: the
/// folds themselves, weightless, and the merged ranges they hide — disjoint,
/// weighted by their length — which the line ↔ row mapping is read off.
library;

import 'dart:math' as math;

import 'package:meta/meta.dart';

/// One range of a [FoldTree], as a reader sees it.
typedef FoldEntry = ({int key, int end, int weight});

final class _Node {
  new(this.key, this.end, this.weight, this.priority) : sum = weight;

  int key;
  int end;
  final int weight;
  final int priority;
  _Node? left;
  _Node? right;

  /// The weights of this node and everything under it.
  int sum;

  /// What the children still have to be moved by: the node's own key and end
  /// are right, theirs are short of this.
  int shift = 0;
}

/// The ranges, ordered by their key, which is unique.
final class FoldTree {
  /// An empty tree.
  new();

  /// A tree of [entries], which must be sorted by key and distinct: built
  /// balanced in one pass.
  factory fromSorted(List<FoldEntry> entries) {
    final tree = FoldTree();
    tree._root = tree._build(entries, 0, entries.length, 0);
    tree._length = entries.length;
    return tree;
  }

  static final math.Random _random = math.Random(0x1396);

  /// The highest priority: a node's, at the root of a tree built whole.
  static const int _top = (1 << 32) - 1;

  /// How many nodes the operations on any tree have looked at: what the tests
  /// that hold an edit to O(log n) entries count.
  @visibleForTesting
  static int visits = 0;

  _Node? _root;
  int _length = 0;

  /// How many ranges the tree holds.
  int get length => _length;

  /// Whether it holds none.
  bool get isEmpty => _length == 0;

  /// The sum of the weights.
  int get sum => _root?.sum ?? 0;

  _Node? _build(List<FoldEntry> entries, int from, int to, int depth) {
    if (from >= to) return null;
    final middle = (from + to) >> 1;
    final entry = entries[middle];
    // Higher priorities nearer the root, so the heap order holds whatever
    // the random priorities of later inserts are.
    final node =
        _Node(
            entry.key,
            entry.end,
            entry.weight,
            _top - depth * (1 << 26) - _random.nextInt(1 << 25),
          )
          ..left = _build(entries, from, middle, depth + 1)
          ..right = _build(entries, middle + 1, to, depth + 1);
    _update(node);
    return node;
  }

  static void _update(_Node node) {
    node.sum = node.weight + (node.left?.sum ?? 0) + (node.right?.sum ?? 0);
  }

  static void _push(_Node node) {
    visits++;
    final by = node.shift;
    if (by == 0) return;
    for (final child in [node.left, node.right]) {
      if (child == null) continue;
      child
        ..key += by
        ..end += by
        ..shift += by;
    }
    node.shift = 0;
  }

  /// The ranges before [key] and the ones from it on.
  (_Node?, _Node?) _split(_Node? node, int key) {
    if (node == null) return (null, null);
    _push(node);
    if (node.key < key) {
      final (low, high) = _split(node.right, key);
      node.right = low;
      _update(node);
      return (node, high);
    }
    final (low, high) = _split(node.left, key);
    node.left = high;
    _update(node);
    return (low, node);
  }

  _Node? _merge(_Node? low, _Node? high) {
    if (low == null) return high;
    if (high == null) return low;
    if (low.priority > high.priority) {
      _push(low);
      low.right = _merge(low.right, high);
      _update(low);
      return low;
    }
    _push(high);
    high.left = _merge(low, high.left);
    _update(high);
    return high;
  }

  /// Puts the range `[key, end)` in, with [weight]; one already at [key] goes.
  void insert(int key, int end, int weight) {
    remove(key);
    final node = _Node(key, end, weight, _random.nextInt(_top));
    final (low, high) = _split(_root, key);
    _root = _merge(_merge(low, node), high);
    _length++;
  }

  /// Takes the range at [key] out; its entry, or null when there is none.
  FoldEntry? remove(int key) {
    final (low, rest) = _split(_root, key);
    final (middle, high) = _split(rest, key + 1);
    _root = _merge(low, high);
    if (middle == null) return null;
    _length--;
    return (key: middle.key, end: middle.end, weight: middle.weight);
  }

  /// The range at [key], or null.
  FoldEntry? find(int key) {
    var node = _root;
    while (node != null) {
      _push(node);
      if (key == node.key) {
        return (key: node.key, end: node.end, weight: node.weight);
      }
      node = key < node.key ? node.left : node.right;
    }
    return null;
  }

  /// Moves every range from [key] on — its key and its end — by [delta]. The
  /// ones before it stay, so [delta] must not carry them past those.
  void shiftFrom(int key, int delta) {
    if (delta == 0 || _root == null) return;
    final (low, high) = _split(_root, key);
    if (high != null) {
      high
        ..key += delta
        ..end += delta
        ..shift += delta;
    }
    _root = _merge(low, high);
  }

  /// The last range whose key is before [x], and the weights of the ranges
  /// before it; null when there is none.
  ({FoldEntry entry, int before})? lastBefore(int x) {
    var node = _root;
    _Node? found;
    var foundBefore = 0;
    var before = 0;
    while (node != null) {
      _push(node);
      if (node.key < x) {
        found = node;
        final left = node.left?.sum ?? 0;
        foundBefore = before + left;
        before += left + node.weight;
        node = node.right;
      } else {
        node = node.left;
      }
    }
    if (found == null) return null;
    return (
      entry: (key: found.key, end: found.end, weight: found.weight),
      before: foundBefore,
    );
  }

  /// The first range whose key is [x] or after; null when there is none.
  FoldEntry? firstFrom(int x) {
    var node = _root;
    _Node? found;
    while (node != null) {
      _push(node);
      if (node.key >= x) {
        found = node;
        node = node.left;
      } else {
        node = node.right;
      }
    }
    if (found == null) return null;
    return (key: found.key, end: found.end, weight: found.weight);
  }

  /// The weights of the ranges whose key is before [x].
  int weightBefore(int x) {
    var node = _root;
    var before = 0;
    while (node != null) {
      _push(node);
      if (node.key < x) {
        before += (node.left?.sum ?? 0) + node.weight;
        node = node.right;
      } else {
        node = node.left;
      }
    }
    return before;
  }

  /// The weights of the ranges whose `key - weightBefore(key)` is below
  /// [row]: for ranges that hide lines, the lines hidden above the line drawn
  /// in row [row]. The ranges must not overlap, or the order that is walked is
  /// not the one the rows are in.
  int weightAboveRow(int row) {
    var node = _root;
    var before = 0;
    var total = 0;
    while (node != null) {
      _push(node);
      final atNode = before + (node.left?.sum ?? 0);
      if (node.key - atNode < row) {
        total = atNode + node.weight;
        before = total;
        node = node.right;
      } else {
        node = node.left;
      }
    }
    return total;
  }

  /// The ranges whose key is in `[from, to)`, in order.
  List<FoldEntry> range(int from, int to) {
    final out = <FoldEntry>[];
    _walk(_root, from, to, out);
    return out;
  }

  /// Every range, in order.
  List<FoldEntry> toList() => range(-(1 << 60), 1 << 60);

  void _walk(_Node? node, int from, int to, List<FoldEntry> out) {
    if (node == null) return;
    _push(node);
    if (node.key > from) _walk(node.left, from, to, out);
    if (node.key >= from && node.key < to) {
      out.add((key: node.key, end: node.end, weight: node.weight));
    }
    if (node.key < to) _walk(node.right, from, to, out);
  }

  /// A tree of the same ranges, apart from this one.
  FoldTree copy() => FoldTree.fromSorted(toList());

  /// Takes every range out.
  void clear() {
    _root = null;
    _length = 0;
  }
}
