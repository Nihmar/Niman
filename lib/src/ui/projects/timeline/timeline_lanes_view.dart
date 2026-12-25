/// The timeline by who is in it (#1597): a row for each character or place, a
/// column for each thing that happens, and what is in two scenes at once.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:niman/src/projects/timeline.dart';
import 'package:niman/src/projects/timeline_lanes.dart';
import 'package:niman/src/ui/projects/timeline/timeline_actions.dart';
import 'package:niman/src/ui/projects/timeline/timeline_card.dart';
import 'package:niman/src/ui/projects/timeline/timeline_layout.dart';
import 'package:niman/src/ui/projects/timeline/timeline_rails.dart';
import 'package:niman/src/ui/strings.dart';

/// The rows, their names always on screen.
final class TimelineLanesView extends StatefulWidget {
  /// The rows of [lanes].
  const new({
    required this.lanes,
    required this.actions,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  /// The rows.
  final TimelineLanes lanes;

  /// What is done to the timeline.
  final TimelineActions actions;

  /// The path of the note the panel shows.
  final String? selected;

  /// Shows another in the panel.
  final ValueChanged<TimelineItem> onSelect;

  @override
  State<TimelineLanesView> createState() => _TimelineLanesViewState();
}

final class _TimelineLanesViewState extends State<TimelineLanesView> {
  final ScrollController _across = ScrollController();
  final ValueNotifier<(int, int)> _columns = ValueNotifier((0, 0));
  double _seen = 0;
  double _pitch = 1;

  @override
  void initState() {
    super.initState();
    _across.addListener(_scrolled);
  }

  @override
  void dispose() {
    _across.dispose();
    _columns.dispose();
    super.dispose();
  }

  /// The columns to build, two screens' worth about the one shown: the same
  /// until what is shown is about to leave them.
  void _scrolled() {
    final (from, to) = _columns.value;
    final at = _across.hasClients ? _across.offset : 0.0;
    final first = math.max(0, (at / _pitch).floor() - 1);
    final last = ((at + _seen) / _pitch).ceil() + 1;
    if (first >= from && last <= to) return;
    final more = (_seen / _pitch / 2).ceil();
    _columns.value = (math.max(0, first - more), last + more);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lanes = widget.lanes;
    final card = TimelineRails.cardFor(
      MediaQuery.textScalerOf(context).scale(10) / 10,
    );
    _pitch = card.width + ChronologyLayout.gap;
    final high = card.height + 12;
    final shown = {
      ...lanes.crossing,
      for (final lane in lanes.lanes) ...lane.items,
    };
    final columns = [
      for (final item in widget.actions.timeline.dated)
        if (shown.contains(item)) item,
    ];
    final column = {for (final (at, item) in columns.indexed) item: at};
    final clashes = lanes.clashes;
    final twice = <(TimelineLane, TimelineItem)>{
      for (final (lane, (one, two)) in clashes) ...{(lane, one), (lane, two)},
    };
    final top = lanes.crossing.isEmpty ? 0.0 : high;
    final width = columns.length * _pitch;
    final height = top + lanes.lanes.length * high;
    Widget name(String text) => SizedBox(
      height: high,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          text,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall,
        ),
      ),
    );
    Widget cell(
      TimelineItem item,
      double y, {
      bool lead = false,
      bool two = false,
    }) => Positioned(
      left: column[item]! * _pitch,
      top: y + 6,
      width: card.width,
      height: card.height,
      child: Semantics(
        hint: two ? AppStrings.timelineTwice : null,
        child: TimelineCard(
          key: Key('timeline-lane-${(y / high).round()}-${item.id}'),
          name: item.note.name,
          about: widget.actions.dateText(
            item.date!,
            // Where it changes, and no more.
            year: switch (column[item]!) {
              0 => true,
              final at => columns[at - 1].date!.year != item.date!.year,
            },
          ),
          accent: two ? scheme.error : null,
          event: widget.actions.timeline.isEvent(item),
          hollow: !lead,
          selected: widget.selected == item.note.path,
          onTap: () => widget.onSelect(item),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Over the rows: under them, the message of what was done covers it.
        if (clashes.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 132),
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 6),
              itemCount: clashes.length,
              itemBuilder: (context, at) =>
                  _clash(context, clashes[at].$1, clashes[at].$2),
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 128,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (lanes.crossing.isNotEmpty)
                        name(AppStrings.novelEvent),
                      for (final lane in lanes.lanes)
                        name(lane.note?.name ?? '—'),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      _seen = constraints.maxWidth;
                      _columns.value = (0, 0);
                      _scrolled();
                      return Scrollbar(
                        controller: _across,
                        child: SingleChildScrollView(
                          key: const Key('timeline-lanes'),
                          controller: _across,
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: math.max(width, _seen),
                            height: height,
                            child: ValueListenableBuilder(
                              valueListenable: _columns,
                              builder: (context, seen, _) {
                                bool on(TimelineItem item) =>
                                    column[item]! >= seen.$1 &&
                                    column[item]! <= seen.$2;
                                return Stack(
                                  children: [
                                    for (final (at, _) in lanes.lanes.indexed)
                                      Positioned(
                                        left: 0,
                                        right: 0,
                                        top: top + at * high,
                                        height: 1,
                                        child: ColoredBox(
                                          color: scheme.outlineVariant,
                                        ),
                                      ),
                                    for (final item in lanes.crossing)
                                      if (on(item)) ...[
                                        Positioned(
                                          left: column[item]! * _pitch,
                                          top: 6,
                                          width: card.width,
                                          bottom: 0,
                                          child: ColoredBox(
                                            color: scheme.happening.withValues(
                                              alpha: 0.12,
                                            ),
                                          ),
                                        ),
                                        cell(item, 0),
                                      ],
                                    for (final (at, lane)
                                        in lanes.lanes.indexed)
                                      for (final item in lane.items)
                                        if (on(item))
                                          cell(
                                            item,
                                            top + at * high,
                                            lead:
                                                lane.note == null ||
                                                lanes.kind.lead == null ||
                                                lane.leads.contains(item),
                                            two: twice.contains((lane, item)),
                                          ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _clash(
    BuildContext context,
    TimelineLane lane,
    (TimelineItem, TimelineItem) scenes,
  ) {
    final (one, two) = scenes;
    final scheme = Theme.of(context).colorScheme;
    return Row(
      key: Key('timeline-clash-${lane.note!.path}-${two.note.path}'),
      children: [
        Icon(Icons.warning_amber_outlined, size: 18, color: scheme.error),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${AppStrings.timelineTwice}: ${lane.note!.name}, '
            '${widget.actions.dateText(one.date!.at(null))} — '
            '${one.note.name}, ${two.note.name}',
          ),
        ),
        TextButton(
          onPressed: () => unawaited(
            widget.actions.askDate(
              context,
              two.date!.minutes == null ? two : one,
            ),
          ),
          child: Text(AppStrings.timelineSetTime),
        ),
      ],
    );
  }
}

/// Asks which notes of [lanes] have a row, and in what order; null when it was
/// given up, none for them all.
Future<List<String>?> showTimelineRowsDialog(
  BuildContext context,
  TimelineLanes lanes,
) => showDialog<List<String>>(
  context: context,
  builder: (context) => _RowsDialog(lanes),
);

final class _RowsDialog extends StatefulWidget {
  const new(this.lanes);

  final TimelineLanes lanes;

  @override
  State<_RowsDialog> createState() => _RowsDialogState();
}

final class _RowsDialogState extends State<_RowsDialog> {
  late final Set<String> _on = {
    for (final lane in widget.lanes.lanes) ?lane.note?.path,
  };
  late final List<TimelineLane> _rows = [
    for (final lane in widget.lanes.lanes)
      if (lane.note != null) lane,
    for (final lane in widget.lanes.all)
      if (!_on.contains(lane.note!.path)) lane,
  ];

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.lanes.kind.label),
    contentPadding: const EdgeInsets.symmetric(vertical: 12),
    content: SizedBox(
      width: 380,
      height: 420,
      child: ReorderableListView.builder(
        buildDefaultDragHandles: false,
        itemCount: _rows.length,
        onReorderItem: (from, to) =>
            setState(() => _rows.insert(to, _rows.removeAt(from))),
        itemBuilder: (context, at) {
          final lane = _rows[at];
          final path = lane.note!.path;
          return CheckboxListTile(
            key: Key('timeline-row-pick-$path'),
            controlAffinity: ListTileControlAffinity.leading,
            value: _on.contains(path),
            onChanged: (on) =>
                setState(() => on! ? _on.add(path) : _on.remove(path)),
            title: Text(lane.note!.name),
            subtitle: Text('${lane.items.length}'),
            secondary: ReorderableDragStartListener(
              index: at,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.drag_indicator),
              ),
            ),
          );
        },
      ),
    ),
    actions: [
      TextButton(
        key: const Key('timeline-rows-all'),
        onPressed: () => Navigator.pop(context, const <String>[]),
        child: Text(AppStrings.timelineAllRows),
      ),
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppStrings.actionCancel),
      ),
      FilledButton(
        key: const Key('timeline-rows-ok'),
        onPressed: () => Navigator.pop(context, [
          for (final lane in _rows)
            if (_on.contains(lane.note!.path)) lane.note!.path,
        ]),
        child: Text(AppStrings.actionOk),
      ),
    ],
  );
}
