/// The character references of a chapter's XHTML: read where its text is
/// read, written where text is put back (#1534).
library;

import 'package:niman/src/markdown/inline/html5_entities.dart';

/// The character reference starting at [at] of [source] (which holds `&`
/// there): what it stands for and where it ends; null when it is none the
/// HTML character tables know, which then stands for its own characters.
({String text, int end})? entityAt(String source, int at) {
  final semicolon = source.indexOf(';', at + 2);
  if (semicolon < 0 || semicolon - at > 34) return null;
  final name = source.substring(at + 1, semicolon);
  if (name.codeUnitAt(0) == 0x23 /* # */ ) {
    final hex = name.length > 1 && (name.codeUnitAt(1) | 0x20) == 0x78;
    final code = int.tryParse(
      name.substring(hex ? 2 : 1),
      radix: hex ? 16 : 10,
    );
    if (code == null || code <= 0 || code > 0x10FFFF) return null;
    if (code >= 0xD800 && code <= 0xDFFF) return null;
    return (text: String.fromCharCode(code), end: semicolon + 1);
  }
  final text = html5Entities[name];
  return text == null ? null : (text: text, end: semicolon + 1);
}

/// [raw], an attribute's or a text's source, with its references read.
String decodeEntities(String raw) {
  var at = raw.indexOf('&');
  if (at < 0) return raw;
  final out = StringBuffer();
  var from = 0;
  while (at >= 0) {
    final found = entityAt(raw, at);
    if (found != null) {
      out
        ..write(raw.substring(from, at))
        ..write(found.text);
      from = found.end;
      at = raw.indexOf('&', from);
    } else {
      at = raw.indexOf('&', at + 1);
    }
  }
  return (out..write(raw.substring(from))).toString();
}

/// [text] as the content of an element: `&`, `<` and `>` as references.
String escapeText(String text) {
  if (!_needsText.hasMatch(text)) return text;
  return text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
}

/// [value] as an attribute's, in double quotes.
String escapeAttribute(String value) =>
    escapeText(value)
        .replaceAll('"', '&quot;')
        .replaceAll('\n', '&#10;')
        .replaceAll('\r', '&#13;');

final RegExp _needsText = RegExp('[&<>]');
