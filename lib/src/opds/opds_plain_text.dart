/// A feed's descriptions as plain text.
library;

import 'package:niman/src/core/plain_text.dart';
import 'package:xml/xml.dart';

/// The text of an Atom `<summary>` or `<content>`, whatever its `type`:
/// plain text as it is, escaped HTML with its tags dropped, XHTML read from
/// its elements. Paragraphs and line breaks stay as line breaks; null when
/// nothing is left.
String? opdsPlainText(XmlElement element) {
  if (element.childElements.isNotEmpty) return plainTextInside(element);
  final type = (element.getAttribute('type') ?? 'text').toLowerCase();
  final text = element.innerText;
  return type == 'html' || type == 'text/html'
      ? plainTextOfHtml(text)
      : tidyPlainText(text.replaceAll(_lineBreak, '\n'));
}

final RegExp _lineBreak = RegExp(r'<\s*br\s*/?\s*>', caseSensitive: false);
