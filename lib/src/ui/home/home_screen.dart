/// The Home (#535): the library's tiles, on a grid on a wide screen and in
/// a column on a phone.
///
/// It reads the library while it shows: a change to the library while the
/// Home is behind another tab only marks it stale, and the Home catches up
/// when it shows again. Writing in the Files tab never pays for a Home
/// nobody is looking at.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:niman/src/activity/activity_store.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/home/home_file.dart';
import 'package:niman/src/home/home_tile.dart';
import 'package:niman/src/home/home_tile_feature.dart';
import 'package:niman/src/reading/reading_positions.dart';
import 'package:niman/src/reading/reading_progress.dart';
import 'package:niman/src/ui/holidays/holiday_decorations.dart';
import 'package:niman/src/ui/holidays/holiday_scene.dart';
import 'package:niman/src/ui/home/home_column.dart';
import 'package:niman/src/ui/home/home_column_editor.dart';
import 'package:niman/src/ui/home/home_edit_header.dart';
import 'package:niman/src/ui/home/home_editing.dart';
import 'package:niman/src/ui/home/home_grid.dart';
import 'package:niman/src/ui/home/home_grid_editor.dart';
import 'package:niman/src/ui/home/home_host.dart';
import 'package:niman/src/ui/home/home_tile_view.dart';
import 'package:niman/src/ui/home/tiles/continue_reading_tile.dart';
import 'package:niman/src/ui/shell_navigation.dart';

/// The Home tab's body.
final class HomeScreen extends StatefulWidget {
  /// The Home of [host]'s library; [tab] says which tab is on screen, and
  /// [isShown], when given, whether the Home is on screen: it may stand beside
  /// the notes while another place is the tab.
  /// [editing] is on while the Home is edited: the shell turns it off with
  /// Back.
  const new({
    required this.host,
    required this.tab,
    this.isShown,
    this.editing,
    super.key,
  });

  /// The shell's side of the Home.
  final HomeHost host;

  /// The tab on screen: the phone keeps its bodies built across a switch,
  /// so the Home hears of one here rather than through a rebuild.
  final ValueListenable<ShellTab> tab;

  /// Whether the Home is on screen, asked when [tab] says it may have
  /// changed; its own tab being the one on screen when null.
  final bool Function()? isShown;

  /// Whether the Home is being edited; its own when null.
  final ValueNotifier<bool>? editing;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

final class _HomeScreenState extends State<HomeScreen> {
  /// How long a burst of library changes is let settle before a reload.
  static const _settle = Duration(milliseconds: 300);

  /// The Home shown, and edited; null with no library open.
  late final HomeEditing? _home = switch (widget.host.controller.ops) {
    final ops? => HomeEditing(ops),
    null => null,
  };

  /// Whether the Home is being edited, in place: the grid and the column
  /// alike, so a phone turned round goes on where it was.
  late final ValueNotifier<bool> _editing =
      widget.editing ?? ValueNotifier(false);

  /// Bumped on every reload: the tiles read the library again.
  int _revision = 0;

  /// How many times the Home was come back to: the Activity tile counts again,
  /// since the time read and the cards reviewed move no note (#1577).
  int _visits = 0;

  /// Whether the library changed while the Home was not on screen.
  bool _stale = false;

  /// Whether there is a book, a comic or a PDF begun and not finished:
  /// *Continue reading* is drawn only then (#1473).
  bool _reading = false;

  /// A tile keeps what it loaded as it goes in and out of the editor: read
  /// again there, it would blink empty under the finger that asked for it.
  final Map<String, GlobalKey> _tiles = {};

  StreamSubscription<int>? _events;
  StreamSubscription<Set<String>>? _synced;
  Timer? _settling;

  @override
  void initState() {
    super.initState();
    _events = widget.host.controller.events.listen((_) => _changed());
    // A sync that brings only the Home's file moves no note: the index
    // says nothing, so the file is heard here (#680).
    _synced = widget.host.controller.sync?.localChanges.listen((paths) {
      if (paths.contains(HomeFile.filePath)) _changed();
      if (paths.contains(ActivityStore.filePath)) setState(() => _visits++);
    });
    widget.tab.addListener(_tabChanged);
    _home?.addListener(_homeChanged);
    _editing.addListener(_homeChanged);
    ReadingProgress.written.addListener(_readingWritten);
    unawaited(_home?.load());
    unawaited(_loadReading());
  }

  @override
  void didUpdateWidget(HomeScreen old) {
    super.didUpdateWidget(old);
    if (old.tab != widget.tab) {
      old.tab.removeListener(_tabChanged);
      widget.tab.addListener(_tabChanged);
    }
  }

  @override
  void dispose() {
    ReadingProgress.written.removeListener(_readingWritten);
    widget.tab.removeListener(_tabChanged);
    _home?.removeListener(_homeChanged);
    _editing.removeListener(_homeChanged);
    if (widget.editing == null) {
      _editing.dispose();
    } else {
      // The next library's Home starts as one to use. Once this frame is
      // over: the shell draws its + by it, and cannot be told while the
      // tree is being taken down.
      final editing = _editing;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => editing.value = false,
      );
    }
    _home?.dispose();
    unawaited(_events?.cancel());
    unawaited(_synced?.cancel());
    _settling?.cancel();
    super.dispose();
  }

  void _homeChanged() => setState(() {});

  void _readingWritten() => unawaited(_loadReading());

  /// Asks whether anything is left to continue, off the UI isolate.
  Future<void> _loadReading() async {
    final root = widget.host.controller.root;
    if (root == null) return;
    final entries = await ReadingPositions(root).entries();
    final left = await ContinueReadingTile.toContinue(root, entries);
    if (mounted && _reading != left.isNotEmpty) {
      setState(() => _reading = left.isNotEmpty);
    }
  }

  bool get _visible =>
      widget.isShown?.call() ?? widget.tab.value == ShellTab.home;

  void _tabChanged() {
    // Back belongs to the place on screen: the one being edited holds it
    // only while it is that.
    if (_editing.value) setState(() {});
    if (!_visible) return;
    setState(() => _visits++);
    if (!_stale) return;
    _stale = false;
    _reload();
  }

  void _changed() {
    if (!_visible) {
      _stale = true;
      return;
    }
    _settling?.cancel();
    _settling = Timer(_settle, _reload);
  }

  void _reload() {
    if (!mounted) return;
    setState(() => _revision++);
    unawaited(_loadReading());
    // An edit in progress stays: the read waits for its writes, and one
    // made while reading outdates what was read (#684).
    unawaited(_home?.load());
  }

  @override
  Widget build(BuildContext context) {
    final home = _home;
    if (home == null || !home.loaded) return const SizedBox.shrink();
    // The tiles of a feature that is off are not built; the file keeps
    // them, so turning it back on finds the Home as it was (#1109).
    return PopScope(
      canPop: !_editing.value || !_visible,
      // The shell hears the same Back and ends the editing: it knows what
      // else is open over the Home.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.editing == null) _editing.value = false;
      },
      child: ValueListenableBuilder(
        valueListenable: widget.host.controller.librarySettings.features,
        builder: (context, features, _) => _body(home, features),
      ),
    );
  }

  Widget _body(HomeEditing home, Features features) {
    final layout = homeLayoutUnder(home.layout, features, reading: _reading);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= HomeGridMetrics.minWidth;
        Widget tile(HomeTile t, {bool fit = false}) => HomeTileView(
          key: _tiles.putIfAbsent(t.id, GlobalKey.new),
          tile: t,
          host: widget.host,
          revision: t.kind == HomeTileKind.activity
              ? _revision + _visits
              : _revision,
          fit: fit,
        );
        final editing = _editing.value;
        final floats =
            Scaffold.maybeOf(context)?.hasFloatingActionButton ?? false;
        final tiles = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide)
              HomeGridHeader(
                home: home,
                editing: editing,
                onEdit: (on) => _editing.value = on,
              )
            else
              HomeColumnHeader(
                home: home,
                editing: editing,
                onEdit: (on) => _editing.value = on,
              ),
            if (editing && wide)
              HomeGridEditor(
                editing: home,
                controller: widget.host.controller,
                tile: tile,
              )
            else if (editing)
              HomeColumnEditor(
                editing: home,
                controller: widget.host.controller,
                tile: tile,
              )
            else if (wide)
              HomeGrid(layout: layout.settled(), tile: tile)
            else
              HomeColumn(layout: layout, tile: tile),
          ],
        );
        return HolidayBuilder(
          builder: (context, holiday) {
            final scene = !editing && holiday != null && holiday.big
                ? holiday
                : null;
            final content = Padding(
              padding: wide
                  ? const EdgeInsets.fromLTRB(20, HomeGridHeader.top, 20, 20)
                  // Under a phone's +, room to bring the last tile out from
                  // behind it: half a page wide, it could be all there. A
                  // scene is that room.
                  : EdgeInsets.fromLTRB(
                      12,
                      4,
                      12,
                      floats && scene == null ? 84 : 12,
                    ),
              child: tiles,
            );
            return SingleChildScrollView(
              key: const Key('home-screen'),
              child: scene == null
                  ? content
                  : ConstrainedBox(
                      // On the pane's bottom edge when the tiles end above it.
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          content,
                          HolidayScene(holiday: scene, moves: true),
                        ],
                      ),
                    ),
            );
          },
        );
      },
    );
  }
}
