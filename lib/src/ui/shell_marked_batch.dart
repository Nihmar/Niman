/// What several marked tree rows are given beyond a move and a delete
/// (#1455): their conversion, a pin, and a copy of the files.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/convert/convert_sources.dart' show ConvertPick;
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

/// The marked rows' conversion, pin and duplicate, through the single row's
/// own.
final class ShellMarkedBatch {
  /// Acts through [rows]; [convertSelection] runs the conversion of the picks.
  new({required this.rows, required this.convertSelection});

  /// The actions on one row: their guard, their callbacks.
  final ShellRowActions rows;

  /// Converts the picked rows, library-relative. `onStarted` is told once the
  /// run has started — the dialog confirmed, the questions answered — which is
  /// when the selection ends, not when the run does: on a desktop it goes on
  /// under its card for minutes.
  final Future<void> Function(
    BuildContext context,
    List<ConvertPick> picks,
    void Function() onStarted,
  )
  convertSelection;

  /// What [paths] are, as the menu offers by it.
  Future<MarkedFacts> facts(List<String> paths) async {
    if (rows.controller.ops == null) return const MarkedFacts([]);
    final found = await rows.controller.tree.byPaths(paths);
    return MarkedFacts([for (final path in paths) ?found[path]]);
  }

  /// Converts the outermost of [facts] — notes, folders, books, pages — as
  /// one conversion. True once it started, false when the user turned back
  /// from the dialog or a question: the selection (#1549) ends with the one
  /// and stays through the other.
  Future<bool> convert(BuildContext context, MarkedFacts facts) async {
    final outermost = treeOutermost([
      for (final note in facts.notes) note.path,
    ]);
    final kept = outermost.toSet();
    final found = [
      for (final note in facts.notes)
        if (kept.contains(note.path)) note,
    ];
    if (found.isEmpty || !context.mounted) return false;
    return await startedOrEnded(
      (onStarted) => convertSelection(context, [
        for (final note in found) (path: note.path, isDir: note.isDir),
      ], onStarted),
    );
  }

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

/// Runs [run], and answers true as soon as it says it started — the dialog
/// confirmed, the questions answered — while the work goes on; false when it
/// ends without having started.
///
/// This is when the tree's selection ends (#1548): a run on a desktop goes on
/// under its card for minutes, and a dialog turned back from leaves the
/// selection as it was.
Future<bool> startedOrEnded(
  Future<void> Function(void Function() onStarted) run,
) {
  final started = Completer<bool>();
  unawaited(
    run(() {
          if (!started.isCompleted) started.complete(true);
        })
        // A failure is the run's own to say; the selection stays.
        .then<void>((_) {}, onError: (Object _) {})
        .whenComplete(() {
          if (!started.isCompleted) started.complete(false);
        }),
  );
  return started.future;
}
