/// What the Home (#535) asks of the shell around it: the open library, the
/// task list and the journal it reads, and the ways out of it.
///
/// One explicit list, like `ShellLayoutProps`: a Home that could reach
/// into the shell would go on reaching.
library;

import 'package:flutter/foundation.dart';
import 'package:niman/src/calendar/calendar_controller.dart';
import 'package:niman/src/calendar/calendar_store.dart';
import 'package:niman/src/flashcards/deck_catalog_controller.dart';
import 'package:niman/src/home/home_action.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/todo/todo_controller.dart';
import 'package:niman/src/ui/journal/journal_flow.dart';

/// The shell's side of the Home.
@immutable
final class HomeHost {
  /// Creates the host.
  const new({
    required this.controller,
    required this.todo,
    required this.calendar,
    required this.journal,
    required this.clockEventTimes,
    required this.openNote,
    required this.openSearch,
    required this.openTag,
    required this.openTodo,
    required this.openEvent,
    required this.openJournal,
    required this.runAction,
    required this.decks,
    required this.study,
    required this.openStatistics,
  });

  /// The open library.
  final LibrarySession controller;

  /// The todo list, as the Todo tab holds it.
  final TodoController todo;

  /// The calendar file, as the journal holds it (#730).
  final CalendarController calendar;

  /// Whether an event's time is read as a clock rather than as written
  /// (#730), the journal's own setting, asked as the tile builds.
  final bool Function() clockEventTimes;

  /// Opens and makes journal entries.
  final JournalFlow journal;

  /// Opens a note by library-relative path.
  final void Function(String path) openNote;

  /// Shows Search with a query typed in.
  final void Function(String query) openSearch;

  /// Shows the notes of a tag.
  final void Function(String tag) openTag;

  /// Shows the todo list.
  final void Function() openTodo;

  /// Opens an event's line in `calendar.txt` (#730).
  final void Function(CalendarEntryEvent event) openEvent;

  /// Shows the journal, today's day (#730).
  final void Function() openJournal;

  /// Runs a Home action.
  final void Function(HomeAction action) runAction;

  /// The library's flashcard decks, counted (#533); null outside a library.
  /// Read on the first ask, as Study reads them.
  final DeckCatalogController? Function() decks;

  /// Studies the decks at their library-relative paths together, under
  /// a name (#533).
  final void Function(List<String> paths, String title) study;

  /// Shows the Statistics page (#1577).
  final void Function() openStatistics;
}
