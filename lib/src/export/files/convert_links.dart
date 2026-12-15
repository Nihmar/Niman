/// The links between the notes of a conversion, as the files they become
/// (#1547).
///
/// A page links to another note of the set by the planned file's name,
/// relative to its own folder; a note outside the set, and an attachment,
/// read as on a single note's export, since attachments are not copied
/// beside loose files. The set is the whole plan, so a retry's page still
/// names the files an earlier run wrote.
library;

import 'package:niman/src/export/export_anchors.dart';
import 'package:niman/src/export/export_tree_pages.dart';
import 'package:niman/src/export/files/convert_plan.dart';
import 'package:path/path.dart' as p;

/// The notes of a plan, resolved by the names their files got.
final class ConvertLinks {
  /// The links of [plan], the library at [root].
  ///
  /// [extension] is what a note link points at: the files' own.
  new(ConvertPlan plan, String root, String extension)
    : _sources = {
        for (final entry in plan.entries) entry.rel: _sourceOf(root, entry),
      },
      _tree = _walkOf(plan, root, extension);

  final ExportTreeWalk _tree;
  final Map<String, String> _sources;

  static String _sourceOf(String root, ConvertPlanEntry entry) =>
      p.joinAll([root, ...entry.note.split('/')]);

  static ExportTreeWalk _walkOf(
    ConvertPlan plan,
    String root,
    String extension,
  ) {
    final walked = ExportTreePages.index(root, [
      for (final entry in plan.entries)
        (abs: _sourceOf(root, entry), rel: entry.rel, isDir: false),
    ]);
    // The file a note became, not the name the tree would give its page: the
    // plan numbered the names that were taken.
    final names = <String, String>{
      for (final entry in plan.entries)
        entry.rel: _stemIn(entry.rel, p.basename(entry.target), extension),
    };
    return (
      root: walked.root,
      entries: walked.entries,
      files: walked.files,
      notes: walked.notes,
      stems: walked.stems,
      names: names,
    );
  }

  /// The file's name without its extension, in the note's own folder.
  static String _stemIn(String rel, String file, String extension) {
    final stem = file.substring(0, file.length - extension.length);
    final dir = p.posix.dirname(rel);
    return dir == '.' ? stem : '$dir/$stem';
  }

  /// The URLs of the notes the note [text] at [rel] links to, by the target
  /// as written, relative to its page.
  Map<String, String> urls(String text, String rel, String extension) =>
      ExportTreePages.linkUrls(text, p.posix.dirname(rel), _tree, extension);

  /// The ids the links of [text] with a `#` in their heading land on.
  Map<String, String> anchors(
    String text,
    String rel,
  ) => ExportAnchors.of(text, (target) {
    final note = ExportTreePages.noteIn(target, p.posix.dirname(rel), _tree);
    return note == null ? null : ExportTreePages.readNote(_sources[note] ?? '');
  });
}
