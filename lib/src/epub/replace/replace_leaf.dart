/// The replacements of one leaf (#1537): its Markdown with the chosen hits
/// replaced, as the smallest edits of its text.
///
/// A replacement goes where the hit's first character stands, with that
/// character's formatting; the rest of the hit goes. What is left is then put
/// right as Markdown: an emphasis round nothing goes, white space is not left
/// at the edge of an emphasis, of a line or of the leaf, and a line that
/// would now open a list opens none.
library;

import 'package:niman/src/epub/replace/replace_refusal.dart';
import 'package:niman/src/epub/replace/replace_tree.dart';
import 'package:niman/src/markdown/inline/inline_node.dart';

/// A stretch of a leaf's text to be written anew: `[start, end)` becomes
/// `text`.
typedef LeafEdit = ({int start, int end, String text});

/// A hit in a leaf: its characters `[start, end)` of the searched text, and
/// `index`, the caller's name for it.
typedef LeafHit = ({int index, int start, int end});

/// What a leaf becomes.
final class ReplacedLeaf {
  const new _({
    required this.text,
    required this.canon,
    required this.edits,
    required this.replaced,
    required this.escaped,
  });

  /// Its Markdown.
  final String text;

  /// What it says ([canonOfPieces]).
  final String canon;

  /// What to change in its text, in order.
  final List<LeafEdit> edits;

  /// The hits replaced.
  final List<LeafHit> replaced;

  /// Whether all its words were written anew, escaped: the second try, for
  /// words that are read as syntax once their neighbours changed.
  final bool escaped;
}

/// Replaces [hits] with [replacement] in the leaf whose Markdown is [text],
/// read into [nodes].
///
/// [refuse] is told of each hit that is not replaced. Null when none is.
/// With [escaped] every word of the leaf is written anew. [heading] says that
/// the text follows a heading's marks, on whose line no block opens.
ReplacedLeaf? replaceInLeaf({
  required String text,
  required List<InlineNode> nodes,
  required List<LeafHit> hits,
  required String replacement,
  required void Function(LeafHit hit, ReplaceRefusal why) refuse,
  bool heading = false,
  bool escaped = false,
}) {
  final whole = <({int from, int to})>[];
  _atoms(replacePieces(text, nodes), whole);
  final chosen = [...hits]
    ..sort((a, b) => a.start.compareTo(b.start))
    ..removeWhere((hit) {
      final cut = whole.any((a) => a.from < hit.end && hit.start < a.to);
      if (cut) refuse(hit, ReplaceRefusal.unwritable);
      return cut;
    });
  while (chosen.isNotEmpty) {
    final cut = _Cut(chosen, replacement);
    final pieces = cut.of(replacePieces(text, nodes));
    final emptied = <BoxPiece>[];
    _emptiedLinks(pieces, emptied);
    if (emptied.isNotEmpty) {
      chosen.removeWhere((hit) {
        final loses = emptied.any((b) => b.from < hit.end && hit.start < b.to);
        if (loses) refuse(hit, ReplaceRefusal.link);
        return loses;
      });
      continue;
    }
    if (!_says(pieces)) {
      for (final hit in chosen) {
        refuse(hit, ReplaceRefusal.empties);
      }
      return null;
    }
    var settled = _LineTidier().of(_settle(pieces));
    if (escaped) settled = _escaped(settled);
    if (!heading) _escapeLineStarts(settled, text);
    final written = StringBuffer();
    for (final piece in settled) {
      piece.write((raw, _) => written.write(raw));
    }
    return ReplacedLeaf._(
      text: written.toString(),
      canon: canonOfPieces(settled),
      edits: _editsOf(settled, text),
      replaced: chosen,
      escaped: escaped,
    );
  }
  return null;
}

/// The hits of a leaf cut out of its pieces.
final class _Cut {
  new(this.hits, this.replacement);

  final List<LeafHit> hits;
  final String replacement;

  int _at = 0;
  int _hit = 0;

  /// Walks the `[from, from + length)` characters of a piece: [keep] is told
  /// of what stays, in the piece's own offsets, and [write] where the
  /// replacement goes. Whether anything goes is returned.
  bool _over(
    int length,
    void Function(int from, int to) keep,
    void Function() write,
  ) {
    final from = _at;
    final to = _at = from + length;
    var at = from;
    var changed = false;
    while (at < to) {
      if (_hit >= hits.length || hits[_hit].start >= to) {
        keep(at - from, length);
        break;
      }
      final hit = hits[_hit];
      changed = true;
      if (hit.start >= at) {
        if (hit.start > at) keep(at - from, hit.start - from);
        write();
      }
      if (hit.end > to) break;
      _hit++;
      at = hit.end;
    }
    return changed;
  }

  bool _changed = false;

  List<ReplacePiece> of(List<ReplacePiece> pieces) {
    final out = <ReplacePiece>[];
    void write() {
      if (replacement.isNotEmpty) out.add(WordsPiece.fresh(replacement));
    }

    for (final piece in pieces) {
      switch (piece) {
        case WordsPiece(:final plain):
          final cut = _over(
            plain.length,
            (from, to) => out.add(piece.part(from, to)),
            write,
          );
          _changed |= cut;
        case BreakPiece():
          _changed |= _over(1, (_, _) => out.add(piece), write);
        case CodePiece(:final code):
          final words = StringBuffer();
          final cut = _over(
            code.length,
            (from, to) => words.write(code.substring(from, to)),
            () => words.write(replacement),
          );
          if (cut) {
            piece.rewrite(words.toString());
            _changed = true;
          }
          if (piece.code.isNotEmpty) out.add(piece);
        case AtomPiece(:final plain):
          _at += plain.length;
          out.add(piece);
        case BoxPiece():
          final before = _changed;
          _changed = false;
          piece.children = of(piece.children);
          if (_changed) piece.touch();
          _changed |= before;
          out.add(piece);
      }
    }
    return out;
  }
}

/// The stretches of the searched text that are one thing: a hit in one
/// cannot be cut.
void _atoms(List<ReplacePiece> pieces, List<({int from, int to})> out) {
  var at = 0;
  void walk(List<ReplacePiece> pieces) {
    for (final piece in pieces) {
      switch (piece) {
        case WordsPiece(:final plain):
          at += plain.length;
        case CodePiece(:final code):
          at += code.length;
        case BreakPiece():
          at++;
        case AtomPiece(:final plain):
          if (plain.isNotEmpty) out.add((from: at, to: at + plain.length));
          at += plain.length;
        case BoxPiece(:final children):
          walk(children);
      }
    }
  }

  walk(pieces);
}

/// Whether [pieces] hold anything but white space.
bool _holds(List<ReplacePiece> pieces) => pieces.any(
  (piece) => switch (piece) {
    WordsPiece(:final plain) => plain.trim().isNotEmpty,
    CodePiece(:final code) => code.trim().isNotEmpty,
    BreakPiece() => false,
    AtomPiece() => true,
    BoxPiece(:final children) => _holds(children),
  },
);

/// Whether [pieces] have words left: a picture or a note's mark is none.
bool _says(List<ReplacePiece> pieces) => pieces.any(
  (piece) => switch (piece) {
    WordsPiece(:final plain) => plain.trim().isNotEmpty,
    CodePiece(:final code) => code.trim().isNotEmpty,
    BreakPiece() => false,
    AtomPiece(:final plain) => plain.trim().isNotEmpty,
    BoxPiece(:final children) => _says(children),
  },
);

void _emptiedLinks(List<ReplacePiece> pieces, List<BoxPiece> out) {
  for (final piece in pieces) {
    if (piece is! BoxPiece) continue;
    if (piece.link != null && piece.touched && !_holds(piece.children)) {
      out.add(piece);
    } else {
      _emptiedLinks(piece.children, out);
    }
  }
}

/// Puts the boxes that changed right: the white space at their edges goes
/// outside, and an empty one goes.
List<ReplacePiece> _settle(List<ReplacePiece> pieces) {
  final out = <ReplacePiece>[];
  for (final piece in pieces) {
    if (piece is! BoxPiece || !piece.touched || piece.key.isEmpty) {
      out.add(piece);
      continue;
    }
    final inside = _settle(piece.children);
    final lead = <ReplacePiece>[];
    final trail = <ReplacePiece>[];
    while (inside.isNotEmpty) {
      final first = inside.first;
      if (first is BreakPiece) {
        lead.add(inside.removeAt(0));
        continue;
      }
      if (first is! WordsPiece || !first.divisible) break;
      final words = first.plain.trimLeft().length;
      if (words == first.plain.length) break;
      final cut = first.plain.length - words;
      lead.add(first.part(0, cut));
      if (words > 0) {
        inside[0] = first.part(cut, first.plain.length);
        break;
      }
      inside.removeAt(0);
    }
    while (inside.isNotEmpty) {
      final last = inside.last;
      if (last is BreakPiece) {
        trail.insert(0, inside.removeLast());
        continue;
      }
      if (last is! WordsPiece || !last.divisible) break;
      final words = last.plain.trimRight().length;
      if (words == last.plain.length) break;
      trail.insert(0, last.part(words, last.plain.length));
      if (words > 0) {
        inside[inside.length - 1] = last.part(0, words);
        break;
      }
      inside.removeLast();
    }
    out.addAll(lead);
    if (inside.isNotEmpty) out.add(piece..children = inside);
    out.addAll(trail);
  }
  return out;
}

/// Leaves one space between two words, none at either end of a line, and no
/// line break with nothing before or after it: a book shows none of them, and
/// Markdown reads them as something else.
final class _LineTidier {
  /// The last thing written, when it is a space.
  WordsPiece? _space;

  /// The breaks after the last words.
  final List<BreakPiece> _breaks = [];

  bool _blank = true;
  bool _lineEmpty = true;
  bool _empty = true;

  List<ReplacePiece> of(List<ReplacePiece> pieces) {
    final out = _walk(pieces);
    _space?.drop();
    for (final after in _breaks) {
      after.dropped = true;
    }
    return out;
  }

  void _something() {
    _space = null;
    _blank = _lineEmpty = _empty = false;
    _breaks.clear();
  }

  List<ReplacePiece> _walk(List<ReplacePiece> pieces) {
    final out = <ReplacePiece>[];
    for (final piece in pieces) {
      switch (piece) {
        case WordsPiece():
          _words(piece, out);
        case BreakPiece():
          _break(piece);
          out.add(piece);
        case CodePiece() || AtomPiece():
          _something();
          out.add(piece);
        case BoxPiece():
          out.add(piece..children = _walk(piece.children));
      }
    }
    return out;
  }

  void _words(WordsPiece piece, List<ReplacePiece> out) {
    if (!piece.divisible) {
      _something();
      out.add(piece);
      return;
    }
    final plain = piece.plain;
    var at = 0;
    while (at < plain.length) {
      final space = isPlainSpace(plain[at]);
      var end = at + 1;
      while (end < plain.length && isPlainSpace(plain[end]) == space) {
        end++;
      }
      if (!space) {
        _something();
        out.add(piece.part(at, end));
      } else if (!_blank) {
        out.add(_space = piece.part(at, at + 1));
        _blank = true;
      }
      at = end;
    }
  }

  void _break(BreakPiece piece) {
    _space?.drop();
    _space = null;
    _blank = true;
    if (_empty || (_lineEmpty && !piece.hard)) {
      piece.dropped = true;
      return;
    }
    if (_lineEmpty && !piece.mark.startsWith(r'\')) {
      // Spaces alone on a line are a blank line, and end the paragraph.
      piece
        ..mark = r'\'
        ..remarked = true;
    }
    _breaks.add(piece);
    _lineEmpty = true;
  }
}

/// [pieces] with every word written anew.
List<ReplacePiece> _escaped(List<ReplacePiece> pieces) => [
  for (final piece in pieces)
    switch (piece) {
      WordsPiece(:final plain, :final raw) when raw.isNotEmpty =>
        WordsPiece.fresh(plain),
      BoxPiece(:final children) => piece..children = _escaped(children),
      _ => piece,
    },
];

/// What at the start of a line opens a block, or underlines the line above.
final RegExp _opens = RegExp(
  r'^(?:(\d{1,9})[.)](?=\s|$)|[-+*](?=\s|$)|#{1,6}(?=\s|$)|>|:::|```|~~~'
  r'|[-=]+\s*$)',
);

void _escapeLineStarts(List<ReplacePiece> pieces, String text) {
  final line = <WordsPiece>[];
  final raw = StringBuffer();
  var open = true;
  var first = true;
  var noted = false;
  void end() {
    if (line.isNotEmpty) {
      final start = '$raw';
      final match = noted
          ? RegExp(':').matchAsPrefix(start)
          : _opens.matchAsPrefix(start);
      if (match != null) {
        final number = match.groupCount > 0 ? match.group(1) : null;
        var at = number?.length ?? 0;
        for (final piece in line) {
          if (at < piece.raw.length) {
            piece.escapeAt(at);
            break;
          }
          at -= piece.raw.length;
        }
      }
    }
    line.clear();
    raw.clear();
    open = true;
    first = noted = false;
  }

  void walk(List<ReplacePiece> pieces) {
    for (final piece in pieces) {
      switch (piece) {
        case BreakPiece(:final dropped):
          if (!dropped) end();
        case WordsPiece():
          if (!open || piece.raw.isEmpty) continue;
          line.add(piece);
          raw.write(piece.raw);
        case AtomPiece(:final isNoteMark)
            when isNoteMark && first && line.isEmpty && open && !noted:
          // `[^1]:` at the start of a paragraph is a note's definition.
          noted = true;
        case AtomPiece() || CodePiece():
          _close(raw);
          open = false;
        case BoxPiece(:final children, open: final mark):
          if (mark.isNotEmpty) {
            _close(raw);
            open = false;
          }
          walk(children);
      }
    }
  }

  walk(pieces);
  end();
}

/// Marks that something that is not words follows [raw] on its line.
void _close(StringBuffer raw) {
  if (raw.isNotEmpty) raw.write('\u0000');
}

/// The edits that make [text] what [pieces] write, each stretch that is as it
/// was left alone. A line ending of [pieces] is always one of [text]'s: what
/// stands before the next line's words, a quote's mark, stays with it.
List<LeafEdit> _editsOf(List<ReplacePiece> pieces, String text) {
  final written = <({String raw, PieceSource source})>[];
  for (final piece in pieces) {
    piece.write((raw, source) => written.add((raw: raw, source: source)));
  }
  final endings = [
    for (final piece in written)
      if (piece.raw == '\n') piece.source.start,
  ];
  final edits = <LeafEdit>[];
  final fresh = StringBuffer();
  var at = 0;
  var ending = 0;
  void keep(PieceSource source) {
    if (source.start > at || fresh.isNotEmpty) {
      edits.add((start: at, end: source.start, text: '$fresh'));
      fresh.clear();
    }
    at = source.end;
  }

  for (final (:raw, :source) in written) {
    if (raw == '\n') {
      keep(source);
      ending++;
      continue;
    }
    final limit = ending < endings.length ? endings[ending] : text.length;
    if (source.start >= at && source.end <= limit) {
      keep(source);
    } else {
      fresh.write(raw);
    }
  }
  if (at < text.length || fresh.isNotEmpty) {
    edits.add((start: at, end: text.length, text: '$fresh'));
  }
  return edits;
}
