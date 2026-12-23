/// Making new things in the library (issue #100, split out of
/// `shell.dart`): a note, a list note, a voice note, a folder.
///
/// Each is the same shape — ask for a name, create under the guard,
/// report what was made — and none of them needs the shell's state:
/// where to create is a question it asks the library's one rule
/// ([NewItemRule], issue #850), and what to open afterwards is a fact it
/// reports. Notes from a template have a flow of their own,
/// because their directives decide the folder.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/flashcards/card_edits.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/kinds/audio_note.dart';
import 'package:niman/src/ui/kinds/kanban/kanban_kind.dart';
import 'package:niman/src/ui/kinds/list_note.dart';
import 'package:niman/src/ui/kinds/slides/slides_kind.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/whiteboard/whiteboard_content.dart';

/// What a finished create hands back: the row's path, whether it is a
/// folder, and whether the note carries a kind the editor has a GUI for
/// (a list or a voice note), which the shell answers by resetting the
/// kind it is showing.
typedef CreatedItem = ({String path, bool isDir, bool hasKind});

/// Creates notes and folders from the shell's menus, FAB and row menu.
final class ShellCreateFlow {
  /// Creates the flow; the session outlives the shell, the callbacks
  /// read the shell's live state and take its decisions.
  new({
    required this.controller,
    required this.newItemRule,
    required this.guard,
    required this.onCreated,
    this.nameInPlace,
  });

  /// Asks for a new note's or folder's name in the tree, in a row under
  /// `folder` (#712): null where the tree cannot take it — a phone, the
  /// tree out of sight — and the name dialog asks instead. The future is
  /// the name, or null when the row was given up.
  final Future<String?>? Function({
    required String folder,
    required bool isDir,
    required String initial,
  })?
  nameInPlace;

  /// The name of a note or a folder to make in [folder]: typed in the
  /// tree where it can be, else in the dialog titled [title].
  Future<String?> _askName(
    BuildContext context, {
    required String folder,
    required bool isDir,
    required String title,
    required String initial,
  }) =>
      nameInPlace?.call(folder: folder, isDir: isDir, initial: initial) ??
      showNameDialog(context, title: title, initial: initial);

  /// The open library's session.
  final LibrarySession controller;

  /// Where a create with no parent of its own lands: the library's
  /// setting, not the tree selection.
  final NewItemRule newItemRule;

  /// Serializes mutating flows, reporting errors.
  final Future<void> Function(Future<void> Function() action) guard;

  /// Reports what was created; the shell opens it.
  final void Function(CreatedItem item) onCreated;

  /// A note was made by hand: it counts as one (#1576), and the shell opens
  /// it.
  void _made(CreatedItem note) {
    ActivityFeed.noteMade(controller.root);
    onCreated(note);
  }

  /// A plain Markdown note in [parent] (default: where the library's
  /// rule puts new notes).
  Future<void> createNote(BuildContext context, {String? parent}) async {
    final folder = parent ?? newItemRule.folder;
    final name = await _askName(
      context,
      folder: folder,
      isDir: false,
      title: AppStrings.newNoteTitle,
      initial: AppStrings.newNoteTitle,
    );
    if (name == null) return;
    await guard(() async {
      final row = await controller.ops!.createNote(
        parentPath: folder,
        name: name,
      );
      _made((path: row.path, isDir: false, hasKind: false));
    });
  }

  /// A plain Markdown note called [name], made where the library's rule puts
  /// new notes and asking nothing: the palette's **New note «name»**.
  Future<void> createNoteNamed(String name) => guard(() async {
    final row = await controller.ops!.createNote(
      parentPath: newItemRule.folder,
      name: name,
    );
    _made((path: row.path, isDir: false, hasKind: false));
  });

  /// A list note (T-TK-06): a note with `type: list` frontmatter in the
  /// configured list folder (default `Lists`), whatever is selected.
  Future<void> createListNote(BuildContext context) async {
    final name = await showNameDialog(
      context,
      title: AppStrings.newListNoteTitle,
      initial: AppStrings.newListNoteDefault,
    );
    if (name == null) return;
    await guard(() async {
      final ops = controller.ops!;
      final folder = await _ensureListFolder(ops);
      final row = await ops.createNote(
        parentPath: folder,
        name: name,
        content: listNoteContent(),
      );
      _made((path: row.path, isDir: false, hasKind: true));
    });
  }

  /// A voice note: a note with `type: audio` frontmatter in [parent]
  /// (default: where the library's rule puts new notes), ready to record
  /// into.
  Future<void> createAudioNote(BuildContext context, {String? parent}) async {
    final folder = parent ?? newItemRule.folder;
    final name = await showNameDialog(
      context,
      title: AppStrings.newAudioNoteTitle,
      initial: AppStrings.newAudioNoteDefault,
    );
    if (name == null) return;
    await guard(() async {
      final row = await controller.ops!.createNote(
        parentPath: folder,
        name: name,
        content: audioNoteContent(),
      );
      _made((path: row.path, isDir: false, hasKind: true));
    });
  }

  /// A slides note (#534): a note with `type: slides` frontmatter in
  /// [parent] (default: where the library's rule puts new notes, #850; it
  /// used to be the root, whatever was selected, #703), two slides in it
  /// to start from.
  Future<void> createSlidesNote(BuildContext context, {String? parent}) async {
    final folder = parent ?? newItemRule.folder;
    final name = await showNameDialog(
      context,
      title: AppStrings.newSlidesTitle,
      initial: AppStrings.newSlidesDefault,
    );
    if (name == null) return;
    await guard(() async {
      final row = await controller.ops!.createNote(
        parentPath: folder,
        name: name,
        content: slidesNoteContent(name),
      );
      _made((path: row.path, isDir: false, hasKind: true));
    });
  }

  /// A flashcard deck (#533): a note with `type: flashcard` frontmatter in
  /// [parent] (default: where the library's rule puts new notes), with the
  /// head of the table its cards go in.
  Future<void> createFlashcards(BuildContext context, {String? parent}) async {
    final folder = parent ?? newItemRule.folder;
    final name = await showNameDialog(
      context,
      title: AppStrings.newFlashcardsTitle,
      initial: AppStrings.newFlashcardsDefault,
    );
    if (name == null) return;
    await guard(() async {
      final row = await controller.ops!.createNote(
        parentPath: folder,
        name: name,
        content: flashcardNoteContent(),
      );
      _made((path: row.path, isDir: false, hasKind: true));
    });
  }

  /// A Kanban board (#1166): a note with `type: kanban` frontmatter in
  /// [parent] (default: where the library's rule puts new notes), with three
  /// empty columns to start from.
  Future<void> createKanban(BuildContext context, {String? parent}) async {
    final folder = parent ?? newItemRule.folder;
    final name = await showNameDialog(
      context,
      title: AppStrings.newKanbanTitle,
      initial: AppStrings.newKanbanDefault,
    );
    if (name == null) return;
    await guard(() async {
      final row = await controller.ops!.createNote(
        parentPath: folder,
        name: name,
        content: kanbanNoteContent(),
      );
      _made((path: row.path, isDir: false, hasKind: true));
    });
  }

  /// A whiteboard (`.canvas`) in [parent] (default: where the library's rule
  /// puts new notes), empty and named as the user typed (#1609).
  Future<void> createWhiteboard(BuildContext context, {String? parent}) async {
    final folder = parent ?? newItemRule.folder;
    final name = await showNameDialog(
      context,
      title: AppStrings.newWhiteboardTitle,
      initial: AppStrings.newWhiteboardDefault,
    );
    if (name == null) return;
    await guard(() async {
      final ops = controller.ops!;
      var base = sanitizeName(name, fallback: AppStrings.newWhiteboardDefault);
      if (base.toLowerCase().endsWith('.canvas')) {
        base = base.substring(0, base.length - 7).trim();
      }
      if (base.isEmpty) base = AppStrings.newWhiteboardDefault;
      var rel = resolvePath(folder, '$base.canvas');
      for (var n = 2; await ops.find(rel) != null; n++) {
        rel = resolvePath(folder, '$base $n.canvas');
      }
      await ops.saveNote(rel, emptyWhiteboardText, editSession: 0);
      _made((path: rel, isDir: false, hasKind: false));
    });
  }

  /// A folder in [parent] (default: where the library's rule puts new
  /// folders).
  Future<void> createFolder(BuildContext context, {String? parent}) async {
    final folder = parent ?? newItemRule.folder;
    final name = await _askName(
      context,
      folder: folder,
      isDir: true,
      title: AppStrings.newFolderTitle,
      initial: AppStrings.newFolderTitle,
    );
    if (name == null) return;
    await guard(() async {
      final row = await controller.ops!.createFolder(
        parentPath: folder,
        name: name,
      );
      onCreated((path: row.path, isDir: true, hasKind: false));
    });
  }

  /// Makes sure the configured list folder exists, one level at a time,
  /// and returns it.
  ///
  /// The folder is also written back to the settings: a library whose
  /// list folder was only a setting until now ends up with the folder
  /// and the setting agreeing.
  Future<String> _ensureListFolder(NoteOperations ops) async {
    final folder = await ops.listNoteFolder;
    var prefix = '';
    for (final part in folder.split('/')) {
      if (part.isEmpty) continue;
      prefix = prefix.isEmpty ? part : '$prefix/$part';
      final existing = await ops.find(prefix);
      if (existing == null || !existing.isDir) {
        await ops.createFolder(parentPath: parentOf(prefix), name: part);
      }
    }
    await ops.setListNoteFolder(folder: folder);
    return folder;
  }
}
