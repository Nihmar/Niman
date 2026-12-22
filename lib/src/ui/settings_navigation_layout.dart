/// Settings → Library → Navigation (#536): one list of the destinations, each
/// in it once, under where it ends up — in the phone's bar, under More or
/// hidden — with the one the app opens on (#706) and whether this device
/// keeps its own.
///
/// The list is what `navigation_sections.dart` makes of the layout, and every
/// move goes through it. The preview is the bar or the rail itself, drawn
/// from the layout being edited.
///
/// A destination whose feature the library has off (#1109) stands apart at
/// the end, greyed, with a link to Features. The layout it is kept in is not
/// touched, and the preview leaves it out.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/navigation_layout.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/device_shape.dart';
import 'package:niman/src/ui/navigation_refusal_text.dart';
import 'package:niman/src/ui/navigation_sections.dart';
import 'package:niman/src/ui/phone/phone_plan.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_keys.dart';
import 'package:niman/src/ui/settings_navigation_items.dart';
import 'package:niman/src/ui/settings_navigation_menu.dart';
import 'package:niman/src/ui/settings_navigation_preview.dart';
import 'package:niman/src/ui/settings_navigation_row.dart';
import 'package:niman/src/ui/settings_navigation_start.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/strings.dart';

/// The Navigation area.
final class SettingsNavigationLayoutScreen extends StatefulWidget {
  /// The area for [controller]'s library; [highlight] is the row the
  /// settings search landed on.
  const new({
    required this.controller,
    this.highlight,
    this.openFeatures,
    super.key,
  });

  /// The session holding the settings.
  final LibrarySession controller;

  /// Opens Settings → Features, from the link of a row whose feature is
  /// off; null leaves the link as text.
  final VoidCallback? openFeatures;

  /// The row to flash, or null.
  final Key? highlight;

  @override
  State<SettingsNavigationLayoutScreen> createState() =>
      _SettingsNavigationLayoutScreenState();
}

final class _SettingsNavigationLayoutScreenState
    extends State<SettingsNavigationLayoutScreen> {
  ({NavigationLayout? library, NavigationLayout? device})? _navigation;
  StreamSubscription<int>? _sessionEvents;

  /// How many writes are under way: what is read meanwhile is older than what
  /// is on screen.
  int _writing = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    _sessionEvents = widget.controller.events.listen((_) => unawaited(_load()));
    widget.controller.librarySettings.features.addListener(_onFeaturesChanged);
  }

  @override
  void dispose() {
    widget.controller.librarySettings.features.removeListener(
      _onFeaturesChanged,
    );
    unawaited(_sessionEvents?.cancel());
    super.dispose();
  }

  /// A switch of Features: the sections and the preview follow it.
  void _onFeaturesChanged() {
    if (mounted) setState(() {});
  }

  Features get _features => widget.controller.librarySettings.features.value;

  Future<void> _load() async {
    final navigation = await widget.controller.ops?.navigation;
    if (navigation == null || !mounted || _writing > 0) return;
    setState(() => _navigation = navigation);
  }

  NavigationLayout get _layout =>
      _navigation?.device ?? _navigation?.library ?? const NavigationLayout();

  bool get _onDevice => _navigation?.device != null;

  /// Keeps [layout], on screen at once: a row dropped stays where it was put
  /// while the file is written.
  Future<void> _save(NavigationLayout layout, {required bool onDevice}) async {
    final ops = widget.controller.ops;
    if (ops == null) return;
    setState(
      () => _navigation = onDevice
          ? (library: _navigation?.library, device: layout)
          : (library: layout, device: null),
    );
    _writing++;
    try {
      await ops.setNavigation(layout, onDevice: onDevice);
      widget.controller.notify();
    } finally {
      _writing--;
      // What is kept now, the write failed or not.
      await _load();
    }
  }

  /// Keeps [layout] where the one being edited is; one that says nothing new
  /// is not written.
  void _edit(NavigationLayout layout) {
    if (layout == _layout) return;
    unawaited(_save(layout, onDevice: _onDevice));
  }

  /// The line at [from] was dropped at [to], or moved there by a screen
  /// reader: a title and what is off stay where they are.
  void _drop(List<NavigationItem> items, int from, int to) {
    final item = items[from];
    if (item is! NavigationPlaceItem) return;
    final at = navigationDrop(items, from: from, to: to);
    final move = moveDestination(
      _layout,
      item.destination.name,
      to: at.section,
      index: at.index,
      features: _features,
    );
    if (move.refused case final refused?) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              navigationRefusalText(refused, item.destination.label),
            ),
          ),
        );
      return;
    }
    _edit(move.layout);
  }

  Future<void> _openMenu(BuildContext button, ShellDestination place) async {
    final next = await showNavigationMenu(
      button,
      layout: _layout,
      features: _features,
      destination: place,
    );
    if (next != null && mounted) _edit(next);
  }

  @override
  Widget build(BuildContext context) {
    final wide = isWideShell(context);
    final sections = NavigationSections.of(_layout, features: _features);
    final items = navigationItems(sections);
    final list = ReorderableListView.builder(
      key: const Key('navigation-layout-list'),
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.only(bottom: 16),
      onReorderItem: (from, to) => _drop(items, from, to),
      proxyDecorator: _lifted,
      header: _header(wide: wide),
      itemCount: items.length,
      itemBuilder: (context, i) => _item(items[i], i, sections),
    );
    return SettingsAreaShell(
      title: AppStrings.settingsAreaNavigation,
      controller: widget.controller,
      library: true,
      highlight: widget.highlight,
      body: _navigation == null
          ? const SizedBox.shrink()
          : wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: list),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SettingsNavigationPreview(
                    layout: _layout,
                    features: _features,
                    wide: true,
                  ),
                ),
              ],
            )
          : list,
    );
  }

  /// A row while it is dragged: raised off the list.
  Widget _lifted(Widget row, int index, Animation<double> animation) =>
      Material(
        elevation: 6,
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        child: row,
      );

  /// What stands over the sections: what they are, whose layout this is, the
  /// start, and on a phone the bar they make.
  Widget _header({required bool wide}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Text(
            AppStrings.navigationIntro,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.navigationScope,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(AppStrings.navigationScopeLibrary),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(AppStrings.navigationScopeDevice),
                ),
              ],
              selected: {_onDevice},
              showSelectedIcon: false,
              onSelectionChanged: (choice) => unawaited(
                choice.first
                    // The device starts from what it shows now.
                    ? _save(_layout, onDevice: true)
                    : _save(
                        _navigation?.library ?? const NavigationLayout(),
                        onDevice: false,
                      ),
              ),
            ),
          ),
        ),
        HighlightRow(
          key: SettingsKeys.navigationStart,
          child: SettingsNavigationStart(
            layout: _layout,
            features: _features,
            onChanged: _edit,
          ),
        ),
        // On a wide window the rail stands beside the list instead.
        if (!wide)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: SettingsNavigationPreview(
              layout: _layout,
              features: _features,
              wide: false,
            ),
          ),
      ],
    );
  }

  Widget _item(NavigationItem item, int index, NavigationSections sections) =>
      switch (item) {
        // The settings search's *Phone bar* lands on the bar's section.
        NavigationTitleItem(section: NavigationSection.bar) => HighlightRow(
          key: SettingsKeys.navigationPhoneBar,
          child: NavigationTitleRow(
            text: AppStrings.navigationSectionBar,
            count: AppStrings.todoFilteredCount(
              sections.bar.length,
              maxBarPlaces,
            ),
          ),
        ),
        NavigationTitleItem(:final section) => NavigationTitleRow(
          key: Key('navigation-section-${section.name}'),
          text: section == NavigationSection.more
              ? AppStrings.navigationSectionMore
              : AppStrings.navigationSectionHidden,
        ),
        // Only the hidden can be none: Settings is always under More, and the
        // bar keeps one place.
        NavigationEmptyItem(:final section) => NavigationEmptyRow(
          key: Key('navigation-empty-${section.name}'),
          text: AppStrings.navigationNothingHidden,
        ),
        NavigationPlaceItem(:final destination) => NavigationPlaceRow(
          key: Key('navigation-row-${destination.name}'),
          destination: destination,
          index: index,
          locked: lockedDestinations.contains(destination.name),
          onMenu: (button) => unawaited(_openMenu(button, destination)),
        ),
        NavigationOffTitleItem() => NavigationTitleRow(
          key: const Key('navigation-section-off'),
          text: AppStrings.featureOffInLibrary,
          muted: true,
        ),
        NavigationOffItem(:final destination) => NavigationOffRow(
          key: Key('navigation-row-${destination.name}'),
          destination: destination,
          openFeatures: widget.openFeatures,
        ),
      };
}
