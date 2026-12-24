/// What a note names in its properties: the notes it links to,
/// `place: "[[Port Cinder]]"` (#1588), and the files it uses,
/// `cover: assets/dune.jpg`, `ocr: "[[Lease (scan).pdf]]"` (#1579).
///
/// A link to a note is one wherever it is written; the name of a file is a
/// use of it, no link the note offers. The index keeps an edge for both and a
/// rename or a move rewrites them. One reading for all, off the YAML the
/// frontmatter is parsed into, so a value is written back in the form —
/// quotes, brackets, list — it has.
library;

import 'package:niman/src/core/files.dart' show isMarkdownNote;
import 'package:niman/src/core/percent.dart';
import 'package:niman/src/frontmatter/parser.dart';
import 'package:niman/src/frontmatter/yaml_scalar.dart';
import 'package:niman/src/links/link_kind.dart';
import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/parser.dart';
import 'package:yaml/yaml.dart';

/// One value of a property that links to a note or can name a file.
final class PropertyLink {
  const new _({
    required this.key,
    required this.start,
    required this.end,
    required this.target,
    required this.link,
    required this._written,
    required this.text,
    required this._style,
    required this._inFlow,
  });

  /// The property it is a value of, as written; one inside another is told
  /// after a dot, `author.name`.
  final String key;

  /// Where the value starts in the note, its quotes included.
  final int start;

  /// Where the value ends.
  final int end;

  /// What it names, as a link of its [kind] says it: the target of a
  /// `[[…]]`, or a href, percent-encoded and with its `#fragment`.
  final String target;

  /// The link the value is — `[[…]]`, `![[…]]`, `[t](p)` — or null for a
  /// path written on its own. One in a property of [_byName] is a wikilink
  /// without its brackets ([bare]).
  final ParsedLink? link;

  /// Whether [link] is a wikilink written without its brackets.
  bool get bare => link is WikiLink && !text.contains('[[');

  /// How the index tells its edge.
  LinkKind get kind => switch (link) {
    WikiLink(:final ref) =>
      bare || _namesFile(ref.target) ? LinkKind.propWiki : LinkKind.propNote,
    MarkdownLink(:final href)
        when isMarkdownNote(LinkPaths.markdownTarget(href)!.path) =>
      LinkKind.propNoteMd,
    _ => LinkKind.prop,
  };

  /// The value as written.
  final String _written;

  /// The value as YAML reads it, an unquoted `[[…]]` as its text.
  final String text;

  /// How it is written; null for an unquoted `[[…]]`, a list to YAML.
  final ScalarStyle? _style;

  /// Whether it is inside a `[a, b]` or a `{k: v}`.
  final bool _inFlow;

  /// The path written on its own, and the `#fragment` after it, empty when
  /// there is none: what [target] says percent-encoded.
  ({String path, String fragment}) get path {
    final hash = _placeAt(text);
    return hash == -1
        ? (path: text, fragment: '')
        : (path: text.substring(0, hash), fragment: text.substring(hash));
  }

  /// The YAML that says [value] where this one is, quoted as this one is and
  /// quoted when it has to be.
  String rewritten(String value) => switch (_style) {
    null => _isUnquotedLink(value) ? value : yamlDoubleQuoted(value),
    ScalarStyle.DOUBLE_QUOTED => yamlDoubleQuoted(value),
    ScalarStyle.SINGLE_QUOTED => "'${value.replaceAll("'", "''")}'",
    // A block's one line, under its `|` or `>`, is written as it reads.
    ScalarStyle.LITERAL || ScalarStyle.FOLDED => _written.replaceRange(
      _written.lastIndexOf(text),
      null,
      value,
    ),
    _ => yamlString(value, inFlow: _inFlow),
  };

  /// Whether `[[…]]` can stay without quotes. A comma would be two names to
  /// another program.
  static bool _isUnquotedLink(String value) =>
      !value.contains(',') &&
      yamlReadsBack(
        value,
        (read) => read is YamlList && unquotedLinkOf(read) == value,
      );
}

/// The keys whose values are names, never links or files: a note titled
/// `map.png` is not a use of the picture.
const Set<String> _names = {'title', 'aliases', 'tags'};

/// The keys whose path, written on its own, is read as `[[…]]` is: the one
/// `CompanionNotes.queryOf` reads. Its reader, the index and a rename have to
/// mean the same file.
const Set<String> _byName = {'annotates'};

/// What the properties of the note [text] name, their offsets in
/// it; none when it has no frontmatter, or one that does not parse.
List<PropertyLink> propertyLinksOf(String text) {
  final block = frontmatterBlock(text);
  if (block == null) return const <PropertyLink>[];
  final document = readFrontmatterBlock(block.text).document;
  return document == null
      ? const <PropertyLink>[]
      : propertyLinksIn(document, offset: text.indexOf('\n') + 1);
}

/// What the frontmatter [document] names, whose text starts at
/// [offset] of the note.
List<PropertyLink> propertyLinksIn(YamlMap document, {int offset = 0}) {
  final found = <int, PropertyLink>{};
  void add(
    YamlNode node,
    String text,
    ScalarStyle? style, {
    required String key,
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
    final link = _propertyLinkOf(
      text.trim(),
      key: key,
      start: start,
      written: raw.substring(skipped),
      style: style,
      inFlow: inFlow,
    );
    if (link != null) found[start] = link;
  }

  void walk(YamlNode node, {required String key, required bool inFlow}) {
    switch (node) {
      case YamlMap(:final nodes, :final style):
        final flow = inFlow || style == CollectionStyle.FLOW;
        for (final MapEntry(key: name, value: child) in nodes.entries) {
          walk(child, key: '$key.${_keyOf(name)}', inFlow: flow);
        }
      case YamlList(:final nodes, :final style):
        if (unquotedLinkOf(node) case final link?) {
          add(node, link, null, key: key, inFlow: inFlow);
          return;
        }
        final flow = inFlow || style == CollectionStyle.FLOW;
        for (final child in nodes) {
          walk(child, key: key, inFlow: flow);
        }
      case YamlScalar(:final String value, :final style):
        add(node, value, style, key: key, inFlow: inFlow);
      case YamlNode():
        break;
    }
  }

  for (final MapEntry(key: name, value: node) in document.nodes.entries) {
    final key = _keyOf(name);
    if (_names.contains(key.toLowerCase())) continue;
    walk(node, key: key, inFlow: false);
  }
  return found.values.toList();
}

/// The key [name] of a map, as text.
String _keyOf(Object? name) => '${name is YamlNode ? name.value : name}'.trim();

/// The text of `[[…]]` or `![[…]]` written without quotes, which YAML reads
/// as a list in a list — of several items when the name has a comma; null for
/// any other [list].
String? unquotedLinkOf(YamlList list) {
  if (list.style != CollectionStyle.FLOW || list.nodes.length != 1) return null;
  if (list.nodes.single is! YamlList) return null;
  final written = list.span.text;
  return _brackets.hasMatch(written) ? written : null;
}

PropertyLink? _propertyLinkOf(
  String text, {
  required String key,
  required int start,
  required String written,
  required ScalarStyle? style,
  required bool inFlow,
}) {
  if (text.isEmpty || text.contains('\n')) return null;
  final block = style == ScalarStyle.LITERAL || style == ScalarStyle.FOLDED;
  // A block's line folded over several is not written as it reads.
  if (block && !written.endsWith(text)) return null;
  final whole = wholeLinkOf(text);
  final link =
      whole ??
      (_byName.contains(key.split('.').first.toLowerCase())
          ? _bareLinkOf(text)
          : null);
  final target = switch (link) {
    null => _hrefOfPath(text),
    // Without its brackets a word is no link: only a file is one.
    WikiLink(:final ref) when whole == null =>
      _extension.hasMatch(ref.target) && !isMarkdownNote(ref.target)
          ? ref.target
          : null,
    final ParsedLink link => linkTargetOf(link),
  };
  if (target == null) return null;
  return PropertyLink._(
    key: key,
    start: start,
    end: start + written.length,
    target: target,
    link: link,
    written: written,
    text: text,
    style: style,
    inFlow: inFlow,
  );
}

/// The link [text] is from its first character to its last, or null.
ParsedLink? wholeLinkOf(String text) {
  if (!text.startsWith('[') && !text.startsWith('![')) return null;
  final links = parseLinks(text, includeEmbeds: true);
  if (links.length != 1) return null;
  final link = links.single;
  return link.start == 0 && link.end == text.length ? link : null;
}

/// The wikilink the path [text], written on its own, stands for; null for an
/// address.
WikiLink? _bareLinkOf(String text) => LinkPaths.hasScheme(text)
    ? null
    : WikiLink(start: 0, end: text.length, ref: parseWikiRef(text));

/// The path [text], written on its own, as a href; null when it is no path of
/// a file: an address, a number, a date, a word.
///
/// Without that every word of every property would be looked up, and kept
/// waiting for a file of its name.
String? _hrefOfPath(String text) {
  if (LinkPaths.hasScheme(text)) return null;
  final hash = _placeAt(text);
  final path = hash == -1 ? text : text.substring(0, hash);
  if (!_wordExtension.hasMatch(path) || isMarkdownNote(path)) return null;
  return '${percentEncoded(path)}${hash == -1 ? '' : text.substring(hash)}';
}

/// Where the `#fragment` of the path [text] starts, or -1.
///
/// A place in a file is said after its extension and by name
/// (`Dune.pdf#page=3`); any other `#` is of the file's name
/// (`C# notes.png`, `v1.2#3.png`).
int _placeAt(String text) {
  final place = _place.firstMatch(text);
  return place == null ? -1 : text.indexOf('#', place.start);
}

/// Whether the wikilink target [path] is a file that is not a note, by its
/// extension. One without a letter is of a note's name: `[[2026.12.23]]`.
bool _namesFile(String path) =>
    _wordExtension.hasMatch(path) && !isMarkdownNote(path);

final RegExp _extension = RegExp(r'\.[^\s./\\]+$');

/// An extension with a letter in it, which `23.12.2026` and `1.2.3` have not.
final RegExp _wordExtension = RegExp(r'\.(?=[^\s./\\]*[A-Za-z])[^\s./\\]+$');
final RegExp _place = RegExp(r'\.[^\s./\\#]+#[\w-]+=');
final RegExp _brackets = RegExp(r'^!?\[\[[^\[\]\n]+\]\]$');
final RegExp _properties = RegExp(r'(?:[&!]\S*\s+)+');
