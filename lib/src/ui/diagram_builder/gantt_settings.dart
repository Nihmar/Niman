import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/diagrams/gantt_dates.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/builder_heading.dart';
import 'package:niman/src/ui/diagram_builder/gantt_date_field.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/diagram_builder/selection_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// What is set for a whole Gantt chart (#1585): the days no task counts, and
/// how its axis writes a date.
final class GanttSettings extends StatelessWidget {
  /// The settings of [controller]'s chart.
  const new({required this.controller, super.key});

  /// What is being built.
  final DiagramBuilderController controller;

  GanttDraft get _chart => controller.draft as GanttDraft;

  /// The ways to write a date the axis offers, the default first.
  static const List<String> _formats = [
    '',
    '%d/%m',
    '%m/%d',
    '%d %b',
    '%b %d',
    '%b %Y',
    '%H:%M',
  ];

  Future<void> _addDate(BuildContext context) async {
    final date = await pickGanttDate(
      context,
      _chart,
      _chart.placed?.firstOrNull?.start,
    );
    if (date == null || _chart.daysOff.dates.contains(date)) return;
    _setDates([..._chart.daysOff.dates, date]);
  }

  void _setDates(List<String> dates) => controller.update(
    _chart.withDaysOff((
      weekends: _chart.daysOff.weekends,
      weekdays: _chart.daysOff.weekdays,
      dates: dates,
    )),
  );

  @override
  Widget build(BuildContext context) {
    final chart = _chart;
    final names = AppStrings.weekdayNamesShort;
    final off = [for (var day = 1; day <= 7; day++) chart.isOff(day)];
    // With no day left to work no task would ever end.
    final isLast = off.where((off) => off).length == 6;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BuilderHeading(text: AppStrings.diagramBuilderDaysOff),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 6,
            children: [
              for (final (i, off) in off.indexed)
                FilterChip(
                  key: Key('gantt-off-${i + 1}'),
                  label: Text(names[i]),
                  selected: off,
                  onSelected: isLast && !off
                      ? null
                      : (_) => controller.update(_chart.toggleWeekday(i + 1)),
                ),
              for (final date in chart.daysOff.dates)
                InputChip(
                  label: Text(date),
                  onDeleted: () => _setDates([
                    for (final other in _chart.daysOff.dates)
                      if (other != date) other,
                  ]),
                ),
              ActionChip(
                key: const Key('gantt-add-day-off'),
                avatar: const Icon(Icons.add),
                label: Text(AppStrings.diagramBuilderDayOff),
                onPressed: chart.canTakeDayOff
                    ? () => unawaited(_addDate(context))
                    : null,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: SelectionMenuButton(
            key: const Key('gantt-axis'),
            action: _axis(chart),
          ),
        ),
      ],
    );
  }

  /// The formats are shown by what they write.
  SelectionAction _axis(GanttDraft chart) {
    final day = chart.placed?.firstOrNull?.start ?? DateTime.utc(2026, 1, 31);
    String shown(String format) =>
        formatGanttDate(day, format.isEmpty ? '%Y-%m-%d' : format);
    return SelectionAction.menu(
      name: 'axis',
      label: AppStrings.diagramBuilderAxisFormat,
      icon: const Icon(Icons.date_range_outlined, size: 20),
      value: shown(chart.axisFormat),
      choices: [
        for (final format in {..._formats, chart.axisFormat})
          SelectionChoice(
            label: shown(format),
            isCurrent: format == chart.axisFormat,
            onChosen: () => controller.update(_chart.withAxisFormat(format)),
          ),
      ],
    );
  }
}
