/// The words of a block as the write-back compares them (#1534): one token
/// per character or per thing that is not a character, each with the
/// formatting it has. Both sides — the XHTML as the book has it, the
/// Markdown as the user edited it — are read into tokens, and what is the
/// same in both is what the write-back leaves alone.
library;

import 'package:niman/src/epub/edit/chapter_markup.dart';

/// Emphasis, `*a*`.
const int fmtItalic = 1;

/// Strong emphasis, `**a**`.
const int fmtBold = 2;

/// Strikethrough, `~~a~~`.
const int fmtStrike = 4;

/// The app's highlight, `==a==`.
const int fmtMark = 8;

/// Superscript.
const int fmtSup = 16;

/// Subscript.
const int fmtSub = 32;

/// Code.
const int fmtCode = 64;

/// The formatting of a token: the styles it has and the link it is in.
final class Fmt {
  /// The formatting of [flags] in the link to [href], one object for each.
  factory(int flags, [String? href]) {
    if (flags == 0 && href == null) return plain;
    return _all.putIfAbsent('$flags|$href', () => Fmt._(flags, href));
  }
  const new _(this.flags, this.href);

  /// No formatting.
  static const Fmt plain = Fmt._(0, null);

  static final Map<String, Fmt> _all = <String, Fmt>{};

  /// The styles, as bits.
  final int flags;

  /// Where the link goes; null when it is none.
  final String? href;

  /// This, with [flag] too.
  Fmt withFlag(int flag) => Fmt(flags | flag, href);

  /// This, in the link to [target].
  Fmt inLink(String target) => Fmt(flags, target);

  /// What both have.
  Fmt common(Fmt other) =>
      Fmt(flags & other.flags, href == other.href ? href : null);

  /// A string that says it, the same for the same formatting.
  String get key => href == null ? '$flags' : '$flags>$href';
}

/// The key of a hard line break.
const String breakKey = 'br';

/// One token: a character, or something that is one thing in the text —
/// a picture, a note's reference, a line break.
class Tok {
  /// A character [cp].
  new char(this.cp, this.fmt) : atom = null;

  /// An atom of the key [atom].
  new atom(this.atom, this.fmt) : cp = -1;

  /// The character's code point; -1 for an atom.
  final int cp;

  /// What the atom is: `br`, `img:src alt`, `note:id`, `math:tex`.
  final String? atom;

  /// Its formatting.
  Fmt fmt;

  /// Whether it is the one space the text collapses white space to.
  bool get isSpace => cp == 0x20;

  /// Whether it is a hard line break.
  bool get isBreak => atom == breakKey;

  /// The token as the text it stands for: its character, or the object
  /// replacement character and its key.
  String get text =>
      atom == null ? String.fromCharCode(cp) : '\uFFFC$atom\uFFFD';
}

/// A space that is where one block ends and the next begins in the edited
/// text: the write-back cuts the one block there.
final class CutTok extends Tok {
  /// A cut.
  new(Fmt fmt) : super.char(0x20, fmt);
}

/// A token of the book's XHTML, with where its source stands.
final class OTok extends Tok {
  /// A character of the source at `[start, end)`.
  new char(super.cp, this.start, this.end, this.parent, super.fmt)
    : element = null,
      virtual = false,
      joint = false,
      ids = const <String>[],
      super.char();

  /// An atom the element [element] writes.
  new atom(super.atom, XEl this.element, this.parent, super.fmt)
    : start = element.start,
      end = element.end,
      virtual = false,
      joint = false,
      ids = const <String>[],
      super.atom();

  /// The space two blocks of one item run into, which the source has no
  /// character for.
  new gap(int at, this.parent)
    : start = at,
      end = at,
      element = null,
      virtual = true,
      joint = false,
      ids = const <String>[],
      super.char(0x20, Fmt.plain);

  /// The place two blocks that one block now holds run into one another:
  /// the end of the first one's words to the start of the second's,
  /// everything between them. Its [ids] are those of the second's start
  /// tag.
  new joint(this.start, this.end, this.ids)
    : parent = null,
      element = null,
      virtual = false,
      joint = true,
      super.char(0x20, Fmt.plain);

  /// Where the source stands.
  int start;

  /// See [start].
  int end;

  /// For a joint, the ids that stood in the tags it takes out.
  final List<String> ids;

  /// For a joint, whether a white space stays in the source next to it: at
  /// the end of the first block, or at the start of the second, inside an
  /// element or not. The joint then writes no space of its own.
  bool spaced = false;

  /// Whether it is the joint of two blocks.
  final bool joint;

  /// The element it stands in, inside the block; null when it stands in the
  /// block's own element.
  final XEl? parent;

  /// The element an atom is written as.
  final XEl? element;

  /// Whether it is no character of the source.
  final bool virtual;
}

/// [outer] with the format [flag] of an element in it. An emphasis in an
/// emphasis is what the converter writes as `**`: a strong text.
Fmt nestedFmt(Fmt outer, int flag) =>
    flag == fmtItalic && outer.flags & fmtItalic != 0
    ? Fmt((outer.flags & ~fmtItalic) | fmtBold, outer.href)
    : outer.withFlag(flag);

/// The spaces of [tokens] take what the words around them share, so that
/// `**a** **b**` and `**a b**` are one text, as are `<b>a</b> <b>b</b>` and
/// `<b>a b</b>`.
void settleSpaces(List<Tok> tokens) {
  for (var i = 0; i < tokens.length; i++) {
    if (!tokens[i].isSpace) continue;
    final before = i > 0 ? tokens[i - 1].fmt : null;
    final after = i + 1 < tokens.length ? tokens[i + 1].fmt : null;
    final fmt = before != null && after != null
        ? before.common(after)
        : Fmt.plain;
    tokens[i].fmt = fmt;
  }
}

/// [tokens] as one string, the same for the same text and formatting.
String canonOfTokens(List<Tok> tokens) {
  final out = StringBuffer();
  var fmt = Fmt.plain;
  for (final token in tokens) {
    if (token.fmt != fmt) {
      fmt = token.fmt;
      out
        ..write('\u0001')
        ..write(fmt.key)
        ..write('\u0002');
    }
    out.write(token.text);
  }
  return out.toString();
}
