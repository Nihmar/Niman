/// What a calendar asks before it is changed (#1595).
library;

import 'package:flutter/material.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';
import 'package:niman/src/ui/strings.dart';

/// Asks for a month: its name and its days, starting from [month]. Null when it
/// was given up.
Future<StoryMonth?> showStoryMonthDialog(
  BuildContext context, {
  required String title,
  required StoryMonth month,
}) => showDialog<StoryMonth>(
  context: context,
  builder: (context) => _MonthDialog(title: title, month: month),
);

final class _MonthDialog extends StatefulWidget {
  const new({required this.title, required this.month});

  final String title;
  final StoryMonth month;

  @override
  State<_MonthDialog> createState() => _MonthDialogState();
}

final class _MonthDialogState extends State<_MonthDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.month.name,
  );
  late final TextEditingController _days = TextEditingController(
    text: '${widget.month.days}',
  );

  late final TextEditingController _leap = TextEditingController(
    text: '${widget.month.leap?.days ?? 0}',
  );
  late final TextEditingController _every = TextEditingController(
    text: widget.month.leap?.every.join('/') ?? '4',
  );

  @override
  void dispose() {
    _name.dispose();
    _days.dispose();
    _leap.dispose();
    _every.dispose();
    super.dispose();
  }

  StoryMonth? get _answer {
    final name = _name.text.trim();
    final days = int.tryParse(_days.text.trim()) ?? 0;
    if (name.isEmpty || days < 1 || days > 1000) return null;
    final leap = _leap.text.trim().isEmpty ? 0 : int.tryParse(_leap.text) ?? -1;
    if (leap == 0) return (name: name, days: days, leap: null);
    final every = leapYearsOf(_every.text);
    return every == null || leap < 0 || leap > 1000
        ? null
        : (name: name, days: days, leap: (days: leap, every: every));
  }

  void _submit() {
    if (_answer case final month?) Navigator.pop(context, month);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    key: const Key('story-month'),
    title: Text(widget.title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const Key('story-month-name'),
                controller: _name,
                autofocus: true,
                decoration: InputDecoration(labelText: AppStrings.catalogName),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: 72,
              child: TextField(
                key: const Key('story-month-days'),
                controller: _days,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: AppStrings.storyDays),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const Key('story-month-leap'),
                controller: _leap,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: AppStrings.storyLeapDays,
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                key: const Key('story-month-every'),
                controller: _every,
                decoration: InputDecoration(
                  labelText: AppStrings.storyLeapEvery,
                  hintText: '4/100/400',
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
              ),
            ),
          ],
        ),
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppStrings.actionCancel),
      ),
      FilledButton(
        key: const Key('story-month-ok'),
        onPressed: _answer == null ? null : _submit,
        child: Text(AppStrings.actionOk),
      ),
    ],
  );
}

/// What to do with the dates a change of the calendar would move.
enum StoryDatesAnswer {
  /// Leave the notes as they are.
  leave,

  /// Write the dates again.
  move,
}

/// A date a change of the calendar would move: where it is, and what it is now
/// and would be; `to` is null when there is nothing to write in its place.
typedef StoryDateMoved = ({String note, StoryDate from, StoryDate? to});

/// Tells which dates a change of the calendar moves, before it is made; null
/// when it is given up.
Future<StoryDatesAnswer?> confirmStoryDates(
  BuildContext context,
  List<StoryDateMoved> moved,
) => showDialog<StoryDatesAnswer>(
  context: context,
  builder: (context) => AlertDialog(
    key: const Key('story-dates-moved'),
    title: Text(AppStrings.storyDatesMoved),
    content: SizedBox(
      width: 420,
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final (:note, :from, :to) in moved)
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(note),
              subtitle: Text(to == null ? '$from' : '$from → $to'),
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(AppStrings.actionCancel),
      ),
      TextButton(
        key: const Key('story-dates-leave'),
        onPressed: () => Navigator.pop(context, StoryDatesAnswer.leave),
        child: Text(AppStrings.storyDatesLeave),
      ),
      if (moved.any((it) => it.to != null))
        FilledButton(
          key: const Key('story-dates-move'),
          onPressed: () => Navigator.pop(context, StoryDatesAnswer.move),
          child: Text(AppStrings.storyDatesMove),
        ),
    ],
  ),
);
