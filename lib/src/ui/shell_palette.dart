/// The command palette as the shell opens it (#155, split out of
/// `shell.dart` for #710): the commands that can run now, the recent ones,
/// the notes, the open tasks, the settings rows and the Home's actions — and
/// what a choice does.
///
/// The palette's own state is the commands run this session; everything
/// else is the shell's, read through narrow callbacks when it opens.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/home/home_layout.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/search/query/query_parser.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/transcription/transcription_models.dart';
import 'package:niman/src/ui/app_shortcuts.dart';
import 'package:niman/src/ui/features_link.dart';
import 'package:niman/src/ui/keyboard_presence.dart';
import 'package:niman/src/ui/note_view_handle.dart';
import 'package:niman/src/ui/palette/command_palette.dart';
import 'package:niman/src/ui/palette/heading_palette.dart';
import 'package:niman/src/ui/palette/line_palette.dart';
import 'package:niman/src/ui/palette/palette_choice.dart';
import 'package:niman/src/ui/palette/palette_command.dart';
import 'package:niman/src/ui/palette/palette_filter.dart';
import 'package:niman/src/ui/palette/palette_off_command.dart';
import 'package:niman/src/ui/palette/palette_ranking.dart';
import 'package:niman/src/ui/palette/palette_setting.dart';
import 'package:niman/src/ui/palette/palette_tasks.dart';
import 'package:niman/src/ui/palette/pinned_commands.dart';
import 'package:niman/src/ui/search_query_rules.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_search.dart';
import 'package:niman/src/ui/shell_commands.dart';
import 'package:niman/src/ui/shell_tab_bodies.dart';
import 'package:path/path.dart' as p;

/// Opens the palette and runs what is chosen in it.
final class ShellPalette {
  /// Creates the palette over [controller]'s library.
  new({
    required this.controller,
    required this.transcription,
    required this.ocr,
    required this.spellCheck,
    required this.shellCommands,
    required this.recentNotes,
    required this.wide,
    required this.openNote,
    required this.bodies,
  });

  /// The open library's session.
  final LibrarySession controller;

  /// The transcription models, whose settings rows the palette offers.
  final TranscriptionModels? transcription;

  /// The text recognition install, whose settings rows the palette offers.
  final OcrInstallation? ocr;

  /// The spell checker, whose settings rows the palette offers.
  final EditorSpellCheck spellCheck;

  /// The shell's commands: the ones that can run now, with what each does;
  /// the ones that would run here but for their feature being off (#1109); and
  /// a name where the shell's state words it better than the registry.
  final ShellCommands shellCommands;

  /// The notes looked at last, most recent first.
  final List<String> Function() recentNotes;

  /// Whether the window is wide: the settings rows of the library are the
  /// floating window's there.
  final bool Function() wide;

  /// Opens the note at a library-relative path.
  final void Function(String path) openNote;

  /// The tabs' bodies, which the choices of the palette go through: the
  /// settings opened at a row, the Home's actions, Settings → Features from
  /// the quiet line about a feature that is off (#1109), a task opened, the
  /// Search column on a text, a note made.
  final ShellTabBodies bodies;

  /// Commands run from the palette this session, most recent first.
  final List<AppCommand> _recentCommands = [];

  /// The command palette (#155), on the chip [filter]: Go to note's key opens
  /// it on All, the palette's on Commands. [notesOnly] is the notes' chip, for
  /// a pane's launcher. With the box [below] it hangs under it.
  Future<void> open(
    BuildContext context, {
    PaletteFilter filter = PaletteFilter.all,
    bool notesOnly = false,
    Rect? below,
  }) async {
    final handlers = shellCommands.handlers();
    final commands = _paletteCommands(handlers);
    final ops = controller.ops;
    // The notes' text and the column that lists it are Search's, off with it.
    final searchOn = controller.librarySettings.features.value.isOn(
      LibraryFeature.search,
    );
    final top = below == null
        ? CommandPalette.defaultTop
        : below.bottom + 6 - MediaQuery.paddingOf(context).top;
    final choice = await showCommandPalette(
      context,
      commands: commands,
      offCommands: _offCommands(),
      filter: notesOnly ? PaletteFilter.notes : filter,
      recentCommands: _recentCommands,
      recentNotes: recentNotes(),
      // Gathered when a text first asks for them, not as the palette opens.
      settings: _paletteSettings,
      homeActions: _homeActionsOffered,
      tasks: _paletteTasks(),
      showAll: searchOn,
      beside: wide(),
      top: top,
      onTogglePin: (command) =>
          unawaited(PinnedCommands.toggle(controller, command)),
      searchNotes: (query) async =>
          ops == null ? const [] : await ops.notesNamed(query),
      searchText: searchOn ? _notesWith : null,
    );
    if (!context.mounted || choice == null) return;
    _choose(context, choice, handlers);
  }

  /// Runs what a row of the palette's lists picked, wherever it is listed: the
  /// phone's Search page lists the commands and the settings too.
  void run(BuildContext context, PaletteChoice choice) =>
      _choose(context, choice, shellCommands.handlers());

  /// What ranks the commands, the settings and the Home's actions for the
  /// words typed, over what can run now.
  PaletteRanking ranking(BuildContext context) => PaletteRanking(
    commands: _paletteCommands(),
    offCommands: _offCommands(),
    recentCommands: _recentCommands,
    settings: _paletteSettings,
    homeActions: _homeActionsOffered,
  );

  List<PaletteOffCommand> _offCommands() => [
    for (final MapEntry(key: command, value: feature)
        in shellCommands.offByFeature().entries)
      (
        command: PaletteCommand.of(
          command,
          label: shellCommands.labelOf(command),
        ),
        feature: feature,
      ),
  ];

  void _choose(
    BuildContext context,
    PaletteChoice choice,
    Map<AppCommand, VoidCallback> handlers,
  ) {
    switch (choice) {
      case PaletteCommandChoice(:final command):
        _runCommand(handlers, command);
      case PaletteNoteChoice(:final path):
        openNote(path);
      case PaletteSettingChoice(:final setting):
        bodies.openSettingsAt(setting.target);
      case PaletteActionChoice(:final action):
        unawaited(bodies.homeActions.run(context, action));
      case PaletteTaskChoice(:final hit):
        bodies.openTaskEvent(hit);
      case PaletteNewNoteChoice(:final name):
        unawaited(bodies.createNoteNamed(name));
      case PaletteShowAllChoice(:final text):
        bodies.showSearchFor(text);
      case PaletteFeaturesChoice():
        bodies.openSettingsAt(featuresTarget);
    }
  }

  /// The open tasks the palette lists, read from the snapshot in memory;
  /// null with the Todo feature off, which takes the chip and the group.
  PaletteTasks? _paletteTasks() {
    final features = controller.librarySettings.features.value;
    if (!features.isOn(LibraryFeature.todo)) return null;
    return PaletteTasks(
      hits: bodies.tasks.events.openTasks,
      today: DateTime.now,
    );
  }

  /// The notes whose text holds the words typed, through the search the
  /// Search column runs on: its own isolate, never the UI's.
  Future<List<String>> _notesWith(String text) async {
    final query = parseQuery(text);
    if (!canSearchQuery(query, contains: false)) return const [];
    final source = await controller.searchSource;
    if (source == null) return const [];
    final hits = await source.search(query, id: null, limit: 12);
    return [for (final hit in hits) hit.path];
  }

  /// Go to heading (#1395), a mode of the palette: the headings of [note],
  /// the one picked shown with the caret at its text.
  Future<void> goToHeading(BuildContext context, NoteViewHandle note) async {
    final place = note.caretPlace;
    final line = await showHeadingPalette(
      context,
      headings: note.headings,
      caretLine: place == null ? 0 : place.line - 1,
    );
    if (line != null && context.mounted) note.goToHeading(line);
  }

  /// Go to line (#1395), a mode of the palette: a `line` or a `line:column`
  /// typed, the caret put there.
  Future<void> goToLine(BuildContext context, NoteViewHandle note) async {
    final place = note.caretPlace;
    if (place == null) return;
    final target = await showLinePalette(
      context,
      line: place.line,
      lines: place.lines,
      clamp: (target) => note.clampLineTarget(target),
    );
    if (target != null && context.mounted) note.goToLine(target);
  }

  /// Every action of the Home on show (#535), for the palette: the
  /// buttons of its shown actions tiles, the ones a later build wrote
  /// left out. Hidden or not, the Home's tab is not asked for.
  Future<List<HomeAction>> _homeActionsOffered() async {
    final ops = controller.ops;
    if (ops == null) return const [];
    final home = await ops.home;
    final layout = home.device ?? home.library ?? HomeLayout.defaults;
    return [
      for (final tile in layout.column)
        for (final action in tile.actions)
          if (action.kind != null) action,
    ];
  }

  /// The palette's commands: every one that can run now, but the
  /// palette's own two.
  List<PaletteCommand> _paletteCommands([
    Map<AppCommand, VoidCallback>? handlers,
  ]) => [
    for (final command in (handlers ?? shellCommands.handlers()).keys)
      if (command != AppCommand.openPalette && command != AppCommand.goToNote)
        PaletteCommand.of(command, label: shellCommands.labelOf(command)),
  ];

  /// The settings rows the palette can answer with (#229): what the settings
  /// search finds, opened by the palette itself.
  List<PaletteSetting> _paletteSettings() {
    final root = controller.root;
    if (root == null) return const [];
    final keyboard = KeyboardPresence.shared.attached;
    final entries = settingsSearchEntries(
      controller: controller,
      areas: settingsAreas(
        controller: controller,
        spellCheck: spellCheck,
        transcription: transcription,
        ocr: ocr,
        keyboardAttached: keyboard,
      ),
      transcription: transcription,
      ocr: ocr,
      spellCheck: spellCheck,
      libraryName: p.basename(root),
      keyboardAttached: keyboard,
      libraryRows: !wide(),
    );
    // What the palette already lists as a command: the rows of the keyboard
    // and Commands pages, one per command, and the maintenance actions that
    // are commands too. A second line saying the same name would be noise.
    // Nor an area that does not open here (the shortcuts without a keyboard).
    final commands = {
      for (final command in shellCommands.handlers().keys)
        appCommandLabel(command),
    };
    bool offered(SettingsSearchEntry entry) => switch (entry.areaId) {
      _ when entry.isArea => entry.disabledNote == null,
      SettingsAreaId.shortcuts || SettingsAreaId.commands => false,
      null => !commands.contains(entry.title),
      _ => true,
    };
    return [
      for (final entry in entries)
        if (offered(entry))
          PaletteSetting(
            title: entry.title,
            area: entry.place,
            areaTitle: entry.areaTitle,
            isArea: entry.isArea,
            target: entry.target,
            keywords: entry.keywords,
          ),
    ];
  }

  /// Runs [command] through [handlers], remembering it for next time.
  void _runCommand(Map<AppCommand, VoidCallback> handlers, AppCommand command) {
    _recentCommands
      ..remove(command)
      ..insert(0, command);
    handlers[command]?.call();
  }
}
