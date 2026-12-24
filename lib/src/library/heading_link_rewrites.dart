import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/library/note_relocation.dart'
    show FlushOpenNotes, LinkRewriteProgress;
import 'package:niman/src/library/note_rewrites.dart';
import 'package:niman/src/links/heading_rename.dart';
import 'package:niman/src/links/link_definitions.dart';
import 'package:niman/src/links/link_query.dart';
import 'package:niman/src/links/parser.dart';
import 'package:niman/src/links/resolver.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:niman/src/whiteboard/whiteboard_rewrite.dart';

/// The links to a renamed heading, found and ready to be rewritten (#1460):
/// which headings were renamed, in which notes the links to them change, and
/// the rewrite that does it.
final class HeadingLinkPlan {
  /// Creates a plan that rewrites the notes at [paths].
  const new({required this.renames, required this.paths, required this.apply});

  /// The headings whose text changed.
  final List<HeadingRename> renames;

  /// The library-relative paths of the notes whose links change.
  final List<String> paths;

  /// Rewrites those notes (`NoteRewrites.apply`): `flushOpen` saves the open
  /// notes' unsaved edits before each is read, `onProgress` hears how far it
  /// has come.
  final Future<RewriteReport> Function({
    FlushOpenNotes? flushOpen,
    LinkRewriteProgress? onProgress,
  })
  apply;
}

/// Finds the links to a note's renamed headings through the index, and
/// rewrites them through the library's write path ([NoteRewrites]).
final class HeadingLinkRewrites {
  /// Creates the rewrites over the index [dao] and [resolver].
  new({
    required this.dao,
    required this.resolver,
    required this.rewrites,
    required this.readNote,
  });

  /// The library's index, which says which notes link to the renamed one.
  final NoteDao dao;

  /// Says which links of a note named the renamed one.
  final LinkResolver resolver;

  /// The write path of a rewrite of many notes.
  final NoteRewrites rewrites;

  /// The text of the note at a library-relative path.
  final Future<String> Function(String path) readNote;

  /// The plan for the headings of the note at [path] that changed between the
  /// outlines [before] and [after]; null when none was renamed, or no link
  /// to one would change.
  ///
  /// The notes come from the index's edges to the note — no scan — and each
  /// is read to see whether a link in it named a renamed heading: the index
  /// keeps the edge, not the heading it named. The note itself is among them,
  /// for its own `[[#Heading]]`.
  Future<HeadingLinkPlan?> plan(
    String path,
    List<OutlineEntry> before,
    List<OutlineEntry> after,
  ) async {
    final renames = headingRenames(before, after);
    if (renames.isEmpty) return null;
    final row = await dao.find(path);
    if (row == null) return null;
    final candidates = {
      ...await dao.referrers.pathsOf([row.id]),
      path,
    };
    final resolvedIn = <String, Set<(String, bool)>>{};
    final changing = <String>[];
    for (final candidate in candidates.toList()..sort()) {
      // One note that cannot be read does not stop the others.
      try {
        final text = await readNote(candidate);
        if (isWhiteboardPath(candidate)) {
          final next = await rewriteWhiteboardHeadingLinksAsync(
            text,
            whiteboardPath: candidate,
            targetPath: path,
            outline: before,
            renames: renames,
            resolver: resolver,
          );
          if (next == null) continue;
          changing.add(candidate);
          resolvedIn[candidate] = const {};
          continue;
        }
        final resolved = await _namingLinks(text, candidate, path);
        final next = rewriteHeadingLinks(
          text,
          outline: before,
          renames: renames,
          resolved: resolved,
          self: candidate == path,
        );
        if (next == null) continue;
        changing.add(candidate);
        resolvedIn[candidate] = resolved;
      } on Object catch (error) {
        const AppLogger(name: 'links')
            .warning('could not read links in "$candidate": $error');
      }
    }
    if (changing.isEmpty) return null;
    return HeadingLinkPlan(
      renames: renames,
      paths: changing,
      apply: ({flushOpen, onProgress}) => rewrites.apply(
        changing,
        (candidate, text) => isWhiteboardPath(candidate)
            ? rewriteWhiteboardHeadingLinksAsync(
                text,
                whiteboardPath: candidate,
                targetPath: path,
                outline: before,
                renames: renames,
                resolver: resolver,
              )
            : rewriteHeadingLinks(
                text,
                outline: before,
                renames: renames,
                resolved: resolvedIn[candidate] ?? const {},
                self: candidate == path,
              ),
        flushOpen: flushOpen,
        progress: onProgress,
      ),
    );
  }

  /// The links of [text], written in the note at [from], that resolve to the
  /// note at [target]: told by their target text and form.
  Future<Set<(String, bool)>> _namingLinks(
    String text,
    String from,
    String target,
  ) async {
    final asked = <LinkQuery>{};
    for (final link in [
      ...parseLinks(text, includeEmbeds: true),
      ...linkDefinitionsOf(text),
    ]) {
      final named = switch (link) {
        final WikiLink w => w.ref.heading != null,
        final MarkdownLink m => m.href.contains('#'),
      };
      if (!named) continue;
      final query = linkQueryOf(link, from);
      if (query != null) asked.add(query);
    }
    if (asked.isEmpty) return const {};
    final resolved = await resolver.resolveQueries(asked);
    return {
      for (final MapEntry(key: query, value: outcome) in resolved.entries)
        if (outcome is ResolvedNote && outcome.note.path == target)
          (query.target, query.markdown),
    };
  }
}
