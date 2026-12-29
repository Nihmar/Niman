/// The timeline of a project (#1596), in the place of its note's Overview: two
/// rails and a panel on a wide window, one list on a phone; or a row for each
/// of who is in it (#1597).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/timeline.dart';
import 'package:niman/src/projects/timeline_lanes.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/projects/story/story_text.dart';
import 'package:niman/src/ui/projects/timeline/timeline_actions.dart';
import 'package:niman/src/ui/projects/timeline/timeline_lanes_view.dart';
import 'package:niman/src/ui/projects/timeline/timeline_legend.dart';
import 'package:niman/src/ui/projects/timeline/timeline_list.dart';
import 'package:niman/src/ui/projects/timeline/timeline_panel.dart';
import 'package:niman/src/ui/projects/timeline/timeline_rails.dart';
import 'package:niman/src/ui/strings.dart';

/// The timeline of the project whose note is at a path.
final class TimelineBody extends StatefulWidget {
  /// The timeline of the project of the note at [path].
  const new({required this.sheets, required this.path, super.key});

  /// The projects of the library.
  final ProjectSheets sheets;

  /// The library-relative path of the project note.
  final String path;

  @override
  State<TimelineBody> createState() => _TimelineBodyState();
}

final class _TimelineBodyState extends State<TimelineBody> {
  ProjectTimeline? _timeline;
  int _asked = 0;
  String _view = _days;
  TimelineLanes? _lanes;

  /// The path of the note whose row a phone shows.
  String? _lane;

  /// The orders the timeline opens on; the other views are the kinds of its
  /// rows.
  static const String _days = 'days';
  static const String _plot = 'plot';

  /// How many times wider than the whole story on one screen; null for days
  /// all as wide.
  double? _zoom;

  /// The path of the calendar read in; null for the main one.
  String? _calendar;

  /// The day the panel shows.
  String? _selected;

  ProjectsState get _state => widget.sheets.state;

  @override
  void initState() {
    super.initState();
    _state.addListener(_follow);
    _follow();
  }

  @override
  void didUpdateWidget(TimelineBody old) {
    super.didUpdateWidget(old);
    if (old.path == widget.path) return;
    _timeline = null;
    _follow();
  }

  @override
  void dispose() {
    _state.removeListener(_follow);
    super.dispose();
  }

  void _follow() => unawaited(_read());

  Future<void> _read() async {
    final asked = ++_asked;
    final project = _state.projects.of(widget.path);
    final read = project == null ? null : await readTimeline(_state, project);
    final lanes = read == null ? null : await _readLanes(read);
    if (!mounted || asked != _asked) return;
    setState(() {
      _timeline = read;
      _lanes = lanes;
    });
  }

  /// The rows the view asks for; null for none.
  Future<TimelineLanes?> _readLanes(ProjectTimeline timeline) async {
    final kind = laneKindsOf(timeline)
        .where((kind) => kind.type == _view)
        .firstOrNull;
    final links = await _state.session.linkSource;
    return kind == null || links == null
        ? null
        : await readLanes(timeline, kind, timeline.notes, links);
  }

  void _show(String view) {
    _view = view;
    _follow();
  }

  StoryCalendar _reading(ProjectTimeline timeline) =>
      timeline.calendars.all
          .where((calendar) => calendar.path == _calendar)
          .firstOrNull ??
      timeline.calendars.main;

  @override
  Widget build(BuildContext context) {
    final timeline = _timeline;
    if (timeline == null) return const SizedBox.expand();
    final actions = TimelineActions(
      timeline: timeline,
      sheets: widget.sheets,
      reading: _reading(timeline),
    );
    return LayoutBuilder(
      key: const Key('timeline'),
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _bar(
              timeline,
              actions.reading,
              wide: wide,
              width: constraints.maxWidth - _panelWidth,
            ),
            Expanded(
              child: timeline.dated.isEmpty && timeline.undated.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          AppStrings.timelineAbout,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : wide
                  ? _wide(actions, constraints.maxWidth - _panelWidth)
                  : _narrow(actions),
            ),
          ],
        );
      },
    );
  }

  Widget _bar(
    ProjectTimeline timeline,
    StoryCalendar reading, {
    required bool wide,
    required double width,
  }) {
    final calendars = timeline.calendars.all;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _views(timeline, wide: wide),
          if (_lanes case final lanes?) ...[
            // With nobody to pick there is nothing in either.
            if (lanes.all.isEmpty)
              const SizedBox.shrink()
            else if (!wide)
              MenuChoiceButton<String?>(
                key: const Key('timeline-lane'),
                tooltip: lanes.kind.label,
                value: _laneOf(lanes)?.note?.path,
                options: [
                  for (final lane in lanes.all)
                    (lane.note!.path, lane.note!.name),
                ],
                itemKey: (path) => Key('timeline-lane-$path'),
                onChanged: (path) => setState(() => _lane = path),
              )
            else
              TextButton.icon(
                key: const Key('timeline-rows'),
                icon: const Icon(Icons.tune, size: 18),
                label: Text(AppStrings.timelineRows),
                onPressed: () => unawaited(_pickRows(timeline, lanes)),
              ),
            if (wide)
              TimelineLegend(timeline, rows: true, lead: lanes.kind.lead),
          ] else if (wide) ...[
            SegmentedButton<bool>(
              key: const Key('timeline-scale'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(AppStrings.timelineCompact),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(AppStrings.timelineToScale),
                ),
              ],
              selected: {_zoom != null},
              onSelectionChanged: (picked) =>
                  setState(() => _zoom = picked.single ? 1 : null),
            ),
            // Kept where they are while the days are all as wide.
            for (final more in [false, true])
              IconButton(
                key: Key('timeline-zoom-${more ? 'in' : 'out'}'),
                icon: Icon(more ? Icons.zoom_in : Icons.zoom_out),
                tooltip: more ? AppStrings.zoomIn : AppStrings.zoomOut,
                onPressed: switch (_zoom) {
                  // No day is wider than a card: there is no more past it.
                  final zoom?
                      when more
                          ? (_perDay(timeline, width) ?? 0) < _card.width
                          : zoom > 1 =>
                    () => setState(() => _zoom = more ? zoom * 2 : zoom / 2),
                  _ => null,
                },
              ),
            TimelineLegend(timeline),
          ],
          if (calendars.length > 1)
            MenuChoiceButton<int>(
              key: const Key('timeline-calendar'),
              value: calendars.indexOf(reading),
              options: [
                for (final (at, calendar) in calendars.indexed)
                  (at, storyCalendarName(calendar)),
              ],
              itemKey: (at) => Key('timeline-calendar-$at'),
              onChanged: (at) => setState(() => _calendar = calendars[at].path),
            ),
        ],
      ),
    );
  }

  /// Which way the timeline is shown.
  Widget _views(ProjectTimeline timeline, {required bool wide}) {
    final views = [
      if (wide)
        (
          _days,
          timeline.story
              ? AppStrings.timelineBoth
              : AppStrings.timelineChronology,
        )
      else ...[
        (_days, AppStrings.timelineChronology),
        if (timeline.manuscript != null) (_plot, AppStrings.timelinePlot),
      ],
      for (final kind in laneKindsOf(timeline)) (kind.type, kind.label),
    ];
    if (views.length < 2) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SegmentedButton<String>(
        key: const Key('timeline-which'),
        showSelectedIcon: false,
        segments: [
          for (final (view, label) in views)
            ButtonSegment(value: view, label: Text(label)),
        ],
        selected: {if (views.any((view) => view.$1 == _view)) _view else _days},
        onSelectionChanged: (picked) => _show(picked.single),
      ),
    );
  }

  Future<void> _pickRows(ProjectTimeline timeline, TimelineLanes lanes) async {
    final rows = await showTimelineRowsDialog(context, lanes);
    if (rows == null || !mounted) return;
    await TimelineActions(
      timeline: timeline,
      sheets: widget.sheets,
      reading: _reading(timeline),
    ).setLanes(context, lanes, rows);
  }

  TimelineLane? _laneOf(TimelineLanes lanes) =>
      lanes.all.where((lane) => lane.note!.path == _lane).firstOrNull ??
      lanes.lanes.where((lane) => lane.note != null).firstOrNull ??
      lanes.all.firstOrNull ??
      // The scenes that name nobody.
      lanes.lanes.firstOrNull;

  Widget _narrow(TimelineActions actions) {
    final lanes = _lanes;
    if (lanes == null) {
      return TimelineList(actions: actions, plot: _view == _plot);
    }
    final lane = _laneOf(lanes);
    final twice = {
      if (lanes.kind.many)
        for (final (one, two) in lane?.clashes ?? const <Never>[]) ...{
          one,
          two,
        },
    };
    return TimelineList(
      actions: actions,
      only: {...?lane?.items, ...lanes.crossing},
      say: (item) => twice.contains(item)
          ? AppStrings.timelineTwice
          : lane?.leads.contains(item) ?? false
          ? lanes.kind.lead
          : null,
    );
  }

  /// What the timeline has beside it on a wide window.
  static const double _panelWidth = 300;

  Size get _card =>
      TimelineRails.cardFor(MediaQuery.textScalerOf(context).scale(10) / 10);

  /// How wide a day is in [width], at the most as a card; null when the days
  /// are all as wide.
  double? _perDay(ProjectTimeline timeline, double width) {
    final dated = timeline.dated;
    final zoom = _zoom;
    if (zoom == null || dated.isEmpty) return null;
    final days = math.max(1, dated.last.day! - dated.first.day!);
    return math.min(
      _card.width,
      math.max(100, width - _card.width * 2) / days * zoom,
    );
  }

  Widget _wide(TimelineActions actions, double width) {
    final timeline = actions.timeline;
    final dated = timeline.dated;
    final selected = [
      ...dated,
      ...timeline.undated,
    ].where((item) => item.id == _selected).firstOrNull;
    void select(TimelineItem item) => setState(() => _selected = item.id);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 16),
            child: _lanes == null
                ? TimelineRails(
                    actions: actions,
                    perDay: _perDay(timeline, width),
                    selected: selected?.note.path,
                    onSelect: select,
                  )
                : TimelineLanesView(
                    lanes: _lanes!,
                    actions: actions,
                    selected: selected?.note.path,
                    onSelect: select,
                  ),
          ),
        ),
        TimelinePanel(actions: actions, selected: selected, onSelect: select),
      ],
    );
  }
}
