import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/dock/right_dock.dart';
import 'package:niman/src/ui/hidden_slot.dart';
import 'package:niman/src/ui/island.dart';
import 'package:niman/src/ui/kinds/flashcards/review_tab.dart';
import 'package:niman/src/ui/place_column.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';
import 'package:niman/src/ui/reader_contents/reader_contents.dart';
import 'package:niman/src/ui/resize_divider.dart';
import 'package:niman/src/ui/shell_compare_tab.dart';
import 'package:niman/src/ui/shell_dock.dart';
import 'package:niman/src/ui/shell_files_pane.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';
import 'package:niman/src/ui/shell_quick_note.dart';
import 'package:niman/src/ui/shell_selection.dart';
import 'package:niman/src/ui/shell_settings.dart';
import 'package:niman/src/ui/shell_tab_bodies.dart';
import 'package:niman/src/ui/shell_tab_rows.dart';
import 'package:niman/src/ui/shell_tab_switch.dart';
import 'package:niman/src/ui/shell_wide_body.dart';
import 'package:niman/src/ui/shell_workspace.dart';
import 'package:niman/src/ui/shell_zen.dart';
import 'package:niman/src/ui/tab_body_stack.dart';
import 'package:niman/src/ui/tree_shape.dart';
import 'package:niman/src/workspace/workspace.dart';
import 'package:path/path.dart' as p;

/// The wide window's layout (#1256): its kept-alive slots, the tabs'
/// place in the title bar, the dividers and the widths they leave the
/// panes, where a study opens beside its deck, and what Back steps out of
/// first.
final class ShellWideLayout {
  /// The layout of the wide shell.
  new({
    required this.nav,
    required this.tabs,
    required this.quickNote,
    required this.wideBody,
    required this.bodies,
    required this.settings,
    required this.selection,
    required this.dock,
    required this.immersive,
    required this.reviewTab,
    required this.compare,
    required this.workspace,
    required this.files,
    required this.tabRows,
    required this.wide,
    required this.context,
  }) {
    _bindReaderColumn();
    bodies.shelf
      ..columnBeside = (() => columnDocked)
      ..columnBesideChanges = (() => _columnChanges);
  }

  /// Where the shell is: the tab on screen.
  final ShellNavigationState nav;

  /// Told when [columnDocked] may answer otherwise without the shell
  /// building: the column shown or hidden, Zen, the keyboard up in a note.
  late final Listenable _columnChanges = Listenable.merge([
    selection.layout,
    immersive,
    wideBody().writingChanges,
  ]);

  /// The moves between destinations, and the content tab pinned.
  final ShellTabSwitch tabs;

  /// The quick note's chooser.
  final ShellQuickNote quickNote;

  /// The wide shell's body: the islands of Files.
  final ShellWideBody Function() wideBody;

  /// The other tabs' bodies.
  final ShellTabBodies bodies;

  /// The library's settings: the tree's and the dock's widths.
  final ShellSettings settings;

  /// Whether the sidebar shows.
  final ShellSelection selection;

  /// The right dock.
  final ShellDock dock;

  /// The book read in full screen.
  final ShellImmersive immersive;

  /// The study beside the deck (#533).
  final ReviewTab reviewTab;

  /// A version beside the note (#712).
  final ShellCompareTab compare;

  /// The panes and their tabs.
  final ShellWorkspace workspace;

  /// The Files pane, whose grid Back steps up.
  final ShellFilesPane files;

  /// The rows of note tabs.
  final ShellTabRows tabRows;

  /// Whether the shell is the wide one.
  final bool Function() wide;

  /// Where the window is measured.
  final BuildContext Function() context;

  /// Tells the column a reader takes from the dock what only
  /// this layout knows. A panel can take it in a window of one pane, with no
  /// Zen and no book over the shell, and nothing laid over the deck; the
  /// room it has is judged by the pane's width with the column free, from the
  /// window alone, so that the pane growing as the dock gives way does not
  /// change the answer.
  void _bindReaderColumn() {
    dock.column.bind(
      enabled: () {
        final screen = immersive.fullScreen.value;
        return wide() &&
            !workspace.value.isSplit &&
            !immersive.inZen &&
            (screen == null || screen.inPlace) &&
            !tabs.contentTabShows &&
            !compare.shows &&
            !reviewTab.shows;
      },
      across: () =>
          MediaQuery.sizeOf(context()).width -
          tabsStart -
          Island.gap -
          ResizeDivider.width,
      active: () {
        final root = dock.controller.root;
        final path = workspace.value.activePath;
        return root == null || path == null ? null : p.join(root, path);
      },
      open: () => dock.room && workspace.value.dockOpen,
    );
    immersive.fullScreen.addListener(dock.column.changedLater);
    // A place that covers the pane takes the column from a reader's panel,
    // and gives it back.
    nav.tabListenable.addListener(dock.column.enabledChanged);
  }

  /// The wide layout's tab slots: the tree + detail split for Files (and
  /// for an open quick note, which lives in the detail pane — its tab
  /// body is empty by design), then one slot per remaining tab.
  ///
  /// Bodies are kept mounted exactly like the narrow stack
  /// ([TabBodyStack]): the tree/detail pair shares ONE slot across Files
  /// and the open quick note, so a tab switch never re-runs the tree's
  /// per-level queries or re-inflates the open editor. The 2026-09-10
  /// desktop log showed the cost of the old swap-in/swap-out: 6-9 ms tree
  /// flattens, 28 ms Search and 62 ms Settings first builds, every switch.
  List<Widget> slots(LibrarySession controller) {
    return [
      _slot(
        visible: () => filesSlotVisible,
        child: wideBody().build(context(), controller),
      ),
      // One slot per remaining tab, in tab order so a slot's identity
      // never moves. Unvisited tabs build the empty placeholder
      // [ShellTabBodies.bodyFor] returns. Search has no slot on a wide
      // window: it lives in the sidebar island (#712).
      for (final tab in ShellTab.values)
        if (tab != ShellTab.files &&
            tab != ShellTab.quickNote &&
            !(tab == ShellTab.search && wide()) &&
            // So has Study (#533).
            !(tab == ShellTab.study && wide()) &&
            // Home, Todo and the Journal are content destinations on a wide
            // window (#712): they live in a pane, not in a slot of their own.
            !(wide() && contentTabs.contains(tab)))
          _slot(
            visible: () => nav.tab == tab,
            retainLayout: tab == ShellTab.search,
            child: _islandSlot(bodies.bodyFor(tab, controller)),
          ),
      // The quick-note chooser: empty while its note is open in the slot
      // above, the choose/create screen otherwise.
      _slot(
        visible: () => nav.tab == ShellTab.quickNote && quickNote.choosing,
        child: _islandSlot(bodies.bodyFor(ShellTab.quickNote, controller)),
      ),
    ];
  }

  /// Whether the wide layout shows the tree and the panes: Files, an open
  /// quick note, which lives in the panes, or the search sidebar, which
  /// swaps what the left island shows and leaves the panes in place
  /// (#712).
  bool get filesSlotVisible =>
      nav.tab == ShellTab.files ||
      (wide() && nav.tab == ShellTab.search) ||
      sidebarShowsStudy ||
      tabs.contentTabShows ||
      (wide() && nav.journalEntryOpen) ||
      (nav.tab == ShellTab.quickNote && !quickNote.choosing);

  /// Whether the left island shows the search in place of the tree
  /// (#712): Search is a sidebar view on a wide window, so the panes and
  /// the dock stay beside it. A phone keeps Search as a destination.
  bool get sidebarShowsSearch => wide() && nav.tab == ShellTab.search;

  /// Whether the left island shows the Study tree in place of the tree
  /// (#533), as it shows the search.
  bool get sidebarShowsStudy => wide() && nav.tab == ShellTab.study;

  /// Whether a sidebar view holds the left island instead of the tree.
  bool get sidebarShowsView => sidebarShowsSearch || sidebarShowsStudy;

  /// Whether the place on screen holds its own notes: a tab of one of them
  /// shown leaves it where it is, a sidebar view or the Journal on an entry
  /// (`ShellNavigationState.shownNote` decides which tabs stay).
  bool get keepsPlace => sidebarShowsView || nav.journalEntryOpen;

  /// A tab's screen on the wide layout: one island on the base, as the
  /// tree, the panes and the dock are on Files. No band above it: the
  /// title bar sits on the islands, its own room under the tab the 4 px
  /// the tab row shows there (#749).
  Widget _islandSlot(Widget body) => Padding(
    padding: const EdgeInsets.fromLTRB(Island.gap, 0, Island.gap, Island.gap),
    child: Island(child: body),
  );

  /// One kept-alive wide-layout slot. Hidden slots skip layout, paint and
  /// tickers (see [TabBodyStack], [HiddenSlot]); [retainLayout] keeps an
  /// expensive one laid out, so showing it is paint-only.
  ///
  /// [visible] is asked again when the place changes, and only the slot's own
  /// wrapper is built again: [child] is the instance the shell made, so its
  /// subtree is skipped.
  Widget _slot({
    required bool Function() visible,
    required Widget child,
    bool retainLayout = false,
  }) => ListenableBuilder(
    listenable: nav.tabListenable,
    builder: (context, _) {
      final shown = visible();
      final slot = TickerMode(enabled: shown, child: child);
      if (retainLayout) {
        return Visibility(
          visible: shown,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: ExcludeFocus(excluding: !shown, child: slot),
        );
      }
      return HiddenSlot(hidden: !shown, child: slot);
    },
  );

  /// The tabs in the title bar (#23), with the unsaved dot of every note
  /// whose editor holds edits the disk does not have yet.
  Widget tabsRow(Widget dragArea) {
    // The panes end where the dock begins, when it shows (#175), and
    // short of the window's edge by the base around the islands.
    final docked = _rightColumn;
    return tabRows.row(
      dragArea,
      panesWidth:
          MediaQuery.sizeOf(context()).width - tabsStart - docked - Island.gap,
    );
  }

  /// The room the right column takes: the dock's, or a reader's panel's in
  /// its place, and the gap before it.
  double get _rightColumn {
    if (dock.shown) return dockWidth + ResizeDivider.width;
    return dock.displaced ? ReaderContents.width + ResizeDivider.width : 0;
  }

  /// The rail's size in this window: the one answer the rail, the title bar
  /// and the panels' start all take their width from.
  RailMetrics get railMetrics => RailMetrics.of(
    Theme.of(context()),
    windowHeight: MediaQuery.sizeOf(context()).height,
    destinations: nav.destinationCount,
  );

  /// The place's column: which list the left island holds for the place on
  /// screen, null for a place with none. The island, the toggle, the rail's
  /// active-place rule and the tabs' start all read this.
  PlaceColumn? get column => wide() ? placeColumnOf(nav.tab) : null;

  /// Where the tabs start in the title bar: the panes' island's left
  /// edge, past the base and the column's island when it stands beside them.
  /// A page with no column takes the island's room but leaves the notes'
  /// tabs where they are: they are the way back to the notes.
  double get tabsStart =>
      railMetrics.panelStart +
      ((column != null || tabs.pageCoversNotes) &&
              treeShape == TreeShape.beside &&
              selection.sidebarVisible
          ? settings.editor.treeWidth + ResizeDivider.width
          : 0);

  /// Where the left island stands (#1266): beside the panes, or over
  /// them on a tablet whose panes would be too narrow beside it, that
  /// shows Home, Todo or the Journal — pages that want the width — or whose
  /// note is being written in. The dock is not counted: where the island
  /// leaves it no room, it lies over the note by its own rule.
  TreeShape get treeShape => _shapeFor(page: tabs.contentTabShows);

  TreeShape _shapeFor({required bool page}) {
    final theme = Theme.of(context());
    final size = MediaQuery.sizeOf(context());
    return treeShapeFor(
      touch: thumbDense(theme),
      portrait: size.height > size.width,
      page: page,
      writing: wideBody().writing,
      panesBeside:
          size.width -
          railMetrics.panelStart -
          settings.editor.treeWidth -
          ResizeDivider.width -
          Island.gap,
    );
  }

  /// Whether the column shows, beside the panes or over them. A place
  /// without a column has none, whatever was chosen for the others.
  bool get treeShown =>
      column != null &&
      (treeShape == TreeShape.beside
          ? selection.sidebarVisible
          : selection.treeOver);

  /// Whether a content place's column stands docked beside its page: what a
  /// page that offers what its column offers leaves out. One lying over the
  /// panes is not: it closes on a pick and the page has all it needs. It does
  /// not ask which place is on screen: a page is built while another shows,
  /// and is not built again when its own does.
  bool get columnDocked =>
      wide() &&
      selection.sidebarVisible &&
      _shapeFor(page: true) == TreeShape.beside &&
      !immersive.inZen;

  /// The sidebar's toggle: the docked column's, or the one over the panes.
  /// It does nothing where the place has no column — the controls show it
  /// disabled — and the choice made for the others is kept.
  void toggleTree() {
    if (column == null) return;
    if (treeShape == TreeShape.beside) {
      selection.toggleSidebar();
    } else {
      selection.toggleTreeOver();
    }
  }

  /// Whether the notes' tree is on screen, to be renamed in: the place on
  /// screen has the notes' column, and it shows.
  bool get notesTreeShown =>
      column == PlaceColumn.notes && treeShown && filesSlotVisible;

  /// Whether the notes' tree can be seen: [notesTreeShown], and neither Zen
  /// nor a book in full screen is over it.
  bool get notesTreeInView {
    final screen = immersive.fullScreen.value;
    return notesTreeShown &&
        !immersive.inZen &&
        (screen == null || screen.inPlace);
  }

  /// What the toggle runs, or null where the place has no column: the
  /// controls show it disabled, in its place.
  VoidCallback? get sidebarToggle => column == null ? null : toggleTree;

  /// The tree's place, whether it shows, and how the one over the panes
  /// closes: what the wide body draws it by.
  ({TreeShape shape, bool shown, VoidCallback close}) get tree =>
      (shape: treeShape, shown: treeShown, close: selection.closeTreeOver);

  /// A destination picked in the rail: the active place with a column shows
  /// or hides it, as the title bar's toggle does. A place with a column
  /// shows it as the user left it — Home between them takes none and keeps
  /// the choice — except Search and the decks, which are their column.
  /// Where the column lies over the panes, a place that is its column opens
  /// it and any other destination — a page, with a column or not — closes it.
  void destinationSelected(ShellTab tab) {
    final ofColumn = placeColumnOf(tab) != null;
    // Only the column moves: the tabs would close the note, as the phone's
    // bar does. The Journal on one of its entries is shown its page first.
    if (wide() && ofColumn && nav.tab == tab && !nav.journalEntryOpen) {
      return toggleTree();
    }
    tabs.destinationSelected(tab);
    if (!wide()) return;
    if (treeShape != TreeShape.over) return;
    if (opensItsColumn(tab)) {
      selection.openTreeOver();
    } else {
      selection.closeTreeOver();
    }
  }

  /// Whether the page beside the notes is what the focused pane shows.
  bool get _besideFocused =>
      nav.beside != null &&
      workspace.value.focused == ShellNavigationState.besidePane &&
      tabs.pageIn(ShellNavigationState.besidePane) != null;

  /// Whether the tree lies open over the panes: Back closes it first.
  bool get _treeOverShown => treeShape == TreeShape.over && selection.treeOver;

  /// Puts a new study beside its deck: in the other pane of a split; in a
  /// pane split off to the right where the window has room for two; over
  /// the deck where it has not, as the compare tab opens.
  void placeReview() {
    final w = workspace.value;
    if (w.isSplit) {
      reviewTab.pane = 1 - w.focused;
    } else if (roomForTwoPanes()) {
      // Placed first: the split that follows is no note shown over it.
      reviewTab.pane = 1;
      workspace.controller.update(
        (w) => w.split(SplitAxis.right).focus(w.focused),
      );
    } else {
      reviewTab.pane = w.focused;
    }
  }

  /// Whether the window has the room to split into two panes, each [each]
  /// wide beside the tree and the dock: a study beside its deck wants the
  /// dock's own minimum, a place opened beside the notes less.
  bool roomForTwoPanes({double each = RightDock.minPanesWidth}) {
    final panes =
        MediaQuery.sizeOf(context()).width -
        tabsStart -
        _rightColumn -
        Island.gap;
    return panes >= 2 * each;
  }

  /// The least a pane of a place beside the notes is wide.
  static const double minBesidePane = 300;

  /// The draggable tree/detail divider (T-PP-21). Moves apply live; the
  /// lift persists the width to the library.
  Widget treeDivider({required bool touch}) => ResizeDivider(
    touch: touch,
    key: const Key('tree-divider'),
    onDrag: (dx) => settings.setTreeWidth(settings.editor.treeWidth + dx),
    onDragEnd: () => unawaited(settings.keepTreeWidth()),
  );

  /// The draggable panes/dock divider (#297): the tree's divider on the
  /// dock's edge, so a move to the left widens the dock.
  Widget dockDivider({required bool touch}) => ResizeDivider(
    touch: touch,
    key: const Key('dock-divider'),
    onDrag: (dx) => settings.setDockWidth(_fitDock(dockWidth - dx)),
    onDragEnd: () => unawaited(settings.keepDockWidth()),
  );

  /// The dock's width on screen: the library's, shrunk as far as its
  /// minimum when the window leaves the panes less than their share.
  double get dockWidth => _fitDock(settings.editor.dockWidth);

  /// [width] within the dock's range and within what the window can spare
  /// beside the tree and [RightDock.minPanesWidth] of panes.
  double _fitDock(double width) {
    final room =
        MediaQuery.sizeOf(context()).width -
        tabsStart -
        ResizeDivider.width -
        Island.gap -
        RightDock.minPanesWidth;
    return width.clamp(minDockWidth, room.clamp(minDockWidth, maxDockWidth));
  }

  /// Whether the Files pane shows the grid inside a folder, which Back
  /// steps out of (#727).
  bool get _gridCanStepUp => nav.tab == ShellTab.files && files.gridInFolder;

  /// Whether the system Back has a step to take in the wide shell (#849):
  /// what the phone's Back does in its layout, in the wide one's terms.
  bool get backAvailable =>
      wide() &&
      (dock.overlayShown ||
          _treeOverShown ||
          _besideFocused ||
          nav.journalEntryOpen ||
          tabs.contentTabShows ||
          sidebarShowsView ||
          compare.shows ||
          reviewTab.shows ||
          !workspace.value.focusedPane.isEmpty ||
          _gridCanStepUp);

  /// The wide shell's Back (#849): the topmost thing on screen goes
  /// first — the side panel lying over the note (#977), a book out of full
  /// screen, a pinned Home or Todo, the search sidebar, the open note —
  /// and the grid steps up a folder last. With none of them left Back
  /// leaves the app.
  void back() {
    if (dock.overlayShown) {
      dock.closeOverlay();
    } else if (_treeOverShown) {
      selection.closeTreeOver();
    } else if (immersive.fullScreen.value != null) {
      immersive.fullScreen.value = null;
    } else if (reviewTab.shows) {
      reviewTab.close();
    } else if (compare.shows) {
      // The compare page covers the note: it goes before the note (#906).
      compare.close();
    } else if (_besideFocused) {
      // The page beside the notes, with the focus: it goes before any note.
      tabs.closeBeside();
    } else if (nav.journalEntryOpen) {
      // An entry opened in the Journal: back to its day.
      nav.showJournalPage();
    } else if (tabs.contentTabShows) {
      tabs.closeContentTab();
    } else if (sidebarShowsSearch) {
      tabs.closeSearch();
    } else if (sidebarShowsStudy) {
      tabs.destinationSelected(ShellTab.files);
    } else if (!workspace.value.focusedPane.isEmpty) {
      // A new tab too: it goes as a note's tab does.
      workspace.closeActive();
    } else if (_gridCanStepUp) {
      files.gridUp();
    }
  }
}
