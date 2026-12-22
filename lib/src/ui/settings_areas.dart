/// The settings areas, listed once (issue #172).
///
/// The phone shows them as a list whose rows open each area's screen; the
/// desktop shows the same list as the left column, with the selected
/// area on the right. Both read [settingsAreas], so an area added here
/// shows up in both shapes, with the same icon, name and group.
library;

import 'package:flutter/material.dart';
import 'package:niman/src/library/session.dart';
import 'package:niman/src/ocr/ocr_installation.dart';
import 'package:niman/src/spellcheck/editor_spell_check.dart';
import 'package:niman/src/transcription/transcription_models.dart';
import 'package:niman/src/ui/features/settings_features.dart';
import 'package:niman/src/ui/journal/settings_journal.dart';
import 'package:niman/src/ui/keyboard_shortcuts.dart';
import 'package:niman/src/ui/ocr/ocr_settings_section.dart';
import 'package:niman/src/ui/ocr/settings_text_recognition.dart';
import 'package:niman/src/ui/settings_appearance.dart';
import 'package:niman/src/ui/settings_area.dart';
import 'package:niman/src/ui/settings_area_features.dart';
import 'package:niman/src/ui/settings_book_search.dart';
import 'package:niman/src/ui/settings_commands.dart';
import 'package:niman/src/ui/settings_diagnostics.dart';
import 'package:niman/src/ui/settings_dictionaries.dart';
import 'package:niman/src/ui/settings_editor.dart';
import 'package:niman/src/ui/settings_export.dart';
import 'package:niman/src/ui/settings_folders_paths.dart';
import 'package:niman/src/ui/settings_host.dart';
import 'package:niman/src/ui/settings_navigation_layout.dart';
import 'package:niman/src/ui/settings_reminders.dart';
import 'package:niman/src/ui/settings_themes.dart';
import 'package:niman/src/ui/settings_transcription.dart';
import 'package:niman/src/ui/settings_trash_history.dart';
import 'package:niman/src/ui/settings_updates.dart';
import 'package:niman/src/ui/shelf/settings_catalogs.dart';
import 'package:niman/src/ui/strings.dart';
import 'package:niman/src/ui/study/settings_study.dart';
import 'package:niman/src/ui/sync/sync_labels.dart';
import 'package:niman/src/ui/sync/sync_settings_screen.dart';
import 'package:path/path.dart' as p;

/// Which area a settings row lives in.
enum SettingsAreaId {
  /// The app's own look: language, text sizes, layout.
  appearance,

  /// How bright the app is, and the theme it wears (issue #269).
  themes,

  /// The editors and how they behave.
  editor,

  /// The keyboard shortcuts.
  shortcuts,

  /// What the command palette can run, and when (#207).
  commands,

  /// What an export is made on: the PDF's paper (#1285).
  export,

  /// The release channel.
  updates,

  /// Logs, version, changelog.
  diagnostics,

  /// What the library uses: the switches of its features (#1109).
  features,

  /// The library's folders.
  folders,

  /// The journal (#7).
  journal,

  /// Study: the flashcards' daily new cards and their reviews (#533).
  study,

  /// The library's OPDS catalogs (#1520).
  catalogs,

  /// The bar's and the rail's order and destinations (#536).
  navigation,

  /// What the library's search reads: its PDFs and books (#1510).
  search,

  /// Trash and note history.
  trashHistory,

  /// The library's server.
  sync,

  /// The voice-note models.
  transcription,

  /// Text recognition: the OCR engine and languages (#593).
  textRecognition,

  /// Reminder notifications.
  reminders,

  /// Dictionaries: the packs Look up reads, downloaded per language (#1382).
  dictionaries,
}

/// A place in the settings: an area, and a row in it to flash (#229).
///
/// The command palette answers with settings rows as well as commands
/// and notes, and a pick has to open the settings *there* — the area and
/// the row — rather than on the home with a search to redo. A null area is
/// the settings home, whose own rows are the maintenance actions.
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

  /// What it is about right now (the sync status, the version), or what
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
/// Some exist only where they can work: Updates on the release channel
/// (issue #106), Sync when the session has a sync engine, Transcription
/// when the installation has models. [version] rides on the Updates row.
/// [openArea] opens another area at a row, the way the settings search
/// does: Commands uses it to lead to Keyboard shortcuts.
List<SettingsArea> settingsAreas({
  required LibrarySession controller,
  required EditorSpellCheck? spellCheck,
  required TranscriptionModels? transcription,
  required bool keyboardAttached,
  OcrInstallation? ocr,
  String? version,
  SettingsHost host = const SettingsHost(),
  void Function(SettingsAreaId area, Key? row)? openArea,
}) {
  final sync = controller.sync;
  final all = <SettingsArea>[
    SettingsArea(
      id: SettingsAreaId.appearance,
      group: SettingsGroup.app,
      rowKey: const Key('settings-area-appearance'),
      icon: () => Icons.tune,
      title: AppStrings.settingsSectionAppearance,
      build: (highlight) => SettingsAppearanceScreen(
        controller: controller,
        highlight: highlight,
      ),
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
    SettingsArea(
      id: SettingsAreaId.editor,
      group: SettingsGroup.app,
      rowKey: const Key('settings-area-editor'),
      icon: () => Icons.edit_outlined,
      title: AppStrings.settingsSectionEditor,
      build: (highlight) => SettingsEditorScreen(
        controller: controller,
        spellCheck: spellCheck,
        highlight: highlight,
      ),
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
    // Without a keyboard too: the phone reaches the palette's commands
    // as well, and they show there on the same conditions.
    SettingsArea(
      id: SettingsAreaId.commands,
      group: SettingsGroup.app,
      rowKey: const Key('settings-area-commands'),
      icon: () => Icons.bolt_outlined,
      title: AppStrings.commandsTitle,
      subtitle: () => AppStrings.commandsSubtitle,
      build: (highlight) => SettingsCommandsScreen(
        features: controller.librarySettings.features,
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
    // What an export is made on (#1285), the same for every library.
    SettingsArea(
      id: SettingsAreaId.export,
      group: SettingsGroup.app,
      rowKey: const Key('settings-area-export'),
      icon: () => Icons.ios_share,
      title: AppStrings.settingsSectionExport,
      build: (highlight) => SettingsExportScreen(
        controller: controller,
        convert: host.convert,
        highlight: highlight,
      ),
    ),
    // A test build lists it too, to say why it has nothing to check (#900),
    // and so does iOS, which the App Store updates.
    SettingsArea(
      id: SettingsAreaId.updates,
      group: SettingsGroup.app,
      rowKey: const Key('settings-area-updates'),
      icon: () => Icons.system_update_outlined,
      title: AppStrings.settingsSectionUpdates,
      subtitle: () => version,
      build: (highlight) =>
          SettingsUpdatesScreen(controller: controller, highlight: highlight),
    ),
    SettingsArea(
      id: SettingsAreaId.diagnostics,
      group: SettingsGroup.app,
      rowKey: const Key('settings-area-diagnostics'),
      icon: () => Icons.health_and_safety_outlined,
      title: AppStrings.settingsAreaDiagnostics,
      build: (highlight) => SettingsDiagnosticsScreen(
        controller: controller,
        highlight: highlight,
      ),
    ),
    // The library group's first row (#1109).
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
      id: SettingsAreaId.folders,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-folders'),
      icon: () => Icons.folder_outlined,
      title: AppStrings.settingsAreaFolders,
      build: (highlight) => SettingsFoldersPathsScreen(
        controller: controller,
        highlight: highlight,
      ),
    ),
    SettingsArea(
      id: SettingsAreaId.journal,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-journal'),
      icon: () => Icons.calendar_today_outlined,
      title: AppStrings.paletteGroupJournal,
      build: (highlight) =>
          SettingsJournalScreen(controller: controller, highlight: highlight),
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
      id: SettingsAreaId.study,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-study'),
      icon: () => Icons.style_outlined,
      title: AppStrings.tabStudy,
      build: (highlight) =>
          SettingsStudyScreen(controller: controller, highlight: highlight),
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
      id: SettingsAreaId.search,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-search'),
      icon: () => Icons.search,
      title: AppStrings.tabSearch,
      build: (highlight) => SettingsBookSearchScreen(
        controller: controller,
        highlight: highlight,
      ),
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
    // App-wide, like the models it points at, but under the library:
    // that is where the voice notes it transcribes live.
    if (transcription != null)
      SettingsArea(
        id: SettingsAreaId.transcription,
        group: SettingsGroup.library,
        rowKey: const Key('settings-area-transcription'),
        listenable: transcription,
        icon: () => Icons.mic_outlined,
        title: AppStrings.settingsSectionTranscription,
        subtitle: () {
          final model = transcription.defaultModel;
          return model == null
              ? AppStrings.transcriptionModelNone
              : AppStrings.transcriptionModelName(model);
        },
        build: (highlight) => SettingsTranscriptionScreen(
          controller: controller,
          models: transcription,
          highlight: highlight,
        ),
      ),
    SettingsArea(
      id: SettingsAreaId.reminders,
      group: SettingsGroup.library,
      rowKey: const Key('settings-area-reminders'),
      icon: () => Icons.notifications_outlined,
      title: AppStrings.settingsSectionReminders,
      build: (highlight) =>
          SettingsRemindersScreen(controller: controller, highlight: highlight),
    ),
  ];
  // The area of a feature that is off is not listed (#1109): the list and
  // the search read this one answer.
  final features = controller.librarySettings.features.value;
  return [
    for (final area in all)
      if (areaShown(area.id, features)) area,
  ];
}
