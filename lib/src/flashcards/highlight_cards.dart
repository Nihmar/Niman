/// Flashcards made from a book's highlights (#1485): the passage a highlight
/// quotes is what the card hides, and the clue is what the reader said about
/// it, or else where it is.
///
/// A card is the deck format's cloze, a paragraph with one `==…==`:
///
/// ```markdown
/// What the reader said: ==the passage== — [[Books/Dune.epub#…|Dune, p. 34]]
/// ```
///
/// With nothing said, the clue is the link's own text, the book and the place
/// (`==the passage== — [[…|Dune, p. 34]]`). The link goes back to the place
/// in the book, and is also what a card is told apart by: a highlight whose
/// link a deck already holds is a card already made, so making the cards
/// of a book twice adds none twice.
///
/// Pure, no I/O.
library;

import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/links/place_link.dart';

/// The category a deck made for a book sits under until it is told another.
const String defaultHighlightDeckCategory = 'Books';

/// The marks of [marks] a card can be made of: those that quote a passage. A
/// bookmark quotes one only to find its place.
List<AnnotationMark> cardMarks(Iterable<AnnotationMark> marks) => [
  for (final mark in marks)
    if (!mark.isBookmark && _oneLine(mark.quote).isNotEmpty) mark,
];

/// The link of [mark] back to its place in the file at library-relative
/// [path], written as [linkType] says: without the highlight's colour, which
/// is the highlight's and not the card's.
String highlightCardLink(
  AnnotationMark mark, {
  required String path,
  required String fallbackLabel,
  required LinkType linkType,
}) => placeLink(
  path: path,
  place: mark.place,
  label: mark.label ?? fallbackLabel,
  linkType: linkType,
);

/// The card of [mark] as a paragraph of a deck.
String highlightCardLine(AnnotationMark mark, {required String link}) {
  final clue = _oneLine(mark.comment).replaceAll(' :: ', ' : ');
  final passage = _oneLine(mark.quote).replaceAll('==', '=');
  return '${clue.isEmpty ? '' : '$clue: '}==$passage== — $link';
}

/// The cards [marks] make that [deckText] does not hold yet, each as a
/// paragraph, and how many it held already.
({List<String> cards, int already}) newHighlightCards(
  Iterable<AnnotationMark> marks, {
  required String deckText,
  required String path,
  required String fallbackLabel,
  required LinkType linkType,
}) {
  final cards = <String>[];
  var already = 0;
  for (final mark in cardMarks(marks)) {
    final link = highlightCardLink(
      mark,
      path: path,
      fallbackLabel: fallbackLabel,
      linkType: linkType,
    );
    if (deckText.contains(link) || cards.any((card) => card.contains(link))) {
      already++;
    } else {
      cards.add(highlightCardLine(mark, link: link));
    }
  }
  return (cards: cards, already: already);
}

/// A new deck note's text: the type, the category it sits under, nothing
/// else. [category] is `deck:`'s value, its levels separated by `/`.
String highlightDeckHead(String category) {
  final value = category.trim().replaceAll(RegExp(r'\s*\n\s*'), ' ');
  return '---\ntype: flashcard\n'
      '${value.isEmpty ? 'deck:' : 'deck: ${_yamlScalar(value)}'}\n---\n\n';
}

String _yamlScalar(String value) =>
    RegExp(r'^[\w][\w /.-]*$', unicode: true).hasMatch(value)
    ? value
    : '"${value.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';

/// [text] on one line, its whitespace collapsed.
String _oneLine(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();
