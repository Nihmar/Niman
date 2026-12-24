import 'package:flutter/material.dart';
import 'package:niman/src/attachments/library_attachments.dart';
import 'package:niman/src/attachments/unused/unused_files.dart';
import 'package:niman/src/attachments/unused/unused_verdict.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/attachments/attachments_delete_question.dart';
import 'package:niman/src/ui/shell_marked_actions.dart';
import 'package:niman/src/ui/strings.dart';

/// What came of a removal of unused files, when none went.
typedef UnusedRefusal = void Function(String why);

/// Removes files of the *Unused* list (#1581): the open notes are saved, every
/// file is looked at again with the disk as it is, and only what is still
/// unused goes, the tree's way: to the trash with one Undo, or for good after
/// one question.
final class AttachmentsUnusedRemoval {
  /// A removal told by [files] and made by [marked]; [refuse] says why
  /// nothing went.
  const new({
    required this.library,
    required this.files,
    required this.marked,
    required this.refuse,
    required this.onChecking,
  });

  /// The library's attachments.
  final LibraryAttachments library;

  /// What tells the unused files.
  final UnusedFiles files;

  /// What is done to several files of the tree.
  final ShellMarkedActions marked;

  /// Says why nothing went.
  final UnusedRefusal refuse;

  /// Told when the files begin to be looked at, and when they were: in a
  /// large library that takes seconds.
  final ValueChanged<bool> onChecking;

  static const AppLogger _log = AppLogger(name: 'attachments');

  /// Removes the files at [paths]. One a text has the name of goes only when
  /// it is among [checked], chosen knowing it; the others, and those that got
  /// a use, are kept and counted. True once some went.
  Future<bool> run(
    BuildContext context,
    List<String> paths, {
    required Set<String> checked,
  }) async {
    final ops = marked.rows.controller.ops;
    if (ops == null) return false;
    var going = await _stillUnused(paths, checked);
    if (going == null || !context.mounted) return false;
    if (going.isEmpty) {
      refuse(AppStrings.attachmentsKept(paths.length));
      return false;
    }
    final forGood = !await ops.trashEnabled;
    if (forGood) {
      if (!context.mounted || !await _agreed(context, going)) return false;
      // The question took its time, and nothing brings these back.
      going = await _stillUnused(going, checked);
      if (going == null) return false;
      if (going.isEmpty) {
        refuse(AppStrings.attachmentsKept(paths.length));
        return false;
      }
    }
    if (!context.mounted) return false;
    final kept = paths.length - going.length;
    return await marked.delete(
      context,
      going,
      asked: forGood,
      also: kept == 0 ? null : AppStrings.attachmentsKept(kept),
    );
  }

  /// Those of [paths] that may go; null, once said, when it cannot be told.
  Future<List<String>?> _stillUnused(
    List<String> paths,
    Set<String> checked,
  ) async {
    onChecking(true);
    try {
      return await _look(paths, checked);
    } finally {
      onChecking(false);
    }
  }

  Future<List<String>?> _look(List<String> paths, Set<String> checked) async {
    try {
      await marked.rows.saveOpen();
    } on Object catch (error) {
      _log.warning('nothing removed, a note is not saved: $error');
      refuse(AppStrings.attachmentsNotSaved);
      return null;
    }
    final UnusedVerdict verdict;
    try {
      // A note another program wrote counts too, whether or not the watch
      // told of it.
      await marked.rows.controller.rescanNow();
      verdict = await files.check(paths);
    } on Object catch (error) {
      _log.error('nothing removed, the check failed: $error');
      refuse(AppStrings.attachmentsUnusedUnread);
      return null;
    }
    if (!verdict.complete) {
      refuse(AppStrings.attachmentsUnusedUnread);
      return null;
    }
    return [
      for (final file in verdict.unused) file.path,
      ...verdict.mentioned.keys.where(checked.contains),
    ];
  }

  /// Asks once for all of [going]: how many are lost, and what they take.
  Future<bool> _agreed(BuildContext context, List<String> going) async {
    final files = (await library.queries.byPaths(going)).values;
    if (!context.mounted) return false;
    final bytes = files.fold(0, (sum, file) => sum + file.size);
    return await askAttachmentsDeletion(
      context,
      count: going.length,
      bytes: bytes,
    );
  }
}
