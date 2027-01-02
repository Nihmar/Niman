/// The keys of the settings rows, in one place (issue #104).
///
/// Every row the settings search can find is named twice: once by the
/// screen that draws it, once by the index that points at it. As two
/// string literals those two names drift apart in silence — rename the
/// row's key and the search still finds the entry, still pushes the
/// screen, and simply never highlights anything, with nothing to fail.
///
/// Named here instead, so the two sides cannot disagree: a rename is one
/// edit, and a name that no longer exists is a compile error. The same
/// reason `Strings` is an abstract class rather than a map of fallbacks.
library;

// The members need no per-member docs: each is the key of the row its
// name says, and the screens and the index read them by that name.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';
import 'package:niman/src/activity/activity_choice.dart';
import 'package:niman/src/core/settings/library_features.dart';

/// The key of every settings row that can be searched for.
abstract final class SettingsKeys {
  // Look and reading.
  static const language = Key('language-choice');
  static const weekStart = Key('week-start-setting');
  static const uiTextScale = Key('ui-text-scale-setting');
  static const closeToTray = Key('close-to-tray-setting');
  static const keepOpen = Key('keep-open-setting');
  static const treeBoxes = Key('tree-boxes-setting');
  static const holidays = Key('holidays-setting');
  static const holidayMotion = Key('holiday-motion-setting');
  static const holidayDays = Key('holiday-days-setting');
  static const epubLook = Key('epub-look-setting');
  static const epubStatusClock = Key('epub-status-clock-setting');
  static const epubStatusBattery = Key('epub-status-battery-setting');
  static const comicLook = Key('comic-look-setting');
  // Export (#1285).
  static const pdfPaper = Key('pdf-paper-setting');
  static const exportNote = Key('export-note-setting');
  static const exportLibrary = Key('export-library-setting');

  // Catalogs (#1520).
  static const catalogs = Key('catalogs-setting');
  static const booksFolder = Key('books-folder-setting');

  // Themes (issue #269).
  static const brightness = Key('theme-brightness-setting');

  /// The theme the app wears: the whole list of them, which is one
  /// setting with one screenful of choices.
  static const theme = Key('theme-setting');

  /// One theme's row, by the id it is stored under: a shipped palette's
  /// (`gruvbox`) or a custom theme's (`custom:<id>`).
  static Key themeRow(String id) => Key('theme-row-$id');

  // Editor.
  static const toolbar = Key('toolbar-setting');
  static const editorSource = Key('editor-source-setting');
  static const editorWysiwyg = Key('editor-wysiwyg-setting');
  static const lineNumbers = Key('line-numbers-setting');
  static const readableLineLength = Key('readable-line-length-setting');
  static const noteColumnWidth = Key('note-column-width-setting');
  static const typewriter = Key('typewriter-setting');
  static const cascadeChecklist = Key('cascade-checklist-setting');
  static const linkPreview = Key('link-preview-setting');
  static const frontmatterPanel = Key('frontmatter-panel-setting');
  static const frontmatterPanelInSource = Key(
    'frontmatter-panel-in-source-setting',
  );
  static const convertHtmlOnPaste = Key('convert-html-on-paste-setting');
  static const smartTypography = Key('smart-typography-setting');
  static const linkType = Key('link-type');
  static const linkUpdate = Key('link-update');
  static const newItemLocation = Key('new-item-location');
  static const noteTextScale = Key('note-text-scale-setting');
  static const sourceFont = Key('source-font-setting');
  static const indentWidth = Key('indent-width');
  static const tidyOnClose = Key('tidy-on-close-setting');
  static const lintRules = Key('lint-rules-setting');
  static const keyboardOnOpen = Key('keyboard-on-open-setting');
  static const spellCheck = Key('spell-check-setting');
  static const spellDictionary = Key('spell-dictionary-setting');

  // Folders and paths.
  static const quickNote = Key('quick-note-setting');
  static const listFolder = Key('list-folder-setting');
  static const templateFolder = Key('template-folder-setting');
  static const templateHelp = Key('template-help-setting');
  static const attachmentsFolder = Key('attachments-folder-setting');
  static const attachmentsManage = Key('attachments-manage-setting');
  static const annotationsFolder = Key('annotations-folder-setting');
  static const captureFolder = Key('capture-folder-setting');

  /// The folder new projects are made in (#1590).
  static const projectsFolder = Key('projects-folder-setting');
  static const exportFolder = Key('export-folder-setting');
  static const libraryPath = Key('library-path');
  static const journalFolder = Key('journal-folder-setting');
  static const journalEntryName = Key('journal-entry-name-setting');
  static const journalTemplate = Key('journal-template-setting');
  static const journalDayStart = Key('journal-day-start-setting');
  static const journalCalendarNewTab = Key('journal-calendar-new-tab-setting');
  static const journalEventTimes = Key('journal-event-times-setting');
  static const newCardsPerDay = Key('new-cards-per-day-setting');
  static const suspendLeeches = Key('suspend-leeches-setting');
  static const resetAllReviews = Key('reset-all-reviews-setting');
  static Key recorded(ActivityKind kind) => Key('record-${kind.name}-setting');
  static const goalBooks = Key('goal-books-setting');
  static const goalMinutes = Key('goal-minutes-setting');
  static const navigationScope = Key('navigation-scope-setting');
  static const navigationStart = Key('navigation-start-setting');
  static const navigationPhoneBar = Key('navigation-phone-bar-setting');

  // Features (#1109): one row per switch, by the id it is stored under.
  static Key featureRow(LibraryFeature feature) =>
      Key('feature-row-${feature.id}');

  // Search.
  static const searchBooks = Key('search-books-setting');
  static const searchBooksProgress = Key('search-books-progress');

  // Trash and history.
  static const trash = Key('trash-setting');
  static const openTrash = Key('open-trash-setting');
  // Not a settings row: the trash screen's own Empty action.
  static const trashEmptyAction = Key('empty-trash-action');
  static const trashAutoEmpty = Key('trash-auto-empty-setting');
  static const historyVersions = Key('history-versions-setting');
  static const historyInterval = Key('history-interval-setting');

  // Updates.
  static const autoUpdate = Key('auto-update-setting');
  static const checkUpdates = Key('check-updates-setting');
  static const releasePage = Key('release-page-setting');

  // Help and info.
  static const commands = Key('commands-setting');
  static const debugLogs = Key('debug-logs-setting');
  static const exportLog = Key('export-log-setting');
  static const appVersion = Key('app-version');
  static const changelog = Key('changelog-setting');
  static const welcomeDeck = Key('welcome-deck-setting');
  static const welcomeTour = Key('welcome-tour-setting');
  static const cheatsheet = Key('cheatsheet-setting');

  // Sync: the rows of a library that has its server.
  static const syncAuto = Key('sync-auto');
  static const syncInterval = Key('sync-interval');
  static const syncWifiOnly = Key('sync-wifi-only');
  static const syncServer = Key('sync-edit-server');
  static const syncRetest = Key('sync-retest');
  static const syncForgetCertificate = Key('sync-forget-certificate');
  static const syncDisconnect = Key('sync-disconnect');

  // Reminders.
  static const reminderShowTokens = Key('reminder-show-tokens');

  // Transcription.
  static const transcriptionModel = Key('transcription-model-setting');
  static const transcriptionLanguage = Key('transcription-language-setting');

  // Text recognition.
  static const ocrQuality = Key('ocr-quality-setting');
  static const ocrLanguage = Key('ocr-language-setting');
  static const ocrAlso = Key('ocr-also-setting');

  // Dictionaries.
  static const dictionaryDownload = Key('dictionary-download-setting');
  static const dictionaryPdfLanguage = Key('dictionary-pdf-language-setting');

  // Index and search, Import, convert, export, and the library's own two
  // rows: actions rather than settings, searchable all the same.
  static const reindex = Key('reindex-setting');
  static const rebuildIndex = Key('rebuild-index-setting');
  static const notionImport = Key('notion-import-setting');
  static const icsImport = Key('ics-import-setting');
  static const icsExport = Key('ics-export-setting');
  static const importFolder = Key('import-folder-setting');
  static const epubConvert = Key('epub-convert-setting');
  static const htmlConvert = Key('html-convert-setting');
  static const switchLibrary = Key('switch-library-setting');
  static const closeLibrary = Key('close-library-setting');
}
