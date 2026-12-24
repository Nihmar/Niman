import 'package:niman/src/library/session.dart';
import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/transcription/transcription_models.dart';
import 'package:niman/src/ui/settings_area_features.dart';
import 'package:niman/src/ui/settings_areas.dart';
import 'package:niman/src/ui/settings_convert.dart';
import 'package:niman/src/ui/settings_search_appearance.dart';
import 'package:niman/src/ui/settings_search_areas.dart';
import 'package:niman/src/ui/settings_search_dictionaries.dart';
import 'package:niman/src/ui/settings_search_editor.dart';
import 'package:niman/src/ui/settings_search_entry.dart';
import 'package:niman/src/ui/settings_search_general.dart';
import 'package:niman/src/ui/settings_search_help.dart';
import 'package:niman/src/ui/settings_search_home.dart';
import 'package:niman/src/ui/settings_search_library.dart';
import 'package:niman/src/ui/settings_search_row.dart';
import 'package:niman/src/ui/settings_search_scope.dart';
import 'package:niman/src/ui/settings_search_services.dart';
import 'package:niman/src/ui/settings_search_shortcuts.dart';
import 'package:niman/src/ui/settings_search_transfer.dart';

export 'package:niman/src/ui/settings_search_entry.dart';
export 'package:niman/src/ui/settings_search_match.dart';

/// Everything the settings search can find (issue #104): the [areas], their
/// rows and those of the settings home.
///
/// [areas] are the ones the settings list here and now ([settingsAreas]): a
/// row whose area is not among them — its feature is off (#1109), its engine
/// is not in this build — is not found either.
///
/// Without [commandRows] the rows of the commands and their keys are left out,
/// for a list that has the commands themselves: the palette's.
///
/// Titles are localized at build time; values load on demand for the matches
/// only.
List<SettingsSearchEntry> settingsSearchEntries({
  required LibrarySession controller,
  required List<SettingsArea> areas,
  required String libraryName,
  EditorSpellCheck? spellCheck,
  TranscriptionModels? transcription,
  OcrInstallation? ocr,
  SettingsConvert? convert,
  bool managesAttachments = false,
  bool keyboardAttached = true,
  bool libraryRows = true,
  bool commandRows = true,
}) {
  final scope = SettingsSearchScope(
    controller: controller,
    managesAttachments: managesAttachments,
  );
  final rows = <SettingsSearchRow>[
    ...generalSearchRows(scope),
    ...appearanceSearchRows(scope),
    ...editorSearchRows(scope, spellCheck: spellCheck),
    ...librarySearchRows(scope),
    ...transferSearchRows(scope, convert: convert),
    ...helpSearchRows(scope),
    ...serviceSearchRows(scope, ocr: ocr, transcription: transcription),
    ...dictionarySearchRows(),
    if (libraryRows) ...homeSearchRows(),
  ];
  final titles = {for (final row in rows) row.title};
  final byId = {for (final area in areas) area.id: area};
  // A row whose feature is off is not found (#1109): it is not listed either.
  final features = controller.librarySettings.features.value;
  return [
    for (final area in areas)
      SettingsSearchEntry.ofArea(
        area,
        keywords: areaSearchWords(area.id),
        libraryName: libraryName,
      ),
    for (final row in [
      ...rows,
      if (commandRows)
        ...shortcutSearchRows(
          titles: titles,
          keyboardAttached: keyboardAttached,
        ),
    ])
      if (!rowShown(row.rowKey, features))
        ...const <SettingsSearchEntry>[]
      else if (row.areaId case final id?) ...[
        if (byId[id] case final area?)
          SettingsSearchEntry.inArea(row, area, libraryName: libraryName),
      ] else
        SettingsSearchEntry.onHome(row, libraryName: libraryName),
  ];
}
