/// The order a comic's pages are read in (#1420).
library;

/// Compares [a] and [b] the way a person sorts file names: without regard to
/// case, and a run of digits by its number, so `p2` comes before `p10`.
///
/// Two names that differ only in case or in the zeros ahead of a number keep
/// a fixed order (the shorter run, then the plain string order), so sorting
/// a list gives one result whatever order it came in.
int compareNatural(String a, String b) {
  final left = a.toLowerCase();
  final right = b.toLowerCase();
  var i = 0;
  var j = 0;
  var zeros = 0;
  while (i < left.length && j < right.length) {
    final x = left.codeUnitAt(i);
    final y = right.codeUnitAt(j);
    if (_isDigit(x) && _isDigit(y)) {
      final endLeft = _runEnd(left, i);
      final endRight = _runEnd(right, j);
      final runLeft = _withoutZeros(left, i, endLeft);
      final runRight = _withoutZeros(right, j, endRight);
      if (runLeft.length != runRight.length) {
        return runLeft.length - runRight.length;
      }
      final order = runLeft.compareTo(runRight);
      if (order != 0) return order;
      // The same number; the one written with fewer zeros comes first.
      if (zeros == 0) zeros = (endLeft - i) - (endRight - j);
      i = endLeft;
      j = endRight;
      continue;
    }
    if (x != y) return x - y;
    i++;
    j++;
  }
  final rest = (left.length - i) - (right.length - j);
  if (rest != 0) return rest;
  if (zeros != 0) return zeros;
  return a.compareTo(b);
}

bool _isDigit(int unit) => unit >= 0x30 && unit <= 0x39;

int _runEnd(String text, int from) {
  var end = from;
  while (end < text.length && _isDigit(text.codeUnitAt(end))) {
    end++;
  }
  return end;
}

String _withoutZeros(String text, int from, int end) {
  var start = from;
  while (start < end - 1 && text.codeUnitAt(start) == 0x30) {
    start++;
  }
  return text.substring(start, end);
}
