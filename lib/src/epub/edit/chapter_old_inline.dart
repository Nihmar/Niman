/// The inside of one block of the book's XHTML, read the way the converter
/// reads it (#1534): its characters and its pictures, notes and breaks, in
/// order, each with where its source stands and the formatting it has.
library;

import 'package:niman/src/epub/edit/chapter_entities.dart';
import 'package:niman/src/epub/edit/chapter_lock.dart';
import 'package:niman/src/epub/edit/chapter_markup.dart';
import 'package:niman/src/epub/edit/chapter_rules.dart';
import 'package:niman/src/epub/edit/chapter_site.dart';
import 'package:niman/src/epub/edit/chapter_tokens.dart';
import 'package:niman/src/markdown/from_html/html_markdown.dart';

/// What a block's inside says.
final class OldRun {
  /// A run of [tokens] over the [elements] inside it; [lock] says why it
  /// cannot be edited, when it cannot.
  const new(this.tokens, this.elements, this.lock);

  /// What is read, in order.
  final List<OTok> tokens;

  /// Every element inside, in document order.
  final List<XEl> elements;

  /// Why the block is not edited; null when it is.
  final ChapterLock? lock;
}

/// The key of the picture `img` writes, or null when the converter writes
/// none: its source and its alt text, as the Markdown says them.
String? pictureKey(XEl element, bool Function(String src) inBook) {
  final img = element.local == 'svg'
      ? element.descendants.where((e) => e.local == 'image').firstOrNull
      : element;
  if (img == null) return null;
  final srcset = HtmlMarkdown.largestOfSrcset(img.attr('srcset') ?? '');
  final src = [
    img.attr('src'),
    img.attr('xlink:href'),
    img.attr('href'),
    srcset,
  ].firstWhere((s) => s != null && s.isNotEmpty, orElse: () => null);
  if (src == null || !inBook(src)) return null;
  final alt = (img.attr('alt') ?? '').replaceAll(RegExp(r'\s+'), ' ');
  return 'img:$src\u0001$alt';
}

/// The key of the formula an SVG carries, or null when it carries none.
String? mathKey(XEl element) {
  if (element.local != 'svg') return null;
  final tex = element.attr('aria-label')?.trim();
  if (tex == null || tex.isEmpty) return null;
  final display = element.classes.contains('math-display');
  return 'math:${display ? 'D' : 'I'}:$tex';
}

/// Reads blocks of one chapter.
final class OldInlineReader {
  /// A reader of [doc], which knows [notes] and which pictures the book
  /// has.
  const new(this.doc, this.notes, this.pictureInBook);

  /// The chapter.
  final XDoc doc;

  /// Its notes.
  final NoteRules notes;

  /// Whether a picture, by its `src` as written, is in the book.
  final bool Function(String src) pictureInBook;

  /// The inside of [nodes]; with [flatten] the blocks directly in it run
  /// into one text, as an item's or a note's do; with [line] a `<br>` is a
  /// space, as it is in a heading or a cell.
  OldRun read(List<XNode> nodes, {bool flatten = false, bool line = false}) {
    final reader = _Reader(this, line: line);
    for (final node in nodes) {
      if (flatten && node is XEl && blockTags.contains(node.local)) {
        reader
          ..element(node, Fmt.plain, null, block: true)
          ..gap(node);
      } else {
        reader.node(node, Fmt.plain, null);
      }
    }
    return reader.done();
  }

  /// The inside of the blocks [sites] as one text: the words of the first,
  /// a joint, the words of the second…
  OldRun readJoined(List<Site> sites) {
    final reader = _Reader(this, line: false);
    for (final (i, site) in sites.indexed) {
      if (i > 0) reader.joint(sites[i - 1], site);
      for (final node in site.content) {
        if (site.flatten && node is XEl && blockTags.contains(node.local)) {
          reader
            ..element(node, Fmt.plain, null, block: true)
            ..gap(node);
        } else {
          reader.node(node, Fmt.plain, null);
        }
      }
    }
    return reader.done();
  }
}

final class _Reader {
  new(this.owner, {required this.line});

  final OldInlineReader owner;
  final bool line;
  final List<OTok> tokens = <OTok>[];
  final List<XEl> elements = <XEl>[];
  ChapterLock? lock;

  String get source => owner.doc.source;

  OldRun done() {
    while (tokens.isNotEmpty && tokens.last.isSpace) {
      tokens.removeLast();
    }
    settleSpaces(tokens);
    for (var i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      if (t.joint &&
          ((i > 0 && tokens[i - 1].isBreak) ||
              (i + 1 < tokens.length && tokens[i + 1].isBreak))) {
        lock ??= const ChapterLock(
          ChapterLockReason.severalElements,
          'a line break stands where two blocks are joined',
        );
      }
    }
    return OldRun(tokens, elements, lock);
  }

  /// The place the block [next] runs into the block [prev] before it.
  void joint(Site prev, Site next) {
    // A white space that ends the first block stays where it is, inside an
    // element or not: the cut is never inside one.
    final spaced =
        tokens.isNotEmpty && tokens.last.isSpace && !tokens.last.virtual;
    if (spaced) tokens.removeLast();
    final start = prev.contentEnd;
    // The ids of what stood between the two words: the tags of the second
    // block, an anchor between the blocks.
    final ids = [
      for (final e in owner.doc.elements)
        if (e.start >= start && e.start < next.contentStart && e.id.isNotEmpty)
          e.id,
    ];
    tokens.add(OTok.joint(start, next.contentStart, ids)..spaced = spaced);
  }

  void gap(XEl after) {
    if (tokens.isEmpty || tokens.last.isSpace || tokens.last.isBreak) return;
    tokens.add(OTok.gap(after.end, null));
  }

  void node(XNode node, Fmt fmt, XEl? parent, {bool code = false}) {
    switch (node) {
      case XText():
        _text(node, fmt, parent);
      case XCdata():
        // The HTML the converter reads takes a CDATA section for a comment.
        break;
      case XOther():
        break;
      case XEl():
        element(node, fmt, parent, code: code);
    }
  }

  void element(
    XEl el,
    Fmt fmt,
    XEl? parent, {
    bool block = false,
    bool code = false,
  }) {
    elements.add(el);
    final name = el.local;
    if (name == 'script' || name == 'style' || name == 'head') {
      lock ??= ChapterLock(
        ChapterLockReason.foreignElement,
        'it holds a <$name>',
      );
      return;
    }
    if (name == 'br') return _break(el, parent, fmt);
    if (name == 'img' || name == 'image') return _picture(el, parent, fmt);
    if (name == 'svg') return _svg(el, parent, fmt);
    if (name == 'input') return;
    if (name == 'a') return _link(el, fmt, parent, code);
    if (name == 'sup' && !code && _noteInSup(el, fmt, parent)) return;
    if (!block && !dressTags.contains(name)) {
      lock ??= name == 'math'
          ? const ChapterLock(ChapterLockReason.mathml, 'it holds MathML')
          : ChapterLock(
              ChapterLockReason.foreignElement,
              'it holds a <${el.name}>',
            );
    }
    var next = fmt;
    if (!code) {
      final flag = formatOf(el);
      if (flag != 0) next = nestedFmt(fmt, flag);
    }
    final inCode = code || formatOf(el) == fmtCode;
    for (final child in el.children) {
      node(child, next, el, code: inCode);
    }
  }

  void _link(XEl el, Fmt fmt, XEl? parent, bool code) {
    if (owner.notes.backlinks.contains(el)) return;
    final cited = owner.notes.cites(el);
    if (cited != null) {
      tokens.add(OTok.atom('note:$cited', el, parent, fmt));
      return;
    }
    final href = el.attr('href');
    final next = !code && href != null && href.isNotEmpty
        ? fmt.inLink(href)
        : fmt;
    for (final child in el.children) {
      node(child, next, el, code: code);
    }
  }

  bool _noteInSup(XEl sup, Fmt fmt, XEl? parent) {
    final links = sup.descendants.where((e) => e.local == 'a').toList();
    if (links.length != 1) return false;
    final id = owner.notes.cites(links.single);
    if (id == null) return false;
    if (textOf(sup, source).trim() != textOf(links.single, source).trim()) {
      return false;
    }
    tokens.add(OTok.atom('note:$id', sup, parent, fmt));
    return true;
  }

  void _break(XEl el, XEl? parent, Fmt fmt) {
    if (line) {
      _space(el.start, el.end, parent, fmt);
      return;
    }
    if (tokens.isNotEmpty &&
        tokens.last.isSpace &&
        !tokens.last.virtual &&
        !tokens.last.joint) {
      tokens.removeLast();
    }
    if (tokens.isEmpty) {
      // A break that opens a block writes nothing the text keeps.
      tokens.add(OTok.atom(breakKey, el, parent, fmt));
      return;
    }
    tokens.add(OTok.atom(breakKey, el, parent, fmt));
  }

  void _picture(XEl el, XEl? parent, Fmt fmt) {
    final key = pictureKey(el, owner.pictureInBook);
    if (key == null) {
      lock ??= const ChapterLock(
        ChapterLockReason.missingPicture,
        'it holds a picture the book does not have',
      );
      return;
    }
    tokens.add(OTok.atom(key, el, parent, fmt));
  }

  void _svg(XEl el, XEl? parent, Fmt fmt) {
    final key = mathKey(el) ?? pictureKey(el, owner.pictureInBook);
    if (key == null) {
      lock ??= const ChapterLock(ChapterLockReason.svg, 'it holds an SVG');
      return;
    }
    tokens.add(OTok.atom(key, el, parent, fmt));
  }

  void _text(XText node, Fmt fmt, XEl? parent) {
    var at = node.start;
    final end = node.end;
    while (at < end) {
      var length = 1;
      String text;
      final unit = source.codeUnitAt(at);
      if (unit == 0x26) {
        final entity = entityAt(source, at);
        if (entity != null && entity.end <= end) {
          text = entity.text;
          length = entity.end - at;
        } else {
          text = '&';
        }
      } else if (unit >= 0xD800 &&
          unit < 0xDC00 &&
          at + 1 < end &&
          source.codeUnitAt(at + 1) >= 0xDC00 &&
          source.codeUnitAt(at + 1) < 0xE000) {
        text = source.substring(at, at + 2);
        length = 2;
      } else {
        text = source[at];
      }
      _runes(text, at, at + length, fmt, parent);
      at += length;
    }
  }

  void _runes(String text, int start, int end, Fmt fmt, XEl? parent) {
    var first = true;
    for (final rune in text.runes) {
      final from = first ? start : end;
      if (isBlank(rune)) {
        _space(from, end, parent, fmt);
      } else {
        tokens.add(OTok.char(rune, from, end, parent, fmt));
      }
      first = false;
    }
  }

  void _space(int start, int end, XEl? parent, Fmt fmt) {
    if (tokens.isEmpty || tokens.last.isBreak) return;
    final last = tokens.last;
    if (last.isSpace) {
      if (last.joint && last.end != start) last.spaced = true;
      if (!last.virtual && last.end == start) last.end = end;
      return;
    }
    tokens.add(OTok.char(0x20, start, end, parent, fmt));
  }
}
