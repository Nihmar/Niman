// Issue #155: the palette panel — one field, commands and notes found
// together, run without the mouse, and a footer that teaches it.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:niman/src/core/app_theme.dart';
import 'package:niman/src/core/theme.dart';
import 'package:niman/src/search/task_events.dart';
import 'package:niman/src/todo/parser.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/palette/command_palette.dart';
import 'package:niman/src/ui/palette/palette_choice.dart';
import 'package:niman/src/ui/palette/palette_command.dart';
import 'package:niman/src/ui/palette/palette_filter.dart';
import 'package:niman/src/ui/palette/palette_heading.dart';
import 'package:niman/src/ui/palette/palette_note_line.dart';
import 'package:niman/src/ui/palette/palette_note_search.dart';
import 'package:niman/src/ui/palette/palette_row.dart';
import 'package:niman/src/ui/palette/palette_setting.dart';
import 'package:niman/src/ui/palette/palette_setting_line.dart';
import 'package:niman/src/ui/palette/palette_task_line.dart';
import 'package:niman/src/ui/palette/palette_tasks.dart';
import 'package:niman/src/ui/pointer_density.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/theme/palettes.dart';
import 'package:niman/src/ui/todo_row_timing.dart';

void main() {
  PaletteChoice? picked;
  var closed = false;

  Future<void> open(
    WidgetTester tester, {
    PaletteFilter filter = PaletteFilter.all,
  }) async {
    picked = null;
    closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  picked = await showCommandPalette(
                    context,
                    filter: filter,
                    commands: [
                      PaletteCommand.of(AppCommand.newNote),
                      PaletteCommand.of(AppCommand.splitRight),
                      PaletteCommand.of(AppCommand.tabSettings),
                    ],
                    recentNotes: const ['Recent.md'],
                    searchNotes: (q) async => [
                      if ('planet.md'.contains(q)) 'Notes/planet.md',
                    ],
                  );
                  closed = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('opens on the recent, with a footer that teaches it', (
    tester,
  ) async {
    await open(tester);
    expect(find.byKey(const Key('command-palette')), findsOne);
    expect(find.text(AppStrings.paletteFooter), findsOne);
    expect(find.text('Recent'), findsOne);
    // The name is Group: Verb, … when it asks; the binding beside it.
    expect(find.textContaining(': '), findsWidgets);
    expect(find.textContaining('…'), findsOne);
    expect(find.text(r'Ctrl+\'), findsOne);
  });

  testWidgets('typing finds commands and notes together', (tester) async {
    await open(tester);
    await tester.enterText(find.byKey(const Key('palette-field')), 'pla');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('planet'), findsOne);
    await tester.enterText(find.byKey(const Key('palette-field')), 'split');
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining(AppStrings.splitRight), findsOne);
    expect(find.text('planet'), findsNothing);
  });

  testWidgets('↓ and ↵ run a command without the mouse', (tester) async {
    await open(tester);
    await tester.enterText(find.byKey(const Key('palette-field')), 'o');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(closed, isTrue);
    expect(picked, isA<PaletteCommandChoice>());
  });

  testWidgets('a note is picked by a tap too', (tester) async {
    await open(tester);
    await tester.enterText(find.byKey(const Key('palette-field')), 'planet');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.byKey(const Key('palette-item-0')));
    await tester.pumpAndSettle();
    expect((picked! as PaletteNoteChoice).path, 'Notes/planet.md');
  });

  testWidgets('esc dismisses, picking nothing', (tester) async {
    await open(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(closed, isTrue);
    expect(picked, isNull);
    expect(find.byKey(const Key('command-palette')), findsNothing);
  });

  testWidgets('the Notes chip offers notes alone', (tester) async {
    await open(tester, filter: PaletteFilter.notes);
    expect(find.textContaining(': '), findsNothing);
    expect(find.text('Recent'), findsOne);
  });

  // The palette as one search: notes, tasks, commands and settings, with the
  // chips at the field's right and, last, all the results.
  group('as one search', () {
    final taskLines = [
      'Confirm the quote due:2026-12-24',
      'Buy bread +home',
      'Quote the garden fence +home',
    ];
    final tasks = PaletteTasks(
      hits: (text) => [
        for (var i = 0; i < taskLines.length; i++)
          if (taskLines[i].toLowerCase().contains(text.toLowerCase()))
            TaskEventHit(
              kind: TaskEventKind.task,
              lineIndex: i,
              task: parseTodoLine(taskLines[i]),
            ),
      ],
      today: () => DateTime(2026, 12, 18),
    );
    final settingsRows = [
      const PaletteSetting(
        title: 'Quote style',
        area: 'Editor',
        target: (area: SettingsAreaId.editor, row: null),
      ),
    ];

    // The answers of the lookups, one for each text asked: what the test
    // completes, when it wants them to land.
    late Map<String, Completer<List<String>>> names;
    late Map<String, Completer<List<String>>> inTexts;
    late int settingsRead;
    late List<String> asked;

    Completer<List<String>> namesFor(String text) =>
        names.putIfAbsent(text, Completer.new);
    Completer<List<String>> hitsFor(String text) =>
        inTexts.putIfAbsent(text, Completer.new);

    Future<void> openAll(
      WidgetTester tester, {
      PaletteFilter filter = PaletteFilter.all,
      bool withTasks = true,
      bool withText = true,
      bool beside = true,
      bool showAll = true,
      ThemeData? theme,
    }) async {
      picked = null;
      closed = false;
      settingsRead = 0;
      asked = [];
      names = {};
      inTexts = {};
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                picked = await showCommandPalette(
                  context,
                  filter: filter,
                  beside: beside,
                  showAll: showAll,
                  tasks: withTasks ? tasks : null,
                  commands: [
                    PaletteCommand.of(AppCommand.newNote),
                    PaletteCommand.of(AppCommand.splitRight),
                    PaletteCommand.of(AppCommand.tabSettings),
                  ],
                  recentNotes: const ['Recent.md'],
                  settings: () {
                    settingsRead++;
                    return settingsRows;
                  },
                  searchNotes: (text) {
                    asked.add('name:$text');
                    return namesFor(text).future;
                  },
                  searchText: withText
                      ? (text) {
                          asked.add('text:$text');
                          return hitsFor(text).future;
                        }
                      : null,
                );
                closed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    // The text typed, and the debounce it rests for passed.
    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byKey(const Key('palette-field')), text);
      await tester.pump(PaletteNoteSearch.debounce);
    }

    List<String> headings(WidgetTester tester) => [
      for (final heading in tester.widgetList<PaletteHeading>(
        find.byType(PaletteHeading),
      ))
        heading.text,
    ];

    // What the arrows are on: the row ↵ would run.
    int selectedAt(WidgetTester tester) {
      final rows = tester.widgetList<PaletteRow>(find.byType(PaletteRow));
      return rows.toList().indexWhere((row) => row.selected);
    }

    PaletteFilter chipOn(WidgetTester tester) {
      for (final filter in PaletteFilter.values) {
        final chip = find.byKey(Key('palette-chip-${filter.name}'));
        if (chip.evaluate().isNotEmpty &&
            tester.widget<ChoiceChip>(chip).selected) {
          return filter;
        }
      }
      throw StateError('no chip is on');
    }

    testWidgets('the chips are All, Notes, Tasks and Commands, Tasks only '
        'with tasks to list', (tester) async {
      await openAll(tester);
      for (final chip in PaletteFilter.values) {
        expect(find.byKey(Key('palette-chip-${chip.name}')), findsOne);
      }
      expect(chipOn(tester), PaletteFilter.all);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await openAll(tester, withTasks: false);
      expect(find.byKey(const Key('palette-chip-tasks')), findsNothing);
      expect(find.byKey(const Key('palette-chip-commands')), findsOne);
    });

    testWidgets('Tab and Shift+Tab move between them, the footer says so', (
      tester,
    ) async {
      await openAll(tester);
      expect(find.text(' · ${AppStrings.paletteFilterFooter}'), findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(chipOn(tester), PaletteFilter.notes);
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.pump();
      expect(chipOn(tester), PaletteFilter.all, reason: 'round');
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      expect(chipOn(tester), PaletteFilter.commands);
      // The field kept the keyboard: what is typed still lands in it.
      await type(tester, 'split');
      expect(find.byKey(const Key('palette-field')), findsOne);
      expect(find.textContaining(AppStrings.splitRight), findsOne);
    });

    testWidgets('the text of the notes is read one at a time, and after a '
        'slow reading only for what is typed by then', (tester) async {
      await openAll(tester);
      for (final text in ['quo', 'quot', 'quote']) {
        await type(tester, text);
        namesFor(text).complete(const []);
        await tester.pump();
      }
      Iterable<String> read() => asked.where((a) => a.startsWith('text:'));
      expect(read(), ['text:quo']);
      hitsFor('quo').complete(['Notes/Old.md']);
      await tester.pump();
      expect(read(), ['text:quo', 'text:quote']);
      expect(find.byType(PaletteNoteLine), findsNothing);
      hitsFor('quote').complete(['Notes/Held.md']);
      await tester.pumpAndSettle();
      expect(find.byType(PaletteNoteLine), findsOne);
    });

    for (final brightness in Brightness.values) {
      testWidgets('the row selected and the lines stand out of the panel, '
          '${brightness.name}', (tester) async {
        final theme = buildAppTheme(
          const BuiltinAppTheme(AppPalette.niman),
          brightness,
        );
        await openAll(tester, theme: theme);
        await type(tester, 'quote');
        Color? colorOf(String key) => tester
            .widget<Material>(
              find
                  .descendant(
                    of: find.byKey(Key(key)),
                    matching: find.byType(Material),
                  )
                  .first,
            )
            .color;
        final panel = colorOf('command-palette');
        expect(colorOf('palette-item-0'), isNot(panel));
        expect(theme.colorScheme.outlineVariant, isNot(panel));
      });
    }

    testWidgets("a row is a thumb's target on touch", (tester) async {
      await openAll(
        tester,
        theme: ThemeData(visualDensity: VisualDensity.standard),
      );
      await type(tester, 'quote');
      for (final row in tester.widgetList<PaletteRow>(
        find.byType(PaletteRow),
      )) {
        expect(
          tester.getSize(find.byWidget(row)).height,
          greaterThanOrEqualTo(thumbTarget),
        );
      }
    });

    testWidgets('a chip is a tap, and keeps the list to its group', (
      tester,
    ) async {
      await openAll(tester);
      await type(tester, 'quote');
      namesFor('quote').complete(['Notes/Quote.md']);
      await tester.pump();
      expect(find.byType(PaletteNoteLine), findsOne);
      expect(find.byType(PaletteTaskLine), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('palette-chip-tasks')));
      await tester.pump();
      expect(find.byType(PaletteTaskLine), findsNWidgets(2));
      expect(find.byType(PaletteNoteLine), findsNothing);
      expect(find.byType(PaletteSettingLine), findsNothing);

      await tester.tap(find.byKey(const Key('palette-chip-notes')));
      await tester.pump();
      expect(find.byType(PaletteTaskLine), findsNothing);
      expect(find.byType(PaletteNoteLine), findsOne);
    });

    testWidgets('the groups come as Notes, Tasks, Commands, Settings', (
      tester,
    ) async {
      await openAll(tester);
      await type(tester, 'quote');
      namesFor('quote').complete(['Notes/Quote ideas.md']);
      await tester.pump();
      expect(headings(tester), [
        AppStrings.paletteNotes,
        AppStrings.todoTitle,
        AppStrings.paletteCommands,
        AppStrings.tabSettings,
      ]);
      // A note, two tasks, the new note, the setting, all the results.
      expect(selectedAt(tester), 0);
      final line = tester.widget<PaletteNoteLine>(find.byType(PaletteNoteLine));
      expect(line.path, 'Notes/Quote ideas.md');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect((picked! as PaletteNoteChoice).path, 'Notes/Quote ideas.md');
    });

    testWidgets('a task shows its due date at the right, and is picked as a '
        'task', (tester) async {
      await openAll(tester, filter: PaletteFilter.tasks);
      await type(tester, 'confirm');
      expect(find.byType(PaletteNoteLine), findsNothing);
      final line = find.byKey(const Key('palette-task-0'));
      expect(line, findsOne);
      expect(
        find.descendant(of: line, matching: find.byType(TodoDueLabel)),
        findsOne,
      );
      // The tags are not the text of the task.
      expect(find.text('Confirm the quote'), findsOne);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect((picked! as PaletteTaskChoice).hit.lineIndex, 0);
      // Tasks are in memory: no note was looked up for them.
      expect(asked, isEmpty);
    });

    testWidgets('New note offers the text typed when no note has that name', (
      tester,
    ) async {
      await openAll(tester);
      await type(tester, 'garden');
      // Until the names are in, it is not known that none has it.
      expect(find.text(AppStrings.paletteNewNote('garden')), findsNothing);
      namesFor('garden').complete(const []);
      await tester.pump();
      expect(find.text(AppStrings.paletteNewNote('garden')), findsOne);

      // The task that holds the word is on top; the new note is next.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect((picked! as PaletteNewNoteChoice).name, 'garden');
    });

    testWidgets('and not when one has, whatever its case or folder', (
      tester,
    ) async {
      await openAll(tester);
      await type(tester, 'garden');
      namesFor('garden').complete(['Notes/Garden.md']);
      await tester.pump();
      expect(find.text(AppStrings.paletteNewNote('garden')), findsNothing);
    });

    testWidgets('the last row, set apart, lists every result; ↵ on it picks '
        'it', (tester) async {
      await openAll(tester);
      expect(find.byKey(const Key('palette-show-all')), findsNothing);
      await type(tester, 'quote');
      namesFor('quote').complete(const []);
      await tester.pump();
      final showAll = find.byKey(const Key('palette-show-all'));
      expect(showAll, findsOne);
      expect(find.text(AppStrings.paletteShowAllBeside), findsOne);
      expect(
        find.descendant(of: showAll, matching: find.text('Ctrl+Shift+F')),
        findsOne,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect((picked! as PaletteShowAllChoice).text, 'quote');
    });

    testWidgets('has no last row where there is no column to list the results '
        'in', (tester) async {
      await openAll(tester, showAll: false);
      await type(tester, 'quote');
      namesFor('quote').complete(const []);
      await tester.pump();
      expect(find.byKey(const Key('palette-show-all')), findsNothing);
    });

    testWidgets('where the results do not open beside, the row says so', (
      tester,
    ) async {
      await openAll(tester, beside: false);
      await type(tester, 'quote');
      namesFor('quote').complete(const []);
      await tester.pump();
      expect(find.text(AppStrings.paletteShowAll), findsOne);
      expect(find.text(AppStrings.paletteShowAllBeside), findsNothing);
    });

    testWidgets('the settings are gathered once, when a text first asks for '
        'them', (tester) async {
      await openAll(tester);
      expect(settingsRead, 0, reason: 'opening reads none');
      await type(tester, 'q');
      await type(tester, 'qu');
      await type(tester, 'quote');
      expect(settingsRead, 1);
      expect(find.byType(PaletteSettingLine), findsOne);
    });

    testWidgets('the words in the text of the notes come after the names, '
        'late', (tester) async {
      await openAll(tester);
      await type(tester, 'quote');
      namesFor('quote').complete(['Notes/Quote.md']);
      await tester.pump();
      // Few names: the text of the notes is asked too, and only then.
      expect(asked, ['name:quote', 'text:quote']);
      expect(find.byType(PaletteNoteLine), findsOne);

      hitsFor('quote').complete(['Notes/Quote.md', 'Notes/Meeting.md']);
      await tester.pump();
      final paths = [
        for (final line in tester.widgetList<PaletteNoteLine>(
          find.byType(PaletteNoteLine),
        ))
          line.path,
      ];
      expect(paths, ['Notes/Quote.md', 'Notes/Meeting.md']);
    });

    testWidgets('many names leave the text of the notes unread', (
      tester,
    ) async {
      await openAll(tester);
      await type(tester, 'quote');
      namesFor('quote')
          .complete([for (var i = 0; i < 8; i++) 'Notes/quote $i.md']);
      await tester.pump();
      expect(asked, ['name:quote']);
    });

    testWidgets('a late hit never moves the row the arrows are on', (
      tester,
    ) async {
      await openAll(tester);
      await type(tester, 'quote');
      namesFor('quote').complete(['Notes/Quote.md']);
      await tester.pump();
      // The arrows go down to a task, under the notes.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      final task = find.byKey(const Key('palette-task-0'));
      final before = tester.getTopLeft(task);
      expect(selectedAt(tester), 1);

      hitsFor('quote').complete(['Notes/Meeting.md']);
      await tester.pump();
      expect(
        tester.getTopLeft(task),
        before,
        reason: 'the late note waits, the row under the pointer stays',
      );
      expect(find.byKey(const Key('palette-task-0')), findsOne);
      expect(selectedAt(tester), 1);

      // Back on the notes, it joins them.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(find.byType(PaletteNoteLine), findsNWidgets(2));
      expect(selectedAt(tester), 0);
    });

    testWidgets('a late hit joins at once while nothing was touched, the '
        'selection staying on its row', (tester) async {
      await openAll(tester);
      await type(tester, 'garden');
      namesFor('garden').complete(const []);
      await tester.pump();
      // Nothing named it: row 0 is the task.
      expect(find.byKey(const Key('palette-task-2')), findsOne);
      expect(selectedAt(tester), 0);

      hitsFor('garden').complete(['Notes/Meeting.md']);
      await tester.pump();
      expect(find.byType(PaletteNoteLine), findsOne);
      // Still on the task, which is one row lower now.
      expect(selectedAt(tester), 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect((picked! as PaletteTaskChoice).hit.lineIndex, 2);
    });

    testWidgets('a text typed on voids the late hits of the one before', (
      tester,
    ) async {
      await openAll(tester);
      await type(tester, 'quo');
      namesFor('quo').complete(const []);
      await tester.pump();
      await type(tester, 'quote');
      hitsFor('quo').complete(['Notes/Old.md']);
      await tester.pump();
      expect(find.byType(PaletteNoteLine), findsNothing);
    });

    testWidgets('Enter while the names are out waits for them, whatever row '
        'it is on', (tester) async {
      await openAll(tester);
      await type(tester, 'split');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(closed, isFalse);
      namesFor('split').complete(['Notes/Split ends.md']);
      await tester.pumpAndSettle();
      expect((picked! as PaletteNoteChoice).path, 'Notes/Split ends.md');
    });
  });
}
