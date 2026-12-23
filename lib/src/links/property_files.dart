/// The files a note names in its properties (#1579): `cover: assets/dune.jpg`,
/// `ocr: "[[Lease (scan).pdf]]"`.
///
/// A property is no link the note offers, but its value is a use of the file
/// it names: the index keeps an edge for it and a rename or a move rewrites
/// it. One reading for both, off the YAML the frontmatter is parsed into, so
/// a value is written back in the form — quotes, brackets, list — it has.
library;

import 'package:niman/src/core/files.dart' show isMarkdownNote;
import 'package:niman/src/core/percent.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/parser.dart';
import 'package:yaml/yaml.dart';

/// One value of a property that can name a file.
final class PropertyFile {
  const new _({
    required this.start,
    required this.end,
    required this.href,
    required this.link,
    required this._written,
    required this._text,
    required this._style,
    required this._inFlow,
  });

  /// Where the value starts in the note, its quotes included.
  final int start;

  /// Where the value ends.
  final int end;

  /// What it names, as a Markdown href says it: percent-encoded, with its
  /// `#fragment`. The path is read as one, beside the note first and then
  /// from the library.
  final String href;

  /// The link the value is — `[[…]]`, `![[…]]`, `[t](p)` — or null for a
  /// path written on its own.
  final ParsedLink? link;

  /// The value as written.
  final String _written;

  /// The value as YAML reads it, an unquoted `[[…]]` as its text.
  final String _text;

  /// How it is written; null for an unquoted `[[…]]`, a list to YAML.
  final ScalarStyle? _style;

  /// Whether it is inside a `[a, b]` or a `{k: v}`.
  final bool _inFlow;

  /// The path written on its own, and the `#fragment` after it, empty when
  /// there is none: what [href] says percent-encoded.
  ({String path, String fragment}) get path {
    final hash = _placeAt(_text);
    return hash == -1
        ? (path: _text, fragment: '')
        : (path: _text.substring(0, hash), fragment: _text.substring(hash));
  }

  /// The YAML that says [value] where this one is, quoted as this one is and
  /// quoted when it has to be.
  String rewritten(String value) => switch (_style) {
    null => _isUnquotedLink(value) ? value : yamlDoubleQuoted(value),
    ScalarStyle.DOUBLE_QUOTED => yamlDoubleQuoted(value),
    ScalarStyle.SINGLE_QUOTED => "'${value.replaceAll("'", "''")}'",
    // A block's one line, under its `|` or `>`, is written as it reads.
    ScalarStyle.LITERAL || ScalarStyle.FOLDED => _written.replaceRange(
      _written.lastIndexOf(_text),
      null,
      value,
    ),
    _ => yamlString(value, inFlow: _inFlow),
  };

  static bool _isUnquotedLink(String value) => yamlReadsBack(
    value,
    (read) => read is YamlList && _unquotedLink(read) == value,
  );
}

/// The keys whose values are names, never files: a note titled `map.png` is
/// not a use of the picture.
const Set<String> _names = {'title', 'aliases', 'tags'};

/// The files named in the properties of the note [text], their offsets in
/// it; none when it has no frontmatter, or one that does not parse.
List<PropertyFile> propertyFilesOf(String text) {
  final block = frontmatterBlock(text);
  if (block == null) return const <PropertyFile>[];
  final document = readFrontmatterBlock(block.text).document;
  return document == null
      ? const <PropertyFile>[]
      : propertyFilesIn(document, offset: text.indexOf('\n') + 1);
}

/// The files named in the frontmatter [document], whose text starts at
/// [offset] of the note.
List<PropertyFile> propertyFilesIn(YamlMap document, {int offset = 0}) {
  final found = <int, PropertyFile>{};
  void add(
    YamlNode node,
    String text,
    ScalarStyle? style, {
    required bool inFlow,
  }) {
    final raw = node.span.text;
    // The `&anchor` and the `!tag` before a scalar stay where they are.
    final skipped = style == null
        ? 0
        : _properties.matchAsPrefix(raw)?.end ?? 0;
    final start = offset + node.span.start.offset + skipped;
    // An alias is the value its anchor names, met twice.
    if (found.containsKey(start)) return;
    final file = _fileOf(
      text.trim(),
      start: start,
      written: raw.substring(skipped),
      style: style,
      inFlow: inFlow,
    );
    if (file != null) found[start] = file;
  }

  void walk(YamlNode node, {required bool inFlow}) {
    switch (node) {
      case YamlMap(:final nodes, :final style):
        final flow = inFlow || style == CollectionStyle.FLOW;
        for (final child in nodes.values) {
          walk(child, inFlow: flow);
        }
      case YamlList(:final nodes, :final style):
        if (_unquotedLink(node) case final link?) {
          add(node, link, null, inFlow: inFlow);
          return;
        }
        final flow = inFlow || style == CollectionStyle.FLOW;
        for (final child in nodes) {
          walk(child, inFlow: flow);
        }
      case YamlScalar(:final String value, :final style):
        add(node, value, style, inFlow: inFlow);
      case YamlNode():
        break;
    }
  }

  for (final MapEntry(key: name, value: node) in document.nodes.entries) {
    final key = '${name is YamlNode ? name.value : name}'.trim().toLowerCase();
    if (!_names.contains(key)) walk(node, inFlow: false);
  }
  return found.values.toList();
}

/// The text of `[[…]]` or `![[…]]` written without quotes, which YAML reads
/// as a list in a list; null for any other [list].
String? _unquotedLink(YamlList list) {
  if (list.style != CollectionStyle.FLOW || list.nodes.length != 1) return null;
  final inner = list.nodes.single;
  if (inner is! YamlList || inner.nodes.length != 1) return null;
  if (inner.nodes.single is! YamlScalar) return null;
  final written = list.span.text;
  return _brackets.hasMatch(written) ? written : null;
}

PropertyFile? _fileOf(
  String text, {
  required int start,
  required String written,
  required ScalarStyle? style,
  required bool inFlow,
}) {
  if (text.isEmpty || text.contains('\n')) return null;
  final block = style == ScalarStyle.LITERAL || style == ScalarStyle.FOLDED;
  // A block's line folded over several is not written as it reads.
  if (block && !written.endsWith(text)) return null;
  final link = _linkOf(text);
  final href = switch (link) {
    null => _hrefOfPath(text),
    WikiLink(:final ref) => percentEncoded(ref.target),
    MarkdownLink(:final href) => href.trim(),
  };
  if (href == null || !_namesFile(href)) return null;
  return PropertyFile._(
    start: start,
    end: start + written.length,
    href: href,
    link: link,
    written: written,
    text: text,
    style: style,
    inFlow: inFlow,
  );
}

/// The link [text] is from its first character to its last, or null.
ParsedLink? _linkOf(String text) {
  if (!text.startsWith('[') && !text.startsWith('![')) return null;
  final links = parseLinks(text, includeEmbeds: true);
  if (links.length != 1) return null;
  final link = links.single;
  return link.start == 0 && link.end == text.length ? link : null;
}

/// The path [text], written on its own, as a href; null when it is an
/// address or a number.
String? _hrefOfPath(String text) {
  if (LinkPaths.hasScheme(text) || num.tryParse(text) != null) return null;
  final hash = _placeAt(text);
  if (hash == -1) return percentEncoded(text);
  return '${percentEncoded(text.substring(0, hash))}${text.substring(hash)}';
}

/// Where the `#fragment` of the path [text] starts, or -1.
///
/// A `#` after a file's extension starts a place in it (`Dune.pdf#page=3`);
/// any other is of the name (`C# notes.png`).
int _placeAt(String text) {
  final hash = text.indexOf('#');
  return hash > 0 && _extension.hasMatch(text.substring(0, hash)) ? hash : -1;
}

/// Whether [href] can name a file of the library that is not a note: it has
/// an extension, as a Markdown link to a file has.
///
/// Without that every word of every property would be looked up, and kept
/// waiting for a file of its name.
bool _namesFile(String href) {
  if (LinkPaths.hasScheme(href) || href.startsWith('#')) return false;
  final path = LinkPaths.markdownTarget(href)?.path;
  return path != null && _extension.hasMatch(path) && !isMarkdownNote(path);
}

final RegExp _extension = RegExp(r'\.[^\s./\\]+$');
final RegExp _brackets = RegExp(r'^!?\[\[[^\[\]\n]+\]\]$');
final RegExp _properties = RegExp(r'(?:[&!]\S*\s+)+');
