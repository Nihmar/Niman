import 'package:flutter/material.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/history/history_labels.dart';
import 'package:niman/src/ui/history/note_history_screen.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/ui/window_controller.dart';

const _log = AppLogger(name: 'history');

/// Opens the history of the note at library-relative [path] (mockups
/// H1–H6), from the tree menu or the note's own menu.
///
/// Open editors are saved first, so "Current version" is what is on
/// screen. After a restore, [onRestored] reloads the open note and a
/// snackbar offers Undo, which restores the text the restore replaced.
///
/// [window] is the desktop window the page is drawn in, when it has one:
/// its custom title bar stays over the page (#712).
Future<void> openNoteHistory(
  BuildContext context, {
  required LibrarySession session,
  required UnsavedTracker unsaved,
  required String path,
  required VoidCallback onRestored,
  WindowController? window,
}) async {
  final ops = session.ops;
  if (ops == null) return;
  _log.info('open history "$path"');
  try {
    await unsaved.saveAll();
  } on Object catch (e) {
    // The history still opens: "Current version" is then the disk's.
    _log.warning('open history "$path": saving open notes failed: $e');
  }
  final limit = await session.librarySettings.historyVersions;
  final links = await session.linkSource;
  if (!context.mounted) return;
  final restored = await Navigator.push<HistoryVersion>(
    context,
    MaterialPageRoute(
      builder: (context) => NoteHistoryScreen(
        ops: ops,
        path: path,
        limit: limit,
        server: session.sync?.server,
        links: links,
        window: window,
      ),
    ),
  );
  if (restored == null || !context.mounted) return;
  offerRestoreUndo(
    context,
    ops: ops,
    path: path,
    restored: restored,
    onRestored: onRestored,
  );
}

/// After [restored] went back into the note at [path]: [onRestored]
/// reloads the open note, and a snackbar offers Undo, which restores the
/// text the restore replaced. The history page's and the compare tab's
/// (#712) ending alike.
void offerRestoreUndo(
  BuildContext context, {
  required NoteOperations ops,
  required String path,
  required HistoryVersion restored,
  required VoidCallback onRestored,
}) {
  _log.info('restored "$path" v${restored.number}, offering undo');
  onRestored();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      // An action would keep it up until it is dismissed by hand.
      persist: false,
      key: const Key('history-restored-snack'),
      content: Text(
        AppStrings.historyRestored(
          historyWhen(restored.savedAt, DateTime.now()),
        ),
      ),
      action: SnackBarAction(
        label: AppStrings.actionUndo,
        onPressed: () async {
          await _undoRestore(ops, path);
          onRestored();
        },
      ),
    ),
  );
}

/// Puts back the text a restore replaced: the newest version kept for
/// [HistoryReason.restore].
Future<void> _undoRestore(NoteOperations ops, String path) async {
  try {
    final manifest = await ops.noteHistory(path);
    final before = manifest.versions.lastWhere(
      (v) => v.reason == HistoryReason.restore,
    );
    _log.info('undo restore "$path": back to v${before.number}');
    await ops.restoreNoteVersion(path, before.number);
  } on Object catch (e) {
    _log.error('undo restore "$path" failed: $e');
  }
}
