import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/attachments/duplicates/duplicate_group.dart';
import 'package:niman/src/attachments/duplicates/merge_report.dart';
import 'package:niman/src/attachments/unused/unused_files.dart';
import 'package:niman/src/ui/attachments/attachment_words.dart';
import 'package:niman/src/ui/attachments/attachments_delete_question.dart';
import 'package:niman/src/ui/shell_row_actions.dart';
import 'package:niman/src/ui/strings.dart';

/// *Keep one* of the duplicates (#1582), asked and told of in the attachment
/// manager: the library points every use of the copies at the file kept and
/// only then moves them to the trash; here are the question with the trash
/// off, the notice with its one Undo, and the copies that had to stay.
final class AttachmentsMerge {
  /// Merges over the shell's [rows]; [unused] finds what names a copy by
  /// something that is no link, null where nothing can.
  const new({required this.rows, required this.unused}) : _ofBooks = false;

  /// Merges the same book in several files, identical or not, over the
  /// shell's [rows]. As when a book is deleted from the Books, the folders are
  /// not walked first and nothing goes for good.
  const new ofBooks({required this.rows}) : unused = null, _ofBooks = true;

  /// What is done to one file of the tree.
  final ShellRowActions rows;

  /// What looks for a name in the texts.
  final UnusedFiles? unused;

  final bool _ofBooks;

  /// Keeps the file at [kept] of [group] in the place of the others.
  /// [onProgress] hears how many notes have been gone through.
  Future<void> run(
    BuildContext context,
    DuplicateGroup group,
    String kept, {
    void Function(int done, int total)? onProgress,
  }) async {
    final ops = rows.controller.ops;
    if (ops == null) return;
    final trash = await ops.trashEnabled;
    if (!context.mounted) return;
    if (!trash) {
      if (_ofBooks) return;
      final sure = await askAttachmentsDeletion(
        context,
        count: group.files.length - 1,
        bytes: group.gain,
      );
      if (!sure || !context.mounted) return;
    }
    final messenger = ScaffoldMessenger.maybeOf(context);
    MergeReport? report;
    await rows.guard(() async {
      // A link another program wrote is to follow too, whether or not the
      // watch told of it.
      if (!_ofBooks) await rows.controller.rescanNow();
      report = await ops.mergeDuplicates(
        group,
        kept,
        flushOpen: rows.saveOpen,
        stillNamed: switch (unused) {
          final unused? => (path) => unused.stillNamed(path, instead: kept),
          null => null,
        },
        onProgress: onProgress,
        forGood: !trash,
        evenIfDifferent: _ofBooks,
      );
      report!.trashed.forEach(rows.onDeleted);
      if (report!.rewritten.isNotEmpty) rows.onLinksRewritten?.call();
    });
    final merged = report;
    // The guard said why.
    if (merged == null) return;
    if (merged.trashed.isNotEmpty || merged.canUndo) {
      messenger?.showSnackBar(
        SnackBar(
          persist: false,
          content: Text(
            trash
                ? AppStrings.attachmentsTrashed(merged.trashed.length)
                : AppStrings.deletedMessage,
          ),
          action: merged.canUndo
              ? SnackBarAction(
                  label: AppStrings.actionUndo,
                  onPressed: () => unawaited(_undo(merged, messenger)),
                )
              : null,
        ),
      );
    }
    if (merged.stayed.isNotEmpty && context.mounted) {
      await _tellStayed(context, merged.stayed);
    }
  }

  Future<void> _undo(MergeReport merged, ScaffoldMessengerState messenger) =>
      rows.guard(() async {
        await rows.saveOpen();
        final undone = await merged.undo();
        undone.restored.forEach(rows.onDeleted);
        if (merged.rewritten.isNotEmpty) rows.onLinksRewritten?.call();
        final left = undone.left.length + undone.lost.length;
        if (left == 0 || !messenger.mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text(AppStrings.attachmentsUndoLeft(left))),
        );
      });

  Future<void> _tellStayed(
    BuildContext context,
    Map<String, MergeStay> stayed,
  ) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('attachments-stayed'),
      title: Text(AppStrings.attachmentsStayTitle),
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: SizedBox(
        width: 420,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final MapEntry(key: path, value: why) in stayed.entries)
              ListTile(title: Text(path), subtitle: Text(attachmentStay(why))),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.actionOk),
        ),
      ],
    ),
  );
}
