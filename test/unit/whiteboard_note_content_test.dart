// What a whiteboard's card shows of a note (#1609).
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/whiteboard/whiteboard_note_content.dart';

void main() {
  WhiteboardNoteContent read(String text, {int? startLine}) =>
      WhiteboardNoteContent.of(
        text,
        path: 'Travel/The south loop.md',
        startLine: startLine,
      );

  test('a note without a type shows its text and none of its frontmatter', () {
    final content = read('---\ntags: [a]\nbudget: 3\n---\n\nTwo **days**.\n');
    expect(content.title, 'The south loop');
    expect(content.fields, isEmpty);
    expect(content.body, 'Two **days**.');
  });

  test('a note with a type shows its fields, not the ones that file it', () {
    final content = read(
      '---\n'
      'type: place\n'
      'tags: [a, b]\n'
      'aliases: [loop]\n'
      'pinned: true\n'
      'limits: 3\n'
      'annotates: x.pdf\n'
      'Best month: June\n'
      'with: ["[[People/Teo Varga|Teo]]", Ana]\n'
      'cost: 1.10\n'
      'empty:\n'
      '---\n'
      'Text.\n',
    );
    expect(content.fields, [
      (name: 'Best month', value: 'June'),
      (name: 'with', value: 'Teo, Ana'),
      (name: 'cost', value: '1.10'),
    ]);
    expect(content.body, 'Text.');
  });

  test('a heading that says the title again is not shown twice', () {
    expect(read('# The south loop\n\nText.').body, 'Text.');
    expect(read('# The south loop').body, isEmpty);
    expect(read('# Another\n\nText.').body, '# Another\n\nText.');
    final titled = read('---\ntitle: South\n---\n# South\nText.');
    expect(titled.title, 'South');
    expect(titled.body, 'Text.');
  });

  test('a card of a part of a note starts there', () {
    expect(read('# A\none\n# B\ntwo', startLine: 2).body, '# B\ntwo');
  });

  test('an empty note, and one with only frontmatter, have a title', () {
    expect(read('').title, 'The south loop');
    expect(read('').body, isEmpty);
    expect(read('---\na: 1\n---').body, isEmpty);
  });

  test('a long note is cut', () {
    final body = read('word ' * 60000).body;
    expect(body.length, WhiteboardNoteContent.maxBody);
  });
}
