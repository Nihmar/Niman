import 'package:niman/src/core/word_segmenter/cached_word_segmenter.dart';
import 'package:niman/src/core/word_segmenter/icu_library.dart';

/// Word boundaries from the system's ICU, answered at once (#1403).
final class IcuWordSegmenter extends CachedWordSegmenter {
  /// A segmenter over `icu`.
  new(this._icu);

  final IcuLibrary _icu;

  @override
  List<int>? compute(String run) {
    final all = _icu.wordBreaks(run);
    if (all == null) return null;
    return <int>[
      for (final at in all)
        if (at > 0 && at < run.length) at,
    ];
  }
}
