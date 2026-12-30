/// What a tree-row menu choice does (issue #100, split out of
/// `shell.dart`): rename, move, delete, pin, open outside the app, and
/// the dispatch that turns a chosen action's name into one of them.
///
/// The menu that offers them is `shell_row_menu.dart`, which knows
/// nothing about this file; this file knows nothing about how the menu
/// was presented. Between them sits the action's name.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/convert/convert_sources.dart' show ConvertPick;
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/library/note_relocation.dart';
import 'package:niman/src/library/note_trash.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/todo/task_link_rewrites.dart';
import 'package:niman/src/ui/carried_notes.dart';
import 'package:niman/src/ui/create_kinds.dart';
import 'package:niman/src/ui/file_tree_context.dart';
import 'package:niman/src/ui/folder_picker.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/note_reference_copy.dart';
import 'package:niman/src/ui/rename_check.dart';
import 'package:niman/src/ui/seal/seal_settings.dart';
import 'package:niman/src/ui/shell_create_flow.dart';
import 'package:niman/src/ui/shell_share_moves.dart';
import 'package:niman/src/ui/shell_template_flow.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/widget/widget_pin.dart';
import 'package:path/path.dart' as p;

/// Runs the tree row's actions against the open library.
final class ShellRowActions {
  /// Creates the actions; the flows are the shell's own, so a row menu
  /// and the FAB create a note exactly the same way.
  new({
    required this.controller,
    required this.guard,
    required this.saveOpen,
    required this.creates,
    required this.templates,
    required this.selectedPath,
    required this.onMoved,
    required this.onDeleted,
    required this.onHistory,
    required this.onOpenInNewTab,
    required this.onOpenBeside,
    required this.onConvert,
    this.onRecognize,
    this.renameInPlace,
    this.confirmLinks,
    this.onLinksRewritten,
    this.onLinksProgress,
    this.taskLinks,
    this.unsaved,
  });

  /// Asks whether the links to what a rename or a move took are to follow,
  /// under the library's `LinkUpdate.ask` (#848); null asks nothing, and
  /// those links are then left as written.
  final LinkUpdateConfirm? confirmLinks;

  /// The answer was yes and the links were rewritten on disk (#859), some
  /// time after [onMoved]: the open note re-reads its file.
  final VoidCallback? onLinksRewritten;

  /// How far the rewrite of the links to what moved has come (#1041): it runs
  /// after [onMoved], one batch of notes at a time.
  final LinkRewriteProgress? onLinksProgress;

  /// Plans the rewrite of the links in the tasks that goes with the notes'
  /// (#1152); null leaves the tasks as written.
  final TaskLinkRewrites? taskLinks;

  /// Starts a rename in place in the tree (#707): true when it did — a
  /// desktop with the tree on screen — false to ask in a dialog.
  final bool Function(String path)? renameInPlace;

  /// The open library's session.
  final LibrarySession controller;

  /// Serializes mutating flows, reporting errors.
  final Future<void> Function(Future<void> Function() action) guard;

  /// Writes every open note's unsaved edits to disk (#507). A rename or a
  /// move rewrites the links other notes hold, on disk: an open note's
  /// buffer must be there first, or its next save would put the old links
  /// back. A note that will not save stops the rename with it.
  final Future<void> Function() saveOpen;

  /// The open notes' registry: a delete drops the pending saves of the
  /// editors under what it deletes (#1321). Null in a test without one.
  final UnsavedTracker? unsaved;

  /// Creating a note or a folder in the pressed row's folder.
  final ShellCreateFlow creates;

  /// Creating a note from a template there.
  final ShellTemplateFlow templates;

  /// The selected row, for the actions invoked without one (the note
  /// menu's rename/move/delete).
  final String? Function() selectedPath;

  /// A rename or a move took the row at `from` to `to` — a note, or a
  /// folder with everything under it.
  final void Function(String from, String to) onMoved;

  /// The row at `path` is gone; the shell drops the selection and closes
  /// the note, and the workspace every tab under it.
  final void Function(String path) onDeleted;

  /// Opens the note's history; the shell owns that screen.
  final Future<void> Function(String path) onHistory;

  /// Opens the note in a tab of its own (#23).
  final void Function(String path) onOpenInNewTab;

  /// Opens the note in the other pane, splitting first if need be.
  final void Function(String path) onOpenBeside;

  /// Converts the row — a note, a folder, a book, a web page — as the Convert
  /// dialog asks (#1548).
  final Future<void> Function(List<ConvertPick> picks) onConvert;

  /// Recognizes the text of the file at `path` (#594); null offers none.
  final void Function(String path)? onRecognize;

  /// Runs [action] for [note], creating in [here] where the action makes
  /// something new. A null action (the menu was dismissed) does nothing.
  /// [anchor] is where the row's menu opened, for a choice that asks more.
  Future<void> run(
    BuildContext context,
    String? action,
    Note note,
    String here, {
    Rect? anchor,
  }) async {
    if (action == null) return;
    switch (action) {
      case 'note':
        await creates.createNote(context, parent: here);
      case 'template':
        await templates.createFromTemplate(context, parent: here);
      case 'folder':
        await creates.createFolder(context, parent: here);
      case 'quicknote':
        await guard(() async {
          await controller.ops!.setQuickNotePath(path: note.path);
          controller.notify();
        });
      case 'pin':
        await guard(() async {
          await controller.ops!.setPinned(note.path, pinned: !note.pinned);
        });
      case 'pinwidget':
        await pinToWidget(context, note);
      case 'history':
        await onHistory(note.path);
      case 'convert':
        await onConvert([(path: note.path, isDir: note.isDir)]);
      case 'recognize':
        onRecognize?.call(note.path);
      case 'newtab':
        onOpenInNewTab(note.path);
      case 'beside':
        onOpenBeside(note.path);
      case 'reveal':
        await openOutside(context, note, TreeContextAction.openInFileManager);
      case 'openexternal':
        await openOutside(context, note, TreeContextAction.openInDefaultApp);
      case 'copypath':
        await copyNotePath(note.path);
      case 'copywikilink':
        await copyNoteWikilink(
          note.path,
          suggester: await controller.wikilinkSuggester,
        );
      case 'rename':
        await rename(context, note.path);
      case 'move':
        await move(context, note.path);
      case 'duplicate':
        await duplicate(context, note.path);
      case 'delete':
        await delete(context, note.path);
      default:
        // The kinds a folder creates in place: one table (#1013).
        await createKindFromMenu(action, creates, context, parent: here);
    }
  }

  /// Hands the next placed note widget this note (issue 6).
  Future<void> pinToWidget(BuildContext context, Note note) async {
    final root = controller.root;
    if (root == null) return;
    final pinned = await saveWidgetPin(libraryPath: root, notePath: note.path);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        // An action would keep it up until it is dismissed by hand.
        persist: false,
        content: Text(
          pinned ? AppStrings.pinnedForWidget : AppStrings.pinWidgetUnavailable,
        ),
      ),
    );
  }

  /// Renames [path], or the selected row when none is given: in place in
  /// the tree when [renameInPlace] takes it, in a dialog otherwise.
  Future<void> rename(BuildContext context, [String? path]) async {
    final sel = path ?? selectedPath();
    if (sel == null) return;
    if (renameInPlace?.call(sel) ?? false) return;
    final name = await showNameDialog(
      context,
      title: AppStrings.actionRename,
      initial: p.basename(sel),
    );
    if (name == null) return;
    await guard(() async {
      await saveOpen();
      final row = await controller.ops!.rename(
        sel,
        name,
        confirmLinks: confirmLinks,
        onLinksRewritten: onLinksRewritten,
        onLinksProgress: onLinksProgress,
        flushOpen: saveOpen,
        taskLinks: taskLinks,
      );
      onMoved(sel, row.path);
    });
  }

  /// Renames [path] to [name] from the tree's field (#707): null once
  /// done, or why the name cannot be, the field left open to fix it.
  Future<String?> renameTo(String path, String name) async {
    final ops = controller.ops;
    if (ops == null) return null;
    final row = await ops.find(path);
    if (row == null) return null;
    final problem = await renameProblem(ops, path, name, isDir: row.isDir);
    if (problem != null) return problem;
    await guard(() async {
      await saveOpen();
      final renamed = await ops.rename(
        path,
        name,
        confirmLinks: confirmLinks,
        onLinksRewritten: onLinksRewritten,
        onLinksProgress: onLinksProgress,
        flushOpen: saveOpen,
        taskLinks: taskLinks,
      );
      onMoved(path, renamed.path);
    });
    return null;
  }

  /// Moves [path] into a folder chosen from a dialog.
  Future<void> move(BuildContext context, [String? path]) async {
    final sel = path ?? selectedPath();
    if (sel == null) return;
    final folders = await controller.tree.folders();
    if (!context.mounted) return;
    // A folder cannot move into itself or its own subtree, so those
    // targets are not offered.
    final candidates = [
      for (final folder in folders)
        if (folder.path != sel && !isUnder(sel, folder.path)) folder,
    ];
    final target = await showFolderPicker(
      context,
      title: AppStrings.moveTitle(p.basename(sel)),
      subtitle: AppStrings.chooseDestination,
      confirmLabel: AppStrings.actionMove,
      allowRoot: true,
      folders: candidates,
      ops: controller.ops!,
    );
    if (target == null || !context.mounted) return;
    final server = controller.sync?.server;
    if (!await confirmSharedMove(context, server, [sel], target)) return;
    await moveTo(sel, target);
  }

  /// Moves [path] into [target] — a folder's path, `''` for the root — as
  /// [move] does once its dialog answers: what a drop in the tree runs
  /// (#567).
  Future<void> moveTo(String path, String target) => guard(() async {
    await saveOpen();
    await moveSaved(path, target);
  });

  /// Copies the file at [path] beside itself, under a unique name (#1100).
  ///
  /// The open notes are saved first, so the copy is of what is on screen
  /// rather than of a buffer's last autosave; the tree hears of the new row
  /// from the index, as it does of every creation.
  Future<void> duplicate(BuildContext context, String path) => guard(() async {
    await saveOpen();
    await controller.ops!.duplicate(path);
  });

  /// [moveTo] for a caller that holds the [guard] and has written the open
  /// notes itself (#1012): several rows moved one after the other save them
  /// once, not once per row, and answer to one guard, not one each.
  Future<void> moveSaved(String path, String target) async {
    final row = await controller.ops!.move(
      path,
      target,
      confirmLinks: confirmLinks,
      onLinksRewritten: onLinksRewritten,
      onLinksProgress: onLinksProgress,
      flushOpen: saveOpen,
      taskLinks: taskLinks,
    );
    onMoved(path, row.path);
  }

  /// Deletes [path], into the trash or for good depending on the
  /// library's trash setting. A move to the trash needs no question —
  /// the snackbar's Undo takes it back — while a permanent delete still
  /// asks (#712).
  ///
  /// Notes of its own — companions, an OCR sidecar — are the exception
  /// (#717): the question appears to offer taking them along, with the
  /// answer given last time as the emphasised action, and one Undo brings
  /// the file and its notes back together. The question appears only when
  /// there is something to carry, so a plain note still deletes without
  /// one. The open editors write first: what one of them has not saved may
  /// be what makes such a note, and the question would not know of it.
  Future<void> delete(BuildContext context, [String? path]) async {
    final sel = path ?? selectedPath();
    if (sel == null) return;
    final ops = controller.ops;
    if (ops == null) return;
    final trash = await ops.trashEnabled;
    if (!context.mounted) return;
    final name = p.basename(sel);
    final isDir = (await ops.find(sel))?.isDir ?? false;
    if (!context.mounted) return;
    if (!await _saveOpen(ScaffoldMessenger.of(context), sel)) return;
    var carry = await _notesAbout(sel, isDir: isDir);
    if (!context.mounted) return;
    // The last answer is the emphasised one, so the usual choice is one
    // Enter away (#717).
    final takeNotesDefault = await ops.deleteCarriesNotes;
    if (!context.mounted) return;
    if (carry.isNotEmpty || !trash) {
      final takeNotes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppStrings.actionDelete),
          content: Text(trash ? name : AppStrings.deleteForeverConfirm(name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.actionCancel),
            ),
            if (carry.isEmpty)
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(AppStrings.actionDelete),
              )
            else ...[
              _deleteChoice(
                context,
                key: const Key('delete-carry-no'),
                // "Only the file" is not what a folder is (#775).
                label: isDir
                    ? AppStrings.actionDelete
                    : AppStrings.deleteFileOnly,
                primary: !takeNotesDefault,
                choice: false,
              ),
              _deleteChoice(
                context,
                key: const Key('delete-carry-yes'),
                label: AppStrings.deleteNotesToo(carry.length),
                primary: takeNotesDefault,
                choice: true,
              ),
            ],
          ],
        ),
      );
      if (takeNotes == null) return;
      if (carry.isNotEmpty && takeNotes != takeNotesDefault) {
        await ops.setDeleteCarriesNotes(enabled: takeNotes);
      }
      if (!takeNotes) carry = const [];
    }
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    await guard(() async {
      if (!await deleteOpen(messenger, ops, sel)) return;
      onDeleted(sel);
      // Each note on its own (#775): one that will not go must not leave
      // the file and the notes before it in the trash with no Undo — the
      // notice comes first, and the failure is reported after it.
      final taken = <String>[];
      (Object, StackTrace)? failure;
      for (final note in carry) {
        try {
          if (!await deleteOpen(messenger, ops, note)) continue;
          onDeleted(note);
          taken.add(note);
        } on Object catch (error, stack) {
          failure ??= (error, stack);
        }
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            // An action would keep it up until it is dismissed by hand.
            persist: false,
            content: Text(
              trash ? AppStrings.movedToTrash : AppStrings.deletedMessage,
            ),
            // The file sits in the trash: the notice offers the way
            // back (issue #131). A hard delete has nothing to restore.
            action: trash
                ? SnackBarAction(
                    label: AppStrings.actionUndo,
                    onPressed: () =>
                        unawaited(undoDelete(ops, [sel, ...taken])),
                  )
                : null,
          ),
        );
      }
      if (failure case (final error, final stack)?) {
        Error.throwWithStackTrace(error, stack);
      }
    });
  }

  /// One of the delete question's two actions (#717): the remembered one
  /// is the filled button, waiting for Enter.
  Widget _deleteChoice(
    BuildContext context, {
    required Key key,
    required String label,
    required bool primary,
    required bool choice,
  }) {
    void pick() => Navigator.pop(context, choice);
    return primary
        ? FilledButton(
            key: key,
            autofocus: true,
            onPressed: pick,
            child: Text(label),
          )
        : TextButton(key: key, onPressed: pick, child: Text(label));
  }

  /// The notes about [sel] (#717), from the library's own sources.
  Future<List<String>> _notesAbout(String sel, {required bool isDir}) async {
    final ops = controller.ops;
    if (ops == null) return const [];
    final fields = await controller.fieldSource;
    final links = await controller.linkSource;
    if (fields == null || links == null) return const [];
    final carried = await CarriedNotes(
      ops: ops,
      fields: fields,
      links: links,
      root: controller.root,
      annotationsFolder: await ops.annotationsFolder,
    ).of(sel, isDir: isDir);
    return carried;
  }

  /// Deletes the library-relative [path] after the open editors at or under
  /// it wrote what they had not saved (#1321): the trash holds the latest
  /// text, and Undo brings that back. What is left to write is then dropped,
  /// since a save after the delete — an editor's debounce — would write the
  /// note back to the old path. A note that will not save stops the delete
  /// and says so: answers false, nothing deleted. A delete that fails gives
  /// the editors their saves back, their edits untouched.
  Future<bool> deleteOpen(
    ScaffoldMessengerState messenger,
    NoteOperations ops,
    String path,
  ) async {
    if (!await _saveOpen(messenger, path)) return false;
    final root = controller.root;
    final abs = root == null ? null : p.join(root, path);
    final tracker = unsaved;
    if (abs != null) await tracker?.discardUnder(abs);
    try {
      await ops.delete(path);
    } on Object {
      if (abs != null) tracker?.restoreUnder(abs);
      rethrow;
    }
    return true;
  }

  /// [deleteOpen] for each of [paths], none under another, deleted together:
  /// answers the ones that are gone. One whose text would not save, or that
  /// will not go, stays and does not stop the others.
  Future<List<String>> deleteAllOpen(
    ScaffoldMessengerState messenger,
    NoteOperations ops,
    List<String> paths,
  ) async {
    final root = controller.root;
    final tracker = unsaved;
    final ready = <String>[];
    for (final path in paths) {
      if (!await _saveOpen(messenger, path)) continue;
      if (root != null) await tracker?.discardUnder(p.join(root, path));
      ready.add(path);
    }
    var failed = <String, Object>{};
    try {
      failed = await ops.deleteAll(ready);
    } on Object catch (error) {
      failed = {for (final path in ready) path: error};
    }
    for (final MapEntry(key: path, value: error) in failed.entries) {
      const AppLogger(name: 'shell').error('could not delete "$path": $error');
      if (root != null) tracker?.restoreUnder(p.join(root, path));
    }
    return [
      for (final path in ready)
        if (!failed.containsKey(path)) path,
    ];
  }

  /// Has the open editors at or under the library-relative [path] write what
  /// they have not saved; false, once said, when one of them cannot.
  Future<bool> _saveOpen(ScaffoldMessengerState messenger, String path) async {
    final root = controller.root;
    if (root == null) return true;
    try {
      await unsaved?.saveUnder(p.join(root, path));
      return true;
    } on SaveUnderFailed catch (failure) {
      if (messenger.mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              AppStrings.noteHeldSaveFailed(
                p.basenameWithoutExtension(failure.path),
              ),
            ),
          ),
        );
      }
      return false;
    }
  }

  /// Brings back the just deleted [paths], all at once; one that will not
  /// come is told once the others are back.
  Future<void> undoDelete(NoteOperations ops, List<String> paths) =>
      guard(() async {
        final names = await _justDeleted(ops, paths);
        final failed = await ops.restoreAllTrash([...names.values]);
        for (final MapEntry(key: path, value: name) in names.entries) {
          if (!failed.containsKey(name)) onDeleted(path);
        }
        if (failed.values.firstOrNull case final error?) {
          Error.throwWithStackTrace(error, StackTrace.current);
        }
      });

  /// The trash name of the freshest deletion of each of [paths], by path,
  /// over one read of the trash; one that is not there is left out.
  ///
  /// Deleting twice in a row stacks two entries for the same original
  /// path, so the newest deletion wins.
  Future<Map<String, String>> _justDeleted(
    NoteOperations ops,
    List<String> paths,
  ) async {
    final asked = paths.toSet();
    final newest = <String, TrashItem>{};
    for (final item in await ops.trashItems()) {
      final path = item.originalPath;
      if (!asked.contains(path)) continue;
      final held = newest[path];
      if (held == null || item.deletedAt.isAfter(held.deletedAt)) {
        newest[path] = item;
      }
    }
    return {
      for (final MapEntry(:key, :value) in newest.entries) key: value.name,
    };
  }

  /// Shows the note in the file manager, or opens it in its default app
  /// (issue #76). A failure is reported where it happened.
  Future<void> openOutside(
    BuildContext context,
    Note note,
    TreeContextAction action,
  ) async {
    final root = controller.root;
    if (root == null) return;
    final outcome = await runTreeContextAction(p.join(root, note.path), action);
    if (!context.mounted) return;
    if (outcome == TreeContextOutcome.opened) {
      if (action == TreeContextAction.openInDefaultApp) {
        sayIfCopied(context, p.join(root, note.path));
      }
      return;
    }
    final message = switch (outcome) {
      TreeContextOutcome.missing => AppStrings.openFileMissing,
      _ => AppStrings.openFileFailed,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
