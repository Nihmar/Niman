/// One annotation of a PDF or a book (#284), as its companion note holds
/// it: a heading naming the place, the passage quoted with a link back to
/// it, and what the reader said.
///
/// ```markdown
/// ## Dune, p. 34
///
/// > The passage, as the file has it.
/// > — [[Books/Dune.pdf#page=34&chars=120-180|Dune, p. 34]]
///
/// The comment.
/// ```
///
/// The heading makes the note's outline a list of its annotations; the
/// link is the way back to the file, and what marks the file where it was
/// annotated (#285); the quote is also what finds the place again if the
/// file changed. A place with nothing to quote — a page of a scanned PDF —
/// has the link on a line of its own.
///
/// A highlight (#626) is an annotation with a colour and nothing to say:
/// the passage and its link alone, no heading, the colour in the link —
///
/// ```markdown
/// > The passage, as the file has it.
/// > — [[Books/Dune.pdf#page=34&chars=120-180&highlight=green|Dune, p. 34]]
/// ```
///
/// A bookmark (#1573) is written as a highlight is, its place marked and
/// nothing said: the paragraph's first words and a link whose label is the
/// bookmark's name —
///
/// ```markdown
/// > Marta counted the crates one by one. One was
/// > — [[Books/Isle.epub#chapter=ch2.xhtml&line=4&chars=0-44&bookmark=1|Charts]]
/// ```
///
/// An annotation of a comic (#1420) may carry a picture, the page or the area
/// of it that was annotated, which the note embeds above the link back, as
/// any attachment is embedded (`attachmentEmbed`): by its library-relative
/// path for a wikilink, by a path from the note's folder for a Markdown link.
///
/// ```markdown
/// ## Page 12
///
/// ![[Attachments/Saga - p12 - 4f3a.jpg]]
///
/// [[Comics/Saga.cbz#page=12&area=52,27,96,50|Page 12]]
/// ```
library;

import 'package:meta/meta.dart';
import 'package:niman/src/annotations/annotation_picture.dart';
import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/links/place_link.dart';
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/markdown/text_escape.dart';
import 'package:niman/src/reading/book_location.dart';

/// What the reader annotated, and what they said.
@immutable
final class Annotation {
  /// The annotation of [place] in the file at library-relative [path].
  const new({
    required this.path,
    required this.place,
    required this.label,
    this.quote = '',
    this.comment = '',
    this.highlight,
    this.bookmark = false,
    this.picture,
  });

  /// The annotated file, library-relative.
  final String path;

  /// Where in it.
  final BookLocation place;

  /// What names the place: `Dune, p. 34`, `Dune, Chapter 5`.
  final String label;

  /// The passage, as the file has it; empty when there is none.
  final String quote;

  /// What the reader said; may be empty.
  final String comment;

  /// The colour of a highlight; null for an annotation.
  final HighlightColour? highlight;

  /// Whether it is a bookmark, named [label] (#1573).
  final bool bookmark;

  /// The picture of a comic's page or area; null for none. The note embeds
  /// it once it is stored (`AnnotationPicture.path`).
  final AnnotationPicture? picture;

  /// The annotation of this place, saying [comment]: a highlight
  /// annotated is a highlight no more.
  Annotation withComment(String comment) => Annotation(
    path: path,
    place: place,
    label: label,
    quote: quote,
    comment: comment,
    picture: picture,
  );

  /// This annotation with [picture], stored; or with none, when it could not
  /// be.
  Annotation withPicture(AnnotationPicture? picture) => Annotation(
    path: path,
    place: place,
    label: label,
    quote: quote,
    comment: comment,
    picture: picture,
  );

  /// This place highlighted in [colour].
  Annotation highlighted(HighlightColour colour) => Annotation(
    path: path,
    place: place,
    label: label,
    quote: quote,
    highlight: colour,
  );

  /// The annotation as its note holds it, links written as [linkType]
  /// says, ending in a newline. The `— ` line back is the shape
  /// `annotationLinksIn` reads and the tidying keeps on a line of its own
  /// (#1183). The picture's embed is written for the note at library-relative
  /// [note] (a Markdown link is written from its folder); with none, from
  /// the library's root, as the editor writes an embed in a note with no path.
  String toMarkdown({required LinkType linkType, String note = ''}) {
    final link = placeLink(
      path: path,
      place: place,
      label: label,
      linkType: linkType,
      highlight: highlight,
      bookmark: bookmark,
    );
    final passage = quote.replaceAll(_blank, ' ').trim();
    if (highlight != null || bookmark) {
      return passage.isEmpty
          ? '> — $link\n'
          : '> ${escapeMarkdownText(passage)}\n> — $link\n';
    }
    final out = StringBuffer('## ${_oneLine(label)}\n\n');
    final embed = picture?.embed(linkType, note: note);
    if (embed != null) out.write('$embed\n\n');
    if (passage.isEmpty) {
      out.write('$link\n');
    } else {
      out
        ..write('> ${escapeMarkdownText(passage)}\n')
        ..write('> — $link\n');
    }
    final said = comment.trim();
    if (said.isNotEmpty) out.write('\n$said\n');
    return out.toString();
  }

  /// [text] on one line, its `#` escaped so a heading stays one.
  static String _oneLine(String text) =>
      escapeMarkdownText(text.replaceAll(_blank, ' ').trim());

  static final RegExp _blank = RegExp(r'\s+');
}
