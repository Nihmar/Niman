import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/dao.dart';
import 'package:niman/src/editor/outline.dart';
import 'package:niman/src/library/note_relocation.dart'
    show FlushOpenNotes, LinkRewriteProgress;
import 'package:niman/src/library/note_rewrites.dart';
import 'package:niman/src/links/heading_naming.dart';
import 'package:niman/src/links/heading_rename.dart';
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
    required this.root,
    required this.dao,
    required this.resolver,
    required this.rewrites,
    required this.readNote,
  });

  /// Absolute path of the library root.
  final String root;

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
          final next = await rewriteWhiteboardHeadingLinks(
            text,
            whiteboardPath: candidate,
            targetPath: path,
            outline: before,
            renames: renames,
            resolver: resolver,
            root: root,
          );
          if (next == null) continue;
          changing.add(candidate);
          resolvedIn[candidate] = const {};
          continue;
        }
        final resolved = await headingLinksNaming(
          [text],
          from: candidate,
          target: path,
          resolver: resolver,
        );
        final next = await headingLinksRewritten(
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
            ? rewriteWhiteboardHeadingLinks(
                text,
                whiteboardPath: candidate,
                targetPath: path,
                outline: before,
                renames: renames,
                resolver: resolver,
                root: root,
              )
            : headingLinksRewritten(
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
}
