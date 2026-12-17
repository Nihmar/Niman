/// Where each converted note goes, decided before the first is written
/// (#1547).
///
/// Links between the notes name the files they become, so every name is known
/// up front. The plan is plain data: it crosses the isolate's port, and a
/// retry runs the same one again for the notes that failed, into the same
/// folder, as the same names.
library;

import 'package:meta/meta.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/export/export_note.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:path/path.dart' as p;

/// The file extension each format's files carry.
extension ConvertExtension on ExportFormat {
  /// `.md`, `.html`, `.pdf` or `.epub`.
  String get extension => switch (this) {
    ExportFormat.markdown => '.md',
    ExportFormat.html => '.html',
    ExportFormat.pdf => '.pdf',
    ExportFormat.epub => '.epub',
  };
}

/// One note and the file it becomes.
@immutable
final class ConvertPlanEntry {
  /// The note at [note], called [rel] in the converted tree, becomes the file
  /// at [target].
  const new({required this.note, required this.rel, required this.target});

  /// The note's path in the library: slash-separated, relative to its root.
  final String note;

  /// The note's path in the converted tree, under the folder or the selection
  /// converted: what the links between the notes are resolved by.
  final String rel;

  /// The file it becomes, absolute.
  final String target;
}

/// Every note of a conversion and its file, in the order they are converted.
@immutable
final class ConvertPlan {
  /// A plan of [entries], into [folder] when the files go in a new folder.
  const new({required this.entries, this.folder});

  /// The new folder, absolute, under the name it got; null beside the notes.
  final String? folder;

  /// The notes, in the tree's order.
  final List<ConvertPlanEntry> entries;
}

/// Makes a plan.
abstract final class ConvertPlanner {
  /// The directories whose listing [plan] needs to find a free name in: each
  /// folder that holds a note, when the files go beside the notes.
  static Set<String> directoriesOf(ExportTreeWalk tree) => {
    for (final entry in tree.entries)
      if (!entry.isDir && ExportTreePages.isNote(entry.rel))
        p.dirname(entry.abs),
  };

  /// The plan for the notes of [tree], a library at [root], as [format] files.
  ///
  /// With a [folder] (absolute, the name already free) the notes go inside
  /// it, each folder of the tree kept; without, each goes beside its note,
  /// and [taken] lists the names that are on disk in each of those folders
  /// (lower case, by [directoriesOf]). A file is called as its note, and the
  /// next free `name 2`, `name 3` when that is taken — by a file on disk, a
  /// folder of the tree, or another note of the run: two notes never share a
  /// target, whatever the case.
  static ConvertPlan plan({
    required ExportTreeWalk tree,
    required String root,
    required ExportFormat format,
    String? folder,
    Map<String, Set<String>> taken = const <String, Set<String>>{},
  }) {
    final extension = format.extension;
    final used = <String, Set<String>>{};
    if (folder != null) {
      // A folder of the tree keeps its name in the new folder, and a file
      // must not take it.
      for (final entry in tree.entries) {
        if (!entry.isDir) continue;
        (used[_targetDir(folder, p.posix.dirname(entry.rel))] ??= <String>{})
            .add(p.posix.basename(entry.rel).toLowerCase());
      }
    }
    final entries = <ConvertPlanEntry>[];
    for (final entry in tree.entries) {
      if (entry.isDir || !ExportTreePages.isNote(entry.rel)) continue;
      final dir = folder == null
          ? p.dirname(entry.abs)
          : _targetDir(folder, p.posix.dirname(entry.rel));
      final names = used[dir] ??= {...?(folder == null ? taken[dir] : null)};
      final stem = p.basenameWithoutExtension(entry.rel);
      var name = '$stem$extension';
      for (var n = 2; !names.add(name.toLowerCase()); n++) {
        name = '$stem $n$extension';
      }
      entries.add(
        ConvertPlanEntry(
          note: relPath(entry.abs, root),
          rel: entry.rel,
          target: p.join(dir, name),
        ),
      );
    }
    return ConvertPlan(folder: folder, entries: entries);
  }

  /// The folder of the new folder that a tree folder [rel] ('.' for its
  /// top) is made as.
  static String _targetDir(String folder, String rel) =>
      rel == '.' ? folder : p.joinAll([folder, ...rel.split('/')]);
}
