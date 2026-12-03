import 'package:niman/src/core/word_segmenter/cached_word_segmenter.dart';

/// Reads the word tokens of a text: `(start, end)` in UTF-16 units, in order.
typedef TokenRanges = List<(int, int)>? Function(String text);

/// Word boundaries from CoreFoundation's string tokenizer, answered at once
/// (#1403): the macOS and iOS segmenter.
final class CoreFoundationWordSegmenter extends CachedWordSegmenter {
  /// A segmenter over `tokenize`, which reads the tokens of a run.
  new(this._tokenize);

  final TokenRanges _tokenize;

  /// The boundaries inside a run [length] units long that the token [ranges]
  /// make: every token edge strictly inside it, once, ascending. A token that
  /// is not in the run (a negative or past-the-end edge, as a failed lookup
  /// answers) is ignored.
  static List<int> boundariesOf(List<(int, int)> ranges, int length) {
    final edges = <int>{};
    for (final (start, end) in ranges) {
      if (start > 0 && start < length) edges.add(start);
      if (end > 0 && end < length) edges.add(end);
    }
    return edges.toList()..sort();
  }

  @override
  List<int>? compute(String run) {
    final ranges = _tokenize(run);
    return ranges == null ? null : boundariesOf(ranges, run.length);
  }
}
