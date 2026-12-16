/// Reads a chapter's XHTML into [XDoc] (#1534).
///
/// Only well-formed XML is read: every start tag has its end tag, in order.
/// A chapter that is not is not edited, whatever the HTML parser the reader
/// uses would have made of it.
library;

import 'package:niman/src/epub/edit/chapter_markup.dart';

/// What was wrong with a chapter's markup, and where.
final class ChapterMarkupError implements Exception {
  /// A fault [message] at [offset].
  const new(this.message, this.offset);

  /// What is wrong.
  final String message;

  /// Where in the chapter's text.
  final int offset;

  @override
  String toString() => 'ChapterMarkupError: $message at $offset';
}

/// The tree of [source].
///
/// Throws [ChapterMarkupError] when it is not well-formed.
XDoc parseChapterMarkup(String source) {
  final top = <XNode>[];
  final open = <XEl>[];
  XEl? body;
  void add(XNode node) {
    if (open.isEmpty) {
      top.add(node);
    } else {
      node.parent = open.last;
      open.last.children.add(node);
    }
  }

  final length = source.length;
  var at = 0;
  while (at < length) {
    if (source.codeUnitAt(at) != 0x3C /* < */ ) {
      var next = source.indexOf('<', at);
      if (next < 0) next = length;
      add(XText(at, next));
      at = next;
      continue;
    }
    if (at + 1 >= length) throw ChapterMarkupError('a lone <', at);
    final c = source.codeUnitAt(at + 1);
    if (c == 0x21 /* ! */ ) {
      final end = _bang(source, at);
      add(
        source.startsWith('<![CDATA[', at) ? XCdata(at, end) : XOther(at, end),
      );
      at = end;
    } else if (c == 0x3F /* ? */ ) {
      final end = _find(source, '?>', at + 2);
      add(XOther(at, end));
      at = end;
    } else if (c == 0x2F /* / */ ) {
      final close = source.indexOf('>', at + 2);
      if (close < 0) throw ChapterMarkupError('an end tag with no end', at);
      final name = source.substring(at + 2, close).trim();
      if (open.isEmpty || open.last.name != name) {
        throw ChapterMarkupError('</$name> closes nothing', at);
      }
      open.removeLast()
        ..closeStart = at
        ..end = close + 1;
      at = close + 1;
    } else if (_isNameStart(c)) {
      final element = _startTag(source, at);
      add(element);
      body ??= element.local == 'body' ? element : null;
      at = element.openEnd;
      if (!element.selfClosed) open.add(element);
    } else {
      throw ChapterMarkupError('a < that opens nothing', at);
    }
  }
  if (open.isNotEmpty) {
    throw ChapterMarkupError('<${open.last.name}> is never closed', length);
  }
  return XDoc(source, top, body);
}

/// The end of the `<!…>` construct at [at]: a comment, a CDATA section, or
/// the doctype with its internal subset.
int _bang(String source, int at) {
  if (source.startsWith('<!--', at)) return _find(source, '-->', at + 4);
  if (source.startsWith('<![CDATA[', at)) return _find(source, ']]>', at + 9);
  var depth = 0;
  for (var i = at + 2; i < source.length; i++) {
    final c = source.codeUnitAt(i);
    if (c == 0x5B /* [ */ ) depth++;
    if (c == 0x5D /* ] */ ) depth--;
    if (c == 0x22 || c == 0x27) {
      final close = source.indexOf(String.fromCharCode(c), i + 1);
      if (close < 0) break;
      i = close;
    }
    if (c == 0x3E /* > */ && depth <= 0) return i + 1;
  }
  throw ChapterMarkupError('a declaration with no end', at);
}

int _find(String source, String end, int from) {
  final at = source.indexOf(end, from);
  if (at < 0) throw ChapterMarkupError('no $end', from);
  return at + end.length;
}

/// The element whose start tag opens at [at].
XEl _startTag(String source, int at) {
  final length = source.length;
  var i = at + 1;
  while (i < length &&
      !_isSpace(source.codeUnitAt(i)) &&
      !_endsTag(source, i)) {
    i++;
  }
  final name = source.substring(at + 1, i);
  final attributes = <XAttr>[];
  while (true) {
    while (i < length && _isSpace(source.codeUnitAt(i))) {
      i++;
    }
    if (i >= length) throw ChapterMarkupError('<$name has no end', at);
    final c = source.codeUnitAt(i);
    if (c == 0x3E /* > */ ) {
      return XEl(
        name,
        at,
        i + 1,
        attributes: attributes,
        openEnd: i + 1,
        closeStart: -1,
      );
    }
    if (c == 0x2F /* / */ ) {
      if (i + 1 >= length || source.codeUnitAt(i + 1) != 0x3E) {
        throw ChapterMarkupError('a stray / in <$name', i);
      }
      return XEl(
        name,
        at,
        i + 2,
        attributes: attributes,
        openEnd: i + 2,
        closeStart: i + 2,
      );
    }
    final nameStart = i;
    while (i < length &&
        !_isSpace(source.codeUnitAt(i)) &&
        source.codeUnitAt(i) != 0x3D /* = */ &&
        !_endsTag(source, i)) {
      i++;
    }
    final attribute = source.substring(nameStart, i);
    while (i < length && _isSpace(source.codeUnitAt(i))) {
      i++;
    }
    if (i >= length || source.codeUnitAt(i) != 0x3D || attribute.isEmpty) {
      throw ChapterMarkupError('$attribute has no value in <$name', nameStart);
    }
    i++;
    while (i < length && _isSpace(source.codeUnitAt(i))) {
      i++;
    }
    if (i >= length) throw ChapterMarkupError('<$name has no end', at);
    final quote = source.codeUnitAt(i);
    if (quote != 0x22 && quote != 0x27) {
      throw ChapterMarkupError('$attribute is not quoted in <$name', i);
    }
    final close = source.indexOf(String.fromCharCode(quote), i + 1);
    if (close < 0) throw ChapterMarkupError('a quote never closes', i);
    attributes.add(
      XAttr(source, attribute, nameStart, close + 1, i + 1, close),
    );
    i = close + 1;
  }
}

bool _endsTag(String source, int i) {
  final c = source.codeUnitAt(i);
  return c == 0x3E ||
      (c == 0x2F && i + 1 < source.length && source.codeUnitAt(i + 1) == 0x3E);
}

bool _isSpace(int c) => c == 0x20 || c == 0x09 || c == 0x0A || c == 0x0D;

bool _isNameStart(int c) =>
    (c >= 0x41 && c <= 0x5A) ||
    (c >= 0x61 && c <= 0x7A) ||
    c == 0x5F ||
    c == 0x3A ||
    c > 0x7F;
