/// The index of the first element of the ascending [sorted] that is at least
/// [value], or its length when there is none: a binary search, what the find
/// bar's matches and the overview ruler's marks are looked up by.
int lowerBound(List<int> sorted, int value) {
  var low = 0;
  var high = sorted.length;
  while (low < high) {
    final mid = (low + high) >> 1;
    if (sorted[mid] < value) {
      low = mid + 1;
    } else {
      high = mid;
    }
  }
  return low;
}
