/// Opening the journal (#7): a day's entry, made from the journal's
/// template the first time that day is opened.
///
/// Today's entry is made at once: asking would only slow down the thing
/// people do every day. A past or future day asks first, so leafing
/// through the calendar never leaves empty notes behind.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/activity/activity_feed.dart';
import 'package:niman/src/core/logging.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/journal/journal_days.dart';
import 'package:niman/src/journal/journal_settings.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/templates/counters.dart';
import 'package:niman/src/templates/directives.dart';
import 'package:niman/src/templates/engine.dart';
import 'package:niman/src/templates/includes.dart';
import 'package:niman/src/templates/prompts.dart';
import 'package:niman/src/ui/date_text.dart';
import 'package:niman/src/ui/shell_template_flow.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/template_form.dart';

/// The template an entry is made from when the journal names none: a
/// heading with the day's date, and the caret under it.
const String builtInJournalTemplate =
    '# {{date:dddd D MMMM YYYY}}\n\n{{cursor}}';

/// How a day reads in the journal's questions and strip:
/// `Wednesday 23 September 2026`.
String journalDayLabel(DateTime day) =>
    dateText(day, weekday: true, year: true, long: true);

/// Opens and makes journal entries.
final class JournalFlow {
  /// A flow over [controller]'s library; [templates] lends it the way
  /// template includes are found, [guard] reports failures, [onOpen]
  /// opens an entry that exists and [onCreated] one just made (with the
  /// template's caret), both told whether it goes in a tab of its own.
  /// [clock] is the device's time (tests fix it).
  new({
    required this.controller,
    required this.templates,
    required this.guard,
    required this.onOpen,
    required this.onCreated,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  /// The open library.
  final LibrarySession controller;

  /// The template flow, for resolving `{{include:…}}`.
  final ShellTemplateFlow templates;

  /// Serializes mutating flows, reporting errors.
  final Future<void> Function(Future<void> Function() action) guard;

  /// Opens the entry at a library-relative path, in a tab of its own when
  /// `newTab`.
  final void Function(String path, {required bool newTab}) onOpen;

  /// Opens an entry just made, with the caret where the template put it, in
  /// a tab of its own when `newTab`.
  final void Function(String path, int? caret, {required bool newTab})
  onCreated;

  final DateTime Function() _clock;

  static const _log = AppLogger(name: 'journal');

  /// The journal's day now, by its settings.
  Future<DateTime?> today() async {
    final ops = controller.ops;
    if (ops == null) return null;
    return (await ops.journal).today(_clock());
  }

  /// Opens today's entry, making it first when there is none.
  Future<void> openToday(BuildContext context) async {
    final day = await today();
    if (day == null || !context.mounted) return;
    await openDay(context, day);
  }

  /// Opens [day]'s entry. One that does not exist is made — after
  /// asking, unless [day] is today or the making was [confirmed] already
  /// (the phone's Create button). It takes the place of the note on
  /// screen: the ways in that walk the journal or ask for today.
  Future<void> openDay(
    BuildContext context,
    DateTime day, {
    bool confirmed = false,
  }) => _open(context, day, confirmed: confirmed, fromCalendar: false);

  /// Opens [day]'s entry from a calendar — the dock's, the Journal
  /// screen's, the Home's — as [openDay] does, in a tab of its own when the
  /// library says so ([JournalSettings.calendarNewTab]).
  Future<void> openFromCalendar(
    BuildContext context,
    DateTime day, {
    bool confirmed = false,
  }) => _open(context, day, confirmed: confirmed, fromCalendar: true);

  Future<void> _open(
    BuildContext context,
    DateTime day, {
    required bool confirmed,
    required bool fromCalendar,
  }) async {
    final ops = controller.ops;
    if (ops == null) return;
    final settings = await ops.journal;
    final newTab = fromCalendar && settings.calendarNewTab;
    final path = settings.entryPath(day);
    if (await ops.find(path) != null) {
      _log.info('journal: open ${journalDayLabel(day)} ($path)');
      onOpen(path, newTab: newTab);
      return;
    }
    if (!confirmed && day != settings.today(_clock())) {
      if (!context.mounted) return;
      final create = await _askToCreate(context, day);
      if (create != true) return;
    }
    if (!context.mounted) return;
    await _create(context, settings, day, path, newTab: newTab);
  }

  /// Opens the entry before [day]'s, skipping the days without one; the
  /// day before, to be made, when there is none earlier.
  Future<void> openPrevious(BuildContext context, DateTime day) async {
    final days = await entryDays();
    if (days == null || !context.mounted) return;
    final before =
        journalDayBefore(days, day) ??
        DateTime(day.year, day.month, day.day - 1);
    await openDay(context, before);
  }

  /// Opens the entry after [day]'s, skipping the days without one; the
  /// day after, to be made, when there is none later and it is not past
  /// today. Null, doing nothing, when [day] is today or later.
  Future<void> openNext(BuildContext context, DateTime day) async {
    final days = await entryDays();
    final today = await this.today();
    if (days == null || today == null || !context.mounted) return;
    final after = journalDayAfter(days, day);
    if (after != null) {
      await openDay(context, after);
      return;
    }
    if (!day.isBefore(today)) return;
    await openDay(context, DateTime(day.year, day.month, day.day + 1));
  }

  /// The days with an entry, oldest first; null with no library open.
  Future<List<DateTime>?> entryDays() async {
    final ops = controller.ops;
    if (ops == null) return null;
    final settings = await ops.journal;
    return journalDays(settings, await ops.notePathsUnder(settings.folder));
  }

  Future<bool?> _askToCreate(BuildContext context, DateTime day) =>
      showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          key: const Key('journal-create-dialog'),
          title: Text(AppStrings.paletteGroupJournal),
          content: Text(AppStrings.journalCreateAsk(journalDayLabel(day))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppStrings.actionCancel),
            ),
            FilledButton(
              key: const Key('journal-create-confirm'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(AppStrings.actionCreate),
            ),
          ],
        ),
      );

  /// Makes [day]'s entry at [path] from the journal's template and opens
  /// it. With the Templates feature off (#1109) the template is not read
  /// and the entry starts with [builtInJournalTemplate]: the setting stays
  /// in `settings.json` and is used again once the feature is on. The
  /// template's questions are asked like any template's; its
  /// `niman:` directives are not followed, since the journal already says
  /// where the entry goes and what it is called.
  Future<void> _create(
    BuildContext context,
    JournalSettings settings,
    DateTime day,
    String path, {
    required bool newTab,
  }) async {
    final ops = controller.ops!;
    final messenger = ScaffoldMessenger.of(context);
    var source = builtInJournalTemplate;
    final template =
        controller.librarySettings.features.value.isOn(LibraryFeature.templates)
        ? settings.template
        : null;
    if (template != null) {
      try {
        final folder = await ops.templateFolder;
        source = await expandTemplateIncludes(
          await ops.readNote(template),
          sourcePath: template,
          resolve: (written) => templates.resolveInclude(ops, folder, written),
        );
      } on Object catch (error) {
        _log.warning('journal: template $template unusable ($error)');
        messenger.showSnackBar(
          SnackBar(content: Text(AppStrings.journalTemplateMissing(template))),
        );
      }
    }
    var answers = <String, String>{};
    final fields = templateFields(source);
    if (fields.isNotEmpty) {
      if (!context.mounted) return;
      final given = await showTemplateForm(context, fields: fields);
      if (given == null) return;
      answers = given;
    }
    final slash = path.lastIndexOf('/');
    final parent = slash < 0 ? '' : path.substring(0, slash);
    final name = path.substring(slash + 1, path.length - '.md'.length);
    // The day's own date, at this moment's time: an entry made for last
    // Monday says Monday, and `{{time}}` still says when it was written.
    final now = _clock();
    final when = DateTime(
      day.year,
      day.month,
      day.day,
      now.hour,
      now.minute,
      now.second,
    );
    final clipboard = templateUses(source, 'clipboard')
        ? await templates.clipboardText()
        : '';
    await guard(() async {
      // The folder as the library spells it: one held under other
      // capitals is the one to file in (#904).
      final folder = parent.isEmpty
          ? parent
          : (await ops.ensureFolder(parent)).path;
      // The day's entry may be there already, under that spelling, while
      // the path asked for missed it — a folder in the entry's name held
      // under other capitals (#1246). It is the day's entry: opened, never
      // made again beside itself as `_1`.
      final held = await ops.find(
        folder.isEmpty ? '$name.md' : '$folder/$name.md',
      );
      if (held != null) {
        _log.info('journal: open ${journalDayLabel(day)} (${held.path})');
        onOpen(held.path, newTab: newTab);
        return;
      }
      // Per-creation counters (#52, #359), reserved on disk under the guard
      // that reports a file that cannot be read or written.
      final reserved = await CounterStore.reserve(
        controller.root,
        counterNames(source),
      );
      final counters = reserved?.store;
      final rendered = renderTemplateWithCaret(
        source,
        title: name,
        now: when,
        answers: answers,
        context: TemplateContext(folder: parent, clipboard: clipboard),
        counter: reserved?.counter,
      );
      // The numbers are on disk before the entry exists: one that could not
      // be made gives them back rather than leaving a gap.
      final row = await CounterStore.whileCreating(counters, () async {
        return await ops.createNote(
          parentPath: folder,
          name: name,
          content: rendered.text,
        );
      });
      await counters?.save();
      _log.info('journal: made ${journalDayLabel(day)} (${row.path})');
      ActivityFeed.noteMade(controller.root);
      onCreated(row.path, rendered.caret, newTab: newTab);
    });
  }
}
