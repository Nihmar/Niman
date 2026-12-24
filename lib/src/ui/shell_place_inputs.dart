/// What each place's column and page are drawn from (#712), for the shell to
/// keep the widgets it made while none of it changed.
///
/// A body reads two kinds of thing: what it listens to itself, which needs no
/// word here, and what it is handed at build and never looks at again. Only
/// the second is an input; a place whose input is missing from its record
/// shows what it showed before the change.
library;

import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ui/place_column.dart';
import 'package:niman/src/ui/shell_journal_ui.dart';
import 'package:niman/src/ui/shell_navigation.dart';
import 'package:niman/src/ui/shell_settings.dart';
import 'package:niman/src/ui/shell_study.dart';

/// The inputs of the columns and the pages, as comparable values.
final class ShellPlaceInputs {
  /// Reads the inputs of [controller]'s library from the shell's
  /// [settings], [features], [journal] and [study].
  new({
    required this.controller,
    required this.settings,
    required this.features,
    required this.journal,
    required this.study,
  });

  /// The open library.
  final LibrarySession controller;

  /// The library's settings as the shell holds them.
  final ShellSettings settings;

  /// The library's features: what is on, a place shows.
  final Features Function() features;

  /// The journal's state and what the calendar reads.
  final ShellJournalUi Function() journal;

  /// The decks.
  final ShellStudy Function() study;

  /// What every place is drawn from: the library, the language its words are
  /// in, the features it has on, and the journal's settings, which Search,
  /// Home and the Journal read at build.
  Object get _shared =>
      (controller, AppLanguages.revision.value, features(), settings.journal);

  /// What the column of [column] is drawn from.
  Object column(PlaceColumn column) => (
    _shared,
    switch (column) {
      PlaceColumn.journal => journal().drawnFrom,
      PlaceColumn.study => study().decks,
      PlaceColumn.notes => (
        settings.editor.treeView,
        settings.editor.treeSort,
        settings.editor.treeBoxes,
      ),
      PlaceColumn.search ||
      PlaceColumn.todo ||
      PlaceColumn.books ||
      PlaceColumn.projects => null,
    },
  );

  /// What the page of [tab] is drawn from.
  Object page(ShellTab tab) => (
    _shared,
    switch (tab) {
      ShellTab.todo => settings.editor.noteColumn,
      ShellTab.journal => journal().drawnFrom,
      ShellTab.study => study().decks,
      _ => null,
    },
  );
}
