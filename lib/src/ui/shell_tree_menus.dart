/// The tree's and the grid's menus (issue #100): a row's, held or
/// right-clicked, the empty space's, and the tree footer's New menu. What
/// a choice does is [ShellRowActions]'s and the creation flows'; this asks
/// which choice it is and hands it on.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/db/index_database.dart';
import 'package:niman/src/ui/action_sheet.dart';
import 'package:niman/src/ui/capture/capture_flow.dart';
import 'package:niman/src/ui/convert/convert_flow.dart';
import 'package:niman/src/ui/create_kinds.dart';
import 'package:niman/src/ui/journal/journal_flow.dart';
import 'package:niman/src/ui/new_shell_items.dart';
import 'package:niman/src/ui/shell_projects.dart';
import 'package:niman/src/ui/shell_row_actions.dart';
import 'package:niman/src/ui/shell_row_menu.dart';
import 'package:niman/src/ui/shell_share.dart';
import 'package:niman/src/ui/tree_selection_flow.dart';

/// The menus over the Files pane, run through the shell's row actions.
final class ShellTreeMenus {
  /// Menus whose choices [rows] carries out, [convert] converting a folder or
  /// the library, [journal] and [capture] behind the New menu's
  /// entries of theirs. [features], [offersOcr] and [wide] are read when a
  /// menu opens: what it offers follows them.
  new({
    required this.rows,
    required this.convert,
    required this.journal,
    required this.capture,
    required this.features,
    required this.offersOcr,
    required this.wide,
    required this.selecting,
  });

  /// The actions on one row, and the creation flows they hold.
  final ShellRowActions rows;

  /// Convert…: a folder's, the library's.
  final ConvertFlow convert;

  /// Today's journal entry, the New menu's first entry.
  final JournalFlow journal;

  /// A web page captured as a note.
  final CaptureFlow capture;

  /// The library's features: a menu offers what is on.
  final Features Function() features;

  /// Whether a row's menu offers Recognize text (#594).
  final bool Function() offersOcr;

  /// Whether the shell is the wide one: a row's menu offers a new tab.
  final bool Function() wide;

  /// The selection (#1549), which a row's menu starts, and which a folder's
  /// gives or takes its files.
  final TreeSelectionFlow selecting;

  /// Shows Search scoped to a folder (#1462), which a folder's menu offers;
  /// set by the tab bodies, which own the Search tab's requests.
  void Function(String folder)? searchInFolder;

  /// The projects, which a folder's menu makes one of (#1590); set by the tab
  /// bodies, which own them.
  ShellProjects? projects;

  /// Opens a book, a PDF or a comic in incognito, which its row's menu offers;
  /// set by the tab bodies.
  void Function(String path)? readIncognito;

  /// Opens the quick note, which the New menu offers; set by the tab bodies.
  VoidCallback? openQuickNote;

  /// The tree's right-click menus, which one opened and when: a row's and
  /// the background's were both seen on one click (0.0.9 test round).
  /// Sharing a row, in a library on a sync server.
  late final ShellShare _share = ShellShare(
    controller: rows.controller,
    saveOpen: rows.saveOpen,
  );

  static const AppLogger _treeMenuLog = AppLogger(name: 'tree.menu');

  /// Long-press context menu on a tree row (T-UI-05): the note actions,
  /// scoped to the pressed row. New note/folder target the row's folder
  /// (issue #100 moved the menu itself into `shell_row_menu.dart`).
  /// A pointer's menu grows from [anchor], the row held. A row that is
  /// [markable] offers **Select** (#1549); a pinned note's copy is not.
  Future<void> rowMenu(
    BuildContext context,
    Note note,
    Rect? anchor, {
    bool markable = true,
  }) async {
    final here = note.isDir ? note.path : parentOf(note.path);
    final isQuickNote = await rows.controller.ops?.quickNotePath == note.path;
    final deselects = await _deselects(note, markable: markable);
    if (!context.mounted) return;
    final action = await showRowMenuSheet(
      context,
      note: note,
      isQuickNote: isQuickNote,
      offersRecognize: offersOcr(),
      offersSelect: markable,
      offersDeselect: deselects,
      offersProject: projects?.canBecome(note) ?? false,
      offersShare: _share.offers(note),
      features: features(),
      anchor: anchor,
    );
    if (!context.mounted) return;
    await _run(context, action, note, here, anchor: anchor);
  }

  /// Right-click context menu on a tree row (T-PP-20): the same actions
  /// at the cursor instead of in the phone's bottom sheet.
  Future<void> rowMenuAt(
    BuildContext context,
    Note note,
    Offset position, {
    bool markable = true,
  }) async {
    _treeMenuLog.debug('row menu asked: "${note.path}"');
    final here = note.isDir ? note.path : parentOf(note.path);
    final isQuickNote = await rows.controller.ops?.quickNotePath == note.path;
    final deselects = await _deselects(note, markable: markable);
    if (!context.mounted) return;
    final action = await showRowMenuAt(
      context,
      note: note,
      isQuickNote: isQuickNote,
      position: position,
      offersNewTab: wide(),
      offersRecognize: offersOcr(),
      offersSelect: markable,
      offersDeselect: deselects,
      offersProject: projects?.canBecome(note) ?? false,
      offersShare: _share.offers(note),
      features: features(),
    );
    _treeMenuLog.debug('row menu closed: "${note.path}" -> $action');
    if (!context.mounted) return;
    await _run(context, action, note, here, anchor: menuAnchorAt(position));
    _treeMenuLog.debug('row menu action done: "${note.path}" $action');
  }

  /// Whether [note]'s menu offers to let its marked files go: a folder's, when
  /// it has any.
  Future<bool> _deselects(Note note, {required bool markable}) async =>
      markable && note.isDir && await selecting.folders.holdsFiles(note.path);

  /// Runs a row menu's [action]: the search in a folder is the shell's, the
  /// rest is the row actions'.
  Future<void> _run(
    BuildContext context,
    String? action,
    Note note,
    String here, {
    required Rect? anchor,
  }) async {
    if (action == searchInFolderAction) {
      searchInFolder?.call(note.path);
      return;
    }
    if (action == shareRowAction) {
      await _share.run(context, note);
      return;
    }
    if (action == makeProjectAction) {
      await projects?.makeFolder(note.path);
      return;
    }
    if (action == readIncognitoAction) {
      readIncognito?.call(note.path);
      return;
    }
    if (action == selectRowAction) {
      selecting.start(note.path);
      return;
    }
    if (action == selectAllInFolderAction) {
      await selecting.selectAllInFolder(folder: note.path);
      return;
    }
    if (action == deselectInFolderAction) {
      await selecting.letGoInFolder(folder: note.path);
      return;
    }
    await rows.run(context, action, note, here, anchor: anchor);
  }

  /// The right-click menu on the tree's empty space: a note, a note from a
  /// template or a folder, at the library's root.
  Future<void> treeBackgroundAt(BuildContext context, Offset position) async {
    _treeMenuLog.debug('background menu asked');
    final action = await showTreeBackgroundMenuAt(
      context,
      position: position,
      features: features(),
    );
    _treeMenuLog.debug('background menu closed -> $action');
    if (!context.mounted) return;
    await _runBackground(context, action, '');
  }

  /// The right-click menu on the grid's empty space: a note, a note from
  /// a template or a folder in the folder shown, and that folder's Convert
  /// (the library's at the root).
  Future<void> gridBackgroundAt(
    BuildContext context,
    String folder,
    Offset position,
  ) async {
    final here = folder.isEmpty ? null : folder;
    final action = await showTreeBackgroundMenuAt(
      context,
      position: position,
      here: here,
      features: features(),
    );
    if (!context.mounted) return;
    await _runBackground(context, action, folder);
  }

  /// Runs an empty space's menu [action] in [folder] (`''` the root): the
  /// conversion the menu offers there — a folder's, or the library's at the
  /// root — or what it makes.
  Future<void> _runBackground(
    BuildContext context,
    String? action,
    String folder,
  ) async {
    switch (action) {
      case 'note':
        await rows.creates.createNote(context, parent: folder);
      case 'template':
        await rows.templates.createFromTemplate(context, parent: folder);
      case 'folder':
        await rows.creates.createFolder(context, parent: folder);
      case 'convertfolder':
        await convert.convertPicks(context, [(path: folder, isDir: true)]);
      case searchInFolderAction:
        searchInFolder?.call(folder);
      case 'convertlibrary':
        await convert.convertPicks(context, [(path: '', isDir: true)]);
      default:
        // The kinds a folder creates in place: one table (#1013).
        await createKindFromMenu(action, rows.creates, context, parent: folder);
    }
  }

  /// Runs the create flow behind a New menu entry of the Files view — the
  /// phone's Files FAB, the tree footer's menu and the touch rail's
  /// **New**, which is that menu on a tablet: what it makes goes in
  /// the library root, not beside the note open or selected at the time.
  /// The view shows the whole library, so its New starts at the top of
  /// it; a folder's own **Create … here** is the way into a folder. The
  /// kinds with a folder of their own (the journal, a list note, a
  /// capture) keep it.
  void newItemInFiles(BuildContext context, NewShellItem item) {
    const root = '';
    final creates = rows.creates;
    switch (item) {
      case NewShellItem.journal:
        unawaited(journal.openToday(context));
      case NewShellItem.note:
        unawaited(creates.createNote(context, parent: root));
      case NewShellItem.quickNote:
        openQuickNote?.call();
      case NewShellItem.listNote:
        unawaited(creates.createListNote(context));
      case NewShellItem.audioNote:
        unawaited(creates.createAudioNote(context, parent: root));
      case NewShellItem.slides:
        unawaited(creates.createSlidesNote(context, parent: root));
      case NewShellItem.flashcards:
        unawaited(creates.createFlashcards(context, parent: root));
      case NewShellItem.kanban:
        unawaited(creates.createKanban(context, parent: root));
      case NewShellItem.whiteboard:
        unawaited(creates.createWhiteboard(context, parent: root));
      case NewShellItem.template:
        unawaited(rows.templates.createFromTemplate(context, parent: root));
      case NewShellItem.captureWebPage:
        unawaited(capture.capture(context));
      case NewShellItem.folder:
        unawaited(creates.createFolder(context, parent: root));
    }
  }
}
