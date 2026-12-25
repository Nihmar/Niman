/// What a search shows of a file it found: a note's passages and excerpt from
/// its text, a whiteboard's from its cards (#1614), never from the JSON.
library;

import 'package:niman/src/search/passage_matcher.dart';
import 'package:niman/src/search/passage_needle.dart';
import 'package:niman/src/search/passage_picker.dart';
import 'package:niman/src/search/passage_reader.dart';
import 'package:niman/src/search/passage_set.dart';
import 'package:niman/src/search/search_excerpt.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:niman/src/whiteboard/whiteboard_texts.dart';

/// The passages of the note or whiteboard at [path] for [needles]
/// ([passagesInFile]).
Future<PassageSet?> passagesInNoteOrWhiteboard(
  String path,
  List<PassageNeedle> needles, {
  Set<StemLanguage> library = const {},
}) => isWhiteboardPath(path)
    ? _passagesInWhiteboard(path, needles, library)
    : passagesInFile(path, needles, library: library);

/// The excerpt around the first match [find] makes in the note or whiteboard
/// at [path] ([excerptInFile]).
Future<String?> excerptInNoteOrWhiteboard(
  String path,
  ExcerptFinder find,
) async {
  if (!isWhiteboardPath(path)) return await excerptInFile(path, find);
  for (final (card: _, :text) in await readWhiteboardTexts(path)) {
    if (excerptInText(text, find) case final excerpt?) return excerpt;
  }
  return null;
}

/// The best passage is that of the card with the most of the needles in it,
/// the first read of those with as many, and [PassageSet.place] is that card.
Future<PassageSet?> _passagesInWhiteboard(
  String path,
  List<PassageNeedle> needles,
  Set<StemLanguage> library,
) async {
  final stemmers = await stemmersOf(path, '', needles, library);
  final matcher = PassageMatcher(needles, stemmers: stemmers);
  if (matcher.isEmpty) return null;
  final found = <({String card, int needles, PassageSet passages})>[];
  for (final (:card, :text) in await readWhiteboardTexts(path)) {
    final passages = passagesInText(text, needles, stemmers: stemmers);
    if (passages == null) continue;
    final hits = matcher.hitsIn(foldForSearch(text), text: text).hits;
    found.add((
      card: card,
      needles: {for (final hit in hits) hit.needle}.length,
      passages: passages,
    ));
  }
  if (found.isEmpty) return null;
  final best = found.reduce((a, b) => b.needles > a.needles ? b : a);
  return PassageSet(
    passages: [
      best.passages.best,
      for (final one in found)
        ...one.passages.passages.skip(identical(one, best) ? 1 : 0),
    ].take(passageLimit).toList(),
    count: found.fold(0, (sum, one) => sum! + (one.passages.count ?? 0)),
    atLeast: found.any((one) => one.passages.atLeast),
    forms: {for (final one in found) ...one.passages.forms}
        .take(formsKept)
        .toList(),
    place: best.card,
  );
}
