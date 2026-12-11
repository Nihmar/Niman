import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/search/tag_rename.dart';

void main() {
  group('validTagName', () {
    test('normalizes and accepts nested names', () {
      expect(validTagName('#Work/Plans'), 'work/plans');
      expect(validTagName(' idea '), 'idea');
    });

    test('refuses what a #tag is not made of', () {
      for (final bad in ['', '#', 'a b', 'a//b', '/a', 'a/', 'a,b', 'a#b']) {
        expect(validTagName(bad), isNull, reason: bad);
      }
    });
  });

  group('renameTagInText', () {
    test('renames an inline tag and leaves the rest alone', () {
      const text = 'Plan #work today.\n\nAnd #workshop stays, #Work too.\n';
      expect(
        renameTagInText(text, 'work', 'job'),
        'Plan #job today.\n\nAnd #workshop stays, #job too.\n',
      );
    });

    test('carries the nested tags and keeps the case of their tail', () {
      const text = 'A #work/Plans and #work/a/b and #other/work.\n';
      expect(
        renameTagInText(text, 'work', 'job'),
        'A #job/Plans and #job/a/b and #other/work.\n',
      );
    });

    test('a tag in code, a fence or a link destination is no tag', () {
      const text =
          'Use `#work` or\n\n```\n#work\n```\n\n[x](a.md#work) #work\n';
      expect(
        renameTagInText(text, 'work', 'job'),
        'Use `#work` or\n\n```\n#work\n```\n\n[x](a.md#work) #job\n',
      );
    });

    test('finds a tag in a heading, a list, a quote and a table', () {
      const text =
          '# Title #work\n\n- item #work\n\n> quoted #work\n\n'
          '| a | b |\n|---|---|\n| #work | x |\n';
      expect(
        renameTagInText(text, 'work', 'job'),
        '# Title #job\n\n- item #job\n\n> quoted #job\n\n'
        '| a | b |\n|---|---|\n| #job | x |\n',
      );
    });

    test('renames in a block list, keeping comments and other keys', () {
      const text =
          '---\ntitle: T\ntags:\n  - Work # main\n  - "work/x"\n  - other\n'
          'aliases: [work]\n---\n\nBody #work\n';
      expect(
        renameTagInText(text, 'work', 'job'),
        '---\ntitle: T\ntags:\n  - job # main\n  - "job/x"\n  - other\n'
        'aliases: [work]\n---\n\nBody #job\n',
      );
    });

    test('renames in a flow list and in a comma-separated value', () {
      expect(
        renameTagInText(
          '---\ntags: [work, "#Work/a", x]\n---\n',
          'work',
          'job',
        ),
        '---\ntags: [job, "#job/a", x]\n---\n',
      );
      expect(
        renameTagInText('---\ntags: work, other\n---\n', 'work', 'job'),
        '---\ntags: job, other\n---\n',
      );
    });

    test('a merge into a tag the list holds takes the entry out', () {
      // A flow list: first, last and middle.
      expect(
        renameTagInText('---\ntags: [work, job]\n---\n', 'work', 'job'),
        '---\ntags: [job]\n---\n',
      );
      expect(
        renameTagInText('---\ntags: [job, work]\n---\n', 'work', 'job'),
        '---\ntags: [job]\n---\n',
      );
      expect(
        renameTagInText('---\ntags: [a, Work, b, job]\n---\n', 'work', 'job'),
        '---\ntags: [a, b, job]\n---\n',
      );
      // A block list: the whole line goes, a comment on it with it.
      expect(
        renameTagInText(
          '---\ntags:\n  - work # old\n  - job\n  - x\n---\n',
          'work',
          'job',
        ),
        '---\ntags:\n  - job\n  - x\n---\n',
      );
      // A comma-separated value.
      expect(
        renameTagInText('---\ntags: work, job, x\n---\n', 'work', 'job'),
        '---\ntags: job, x\n---\n',
      );
    });

    test('two entries that become one tag are written once', () {
      expect(
        renameTagInText('---\ntags: [work, Work, x]\n---\n', 'work', 'job'),
        '---\ntags: [job, x]\n---\n',
      );
      expect(
        renameTagInText(
          '---\ntags:\n  - work\n  - "#work"\n---\n',
          'work',
          'job',
        ),
        '---\ntags:\n  - job\n---\n',
      );
    });

    test('a nested tag that lands on one held is taken out too', () {
      expect(
        renameTagInText('---\ntags: [a/x, b/x]\n---\n', 'a', 'b'),
        '---\ntags: [b/x]\n---\n',
      );
    });

    test('inline duplicates are left: the index counts a tag once', () {
      expect(
        renameTagInText('#work and #job\n', 'work', 'job'),
        '#job and #job\n',
      );
    });

    test('keeps CRLF line endings', () {
      const text = '---\r\ntags:\r\n  - work\r\n---\r\n\r\nA #work\r\n';
      expect(
        renameTagInText(text, 'work', 'job'),
        '---\r\ntags:\r\n  - job\r\n---\r\n\r\nA #job\r\n',
      );
    });

    test('a note without the tag answers null', () {
      expect(renameTagInText('A #other note.\n', 'work', 'job'), isNull);
      expect(
        renameTagInText('---\ntags: [other]\n---\n', 'work', 'job'),
        isNull,
      );
    });

    test('the key must be tags, at the top of the block', () {
      const text = '---\nmeta:\n  tags: [work]\ncategories: [work]\n---\n';
      expect(renameTagInText(text, 'work', 'job'), isNull);
    });

    test('a tag is renamed into a nested name of itself once', () {
      expect(renameTagInText('#a and #a/x\n', 'a', 'a/b'), '#a/b and #a/b/x\n');
    });
  });
}
