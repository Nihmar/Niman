/// The inside of one block of the edited Markdown, read by the app's own
/// inline parser into the same tokens the book's XHTML is read into
/// (#1534).
///
/// What the book's XHTML has no way to say is read as the characters the
/// user typed: a wikilink, a `#tag`, `$math$`, `<u>`, raw HTML. So
/// `[[a]]` in a chapter is the five characters, as it reads back.
library;

import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';
import 'package:niman/src/markdown/inline/inline_node.dart';
import 'package:niman/src/markdown/inline/inline_parser.dart';

/// How the Markdown names what its notes are: the key of a reference to
/// the note [label].
typedef NoteKeyOf = String Function(String label);

/// The tokens of [text], one block's inline Markdown.
///
/// [notes] are the labels of the notes the document defines, normalized;
/// [noteKey] names a reference to one; [formulas] are the keys of the
/// formulas the chapter draws as pictures, the only `$…$` that is not
/// literal; with [line] a line break is a space, as it is in a heading or
/// a cell.
List<Tok> markdownTokens(
  String text, {
  required Set<String> notes,
  required NoteKeyOf noteKey,
  Set<String> formulas = const <String>{},
  bool line = false,
}) {
  // A backslash that ends a block is a line break that ends it: what the
  // book's `<br/>` at the end of a paragraph reads as, `text\`.
  var slashes = 0;
  while (slashes < text.length &&
      text.codeUnitAt(text.length - 1 - slashes) == 0x5C) {
    slashes++;
  }
  final ends = !line && slashes.isOdd;
  final body = ends ? text.substring(0, text.length - 1) : text;
  final nodes = InlineParser(body, footnotes: notes).parse();
  final tokens = <Tok>[];
  _Walk(
    body,
    noteKey,
    formulas,
    line: line,
    out: tokens,
  ).nodes(nodes, Fmt.plain);
  if (ends) tokens.add(Tok.atom(breakKey, Fmt.plain));
  return _settled(tokens);
}

List<Tok> _settled(List<Tok> raw) {
  final out = <Tok>[];
  for (final token in raw) {
    if (token.isSpace) {
      if (out.isEmpty || out.last.isSpace || out.last.isBreak) continue;
    } else if (token.isBreak) {
      while (out.isNotEmpty && out.last.isSpace) {
        out.removeLast();
      }
    }
    out.add(token);
  }
  while (out.isNotEmpty && out.last.isSpace) {
    out.removeLast();
  }
  settleSpaces(out);
  return out;
}

final class _Walk {
  const new(
    this.text,
    this.noteKey,
    this.formulas, {
    required this.line,
    required this.out,
  });

  final String text;
  final NoteKeyOf noteKey;
  final Set<String> formulas;
  final bool line;
  final List<Tok> out;

  void nodes(List<InlineNode> list, Fmt fmt) {
    for (final node in list) {
      this.node(node, fmt);
    }
  }

  void chars(String value, Fmt fmt) {
    for (final rune in value.runes) {
      out.add(Tok.char(isBlank(rune) ? 0x20 : rune, fmt));
    }
  }

  void node(InlineNode node, Fmt fmt) {
    switch (node) {
      case TextNode():
        chars(node.text, fmt);
      case SoftBreakNode():
        out.add(Tok.char(0x20, fmt));
      case HardBreakNode():
        out.add(line ? Tok.char(0x20, fmt) : Tok.atom(breakKey, fmt));
      case CodeNode():
        chars(node.code, fmt.withFlag(fmtCode));
      case EmphasisNode():
        nodes(node.children, fmt.withFlag(fmtItalic));
      case StrongNode():
        nodes(node.children, fmt.withFlag(fmtBold));
      case StrikethroughNode():
        nodes(node.children, fmt.withFlag(fmtStrike));
      case HighlightNode():
        nodes(node.children, fmt.withFlag(fmtMark));
      case StyledNode(:final tag) when tag == 'sup' || tag == 'sub':
        nodes(node.children, fmt.withFlag(tag == 'sup' ? fmtSup : fmtSub));
      case StyledNode():
        chars(text.substring(node.start, node.end), fmt);
      case LinkNode():
        // A bare address is the words it is made of, as they read in the
        // book; only `<…>` and `[…](…)` are links.
        final bare = node.auto && !text.startsWith('<', node.start);
        nodes(node.children, bare ? fmt : fmt.inLink(node.destination));
      case ImageNode():
        out.add(
          Tok.atom(imageKey(node.destination, _plain(node.children)), fmt),
        );
      case FootnoteRefNode():
        out.add(Tok.atom(noteKey(node.label), fmt));
      case MathNode():
        final key = 'math:${node.display ? 'D' : 'I'}:${node.tex.trim()}';
        if (formulas.contains(key)) {
          out.add(Tok.atom(key, fmt));
        } else {
          chars(text.substring(node.start, node.end), fmt);
        }
      case WikiLinkNode() || TagNode() || HtmlNode():
        chars(text.substring(node.start, node.end), fmt);
    }
  }

  static String _plain(List<InlineNode> nodes) {
    final out = StringBuffer();
    void walk(List<InlineNode> list) {
      for (final node in list) {
        switch (node) {
          case TextNode():
            out.write(node.text);
          case CodeNode():
            out.write(node.code);
          case SoftBreakNode() || HardBreakNode():
            out.write(' ');
          case InlineContainer():
            walk(node.children);
          default:
            break;
        }
      }
    }

    walk(nodes);
    return out.toString().replaceAll(RegExp(r'\s+'), ' ');
  }
}

/// The key of a picture: its source and its alt text.
String imageKey(String source, String alt) => 'img:$source\u0001$alt';
