/// Which feature a settings area, or one row of an area, belongs to (#1109):
/// the area or the row of a feature that is off is not listed, and the
/// settings search does not find it.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_keys.dart';

/// The feature [area] belongs to, or null for one that is core — or, for
/// Reminders, for one that waits on two: see [areaShown].
LibraryFeature? featureOfArea(SettingsAreaId area) => switch (area) {
  SettingsAreaId.journal => LibraryFeature.journal,
  SettingsAreaId.search => LibraryFeature.search,
  SettingsAreaId.study => LibraryFeature.kindFlashcards,
  SettingsAreaId.catalogs => LibraryFeature.catalogs,
  SettingsAreaId.transcription => LibraryFeature.transcription,
  SettingsAreaId.textRecognition => LibraryFeature.ocr,
  SettingsAreaId.general ||
  SettingsAreaId.appearance ||
  SettingsAreaId.themes ||
  SettingsAreaId.editor ||
  SettingsAreaId.shortcuts ||
  SettingsAreaId.commands ||
  SettingsAreaId.export ||
  SettingsAreaId.diagnostics ||
  // Core: a look-up is offered wherever there is text to select.
  SettingsAreaId.dictionaries ||
  // Always listed: it is where the switches are (#1109).
  SettingsAreaId.features ||
  SettingsAreaId.folders ||
  SettingsAreaId.navigation ||
  SettingsAreaId.trashHistory ||
  SettingsAreaId.sync ||
  // Serves both todo and the calendar: see [areaShown].
  SettingsAreaId.reminders => null,
};

/// Whether the settings list [area] with [features] as they are: the
/// feature's, and for Reminders either of the two it serves.
bool areaShown(SettingsAreaId area, Features features) => switch (area) {
  SettingsAreaId.reminders =>
    features.isOn(LibraryFeature.todo) ||
        features.isOn(LibraryFeature.calendar),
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
/// conversion asks nothing of the readers. Nor is where a day of the
/// journal's calendar opens: that calendar is the journal's, and stays with
/// the events of `calendar.txt` off.
final Map<Key, Set<LibraryFeature>> _featuresOfRow = {
  // Appearance.
  SettingsKeys.epubLook: {LibraryFeature.readers},
  SettingsKeys.epubStatusClock: {LibraryFeature.readers},
  SettingsKeys.epubStatusBattery: {LibraryFeature.readers},
  SettingsKeys.comicLook: {LibraryFeature.readers},
  // Editor. The paste is web capture's: with it off nothing converts.
  SettingsKeys.convertHtmlOnPaste: {LibraryFeature.capture},
  // Dictionaries.
  SettingsKeys.dictionaryPdfLanguage: {LibraryFeature.readers},
  // Folders and paths.
  SettingsKeys.listFolder: {LibraryFeature.kindList},
  SettingsKeys.templateFolder: {LibraryFeature.templates},
  SettingsKeys.templateHelp: {LibraryFeature.templates},
  SettingsKeys.annotationsFolder: {LibraryFeature.annotations},
  SettingsKeys.captureFolder: {LibraryFeature.capture},
  SettingsKeys.quickNote: {LibraryFeature.quickNote},
  // Journal.
  SettingsKeys.journalTemplate: {LibraryFeature.templates},
  SettingsKeys.journalEventTimes: {LibraryFeature.calendar},
  // Maintenance.
  SettingsKeys.icsImport: {LibraryFeature.calendar},
  SettingsKeys.icsExport: {LibraryFeature.calendar},
};

/// Whether the settings show the row [key] with [features] as they are.
bool rowShown(Key? key, Features features) =>
    _featuresOfRow[key]?.any(features.isOn) ?? true;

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
