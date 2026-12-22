/// A library's Home (#535): its tiles, as `.niman/home.json` keeps them.
///
/// One key per tile, the tile's id: the sync merges the file key by key
/// (`mergeSettingsJson`), so two devices that change different tiles never
/// undo each other, and one tile changed on both keeps the newer side.
///
/// That merge can leave two tiles on the same cells — each moved on
/// another device. `HomeLayout.settled` resolves it when the grid is
/// drawn; nothing is written until the user next edits the Home.
library;

import 'dart:convert';
import 'dart:math';

import 'package:meta/meta.dart';
import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/home/home_tile.dart';

/// The tiles of one Home.
@immutable
final class HomeLayout {
  /// A layout of [tiles], in file order.
  const new(this.tiles);

  /// Reads the file's object; null when [json] is not one, which a reader
  /// treats as no file at all.
  static HomeLayout? fromJson(Object? json) {
    if (json is! Map) return null;
    return HomeLayout([
      for (final e in json.entries)
        ?HomeTile.fromJson(e.key.toString(), e.value),
    ]);
  }

  /// The Home of a library that never edited its own: written to the file
  /// only once it is.
  static const HomeLayout defaults = HomeLayout([
    HomeTile(
      id: 'actions',
      kind: HomeTileKind.actions,
      cell: (x: 0, y: 0, w: 2, h: 1),
      at: 0,
      actions: [
        HomeAction(id: 'note', label: '', kind: HomeActionKind.newNote),
        HomeAction(id: 'journal', label: '', kind: HomeActionKind.journal),
        HomeAction(id: 'task', label: '', kind: HomeActionKind.addTask),
      ],
    ),
    HomeTile(
      id: 'journalToday',
      kind: HomeTileKind.journalToday,
      cell: (x: 2, y: 0, w: 2, h: 2),
      at: 1,
    ),
    HomeTile(
      id: 'tasksDue',
      kind: HomeTileKind.tasksDue,
      cell: (x: 0, y: 1, w: 1, h: 2),
      at: 2,
    ),
    HomeTile(
      id: 'eventsToday',
      kind: HomeTileKind.eventsToday,
      cell: (x: 0, y: 3, w: 2, h: 1),
      at: 5,
    ),
    HomeTile(
      id: 'recent',
      kind: HomeTileKind.recent,
      cell: (x: 1, y: 1, w: 1, h: 2),
      at: 3,
    ),
    HomeTile(
      id: 'pinned',
      kind: HomeTileKind.pinned,
      cell: (x: 2, y: 2, w: 2, h: 1),
      at: 4,
    ),
    // Drawn only once something was read (#1473): `homeLayoutUnder`.
    HomeTile(
      id: 'continueReading',
      kind: HomeTileKind.continueReading,
      cell: (x: 2, y: 3, w: 2, h: 1),
      at: 6,
    ),
  ]);

  /// Every tile the file holds, hidden and unknown ones included.
  final List<HomeTile> tiles;

  /// The tiles a Home draws, in the phone's order: by place, then by id
  /// so two tiles a merge gave one place keep a stable order.
  List<HomeTile> get column =>
      tiles.where((t) => t.shown).toList()..sort(_byPlace);

  /// Every tile of a known kind in the phone's order, hidden ones too:
  /// the list the phone's editor shows.
  List<HomeTile> get editable =>
      tiles.where((t) => t.kind != null).toList()..sort(_byPlace);

  static int _byPlace(HomeTile a, HomeTile b) {
    final byAt = a.at.compareTo(b.at);
    return byAt != 0 ? byAt : a.id.compareTo(b.id);
  }

  /// The tile [id], or null.
  HomeTile? operator [](String id) =>
      tiles.where((t) => t.id == id).firstOrNull;

  /// This layout with [tile] in place of the one with its id, or added
  /// after the others.
  HomeLayout put(HomeTile tile) {
    final at = tiles.indexWhere((t) => t.id == tile.id);
    return HomeLayout(at < 0 ? [...tiles, tile] : ([...tiles]..[at] = tile));
  }

  /// This layout without the tile [id].
  HomeLayout remove(String id) => HomeLayout([
    for (final t in tiles)
      if (t.id != id) t,
  ]);

  /// This layout with [kind] added, or shown again when it is a kind of
  /// which a Home holds one and that one is hidden: at the foot of the
  /// grid and of the column.
  HomeLayout add(HomeTileKind kind, {Random? random}) {
    final existing = kind.repeats
        ? null
        : tiles.where((t) => t.kind == kind).firstOrNull;
    if (existing != null) return show(existing.id);
    final size = kind.defaultSize;
    return put(
      HomeTile(
        id: freshId(kind, random: random),
        kind: kind,
        cell: (x: 0, y: bottom, w: size.w, h: size.h),
        at: _nextAt,
      ),
    );
  }

  /// This layout with the hidden tile [id] shown again, at the foot of the
  /// grid and of the column, its size and settings as they were.
  HomeLayout show(String id) {
    final tile = this[id];
    if (tile == null || !tile.hidden) return this;
    final (:w, :h, x: _, y: _) = tile.cell;
    return put(
      tile.copyWith(
        hidden: false,
        cell: (x: 0, y: bottom, w: w, h: h),
        at: _nextAt,
      ),
    );
  }

  /// This layout with the tile [id] hidden, on every device.
  HomeLayout hide(String id) {
    final tile = this[id];
    if (tile == null || tile.hidden) return this;
    return put(tile.copyWith(hidden: true));
  }

  int get _nextAt => tiles.isEmpty ? 0 : tiles.map((t) => t.at).reduce(max) + 1;

  /// The first free row under the shown tiles.
  int get bottom => tiles
      .where((t) => t.shown)
      .fold(0, (lowest, t) => max(lowest, t.cell.y + t.cell.h));

  /// An id no tile here has: the kind's name for one a Home holds once,
  /// with a short random suffix for one it may hold several of.
  String freshId(HomeTileKind kind, {Random? random}) {
    if (!kind.repeats && this[kind.name] == null) return kind.name;
    final rng = random ?? Random();
    const letters = 'abcdefghijklmnopqrstuvwxyz0123456789';
    while (true) {
      final suffix = String.fromCharCodes([
        for (var i = 0; i < 4; i++) letters.codeUnitAt(rng.nextInt(36)),
      ]);
      final id = '${kind.name}-$suffix';
      if (this[id] == null) return id;
    }
  }

  /// This layout with the column reordered to [ids] (the shown tiles, or
  /// every editable one): places renumbered from 0, the others after.
  HomeLayout ordered(List<String> ids) {
    final rest = [
      for (final t in editable)
        if (!ids.contains(t.id)) t.id,
    ];
    final places = {
      for (final (i, id) in [...ids, ...rest].indexed) id: i,
    };
    return HomeLayout([
      for (final t in tiles)
        if (places[t.id] case final at?) t.copyWith(at: at) else t,
    ]);
  }

  /// This layout with the shown tile [id] made the [to]th of [column]. The
  /// hidden tiles keep their place among the others.
  HomeLayout moved(String id, int to) {
    final shown = [for (final t in column) t.id];
    if (!shown.remove(id)) return this;
    shown.insert(to.clamp(0, shown.length), id);
    final next = shown.iterator;
    return ordered([
      for (final t in editable)
        if (t.shown && next.moveNext()) next.current else t.id,
    ]);
  }

  /// The grid with no two shown tiles on the same cell: in reading order —
  /// [first] before the rest, it being the one the user just placed — each
  /// moves down past whatever it overlaps. A tile with no place yet goes
  /// to the foot of the others.
  ///
  /// Nothing rises into a gap: a tile stays on the row it was put on, so a
  /// move down is a move down, and the user closes a gap by moving a tile
  /// up into it.
  HomeLayout settled({String? first}) {
    final order = tiles.where((t) => t.shown).toList()
      ..sort((a, b) {
        if (a.id == first) return -1;
        if (b.id == first) return 1;
        final byRow = a.cell.y.compareTo(b.cell.y);
        if (byRow != 0) return byRow;
        final byColumn = a.cell.x.compareTo(b.cell.x);
        return byColumn != 0 ? byColumn : a.id.compareTo(b.id);
      });
    final cells = <String, HomeCell>{};
    for (final tile in order) {
      var cell = tile.cell;
      if (cell.y >= HomeTile.unplaced) {
        final foot = cells.values.fold(0, (low, c) => max(low, c.y + c.h));
        cell = (x: cell.x, y: foot, w: cell.w, h: cell.h);
      }
      // ponytail: O(n²) over the shown tiles, a dozen at most.
      while (cells.values.any((c) => _overlap(c, cell))) {
        cell = (x: cell.x, y: cell.y + 1, w: cell.w, h: cell.h);
      }
      cells[tile.id] = cell;
    }
    return HomeLayout([
      for (final t in tiles)
        if (cells[t.id] case final cell? when cell != t.cell)
          t.copyWith(cell: cell)
        else
          t,
    ]);
  }

  static bool _overlap(HomeCell a, HomeCell b) =>
      a.x < b.x + b.w && b.x < a.x + a.w && a.y < b.y + b.h && b.y < a.y + a.h;

  /// This layout with every action's paths rewritten after the item at
  /// [from] moved to [to]; the same instance when none pointed there.
  HomeLayout renamed(String from, String to, {required bool isDir}) {
    var changed = false;
    final next = [
      for (final tile in tiles)
        if (tile.actions.isEmpty)
          tile
        else
          () {
            final actions = [
              for (final a in tile.actions) a.renamed(from, to, isDir: isDir),
            ];
            if (actions.indexed.every(
              (e) => identical(e.$2, tile.actions[e.$1]),
            )) {
              return tile;
            }
            changed = true;
            return tile.copyWith(actions: actions);
          }(),
    ];
    return changed ? HomeLayout(next) : this;
  }

  /// This layout with the edit that turned [from] into [to] made on it:
  /// each tile [to] added, changed or dropped is put or removed here, and
  /// every other tile stays as this layout has it (#691).
  ///
  /// An edit is made on the Home on screen, and the file may have moved
  /// on since it was read — a sync, a rename carried into an action. The
  /// edit then lands on what the file holds, not on the snapshot.
  HomeLayout withEdit({required HomeLayout from, required HomeLayout to}) {
    var next = this;
    for (final tile in from.tiles) {
      if (to[tile.id] == null) next = next.remove(tile.id);
    }
    for (final tile in to.tiles) {
      final before = from[tile.id];
      if (before == null || !_sameTile(before, tile)) next = next.put(tile);
    }
    return next;
  }

  static bool _sameTile(HomeTile a, HomeTile b) =>
      jsonEncode(a.toJson()) == jsonEncode(b.toJson());

  /// The file's object: one key per tile, in [tiles] order.
  Map<String, Object?> toJson() => {for (final t in tiles) t.id: t.toJson()};

  @override
  bool operator ==(Object other) =>
      other is HomeLayout && jsonEncode(toJson()) == jsonEncode(other.toJson());

  @override
  int get hashCode => jsonEncode(toJson()).hashCode;
}
