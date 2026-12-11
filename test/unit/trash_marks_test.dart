// #1456: which rows of the trash are marked, and the filter over them.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/library/note_trash.dart';
import 'package:niman/src/ui/trash_marks.dart';

TrashItem _item(String name, {String from = ''}) => TrashItem(
  name: name,
  originalPath: from.isEmpty ? name : '$from/$name',
  deletedAt: DateTime(2026),
);

void main() {
  const shown = ['a', 'b', 'c', 'd', 'e'];

  group('marks', () {
    test('toggling marks a row and lets it go', () {
      final marked = const TrashMarks().toggled('b');
      expect(marked.names, {'b'});
      expect(marked.anchor, 'b');

      final back = marked.toggled('b');
      expect(back.isEmpty, isTrue);
      expect(back.anchor, isNull);
    });

    test('a range runs from the anchor to the row, either way', () {
      final down = const TrashMarks().toggled('b').rangeTo('d', shown);
      expect(down.names, {'b', 'c', 'd'});
      expect(down.anchor, 'b', reason: 'the next range runs from there too');

      final up = const TrashMarks().toggled('d').rangeTo('b', shown);
      expect(up.names, {'b', 'c', 'd'});
    });

    test('a range with no anchor marks the row alone', () {
      expect(const TrashMarks().rangeTo('c', shown).names, {'c'});
    });

    test('a range adds to what was marked', () {
      final marks = const TrashMarks()
          .toggled('a')
          .toggled('e')
          .rangeTo('c', shown);
      expect(marks.names, {'a', 'c', 'd', 'e'});
    });

    test('what is no longer shown is let go, anchor with it', () {
      final marks = const TrashMarks().toggled('a').toggled('b').toggled('c');

      final kept = marks.within(['a', 'b']);

      expect(kept.names, {'a', 'b'});
      expect(kept.anchor, isNull, reason: 'c was the anchor');
      expect(identical(marks.within(shown), marks), isTrue);
    });
  });

  group('the filter', () {
    final items = [
      _item('Plan.md', from: 'Work'),
      _item('Recipe.md', from: 'Home'),
      _item('plan_1.md'),
    ];

    test('keeps the names with the text, whatever the case', () {
      expect(
        [for (final item in trashMatching(items, ' PLAN ')) item.name],
        ['Plan.md', 'plan_1.md'],
      );
    });

    test('also reads the place the item was deleted from', () {
      expect(
        [for (final item in trashMatching(items, 'home')) item.name],
        ['Recipe.md'],
      );
    });

    test('a blank filter keeps them all, and none matching keeps none', () {
      expect(trashMatching(items, '  '), items);
      expect(trashMatching(items, 'zzz'), isEmpty);
    });
  });
}
