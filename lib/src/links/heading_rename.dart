/// Following a renamed heading in the links that point at it (#1460).
///
/// `[[Note#Heading]]` and `[](note.md#heading)` name a heading by its text;
/// changing the text leaves them pointing at nothing. This finds the
/// headings whose text changed between two outlines of a note
/// ([headingRenames]) and rewrites the links in another note's text that
/// named them ([rewriteHeadingLinks]): no index, no I/O. The caller asks the index for
/// the notes that link to the renamed one, and the resolver which of their
/// links name it.
///
/// The rules:
///
/// * **A rename is a heading whose text changed in place.** The outlines
///   are compared after the headings they share at both ends; what is left in
///   the middle is a rename when it has as many headings on each side, each
///   pair of one level. A heading added or removed, or moved, is no rename.
///   A text whose slug is the same still matches its links, and is left.
/// * **A link follows the heading it resolved to**, by the note's old
///   outline: a link `A#B` follows when `B`, or the `A` above it, is the
///   renamed heading, and only that level is rewritten.
/// * **The form is kept**: a wikilink's target and alias, an embed's `!`, a
///   Markdown link's text and title, and a heading written as a slug is
///   written as the slug of the new text.
/// * **A link in a property** (`place: "[[Ports#Cinder]]"`, #1588) follows
///   as one in the text does, in the quotes it has.
library;

import 'package:niman/src/core/files.dart' show isMarkdownNote;
import 'package:niman/src/core/percent.dart';
import 'package:niman/src/core/text_work.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/links/anchor.dart';
import 'package:niman/src/links/link_definitions.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart';
import 'package:niman/src/links/slug.dart';

/// A heading whose text changed: the heading at `index` of the old outline
/// was `from` and is `to`.
typedef HeadingRename = ({int index, String from, String to});

/// The headings of [before] that were renamed in [after]; none when the
/// outlines differ by anything else.
List<HeadingRename> headingRenames(
  List<OutlineEntry> before,
  List<OutlineEntry> after,
) {
  bool same(OutlineEntry a, OutlineEntry b) =>
      a.level == b.level && a.text == b.text;
  final most = before.length < after.length ? before.length : after.length;
  var head = 0;
  while (head < most && same(before[head], after[head])) {
    head++;
  }
  var tail = 0;
  while (tail < most - head &&
      same(before[before.length - 1 - tail], after[after.length - 1 - tail])) {
    tail++;
  }
  final oldMiddle = before.length - tail - head;
  final newMiddle = after.length - tail - head;
  if (oldMiddle != newMiddle || oldMiddle == 0) return const [];
  final renames = <HeadingRename>[];
  for (var i = head; i < head + oldMiddle; i++) {
    final old = before[i];
    final now = after[i];
    if (old.level != now.level) return const [];
    // The same slug is the same link: nothing to follow.
    if (headingSlug(old.text) == headingSlug(now.text)) continue;
    renames.add((index: i, from: old.text, to: now.text));
  }
  return renames;
}

/// [rewriteHeadingLinks] of a note of any length: off the UI isolate for a
/// long one.
Future<String?> headingLinksRewritten(
  String text, {
  required List<OutlineEntry> outline,
  required List<HeadingRename> renames,
  required Set<(String, bool)> resolved,
  required bool self,
}) => overText(
  text.length,
  () => rewriteHeadingLinks(
    text,
    outline: outline,
    renames: renames,
    resolved: resolved,
    self: self,
  ),
);

/// [text], the text of a note that links to the renamed one, with the
/// heading links that named a renamed heading rewritten; null when none did.
///
/// [outline] is the renamed note's outline before the rename, [renames] what
/// changed in it. [resolved] tells which of the links in [text] name the
/// renamed note — the links the resolver took to it, by target text and form
/// (a wiki target, or a Markdown href: `true`) — and [self] that [text] is
/// the renamed note's own, whose `[[#Heading]]` and `[](#heading)` name it.
String? rewriteHeadingLinks(
  String text, {
  required List<OutlineEntry> outline,
  required List<HeadingRename> renames,
  required Set<(String, bool)> resolved,
  required bool self,
}) {
  final renamed = {for (final r in renames) r.index: r.to};
  final replacements = <(int, int, String)>[];
  // What [link] is replaced by and where, null when it stays: the whole of a
  // wikilink, the destination of a Markdown link, whose label and title stay
  // as written.
  (int, int, String)? followed(ParsedLink link) {
    switch (link) {
      case WikiLink(:final start, :final end, :final ref, :final embed):
        if (ref.heading == null) return null;
        final names = ref.target.isEmpty
            ? self
            : resolved.contains((ref.target, false));
        if (!names) return null;
        final fragment = _renamedFragment(ref.heading!, outline, renamed);
        if (fragment == null) return null;
        return (
          start,
          end,
          '${embed ? '!' : ''}[[${ref.target}#$fragment${ref.aliasSuffix}]]',
        );
      case MarkdownLink(
        :final href,
        :final angled,
        hrefSpan: (final start, final end),
      ):
        final next = _hrefFollowing(href, outline, renamed, resolved, self);
        return next == null ? null : (start, end, angled ? '<$next>' : next);
      case MarkdownLink():
        return null;
    }
  }

  for (final link in parseLinks(text, includeEmbeds: true)) {
    if (followed(link) case final replacement?) replacements.add(replacement);
  }
  for (final property in propertyLinksOf(text)) {
    final link = property.link;
    if (link == null || property.kind.filesOnly) continue;
    if (followed(link) case (final start, final end, final written)?) {
      replacements.add((
        property.start,
        property.end,
        property.rewritten(property.text.replaceRange(start, end, written)),
      ));
    }
  }
  // A definition's destination is what `[text][label]` names (#972): only
  // the destination is replaced, the label and the title stay.
  for (final definition in linkDefinitionsOf(text)) {
    final next = _hrefFollowing(
      definition.href,
      outline,
      renamed,
      resolved,
      self,
    );
    if (next == null) continue;
    replacements.add((
      definition.start,
      definition.end,
      definition.angled ? '<$next>' : next,
    ));
  }
  if (replacements.isEmpty) return null;
  replacements.sort((a, b) => a.$1.compareTo(b.$1));
  final buffer = StringBuffer();
  var cursor = 0;
  for (final (start, end, replacement) in replacements) {
    buffer
      ..write(text.substring(cursor, start))
      ..write(replacement);
    cursor = end;
  }
  buffer.write(text.substring(cursor));
  return buffer.toString();
}

/// The [fragment] of a link written as plain text — the `subpath` of a
/// whiteboard's card without its `#` (#1612) — written anew when it named a
/// renamed heading; null when it did not. [outline] and [renames] are as for
/// [rewriteHeadingLinks], and the fragment is read as a link's is.
String? renamedHeadingFragment(
  String fragment, {
  required List<OutlineEntry> outline,
  required List<HeadingRename> renames,
}) => _renamedFragment(fragment, outline, {
  for (final r in renames) r.index: r.to,
}, plain: true);

/// The Markdown [href] written to follow a renamed heading, or null when it
/// names none.
String? _hrefFollowing(
  String href,
  List<OutlineEntry> outline,
  Map<int, String> renamed,
  Set<(String, bool)> resolved,
  bool self,
) {
  final hash = href.indexOf('#');
  if (hash < 0) return null;
  final local = href.trim().startsWith('#');
  if (!(local ? self : resolved.contains((href, true)))) return null;
  final path = href.substring(0, hash);
  // Only a note has headings: a place in a PDF or a book is not one.
  if (!local && !isMarkdownNote(percentDecoded(path))) return null;
  final written = href.substring(hash + 1);
  final fragment = _renamedFragment(
    percentDecoded(written),
    outline,
    renamed,
    markdown: written,
  );
  return fragment == null ? null : '$path#$fragment';
}

/// The fragment [heading] written anew, with the level that named a renamed
/// heading changed; null when none did, or the new text cannot be written
/// in a link.
///
/// [markdown] is the fragment as a Markdown href wrote it, to write the new
/// text in the same form: the slug of it when that is what was written,
/// percent-encoded otherwise. [plain] says no link's brackets are around it.
String? _renamedFragment(
  String heading,
  List<OutlineEntry> outline,
  Map<int, String> renamed, {
  String? markdown,
  bool plain = false,
}) {
  final anchor = parseAnchor(heading);
  if (anchor is! HeadingAnchor) return null;
  final path = anchor.path;
  final chain = _chain(outline, [for (final level in path) headingSlug(level)]);
  List<String> levels;
  if (chain != null) {
    if (!chain.any(renamed.containsKey)) return null;
    levels = [...path];
    for (var i = 0; i < chain.length; i++) {
      final to = renamed[chain[i]];
      if (to != null) levels[i] = to;
    }
  } else if (path.length > 1) {
    // A `#` in the heading's own text: the whole fragment is one level.
    final whole = _chain(outline, [headingSlug(anchor.whole)]);
    final to = whole == null ? null : renamed[whole.single];
    if (to == null) return null;
    levels = [to];
  } else {
    return null;
  }
  // A level that would read as two, or end the link, is not written.
  if (!plain &&
      levels.any(
        (l) => l.contains('|') || l.contains('[') || l.contains(']'),
      )) {
    return null;
  }
  if (markdown == null) {
    if (levels.length > 1 && levels.any((l) => l.contains('#'))) return null;
    return levels.join('#');
  }
  final text = levels.join('#');
  final oldSlug = headingSlug(anchor.whole);
  if (markdown == oldSlug) {
    return headingSlug(text);
  }
  return Uri.encodeComponent(text);
}

/// The outline indices of the headings [slugs] names, one per level, found
/// as the jump finds them ([headingLineOf]); null when none does.
List<int>? _chain(List<OutlineEntry> outline, List<String> slugs) =>
    _find(outline, slugs, 0, 0, outline.length);

List<int>? _find(
  List<OutlineEntry> outline,
  List<String> slugs,
  int depth,
  int from,
  int to,
) {
  for (var at = from; at < to; at++) {
    final entry = outline[at];
    if (headingSlug(entry.text) != slugs[depth]) continue;
    if (depth == slugs.length - 1) return [at];
    var end = at + 1;
    while (end < to && outline[end].level > entry.level) {
      end++;
    }
    final inside = _find(outline, slugs, depth + 1, at + 1, end);
    if (inside != null) return [at, ...inside];
  }
  return null;
}
