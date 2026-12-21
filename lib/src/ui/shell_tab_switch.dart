import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:niman/src/core/frame_log.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/full_screen.dart';
import 'package:niman/src/ui/kinds/flashcards/review_tab.dart';
import 'package:niman/src/ui/shell_compare_tab.dart';
import 'package:niman/src/ui/shell_fab.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';
import 'package:niman/src/ui/shell_note_fade.dart';
import 'package:niman/src/ui/shell_selection.dart';
import 'package:niman/src/ui/shell_workspace.dart';
import 'package:niman/src/ui/tab_body_stack.dart';
import 'package:niman/src/workspace/workspace.dart';

/// The shell's moves between its destinations (#1256): a tab picked, the
/// layout placed again, the start destination, a content tab pinned in a
/// pane, the phone's note closed for the tab it came from.
///
/// What is selected lives in [selection], where the tab is in [nav]; this
/// says how one destination gives way to the next.
final class ShellTabSwitch {
  /// The moves between [nav]'s destinations, over [selection].
  new({
    required this.nav,
    required this.selection,
    required this.workspace,
    required this.reviewTab,
    required this.compare,
    required this.noteFade,
    required this.fab,
    required this.fullScreen,
    required this.shellFocus,
    required this.wide,
    required this.openQuickNote,
    required this.openSettings,
    required this.update,
    required this.mounted,
  }) {
    // A place beside the notes keeps its pane open, and no note opens under
    // its page.
    workspace
      ..controller.holdsSplit = (() => wide() && nav.beside != null)
      ..coveredPane = (() => wide() ? nav.coveredPane(split: _split) : null);
  }

  /// Where the shell is.
  final ShellNavigationState nav;

  /// What is selected and what shows.
  final ShellSelection selection;

  /// The panes, one of them focused.
  final ShellWorkspace workspace;

  /// The study beside the deck, which a page over the pane covers.
  final ReviewTab reviewTab;

  /// The version beside the note, which a page over the pane covers.
  final ShellCompareTab compare;

  /// The phone's note fading in over the tabs.
  final ShellNoteFade noteFade;

  /// The phone's new-item button, whose open menu takes a rebuild to close.
  final ShellFab fab;

  /// A book read in full screen (#621): Back steps out of it first.
  final ValueNotifier<BookScreen?> fullScreen;

  /// Where the app's accelerators are caught when nothing else has focus.
  final FocusNode shellFocus;

  /// Whether the shell is the wide one.
  final bool Function() wide;

  /// The Quick note destination: its note, or the chooser.
  final Future<void> Function() openQuickNote;

  /// Settings over the note, on a wide window (#202).
  final VoidCallback openSettings;

  /// The shell's `setState`.
  final void Function(VoidCallback change) update;

  /// Whether the shell is still up.
  final bool Function() mounted;

  /// The tab the shell opens on and falls back to (#706).
  ShellTab get startTab => nav.startTab(wide: wide());

  /// Whether a content tab (Home, Todo or the Journal) is what the panes
  /// show (#712). The Journal showing one of its entries is not: the panes
  /// show the note.
  bool get contentTabShows =>
      wide() &&
      nav.contentTab != null &&
      nav.tab == nav.contentTab &&
      !nav.journalEntryOpen;

  bool get _split => workspace.value.isSplit;

  /// Which pane draws [ShellNavigationState.contentTab]: the one it opened
  /// in, or pane 0 when the window is not split and that pane is not on
  /// screen.
  int get contentPaneShown => _split ? nav.contentPane : 0;

  /// The place whose page [pane] draws, or null when it draws its notes: the
  /// place pinned there while it is the place on screen, or the one opened
  /// beside the notes.
  ShellTab? pageIn(int pane) => wide() ? nav.pageIn(pane, split: _split) : null;

  /// The pane [place]'s page is mounted in.
  int paneOfPage(ShellTab place) => nav.paneOfPage(place, split: _split);

  /// Whether [place]'s page is on screen, wherever it stands.
  bool pageOn(ShellTab place) =>
      wide() ? nav.pageOn(place, split: _split) : nav.tab == place;

  /// Whether a content place covers the window's one pane: the notes, and
  /// the side dock that belongs to them, are not on screen. In a split the
  /// other pane still has its notes, and the dock stays.
  bool get pageCoversNotes => contentTabShows && !workspace.value.isSplit;

  /// Shows the todo list, wherever this layout keeps it: the narrow bottom bar
  /// and the wide rail both own a Todo tab, so this only selects it. Reminder
  /// taps land here, so a tap opens the app on the list with no hint missing
  /// of why.
  void openTodo() => select(ShellTab.todo);

  /// Closes the search column: the left island goes back to the place it
  /// covered.
  void closeSearch() {
    if (nav.tab == ShellTab.search) destinationSelected(nav.searchFrom);
  }

  /// Brings the notes back over a place that covers them: what a command on
  /// a note, or on its dock, does first.
  void showNotes() => destinationSelected(ShellTab.files);

  /// Takes [layout] as the navigation (#536). The first one read opens
  /// the shell on its start destination ([openOnStart]). A tab it hides
  /// from under the user — the tab on screen when another device hides
  /// it — gives way to [startTab]; a note on screen stays, and its back
  /// lands there. A hidden tab opened on purpose stays.
  void setNavigation(NavigationLayout layout) {
    final first = nav.layout == null;
    final wasShown = nav.shown(nav.tab);
    update(() => nav.place(layout));
    if (first && !nav.requested) return openOnStart();
    if (!wasShown || nav.shown(nav.tab)) return;
    final home = startTab;
    nav.hiddenReturn = home;
    if (!selection.treeVisible) {
      if (!nav.shown(nav.noteFrom)) nav.noteFrom = home;
      return;
    }
    select(home);
  }

  /// A feature was switched (#1109), here or on another device: the
  /// destinations are placed again, a tab whose feature went off gives way
  /// as a hidden one does, and everything that asks the features is built
  /// again.
  void featuresChanged() {
    if (!mounted()) return;
    if (nav.layout case final layout?) return setNavigation(layout);
    update(nav.place);
  }

  /// Opens the shell on the layout's start destination (#706), where a
  /// library opens and where the app comes back to after a restart. A
  /// note already on screen — a widget's, a link's from outside — stays:
  /// a wide window keeps it on Files, a phone's back lands on the start.
  void openOnStart() {
    final start = startTab;
    nav.hiddenReturn = start;
    if (!selection.treeVisible) {
      if (!wide()) nav.noteFrom = start;
      return;
    }
    select(start);
  }

  /// Leaves the hidden tab on screen for the one it was opened from, or
  /// the start destination when that one has been hidden since: as a tap
  /// on it, so the quick note comes back as a note, not as its empty tab.
  void leaveHiddenTab() {
    destinationSelected(
      nav.shown(nav.hiddenReturn) ? nav.hiddenReturn : startTab,
    );
  }

  /// Shows [tab] in [pane] (#712), where it is already open or not; the
  /// tree and dock stay put.
  void showContentTab(ShellTab tab, int pane) {
    // The deck behind is excluded from focus while the page covers it
    // (#1074), which lets go of the editor's keys (#770).
    reviewTab.show(on: false);
    update(() {
      compare.hide();
      nav
        ..showJournalPage()
        ..pin(tab, pane);
      workspace.focus(pane);
      noteFade.closed();
    });
  }

  /// Closes the pinned content tab (#712): the tree keeps the rail.
  void closeContentTab() => update(nav.closeContent);

  /// Closes the page [pane] draws: the place beside the notes, which gives
  /// the pane back, or the pinned content tab.
  void closePageIn(int pane) {
    if (nav.beside == null ||
        !_split ||
        pane != ShellNavigationState.besidePane) {
      return closeContentTab();
    }
    closeBeside();
  }

  /// Opens [place] beside the notes (the rail's menu): its page and its chip
  /// go to the second pane, the window splitting to the right when it is not
  /// split, and the place on screen, its column and the notes stay as they
  /// are. A place already beside is shown again.
  void openBeside(ShellTab place) {
    if (!wide() || !contentTabs.contains(place)) return;
    update(() {
      nav.openBeside(place);
      workspace.controller.update(
        (w) => w.isSplit ? w : w.split(SplitAxis.right).focus(w.focused),
      );
    });
  }

  /// Shows the page beside the notes again, over its pane's notes: a click on
  /// its chip. The place on screen does not change.
  void showBeside() {
    update(nav.showBeside);
    workspace.focus(ShellNavigationState.besidePane);
  }

  /// Lets the place beside the notes go; the second pane goes with it when it
  /// holds no note.
  void closeBeside() {
    update(nav.closeBeside);
    workspace.controller.update((w) => w.withoutEmptyPane());
  }

  /// [pane] is about to show one of its own notes: the page beside the notes
  /// that covers it gives it up.
  void yieldPane(int pane) {
    if (pane == ShellNavigationState.besidePane) update(nav.yieldBeside);
  }

  /// The window crossed from narrow to wide (#770). A phone keeps the
  /// Home and the Todo list as whole destinations, where a wide window
  /// pins them in a pane: the one on screen becomes that pinned tab, or
  /// the panes would show neither it nor the notes.
  void becameWide() {
    final tab = nav.tab;
    if (contentTabs.contains(tab) && nav.contentTab != tab) {
      nav
        ..contentTab = tab
        ..contentPane = workspace.value.focused
        ..pages.add(tab);
    }
    // The page beside the notes comes back with the second pane it left.
    if (nav.beside != null) {
      scheduleMicrotask(() {
        if (!mounted() || nav.beside == null) return;
        workspace.controller.update(
          (w) => w.isSplit ? w : w.split(SplitAxis.right).focus(0),
        );
      });
    }
  }

  /// Closes the full-screen note: returns to the tab it was opened from,
  /// with its tree/body visible (the note stays highlighted). A book read
  /// in full screen (#621) only leaves full screen: Back steps out of it
  /// first.
  void closeNote() {
    if (fullScreen.value != null) {
      fullScreen.value = null;
      return;
    }
    selection.close();
    logNextFrame('shell', 'note close first frame');
  }

  /// A tap on the rail or the bottom bar.
  void destinationSelected(ShellTab tab) {
    const AppLogger(name: 'shell').debug('tap tab: ${tab.name}');
    if (tab == ShellTab.quickNote) {
      unawaited(openQuickNote());
      return;
    }
    // A wide window opens Settings over the note instead of in its place
    // (#202); the phone keeps it as a tab.
    if (tab == ShellTab.settings && wide()) return openSettings();
    // The Journal on one of its entries: its button shows its day page.
    if (tab == ShellTab.journal && wide() && nav.journalEntryOpen) {
      return nav.showJournalPage();
    }
    // Tapping the tab a note was opened from closes the note: the tab is
    // already selected, so nothing else would happen.
    if (tab == nav.tab && !selection.treeVisible) return closeNote();
    select(tab);
  }

  /// Whether the wide window already has [tab]'s body and column mounted, in
  /// the pane that would show it: the switch changes nothing but which of the
  /// mounted ones shows.
  bool _staysMounted(ShellTab tab) {
    if (!nav.visited.contains(tab) || !nav.shown(nav.tab) || !nav.shown(tab)) {
      return false;
    }
    if (!contentTabs.contains(tab)) return true;
    final w = workspace.value;
    // The pane that would show it: where it is beside the notes, else the
    // one with the focus.
    final target = tab == nav.beside
        ? ShellNavigationState.besidePane
        : w.focused;
    return nav.pages.contains(tab) &&
        (!w.isSplit || nav.paneOfPage(tab, split: true) == target);
  }

  /// The switch to a place that is mounted: the same moves as the others,
  /// but outside the shell's `setState`, the tab last — it is what the
  /// layout listens to, and by then everything it reads is in place.
  void _moveToMounted(ShellTab tab) {
    if (contentTabs.contains(tab)) {
      reviewTab.show(on: false);
      compare.hide();
      nav.pin(tab, workspace.value.focused);
    } else {
      selection.showTree();
      if (tab == ShellTab.search || tab == ShellTab.study) {
        selection.showSidebar();
      }
      nav.visit(tab);
    }
    noteFade.closed();
  }

  /// Selects [tab]; a full-screen note closes to its tree (the selected
  /// note stays highlighted).
  void select(ShellTab tab) {
    if (nav.tab == tab) return;
    // The switch is logged so a slow frame in an exported log can be
    // attributed to a tab rather than guessed at: the reported stutter is
    // specific to Search, and until this line existed nothing in the log
    // said when Search was entered.
    const AppLogger(name: 'shell').debug('tab: ${nav.tab.name} -> ${tab.name}');
    // A kept-alive search field would otherwise hold focus (and the
    // keyboard) on the next tab: disposing used to drop it for free.
    FocusManager.instance.primaryFocus?.unfocus();
    // Put it back on the shell so the next accelerator still reaches the
    // bindings (T-PP-10).
    shellFocus.requestFocus();
    // #46 fast path: on the phone, a plain switch (no fullscreen note in the
    // way, the FAB menu closed, the target already mounted) changes nothing
    // the kept-alive bodies read, so it only moves the visible-tab notifier
    // the chrome and the body stack listen to. The bodies keep their
    // instances and Element.update skips their subtrees, instead of a
    // shell-wide rebuild re-running every mounted body's build (12-24 ms of
    // `build` per switch in the device log). A fullscreen note to close, a
    // first mount, or the open FAB all still fall to the full setState.
    // A hidden tab on either side of the switch changes the back key's
    // meaning (#536), which only a rebuild hands the layout.
    final narrow = !wide();
    // A wide window whose place is mounted already moves only the place:
    // what shows or hides listens to it, and nothing is built again.
    if (!narrow && _staysMounted(tab)) {
      _moveToMounted(tab);
    } else if (!narrow && contentTabs.contains(tab)) {
      // Home, Todo and the Journal are content destinations on a wide window
      // (#712): they open as a pinned tab in the focused pane and the tree,
      // the panes and the dock stay, instead of taking a whole slot.
      reviewTab.show(on: false);
      update(() {
        // The page it shows covers the compare tab's: that tab stays on
        // its chip (#906).
        compare.hide();
        nav.pin(tab, workspace.value.focused);
        noteFade.closed();
      });
    } else if (narrow &&
        selection.treeVisible &&
        !fab.expanded &&
        nav.visited.contains(tab) &&
        nav.shown(nav.tab) &&
        nav.shown(tab)) {
      noteFade.closed();
      nav.tab = tab;
    } else {
      update(() {
        nav.visit(tab);
        selection.showTree();
        fab.collapse();
        // A sidebar view has no island of its own: picking Search shows
        // the sidebar island it lives in (#712).
        if (!narrow && (tab == ShellTab.search || tab == ShellTab.study)) {
          selection.showSidebar();
        }
        // Leaving any open note: the tabs show at once (issue #4).
        noteFade.closed();
      });
    }
    // Time-to-visible of the switch itself: the 'tap tab' line above is the
    // input, this is when the first new frame actually painted (with the
    // navigation-bar selection animation the user said lags on Search).
    logNextFrame('shell', 'tab ${tab.name} first frame');
    // #48: the frames after that first one, attributed to this switch. The
    // shared slow-frame log flushes in batches, so a switch could never be
    // told apart from the one before it.
    FrameProbe.watch('shell', 'tab ${tab.name} frames');
    // T-TS-09 marker: brackets the fade so a slow frame can be attributed
    // to the switch itself (before it) or to what settles after it. Only
    // the latest switch reports: a rapid double-tap's stale marker would
    // misattribute the frames.
    final settled = tab;
    unawaited(
      Future<void>.delayed(TabBodyStack.fade + const Duration(milliseconds: 20))
          .then((_) {
            if (mounted() && nav.tab == settled) {
              const AppLogger(name: 'shell')
                  .debug('tab fade settled: ${settled.name}');
            }
          }),
    );
  }
}
