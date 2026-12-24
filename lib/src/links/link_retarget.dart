/// Where a link points once what it named has moved (#507): the forms a
/// target can be written in, each written back in its own.
///
/// The rules are those of `rewrite.dart`, which puts the answers back in the
/// note's text.
library;

import 'package:niman/src/core/files.dart' show isMarkdownNote;
import 'package:niman/src/core/percent.dart';
import 'package:niman/src/links/link_moves.dart';
import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/moved_links.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/property_files.dart';

/// How a written target named a file: the forms a link can be written in,
/// each written back in its own form.
enum _Form {
  /// From the library's root, with a leading `/`.
  rooted,

  /// From the linking note's folder: beside it, or walking with `.`/`..`.
  relative,

  /// From the library's root, without a leading `/`.
  library,
}

/// How a wikilink by bare name is written when the file it named gives way to
/// an identical one, the *Keep one* of the duplicates (#1582).
///
/// Nothing moved then: the copy is still in its place while the links are
/// rewritten, so a name both files share, or the tail of a path both end with,
/// does not say which is meant.
enum StandIn {
  /// By the name of the file kept, which no other file or note has.
  byName,

  /// By its whole path.
  byPath,
}

/// Retargets the links of one note after a move.
final class LinkRetarget {
  /// Retargets for [moves] the links of a note that stood at [from] and
  /// stands at [here] (both library-relative, null when unknown).
  ///
  /// [renamedFrom] / [renamedTo] are the base names of a renamed file, for
  /// the wikilinks by bare name; [resolved] says which links named a moved
  /// file, null when the text alone does (`rewriteMovedLinks`).
  const new({
    required this.moves,
    this.from,
    this.here,
    this.renamedFrom,
    this.renamedTo,
    this.resolved,
    this.standIn,
  });

  /// Every file that moved.
  final LinkMoves moves;

  /// The linking note's place before the move: what its links were written
  /// against.
  final String? from;

  /// The linking note's place now: what a relative link is written from.
  final String? here;

  /// The old base name of a renamed file, or null.
  final String? renamedFrom;

  /// The new base name of a renamed file, or null.
  final String? renamedTo;

  /// The links known to have resolved to a moved file, or null.
  final MovedLinks? resolved;

  /// How a bare name is written when [moves] says which file stands in for
  /// which, both there; null when the files moved. It needs [resolved].
  final StandIn? standIn;

  /// This one for what can only name a file that is not a note: a picture in
  /// HTML, a property's value.
  LinkRetarget forFiles() => LinkRetarget(
    moves: moves.files,
    from: from,
    here: here,
    renamedFrom: renamedFrom,
    renamedTo: renamedTo,
    resolved: resolved?.files,
    standIn: standIn,
  );

  /// The whole text of the wikilink [link] after the move, or null when it
  /// need not change.
  String? wikiLink(WikiLink link) {
    final WikiLink(:ref, :embed) = link;
    final only = resolved?.oldPathOf(ref.target, markdown: false);
    if (resolved != null && only == null) return null;
    final target = _wikiTarget(ref.target, only: only);
    return target == null ? null : _wikiText(target, ref, embed: embed);
  }

  /// The destination of the Markdown link [link] after the move, in the
  /// angle brackets it has, or null when it need not change.
  String? destination(MarkdownLink link) {
    final moved = href(link.href);
    return moved == null || !link.angled ? moved : '<$moved>';
  }

  /// The new href for the Markdown link [href], or null when it need not
  /// change (or is not a path at all: an anchor, a URL, a scheme).
  ///
  /// With [typed] the path is written as a person types it, its spaces and
  /// accents as they are, for an attribute that had it so.
  String? href(String href, {bool typed = false}) {
    final only = resolved?.oldPathOf(href, markdown: true);
    if (resolved != null && only == null) return null;
    final trimmed = href.trim();
    if (trimmed.isEmpty ||
        trimmed.startsWith('#') ||
        LinkPaths.hasScheme(trimmed)) {
      return null;
    }
    final hash = trimmed.indexOf('#');
    final rawPath = hash == -1 ? trimmed : trimmed.substring(0, hash);
    final fragment = hash == -1 ? '' : trimmed.substring(hash);
    // Read as opening it reads it: percent-decoded, as Obsidian writes a link.
    final decoded = percentDecoded(rawPath);
    final written = _movedPath(decoded, beside: true, only: only);
    if (written == null || written == _asWritten(decoded)) return null;
    // As it is, but for what would be read as an escape or a fragment.
    final path = typed
        ? written.replaceAll('%', '%25').replaceAll('#', '%23')
        : percentEncoded(written);
    return '$path$fragment';
  }

  /// The value of a property that named [file], or null when it need not
  /// change: the link it is, retargeted, or its path in the form it has.
  String? property(PropertyFile file) {
    switch (file.link) {
      case final WikiLink link:
        final moved = wikiLink(link);
        return moved == null || !file.bare
            ? moved
            : moved.substring(2, moved.length - 2);
      case final MarkdownLink link:
        final moved = destination(link);
        final span = link.hrefSpan;
        return moved == null || span == null
            ? null
            : file.text.replaceRange(span.$1, span.$2, moved);
      case null:
        final only = resolved?.oldPathOf(file.target, markdown: true);
        if (resolved != null && only == null) return null;
        final (:path, :fragment) = file.path;
        final moved = _movedPath(path, beside: true, only: only);
        return moved == null || moved == _asWritten(path)
            ? null
            : '$moved$fragment';
    }
  }

  /// The new target of the wikilink [target], or null when it need not
  /// change.
  String? _wikiTarget(String target, {required String? only}) {
    if (target.isEmpty) return null;
    // A name or a path as the resolver reads it: `Docs\Note` is `Docs/Note`,
    // not a bare name (#973).
    if (_isBareName(LinkPaths.clean(target))) {
      return standIn == null
          ? _renamedBareName(target) ?? _leftBehind(only)
          : _standInFor(only);
    }
    final keepMd = target.toLowerCase().endsWith('.md');
    final written = _movedPath(target, only: only);
    if (written == null) return null;
    final path = keepMd ? written : _withoutMd(written);
    return path == _asWritten(target) ? null : path;
  }

  /// The path to write for a bare wikilink that named the file at [only], one
  /// of several of its name, now that it moved where the name alone does not
  /// find it: neither at the library's root nor beside the note. Null when the
  /// name still does, for a note, or when no other file has the name ([only]
  /// is then null).
  String? _leftBehind(String? only) {
    if (only == null || isMarkdownNote(only)) return null;
    final moved = moves.find(only, tail: false, only: only)?.path;
    if (moved == null) return null;
    final folder = _folderOf(moved);
    return folder.isEmpty || folder == _folderOf(here ?? '') ? null : moved;
  }

  /// What a bare wikilink that named the file at [only] is written as when
  /// another stands in for it.
  String? _standInFor(String? only) {
    if (only == null) return null;
    final kept = moves.find(only, tail: false, only: only)?.path;
    return standIn == StandIn.byName
        ? kept?.substring(kept.lastIndexOf('/') + 1)
        : kept;
  }

  /// The new target of a bare wikilink that named a renamed file, or null.
  String? _renamedBareName(String target) {
    final from = renamedFrom;
    final to = renamedTo;
    if (from == null || to == null) return null;
    final written = LinkPaths.clean(target);
    if (!_nameVariants(from).contains(written.toLowerCase())) return null;
    return written.toLowerCase().endsWith('.md') ? to : _withoutMd(to);
  }

  /// The target as it is to be written after the move, in the form it was
  /// written in — or null when it named nothing that moved, or still names it
  /// as written.
  ///
  /// [beside] asks a plain path to be tried next to the linking note first, as
  /// a Markdown href does. [only] is the old path of the one moved file the
  /// link is known to have named ([MovedLinks]): no other counts.
  String? _movedPath(String target, {String? only, bool beside = false}) {
    final cleaned = LinkPaths.clean(target);
    if (cleaned.isEmpty) return null;
    final dotted = _asWritten(target).startsWith('./');
    final candidates = <(String, _Form)>[];
    if (cleaned.startsWith('/')) {
      candidates.add((cleaned.substring(1), _Form.rooted));
    } else {
      final segments = cleaned.split('/');
      if (segments.any((s) => s == '.' || s == '..')) {
        final walked = _walk(segments, from);
        if (walked != null) candidates.add((walked, _Form.relative));
      } else {
        final folder = beside ? _folderOf(from ?? '') : '';
        if (folder.isNotEmpty) {
          candidates.add(('$folder/$cleaned', _Form.relative));
        } else if (beside && dotted) {
          // From a note at the root the two are one path: the `./` says which.
          candidates.add((cleaned, _Form.relative));
        }
        candidates.add((cleaned, _Form.library));
      }
    }
    for (final (candidate, form) in candidates) {
      // Only a path written from the root is looked for by its tail as well:
      // the resolver takes a rooted, a walked or a beside path as it stands.
      final found = moves.find(
        candidate,
        tail: form == _Form.library,
        only: only,
      );
      if (found == null) continue;
      final moved = found.path;
      if (found.match == MoveMatch.tail) {
        // Found by the end of its path: if the new path still ends that way,
        // the link finds it as it did, and stays as short as it was written.
        // Not while the old one is there too: the link would still mean it.
        final lower = moved.toLowerCase();
        final tail = candidate.toLowerCase();
        if (standIn == null &&
            (lower.endsWith('/$tail') || lower.endsWith('/$tail.md'))) {
          return null;
        }
        return moved;
      }
      return switch (form) {
        _Form.rooted => '/$moved',
        _Form.library => moved,
        _Form.relative => _relative(moved, here, dotted: dotted),
      };
    }
    return null;
  }
}

/// The whole `[[…]]` of [target] with [ref]'s heading and alias, as an embed
/// (`![[…]]`) when it was written as one.
String _wikiText(String target, WikiRef ref, {required bool embed}) {
  final heading = ref.fragment == null ? '' : '#${ref.fragment}';
  final pipe = ref.escapedPipe ? r'\|' : '|';
  final alias = ref.alias == null ? '' : '$pipe${ref.alias}';
  return '${embed ? '!' : ''}[[$target$heading$alias]]';
}

/// The Markdown href that names the library file [path] from the note at
/// [note] (both library-relative): relative to the note's folder and
/// percent-encoded, as a link the app rewrites is written (#704).
String hrefFrom(String path, {required String note}) =>
    percentEncoded(_relative(path, note, dotted: false));

/// [path] written from the folder of [here]: `../` up to the folders the two
/// share, then down. A leading `./` is kept when the link had one.
String _relative(String path, String? here, {required bool dotted}) {
  final base = [
    for (final s in _folderOf(here ?? '').split('/'))
      if (s.isNotEmpty) s,
  ];
  final parts = path.split('/');
  var shared = 0;
  while (shared < base.length &&
      shared < parts.length - 1 &&
      base[shared] == parts[shared]) {
    shared++;
  }
  final up = List.filled(base.length - shared, '..');
  final relative = [...up, ...parts.sublist(shared)].join('/');
  return dotted && up.isEmpty ? './$relative' : relative;
}

/// The names [base] answers to as a bare link: as written, and — for a
/// Markdown note — without its `.md`.
Set<String> _nameVariants(String base) {
  final lower = base.toLowerCase();
  if (lower.endsWith('.md')) {
    return {lower, lower.substring(0, lower.length - 3)};
  }
  return {lower};
}

/// Whether [target] is a bare name: no `/` at all (so no path, no walking).
bool _isBareName(String target) =>
    !target.startsWith('/') && !target.contains('/');

String _withoutMd(String path) => path.toLowerCase().endsWith('.md')
    ? path.substring(0, path.length - 3)
    : path;

/// [target] as it was written, for comparing: trimmed, its backslashes
/// slashes.
String _asWritten(String target) => target.trim().replaceAll(r'\', '/');

/// The folder of [from], or an empty string when it is at the root.
String _folderOf(String from) {
  final idx = from.lastIndexOf('/');
  return idx < 0 ? '' : from.substring(0, idx);
}

/// [segments] walked from the folder of [from] (`.` stays, `..` up), or null
/// when it climbs out of the library. A leading `/` is handled by the
/// caller, which is the only place a rooted path exists here.
///
/// The resolver's own walk ([LinkPaths.walk]), so the two cannot part ways,
/// fed the folder in its written case as a rooted path: [LinkPaths.folderOf]
/// lowercases (a target is), and a path written back keeps its case. Rooted
/// also keeps `..` past the root null with no [from], where a relative walk
/// would drop it.
String? _walk(List<String> segments, String? from) => LinkPaths.walk(
  [
    for (final s in _folderOf(from ?? '').split('/'))
      if (s.isNotEmpty) s,
    ...segments,
  ],
  null,
  rooted: true,
);
