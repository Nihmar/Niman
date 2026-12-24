/// The names of files a text uses or has in it, as the index looks them up
/// (#1581). Read on a background isolate.
///
/// Only for the texts the index knows nothing of: the tasks, the events, the
/// Home, the notes in the trash. More names than there are is right here: one
/// too many keeps a file, one too few loses it.
library;

import 'package:niman/src/attachments/unused/unicode_forms.dart';
import 'package:niman/src/core/percent.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/property_links.dart';
import 'package:niman/src/markdown/inline/inline_scanners.dart';
import 'package:niman/src/markdown/note_references.dart';
import 'package:niman/src/search/tokens/cjk_bigrams.dart';
import 'package:niman/src/search/tokens/unicode61_tokens.dart';

/// The names the links of the Markdown [text] have, its embeds, its pictures
/// and the files in its properties: each may leave the extension out. The
/// index's own readers are asked, and [namesLinkedIn] for what they leave.
Set<String> namesUsedIn(String text) {
  final references = noteReferencesOf(text);
  return {
    for (final link in references.links.followedBy(references.embeds))
      ..._namesOf(linkTargetOf(link) ?? ''),
    for (final image in references.images) ..._namesOf(image),
    for (final file in propertyLinksOf(text)) ..._namesOf(file.target),
    ...namesLinkedIn(text),
  };
}

/// The names what looks like a link in [text] has, wherever it is — in a
/// piece of code, in a page of the web: the media, the anchors and the links
/// the index has no edge for.
Set<String> namesLinkedIn(String text) => {
  for (final match in _wiki.allMatches(text))
    ..._namesOf(match[1]!.split('|').first.replaceFirst(RegExp(r'\\$'), '')),
  for (final match in _destination.allMatches(text))
    ..._namesOf(match[1] ?? match[2]!),
  for (final match in _attribute.allMatches(text))
    ..._namesInAttribute(entitiesRead(match[1] ?? match[2] ?? match[3] ?? '')),
};

Iterable<String> _namesInAttribute(String value) sync* {
  yield* _namesOf(value);
  // `srcset` has several, each with its size.
  if (!value.contains(',')) return;
  for (final one in value.split(',')) {
    yield* _namesOf(one.trim().split(RegExp(r'\s')).first);
  }
}

/// The names with an extension written anywhere in [text], as they are or
/// escaped. Where a name starts is not known — `see my photo.png` has three —
/// so each word before the extension starts one.
Set<String> namesWrittenIn(String text) {
  final names = <String>{};
  for (final read in {text, percentDecoded(text), entitiesRead(text)}) {
    for (final match in _extension.allMatches(read)) {
      var from = match.start;
      while (from > 0 &&
          match.start - from < _longestName &&
          !endsName(read[from - 1])) {
        from--;
      }
      for (var at = from; at < match.start; at++) {
        if (at > from && isInsideWord(read, at)) continue;
        names.addAll(_lookups(read.substring(at, match.end).trimLeft()));
      }
    }
  }
  return names;
}

/// The names with an extension in the strings of [json], keys included.
Set<String> namesInJson(Object? json) => switch (json) {
  final String text => {
    ...namesWrittenIn(text),
    if (text.length <= _longestPath) ..._namesOf(text),
  },
  final List<Object?> list => {for (final one in list) ...namesInJson(one)},
  final Map<Object?, Object?> map => {
    for (final MapEntry(:key, :value) in map.entries) ...[
      ...namesInJson(key),
      ...namesInJson(value),
    ],
  },
  _ => const {},
};

/// The longest name a file system takes, about.
const int _longestName = 255;

const int _longestPath = 4096;

/// Whether no name of a file goes on past [character]: what Windows allows in
/// none, and the slashes.
bool endsName(String character) => '\n\r\t/\\:*?"<>|'.contains(character);

/// Whether a word of [text] is cut at [at]: no name begins or ends there. An
/// ideogram is a word by itself, nothing parting it from the next.
bool isInsideWord(String text, int at) {
  if (at <= 0 || at >= text.length) return false;
  final before = text.codeUnitAt(at - 1);
  final here = text.codeUnitAt(at);
  return isInWord(before) &&
      isInWord(here) &&
      !isCjkRune(before) &&
      !isCjkRune(here);
}

/// Whether [unit] is of a word, as the index parts them.
bool isInWord(int unit) =>
    (unit >= 0x30 && unit <= 0x39) ||
    (unit >= 0x41 && unit <= 0x5A) ||
    (unit >= 0x61 && unit <= 0x7A) ||
    (unit > 0x7F && (unit & 0xF800) != 0xD800 && isTokenRune(unit));

final RegExp _extension = RegExp(r'\.[A-Za-z0-9]{1,16}(?![A-Za-z0-9])');

final RegExp _wiki = RegExp(r'\[\[([^\[\]\n]+)\]\]');

/// Where a Markdown link goes, or a link definition.
final RegExp _destination = RegExp(
  r'\](?:\(|:)[ \t]*(?:<([^>\n]+)>|([^\s<][^\n)]*))',
);

final RegExp _attribute = RegExp(
  r'''\b(?:src|href|poster|data|srcset|data-src)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'>]+))''',
  caseSensitive: false,
);

/// The files [target] can name: its last part, with and without what follows
/// a `#` or a `?`, as written and percent-decoded. None for an address.
Set<String> _namesOf(String target) {
  final trimmed = target.trim();
  if (_address.hasMatch(trimmed)) return const {};
  final names = <String>{};
  for (final read in {trimmed, percentDecoded(trimmed)}) {
    for (final path in {read, read.split('#').first, read.split('?').first}) {
      final name = path.replaceAll(r'\', '/').split('/').last.trim();
      if (name.length <= _longestName) names.addAll(_lookups(name));
    }
  }
  return names;
}

final RegExp _address = RegExp(
  '^(?:https?|ftp|mailto|tel|data):',
  caseSensitive: false,
);

/// The values of the properties of [text] that can be the name of a file
/// without its extension.
Set<String> propertyValuesIn(String text) {
  final block = frontmatterBlock(text);
  if (block == null) return const {};
  final fields = readFrontmatterBlock(block.text).frontmatter.fields;
  return {
    for (final MapEntry(:key, :value) in fields.entries)
      if (!_naming.contains(key))
        for (final one in value)
          if (one.length <= _longestName) ..._lookups(one.split('/').last),
  };
}

/// The properties whose values are names of the note, never files, as
/// `property_links.dart` has them.
const Set<String> _naming = {'title', 'aliases', 'tags'};

/// [name] as the index keeps the names of files: lowercase, and in both of the
/// forms Unicode has for it.
Set<String> _lookups(String name) {
  final lower = name.toLowerCase();
  return lower.isEmpty ? const {} : {lower, composed(lower), decomposed(lower)};
}

/// [text] with its character references (`&amp;`) read.
String entitiesRead(String text) {
  if (!text.contains('&')) return text;
  final out = StringBuffer();
  var at = 0;
  while (true) {
    final next = text.indexOf('&', at);
    if (next == -1) break;
    out.write(text.substring(at, next));
    final entity = InlineScanners.entity(text, next);
    out.write(entity?.$1 ?? '&');
    at = entity?.$2 ?? next + 1;
  }
  out.write(text.substring(at));
  return out.toString();
}
