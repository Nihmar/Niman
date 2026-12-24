/// Wikilink and Markdown link parsing (design.md: links/parser.dart): what a
/// link is made of. Which pieces of a note are links is the unified engine's
/// to say (`parseLinks`, in `document_links.dart`), so the indexer, the
/// editor Ctrl+click, the preview and a rename agree on it — and a link in
/// code, an HTML block or comment, math or the frontmatter is never one,
/// everywhere.
library;

import 'package:niman/src/links/block_id.dart';

export 'package:niman/src/links/document_links.dart' show parseLinks;

/// A parsed link occurrence in a document; [start]..[end] are absolute
/// offsets into the source text (`[`, `(`… or `[[`…`]]`).
sealed class ParsedLink {
  /// Creates a parsed link covering [start]..[end] of the source text.
  const new({required this.start, required this.end});

  /// Offset of the first character of the link (`[` or `[[`).
  final int start;

  /// Offset one past the last character (`)` or `]]`).
  final int end;
}

/// A wikilink `[[…]]`, or the embed `![[…]]` when [embed] is set.
final class WikiLink extends ParsedLink {
  /// Creates a wikilink with its parsed [ref]; [embed] marks `![[…]]`.
  const new({
    required super.start,
    required super.end,
    required this.ref,
    this.embed = false,
  });

  /// The link's parsed inside.
  final WikiRef ref;

  /// Whether it was written as an embed (`![[…]]`), which the app shows
  /// rather than links. A move still has to carry it (#507).
  final bool embed;
}

/// A standard Markdown link `[text](href)`, or the image `![alt](href)` when
/// [embed] is set.
final class MarkdownLink extends ParsedLink {
  /// Creates a Markdown link with its [text] and [href]; [embed] marks an
  /// image (`![…](…)`).
  const new({
    required super.start,
    required super.end,
    required this.text,
    required this.href,
    this.hrefSpan,
    this.embed = false,
    this.angled = false,
    this.title,
  });

  /// The link text between `[` and `]` (trimmed), the alt text for an image.
  final String text;

  /// The href between `(` and `)` (trimmed): may be a relative `.md` path, a
  /// `#anchor`, an http(s) URL, an image asset path, …
  final String href;

  /// Where the destination is in the text, `[start, end)`, its angle brackets
  /// included: what a rewrite replaces, since the label before it can hold a
  /// picture, a link of its own. Null from the readers that only say what a
  /// note names (`noteReferencesOf`), where a `[text][label]` has none.
  final (int, int)? hrefSpan;

  /// Whether it was written as an image (`![…](…)`), which the app shows
  /// rather than links. A move still has to carry it (#507).
  final bool embed;

  /// Whether the href was written between angle brackets, `(<a b.md>)`:
  /// [href] is without them, and a rewrite puts them back.
  final bool angled;

  /// The title written after the destination, delimiters included
  /// (`"Title"`, `'Title'` or `(Title)`), or null when there is none. It is
  /// not part of [href]; a rewrite writes it back as it was.
  final String? title;
}

/// The inside of `[[…]]`, parsed into target / fragment / alias.
///
/// Forms: `target`, `target|alias`, `target#heading`,
/// `target#heading#subheading`, `target#^block-id`, each also with
/// `|alias`; and `#heading`, `#^id`, `|alias`. The fragment after the first
/// `#` is either a heading path ([heading]) or a block id ([block]) — never
/// both.
final class WikiRef {
  /// Creates a wiki ref: [target] and optional [heading] / [block] / [alias].
  const new({
    required this.target,
    this.heading,
    this.block,
    this.alias,
    this.escapedPipe = false,
  }) : assert(
         heading == null || block == null,
         'a fragment is a heading or a block, never both',
       );

  /// The note reference before any `#`/`|` (trimmed). Empty for `[[#heading]]`
  /// and `[[|alias]]` — "the current note".
  final String target;

  /// The heading path after `#` as written (trimmed): `H1#H2` for a
  /// subheading. Null when absent, empty, or a block link.
  final String? heading;

  /// The block id after `#^` (`[[note#^37066d]]` is `37066d`), or null.
  ///
  /// A block link points at a paragraph, list item or quote by the id its
  /// block ends with (` ^37066d`); ids are matched literally and are made
  /// of letters, digits and dashes.
  final String? block;

  /// The display text after `|` (trimmed), or null when absent or empty.
  final String? alias;

  /// Whether the alias was separated by an escaped pipe, `[[Note\|Alias]]`,
  /// as a table cell needs it; a rewrite writes it back that way.
  final bool escapedPipe;

  /// The alias as a rewrite writes it back, its separator with it, or
  /// nothing when there is none: where the separator is escaped, so is
  /// every other `|`, which would split the cell as well.
  String get aliasSuffix {
    final alias = this.alias;
    if (alias == null) return '';
    if (!escapedPipe) return '|$alias';
    return '\\|${alias.replaceAll(_barePipe, r'\|')}';
  }

  static final RegExp _barePipe = RegExp(r'(?<!\\)\|');

  /// The words an embed (`![[target|alias]]`) shows when it cannot draw its
  /// file: the alias, else the target.
  String get embedLabel => alias ?? target;

  /// The heading path as its levels, outermost first: `A#B` is `[A, B]`.
  /// Empty for a ref with no heading.
  List<String> get headingPath => headingPathOf(heading);

  /// The anchor as it is written after the `#` and as it travels between the
  /// parser, the resolver, the shell and the note's jump: `^id` for a block,
  /// the heading path otherwise; null when the ref has none.
  String? get fragment => block != null ? '^$block' : heading;
}

/// The levels of the heading path [heading] (`H1#H2`), trimmed, empty ones
/// dropped; empty for null.
List<String> headingPathOf(String? heading) {
  if (heading == null) return const <String>[];
  return [
    for (final part in heading.split('#'))
      if (part.trim().isNotEmpty) part.trim(),
  ];
}

/// Where the last level of the heading path [heading] (what follows a
/// link's `#`) starts: past its last `#`, or at its start when nothing but
/// `#`s and spaces comes before that one — `# Intro`, from a heading typed
/// as Markdown writes it, `[[Note## Intro` (#1268).
int headingLevelAt(String heading) {
  final last = heading.lastIndexOf('#');
  if (last == -1) return 0;
  final before = heading.substring(0, last).replaceAll('#', '');
  return before.trim().isEmpty ? 0 : last + 1;
}

/// What sits between a link's parentheses, [written], split as CommonMark
/// splits it: the destination, whether it was written between angle
/// brackets, and the title after it, if any.
///
/// The destination is without the angle brackets (`<a b.md>` is `a b.md`),
/// which allow spaces. A title is `"…"`, `'…'` or `(…)`, kept with its
/// delimiters. What follows a destination and is no title leaves the whole
/// text as the destination, as it was always read.
(String, bool, String?) linkDestinationOf(String written) {
  final trimmed = written.trim();
  if (trimmed.startsWith('<')) {
    final close = trimmed.indexOf('>');
    if (close > 0) {
      final title = _titleOf(trimmed.substring(close + 1));
      if (title != null || close == trimmed.length - 1) {
        return (trimmed.substring(1, close), true, title);
      }
    }
    return (trimmed, false, null);
  }
  final space = trimmed.indexOf(RegExp(r'\s'));
  if (space > 0) {
    final title = _titleOf(trimmed.substring(space));
    if (title != null) return (trimmed.substring(0, space), false, title);
  }
  return (trimmed, false, null);
}

/// [rest], the text after a destination, as a link title — `"…"`, `'…'` or
/// `(…)` — or null when it is none (or empty).
String? _titleOf(String rest) {
  final title = rest.trim();
  if (title.length < 2) return null;
  final close = switch (title[0]) {
    '"' => '"',
    "'" => "'",
    '(' => ')',
    _ => null,
  };
  return close != null && title.endsWith(close) ? title : null;
}

/// Parses the inside of `[[…]]` (without the brackets).
///
/// Split rules: the first `|` separates the display alias — written `\|` in
/// a table cell, where a bare one would split the cell: the backslash right
/// before it is not part of the target; the first `#` before it separates
/// the fragment; everything before `#` is the target.
/// A fragment that starts with `^` and is a valid block id is a block link;
/// any other is a heading path, whose further `#` separate the levels
/// (`H1#H2`) and are kept as written. Parts are trimmed; an absent or empty
/// fragment/alias is null. This is the single parse rule — the indexer, the
/// editor Ctrl+click and the preview all call it.
///
/// [escapedPipe] says that the note writes the separator `\|` where [inner]
/// has a bare one: the text of a table's cell is read without the backslash.
WikiRef parseWikiRef(String inner, {bool escapedPipe = false}) {
  final s = inner.trim();
  final pipe = s.indexOf('|');
  final before = pipe == -1 ? s : _beforePipe(s, pipe);
  final aliasText = pipe == -1 ? null : s.substring(pipe + 1).trim();
  final hash = before.indexOf('#');
  final target = (hash == -1 ? before : before.substring(0, hash)).trim();
  final fragment = hash == -1 ? '' : before.substring(hash + 1).trim();
  final isBlock =
      fragment.startsWith('^') && BlockId.isValid(fragment.substring(1));
  return WikiRef(
    target: target,
    heading: fragment.isEmpty || isBlock ? null : fragment,
    block: isBlock ? fragment.substring(1) : null,
    alias: aliasText == null || aliasText.isEmpty ? null : aliasText,
    escapedPipe: pipe != -1 && (escapedPipe || _isEscapedPipe(s, pipe)),
  );
}

/// Where the alias of the wikilink whose inside is [inner] starts, as an
/// offset into [inner] (untrimmed): just past the first `|` — and so past
/// the `\` before it, which belongs to the separator — or null when there is
/// no alias, or an empty one. The same first `|` [parseWikiRef] splits at;
/// callers that map the alias onto source text ask this rather than looking
/// for a `|` themselves.
int? wikiAliasOffset(String inner) {
  final pipe = inner.indexOf('|');
  if (pipe < 0 || inner.substring(pipe + 1).trim().isEmpty) return null;
  return pipe + 1;
}

/// Whether the `|` of [s] at [pipe] is written `\|`.
bool _isEscapedPipe(String s, int pipe) =>
    pipe > 0 && s.codeUnitAt(pipe - 1) == 0x5C;

/// What [s] holds before its `|` at [pipe], without the `\` that escapes it.
String _beforePipe(String s, int pipe) =>
    s.substring(0, _isEscapedPipe(s, pipe) ? pipe - 1 : pipe);

/// What a wikilink whose inside is [inner] shows: its alias, else its
/// target without the heading, else [inner] as written.
///
/// One rule for every place a wikilink is drawn — the read view and the
/// export — so a link reads the same in the note and out of it.
String wikiDisplayText(String inner) {
  final pipe = inner.indexOf('|');
  if (pipe >= 0) {
    final alias = inner.substring(pipe + 1).trim();
    if (alias.isNotEmpty) return alias;
  }
  final target = pipe >= 0 ? _beforePipe(inner, pipe) : inner;
  final hash = target.indexOf('#');
  final name = (hash >= 0 ? target.substring(0, hash) : target).trim();
  return name.isEmpty ? inner : name;
}
