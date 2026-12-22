/// The shell's two layouts (issue #100, split out of `shell.dart`): the
/// phone, where a note opens full-screen over the tabs, and the wide
/// window, where the rail, the tree and the note share the screen.
///
/// The shell's `State` still owns the state and the flows; what it hands
/// over is [ShellLayoutProps] — one explicit, immutable argument saying
/// what to draw and what to call. That is deliberately a long list rather
/// than a short one hiding a reference back to the shell: a layout that
/// could reach into the shell would go on reaching, and the split would
/// buy nothing. The list is the honest size of the coupling, now visible
/// in one place instead of spread over three hundred lines of builder.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/marquee_text.dart';
import 'package:niman/src/ui/palette/palette_swipe.dart';
import 'package:niman/src/ui/phone/phone_bar_view.dart';
import 'package:niman/src/ui/phone/phone_navigation.dart';
import 'package:niman/src/ui/rail/rail_actions.dart';
import 'package:niman/src/ui/rail/rail_metrics.dart';
import 'package:niman/src/ui/rail/shell_rail.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/title_bar.dart';
import 'package:niman/src/ui/tour/tour_steps.dart';
import 'package:niman/src/ui/tour/tour_targets.dart';
import 'package:niman/src/ui/window_controller.dart';
import 'package:path/path.dart' as p;

/// Everything a shell layout draws with, and everything it can ask for.
@immutable
final class ShellLayoutProps {
  /// Creates the arguments for one build of one layout.
  const new({
    required this.controller,
    required this.selectedPath,
    required this.selectedIsDir,
    required this.treeVisible,
    required this.previewToggleVisible,
    required this.noteHidingTabs,
    required this.noteFade,
    required this.shortcutBindings,
    required this.onCloseFullScreenNote,
    required this.isQuickNote,
    required this.noteBarActions,
    required this.buildTabShell,
    required this.buildFullNote,
    required this.window,
    required this.windowTitle,
    required this.sidebarVisible,
    required this.onToggleSidebar,
    required this.sidebarChanges,
    required this.shellFocus,
    required this.tab,
    required this.destinations,
    required this.onDestinationSelected,
    required this.phone,
    required this.bottom,
    required this.backStepAvailable,
    required this.onBackStep,
    required this.selecting,
    required this.onLeaveSelection,
    required this.rail,
    required this.buildWideSlots,
    this.wideBackAvailable = _never,
    this.onWideBack,
    this.railPlace = _same,
    this.noteTakesBack,
    this.tabTakesBack,
    this.onOpenPalette,
    this.buildTabs,
    this.tabsStart = _zero,
    this.menu,
    this.historyArrows,
    this.zen = false,
    this.zenTitle = '',
    this.onLeaveZen,
    this.leaveZenOnEsc,
    this.zenPreviewVisible = false,
    this.onZenTogglePreview,
  });

  static bool _never() => false;
  static double _zero() => 0;
  static ShellTab _same(ShellTab tab) => tab;

  /// The open library.
  final LibrarySession controller;

  /// The selected tree row, or null.
  final String? selectedPath;

  /// Whether that row is a folder.
  final bool selectedIsDir;

  /// Phone only: whether the tree, not the note, is the pane on screen.
  final bool treeVisible;

  /// Whether this note can toggle a preview at all.
  final bool previewToggleVisible;

  /// Whether the tab shell behind a full-screen note may stop drawing
  /// (it waits out the note's opening fade).
  final bool noteHidingTabs;

  /// How long the full-screen note fades in and out.
  final Duration noteFade;

  /// The app accelerators (T-PP-10).
  final Map<ShortcutActivator, VoidCallback> shortcutBindings;

  /// Leaves the full-screen note, back to the tab it opened from.
  final VoidCallback onCloseFullScreenNote;

  /// Whether the open note is the library's quick note: the app bar's
  /// label says so (the tabs no longer do, issue #73, item 1).
  final bool isQuickNote;

  /// The open note's own actions for the phone's note bar.
  final List<Widget> noteBarActions;

  /// The phone's tab shell, bodies and all.
  final Widget Function() buildTabShell;

  /// The phone's full-screen note body for [selectedPath].
  final Widget Function(String path) buildFullNote;

  /// The platform window: the wide layout asks whether it draws its own
  /// title bar, and hands it the buttons.
  final WindowController window;

  /// The title that bar carries.
  final String windowTitle;

  /// The open notes' tabs for the title bar (#23), around the drag area
  /// they leave; null for none.
  final Widget Function(Widget dragArea)? buildTabs;

  /// Where the tabs start in the bar: the column's right edge.
  final double Function() tabsStart;

  /// The app's menu in the title bar (#712), or null.
  final Widget? menu;

  /// Back and forward through the notes, beside the title bar's toggle, or
  /// null.
  final Widget? historyArrows;

  /// Whether the wide layout's column shows (the rail always stays).
  final bool Function() sidebarVisible;

  /// What shows or hides that column, or null where the place on screen has
  /// none: the toggle stays, disabled.
  final VoidCallback? Function() onToggleSidebar;

  /// Told when the column shows or hides: the title bar's toggle follows it,
  /// as it follows the place.
  final Listenable sidebarChanges;

  /// Carries focus for the accelerators when nothing else wants it.
  final FocusNode shellFocus;

  /// The current tab: what the rail marks, and what the wide layout's parts
  /// that depend on the place are built again by.
  final ValueListenable<ShellTab> tab;

  /// The destinations the rail shows, in order (#536).
  final List<ShellDestination> destinations;

  /// The place the rail marks while [tab] is on screen: the search column,
  /// which the rail may have no item for, marks the place it covers.
  final ShellTab Function(ShellTab tab) railPlace;

  /// A tap on the bar or the rail; the shell decides what it means.
  final ValueChanged<ShellTab> onDestinationSelected;

  /// Phone only: where the phone is among its bar, More and its pages, which
  /// Back leaves in turn.
  final PhoneNavigation phone;

  /// Phone only: what sits under the pages and the open note, the bar.
  final Widget bottom;

  /// Phone only: whether Back takes a step inside the tab first — the
  /// grid's folder, when the Files tab shows the grid inside one (#727).
  final bool backStepAvailable;

  /// Takes that step: up one folder in the grid.
  final VoidCallback onBackStep;

  /// Whether the Files pane's touch selection is on (#1549): Back leaves it
  /// before it does anything else.
  final ValueListenable<bool> selecting;

  /// Ends the selection.
  final VoidCallback onLeaveSelection;

  /// What the rail's own items do: the library's menu, **New**, the trash
  ///
  final RailActions rail;

  /// Opens the command palette from the two-finger swipe (#206): on every
  /// touch device, the phone's and the tablet's wide shell alike (#849);
  /// null on a desktop, whose keyboard has a key for it.
  final VoidCallback? onOpenPalette;

  /// Wide shell only: whether the system Back has a step to take inside
  /// the app — a book out of full screen, a pinned Home or Todo, the
  /// search sidebar, the open note, the grid's folder (#849). Without
  /// one Back leaves the app, as it does from the phone's start screen.
  final bool Function() wideBackAvailable;

  /// Takes that step.
  final VoidCallback? onWideBack;

  /// Back, offered to the open note before the shell takes it: true when the
  /// note had something of its own to close (the format panel, #1413).
  final bool Function()? noteTakesBack;

  /// Back, offered to the tab on screen before the shell takes it: true when
  /// the tab closed something of its own (the Shelf's search, #1523).
  final bool Function()? tabTakesBack;

  /// The wide layout's stacked tab slots, in tab order.
  final List<Widget> Function() buildWideSlots;

  /// Zen mode (#69): the wide layout keeps the note and a thin bar.
  final bool zen;

  /// The note's name, for Zen's bar.
  final String zenTitle;

  /// Leaves Zen, from its bar.
  final VoidCallback? onLeaveZen;

  /// Whether the note in Zen shows its preview.
  final bool zenPreviewVisible;

  /// Flips it, from Zen's bar; null when the note has no preview.
  final VoidCallback? onZenTogglePreview;

  /// Leaves Zen on the app's Esc, a [DismissIntent]; off outside Zen.
  final Action<DismissIntent>? leaveZenOnEsc;

  /// Whether a note (not a folder) is open at all.
  bool get noteOpen => selectedPath != null && !selectedIsDir;

  /// Phone only: whether that note is the thing on screen.
  bool get fullNote => noteOpen && !treeVisible;
}

/// The phone: the selected note opens full-screen, from any tab, as a
/// page over the tab shell, which stays mounted underneath (T-TS-08).
///
/// The note is a page, not a tab: it opens full-screen and the tab bar
/// does not sit under it (issue #73, item 1) — going anywhere else is
/// back, and back lands where the note was opened from. Swapping the
/// tab shell out used to dispose all five kept-alive bodies at once, and
/// going back remounted them mid-animation.
final class NarrowShellLayout extends StatelessWidget {
  /// Creates the phone layout.
  const new({required this.props, super.key});

  /// What to draw, and what to call.
  final ShellLayoutProps props;

  /// The app bar's title: the note's name, its folder under it (the
  /// note is a page now, not a tab — the tab bar no longer says where
  /// it lives), and, for the quick note, the label that says so.
  Widget _noteTitle(BuildContext context, String path) {
    final folder = p.dirname(path);
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (props.isQuickNote)
          Text(
            AppStrings.quickNoteTitle.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              letterSpacing: 1,
            ),
          ),
        MarqueeText(text: p.basename(path)),
        if (_secondLine(folder) case final line?)
          Text(
            line,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  /// The line under the title: where Back goes, or the folder of a note
  /// opened from Notes, which says more.
  String? _secondLine(String folder) {
    if (props.phone.backToMore) {
      return AppStrings.backToPlace(AppStrings.tabMore);
    }
    final back = props.phone.backTo;
    if (back.tab == ShellTab.files && folder != '.') return folder;
    return AppStrings.backToPlace(back.label);
  }

  @override
  Widget build(BuildContext context) {
    final selectedPath = props.selectedPath;
    final fullNote = props.fullNote;
    // The same accelerators as the wide layout, but without the focus
    // claim: a field keeps the software keyboard (T-PP-10).
    return CallbackShortcuts(
      bindings: props.shortcutBindings,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          props.selecting,
          props.tab,
          props.phone.more,
        ]),
        // Back leaves the selection first (#1549), before anything else.
        builder: (context, child) {
          final selecting = props.selecting.value;
          final more = props.phone.more.value;
          final page = props.phone.pageOnScreen;
          return PopScope(
            canPop:
                !selecting &&
                !fullNote &&
                !more &&
                !page &&
                !props.backStepAvailable,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              if (selecting) {
                props.onLeaveSelection();
              } else if (fullNote) {
                if (props.noteTakesBack?.call() ?? false) return;
                props.onCloseFullScreenNote();
              } else if (more) {
                props.phone.closeMore();
              } else if (props.tabTakesBack?.call() ?? false) {
                return;
              } else if (page) {
                props.phone.leavePage();
              } else if (props.backStepAvailable) {
                props.onBackStep();
              }
            },
            child: child!,
          );
        },
        child: PaletteSwipe(
          // Two fingers down open the palette, over the tabs and over an
          // open note alike (#206).
          onOpen: props.onOpenPalette,
          child: ColoredBox(
            // Opaque surface behind every phone transition (issue #4): the
            // full-note fade starts from transparent, and without this the
            // first frames expose the black Android window instead.
            color: Theme.of(context).scaffoldBackgroundColor,
            // The one bar is this Scaffold's, under the tab shell and under
            // the note alike: neither page has a bottom bar of its own, so
            // opening or closing a note moves, fades and rebuilds nothing of
            // it. The Scaffold lays the bar out under the keyboard and the
            // pages above both.
            child: Scaffold(
              bottomNavigationBar: props.bottom,
              body: Stack(
                fit: StackFit.expand,
                children: [
                  // The tab shell never unmounts: hidden it skips layout,
                  // paint and tickers, and the fullscreen note above is
                  // opaque. The hiding waits out the open fade (issue #4):
                  // the note fades in over the tabs instead of over the
                  // window background.
                  Offstage(
                    key: const ValueKey('tab-shell-offstage'),
                    offstage: fullNote && props.noteHidingTabs,
                    child: TickerMode(
                      enabled: !fullNote,
                      child: KeyedSubtree(
                        key: const ValueKey('tab-shell'),
                        child: props.buildTabShell(),
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: props.noteFade,
                    switchInCurve: Curves.easeOutCubic,
                    transitionBuilder: (child, animation) =>
                        FadeTransition(opacity: animation, child: child),
                    child: fullNote && selectedPath != null
                        ? KeyedSubtree(
                            key: const ValueKey('full-note'),
                            child: Scaffold(
                              appBar: AppBar(
                                toolbarHeight: PhoneBarView.appBarHeightOf(
                                  context,
                                ),
                                leading: BackButton(
                                  onPressed: props.onCloseFullScreenNote,
                                ),
                                title: _noteTitle(context, selectedPath),
                                actions: props.noteBarActions,
                              ),
                              body: props.buildFullNote(selectedPath),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The wide window: rail, then whichever tab's slot is showing.
///
/// There is no window app bar (T-PP-22): the rail names the app, the
/// tree carries its own controls at the base, and an open note carries
/// its controls in the detail pane's header. On Linux the window is
/// frameless and the app draws its own title bar instead.
final class WideShellLayout extends StatelessWidget {
  /// Creates the wide layout.
  const new({required this.props, super.key});

  /// What to draw, and what to call.
  final ShellLayoutProps props;

  @override
  Widget build(BuildContext context) {
    // A tablet is touch (#849): the system Back steps inside the app as the
    // phone's does, and the palette has its swipe, there being no key.
    return ListenableBuilder(
      listenable: Listenable.merge([
        props.selecting,
        props.tab,
        props.sidebarChanges,
      ]),
      // Back leaves the selection first (#1549), before anything else.
      builder: (context, child) {
        final selecting = props.selecting.value;
        return PopScope(
          canPop: !selecting && !props.wideBackAvailable(),
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            if (selecting) {
              props.onLeaveSelection();
            } else if (props.tabTakesBack?.call() ?? false) {
              return;
            } else if (!(props.noteTakesBack?.call() ?? false)) {
              props.onWideBack?.call();
            }
          },
          child: child!,
        );
      },
      child: _scaffold(context),
    );
  }

  Widget _scaffold(BuildContext context) {
    return Scaffold(
      // The base the parts float on as islands: the title bar's and the
      // rail's color, so the chrome reads as one ground around them.
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      // Edge to edge is the platform's rule (#849): nothing of the rail,
      // the panes or the footers sits under a status bar, a gesture bar or
      // a camera cutout. A desktop has none of them, and this is nothing.
      body: PaletteSwipe(
        onOpen: props.onOpenPalette,
        child: SafeArea(child: _body(context)),
      ),
    );
  }

  Widget _body(BuildContext context) {
    // The rail's width, asked once for the title bar above it: the rail asks
    // the same of the same window for its own.
    final metrics = RailMetrics.of(
      Theme.of(context),
      windowHeight: MediaQuery.sizeOf(context).height,
      destinations: props.destinations.length,
    );
    return Actions(
      // Under the Scaffold, whose own Esc (the drawer's, off without one)
      // would otherwise be the nearest and keep the key (#69).
      actions: {DismissIntent: ?props.leaveZenOnEsc},
      child: CallbackShortcuts(
        bindings: props.shortcutBindings,
        // The shell has to be an ancestor of the primary focus for key
        // events to bubble to the bindings; a fresh window focuses
        // nothing (T-PP-10), so the body claims it until the tree or the
        // editor takes over.
        child: Focus(
          focusNode: props.shellFocus,
          autofocus: true,
          child: Column(
            children: [
              if (props.zen)
                ZenTitleBar(
                  title: props.zenTitle,
                  onLeave: props.onLeaveZen ?? () {},
                  window: props.window,
                  previewVisible: props.zenPreviewVisible,
                  onTogglePreview: props.onZenTogglePreview,
                )
              else if (props.window.customTitleBar)
                // The toggle, the tabs' place and the chips follow the
                // place: this and the rail are what a switch builds again.
                ListenableBuilder(
                  listenable: Listenable.merge([
                    props.tab,
                    props.sidebarChanges,
                  ]),
                  builder: (context, _) => AppTitleBar(
                    title: props.windowTitle,
                    sidebarVisible: props.sidebarVisible(),
                    onToggleSidebar: props.onToggleSidebar(),
                    rail: metrics,
                    window: props.window,
                    tabs: props.buildTabs,
                    tabsStart: props.tabsStart(),
                    menu: props.menu,
                    history: props.historyArrows,
                  ),
                ),
              Expanded(
                child: Row(
                  children: [
                    if (!props.zen) ...[
                      TourTarget(
                        id: TourTargets.nav,
                        child: ValueListenableBuilder<ShellTab>(
                          valueListenable: props.tab,
                          builder: (context, tab, _) => ShellRail(
                            destinations: props.destinations,
                            current: props.railPlace(tab),
                            onDestinationSelected: props.onDestinationSelected,
                            actions: props.rail,
                            library: props.windowTitle,
                            sync: props.controller.sync,
                          ),
                        ),
                      ),
                    ],
                    Expanded(
                      child: Stack(
                        fit: StackFit.expand,
                        children: props.buildWideSlots(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
