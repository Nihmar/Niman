/// The two rails of a timeline (#1596): what happens above, the book below, and
/// a line between the two places of each scene.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/projects/timeline.dart';
import 'package:niman/src/ui/projects/timeline/timeline_actions.dart';
import 'package:niman/src/ui/projects/timeline/timeline_card.dart';
import 'package:niman/src/ui/projects/timeline/timeline_layout.dart';
import 'package:niman/src/ui/strings.dart';

/// The rails, scrolled both ways; only the cards about the screen are built.
final class TimelineRails extends StatefulWidget {
  /// The rails of [actions]' timeline; [perDay] is how wide a day is to scale,
  /// null for days all as wide.
  const new({
    required this.actions,
    required this.perDay,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  /// What is done to the timeline, which it holds.
  final TimelineActions actions;

  /// How wide a day is; null when they are all as wide.
  final double? perDay;

  /// The path of the note the panel shows.
  final String? selected;

  /// Shows another in the panel.
  final ValueChanged<TimelineItem> onSelect;

  /// How large a card is, for a text [scale] as large.
  static Size cardFor(double scale) => Size(96 * scale, 74 * scale);

  @override
  State<TimelineRails> createState() => _TimelineRailsState();
}

final class _TimelineRailsState extends State<TimelineRails> {
  final ScrollController _across = ScrollController();
  final ScrollController _down = ScrollController();
  final GlobalKey _canvas = GlobalKey();
  final ValueNotifier<Rect> _window = ValueNotifier(Rect.zero);
  final ValueNotifier<double?> _dropDay = ValueNotifier(null);
  final ValueNotifier<double?> _dropTold = ValueNotifier(null);
  EdgeDraggingAutoScroller? _scroller;
  Size _seen = Size.zero;
  Size _size = Size.zero;

  late ChronologyLayout _chronology;
  late PlotLayout _plot;
  (ProjectTimeline, double?, Size, Object)? _laidOut;

  /// The cards built since the last build, for the window to keep as it moves.
  final Map<String, Widget> _cards = {};

  static const double _bandHeight = 34;
  static const double _barHeight = 20;
  static const double _least = 110;

  ProjectTimeline get _timeline => widget.actions.timeline;

  @override
  void initState() {
    super.initState();
    _across.addListener(_scrolled);
    _down.addListener(_scrolled);
  }

  @override
  void dispose() {
    _across.dispose();
    _down.dispose();
    _window.dispose();
    _dropDay.dispose();
    _dropTold.dispose();
    super.dispose();
  }

  Rect get _onScreen =>
      Offset(
        _across.hasClients ? _across.offset : 0,
        _down.hasClients ? _down.offset : 0,
      ) &
      _seen;

  /// Builds for another window only when what is seen is about to leave it.
  void _scrolled() {
    final seen = _onScreen;
    final now = _window.value;
    final all = Offset.zero & _size;
    final need = Rect.fromLTRB(
      math.max(all.left, seen.left - seen.width / 3),
      math.max(all.top, seen.top - seen.height / 3),
      math.min(all.right, seen.right + seen.width / 3),
      math.min(all.bottom, seen.bottom + seen.height / 3),
    );
    if (need.left < now.left ||
        need.top < now.top ||
        need.right > now.right ||
        need.bottom > now.bottom) {
      _window.value = windowOver(seen, _size);
    }
  }

  void _layOut(Size card) {
    final key = (_timeline, widget.perDay, card, widget.actions.reading);
    if (_laidOut == key) return;
    _laidOut = key;
    final items = _timeline.dated;
    final reading = widget.actions.reading;
    final read = {
      for (final item in items)
        item: _timeline.calendars.inCalendar(item.date!, reading) ?? item.date!,
    };
    final months = <int, Set<int>>{};
    for (final date in read.values) {
      (months[date.year] ??= {}).add(date.month);
    }
    String band(TimelineItem item) {
      final date = read[item]!;
      final year = '${date.year}'.replaceFirst('-', '−');
      return months[date.year]!.length == 1
          ? year
          : '$year · ${widget.actions.monthName(date.month)}';
    }

    _chronology = widget.perDay == null
        ? ChronologyLayout.compact(items, card: card, band: band)
        : ChronologyLayout.toScale(
            items,
            card: card,
            perDay: widget.perDay!,
            band: band,
          );
    _plot = PlotLayout.of(_timeline, card: card);
  }

  double get _top => _bandHeight + _chronology.barRows * _barHeight;

  @override
  Widget build(BuildContext context) {
    final card = TimelineRails.cardFor(
      MediaQuery.textScalerOf(context).scale(10) / 10,
    );
    _layOut(card);
    return LayoutBuilder(
      builder: (context, constraints) {
        _cards.clear();
        _seen = constraints.biggest;
        final chronology = _top + math.max(_chronology.height, card.height);
        final plot = _timeline.manuscript == null
            ? 0.0
            : card.height + _bandHeight;
        final height = math.max(
          _seen.height,
          chronology + (plot == 0 ? 0 : _least) + plot + 8,
        );
        _size = Size(
          math.max(
            _seen.width,
            math.max(_chronology.width, _plot.width) + card.width,
          ),
          height,
        );
        final plotTop = height - plot - 8;
        _window.value = windowOver(_onScreen, _size);
        return Scrollbar(
          controller: _across,
          child: SingleChildScrollView(
            controller: _down,
            child: SingleChildScrollView(
              key: const Key('timeline-rails'),
              controller: _across,
              scrollDirection: Axis.horizontal,
              child: DragTarget<TimelineItem>(
                onMove: (details) => _over(details, plotTop, plot),
                onLeave: (_) => _left(),
                onAcceptWithDetails: (details) =>
                    _dropped(details, plotTop, plot),
                builder: (context, _, _) => SizedBox.fromSize(
                  key: _canvas,
                  size: _size,
                  child: Stack(
                    children: [
                      ValueListenableBuilder(
                        valueListenable: _window,
                        builder: (context, window, _) => SizedBox.fromSize(
                          size: _size,
                          child: Stack(
                            children: _drawn(context, window, card, plotTop),
                          ),
                        ),
                      ),
                      _mark(_dropDay, 0, chronology),
                      _mark(_dropTold, plotTop, plotTop + card.height),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double? _dayMark(double x) {
    final days = _chronology.dayAt(x);
    if (days == null) return null;
    if (_chronology.perDay != null) return x;
    final pitch = _chronology.card.width + ChronologyLayout.gap;
    if (days.from == days.to) {
      return _chronology.columns.indexOf(days.from) * pitch;
    }
    final after = _chronology.columns.indexWhere((day) => day >= days.to);
    return (after < 0 ? _chronology.columns.length : after) * pitch -
        ChronologyLayout.gap / 2;
  }

  /// Where the left edge of a card held as [details] is, and whether it is over
  /// the book, [plot] tall from [plotTop] on.
  ({double x, bool told}) _at(
    DragTargetDetails<TimelineItem> details,
    double plotTop,
    double plot,
  ) {
    final box = _canvas.currentContext!.findRenderObject()! as RenderBox;
    final at = box.globalToLocal(details.offset);
    final middle = at.dy + _chronology.card.height / 2;
    return (x: at.dx, told: plot > 0 && middle > plotTop - _least / 2);
  }

  /// Where [item] with its left edge at [x] is told; null for what is not, and
  /// with no chapter to be told in.
  BookSpot? _spotOf(double x, TimelineItem item) => item.isScene
      ? _plot.spotAt(
          x + _chronology.card.width / 2,
          moved: _timeline.toldAt(item.note.path)?.line,
        )
      : null;

  void _over(
    DragTargetDetails<TimelineItem> details,
    double plotTop,
    double plot,
  ) {
    final item = details.data;
    final (:x, :told) = _at(details, plotTop, plot);
    final spot = told ? _spotOf(x, item) : null;
    _dropDay.value = told ? null : _dayMark(x);
    _dropTold.value = spot == null
        ? null
        : _plot.markOf(spot, moved: _timeline.toldAt(item.note.path)?.line);
    (_scroller ??= EdgeDraggingAutoScroller(
      Scrollable.of(_canvas.currentContext!),
      velocityScalar: 30,
    )).startAutoScrollIfNecessary(details.offset & _chronology.card);
  }

  void _left() {
    _dropDay.value = null;
    _dropTold.value = null;
    _scroller?.stopAutoScroll();
  }

  void _dropped(
    DragTargetDetails<TimelineItem> details,
    double plotTop,
    double plot,
  ) {
    _left();
    final item = details.data;
    final (:x, :told) = _at(details, plotTop, plot);
    if (told) {
      final spot = _spotOf(x, item);
      if (spot != null) {
        unawaited(widget.actions.moveTold(context, item, spot));
      }
      return;
    }
    final days = _chronology.dayAt(x);
    unawaited(
      days == null
          ? widget.actions.askDate(context, item)
          : widget.actions.putOn(context, item, days),
    );
  }

  Widget _mark(ValueNotifier<double?> at, double top, double bottom) =>
      ValueListenableBuilder(
        valueListenable: at,
        builder: (context, x, _) => x == null
            ? const SizedBox.shrink()
            : Positioned(
                left: x - 1.5,
                top: top,
                width: 3,
                height: bottom - top,
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
      );

  /// The bands, the bars, the lines and the cards of [window].
  List<Widget> _drawn(
    BuildContext context,
    Rect window,
    Size card,
    double plotTop,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final actions = widget.actions;
    bool across(double x, double width) =>
        x < window.right && x + width > window.left;
    final head = theme.textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w600,
    );
    // To scale two names can want the same place: the first has it.
    var free = double.negativeInfinity;
    final bands = <Widget>[];
    for (final (:name, :x, :width) in _chronology.bands) {
      if (x < free) continue;
      free = x + math.max(width, card.width);
      if (!across(x, free - x)) continue;
      bands.add(_band(x, 0, math.max(width, card.width), name, head, scheme));
    }
    return [
      ...bands,
      for (final (:item, :x, :width, :row) in _chronology.bars)
        if (across(x, width))
          Positioned(
            key: Key('timeline-bar-${item.id}'),
            left: x,
            top: _bandHeight + row * _barHeight,
            width: width,
            height: _barHeight - 4,
            child: GestureDetector(
              onTap: () => widget.onSelect(item),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.happening.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    item.note.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ),
            ),
          ),
      if (_timeline.manuscript != null) ...[
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _LinesPainter(
                lines: _linesIn(window, card, plotTop, scheme),
                plain: scheme.primary,
                other: scheme.outOfOrder,
              ),
            ),
          ),
        ),
        for (final (at, scene) in _plot.told.indexed)
          if (across(_plot.spots[at], card.width))
            _cards['told-$at'] ??= Positioned(
              key: ValueKey('told-$at'),
              left: _plot.spots[at],
              top: plotTop,
              width: card.width,
              height: card.height,
              child: _told(context, scene, card),
            ),
        for (final (:chapter, :x, :width) in _plot.chapters)
          if (across(x, width))
            Positioned(
              left: x,
              top: plotTop + card.height + 6,
              width: width,
              child: _bandText(chapter.name, head, scheme),
            ),
      ],
      for (final (at, item) in _chronology.items.indexed)
        if (_chronology.spots[at] case final spot
            when across(spot.dx, card.width) &&
                spot.dy + _top < window.bottom &&
                spot.dy + _top + card.height > window.top)
          _cards['day-$at'] ??= Positioned(
            key: ValueKey('day-$at'),
            left: spot.dx,
            top: _top + spot.dy,
            width: card.width,
            height: card.height,
            child: Semantics(
              hint: timelineKindText(_timeline, item),
              child: TimelineDraggable(
                item: item,
                size: card,
                child: TimelineCard(
                  key: Key('timeline-day-${item.id}'),
                  name: item.happens
                      ? item.note.name
                      : '${item.note.name} · ${item.field.label}',
                  about: actions.dateText(item.date!, year: false),
                  accent: _accentOf(item, scheme),
                  event: !item.isScene,
                  selected: widget.selected == item.note.path,
                  onTap: () => widget.onSelect(item),
                ),
              ),
            ),
          ),
    ];
  }

  Color? _accentOf(TimelineItem item, ColorScheme scheme) =>
      timelineKindText(_timeline, item) == null ? null : scheme.outOfOrder;

  Widget _told(BuildContext context, ToldScene scene, Size card) {
    final item = scene.item;
    final path = scene.note?.path;
    final face = TimelineCard(
      key: Key('timeline-told-${scene.line.number}'),
      name: scene.note?.name ?? scene.line.text,
      about: '${scene.line.number}',
      accent: item == null
          ? null
          : _accentOf(item, Theme.of(context).colorScheme),
      selected: path != null && widget.selected == path,
      onTap: () => item == null ? null : widget.onSelect(item),
    );
    return item == null
        ? Opacity(opacity: 0.6, child: face)
        : TimelineDraggable(item: item, size: card, child: face);
  }

  Widget _band(
    double x,
    double top,
    double width,
    String name,
    TextStyle? style,
    ColorScheme scheme,
  ) => Positioned(
    left: x,
    top: top,
    width: width,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
        const SizedBox(height: 4),
        Container(height: 2, color: scheme.outlineVariant),
      ],
    ),
  );

  Widget _bandText(String name, TextStyle? style, ColorScheme scheme) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(height: 2, color: scheme.outlineVariant),
      const SizedBox(height: 4),
      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
    ],
  );

  /// The lines that cross [window]: from a card above to the same one below.
  List<({Offset from, Offset to, bool other, bool selected})> _linesIn(
    Rect window,
    Size card,
    double plotTop,
    ColorScheme scheme,
  ) {
    final above = <String, Offset>{
      for (final (at, item) in _chronology.items.indexed)
        if (item.isScene && item.happens) item.note.path: _chronology.spots[at],
    };
    return [
      for (final (at, scene) in _plot.told.indexed)
        if (above[scene.note?.path] case final spot?)
          if (math.min(spot.dx, _plot.spots[at]) < window.right &&
              math.max(spot.dx, _plot.spots[at]) + card.width > window.left)
            (
              from: Offset(
                spot.dx + card.width / 2,
                _top + spot.dy + card.height,
              ),
              to: Offset(_plot.spots[at] + card.width / 2, plotTop),
              other: _timeline.outOfOrder.contains(scene.note!.path),
              selected: widget.selected == scene.note!.path,
            ),
    ];
  }
}

final class _LinesPainter extends CustomPainter {
  const new({required this.lines, required this.plain, required this.other});

  final List<({Offset from, Offset to, bool other, bool selected})> lines;
  final Color plain;
  final Color other;

  @override
  void paint(Canvas canvas, Size size) {
    final any = lines.any((line) => line.selected);
    for (final line in lines) {
      final middle = (line.from.dy + line.to.dy) / 2;
      canvas.drawPath(
        Path()
          ..moveTo(line.from.dx, line.from.dy)
          ..cubicTo(
            line.from.dx,
            middle,
            line.to.dx,
            middle,
            line.to.dx,
            line.to.dy,
          ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = line.selected ? 2.5 : 1.5
          ..color = (line.other ? other : plain).withValues(
            alpha: line.selected ? 1 : (any ? 0.25 : 0.5),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_LinesPainter old) =>
      old.lines != lines || old.plain != plain || old.other != other;
}

/// What the colours of a timeline mean.
final class TimelineLegend extends StatelessWidget {
  /// The legend.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    Widget entry(Color color, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 5),
        Text(text, style: theme.textTheme.labelSmall),
      ],
    );
    return Wrap(
      spacing: 14,
      children: [
        entry(scheme.outOfOrder, AppStrings.timelineOutOfOrder),
        entry(scheme.happening, AppStrings.novelEvent),
      ],
    );
  }
}
