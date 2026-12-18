/// Where the shell is (issue #100 moved it out of the shell): the tab on
/// screen, the tabs the bar and the rail show, the ones visited, where Back
/// goes from a note or a hidden tab, and the content tab pinned in a pane.
/// The bar and the rail themselves are `shell_navigation.dart`'s.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/shell_navigation.dart';

/// The place's notifier: it also fires when the Journal's page and the entry
/// opened inside it swap, which the tab alone does not say.
final class _PlaceNotifier extends ChangeNotifier
    implements ValueListenable<ShellTab> {
  ShellTab _tab = ShellTab.files;

  @override
  ShellTab get value => _tab;
  set value(ShellTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }

  void changed() => notifyListeners();
}

/// The shell's tabs, as plain state: the shell changes it inside its own
/// `setState`, except for a plain tab switch, which [tabListenable]
/// carries alone (#46).
final class ShellNavigationState {
  /// The tabs of a library whose [features] say which of them exist.
  new({required this.features});

  /// The library's features (#1109): a tab whose feature is off is not
  /// placed.
  final Features Function() features;

  /// The currently selected bottom tab (narrow layout).
  ///
  /// A [ValueListenable] rather than a plain field so a plain tab switch can
  /// refresh the chrome and the visible slot through a
  /// `ValueListenableBuilder` *without* a shell-wide `setState`: the
  /// kept-alive bodies do not depend on which tab is current, so rebuilding
  /// all of them on every switch was 12-24 ms of wasted `build` (device log,
  /// #46). Read and written through [tab], so every call site is the same;
  /// the full-`setState` paths still fire where the switch also changes
  /// state the bodies do read.
  ValueListenable<ShellTab> get tabListenable => _place;
  final _PlaceNotifier _place = _PlaceNotifier();

  /// The tab on screen.
  ShellTab get tab => tabListenable.value;
  set tab(ShellTab value) {
    requested = true;
    // Every way into a hidden tab passes here, so this is where the way
    // back out of it is remembered (#536).
    if (shown(tabListenable.value) && !shown(value)) {
      hiddenReturn = tabListenable.value;
    }
    // The search column takes the left island from the place on screen, and
    // gives it back to it.
    if (value == ShellTab.search && tabListenable.value != ShellTab.search) {
      searchFrom = switch (tabListenable.value) {
        ShellTab.quickNote || ShellTab.settings => ShellTab.files,
        // An entry is on screen, not the Journal's page: its close leaves it.
        ShellTab.journal when journalEntryOpen => ShellTab.files,
        final from => from,
      };
    }
    // The Journal's own notes end with its place.
    if (value != ShellTab.journal) {
      _journalEntries.clear();
      _journalEntry = null;
    }
    _place.value = value;
  }

  /// The place the search column was opened over: what its close gives the
  /// left island back to. A note opened or chosen from there makes it Files,
  /// when the place has a page of its own that would cover the note.
  ShellTab searchFrom = ShellTab.files;

  /// The place the rail marks while [tab] is on screen: the place itself,
  /// except for a search column the rail has no item for, which marks the
  /// place it was opened over.
  ShellTab railPlace(ShellTab tab) =>
      tab == ShellTab.search && !shown(ShellTab.search) ? searchFrom : tab;

  /// The note on screen while the Journal is the place and the note is one of
  /// its entries, null while it shows its day page (or another place is on
  /// screen).
  ///
  /// The Journal stays the place — the rail marks it, its column is the left
  /// one, the panes show the note — while the note on screen is an entry it
  /// opened, or one reached from it with the strip's arrows. Opening any
  /// other note ([openedNote]), showing a tab of another note ([shownNote]) or
  /// pressing another place ends it. Both rules are here, and nowhere else.
  String? get journalEntry => _journalEntry;
  String? _journalEntry;

  /// The entries the Journal opened since it became the place.
  final Set<String> _journalEntries = <String>{};

  /// Whether the Journal is the place with one of its entries on screen.
  bool get journalEntryOpen => _journalEntry != null;

  /// A note was opened: an entry the Journal opened — [inJournal], which
  /// takes the panes from its page — or any other, which ends the Journal
  /// for Files, where the note lives.
  void openedNote(String path, {required bool inJournal}) {
    _searchShowsNote();
    if (inJournal) {
      _journalEntries.add(path);
      _setEntry(path);
    } else if (journalEntryOpen) {
      visit(ShellTab.files);
    }
  }

  /// Whether [path] is an entry of the Journal's, which is showing one: a step
  /// through the notes' history to it stays in the Journal.
  bool holdsEntry(String path) =>
      journalEntryOpen && _journalEntries.contains(path);

  /// The panes show [path], or no note: the Journal stays the place while it
  /// is one of its entries, goes back to its page when there is no note or
  /// when the entry's own tab was [closed], and gives way to Files for any
  /// other.
  void shownNote(String? path, {bool closed = false}) {
    if (path != null && !closed) _searchShowsNote();
    if (!journalEntryOpen) return;
    if (path == null || closed) {
      _setEntry(null);
    } else if (_journalEntries.contains(path)) {
      _setEntry(path);
    } else {
      visit(ShellTab.files);
    }
  }

  void _searchShowsNote() {
    if (tab != ShellTab.search || !contentTabs.contains(searchFrom)) return;
    searchFrom = ShellTab.files;
    // The rail marks the place covered.
    _place.changed();
  }

  /// Shows the Journal's day page again, over the entry it was showing.
  void showJournalPage() => _setEntry(null);

  void _setEntry(String? path) {
    if (_journalEntry == path) return;
    _journalEntry = path;
    _place.changed();
  }

  /// The library's navigation on this device (#536), read with the
  /// editor settings; null until the first read.
  NavigationLayout? layout;

  /// The tabs the bar and the rail show, in order: placed once per
  /// layout and per change of features, not on every frame and every tab
  /// switch that asks.
  late List<ShellTab> _shownTabs = _placed(const NavigationLayout());

  /// The tabs [layout] places, for the library's features.
  List<ShellTab> _placed(NavigationLayout layout) => [
    for (final d in visibleDestinations(layout, features: features())) d.tab,
  ];

  /// Places the tabs again: for [layout] when one is given, which becomes
  /// the navigation, else for the default one — the features changed
  /// before any layout was read.
  void place([NavigationLayout? layout]) {
    if (layout != null) this.layout = layout;
    _shownTabs = _placed(layout ?? const NavigationLayout());
  }

  /// The destinations the bar and the rail show.
  List<ShellDestination> get destinations {
    final all = {for (final d in shellDestinations()) d.tab: d};
    return [for (final tab in _shownTabs) all[tab]!];
  }

  /// How many destinations the bar and the rail show.
  int get destinationCount => _shownTabs.length;

  /// Whether [tab] has a place in the bar and the rail.
  bool shown(ShellTab tab) => _shownTabs.contains(tab);

  /// Whether something chose the tab before the layout was read: a
  /// widget, a notification, a shared item, a reminder, the palette. What
  /// a request names wins over the start destination (#706).
  bool requested = false;

  /// The tab the shell opens on and falls back to (#706): the layout's
  /// start destination ([startDestination]), or [homeTab] when the
  /// layout leaves none.
  ShellTab startTab({required bool wide}) => switch (layout) {
    final layout? =>
      startDestination(layout, features: features()) ?? homeTab(wide: wide),
    null => homeTab(wide: wide),
  };

  /// The last fallback: the first shown that is a place of its own — not
  /// the quick note, a note rather than a place, nor Settings on a [wide]
  /// window, where it floats (#202). Files when there is none, which a
  /// wide window shows with nothing selected.
  ShellTab homeTab({required bool wide}) {
    for (final tab in _shownTabs) {
      if (tab == ShellTab.quickNote) continue;
      if (tab == ShellTab.settings && wide) continue;
      return tab;
    }
    return ShellTab.files;
  }

  /// The tab a hidden one was opened from (the palette, a widget, a
  /// reminder): its back arrow returns there.
  ShellTab hiddenReturn = ShellTab.files;

  /// Every tab visited so far: bodies mount on first visit and stay
  /// mounted afterwards, so a switch only flips visibility instead of
  /// disposing one state and inflating another mid-animation (the
  /// 2026-09-08 device log put that inflate at 14-17 ms of frame build).
  /// Query, results, and scroll therefore survive a switch, by choice.
  final Set<ShellTab> visited = <ShellTab>{ShellTab.files};

  /// Makes [tab] the one on screen, and mounts its body. Mounted first: what
  /// listens to the tab finds the body there when it is told.
  void visit(ShellTab tab) {
    visited.add(tab);
    this.tab = tab;
  }

  /// The tab active when the full-screen note opened (back returns there).
  ShellTab noteFrom = ShellTab.files;

  /// The content destination pinned in a pane (#712): Home, Todo or the
  /// Journal on a wide window, shown in [contentPane] with the tree, the
  /// panes and the dock beside it. Null when none is open; a phone keeps
  /// each as a full-screen destination.
  ShellTab? contentTab;

  /// Which pane holds [contentTab]: the focused one when it opened.
  int contentPane = 0;

  /// The content places whose page is mounted in [contentPane]'s pane: each
  /// stays, hidden, once opened, so its scroll and its state are there when
  /// the place comes back; its chip's close lets it go.
  final Set<ShellTab> pages = <ShellTab>{};

  /// Shows [tab] pinned in [pane] (#712). The pane and the pinned tab are set
  /// before the tab, which is what the layout listens to.
  void pin(ShellTab tab, int pane) {
    contentTab = tab;
    contentPane = pane;
    pages.add(tab);
    visit(tab);
  }

  /// Closes the pinned content tab (#712): the page goes with its chip, the
  /// tree keeps the rail.
  void closeContent() {
    if (contentTab case final closed?) pages.remove(closed);
    contentTab = null;
    if (contentTabs.contains(tab)) tab = ShellTab.files;
  }

  /// Lets go of the tab's notifier.
  void dispose() => _place.dispose();
}
