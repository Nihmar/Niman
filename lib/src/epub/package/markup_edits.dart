/// The small edits made in a book's markup: an attribute set or taken out,
/// every other byte left as it is.
library;

import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';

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
  final text = quotedAttribute(value);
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
String quotedAttribute(String value) =>
    escapeAttribute(value).replaceAll("'", '&#39;');
