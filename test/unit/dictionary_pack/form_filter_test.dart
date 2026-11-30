// The forms a pack leaves out: a possessive suffix or a clitic on a headword.
// The tag names are wiktextract's (tool/dictionary_pack/form_filter.dart).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../tool/dictionary_pack/entry_records.dart';
import '../../../tool/dictionary_pack/external_sorter.dart';
import '../../../tool/dictionary_pack/form_filter.dart';
import '../../../tool/dictionary_pack/pack_collectors.dart';
import '../../../tool/dictionary_pack/source_entry.dart';

Map<String, Object?> _entry(List<Map<String, Object?>> forms) => {
  'word': 'talo',
  'pos': 'noun',
  'forms': forms,
  'senses': [
    {
      'glosses': ['house'],
    },
  ],
};

Map<String, Object?> _form(String form, List<String> tags) => {
  'form': form,
  'tags': tags,
};

void main() {
  group('formLeftOut', () {
    test('a possessive suffix, in any of the tags wiktextract gives it', () {
      for (final tags in [
        ['inessive', 'singular', 'first-person', 'possessive'],
        ['third-person', 'possessive'],
        ['first-person', 'singular', 'singular-possessive'],
        ['second-person', 'plural', 'plural-possessive'],
        ['Possessive'],
      ]) {
        expect(
          formLeftOut(tags),
          FormLeftOut.possessiveSuffix,
          reason: '$tags',
        );
      }
    });

    test('a clitic, however wiktextract marks it', () {
      for (final tag in ['clitic', 'enclitic', 'proclitic']) {
        expect(formLeftOut(['singular', tag]), FormLeftOut.clitic, reason: tag);
      }
      expect(
        formLeftOut(['possessive', 'first-person', 'clitic']),
        FormLeftOut.clitic,
      );
    });

    test('case, number, person, tense, mood and the rest stay', () {
      for (final tags in [
        <String>[],
        ['inessive', 'singular'],
        ['first-person', 'singular', 'present', 'indicative'],
        ['past', 'participle', 'passive'],
        ['infinitive', 'third-person'],
        ['possessed-form'],
        ['no-possessor'],
        ['with-possessive-suffix'],
      ]) {
        expect(formLeftOut(tags), isNull, reason: '$tags');
      }
    });

    test('a possessive pronoun or determiner is a word, not a suffix', () {
      for (final tags in [
        ['determiner', 'possessive'],
        ['pronoun', 'possessive'],
        ['possessive', 'with-noun'],
        ['possessive', 'without-noun'],
        ['possessive-substantive', 'possessive'],
      ]) {
        expect(formLeftOut(tags), isNull, reason: '$tags');
      }
    });
  });

  group('the English edition facts', () {
    test('the own entry of a suffixed form is no link to its lemma', () {
      final dir = Directory.systemTemp.createTempSync('niman_facts');
      addTearDown(() => dir.deleteSync(recursive: true));
      final sorter = ExternalSorter(dir, 'facts', SpillBudget(1 << 20));
      final collector = EnglishFactCollector(sorter);
      final parser = EntryParser(englishEdition: true);
      Map<String, Object?> page(String word, List<String> tags) => {
        'word': word,
        'pos': 'noun',
        'senses': [
          {
            'glosses': ['form of talo'],
            'tags': tags,
            'form_of': [
              {'word': 'talo'},
            ],
          },
        ],
      };
      collector
        ..add(parser.parse(page('talossa', ['form-of', 'inessive']))!)
        ..add(
          parser.parse(
            page('talossani', ['form-of', 'inessive', 'possessive']),
          )!,
        );
      final forms = [
        for (final record in sorter.drain())
          if (EnglishFact.decode(record.value) case final EnglishForm form)
            form.form,
      ];
      expect(forms, ['talossa']);
      expect(collector.formsLeftOut, {'possessive suffix': 1});
    });
  });

  group('the parser', () {
    test('drops the forms and counts them by reason', () {
      final parser = EntryParser(englishEdition: true);
      final entry = parser.parse(
        _entry([
          _form('talossa', ['inessive', 'singular']),
          _form('talossani', [
            'inessive',
            'singular',
            'first-person',
            'singular-possessive',
            'possessive',
          ]),
          _form('talossakin', ['inessive', 'singular', 'clitic']),
          _form('taloissa', ['inessive', 'plural']),
          _form('talossanikin', ['inessive', 'possessive', 'enclitic']),
        ]),
      )!;
      expect(entry.forms.map((f) => f.form), ['talossa', 'taloissa']);
      expect(parser.formsLeftOut, {'possessive suffix': 1, 'clitic': 2});
    });

    test("reads the other editions' raw tags too", () {
      final parser = EntryParser(englishEdition: false);
      final entry = parser.parse(
        _entry([
          {
            'form': 'házam',
            'tags': ['singular'],
            'raw_tags': ['possessive'],
          },
          _form('házak', ['plural']),
        ]),
      )!;
      expect(entry.forms.map((f) => f.form), ['házak']);
      expect(parser.formsLeftOut, {'possessive suffix': 1});
    });

    test("keeps an English pronoun's possessive words", () {
      final parser = EntryParser(englishEdition: true);
      final entry = parser.parse(
        _entry([
          _form('my', ['determiner', 'possessive']),
          _form('mine', ['possessive', 'pronoun']),
        ]),
      )!;
      expect(entry.forms, hasLength(2));
      expect(parser.formsLeftOut, isEmpty);
    });
  });
}
