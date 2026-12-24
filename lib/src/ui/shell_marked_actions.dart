/// What a desktop does to several tree rows marked together (#712): their
/// menu, a delete of them all with one Undo, and a move of them all into
/// one folder. One row at a time stays [ShellRowActions]'s.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/folder_picker.dart';
import 'package:niman/src/ui/shell_marked_batch.dart';
import 'package:niman/src/ui/shell_marked_entries.dart';
import 'package:niman/src/ui/shell_row_actions.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_drag.dart';
import 'package:niman/src/ui/tree_marks.dart';

/// The marked rows' actions, through the single row's own.
final class ShellMarkedActions {
  /// Acts through [rows], the shell's actions on one row; [batch] gives
  /// them their conversion, pin and copy (#1455, #1548). An action that is
  /// carried out ends the selection (#1549) that [marks] holds.
  new(this.rows, this.batch, this.marks);

  /// The actions on one row: their guard, their callbacks, their moves.
  final ShellRowActions rows;

  /// What the marked rows are exported, pinned and duplicated with.
  final ShellMarkedBatch batch;

  /// The rows marked, whose selection an action carried out ends.
  final TreeMarks marks;

  /// The drop being carried out, or the last one: the next waits behind it.
  Future<void> _lastMove = Future<void>.value();

  /// The menu of [paths], at [anchor]: how many, then what they can be
  /// given — Pin, Convert…, Move…, Duplicate — and Delete.
  Future<void> menu(
    BuildContext context,
    List<String> paths,
    Rect anchor,
  ) async {
    final facts = await batch.facts(paths);
    if (!context.mounted) return;
    final action = await showActionSheet<MarkedAction>(
      context,
      anchor: anchor,
      title: AppStrings.treeMarkedCount(paths.length),
      items: (context) {
        final error = Theme.of(context).colorScheme.error;
        return [
          for (final entry in markedEntries(facts))
            if (entry.enabled)
              ListTile(
                key: Key('marked-menu-${entry.action.name}'),
                leading: Icon(
                  entry.icon,
                  color: entry.destructive ? error : null,
                ),
                title: Text(
                  entry.label,
                  style: entry.destructive ? TextStyle(color: error) : null,
                ),
                onTap: () => Navigator.pop(context, entry.action),
              ),
        ];
      },
    );
    if (action == null || !context.mounted) return;
    await run(context, action, paths, facts, anchor);
  }

  /// Carries out [action] on [paths], which [facts] describes, a pointer's
  /// dialog growing from [anchor]. True once it was carried out, false when
  /// the user turned back from its dialog: the selection (#1549) ends with
  /// the one and stays through the other.
  Future<bool> run(
    BuildContext context,
    MarkedAction action,
    List<String> paths,
    MarkedFacts facts,
    Rect anchor,
  ) async {
    final bool done;
    switch (action) {
      case MarkedAction.pin:
        done = await batch.pin(facts, unpin: facts.unpins);
      case MarkedAction.convert:
        done = await batch.convert(context, facts);
      case MarkedAction.duplicate:
        done = await batch.duplicate(context, facts);
      case MarkedAction.move:
        done = await move(context, paths);
      case MarkedAction.delete:
        done = await delete(context, paths);
    }
    if (done && marks.selecting) marks.clear();
    return done;
  }

  /// Moves [paths] into one folder chosen from a dialog: no folder among
  /// them, nor one inside them, is offered.
  /// True once they were moved, false when the dialog was turned back from.
  Future<bool> move(BuildContext context, List<String> paths) async {
    final ops = rows.controller.ops;
    if (ops == null) return false;
    final folders = await rows.controller.tree.folders();
    if (!context.mounted) return false;
    final marked = paths.toSet();
    bool moving(String folder) =>
        marked.contains(folder) || isUnderAny(marked, folder);
    final target = await showFolderPicker(
      context,
      title: AppStrings.moveTitle(AppStrings.treeMarkedCount(paths.length)),
      subtitle: AppStrings.chooseDestination,
      confirmLabel: AppStrings.actionMove,
      allowRoot: true,
      folders: [
        for (final folder in folders)
          if (!moving(folder.path)) folder,
      ],
      ops: ops,
    );
    if (target == null || !context.mounted) return false;
    await moveTo(context, paths, target);
    return true;
  }

  /// Moves [paths] into [folder] — a drop's destination (#996), or the
  /// dialog's answer — each outermost path on its own: a row inside
  /// another marked folder goes with it.
  ///
  /// A drop made while another is still moving waits for it (#1012), so two
  /// never run over the same rows; the second then finds what the first
  /// took away and reports it as rows that did not move.
  Future<void> moveTo(
    BuildContext context,
    List<String> paths,
    String folder,
  ) async {
    final before = _lastMove;
    final done = Completer<void>();
    _lastMove = done.future;
    try {
      await before;
      if (!context.mounted) return;
      await _moveNow(context, paths, folder);
    } finally {
      done.complete();
    }
  }

  Future<void> _moveNow(
    BuildContext context,
    List<String> paths,
    String folder,
  ) async {
    final outermost = treeOutermost(paths);
    // One row is the row's own move, as ever: no report, and its guard's
    // message when it fails.
    if (outermost.length < 2) {
      for (final path in outermost) {
        await rows.moveTo(path, folder);
      }
      return;
    }
    var ran = false;
    var moved = 0;
    var failed = 0;
    await rows.guard(() async {
      ran = true;
      // Once for all of them: a move writes the links of other notes, on
      // disk, and an open note's buffer must be there first (#507).
      await rows.saveOpen();
      for (final path in outermost) {
        // A row that cannot move must not stop the others, nor be lost
        // among them: it is counted.
        try {
          await rows.moveSaved(path, folder);
          moved++;
        } on Object catch (error) {
          const AppLogger(name: 'shell')
              .error('could not move "$path": $error');
          failed++;
        }
      }
    });
    if (!context.mounted) return;
    // The guard was busy with another flow: nothing was tried.
    if (!ran) failed = outermost.length;
    final movedLine = AppStrings.treeMarkedCount(moved);
    final failedLine = AppStrings.treeMarkedCount(failed);
    final report = [
      if (moved > 0) '${AppStrings.movedMessage} · $movedLine',
      if (failed > 0) '${AppStrings.shellActionFailed} · $failedLine',
    ];
    if (report.isEmpty) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(persist: false, content: Text(report.join('\n'))));
  }

  /// Deletes [paths]: into the trash at once, one Undo bringing them all
  /// back; for good only once asked. Their own notes (#717) stay: that
  /// question is one file's, not a selection's.
  /// True once some were deleted, false when the question was answered no.
  ///
  /// [asked] says the question was asked already; [also] is a line more for
  /// the notice.
  Future<bool> delete(
    BuildContext context,
    List<String> paths, {
    bool asked = false,
    String? also,
  }) async {
    final ops = rows.controller.ops;
    if (ops == null) return false;
    final trash = await ops.trashEnabled;
    if (!context.mounted) return false;
    if (!trash && !asked) {
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppStrings.actionDelete),
          content: Text(AppStrings.treeMarkedCount(paths.length)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.actionCancel),
            ),
            TextButton(
              key: const Key('marked-delete-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppStrings.actionDelete),
            ),
          ],
        ),
      );
      if (sure != true || !context.mounted) return false;
    }
    final gone = <String>[];
    var ran = false;
    var failed = 0;
    final messenger = ScaffoldMessenger.of(context);
    final outermost = treeOutermost(paths);
    await rows.guard(() async {
      ran = true;
      for (final path in outermost) {
        // One that will not go — another program holds it — must not stop
        // the others, nor take their Undo away: it is counted.
        try {
          if (!await rows.deleteOpen(messenger, ops, path)) {
            // Its text could not be saved first, which was said.
            failed++;
            continue;
          }
          rows.onDeleted(path);
          gone.add(path);
        } on Object catch (error) {
          const AppLogger(name: 'shell')
              .error('could not delete "$path": $error');
          failed++;
        }
      }
    });
    // The guard was busy with another flow: nothing was tried.
    if (!ran) failed = outermost.length;
    if (gone.isEmpty && failed == 0 || !context.mounted) {
      return gone.isNotEmpty;
    }
    final failedLine = AppStrings.treeMarkedCount(failed);
    final said = trash ? AppStrings.movedToTrash : AppStrings.deletedMessage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        persist: false,
        content: Text(
          [
            if (gone.isNotEmpty)
              '$said · ${AppStrings.treeMarkedCount(gone.length)}',
            if (failed > 0) '${AppStrings.shellActionFailed} · $failedLine',
            ?also,
          ].join('\n'),
        ),
        action: trash && gone.isNotEmpty
            ? SnackBarAction(
                label: AppStrings.actionUndo,
                onPressed: () => unawaited(
                  rows.guard(() async {
                    final names = await rows.justDeletedOf(ops, gone);
                    for (final path in gone) {
                      final name = names[path];
                      if (name == null) continue;
                      await ops.restoreTrash(name);
                      rows.onDeleted(path);
                    }
                  }),
                ),
              )
            : null,
      ),
    );
    return gone.isNotEmpty;
  }
}
