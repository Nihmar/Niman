/// What a timeline says of the scene or the day picked (#1596), and everything
/// a drag does, from a button; under it what has no date.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/timeline.dart';
import 'package:niman/src/ui/menu_choice_button.dart';
import 'package:niman/src/ui/projects/project_icons.dart';
import 'package:niman/src/ui/projects/sheet_field_row.dart' show sheetLinkName;
import 'package:niman/src/ui/projects/story/story_text.dart';
import 'package:niman/src/ui/projects/timeline/timeline_actions.dart';
import 'package:niman/src/ui/projects/timeline/timeline_card.dart';
import 'package:niman/src/ui/projects/timeline/timeline_rails.dart';
import 'package:niman/src/ui/strings.dart';

/// One day of the timeline: what its note says, and what can be done to it.
final class TimelineDetails extends StatelessWidget {
  /// The details of [item]; [onDone] is called before what leaves the page.
  const new({
    required this.actions,
    required this.item,
    this.onDone,
    super.key,
  });

  /// What is done to the timeline.
  final TimelineActions actions;

  /// The day.
  final TimelineItem item;

  /// Closes what the details are in, once something was done: what they show is
  /// from before.
  final VoidCallback? onDone;

  void _do(Future<void> done) => unawaited(done.then((_) => onDone?.call()));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeline = actions.timeline;
    final note = item.note;
    final told = timeline.toldAt(note.path);
    final chapters = actions.chapters;
    final scenes = timeline.told;
    return Column(
      key: const Key('timeline-details'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(note.name, style: theme.textTheme.titleMedium),
        if (item.book case final book?)
          Text(book.name, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        _line(
          context,
          item.field.label,
          TextButton(
            key: const Key('timeline-set-date'),
            style: _inline,
            onPressed: () => _do(actions.askDate(context, item)),
            child: Text(
              item.date == null
                  ? (item.written.isEmpty ? '—' : item.written)
                  : actions.dateText(item.date!),
            ),
          ),
          end: IconButton(
            key: const Key('timeline-clear-date'),
            icon: const Icon(Icons.close, size: 18),
            tooltip: AppStrings.actionClear,
            onPressed: item.written.isEmpty
                ? null
                : () => _do(actions.setDate(context, item, null)),
          ),
        ),
        if (item.date case final date?)
          for (final calendar in timeline.calendars.all)
            if (calendar.path != actions.reading.path)
              if (timeline.calendars.inCalendar(date, calendar)
                  case final there?)
                _text(
                  context,
                  storyCalendarName(calendar),
                  storyDateText(calendar, there),
                ),
        if (item.until case final until?)
          _text(context, AppStrings.novelUntil, actions.dateText(until)),
        if (item.isScene && item.happens && chapters.isNotEmpty)
          _line(
            context,
            AppStrings.manuscriptChapter,
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: MenuChoiceButton<int>(
                key: const Key('timeline-chapter'),
                value: told?.line.chapter ?? -1,
                options: [
                  if (told == null) (-1, '—'),
                  for (final chapter in chapters) (chapter.index, chapter.name),
                ],
                itemKey: (chapter) => Key('timeline-chapter-$chapter'),
                onChanged: (chapter) {
                  if (chapter < 0 || chapter == told?.line.chapter) return;
                  _do(
                    actions.moveTold(
                      context,
                      item,
                      spotAtEnd(chapters[chapter], moved: told?.line),
                    ),
                  );
                },
              ),
            ),
          ),
        for (final field
            in timeline.fields[note.type] ?? const <ProjectField>[])
          if (field.show.contains('list'))
            if ([
                  for (final value
                      in note.fields[field.key.toLowerCase()] ??
                          const <String>[])
                    if (value.trim().isNotEmpty) sheetLinkName(value),
                ]
                case final values when values.isNotEmpty)
              _text(context, field.label, values.join(', ')),
        if (note.row.words case final words? when item.isScene)
          _text(context, '', AppStrings.wordCount(words)),
        const SizedBox(height: 8),
        Row(
          children: [
            FilledButton.tonal(
              key: const Key('timeline-open'),
              onPressed: () {
                onDone?.call();
                actions.open(item);
              },
              child: Text(AppStrings.annotationOpenNote),
            ),
            const Spacer(),
            if (told != null && item.happens)
              for (final later in [false, true])
                IconButton(
                  key: Key('timeline-${later ? 'later' : 'earlier'}'),
                  icon: Icon(later ? Icons.arrow_downward : Icons.arrow_upward),
                  tooltip: later
                      ? AppStrings.kanbanMoveDown
                      : AppStrings.kanbanMoveUp,
                  onPressed:
                      told.line == (later ? scenes.last : scenes.first).line
                      ? null
                      : () => _do(actions.step(context, told, later: later)),
                ),
          ],
        ),
      ],
    );
  }

  static final ButtonStyle _inline = TextButton.styleFrom(
    padding: EdgeInsets.zero,
    minimumSize: const Size(0, 36),
    alignment: AlignmentDirectional.centerStart,
  );

  Widget _text(BuildContext context, String label, String text) => _line(
    context,
    label,
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
    ),
  );

  Widget _line(
    BuildContext context,
    String label,
    Widget value, {
    Widget? end,
  }) => Row(
    children: [
      SizedBox(
        width: 84,
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(child: value),
      ?end,
    ],
  );
}

/// The side of the rails: the day picked, and what waits for a date.
final class TimelinePanel extends StatelessWidget {
  /// The panel of [selected].
  const new({
    required this.actions,
    required this.selected,
    required this.onSelect,
    super.key,
  });

  /// What is done to the timeline.
  final TimelineActions actions;

  /// The day picked; null for none.
  final TimelineItem? selected;

  /// Picks another.
  final ValueChanged<TimelineItem> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final undated = actions.timeline.undated;
    return Container(
      width: 300,
      decoration: BoxDecoration(
        border: BorderDirectional(start: BorderSide(color: theme.dividerColor)),
      ),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(
              child: selected == null
                  ? Text(
                      AppStrings.timelineAbout,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  : TimelineDetails(actions: actions, item: selected!),
            ),
          ),
          if (undated.isNotEmpty) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              sliver: SliverToBoxAdapter(
                child: Text(
                  '${AppStrings.timelineNoDate} · ${undated.length}',
                  style: theme.textTheme.titleSmall,
                ),
              ),
            ),
            SliverList.builder(
              itemCount: undated.length,
              itemBuilder: (context, at) {
                final item = undated[at];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: TimelineDraggable(
                    item: item,
                    size: TimelineRails.cardFor(
                      MediaQuery.textScalerOf(context).scale(10) / 10,
                    ),
                    child: ListTile(
                      key: Key('timeline-undated-${item.note.path}'),
                      dense: true,
                      visualDensity: VisualDensity.compact,
                      leading: Icon(
                        projectNoteIcon(item.note.type, item.note.path),
                        size: 18,
                      ),
                      title: Text(item.note.name),
                      subtitle: item.written.isEmpty
                          ? null
                          : Text(item.written),
                      selected: selected?.id == item.id,
                      onTap: () => onSelect(item),
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
