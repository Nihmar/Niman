/// The guided tour's steps (#266): one table of what each step points at,
/// what it says, and when it is left out.
library;

import 'package:niman/src/ui/strings.dart';

/// What a step can do beyond being read.
enum TourAction {
  /// Hands the tour over to the cheatsheet: the overlay closes, the
  /// cheatsheet opens, and the tour is done.
  cheatsheet,
}

/// One step of the tour.
final class TourStep {
  /// Creates a step.
  const new({
    required this.target,
    required this.title,
    required this.body,
    this.action,
  });

  /// The [TourTargets] id this step points at, or null for a card with
  /// nothing to spotlight.
  final String? target;

  /// The step's heading.
  final String title;

  /// The step's prose.
  final String body;

  /// What the step's primary button does, when it is not Next/Done.
  final TourAction? action;
}

/// The steps for this window, in order.
///
/// [canSwitchEditor] drops the modes step when the source editor is off
/// (a library that only writes live has no switch to point at); [wide] picks
/// the wide window's walk — the rail, a column for each place, the search
/// box, the dock — or the phone's: the bar, More, the `+` and its New
/// sheet, Search.
List<TourStep> tourSteps({required bool canSwitchEditor, required bool wide}) {
  final modes = TourStep(
    target: TourTargets.modeSwitch,
    title: AppStrings.tourModesTitle,
    body: AppStrings.tourModesBody,
  );
  final toolbar = TourStep(
    target: TourTargets.toolbar,
    title: AppStrings.tourToolbarTitle,
    body: AppStrings.tourToolbarBody,
  );
  // Last: the tour hands over to the cheatsheet (#265) — the playground
  // the issue asked for, with nothing of ours left in the library.
  final cheatsheet = TourStep(
    target: TourTargets.cheatsheet,
    title: AppStrings.tourCheatsheetTitle,
    body: AppStrings.tourCheatsheetBody,
    action: TourAction.cheatsheet,
  );
  final places = TourStep(
    target: TourTargets.nav,
    title: AppStrings.morePlaces,
    body: wide ? AppStrings.tourPlacesBody : AppStrings.tourBarBody,
  );
  final search = TourStep(
    target: TourTargets.search,
    title: wide ? AppStrings.searchBoxLabel : AppStrings.tabSearch,
    body: AppStrings.tourSearchBody,
  );
  if (wide) {
    return [
      TourStep(
        target: TourTargets.library,
        title: AppStrings.tourLibraryTitle,
        body: AppStrings.tourLibraryBody,
      ),
      places,
      TourStep(
        target: TourTargets.column,
        title: AppStrings.tourColumnTitle,
        body: AppStrings.tourColumnBody,
      ),
      search,
      TourStep(
        target: TourTargets.create,
        title: AppStrings.tourCreateTitle,
        body: AppStrings.tourCreateBody,
      ),
      TourStep(
        target: TourTargets.note,
        title: AppStrings.tourNoteTitle,
        body: AppStrings.tourNoteBody,
      ),
      if (canSwitchEditor) modes,
      toolbar,
      TourStep(
        target: TourTargets.dock,
        title: AppStrings.tourDockTitle,
        body: AppStrings.tourDockBody,
      ),
      cheatsheet,
    ];
  }
  return [
    TourStep(
      target: TourTargets.tree,
      title: AppStrings.tourTreeTitle,
      body: AppStrings.tourTreeBody,
    ),
    TourStep(
      target: TourTargets.create,
      title: AppStrings.tourCreateTitle,
      body: AppStrings.tourCreatePhoneBody,
    ),
    search,
    places,
    TourStep(
      target: TourTargets.more,
      title: AppStrings.tabMore,
      body: AppStrings.tourMoreBody,
    ),
    TourStep(
      target: TourTargets.note,
      title: AppStrings.tourNoteTitle,
      body: AppStrings.tourNotePhoneBody,
    ),
    if (canSwitchEditor) modes,
    toolbar,
    cheatsheet,
  ];
}

/// The ids the steps point at.
abstract final class TourTargets {
  /// The notes' tree: the phone's Files page.
  static const String tree = 'tree';

  /// The library's item at the head of the rail.
  static const String library = 'library';

  /// The left island, which holds the column of the place on screen.
  static const String column = 'column';

  /// The search: the box in the title bar, or the magnifier on a phone's
  /// app bar.
  static const String search = 'search';

  /// The new-note affordance: **New** on the rail, the `+` on a phone.
  static const String create = 'create';

  /// The note pane.
  static const String note = 'note';

  /// The editor-kind switch in the note's chrome.
  static const String modeSwitch = 'mode-switch';

  /// The formatting toolbar.
  static const String toolbar = 'toolbar';

  /// The navigation: the rail on a wide window, the bottom bar on a
  /// phone.
  static const String nav = 'nav';

  /// More, in the phone's bar.
  static const String more = 'more';

  /// The right dock.
  static const String dock = 'dock';

  /// The cheatsheet's own content, where the tour ends.
  static const String cheatsheet = 'cheatsheet';

  /// Every id a step may name, for the test that keeps a step from
  /// pointing at a target no widget registers.
  static const Set<String> all = {
    tree,
    library,
    column,
    search,
    create,
    note,
    modeSwitch,
    toolbar,
    nav,
    more,
    dock,
    cheatsheet,
  };
}
