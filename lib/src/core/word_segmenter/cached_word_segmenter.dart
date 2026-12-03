import 'package:meta/meta.dart';
import 'package:niman/src/core/lru_cache.dart';
import 'package:niman/src/core/word_segmenter/word_segmenter.dart';

/// A [WordSegmenter] that keeps what it has answered, run by run.
///
/// A key held down asks about the same run again and again, and a segmenter
/// that answers later than it is asked — a platform channel — has nowhere
/// else to put the answer until the next ask.
abstract base class CachedWordSegmenter implements WordSegmenter {
  /// A segmenter that remembers the answers for [capacity] runs.
  new([int capacity = 256]) : _cache = LruCache<String, List<int>>(capacity);

  final LruCache<String, List<int>> _cache;

  /// The offsets for [run] when they can be had at once; null when they
  /// cannot, in which case [remember] is called later if there is an answer.
  @protected
  List<int>? compute(String run);

  /// Keeps [breaks] as the answer for [run].
  @protected
  void remember(String run, List<int> breaks) => _cache[run] = breaks;

  @override
  List<int>? segment(String run) {
    final known = _cache[run];
    if (known != null) return known;
    final computed = compute(run);
    if (computed != null) remember(run, computed);
    return computed;
  }
}
