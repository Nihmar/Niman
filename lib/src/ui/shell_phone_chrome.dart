/// The narrow shell's chrome around its tab bodies (issue #100 moved it
/// out of the shell): the app bar of the place, its FAB and the stack that
/// keeps the bodies, and More, mounted. The bar under them is
/// `phone/phone_bottom.dart`'s, one for the places, the pages and the note.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ocr/ocr_queue.dart';
import 'package:niman/src/ui/more/more_host.dart';
import 'package:niman/src/ui/more/more_page.dart';
import 'package:niman/src/ui/new_shell_items.dart';
import 'package:niman/src/ui/ocr/ocr_job_status.dart';
import 'package:niman/src/ui/phone/phone_app_bar_actions.dart';
import 'package:niman/src/ui/phone/phone_bottom.dart';
import 'package:niman/src/ui/phone/phone_navigation.dart';
import 'package:niman/src/ui/shell_fab.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';
import 'package:niman/src/ui/shell_open_notes.dart';
import 'package:niman/src/ui/shell_palette.dart';
import 'package:niman/src/ui/shell_selection.dart';
import 'package:niman/src/ui/shell_sync_actions.dart';
import 'package:niman/src/ui/shell_tab_bodies.dart';
import 'package:niman/src/ui/shell_tab_switch.dart';
import 'package:niman/src/ui/shell_tasks.dart';
import 'package:niman/src/ui/shell_tree_menus.dart';
import 'package:niman/src/ui/shell_workspace.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/tab_body_stack.dart';
import 'package:niman/src/ui/todo_list_buttons.dart';
import 'package:niman/src/ui/tour/tour_steps.dart';
import 'package:niman/src/ui/tour/tour_targets.dart';
import 'package:niman/src/ui/trash.dart';
import 'package:niman/src/ui/tree_selection_bar.dart';
import 'package:niman/src/ui/tree_selection_flow.dart';
import 'package:niman/src/ui/tree_selection_header.dart';

/// The phone's tab chrome, drawn from the shell's tab state.
final class ShellPhoneChrome {
  /// The chrome of [nav]'s tabs, moving through [tabs] and [selection]. Files'
  /// `+` opens [fab]'s menu, whose entries [menus] runs; Todo's adds a task
  /// through [tasks]. [bodies] hold the sort control, Search and the library's
  /// menu; the rest is what the app bars and More carry.
  new({
    required this.nav,
    required this.selection,
    required this.tabs,
    required this.bodies,
    required this.fab,
    required this.menus,
    required this.tasks,
    required this.palette,
    required this.syncActions,
    required this.selecting,
    required this.workspace,
    required this.openNotes,
    required this.features,
    required this.ocrQueue,
  });

  /// The tab on screen and the tabs placed.
  final ShellNavigationState nav;

  /// What is selected: a note open is not the tree on screen.
  final ShellSelection selection;

  /// The moves between destinations.
  final ShellTabSwitch tabs;

  /// The tabs' bodies, the sort control and the library's menu.
  final ShellTabBodies bodies;

  /// The expandable "+" and its menu (T-UI-05).
  final ShellFab fab;

  /// What the "+" menu's entries make.
  final ShellTreeMenus menus;

  /// The tasks, for the Todo tab's app bar and its add button.
  final ShellTasks tasks;

  /// The command palette, Search's bar's way in (#206).
  final ShellPalette palette;

  /// The sync's panel, which More's Sync row opens.
  final ShellSyncActions syncActions;

  /// The touch selection (#1549): while it is on, the bottom holds what the
  /// marked rows can be given, and Files' bar says how many are marked.
  final TreeSelectionFlow selecting;

  /// The notes open: the bar shows their switcher while there are any.
  final ShellWorkspace workspace;

  /// The notes left open and their switcher (#23).
  final ShellOpenNotes openNotes;

  /// The library's features (#1109).
  final Features Function() features;

  /// The recognitions under way, shown above the bodies (#594).
  final OcrQueue? ocrQueue;

  /// Where the phone is among its bar, More and its pages.
  late final PhoneNavigation phone = PhoneNavigation(
    nav: nav,
    selection: selection,
    tabs: tabs,
    features: features,
  );

  /// The narrow shell's place: its app bar over [bodies], in [context], the
  /// shell's. What sits under it is [bottom], in the layout.
  ///
  /// The tab-dependent chrome (title, actions, FAB and the stack's visible
  /// index) rebuilds through a [ListenableBuilder] on the tab and on More, so
  /// a plain switch refreshes it without a shell-wide `setState` (#46).
  /// [bodies] are built once by the caller and reused by identity: the
  /// kept-alive bodies do not depend on the current tab, so a switch keeps
  /// their instances and their subtrees are skipped.
  Widget scaffold(
    BuildContext context, {
    required LibrarySession controller,
    required List<Widget> bodies,
  }) {
    final shellContext = context;
    return ListenableBuilder(
      listenable: Listenable.merge([
        nav.tabListenable,
        phone.more,
        selecting.marks.selectingListenable,
      ]),
      builder: (context, _) {
        final tab = nav.tab;
        final more = phone.more.value;
        // The selection's bar takes the place of the app bar and of the
        // bottom, at their heights, and the FAB leaves: no row moves under a
        // thumb as it starts or ends.
        final picking = selecting.marks.selecting && tab == ShellTab.files;
        final index = more ? ShellTab.values.length : tab.index;
        final children = [
          ...bodies,
          if (phone.moreVisited)
            _morePage(controller)
          else
            const SizedBox.shrink(),
        ];
        final stack = TabBodyStack(
          currentIndex: index,
          retainLayout: <int>{ShellTab.search.index},
          children: children,
        );
        return Scaffold(
          appBar: picking && !more
              ? _selectionAppBar(context)
              : _appBar(shellContext, tab, more: more),
          // Bodies stay mounted once visited (see TabBodyStack): the switch
          // only flips visibility and fades the incoming body in, instead of
          // rebuilding two transparency layers mid-animation. The stack itself
          // stays the direct body child on every tab: wrapping it in anything
          // conditional (like the FAB scrim was) reparents the whole subtree
          // and remounts every body, defeating the keep-alive. Only its
          // currentIndex changes here; [bodies] are the same instances across
          // a switch, so no body re-inflates.
          body: fab.measuring(switch (ocrQueue) {
            final queue? => Column(
              children: [
                OcrJobStatus(queue: queue),
                Expanded(child: stack),
              ],
            ),
            null => stack,
          }),
          floatingActionButton: picking || more ? null : _tabFab(shellContext),
        );
      },
    );
  }

  /// The More page, made when it is first shown.
  Widget _morePage(LibrarySession controller) => MorePage(
    host: MoreHost(
      controller: controller,
      phone: phone,
      libraryMenu: bodies.libraryMenu,
      openSync: (context) =>
          unawaited(syncActions.openPanel(context, controller)),
      openTrash: (context) => unawaited(openTrash(context, controller)),
      decks: () => bodies.study().decksIfRead,
      context: bodies.context,
    ),
  );

  /// What sits under the pages: the bar, or the selection's bar in its place.
  Widget bottom(LibrarySession controller) => PhoneBottom(
    key: const Key('phone-bottom'),
    phone: phone,
    selecting: selecting.marks.selectingListenable,
    selection: () => selecting.bar(TreeSelectionBarShape.phone),
    sync: controller.sync,
  );

  /// The app bar of [tab], or of More: the place's name, Search and the open
  /// notes, then its own control; a page has a back arrow instead and little
  /// else.
  AppBar _appBar(BuildContext context, ShellTab tab, {required bool more}) {
    final page = !more && phone.pageOnScreen;
    return AppBar(
      automaticallyImplyLeading: false,
      // The Shelf's page has its own title row, with its search in it
      // (#1523): the bar is there for the status bar alone, and for the way
      // back of a page.
      toolbarHeight: tab == ShellTab.shelf && !page && !more ? 0 : null,
      leading: page
          ? BackButton(
              key: const Key('hidden-tab-back'),
              onPressed: phone.leavePage,
            )
          : null,
      title: more
          ? Text(AppStrings.tabMore)
          : tab == ShellTab.shelf
          ? null
          : Text(_tabTitle(tab)),
      actions: _actions(context, tab, more: more, page: page),
    );
  }

  List<Widget> _actions(
    BuildContext context,
    ShellTab tab, {
    required bool more,
    required bool page,
  }) {
    // The palette is not the library's search (#206): its own way in, on the
    // bar of the page whose results it used to sit above.
    if (!more && tab == ShellTab.search) {
      return [
        IconButton(
          key: const Key('search-open-palette'),
          tooltip: AppStrings.commandPaletteTitle,
          icon: const Icon(Icons.bolt_outlined),
          onPressed: () => unawaited(palette.open(context)),
        ),
      ];
    }
    if (page) return const [];
    final own = more
        ? null
        : switch (tab) {
            ShellTab.files => bodies.sortToggle(withView: true),
            ShellTab.todo => TodoAppBarActions(
              controller: tasks.todo,
              view: tasks.view,
            ),
            _ => null,
          };
    return [
      PhoneAppBarActions(
        onSearch: bodies.focusSearchField,
        // Leftmost of what comes and goes: the row grows from the left.
        openNotes: workspace.value.tabs.isNotEmpty ? openNotes.button() : null,
        own: own,
      ),
    ];
  }

  /// Files' app bar while the selection is on (#1549): the close button and
  /// the count, in the bar's own place and height.
  AppBar _selectionAppBar(BuildContext context) => AppBar(
    key: const Key('selection-app-bar'),
    backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
    leading: TreeSelectionClose(marks: selecting.marks),
    title: TreeSelectionCount(marks: selecting.marks),
  );

  /// The app bar's title on each tab: the tab's own name, matching the
  /// label under the icon that got you there.
  String _tabTitle(ShellTab tab) => switch (tab) {
    ShellTab.files => AppStrings.tabFiles,
    ShellTab.todo => AppStrings.todoTitle,
    ShellTab.search => AppStrings.tabSearch,
    ShellTab.quickNote => AppStrings.quickNoteTitle,
    ShellTab.settings => AppStrings.tabSettings,
    ShellTab.home => AppStrings.tabHome,
    ShellTab.study => AppStrings.tabStudy,
    ShellTab.shelf => AppStrings.tabShelf,
    ShellTab.journal => AppStrings.paletteGroupJournal,
  };

  /// The current tab's FAB, or null for the tabs that have none.
  ///
  /// Files and Todo both put a `+` in the same corner, so scaling one out
  /// and the next one in reads as a flicker on a button that never moved
  /// (2026-09-08 user feedback). `Scaffold` decides whether to animate by
  /// comparing the old and new FAB's key, so one shared key here is the
  /// whole fix: the slot rebuilds in place between those two tabs and
  /// still animates on the way to a tab that has no FAB, which is right —
  /// there the button really is leaving.
  ///
  /// The inner keys stay as they were: they identify which `+` this is,
  /// to the tests and to `Scaffold`'s hero.
  Widget? _tabFab(BuildContext context) {
    final fab = switch (nav.tab) {
      ShellTab.files => _newItemFab(context),
      ShellTab.todo => _todoAddFab(),
      ShellTab.search ||
      ShellTab.quickNote ||
      ShellTab.settings ||
      ShellTab.home ||
      ShellTab.study ||
      ShellTab.shelf ||
      ShellTab.journal => null,
    };
    if (fab == null) return null;
    return KeyedSubtree(key: const Key('shell-tab-fab'), child: fab);
  }

  /// The Todo tab's add FAB (2026-09-07 user feedback: the app-bar `+`
  /// moved to the standard add position).
  Widget _todoAddFab() {
    return FloatingActionButton(
      key: const Key('todo-add'),
      heroTag: 'todo-add',
      tooltip: AppStrings.todoAddTooltip,
      onPressed: tasks.add,
      child: const Icon(Icons.add),
    );
  }

  /// The expandable "+" FAB (bottom-right, above the bar): reveals New note
  /// / New folder mini FABs; each creates in the library root, whatever the
  /// tree has selected (T-UI-05).
  Widget _newItemFab(BuildContext context) {
    void make(NewShellItem item) => menus.newItemInFiles(context, item);
    return TourTarget(
      id: TourTargets.create,
      child: fab.button(
        onNewNote: () => make(NewShellItem.note),
        onJournalToday: () => make(NewShellItem.journal),
        onNewListNote: () => make(NewShellItem.listNote),
        onNewAudioNote: () => make(NewShellItem.audioNote),
        onNewSlides: () => make(NewShellItem.slides),
        onNewFlashcards: () => make(NewShellItem.flashcards),
        onNewKanban: () => make(NewShellItem.kanban),
        onNewFromTemplate: () => make(NewShellItem.template),
        onNewFolder: () => make(NewShellItem.folder),
        onCaptureWebPage: () => make(NewShellItem.captureWebPage),
        features: features(),
      ),
    );
  }
}
