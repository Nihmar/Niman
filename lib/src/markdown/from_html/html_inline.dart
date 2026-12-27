/// The inline Markdown of a page's elements: emphasis, code, links,
/// pictures, with every character of its text escaped.
library;

import 'package:html/dom.dart';
import 'package:niman/src/markdown/from_html/html_footnotes.dart';
import 'package:niman/src/markdown/from_html/html_pictures.dart';
import 'package:niman/src/markdown/from_html/inline_marks.dart';
import 'package:niman/src/markdown/text_escape.dart';

/// Writes the inline content of a page as Markdown.
final class HtmlInline {
  /// An inline writer that names pictures with [pictures] and links with
  /// [link], and cites the page's notes as [footnotes] numbers them.
  const new({
    required this.pictures,
    required this.link,
    required this.footnotes,
  });

  /// The page's pictures.
  final HtmlPictures pictures;

  /// The target a link's `href` is written under, or null for no link: the
  /// link's words are written as they are.
  final String? Function(String href) link;

  /// The page's footnotes.
  final HtmlFootnotes footnotes;

  /// The inline Markdown of [nodes].
  String of(List<Node> nodes) =>
      InlineMarks.write(_run(nodes, const {}, paragraphs: false));

  /// The inline Markdown of [nodes] as one line, trimmed: a `<br>` is a
  /// space, as in a heading, a table cell or a callout's title.
  String lineOf(List<Node> nodes) => InlineMarks.write(
    _run(nodes, const {}, paragraphs: false),
    line: true,
  ).trim();

  /// The paragraphs of [nodes]: one, trimmed, or — with [splitAtBreaks] —
  /// the pieces between its `<br>`s, each its own paragraph. A piece with
  /// nothing in it is none, so two breaks in a row make no empty one.
  List<String> paragraphsOf(
    List<Node> nodes, {
    required bool splitAtBreaks,
  }) => [
    for (final piece in _run(
      nodes,
      const {},
      paragraphs: splitAtBreaks,
    ).split(InlineMarks.split))
      if (InlineMarks.write(piece).trim() case final text when text.isNotEmpty)
        text,
  ];

  /// The content of [nodes], which is in the formatting [within], its
  /// markers still [InlineMark]s.
  String _run(
    List<Node> nodes,
    Set<InlineMark> within, {
    required bool paragraphs,
  }) {
    final out = StringBuffer();
    for (final node in nodes) {
      _write(node, out, within, paragraphs);
    }
    final run = _spaced(out.toString(), _isSpaceOrTab);
    return run.contains(InlineMarks.lineBreak)
        ? run.replaceAll(_hardBreak, InlineMarks.lineBreak)
        : run;
  }

  /// A hard break with the blank space around it: the next line does not
  /// open with the source's newline and indent, collapsed to a space.
  static final RegExp _hardBreak = RegExp(' ?${InlineMarks.lineBreak} ?');

  void _write(
    Node node,
    StringBuffer out,
    Set<InlineMark> within,
    bool paragraphs,
  ) {
    if (node is Text) {
      out.write(escapeMarkdownText(_collapse(InlineMarks.clean(node.text))));
      return;
    }
    if (node is! Element) return;
    String inner([InlineMark? mark]) => _run(
      node.nodes,
      mark == null ? within : {...within, mark},
      paragraphs: paragraphs,
    );
    // An emphasis in an emphasis is that emphasis: a marker in a marker of
    // its kind would read as another formatting, or as none.
    void marked(InlineMark mark) => within.contains(mark)
        ? out.write(inner())
        : _wrapped(out, inner(mark), mark.open, mark.close);
    switch (node.localName) {
      case 'em' || 'i' || 'cite' || 'dfn' || 'var':
        marked(InlineMark.emphasis);
      case 'strong' || 'b':
        marked(InlineMark.strong);
      case 's' || 'del' || 'strike':
        marked(InlineMark.strike);
      // The app's own extensions: highlight, and the tags it reads for
      // super- and subscript. `u` and `ins` stay plain: Markdown has none.
      case 'mark':
        marked(InlineMark.highlight);
      case 'sup':
        // A note's number, raised, is the note: its link says so.
        final links = node.querySelectorAll('a');
        final cited =
            links.length == 1 && node.text.trim() == links[0].text.trim()
            ? footnotes.cite(links[0])
            : null;
        if (cited != null) {
          out.write('[^$cited]');
        } else {
          _wrapped(out, inner(), '<sup>', '</sup>');
        }
      case 'sub':
        _wrapped(out, inner(), '<sub>', '</sub>');
      case 'code' || 'kbd' || 'samp' || 'tt':
        final code = _collapse(InlineMarks.clean(node.text));
        if (code.trim().isEmpty) return;
        out.write('${InlineMark.code.open}$code${InlineMark.code.close}');
      case 'br':
        out.write(paragraphs ? InlineMarks.split : InlineMarks.lineBreak);
      case 'a':
        if (footnotes.isBacklink(node)) return;
        final cited = footnotes.cite(node);
        if (cited != null) {
          out.write('[^$cited]');
          return;
        }
        final text = inner();
        final href = node.attributes['href'];
        final target = href == null || href.isEmpty || text.trim().isEmpty
            ? null
            : InlineMarks.cleanOrNull(link(href));
        // No target — none given, or the caller names none — is no link.
        if (target == null) {
          out.write(text);
          return;
        }
        // A break that cuts the link in paragraphs makes a link of each.
        out.write(
          text
              .split(InlineMarks.split)
              .map(
                (piece) => piece.trim().isEmpty ? piece : '[$piece](<$target>)',
              )
              .join(InlineMarks.split),
        );
      case 'img' || 'image' || 'svg':
        final math = HtmlPictures.mathOf(node);
        if (math != null) {
          out.write(InlineMarks.clean(math));
          return;
        }
        final picture = pictures.of(node);
        if (picture != null) out.write(InlineMarks.clean(picture));
      case 'script' || 'style' || 'head':
        return;
      default:
        out.write(inner());
    }
  }

  /// [text] between [open] and [close], the blank space and the breaks at
  /// its ends kept outside: `* word*` is no emphasis, nor is one whose last
  /// line is ended by a break. A break that cuts the text in paragraphs cuts
  /// the emphasis with it, each piece wrapped.
  static void _wrapped(
    StringBuffer out,
    String text,
    String open,
    String close,
  ) {
    final pieces = text.split(InlineMarks.split);
    for (var i = 0; i < pieces.length; i++) {
      if (i > 0) out.write(InlineMarks.split);
      final piece = pieces[i];
      var start = 0;
      var end = piece.length;
      while (start < end && _isEnd(piece.codeUnitAt(start))) {
        start++;
      }
      while (end > start && _isEnd(piece.codeUnitAt(end - 1))) {
        end--;
      }
      out.write(
        start == end
            ? piece
            : '${piece.substring(0, start)}$open'
                  '${piece.substring(start, end)}$close${piece.substring(end)}',
      );
    }
  }

  /// A space or an [InlineMarks.lineBreak].
  static bool _isEnd(int unit) => unit == 0x20 || unit == 0xFDDA;

  /// Runs of blank space as one space, as a browser shows them.
  static String _collapse(String text) => _spaced(text, _isBlank);

  /// [text] with each run of characters that are [blank] as one space.
  ///
  /// A walk of the text rather than a [RegExp], which every space of a book
  /// would be a match of: opening a long one waits for them all.
  static String _spaced(String text, bool Function(int unit) blank) {
    StringBuffer? out;
    var from = 0;
    var at = 0;
    while (at < text.length) {
      final unit = text.codeUnitAt(at);
      final start = at++;
      if (!blank(unit)) continue;
      while (at < text.length && blank(text.codeUnitAt(at))) {
        at++;
      }
      // One space already.
      if (at == start + 1 && unit == 0x20) continue;
      (out ??= StringBuffer())
        ..write(text.substring(from, start))
        ..write(' ');
      from = at;
    }
    if (out == null) return text;
    return (out..write(text.substring(from))).toString();
  }

  static bool _isSpaceOrTab(int unit) => unit == 0x20 || unit == 0x09;

  /// What a [RegExp]'s `\s` matches.
  static bool _isBlank(int unit) {
    if (unit <= 0x20) return unit == 0x20 || (unit >= 0x09 && unit <= 0x0D);
    if (unit < 0xA0) return false;
    return switch (unit) {
      0xA0 || 0x1680 || 0x2028 || 0x2029 || 0x202F || 0x205F => true,
      0x3000 || 0xFEFF => true,
      _ => unit >= 0x2000 && unit <= 0x200A,
    };
  }
}
