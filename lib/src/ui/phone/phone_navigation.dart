/// Where the phone is among its bar, More and its pages: which place the bar
/// marks, whether More is up, and where Back from a page goes.
///
/// The tab on screen is [ShellNavigationState]'s. What this adds is the
/// phone's own: a place the bar does not hold is a *page*, opened over the one
/// it came from, and More is a sheet over the tab on screen rather than a tab
/// of its own, so that nothing of the tabs and their bodies has to know it.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/ui/phone/phone_plan.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_navigation_state.dart';
import 'package:niman/src/ui/shell_selection.dart';
import 'package:niman/src/ui/shell_tab_switch.dart';

/// What the bar marks: a place, or More.
typedef PhoneSelection = ({ShellTab? tab, bool more});

/// The phone's navigation state.
final class PhoneNavigation {
  /// The phone's navigation over [nav] and [selection], moving through
  /// [tabs]; [features] are the library's.
  new({
    required this.nav,
    required this.selection,
    required this.tabs,
    required this.features,
  }) {
    _last = nav.tab;
    nav.tabListenable.addListener(_onTab);
    nav.tabListenable.addListener(_refreshWayBack);
    more.addListener(_refreshWayBack);
    _refreshWayBack();
  }

  /// Where the shell is.
  final ShellNavigationState nav;

  /// What is selected: a note open is not a tree on screen.
  final ShellSelection selection;

  /// The moves between destinations.
  final ShellTabSwitch tabs;

  /// The library's features.
  final Features Function() features;

  /// Whether the More sheet is up, over the tab on screen.
  final ValueNotifier<bool> more = ValueNotifier(false);

  /// What a page's own header calls to go back, or null while no page is on
  /// screen. The bodies are built once and kept, so one that carries the way
  /// back in its header listens to this rather than being built again.
  final ValueNotifier<VoidCallback?> wayBack = ValueNotifier(null);

  NavigationLayout? _layout;
  Features? _features;
  AppLanguage? _language;
  PhonePlan? _plan;
  late ShellTab _last;
  bool _restoring = false;

  // Where Back from the page on screen goes: a place of the bar, or More.
  ShellTab? _originTab;
  bool _originMore = false;
  ShellTab? _underMore;

  /// The bar, More and the pages, from the layout read and the features.
  PhonePlan get plan {
    final layout = nav.layout ?? const NavigationLayout();
    final features = this.features();
    final cached = _plan;
    // The destinations carry their names, in the language they were made in.
    final language = AppLanguages.resolved;
    if (cached != null &&
        layout == _layout &&
        features == _features &&
        language == _language) {
      return cached;
    }
    _layout = layout;
    _features = features;
    _language = language;
    return _plan = phonePlan(layout, features: features);
  }

  /// Whether [tab] is a place of the bar.
  bool inBar(ShellTab tab) => plan.bar.any((d) => d.tab == tab);

  /// Whether [tab] is a place that lives under More, which More is marked for
  /// however it was opened. Search, the quick note and Settings have ways in
  /// of their own on every place, so they mark More only when opened from it.
  bool _livesInMore(ShellTab tab) =>
      plan.more.any((d) => d.tab == tab && barPlaces.contains(d.name));

  /// Whether a page is on screen: a place the bar does not hold, with its
  /// back arrow.
  bool get pageOnScreen => !inBar(nav.tab);

  /// What the bar marks now.
  PhoneSelection get selected {
    if (more.value) return (tab: null, more: true);
    final tab = nav.tab;
    if (inBar(tab)) return (tab: tab, more: false);
    if (_livesInMore(tab) || _originMore) return (tab: null, more: true);
    final origin = _originTab;
    return (tab: origin != null && inBar(origin) ? origin : null, more: false);
  }

  /// Where Back from the open note lands: the place it was opened from, or
  /// the page that opened it, as the bar or More names it.
  ShellDestination get backTo => destinationOf(nav.noteFrom);

  /// Whether Back from the open note lands on More: the quick note, opened
  /// from there. It is a note rather than a place, so its own close is the
  /// way back that [leavePage] is for the others.
  bool get backToMore => _originMore && nav.tab == ShellTab.quickNote;

  void _refreshWayBack() => wayBack.value = pageOnScreen ? leavePage : null;

  void _onTab() {
    final tab = nav.tab;
    final previous = _last;
    _last = tab;
    if (_restoring) return;
    final fromMore = more.value;
    if (fromMore) more.value = false;
    if (inBar(tab)) {
      _originTab = null;
      _originMore = false;
      return;
    }
    // From a page to another one, Back still goes where the first came from.
    if (!inBar(previous) && !fromMore && (_originTab != null || _originMore)) {
      return;
    }
    _originMore = fromMore;
    _originTab = fromMore || !inBar(previous) ? null : previous;
  }

  /// A press on a place of the bar: the place, or what it was the note's
  /// back to (the note stays among the open notes).
  void selectPlace(ShellTab tab) {
    if (more.value) more.value = false;
    tabs.destinationSelected(tab);
  }

  /// A press on More.
  void openMore() {
    if (more.value) return;
    // A note open is put away, as a press on a place does; it stays open.
    if (!selection.treeVisible) tabs.closeNote();
    _underMore = nav.tab;
    more.value = true;
  }

  /// A press on a row of More: a place or a page, over More, which Back
  /// returns to.
  void openFromMore(ShellTab tab) {
    if (tab == nav.tab) {
      more.value = false;
      _originMore = true;
      return;
    }
    tabs.destinationSelected(tab);
  }

  /// Back from a page: where it was opened from.
  void leavePage() {
    final from = _originTab;
    final toMore = _originMore;
    _originTab = null;
    _originMore = false;
    if (toMore) {
      _restoring = true;
      tabs.destinationSelected(_underMore ?? plan.bar.first.tab);
      _restoring = false;
      _last = nav.tab;
      more.value = true;
      return;
    }
    if (from != null && inBar(from)) {
      tabs.destinationSelected(from);
    } else {
      final start = tabs.startTab;
      tabs.destinationSelected(inBar(start) ? start : plan.bar.first.tab);
    }
  }

  /// Back from the open note: to where [backTo] and [backToMore] say. A book
  /// in full screen only leaves full screen, and stays.
  void closeNote() {
    final toMore = backToMore;
    tabs.closeNote();
    if (toMore && nav.tab != ShellTab.quickNote) openMore();
  }

  /// Back from More: the tab it is over comes back.
  void closeMore() => more.value = false;

  /// Lets go of what it listens to.
  void dispose() {
    nav.tabListenable.removeListener(_onTab);
    nav.tabListenable.removeListener(_refreshWayBack);
    more.removeListener(_refreshWayBack);
    wayBack.dispose();
    more.dispose();
  }
}
