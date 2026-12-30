/// The settings areas, listed once (issue #172).
///
/// The phone shows them as a list whose rows open each area's screen; the
/// desktop shows the same list as the left column, with the selected
/// area on the right. Both read [settingsAreas], so an area added here
/// shows up in both shapes, with the same icon, name and group.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/core/sealed/device_folders.dart';
import 'package:niman/src/core/settings/features.dart';
import 'package:niman/src/core/settings/library_features.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/transcription/transcription_models.dart';
import 'package:niman/src/ui/close_to_tray.dart';
import 'package:niman/src/ui/features/settings_features.dart';
import 'package:niman/src/ui/journal/settings_journal.dart';
import 'package:niman/src/ui/keyboard_shortcuts.dart';
import 'package:niman/src/ui/ocr/ocr_settings_section.dart';
import 'package:niman/src/ui/ocr/settings_text_recognition.dart';
import 'package:niman/src/ui/seal/seal_settings.dart';
import 'package:niman/src/ui/settings_appearance.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_area_features.dart';
import 'package:niman/src/ui/settings_dictionaries.dart';
import 'package:niman/src/ui/settings_editor.dart';
import 'package:niman/src/ui/settings_folders_paths.dart';
import 'package:niman/src/ui/settings_general.dart';
import 'package:niman/src/ui/settings_help.dart';
import 'package:niman/src/ui/settings_host.dart';
import 'package:niman/src/ui/settings_index.dart';
import 'package:niman/src/ui/settings_navigation_layout.dart';
import 'package:niman/src/ui/settings_themes.dart';
import 'package:niman/src/ui/settings_transcription.dart';
import 'package:niman/src/ui/settings_transfer.dart';
import 'package:niman/src/ui/settings_trash_history.dart';
import 'package:niman/src/ui/shelf/settings_catalogs.dart';
import 'package:niman/src/ui/statistics/settings_statistics.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/study/settings_study.dart';
import 'package:niman/src/ui/sync/sync_labels.dart';
import 'package:niman/src/ui/sync/sync_settings_screen.dart';
import 'package:path/path.dart' as p;

/// Which area a settings row lives in.
enum SettingsAreaId {
  /// The app for every library: its language, the tray, its updates.
  general,

  /// How bright the app is, and the theme it wears (issue #269).
  themes,

  /// The keyboard shortcuts.
  shortcuts,

  /// Text recognition: the OCR engine and languages (#593).
  textRecognition,

  /// The voice-note models.
  transcription,

  /// Dictionaries: the packs Look up reads, downloaded per language (#1382).
  dictionaries,

  /// What explains Niman, the commands (#207) among it, its version and its
  /// logs.
  help,

  /// The library's server.
  sync,

  /// Whether its files are encrypted on this device.
  encryption,

  /// What the library uses: the switches of its features (#1109).
  features,

  /// How the interface, the books and the comics look in this library.
  appearance,

  /// The editors and how they behave.
  editor,

  /// The library's folders.
  folders,

  /// The bar's and the rail's order and destinations (#536).
  navigation,

  /// The journal (#7), its calendar and the reminders.
  journal,

  /// Study: the flashcards' daily new cards and their reviews (#533).
  study,

  /// What the activity record keeps (#1576).
  statistics,

  /// The library's OPDS catalogs (#1520).
  catalogs,

  /// Trash and note history.
  trashHistory,

  /// What the library's search reads, its PDFs and books among it (#1510),
  /// and the repair of its index.
  searchIndex,

  /// Imports, conversions, and what an export is made on (#1285).
  transfer,
}

/// A place in the settings: an area, and a row in it to flash (#229).
///
/// The command palette answers with settings rows as well as commands
/// and notes, and a pick has to open the settings *there* — the area and
/// the row — rather than on the home with a search to redo. A null area is
/// the settings home, whose own rows switch and close the library.
typedef SettingsTarget = ({SettingsAreaId? area, Key? row});

/// What an area edits: the app, or the open library.
enum SettingsGroup {
  /// The installation: the same for every library.
  app,

  /// The open library, whose name the group carries.
  library,
}

/// One area of the settings: how it is listed and how it is built.
final class SettingsArea {
  /// Describes the area [id].
  const new({
    required this.id,
    required this.group,
    required this.rowKey,
    required this.icon,
    required this.title,
    required this.build,
    this.subtitle,
    this.listenable,
    this.enabled = true,
    this.disabledNote,
  });

  /// Which area this is.
  final SettingsAreaId id;

  /// Where it is listed.
  final SettingsGroup group;

  /// The key its row in the list carries.
  final Key rowKey;

  /// Its outline icon, read at build (sync's follows its status).
  final IconData Function() icon;

  /// Its name.
  final String title;

  /// What it is about right now (the sync status), what is in it, or what
  /// tells it apart from a neighbour that looks alike (#264), read at
  /// build; null shows nothing.
  final String? Function()? subtitle;

  /// What [icon] and [subtitle] follow, rebuilt when it changes.
  final Listenable? listenable;

  /// Whether it can be opened here: the shortcut reference needs a
  /// keyboard to press.
  final bool enabled;

  /// Why it cannot, shown under its name.
  final String? disabledNote;

  /// Builds its screen, with the highlight as the row the search landed on.
  final Widget Function(Key? highlight) build;
}

/// Every area the settings show, in their order.
///
/// Some exist only where they can work: Sync when the session has a sync
/// engine, Transcription when the installation has models.
/// [openArea] opens another area at a row, the way the settings search
/// does: Commands, in Help and info, uses it to lead to Keyboard shortcuts.
List<SettingsArea> settingsAreas({
  required LibrarySession controller,
  required EditorSpellCheck? spellCheck,
  required TranscriptionModels? transcription,
  required bool keyboardAttached,
  OcrInstallation? ocr,
  SettingsHost host = const SettingsHost(),
  void Function(SettingsAreaId area, Key? row)? openArea,
}) {
  final sync = controller.sync;
  final features = controller.librarySettings.features.value;
  final all = <SettingsArea>[
    SettingsArea(
      id: SettingsAreaId.general,
      group: SettingsGroup.app,
      rowKey: const Key('settings-area-general'),
      icon: () => Icons.tune,
      title: AppStrings.settingsAreaGeneral,
      subtitle: () => AppStrings.settingsGeneralHint(tray: CloseToTray.offered),
      build: (highlight) =>
          SettingsGeneralScreen(controller: controller, highlight: highlight),
    ),
    // The look has its own area (issue #269): the brightness, and the
    // theme the app wears, shipped or made.
    SettingsArea(
      id: SettingsAreaId.themes,
      group: SettingsGroup.app,
      rowKey: const Key('settings-area-themes'),
      icon: () => Icons.palette_outlined,
      title: AppStrings.settingsSectionThemes,
      build: (highlight) =>
          SettingsThemesScreen(controller: controller, highlight: highlight),
    ),
    // The reference is useless without a keyboard to press: with none
    // seen, the row says so instead of opening a dead end.
    SettingsArea(
      id: SettingsAreaId.shortcuts,
      group: SettingsGroup.app,
      rowKey: const Key('keyboard-shortcuts'),
      icon: () => Icons.keyboard_alt_outlined,
      title: AppStrings.keyboardShortcutsTitle,
      enabled: keyboardAttached,
      disabledNote: AppStrings.settingsAreaKeyboardDisabled,
      subtitle: () => AppStrings.keyboardShortcutsSubtitle,
      build: (highlight) =>
          KeyboardShortcutsScreen(controller: controller, highlight: highlight),
    ),
    // App-wide, like the engine and the languages it lists.
    if (ocr != null)
      SettingsArea(
        id: SettingsAreaId.textRecognition,
        group: SettingsGroup.app,
        rowKey: const Key('settings-area-text-recognition'),
        listenable: ocr,
        icon: () => Icons.document_scanner_outlined,
        title: AppStrings.settingsSectionTextRecognition,
        subtitle: () =>
            '${ocr.defaultLanguage().native} · '
            '${ocrQualityLabel(ocr.settings.quality)}',
        build: (highlight) => SettingsTextRecognitionScreen(
          controller: controller,
          installation: ocr,
          highlight: highlight,
        ),
      ),
    // App-wide, like the models it points at.
    if (transcription != null)
      SettingsArea(
        id: SettingsAreaId.transcription,
        group: SettingsGroup.app,
        rowKey: const Key('settings-area-transcription'),
        listenable: transcription,
        icon: () => Icons.mic_outlined,
        title: AppStrings.settingsSectionTranscription,
        subtitle: () {
          final model = transcription.defaultModel;
          return model == null
              ? '${AppStrings.transcriptionModelTitle}: '
                    '${AppStrings.transcriptionModelNone}'
              : AppStrings.transcriptionModelName(model);
        },
        build: (highlight) => SettingsTranscriptionScreen(
          controller: controller,
          models: transcription,
          highlight: highlight,
        ),
      ),
    // App-wide: the packs live in the app's data folder, not in a library
    // (docs/records/dictionary.md, decision 14).
    SettingsArea(
      id: SettingsAreaId.dictionaries,
      group: SettingsGroup.app,
      rowKey: const Key('settings-area-dictionaries'),
      icon: () => Icons.menu_book_outlined,
      title: AppStrings.settingsSectionDictionaries,
      build: (highlight) => SettingsDictionariesScreen(
        controller: controller,
        highlight: highlight,
      ),
    ),
    SettingsArea(
      id: SettingsAreaId.help,
      group: SettingsGroup.app,
      rowKey: const Key('settings-area-help'),
      icon: () => Icons.help_outline,
      title: AppStrings.settingsAreaHelp,
      subtitle: () => AppStrings.settingsHelpHint,
      build: (highlight) => SettingsHelpScreen(
        controller: controller,
        highlight: highlight,
        // Only where the way in is open: the shortcuts need a keyboard.
        openShortcuts: openArea == null || !keyboardAttached
            ? null
            : (command) => openArea(
                SettingsAreaId.shortcuts,
                command == null ? null : shortcutRowKey(command),
              ),
      ),
    ),
    // The status rides on the row (issue #104): whether this library
    // syncs, and when it last did, is what the row is for.
    if (sync != null)
      SettingsArea(
        id: SettingsAreaId.sync,
        group: SettingsGroup.library,
        rowKey: const Key('settings-area-sync'),
        listenable: sync,
        icon: () => sync.status.configured
            ? syncStatusIcon(sync.status)
            : Icons.cloud_off_outlined,
        title: AppStrings.settingsSectionSync,
        subtitle: () => syncStatusLine(sync.status, DateTime.now()),
        build: (highlight) => SettingsHighlight(
          target: highlight,
          child: SyncSettingsScreen(
            sync: sync,
            libraryName: p.basename(controller.root ?? ''),
          ),
        ),
      ),
    SettingsArea(
      id: SettingsAreaId.encryption,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-encryption'),
      icon: () => Icons.lock_outline,
      title: AppStrings.sealTitle,
      subtitle: () => DeviceFolders.sealedLibrary != null
          ? AppStrings.sealOn
          : AppStrings.sealOff,
      build: (highlight) => SettingsHighlight(
        target: highlight,
        child: SealSettings(controller: controller),
      ),
    ),
    SettingsArea(
      id: SettingsAreaId.features,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-features'),
      icon: () => Icons.grid_view_outlined,
      title: AppStrings.featuresTitle,
      build: (highlight) => SettingsFeaturesScreen(
        controller: controller,
        host: host,
        highlight: highlight,
      ),
    ),
    SettingsArea(
      id: SettingsAreaId.appearance,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-appearance'),
      icon: () => Icons.text_fields,
      title: AppStrings.settingsSectionAppearance,
      subtitle: () => features.isOn(LibraryFeature.readers)
          ? AppStrings.settingsAppearanceHint
          : null,
      build: (highlight) => SettingsAppearanceScreen(
        controller: controller,
        highlight: highlight,
      ),
    ),
    SettingsArea(
      id: SettingsAreaId.editor,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-editor'),
      icon: () => Icons.edit_outlined,
      title: AppStrings.settingsSectionEditor,
      build: (highlight) => SettingsEditorScreen(
        controller: controller,
        spellCheck: spellCheck,
        highlight: highlight,
      ),
    ),
    SettingsArea(
      id: SettingsAreaId.folders,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-folders'),
      icon: () => Icons.folder_outlined,
      title: AppStrings.settingsAreaFolders,
      build: (highlight) => SettingsFoldersPathsScreen(
        controller: controller,
        attachments: host.attachments,
        highlight: highlight,
      ),
    ),
    SettingsArea(
      id: SettingsAreaId.navigation,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-navigation'),
      icon: () => Icons.view_week_outlined,
      title: AppStrings.settingsAreaNavigation,
      build: (highlight) => SettingsNavigationLayoutScreen(
        controller: controller,
        highlight: highlight,
        // Only where the way in is open: the page links to Features.
        openFeatures: openArea == null
            ? null
            : () => openArea(SettingsAreaId.features, null),
      ),
    ),
    SettingsArea(
      id: SettingsAreaId.journal,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-journal'),
      icon: () => Icons.calendar_today_outlined,
      title: AppStrings.settingsAreaJournal,
      subtitle: () => _journalHint(features),
      build: (highlight) =>
          SettingsJournalScreen(controller: controller, highlight: highlight),
    ),
    SettingsArea(
      id: SettingsAreaId.study,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-study'),
      icon: () => Icons.style_outlined,
      title: AppStrings.tabStudy,
      build: (highlight) =>
          SettingsStudyScreen(controller: controller, highlight: highlight),
    ),
    SettingsArea(
      id: SettingsAreaId.statistics,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-statistics'),
      icon: () => Icons.insert_chart_outlined,
      title: AppStrings.studyStatsTitle,
      build: (highlight) => SettingsStatisticsScreen(
        controller: controller,
        highlight: highlight,
      ),
    ),
    // The way to the first catalog that needs no Shelf (#1520): the tab
    // starts hidden and is offered once a catalog is added.
    SettingsArea(
      id: SettingsAreaId.catalogs,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-catalogs'),
      icon: () => Icons.cloud_outlined,
      title: AppStrings.shelfCatalogs,
      build: (highlight) =>
          SettingsCatalogsScreen(controller: controller, highlight: highlight),
    ),
    SettingsArea(
      id: SettingsAreaId.trashHistory,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-trash-history'),
      icon: () => Icons.restore,
      title: AppStrings.settingsAreaTrashHistory,
      build: (highlight) => SettingsTrashHistoryScreen(
        controller: controller,
        highlight: highlight,
      ),
    ),
    SettingsArea(
      id: SettingsAreaId.searchIndex,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-index'),
      icon: () => Icons.manage_search,
      title: AppStrings.settingsAreaIndex,
      subtitle: () => features.isOn(LibraryFeature.search)
          ? AppStrings.settingsIndexHint
          : null,
      build: (highlight) =>
          SettingsIndexScreen(controller: controller, highlight: highlight),
    ),
    SettingsArea(
      id: SettingsAreaId.transfer,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-transfer'),
      icon: () => Icons.swap_vert,
      title: AppStrings.settingsAreaTransfer,
      build: (highlight) => SettingsTransferScreen(
        controller: controller,
        convert: host.convert,
        highlight: highlight,
      ),
    ),
  ];
  // The area of a feature that is off is not listed (#1109): the list and
  // the search read this one answer.
  return [
    for (final area in all)
      if (areaShown(area.id, features)) area,
  ];
}

/// What is under Journal and calendar's name: all it is about, or, where only
/// the reminders are left in it, those.
String? _journalHint(Features features) {
  final journal = features.isOn(LibraryFeature.journal);
  final calendar = features.isOn(LibraryFeature.calendar);
  if (!journal && !calendar) return AppStrings.settingsSectionReminders;
  final all = journal && calendar && features.isOn(LibraryFeature.todo);
  return all ? AppStrings.settingsJournalHint : null;
}
