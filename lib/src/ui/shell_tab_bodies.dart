import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/core/settings/library_settings.dart';
import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/library/new_item_folder.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/reading/incognito_reading.dart';
import 'package:niman/src/search/task_events.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/todo/reminders.dart';
import 'package:niman/src/transcription/transcription_models.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/attachments/attachments_host.dart';
import 'package:niman/src/ui/attachments/attachments_merge.dart';
import 'package:niman/src/ui/capture/capture_flow.dart';
import 'package:niman/src/ui/export_seams.dart';
import 'package:niman/src/ui/home/action_runner.dart';
import 'package:niman/src/ui/home/home_host.dart';
import 'package:niman/src/ui/home/home_note_action.dart';
import 'package:niman/src/ui/home/home_screen.dart';
import 'package:niman/src/ui/journal/journal_flow.dart';
import 'package:niman/src/ui/kept_builds.dart';
import 'package:niman/src/ui/new_shell_items.dart';
import 'package:niman/src/ui/note_menu_source.dart';
import 'package:niman/src/ui/place_column.dart';
import 'package:niman/src/ui/quick_note_tab.dart';
import 'package:niman/src/ui/search_phone/search_phone_host.dart';
import 'package:niman/src/ui/search_request.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_host.dart';
import 'package:niman/src/ui/settings_tab.dart';
import 'package:niman/src/ui/shelf/book/shelf_book_host.dart';
import 'package:niman/src/ui/shelf/download_notices.dart';
import 'package:niman/src/ui/shell_empty_library.dart';
import 'package:niman/src/ui/shell_files_pane.dart';
import 'package:niman/src/ui/shell_journal_ui.dart';
import 'package:niman/src/ui/shell_library_menu.dart';
import 'package:niman/src/ui/shell_marked_actions.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';
import 'package:niman/src/ui/shell_page_back.dart';
import 'package:niman/src/ui/shell_phone_chrome.dart';
import 'package:niman/src/ui/shell_place_menu.dart';
import 'package:niman/src/ui/shell_projects.dart';
import 'package:niman/src/ui/shell_quick_note.dart';
import 'package:niman/src/ui/shell_search_slot.dart';
import 'package:niman/src/ui/shell_selection.dart';
import 'package:niman/src/ui/shell_settings.dart';
import 'package:niman/src/ui/shell_shelf.dart';
import 'package:niman/src/ui/shell_study.dart';
import 'package:niman/src/ui/shell_sync_actions.dart';
import 'package:niman/src/ui/shell_tab_switch.dart';
import 'package:niman/src/ui/shell_tasks.dart';
import 'package:niman/src/ui/shell_template_flow.dart';
import 'package:niman/src/ui/shell_tree_menus.dart';
import 'package:niman/src/ui/shell_windows.dart';
import 'package:niman/src/ui/shell_workspace.dart';
import 'package:niman/src/ui/statistics/statistics_view.dart';
import 'package:niman/src/ui/todo_column/todo_column.dart';
import 'package:niman/src/ui/todo_tab.dart';
import 'package:niman/src/ui/trash.dart';
import 'package:niman/src/ui/tree_sort_toggle.dart';
import 'package:niman/src/ui/tree_view_toggle.dart';
import 'package:niman/src/ui/unsaved_notes.dart';
import 'package:niman/src/workspace/workspace.dart';

/// The tabs' bodies (#1256): Files, Todo, Search, the quick note's
/// chooser, Home, Study, the Shelf, the Statistics and Settings, each made on
/// its first visit and kept; the library's menu and the column's tools; and
/// what Home and Search ask of the shell — a search shown, a hit stepped, an
/// event or a task opened, Settings opened where it points.
final class ShellTabBodies {
  /// The bodies of [controller]'s tabs.
  new({
    required this.controller,
    required this.nav,
    required this.tabs,
    required this.selection,
    required this.workspace,
    required this.settings,
    required this.tasks,
    required this.files,
    required this.quickNote,
    required this.newItemRule,
    required this.study,
    required this.inputs,
    required this.journalFlow,
    required this.journalUi,
    required this.templateFlow,
    required this.captureFlow,
    required this.treeMenus,
    required this.marked,
    required this.seams,
    required this.syncActions,
    required this.windows,
    required this.host,
    required this.unsaved,
    required this.reminders,
    required this.spellCheck,
    required this.transcription,
    required this.ocr,
    required this.openSearchNote,
    required this.openSearchHit,
    required this.showNote,
    required this.openTodo,
    required this.revealInTree,
    required this.noteMenu,
    required this.setTreeView,
    required this.commands,
    required this.importFolder,
    required this.importNotion,
    required this.openPlace,
    required this.roomBeside,
    required this.refreshLayout,
    required this.wide,
    required this.context,
    required this.update,
    required this.mounted,
  }) {
    // Listening from the start: a download goes on when the Shelf is out of
    // sight, and its failure is said wherever the user is.
    _downloadNotices = DownloadNotices(
      session: controller,
      context: context,
      mounted: mounted,
    );
    // The folder menus ask the tab that holds Search to search in a folder.
    treeMenus
      ..searchInFolder = searchInFolder
      ..projects = projects
      ..readIncognito = _readIncognito
      ..openQuickNote = () => unawaited(quickNote.openFromTile());
  }

  /// The open library.
  final LibrarySession controller;

  /// Where the shell is: the tab on screen, the ones visited.
  final ShellNavigationState nav;

  /// The moves between destinations.
  final ShellTabSwitch tabs;

  /// What is selected, and the sidebar a search shows in.
  final ShellSelection selection;

  /// The panes, which a hit opens in.
  final ShellWorkspace workspace;

  /// The library's settings: the column, the journal's clock, the tree's view.
  final ShellSettings settings;

  /// The tasks and the calendar.
  final ShellTasks tasks;

  /// The Files pane.
  final ShellFilesPane files;

  /// The quick note's chooser.
  final ShellQuickNote quickNote;

  /// Where new notes go.
  final NewItemRule newItemRule;

  /// The decks and the Study tree (#533).
  final ShellStudy Function() study;

  /// What a tab's body is drawn from besides what it listens to itself.
  final Object Function(ShellTab tab) inputs;

  final KeptBuilds _kept = KeptBuilds();

  /// Opens and makes journal entries (#7).
  final JournalFlow journalFlow;

  /// The journal's calendar.
  final ShellJournalUi Function() journalUi;

  /// New notes from templates, a Home action's.
  final ShellTemplateFlow templateFlow;

  /// Web pages captured as notes, a Home action's.
  final CaptureFlow captureFlow;

  /// The tree's menus: the rail's New runs its create flow.
  final ShellTreeMenus treeMenus;

  /// What is done to several files together: the Books delete through it.
  final ShellMarkedActions marked;

  /// The system's dialogs a copy of a book is saved through.
  final ExportSeams seams;

  /// The sync's panel and run, which the library's menu opens.
  final ShellSyncActions syncActions;

  /// The floating Settings window.
  final ShellWindows windows;

  /// What Settings → Features asks of the shell.
  final SettingsHost host;

  /// The notes with unsaved edits.
  final UnsavedTracker unsaved;

  /// The tasks' reminders.
  final ReminderService reminders;

  /// The editor's spelling, which Settings sets.
  final EditorSpellCheck spellCheck;

  /// The transcription models, which Settings manages.
  final TranscriptionModels? transcription;

  /// The OCR engine, which Settings manages.
  final OcrInstallation? ocr;

  /// Opens a note the way a search result opens.
  final void Function(String path) openSearchNote;

  /// Opens a search result at the words it matched.
  final void Function(String path, List<String> terms, [String? anchor])
  openSearchHit;

  /// Shows a note, the caret at an offset when there is one.
  /// `anchor` is a place of a book or a PDF, and `followsLink` goes there
  /// even when it was the last one gone to.
  final void Function(
    String path, {
    int? caret,
    String? anchor,
    bool followsLink,
  })
  showNote;

  /// Shows the todo list.
  final VoidCallback openTodo;

  /// Shows a note as the tree's selected row.
  final void Function(String path) revealInTree;

  /// The note actions a search hit's menu shares with the tree row's (#1454).
  final NoteMenuSource noteMenu;

  /// Switches the Files pane between the tree and the grid.
  final Future<void> Function(TreeView view) setTreeView;

  /// The commands that can run here and now, which the library menu's
  /// conversions are.
  final Map<AppCommand, VoidCallback> Function() commands;

  /// Picks a folder from outside the library and imports it.
  final Future<void> Function(BuildContext context) importFolder;

  /// Picks a Notion export and imports it.
  final Future<void> Function(BuildContext context) importNotion;

  /// What a tap on a place's rail item does.
  final void Function(ShellTab tab) openPlace;

  /// Whether the window has room for a place beside the notes.
  final bool Function() roomBeside;

  /// Reads the navigation layout again and places it.
  final Future<void> Function() refreshLayout;

  /// Whether the shell is the wide one.
  final bool Function() wide;

  /// Where the screens and the snack bars open.
  final BuildContext Function() context;

  /// The shell's `setState`.
  final void Function(VoidCallback change) update;

  /// Says the downloads that failed (#1521).
  late final DownloadNotices _downloadNotices;

  /// Whether the shell is still up.
  final bool Function() mounted;

  /// All five tab bodies, in tab order: each mounts on its first visit and
  /// stays mounted() (query, results, and scroll survive a switch), while the
  /// fade only covers the incoming body — no cross-fade of two transparency
  /// layers, and no re-inflate mid-animation.
  ///
  /// Built once per shell build and handed to [ShellPhoneChrome.scaffold]
  /// by identity, so a plain tab switch reuses the instances instead of
  /// rebuilding every body (#46). Only the search slot retains layout
  /// while hidden (T-TS-10): it is the one whose show-layout costs frames;
  /// the plain lists relayout cheaply.
  List<Widget> children(LibrarySession controller) => [
    for (final tab in ShellTab.values)
      _kept.keep(
        tab,
        _drawnFrom(tab, controller),
        () => bodyFor(tab, controller),
      ),
  ];

  /// What [tab]'s body is drawn from: nothing until its first visit, which
  /// builds a placeholder.
  Object? _drawnFrom(ShellTab tab, LibrarySession controller) =>
      nav.visited.contains(tab)
      ? (controller, wide(), inputs(tab), _own(tab))
      : null;

  /// What a tab's body reads at build besides [inputs]: its pane's view, the
  /// quick note's chooser, where Settings opens.
  Object? _own(ShellTab tab) => switch (tab) {
    ShellTab.files => (
      settings.editor.treeView,
      settings.editor.treeSort,
      settings.editor.treeBoxes,
      files.treeActive(),
    ),
    ShellTab.quickNote => quickNote.choosing,
    ShellTab.settings => _settingsTarget,
    _ => null,
  };

  /// Opens the book at [path] and reads it in incognito from there.
  void _readIncognito(String path) {
    openSearchNote(path);
    if (controller.root case final root?) {
      IncognitoReading.shared.start((root: root, key: path));
    }
  }

  /// The Books: the Shelf's state, and the page and the column drawn from it.
  late final ShellShelf shelf = ShellShelf(
    session: controller,
    openFile: openSearchNote,
    host: ShelfBookHost(
      readIncognito: _readIncognito,
      openPlace: (path, fragment) =>
          showNote(path, anchor: fragment, followsLink: true),
      unsaved: unsaved,
      delete: (context, paths) => paths.length == 1
          ? treeMenus.rows.delete(context, paths.single)
          : marked.delete(context, paths),
      keepOne: (context, group, kept) =>
          AttachmentsMerge.ofBooks(rows: treeMenus.rows)
              .run(context, group, kept),
      saveFile: seams.saveExportFile,
      pickFolder: seams.pickExportFolder,
    ),
    context: context,
    mounted: mounted,
  );

  /// The projects, and what is drawn from them (#1590).
  late final ShellProjects projects = ShellProjects(
    session: controller,
    templates: templateFlow,
    workspace: workspace,
    openFile: openSearchNote,
    saveOpen: unsaved.saveAll,
    onWritten: () => unsaved.notifyDiskChanged(const {}),
    tasks: () =>
        controller.librarySettings.features.value.isOn(LibraryFeature.todo)
        ? tasks.notes
        : null,
    convert: (context, path) =>
        treeMenus.convert.convertPicks(context, [(path: path, isDir: false)]),
    context: context,
    mounted: mounted,
  );

  /// Offers Back to the page on screen, the one beside the notes too; true
  /// when it closed something.
  bool tabTakesBack() {
    if (homeEditing.value && tabs.pageOn(ShellTab.home)) {
      homeEditing.value = false;
      return true;
    }
    return tabs.pageOn(ShellTab.shelf) && shelf.takeBack();
  }

  /// What Back asks of the page on screen before the notes' history steps.
  late final ShellPageBack pageBack = ShellPageBack(
    nav: nav,
    tabs: tabs,
    workspace: workspace,
    shelf: shelf,
  );

  /// Whether the Home is being edited: Back ends that before anything else,
  /// and the phone's `+` leaves the corners to the tiles.
  final ValueNotifier<bool> homeEditing = ValueNotifier(false);

  /// The body for [tab], or a placeholder until its first visit (lazy so
  /// opening a library does not inflate all five tabs up front).
  Widget bodyFor(ShellTab tab, LibrarySession controller) {
    if (!nav.visited.contains(tab)) return const SizedBox.shrink();
    return switch (tab) {
      ShellTab.files => files.pane(controller),
      ShellTab.todo => TodoTab(
        controller: tasks.todo,
        view: tasks.view,
        reminders: reminders,
        onAddTask: tasks.add,
        column: settings.editor.noteColumn,
        links: tasks.todoLinks,
      ),
      ShellTab.search => searchSlot(
        controller,
        phone: wide() ? null : searchPhone,
      ),
      // Empty unless the shell actually sent the user here to choose: an
      // open quick note leaves this body painted under the opening note.
      ShellTab.quickNote =>
        quickNote.choosing
            ? QuickNoteTab(
                controller: controller,
                newItemRule: newItemRule,
                onOpen: quickNote.open,
              )
            : const SizedBox.shrink(),
      ShellTab.home => HomeScreen(
        host: _homeHost(controller),
        tab: nav.tabListenable,
        isShown: () => tabs.pageOn(ShellTab.home),
        editing: homeEditing,
      ),
      // A wide window has the Journal's day page, beside its column.
      ShellTab.journal when wide() => journalUi().page(context()),
      ShellTab.journal => journalUi().browser(
        context(),
        large: true,
        shared: true,
      ),
      ShellTab.study => study().view(context()),
      ShellTab.shelf => shelf.page(),
      ShellTab.projects => projects.page(),
      ShellTab.statistics => StatisticsView(
        session: controller,
        tab: nav.tabListenable,
        isShown: () => tabs.pageOn(ShellTab.statistics),
      ),
      ShellTab.settings => SettingsTab(
        // A palette pick opens the tab where it points, once (#229).
        key: ValueKey(_settingsTarget),
        controller: controller,
        // The phone's settings switch and close the library themselves:
        // they save the open notes first (#351).
        unsaved: unsaved,
        spellCheck: spellCheck,
        transcription: transcription,
        ocr: ocr,
        target: _settingsTarget,
        host: host,
      ),
    };
  }

  /// The Search tab's body; the slot owns which of the two shows
  /// (issue #100 moved it into [SearchSlot]).
  Widget searchSlot(
    LibrarySession controller, {
    bool tree = false,
    ({double headerHeight, VoidCallback onClose})? column,
    SearchPhoneHost? phone,
  }) {
    return SearchSlot(
      column: column,
      phone: phone,
      controller: controller,
      unsavedTracker: unsaved,
      onOpenNote: openSearchNote,
      onOpenHit: openSearchHit,
      requests: _searchRequests,
      commands: _searchCommands,
      tree: tree,
      taskEvents: tasks.events,
      onOpenTaskEvent: openTaskEvent,
      eventTimesClock: settings.journal.clockTimes,
      // Tabs, panes and the tree beside the list are a wide window's.
      noteMenu: noteMenu,
      hitOpens: wide()
          ? (
              newTab: (path) => workspace.show(path, newTab: true),
              beside: (path) => workspace.openBeside(path, SplitAxis.right),
              reveal: revealInTree,
            )
          : null,
    );
  }

  /// The Search column of a wide window, [headerHeight] tall at its head,
  /// whose ✕ gives the left island back to the place it covered.
  Widget searchColumn(
    LibrarySession controller, {
    required double headerHeight,
  }) => searchSlot(
    controller,
    tree: true,
    column: (headerHeight: headerHeight, onClose: tabs.closeSearch),
  );

  /// What the phone's chrome lends the Search page: its app bar's tools and
  /// the palette's commands. Set by the chrome, which is the phone's alone.
  SearchPhoneHost? searchPhone;

  /// What the shell asks Search to do besides showing (#712): the field's
  /// focus and the step through the hits.
  final SearchCommands _searchCommands = SearchCommands();

  /// Steps the sidebar's hits (#712), the way `F4` / `Shift+F4` do.
  void stepSearchHits(int direction) {
    // Nothing to step: the sidebar keeps the last results, but only while
    // it is the one showing.
    if (nav.tab != ShellTab.search || !nav.visited.contains(ShellTab.search)) {
      return;
    }
    _searchCommands.stepBy(direction);
  }

  /// Puts the cursor in the search field (`Ctrl+Shift+F`, #712), showing
  /// the sidebar first on a wide window.
  void focusSearchField() {
    tabs.select(ShellTab.search);
    if (wide()) selection.showSidebar();
    // The screen may mount in this frame: ask once it has.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted()) _searchCommands.focus();
    });
  }

  /// Shows the Search column on [text], typed into its box, which takes the
  /// keyboard: the palette's last row, and what its Search page does on a
  /// phone.
  void showSearchFor(String text) {
    _showSearch(SearchRequest.forText(text, focus: true));
    if (wide()) selection.showSidebar();
  }

  /// Makes the note called [name], as the palette's **New note** does.
  Future<void> createNoteNamed(String name) =>
      treeMenus.rows.creates.createNoteNamed(name);

  /// Shows Search with the `in:` of [folder] typed in and the caret after
  /// it (#1462): a folder menu's *Search in this folder*. A wide window
  /// shows the sidebar the search lives in.
  void searchInFolder(String folder) {
    _showSearch(SearchRequest.inFolder(folder));
    if (wide()) selection.showSidebar();
  }

  /// What the Home asks Search to show (#535).
  final ValueNotifier<SearchRequest?> _searchRequests = ValueNotifier(null);

  /// Shows Search with [request]: a query typed in, or a tag's notes.
  void _showSearch(SearchRequest request) {
    _searchRequests.value = request;
    tabs.select(ShellTab.search);
  }

  /// The Home's way into the shell (#535). A note opens the way a search
  /// result does: over the tab on a phone, in the panes on a wide window.
  HomeHost _homeHost(LibrarySession controller) => HomeHost(
    controller: controller,
    todo: tasks.todo,
    calendar: tasks.calendar,
    journal: journalFlow,
    clockEventTimes: () => settings.journal.clockTimes,
    openEvent: openCalendarEvent,
    openJournal: () => journalUi().showCalendar(),
    openNote: openSearchNote,
    openSearch: (query) => _showSearch(SearchRequest.forText(query)),
    openTag: (tag) => _showSearch(SearchRequest.forTag(tag)),
    openTodo: openTodo,
    runAction: (action) => unawaited(
      homeActions.run(
        context(),
        action.under(controller.librarySettings.features.value),
      ),
    ),
    decks: () => study().decks,
    study: (paths, title) => study().studyPaths(context(), paths, title),
    openStatistics: () => tabs.select(ShellTab.statistics),
  );

  /// Runs the Home's actions through the shell's own flows (#535).
  late final HomeActionRunner homeActions = HomeActionRunner(
    newNote: (context, action) => makeHomeNote(
      context,
      action,
      controller: controller,
      templates: templateFlow,
    ),
    addTask: _addHomeTask,
    openNote: openSearchNote,
    openJournal: journalFlow.openToday,
    capture: (context, action) =>
        captureFlow.capture(context, folder: action.folder),
    missing: controller.tree.missingPaths,
    tell: (message) =>
        ScaffoldMessenger.of(context())
            .showSnackBar(SnackBar(content: Text(message))),
  );

  /// Adds a task from a Home action: its project and context are written
  /// in, the caret before them.
  Future<void> _addHomeTask(HomeAction action) => tasks.add(
    text: [
      '',
      if (action.project case final project? when project.isNotEmpty)
        '+$project',
      if (action.context case final where? when where.isNotEmpty) '@$where',
    ].join(' '),
  );

  /// Opens the event's line in `calendar.txt` (#730), the caret at the
  /// line's start: the desktop's tap on an event (a phone's sheet, with
  /// Edit and Delete, comes with the writing phase).
  void openCalendarEvent(CalendarEntryEvent event) {
    showNote(calendarFileName, caret: tasks.calendarOffsetOf(event.lineIndex));
  }

  /// Opens a row of Search's tasks-and-events group (#730): a task is the
  /// task list's, an event or a goal is its line in `calendar.txt`.
  void openTaskEvent(TaskEventHit hit) {
    switch (hit.kind) {
      case TaskEventKind.task:
        openTodo();
      case TaskEventKind.event:
        openCalendarEvent(hit.event!);
      case TaskEventKind.goal:
        showNote(
          calendarFileName,
          caret: tasks.calendarOffsetOf(hit.lineIndex),
        );
    }
  }

  /// Opens the settings at [target] (#229): the floating window on a
  /// wide one, the Settings tab on a phone.
  void openSettingsAt(SettingsTarget target) {
    if (wide()) {
      unawaited(windows.openSettings(context(), target: target));
      return;
    }
    update(() => _settingsTarget = target);
    tabs.destinationSelected(ShellTab.settings);
  }

  /// Where the Settings tab opens next, once (#229).
  SettingsTarget? _settingsTarget;

  /// The attachment manager (#1580).
  late final AttachmentsHost attachments = AttachmentsHost(
    session: controller,
    marked: marked,
    show: showNote,
    context: context,
    showWindow: windows.show,
  );

  /// The library's menu on the wide rail, and what the rail's own items do
  ///
  late final ShellLibraryMenu libraryMenu = ShellLibraryMenu(
    controller: controller,
    unsaved: unsaved,
    windows: windows,
    syncActions: syncActions,
    commands: commands,
    importFolder: importFolder,
    newItem: treeMenus.newItemInFiles,
    openTrash: (session) => unawaited(openTrash(context(), session)),
    placeMenu: placeMenu.open,
    context: context,
    mounted: mounted,
  );

  /// The invitation of an empty library: its first note is the tree's **New
  /// note** at the root, its imports the library menu's.
  late final ShellEmptyLibrary emptyLibrary = ShellEmptyLibrary(
    controller: controller,
    write: (context) async =>
        treeMenus.newItemInFiles(context, NewShellItem.note),
    importFolder: importFolder,
    importNotion: importNotion,
    context: context,
  );

  /// The menu of a place on the rail.
  late final ShellPlaceMenu placeMenu = ShellPlaceMenu(
    controller: controller,
    nav: nav,
    tabs: tabs,
    openPlace: openPlace,
    room: roomBeside,
    refresh: refreshLayout,
    mounted: mounted,
  );

  /// The column of [column], a place with a page of its own, under a header
  /// [headerHeight] tall; [onPicked] hears a row pressed. The Todo's has its
  /// due ranges and its tokens, setting the list's filter; the Books' their
  /// read states and catalogs, the Journal's its month and latest entries.
  Widget placeColumn(
    PlaceColumn column, {
    required double headerHeight,
    required VoidCallback onPicked,
  }) => switch (column) {
    PlaceColumn.todo => TodoColumn(
      controller: tasks.todo,
      view: tasks.view,
      headerHeight: headerHeight,
      onPicked: onPicked,
    ),
    PlaceColumn.books => shelf.column(
      headerHeight: headerHeight,
      onPicked: onPicked,
    ),
    PlaceColumn.projects => projects.column(
      headerHeight: headerHeight,
      onPicked: onPicked,
    ),
    PlaceColumn.journal => journalUi().column(
      context(),
      headerHeight: headerHeight,
      onPicked: onPicked,
    ),
    PlaceColumn.notes ||
    PlaceColumn.search ||
    PlaceColumn.study => throw ArgumentError.value(column, 'column'),
  };

  /// The notes column's tools, at the right of its header: the list/grid
  /// pair and the sort control — what is left of the footer the column had
  /// (T-PP-22) now that the rail has New, the sync and the trash.
  Widget treeTools() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      TreeViewToggle(
        view: settings.editor.treeView,
        onView: (view) => unawaited(setTreeView(view)),
      ),
      sortToggle(),
    ],
  );

  /// The tree's sort control (T-UI-03, #726): the mockup's `unfold_more`
  /// chevrons open the menu of orders, the icon saying the direction.
  ///
  /// [withView] adds the List | Grid choices at the top of the same menu:
  /// the phone's app bar has no room for the pair beside the chevron, so
  /// the switch rides in the menu there (#727).
  Widget sortToggle({bool withView = false}) {
    return TreeSortToggle(
      sort: settings.editor.treeSort,
      onSort: (sort) => unawaited(settings.setTreeSort(sort)),
      view: withView ? settings.editor.treeView : null,
      onView: withView ? (view) => unawaited(setTreeView(view)) : null,
    );
  }

  /// Lets go of what Search was asked, and of what the Journal's views share.
  void dispose() {
    journalUi().dispose();
    shelf.dispose();
    projects.dispose();
    _downloadNotices.dispose();
    _searchRequests.dispose();
    _searchCommands.dispose();
  }
}
