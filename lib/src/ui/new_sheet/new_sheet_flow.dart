/// What the phone's `+` does: opens the **New** sheet and makes what it chose,
/// or — held — the place's own thing at once.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/ui/new_sheet/new_event_sheet.dart';
import 'package:niman/src/ui/new_sheet/new_sheet.dart';
import 'package:niman/src/ui/new_sheet/new_sheet_item.dart';
import 'package:niman/src/ui/new_shell_items.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_tab_bodies.dart';
import 'package:niman/src/ui/shell_tasks.dart';
import 'package:niman/src/ui/shell_tree_menus.dart';

/// The `+`'s flows, over the shell's own creation flows.
final class NewSheetFlow {
  /// The flows of [bodies]' library, creating through [menus] and [tasks].
  new({
    required this.menus,
    required this.tasks,
    required this.bodies,
    required this.features,
  });

  /// The create flows of the Files view.
  final ShellTreeMenus menus;

  /// The tasks, which **Task** adds to.
  final ShellTasks tasks;

  /// The quick note and the journal.
  final ShellTabBodies bodies;

  /// The library's features.
  final Features Function() features;

  /// What a long press on the `+` of [tab] makes: a task in Todo, an event in
  /// the Journal (on the day it shows), a note anywhere else.
  NewSheetItem ownOf(ShellTab tab) => switch (tab) {
    ShellTab.todo when features().isOn(LibraryFeature.todo) =>
      NewSheetItem.task,
    ShellTab.journal when features().isOn(LibraryFeature.calendar) =>
      NewSheetItem.event,
    _ => NewSheetItem.note,
  };

  /// The name of [item], for a screen reader.
  String labelOf(NewSheetItem item) => [
    for (final e in newSheetEntries(const Features()))
      if (e.item == item) e.label,
  ].first;

  /// Opens the sheet, and makes what it chose.
  Future<void> open(BuildContext context) async {
    final item = await showNewSheet(context, features: features());
    if (item == null || !context.mounted) return;
    await make(context, item);
  }

  /// Makes [item]: what the Files view's New makes, in the library root, and
  /// the things of the other places.
  Future<void> make(BuildContext context, NewSheetItem item) async {
    void inFiles(NewShellItem what) => menus.newItemInFiles(context, what);
    switch (item) {
      case NewSheetItem.note:
        inFiles(NewShellItem.note);
      case NewSheetItem.template:
        inFiles(NewShellItem.template);
      case NewSheetItem.journal:
        inFiles(NewShellItem.journal);
      case NewSheetItem.list:
        inFiles(NewShellItem.listNote);
      case NewSheetItem.voice:
        inFiles(NewShellItem.audioNote);
      case NewSheetItem.board:
        inFiles(NewShellItem.kanban);
      case NewSheetItem.whiteboard:
        inFiles(NewShellItem.whiteboard);
      case NewSheetItem.flashcards:
        inFiles(NewShellItem.flashcards);
      case NewSheetItem.slides:
        inFiles(NewShellItem.slides);
      case NewSheetItem.webPage:
        inFiles(NewShellItem.captureWebPage);
      case NewSheetItem.folder:
        inFiles(NewShellItem.folder);
      case NewSheetItem.task:
        await tasks.add();
      case NewSheetItem.event:
        final journal = bodies.journalUi();
        await showNewEventSheet(context, journal, day: journal.dayShown);
      case NewSheetItem.quickNote:
        await bodies.quickNote.openFromTile();
    }
  }
}
