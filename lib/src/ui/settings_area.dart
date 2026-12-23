import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/settings_area_features.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// Which row the settings search landed on (issue #104): a result opens
/// its screen and the row flashes there, so the eye lands where the tap
/// pointed.
///
/// The row flashes itself once it is built, and a list builds only what is
/// near the screen: a row further down is looked for by scrolling the list
/// under this widget until it is there.
final class SettingsHighlight extends StatefulWidget {
  /// Provides the highlighted row's [target] key to the rows of [child].
  const new({required this.target, required this.child, super.key});

  /// The row to flash, or null for no highlight.
  final Key? target;

  /// The rows, in a list or not.
  final Widget child;

  /// The highlighted row's key, or null.
  static Key? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_SettingsHighlightScope>()
      ?.target;

  /// Says that the highlighted row is built, at [context].
  static void _found(BuildContext context) => context
      .getInheritedWidgetOfExactType<_SettingsHighlightScope>()
      ?.onFound();

  /// Whether the highlighted row, at [context], is still to flash: once for
  /// each target, however often its list builds it again.
  static bool _claim(BuildContext context) =>
      context
          .getInheritedWidgetOfExactType<_SettingsHighlightScope>()
          ?.onClaim() ??
      false;

  @override
  State<SettingsHighlight> createState() => _SettingsHighlightState();
}

final class _SettingsHighlightState extends State<SettingsHighlight> {
  /// Whether the row was built, or the whole list looked through without it.
  bool _done = false;

  /// Whether the row has flashed.
  bool _flashed = false;

  /// Whether a look is waiting for its frame.
  bool _looking = false;

  @override
  void initState() {
    super.initState();
    _seek();
  }

  @override
  void didUpdateWidget(SettingsHighlight old) {
    super.didUpdateWidget(old);
    if (old.target != widget.target) _seek();
  }

  bool _claim() {
    if (_flashed) return false;
    return _flashed = true;
  }

  void _seek() {
    _flashed = false;
    _done = widget.target == null;
    _look();
  }

  /// Scrolls one screen further after each frame that did not build the row,
  /// and back to where the list was, [from], when it has no such row.
  void _look({double? from}) {
    if (_done || _looking) return;
    _looking = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _looking = false;
        if (!mounted || _done) return;
        // A page still reading its settings has no list yet: the list's first
        // layout looks again.
        final position = _list()?.position;
        if (position == null || !position.hasContentDimensions) return;
        final start = from ?? position.pixels;
        if (position.pixels >= position.maxScrollExtent) {
          _done = true;
          position.jumpTo(start);
          return;
        }
        position.jumpTo(
          math.min(
            position.pixels + position.viewportDimension,
            position.maxScrollExtent,
          ),
        );
        _look(from: start);
      })
      ..ensureVisualUpdate();
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    _look();
    return false;
  }

  /// The list the rows are in: the first one below that scrolls down and
  /// builds its rows as they come near. What scrolls whole, such as the head
  /// pinned over the Features list, has built its rows already.
  ScrollableState? _list() {
    ScrollableState? found;
    void visit(Element element) {
      if (found != null) return;
      if (element.widget case Viewport(:final axisDirection)
          when axisDirectionToAxis(axisDirection) == Axis.vertical) {
        found = element.findAncestorStateOfType<ScrollableState>();
        return;
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    return found;
  }

  @override
  Widget build(BuildContext context) => _SettingsHighlightScope(
    target: widget.target,
    onFound: () => _done = true,
    onClaim: _claim,
    child: NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetrics,
      child: widget.child,
    ),
  );
}

final class _SettingsHighlightScope extends InheritedWidget {
  const new({
    required this.target,
    required this.onFound,
    required this.onClaim,
    required super.child,
  });

  final Key? target;
  final VoidCallback onFound;
  final bool Function() onClaim;

  @override
  bool updateShouldNotify(_SettingsHighlightScope old) => old.target != target;
}

/// A settings row that flashes when the search lands on it.
///
/// Carries the row's key itself (the key moves here from the row), so
/// existing finders and taps keep working: the wrapper is transparent
/// to hits, and on mount it scrolls itself into view and flashes.
///
/// The key is also what says which feature the row belongs to: with it off
/// the row is not there ([SettingsRowFeatures]).
final class HighlightRow extends StatefulWidget {
  /// Wraps the row identified by [key].
  const new({required this.child, super.key});

  /// The row, keyless: the key sits on this wrapper.
  final Widget child;

  @override
  State<HighlightRow> createState() => _HighlightRowState();
}

final class _HighlightRowState extends State<HighlightRow> {
  bool _flash = false;
  Timer? _timer;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeFlash());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeFlash();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Flashes once when this row is the highlight target: scrolls into
  /// view first, so a row below the fold is seen, not just lit.
  ///
  /// Always after layout: [Scrollable.ensureVisible] needs the
  /// scrollable laid out, which it is not while this row mounts.
  void _maybeFlash() {
    if (_scheduled || !mounted) return;
    if (SettingsHighlight.of(context) != widget.key) return;
    SettingsHighlight._found(context);
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (!mounted || SettingsHighlight.of(context) != widget.key) return;
      if (!SettingsHighlight._claim(context)) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
      );
      setState(() => _flash = true);
      _timer?.cancel();
      _timer = Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() => _flash = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!SettingsRowFeatures.shows(context, widget.key)) {
      return const SizedBox.shrink();
    }
    // The inner Material carries the ListTile's inks: without it the
    // flash's ColoredBox would hide them, which the framework asserts
    // on.
    return ColoredBox(
      color: _flash
          ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
          : Colors.transparent,
      child: Material(type: MaterialType.transparency, child: widget.child),
    );
  }
}

/// The frame every settings area screen wears (issue #104): the app bar
/// with back, the area's title, and — for a library area — the library's
/// name under it, over the screen's rows.
///
/// [highlight] is the row the settings search landed on: it scrolls
/// into view and flashes once.
final class SettingsAreaShell extends StatelessWidget {
  /// Creates the frame for [title]'s rows.
  const new({
    required this.title,
    required this.controller,
    required this.body,
    this.library,
    this.highlight,
    super.key,
  });

  /// The area's name, the app bar's title.
  final String title;

  /// The session the screen edits; the library's name comes from it.
  final LibrarySession controller;

  /// Whether this is a library area: the name goes under the title, so
  /// a library setting cannot be changed for the wrong library.
  final bool? library;

  /// The row the settings search landed on, flashed once.
  final Key? highlight;

  /// The screen's rows.
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final library = this.library;
    final theme = Theme.of(context);
    // Whole at any size of text: a title cut to its first letters does not
    // say where one is.
    final name = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Text(title),
    );
    return Scaffold(
      appBar: AppBar(
        title: library == true
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  name,
                  Text(
                    AppStrings.settingsGroupLibrary(
                      p.basename(controller.root ?? ''),
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              )
            : name,
      ),
      body: SettingsRowFeatures(
        features: controller.librarySettings.features,
        child: SettingsHighlight(target: highlight, child: body),
      ),
    );
  }
}
