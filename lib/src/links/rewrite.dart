/// Rewriting the links that point at a note or folder that moved (#507).
///
/// One note's text in, the same text with those links retargeted; no index,
/// no I/O. The caller finds the notes to feed it through the index's
/// `note_links` edges (never a scan) and writes the changed ones back
/// through the writer, the normal save path.
///
/// The rules, and the settlements behind them:
///
/// * **A wikilink by name** (`[[Note]]`) follows a *rename* — the stem is
///   the one thing that changed — and is left alone by a move: a bare name
///   is found wherever the note sits, so moving it changes nothing.
/// * **A wikilink by path** (`[[Docs/Note]]`) follows both: the old path is
///   recognized whether it is written whole or as the tail the resolver
///   matches anywhere, and is replaced by the new path in the same form.
/// * **A Markdown href** keeps the form it was written in: a path beside the
///   linking note or one that walks (`../assets/pic.png`) stays relative to
///   the note, a rooted one (`/Docs/x.md`) stays rooted, and a
///   library-relative one stays library-relative — so the note still reads
///   right in any other Markdown tool, not only here.
/// * **A tail that still matches is left alone**: a link written by the end
///   of a path (`[[sub/Note]]`, `[x](Note.md)`) that the new path still ends
///   with finds the note as it did, and is not lengthened into a full path.
/// * **An embed** (`![[…]]` or `![…](…)`) follows the same rules as the link
///   it is, its `!` kept (#507): attachments are cited this way, and a moved
///   attachments folder must carry them.
/// * **Only a link that named a moved file follows** (#919): the caller asks
///   the index, before the move, which links of the note resolved to one
///   ([MovedLinks]), because a name or the tail of a path also fits another
///   note that shares it. Each follows the file it resolved to.
/// * **A link reference definition** (`[label]: path.md`, #972) is the href of
///   every `[text][label]` that uses it: its destination follows as an inline
///   link's does, its label and title untouched.
/// * **A picture in HTML** (`<img src>`) and **a file named in a property**
///   (`cover: assets/dune.jpg`) are uses of a file, not links (#1579): they
///   follow a file that is not a note and keep the quotes and the brackets
///   they were written with. A path is read as a Markdown href is; a
///   `[[…]]` in a property is the wikilink it looks like.
/// * **A link to a note in a property** (`place: "[[Port Cinder]]"`, #1588)
///   follows as one in the text does, in the quotes it has, or without them
///   while YAML still reads it.
/// * **A file that gives way to an identical one** (#1582, [StandIn]) is no
///   move: both are there. Its links are written so that they mean the one
///   kept while the other still stands: a bare name or a tail both have
///   becomes the whole path.
/// * A `#fragment` and a `|alias` are carried through untouched; only the
///   target is rewritten.
library;

import 'package:niman/src/core/text_work.dart';
import 'package:niman/src/links/html_images.dart';
import 'package:niman/src/links/link_definitions.dart';
import 'package:niman/src/links/link_moves.dart';
import 'package:niman/src/links/link_retarget.dart';
import 'package:niman/src/links/moved_links.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_links.dart';

export 'package:niman/src/links/link_retarget.dart' show StandIn, hrefFrom;

/// [rewriteMovedLinks] of a note of any length: off the UI isolate for a long
/// one, unless so much moved that handing it over is the longer work.
Future<String> movedLinksRewritten(
  String source, {
  required String? from,
  required LinkMoves moves,
  required String? at,
  required String? renamedFrom,
  required String? renamedTo,
  required MovedLinks? resolved,
}) => overText(
  moves.length > _movesHandedOver ? 0 : source.length,
  () => rewriteMovedLinks(
    source,
    from: from,
    moves: moves,
    at: at,
    renamedFrom: renamedFrom,
    renamedTo: renamedTo,
    resolved: resolved,
  ),
);

const int _movesHandedOver = 10000;

/// The links of [source] retargeted for a move.
///
/// [moves] holds every file that moved ([LinkMoves]). [from] is the linking
/// note's own library-relative path *before* the move — what its links were
/// written against — or null when unknown; [at] is where it is now, when it
/// moved too (a note inside a renamed folder), and [from] otherwise.
/// [renamedFrom] / [renamedTo] are the old and new base names of a renamed
/// *file* (`Old.md` -> `New.md`), for the bare-name wikilinks; null for a
/// move, or a folder, whose members keep their names.
///
/// [resolved] says which links of [source] resolved to a moved file, and to
/// which ([MovedLinks.of], asked before the move): only those are followed,
/// each to the file it named, so a link that looks like a moved file by its
/// name or the tail of its path but named another note is left alone (#919).
/// Null knows nothing of the index: every link that names a moved file by
/// its text is followed — a rewrite of the text alone.
///
/// [standIn], when no file moved and [moves] says which one stands in for
/// which, is how a bare name is written; it needs [resolved].
///
/// Answers [source] itself when no link moved, so a caller can compare for
/// equality and skip the write.
String rewriteMovedLinks(
  String source, {
  required String? from,
  required LinkMoves moves,
  String? at,
  String? renamedFrom,
  String? renamedTo,
  MovedLinks? resolved,
  StandIn? standIn,
}) {
  assert(
    standIn == null || resolved != null,
    'a file standing in for another needs what each link resolved to',
  );
  if (moves.isEmpty) return source;
  final retarget = LinkRetarget(
    moves: moves,
    from: from,
    here: at ?? from,
    renamedFrom: renamedFrom,
    renamedTo: renamedTo,
    resolved: resolved,
    standIn: standIn,
  );
  final replacements = <(int, int, String)>[];
  for (final link in [
    ...parseLinks(source, includeEmbeds: true),
    ...linkDefinitionsOf(source),
  ]) {
    switch (link) {
      case WikiLink():
        final text = retarget.wikiLink(link);
        if (text != null) replacements.add((link.start, link.end, text));
      case MarkdownLink(hrefSpan: (final start, final end)):
        // Only the destination: the title stays as written, and the label,
        // which can hold a picture that moved too.
        final text = retarget.destination(link);
        if (text != null) replacements.add((start, end, text));
      case MarkdownLink():
        break;
    }
  }
  // What only a file can be named by: nothing to look for when notes moved.
  final files = moves.files.isEmpty ? null : retarget.forFiles();
  for (final property in propertyLinksOf(source)) {
    final value = (property.kind.filesOnly ? files : retarget)?.property(
      property,
    );
    if (value != null) {
      replacements.add((
        property.start,
        property.end,
        property.rewritten(value),
      ));
    }
  }
  if (files != null) {
    for (final image in htmlImagesOf(source)) {
      final src = files.href(image.src, typed: image.typed);
      if (src != null) {
        replacements.add((image.start, image.end, image.withSrc(src)));
      }
    }
  }
  if (replacements.isEmpty) return source;
  // Each kind was looked for on its own; the text is cut in order.
  replacements.sort((a, b) => a.$1.compareTo(b.$1));
  final buffer = StringBuffer();
  var cursor = 0;
  for (final (start, end, text) in replacements) {
    buffer
      ..write(source.substring(cursor, start))
      ..write(text);
    cursor = end;
  }
  buffer.write(source.substring(cursor));
  return buffer.toString();
}
