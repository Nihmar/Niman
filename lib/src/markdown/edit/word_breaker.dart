// Where the words of a run of unspaced script end (#1403).
//
// The one answer every word question of the editor reads — Ctrl+←/→, a
// double click, a long press, a drag by word, Delete word, Expand selection,
// the find bar's whole word — so that they cannot disagree.
import 'package:flutter/widgets.dart';
import 'package:niman/src/core/word_segmenter/word_segmenter.dart';
import 'package:niman/src/markdown/edit/word_script.dart';

/// Splits a run of unspaced script into words.
///
/// With a [WordSegmenter] that knows the run, the platform's dictionary
/// decides inside a family of scripts (`今日は天気`); without one — the
/// platform has none, or has not answered yet — a deterministic rule does:
/// every Han ideograph is a word, a run of one kana script is a word, and a
/// run of Thai, Lao, Khmer or Myanmar is a word (as it was before). Either
/// way a change of script family is a boundary, and a boundary is always
/// between two grapheme clusters.
final class WordBreaker {
  /// A breaker that asks [segmenter], when there is one, before it falls back.
  const new(this.segmenter);

  /// The breaker the editor reads. The app installs the platform's at start
  /// ([install]); without one it is the fallback rule alone.
  static WordBreaker current = const WordBreaker(null);

  /// Makes [segmenter] the one the editor asks. Null goes back to the
  /// fallback rule.
  static void install(WordSegmenter? segmenter) {
    current = WordBreaker(segmenter);
  }

  /// Who is asked first; null for the fallback rule alone.
  final WordSegmenter? segmenter;

  /// The offsets inside [run] where a word ends, ascending, strictly between
  /// 0 and its length, each on a cluster boundary.
  List<int> breaks(String run) {
    final known = segmenter?.segment(run);
    final cuts = known?.toSet();
    final result = <int>[];
    var position = 0;
    WordScript? previous;
    for (final cluster in run.characters) {
      final point = cluster.runes.first;
      var script = wordScriptOf(cluster);
      if (previous == WordScript.hiragana && isProlongedSound(point)) {
        script = WordScript.hiragana;
      }
      if (previous != null) {
        final bool cut;
        if (previous == WordScript.spaced && script == WordScript.spaced) {
          cut = false;
        } else if (previous.family != script.family) {
          cut = true;
        } else if (cuts != null) {
          // ICU cuts before a prolonged sound mark (`ら|ー|めん`): it is the
          // kana before it that it lengthens.
          cut = cuts.contains(position) && !isProlongedSound(point);
        } else {
          cut =
              previous != script ||
              (script == WordScript.han && !repeatsIdeograph(point));
        }
        if (cut) result.add(position);
      }
      position += cluster.length;
      previous = script;
    }
    return result;
  }
}
