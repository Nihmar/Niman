/// Which feature a settings area, or one row of an area, belongs to (#1109):
/// the area or the row of a feature that is off is not listed, and the
/// settings search does not find it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_keys.dart';

/// The feature [area] belongs to, or null for one that is core — or, for
/// Journal and calendar, for one that waits on three: see [areaShown].
LibraryFeature? featureOfArea(SettingsAreaId area) => switch (area) {
  SettingsAreaId.study => LibraryFeature.kindFlashcards,
  SettingsAreaId.statistics => LibraryFeature.statistics,
  SettingsAreaId.catalogs => LibraryFeature.catalogs,
  SettingsAreaId.transcription => LibraryFeature.transcription,
  SettingsAreaId.textRecognition => LibraryFeature.ocr,
  SettingsAreaId.general ||
  SettingsAreaId.appearance ||
  SettingsAreaId.themes ||
  SettingsAreaId.editor ||
  SettingsAreaId.shortcuts ||
  SettingsAreaId.help ||
  // Core: a look-up is offered wherever there is text to select.
  SettingsAreaId.dictionaries ||
  // Always listed: it is where the switches are (#1109).
  SettingsAreaId.features ||
  SettingsAreaId.folders ||
  SettingsAreaId.navigation ||
  SettingsAreaId.trashHistory ||
  SettingsAreaId.sync ||
  SettingsAreaId.encryption ||
  SettingsAreaId.transfer ||
  // The index is what the lists and the links read too: only the PDFs and the
  // books are the search's.
  SettingsAreaId.searchIndex ||
  // The journal's, the calendar's and the tasks' reminders: see [areaShown].
  SettingsAreaId.journal => null,
};

/// Whether the settings list [area] with [features] as they are: the
/// feature's, and for Journal and calendar any of the three it serves.
bool areaShown(SettingsAreaId area, Features features) => switch (area) {
  SettingsAreaId.journal =>
    features.isOn(LibraryFeature.journal) ||
        features.isOn(LibraryFeature.calendar) ||
        features.isOn(LibraryFeature.todo),
  _ => switch (featureOfArea(area)) {
    final feature? => features.isOn(feature),
    null => true,
  },
};

/// The features that use a row's value, for the rows that are not their whole
/// area's: a row goes once every one of them is off. A row not named here is
/// core, or follows its area ([featureOfArea]).
///
/// *Convert a book* is not here: its command is core (`featureOf`), a
/// conversion asks nothing of the readers.
final Map<Key, Set<LibraryFeature>> _featuresOfRow = {
  // Look and reading.
  SettingsKeys.epubLook: {LibraryFeature.readers},
  SettingsKeys.epubStatusClock: {LibraryFeature.readers},
  SettingsKeys.epubStatusBattery: {LibraryFeature.readers},
  SettingsKeys.comicLook: {LibraryFeature.readers},
  // Editor. The paste is web capture's: with it off nothing converts.
  SettingsKeys.convertHtmlOnPaste: {LibraryFeature.capture},
  // Index and search.
  SettingsKeys.searchBooks: {LibraryFeature.search},
  // Dictionaries.
  SettingsKeys.dictionaryPdfLanguage: {LibraryFeature.readers},
  // Folders and paths.
  SettingsKeys.listFolder: {LibraryFeature.kindList},
  SettingsKeys.templateFolder: {LibraryFeature.templates},
  SettingsKeys.templateHelp: {LibraryFeature.templates},
  SettingsKeys.annotationsFolder: {LibraryFeature.annotations},
  SettingsKeys.captureFolder: {LibraryFeature.capture},
  SettingsKeys.projectsFolder: {LibraryFeature.projects},
  SettingsKeys.quickNote: {LibraryFeature.quickNote},
  // Statistics.
  SettingsKeys.recorded(ActivityKind.reading): {LibraryFeature.readers},
  SettingsKeys.recorded(ActivityKind.study): {LibraryFeature.kindFlashcards},
  // Journal and calendar.
  SettingsKeys.journalTemplate: {LibraryFeature.templates},
  SettingsKeys.journalEventTimes: {LibraryFeature.calendar},
  SettingsKeys.icsImport: {LibraryFeature.calendar},
  SettingsKeys.icsExport: {LibraryFeature.calendar},
  SettingsKeys.reminderShowTokens: {
    LibraryFeature.todo,
    LibraryFeature.calendar,
  },
};

/// The rows of the journal, on a page it shares: they need it on, whatever
/// else they need ([_featuresOfRow]). Where a day of the calendar opens is
/// among them: that calendar is the journal's, and stays with the events of
/// `calendar.txt` off.
final Set<Key> _journalRows = {
  SettingsKeys.journalFolder,
  SettingsKeys.journalEntryName,
  SettingsKeys.journalTemplate,
  SettingsKeys.journalDayStart,
  SettingsKeys.journalCalendarNewTab,
};

/// Whether the settings show the row [key] with [features] as they are.
bool rowShown(Key? key, Features features) =>
    (!_journalRows.contains(key) || features.isOn(LibraryFeature.journal)) &&
    (_featuresOfRow[key]?.any(features.isOn) ?? true);

/// The library's features, for the settings rows below: each row that has a
/// key asks [shows], and comes and goes as a switch is flipped.
final class SettingsRowFeatures
    extends InheritedNotifier<ValueListenable<Features>> {
  /// Hands [features] to the rows of [child].
  const new({
    required ValueListenable<Features> features,
    required super.child,
    super.key,
  }) : super(notifier: features);

  /// Whether the row [key] is shown; every row is where no features are given.
  static bool shows(BuildContext context, Key? key) {
    final features = context
        .dependOnInheritedWidgetOfExactType<SettingsRowFeatures>()
        ?.notifier;
    return features == null || rowShown(key, features.value);
  }
}
