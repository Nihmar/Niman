/// How a book's markup names the files of its zip: read, written, and looked
/// for in any text.
library;

import 'package:niman/src/core/percent.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/epub_path.dart';
import 'package:path/path.dart' as p;

/// Where [attribute], of a file in the folder [dir], points, as a path in
/// the zip; null for an address outside the book.
String? targetOf(XAttr attribute, String dir) {
  final value = attribute.value.trim();
  if (value.isEmpty || value.startsWith('#') || _scheme.hasMatch(value)) {
    return null;
  }
  return epubPathOf(dir, value);
}

/// How a file in the folder [dir] names the file at [path] of the zip.
String hrefTo(String path, String dir) => p.posix
    .relative(path, from: dir)
    .split('/')
    .map((part) => part == '..' ? part : Uri.encodeComponent(part))
    .join('/');

/// Whether [text], markup or a style sheet, may name a file called
/// [baseName]: it holds the name in any of the ways one is written. A
/// mention in the prose counts too, which only errs on the side of keeping
/// the file.
bool mayName(String text, String baseName) {
  final name = baseName.toLowerCase();
  bool holds(String text) => text.toLowerCase().contains(name);
  if (holds(text)) return true;
  if (text.contains('%') && holds(percentDecoded(text))) return true;
  return text.contains('&') && holds(percentDecoded(decodeEntities(text)));
}

final RegExp _scheme = RegExp('^[A-Za-z][A-Za-z0-9+.-]*:');
