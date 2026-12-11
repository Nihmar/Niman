// A spelling language per note (#1470): the `lang:` of a note is checked with
// the dictionary the machine has for it, whatever the library chose.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/surface_controller.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/spellcheck/spell_checker.dart';
import 'package:niman/src/spellcheck/spell_language.dart';
import 'package:niman/src/ui/note_frontmatter_head.dart';
import 'package:niman/src/ui/note_spelling.dart';

/// A checker that knows [known] and nothing else.
final class _Knows implements SpellChecker {
  new(this.known);

  final Set<String> known;
  bool disposed = false;

  @override
  bool get available => true;

  @override
  bool isCorrect(String word) => known.contains(word.toLowerCase());

  @override
  List<String> suggest(String word) => const <String>[];

  @override
  void dispose() => disposed = true;
}

const List<TextRange> _none = <TextRange>[];

void main() {
  group('language tags', () {
    test('are the language, then the region', () {
      expect(languageTag('it'), 'it');
      expect(languageTag('en_gb'), 'en-GB');
      expect(languageTag(' pt-br '), 'pt-BR');
      expect(languageTag('sr_latn'), 'sr-Latn');
      expect(languageTag(''), isNull);
    });
  });

  group('the dictionary for a language', () {
    const installed = ['en_GB', 'en_US', 'it_IT', 'pt-BR'];

    test('is the one of the very tag', () {
      expect(dictionaryFor('en-US', installed), 'en_US');
      expect(dictionaryFor('PT_br', installed), 'pt-BR');
    });

    test('is one of the language when there is no such region', () {
      expect(dictionaryFor('it', installed), 'it_IT');
      expect(dictionaryFor('en', installed), 'en_GB', reason: 'the first');
      expect(
        dictionaryFor('en', installed, preferred: ['it_IT', 'en_US']),
        'en_US',
        reason: "the library's own first",
      );
    });

    test('is none when the machine has the language nowhere', () {
      expect(dictionaryFor('fr', installed), isNull);
      expect(dictionaryFor('', installed), isNull);
      expect(dictionaryFor('en', const []), isNull);
    });
  });

  group('the checker of a language', () {
    late List<List<String>> loads;
    late EditorSpellCheck library;

    setUp(() {
      loads = <List<String>>[];
      library = EditorSpellCheck(
        dictionaries: ['en_US'],
        listDictionaries: () async => ['en_US', 'it_IT'],
        loadCheckers: (names) async {
          loads.add(names);
          return [
            _Knows(
              names.contains('it_IT') ? {'ciao', 'mondo'} : {'hello', 'world'},
            ),
          ];
        },
      );
      addTearDown(library.dispose);
    });

    test('is the library for a note that says no language', () {
      expect(identical(library.forLanguage(null), library), isTrue);
      expect(identical(library.forLanguage(' '), library), isTrue);
    });

    test('checks the note in its language, not the library', () async {
      await library.engineReady;
      final italian = library.forLanguage('it');
      expect(
        identical(italian, library.forLanguage('IT')),
        isTrue,
        reason: 'one checker a language',
      );
      await italian.engineReady;
      expect(loads, [
        <String>['en_US'],
        <String>['it_IT'],
      ]);
      // The library flags Italian words, the note's checker does not.
      expect(library.rangesFor(0, 'ciao mondo', skip: _none), hasLength(2));
      expect(italian.rangesFor(0, 'ciao mondo', skip: _none), isEmpty);
      expect(italian.rangesFor(0, 'hello', skip: _none), hasLength(1));
    });

    test(
      'checks nothing in a language the machine has no dictionary for',
      () async {
        final french = library.forLanguage('fr');
        await french.engineReady;
        expect(french.available, isFalse);
        expect(french.rangesFor(0, 'bonjour', skip: _none), isEmpty);
      },
    );

    test('follows the library: switched off, and reset', () async {
      final italian = library.forLanguage('it');
      await italian.engineReady;
      expect(italian.available, isTrue);
      library.setEnabled(enabled: false);
      expect(italian.enabled, isFalse);
      library.setEnabled(enabled: true);
      expect(italian.enabled, isTrue);
      await italian.engineReady;
      var told = 0;
      italian
        ..addListener(() => told++)
        ..rangesFor(0, 'sbagliato', skip: _none);
      library.reset();
      expect(told, 1, reason: 'the lines it kept are forgotten');
    });

    test('is chosen again when the library changes its dictionaries', () async {
      final english = library.forLanguage('en');
      await english.engineReady;
      expect(loads.last, ['en_US']);
      library.setDictionaries(['it_IT']);
      await library.engineReady;
      await english.engineReady;
      await pumpEventQueue();
      expect(loads.last, ['en_US'], reason: 'the only English there is');
      expect(loads.length, greaterThan(2), reason: 'loaded again');
    });
  });

  group('the language a note says', () {
    String? language(String text) =>
        noteLanguageOf(SourceBuffer.fromText(text));

    test('is its `lang:`', () {
      expect(language('---\nlang: it\n---\n\ntext\n'), 'it');
      expect(language('---\ntitle: a\nLang: "pt-BR"\n---\n'), 'pt-BR');
    });

    test('is none without one', () {
      expect(language('text\n'), isNull);
      expect(language('---\ntitle: a\n---\n'), isNull);
      expect(language('---\nlang:\n---\n'), isNull);
      expect(language('lang: it\n'), isNull);
    });
  });

  group('choosing the language in the pane', () {
    NoteSpelling over(MarkdownSurfaceController surface) => NoteSpelling(
      surface: () => surface,
      context: () => throw UnimplementedError(),
      spellCheck: () => null,
      onSpellChecked: () {},
    );

    test('writes `lang:` into the properties', () {
      final surface = MarkdownSurfaceController(
        SourceBuffer.fromText('---\ntitle: a\n---\n\ntext\n'),
      );
      over(surface).chooseLanguage('it-IT');
      expect(surface.buffer.text, '---\ntitle: a\nlang: it-IT\n---\n\ntext\n');
      over(surface).chooseLanguage('de-DE');
      expect(surface.buffer.text, contains('lang: de-DE'));
      expect(surface.buffer.text, isNot(contains('it-IT')));
    });

    test('makes the properties of a note that has none', () {
      final surface = MarkdownSurfaceController(
        SourceBuffer.fromText('text\n'),
      );
      over(surface).chooseLanguage('fr');
      expect(surface.buffer.text, '---\nlang: fr\n---\n\ntext\n');
    });

    test('takes it out for the library’s own, and is one undo', () {
      final surface = MarkdownSurfaceController(
        SourceBuffer.fromText('---\nlang: it\ntags: [a]\n---\n\ntext\n'),
      );
      over(surface).chooseLanguage(null);
      expect(surface.buffer.text, '---\ntags: [a]\n---\n\ntext\n');
      surface.undo();
      expect(surface.buffer.text, contains('lang: it'));
    });

    test('leaves a note with no properties as it is for the library’s own', () {
      final surface = MarkdownSurfaceController(
        SourceBuffer.fromText('text\n'),
      );
      over(surface).chooseLanguage(null);
      expect(surface.buffer.text, 'text\n');
    });
  });
}
