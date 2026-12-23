/// A leaf's inline Markdown as pieces a replace can cut (#1537): its words,
/// its line breaks, its emphases and links, each knowing the characters of
/// the leaf's text it was read from, so that what is not touched is written
/// back as it was.
library;

import 'dart:math' as math;

import 'package:niman/src/links/parser.dart' show wikiDisplayText;
import 'package:niman/src/markdown/inline/inline_node.dart';
import 'package:niman/src/markdown/text_escape.dart';

/// Where a piece was read from: `[start, end)` of the leaf's text, or -1 for
/// one that is new.
typedef PieceSource = ({int start, int end});

/// The source of a new piece.
const PieceSource newPiece = (start: -1, end: -1);

/// A piece of a leaf.
sealed class ReplacePiece {
  /// Writes its Markdown on [out], each stretch with where it came from.
  void write(void Function(String raw, PieceSource source) out);
}

/// Words: [plain] as read, [raw] as written.
final class WordsPiece extends ReplacePiece {
  /// Words from [source].
  new(this.plain, this.raw, this.source);

  /// New words: [plain] written so that none of it is syntax.
  new fresh(this.plain) : raw = escapeMarkdownText(plain), source = newPiece;

  /// What it reads as.
  final String plain;

  /// Its Markdown.
  String raw;

  /// Where it was read from.
  PieceSource source;

  /// Whether each character is its own Markdown: words with no escape and no
  /// character reference.
  bool get _asWritten => source.start >= 0 && raw == plain;

  bool get _isFresh => source.start < 0;

  /// The words `[from, to)` of it. An escape or a character reference cut in
  /// two is written anew.
  WordsPiece part(int from, int to) {
    if (from == 0 && to == plain.length) return this;
    final words = plain.substring(from, to);
    if (_isFresh || !_asWritten) return WordsPiece.fresh(words);
    return WordsPiece(words, words, (
      start: source.start + from,
      end: source.start + to,
    ));
  }

  /// Whether it can be cut at any character without being written anew.
  bool get divisible => _isFresh || _asWritten;

  /// Puts a backslash before character [at] of its Markdown.
  void escapeAt(int at) {
    raw = '${raw.substring(0, at)}\\${raw.substring(at)}';
    source = newPiece;
  }

  /// Takes it out of the text.
  void drop() {
    raw = '';
    source = newPiece;
  }

  @override
  void write(void Function(String raw, PieceSource source) out) {
    if (raw.isNotEmpty) out(raw, source);
  }
}

/// A line break: [mark] and the line ending after it.
final class BreakPiece extends ReplacePiece {
  /// A break over [source], [hard] when it is a line break and not a space.
  new(this.mark, this.source, {required this.hard});

  /// What stands before the line ending: a backslash, spaces or nothing.
  String mark;

  /// Where it was read from, the line ending its last character.
  final PieceSource source;

  /// Whether it breaks the line.
  final bool hard;

  /// Whether it is no longer in the text.
  bool dropped = false;

  /// Whether [mark] is another than was read.
  bool remarked = false;

  @override
  void write(void Function(String raw, PieceSource source) out) {
    if (dropped) return;
    final at = source.end - 1;
    if (mark.isNotEmpty) {
      out(mark, remarked ? newPiece : (start: source.start, end: at));
    }
    out('\n', (start: at, end: source.end));
  }
}

/// A code span.
final class CodePiece extends ReplacePiece {
  /// The code [code], written [raw].
  new(this.code, this.raw, this.source);

  /// The code.
  String code;

  /// Its Markdown, backticks included.
  String raw;

  /// Where it was read from.
  PieceSource source;

  /// Makes it say [words], in backticks that hold them.
  void rewrite(String words) {
    code = words;
    var longest = 0;
    for (final run in RegExp('`+').allMatches(words)) {
      longest = math.max(longest, run.end - run.start);
    }
    final fence = '`' * (longest + 1);
    final padded =
        words.startsWith('`') ||
        words.endsWith('`') ||
        (words.startsWith(' ') &&
            words.endsWith(' ') &&
            words.trim().isNotEmpty);
    raw = words.isEmpty
        ? ''
        : padded
        ? '$fence $words $fence'
        : '$fence$words$fence';
    source = newPiece;
  }

  @override
  void write(void Function(String raw, PieceSource source) out) {
    if (raw.isNotEmpty) out(raw, source);
  }
}

/// Something that is one thing in the text and stays as it is: a picture, a
/// footnote's mark, a formula.
final class AtomPiece extends ReplacePiece {
  /// The Markdown [raw] from [source], which the text reads as [plain].
  new(this.raw, this.source, {this.plain = '', this.isNoteMark = false});

  /// Its Markdown.
  final String raw;

  /// Where it was read from.
  final PieceSource source;

  /// What the searched text has for it: nothing for a picture or a note's
  /// mark, the formula for a formula.
  final String plain;

  /// Whether it is a footnote's mark.
  final bool isNoteMark;

  @override
  void write(void Function(String raw, PieceSource source) out) =>
      out(raw, source);
}

/// An emphasis, a highlight, a raised or lowered text, or a link, round the
/// pieces in it.
final class BoxPiece extends ReplacePiece {
  /// A box named [key] over [children].
  new({
    required this.key,
    required this.link,
    required this.children,
    required this.open,
    required this.openSource,
    required this.close,
    required this.closeSource,
    required this.from,
    required this.to,
  });

  /// What it is, and where a link goes; empty for an address in the text that
  /// is a link by itself, whose words are words like any other.
  final String key;

  /// Where a link goes; null when it is no link.
  final String? link;

  /// What is in it.
  List<ReplacePiece> children;

  /// What it opens with.
  String open;

  /// Where [open] was read from.
  PieceSource openSource;

  /// What it closes with.
  String close;

  /// Where [close] was read from.
  PieceSource closeSource;

  /// Where it starts in the searched text.
  final int from;

  /// Where it ends.
  final int to;

  /// Whether anything in it changed.
  bool get touched => _touched;
  bool _touched = false;

  /// Says that something in it changed. `<address>` says its target with its
  /// own words: once they are others, the target is written apart.
  void touch() {
    _touched = true;
    if (link == null || open != '<') return;
    open = '[';
    close = '](<$link>)';
    openSource = closeSource = newPiece;
  }

  @override
  void write(void Function(String raw, PieceSource source) out) {
    if (open.isNotEmpty) out(open, openSource);
    for (final child in children) {
      child.write(out);
    }
    if (close.isNotEmpty) out(close, closeSource);
  }
}

/// Reads [nodes], the inline nodes of [text], into pieces.
List<ReplacePiece> replacePieces(String text, List<InlineNode> nodes) {
  var at = 0;
  PieceSource whole(InlineNode node) => (start: node.start, end: node.end);
  String rawOf(InlineNode node) => text.substring(node.start, node.end);
  WordsPiece words(InlineNode node, String plain) {
    at += plain.length;
    return WordsPiece(plain, rawOf(node), whole(node));
  }

  late List<ReplacePiece> Function(List<InlineNode>) read;
  BoxPiece box(InlineContainer node, String key, {bool link = false}) {
    final from = at;
    final children = read(node.children);
    final first = node.children.isEmpty ? node.end : node.children.first.start;
    final last = node.children.isEmpty ? node.end : node.children.last.end;
    return BoxPiece(
      key: key,
      link: link ? (node as LinkNode).destination : null,
      children: children,
      open: text.substring(node.start, first),
      openSource: (start: node.start, end: first),
      close: text.substring(last, node.end),
      closeSource: (start: last, end: node.end),
      from: from,
      to: at,
    );
  }

  read = (nodes) => [
    for (final node in nodes)
      switch (node) {
        TextNode(text: final plain) => words(node, plain),
        TagNode(:final name) => words(node, '#$name'),
        SoftBreakNode() ||
        HardBreakNode() => _breakOf(text, node, advance: () => at++),
        CodeNode(:final code) => () {
          at += code.length;
          return CodePiece(code, rawOf(node), whole(node));
        }(),
        ImageNode() => AtomPiece(rawOf(node), whole(node)),
        FootnoteRefNode() => AtomPiece(
          rawOf(node),
          whole(node),
          isNoteMark: true,
        ),
        HtmlNode(:final html) => () {
          final plain = html.startsWith('<!--') ? '' : html;
          at += plain.length;
          return AtomPiece(rawOf(node), whole(node), plain: plain);
        }(),
        MathNode(:final tex) => () {
          at += tex.length;
          return AtomPiece(rawOf(node), whole(node), plain: tex);
        }(),
        WikiLinkNode(:final inner) => () {
          final plain = wikiDisplayText(inner);
          at += plain.length;
          return AtomPiece(rawOf(node), whole(node), plain: plain);
        }(),
        LinkNode(:final auto) when auto && !text.startsWith('<', node.start) =>
          box(node, ''),
        LinkNode(:final destination, :final title) => box(
          node,
          'link $destination $title',
          link: true,
        ),
        EmphasisNode() => box(node, 'em'),
        StrongNode() => box(node, 'strong'),
        StrikethroughNode() => box(node, 'strike'),
        HighlightNode() => box(node, 'mark'),
        StyledNode(:final tag) => box(node, tag),
      },
  ];
  return read(nodes);
}

BreakPiece _breakOf(
  String text,
  InlineNode node, {
  required void Function() advance,
}) {
  advance();
  // The line ending is the last character of a break, but for the white space
  // the next line may start with.
  final end = text.indexOf('\n', node.start) + 1;
  return BreakPiece(text.substring(node.start, end - 1), (
    start: node.start,
    end: end,
  ), hard: node is HardBreakNode);
}

/// What [pieces] say, as one string: each character with the formatting it
/// has, white space as one space with none. The same for the same text however
/// the Markdown writes it.
String canonOfPieces(List<ReplacePiece> pieces) {
  final out = StringBuffer();
  var last = '';
  var gap = false;
  void put(String text, Set<String> formats) {
    if (gap && out.isNotEmpty) out.write(' ');
    gap = false;
    final key = (formats.toList()..sort()).join('\u0003');
    if (key != last) {
      out.write('\u0001$key\u0002');
      last = key;
    }
    out.write(text);
  }

  void walk(List<ReplacePiece> pieces, Set<String> formats) {
    for (final piece in pieces) {
      switch (piece) {
        case WordsPiece(:final plain, :final raw) when raw.isNotEmpty:
          for (final char in plain.split('')) {
            isPlainSpace(char) ? gap = true : put(char, formats);
          }
        case WordsPiece():
          break;
        case CodePiece(:final code):
          for (final char in code.split('')) {
            isPlainSpace(char) ? gap = true : put(char, {...formats, 'code'});
          }
        case BreakPiece(dropped: true):
          break;
        case BreakPiece(hard: false):
          gap = true;
        case BreakPiece():
          gap = false;
          put('\n', const {});
        case AtomPiece(:final raw):
          put('\u0004$raw\u0005', formats);
        case BoxPiece(:final key, :final children):
          walk(children, key.isEmpty ? formats : {...formats, key});
      }
    }
  }

  walk(pieces, const {});
  return out.toString();
}

/// Whether [char] is white space a book collapses to one space.
bool isPlainSpace(String char) =>
    char == ' ' || char == '\t' || char == '\n' || char == '\r';
