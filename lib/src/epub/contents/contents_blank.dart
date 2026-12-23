/// The document a contents list is written in when a book has none: what its
/// version of the format asks for, with an empty list.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:niman/src/epub/edit/chapter_entities.dart';

/// A navigation document of a book titled [title], in [language].
Uint8List blankNav({required String title, String? language}) {
  final lang = language == null
      ? ''
      : _attributes({'lang': language, 'xml:lang': language});
  return _bytes('''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops"$lang>
  <head>
    <title>${escapeText(title)}</title>
  </head>
  <body>
    <nav epub:type="toc">
      <ol>
      </ol>
    </nav>
  </body>
</html>
''');
}

/// An NCX of a book titled [title], in [language], whose package names it
/// [identifier].
Uint8List blankNcx({
  required String title,
  required String identifier,
  String? language,
}) {
  final lang = language == null ? '' : _attributes({'xml:lang': language});
  return _bytes('''
<?xml version="1.0" encoding="UTF-8"?>
<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1"$lang>
  <head>
    <meta name="dtb:uid"${_attributes({'content': identifier})}/>
    <meta name="dtb:depth" content="1"/>
    <meta name="dtb:totalPageCount" content="0"/>
    <meta name="dtb:maxPageNumber" content="0"/>
  </head>
  <docTitle>
    <text>${escapeText(title)}</text>
  </docTitle>
  <navMap>
  </navMap>
</ncx>
''');
}

String _attributes(Map<String, String> all) => [
  for (final MapEntry(:key, :value) in all.entries)
    ' $key="${escapeAttribute(value)}"',
].join();

Uint8List _bytes(String text) => utf8.encode(text);
