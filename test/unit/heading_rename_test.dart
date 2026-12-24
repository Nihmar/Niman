import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/links/heading_rename.dart';

List<OutlineEntry> _outline(List<(int, String)> headings) => [
  for (final (i, (level, text)) in headings.indexed)
    OutlineEntry(line: i * 2, level: level, text: text),
];

void main() {
  group('headingRenames', () {
    final before = _outline([(1, 'Intro'), (2, 'Details'), (2, 'End')]);

    test('one heading changed in place is a rename', () {
      final after = _outline([(1, 'Intro'), (2, 'More details'), (2, 'End')]);
      expect(headingRenames(before, after), [
        (index: 1, from: 'Details', to: 'More details'),
      ]);
    });

    test('a heading added, removed or moved is none', () {
      expect(
        headingRenames(
          before,
          _outline([(1, 'Intro'), (2, 'Details'), (2, 'New'), (2, 'End')]),
        ),
        isEmpty,
      );
      expect(
        headingRenames(before, _outline([(1, 'Intro'), (2, 'End')])),
        isEmpty,
      );
      expect(
        headingRenames(
          before,
          _outline([(1, 'Intro'), (2, 'End'), (2, 'Details')]),
        ),
        hasLength(2),
        reason: 'two headings swapped read as two changes; see below',
      );
    });

    test('a change of level is no rename', () {
      expect(
        headingRenames(
          before,
          _outline([(1, 'Intro'), (3, 'Other'), (2, 'End')]),
        ),
        isEmpty,
      );
    });

    test('a text with the same slug still matches its links', () {
      expect(
        headingRenames(
          before,
          _outline([(1, 'Intro'), (2, 'details!'), (2, 'End')]),
        ),
        isEmpty,
      );
    });
  });

  group('rewriteHeadingLinks', () {
    final outline = _outline([
      (1, 'Intro'),
      (2, 'Details'),
      (2, 'Other'),
      (1, 'Issue #12'),
    ]);
    final renames = [(index: 1, from: 'Details', to: 'More details')];

    String? rewrite(
      String text, {
      bool self = false,
      Set<(String, bool)> resolved = const {
        ('Note', false),
        // A Markdown href is asked whole, its fragment with it.
        ('note.md#Details', true),

        ('note.md#details', true),
      },
      List<HeadingRename>? by,
    }) => rewriteHeadingLinks(
      text,
      outline: outline,
      renames: by ?? renames,
      resolved: resolved,
      self: self,
    );

    test('a wikilink follows, with its alias and its embed mark', () {
      expect(
        rewrite('See [[Note#details|the part]] and ![[Note#Details]].\n'),
        'See [[Note#More details|the part]] and ![[Note#More details]].\n',
      );
    });

    test('a path of headings follows at the level that was renamed', () {
      expect(rewrite('[[Note#Intro#Details]]'), '[[Note#Intro#More details]]');
      final parent = [(index: 0, from: 'Intro', to: 'Start')];
      expect(
        rewrite('[[Note#Intro#Details]]', by: parent),
        '[[Note#Start#Details]]',
      );
    });

    test('a link to another heading, a block or the note is left', () {
      expect(rewrite('[[Note#Other]] [[Note#^abc]] [[Note]]'), isNull);
    });

    test('a link that did not resolve to the note is left', () {
      expect(
        rewrite('[[Elsewhere#Details]]'),
        isNull,
        reason: 'another note by another name',
      );
    });

    test('a Markdown link keeps its text and title; the fragment its form', () {
      expect(
        rewrite('[x](note.md#Details "t") [y](note.md#Details)'),
        '[x](note.md#More%20details "t") [y](note.md#More%20details)',
      );
      expect(rewrite('[x](note.md#details)'), '[x](note.md#more-details)');
    });

    test(r'a link in a table keeps the \| of its alias and its label', () {
      expect(
        rewrite(
          '| a | b |\n|---|---|\n'
          r'| [[Note#Details\|the part]] | [x\|y](note.md#details "T") |'
          '\n',
        ),
        '| a | b |\n|---|---|\n'
        r'| [[Note#More details\|the part]] '
        r'| [x\|y](note.md#more-details "T") |'
        '\n',
      );
    });

    test('a link definition follows, its label kept', () {
      expect(
        rewrite('[x][r]\n\n[r]: note.md#Details\n'),
        '[x][r]\n\n[r]: note.md#More%20details\n',
      );
    });

    test("the note's own links follow only in the note itself", () {
      const text = '[[#Details]] and [x](#details)\n';
      expect(rewrite(text), isNull);
      expect(
        rewrite(text, self: true),
        '[[#More details]] and [x](#more-details)\n',
      );
    });

    test('a heading with a # in its text is one level', () {
      final hash = [(index: 3, from: 'Issue #12', to: 'Issue #13')];
      expect(rewrite('[[Note#Issue #12]]', by: hash), '[[Note#Issue #13]]');
    });

    test('a new text a link cannot hold is not written', () {
      final bad = [(index: 1, from: 'Details', to: 'A | B')];
      expect(rewrite('[[Note#Details]]', by: bad), isNull);
    });

    test('a place in a PDF is not a heading', () {
      expect(
        rewrite('[p](doc.pdf#Details)', resolved: const {('doc.pdf', true)}),
        isNull,
      );
    });
  });
}
