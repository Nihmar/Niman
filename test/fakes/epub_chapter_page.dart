// A chapter in a test (#1534): its XHTML around a body, and its source.
import 'dart:convert';
import 'dart:typed_data';

import 'package:niman/src/epub/edit/chapter_source.dart';

/// A chapter document around [body].
String page(
  String body, {
  String head = '<title>Chapter</title>',
  String declaration = '<?xml version="1.0" encoding="utf-8"?>\n',
  String root =
      '<html xmlns="http://www.w3.org/1999/xhtml" '
      'xmlns:epub="http://www.idpf.org/2007/ops">',
}) => '$declaration$root<head>$head</head><body>$body</body></html>\n';

/// The chapter in [xhtml], UTF-8; the pictures [pictures] are in the book.
EpubChapterSource chapterOf(
  String xhtml, {
  Set<String> pictures = const {'a.png'},
  List<int>? bytes,
}) => EpubChapterSource.read(
  fileName: 'c.xhtml',
  bytes: Uint8List.fromList(bytes ?? utf8.encode(xhtml)),
  pictureInBook: pictures.contains,
);
