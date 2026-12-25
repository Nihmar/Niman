/// Where everything on a timeline is (#1596), before it is drawn: the days
/// across, what happens on them, and the book under them.
library;

import 'dart:math' as math;
import 'dart:ui' show Offset, Rect, Size;

import 'package:meta/meta.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/timeline.dart';

/// A name over a stretch of the rail.
typedef TimelineBand = ({String name, double x, double width});

/// What lasts, as a bar over the days it does.
typedef TimelineBar = ({TimelineItem item, double x, double width, int row});

/// The rail of what happens.
@immutable
final class ChronologyLayout {
  /// Every day that has something as wide as the others, side by side.
  factory compact(
    List<TimelineItem> items, {
    required Size card,
    required String Function(TimelineItem item) band,
  }) {
    final columns = <int>[];
    final spots = <Offset>[];
    var row = 0;
    for (final item in items) {
      if (columns.lastOrNull == item.day) {
        row++;
      } else {
        columns.add(item.day!);
        row = 0;
      }
      spots.add(_at(columns.length - 1, row, card));
    }
    double endOf(int day) {
      var column = columns.length - 1;
      while (columns[column] > day) {
        column--;
      }
      return column * (card.width + gap) + card.width;
    }

    return ChronologyLayout._(
      items: items,
      spots: spots,
      columns: columns,
      perDay: null,
      card: card,
      bands: _bandsOf(items, spots, card, band),
      bars: _barsOf(items, spots, endOf),
    );
  }

  /// Every day [perDay] wide: the ones on top of one another are put one under
  /// the other.
  factory toScale(
    List<TimelineItem> items, {
    required Size card,
    required double perDay,
    required String Function(TimelineItem item) band,
  }) {
    final first = items.firstOrNull?.day ?? 0;
    final spots = <Offset>[];
    // Where each row is free from.
    final rows = <double>[];
    for (final item in items) {
      final x = (item.day! - first) * perDay;
      var row = rows.indexWhere((free) => free <= x);
      if (row < 0) {
        row = rows.length;
        rows.add(0);
      }
      rows[row] = x + card.width + gap;
      spots.add(Offset(x, row * (card.height + gap)));
    }
    return ChronologyLayout._(
      items: items,
      spots: spots,
      columns: const [],
      perDay: perDay,
      card: card,
      bands: _bandsOf(items, spots, card, band),
      bars: _barsOf(items, spots, (day) => (day - first) * perDay),
    );
  }

  const new _({
    required this.items,
    required this.spots,
    required this.columns,
    required this.perDay,
    required this.card,
    required this.bands,
    required this.bars,
  });

  /// The space between two cards.
  static const double gap = 6;

  static Offset _at(int column, int row, Size card) =>
      Offset(column * (card.width + gap), row * (card.height + gap));

  /// What happens, in its order.
  final List<TimelineItem> items;

  /// Where the card of each of [items] is.
  final List<Offset> spots;

  /// The days across, when they are all as wide.
  final List<int> columns;

  /// How wide a day is, to scale; null when they are all as wide.
  final double? perDay;

  /// How large a card is.
  final Size card;

  /// The years, and the months of those that have several.
  final List<TimelineBand> bands;

  /// What lasts.
  final List<TimelineBar> bars;

  /// How wide it is.
  double get width => [
    for (final spot in spots) spot.dx + card.width,
    for (final bar in bars) bar.x + bar.width,
  ].fold(0, math.max);

  /// How tall its cards are together.
  double get height =>
      spots.fold(0, (most, spot) => math.max(most, spot.dy + card.height));

  /// How many rows its bars take.
  int get barRows => bars.fold(0, (most, bar) => math.max(most, bar.row + 1));

  /// The day a card is on when its left edge is at [x]: `on` is one, and two
  /// days apart mean somewhere between them. Null with nothing to go by.
  ({int from, int to})? dayAt(double x) {
    if (items.isEmpty) return null;
    if (perDay case final perDay?) {
      final day = items.first.day! + (x / perDay).round();
      return (from: day, to: day);
    }
    final pitch = card.width + gap;
    final column = (x / pitch).round();
    if (x < -pitch * 0.3) {
      return (from: columns.first - 2, to: columns.first);
    }
    if (column >= columns.length) {
      return (from: columns.last, to: columns.last + 2);
    }
    final off = x / pitch - column;
    if (off.abs() <= 0.3) return (from: columns[column], to: columns[column]);
    final left = off < 0 ? column - 1 : column;
    if (left + 1 >= columns.length) {
      return (from: columns.last, to: columns.last + 2);
    }
    final (from, to) = (columns[left], columns[left + 1]);
    // No day between them: the nearer.
    return to - from > 1
        ? (from: from, to: to)
        : (from: columns[column], to: columns[column]);
  }

  static List<TimelineBand> _bandsOf(
    List<TimelineItem> items,
    List<Offset> spots,
    Size card,
    String Function(TimelineItem item) band,
  ) {
    final out = <TimelineBand>[];
    for (final (at, item) in items.indexed) {
      final name = band(item);
      final x = spots[at].dx;
      if (out.lastOrNull case final last? when last.name == name) {
        out.last = (name: name, x: last.x, width: x + card.width - last.x);
      } else {
        out.add((name: name, x: x, width: card.width));
      }
    }
    return out;
  }

  static List<TimelineBar> _barsOf(
    List<TimelineItem> items,
    List<Offset> spots,
    double Function(int day) endOf,
  ) {
    final rows = <double>[];
    return [
      for (final (at, item) in items.indexed)
        if (item.untilDay case final until?)
          () {
            final x = spots[at].dx;
            final end = math.max(endOf(until), x + 24);
            var row = rows.indexWhere((free) => free <= x);
            if (row < 0) {
              row = rows.length;
              rows.add(0);
            }
            rows[row] = end + gap;
            return (item: item, x: x, width: end - x, row: row);
          }(),
    ];
  }
}

/// The rail of the book.
@immutable
final class PlotLayout {
  /// The scenes of [timeline] side by side, under their chapters.
  factory of(ProjectTimeline timeline, {required Size card}) {
    final pitch = card.width + ChronologyLayout.gap;
    final spots = <double>[];
    final chapters = <({ManuscriptChapter chapter, double x, double width})>[];
    var x = 0.0;
    final all = timeline.manuscript?.manuscript.chapters;
    for (final chapter in all ?? const <ManuscriptChapter>[]) {
      final from = x;
      for (final _ in chapter.scenes) {
        spots.add(x);
        x += pitch;
      }
      // One with no scene has room for the first.
      if (x == from) x += pitch;
      chapters.add((
        chapter: chapter,
        x: from,
        width: x - from - ChronologyLayout.gap,
      ));
    }
    return PlotLayout._(
      told: timeline.told,
      spots: spots,
      chapters: chapters,
      card: card,
    );
  }

  const new _({
    required this.told,
    required this.spots,
    required this.chapters,
    required this.card,
  });

  /// The scenes, in the order they are told.
  final List<ToldScene> told;

  /// Where the card of each of [told] is.
  final List<double> spots;

  /// The chapters.
  final List<({ManuscriptChapter chapter, double x, double width})> chapters;

  /// How large a card is.
  final Size card;

  /// How wide it is.
  double get width =>
      chapters.isEmpty ? 0 : chapters.last.x + chapters.last.width;

  /// Where a scene dropped with its middle at [x] goes; null without a chapter.
  BookSpot? spotAt(double x, {ManuscriptLine? moved}) {
    if (chapters.isEmpty) return null;
    final at = chapters.lastIndexWhere((chapter) => chapter.x <= x);
    final chapter = chapters[math.max(at, 0)].chapter;
    ToldScene? over;
    for (final (index, scene) in told.indexed) {
      if (scene.line.chapter != chapter.index) continue;
      if (over != null && spots[index] > x) break;
      over = scene;
    }
    if (over == null) return spotAtEnd(chapter, moved: moved);
    final left = spots[told.indexOf(over)];
    return spotBeside(
      over.line,
      moved: moved,
      after: x > left + card.width / 2,
    );
  }

  /// Where the mark of a drop at [spot] is drawn.
  double markOf(BookSpot spot, {ManuscriptLine? moved}) {
    const gap = ChronologyLayout.gap / 2;
    double? end;
    var seen = 0;
    for (final (index, scene) in told.indexed) {
      if (scene.line.chapter != spot.chapter || scene.line == moved) continue;
      if (seen >= spot.index) return spots[index] - gap;
      seen = scene.line.index + (_under(moved, scene.line) ? 0 : 1);
      end = spots[index] + card.width + gap;
    }
    return end ?? chapters[spot.chapter].x;
  }

  static bool _under(ManuscriptLine? moved, ManuscriptLine line) =>
      moved != null &&
      moved.chapter == line.chapter &&
      moved.index < line.index;
}

/// The part of [size] on screen, and what is about to be: cards are built for
/// it, and not again until less than half a screen of it is left.
Rect windowOver(Rect seen, Size size) => Rect.fromLTRB(
  math.max(0, seen.left - seen.width),
  math.max(0, seen.top - seen.height),
  math.min(size.width, seen.right + seen.width),
  math.min(size.height, seen.bottom + seen.height),
);
