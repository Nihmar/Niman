/// Text out of the markup others wrap a description in: a feed's summary, a
/// book's description.
library;

import 'package:xml/xml.dart';

/// The text of [text], which is HTML — its tags are then dropped — or plain
/// text as it is. Paragraphs and line breaks stay as line breaks; null when
/// nothing is left.
String? plainTextOf(String text) =>
    looksLikeHtml(text) ? plainTextOfHtml(text) : tidyPlainText(text);

/// The text of [html]; null when nothing is left.
String? plainTextOfHtml(String html) {
  final text = html
      .replaceAll(_space, ' ')
      .replaceAll(_lineBreak, '\n')
      .replaceAll(_blockTag, '\n')
      .replaceAll(_tag, '');
  return tidyPlainText(const XmlDefaultEntityMapping.html5().decode(text));
}

/// The text inside [element], whose markup is elements of its own; null when
/// nothing is left.
String? plainTextInside(XmlElement element) {
  final out = StringBuffer();
  _walk(element, out);
  return tidyPlainText(out.toString());
}

/// Whether [text] has a tag in it.
bool looksLikeHtml(String text) => _tag.hasMatch(text);

/// [raw] with no blanks around its lines, no run of them inside one, and at
/// most one empty line between two; null when nothing is left.
String? tidyPlainText(String raw) {
  final lines = [
    for (final line in raw.split(_lineEnd))
      line.replaceAll(_blanks, ' ').trim(),
  ];
  final text = lines.join('\n').replaceAll(_emptyLines, '\n\n').trim();
  return text.isEmpty ? null : text;
}

final RegExp _space = RegExp(r'\s+');
final RegExp _lineEnd = RegExp(r'\r\n?|\n');
final RegExp _emptyLines = RegExp(r'\n{3,}');
final RegExp _blanks = RegExp(r'[ \t\u00A0]+');
final RegExp _tag = RegExp(r'<\s*/?\s*[a-zA-Z][^<>]*>');
final RegExp _lineBreak = RegExp(r'<\s*br\s*/?\s*>', caseSensitive: false);
final RegExp _blockTag = RegExp(
  r'<\s*/?\s*(p|div|li|ul|ol|tr|blockquote|h[1-6])\b[^>]*>',
  caseSensitive: false,
);

const Set<String> _blocks = {
  'p',
  'div',
  'li',
  'ul',
  'ol',
  'tr',
  'blockquote',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
};

void _walk(XmlNode node, StringBuffer out) {
  for (final child in node.children) {
    if (child is XmlText || child is XmlCDATA) {
      out.write((child.value ?? '').replaceAll(_space, ' '));
    } else if (child is XmlElement) {
      final name = child.localName.toLowerCase();
      if (name == 'br') {
        out.write('\n');
        continue;
      }
      final block = _blocks.contains(name);
      if (block) out.write('\n');
      _walk(child, out);
      if (block) out.write('\n');
    }
  }
}
