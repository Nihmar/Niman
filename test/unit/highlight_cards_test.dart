// Flashcards made of a book's highlights (#1485): the card a highlight makes,
// told apart by its link, as the deck format reads it.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/annotations/annotation_mark.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/flashcards/deck.dart';
import 'package:niman/src/flashcards/flash_card.dart';
import 'package:niman/src/flashcards/highlight_cards.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';

AnnotationMark mark({
  String quote = 'The spice must flow.',
  String comment = '',
  int page = 34,
  HighlightColour? highlight = HighlightColour.yellow,
}) => AnnotationMark(
  note: 'Annotations/Dune - Annotation.md',
  offset: 0,
  place: PdfLocation(page: page, chars: (start: 5, end: 25)),
  highlight: highlight,
  quote: quote,
  comment: comment,
  label: 'Dune, p. $page',
);

const String link = '[[Books/Dune.pdf#page=34&chars=5-25|Dune, p. 34]]';

List<String> cards(
  List<AnnotationMark> marks, {
  String deckText = '',
  LinkType linkType = LinkType.wikilink,
}) => newHighlightCards(
  marks,
  deckText: deckText,
  path: 'Books/Dune.pdf',
  fallbackLabel: 'Dune',
  linkType: linkType,
).cards;

void main() {
  test('a highlight hides its passage, the place is the clue', () {
    expect(cards([mark()]), ['==The spice must flow.== — $link']);
  });

  test('what the reader said is the clue', () {
    expect(cards([mark(comment: 'Why the\nspice  matters', highlight: null)]), [
      'Why the spice matters: ==The spice must flow.== — $link',
    ]);
  });

  test('a link written as Markdown goes back to the place too', () {
    expect(
      cards([mark()], linkType: LinkType.markdown).single,
      '''
==The spice must flow.== — [Dune, p. 34](Books/Dune.pdf#page=34&chars=5-25)'''
          .trim(),
    );
  });

  test('what would break the cloze or make a line of it is left out', () {
    final line = cards([
      mark(quote: 'a == b\n\nand c', comment: 'why :: because'),
    ]).single;
    expect(line, startsWith('why : because: ==a = b and c== — '));
    // One cloze, no question and answer split.
    expect(' :: '.allMatches(line), isEmpty);
  });

  test('a mark with no passage makes no card', () {
    expect(cards([mark(quote: ' \n ')]), isEmpty);
    expect(cardMarks([mark(quote: ''), mark()]).length, 1);
  });

  test('a bookmark makes no card, whatever it quotes (#1573)', () {
    const bookmark = AnnotationMark(
      note: 'Annotations/Dune - Annotation.md',
      offset: 0,
      end: 20,
      place: PdfLocation(page: 34, chars: (start: 0, end: 9)),
      quote: 'The spice',
      label: 'Spice',
      bookmark: true,
    );
    expect(cardMarks([bookmark]), isEmpty);
    expect(cards([bookmark]), isEmpty);
  });

  test('a card the deck holds is not made again; two of one place, once', () {
    final first = cards([mark(), mark(page: 40)]);
    expect(first.length, 2);
    final again = newHighlightCards(
      [mark(), mark(page: 40), mark(page: 41), mark(page: 41)],
      deckText: first.join('\n\n'),
      path: 'Books/Dune.pdf',
      fallbackLabel: 'Dune',
      linkType: LinkType.wikilink,
    );
    expect(again.already, 3);
    expect(again.cards.length, 1);
    expect(again.cards.single, contains('p. 41'));
  });

  test('the deck head is a deck of its category', () {
    expect(
      highlightDeckHead('Books/Sci-fi'),
      '---\ntype: flashcard\ndeck: Books/Sci-fi\n---\n\n',
    );
    expect(highlightDeckHead('A: b'), contains('deck: "A: b"'));
    expect(highlightDeckHead(' '), '---\ntype: flashcard\ndeck:\n---\n\n');
  });

  test('the deck format reads each as a cloze card of its own', () {
    final text =
        highlightDeckHead('Books') +
        cards([
          mark(),
          mark(page: 40, quote: 'Fear is the mind-killer.'),
          mark(page: 41, comment: 'Litany', highlight: null),
        ]).join('\n\n');
    final deck = Deck.read('$text\n');
    expect(deck.meta.category, ['Books']);
    expect(deck.cards.length, 3);
    expect(deck.cards.every((c) => c.kind == CardKind.cloze), isTrue);
    expect(deck.cards[0].answer, 'The spice must flow.');
    expect(deck.cards[1].answer, 'Fear is the mind-killer.');
    expect(deck.cards[2].question, contains('Litany'));
    // The place, not the passage, tells the cards apart.
    expect(deck.cards.map((c) => c.key).toSet().length, 3);
  });
}
