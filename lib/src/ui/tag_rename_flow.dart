import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/search/tag_rename.dart';
import 'package:niman/src/search/tag_repo.dart';
import 'package:niman/src/ui/palette/quick_pick.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tag_rename_dialog.dart';

/// Renames a tag across the library, or merges it into another (#1459):
/// from the Tags pane and from the command palette.
///
/// The notes come from the tag index — the tag and the tags nested under it
/// — and are rewritten through the write path a rename's rewrite of links
/// takes ([NoteOperations.rewriteNotes]): history kept, index and sync
/// following, the open notes' unsaved edits saved first and their buffers
/// told to adopt the new text afterwards.
final class TagRenameFlow {
  /// Creates the flow over [session]'s library.
  ///
  /// [saveOpen] writes the open notes' unsaved edits to disk; [onRewritten]
  /// tells the open notes the files changed under them. [rename] renames
  /// the tag in one note's text, off the UI isolate unless a test says
  /// otherwise.
  const new({
    required this.session,
    required this.saveOpen,
    required this.onRewritten,
    this.sourceOverride,
    this.rename = renameTagInFileOffIsolate,
  });

  /// The open library.
  final LibrarySession session;

  /// Writes every open note's unsaved edits to disk.
  final Future<void> Function() saveOpen;

  /// The notes were rewritten on disk: the open ones re-read their file.
  final VoidCallback onRewritten;

  /// The tag source, when a test supplies one; the session's otherwise.
  final TagSource? sourceOverride;

  /// Renames the tag in the text of the note or whiteboard at a path; null
  /// when it holds none.
  final Future<String?> Function(
    String path,
    String text,
    String from,
    String to,
  )
  rename;

  /// Asks which tag to rename, then for its new name: the palette's way in.
  Future<void> runPicked(BuildContext context) async {
    final source = sourceOverride ?? await session.tagSource;
    if (source == null || !context.mounted) return;
    final counts = await source.tagCounts();
    if (!context.mounted) return;
    final tag = await showQuickPick<String>(
      context,
      hint: AppStrings.tagRenameTitle,
      items: [
        for (final count in counts)
          ('#${count.name}  ${count.count}', count.name),
      ],
    );
    if (tag == null || !context.mounted) return;
    await run(context, tag);
  }

  /// Asks for the new name of [tag] and rewrites the notes that carry it.
  Future<void> run(BuildContext context, String tag) async {
    final ops = session.ops;
    final source = sourceOverride ?? await session.tagSource;
    if (ops == null || source == null || !context.mounted) return;
    final paths = await source.pathsUnderTag(tag);
    final existing = {for (final count in await source.tagCounts()) count.name};
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final done = await showTagRenameDialog(
      context,
      tag: tag,
      notes: paths.length,
      existing: existing,
      run: (to, progress) async {
        final report = await ops.rewriteNotes(
          paths,
          (path, text) => rename(path, text, tag, to),
          flushOpen: saveOpen,
          onProgress: progress,
        );
        onRewritten();
        return report;
      },
    );
    if (done == null) return;
    final failed = done.report.failed.length;
    const AppLogger(name: 'tags.ui')
        .info('renamed #$tag to #${done.to}: ${done.report.changed} note(s)');
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          AppStrings.tagRenameDone(done.to, done.report.changed) +
              (failed == 0 ? '' : AppStrings.tagRenameFailed(failed)),
        ),
      ),
    );
  }
}
