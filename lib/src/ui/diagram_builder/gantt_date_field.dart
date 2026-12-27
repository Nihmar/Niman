import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/diagrams/builder/gantt_draft.dart';
import 'package:niman/src/ui/diagram_builder/draft_text_field.dart';
import 'package:niman/src/ui/os_pickers.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for a day, from [day] on, and answers it written as [chart] writes
/// its dates; [day]'s hour stays.
Future<String?> pickGanttDate(
  BuildContext context,
  GanttDraft chart,
  DateTime? day,
) async {
  final now = DateTime.now();
  final first = DateTime(1900);
  final last = DateTime(2200, 12, 31);
  final from = day == null || day.isBefore(first) || day.isAfter(last)
      ? DateTime(now.year, now.month, now.day)
      : DateTime(day.year, day.month, day.day);
  final picked = await showDayPicker(
    context,
    initialDate: from,
    firstDate: first,
    lastDate: last,
  );
  return picked == null
      ? null
      : chart.format.write(
          DateTime.utc(
            picked.year,
            picked.month,
            picked.day,
            day?.hour ?? 0,
            day?.minute ?? 0,
          ),
        );
}

/// A date of a Gantt chart's task, typed as the chart writes its dates or
/// chosen from a calendar.
final class GanttDateField extends StatelessWidget {
  /// The field of [value], called [label].
  const new({
    required this.chart,
    required this.value,
    required this.label,
    required this.fieldKey,
    required this.onFocus,
    required this.onChanged,
    super.key,
  });

  /// The chart.
  final GanttDraft chart;

  /// The date as written.
  final String value;

  /// What it is the date of.
  final String label;

  /// The key of the field, for the tests.
  final Key fieldKey;

  /// Called when the field takes the focus.
  final VoidCallback onFocus;

  /// Called with the date as written, chosen at once or as it is typed.
  final void Function(String text, {required bool isTyped}) onChanged;

  Future<void> _pick(BuildContext context) async {
    final date = await pickGanttDate(context, chart, chart.format.read(value));
    if (date != null) onChanged(date, isTyped: false);
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: DraftTextField(
          fieldKey: fieldKey,
          value: value,
          label: label,
          errorText: chart.isDate(value)
              ? null
              : AppStrings.diagramBuilderTaskDateInvalid(chart.format.text),
          onFocus: onFocus,
          onChanged: (text) => onChanged(text.trim(), isTyped: true),
          says: (text) => text.trim() == value,
        ),
      ),
      IconButton(
        tooltip: AppStrings.diagramBuilderTaskOnDate,
        icon: const Icon(Icons.calendar_today_outlined),
        onPressed: () => unawaited(_pick(context)),
      ),
    ],
  );
}
