/// The library files a whiteboard names (#1612): the `file` of a card and the
/// `background` of a group.
///
/// The index, a rename, a renamed heading, *Links to this note* and the
/// surface all ask here, so the file a card opens is the file its link was
/// drawn to.
///
/// A path is looked for, in this order:
///
/// 1. from the root of the library;
/// 2. as the end of a file's path, for a library that is a folder above the
///    vault the whiteboard was made in: of several, the nearest to the folder
///    of the whiteboard;
/// 3. without its first folders, when they are the ones the library sits in,
///    for a library that is a folder inside a vault.
library;

import 'dart:math' as math;

import 'package:niman/src/db/index_database.dart' show Note;
import 'package:niman/src/links/link_path.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:path/path.dart' as p;

/// A path written in a whiteboard: its text as the file has it, and the
/// library-relative path of the whiteboard, null when it is not known.
typedef CanvasFileUse = ({String file, String? whiteboard});

/// The question the `file` or `background` [written] asks the resolver, or
/// null when it names no file of the library.
///
/// A path in a `.canvas` file is a plain path, not a Markdown href: a `#` or a
/// `%` in it is part of the file's name, so both are escaped for the resolver,
/// which reads an href. A `:` is part of it too, where a disk allows one
/// (`Re: soup.md`): only an address (`https://…`) is no path.
LinkQuery? canvasFileQuery(String? written) {
  final path = written?.trim() ?? '';
  if (path.isEmpty || path.contains('://')) return null;
  final href = path.replaceAll('%', '%25').replaceAll('#', '%23');
  if (LinkPaths.markdownTarget(href) == null) return null;
  return (target: href, from: '', markdown: true);
}

/// The library-relative path of the file each of [files] names, by the text
/// it is written with; one that is not in the library is left out.
///
/// [whiteboardPath] is the whiteboard they are written in, library-relative,
/// and [root] the absolute path of the library: without them a path is looked
/// for in fewer ways (the top of this file).
Future<Map<String, String>> resolveCanvasFiles(
  Iterable<String> files,
  QueryResolver resolver, {
  String? root,
  String? whiteboardPath,
}) async {
  final found = await resolveCanvasUses(
    [for (final file in files) (file: file, whiteboard: whiteboardPath)],
    resolver,
    root: root,
  );
  return {
    for (final MapEntry(key: use, value: note) in found.entries)
      use.file: note.path,
  };
}

/// The file each of [uses] names, for paths of several whiteboards at once;
/// one that names none is left out. [root] is the absolute path of the
/// library.
Future<Map<CanvasFileUse, Note>> resolveCanvasUses(
  Iterable<CanvasFileUse> uses,
  QueryResolver resolver, {
  String? root,
}) async {
  final asked = <CanvasFileUse, LinkQuery>{
    for (final use in uses) use: ?canvasFileQuery(use.file),
  };
  if (asked.isEmpty) return const {};
  final resolved = await resolver.resolveQueries(asked.values.toSet());
  final found = <CanvasFileUse, Note>{};
  final inside = <CanvasFileUse, List<String>>{};
  for (final MapEntry(key: use, value: query) in asked.entries) {
    final path = _plain(use.file);
    final note = _nearest(path, resolved[query], use.whiteboard);
    if (note != null) {
      found[use] = note;
    } else if (_belowRoot(path, root) case final below when below.isNotEmpty) {
      inside[use] = below;
    }
  }
  if (inside.isEmpty) return found;
  final below = await resolver.resolveQueries({
    for (final paths in inside.values)
      for (final path in paths) ?canvasFileQuery(path),
  });
  for (final MapEntry(key: use, value: paths) in inside.entries) {
    for (final path in paths) {
      // From the root of the library, and nowhere else: what is left of a
      // path is no end of a path to look for.
      final note = _named(path, below[canvasFileQuery(path)])
          .where((note) => note.path.toLowerCase() == path.toLowerCase())
          .firstOrNull;
      if (note == null) continue;
      found[use] = note;
      break;
    }
  }
  return found;
}

/// [written] as a library-relative path is: no spaces around, `/` between its
/// folders, none before the first.
String _plain(String written) {
  final path = p.posix.normalize(LinkPaths.clean(written));
  return path.startsWith('/') ? path.substring(1) : path;
}

/// The files of [outcome] whose path is [path] or ends with it. The resolver
/// also answers what only a link means: an alias, a note for the file it is
/// about.
Iterable<Note> _named(String path, ResolveResult? outcome) {
  final wanted = path.toLowerCase();
  return switch (outcome) {
    ResolvedNote(:final note) => [note],
    AmbiguousNote(:final candidates) => candidates,
    _ => const <Note>[],
  }.where((note) {
    final has = note.path.toLowerCase();
    return !note.isDir && (has == wanted || has.endsWith('/$wanted'));
  });
}

/// The file of [outcome] that [path], written in the whiteboard at
/// [whiteboard], names: the one at that very path, else the nearest to the
/// whiteboard's folder. Of two as near, the one a folder above the whiteboard
/// would name, then the shortest path.
Note? _nearest(String path, ResolveResult? outcome, String? whiteboard) {
  final named = _named(path, outcome).toList();
  if (named.length < 2) return named.firstOrNull;
  final wanted = path.toLowerCase();
  final folder = LinkPaths.folderOf(whiteboard) ?? const <String>[];
  final depth = p.posix.split(path).length;

  (int, int, int, String) rankOf(Note note) {
    final has = note.path.toLowerCase();
    if (has == wanted) return (-1, 0, 0, has);
    final folders = has.split('/')..removeLast();
    var shared = 0;
    final most = math.min(folders.length, folder.length);
    while (shared < most && folders[shared] == folder[shared]) {
      shared++;
    }
    // Where the path would be read from, for it to name this file.
    final base = folders.length - (depth - 1);
    return (
      folders.length + folder.length - 2 * shared,
      base <= shared ? 0 : 1,
      has.length,
      has,
    );
  }

  int compare((int, int, int, String) a, (int, int, int, String) b) {
    if (a.$1 != b.$1) return a.$1.compareTo(b.$1);
    if (a.$2 != b.$2) return a.$2.compareTo(b.$2);
    if (a.$3 != b.$3) return a.$3.compareTo(b.$3);
    return a.$4.compareTo(b.$4);
  }

  final ranked = [for (final note in named) (rankOf(note), note)]
    ..sort((a, b) => compare(a.$1, b.$1));
  return ranked.first.$2;
}

/// What is left of [path] without its first folders, for each number of them
/// that are the last folders of [root]: `Sub/notes/a.md` and
/// `Vault/Sub/notes/a.md` are both `notes/a.md` in a library at `Vault/Sub`.
List<String> _belowRoot(String path, String? root) {
  if (root == null) return const [];
  final folders = [for (final part in p.split(p.normalize(root))) part];
  final parts = p.posix.split(path);
  bool same(int count) {
    for (var i = 0; i < count; i++) {
      final own = folders[folders.length - count + i];
      if (own.toLowerCase() != parts[i].toLowerCase()) return false;
    }
    return true;
  }

  return [
    for (
      var count = 1;
      count < parts.length && count <= folders.length;
      count++
    )
      if (same(count)) p.posix.joinAll(parts.sublist(count)),
  ];
}
