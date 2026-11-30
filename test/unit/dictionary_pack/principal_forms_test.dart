import 'package:flutter_test/flutter_test.dart';

import '../../../tool/dictionary_pack/principal_forms.dart';

List<String> _texts(List<FormLine> lines) => [for (final (_, f) in lines) f];

void main() {
  group('the forms an entry lists', () {
    test('a short table is listed whole, in the source order', () {
      final listed = selectListedForms([
        ('plural', 'caminetti'),
        ('feminine', 'caminetta'),
      ]);
      expect(listed, [('plural', 'caminetti'), ('feminine', 'caminetta')]);
    });

    test('at most a dozen, the principal parts before the table', () {
      final table = [
        for (var i = 0; i < 300; i++) ('elative singular', 'talo$i'),
        ('past participle', 'puhunut'),
        ('infinitive', 'puhua'),
        ('nominative plural', 'talot'),
      ];
      final listed = selectListedForms(table);
      expect(listed, hasLength(maxListedForms));
      // Fewer tags first, then the source's order.
      expect(_texts(listed).take(3), ['puhua', 'puhunut', 'talot']);
      // The rest is the source's order, nothing principal being left.
      expect(_texts(listed).skip(3), [for (var i = 0; i < 9; i++) 'talo$i']);
    });

    test('a form listed under several tag sets is listed once, under the '
        'one that names a principal part', () {
      final listed = selectListedForms([
        ('accusative singular', 'talon'),
        ('genitive singular', 'talon'),
        ('genitive plural', 'talon'),
      ]);
      expect(listed, [('genitive singular', 'talon')]);
    });

    test('a form with more than a few tags is not listed, nor cut short', () {
      final listed = selectListedForms([
        ('first-person singular present indicative active', 'puhun'),
        ('first-person singular present indicative', 'hablo'),
      ]);
      expect(listed, [('first-person singular present indicative', 'hablo')]);
    });

    test('a form with no tags is an alternative spelling, and listed', () {
      expect(selectListedForms([('', 'colour')]), [('', 'colour')]);
    });

    test('the other script of a Serbo-Croatian entry outranks a table', () {
      final listed = selectListedForms([
        for (var i = 0; i < 20; i++) ('dative singular', 'kuci$i'),
        ('Latin', 'kuća'),
      ]);
      expect(listed.first, ('Latin', 'kuća'));
    });

    test('nothing in, nothing out', () {
      expect(selectListedForms(const []), isEmpty);
    });
  });
}
