/// The shell's side of the workspace (issue #23): reads what was left
/// open when a library opens, opens notes into it the way the tree was
/// clicked, runs the tab bar's actions, decides which tabs keep their
/// editor alive behind the one showing, and follows the library when a
/// note or a folder under an open note is renamed, moved or deleted.
///
/// On a phone the notes opened stay open, one on screen at a time, and
/// the open-notes switcher reaches the others (#23, PR 4).
library;

import 'dart:async';

import 'package:niman/src/library/session.dart';
import 'package:niman/src/markdown/edit/closed_note_histories.dart';
import 'package:niman/src/reading/incognito_reading.dart';
import 'package:niman/src/workspace/note_history.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:niman/src/workspace/workspace.dart';
import 'package:niman/src/workspace/workspace_controller.dart';
import 'package:niman/src/workspace/workspace_slot.dart';

/// The open library's workspace, as the shell drives it.
final class ShellWorkspace {
  /// The workspace of [session]'s library, kept through the session.
  new(LibrarySession session) : this._(session, session.workspaceSlot);

  new _(this._session, this._slot)
    : _root = _session.root,
      controller = WorkspaceController(save: _slot.save) {
    controller.addListener(_track);
  }

  final LibrarySession _session;

  /// Where this library's workspace is kept: bound to the library the
  /// shell was made for, so what the closing views hand in lands there
  /// even once the session has moved on (#1083).
  final WorkspaceSlot _slot;

  /// The workspace itself.
  final WorkspaceController controller;

  /// How many tabs besides the showing one keep their editor mounted —
  /// and with it undo, find and folds (decision 4 of the plan on #23).
  static const int keptAlive = 4;

  /// How many notes stay open on a phone (#1082): one joins the others each
  /// time a note is opened, and nothing else closes them. Past it the least
  /// recently shown one without unsaved edits closes, and keeps its place.
  static const int phoneCap = 30;

  /// The open notes holding unsaved edits, library-relative: never the one
  /// the cap closes. The shell wires the tracker in.
  Set<String> Function() unsavedPaths = _noPaths;

  static Set<String> _noPaths() => const <String>{};

  /// Past this many characters a note keeps its editor only while it
  /// shows: novel-length notes are what the app is built to open, and
  /// five of them mounted at once is not.
  static const int largeNote = 200000;

  /// The pane a page covers, or null: a note opens in the other one instead,
  /// and is never hidden under the page the moment it opens.
  int? Function() coveredPane = _noPane;

  static int? _noPane() => null;

  Workspace _clear(Workspace w) {
    final covered = coveredPane();
    return covered != null && w.focused == covered ? w.focus(1 - covered) : w;
  }

  /// The library the workspace is of, for the books read in incognito in it:
  /// bound now, as [_slot] is.
  final String? _root;

  /// A phone is back on its list, the notes still open: the books read in
  /// incognito are put away, and are not read so any more.
  void putAway() => _endIncognito(all: true);

  /// Ends the incognito of the books whose tab is gone; [all] of them, when
  /// none is on screen any more.
  void _endIncognito({bool all = false}) {
    if (_root case final root?) {
      IncognitoReading.shared.keepOnly(root, {
        if (!all)
          for (final tab in value.tabs) tab.path,
      });
    }
  }

  /// [w] with [path] shown in place of the showing tab, but for a book read
  /// in incognito: closing its tab is what ends that, so it keeps the tab and
  /// [path] opens beside it.
  Workspace _inPlace(Workspace w, String path) {
    final showing = w.activePath;
    final root = _root;
    return root != null &&
            showing != null &&
            IncognitoReading.shared.isOn((root: root, key: showing))
        ? w.open(path)
        : w.replaceActive(path);
  }

  /// The note last followed, so an unchanged build changes nothing.
  String? _following;
  bool _followed = false;

  /// Open notes, most recently shown first.
  final List<String> _recent = [];

  /// Loaded notes' lengths, for [largeNote].
  final Map<String, int> _lengths = {};

  /// What is open now.
  Workspace get value => controller.value;

  /// The notes shown, one after the other, for back and forward (#700):
  /// every note that becomes the active one, whichever pane and however
  /// it was opened, is a step.
  final NoteHistory history = NoteHistory();

  void _track() {
    _endIncognito();
    if (value.activePath case final shown?) {
      history.shown(shown);
      if (_recent.isEmpty || _recent.first != shown) {
        _recent
          ..remove(shown)
          ..insert(0, shown);
      }
    }
  }

  /// [w] with the open notes held to [phoneCap]: the least recently shown
  /// ones without unsaved edits close — never [keep], the note just
  /// opened — and their places are kept for when they open again.
  Workspace _capped(Workspace w, String keep) {
    var next = w;
    if (next.tabs.length <= phoneCap) return next;
    final dirty = unsavedPaths();
    final open = [for (final tab in next.tabs) tab.path];
    // Oldest first: the ones never shown this session, in tab order, then
    // the ones shown, longest ago first.
    final order = [
      for (final path in open)
        if (!_recent.contains(path)) path,
      for (final path in _recent.reversed)
        if (open.contains(path)) path,
    ];
    for (final path in order) {
      if (next.tabs.length <= phoneCap) break;
      if (path == keep || dirty.contains(path)) continue;
      next = next.closePath(path, reopenable: false);
    }
    return next;
  }

  /// Reads back what was left open in the library on this device.
  ///
  /// A note deleted before this session read the tree has no `removals`
  /// event to arrive on: what the store still opens on one keeps its tab,
  /// flagged missing, here (#289, #372).
  ///
  /// Answers what was read, for what the shell keeps of its own with it
  /// (the tree's expanded folders, #1069).
  Future<Workspace> load() async {
    final saved = await _slot.load();
    controller.adopt(saved);
    final open = [for (final tab in value.tabs) tab.path];
    if (open.isNotEmpty) missing(await _session.tree.missingPaths(open));
    return saved;
  }

  /// Opens [notePath] now: in a new tab when [newTab], in place of the
  /// showing one otherwise. Already open, it is shown where it is.
  void show(String notePath, {bool newTab = false}) {
    _following = notePath;
    _followed = true;
    controller.update(
      (w) => newTab ? _clear(w).open(notePath) : _inPlace(_clear(w), notePath),
    );
  }

  /// Opens [notePath] in a tab behind the showing one (#1268), which stays
  /// on screen; [anchor] is landed on when the tab first shows. A note
  /// already open is left where it is.
  void openBehind(String notePath, {String? anchor}) {
    if (anchor != null && value.locate(notePath) == null) {
      _behindAnchors[notePath] = anchor;
    }
    controller.update((w) => _clear(w).openBehind(notePath));
  }

  /// The heading a tab opened behind lands on when it first shows, by path:
  /// kept until its note loads, or its tab closes.
  final Map<String, String> _behindAnchors = {};

  /// What [openBehind] asked [path] to land on, while its note has not
  /// loaded yet.
  String? anchorBehind(String path) => _behindAnchors[path];

  /// Brings back the tab [path] had before a click replaced it with the
  /// showing note, which keeps its own tab: a double-click is "open it
  /// alongside", and the note already there stays put (#1076).
  void reopenBeforeShowing(String path) =>
      controller.update((w) => _clear(w).openBeforeActive(path));

  /// Shows the focused pane's new tab, its launcher in it (#1134): what
  /// the tab bar's `+` does. The note opened next fills it.
  void newTab() => controller.update((w) => w.newTab());

  /// The shell now shows [notePath] (library-relative), or no note.
  ///
  /// Called from the shell's build, for the ways in that set the shell's
  /// note without going through [show] (a link, a template, a quick
  /// note), so the change lands after the frame instead of notifying in
  /// the middle of one. With [keepOnNone] no note closes nothing: a
  /// folder selected, or the phone back on its tree, leaves the open
  /// notes open. With [alongside] — the phone, which has no tab to show
  /// a note in place of — a note joins the ones already open.
  void follow(
    String? notePath, {
    bool keepOnNone = false,
    bool alongside = false,
  }) {
    if (_followed && notePath == _following) return;
    final previous = _following;
    _following = notePath;
    _followed = true;
    scheduleMicrotask(() {
      if (notePath != null) {
        controller.update(
          (w) => alongside
              ? _capped(w.open(notePath), notePath)
              : _inPlace(_clear(w), notePath),
        );
      } else if (previous != null && !keepOnNone) {
        controller.update((w) => w.closePath(previous));
      }
    });
  }

  /// Shows [pane]'s tab at [index], focusing the pane.
  void activate(int pane, int index) =>
      controller.update((w) => w.activate(pane, index));

  /// Closes [pane]'s tab at [index].
  void close(int pane, int index) =>
      controller.update((w) => w.close(pane, index));

  /// Brings back the tab closed last (#1452): the notes gone from disk since
  /// are skipped. Nothing happens when no tab was closed.
  Future<void> reopenClosed() async {
    final closed = value.closedTabs;
    if (closed.isEmpty) return;
    final gone = await _session.tree.missingPaths([
      for (final tab in closed.entries) tab.path,
    ]);
    controller.update((w) => w.reopenClosed(gone: gone));
    _following = value.activePath;
    _followed = true;
  }

  /// Gives [pane] the focus: where the next note opens.
  void focus(int pane) => controller.update((w) => w.focus(pane));

  /// Splits [axis] with [pane]'s tab at [index] (#23): it moves into the
  /// new pane, or the new pane opens empty beside a pane's only tab.
  void splitWith(int pane, int index, SplitAxis axis) =>
      controller.update((w) => w.splitWith(pane, index, axis));

  /// Moves [pane]'s tab at [index] to the other pane.
  void moveToOtherPane(int pane, int index) =>
      controller.update((w) => w.moveTab(pane, index, 1 - pane));

  /// Moves [from]'s tab at [index] into [to], at [at] of its row — a tab
  /// dragged from the other pane (#204); null lands it last.
  void moveTabHere(int from, int index, int to, int? at) =>
      controller.update((w) => w.moveTab(from, index, to, at: at));

  /// Moves [pane]'s tab at [index] to [to] in its own row (#204).
  void reorder(int pane, int index, int to) =>
      controller.update((w) => w.reorder(pane, index, to));

  /// Opens [path] in the other pane, splitting [axis] first if need be.
  void openBeside(String path, SplitAxis axis) {
    _following = path;
    _followed = true;
    controller.update((w) => w.openBeside(path, axis));
  }

  /// Sets the split's first pane to [fraction] of the space.
  void setFraction(double fraction) =>
      controller.update((w) => w.withFraction(fraction));

  /// Closes the tab showing, if any.
  void closeActive() => controller.update((w) {
    final pane = w.focusedPane;
    return pane.active < 0 ? w : w.close(w.focused, pane.active);
  });

  /// Splits [axis] with the focused pane's showing tab (`Ctrl+\`).
  void splitActive(SplitAxis axis) => controller.update((w) {
    final pane = w.focusedPane;
    return w.splitWith(w.focused, pane.active, axis);
  });

  /// Shows the tab [step] away from the showing one, wrapping around.
  void cycle(int step) => controller.update((w) {
    final pane = w.focusedPane;
    if (pane.tabs.length < 2) return w;
    final next = (pane.active + step) % pane.tabs.length;
    return w.activate(w.focused, next);
  });

  /// Remembers where [path] was left. Deferred: it arrives while an
  /// editor is being taken down, when nothing may be rebuilt.
  void remember(String path, NoteMemento memento) {
    scheduleMicrotask(
      () => controller.update((w) => w.withMemento(path, memento)),
    );
  }

  /// Shows [path]'s preview, once [follow] has taken the note in.
  ///
  /// The template flow's `open: preview` (#51) is asked for before the
  /// note has a tab — [follow] makes it one microtask later — so the
  /// write queues behind that request instead of landing nowhere.
  void showPreviewWhenOpen(String path) => scheduleMicrotask(() {
    for (final tab in value.tabs) {
      if (tab.path != path) continue;
      if (tab.memento.preview != true) {
        controller.update(
          (w) => w.withMemento(path, tab.memento.copyWith(preview: true)),
        );
      }
      return;
    }
  });

  /// Open notes, the most recently shown first: what the palette offers
  /// before anything is typed (#155).
  List<String> get recentNotes => [
    ..._recent,
    for (final tab in value.tabs)
      if (!_recent.contains(tab.path)) tab.path,
  ];

  /// Records a loaded note's [length], for [largeNote], and forgets what it
  /// was opened behind to land on ([anchorBehind]).
  void noteLoaded(String path, int length) {
    _lengths[path] = length;
    // The note has landed on what it was opened behind for.
    _behindAnchors.remove(path);
  }

  /// The tabs whose editor stays mounted: each pane's showing one, then
  /// the most recently shown others up to [keptAlive], passing over
  /// large notes.
  Set<String> mounted() {
    final w = value;
    final active = w.activePath;
    final showing = {
      for (final pane in w.panes)
        if (pane.activeTab case final tab?) tab.path,
    };
    final open = {for (final tab in w.tabs) tab.path};
    _recent.removeWhere((path) => !open.contains(path));
    _behindAnchors.removeWhere((path, _) => !open.contains(path));
    if (active != null) {
      _recent
        ..remove(active)
        ..insert(0, active);
    }
    final alive = <String>{...showing};
    var extra = 0;
    for (final path in _recent) {
      if (extra >= keptAlive) break;
      if (alive.contains(path) || (_lengths[path] ?? 0) > largeNote) continue;
      alive.add(path);
      extra++;
    }
    return alive;
  }

  /// [from] is now at [to]: a note, or a folder with notes under it.
  void moved(String from, String to) {
    String remap(String path) => path == from || path.startsWith('$from/')
        ? to + path.substring(from.length)
        : path;
    if (_following case final open?) _following = remap(open);
    for (var i = 0; i < _recent.length; i++) {
      _recent[i] = remap(_recent[i]);
    }
    for (final path in [..._lengths.keys]) {
      final moved = remap(path);
      if (moved != path) _lengths[moved] = _lengths.remove(path)!;
    }
    history.moved(from, to);
    // Before the tabs, which say what is still open.
    if (_root case final root?) IncognitoReading.shared.moved(root, from, to);
    // The undo of a closed note goes with it (#1406).
    if (_session.root case final root?) {
      ClosedNoteHistories.shared.moved(root, from, to);
    }
    controller.update((w) => w.renamed(from, to));
  }

  /// [path] is gone: a note, or a folder with notes under it.
  void deleted(String path) {
    history.forget(path);
    if (_session.root case final root?) {
      ClosedNoteHistories.shared.deleted(root, path);
    }
    controller.update((w) => w.deleted(path));
  }

  /// Every path in [paths] is gone from disk: a re-index pruned them, or
  /// the library loaded without them (#289). Their tabs stay, flagged
  /// missing — the file went from outside the app, not from a delete the
  /// reader asked for here (issue #372).
  ///
  /// Each call names only what one re-index removed, so it adds to the
  /// flags; [indexChanged] is what lifts one.
  void missing(Set<String> paths) {
    if (paths.isEmpty) return;
    history.forgetNotes(paths);
    _flagged++;
    controller.update((w) => w.withMissing(paths));
  }

  /// How many times a tab was flagged missing: what tells [indexChanged]
  /// its answer is older than a removal.
  int _flagged = 0;

  /// The index changed: a tab flagged missing whose note it holds again —
  /// written back from outside, or restored — loses its flag.
  ///
  /// Only flagged tabs are asked about, and only to lift a flag: an index
  /// that has not taken a new note in yet must not strike its tab through.
  /// The answer is dropped when a removal flagged anything while the index
  /// was being asked, since it may predate that removal; the next change
  /// asks again.
  Future<void> indexChanged() async {
    final flagged = {
      for (final tab in value.tabs)
        if (tab.missing) tab.path,
    };
    if (flagged.isEmpty) return;
    final before = _flagged;
    final gone = await _session.tree.missingPaths(flagged);
    if (_flagged != before) return;
    final back = flagged.difference(gone);
    if (back.isNotEmpty) controller.update((w) => w.withPresent(back));
  }

  /// Writes what is pending and lets go.
  void dispose() {
    _endIncognito(all: true);
    controller
      ..removeListener(_track)
      ..dispose();
  }
}
