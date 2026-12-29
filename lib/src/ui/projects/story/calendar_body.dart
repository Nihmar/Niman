/// A calendar of a story as a form (#1595): its months, its week, what is
/// written after its year, and how its days fall on the main calendar's.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/files.dart' show pathInLibrary;
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/note_kind.dart';
import 'package:niman/src/frontmatter/typed_fields.dart';
import 'package:niman/src/projects/calendar_months.dart';
import 'package:niman/src/projects/library_projects.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/projects_state.dart';
import 'package:niman/src/projects/sheet_values.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';
import 'package:niman/src/projects/story_notes.dart';
import 'package:niman/src/ui/name_dialog.dart';
import 'package:niman/src/ui/pointer_menu.dart';
import 'package:niman/src/ui/projects/overview/overview_parts.dart';
import 'package:niman/src/ui/projects/story/calendar_questions.dart';
import 'package:niman/src/ui/projects/story/story_date_dialog.dart';
import 'package:niman/src/ui/projects/story/story_text.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:path/path.dart' as p;

/// The calendar [host]'s note holds.
final class StoryCalendarBody extends StatefulWidget {
  /// Shows it, as [text] writes it.
  const new({required this.text, required this.host, super.key});

  /// The full note text.
  final String text;

  /// The note's window.
  final NoteKindHost host;

  @override
  State<StoryCalendarBody> createState() => _StoryCalendarBodyState();
}

final class _StoryCalendarBodyState extends State<StoryCalendarBody> {
  Project? _project;
  ProjectCalendars _calendars = ProjectCalendars();
  List<StoryDated> _dated = const [];
  int _asked = 0;

  ProjectsState? get _state => widget.host.projects?.state;

  String get _path =>
      pathInLibrary(widget.host.libraryRoot, widget.host.notePath) ?? '';

  /// The calendar, as the note says it now.
  StoryCalendar get _calendar => StoryCalendar.read(
    widget.text,
    path: _path,
    name: p.posix.basenameWithoutExtension(_path),
  );

  bool get _isMain => _calendars.named == _path;

  @override
  void initState() {
    super.initState();
    _state?.addListener(_follow);
    _follow();
  }

  @override
  void dispose() {
    _state?.removeListener(_follow);
    super.dispose();
  }

  void _follow() => unawaited(_read());

  Future<void> _read() async {
    final state = _state;
    if (state == null) return;
    final asked = ++_asked;
    final project = state.projects.of(_path);
    final calendars = project == null
        ? ProjectCalendars()
        : await state.calendarsOf(project);
    final dated = <StoryDated>[];
    if (project != null) {
      // The books of a series are written by its main calendar too, unless
      // they have one of their own.
      final following = {project};
      for (final it in state.series.withParts(project)) {
        final its = await state.calendarsOf(it);
        if (its.inherited && following.contains(state.series.of(it))) {
          following.add(it);
        }
        // This one's own dates when it is the main one, else the ones that
        // would become its.
        if (calendars.named == _path
            ? its.named == _path
            : following.contains(it)) {
          dated.addAll(
            storyDatesOf(await state.notesOf(it), await state.templatesOf(it)),
          );
        }
      }
    }
    if (!mounted || asked != _asked) return;
    setState(() {
      _project = project;
      _calendars = calendars;
      _dated = [
        for (final it in dated)
          if (it.note.path != _path) it,
      ];
    });
  }

  void _set(String key, String yaml) =>
      widget.host.applyEdit(setFrontmatterKey(widget.text, key, yaml));

  // The months.

  /// Makes [change]. The dates the notes write by this calendar are its to
  /// keep: the ones that would name another day are told first.
  Future<void> _change(MonthsChange change) async {
    final before = _calendar;
    final after = StoryCalendar(path: _path, months: change.months);
    final moved = <(StoryDated, StoryDate)>[
      if (_isMain)
        for (final it in _dated)
          if (it.date case final date? when before.dayOf(date) != null)
            if (change.keep(date) case final kept
                when kept != date || after.dayOf(date) == null)
              (it, kept),
    ];
    final answer = moved.isEmpty
        ? StoryDatesAnswer.leave
        : await confirmStoryDates(context, [
            for (final (it, to) in moved)
              (note: it.note.name, from: it.date!, to: to),
          ]);
    if (answer == null || !mounted) return;
    widget.host.applyEdit(withMonths(widget.text, change.months));
    if (answer == StoryDatesAnswer.move) await _rewrite(moved);
  }

  /// Writes each date again, where it is still what it was.
  Future<void> _rewrite(List<(StoryDated, StoryDate)> moved) async {
    for (final (it, to) in moved) {
      await widget.host.projects?.edit(it.note.path, (_, text) {
        final value = readSheetValues(text)?[it.field.key.toLowerCase()];
        return value == null || StoryDate.tryParse(value.text) != it.date
            ? null
            : setFrontmatterKey(
                text,
                value.key,
                sheetYaml(ProjectFieldKind.storyDate, '$to'),
              );
      });
    }
  }

  Future<void> _editMonth(int? at) async {
    final months = _calendar.months;
    final month = await showStoryMonthDialog(
      context,
      title: at == null ? AppStrings.storyAddMonth : months[at].name,
      month: at == null
          ? (name: '', days: months.lastOrNull?.days ?? 30, leap: null)
          : months[at],
    );
    if (month == null || !mounted) return;
    await _change(
      at == null
          ? MonthsChange.add(months, months.length, month)
          : MonthsChange.set(months, at, month),
    );
  }

  Widget _month(BuildContext context, StoryCalendar calendar, int at) {
    final months = calendar.months;
    final (:name, :days, :leap) = months[at];
    return ListTile(
      key: Key('story-month-$at'),
      dense: true,
      leading: SizedBox(width: 24, child: Text('${at + 1}')),
      title: Text(name),
      onTap: () => unawaited(_editMonth(at)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(leap == null ? '$days' : '$days +${leap.days}'),
          PopupMenuButton<MonthsChange>(
            key: Key('story-month-menu-$at'),
            tooltip: name,
            onSelected: (change) => unawaited(_change(change)),
            itemBuilder: (context) => [
              for (final (step, label, can) in [
                (-1, AppStrings.kanbanMoveUp, at > 0),
                (1, AppStrings.kanbanMoveDown, at < months.length - 1),
              ])
                menuItem(
                  context,
                  key: Key('story-month-${step < 0 ? 'up' : 'down'}'),
                  value: can ? MonthsChange.move(months, at, step) : null,
                  enabled: can,
                  child: Text(label),
                ),
              menuItem(
                context,
                key: const Key('story-month-delete'),
                value: MonthsChange.remove(months, at),
                child: Text(AppStrings.actionDelete),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // The calendar among the others.

  Future<void> _pickDayOne() async {
    final day = await showStoryDateDialog(
      context,
      title: AppStrings.storyFirstDay,
      calendars: ProjectCalendars(main: _calendars.main, near: _calendars.near),
      initial: _calendar.dayOne,
    );
    if (day != null && mounted) _set(calendarDayOneKey, '${day.at(null)}');
  }

  /// Any day the two share says where the first one falls.
  Future<void> _pickShared(StoryCalendar calendar) async {
    final day = await showStoryDateDialog(
      context,
      title: storyCalendarName(_calendars.main),
      calendars: ProjectCalendars(main: _calendars.main, near: _calendars.near),
    );
    if (day == null || !mounted) return;
    final theirs = await showStoryDateDialog(
      context,
      title: storyCalendarName(calendar),
      calendars: ProjectCalendars(main: calendar),
      initial: _calendars.inCalendar(day, calendar),
    );
    if (theirs == null || !mounted) return;
    final first = _calendars.dayOneOf(calendar, theirs: theirs, date: day);
    if (first != null) _set(calendarDayOneKey, '$first');
  }

  /// Makes this the calendar the notes are written in. The dates can be written
  /// again as the same days, when it is known which they are.
  Future<void> _makeMain(StoryCalendar calendar) async {
    final sheets = widget.host.projects;
    final project = _project;
    if (sheets == null || project == null) return;
    final before = _calendars;
    final known =
        calendar.dayOne != null && before.main.dayOf(calendar.dayOne!) != null;
    final moved = <(StoryDated, StoryDate?)>[
      for (final it in _dated)
        if (it.date case final date?)
          if (known)
            if (before.inCalendar(date, calendar) case final to?
                when to != date)
              (it, to)
            else if (before.main.dayOf(date) != null &&
                calendar.dayOf(date) == null)
              (it, null),
    ];
    final answer = moved.isEmpty
        ? StoryDatesAnswer.leave
        : await confirmStoryDates(context, [
            for (final (it, to) in moved)
              (note: it.note.name, from: it.date!, to: to),
          ]);
    if (answer == null || !mounted) return;
    final link = await sheets.linkTo(_path);
    if (!mounted) return;
    if (known) {
      _set(calendarDayOneKey, '');
      // The one that was the main one goes on being read, from this one.
      final old = before.main;
      final first = before.inCalendar(old.at(0), calendar);
      if (old.path case final path? when first != null) {
        await sheets.edit(
          path,
          (_, text) => setFrontmatterKey(text, calendarDayOneKey, '$first'),
        );
      }
    }
    if (answer == StoryDatesAnswer.move) {
      await _rewrite([
        for (final (it, to) in moved)
          if (to != null) (it, to),
      ]);
    }
    await sheets.edit(
      project.notePath,
      (_, text) => setFrontmatterKey(
        text,
        projectCalendarKey,
        frontmatterFieldYaml(FrontmatterFieldType.text, [link]),
      ),
    );
  }

  // The words.

  Future<void> _type(String title, String initial, String key) async {
    final typed = await showNameDialog(context, title: title, initial: initial);
    if (typed == null || typed == initial || !mounted) return;
    _set(
      key,
      typed.isEmpty
          ? ''
          : key == 'week'
          ? frontmatterFieldYaml(FrontmatterFieldType.list, [
              for (final day in typed.split(','))
                if (day.trim().isNotEmpty) day.trim(),
            ])
          : frontmatterFieldYaml(FrontmatterFieldType.text, [typed]),
    );
  }

  Widget _said(String key, String label, String value, VoidCallback onTap) =>
      ListTile(
        key: Key(key),
        dense: true,
        title: Text(label),
        subtitle: Text(value.isEmpty ? '—' : value),
        onTap: onTap,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final calendar = _calendar;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final inProject = _project != null;
    final others = [
      for (final other in _calendars.all)
        if (other.path != null && other.path != _path) other,
    ];
    final same = _isMain || !calendar.counts
        ? const <(StoryDated, StoryDate, StoryDate)>[]
        : [
            for (final it in _dated)
              if (it.date case final date?)
                if (ProjectCalendars(
                      main: _calendars.main,
                      others: [calendar],
                    ).inCalendar(date, calendar)
                    case final there?)
                  (it, date, there),
          ];
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          key: const Key('story-calendar'),
          padding: const EdgeInsets.all(16),
          children: [
            Text(calendar.name, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 2),
            Text(
              [
                if (_isMain) AppStrings.storyMainCalendar,
                '${AppStrings.storyMonths}: ${calendar.monthCount}',
                '${AppStrings.storyDays}: ${calendar.yearLength}',
                if (calendar.leapDays > 0)
                  '${AppStrings.storyLeapDays}: ${calendar.leapDays}',
              ].join(' · '),
              style: muted,
            ),
            const SizedBox(height: 16),
            OverviewCard(
              title: AppStrings.storyMonths,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (at, _) in calendar.months.indexed)
                    _month(context, calendar, at),
                  for (final line in calendar.broken)
                    ListTile(
                      dense: true,
                      leading: Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.error,
                      ),
                      title: Text(line),
                      subtitle: Text(AppStrings.storyMonthBroken),
                    ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: TextButton.icon(
                        key: const Key('story-month-add'),
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(AppStrings.storyAddMonth),
                        // A line to put right is lost by writing the others.
                        onPressed: calendar.broken.isEmpty
                            ? () => unawaited(_editMonth(null))
                            : null,
                      ),
                    ),
                  ),
                  _said(
                    'story-week',
                    AppStrings.storyWeek,
                    calendar.week.join(', '),
                    () => unawaited(
                      _type(
                        AppStrings.storyWeek,
                        calendar.week.join(', '),
                        'week',
                      ),
                    ),
                  ),
                  _said(
                    'story-era',
                    AppStrings.storyEra,
                    calendar.era,
                    () => unawaited(
                      _type(AppStrings.storyEra, calendar.era, 'era'),
                    ),
                  ),
                  _said(
                    'story-era-before',
                    AppStrings.storyEraBefore,
                    calendar.eraBefore,
                    () => unawaited(
                      _type(
                        AppStrings.storyEraBefore,
                        calendar.eraBefore,
                        'era_before',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (inProject && !_isMain) ...[
              const SizedBox(height: 16),
              OverviewCard(
                title: storyCalendarName(_calendars.main),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(AppStrings.storyOtherCalendar, style: muted),
                    ),
                    _said(
                      'story-day-one',
                      AppStrings.storyFirstDay,
                      calendar.dayOne == null
                          ? ''
                          : storyDateText(_calendars.main, calendar.dayOne!),
                      () => unawaited(_pickDayOne()),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            key: const Key('story-shared-day'),
                            onPressed: calendar.counts
                                ? () => unawaited(_pickShared(calendar))
                                : null,
                            child: Text(AppStrings.storySharedDay),
                          ),
                          TextButton(
                            key: const Key('story-make-main'),
                            onPressed: calendar.counts
                                ? () => unawaited(_makeMain(calendar))
                                : null,
                            child: Text(AppStrings.storyMakeMain),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (same.isNotEmpty) ...[
              const SizedBox(height: 16),
              OverviewCard(
                title: AppStrings.storySameDays,
                child: Column(
                  children: [
                    for (final (it, date, there) in same.take(8))
                      ListTile(
                        dense: true,
                        title: Text(it.note.name),
                        subtitle: Text(
                          '${storyDateText(_calendars.main, date)}\n'
                          '${storyDateText(calendar, there)}',
                        ),
                        onTap: () =>
                            widget.host.projects!.openNote(it.note.path),
                      ),
                  ],
                ),
              ),
            ],
            if (inProject) ...[
              const SizedBox(height: 16),
              OverviewCard(
                title: AppStrings.settingsSectionCalendars,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final other in others)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.calendar_month_outlined),
                        title: Text(other.name),
                        subtitle: other.path == _calendars.named
                            ? Text(AppStrings.storyMainCalendar)
                            : null,
                        onTap: () =>
                            widget.host.projects!.openNote(other.path!),
                      ),
                    ListTile(
                      key: const Key('story-calendar-new'),
                      dense: true,
                      leading: const Icon(Icons.add),
                      title: Text(AppStrings.storyNewCalendar),
                      onTap: () => unawaited(
                        widget.host.projects!.newCalendar(context, _project!),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
