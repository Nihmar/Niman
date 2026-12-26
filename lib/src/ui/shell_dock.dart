/// The right dock and the phone's panel sheets, split out of `shell.dart`
/// for #710: whether the window has room for the dock (#175), which pane
/// it shows, the button that opens it, the overlay a window without room
/// gets instead of the docked panel, and the sheet a phone gets instead
/// of it.
///
/// The dock speaks of notes: while a book, a comic or a PDF is on stage its
/// reader has the column (`reader_column.dart`), the button and the command
/// are its panel's, and the dock is not drawn. A note on stage has the dock
/// back as it was left.
///
/// A whiteboard and a project's own pages (its Overview and timeline, the
/// Manuscript, a calendar) want the room more than the panes: one that fills
/// the window opens with the dock shut, whatever the notes left, and has it
/// when it is asked for there.
///
/// The dock belongs to the notes: while a place covers the window's one pane
/// (Home, Todo, the Journal) it gives up its room, and shows again, as it
/// was, with the notes. A command that wants it meanwhile brings the notes
/// back first.
///
/// The shell keeps the width it takes on screen (`_dockWidth` and the
/// divider that drags it): that is the library's `dockWidth` setting,
/// which the tree's own divider shares.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/history/history_manifest.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/dock/dock_toggle.dart';
import 'package:niman/src/ui/dock/dock_toggles.dart';
import 'package:niman/src/ui/dock/history_dock_pane.dart';
import 'package:niman/src/ui/dock/links_dock_pane.dart';
import 'package:niman/src/ui/dock/lint_dock_pane.dart';
import 'package:niman/src/ui/dock/outline_dock_pane.dart';
import 'package:niman/src/ui/dock/right_dock.dart';
import 'package:niman/src/ui/dock/spelling_dock_pane.dart';
import 'package:niman/src/ui/dock/tags_dock_pane.dart';
import 'package:niman/src/ui/dock/tasks_dock_pane.dart';
import 'package:niman/src/ui/note_tasks_host.dart';
import 'package:niman/src/ui/note_view_handle.dart';
import 'package:niman/src/ui/outline_panel.dart';
import 'package:niman/src/ui/reader_contents/reader_column.dart';
import 'package:niman/src/ui/shell_workspace.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/whiteboard/whiteboard_path.dart';
import 'package:niman/src/workspace/workspace.dart';

/// The dock's room, state and widgets, as the shell drives them.
final class ShellDock {
  /// Creates the dock of the open library.
  ///
  /// [windowWidth] is the window's logical width now, [wide] whether the
  /// layout is the wide one, and [panelNote] the note the dock speaks
  /// for (the focused pane's on a wide window, the shown one on a phone).
  new({
    required this.workspace,
    required this.controller,
    required this.windowWidth,
    required this.wide,
    required this.panelNote,
    required this.journalBrowser,
    required this.tasks,
    required this.onOpenHistory,
    required this.onOpenNoteFromLink,
    required this.onChanged,
    required this.covered,
    required this.uncover,
    this.unsaved,
    this.onOpenVersion,
    this.projectPage,
  }) {
    column.addListener(onChanged);
  }

  /// The notes that are open, whose active one the dock follows.
  final ShellWorkspace workspace;

  /// The open library: the tag source, the ops its history pane reads.
  final LibrarySession controller;

  /// The window's width in logical pixels.
  final double Function() windowWidth;

  /// Whether the wide layout is up.
  final bool Function() wide;

  /// The note the dock speaks for, or null.
  final NoteViewHandle? Function() panelNote;

  /// The journal's calendar, the one pane that is the library's.
  final Widget Function(BuildContext context) journalBrowser;

  /// The tasks that link a note, for the Tasks pane (#1152).
  final NoteTasksHost Function() tasks;

  /// Opens the history of a path (the history pane's list).
  final void Function(String path) onOpenHistory;

  /// Opens a version of a note compared with it, as a pane's tab (#712).
  final void Function(String path, HistoryVersion version)? onOpenVersion;

  /// Opens the note at a path a pane names, at an anchor when it has one: a
  /// whiteboard's card, from *Links to this note* (#1612).
  final void Function(String path, [String? anchor]) onOpenNoteFromLink;

  /// Called when what the dock shows changed without the workspace
  /// saying so: the overlay opened or closed.
  final VoidCallback onChanged;

  /// The open notes' unsaved edits: saved before a note is rewritten, and
  /// told of it afterwards (#1461).
  final UnsavedTracker? unsaved;

  /// Whether the note on screen is shown as a page of its project.
  final bool Function()? projectPage;

  /// Whether a place covers the notes, and with them the dock.
  final bool Function() covered;

  /// Brings the notes back over the place that covers them.
  final VoidCallback uncover;

  /// Whether the panel was asked for over the note, on a window without
  /// room for it beside the note. Not remembered: it is never part of
  /// the saved workspace, so a narrow window at startup (or after a
  /// resize) does not open the panel by itself.
  bool _overlay = false;

  /// The [_page] the dock was opened on. Not remembered with the workspace,
  /// whose state is the notes'.
  String? _openOn;

  /// The whiteboard or the project's page that fills the window, or null:
  /// beside another file the dock stays as it is, as it does for a reader.
  String? get _page => switch (workspace.value) {
    Workspace(isSplit: false, activePath: final path?)
        when isWhiteboardFile(
              path,
              controller.librarySettings.features.value,
            ) ||
            (projectPage?.call() ?? false) =>
      path,
    _ => null,
  };

  /// Whether the dock is open, on a window with room for it.
  bool get _open => switch (_page) {
    final path? => _openOn == path,
    null => workspace.value.dockOpen,
  };

  /// Opens the dock where it docks, on [pane] when given, or shuts it.
  void setOpen({required bool open, DockPane? pane}) {
    final page = _page;
    if (page != null) _openOn = open ? page : null;
    workspace.controller.update(
      (w) => w.withDock(open: page == null ? open : null, pane: pane),
    );
    if (page != null) onChanged();
  }

  /// The buttons on screen, which the overlay keeps clear.
  final DockToggles toggles = DockToggles();

  /// The column a reader takes from the dock.
  final ReaderColumn column = ReaderColumn();

  /// Whether a reader's panel stands in the dock's place.
  bool get displaced => column.held != null;

  /// Whether the file on stage is a reader's: the dock is not there, shut or
  /// open, and the docked state is as it was left.
  bool get _yielded => column.reader != null;

  /// Whether the window has room for the right dock beside a note (#175):
  /// a desktop, a tablet, a phone in landscape — on the same rule.
  bool get room => windowWidth() >= RightDock.minWindowWidth;

  /// Whether the dock can be shown at once where a note is: there is room
  /// for it, the notes are on screen and no reader has its column. What writes
  /// the dock's state itself, without [showPanel], asks this: under a place
  /// the state would change with nothing to see, and the way in goes another
  /// way.
  bool get roomNow => room && !covered() && !_yielded;

  /// Whether the dock is open where it docks: there is room, it was not
  /// closed, and no reader has its column. A place over the notes may
  /// still hide it.
  bool get wouldShow => room && _open && !_yielded;

  /// Whether the dock shows beside the note: [wouldShow], and the notes are
  /// on screen.
  bool get shown => wouldShow && !covered();

  /// Whether the panel shows over the note instead: a wide layout
  /// without room for the dock, the panel asked for, and the notes on screen.
  bool get overlayShown =>
      wide() && !room && _overlay && !covered() && !_yielded;

  /// Whether the toggle reads as on: the dock open where it docks, the
  /// overlay where it does not, or the reader's panel, wherever it shows.
  bool get on {
    if (column.reader case final reader?) {
      return reader.contents.showing != null || reader.contents.awaited;
    }
    return room ? _open : _overlay;
  }

  /// Whether the toggle has something to show: a reader's file may have
  /// neither contents nor pages.
  bool get _toggles => switch (column.reader?.contents) {
    final contents? => contents.offers || contents.awaited,
    null => true,
  };

  /// Drops an overlay request once the window has room again, so that
  /// narrowing it later does not bring the panel back by itself: the
  /// remembered state is the docked one. A reader on stage drops it too.
  void settle() {
    if (room || _yielded) _overlay = false;
  }

  /// Closes the overlay, if it is open.
  void closeOverlay() {
    if (!_overlay) return;
    _overlay = false;
    onChanged();
  }

  /// The right dock: the focused pane's note's outline, tags or history.
  /// As the [overlay] its close shuts the overlay and leaves the docked
  /// state as it was, and a note opened from a pane uncovers itself.
  Widget build(BuildContext context, {bool overlay = false}) {
    final w = workspace.value;
    final path = w.activePath;
    // A page opened from a pane lands under the scrim unless the overlay
    // is shut first (#978).
    void shut() {
      if (overlay) closeOverlay();
    }

    void open(String path, [String? anchor]) {
      shut();
      anchor == null ? workspace.show(path) : onOpenNoteFromLink(path, anchor);
    }

    return RightDock(
      features: controller.librarySettings.features.value,
      pane: w.dockPane,
      onPane: (pane) =>
          workspace.controller.update((w) => w.withDock(pane: pane)),
      onClose: overlay ? closeOverlay : () => setOpen(open: false),
      paneBuilder: (pane) =>
          _paneBody(context, pane, open: open, shut: shut, path: path),
    );
  }

  /// What [pane] holds, in the dock or in the sheet that stands for it: one
  /// switch for both, so no pane reaches a surface that shows another.
  /// [open] opens a note from the pane, [shut] clears the pane's own cover
  /// (the overlay, the sheet) before a page opens from it.
  Widget _paneBody(
    BuildContext context,
    DockPane pane, {
    required void Function(String path, [String? anchor]) open,
    required VoidCallback shut,
    required String? path,
  }) => switch (pane) {
    DockPane.outline => OutlineDockPane(note: panelNote()),
    DockPane.tags => TagsDockPane(
      note: panelNote(),
      tags: controller.tagSource,
      onOpenNote: open,
    ),
    DockPane.links => LinksDockPane(
      note: panelNote(),
      links: controller.linkSource,
      libraryRoot: controller.root,
      onOpenNote: open,
      onOpenNoteAt: open,
      // The unlinked mentions it can link (#1461).
      ops: controller.ops,
      saveOpen: unsaved?.saveAll,
      onRewritten: () => unsaved?.notifyDiskChanged(const {}),
    ),
    DockPane.tasks => TasksDockPane(
      note: panelNote(),
      host: tasks(),
      libraryRoot: controller.root,
    ),
    DockPane.spelling => SpellingDockPane(note: panelNote()),
    DockPane.lint => LintDockPane(
      note: panelNote(),
      settings: controller.librarySettings,
    ),
    DockPane.history => HistoryDockPane(
      ops: controller.ops,
      path: path,
      onOpenHistory: () {
        if (path == null) return;
        shut();
        onOpenHistory(path);
      },
      onOpenVersion: switch ((onOpenVersion, path)) {
        (final openVersion?, final path?) => (version) {
          shut();
          openVersion(path, version);
        },
        _ => null,
      },
    ),
    DockPane.journal => journalBrowser(context),
  };

  /// Shows or hides the dock (the note row's button, Ctrl+Shift+B): the
  /// docked panel where there is room, the overlay where there is not. With a
  /// reader on stage it is the reader's panel that shows or goes.
  void toggleOpen() {
    // Under a place the dock is not on screen: the command brings the notes
    // back with the dock open, not flip a state nobody sees.
    final covering = covered();
    if (covering) uncover();
    if (column.reader case final reader?) {
      if (!covering || !on) reader.toggle?.call();
      return;
    }
    if (room) {
      setOpen(open: covering || !_open);
      return;
    }
    _overlay = covering || !_overlay;
    onChanged();
  }

  /// The note row's dock button. It is always there on the wide layout,
  /// whatever the window's width: a control that shows in only some
  /// states would move the row under a thumb crossing the threshold.
  Widget toggle() => DockToggle(
    toggles: toggles,
    on: on,
    onPressed: _toggles ? toggleOpen : null,
  );

  /// Opens [pane] for the note: in the dock where it fits, else as a
  /// sheet (the phone's way to the same panes, #175). The outline, as a
  /// pointer's menu, grows from [anchor], the control that asked for it. With
  /// a reader on stage the outline is its own panel, and any other pane that
  /// can speak a sheet.
  Future<void> showPanel(
    BuildContext context,
    DockPane pane, {
    Rect? anchor,
  }) async {
    if (covered()) uncover();
    final reader = column.reader;
    if (reader != null && pane == DockPane.outline) {
      if (!on) reader.toggle?.call();
      return;
    }
    if (wide() && room && reader == null) {
      setOpen(open: true, pane: pane);
      return;
    }
    final note = panelNote();
    // The journal is the library's, not the note's: it needs no note.
    if (note == null && pane != DockPane.journal) return;
    if (pane == DockPane.outline && note != null) {
      final line = await showOutlineSheet(
        context,
        entries: note.outline.value,
        anchor: anchor,
      );
      if (line != null) note.jumpToHeading(line);
      return;
    }
    // Every other pane is the same body the dock draws, in a sheet of its
    // own: a pane never lands in a sheet made for another one (#1011).
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SizedBox(
        // The sheet shrinks to its child's width: a pane that holds only a
        // line of text (the links pane with nothing to list) would leave a
        // narrow column in the middle of the screen (#1296).
        width: double.infinity,
        height: MediaQuery.sizeOf(sheet).height * 0.5,
        child: _paneBody(
          sheet,
          pane,
          open: (path, [anchor]) {
            Navigator.pop(sheet);
            onOpenNoteFromLink(path, anchor);
          },
          shut: () => Navigator.pop(sheet),
          path: note?.notePath,
        ),
      ),
    );
  }
}
