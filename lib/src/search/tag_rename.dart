/// Renaming a tag in a note's text (#1459).
///
/// One note's text in, the same text with the tag renamed — in the
/// frontmatter's `tags:` and in every inline `#tag` — and with every other
/// character untouched; no index, no I/O. The caller finds the notes to feed
/// it through the index (`TagSource.pathsUnderTag`, never a scan) and writes
/// the changed ones back through the library's write path.
///
/// A rename is a merge when the new name is a tag already: the notes of the
/// two simply carry the same tag after it, and a note that had both carries
/// it twice, which the index counts once.
library;

import 'dart:isolate';

import 'package:niman/src/frontmatter/parser.dart' show normalizeTag;
import 'package:niman/src/frontmatter/tag_rename.dart';
import 'package:niman/src/markdown/tag_spans.dart';

/// The characters a tag name is made of, as the editor's `#tag` reads one.
final RegExp _tagName = RegExp(
  r'^[\p{L}\p{N}_-]+(/[\p{L}\p{N}_-]+)*$',
  unicode: true,
);

/// The tag [raw] names, normalized ([normalizeTag]), or null when no tag is
/// written that way: empty, or with a character a `#tag` is not made of, or
/// an empty part (`a//b`, `/a`).
String? validTagName(String raw) {
  final name = normalizeTag(raw);
  return _tagName.hasMatch(name) ? name : null;
}

/// [text] with the tag [from], and the tags nested under it, renamed to
/// [to]; null when the note has none of them (so a caller can skip the
/// write).
///
/// [from] and [to] are normalized names ([validTagName]). A nested tag keeps
/// what follows [from] as it was written: renaming `work` to `job` takes
/// `#Work/Plans` to `#job/Plans`.
String? renameTagInText(String text, String from, String to) {
  final edits = [
    ...frontmatterTagEdits(text, from, to),
    for (final span in inlineTagSpansOf(text))
      if (_under(span.name, from))
        (
          start: span.start,
          end: span.end,
          text: '#$to${span.name.substring(from.length)}',
        ),
  ];
  if (edits.isEmpty) return null;
  edits.sort((a, b) => a.start.compareTo(b.start));
  final buffer = StringBuffer();
  var cursor = 0;
  for (final edit in edits) {
    buffer
      ..write(text.substring(cursor, edit.start))
      ..write(edit.text);
    cursor = edit.end;
  }
  buffer.write(text.substring(cursor));
  final renamed = buffer.toString();
  return renamed == text ? null : renamed;
}

/// Whether [name], as written, is [tag] or a tag nested under it.
bool _under(String name, String tag) {
  final folded = name.toLowerCase();
  return folded == tag || folded.startsWith('$tag/');
}

/// [renameTagInText] on a background isolate: parsing a note is work the UI
/// isolate does not do (#1459).
Future<String?> renameTagInTextOffIsolate(
  String text,
  String from,
  String to,
) => Isolate.run(() => renameTagInText(text, from, to));
