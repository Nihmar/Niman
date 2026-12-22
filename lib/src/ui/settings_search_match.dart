/// How the settings search matches what is typed, and in what order it lists
/// what it finds. The command palette ranks its settings rows with it too.
library;

import 'dart:math' as math;

import 'package:niman/src/search/index_fold.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/ui/settings_searchable.dart';

/// Where a word was found, best first.
enum _Found { titleStart, title, keywords, area }

/// From how many characters a word is also looked for inside the words of a
/// text: a shorter one is in too many of them (`log` in "chronology").
const int _insideFrom = 4;

/// The [items] that answer [query], best first.
///
/// Every word typed must be in the title, in the keywords or in the name of
/// the area, whatever its case and its accents; see [_place] for where in a
/// text. The areas whose name answers come first, then what has the words at
/// the start of a word of its title, then in its title, then in its keywords,
/// and last what only has them in the name of its area. An item is as good as
/// its worst word, and equals keep the order they came in, areas before rows.
List<T> matchSettings<T extends SettingsSearchable>(
  Iterable<T> items,
  String query,
) {
  final words = _wordsOf(query);
  if (words.isEmpty) return const [];
  final byRank = <int, List<T>>{};
  for (final item in items) {
    final title = _fold(item.title);
    final keywords = _fold(item.keywords);
    final area = _fold(item.areaTitle);
    var worst = 0;
    for (final word in words) {
      final found = _where(word, title: title, keywords: keywords, area: area);
      if (found == null) {
        worst = -1;
        break;
      }
      worst = math.max(worst, found.index);
    }
    if (worst < 0) continue;
    final rank = item.isArea && worst <= _Found.title.index
        ? -1
        : worst * 2 + (item.isArea ? 0 : 1);
    (byRank[rank] ??= []).add(item);
  }
  return [for (final rank in byRank.keys.toList()..sort()) ...byRank[rank]!];
}

/// The phrase of [item]'s keywords that made it answer [query], for the
/// result to say why it is there; null when its title says it already.
String? settingsMatchReason(SettingsSearchable item, String query) {
  final title = _fold(item.title);
  final missing = [
    for (final word in _wordsOf(query))
      if (_place(title, word) == null) word,
  ];
  if (missing.isEmpty) return null;
  String? best;
  var most = 0;
  for (final phrase in item.keywords.split(',')) {
    final folded = _fold(phrase);
    final count = missing.where((w) => _place(folded, w) != null).length;
    if (count > most) {
      most = count;
      best = phrase.trim();
    }
  }
  return best;
}

_Found? _where(
  String word, {
  required String title,
  required String keywords,
  required String area,
}) => switch (_place(title, word)) {
  true => _Found.titleStart,
  false => _Found.title,
  null when _place(keywords, word) != null => _Found.keywords,
  null when _place(area, word) != null => _Found.area,
  null => null,
};

/// Whether [text] has [word] at the start of a word (true) or, for a word of
/// [_insideFrom] characters or more, inside one (false); null for nowhere.
///
/// A writing without spaces has no start of a word to ask for: a [word] of it
/// counts wherever it is.
bool? _place(String text, String word) {
  var at = text.indexOf(word);
  if (at < 0) return null;
  if (hasCjk(word)) return true;
  while (at >= 0) {
    if (at == 0 || !_letter.hasMatch(text[at - 1])) return true;
    at = text.indexOf(word, at + 1);
  }
  return word.length >= _insideFrom ? false : null;
}

final RegExp _letter = RegExp(r'[\p{L}\p{N}\p{M}]', unicode: true);

final RegExp _separators = RegExp(r'[\s,]+');

List<String> _wordsOf(String query) =>
    _fold(query).split(_separators).where((word) => word.isNotEmpty).toList();

/// [text] as the search of the notes folds it, with the one apostrophe a
/// keyboard has.
String _fold(String text) => foldForIndex(text).replaceAll('\u2019', "'");
