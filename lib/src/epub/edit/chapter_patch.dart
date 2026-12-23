/// A block whose words changed and whose formatting did not, patched
/// between its tags (#1534): classes, spans, page anchors, entities and
/// the source's own line breaks stay where they are; only the words that
/// changed are written.
library;

import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_old_inline.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_splice.dart';
import 'package:niman/src/epub/edit/chapter_token_diff.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';

/// Writes the tokens of an atom that is not in the block as the book has it.
typedef AtomWriter = String Function(Tok atom, List<OTok> gone);

/// The formatting inside [element], which is in [outer]'s.
Fmt fmtInside(XEl element, Fmt outer, NoteRules notes) {
  if (outer.flags & fmtCode != 0) return outer;
  if (element.local == 'a') {
    final href = element.attr('href');
    if (notes.cites(element) == null && href != null && href.isNotEmpty) {
      return outer.inLink(href);
    }
    return outer;
  }
  final flag = formatOf(element);
  return flag == 0 ? outer : outer.withFlag(flag);
}

/// The splices that make [site]'s words [neu], or null when that cannot be
/// done without changing a token's formatting or putting a token where its
/// formatting is not.
List<Splice>? patchWords({
  required String source,
  required Site site,
  required OldRun old,
  required List<Tok> neu,
  required TokenMatch match,
  required NoteRules notes,
  required AtomWriter writeAtom,
  String? cutCore,
}) {
  final tokens = old.tokens;
  for (var i = 0; i < tokens.length; i++) {
    final j = match.oldToNew[i];
    if (j >= 0 && neu[j].fmt != tokens[i].fmt) return null;
  }
  final opens = <int, XEl>{};
  final closes = <int, XEl>{};
  for (final element in old.elements) {
    opens[element.start] = element;
    if (!element.selfClosed) closes[element.closeStart] = element;
  }
  final out = <Splice>[];
  var a = 0;
  var c = 0;
  void hunk(int b, int d) {
    if (a == b && c == d) return;
    final from = a > 0 ? tokens[a - 1].end : site.contentStart;
    final to = b < tokens.length ? tokens[b].start : site.contentEnd;
    final splice = _hunk(
      source: source,
      site: site,
      old: old,
      deleted: (a, b),
      inserted: neu.sublist(c, d),
      from: from,
      to: to,
      opens: opens,
      closes: closes,
      notes: notes,
      writeAtom: writeAtom,
      cutCore: cutCore,
    );
    if (splice == null) throw const _Unpatchable();
    out.add(splice);
  }

  try {
    for (var i = 0; i < tokens.length; i++) {
      final j = match.oldToNew[i];
      if (j < 0) continue;
      // New tokens that sit before a kept pair belong to the hunk before it.
      hunk(i, j);
      final t = tokens[i];
      final cut = neu[j] is CutTok;
      if (t.joint) {
        // Two blocks that stay two, or run into one.
        out.add(
          Splice(
            t.start,
            t.end,
            cut ? cutCore! : '${_anchors(t.ids)}${t.spaced ? '' : ' '}',
          ),
        );
      } else if (cut) {
        out.add(
          Splice(t.start, t.end, cutAround(source, _stack(t, site), cutCore!)),
        );
      }
      a = i + 1;
      c = j + 1;
    }
    hunk(tokens.length, neu.length);
  } on _Unpatchable {
    return null;
  }
  return out;
}

final class _Unpatchable implements Exception {
  const new();
}

/// The elements that stand around [token], inside the block, outermost
/// first.
List<XEl> _stack(OTok token, Site site) {
  final stack = <XEl>[];
  for (
    var e = token.parent;
    e != null && e.start >= site.contentStart && e.end <= site.contentEnd;
    e = e.parent
  ) {
    stack.insert(0, e);
  }
  return stack;
}

String _anchors(List<String> ids) =>
    [for (final id in ids) '<a id="${escapeAttribute(id)}"/>'].join();

/// What cuts a block in two where [stack] is open: the elements closed, the
/// block closed and opened again ([core]), the elements opened again.
String cutAround(String source, List<XEl> stack, String core) => [
  for (final e in stack.reversed) '</${e.name}>',
  core,
  for (final e in stack)
    source
        .substring(e.start, e.openEnd)
        .replaceAll(RegExp('\\s+id\\s*=\\s*("[^"]*"|\'[^\']*\')'), ''),
].join();

Splice? _hunk({
  required String source,
  required Site site,
  required OldRun old,
  required (int, int) deleted,
  required List<Tok> inserted,
  required int from,
  required int to,
  required Map<int, XEl> opens,
  required Map<int, XEl> closes,
  required NoteRules notes,
  required AtomWriter writeAtom,
  String? cutCore,
}) {
  final (a, b) = deleted;
  final tokens = old.tokens;
  final chunks = <_Chunk>[];
  final gone = tokens.sublist(a, b);
  var skip = a;
  var at = from;
  while (at < to) {
    while (skip < b && (tokens[skip].virtual || tokens[skip].end <= at)) {
      skip++;
    }
    if (skip < b && tokens[skip].start == at) {
      for (final id in tokens[skip].ids) {
        chunks.add(_Chunk(_anchors([id]), null, _Kind.anchor));
      }
      final element = tokens[skip].element;
      if (element != null) {
        for (final id in _ids(element)) {
          chunks.add(
            _Chunk('<a id="${escapeAttribute(id)}"/>', null, _Kind.anchor),
          );
        }
      }
      at = tokens[skip].end;
      skip++;
      continue;
    }
    if (source.codeUnitAt(at) != 0x3C) {
      var end = source.indexOf('<', at);
      final next = skip < b ? tokens[skip].start : to;
      if (end < 0 || end > next) end = next;
      if (end > to) end = to;
      chunks.add(_Chunk(source.substring(at, end), null, _Kind.text));
      at = end;
      continue;
    }
    final end = _tagEnd(source, at);
    if (end > to) return null;
    final element = opens[at];
    final closing = source.startsWith('</', at);
    final kind = closing
        ? _Kind.close
        : (element != null && element.selfClosed ? _Kind.empty : _Kind.open);
    chunks.add(
      _Chunk(source.substring(at, end), closing ? closes[at] : element, kind),
    );
    at = end;
  }
  // Elements whose words are all deleted go with them.
  if (a < b) {
    final dropped = <(int, int)>[];
    for (final chunk in chunks) {
      final element = chunk.element;
      if (chunk.kind != _Kind.open || element == null) continue;
      if (element.start < from || element.end > to) continue;
      if (dropped.isNotEmpty && element.start < dropped.last.$2) continue;
      final holds = gone.any(
        (t) => t.start >= element.start && t.end <= element.end && !t.virtual,
      );
      if (holds && _droppable(element)) {
        dropped.add((element.start, element.end));
      }
    }
    if (dropped.isNotEmpty) {
      chunks.removeWhere((chunk) {
        final element = chunk.element;
        if (element == null) return false;
        final start = chunk.kind == _Kind.close
            ? element.closeStart
            : element.start;
        return dropped.any((r) => start >= r.$1 && start < r.$2);
      });
    }
  }
  chunks.removeWhere(
    (chunk) =>
        chunk.kind == _Kind.text &&
        decodeEntities(chunk.text).runes.every(isBlank) &&
        (a < b || inserted.isNotEmpty),
  );
  // Where the new words go.
  var insertAt = 0;
  var text = '';
  if (inserted.isNotEmpty) {
    final fmt = inserted.first.fmt;
    if (inserted.any((t) => t.fmt != fmt)) return null;
    text = _write(inserted, gone, writeAtom);
    final stack = <XEl>[];
    if (a > 0) {
      for (
        var e = tokens[a - 1].parent;
        e != null && e.start >= site.contentStart && e.end <= site.contentEnd;
        e = e.parent
      ) {
        stack.insert(0, e);
      }
    }
    final joins =
        b < tokens.length && !tokens[b].isSpace && !inserted.last.isSpace;
    // Whether they begin the word whose end follows them.
    final opens =
        joins && _isWord(tokens[b]) && (a == 0 || !_isWord(tokens[a - 1]));
    final (lowest, highest) = _blockOf(
      chunks,
      starts:
          a == 0 || tokens[a - 1].virtual || (joins && tokens[a - 1].isSpace),
      joins: joins,
    );
    int? best;
    var bestStack = const <XEl>[];
    var bestDepth = 1 << 30;
    for (var t = 0; t <= chunks.length; t++) {
      var context = Fmt.plain;
      for (final element in stack) {
        context = fmtInside(element, context, notes);
      }
      if (t >= lowest &&
          t <= highest &&
          context == fmt &&
          (stack.length < bestDepth ||
              // One word with what follows is written next to it: not in the
              // inline of the word before, where two of a kind touch.
              (opens && stack.length == bestDepth))) {
        best = t;
        bestStack = [...stack];
        bestDepth = stack.length;
      }
      if (t == chunks.length) break;
      final chunk = chunks[t];
      if (chunk.kind == _Kind.open && chunk.element != null) {
        stack.add(chunk.element!);
      } else if (chunk.kind == _Kind.close && stack.isNotEmpty) {
        stack.removeLast();
      }
    }
    if (best == null) return null;
    insertAt = best;
    if (inserted.any((t) => t is CutTok)) {
      text = text.replaceAll(_cutMark, cutAround(source, bestStack, cutCore!));
    }
  }
  final out = StringBuffer();
  for (var t = 0; t <= chunks.length; t++) {
    if (t == insertAt) out.write(text);
    if (t < chunks.length) out.write(chunks[t].text);
  }
  return Splice(from, to, out.toString());
}

bool _isWord(Tok token) => token.atom == null && !token.isSpace;

/// Between which of [chunks] new words can go: they stay in the block of the
/// words they follow, or, where they are the first of a block ([starts]), go
/// inside the first block there is, or the last when they are one word with
/// what follows ([joins]). Never between two paragraphs, where no block
/// holds them.
(int, int) _blockOf(
  List<_Chunk> chunks, {
  required bool starts,
  required bool joins,
}) {
  bool isBlock(_Chunk chunk) =>
      chunk.element != null && blockTags.contains(chunk.element!.local);
  var lowest = 0;
  if (starts && joins) {
    lowest = chunks.lastIndexWhere(isBlock) + 1;
  } else if (starts) {
    while (true) {
      final next = chunks.indexWhere(isBlock, lowest);
      if (next < 0 || chunks[next].kind != _Kind.open) break;
      lowest = next + 1;
    }
  }
  final end = chunks.indexWhere(isBlock, lowest);
  return (lowest, end < 0 ? chunks.length : end);
}

/// Stands for a cut between two blocks until the place it is written at is
/// known.
const String _cutMark = '\uE0FE';

String _write(List<Tok> tokens, List<OTok> gone, AtomWriter writeAtom) {
  final out = StringBuffer();
  final run = StringBuffer();
  void flush() {
    if (run.isEmpty) return;
    out.write(escapeText(run.toString()));
    run.clear();
  }

  for (final token in tokens) {
    if (token is CutTok) {
      flush();
      out.write(_cutMark);
    } else if (token.atom == null) {
      run.writeCharCode(token.cp);
    } else {
      flush();
      out.write(writeAtom(token, gone));
    }
  }
  flush();
  return out.toString();
}

Iterable<String> _ids(XEl element) sync* {
  if (element.id.isNotEmpty) yield element.id;
  for (final inner in element.descendants) {
    if (inner.id.isNotEmpty) yield inner.id;
  }
}

bool _droppable(XEl element) {
  bool ok(XEl e) =>
      e.id.isEmpty &&
      (dressTags.contains(e.local) ||
          const {'br', 'img', 'image', 'svg'}.contains(e.local));
  return ok(element) && element.descendants.every(ok);
}

int _tagEnd(String source, int at) {
  if (source.startsWith('<!--', at)) return source.indexOf('-->', at) + 3;
  if (source.startsWith('<![CDATA[', at)) return source.indexOf(']]>', at) + 3;
  var i = at + 1;
  while (i < source.length) {
    final c = source.codeUnitAt(i);
    if (c == 0x3E) return i + 1;
    if (c == 0x22 || c == 0x27) {
      i = source.indexOf(String.fromCharCode(c), i + 1);
      if (i < 0) return source.length;
    }
    i++;
  }
  return source.length;
}

enum _Kind { text, open, close, empty, anchor }

final class _Chunk {
  const new(this.text, this.element, this.kind);

  final String text;
  final XEl? element;
  final _Kind kind;
}
