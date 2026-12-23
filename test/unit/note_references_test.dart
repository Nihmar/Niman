// A note's tags and links as the unified engine reads them — what the index
// keeps of a note besides its text (`docs/records/huge-notes.md`, item 8).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/markdown/app_syntax.dart';
import 'package:niman/src/markdown/note_references.dart';
import 'package:path/path.dart' as p;

/// A link as the index keys it: its kind and what it points at.
String _key(ParsedLink link) => switch (link) {
  final WikiLink w => 'wiki ${w.ref.target}#${w.ref.heading}|${w.ref.alias}',
  final MarkdownLink m => 'md ${m.href}',
};

List<String> _links(String text) =>
    noteReferencesOf(text).links.map(_key).toList();

void main() {
  test('a link is placed on the note, whatever its line had taken off', () {
    // The parse reads a block without its quote marks and without a list
    // item's indent; an offset past the first line was short by every
    // prefix above it, and a rename rewrote the wrong characters.
    for (final text in <String>[
      '> first line\n> second [[Target]] here\n',
      '> > deep\n> > again [see](u) now\n',
      '- item\n  - nested\n    - deeper [[Target]]\n',
      '> quoted\r\n> on [[Target]]\r\n',
      // Our parser's map: a cell, a callout's title, a footnote's body.
      '| a | b |\n|---|---|\n| x | [[Target]] |\n',
      '> [!note] On [see](u)\n> body\n',
      'cited[^1]\n\n[^1]: see [[Target]]\n',
    ]) {
      for (final link in noteReferencesOf(text).links) {
        final written = text.substring(link.start, link.end);
        expect(
          written,
          anyOf('[[Target]]', '[see](u)'),
          reason: text.replaceAll('\n', r'\n'),
        );
      }
      expect(noteReferencesOf(text).links, isNotEmpty, reason: text);
    }
  });

  test('a table cell wikilink with an escaped pipe is a link to its note '
      '(#920)', () {
    expect(_links('| a | b |\n|---|---|\n| [[Note\\|Alias]] | x |\n'), <String>[
      'wiki Note#null|Alias',
    ]);
  });

  test('tags and wikilinks in prose, headings, lists, quotes and tables', () {
    final refs = noteReferencesOf(
      '# Title #Heading-Tag\n'
      '\n'
      'Prose with #tag and [[Note]] and [[Other|shown]].\n'
      '\n'
      '- an item [[Item#Part]] #list/tag\n'
      '\n'
      '> quoted [[Quoted]] #quote\n'
      '\n'
      '| a | b |\n'
      '|---|---|\n'
      '| [[Cell]] | #cell |\n',
    );
    expect(refs.tags, <String>[
      'heading-tag',
      'tag',
      'list/tag',
      'quote',
      'cell',
    ]);
    expect(refs.links.map(_key), <String>[
      'wiki Note#null|null',
      'wiki Other#null|shown',
      'wiki Item#Part|null',
      'wiki Quoted#null|null',
      'wiki Cell#null|null',
    ]);
  });

  test('a unicode tag is one tag, inline and in frontmatter alike', () {
    // The masker's tag characters were ASCII: `#città` indexed as `citt` and
    // `#идея` not at all, while the frontmatter's `tags:` kept the word.
    expect(noteReferencesOf('vedi #città e #идея').tags, ['città', 'идея']);
    const note = '---\ntags: [città, идея]\n---\n\nVedi #città e #идея.\n';
    expect(noteReferencesOf(note).tags, parseFrontmatter(note)!.tags);
  });

  test('nothing is read where the note shows no tag or link', () {
    final refs = noteReferencesOf(
      '---\n'
      'tags: [front]\n'
      'see: "[[Front]]"\n'
      '---\n'
      '\n'
      '```\n'
      '#code [[Fenced]] [x](fenced.md)\n'
      '```\n'
      '\n'
      r'$$'
      '\n'
      '#math [[Formula]]'
      '\n'
      r'$$'
      '\n'
      '\n'
      'inline `#span [[Span]]` and \$#x [[M]]\$ and ![[image.png]] a#b\n'
      '\n'
      '<!-- #comment [[Hidden]] -->\n'
      '\n'
      'after the comment [[Seen]] #seen\n',
    );
    expect(refs.tags, <String>['seen']);
    expect(refs.links.map(_key), <String>['wiki Seen#null|null']);
  });

  test('Markdown links: inline, by reference and in a footnote', () {
    expect(
      _links(
        'An [inline](a.md) link, a [reference][ref] and a note.[^1]\n'
        '\n'
        '[ref]: b.md\n'
        '\n'
        '[^1]: The note has [its own](c.md) link and [[Its Wiki]].\n',
      ),
      <String>['md a.md', 'md b.md', 'md c.md', 'wiki Its Wiki#null|null'],
      reason: 'a footnote reference is not a link; what its note says is',
    );
    expect(_links('![alt](image.png) and [[]] and [[|]] and [[#]]'), isEmpty);
  });

  test('embeds and images are references, kept apart from the links', () {
    final refs = noteReferencesOf(
      '![[assets/pic.png]] then ![alt](assets/pic.png) then [[Note]]\n',
    );
    expect(refs.links.map(_key), <String>['wiki Note#null|null']);
    expect(refs.embeds.map(_key), <String>[
      'wiki assets/pic.png#null|null',
      'md assets/pic.png',
    ], reason: 'an embed is not a link, but a move still carries it (#507)');
  });

  test(
    'every link a rename follows is one the index counts, in the fixtures',
    () {
      // `parseLinks` (rename, move, export) and the index read a note with the
      // same engine: what the first finds, the second counts, and the second
      // counts more only in Markdown links — the ones by reference and the bare
      // URLs, which a rewrite leaves to their definition.
      final fixtures = Directory(p.join('test', 'fixtures'))
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.md'));
      expect(fixtures, isNotEmpty);
      for (final file in fixtures) {
        final text = file.readAsStringSync();
        final refs = noteReferencesOf(text);
        final now = refs.links.map(_key).toSet();
        final before = parseLinks(text).map(_key).toSet();
        expect(now, containsAll(before), reason: file.path);
        for (final extra in now.difference(before)) {
          expect(extra, startsWith('md '), reason: '${file.path}: $extra');
        }
      }
    },
  );

  test("a heading's own hashes are no tag; a tag in it still is (#581)", () {
    expect(AppSyntax.mayHoldTag('## Section ##'), isFalse);
    expect(AppSyntax.mayHoldTag('# C# notes'), isFalse);
    expect(AppSyntax.mayHoldTag('# Plan #città'), isTrue);
    expect(AppSyntax.mayHoldTag('#/a'), isTrue);
    expect(noteReferencesOf('# Plan #città\n\n## C# notes ##\n').tags, [
      'città',
    ]);
  });

  test('the pictures in HTML, in a line and in a block (#1579)', () {
    final refs = noteReferencesOf(
      'one <img src="a.png"> and <img alt="x" src=\'b&amp;c.png\'>\n'
      '\n'
      '<figure>\n<img src=d.png>\n</figure>\n'
      '\n'
      '> <img src="e.png">\n'
      '\n'
      '`<img src="code.png">` <!-- <img src="gone.png"> -->\n'
      '\n'
      '```html\n<img src="fence.png">\n```\n',
    );
    expect(refs.images, ['a.png', 'b&c.png', 'd.png', 'e.png']);
    expect(refs.links, isEmpty, reason: 'no link the note offers');
    expect(refs.embeds, isEmpty);
  });
}
