/// The longest common subsequence of two lists, found as Myers' diff finds
/// it, in time that grows with how much differs and not with how long they
/// are (#1534).
library;

import 'dart:typed_data';

/// The positions `(i, j)` with `a[i] == b[j]` of a longest common
/// subsequence of [a] and [b], in order.
///
/// What both start with and end with is matched first, so a chapter of ten
/// thousand blocks with a few edited costs what the edits cost. Past
/// [maxEdit] differences in the middle the middle is left unmatched, which
/// is a correct, if not a longest, answer.
List<(int, int)> diffMatches(List<int> a, List<int> b, {int maxEdit = 1500}) {
  final n = a.length;
  final m = b.length;
  var head = 0;
  while (head < n && head < m && a[head] == b[head]) {
    head++;
  }
  var tail = 0;
  while (tail < n - head &&
      tail < m - head &&
      a[n - 1 - tail] == b[m - 1 - tail]) {
    tail++;
  }
  return [
    for (var i = 0; i < head; i++) (i, i),
    ..._myers(a, head, n - tail, b, head, m - tail, maxEdit),
    for (var i = 0; i < tail; i++) (n - tail + i, m - tail + i),
  ];
}

List<(int, int)> _myers(
  List<int> a,
  int a0,
  int a1,
  List<int> b,
  int b0,
  int b1,
  int maxEdit,
) {
  final n = a1 - a0;
  final m = b1 - b0;
  if (n == 0 || m == 0) return const [];
  final limit = n + m < maxEdit ? n + m : maxEdit;
  final v = Int32List(2 * limit + 3);
  final offset = limit + 1;
  final trace = <Int32List>[];
  var found = -1;
  for (var d = 0; d <= limit && found < 0; d++) {
    for (var k = -d; k <= d; k += 2) {
      var x = (k == -d || (k != d && v[offset + k - 1] < v[offset + k + 1]))
          ? v[offset + k + 1]
          : v[offset + k - 1] + 1;
      var y = x - k;
      while (x < n && y < m && a[a0 + x] == b[b0 + y]) {
        x++;
        y++;
      }
      v[offset + k] = x;
      if (x >= n && y >= m) {
        found = d;
        break;
      }
    }
    trace.add(Int32List.sublistView(v, offset - d, offset + d + 1).sublist(0));
  }
  if (found < 0) return const [];
  final out = <(int, int)>[];
  var x = n;
  var y = m;
  for (var d = found; d > 0; d--) {
    final before = trace[d - 1];
    final k = x - y;
    int at(int diagonal) => before[diagonal + d - 1];
    final previous = (k == -d || (k != d && at(k - 1) < at(k + 1)))
        ? k + 1
        : k - 1;
    final px = at(previous);
    final py = px - previous;
    while (x > px && y > py) {
      x--;
      y--;
      out.add((a0 + x, b0 + y));
    }
    x = px;
    y = py;
  }
  while (x > 0 && y > 0) {
    x--;
    y--;
    out.add((a0 + x, b0 + y));
  }
  return out.reversed.toList();
}
