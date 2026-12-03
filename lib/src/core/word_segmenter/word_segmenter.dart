/// Where the words of a run of unspaced script end (#1403).
///
/// Chinese, Japanese, Thai and their neighbours are written without spaces,
/// and the platform knows where the words are (ICU's dictionary-based word
/// break iterator); the editor asks it through this interface, so its word
/// motions and selections agree whatever the platform offers.
library;

/// A source of word boundaries for a run of unspaced script.
abstract interface class WordSegmenter {
  /// The offsets inside [run] at which a word ends and the next one begins,
  /// ascending, each strictly between 0 and `run.length`.
  ///
  /// The answer is needed by a key handler, so it is immediate: null means
  /// "not known" — the segmenter is not available, or it is working on [run]
  /// and will have the answer for the next ask — and the editor falls back
  /// to its deterministic rule meanwhile.
  List<int>? segment(String run);
}
