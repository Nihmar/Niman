/// What several marked tree rows are given beyond a move and a delete
/// (#1455): their export in one zip, a pin, and a copy of the files.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/shell_row_actions.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tree_drag.dart';

/// The marked rows as the menu needs to know them: what each of the three
/// actions can act on among them.
final class MarkedFacts {
  /// Reads [notes], the rows that are still there.
  const new(this.notes);

  /// The marked rows still in the library.
  final List<Note> notes;

  /// The notes that can be pinned: Markdown ones, and those already pinned
  /// whatever they are, so a pin written before the rule can be taken off.
  List<Note> get pinnable => [
    for (final note in notes)
      if (!note.isDir && (isMarkdownNote(note.name) || note.pinned)) note,
  ];

  /// Whether the pin of the marked notes is one to take off: all of them
  /// are pinned already.
  bool get unpins => pinnable.isNotEmpty && pinnable.every((n) => n.pinned);

  /// The files, which are duplicated: a folder holds a tree of its own.
  List<Note> get files => [
    for (final note in notes)
      if (!note.isDir) note,
  ];
}

/// The marked rows' export, pin and duplicate, through the single row's own.
final class ShellMarkedBatch {
  /// Acts through [rows]; [exportSelection] runs the export of the paths.
  new({required this.rows, required this.exportSelection});

  /// The actions on one row: their guard, their callbacks.
  final ShellRowActions rows;

  /// Exports the library-relative paths in one zip, a pointer's menu
  /// growing from the anchor: true once it ran, false when the user turned
  /// back from a dialog.
  final Future<bool> Function(
    BuildContext context,
    List<String> paths,
    Rect anchor,
  )
  exportSelection;

  /// What [paths] are, as the menu offers by it.
  Future<MarkedFacts> facts(List<String> paths) async {
    final ops = rows.controller.ops;
    if (ops == null) return const MarkedFacts([]);
    return MarkedFacts([for (final path in paths) ?await ops.find(path)]);
  }

  /// Exports [paths] and what is under the folders among them, in one zip.
  /// False when the user turned back from a dialog.
  Future<bool> export(BuildContext context, List<String> paths, Rect anchor) =>
      exportSelection(context, treeOutermost(paths), anchor);

  /// Pins the notes among [facts] that are not pinned, or — [unpin] — takes
  /// the pin off those that are.
  Future<bool> pin(MarkedFacts facts, {required bool unpin}) async {
    final ops = rows.controller.ops;
    if (ops == null) return false;
    await rows.guard(() async {
      for (final note in facts.pinnable) {
        if (note.pinned == !unpin) continue;
        await ops.setPinned(note.path, pinned: !unpin);
      }
    });
    return true;
  }

  /// Copies each file among [facts] beside itself. The open notes are saved
  /// once first, so the copies hold what is on screen; one that cannot be
  /// copied does not stop the others, and is counted.
  Future<bool> duplicate(BuildContext context, MarkedFacts facts) async {
    final ops = rows.controller.ops;
    if (ops == null) return false;
    var failed = 0;
    await rows.guard(() async {
      await rows.saveOpen();
      for (final note in facts.files) {
        try {
          await ops.duplicate(note.path);
        } on Object catch (error) {
          const AppLogger(name: 'shell')
              .error('could not duplicate "${note.path}": $error');
          failed++;
        }
      }
    });
    if (failed == 0 || !context.mounted) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        persist: false,
        content: Text(
          '${AppStrings.shellActionFailed} · '
          '${AppStrings.treeMarkedCount(failed)}',
        ),
      ),
    );
    return true;
  }
}
