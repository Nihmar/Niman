/// The wide shell's body (issue #100 moved it out of the shell): the left
/// island with the column of the place on screen, the panes' and the dock's,
/// the dividers over the gaps between them, and the dock laid over the note
/// where it has no room. A reader's panel is an island in the dock's place
/// while it shows beside the text.
///
/// What the shell builds once — the columns, the panes, the dock — is built
/// outside the layer that listens to the place, and that layer only decides
/// which of them shows and how wide: moving to another place builds the
/// layer again and not them.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/column_header.dart';
import 'package:niman/src/ui/dock/dock_handle_reach.dart';
import 'package:niman/src/ui/dock/dock_overlay.dart';
import 'package:niman/src/ui/dock/dock_toggles.dart';
import 'package:niman/src/ui/format_panel_presence.dart';
import 'package:niman/src/ui/hidden_slot.dart';
import 'package:niman/src/ui/indexing_notice.dart';
import 'package:niman/src/ui/island.dart';
import 'package:niman/src/ui/kept_builds.dart';
import 'package:niman/src/ui/note_tab_bar.dart';
import 'package:niman/src/ui/place_column.dart';
import 'package:niman/src/ui/place_column_slot.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/reader_contents/reader_column.dart';
import 'package:niman/src/ui/reader_contents/reader_column_panel.dart';
import 'package:niman/src/ui/resize_divider.dart';
import 'package:niman/src/ui/shell_dock.dart';
import 'package:niman/src/ui/shell_editor_settings.dart';
import 'package:niman/src/ui/shell_files_pane.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';
import 'package:niman/src/ui/shell_study.dart';
import 'package:niman/src/ui/shell_tab_rows.dart';
import 'package:niman/src/ui/soft_keyboard_watch.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/sync/sync_status.dart';
import 'package:niman/src/ui/tour/tour_steps.dart';
import 'package:niman/src/ui/tour/tour_targets.dart';
import 'package:niman/src/ui/tree_column.dart';
import 'package:niman/src/ui/tree_overlay.dart';
import 'package:niman/src/ui/tree_shape.dart';

/// The wide body's layout, built from the shell's parts.
final class ShellWideBody {
  /// The body around [files], [tabRows]' row heading the panes where the
  /// window has no title bar of the app's own ([customTitleBar]), and the
  /// [dock]. The rest are what the islands hold and how wide they are.
  new({
    required this.dock,
    required this.files,
    required this.tabRows,
    required this.settings,
    required this.inZen,
    required this.tree,
    required this.dockWidth,
    required this.customTitleBar,
    required this.treeTools,
    required this.nav,
    required this.column,
    required this.searchSlot,
    required this.study,
    required this.placeColumn,
    required this.panes,
    required this.zenPanes,
    required this.treeDivider,
    required this.dockDivider,
    required this.layout,
    required this.inputs,
  });

  /// The right dock and its overlay (#175).
  final ShellDock dock;

  /// The Files pane, in the tree's island.
  final ShellFilesPane files;

  /// The rows of note tabs.
  final ShellTabRows tabRows;

  /// The library's editor settings: the tree's and the dock's widths.
  final ShellEditorSettings Function() settings;

  /// Whether Zen is what is on screen (#69).
  final bool Function() inZen;

  /// Where the tree's island stands, whether it shows, and how the one
  /// lying over the panes closes (#1266).
  final ({TreeShape shape, bool shown, VoidCallback close}) Function() tree;

  /// The dock's width on screen.
  final double Function() dockWidth;

  /// Whether the window has a title bar of the app's own.
  final bool Function() customTitleBar;

  /// The notes column's tools, at the right of its header: the list/grid
  /// pair and the sort control.
  final Widget Function() treeTools;

  /// The places visited, and the place on screen, which the layer around
  /// the islands listens to: a column is built on its place's first visit.
  final ShellNavigationState nav;

  /// The column of the place on screen, null for a place without one.
  final PlaceColumn? Function() column;

  /// The search column, as the left island holds it, under a header
  /// `headerHeight` tall.
  final Widget Function(
    LibrarySession controller, {
    required double headerHeight,
  })
  searchSlot;

  /// The decks and the Study tree.
  final ShellStudy Function() study;

  /// The column of a place with a page of its own (Todo, the Journal, the
  /// Books), under a header `headerHeight` tall; `onPicked` hears a row
  /// pressed.
  final Widget Function(
    PlaceColumn column, {
    required double headerHeight,
    required VoidCallback onPicked,
  })
  placeColumn;

  /// The panes of the wide layout (#23).
  final Widget Function(LibrarySession controller) panes;

  /// Zen's panes: the focused one alone.
  final Widget Function(LibrarySession controller) zenPanes;

  /// The draggable tree/detail divider (T-PP-21).
  final Widget Function({required bool touch}) treeDivider;

  /// The draggable panes/dock divider (#297).
  final Widget Function({required bool touch}) dockDivider;

  /// Told when the column shows or hides, which the layer around the islands
  /// follows without the shell building again.
  final Listenable layout;

  /// What the column of a place is drawn from, besides what it listens to:
  /// while it is equal to what it was, the column is the instance made
  /// before.
  final Object Function(PlaceColumn column) inputs;

  final KeptBuilds _kept = KeptBuilds();

  /// The wide body, to measure the note row against.
  final GlobalKey _wideBodyKey = GlobalKey(debugLabel: 'wide body');

  /// The left island, which moves between its place beside the panes and
  /// its place over them (#1266) with its state: the tree's scroll, the
  /// search's query and results.
  final GlobalKey _treeIslandKey = GlobalKey(debugLabel: 'tree island');

  /// The wide-layout body: the tree pane and the split detail pane, in
  /// [context], the shell's.
  ///
  /// The tree's column has a header with its tools, and an open
  /// note gets a header inside the detail pane carrying its name and the
  /// note controls the window app bar used to hold. Hiding the tree (the
  /// title bar's toggle) gives its width to the detail pane.
  ///
  /// Each of the three is an [Island] on the chrome's base, [Island.gap]
  /// from the window's edges and from each other, with the title bar
  /// sitting on them — no band above (#749); the dividers are the
  /// base between them. The gaps never change while the tree or the dock
  /// comes and goes, so nothing on screen moves but the edge that has to.
  /// Zen drops the base: the note takes the window edge to edge.
  Widget build(BuildContext context, LibrarySession controller) =>
      FormatPanelScope(
        presence: _formatPanels,
        child: SoftKeyboardWatch(
          // The format panel stands in the keyboard's place with the insets
          // gone (#1413): that is still the keyboard being up.
          held: _formatPanels,
          onChanged: (up) {
            _keyboardUp = up;
            _syncWriting();
          },
          // Rebuilt when writing starts or stops, not on each frame of the
          // keyboard's animation.
          child: ListenableBuilder(
            listenable: _writing,
            builder: (context, _) => _body(context, controller),
          ),
        ),
      );

  /// The notes whose format panel is on screen (#1413).
  final FormatPanelPresence _formatPanels = FormatPanelPresence();

  /// Whether a note is being written in (#1266): the keyboard up with the
  /// focus in the panes. A tablet's tree steps aside for it.
  bool get writing => _writing.value;

  /// Told when [writing] changes.
  Listenable get writingChanges => _writing;
  final ValueNotifier<bool> _writing = ValueNotifier(false);
  bool _keyboardUp = false;
  bool _panesFocused = false;

  void _syncWriting() => _writing.value = _keyboardUp && _panesFocused;

  Widget _body(BuildContext context, LibrarySession controller) {
    final zen = inZen();
    final touch = thumbDense(Theme.of(context));
    dock.settle();
    final headerHeight = NoteTabBar.rowHeight(touch: touch);
    // What stays across a change of place, made here once: the shell does
    // not build again for one, so these are the same instances after it.
    final columns = _columns(context, controller, headerHeight);
    final panesBody = zen ? zenPanes(controller) : panes(controller);
    final dockBody = zen || !dock.wouldShow ? null : dock.build(context);
    // A stack always, the overlay or not: the islands below keep their
    // place in the tree, and so their editors their state.
    return ListenableBuilder(
      listenable: Listenable.merge([nav.tabListenable, layout]),
      builder: (context, _) {
        final tree = this.tree();
        return Stack(
          key: _wideBodyKey,
          fit: StackFit.expand,
          children: [
            _wideIslands(
              context,
              zen: zen,
              touch: touch,
              tree: tree,
              columns: columns,
              panesBody: panesBody,
              dockBody: dockBody,
            ),
            // A tablet without the room for the tree beside the note lays it
            // over the panes, from the rail's edge (#1266).
            if (tree.shape == TreeShape.over && !zen)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Island.gap,
                  0,
                  Island.gap,
                  Island.gap,
                ),
                child: TreeOverlay(
                  open: tree.shown,
                  width: settings().treeWidth,
                  onDismiss: tree.close,
                  island: _treeIsland(columns),
                ),
              ),
            // A window without room for the dock beside the note lays it
            // over the note instead, under the title bar and the rail — and
            // under the note's row, whose button stays in reach to shut it
            // again.
            if (dock.overlayShown && !zen)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                top: dock.toggles.rowBottom(
                  within: _wideBodyKey.currentContext?.findRenderObject(),
                ),
                child: DockOverlay(
                  width: settings().dockWidth,
                  onDismiss: dock.closeOverlay,
                  dock: dock.build(context, overlay: true),
                ),
              ),
          ],
        );
      },
    );
  }

  /// The wide body's islands and the dividers over their gaps.
  Widget _wideIslands(
    BuildContext context, {
    required bool zen,
    required bool touch,
    required ({TreeShape shape, bool shown, VoidCallback close}) tree,
    required Map<PlaceColumn, Widget> columns,
    required Widget panesBody,
    required Widget? dockBody,
  }) {
    final docked = tree.shape == TreeShape.beside;
    final beside = docked && tree.shown;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        zen ? 0 : Island.gap,
        0,
        zen ? 0 : Island.gap,
        zen ? 0 : Island.gap,
      ),
      // The dividers' grab strips lie over the row rather than in it: each
      // is wider than the gap it sits in, over the islands' edges either
      // side (#786), and only on top of them does it take the pointer there.
      child: Stack(
        fit: StackFit.expand,
        children: [
          _wideRow(
            context,
            zen: zen,
            treeDocked: docked,
            treeBeside: beside,
            dockHandleReach: dock.shown && !zen && touch
                ? ResizeDivider.touchOverhang
                : 0,
            columns: columns,
            panesBody: panesBody,
            dockBody: dockBody,
          ),
          if (beside && !zen)
            Positioned(
              left:
                  settings().treeWidth -
                  ResizeDivider.overhangFor(touch: touch),
              top: 0,
              bottom: 0,
              child: treeDivider(touch: touch),
            ),
          if (dock.shown && !zen)
            Positioned(
              right: dockWidth() - ResizeDivider.overhangFor(touch: touch),
              top: 0,
              bottom: 0,
              child: dockDivider(touch: touch),
            ),
        ],
      ),
    );
  }

  /// The columns built so far, one per kind of place: the notes' always, the
  /// others on the first visit of a place that has one (the search is not
  /// opened for a library no one searched in).
  Map<PlaceColumn, Widget> _columns(
    BuildContext context,
    LibrarySession controller,
    double headerHeight,
  ) {
    final built = [
      for (final column in PlaceColumn.values)
        if (column == PlaceColumn.notes ||
            nav.visited.any((tab) => placeColumnOf(tab) == column))
          column,
    ];
    _kept.retain(built.toSet());
    return {
      for (final column in built)
        column: column == PlaceColumn.notes
            ? _notesColumn(controller, headerHeight)
            : _kept.keep(column, (
                controller,
                headerHeight,
                inputs(column),
              ), () => _placeColumn(context, column, controller, headerHeight)),
    };
  }

  Widget _placeColumn(
    BuildContext context,
    PlaceColumn column,
    LibrarySession controller,
    double headerHeight,
  ) => switch (column) {
    PlaceColumn.search => searchSlot(controller, headerHeight: headerHeight),
    PlaceColumn.study => Builder(builder: (context) => study().view(context)),
    PlaceColumn.todo ||
    PlaceColumn.journal ||
    PlaceColumn.books ||
    PlaceColumn.projects => placeColumn(
      column,
      headerHeight: headerHeight,
      onPicked: _closeOver,
    ),
    PlaceColumn.notes => throw ArgumentError.value(column, 'column'),
  };

  /// A row picked in a column that lies over the panes closes it.
  void _closeOver() {
    final tree = this.tree();
    if (tree.shape == TreeShape.over) tree.close();
  }

  /// The notes' column: its header with the view and the sort, the tree or
  /// the grid, and the lines at its foot.
  Widget _notesColumn(LibrarySession controller, double headerHeight) =>
      _kept.keep(
        PlaceColumn.notes,
        // The sync is read once, for the strip at the foot: a library whose
        // sync is wired after the column was made still gets it.
        (
          controller,
          headerHeight,
          inputs(PlaceColumn.notes),
          files.treeActive(),
          controller.sync,
        ),
        () => TreeColumn(
          selection: files.selecting,
          headerHeight: headerHeight,
          header: ColumnHeader(
            name: 'tree',
            title: AppStrings.tabFiles,
            height: headerHeight,
            tools: treeTools(),
          ),
          pane: files.pane(controller),
          foot: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IndexingFooterLine(controller: controller),
              if (controller.sync case final sync?)
                SyncProgressStrip(sync: sync),
            ],
          ),
        ),
      );

  /// The left island: the column of the place on screen, the others kept
  /// mounted behind it. Keyed, so it keeps its state where it moves (#1266).
  Widget _treeIsland(Map<PlaceColumn, Widget> columns) {
    final shown = column();
    return KeyedSubtree(
      key: _treeIslandKey,
      child: TourTarget(
        id: TourTargets.column,
        child: Island(
          key: const Key('tree-island'),
          // Every column stays mounted across a change of place (#712): the
          // search keeps its query and results, and the tree its expansion
          // and scroll. The search keeps its layout too — it is the one
          // whose show-layout costs frames (T-TS-10).
          child: Stack(
            fit: StackFit.expand,
            children: [
              for (final MapEntry(key: column, value: body) in columns.entries)
                PlaceColumnSlot(
                  key: ValueKey(column),
                  shown: column == shown,
                  retainLayout: column == PlaceColumn.search,
                  child: body,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// The wide body's row: the islands, [Island.gap] apart, the gaps where
  /// the dividers lie.
  Widget _wideRow(
    BuildContext context, {
    required bool zen,
    required bool treeDocked,
    required bool treeBeside,
    required double dockHandleReach,
    required Map<PlaceColumn, Widget> columns,
    required Widget panesBody,
    required Widget? dockBody,
  }) {
    // The reader's panel standing in the dock's place, when there is one.
    final held = zen ? null : dock.column.held;
    return Row(
      children: [
        // The docked island stays mounted while it is hidden — the column
        // hidden, or a place without one: its scroll, its open folders and
        // the search's query are there when it comes back, and nothing else
        // moves but the width it gives up.
        if (treeDocked && !zen) ...[
          SizedBox(
            width: treeBeside ? settings().treeWidth : 0,
            child: TickerMode(
              enabled: treeBeside,
              child: HiddenSlot(
                hidden: !treeBeside,
                child: _treeIsland(columns),
              ),
            ),
          ),
          SizedBox(width: treeBeside ? ResizeDivider.width : 0),
        ],
        Expanded(
          // Keyed: the tree and the dock come and go on either side of
          // it (Zen takes both at once), and the panes must stay where
          // they are.
          key: const ValueKey('wide-panes'),
          // Hears the focus come into the panes and leave them: with the
          // keyboard up, that is a note being written in (#1266).
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (focused) {
              _panesFocused = focused;
              _syncWriting();
            },
            // One island for the panes, split or not: the split's divider
            // stays a line inside it, as the title bar's tabs divide at
            // that same x — two islands would part the panes by a gap the
            // tabs above them do not have.
            child: Island(
              key: const Key('panes-island'),
              floating: !zen,
              // A thumb's handle for the dock reaches over the panes' edge
              // (#849): the toolbar's format panel button stands clear of it
              // (#1413), the panes keep the width they have.
              child: ReaderColumnScope(
                column: dock.column,
                child: DockHandleReach(
                  reach: dockHandleReach,
                  child: Column(
                    children: [
                      // Without a title bar of the app's own (an Android
                      // tablet, a phone in landscape) the tabs head the panes
                      // instead: the same row, at the same x as the panes
                      // below it.
                      if (!customTitleBar()) ...[
                        SizedBox(
                          key: paneTabRowKey,
                          height: NoteTabBar.rowHeight(
                            touch: thumbDense(Theme.of(context)),
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) => tabRows.row(
                              const SizedBox.shrink(),
                              panesWidth: constraints.maxWidth,
                              chrome: true,
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                      ],
                      Expanded(child: panesBody),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (dock.shown && !zen && dockBody != null) ...[
          const SizedBox(width: ResizeDivider.width),
          TourTarget(
            id: TourTargets.dock,
            child: SizedBox(
              width: dockWidth(),
              child: Island(key: const Key('dock-island'), child: dockBody),
            ),
          ),
        ] else if (held != null) ...[
          const SizedBox(width: ResizeDivider.width),
          ReaderColumnPanel(claim: held),
        ],
      ],
    );
  }
}
