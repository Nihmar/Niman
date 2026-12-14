// Which languages the notes are stemmed in (#1508).
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/tokens/stem_language.dart';
import 'package:niman/src/search/tokens/stem_languages.dart';

void main() {
  group('the library languages', () {
    test('the spell-check dictionaries that have a stemmer', () {
      expect(
        libraryStemLanguages([
          'en_US',
          'ru_RU',
          'it_IT',
        ], systemLocale: 'de_DE'),
        {StemLanguage.italian, StemLanguage.english},
      );
    });

    test('none chosen, the language of the system', () {
      expect(libraryStemLanguages([], systemLocale: 'fr_FR.UTF-8'), {
        StemLanguage.french,
      });
      expect(libraryStemLanguages([], systemLocale: 'ja_JP'), isEmpty);
    });

    test('tags as the platforms spell them', () {
      expect(
        libraryStemLanguages(['pt-BR', 'es-ES', 'en-GB'], systemLocale: 'it'),
        {StemLanguage.portuguese, StemLanguage.spanish, StemLanguage.english},
      );
    });
  });

  group('the languages of a note', () {
    final library = {StemLanguage.italian, StemLanguage.english};

    test('the library when it names none', () {
      expect(stemLanguagesOfNote(null, library), [
        StemLanguage.italian,
        StemLanguage.english,
      ]);
    });

    test('its own when it names one, and not the library', () {
      expect(stemLanguagesOfNote('de', library), [StemLanguage.german]);
      expect(stemLanguagesOfNote('pt-BR', library), [StemLanguage.portuguese]);
    });

    test('none when its language has no stemmer', () {
      expect(stemLanguagesOfNote('ru', library), isEmpty);
    });
  });

  test('a signature changes when the stemmers do, whatever the order', () {
    expect(stemSignature({StemLanguage.italian}), 'it');
    expect(
      stemSignature([StemLanguage.italian, StemLanguage.english]),
      stemSignature([StemLanguage.english, StemLanguage.italian]),
    );
    expect(
      stemSignature({StemLanguage.italian, StemLanguage.english}),
      'en,it',
    );
    expect(stemSignature(const <StemLanguage>{}), '');
    // A language with no stemmer is no stemmer.
    expect(
      stemSignature(
        libraryStemLanguages(['ru_RU', 'it_IT'], systemLocale: 'x'),
      ),
      stemSignature({StemLanguage.italian}),
    );
  });
}
