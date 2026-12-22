/// The small edits a cover makes in a book's markup: an attribute set or
/// taken out, every other byte left as it is.
library;

import 'package:niman/src/core/percent.dart';
import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';
import 'package:niman/src/epub/epub_path.dart';
import 'package:path/path.dart' as p;

/// The name of [element] without its prefix, in lower case.
String localNameOf(XEl element) =>
    element.local.substring(element.local.indexOf(':') + 1);

/// The prefix [element] is written with, its colon included; empty for none.
String prefixOf(XEl element) =>
    element.name.substring(0, element.name.indexOf(':') + 1);

/// Gives [element] the attribute [name] with [value], in place of the one it
/// has or after its last.
void setAttribute(Splices edits, XEl element, String name, String value) {
  final now = element.attribute(name);
  final text = _quoted(value);
  if (now == null) {
    final at = element.attributes.isEmpty
        ? element.start + 1 + element.name.length
        : element.attributes.last.end;
    edits.insert(at, ' $name="$text"');
  } else if (now.value != value) {
    edits.replace(now.valueStart, now.valueEnd, text);
  }
}

/// Takes the attribute [name] out of [element].
void removeAttribute(Splices edits, XEl element, String name) {
  final attribute = element.attribute(name);
  if (attribute == null) return;
  var from = attribute.start;
  while (attribute.source[from - 1].trim().isEmpty) {
    from--;
  }
  edits.remove(from, attribute.end);
}

/// [value] inside either kind of quotes.
String _quoted(String value) => escapeAttribute(value).replaceAll("'", '&#39;');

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
