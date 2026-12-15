/// A feed's descriptions as plain text.
library;

import 'package:xml/xml.dart';

/// The text of an Atom `<summary>` or `<content>`, whatever its `type`:
/// plain text as it is, escaped HTML with its tags dropped, XHTML read from
/// its elements. Paragraphs and line breaks stay as line breaks; null when
/// nothing is left.
String? opdsPlainText(XmlElement element) {
  final type = (element.getAttribute('type') ?? 'text').toLowerCase();
  final String raw;
  if (element.childElements.isNotEmpty) {
    final out = StringBuffer();
    _walk(element, out);
    raw = out.toString();
  } else if (type == 'html' || type == 'text/html') {
    raw = _fromHtml(element.innerText);
  } else {
    raw = element.innerText.replaceAll(_lineBreak, '\n');
  }
  return _tidy(raw);
}

/// The text of a description an OPDS 2.0 feed gives as a string: HTML (an
/// Open Library description is one) with its tags dropped, or plain text as
/// it is. Paragraphs and line breaks stay as line breaks; null when nothing
/// is left.
String? opdsPlainTextOfString(String text) {
  final looksHtml = RegExp(r'<\s*/?\s*[a-zA-Z]').hasMatch(text);
  return _tidy(looksHtml ? _fromHtml(text) : text.replaceAll(_lineBreak, '\n'));
}

String? _tidy(String raw) {
  final lines = [
    for (final line in raw.split('\n')) line.replaceAll(_blanks, ' ').trim(),
  ];
  final text = lines.join('\n').replaceAll(RegExp(r'\n{3,}'), '\n\n').trim();
  return text.isEmpty ? null : text;
}

final RegExp _blanks = RegExp(r'[ \t\r\u00A0]+');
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
      out.write((child.value ?? '').replaceAll(RegExp(r'\s+'), ' '));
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

String _fromHtml(String html) {
  final text = html
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(_lineBreak, '\n')
      .replaceAll(_blockTag, '\n')
      .replaceAll(RegExp('<[^>]*>'), '');
  return const XmlDefaultEntityMapping.html5().decode(text);
}
