import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:niman/src/diagrams/builder/draft_part.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/ui/diagram_builder/builder_controller.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/diagram_builder/gantt_actions.dart';
import 'package:niman/src/ui/diagram_builder/gantt_date_field.dart';
import 'package:niman/src/ui/diagram_builder/selection_action.dart';
import 'package:niman/src/ui/diagram_builder/selection_menu.dart';
import 'package:niman/src/ui/strings.dart';

/// Under a Gantt chart's task (#1585): when it starts, how long it lasts and
/// how it stands, to edit while it is the selected one; else a line that
/// says from when to when it runs.
final class GanttTaskDetails extends StatelessWidget {
  /// What is under [task].
  const new({
    required this.controller,
    required this.task,
    required this.isOpen,
    super.key,
  });

  /// What is being built.
  final DiagramBuilderController controller;

  /// The task.
  final GanttTaskDraft task;

  /// Whether it is edited.
  final bool isOpen;

  GanttDraft get _chart => controller.draft as GanttDraft;

  void _set(GanttTaskDraft next, {Object? typing}) =>
      controller.update(_chart.withTask(next), typing: typing);

  void _select() => controller.select(DraftBox(task.key));

  bool get _startsOnDate => task.start != null && task.after.isEmpty;

  bool get _endsOnDate => task.lasts == null && task.until == null;

  @override
  Widget build(BuildContext context) => isOpen ? _fields() : _line(context);

  Widget _line(BuildContext context) {
    final theme = Theme.of(context);
    final chart = _chart;
    final place = chart.placeOf(task.key);
    final wrong =
        _startsOnDate && !chart.isDate(task.start!) ||
            _endsOnDate && !chart.isDate(task.end)
        ? AppStrings.diagramBuilderTaskDateInvalid(chart.format.text)
        : task.lasts != null && !task.isDuration
        ? AppStrings.diagramBuilderValueInvalid
        : null;
    String day(DateTime date) => chart.format.write(date);
    return Text(
      wrong ??
          (place == null
              ? ''
              : place.end == place.start
              ? day(place.start)
              : '${day(place.start)} – ${day(place.end)}'),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodySmall?.copyWith(
        color: wrong == null
            ? theme.colorScheme.onSurfaceVariant
            : theme.colorScheme.error,
      ),
    );
  }

  Widget _fields() {
    final chart = _chart;
    final actions = ganttTaskActions(controller, task.key);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectionMenuButton(
          key: const Key('task-starts'),
          action: ganttStartAction(controller, task.key),
        ),
        if (_startsOnDate)
          GanttDateField(
            chart: chart,
            value: task.start!,
            label: AppStrings.diagramBuilderTaskStarts,
            fieldKey: const Key('task-start-date'),
            onFocus: _select,
            onChanged: (text, {required isTyped}) => _set(
              task.withStart(text),
              typing: isTyped ? ('start', task.key) : null,
            ),
          ),
        SelectionMenuButton(
          key: const Key('task-ends'),
          action: ganttEndAction(controller, task.key),
        ),
        if (task.lasts case (final amount, final unit)) _lasts(amount, unit),
        if (_endsOnDate)
          GanttDateField(
            chart: chart,
            value: task.end,
            label: AppStrings.diagramBuilderTaskEnds,
            fieldKey: const Key('task-end-date'),
            onFocus: _select,
            onChanged: (text, {required isTyped}) => _set(
              task.copyWith(end: text),
              typing: isTyped ? ('end', task.key) : null,
            ),
          ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final action in actions)
              if (action.isOn case final on?)
                FilterChip(
                  key: Key('task-${action.name}'),
                  label: Text(action.label),
                  selected: on,
                  onSelected: (_) => action.onPressed!(),
                )
              else
                SelectionMenuButton(
                  key: Key('task-${action.name}'),
                  action: action,
                ),
          ],
        ),
      ],
    );
  }

  Widget _lasts(String amount, String unit) {
    SelectionChoice choice(String unit) => SelectionChoice(
      label: _unitName(unit),
      onChosen: () => _set(task.copyWith(end: '$amount$unit')),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DraftTextField(
            fieldKey: const Key('task-lasts'),
            value: amount,
            label: AppStrings.diagramBuilderTaskLasts,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            ],
            errorText: task.isDuration
                ? null
                : AppStrings.diagramBuilderValueInvalid,
            onFocus: _select,
            onChanged: (text) => _set(
              task.copyWith(end: '${text.replaceAll(',', '.')}$unit'),
              typing: ('lasts', task.key),
            ),
          ),
        ),
        Flexible(
          child: SelectionMenuButton(
            key: const Key('task-unit'),
            action: SelectionAction.menu(
              name: 'unit',
              label: _unitName(unit),
              icon: const Icon(Icons.schedule_outlined, size: 20),
              value: '',
              choices: [
                for (final other in const ['d', 'w', 'h', 'm']) choice(other),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _unitName(String unit) => switch (unit) {
    'd' => AppStrings.recurUnitDays,
    'w' => AppStrings.recurUnitWeeks,
    'h' => AppStrings.diagramBuilderTaskHours,
    'm' => AppStrings.diagramBuilderTaskMinutes,
    _ => unit,
  };
}
