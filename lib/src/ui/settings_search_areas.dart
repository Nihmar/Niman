import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/strings.dart';

/// What finds a whole area of the settings besides its name: the words people
/// use for what is in it, in the app's language, and the names that are the
/// same in all of them.
///
/// A switch, so that a new area does not compile until someone has thought of
/// how it is looked for.
String areaSearchWords(SettingsAreaId area) => switch (area) {
  SettingsAreaId.general => AppStrings.settingsSectionUpdates,
  SettingsAreaId.themes => AppStrings.settingsWordsThemes,
  SettingsAreaId.shortcuts => AppStrings.settingsWordsShortcuts,
  SettingsAreaId.textRecognition =>
    'OCR, Tesseract, ${AppStrings.settingsWordsOcr}',
  SettingsAreaId.dictionaries => AppStrings.settingsWordsDictionaries,
  SettingsAreaId.help => 'log, ${AppStrings.settingsWordsAbout}',
  SettingsAreaId.encryption =>
    '${AppStrings.syncPasswordLabel}, ${AppStrings.sealLock}',
  SettingsAreaId.features => [
    AppStrings.settingsWordsFeatures,
    AppStrings.featurePresetEverything,
    AppStrings.featurePresetWriting,
    AppStrings.featurePresetNotesOnly,
    AppStrings.featurePresetTasks,
  ].join(', '),
  SettingsAreaId.folders => AppStrings.settingsWordsFolders,
  SettingsAreaId.navigation => AppStrings.settingsWordsNavigation,
  SettingsAreaId.study => AppStrings.settingsWordsStudy,
  SettingsAreaId.statistics => AppStrings.settingsWordsStatistics,
  SettingsAreaId.catalogs => 'OPDS',
  SettingsAreaId.searchIndex => 'PDF, EPUB, ${AppStrings.settingsWordsIndex}',
  SettingsAreaId.trashHistory => AppStrings.settingsWordsTrash,
  SettingsAreaId.sync =>
    'WebDAV, Nextcloud, server, ${AppStrings.settingsWordsSync}',
  SettingsAreaId.transcription =>
    'Whisper, ${AppStrings.settingsWordsTranscription}',
  // Their rows are what is looked for, and carry the words.
  SettingsAreaId.appearance ||
  SettingsAreaId.editor ||
  SettingsAreaId.transfer ||
  SettingsAreaId.journal => '',
};
