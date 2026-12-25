/// What a timeline does to the notes of its project (#1596): a day written in
/// one note, or one line moved in the Manuscript; each can be undone.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/frontmatter/edit.dart';
import 'package:niman/src/frontmatter/typed_fields.dart';
import 'package:niman/src/projects/manuscript.dart';
import 'package:niman/src/projects/project_field.dart';
import 'package:niman/src/projects/sheet_values.dart';
import 'package:niman/src/projects/story_calendar.dart';
import 'package:niman/src/projects/story_date.dart';
import 'package:niman/src/projects/timeline.dart';
import 'package:niman/src/projects/timeline_lanes.dart';
import 'package:niman/src/ui/projects/project_sheets.dart';
import 'package:niman/src/ui/projects/story/story_date_dialog.dart';
import 'package:niman/src/ui/projects/story/story_text.dart';
import 'package:niman/src/ui/strings.dart';

/// The actions over a timeline.
final class TimelineActions {
  /// The actions over [timeline], read by [reading].
  const new({
    required this.timeline,
    required this.sheets,
    required this.reading,
  });

  /// The timeline on screen.
  final ProjectTimeline timeline;

  /// The projects of the library.
  final ProjectSheets sheets;

  /// The calendar the dates are read in.
  final StoryCalendar reading;

  /// [date], of the main calendar, as it is read; without its year where that
  /// is said already.
  String dateText(StoryDate date, {bool year = true}) => storyDateText(
    reading,
    timeline.calendars.inCalendar(date, reading) ?? date,
    year: year,
  );

  /// The name of the month [month] of the calendar the dates are read in.
  String monthName(int month) => storyMonthName(reading, month);

  /// Opens the note of [item].
  void open(TimelineItem item) => sheets.openNote(item.note.path);

  /// Writes [date] in the note of [item], or takes its day out for null.
  Future<void> setDate(
    BuildContext context,
    TimelineItem item,
    StoryDate? date,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    // Written in the calendar its note is, which can be another book's.
    final its = item.calendar;
    final there = date == null || its == null
        ? date
        : timeline.calendars.inCalendar(date, its);
    if (date != null && there == null) {
      return _tell(messenger, null, undo: () async => false);
    }
    final to = '${there ?? ''}';
    if (to == item.written) return;
    final done = await _write(item, item.written, to);
    _tell(
      messenger,
      done ? '${item.note.name}: ${date == null ? '—' : dateText(date)}' : null,
      undo: () => _write(item, to, item.written),
    );
  }

  /// One property of one note, where it still says [from].
  Future<bool> _write(TimelineItem item, String from, String to) async {
    var written = false;
    await sheets.edit(item.note.path, (_, text) {
      final key = item.field.key;
      final value = readSheetValues(text)?[key.toLowerCase()];
      if ((value?.text ?? '') != from) return null;
      written = true;
      return setFrontmatterKey(
        text,
        value?.key ?? key,
        sheetYaml(ProjectFieldKind.storyDate, to),
      );
    });
    return written;
  }

  /// Asks for the day of [item], starting from its own or from [near].
  Future<void> askDate(
    BuildContext context,
    TimelineItem item, {
    StoryDate? near,
  }) async {
    final date = await showStoryDateDialog(
      context,
      title: item.note.name,
      calendars: timeline.calendars,
      reading: reading,
      initial: near?.at(item.date?.minutes) ?? item.date,
      onNewCalendar: () =>
          unawaited(sheets.newCalendar(context, timeline.project)),
    );
    if (date != null && context.mounted) await setDate(context, item, date);
  }

  /// Puts [item] on the days from `from` to `to`: on the one, when they are the
  /// same, and else on the one it asks for among those between.
  Future<void> putOn(
    BuildContext context,
    TimelineItem item,
    ({int from, int to}) days,
  ) async {
    final main = timeline.calendars.main;
    if (days.from != days.to) {
      return await askDate(context, item, near: main.at(days.from + 1));
    }
    if (item.day == days.from) return;
    await setDate(
      context,
      item,
      main.at(days.from, minutes: item.date?.minutes),
    );
  }

  /// Moves the scene of [item] to [spot] in the book: its line, or a new one
  /// for a scene in no chapter.
  Future<void> moveTold(
    BuildContext context,
    TimelineItem item,
    BookSpot spot,
  ) async {
    final book = timeline.manuscript;
    if (book == null || !item.isScene) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final moved = timeline.toldAt(item.note.path)?.line;
    if (moved != null &&
        moved.chapter == spot.chapter &&
        moved.index == spot.index) {
      return;
    }
    final link = moved == null ? await sheets.linkTo(item.note.path) : '';
    final read = book.manuscript.board.render();
    String? before;
    String? after;
    await sheets.edit(book.path, (_, text) {
      // Its places are those of the text that was read.
      if (text != read) return null;
      before = text;
      return after = withSceneAt(text, spot, moved: moved, link: link);
    });
    _tell(
      messenger,
      after == null
          ? null
          : '${item.note.name}: '
                '${book.manuscript.chapters[spot.chapter].name}',
      undo: () =>
          sheets.edit(book.path, (_, text) => text == after ? before : null),
    );
  }

  /// Moves [scene] a place in the book, across the chapters.
  Future<void> step(
    BuildContext context,
    ToldScene scene, {
    required bool later,
  }) async {
    final told = timeline.told;
    final at = told.indexWhere((it) => it.line == scene.line);
    final to = later ? at + 1 : at - 1;
    final item = scene.item;
    if (at < 0 || to < 0 || to >= told.length || item == null) return;
    final beside = told[to].line;
    // Over the border of a chapter it is first at the other side of it.
    final same = beside.chapter == scene.line.chapter;
    await moveTold(
      context,
      item,
      spotBeside(beside, moved: scene.line, after: later == same),
    );
  }

  /// Writes [paths] in the project note as the rows of the kind of [lanes], in
  /// their order; none for them all.
  Future<void> setLanes(
    BuildContext context,
    TimelineLanes lanes,
    List<String> paths,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final note = timeline.project.notePath;
    final values = [
      ...lanes.others,
      for (final path in paths) await sheets.linkTo(path),
    ];
    String? before;
    String? after;
    await sheets.edit(note, (_, text) {
      before = text;
      return after = values.isEmpty
          ? removeFrontmatterKey(text, projectLanesKey)
          : setFrontmatterKey(
              text,
              projectLanesKey,
              frontmatterFieldYaml(FrontmatterFieldType.list, values),
            );
    });
    _tell(
      messenger,
      after == null ? null : lanes.kind.label,
      undo: () => sheets.edit(note, (_, text) => text == after ? before : null),
    );
  }

  void _tell(
    ScaffoldMessengerState? messenger,
    String? done, {
    required Future<bool> Function() undo,
  }) {
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const Key('timeline-done'),
          persist: false,
          content: Text(done ?? AppStrings.timelineChanged),
          action: done == null
              ? null
              : SnackBarAction(
                  label: AppStrings.actionUndo,
                  onPressed: () => unawaited(undo()),
                ),
        ),
      );
  }

  /// The chapters a scene can go to.
  List<ManuscriptChapter> get chapters =>
      timeline.manuscript?.manuscript.chapters ?? const [];
}
