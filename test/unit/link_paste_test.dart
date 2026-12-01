// #1397: a URL pasted over selected text makes the text a link to it. What
// counts as a URL, what is left alone, and that every link written reads back
// as the link it was meant to be — by the app's own inline parser.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/editor/link_paste.dart';
import 'package:niman/src/markdown/inline/inline_node.dart';
import 'package:niman/src/markdown/inline/inline_parser.dart';

/// The text of [nodes], as a reader sees it.
String _plain(List<InlineNode> nodes) {
  final out = StringBuffer();
  for (final node in nodes) {
    switch (node) {
      case TextNode(:final text):
        out.write(text);
      case InlineContainer(:final children):
        out.write(_plain(children));
      default:
    }
  }
  return out.toString();
}

void main() {
  group('clipboardUrl', () {
    test('takes one URL, trimmed', () {
      expect(clipboardUrl('https://example.com/a?b=c#d'), isNotNull);
      expect(clipboardUrl('  http://example.com\r\n'), 'http://example.com');
      expect(clipboardUrl('mailto:me@example.com'), 'mailto:me@example.com');
      expect(clipboardUrl('file:///C:/Users/me/a%20b.pdf'), isNotNull);
      expect(clipboardUrl('FTP://example.com/x'), isNotNull);
      expect(clipboardUrl('tel:+390123456'), isNotNull);
    });

    test('a file address may hold spaces, no other does', () {
      expect(clipboardUrl('file:///C:/My Documents/a.pdf'), isNotNull);
      expect(clipboardUrl('https://example.com/a b'), isNull);
    });

    test('leaves what is not one', () {
      expect(clipboardUrl(null), isNull);
      expect(clipboardUrl(''), isNull);
      expect(clipboardUrl('hello'), isNull);
      expect(clipboardUrl('https://example.com is a site'), isNull);
      expect(clipboardUrl('https://a.com\nhttps://b.com'), isNull);
      expect(clipboardUrl(r'C:\Users\me'), isNull);
      expect(clipboardUrl('Note:something'), isNull);
      expect(clipboardUrl('https:'), isNull);
      expect(clipboardUrl('https://'), isNull);
      expect(clipboardUrl('mailto:'), isNull);
    });
  });

  group('linkOverSelection', () {
    const url = 'https://example.com';

    test('makes the selection a link', () {
      expect(linkOverSelection('the docs', url), '[the docs]($url)');
    });

    test('keeps the white space at its ends outside the link', () {
      expect(linkOverSelection(' the docs ', url), ' [the docs]($url) ');
    });

    test('leaves a selection that spans lines, is blank or is a URL', () {
      expect(linkOverSelection('a\nb', url), isNull);
      expect(linkOverSelection('a\r\nb', url), isNull);
      expect(linkOverSelection('', url), isNull);
      expect(linkOverSelection('   ', url), isNull);
      expect(linkOverSelection('https://other.com/x', url), isNull);
      expect(linkOverSelection(' www.other.com ', url), isNull);
    });

    test('leaves a selection that holds a link already', () {
      expect(linkOverSelection('[a](b)', url), isNull);
      expect(linkOverSelection('see [[note]]', url), isNull);
    });
  });

  group('markdownLink', () {
    test('an address that stands bare is written bare', () {
      expect(
        markdownLink('x', 'https://en.wikipedia.org/wiki/Dart_(language)'),
        '[x](https://en.wikipedia.org/wiki/Dart_(language))',
      );
    });

    test('an address nothing balances is put between angle brackets', () {
      expect(markdownLink('x', 'https://a.com/)'), '[x](<https://a.com/)>)');
      expect(markdownLink('x', 'https://a.com/(('), '[x](<https://a.com/((>)');
      expect(
        markdownLink('x', 'file:///C:/My Documents/a.pdf'),
        '[x](<file:///C:/My Documents/a.pdf>)',
      );
      expect(markdownLink('x', 'https://a.com/<b>'), contains('%3Cb%3E'));
    });

    test('brackets nothing balances are escaped, the others are not', () {
      expect(linkLabel('a]b'), r'a\]b');
      expect(linkLabel('a[b'), r'a\[b');
      expect(linkLabel('a [b] c'), 'a [b] c');
      expect(linkLabel(r'a \] b'), r'a \] b');
      expect(linkLabel('`a]b`'), '`a]b`');
      expect(linkLabel(r'end\'), r'end\\');
    });

    test('what is written reads back as the link it was meant to be', () {
      final random = Random(1397);
      const labels = [
        'plain',
        'a [b] c',
        'a ] b',
        'a [ b',
        ']][[',
        r'back\slash',
        r'ends in \',
        '`code]`',
        'two  spaces',
        'ünï — 漢字',
        '*em* and **strong**',
      ];
      const urls = [
        'https://example.com',
        'https://example.com/a_(b)',
        'https://example.com/a)',
        'https://example.com/(a',
        'https://example.com/a?x=1&y=2#z',
        'file:///C:/My Documents/a b.pdf',
        'mailto:me@example.com',
        r'https://example.com/a\b',
        'https://example.com/<x>',
      ];
      for (var i = 0; i < 400; i++) {
        final label = labels[random.nextInt(labels.length)];
        final url = urls[random.nextInt(urls.length)];
        final written = markdownLink(label, url);
        final nodes = InlineParser(written).parse();
        expect(nodes, hasLength(1), reason: written);
        final link = nodes.single;
        expect(link, isA<LinkNode>(), reason: written);
        link as LinkNode;
        expect(link.start, 0, reason: written);
        expect(link.end, written.length, reason: written);
        final expected = url
            .replaceAll(r'\', '%5C')
            .replaceAll('<', '%3C')
            .replaceAll('>', '%3E');
        expect(link.destination, expected, reason: written);
        if (!label.contains('*') && !label.contains('`')) {
          expect(_plain(link.children), label, reason: written);
        }
      }
    });
  });
}
