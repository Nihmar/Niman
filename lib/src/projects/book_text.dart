/// The book a Manuscript is (#1594): its scenes in its order, made one text.
///
/// What *Read* shows and what *Convert* writes is this text, so the two are the
/// same by construction. A `#` is a part, a `##` a chapter, and the scenes of a
/// chapter are set apart by a break. A scene comes without its properties and
/// with what would clash in one text made its own: its headings go under the
/// chapter's, its footnotes and its reference links have labels no other scene
/// has, a fence it leaves
/// open is closed, and a link written against its folder is written against
/// the book's.
library;

import 'dart:io';

import 'package:niman/src/core/percent.dart';
import 'package:niman/src/editor/code_fence.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/links/html_images.dart';
import 'package:niman/src/links/link_definitions.dart';
import 'package:niman/src/links/link_retarget.dart' show hrefFrom;
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/templates/insertion.dart' show insertableText;
import 'package:path/path.dart' as p;

/// What stands between two scenes of a chapter.
const String sceneBreak = '* * *';

/// One piece of a book: a heading as it is written, or a scene, the note at
/// the library-relative `scene`.
typedef BookPiece = ({String? heading, String? scene, String title});

/// What a book is made from.
///
/// `at` is the library-relative note its links are written against, `front` the
/// frontmatter it opens with ('' for none), and `titles` says whether a scene
/// opens with the name of its note.
typedef BookJob = ({
  String root,
  String at,
  String front,
  List<BookPiece> pieces,
  bool titles,
});

/// Reads the scenes of [job] and makes them one text. It reads files: call it
/// off the UI isolate. A scene that cannot be read is left out.
String bookTextOf(BookJob job) {
  final out = StringBuffer(job.front);
  var after = false;
  var number = 0;
  for (final piece in job.pieces) {
    if (piece.heading case final heading?) {
      if (out.isNotEmpty) out.write('\n');
      out.write('$heading\n');
      after = false;
      continue;
    }
    final String text;
    try {
      text = ExportTreePages.readNote(
        p.joinAll([job.root, ...piece.scene!.split('/')]),
      );
    } on FileSystemException {
      continue;
    }
    final scene = sceneInBook(
      insertableText(text),
      number: ++number,
      under: job.titles ? 3 : 2,
      rebase: (href) => _rebased(href, piece.scene!, job),
    );
    if (scene.isEmpty && !job.titles) continue;
    if (after) out.write('\n$sceneBreak\n');
    after = true;
    if (job.titles) out.write('\n### ${piece.title}\n');
    if (scene.isNotEmpty) out.write('\n$scene\n');
  }
  return out.toString();
}

/// The text [body] of a scene as it stands in the book: the [number]th scene,
/// whose headings go under level [under]. [rebase] answers a file's href
/// written for the book, or null for one to leave as it is.
String sceneInBook(
  String body, {
  required int number,
  required int under,
  required String? Function(String href) rebase,
}) {
  final out = <String>[];
  CodeFence? fence;
  final text = _linksRebased(body.trimRight(), rebase);
  final indented = _indentedCode(text);
  final labels = {
    for (final link in linkDefinitionsOf(text)) _labelKey(link.text),
  };
  for (final (at, line) in text.split('\n').indexed) {
    if (indented.contains(at)) {
      out.add(line);
      continue;
    }
    if (fence != null) {
      if (CodeFence.closes(line, fence)) fence = null;
      out.add(line);
      continue;
    }
    fence = CodeFence.openedBy(line);
    if (fence != null) {
      out.add(line);
      continue;
    }
    if (_underline.firstMatch(line) case final mark?
        when out.isNotEmpty && _paragraph.hasMatch(out.last)) {
      // A title told by the line under it: written with its number signs.
      out.last = _heading(mark[1]!.startsWith('=') ? 1 : 2, out.last, under);
      continue;
    }
    final heading = _atx.firstMatch(line);
    out.add(
      (heading == null
              ? line
              : _heading(heading[1]!.length, heading[2]!, under))
          .replaceAllMapped(_marks, (mark) => _numbered(mark, number, labels)),
    );
  }
  if (fence case final open?) {
    out.add(String.fromCharCode(open.char) * open.len);
  }
  return out.join('\n');
}

String _heading(int level, String text, int under) =>
    '${'#' * (level + under).clamp(1, 6)} ${text.trim()}';

final RegExp _atx = RegExp(r'^ {0,3}(#{1,6})[ \t]+(.*)$');
final RegExp _underline = RegExp(r'^ {0,3}(=+|-+)[ \t]*$');

/// A line a `---` under it makes a title of: text, and no list, quote, table,
/// heading or rule.
final RegExp _paragraph = RegExp(r'^ {0,3}(?![-*+>|#=]|\d+[.)][ \t])\S');

/// What is told apart in a line. A character written as itself, code, a wiki
/// link and the address of a link stay as they are; the groups named are a
/// footnote's label, the one of a definition, the one after a link's text and
/// the one that is the text too.
///
/// ponytail: a line at a time, so code that runs over two lines is not told.
final RegExp _marks = RegExp(
  r'\\.|(?<!`)(`+)(?!`).*?(?<!`)\1(?!`)|\[\[.*?\]\]'
  r'|\]\((?:[^()]|\([^()]*\))*\)'
  r'|\[\^(?<note>[^\]\s]+)\]'
  r'|(?<=^ {0,3})\[(?<defined>[^\[\]]+)\]:'
  r'|\]\[(?<after>[^\[\]]+)\]'
  r'|\[(?<alone>[^\[\]]+)\](?:\[\]|(?![\[(]))',
);

/// [match] with its label made the [number]th scene's: a footnote's always, and
/// a reference's when the scene defines it, as one of [labels].
String _numbered(Match match, int number, Set<String> labels) {
  final mark = match as RegExpMatch;
  if (mark.namedGroup('note') case final note?) return '[^$number-$note]';
  String? its(String group) => switch (mark.namedGroup(group)) {
    final label? when labels.contains(_labelKey(label)) => '$number-$label',
    _ => null,
  };
  if (its('defined') case final label?) return '[$label]:';
  if (its('after') case final label?) return '][$label]';
  // What is read stays, and the label goes after it.
  if (its('alone') case final label?) {
    return '[${mark.namedGroup('alone')}][$label]';
  }
  return mark[0]!;
}

/// [label] as two that are the same are told.
String _labelKey(String label) =>
    label.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

/// The lines of [text] that are code for being indented.
Set<int> _indentedCode(String text) => {
  for (final block in BlockScanner(SourceBuffer.fromText(text)).index.blocks)
    if (block.kind == BlockKind.indentedCode)
      for (var line = block.startLine; line < block.endLine; line++) line,
};

String _linksRebased(String text, String? Function(String href) rebase) {
  final edits = <(int, int, String)>[];
  for (final link in [
    ...parseLinks(text, includeEmbeds: true),
    ...linkDefinitionsOf(text),
  ]) {
    if (link case MarkdownLink(
      hrefSpan: (final start, final end),
      :final href,
    )) {
      if (rebase(href) case final next?) edits.add((start, end, next));
    }
  }
  for (final image in htmlImagesOf(text)) {
    if (rebase(image.src) case final next?) {
      edits.add((image.start, image.end, image.withSrc(next)));
    }
  }
  edits.sort((a, b) => b.$1.compareTo(a.$1));
  var out = text;
  for (final (start, end, next) in edits) {
    out = out.replaceRange(start, end, next);
  }
  return out;
}

/// [href], in the scene at [scene], written against the book's note; null for
/// one that names no file beside the scene: a web address, a path from the
/// library's root, a note found by its name.
String? _rebased(String href, String scene, BookJob job) {
  final folder = p.posix.dirname(scene);
  if (folder == p.posix.dirname(job.at)) return null;
  final cut = href.indexOf('#');
  final path = cut < 0 ? href : href.substring(0, cut);
  if (path.isEmpty || path.startsWith('/') || path.contains(':')) return null;
  final file = p.posix.normalize(p.posix.join(folder, percentDecoded(path)));
  if (file.startsWith('..')) return null;
  if (!File(p.joinAll([job.root, ...file.split('/')])).existsSync()) {
    return null;
  }
  return '${hrefFrom(file, note: job.at)}${cut < 0 ? '' : href.substring(cut)}';
}
