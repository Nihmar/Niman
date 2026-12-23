/// The link to a place in a PDF or a book (#282), as the library writes
/// links: `[[Books/Dune.pdf#page=34|Dune, p. 34]]`, or
/// `[Dune, p. 34](Books/Dune.pdf#page=34)` when it writes Markdown ones.
///
/// A highlight's link carries its colour, `#page=34&chars=120-180&
/// highlight=green` (#626), and a bookmark's says it is one, `bookmark=1`
/// (#1573): keys a place passes over, so the link opens the place as any
/// other does.
///
/// The file goes by its library-relative path, which always resolves; a
/// Markdown href has what would end it or read as an escape
/// percent-encoded, as Obsidian writes one (`My%20Book.pdf`).
library;

import 'package:niman/src/core/settings/library_settings.dart' show LinkType;
import 'package:niman/src/markdown/render/mark_highlight.dart';
import 'package:niman/src/reading/book_location.dart';

/// The link to [place] in the file at library-relative [path], shown as
/// [label]; a [highlight]'s, when it has a colour, or a [bookmark]'s.
String placeLink({
  required String path,
  required BookLocation place,
  required String label,
  required LinkType linkType,
  HighlightColour? highlight,
  bool bookmark = false,
}) {
  final fragment = [
    place.toFragment(),
    if (highlight != null) 'highlight=${highlight.id}',
    if (bookmark) 'bookmark=1',
  ].join('&');
  final shown = placeLinkLabel(label, linkType);
  return linkType == LinkType.markdown
      ? '[$shown](${markdownHref(path)}#$fragment)'
      : '[[$path#$fragment|$shown]]';
}

/// [label] as a link written as [linkType] says can show it: what would end
/// the link's text replaced.
String placeLinkLabel(String label, LinkType linkType) {
  final text = label.replaceAll('[', '(').replaceAll(']', ')');
  return linkType == LinkType.markdown ? text : text.replaceAll('|', '-');
}

/// The library-relative [path] as a Markdown href: what would end it or read
/// as an escape percent-encoded, as Obsidian writes one.
String markdownHref(String path) => path.replaceAllMapped(
  _unsafeInHref,
  (m) => '%${m[0]!.codeUnitAt(0).toRadixString(16).toUpperCase()}',
);

/// What a Markdown href cannot hold as written: a space or a bracket ends
/// it, a `#` begins its fragment, a `%` would read as an escape.
final RegExp _unsafeInHref = RegExp('[%\x20()<>#]');
