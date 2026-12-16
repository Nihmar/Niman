// A draft put on a chapter the book changed since (#1535): where the user's
// paragraphs are unchanged in the new book they are applied again; what
// cannot be placed is returned, never dropped.
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/epub/draft/draft_merge.dart';

const String _base = 'Alpha one.\n\nBeta two.\n\nGamma three.\n\nDelta four.\n';

DraftMerged _merge(String user, String current, {Set<int> locked = const {}}) =>
    mergeDraftChapter(
      base: _base,
      user: user,
      current: current,
      isLocked: locked.contains,
    );

void main() {
  test('the book changed elsewhere: the change is applied where it was', () {
    final merged = _merge(
      _base.replaceFirst('Beta two.', 'Beta two, changed by the writer.'),
      _base.replaceFirst('Delta four.', 'Delta four, by the publisher.'),
    );
    expect(merged.unplaced, isEmpty);
    expect(merged.text, contains('Beta two, changed by the writer.'));
    expect(merged.text, contains('Delta four, by the publisher.'));
  });

  test('both changed the same paragraph: the book wins, the user is kept', () {
    final merged = _merge(
      _base.replaceFirst('Beta two.', 'Beta two, the writer way.'),
      _base.replaceFirst('Beta two.', 'Beta two, the publisher way.'),
    );
    expect(merged.text, contains('the publisher way'));
    expect(merged.text, isNot(contains('the writer way')));
    expect(merged.unplaced, ['Beta two, the writer way.']);
  });

  test('the book removed the paragraph the user changed', () {
    final merged = _merge(
      _base.replaceFirst('Beta two.', 'Beta two, edited.'),
      _base.replaceFirst('Beta two.\n\n', ''),
    );
    expect(merged.unplaced, ['Beta two, edited.']);
    expect(merged.text, isNot(contains('Beta')));
  });

  test('a paragraph the user added goes after the one before it', () {
    final merged = _merge(
      _base.replaceFirst(
        'Gamma three.\n',
        'Gamma three.\n\nA new paragraph.\n',
      ),
      _base.replaceFirst('Alpha one.', 'Alpha one, by the publisher.'),
    );
    expect(merged.unplaced, isEmpty);
    final text = merged.text;
    expect(
      text.indexOf('Gamma three.') < text.indexOf('A new paragraph.'),
      isTrue,
    );
    expect(
      text.indexOf('A new paragraph.') < text.indexOf('Delta four.'),
      isTrue,
    );
    expect(text, contains('Alpha one, by the publisher.'));
  });

  test('an added paragraph whose neighbour is gone is not dropped', () {
    final merged = _merge(
      _base.replaceFirst(
        'Gamma three.\n',
        'Gamma three.\n\nA new paragraph.\n',
      ),
      _base.replaceFirst('Gamma three.\n\n', ''),
    );
    expect(merged.unplaced, ['A new paragraph.']);
  });

  test('a paragraph the user removed is removed', () {
    final merged = _merge(
      _base.replaceFirst('Beta two.\n\n', ''),
      _base.replaceFirst('Delta four.', 'Delta four, changed.'),
    );
    expect(merged.text, isNot(contains('Beta')));
    expect(merged.text, contains('Delta four, changed.'));
  });

  test('a paragraph the new book locks takes no change', () {
    final merged = _merge(
      _base.replaceFirst('Beta two.', 'Beta two, edited.'),
      _base,
      locked: {2},
    );
    expect(merged.unplaced, ['Beta two, edited.']);
    expect(merged.text, _base);
  });
}
