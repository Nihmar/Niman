/// The pictures a note shows with HTML, `<img src="assets/map.png">` (#1579).
///
/// Not links the note offers — an HTML block's text is none — but uses of a
/// file: the index keeps an edge for each and a rename or a move rewrites
/// it. One reading for both, so what is counted is what is rewritten.
library;

import 'package:niman/src/markdown/block.dart';
import 'package:niman/src/markdown/block_parser.dart';
import 'package:niman/src/markdown/block_scanner.dart';
import 'package:niman/src/markdown/inline/inline_node.dart';
import 'package:niman/src/markdown/inline/inline_scanners.dart';
import 'package:niman/src/markdown/read_block.dart';
import 'package:niman/src/markdown/read_parser.dart';
import 'package:niman/src/markdown/source_buffer.dart';
import 'package:niman/src/markdown/source_map.dart';

/// The `src` of one `<img>`.
final class HtmlImage {
  /// The value [written] over `[start, end)`, which reads as [src].
  const new({
    required this.start,
    required this.end,
    required this.written,
    required this.src,
  });

  /// Where the value starts, its quote included.
  final int start;

  /// Where the value ends, its quote included.
  final int end;

  /// The value as written, quotes included.
  final String written;

  /// The address: the value without its quotes, its character references
  /// read.
  final String src;

  /// Whether [src] is written as a person types a path, spaces and accents
  /// as they are, which a quoted value allows.
  bool get typed =>
      _quote != null && !src.contains('%') && _untypable.hasMatch(src);

  String? get _quote => written.startsWith('"')
      ? '"'
      : written.startsWith("'")
      ? "'"
      : null;

  /// The value that says [address], in the quotes this one has.
  String withSrc(String address) {
    final escaped = address.replaceAll('&', '&amp;');
    return switch (_quote) {
      "'" => "'${escaped.replaceAll("'", '&#39;')}'",
      null when !_needsQuotes.hasMatch(escaped) => escaped,
      _ => '"${escaped.replaceAll('"', '&quot;')}"',
    };
  }

  static final RegExp _untypable = RegExp(r'[^\x21-\x7E]');
  static final RegExp _needsQuotes = RegExp('[\\s"\'=<>`]');
}

/// Whether [text] can hold an `<img>`: a cheap look before a reading.
bool mayHoldHtmlImage(String text) =>
    text.contains('<') && _image.hasMatch(text);

/// The pictures of the HTML [html], their offsets in it. One in a comment,
/// in a script or in another tag's attribute is none.
List<HtmlImage> htmlImagesIn(String html) {
  final out = <HtmlImage>[];
  var at = html.indexOf('<');
  while (at != -1) {
    var next = at + 1;
    if (html.startsWith('<!--', at)) {
      final close = html.indexOf('-->', at + 4);
      if (close == -1) break;
      next = close + 3;
    } else if (_tagName.matchAsPrefix(html, at) case final tag?) {
      final (src, end) = _tag(html, tag.end);
      next = end;
      final name = tag[1]!.toLowerCase();
      if (name == 'img') {
        if (src != null) out.add(src);
      } else if (_rawText.contains(name)) {
        final close = html.indexOf(
          RegExp('</$name', caseSensitive: false),
          end,
        );
        if (close == -1) break;
        next = close + 2;
      }
    }
    at = html.indexOf('<', next);
  }
  return out;
}

/// The `src` of the tag whose attributes start at [from], and where the
/// tag ends; no picture when it is never closed or has no address.
(HtmlImage?, int) _tag(String html, int from) {
  HtmlImage? image;
  var named = false;
  var at = from;
  while (true) {
    final attribute = _attribute.matchAsPrefix(html, at);
    if (attribute == null) break;
    at = attribute.end;
    // The first one counts, as a browser reads a tag that repeats it.
    if (named || attribute[1]!.toLowerCase() != 'src') continue;
    named = true;
    final written = attribute[2];
    if (written == null) continue;
    final quoted = written.startsWith('"') || written.startsWith("'");
    final src = _decoded(
      quoted ? written.substring(1, written.length - 1) : written,
    ).trim();
    if (src.isEmpty || src.contains('\n')) continue;
    image = HtmlImage(
      start: at - written.length,
      end: at,
      written: written,
      src: src,
    );
  }
  final close = _close.matchAsPrefix(html, at);
  return close == null ? (null, at) : (image, close.end);
}

/// [value] with its character references read.
String _decoded(String value) {
  if (!value.contains('&')) return value;
  final out = StringBuffer();
  var at = 0;
  while (at < value.length) {
    final entity = value.codeUnitAt(at) == 0x26
        ? InlineScanners.entity(value, at)
        : null;
    out.write(entity?.$1 ?? value[at]);
    at = entity?.$2 ?? at + 1;
  }
  return out.toString();
}

/// The pictures in HTML of the block [read] of [buffer], their offsets in
/// the note: in a line of text and in an HTML block, a quote's or an item's
/// included. One in code is none.
List<HtmlImage> htmlImagesOfBlock(ReadBlock read, SourceBuffer buffer) {
  final out = <HtmlImage>[];
  void add(String html, int at, SourceMap map) {
    for (final image in htmlImagesIn(html)) {
      final first = map.positionOf(at + image.start);
      final last = map.positionOf(at + image.end - 1);
      if (first == null || last == null) continue;
      out.add(
        HtmlImage(
          start: buffer.offsetOfLine(first.line) + first.column,
          end: buffer.offsetOfLine(last.line) + last.column + 1,
          written: image.written,
          src: image.src,
        ),
      );
    }
  }

  read
    ..forEachInline((inline) {
      final stack = <InlineNode>[...inline.nodes.reversed];
      while (stack.isNotEmpty) {
        final node = stack.removeLast();
        if (node is HtmlNode) {
          add(
            inline.text.substring(node.start, node.end),
            node.start,
            inline.map,
          );
        } else if (node is InlineContainer) {
          stack.addAll(node.children.reversed);
        }
      }
    })
    ..forEachLeaf((leaf) {
      if (leaf.kind != BlockKind.html) return;
      final map = SourceMap();
      var length = 0;
      for (final (at, span) in leaf.node.lines.indexed) {
        map.add(length, leaf.lines[at].length, span.line, span.start);
        length += leaf.lines[at].length + 1;
      }
      add(leaf.lines.join('\n'), 0, map);
    });
  return out;
}

/// The pictures in HTML of the note [text], their offsets in it.
List<HtmlImage> htmlImagesOf(String text) {
  if (!mayHoldHtmlImage(text)) return const <HtmlImage>[];
  final buffer = SourceBuffer.fromText(text);
  final parser = ReadParser();
  final scope = DocumentScope.ofLines(buffer, 0, const <int>[]);
  return [
    for (final block in BlockScanner(buffer).index.blocks)
      if (canHoldHtml(block.kind) &&
          mayHoldHtmlImage(BlockParser.blockText(block, buffer)))
        ...htmlImagesOfBlock(parser.read(block, buffer, scope: scope), buffer),
  ];
}

/// Whether a block of [kind] can have HTML in it.
bool canHoldHtml(BlockKind kind) =>
    kind == BlockKind.html || blockHasInlineText(kind);

final RegExp _image = RegExp(r'<img(?=[\s/>])', caseSensitive: false);

final RegExp _tagName = RegExp(r'<([a-zA-Z][^\s/>]*)');

/// The elements whose text is no HTML.
const Set<String> _rawText = {'script', 'style', 'textarea', 'title'};

/// One attribute: its name, and its value as written when it has one.
final RegExp _attribute = RegExp(
  r'''[\s/]*([^\s"'>/=]+)(?:\s*=\s*("[^"]*"|'[^']*'|[^\s"'=<>`]+))?''',
);

final RegExp _close = RegExp(r'[\s/]*>');
