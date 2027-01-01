/// The narrow shell's chrome around its tab bodies (issue #100 moved it
/// out of the shell): the app bar of the place, its `+`, the stack that
/// keeps the bodies, and the More sheet presented over them. The bar under
/// them is `phone/phone_bottom.dart`'s, one for the places, the pages and
/// the note.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ocr/ocr_queue.dart';
import 'package:niman/src/ui/holidays/holiday_frieze.dart';
import 'package:niman/src/ui/home/home_edit_header.dart';
import 'package:niman/src/ui/more/more_host.dart';
import 'package:niman/src/ui/more/more_sheet_presenter.dart';
import 'package:niman/src/ui/new_sheet/new_fab.dart';
import 'package:niman/src/ui/new_sheet/new_sheet_flow.dart';
import 'package:niman/src/ui/new_sheet/new_sheet_item.dart';
import 'package:niman/src/ui/ocr/ocr_job_status.dart';
import 'package:niman/src/ui/phone/phone_app_bar_actions.dart';
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/phone/phone_bottom.dart';
import 'package:niman/src/ui/phone/phone_navigation.dart';
import 'package:niman/src/ui/search_phone/search_phone_host.dart';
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
  /// The chrome of [nav]'s tabs, moving through [tabs] and [selection]. The
  /// `+` opens the New sheet, whose entries [menus] and [tasks] run. [bodies]
  /// hold the sort control, Search and the library's menu; the rest is what
  /// the app bars and More carry.
  new({
    required this.nav,
    required this.selection,
    required this.tabs,
    required this.bodies,
    required this.menus,
    required this.tasks,
    required this.palette,
    required this.syncActions,
    required this.selecting,
    required this.workspace,
    required this.openNotes,
    required this.features,
    required this.ocrQueue,
  }) {
    bodies.searchPhone = searchPhone;
    bodies.shelf.wayBack = phone.wayBack;
  }

  /// The tab on screen and the tabs placed.
  final ShellNavigationState nav;

  /// What is selected: a note open is not the tree on screen.
  final ShellSelection selection;

  /// The moves between destinations.
  final ShellTabSwitch tabs;

  /// The tabs' bodies, the sort control and the library's menu.
  final ShellTabBodies bodies;

  /// What the New sheet's entries make.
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

  /// What the Search page is lent: the way out of it, and the palette.
  late final SearchPhoneHost searchPhone = SearchPhoneHost(
    onBack: () => phone.leavePage(),
    onPalette: (context) => unawaited(palette.open(context)),
    ranking: palette.ranking,
    run: palette.run,
  );

  /// Where the phone is among its bar, More and its pages.
  late final PhoneNavigation phone = PhoneNavigation(
    nav: nav,
    selection: selection,
    tabs: tabs,
    features: features,
  );

  /// Whether the notes' tree is on screen: its place is, with neither a note
  /// nor the More sheet over it.
  bool get notesTreeInView =>
      nav.tab == ShellTab.files && selection.treeVisible && !phone.more.value;

  /// The narrow shell's place: its app bar over [bodies], in [context], the
  /// shell's, with the More sheet over it while More is up. What sits under
  /// it is [bottom], in the layout.
  ///
  /// The tab-dependent chrome (title, actions, FAB and the stack's visible
  /// index) rebuilds through a [ListenableBuilder] on the tab, so a plain
  /// switch refreshes it without a shell-wide `setState` (#46). [bodies] are
  /// built once by the caller and reused by identity: the kept-alive bodies
  /// do not depend on the current tab, so a switch keeps their instances and
  /// their subtrees are skipped.
  Widget scaffold(
    BuildContext context, {
    required LibrarySession controller,
    required List<Widget> bodies,
  }) {
    final shellContext = context;
    return ListenableBuilder(
      listenable: Listenable.merge([
        nav.tabListenable,
        selecting.marks.selectingListenable,
        selecting.marks.headedListenable,
        this.bodies.homeEditing,
        AppLanguages.revision,
      ]),
      builder: (context, _) {
        final tab = nav.tab;
        // The selection's bar takes the place of the app bar and of the
        // bottom, at their heights, and the FAB leaves: no row moves under a
        // thumb as it starts or ends.
        final picking = selecting.marks.selecting && tab == ShellTab.files;
        // A desktop's own marks, in a narrow window, have the bar at the top
        // alone.
        final headed = selecting.marks.headed && tab == ShellTab.files;
        // Over a tile's corner, the FAB would take the drag that sizes it.
        final sizing = this.bodies.homeEditing.value && tab == ShellTab.home;
        final stack = TabBodyStack(
          currentIndex: tab.index,
          retainLayout: <int>{ShellTab.search.index},
          children: bodies,
        );
        return MoreSheetPresenter(
          phone: phone,
          host: _moreHost(controller),
          child: Scaffold(
            appBar: headed
                ? _selectionAppBar(context)
                : _appBar(shellContext, tab),
            // Bodies stay mounted once visited (see TabBodyStack): the switch
            // only flips visibility and fades the incoming body in, instead of
            // rebuilding two transparency layers mid-animation. The stack
            // itself stays the direct body child on every tab: wrapping it in
            // anything
            // conditional (like the FAB scrim was) reparents the whole subtree
            // and remounts every body, defeating the keep-alive. Only its
            // currentIndex changes here; [bodies] are the same instances across
            // a switch, so no body re-inflates.
            body: switch (ocrQueue) {
              final queue? => Column(
                children: [
                  OcrJobStatus(queue: queue),
                  Expanded(child: stack),
                ],
              ),
              null => stack,
            },
            floatingActionButton: picking || sizing
                ? null
                : _tabFab(shellContext),
          ),
        );
      },
    );
  }

  /// The shell's side of the More sheet.
  MoreHost _moreHost(LibrarySession controller) => MoreHost(
    controller: controller,
    phone: phone,
    libraryMenu: bodies.libraryMenu,
    openSyncPanel: (context) =>
        unawaited(syncActions.openPanel(context, controller)),
    openTrash: (context) => unawaited(openTrash(context, controller)),
    openAttachments: () => unawaited(bodies.attachments.openManager()),
    decks: () => bodies.study().decksIfRead,
    context: bodies.context,
  );

  /// What sits under the pages: the bar, or the selection's bar in its place.
  Widget bottom(LibrarySession controller) => PhoneBottom(
    key: const Key('phone-bottom'),
    phone: phone,
    selecting: selecting.marks.selectingListenable,
    selection: () => selecting.bar(TreeSelectionBarShape.phone),
    sync: controller.sync,
  );

  /// The app bar of [tab]: the place's name, Search and the open notes, then
  /// its own control; a page has a back arrow instead and little else.
  AppBar _appBar(BuildContext context, ShellTab tab) {
    final page = phone.pageOnScreen;
    // Two pages draw their own top: the Shelf's has its title row, with its
    // search and, as a page, its way back in it (#1523), and Search's is the
    // search bar. The bar is there for the status bar alone.
    final bare = tab == ShellTab.shelf || tab == ShellTab.search;
    return AppBar(
      // One per place: the bar remembers that the list under it is scrolled,
      // which says nothing of the next place's list.
      key: ValueKey(tab),
      automaticallyImplyLeading: false,
      toolbarHeight: bare ? 0 : PhoneBarView.appBarHeightOf(context),
      leading: page && !bare
          ? BackButton(
              key: const Key('hidden-tab-back'),
              onPressed: phone.leavePage,
            )
          : null,
      title: switch (tab) {
        ShellTab.shelf || ShellTab.search => null,
        ShellTab.home => HolidayBarTitle(
          title: _tabTitle(tab),
          height: PhoneBarView.appBarHeightOf(context) ?? kToolbarHeight,
        ),
        _ => Text(_tabTitle(tab)),
      },
      actions: _actions(context, tab, page: page),
    );
  }

  List<Widget> _actions(
    BuildContext context,
    ShellTab tab, {
    required bool page,
  }) {
    if (page) return const [];
    final own = switch (tab) {
      ShellTab.files => bodies.sortToggle(withView: true),
      ShellTab.todo => TodoAppBarActions(
        controller: tasks.todo,
        view: tasks.view,
      ),
      ShellTab.home => HomeEditButton(
        editing: bodies.homeEditing.value,
        onEdit: (on) => bodies.homeEditing.value = on,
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

  /// Files' app bar while rows are marked (#1549): the close button and
  /// the count, in the bar's own place and height.
  AppBar _selectionAppBar(BuildContext context) => AppBar(
    key: const Key('selection-app-bar'),
    backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
    leading: TreeSelectionClose(marks: selecting.marks),
    title: TreeSelectionCount(marks: selecting.marks),
    actions: [selecting.folderButton()],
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
    ShellTab.statistics => AppStrings.studyStatsTitle,
    ShellTab.projects => AppStrings.featureNameProjects,
  };

  /// What the `+` does: opens the New sheet, or makes a place's own thing.
  late final NewSheetFlow _new = NewSheetFlow(
    menus: menus,
    tasks: tasks,
    bodies: bodies,
    features: features,
  );

  /// The `+` of the four places, or null on a page.
  ///
  /// One widget under one key on every place that has it: the Scaffold
  /// animates a button in or out by comparing keys, so a move from Notes to
  /// the tasks changes it in place and nothing flickers on a button that never
  /// moved, and the animation is kept for the way to a page, where the button
  /// really leaves.
  Widget? _tabFab(BuildContext context) {
    final tab = nav.tab;
    if (!{
          ShellTab.home,
          ShellTab.files,
          ShellTab.todo,
          ShellTab.journal,
        }.contains(tab) ||
        phone.pageOnScreen) {
      return null;
    }
    final own = _new.ownOf(tab);
    void sheet() => unawaited(_new.open(context));
    void make() => unawaited(_new.make(context, own));
    // In Todo the + is for a task, and the sheet is the long press; the other
    // places open the sheet, and make their own thing held.
    final ownFirst = own == NewSheetItem.task;
    return KeyedSubtree(
      key: const Key('shell-tab-fab'),
      child: TourTarget(
        id: TourTargets.create,
        child: NewFab(
          onTap: ownFirst ? make : sheet,
          label: ownFirst ? _new.labelOf(own) : AppStrings.newItemTooltip,
          onHold: ownFirst ? sheet : make,
          holdLabel: ownFirst ? AppStrings.newItemTooltip : _new.labelOf(own),
        ),
      ),
    );
  }
}
