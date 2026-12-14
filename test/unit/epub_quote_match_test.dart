// Whether the characters of a mark are the passage it quotes (#1536): they
// are believed unless the quote contradicts them.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/edit/epub_quote_match.dart';

void main() {
  const passage = 'cinque sei sette';

  group('the characters stand', () {
    final quotes = {
      'the same words': 'cinque sei sette',
      'another case, marks and spaces': '*Cinque*,  SEI\nsette.',
      'a callout above it': '[!quote] Title cinque sei sette',
      'a comment after it': 'cinque sei sette what I think of it',
      'a remark of theirs': 'cinque sei sette (my italics)',
      'words left out': 'cinque [...] sette',
      'a word of theirs': 'cinque sei settembre sette',
      'a word changed': 'cinque sei otto sette',
      'no quote at all': '',
    };
    for (final MapEntry(:key, :value) in quotes.entries) {
      test(key, () => expect(quoteBelieves(passage, value), isTrue));
    }

    test('one word is believed in a quote of its own size', () {
      expect(quoteBelieves('sei', 'sei'), isTrue);
      expect(quoteBelieves('sei', '[!quote] Title sei'), isTrue);
      expect(quoteBelieves('sei', 'sei and what I said of it'), isTrue);
    });
  });

  group('the characters are something else', () {
    test('other words', () {
      expect(quoteBelieves('the carpenter', 'cinque sei sette'), isFalse);
      expect(
        quoteBelieves(passage, 'a passage of other words entirely'),
        isFalse,
      );
    });

    test('a word of a long quote is not a one-word passage', () {
      const long = 'the walrus and the carpenter walked on the beach together';
      expect(quoteBelieves('the', long), isFalse);
      expect(quoteBelieves('the', 'the walrus'), isTrue);
    });

    test('a stretch of a long quote is not its passage but is believed '
        'while it is in it, in order', () {
      expect(
        quoteBelieves(
          'the carpenter walked',
          'the walrus and the carpenter walked on',
        ),
        isTrue,
      );
      expect(
        quoteBelieves(
          'walked the carpenter',
          'the walrus and the carpenter walked on',
        ),
        isFalse,
      );
    });

    test('two words are not three, and three are three fifths', () {
      // Two in common is not enough to go by...
      expect(quoteBelieves('one two nine ten', 'one two five six'), isFalse);
      // ...three of four is.
      expect(quoteBelieves('one two three nine', 'one two three five'), isTrue);
    });

    test('nothing at all in a passage with no words', () {
      expect(quoteBelieves('...', 'cinque'), isFalse);
    });
  });

  test("a passage is alike a quote by a word that is not every text's", () {
    expect(
      quoteAlike('the walrus spoke', 'the carpenter and the walrus'),
      isTrue,
    );
    expect(quoteAlike('the end', 'the beginning'), isFalse);
    expect(quoteAlike('it is', 'it is'), isTrue);
    expect(quoteAlike('nothing here', 'a passage of other words'), isFalse);
  });

  test('the better match scores higher', () {
    const quote = 'cinque sei sette';
    expect(quoteScore('cinque sei sette', quote), 1);
    expect(quoteScore('cinque sei otto', quote), lessThan(1));
    expect(quoteScore('altro', quote), 0);
  });
}
