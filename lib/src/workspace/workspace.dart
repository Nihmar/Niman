/// The notes open in a window (issue #23): one or two panes, each with
/// its tabs, and the pane that has the focus.
///
/// A value, and every change returns a new one. The rules the shell must
/// not get wrong — where a new tab goes, which tab shows after a close,
/// what a rename or a delete does to the tabs under it — live here, where
/// they are tested without a widget in sight.
///
/// The plan on #23 fixes two of them:
///
/// * a note is open in **one place**: opening it again shows the tab it is
///   already in (decision 2);
/// * the workspace is **the device's**, not the library's: it is stored
///   in the app database, keyed by library, so a phone never inherits a
///   desktop's tabs (decision 1).
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/workspace/closed_tabs.dart';
import 'package:niman/src/workspace/note_memento.dart';
import 'package:niman/src/workspace/note_places.dart';
import 'package:niman/src/workspace/workspace_pane.dart';
import 'package:niman/src/workspace/workspace_tab.dart';

/// What the right dock shows (#175).
enum DockPane {
  /// The note's headings.
  outline,

  /// The note's misspelled words, with their suggestions (#712). Second:
  /// the dock's strip shows its last tabs first, and this one sits beside
  /// the outline wherever the panel can show (#1002).
  spelling,

  /// The note's tags, and the notes that share them.
  tags,

  /// The notes that link to the note, each with the line it says it on
  /// (#842).
  links,

  /// The tasks that link the note (#1152): open by due date, Done folded.
  tasks,

  /// The note's kept versions.
  history,

  /// The journal's calendar (#7): not the note's, the library's.
  journal,

  /// What the tidy rules would change in the note, a place at a time (#1464).
  /// Last on purpose: the dock's rail lists the panes from the top, so one
  /// added at the end moves none of the others under a pointer or a thumb.
  lint,
}

/// Which way the second pane opens.
enum SplitAxis {
  /// Side by side: the second pane on the right.
  right,

  /// One over the other: the second pane below.
  down,
}

/// The open notes of one library, on this device.
@immutable
final class Workspace {
  /// A workspace of [panes] (one or two), [focused] among them.
  const new({
    this.panes = const [WorkspacePane.empty],
    this.focused = 0,
    this.axis = SplitAxis.right,
    this.fraction = 0.5,
    this.dockOpen = true,
    this.dockPane = DockPane.outline,
    this.places = const NotePlaces(),
    this.closedTabs = const ClosedTabs(),
    this.expanded = const <String>[],
  }) : assert(focused >= 0, 'focused is a pane');

  /// Reads a stored form.
  ///
  /// Forgiving, because the store outlives the build that wrote it: a
  /// malformed tab is dropped, a note open twice keeps its first tab
  /// (decision 2 holds on the way in too), an empty second pane closes,
  /// and anything unreadable — or written by a newer build — reads as
  /// nothing open.
  factory fromJson(Object? json) {
    if (json is! Map || json['version'] != formatVersion) {
      return Workspace.empty;
    }
    final rawPanes = json['panes'];
    if (rawPanes is! List || rawPanes.isEmpty) return Workspace.empty;
    final seen = <String>{};
    final panes = <WorkspacePane>[];
    for (final rawPane in rawPanes.take(2)) {
      if (rawPane is! Map) continue;
      final rawTabs = rawPane['tabs'];
      final tabs = <WorkspaceTab>[];
      if (rawTabs is List) {
        for (final rawTab in rawTabs) {
          if (rawTab is! Map) continue;
          final path = rawTab['path'];
          // A pane's new tab, once: it holds no note to be open twice.
          if (path == '') {
            if (!tabs.any((tab) => tab.isBlank)) tabs.add(WorkspaceTab.blank);
            continue;
          }
          if (path is! String || path.isEmpty || !seen.add(path)) continue;
          tabs.add(
            WorkspaceTab(
              path,
              memento: NoteMemento.fromJson(rawTab['memento']),
            ),
          );
        }
      }
      final active = rawPane['active'];
      panes.add(WorkspacePane.clamped(tabs, active is int ? active : 0));
    }
    if (panes.isEmpty) return Workspace.empty;
    if (panes.length == 2 && panes[1].isEmpty) panes.removeLast();
    if (panes.length == 2 && panes[0].isEmpty) panes.removeAt(0);
    final focused = json['focused'];
    final axis = json['axis'];
    final fraction = json['fraction'];
    final dock = json['dock'];
    final dockOpen = dock is Map ? dock['open'] : null;
    final dockPane = dock is Map ? dock['pane'] : null;
    return Workspace(
      places: NotePlaces.fromJson(json['places']),
      closedTabs: ClosedTabs.fromJson(json['closed']),
      expanded: _expandedFrom(json['expanded']),
      dockOpen: dockOpen is! bool || dockOpen,
      dockPane: DockPane.values.firstWhere(
        (p) => p.name == dockPane,
        orElse: () => DockPane.outline,
      ),
      panes: List.unmodifiable(panes),
      focused: focused is int && focused >= 0 && focused < panes.length
          ? focused
          : 0,
      axis: SplitAxis.values.firstWhere(
        (a) => a.name == axis,
        orElse: () => SplitAxis.right,
      ),
      fraction: fraction is num && fraction.isFinite
          ? fraction.toDouble().clamp(0.2, 0.8)
          : 0.5,
    );
  }

  /// Nothing open.
  static const Workspace empty = Workspace();

  /// The panes, first (left or top) to last.
  final List<WorkspacePane> panes;

  /// The index of the pane with the focus: where the next note opens.
  final int focused;

  /// Which way the panes are split; meaningless with one pane.
  final SplitAxis axis;

  /// The first pane's share of the space, when there are two.
  final double fraction;

  /// Whether the right dock is open (#175) — where the window has room
  /// for it; closing it is how a narrow laptop gets the space back.
  final bool dockOpen;

  /// Which of its panes the dock shows.
  final DockPane dockPane;

  /// Where the notes that are not open were last left (#1076): a note
  /// opened again, in a tab of its own or in the place of another, starts
  /// there.
  final NotePlaces places;

  /// The tabs closed last (#1452), what *Reopen closed tab* brings back.
  final ClosedTabs closedTabs;

  /// The tree's expanded folders (#1069), library-relative, the one opened
  /// longest ago first: they are the library's, kept with what is open so
  /// that a restart or a switch of library finds the tree as it was left.
  final List<String> expanded;

  /// How many expanded folders are kept: the oldest go first.
  static const int maxExpanded = 500;

  /// The pane with the focus.
  WorkspacePane get focusedPane => panes[focused];

  /// The note showing in the focused pane: the one "the note" means; null
  /// while that pane shows nothing or its new tab.
  String? get activePath => focusedPane.activeTab?.path;

  /// Whether the window is split.
  bool get isSplit => panes.length == 2;

  /// Every open note, pane by pane: a new tab holds none.
  Iterable<WorkspaceTab> get tabs =>
      panes.expand((pane) => pane.tabs).where((tab) => !tab.isBlank);

  /// Where [path] is open, or null.
  ({int pane, int index})? locate(String path) {
    for (var pane = 0; pane < panes.length; pane++) {
      final index = panes[pane].indexOf(path);
      if (index >= 0) return (pane: pane, index: index);
    }
    return null;
  }

  /// Opens [path]: shows its tab where it already is, fills the focused
  /// pane's new tab when that shows, or adds one after its active tab.
  Workspace open(String path) {
    final at = locate(path);
    if (at != null) return activate(at.pane, at.index);
    final pane = focusedPane;
    if (pane.showsBlank) return replaceActive(path);
    final insert = pane.active + 1;
    final tabs = [...pane.tabs]..insert(insert, _tabFor(path));
    return _withPane(focused, WorkspacePane.clamped(tabs, insert));
  }

  /// Shows [path] in place of the focused pane's active tab — the
  /// one-note-at-a-time behaviour, until the tab bar exists to open
  /// alongside. A note already open is shown where it is.
  Workspace replaceActive(String path) {
    final at = locate(path);
    if (at != null) return activate(at.pane, at.index);
    final pane = focusedPane;
    if (pane.isEmpty) return open(path);
    final replaced = pane.tabs[pane.active];
    final tabs = [...pane.tabs]..[pane.active] = _tabFor(path);
    return _copy(
      panes: _replaced(focused, WorkspacePane.clamped(tabs, pane.active)),
      places: _placesWith([replaced]),
    );
  }

  /// Opens [path] in a tab of its own just before the focused pane's
  /// showing one, which stays showing: the tab a click replaced, brought
  /// back by the double-click that was a second click on the note which
  /// replaced it. Nothing changes when [path] is open already.
  Workspace openBeforeActive(String path) {
    if (locate(path) != null) return this;
    final pane = focusedPane;
    if (pane.isEmpty || pane.showsBlank) return open(path);
    final tabs = [...pane.tabs]..insert(pane.active, _tabFor(path));
    return _withPane(focused, WorkspacePane.clamped(tabs, pane.active + 1));
  }

  /// Opens [path] in a tab of its own after the focused pane's showing one,
  /// which stays showing (#1268): a link from a task followed with Ctrl,
  /// Cmd or a middle click, to read later. Nothing changes when [path] is
  /// open already; an empty pane shows it, having nothing else to.
  Workspace openBehind(String path) {
    if (locate(path) != null) return this;
    final pane = focusedPane;
    if (pane.isEmpty) return open(path);
    final tabs = [...pane.tabs]..insert(pane.active + 1, _tabFor(path));
    return _withPane(focused, WorkspacePane.clamped(tabs, pane.active));
  }

  /// Shows the tab at [index] of [pane], and focuses that pane.
  Workspace activate(int pane, int index) {
    final target = panes[pane];
    if (index < 0 || index >= target.tabs.length) return this;
    return _copy(
      panes: _replaced(pane, WorkspacePane.clamped(target.tabs, index)),
      focused: pane,
    );
  }

  /// Shows the focused pane's new tab (#1133, #1134): the one it has, or
  /// one added after the showing tab — a pane holds one new tab at most.
  Workspace newTab() {
    final pane = focusedPane;
    final blank = pane.tabs.indexWhere((tab) => tab.isBlank);
    if (blank >= 0) return activate(focused, blank);
    final insert = pane.active + 1;
    final tabs = [...pane.tabs]..insert(insert, WorkspaceTab.blank);
    return _withPane(focused, WorkspacePane.clamped(tabs, insert));
  }

  /// Gives [pane] the focus — an empty one too: the next note opens
  /// there.
  Workspace focus(int pane) =>
      pane < 0 || pane >= panes.length || pane == focused
      ? this
      : _copy(focused: pane);

  /// Splits [axis] with the tab at [index] of [pane]: it moves into the
  /// new pane, which takes the focus. A pane with that tab alone keeps
  /// it, and the new pane opens empty — a note is open in one place, so
  /// there is nothing else to put there.
  Workspace splitWith(int pane, int index, SplitAxis axis) {
    if (isSplit) return this;
    final split = this.split(axis);
    final source = panes[pane];
    if (source.tabs.length < 2 || index < 0 || index >= source.tabs.length) {
      return split;
    }
    return split.moveTab(pane, index, 1);
  }

  /// Opens [path] in the other pane, splitting [axis] first when the
  /// window is not split: "open to the side".
  Workspace openBeside(String path, SplitAxis axis) {
    final at = locate(path);
    if (at != null) return activate(at.pane, at.index);
    final split = isSplit ? this : this.split(axis);
    final other = isSplit ? 1 - focused : 1;
    return split.focus(other).open(path);
  }

  /// Closes the tab at [index] of [pane].
  ///
  /// Closing the tab that is showing shows its right-hand neighbour, or
  /// the left one at the end of the row — the tab that slides under the
  /// pointer. A second pane left empty goes away.
  ///
  /// The tab can be brought back ([reopenClosed]) unless [reopenable] is
  /// false: a close the reader did not ask for.
  Workspace close(int pane, int index, {bool reopenable = true}) {
    final target = panes[pane];
    if (index < 0 || index >= target.tabs.length) return this;
    return _filtered(
      (p, i, _) => !(p == pane && i == index),
      reopenable: reopenable,
    );
  }

  /// Closes [path]'s tab, wherever it is.
  Workspace closePath(String path, {bool reopenable = true}) {
    final at = locate(path);
    return at == null ? this : close(at.pane, at.index, reopenable: reopenable);
  }

  /// Closes everything, and the split with it.
  Workspace closeAll() => Workspace(
    dockOpen: dockOpen,
    dockPane: dockPane,
    places: _placesWith(tabs),
    closedTabs: closedTabs.pushed([
      for (var pane = 0; pane < panes.length; pane++)
        for (final tab in panes[pane].tabs)
          if (!tab.isBlank) ClosedTab(tab.path, pane),
    ]),
    expanded: expanded,
  );

  /// Brings back the tab closed last (#1452), in the pane it was in — the
  /// focused one when that pane is gone — where the note was left. It shows.
  ///
  /// A closed note in [gone], no longer on disk, is skipped and forgotten, as
  /// is one open again by another way.
  Workspace reopenClosed({Set<String> gone = const <String>{}}) {
    var stack = closedTabs;
    while (!stack.isEmpty) {
      final tab = stack.last!;
      stack = stack.popped();
      if (gone.contains(tab.path) || locate(tab.path) != null) continue;
      final pane = tab.pane < panes.length ? tab.pane : focused;
      return focus(pane).open(tab.path)._copy(closedTabs: stack);
    }
    return stack == closedTabs ? this : _copy(closedTabs: stack);
  }

  /// Opens a second pane, empty and focused, [axis] of the first. A split
  /// window stays as it is.
  Workspace split(SplitAxis axis) => isSplit
      ? this
      : _copy(panes: [...panes, WorkspacePane.empty], focused: 1, axis: axis);

  /// Closes the split when a pane of it is empty, the focus on what is left:
  /// what a pane its last tab left gets from [close], for a pane that was
  /// held open by something else and is let go.
  Workspace withoutEmptyPane() {
    if (!isSplit || !panes.any((pane) => pane.isEmpty)) return this;
    final left = panes[0].isEmpty ? panes[1] : panes[0];
    return _copy(panes: [left], focused: 0);
  }

  /// Moves the tab at [index] of [from] to the end of [to], showing it
  /// there.
  Workspace moveTab(int from, int index, int to, {int? at}) {
    if (from == to || to < 0 || to >= panes.length) return this;
    final source = panes[from];
    if (index < 0 || index >= source.tabs.length) return this;
    final tab = source.tabs[index];
    // A pane holds one new tab: one goes only where there is none.
    if (tab.isBlank && panes[to].tabs.any((t) => t.isBlank)) return this;
    final landingAt = (at ?? panes[to].tabs.length).clamp(
      0,
      panes[to].tabs.length,
    );
    final landing = WorkspacePane.clamped(
      [...panes[to].tabs]..insert(landingAt, tab),
      landingAt,
    );
    final moved = _copy(panes: _replaced(to, landing), focused: to);
    // Remove it from where it came from with the close rules, then put the
    // focus back on the pane it went to (the collapse may renumber it).
    final closed = moved._filtered(
      (p, i, _) => !(p == from && i == index),
      keepPlaces: false,
    );
    final landed = closed.locate(tab.path)!;
    return closed.activate(landed.pane, landed.index);
  }

  /// Moves the tab at [index] of [pane] to [to] in the same row (#204):
  /// dragging a tab along its own pane.
  ///
  /// [to] is a position in the row as it is now, so dropping a tab where
  /// it already is changes nothing, and dropping it past the end puts it
  /// last. The moved tab keeps the focus and shows.
  Workspace reorder(int pane, int index, int to) {
    final target = panes[pane];
    if (index < 0 || index >= target.tabs.length) return this;
    final landing = to.clamp(0, target.tabs.length - 1);
    if (landing == index) return activate(pane, index);
    final tabs = [...target.tabs];
    final tab = tabs.removeAt(index);
    tabs.insert(landing, tab);
    return _copy(
      panes: _replaced(pane, WorkspacePane.clamped(tabs, landing)),
      focused: pane,
    );
  }

  /// Follows a rename or a move of [from] to [to]: the note itself, or —
  /// for a folder — every note under it.
  Workspace renamed(String from, String to) {
    if (from == to) return this;
    final prefix = '$from/';
    final moved = _mapTabs((tab) {
      if (tab.path == from) return tab.copyWith(path: to);
      if (!tab.path.startsWith(prefix)) return tab;
      return tab.copyWith(path: '$to/${tab.path.substring(prefix.length)}');
    });
    final places = this.places.moved(from, to);
    final stack = closedTabs.moved(from, to);
    return identical(places, this.places) && identical(stack, closedTabs)
        ? moved
        : moved._copy(places: places, closedTabs: stack);
  }

  /// Closes [path]'s tab and, for a folder, every tab under it: the note
  /// was deleted here, and its tab goes with it. A file that went away
  /// from outside the app is [withMissing] instead: its tab stays.
  Workspace deleted(String path) => deletedAll(<String>{path});

  /// Closes the tab of every path in [paths], and — for a folder — every
  /// tab under it. The in-app delete ([deleted]): the reader asked for
  /// the note to go, and the tab goes with it.
  Workspace deletedAll(Set<String> paths) {
    if (paths.isEmpty) return this;
    // A deleted note keeps no place: there is nothing to come back to.
    final forgotten = places.forgetting(paths);
    final closed = _filtered(
      (_, _, tab) => !paths.any(
        (path) => tab.path == path || tab.path.startsWith('$path/'),
      ),
      keepPlaces: false,
    );
    final stack = closedTabs.forgetting(paths);
    return identical(forgotten, places) && identical(stack, closedTabs)
        ? closed
        : closed._copy(places: forgotten, closedTabs: stack);
  }

  /// Remembers where [path] was left.
  ///
  /// A memento that knows no scroll does not erase the one the tab had
  /// (#1075). The editor of a tab that is already gone hands in its last
  /// word late; it is the note's place all the same (#1076).
  Workspace withMemento(String path, NoteMemento memento) {
    if (locate(path) == null) {
      return _copy(places: places.remember(path, memento));
    }
    return _mapTab(
      path,
      (tab) => tab.copyWith(memento: memento.keepingScrollOf(tab.memento)),
    );
  }

  /// Marks the tabs at [paths] — and, for a folder, every tab under it —
  /// as gone from disk: the file went away from outside the app, so the tab
  /// stays and says so.
  ///
  /// What the shell asks for when it notices a path is gone: a re-index
  /// that pruned it (#289), or a library loading with a note the index no
  /// longer holds (issue #372). The tabs themselves keep their place.
  ///
  /// It adds to the marks and never lifts one: [paths] is what one re-index
  /// removed, not everything that is gone, so a tab it does not name says
  /// nothing about being back. That takes [withPresent].
  Workspace withMissing(Set<String> paths) {
    if (paths.isEmpty) return this;
    return _mapTabs((tab) {
      if (tab.missing) return tab;
      final gone = paths.any(
        (path) => tab.path == path || tab.path.startsWith('$path/'),
      );
      return gone ? tab.copyWith(missing: true) : tab;
    });
  }

  /// Lifts the mark from the tabs at [paths]: their notes are on disk
  /// again, which the shell learns from the index holding them.
  Workspace withPresent(Set<String> paths) {
    if (paths.isEmpty) return this;
    return _mapTabs(
      (tab) => tab.missing && paths.contains(tab.path)
          ? tab.copyWith(missing: false)
          : tab,
    );
  }

  /// The tree's expanded folders as [folders] say (#1069), the most recent
  /// last; a pile beyond [maxExpanded] drops its oldest.
  Workspace withExpanded(Iterable<String> folders) {
    final next = _expandedFrom(folders.toList());
    return listEquals(next, expanded) ? this : _copy(expanded: next);
  }

  /// The dock opened or closed.
  Workspace withDock({bool? open, DockPane? pane}) =>
      _copy(dockOpen: open ?? dockOpen, dockPane: pane ?? dockPane);

  /// The split's first pane at [fraction] of the space, kept to where
  /// both panes stay usable.
  Workspace withFraction(double fraction) =>
      _copy(fraction: fraction.clamp(0.2, 0.8));

  // --- persistence ---------------------------------------------------------

  /// The stored form's version: a reader meeting a newer one starts empty
  /// rather than guessing.
  static const int formatVersion = 1;

  /// The stored form. Missing flags are not written: they are found again.
  ///
  /// A pane with nothing open is not written: what holds one open, a page
  /// beside the notes, does not outlive the window, and the form read back
  /// closes an empty pane anyway.
  Map<String, Object> toJson() {
    final kept = [
      for (var i = 0; i < panes.length; i++)
        if (!panes[i].isEmpty) i,
    ];
    if (kept.isEmpty) kept.add(0);
    final focus = kept.indexOf(focused);
    return {
      'version': formatVersion,
      'focused': focus < 0 ? 0 : focus,
      'axis': axis.name,
      'fraction': fraction,
      'dock': {'open': dockOpen, 'pane': dockPane.name},
      if (places.length > 0) 'places': places.toJson(),
      if (!closedTabs.isEmpty) 'closed': closedTabs.toJson(),
      if (expanded.isNotEmpty) 'expanded': expanded,
      'panes': [for (final index in kept) _paneJson(panes[index])],
    };
  }

  static Map<String, Object> _paneJson(WorkspacePane pane) => {
    'active': pane.active,
    'tabs': [
      for (final tab in pane.tabs)
        {
          'path': tab.path,
          if (!tab.memento.isEmpty) 'memento': tab.memento.toJson(),
        },
    ],
  };

  // --- internals -----------------------------------------------------------

  Workspace _copy({
    List<WorkspacePane>? panes,
    int? focused,
    SplitAxis? axis,
    double? fraction,
    bool? dockOpen,
    DockPane? dockPane,
    NotePlaces? places,
    ClosedTabs? closedTabs,
    List<String>? expanded,
  }) => Workspace(
    places: places ?? this.places,
    closedTabs: closedTabs ?? this.closedTabs,
    expanded: expanded ?? this.expanded,
    panes: List.unmodifiable(panes ?? this.panes),
    focused: focused ?? this.focused,
    axis: axis ?? this.axis,
    fraction: fraction ?? this.fraction,
    dockOpen: dockOpen ?? this.dockOpen,
    dockPane: dockPane ?? this.dockPane,
  );

  /// The folders of a stored or given list: strings only, each once, at
  /// most [maxExpanded] of the latest.
  static List<String> _expandedFrom(Object? raw) {
    if (raw is! List) return const <String>[];
    final seen = <String>{};
    final folders = <String>[
      for (final folder in raw)
        if (folder is String && folder.isNotEmpty && seen.add(folder)) folder,
    ];
    return List.unmodifiable(
      folders.length > maxExpanded
          ? folders.sublist(folders.length - maxExpanded)
          : folders,
    );
  }

  /// A tab for [path], where the note was last left if it is known.
  WorkspaceTab _tabFor(String path) =>
      WorkspaceTab(path, memento: places[path] ?? const NoteMemento());

  /// [places] with where each of [closed] was left.
  NotePlaces _placesWith(Iterable<WorkspaceTab> closed) {
    var next = places;
    for (final tab in closed) {
      if (tab.isBlank) continue;
      next = next.remember(tab.path, tab.memento);
    }
    return next;
  }

  List<WorkspacePane> _replaced(int index, WorkspacePane pane) =>
      [...panes]..[index] = pane;

  Workspace _withPane(int index, WorkspacePane pane) =>
      _copy(panes: _replaced(index, pane));

  /// Every tab through [change]; this workspace itself when none changed.
  Workspace _mapTabs(WorkspaceTab Function(WorkspaceTab) change) {
    var changed = false;
    final next = <WorkspacePane>[];
    for (final pane in panes) {
      final tabs = <WorkspaceTab>[];
      for (final tab in pane.tabs) {
        final mapped = change(tab);
        if (!identical(mapped, tab)) changed = true;
        tabs.add(mapped);
      }
      next.add(WorkspacePane.clamped(tabs, pane.active));
    }
    return changed ? _copy(panes: next) : this;
  }

  Workspace _mapTab(String path, WorkspaceTab Function(WorkspaceTab) change) {
    final at = locate(path);
    if (at == null) return this;
    final pane = panes[at.pane];
    final tabs = [...pane.tabs]..[at.index] = change(pane.tabs[at.index]);
    return _withPane(at.pane, WorkspacePane.clamped(tabs, pane.active));
  }

  /// Keeps the tabs [keep] says to, with the close rules: each pane's
  /// showing tab stays showing if it survives, otherwise the survivor
  /// that slid into its place does; a second pane left empty goes away.
  ///
  /// The places of the tabs that go are kept ([keepPlaces]): a note closed
  /// opens again where it was left. They are also pushed on the closed tabs
  /// ([closedTabs]) when they were closed by the reader ([reopenable]).
  Workspace _filtered(
    bool Function(int pane, int index, WorkspaceTab tab) keep, {
    bool keepPlaces = true,
    bool reopenable = true,
  }) {
    final next = <WorkspacePane>[];
    final closed = <WorkspaceTab>[];
    final closedAt = <ClosedTab>[];
    for (var p = 0; p < panes.length; p++) {
      final pane = panes[p];
      final kept = <WorkspaceTab>[];
      var active = -1;
      for (var i = 0; i < pane.tabs.length; i++) {
        final survives = keep(p, i, pane.tabs[i]);
        if (survives) {
          kept.add(pane.tabs[i]);
        } else {
          closed.add(pane.tabs[i]);
          if (!pane.tabs[i].isBlank) {
            closedAt.add(ClosedTab(pane.tabs[i].path, p));
          }
        }
        if (i == pane.active) {
          // The showing tab, or the first survivor at or after its place
          // (the one that slides under the pointer).
          active = survives ? kept.length - 1 : kept.length;
        }
      }
      next.add(WorkspacePane.clamped(kept, active));
    }
    final unchanged = [
      for (var p = 0; p < panes.length; p++)
        next[p].tabs.length == panes[p].tabs.length,
    ].every((same) => same);
    if (unchanged) return this;
    var focused = this.focused;
    if (next.length == 2 && next.any((pane) => pane.isEmpty)) {
      final gone = next[1].isEmpty ? 1 : 0;
      next.removeAt(gone);
      focused = 0;
    }
    return _copy(
      panes: next,
      focused: focused,
      places: keepPlaces ? _placesWith(closed) : null,
      closedTabs: keepPlaces && reopenable ? closedTabs.pushed(closedAt) : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Workspace &&
      other.focused == focused &&
      other.axis == axis &&
      other.fraction == fraction &&
      other.dockOpen == dockOpen &&
      other.dockPane == dockPane &&
      other.places == places &&
      other.closedTabs == closedTabs &&
      listEquals(other.expanded, expanded) &&
      listEquals(other.panes, panes);

  @override
  int get hashCode => Object.hash(
    focused,
    axis,
    fraction,
    dockOpen,
    dockPane,
    places,
    closedTabs,
    Object.hashAll(expanded),
    Object.hashAll(panes),
  );

  @override
  String toString() => 'Workspace(focused $focused of $panes)';
}
