// The English strings: the source language every other file translates.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class EnglishStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  @override
  List<String> get monthNamesShort => const [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  @override
  List<String> get weekdayNames => const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Trash';
  @override
  String get trashOpenTitle => 'Open the trash';
  @override
  String get trashUseTitle => 'Use the trash';
  @override
  String get trashSubtitle => 'Off: deleting is permanent';
  @override
  String get trashAutoEmptyTitle => 'Auto-empty trash';
  @override
  String get trashAutoEmptySubtitle =>
      'Older deletions go for good when the library opens';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Never'
      : days == 1
      ? '1 day'
      : '$days days';
  @override
  String get debugLogsTitle => 'Debug logs';
  @override
  String get debugLogsSubtitle => 'Record app events in an in-memory buffer';
  @override
  String get lineNumbersTitle => 'Line numbers';
  @override
  String get lineNumbersSubtitle =>
      'Show the row-number column in the note editor';
  @override
  String get readableLineLengthTitle => 'Readable line length';
  @override
  String get readableLineLengthSubtitle =>
      "Keep a note's text in a centred column instead of the full "
      'width of the window';
  @override
  String get noteColumnWidthTitle => 'Column width';
  @override
  String get noteColumnWidthSubtitle =>
      'How wide the note column is; 100% is the default';
  @override
  String get keyboardOnOpenTitle => 'Keyboard on open';
  @override
  String get keyboardOnOpenSubtitle =>
      'Shows the keyboard as soon as a note opens. Off: at the first tap.';
  @override
  String get editorKindSource => 'Markdown source';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'The text with its symbols, such as # and **';
  @override
  String get editorKindWysiwygSubtitle => 'Formatted text, edited in place';
  @override
  String get editorKindLastOn => 'At least one editor has to stay on';
  @override
  String get settingsFolderToCreate => 'to create';
  @override
  String get settingsFolderOnUse =>
      'A missing folder is created the first time it is needed.';
  @override
  String get settingsFolderIsFile => 'A file has this name';
  @override
  String get settingsFolderUnreadable => 'Cannot be read';
  @override
  String get settingsSearchHint => 'Search settings';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 setting found' : '$count settings found';
  @override
  String get settingsSearchNothing =>
      'No setting has this name. Try a shorter word, or open:';
  @override
  String get settingsSearchFeaturesHint => 'Everything you can turn on';
  @override
  String get settingsWordsThemes => 'dark, light, dark theme, night, colors';
  @override
  String get settingsWordsTextSize =>
      'large text, small text, zoom, bigger letters';
  @override
  String get settingsWordsSpelling =>
      'spelling, spell checker, typos, mistakes, red underline';
  @override
  String get settingsWordsSync =>
      'backup, cloud, password, account, other devices';
  @override
  String get settingsWordsShortcuts => 'keys, key combinations, hotkeys';
  @override
  String get settingsWordsFolders => 'path, location, where files are saved';
  @override
  String get settingsWordsClock => 'clock, hour';
  @override
  String get settingsWordsTray =>
      'minimize, background, keep running, close button';
  @override
  String get settingsWordsFeatures =>
      'preset, turn on, turn off, hide, simplify';
  @override
  String get settingsWordsAbout =>
      'about, version, information, help, report a problem';
  @override
  String get settingsWordsProperties => 'metadata, header, fields';
  @override
  String get settingsWordsOcr => 'scan, photo, text from images';
  @override
  String get settingsWordsTranscription =>
      'voice, dictation, speech to text, recording';
  @override
  String get settingsWordsTrash =>
      'recover, restore, deleted notes, old versions';
  @override
  String get settingsWordsReminders => 'notifications, alerts, alarm';
  @override
  String get settingsWordsNavigation => 'bottom bar, tabs, menu, start page';
  @override
  String get settingsWordsStudy =>
      'flashcards, spaced repetition, decks, review';
  @override
  String get settingsWordsIndex =>
      'repair, missing notes, search finds nothing';
  @override
  String get settingsWordsDictionaries =>
      'meaning, definition, look up, vocabulary';
  @override
  String get settingsToggleOn => 'On';
  @override
  String get settingsToggleOff => 'Off';
  @override
  String settingTurnOnFirst(String setting) => 'Turn on “$setting” first';
  @override
  String get switchToWysiwygTooltip => 'Switch to the WYSIWYG editor';
  @override
  String get switchToSourceTooltip => 'Switch to the Markdown source';
  @override
  String get switchToSourceLabel => 'Source';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Look and reading';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Editor look';
  @override
  String get settingsEditorTidy => 'Markdown tidying';
  @override
  String get settingsSectionReminders => 'Reminders';
  @override
  String get keyboardShortcutsTitle => 'Keyboard shortcuts';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Library $name';
  @override
  String get settingsGroupLibraryHint => 'applies only to this library';
  @override
  String get settingsGroupAppHint => 'applies to every library';
  @override
  String get settingsAreaGeneral => 'General';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Language, notification area, updates' : 'Language, updates';
  @override
  String get settingsAreaHelp => 'Help and info';
  @override
  String get settingsHelpHint =>
      'Commands, Markdown cheatsheet, changelog, diagnostics';
  @override
  String get settingsAppearanceHint => 'Text, books, comics';
  @override
  String get settingsSectionDiagnostics => 'Diagnostics';
  @override
  String get settingsAreaJournal => 'Journal and calendar';
  @override
  String get settingsJournalHint => 'Entries, events, reminders';
  @override
  String get settingsAreaIndex => 'Index and search';
  @override
  String get settingsIndexHint => 'PDFs and books, repairing the index';
  @override
  String get settingsSectionSearchMisses => 'If the search misses a note';
  @override
  String get reindexSubtitle =>
      'Reads the notes from disk again. Try this first.';
  @override
  String get rebuildIndexSubtitle =>
      'Starts from nothing. The notes are not touched.';
  @override
  String get settingsAreaTransfer => 'Import, convert, export';
  @override
  String get settingsSectionImport => 'Import';
  @override
  String get settingsSectionConvert => 'Convert';
  @override
  String get settingsSectionCalendars => 'Calendars';
  @override
  String get settingsScopeDevice => 'only on this device';
  @override
  String get settingsScopeLibrary => 'for this library, on every device';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Folders and paths';
  @override
  String get settingsAreaTrashHistory => 'Trash and history';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Needs a connected physical keyboard';
  @override
  String get settingsSectionUpdates => 'Updates';
  @override
  String get autoUpdateTitle => 'Automatic updates';
  @override
  String get autoUpdateSubtitle =>
      'Check GitHub Releases at launch and every 6 hours';
  @override
  String get checkForUpdatesTitle => 'Check for updates';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version is available';
  @override
  String get updateUpToDate => 'Niman is up to date';
  @override
  String get updateNoneFound => 'No new version found yet';
  @override
  String get updateCheckFailed => 'Update check failed';
  @override
  String get updateInstallerStarted => 'Installer started';
  @override
  String updateDownloading(Object percent) => 'Downloading… $percent%';
  @override
  String get updateLater => 'Later';
  @override
  String get updateInstallPermissionTitle => 'Allow installing the update';
  @override
  String get updateInstallPermissionBody =>
      'Android asks once before Niman can install its own updates. Turn on '
      '"Allow from this source" for Niman, then come back: the install goes '
      'on.';
  @override
  String get updateOpenSettings => 'Open settings';
  @override
  String get updateInstallerFailed => 'The installer did not open';
  @override
  String get updateInstallPermissionMissing =>
      'The update cannot be installed until Niman is allowed to '
      'install apps. The download is kept: Download installs it '
      'without fetching it again.';
  @override
  String get updateReleasePage => 'Release page';
  @override
  String get updateTestingBuild =>
      'Test builds do not update themselves: install the next one by hand.';
  @override
  String get updateFromAppStore => 'The App Store keeps Niman up to date.';
  @override
  String get updateFromReleasePage =>
      'Niman does not update itself on a computer: download the new '
      'version from GitHub and install it as you installed this one.';
  @override
  String get settingsSpellCheckTitle => 'Check spelling';
  @override
  String get settingsSpellCheckSubtitle =>
      'Underline misspelled words while writing.';
  @override
  String get spellCheckDictionaryTitle => 'Dictionary';
  @override
  String get spellCheckDictionarySystem => 'System default';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Choose dictionaries';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Pick every language this library is written in. A word passes when '
      'any chosen dictionary knows it; with none chosen, the system '
      'locale decides.';
  @override
  String get spellCheckNoDictionaries =>
      'No dictionaries found on this system.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Check spelling';
  @override
  String get spellCheckTitle => 'Spelling';
  @override
  String get spellCheckEmpty => 'No spelling mistakes.';
  @override
  String get spellLanguageLabel => 'Language of this note';
  @override
  String get spellLanguageAuto => 'Library’s languages';
  @override
  String get spellLanguageMissing =>
      'No dictionary for this language: the note is not checked.';
  @override
  String get spellCheckUnavailable =>
      'hunspell is not installed on this system.';
  @override
  String get spellCheckNoSuggestions => 'No suggestions';
  @override
  String spellCheckCount(int count) => '$count to review';
  @override
  String spellCheckLine(int line) => 'line $line';

  @override
  String get addWordToDictionary => 'Add to dictionary';
  @override
  String get spellCheckIgnore => 'Ignore';

  @override
  String indentWidthValue(int spaces) => '$spaces spaces';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Brightness';
  @override
  String get themeBrightnessSubtitle =>
      'Light, dark, or whatever the device is set to';
  @override
  String get themeBrightnessSystem => 'System';
  @override
  String get themeBrightnessDay => 'Light';
  @override
  String get themeBrightnessNight => 'Dark';
  @override
  String get themeTitle => 'Theme';
  @override
  String get themePaletteSystem => 'System';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Themes';
  @override
  String get themesInUse => 'In use';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'New theme';
  @override
  String get themeNewName => 'Name';
  @override
  String get themeNewStartFrom => 'Start from';
  @override
  String get themeNewRandom => 'Random colors';
  @override
  String get themeNameTaken => 'A theme with this name already exists';
  @override
  String themeDeleteBody(String name) =>
      'Delete “$name”? Its colors are gone for good.';
  @override
  String get themeDuplicate => 'Duplicate';
  @override
  String get themeMenuTooltip => 'Theme actions';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Edit';
  @override
  String get themeEditorTitle => 'Edit theme';
  @override
  String get themeEditorChrome => 'Interface';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Task lists (todo.txt)';
  @override
  String get themeEditorCalendar => 'Calendar';
  @override
  String get calendarNewEvent => 'New event';
  @override
  String get calendarAdd => 'Add';
  @override
  String get calendarEndOptional => 'End optional';
  @override
  String get calendarRemindMe => 'Remind me';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min before';
  @override
  String get calendarLinePreview => 'The line, as it will be written';
  @override
  String get calendarAddEvent => 'Add event';
  @override
  String get calendarOpenInFile => 'Open in calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Reminder at $time';
  @override
  String get calendarEndsNever => 'Never ends';
  @override
  String calendarEndsOn(String date) => 'Ends on $date';
  @override
  String get calendarSkipAction => 'Skip';
  @override
  String get calendarScopeEditTitle => 'Edit repeating event';
  @override
  String get calendarScopeDeleteTitle => 'Delete repeating event';
  @override
  String get calendarScopeThis => 'This event';
  @override
  String get calendarScopeFollowing => 'This and following events';
  @override
  String get calendarScopeAll => 'All events';
  @override
  String get calendarEventDay => 'Day';
  @override
  String get journalCalendarTitle => 'Calendar';
  @override
  String get journalCalendarNewTabTitle => 'Open entries in a new tab';
  @override
  String get journalCalendarNewTabSubtitle =>
      'An entry opened from the calendar gets a tab of its own instead '
      "of taking the open note's place. On a phone every note stays open "
      'anyway.';
  @override
  String get journalEventTimesTitle => 'Event times';
  @override
  String get journalEventTimesSubtitle =>
      'As written in the file, or as a clock in your own zone';
  @override
  String get journalEventTimesWritten => 'As written';
  @override
  String get journalEventTimesClock => 'Clock';
  @override
  String get themeEditorRolesHint =>
      'Each color is named as the exported file names it';
  @override
  String get themeEditorDiscardTitle => 'Discard changes';
  @override
  String get themeEditorDiscardBody => 'The colors you moved are not saved';
  @override
  String get themeEditorDiscard => 'Discard';
  @override
  String get themeEditorBadColor => 'Use #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Export';
  @override
  String themeExportDone(String where) => 'Theme exported to $where';
  @override
  String themeFileFailed(String error) =>
      'The theme could not be moved: $error';
  @override
  String get themeImport => 'Import';
  @override
  String get themeImportInvalid => 'That file is not a Niman theme';
  @override
  String themeImportVersion(int version) =>
      'That theme comes from a newer Niman (version $version)';
  @override
  String themeImportBadRole(String role) =>
      'The file gives no color for “$role”';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Interface text size';
  @override
  String get uiTextScaleSubtitle =>
      'The tree, the tabs and the dialogs; on top of the system setting';
  @override
  String get noteTextScaleTitle => 'Note text size';
  @override
  String get noteTextScaleSubtitle =>
      'The editor and the preview, which always agree';
  @override
  String get sourceFontTitle => 'Source editor font';
  @override
  String get sourceFontSubtitle =>
      "The face the source pane is set in; the preview keeps the note's own";
  @override
  String get sourceFontMonospace => 'Monospace';
  @override
  String get sourceFontSansSerif => 'Sans serif';
  @override
  String get sourceFontSerif => 'Serif';
  @override
  String get epubLookTitle => 'Book appearance';
  @override
  String get epubLookSubtitle =>
      'Theme, font and text size of the EPUB books, apart from the notes';
  @override
  String get epubSameAsApp => 'Same as the app';
  @override
  String get epubFontTitle => 'Font';
  @override
  String get epubFontSerif => 'Serif';
  @override
  String get epubFontSans => 'Sans serif';
  @override
  String get epubFontMono => 'Monospace';
  @override
  String get epubTextSizeTitle => 'Text size';
  @override
  String get epubScopeThis => 'This book';
  @override
  String get epubScopeAll => 'All books';
  @override
  String get epubScopeThisHint => 'What you change here is for this book only';
  @override
  String get epubScopeAllHint => 'For the books with no choices of their own';
  @override
  String get epubUseSharedLook => 'Use the values of all books';
  @override
  String get epubThemeForAll => 'This tab is for all books';
  @override
  String get epubTwoPagesTitle => 'Two pages on a wide screen';
  @override
  String get epubHyphenateTitle => 'Hyphenation';
  @override
  String get epubHyphenateMissing => "Not available for this book's language";
  @override
  String get epubIndentTitle => 'First-line indent';
  @override
  String get epubWeightTitle => 'Text weight';
  @override
  String get epubWeightOnlyLiterata => 'Only with Literata';
  @override
  String get epubTabText => 'Text';
  @override
  String get epubTabParagraphs => 'Paragraphs';
  @override
  String get epubTabPage => 'Page';
  @override
  String get epubLetterSpacingTitle => 'Space between letters';
  @override
  String get epubWordSpacingTitle => 'Space between words';
  @override
  String get epubLineSpacingTitle => 'Line spacing';
  @override
  String get epubParagraphSpacingTitle => 'Space between paragraphs';
  @override
  String get epubMarginTitle => 'Margins';
  @override
  String get epubColumnAsNotes => 'Same as the notes';
  @override
  String get epubJustifyTitle => 'Justified text';
  @override
  String get epubSpacingNone => 'None';
  @override
  String get epubResetTab => 'Reset this tab';
  @override
  String get epubColumnFull => 'The text already fills the screen';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent% of the book · chapter $chapter of $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Chapter ≈ $chapter · Book ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Show progress in the book';
  @override
  String get epubProgressShowTime => 'Show the time left';
  @override
  String get epubProgressShowChapter => 'Show progress in the chapter';
  @override
  String get epubMoreTooltip => 'More for this book';

  @override
  String get epubEditAction => 'Edit text';

  @override
  String get epubEditFromHere => 'Edit from here';

  @override
  String get epubEditPreviousChapter => 'Previous chapter';

  @override
  String get epubEditNextChapter => 'Next chapter';

  @override
  String get epubEditChecking => 'Checking whether this book can be edited…';

  @override
  String get epubEditNeedsLibrary => 'Add the book to the library to edit it.';

  @override
  String get epubEditProtected =>
      'This book is protected (DRM): it cannot be edited.';

  @override
  String get epubEditSigned =>
      'This book is signed by its publisher: a change would break the '
      'signature.';

  @override
  String get epubEditUnsupportedZip =>
      "This book's file is built in a way that cannot be rewritten safely.";

  @override
  String get epubEditNotABook => 'This file is not an EPUB book.';

  @override
  String get epubEditUnreadable => 'This book could not be read to check it.';

  @override
  String epubEditLocked(String reason) => 'Read-only: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'This chapter cannot be edited: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'No changes'
      : count == 1
      ? '1 paragraph changed'
      : '$count paragraphs changed';

  @override
  String get epubEditDraftKept => 'Draft kept on this device';

  @override
  String epubEditStrip(int count) =>
      count == 1 ? '1 paragraph to save' : '$count paragraphs to save';

  @override
  String get epubEditStripMerged =>
      'The book changed after you wrote these changes. They were applied '
      'again where the text is the same.';

  @override
  String get epubEditContinue => 'Continue editing';

  @override
  String get epubEditDiscard => 'Discard';

  @override
  String get epubEditDiscardTitle => 'Discard the changes?';

  @override
  String get epubEditDiscardBody =>
      'The changes to this book that are not saved will be lost. This cannot '
      'be undone.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 of your paragraphs could not be placed in the changed book'
      : '$count of your paragraphs could not be placed in the changed book';

  @override
  String get epubEditShow => 'Show';

  @override
  String get epubEditUnplacedTitle => 'Paragraphs that could not be placed';

  @override
  String get epubEditUnplacedBody =>
      'The book changed after you wrote these. They are kept here until you '
      'put them where they belong, or dismiss them.';

  @override
  String get epubEditCopy => 'Copy';

  @override
  String get epubEditDismiss => 'Dismiss';

  @override
  String get epubEditBookChanged =>
      'The book changed on disk since it was opened. It is being read again.';

  @override
  String get epubEditLoadFailed =>
      'This chapter could not be opened for editing.';

  @override
  String epubEditEditorLabel(String chapter) => 'Editing $chapter';

  @override
  String get epubEditLineBreak => 'Line break in the paragraph';

  @override
  String get epubEditNewParagraph => 'New paragraph';

  @override
  String get epubEditLeaveTitle => 'Leave with unsaved changes?';

  @override
  String get epubEditLeaveBody =>
      'Your changes are not saved in the book yet. Keep them as a draft on '
      'this device to go on later, or discard them: discarding cannot be '
      'undone.';

  @override
  String get epubEditLeaveKeep => 'Keep draft and leave';

  @override
  String get epubEditPreviousChange => 'Previous change';

  @override
  String get epubEditNextChange => 'Next change';

  @override
  String get epubEditNoChangeToShow =>
      'Nothing to show in the text: the changes left are paragraphs you took '
      'out.';

  @override
  String get epubEditReadTooltip =>
      'Back to reading. Your changes stay as a draft on this device.';

  @override
  String get epubEditSaveTooltip =>
      'Review the changes, then save them into the book';

  @override
  String get epubEditCancelTooltip =>
      'Leave the editor. If there are changes, you choose what becomes of '
      'them.';

  @override
  String get epubReplaceTitle => 'Replace in the book';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 hit' : '$hits hits'} in '
      '${chapters == 1 ? '1 chapter' : '$chapters chapters'}';

  @override
  String epubReplaceChosen(int count) => '$count chosen';

  @override
  String get epubReplaceChooseAll => 'Choose all the hits';

  @override
  String get epubReplaceScope =>
      'Headings, paragraphs, list items, quotes and footnotes are searched; '
      'tables and code are not.';

  @override
  String epubReplaceButton(int count) => 'Replace the $count chosen';

  @override
  String epubReplaceRow(String before, String after) =>
      '“$before” becomes “$after”';

  @override
  String epubReplaceDone(int count) => 'Replaced: $count.';

  @override
  String epubReplaceLeft(int count) => 'Not replaced: $count';

  @override
  String get epubReplaceWhyLocked => 'in text that cannot be edited';

  @override
  String get epubReplaceWhyChanged => 'the text changed meanwhile';

  @override
  String get epubReplaceWhyEmpties => 'nothing would be left of the paragraph';

  @override
  String get epubReplaceWhyLink => 'a link would be left with no words';

  @override
  String get epubReplaceWhyUnwritable => 'the words cannot be written there';

  @override
  String get epubReplaceWhyUnopened => 'the chapter could not be opened';

  @override
  String get epubLockBytes => 'its text cannot be written back byte for byte';

  @override
  String get epubLockNotXml => 'the chapter is not well-formed';

  @override
  String get epubLockNoBody => 'the chapter has no body';

  @override
  String get epubLockNotTraced => 'its place in the book could not be found';

  @override
  String get epubLockSeveralElements =>
      'it is made of several elements of the book';

  @override
  String get epubLockMergedCells => 'a table with merged cells';

  @override
  String get epubLockNestedTable => 'a table inside a table';

  @override
  String get epubLockUnevenRows =>
      'a table whose rows have different numbers of cells';

  @override
  String get epubLockSvg => 'a vector drawing';

  @override
  String get epubLockFormula => 'a formula';

  @override
  String get epubLockForeign => 'it holds an element the text cannot keep';

  @override
  String get epubLockMissingPicture => 'a picture the book does not have';

  @override
  String get epubLockCode => 'code';

  @override
  String get epubLockTerm => 'a term of a definition list';

  @override
  String get epubLockCallout => 'a callout or a diagram';

  @override
  String get epubLockTextAfterList => 'words after a nested list';

  @override
  String get epubLockFrontMatter => 'front matter';

  @override
  String get epubLockHtmlBlock => 'an HTML block';

  @override
  String get epubLockLinkDefinition => 'a link definition';

  @override
  String get epubLockColumns => 'columns';

  @override
  String get epubLockAppBlock => 'a block a book cannot hold';

  @override
  String get epubLockContents => 'the contents list of the book';

  @override
  String epubFailNotStorable(String what) => 'A book cannot store this: $what.';

  @override
  String get epubFailNoteAdded =>
      "A note cannot be added: a chapter's notes are the book's.";

  @override
  String get epubFailNoteStillCited =>
      "A note's text was taken out while the chapter still cites it.";

  @override
  String get epubFailDanglingNote =>
      'There is a reference to a note that does not exist.';

  @override
  String get epubFailTableColumns =>
      "A table's columns cannot be added or taken out.";

  @override
  String get epubFailTableAlignment =>
      "A table's columns cannot be given an alignment.";

  @override
  String get epubFailTaskBox =>
      'A checkbox cannot be added to a list item or taken off it.';

  @override
  String get epubFailKindChange => 'A block cannot be made this kind of block.';

  @override
  String get epubFailNoPlace =>
      'There is no place in the chapter for this block.';

  @override
  String get epubFailFormatting =>
      'The formatting of this paragraph cannot be changed.';

  @override
  String get epubFailRunsMerge =>
      'Taking this out would run the text on either side of it into one '
      'paragraph.';

  @override
  String get epubFailItemShape =>
      'A list item or a note can hold only one block.';

  @override
  String get epubFailEmptyChapter => 'The chapter would be left with no text.';

  @override
  String get epubFailUnreadable =>
      'A block of the book could not be read safely.';

  @override
  String get epubFailMismatch =>
      'The chapter would not read back as it was written.';

  @override
  String get epubFailMalformed => 'The chapter would not be well-formed.';

  @override
  String get epubEditElsewhere => 'This book is being edited in another place.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 paragraph changed in “$book”'
      : '$count paragraphs changed in “$book”';

  @override
  String get epubReviewWorking => 'Reading your changes…';

  @override
  String get epubReviewKindChanged => 'Changed';

  @override
  String get epubReviewKindReformatted => 'Formatting changed';

  @override
  String get epubReviewKindAdded => 'Added';

  @override
  String get epubReviewKindRemoved => 'Removed';

  @override
  String get epubReviewKindMoved => 'Moved';

  @override
  String get epubReviewBefore => 'Before';

  @override
  String get epubReviewAfter => 'After';

  @override
  String get epubReviewUndo => 'Undo this change';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 mark in your notes is updated'
      : '$count marks in your notes are updated';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 mark stays in its note, with no place left in the book'
      : '$count marks stay in their notes, with no place left in the book';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 highlight follows the text'
      : '$count highlights follow the text';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 annotation follows the text'
      : '$count annotations follow the text';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 bookmark follows the text'
      : '$count bookmarks follow the text';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 link to this book is updated'
      : '$count links to this book are updated';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 passage has no place in the book any more. Its highlight stays in '
            'the note.'
      : '$count passages have no place in the book any more. Their highlights '
            'stay in the notes.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: “$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 quote you changed in your notes is left as it is.'
      : '$count quotes you changed in your notes are left as they are.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 note could not be read. It is tried again when you save.'
      : '$count notes could not be read. They are tried again when you save.';

  @override
  String get epubReviewTrash =>
      'The book as it was goes to the trash, where you can restore it.';

  @override
  String epubReviewSyncSize(String size) =>
      'The sync will send the whole file again ($size).';

  @override
  String get epubReviewNoTrash =>
      'The trash is off: there is no way back to the book as it was.';

  @override
  String get epubReviewNoTrashConfirm => 'Save without a way back';

  @override
  String get epubReviewCannot => 'This paragraph cannot be written';

  @override
  String get epubReviewGoTo => 'Go to the paragraph';

  @override
  String get epubReviewSave => 'Save to the book';

  @override
  String get epubReviewDiscardAll => 'Discard all';

  @override
  String get epubReviewKeepWriting => 'Keep writing';

  @override
  String get epubCoverMenu => 'Set cover…';

  @override
  String get epubCoverTitle => 'Set cover';

  @override
  String get epubCoverCurrent => 'Current cover';

  @override
  String get epubCoverNew => 'New cover';

  @override
  String get epubCoverChoose => 'Choose a picture…';

  @override
  String get epubCoverFromLibrary => 'From the library…';

  @override
  String get epubCoverPaste => 'Paste a picture';

  @override
  String get epubCoverLink => 'Address of a picture';

  @override
  String get epubCoverClipboardEmpty => 'There is no picture on the clipboard.';

  @override
  String get epubCoverNotAPicture => 'This is not a picture Niman can read.';

  @override
  String get epubCoverTooLarge => 'This picture is too large.';

  @override
  String get epubRewriteUnsaved =>
      'This book is being edited, or has changes that are not saved. Save or '
      'discard them, then try again.';

  @override
  String get epubRewriteChangedOnDisk =>
      'The book changed on disk in the meantime, and nothing was written. Try '
      'again.';

  @override
  String get epubCoverSet => 'Cover set.';

  @override
  String get epubCoverSetTrash =>
      'Cover set. The book as it was is in the trash.';

  @override
  String get epubDetailsMenu => 'Edit details…';

  @override
  String get epubDetailsTitle => 'Edit details';

  @override
  String get epubDetailsTitleMissing => 'A book needs a title.';

  @override
  String get epubDetailsAddAuthor => 'Add author';

  @override
  String get epubDetailsSortedAs => 'Sorted as';

  @override
  String get epubDetailsNumber => 'Number';

  @override
  String get epubDetailsNumberWrong => 'Write a number, such as 3 or 2.5.';

  @override
  String get epubDetailsYear => 'Year';

  @override
  String get epubDetailsYearWrong => 'Write a year in digits, such as 1923.';

  @override
  String get epubDetailsPublisher => 'Publisher';

  @override
  String get epubDetailsLanguageWrong =>
      'Write a language code, such as en, it or pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifier: $id';

  @override
  String get epubDetailsSubjects => 'Subjects';

  @override
  String get epubDetailsAddSubject => 'Add a subject';

  @override
  String get epubDetailsDescriptionNote =>
      'This description has formatting, which is lost if you change it.';

  @override
  String get epubDetailsSavedTrash =>
      'Saved to the book. The book as it was is in the trash.';

  @override
  String get epubContentsDamaged =>
      'The contents list of this book is in a file with errors in it, and '
      'cannot be edited.';

  @override
  String get epubContentsEdit => 'Edit the contents';

  @override
  String get epubContentsNone => 'This book has no contents list.';

  @override
  String get epubContentsAddHere => 'Add an entry here';

  @override
  String get epubContentsFind => 'Find the headings in the text';

  @override
  String get epubContentsNoHeadings =>
      'The text has no headings that are not in the contents already.';

  @override
  String get epubContentsNote =>
      'Removing an entry does not remove the chapter: the text, the '
      'highlights and the links stay where they are.';

  @override
  String get epubContentsNotShown =>
      'Not shown while reading: it has no title, or nothing to open.';

  @override
  String get epubContentsFromText => 'From the text';

  @override
  String get epubContentsDiffers =>
      'This book has two contents lists, for newer and for older readers, '
      'and they do not say the same. Once saved, they do.';

  @override
  String get epubContentsOnlyStart =>
      'Nothing inside this chapter can be marked, so the entry opens at its '
      'start.';

  @override
  String get epubContentsEmpty => 'A contents list needs at least one entry.';

  @override
  String epubContentsLevel(int level) => 'Level $level';

  @override
  String get shelfDescriptionMore => 'Show more';

  @override
  String get shelfDescriptionLess => 'Show less';

  @override
  String get epubReviewUnplacedNote => 'Not placed: it stays in your draft';

  @override
  String get epubReviewEmpty => 'There is nothing to save.';

  @override
  String get epubReviewBroken => 'The changes could not be reviewed.';

  @override
  String get epubReviewBrokenChanged =>
      'The book changed on disk. Go back to the editor: the book will be read '
      'again.';

  @override
  String get epubSaving => 'Saving…';

  @override
  String get epubSaved => 'Saved to the book.';

  @override
  String get epubSaveChanged =>
      'The book changed on disk while you were writing. Your changes were '
      'applied to its new text: look them over and save again.';

  @override
  String get epubSaveUnverified =>
      'The new book did not check out against the old one, so nothing was '
      'changed.';

  @override
  String get epubSaveRefused =>
      'This book can no longer be edited, so nothing was changed.';

  @override
  String get epubSaveUnwritable =>
      'The book could not be written: there is no room, or no permission. '
      'Nothing was changed.';

  @override
  String get epubSaveStale =>
      'The text changed while the changes were being checked. Look them over '
      'and save again.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'The book is saved, but 1 note could not be updated.'
      : 'The book is saved, but $count notes could not be updated.';

  @override
  String get epubSaveTryAgain => 'Try again';

  @override
  String get epubSaveUnexpected =>
      'The book could not be saved. Nothing was changed; the details are in '
      'the log.';

  @override
  String get epubShowControlsHint => 'Show the controls';
  @override
  String get epubStatusClockTitle => 'Time in full screen';
  @override
  String get epubStatusBatteryTitle => 'Battery in full screen';
  @override
  String get epubStatusSubtitle => 'While reading a book in full screen';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Read aloud';
  @override
  String get readAloudFromHere => 'Read aloud from here';
  @override
  String get readAloudStop => 'Stop reading';
  @override
  String get readAloudPrevious => 'Previous paragraph';
  @override
  String get readAloudNext => 'Next paragraph';
  @override
  String get readAloudPause => 'Pause';
  @override
  String get readAloudResume => 'Resume';
  @override
  String readAloudSpeed(String speed) => 'Speed $speed';
  @override
  String get readAloudSpeedTitle => 'Speed';
  @override
  String get readAloudVoice => 'Voice';
  @override
  String get readAloudVoiceTitle => 'Voice and speed';
  @override
  String readAloudVoiceNumber(int n) => 'Voice $n';
  @override
  String get readAloudDefault => 'Default voice';
  @override
  String get readAloudLanguage => 'Language';
  @override
  String get readAloudFromBook => 'from the book';
  @override
  String get readAloudOnDevice => 'on the device';
  @override
  String get readAloudNeedsNetwork => 'needs the network';
  @override
  String readAloudListen(String voice) => 'Listen to $voice';
  @override
  String get readAloudSettings => 'Text-to-speech settings';
  @override
  String get readAloudBackToVoice => 'Back to the voice';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · paragraph $paragraph of $paragraphs';
  @override
  String get readAloudPaused => 'Paused';
  @override
  String get readAloudDeviceVoice => 'device voice';
  @override
  String readAloudNoVoiceTitle(String language) => 'No voice in $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'This book is in $language, but the device has no voice for it. You can '
      'install one in the system text-to-speech settings, or have it read with '
      'the default voice.';
  @override
  String get readAloudUseDefault => 'Use the default voice';
  @override
  String get readAloudInstallVoice => 'Install a voice';
  @override
  String get readAloudSample => 'This is how this voice reads.';
  @override
  String get readAloudChannel => 'Reading aloud';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Link format';
  @override
  String get linkTypeSubtitle => 'What the link button in the editor inserts';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => 'Update links after rename or move';
  @override
  String get linkUpdateSubtitle =>
      'What happens to the links pointing at a note or folder that is renamed '
      'or moved';
  @override
  String get linkUpdateAutomatic => 'Automatically';
  @override
  String get linkUpdateAsk => 'Ask each time';
  @override
  String get linkUpdateNever => 'Never';
  @override
  String get linkUpdateAskTitle => 'Update links?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Notes that link to what moved: $notes. Update their links?';
  @override
  String get linkUpdateConfirm => 'Update';
  @override
  String get linkUpdateKeep => 'Leave as is';
  @override
  String get newItemLocationTitle => 'New notes and folders go to';
  @override
  String get newItemLocationRoot => 'Library root';
  @override
  String get newItemLocationOpenNote => 'Folder of the open note';
  @override
  String get indentWidthTitle => 'Indent width';
  @override
  String get indentWidthSubtitle =>
      'Spaces added per indent level in the editor';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Language';
  @override
  String get languageSubtitle => 'The language of the app’s own text';
  @override
  String get languageSystem => 'System';
  @override
  String get weekStartTitle => 'First day of the week';
  @override
  String get weekStartSubtitle =>
      "Where the calendars start the week. The system's by default; a day "
      'chosen here holds on every device of the library.';
  @override
  String get weekStartSystem => 'System';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Add an item';
  @override
  String get listAddTooltip => 'Add an item';
  @override
  String get listEmpty => 'No items yet';
  @override
  String get listDragHandleLabel => 'Reorder item';
  @override
  String get shoppingListName => 'Shopping list';
  @override
  String get checklistName => 'Checklist';
  @override
  String get shoppingQuantityLabel => 'Quantity';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'No recordings yet';
  @override
  String get audioRecord => 'Record';
  @override
  String get audioStop => 'Stop';
  @override
  String get audioPlay => 'Play';
  @override
  String get audioDelete => 'Delete recording';
  @override
  String get audioImport => 'Import an audio file';
  @override
  String get audioRecording => 'Recording…';
  @override
  String get audioPermissionDenied =>
      'Microphone permission denied — recording needs it.';
  @override
  String get newAudioNoteTitle => 'New voice note';
  @override
  String get newAudioNoteDefault => 'My recording';
  @override
  String get showAudioTooltip => 'Show recordings';
  @override
  String get audioMessageHint => 'Write a note…';
  @override
  String get audioSend => 'Send';
  @override
  String get audioRename => 'Rename recording';
  @override
  String get audioDescriptionHint => 'Describe this recording…';
  @override
  String get audioEditDescription => 'Edit description';
  @override
  String get audioCopyDescription => 'Copy description';
  @override
  String get audioDescriptionCopied => 'Description copied';
  @override
  String get audioDeleteNote => 'Delete note';
  @override
  String get audioEditNote => 'Edit note';
  @override
  String get audioPause => 'Pause';
  @override
  String get audioSpeed => 'Playback speed';
  @override
  String get audioEditTitle => 'Edit title';
  @override
  String get audioTitleHint => 'Title this recording…';
  @override
  String audioUntitled(int n) => 'Recording $n';
  @override
  String get audioMoreActions => 'More actions';
  @override
  String get audioDiscardRecording => 'Discard recording';
  @override
  String get audioPauseRecording => 'Pause recording';
  @override
  String get audioResumeRecording => 'Resume recording';
  @override
  String get audioRecordingPaused => 'Paused';
  @override
  String get audioSavingRecording => 'Saving…';

  @override
  String get audioSlideUpToLock => 'Slide up to lock';
  @override
  String get audioPlayFailed => 'Could not play this audio';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Quick note';
  @override
  String get trayOpen => 'Open Niman';
  @override
  String get trayQuit => 'Quit';
  @override
  String get closeToTrayTitle => 'Close to the tray';
  @override
  String get closeToTraySubtitle =>
      'The window’s × hides Niman and leaves it running, so reminders still '
      'fire. Quit from the tray menu.';
  @override
  String get shortcutNewTodo => 'New todo';
  @override
  String get shortcutNewNote => 'New note';
  @override
  String get shortcutNewList => 'New list';
  @override
  String get shortcutNewAudio => 'New voice note';
  @override
  String get shortcutToggleSidebar => 'Show or hide the file tree';
  @override
  String get shortcutCloseTab => 'Close the current note';
  @override
  String get shortcutReopenTab => 'Reopen closed tab';
  @override
  String get shortcutNextTab => 'Next open note';
  @override
  String get shortcutPreviousTab => 'Previous open note';
  @override
  String get shortcutNoteBack => 'Go back';
  @override
  String get shortcutNoteForward => 'Go forward';
  @override
  String get shortcutEditorSection => 'In the editor';
  @override
  String get shortcutFormatSection => 'Formatting';
  @override
  String get shortcutCursorSection => 'Cursor and selection';
  @override
  String get cursorWordLeft => 'Word left';
  @override
  String get cursorWordRight => 'Word right';
  @override
  String get cursorRowStart => 'Start of the row';
  @override
  String get cursorRowEnd => 'End of the row';
  @override
  String get cursorLineStart => 'Start of the line';
  @override
  String get cursorLineEnd => 'End of the line';
  @override
  String get cursorNoteStart => 'Start of the note';
  @override
  String get cursorNoteEnd => 'End of the note';
  @override
  String get cursorParagraphUp => 'Previous paragraph';
  @override
  String get cursorParagraphDown => 'Next paragraph';
  @override
  String get cursorPageUp => 'Page up';
  @override
  String get cursorPageDown => 'Page down';
  @override
  String get cursorDeleteWordBefore => 'Delete word before';
  @override
  String get cursorDeleteWordAfter => 'Delete word after';
  @override
  String get cursorDeleteToLineStart => 'Delete to start of line';
  @override
  String get cursorDeleteToLineEnd => 'Delete to end of line';
  @override
  String cursorSelect(String what) => 'Select: $what';
  @override
  String get shortcutFind => 'Find';
  @override
  String get shortcutReplace => 'Find and replace';
  @override
  String get shortcutSavingNote =>
      'Edits are saved automatically, so there is no save shortcut.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Loading…';
  @override
  String get noteStatusSaving => 'Saving…';
  @override
  String get noteStatusUnsaved => 'Unsaved';
  @override
  String get noteStatusSaved => 'Saved';
  @override
  String get noteStatusError => 'Error';
  @override
  String get noteStatusSaveFailed => 'Could not save · retry';
  @override
  String get noteSaveFailedSnack =>
      'This note could not be saved. Niman will try again.';
  @override
  String get noteStatusGone => 'Not on disk · save again';
  @override
  String get noteGoneSnack =>
      'This note is no longer on disk. Its text is kept here — tap the '
      'status to save it again.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Could not save "$name". Its text is kept in memory.';
  @override
  String get noteChangedOnDisk =>
      'Another program changed this note. That version is kept in History.';
  @override
  String get noteNotText =>
      'This file is not a text note, so Niman cannot show it here.';
  @override
  String get noteReadAsWindows1252 =>
      'This file is not UTF-8, so it was read as Windows-1252. Saving writes '
      'it as UTF-8.';
  @override
  String get noteLoadFailed => 'This note could not be opened.';
  @override
  String get noteLoadMissing => 'This note’s file is no longer on the disk.';
  @override
  String get noteLoadDenied => 'Niman is not allowed to read this note.';
  @override
  String get noteLoadLocked =>
      'Another program is using this note. Try again in a moment.';
  @override
  String wordCount(int count) => count == 1 ? '1 word' : '$count words';
  @override
  String wordGoalTooltip(int count, int goal) => 'Word goal: $count / $goal';
  @override
  String get outlineTooltip => 'Outline';
  @override
  String get outlineNoHeadings => 'No headings';
  @override
  String get outlineNoTitle => '(no title)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Bold';
  @override
  String get toolbarItalic => 'Italic';
  @override
  String get toolbarStrikethrough => 'Strikethrough';

  @override
  String get toolbarHighlight => 'Highlight';
  @override
  String get toolbarSuperscript => 'Superscript';
  @override
  String get toolbarUnderline => 'Underline';
  @override
  String get toolbarLink => 'Link';
  @override
  String get toolbarCode => 'Code block';
  @override
  String get toolbarImage => 'Insert image';
  @override
  String get toolbarTable => 'Table';

  @override
  String get toolbarColumns => 'Columns';

  @override
  String get columnsLeft => 'Left column';

  @override
  String get columnsRight => 'Right column';
  @override
  String get tableRow => 'Row';
  @override
  String get tableColumn => 'Column';
  @override
  String get tableAddRowAbove => 'Add row above';
  @override
  String get tableAddRowBelow => 'Add row below';
  @override
  String get tableMoveRowUp => 'Move row up';
  @override
  String get tableMoveRowDown => 'Move row down';
  @override
  String get tableDuplicateRow => 'Duplicate row';
  @override
  String get tableDeleteRow => 'Delete row';
  @override
  String get tableAddColumnLeft => 'Add column to the left';
  @override
  String get tableAddColumnRight => 'Add column to the right';
  @override
  String get tableMoveColumnLeft => 'Move column left';
  @override
  String get tableMoveColumnRight => 'Move column right';
  @override
  String get tableAlignLeft => 'Align left';
  @override
  String get tableAlignCenter => 'Align center';
  @override
  String get tableAlignRight => 'Align right';
  @override
  String get tableDuplicateColumn => 'Duplicate column';
  @override
  String get tableDeleteColumn => 'Delete column';
  @override
  String get tableSortAscending => 'Sort by column (A → Z)';
  @override
  String get tableSortDescending => 'Sort by column (Z → A)';
  @override
  String get tableAddRow => 'Add row';
  @override
  String get tableAddColumn => 'Add column';
  @override
  String get cheatsheetTitle => 'Markdown cheatsheet';
  @override
  String get cheatsheetCopy => 'Copy';
  @override
  String get cheatsheetCopied => 'Copied';
  @override
  String get copyCode => 'Copy code';
  @override
  String get codeCopied => 'Code copied';
  @override
  String get cheatsheetInsert => 'Insert in the note';
  @override
  String get cheatHeadings => 'Headings';
  @override
  String get cheatEmphasis => 'Bold, italic, strikethrough';
  @override
  String get cheatHtmlFormats => 'Underline, superscript, subscript';
  @override
  String get cheatLists => 'Lists';
  @override
  String get cheatChecklists => 'Checkbox lists';
  @override
  String get cheatQuotes => 'Quotes';

  @override
  String get cheatCallouts => 'Callouts';
  @override
  String get cheatLinks => 'Links';
  @override
  String get cheatWikilinks => 'Links to notes';
  @override
  String get cheatEmbeds => 'Images and embeds';
  @override
  String get cheatTags => 'Tags';
  @override
  String get cheatInlineCode => 'Code in a sentence';
  @override
  String get cheatCodeBlocks => 'Code blocks';
  @override
  String get cheatMath => 'Math';
  @override
  String get cheatTables => 'Tables';

  @override
  String get cheatColumns => 'Columns';
  @override
  String get cheatFootnotes => 'Footnotes';
  @override
  String get cheatRule => 'Horizontal rule';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB metadata';
  @override
  String get cheatTemplates => 'Template placeholders';
  @override
  String get menuAddLink => 'Add link';
  @override
  String get menuAddExternalLink => 'Add external link';
  @override
  String get menuOpenLink => 'Open link';
  @override
  String get menuCopyLink => 'Copy link';
  @override
  String get menuFormat => 'Format';
  @override
  String get menuParagraph => 'Paragraph';
  @override
  String get menuInsert => 'Insert';
  @override
  String get menuBody => 'Body';
  @override
  String get formatSubscript => 'Subscript';
  @override
  String get formatInlineCode => 'Code';
  @override
  String get insertFootnote => 'Footnote';
  @override
  String get insertCallout => 'Callout';
  @override
  String get insertRule => 'Horizontal rule';
  @override
  String get insertCodeBlock => 'Code block';
  @override
  String get insertMathBlock => 'Math block';
  @override
  String get menuHeadingWord => 'Heading';
  @override
  String get toolbarHeading => 'Heading';
  @override
  String get toolbarList => 'List';
  @override
  String get toolbarOrderedList => 'Numbered list';
  @override
  String get toolbarChecklist => 'Checkbox list';
  @override
  String get toolbarQuote => 'Quote';
  @override
  String get toolbarIndent => 'Indent';
  @override
  String get toolbarOutdent => 'Outdent';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Tools';
  @override
  String get formatPanelOpen => 'Format panel';
  @override
  String get toolbarInlineMath => 'Inline math';
  @override
  String get toolbarEmbedNote => 'Embed a note';
  @override
  String get formatPanelBack => 'Back to the keyboard';
  @override
  String get formatPanelBody => 'Body';
  @override
  String get formatPanelImage => 'Image';
  @override
  String get formatPanelNoImage =>
      'Outside a library there is nowhere to copy the image to';
  @override
  String get editorToolsTitle => 'Editor tools';
  @override
  String get toolCountListTitle => 'Count a list';
  @override
  String get toolCountListSubtitle =>
      'Total up what the rows list, as a checklist';
  @override
  String get toolCountListNeedsList => 'This note has no list to count';
  @override
  String get tallySourceLabel => 'List';
  @override
  String get tallyCutLabel => 'Read each row as';
  @override
  String get tallyCutDash => 'Name - values';
  @override
  String get tallyCutColon => 'Name: values';
  @override
  String get tallyCutCommas => 'Values, comma separated';
  @override
  String get tallyCutWhole => 'The whole row, as one value';
  @override
  String get tallySortLabel => 'Order';
  @override
  String get tallySortCount => 'Most first';
  @override
  String get tallySortAlphabetical => 'Alphabetical';
  @override
  String get tallySortFirstSeen => 'As listed';
  @override
  String get tallyInsert => 'Insert';
  @override
  String get tallyUpdate => 'Update';
  @override
  String get tallyNothingToCount => 'Nothing to count here';
  @override
  String get headingDialogTitle => 'Heading level';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Editor toolbar';
  @override
  String get toolbarSettingsHint =>
      'Drag to reorder; the eye shows or hides a button.';
  @override
  String get toolbarShowButton => 'Show';
  @override
  String get toolbarHideButton => 'Hide';
  @override
  String get toolbarResetOrder => 'Restore defaults';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Show preview';
  @override
  String get showEditorTooltip => 'Show editor';
  @override
  String get noteModeEdit => 'Edit';
  @override
  String get noteModeRead => 'Read';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Search notes';
  @override
  String get searchModeWords => 'Words';
  @override
  String get searchModeContains => 'Contains';
  @override
  String get searchEmptyHint =>
      'Type to search the library. Add filters such as #tag, in:folder or '
      'status:draft; the ? button shows the syntax';
  @override
  String get searchTooShortHint => 'Type at least 2 characters';
  @override
  String get searchBooksTitle => 'Search inside PDFs and books';
  @override
  String get searchBooksSubtitle =>
      "Reads the text of the library's PDFs and EPUBs in the "
      'background, so the search can find it. It takes minutes to '
      'hours, and the words are kept in a file on this device only.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Books read: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Could not be read: $count';
  @override
  String get searchBooksNone => 'No PDFs or EPUBs in the library';
  @override
  String get searchNoMatches => 'No matches';
  @override
  String get searchLoadMore => 'Show more';
  @override
  String get searchFiltersTooltip => 'Filters';
  @override
  String get searchFilterTag => 'Tag';
  @override
  String get searchFilterFolder => 'Folder';
  @override
  String get searchFilterModifiedSince => 'Modified since';
  @override
  String get searchFilterModifiedBefore => 'Modified before';
  @override
  String get searchFilterCreatedSince => 'Created since';
  @override
  String get searchFilterCreatedBefore => 'Created before';
  @override
  String get searchFilterHasLinks => 'Has links';
  @override
  String get searchFilterHasTasks => 'Has open tasks';
  @override
  String get searchFilterType => 'Kind of note';
  @override
  String get searchFilterLinksTo => 'Links to';
  @override
  String get searchOrderRelevance => 'Relevance';
  @override
  String get searchHelpTitle => 'Search syntax';
  @override
  String get searchHelpWords =>
      'Both words; the last one also as the start of a word';
  @override
  String get searchHelpPhrase => 'The exact phrase';
  @override
  String get searchHelpNot => 'Without the word';
  @override
  String get searchHelpOr => 'Either one (OR in capitals)';
  @override
  String get searchHelpTag => 'Has the tag';
  @override
  String get searchHelpField => 'Frontmatter field (status = draft works too)';
  @override
  String get searchHelpFolder => 'Inside the folder';
  @override
  String get searchHelpDates =>
      'Modified or created: a year, a month or a day, with > < >= <=';
  @override
  String get searchHelpCompare =>
      'notes by the number or the date in a property, as 18..30 does';
  @override
  String get searchHelpSort =>
      'in the order of a property; with the minus, the greatest first';
  @override
  String get searchHelpLinks => 'Has a link to another note';
  @override
  String get searchHelpType => 'Notes of that kind';
  @override
  String get searchHelpLinksTo => 'Notes that link to the note';
  @override
  String get searchHelpNotes =>
      'OR joins two words or two filters; between a word and a filter it is '
      'just the word OR.';
  @override
  String get searchInFolderAction => 'Search in this folder';
  @override
  String get searchRecentTitle => 'Recent searches';
  @override
  String get searchSavedTitle => 'Saved searches';
  @override
  String get searchRemoveRecent => 'Remove from recent searches';
  @override
  String get searchSaveQuery => 'Save this search';
  @override
  String get searchUnsaveQuery => 'Remove from saved searches';
  @override
  String get searchSavedMoveToTop => 'Move to top';
  @override
  String get searchStop => 'Stop';
  @override
  String searchScanning(int scanned, int total) =>
      'Searching… $scanned of $total notes';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Showing the first $shown of $total';
  @override
  String searchTasksAndEvents(int count) => 'Tasks and events · $count';
  @override
  String searchInBooks(int count) => 'In books · $count';
  @override
  String searchBookPage(String page) => 'Page $page';
  @override
  String searchNotes(int count) => 'Notes · $count';
  @override
  String searchMatches(int count) => count == 1 ? '1 match' : '$count matches';
  @override
  String searchMatchesAtLeast(int count) => '$count+ matches';
  @override
  String get searchMatchesFurther => 'Matches further on';
  @override
  String get searchLookingInIndex => "Looking through the index's words…";
  @override
  String get searchInsideWords =>
      'No whole words found — showing matches inside words';
  @override
  String get searchNoWholeWords => 'No whole words found';
  @override
  String get searchInsideWordsScan => 'Search inside words (reads every note)';
  @override
  String searchDidYouMean(String text) => 'Did you mean $text?';
  @override
  String searchGoal(String scope) => '$scope goal';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Replace…';
  @override
  String get replaceInNoteAction => 'Replace in this note…';
  @override
  String get replaceInThisNote => 'Replace in this note';
  @override
  String get replaceWithLabel => 'Replace with';
  @override
  String get replaceCaseSensitive => 'Case-sensitive';
  @override
  String get replaceWholeWordsHint =>
      'only exact whole-word matches are replaced';
  @override
  String get replaceConfirm => 'Replace';
  @override
  String get replaceCancel => 'Close';
  @override
  String get replaceUnavailable => 'Replace is unavailable right now';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'every occurrence of the text is replaced, inside words too';
  @override
  String get replaceRegexHint =>
      r'the expression is read one line at a time; $1 puts a group in';
  @override
  String replaceRegexInvalid(String message) =>
      'Not a valid expression: $message';

  @override
  String get replaceRegexEmpty =>
      'The expression can match no text at all, so it would replace '
      'everywhere: make it match some text';
  @override
  String replaceScopeCapped(int count) =>
      'in the first $count notes found: the preview stops there, the replace '
      'reaches every note';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Find in note';
  @override
  String get editorFindHint => 'Find';
  @override
  String get editorReplaceHint => 'Replace';
  @override
  String get editorFindCaseTooltip => 'Match case';
  @override
  String get editorFindWholeWordTooltip => 'Whole word';
  @override
  String get editorFindRegexTooltip => 'Regular expression';
  @override
  String get editorFindInSelectionTooltip => 'In selection';
  @override
  String get editorFindPreserveCaseTooltip => 'Preserve case';
  @override
  String get editorFindInvalidPattern => 'Invalid pattern';
  @override
  String get editorFindPreviousTooltip => 'Previous match';
  @override
  String get editorFindNextTooltip => 'Next match';
  @override
  String get editorFindCloseTooltip => 'Close find';
  @override
  String get readerFindListTooltip => 'All matches';
  @override
  String get readerContentsFilter => 'Filter titles';
  @override
  String get editorFindReplaceModeTooltip => 'Replace mode';
  @override
  String get editorReplaceOneTooltip => 'Replace this match';
  @override
  String get editorReplaceAllTooltip => 'Replace all matches';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Tags';
  @override
  String get tagsTitle => 'Tags';
  @override
  String get tagsEmpty => 'No tags yet — add a #tag or frontmatter tags';
  @override
  String get tagsBackTooltip => 'Back to search';
  @override
  String get tagsNotesEmpty => 'No notes with this tag';
  @override
  String tagsNotesCapped(int limit) =>
      'Only the first $limit are listed — search the tag to narrow it down';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Rename tag';
  @override
  String get tagRenameField => 'New name';
  @override
  String tagRenameCount(int notes) => '$notes note(s) will be rewritten';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag already exists: the two tags will be merged';
  @override
  String get tagRenameMergeAction => 'Merge';
  @override
  String get tagRenameInvalid =>
      'A tag is made of letters, digits, _ and -, with / between its parts';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Renamed to #$tag in $notes note(s)';
  @override
  String tagRenameFailed(int failed) => ' ($failed could not be written)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Heading "$from" is now "$to": update the links to it in $notes note(s)?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings headings were renamed: update the links to them in $notes '
      'note(s)?';
  @override
  String get headingLinksUpdate => 'Update links';
  @override
  String headingLinksDone(int notes) => 'Links updated in $notes note(s)';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Unlinked mentions';
  @override
  String get unlinkedMentionsEmpty =>
      'No other note names this one without linking it';
  @override
  String get unlinkedMentionsLink => 'Link it';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Link not found';
  @override
  String get headingNotFoundTitle => 'Heading not found';
  @override
  String get blockNotFoundTitle => 'Block not found';
  @override
  String get ambiguousLinkTitle => 'Several notes match';
  @override
  String get linksToNoteTitle => 'Links to this note';
  @override
  String get linksToNoteEmpty => 'No note links here yet';
  @override
  String get linksToNoteEmbed => 'embed';
  @override
  String get linksToNoteFurther => 'Mentioned further down';
  @override
  String linksUpdating(int done, int total) =>
      'Updating links: $done of $total';
  @override
  String get openLinkFailed => 'Could not open link';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Note does not exist';
  @override
  String missingNoteDialogBody(String path) => "Create '$path'?";

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Done';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'All dates';
  @override
  String get todoFilter => 'Filter';
  @override
  String get todoNoTokens => 'No tokens in this list';
  @override
  String get todoEmptyOpen => 'No open tasks yet';
  @override
  String get todoEmptyFiltered => 'No tasks match';
  @override
  String get todoTitle => 'Todo';
  @override
  String get todoAddTooltip => 'Add task';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'The todo.txt format';
  @override
  String get todoHelpTooltip => 'Format help';
  @override
  String get todoHelpIntro =>
      'Your tasks are one plain text file, one task per line. Niman '
      'writes the syntax for you, but nothing is hidden: you can edit '
      'the file in any editor and Niman will read it back.';
  @override
  String get todoHelpFilesTitle => 'The two files';
  @override
  String get todoHelpFilesBody =>
      'Open tasks live in todo.txt at the root of your library. '
      'Completing one moves its line to done.txt, so todo.txt stays '
      'short. If a completed line ends up back in todo.txt, Niman '
      'archives it the next time it reads the files.';
  @override
  String get todoHelpLineTitle => 'Anatomy of a line';
  @override
  String get todoHelpLineBody =>
      'Everything before the description is optional and must come in '
      'this order:';
  @override
  String get todoHelpDoneBody =>
      'Marks the task done. Niman adds it when you tick the checkbox.';
  @override
  String get todoHelpPriority => '(A) to (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Priority. A is the highest. Shown as a badge in the list.';
  @override
  String get todoHelpDatesBody =>
      'Completion date, then creation date. With only one date it is the '
      'creation date, unless the line starts with x.';
  @override
  String get todoHelpTokensTitle => 'Projects, contexts and tags';
  @override
  String get todoHelpTokensBody =>
      'Anywhere in the description, a word with one of these prefixes '
      'becomes a chip you can filter by. Nothing is predefined: a token '
      'exists as soon as you write it.';
  @override
  String get todoHelpProjectBody =>
      'What the task is part of, for example +kitchen or +thesis.';
  @override
  String get todoHelpContextBody =>
      'Where or how you will do it, for example @home or @calls.';
  @override
  String get todoHelpHashtagBody =>
      'A free label, for anything the other two do not cover.';
  @override
  String get todoHelpTagsTitle => 'Dates and reminders';
  @override
  String get todoHelpTagsBody =>
      'These are key:value tags. Niman writes them from the task dialog, '
      'and reads them wherever they appear on the line.';
  @override
  String get todoHelpDueBody =>
      'The due date. Drives the coloured badge and the due filters.';
  @override
  String get todoHelpRemBody =>
      'When to send a notification, in your local time. It fires with '
      'the screen off and the app closed.';
  @override
  String get todoHelpRemDesktop =>
      'On desktop Niman must be running when the time comes: the reminder is '
      'shown while the app is open, and nothing fires when it is closed.';
  @override
  String get todoHelpOtherBody =>
      'Kept exactly as written, so tags from other todo.txt apps survive '
      'a round trip. Niman does not act on them, rec: included: a '
      'recurring task is not repeated yet.';
  @override
  String get todoHelpEditTitle => 'Editing outside Niman';
  @override
  String get todoHelpEditBody =>
      'A task you have not touched is written back byte for byte, odd '
      'spacing included. Edit a line and Niman rewrites that one line in '
      'its canonical form, leaving the rest of the file alone.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Add task';
  @override
  String get todoEditTitle => 'Edit task';
  @override
  String get todoDescriptionHint => 'Description';
  @override
  String get todoCancel => 'Cancel';
  @override
  String get todoSave => 'Save';
  @override
  String get todoEditAction => 'Edit';
  @override
  String get todoDeleteAction => 'Delete';
  @override
  String get todoSetDue => 'Set due';
  @override
  String get todoDueTomorrow => 'Tomorrow';
  @override
  String get todoDueNextWeek => 'Next week';
  @override
  String get todoPickDate => 'Pick a date…';
  @override
  String get todoQuickAddHint => 'Add a task — +project @context due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Overdue';
  @override
  String get todoDueToday => 'Today';
  @override
  String get todoDueNext7 => 'Next 7 days';
  @override
  String get todoDueNoDate => 'No date';
  @override
  String get todoSectionLater => 'Later';
  @override
  String todoSectionPriority(String letter) => 'Priority $letter';
  @override
  String get todoSectionNoPriority => 'No priority';
  @override
  String get todoClearFilters => 'Clear';
  @override
  String todoFilteredCount(int shown, int total) => '$shown of $total';
  @override
  String todoFilterActive(int count) => 'Filter · $count';
  @override
  String todoDoneOn(String date) => 'Done $date';
  @override
  String get todoRowDue => 'Due';
  @override
  String get todoRowDueToday => 'Due today';
  @override
  String get todoSortTooltip => 'Sort';
  @override
  String get todoSortDue => 'Due date';
  @override
  String get todoSortPriority => 'Priority';
  @override
  String get todoSortCreation => 'Creation date';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'None';
  @override
  String get todoMorePriorities => 'More…';
  @override
  String get todoPriorityTitle => 'Priority';
  @override
  String get todoNoDueDate => 'No due date';
  @override
  String get todoNoReminder => 'No reminder';
  @override
  String get todoAddProject => '+ Project';
  @override
  String get todoAddContext => '@ Context';
  @override
  String get todoAddHashtag => '# Tag';
  @override
  String get todoColumnProjects => 'Projects';
  @override
  String get todoColumnContexts => 'Contexts';
  @override
  String get todoColumnTags => 'Tags';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Task reminders';
  @override
  String get todoReminderChannelDescription =>
      'Scheduled alerts for tasks with a reminder time.';
  @override
  String get todoReminderBody => 'Todo reminder';
  @override
  String get todoReminderFallbackTitle => 'Task reminder';
  @override
  String get todoReminderBlocked =>
      'Notifications are off, so reminders will not appear.';
  @override
  String get todoReminderBattery =>
      'Background usage is off for Niman. The system will not start the '
      'app in the background, so a reminder cannot fire. Allow '
      "background usage in Niman's battery settings.";
  @override
  String get todoReminderInexact =>
      'This device does not allow exact alarms, so a reminder can arrive '
      'several minutes late with the screen off.';
  @override
  String get reminderShowTokensTitle => 'Tags in reminder notifications';
  @override
  String get reminderShowTokensSubtitle =>
      'Keeps +project, @context and #tag in the notification. Off: only the '
      'text of the task.';
  @override
  String get todoReminderFixAction => 'Open settings';
  @override
  String get todoReminderDismissAction => 'Dismiss';
  @override
  String get todoReminderDue => 'Due';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Cancel';
  @override
  String get actionDownload => 'Download';
  @override
  String get actionCreate => 'Create';
  @override
  String get actionNew => 'New';
  @override
  String get actionSave => 'Save';
  @override
  String get actionClear => 'Clear';
  @override
  String get actionChoose => 'Choose';
  @override
  String get actionDelete => 'Delete';
  @override
  String get actionRename => 'Rename';
  @override
  String get renameNameInvalid =>
      'The name holds a character the file system refuses.';
  @override
  String renameNameTaken(String name) => 'This folder already has “$name”.';
  @override
  String get actionMove => 'Move';
  @override
  String get actionDuplicate => 'Duplicate';
  @override
  String get saveAndClose => 'Save and close';
  @override
  String get closeUnsavedTitle => 'Unsaved changes';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return "'${names.first}' has edits that are not saved yet. "
          'Save them before closing?';
    }
    return '${names.length} notes have edits that are not saved yet. '
        'Save them before closing?';
  }

  @override
  String get closeSaveFailed => 'Could not save; still open.';
  @override
  String get actionRestore => 'Restore';
  @override
  String get actionEmpty => 'Empty';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Hide sidebar';
  @override
  String get showSidebarTooltip => 'Show sidebar';
  @override
  String get windowMinimizeTooltip => 'Minimize';
  @override
  String get windowMaximizeTooltip => 'Maximize';
  @override
  String get windowRestoreTooltip => 'Restore';
  @override
  String get windowCloseTooltip => 'Close';
  @override
  String get tabFiles => 'Notes';
  @override
  String get tabSearch => 'Search';
  @override
  String get tabSettings => 'Settings';
  @override
  String get quickNoteTitle => 'Quick note';
  @override
  String get treeEmpty => 'No notes yet';
  @override
  String get railHidePlace => 'Hide from the rail';
  @override
  String get emptyLibraryTitle => 'There is nothing here yet';
  @override
  String get emptyLibraryBody =>
      'Every note is a Markdown file in the folder you chose.';
  @override
  String get emptyLibraryWrite => 'Write the first note';
  @override
  String get emptyLibraryWriteHint => 'Name it and start writing';
  @override
  String get emptyLibraryImportFolderHint => 'An Obsidian vault too';
  @override
  String get emptyLibraryImportNotion => 'Import from Notion';
  @override
  String get emptyLibraryImportNotionHint => 'From the exported file';
  @override
  String get selectANote => 'Select a note';
  @override
  String get showListTooltip => 'Show list';
  @override
  String get editRawTooltip => 'Edit raw';

  @override
  String get sortLastModified => 'Last modified';

  @override
  String get sortDateCreated => 'Date created';

  @override
  String get sortSize => 'Size';

  @override
  String get sortAscending => 'Ascending';

  @override
  String get sortDescending => 'Descending';
  @override
  String get viewList => 'List';
  @override
  String get viewGrid => 'Grid';
  @override
  String get viewGroup => 'View';
  @override
  String get folderUpTooltip => 'Up (Alt+Up)';
  @override
  String get breadcrumbMoreTooltip => 'More folders';
  @override
  String get libraryCrumb => 'Library';
  @override
  String folderEmpty(String name) => 'Nothing in $name yet';
  @override
  String get folderEmptyHint => 'Tap + to make a note or a folder here.';
  @override
  String get newNoteTitle => 'New note';
  @override
  String get newItemTooltip => 'New';
  @override
  String get closeMenuTooltip => 'Close';
  @override
  String get shellActionFailed => 'Could not finish that action';
  @override
  String get newFolderTitle => 'New folder';
  @override
  String get newNoteSameFolder => 'New note in the same folder';
  @override
  String get newFromTemplateSameFolder =>
      'New from template in the same folder';
  @override
  String trashOriginalPath(String path) => 'was at $path';
  @override
  String get trashOriginalRoot => 'was in the library root';
  @override
  String trashItemCount(int count) => count == 1 ? '1 item' : '$count items';
  @override
  String get newNoteHere => 'New note here';
  @override
  String get newAudioNoteHere => 'New voice note here';
  @override
  String get newSlidesHere => 'New slides here';
  @override
  String get newFlashcardsHere => 'New flashcards here';
  @override
  String get newFolderHere => 'New folder here';
  @override
  String get newListNoteTitle => 'New list note';
  @override
  String get newListNoteDefault => 'My list';
  @override
  String get setAsQuickNote => 'Set as quick note';
  @override
  String get currentQuickNote => 'Current quick note';
  @override
  String pinnedSectionCount(int count) => 'Pinned · $count';
  @override
  String get templateFolderTitle => 'Template folder';
  @override
  String get newFromTemplateTitle => 'New from template';
  @override
  String get newFromTemplateHere => 'New from template here';
  @override
  String get templateOpenFailed => 'Could not open the template';
  @override
  String get templateFormTitle => 'Fill in the template';
  @override
  String get templateFormBacklink => 'Linked from';
  @override
  String get templateFormNoNote => 'No note';
  @override
  String get templateFormPickNote => 'Choose the note';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Template placeholders';
  @override
  String get templateHelpSubtitle =>
      'Date, title and the other values to fill in';
  @override
  String get quickNoteSubtitle => 'The note the Quick note tab opens';
  @override
  String get listFolderSubtitle => 'The new task lists';
  @override
  String get templateFolderSubtitle => 'The source of New from template';
  @override
  String get attachmentsFolderSubtitle => 'Images and audio placed in a note';
  @override
  String get templateHelpIntro =>
      'A template is an ordinary note with holes in it. Creating a note '
      'from one copies its text and fills the holes in.';
  @override
  String get templateHelpUnknown =>
      'A placeholder Niman does not know is left exactly as written, so a '
      'typo shows up in the note instead of quietly eating a line.';
  @override
  String get templateHelpValuesTitle => 'Values';
  @override
  String get templateHelpTitleBody =>
      'The name the note is being created under.';
  @override
  String get templateHelpDateBody =>
      'Today, and the time now. Both take a format: {{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'The date and the time together.';
  @override
  String get templateHelpUuidBody =>
      'A fresh identifier, a different one at every occurrence.';
  @override
  String get templateHelpCounterBody =>
      'A number that counts up per name, kept across restarts: the first '
      'note writes 1, the next 2. Same name in one note writes the same '
      'number; combine with |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Lands the caret here when the note is created; the marker itself '
      'is not written. First marker wins, no filters, fresh notes only — '
      'and the keyboard opens even with auto-focus off.';
  @override
  String get templateHelpDatesTitle => 'Writing a date';
  @override
  String get templateHelpDatesBody =>
      'These stand for parts of the date inside a format. Anything else is '
      'literal, and text in single quotes is literal too. Month and '
      'weekday names follow the app language.';
  @override
  String get templateHelpYear => 'the year: 2026, 26';
  @override
  String get templateHelpMonth => 'the month: 03, 3, March, Mar';
  @override
  String get templateHelpDay => 'the day: 09, 9, Monday, Mon';
  @override
  String get templateHelpTime => 'hours, minutes, seconds';
  @override
  String get templateHelpWeek => 'the ISO week and the quarter: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filters';
  @override
  String get templateHelpFiltersBody =>
      'A value can be followed by filters, applied left to right.';
  @override
  String get templateHelpCaseBody =>
      'Upper case, lower case, and the first letter of each word — a word '
      'you capitalised yourself is left alone.';
  @override
  String get templateHelpSlugBody =>
      'The link form of the text, for building a wikilink.';
  @override
  String get templateHelpPadBody =>
      'Trim the ends; pad with zeros to a width; use a fallback when the '
      'value is empty.';
  @override
  String get templateHelpShiftBody =>
      'Move a date by days, weeks, months or years — next week’s lecture, '
      'last month’s file.';
  @override
  String get templateHelpSnapBody =>
      'Snap a date to the start or the end of its week, month or year.';
  @override
  String get templateHelpAskTitle => 'Asking you something';
  @override
  String get templateHelpAskBody =>
      'A form appears before the note is created, one box per question — '
      'and one for the backlink, when the template wants one. '
      'The same label twice is one question, and its answer fills every '
      'occurrence — the folder and the file name included.';
  @override
  String get templateHelpAskFieldBody =>
      'A box to type in; the text after the second colon is what it starts '
      'with.';
  @override
  String get templateHelpChoiceBody =>
      'A pick from a list, separated by commas.';
  @override
  String get templateHelpWhereTitle => 'Where the note goes';
  @override
  String get templateHelpWhereBody =>
      'These are not text: they are instructions, and they live in a '
      'niman: block in the template’s own frontmatter. The block is '
      'obeyed and then removed, so it never appears in the note. Their '
      'values may hold placeholders.';
  @override
  String get templateHelpFolderBody =>
      'The folder the note is created in, made if it is not there. Without '
      'it the note lands where you were.';
  @override
  String get templateHelpFilenameBody =>
      'What the note is called. A template that says this is not asked for '
      'a name.';
  @override
  String get templateHelpAppendBody =>
      'Add to the note if it is already there, instead of making a second '
      'one. This is what turns a month of meetings into one file.';
  @override
  String get templateHelpOpenBody =>
      'What happens once the note exists: the editor (the default), the '
      'preview, or nothing — the note is filed and you stay where you '
      'were.';
  @override
  String get templateHelpAroundTitle => 'Where it came from';
  @override
  String get templateHelpParentBody =>
      'A note you pick in the form, which suggests the one on screen; write '
      '[[{{parent}}]] for a link back to it.';
  @override
  String get templateHelpFolderValueBody => 'The folder the note ended up in.';
  @override
  String get templateHelpProjectBody =>
      'The folder of the project the note is made in; empty outside a project.';
  @override
  String get templateHelpClipboardBody =>
      'What is on the clipboard, and the editor selection when the note was '
      'started from one.';
  @override
  String get templateHelpIncludeTitle => 'Reusing a piece';
  @override
  String get templateHelpIncludeBody =>
      'Pastes another template in, so ten templates can share one checklist. '
      'It is looked for in the template folder first, and the .md may be '
      'left off. Its own questions join the same form.';
  @override
  String get templateHelpExampleTitle => 'All together';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ no template “$path”';
  @override
  String includeCycle(String path) => '⚠ “$path” includes itself';
  @override
  String includeTooDeep(String path) => '⚠ “$path” is nested too deep';
  @override
  String get frontmatterTitle => 'Properties';
  @override
  String get frontmatterPanelTitle => 'Properties panel';
  @override
  String get frontmatterPanelSubtitle =>
      'Shows a note’s fields above it: closed until you open it.';

  @override
  String get frontmatterPanelInSourceTitle => 'Properties panel in source mode';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Show it above the source text too, where the frontmatter '
      'block is already in view.';

  @override
  String get convertHtmlOnPasteTitle => 'Convert HTML on paste';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Text copied from a web page is pasted as Markdown. The Paste as '
      'Markdown command then pastes plain text.';
  @override
  String get smartTypographyTitle => 'Smart typography';
  @override
  String get smartTypographySubtitle =>
      'Typing turns straight quotes into typographic ones for the '
      'note’s language, -- into an en dash, --- into an em dash and '
      '... into an ellipsis. Never in code, maths or properties.';
  @override
  String get frontmatterShowRaw => 'Raw YAML';
  @override
  String get frontmatterShowFields => 'Fields';
  @override
  String get frontmatterAddField => 'Add a property';
  @override
  String get frontmatterNewField => 'New property';
  @override
  String get frontmatterEditField => 'Edit property';
  @override
  String get frontmatterKeyLabel => 'Key';
  @override
  String get frontmatterValueLabel => 'Value';
  @override
  String get frontmatterTypeLabel => 'Type';
  @override
  String get frontmatterListHint => 'Separate items with commas';
  @override
  String get frontmatterRemoveField => 'Remove property';
  @override
  String get frontmatterNoFields => 'No properties';
  @override
  String get frontmatterKeyUnavailable =>
      'This property already exists and cannot be edited here.';
  @override
  String get frontmatterTypeText => 'text';
  @override
  String get frontmatterTypeNumber => 'number';
  @override
  String get frontmatterTypeDate => 'date';
  @override
  String get frontmatterTypeBoolean => 'boolean';
  @override
  String get frontmatterTypeList => 'list';
  @override
  String frontmatterInvalid(String reason) => 'Frontmatter not read: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'The frontmatter of “$template” was not read, so its folder and '
      'file name did nothing: $reason';
  @override
  String get templatePickerTitle => 'Choose a template';
  @override
  String templatePickerEmpty(String folder) =>
      'No templates yet. Put a note in $folder/ and it becomes one.';

  // Tree actions.
  @override
  String get actionPin => 'Pin';
  @override
  String get actionUnpin => 'Unpin';
  @override
  String get pinToWidget => 'Pin to home widget';
  @override
  String get pinnedForWidget =>
      'Pinned: now place the Note widget on the home screen';
  @override
  String get pinWidgetUnavailable =>
      'Home-screen widgets are available on Android';

  @override
  String get widgetOffTodo => 'Todo is off in this library';
  @override
  String get widgetOffStudy => 'Study is off in this library';
  @override
  String get widgetOffWidgets => 'Home-screen widgets are off in this library';
  @override
  String get widgetOpenFeatures => 'Open Features';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Show in file manager';
  @override
  String get openInDefaultApp => 'Open in default app';
  @override
  String get newTab => 'New tab';
  @override
  String get launcherRecent => 'Recent notes';
  @override
  String get openNotesTooltip => 'Open notes';
  @override
  String get closeTabTooltip => 'Close';
  @override
  String get openInNewTab => 'Open in new tab';
  @override
  String get splitRight => 'Split right';
  @override
  String get splitDown => 'Split down';
  @override
  String get moveToOtherPane => 'Move to the other pane';
  @override
  String get openBeside => 'Open to the side';
  @override
  String get actionOpen => 'Open';
  @override
  String get revealInTree => 'Reveal in tree';
  @override
  String get closeAllNotes => 'Close all';
  @override
  String get tabCloseOthers => 'Close others';
  @override
  String get tabCloseToRight => 'Close to the right';
  @override
  String get copyPathAction => 'Copy path';
  @override
  String get copyAsWikilinkAction => 'Copy as wikilink';
  @override
  String get sidePanelTooltip => 'Show or hide the side panel';
  @override
  String get historyAllVersions => 'All versions';
  @override
  String get commandPaletteTitle => 'Command palette';
  @override
  String get goToNoteTitle => 'Go to note';
  @override
  String get paletteGroupNote => 'Note';
  @override
  String get paletteGroupEditor => 'Editor';
  @override
  String get paletteGroupView => 'View';
  @override
  String get paletteGroupLibrary => 'Library';
  @override
  String get paletteGroupGoTo => 'Go to';
  @override
  String get appMenuTooltip => 'Menu';
  @override
  String get appMenuHelp => 'Help';
  @override
  String get macMenuWindow => 'Window';
  @override
  String get paletteGroupJournal => 'Journal';
  @override
  String get journalToday => "Today's entry";
  @override
  String get journalPrevious => 'Previous entry';
  @override
  String get journalNext => 'Next entry';
  @override
  String get commandNeedJournalEntry => 'Needs an open journal entry';
  @override
  String journalCreateAsk(String day) => 'No entry for $day yet. Create it?';
  @override
  String journalTemplateMissing(String path) =>
      'The journal template $path could not be read: the entry was made '
      'without it.';
  @override
  String get journalIntro =>
      'One note per day, made from a template the first time you open that '
      'day. These settings travel with the library.';
  @override
  String get journalFolderTitle => 'Journal folder';
  @override
  String get journalFolderSubtitle => 'Where the entries go';
  @override
  String get journalEntryNameTitle => 'Entry name';
  @override
  String get journalEntryNameSubtitle =>
      "YYYY, MM or M, DD or D for the date; / makes a folder; 'quoted' text "
      'stays as it is';
  @override
  String journalEntryNamePreview(String path) => "Today's entry: $path";
  @override
  String get journalEntryNameInvalid =>
      'Needs YYYY, a month (MM or M) and a day (DD or D), and nothing a file '
      'name cannot hold';
  @override
  String get journalTemplateTitle => 'Template';
  @override
  String get journalTemplateSubtitle => 'What a new entry starts with';
  @override
  String get journalTemplateNone => 'None: a heading with the date';
  @override
  String get journalDayStartTitle => 'A new day starts at';
  @override
  String get journalDayStartSubtitle =>
      'Up late? At 04:00 the night stays on the day before';
  @override
  String get journalRecent => 'Recent';
  @override
  String journalStreak(int days) => 'Streak in days: $days';
  @override
  String get journalOnThisDay => 'On this day';
  @override
  String get journalWeeklyReview => 'Weekly review';
  @override
  String get journalTasksDone => 'Tasks done';
  @override
  String get journalWeekEmpty => 'Nothing this week';
  @override
  String get journalNoEntry => 'No entry for this day';
  @override
  String get journalOpenEntry => 'Open';
  @override
  String get journalNewEntry => 'New journal';
  @override
  String get journalShowCalendar => 'Show the calendar';
  @override
  String get journalFabToday => "Today's journal entry";
  @override
  String get journalEvents => 'Events';
  @override
  String get journalDayEntry => "Day's entry";
  @override
  String get journalDayTasks => 'Tasks of the day';
  @override
  String journalWeek(int week) => 'Week $week';
  @override
  String journalDueOn(String day) => 'Due on $day';
  @override
  String get commandsTitle => 'Commands';
  @override
  String get commandsIntro =>
      'The command palette offers only the commands that can run where you '
      'are. These are all of them, and when each one shows.';
  @override
  String get commandsKeysNote =>
      'Nothing is changed here. The keys are the ones set in Keyboard '
      'shortcuts, and follow any change made there.';
  @override
  String get commandsOpenShortcuts => 'Change keys in Keyboard shortcuts';
  @override
  String get commandsChangeKeyTooltip => 'Change in Keyboard shortcuts';
  @override
  String get commandsSubtitle => 'What the command palette can run, and when';
  @override
  String get keyboardShortcutsSubtitle => 'Change the keys of every command';
  @override
  String get commandNeedNone => 'Always available';
  @override
  String get commandNeedOpenNote => 'Needs an open note';
  @override
  String get commandNeedTextNote => 'Needs an open text note';
  @override
  String get commandNeedProseNote => 'Needs a prose note';
  @override
  String get commandNeedWideWindow => 'Wide window only';
  @override
  String get commandNeedDesktop => 'Desktop only';
  @override
  String get commandNeedNotInZen => 'Not in Zen mode';
  @override
  String get commandNeedZenRoom => 'Desktop, with a note open in a tab';
  @override
  String get commandNeedPreview => 'With the preview on, on a text note';
  @override
  String get commandNeedTwoEditors => 'With both editors enabled';
  @override
  String get searchBoxLabel => 'Search or run';
  @override
  String get searchCloseTooltip => 'Close search';
  @override
  String get paletteAll => 'All';
  @override
  String get paletteShowAllBeside => 'Show all results beside';
  @override
  String get paletteShowAll => 'Show all results';
  @override
  String paletteNewNote(String text) => 'New note “$text”';
  @override
  String get paletteFilterFooter => 'tab to filter';
  @override
  String get paletteHint => 'Search notes, tasks and commands';
  @override
  String get paletteNoResults => 'Nothing matches';
  @override
  String get paletteCommands => 'Commands';
  @override
  String get paletteNotes => 'Notes';
  @override
  String get paletteFooter => '↑↓ to navigate · ↵ to use · esc to dismiss';
  @override
  String get paletteFooterTouch => 'Tap to use · the pin keeps one at the top';
  @override
  String get palettePinned => 'Pinned';
  @override
  String get palettePin => 'Pin';
  @override
  String get paletteUnpin => 'Unpin';
  @override
  String get palettePinFooter => 'alt+P to pin';
  @override
  String get spellCheckScanning => 'Checking the note…';
  @override
  String get spellCheckAgain => 'Check again';
  @override
  String spellCheckCapped(int count) =>
      'The first $count are listed: fix some, then check again for the rest';
  @override
  String get dropHint =>
      'Drop Markdown files to open them, or a folder to import it';
  @override
  String get dropNothing => 'The desktop handed over no files for that drop.';
  @override
  String get importFolderAction => 'Import';
  @override
  String get notionImportTitle => 'Import Notion export';
  @override
  String get notionImportFailed => 'Could not import the Notion export';
  @override
  String get icsImportTitle => 'Import events from an .ics file';
  @override
  String get icsExportTitle => 'Export events as an .ics file';
  @override
  String icsImported(int count) => 'Events imported: $count';
  @override
  String icsDuplicates(int count) => 'Already in the calendar: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Repeating events written day by day: $events, as $lines events';
  @override
  String icsUnsupported(int count) =>
      'Repeating events kept on their first day only: $count';
  @override
  String icsSkipped(int count) => 'Left out: $count';
  @override
  String get icsImportFailed => 'That file could not be imported';
  @override
  String icsExported(int count) => 'Events exported: $count';
  @override
  String get icsExportAll => 'All events';
  @override
  String get icsExportRange => 'Choose a range…';
  @override
  String get icsExportQuestion => 'Which events do you want to export?';
  @override
  String dropRejected(String names) =>
      'Only Markdown files, EPUB books and folders open here: $names';
  @override
  String importFolderTitle(String name) => 'Import “$name”?';
  @override
  String importFolderBody(int count) =>
      'Its Markdown files ($count) are copied into a new folder of the '
      'library. The folder you dropped stays as it is.';
  @override
  String importFolderDone(String folder) => 'Imported into $folder';
  @override
  String importFolderEmpty(String name) => 'No Markdown files in $name';
  @override
  String get importFolderSettingsTitle => 'Import a folder';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Its Markdown files ($notes) are copied and its web pages ($pages) '
      'converted into notes, in a new folder of the library. The original '
      'folder stays as it is.';
  @override
  String get importFolderTooLarge => 'This folder is too large to import';
  @override
  String get importFolderFailed => 'The folder could not be imported';
  @override
  String get importFolderReading => 'Reading the folder…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Imported into $folder (files left out: $count)';
  @override
  String get epubConvertCommand => 'Convert EPUB to Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Convert an EPUB to Markdown';
  @override
  String get epubConvertReading => 'Reading the book…';
  @override
  String get convertPerChapter => 'One note per chapter';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Notes: $notes · folders: $folders';
  @override
  String get convertOneNote => 'One note';
  @override
  String get convertOneNoteDetail => 'The whole book in a single note';
  @override
  String get convertInto => 'Into';
  @override
  String get convertTargetNote => 'Markdown note';
  @override
  String get convertStart => 'Convert';
  @override
  String convertProgress(int done, int total) => 'Writing $done of $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Converted into $made (notes: $notes, pictures: $pictures)';
  @override
  String get epubConvertProtected =>
      'This book is protected (DRM): its text cannot be converted';
  @override
  String epubConvertNotABook(String name) =>
      '“$name” is not an EPUB that can be read';
  @override
  String get epubConvertTooLarge => 'This book is too large to convert';
  @override
  String get addBookToLibrary => 'Add to library';
  @override
  String addBookFailed(String name) => "Couldn't add $name to the library";
  @override
  String get convertChapterName => 'Chapter {n}';
  @override
  String get convertOpening => 'Front matter';
  @override
  String get convertContents => 'Contents';
  @override
  String get epubConvertPickTitle => 'Choose an EPUB to convert';
  @override
  String get htmlConvertCommand => 'Convert HTML to Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Convert an HTML file to Markdown';
  @override
  String get htmlConvertPickTitle => 'Choose an HTML file to convert';
  @override
  String get htmlConvertReading => 'Reading the page…';
  @override
  String htmlConvertMany(int count) => 'HTML files: $count';
  @override
  String htmlConvertUnreadable(String name) => '“$name” could not be read';
  @override
  String get htmlConvertTooLarge => 'This page is too large to convert';
  @override
  String get htmlConvertCharset =>
      'The text encoding of this page is not supported';
  @override
  String get htmlDropTitle => 'What to do with the dropped HTML?';
  @override
  String get htmlDropConvertDetail =>
      'Make a note of the page, with its pictures';
  @override
  String get htmlDropAttach => 'Attach';
  @override
  String get htmlDropAttachDetail =>
      'Keep the file with the open note, as it is';
  @override
  String get htmlDropBoth => 'Attach and convert';
  @override
  String get htmlDropBothDetail =>
      'Keep the file with the open note, and make a note of the page';
  @override
  String get htmlDropNeedsNote => 'Attaching needs a note open in the library';
  @override
  String get openFileTitle => 'Open file';
  @override
  String get outsideFileNote =>
      'Outside any library: saved where it is, not indexed, no history, '
      'links not followed';
  @override
  String get typewriterOn => 'Turn typewriter mode on';
  @override
  String get typewriterOff => 'Turn typewriter mode off';
  @override
  String get typewriterTitle => 'Typewriter mode';
  @override
  String get formatNoteTitle => 'Tidy the Markdown';
  @override
  String get formatNoteDone => 'The note was tidied.';
  @override
  String get exportTitle => 'Export';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Outside the app';
  @override
  String get exportDestinationOutsideDetail =>
      'Saved where you choose, with the system’s dialog';
  @override
  String get exportDestinationLibrary => 'Into the library';
  @override
  String get exportDestinationLibraryDetail =>
      'Written into a folder of this library';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Export “$name” as $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Export';
  @override
  String get pdfPaperTitle => 'PDF paper';
  @override
  String get pdfPaperSubtitle =>
      'The sheet a PDF export is printed on, for every library';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exported to $place';
  @override
  String exportFailed(Object error) => 'Export failed: $error';
  @override
  String get exportSelectionName => 'Selection';
  @override
  String get exportLibraryTitle => 'Export library…';
  @override
  String get exportNoteTitle => 'Export note…';
  @override
  String get exportNoteOpenOne => 'Open a note to export it';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Book without metadata';
  @override
  String get exportEpubNoIndex =>
      'This folder has no index.md at its root. The book will carry '
      'the folder name and no author, cover or series.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md has no frontmatter. The book will carry the folder '
      'name and no author, cover or series.';
  @override
  String get exportAnyway => 'Export anyway';
  @override
  String get exportPdfPicture =>
      'The PDF is a picture of the pages; a browser engine on this machine '
      'gives selectable text.';

  @override
  String get exportPdfNoEngineTitle => 'PDF as a picture';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'The PDF engine failed ($reason): the note was drawn as a picture.';

  @override
  String get exportPdfNoEngine =>
      'No browser engine was found on this machine. The note is '
      'drawn as a picture of its pages: the text can be neither '
      'selected nor searched, and a long note takes longer.';
  @override
  String get lintFixAll => 'Fix all';
  @override
  String get lintTooLong => 'This note is too long to be checked here.';
  @override
  String get formatNoteAlreadyTidy => 'The note was already tidy.';
  @override
  String get lintRulesTitle => 'Markdown rules';
  @override
  String get lintRulesSubtitle =>
      'What tidying settles: list blank lines, task boxes, marker spacing and '
      'fenced code blocks.';
  @override
  String get lintRulesReset => 'Reset to defaults';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'All $all' : '$on of $all';
  @override
  String get lintRuleTightLists => 'Tight lists';
  @override
  String get lintRuleTaskMarker => 'Task markers';
  @override
  String get lintRuleListSpacing => 'List spacing';
  @override
  String get lintRuleClosingFence => 'Closing fence';
  @override
  String get lintRuleFenceLanguage => 'Fence language';
  @override
  String get lintRuleJoinWrappedItems => 'Join wrapped list items';
  @override
  String get lintRuleJoinParagraphLines => 'Join wrapped paragraphs';
  @override
  String get lintRuleSplitParagraphLines => 'Split lines into paragraphs';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Turn hard line breaks into paragraphs';
  @override
  String get tidyOnCloseTitle => 'Tidy the Markdown on close';
  @override
  String get tidyOnCloseSubtitle =>
      'When a note you edited is closed, its Markdown is tidied, as with '
      'the “Tidy the Markdown” command. Notes over 4 MB are left as they '
      'are.';
  @override
  String get typewriterSubtitle =>
      'Keep the line you are writing in the middle of the editor';
  @override
  String get zenMode => 'Zen mode';
  @override
  String get zoomIn => 'Zoom in';
  @override
  String get zoomOut => 'Zoom out';
  @override
  String get zoomReset => 'Reset zoom';
  @override
  String get zenModeEnter => 'Enter Zen mode';
  @override
  String get zenModeLeave => 'Leave Zen mode';
  @override
  String get keySpace => 'Space';
  @override
  String get keyEnter => 'Enter';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Backspace';
  @override
  String get keyDelete => 'Delete';
  @override
  String get keyArrowUp => 'Up';
  @override
  String get keyArrowDown => 'Down';
  @override
  String get keyArrowLeft => 'Left';
  @override
  String get keyArrowRight => 'Right';
  @override
  String get keyHome => 'Home';
  @override
  String get keyEnd => 'End';
  @override
  String get keyPageUp => 'Page Up';
  @override
  String get keyPageDown => 'Page Down';
  @override
  String get keyInsert => 'Insert';
  @override
  String get shortcutNone => 'No shortcut';
  @override
  String get shortcutRestoreDefaults => 'Restore defaults';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Put every shortcut back as Niman ships it?';
  @override
  String get shortcutRevert => 'Back to the default';
  @override
  String get shortcutClear => 'Remove the shortcut';
  @override
  String get shortcutCapturePrompt =>
      'Press the keys. Esc and Tab are taken too: Cancel is the way out.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Add Ctrl, Alt or Meta: a key on its own is for typing.';
  @override
  String get shortcutMove => 'Move it';
  @override
  String get shortcutUseAnyway => 'Use anyway';
  @override
  String get shortcutUndo => 'Undo';
  @override
  String get shortcutRedo => 'Redo';
  @override
  String shortcutCaptureTitle(String command) => 'Keys for $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys is already $other. Move it here? $other will have no shortcut.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys is also $what in text fields and the editor. Your command will '
      'take it there.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys is also $what in text fields and the editor. This cursor key will '
      'take it there.';
  @override
  String get openFileMissing => 'This note’s file is not on disk';
  @override
  String get openFileFailed => 'Could not open this note outside Niman';
  @override
  String get attachmentUnreadable => 'This file could not be shown.';
  @override
  String get attachmentMissing => 'This file is not on disk.';
  @override
  String get attachmentOpenFailed => 'Could not open this file outside Niman.';
  @override
  String get pictureEditAction => 'Rotate and crop';
  @override
  String get pictureRotateLeft => 'Rotate left';
  @override
  String get pictureRotateRight => 'Rotate right';
  @override
  String get pictureSaveCopy => 'Save as a copy';
  @override
  String get pictureReplace => 'Replace the original';
  @override
  String pictureSaved(String name) => 'Saved as $name';
  @override
  String get pictureReplaced => 'Replaced. The old picture is in the trash.';
  @override
  String get pictureEditFailed => 'The picture could not be saved.';
  @override
  String get copyPlaceLink => 'Copy link to this place';
  @override
  String get placeLinkCopied => 'Link copied';
  @override
  String pdfPageLabel(String name, int page) => '$name, p. $page';
  @override
  String get annotationsFolderTitle => 'Annotations folder';
  @override
  String get annotationsFolderSubtitle => 'Notes annotating a PDF or a book';
  @override
  String get captureFolderTitle => 'Web captures folder';
  @override
  String get captureFolderSubtitle =>
      'Web pages and quotes captured as new notes';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Export folder';
  @override
  String get exportOpensInSubtitle =>
      'Where the save dialog of an export opens';
  @override
  String get exportOpensInSystem => 'Where the system opens it';
  @override
  String get exportOpensInLibrary => 'This library’s folder';
  @override
  String get annotationNoteSuffix => 'Annotation';
  @override
  String get annotateAction => 'Annotate';
  @override
  String get annotationCommentHint => 'Your comment';
  @override
  String get annotationSaved => 'Annotation saved';
  @override
  String get annotationOpenNote => 'Open note';
  @override
  String get annotationFailed => 'The annotation could not be saved';

  @override
  String get bookmarks => 'Bookmarks';

  @override
  String get bookmark => 'Bookmark';

  @override
  String get bookmarkAdd => 'Bookmark this place';

  @override
  String get bookmarkRemove => 'Remove bookmark';

  @override
  String get bookmarkRemoved => 'Bookmark removed';

  @override
  String get bookmarkFailed => 'The bookmark could not be saved';

  @override
  String get bookmarkNeedsLibrary => 'Add it to the library to keep bookmarks.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Read in incognito';

  @override
  String get incognitoStop => 'Turn off incognito';

  @override
  String get incognitoOn => 'Incognito: your place isn’t saved';

  @override
  String get incognitoTurnOff => 'Turn off';

  @override
  String get incognitoAsk =>
      'Go back to the saved place, or go on from here? If you go on, this '
      'becomes the saved place.';

  @override
  String get incognitoGoBack => 'Go back to the saved place';

  @override
  String get incognitoGoOn => 'Go on from here';

  @override
  String get bookmarksFilter => 'Filter bookmarks';

  @override
  String get bookmarksEmpty =>
      'No bookmarks yet. The bookmark button keeps the place you are reading.';

  @override
  String get bookmarkRename => 'Rename bookmark';

  @override
  String get movedToTrash => 'Moved to trash';
  @override
  String get movedMessage => 'Moved';
  @override
  String treeMarkedCount(int count) => 'Selected: $count';
  @override
  String get holidaysTitle => 'Holidays';
  @override
  String get holidaysShownTitle => 'Holiday decorations';
  @override
  String get holidaysShownSubtitle =>
      'A drawing on the Home on holidays, never in the notes';
  @override
  String get holidaysMotionTitle => 'Animation';
  @override
  String get holidaysMotionSubtitle =>
      'Once a day, for less than three seconds';
  @override
  String get holidaysDaysTitle => 'Days';
  @override
  String get holidaysDaysSubtitle =>
      'Those of your language to begin with, to choose one by one';
  @override
  String holidaysDaysValue(int on, int all) => '$on of $all';
  @override
  String get holidaysForEveryone => 'For everyone';
  @override
  String get holidaysForLanguage => 'For your language';
  @override
  String get holidaysOthers => 'Others';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'New Year',
    Holiday.valentine => 'Valentine’s Day',
    Holiday.easter => 'Easter',
    Holiday.bookDay => 'World Book Day',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Christmas',
    Holiday.epiphany => 'Epiphany',
    Holiday.lunarNewYear => 'Lunar New Year',
    Holiday.carnival => 'Carnival',
    Holiday.firstMarch => 'First of March (Mărțișor)',
    Holiday.midsummer => 'Midsummer',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Saint Nicholas',
  };
  @override
  String get treeBoxesTitle => 'Checkboxes always visible';
  @override
  String get treeBoxesSubtitle =>
      'A checkbox ends every row of the Files list to mark it with a click; '
      'opening a note keeps the marks. Desktop only.';
  @override
  String get selectRowAction => 'Select';
  @override
  String get selectAllInFolderAction => 'Select all files in folder';
  @override
  String get deselectInFolderAction => 'Deselect files in folder';
  @override
  String get selectionCloseTooltip => 'Deselect all';
  @override
  String get deletedMessage => 'Deleted';
  @override
  String deleteForeverConfirm(String name) =>
      '$name will be permanently deleted';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Also delete the note about it'
      : 'Also delete the $count notes about it';

  @override
  String get deleteFileOnly => 'Delete only the file';
  @override
  String get chooseDestination => 'Choose destination';
  @override
  String get libraryRoot => 'Library root';
  @override
  String moveTitle(String name) => 'Move $name';
  @override
  String headingLevelLabel(int level) => 'Heading $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'No quick note yet. Choose an existing note, or create a new '
      'one — the quick note opens here.';
  @override
  String get quickNoteChooseAction => 'Choose a note…';
  @override
  String get quickNoteCreateAction => 'Create a new note…';
  @override
  String get quickNoteNewTitle => 'New quick note';
  @override
  String get quickNotePickerTitle => 'Choose quick note';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'New folder';
  @override
  String get folderPickerEmpty => 'No folders yet';
  @override
  String get folderPickerFilter => 'Filter folders';
  @override
  String get listFolderTitle => 'List folder';
  @override
  String get attachmentsFolderTitle => 'Attachments folder';

  // Trash (M1).
  @override
  String get trashEmpty => 'Trash is empty';
  @override
  String get trashFilterHint => 'Filter by name';
  @override
  String get trashNoMatches => 'No matches';
  @override
  String get trashEmptyAction => 'Empty trash';
  @override
  String get trashEmptyConfirm =>
      'This deletes everything in the trash folder permanently, '
      'including items Niman did not put there.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name will be deleted permanently (no restore)';
  @override
  String get trashDeletePermanently => 'Delete permanently';
  @override
  String get trashActionFailed => 'Could not restore or delete the note';
  @override
  String get trashEmptyFailed => 'Could not empty the trash';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Open a folder of Markdown notes as your library';
  @override
  String get openLibraryExisting => 'Open existing';
  @override
  String get openLibraryCreate => 'Create new';
  @override
  String get openLibraryCreateTitle => 'Create new library';
  @override
  String get openLibraryFolderName => 'Folder name';
  @override
  String get openLibraryChooseFolder => 'Choose the library folder';
  @override
  String get openLibraryNoneInDocuments => 'No library here yet: create one.';
  @override
  String get openLibraryChooseParent =>
      'Choose the folder the library will be created in';
  @override
  String get openLibraryUnsupported =>
      'That folder is not supported. Pick a folder on the device storage.';
  @override
  String get indexingTitle => 'Indexing…';
  @override
  String get indexingPartial => 'Still indexing: results may be incomplete.';
  @override
  String indexingCount(int done, int total) => '$done of $total notes';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Your libraries';
  @override
  String get libraryUnreachable => 'Not reachable';
  @override
  String get libraryOpenedToday => 'Opened today';
  @override
  String get libraryOpenedYesterday => 'Opened yesterday';
  @override
  String libraryOpenedDaysAgo(int days) => 'Opened $days days ago';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Opened on ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Open now';
  @override
  String get switchLibraryTitle => 'Switch library';
  @override
  String get libraryForget => 'Forget';
  @override
  String libraryForgetTitle(String name) => 'Forget "$name"?';
  @override
  String get libraryForgetExplained =>
      'It goes off this list. The folder, the notes and the library '
      'settings inside it are left alone, and opening it again brings '
      'it back.';

  @override
  String get libraryForgetOpenExplained =>
      'This one is open now: it closes first and then goes off the list. '
      'The folder, the notes and the library settings inside it are left '
      'alone, and opening it again brings it back.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Grant file access';
  @override
  String get storageAccessNeeded =>
      'Niman cannot read your notes without "All files access". Grant it '
      'to open a library.';
  @override
  String get storageAccessExplained =>
      'Niman reads your notes as ordinary files, so Android needs to '
      'allow it access to all files. Nothing is uploaded, and only the '
      'library folder you pick is read.';
  @override
  String folderAccessDenied(Object error) =>
      'The system did not give access to the folder: $error';
  @override
  String folderPickFailed(Object error) => 'Could not pick a folder: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Library path';
  @override
  String get reindexTitle => 'Re-index now';
  @override
  String get reindexDone => 'Re-index complete';
  @override
  String get reindexFailed => 'Could not re-scan the library';
  @override
  String get closeLibraryTitle => 'Close library';
  @override
  String get exportLogTitle => 'Export debug log';
  @override
  String get exportLogSubtitle =>
      'Save the recorded events to a file you choose';
  @override
  String get exportLogEmpty => 'The debug log buffer is empty';
  @override
  String get quickNoteUnset => 'Not set yet';
  @override
  String exportLogDone(Object target) => 'Debug log exported to $target';
  @override
  String exportLogFailed(Object error) => 'Export failed: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'No whole-word match of "$term" was found';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Replaced $occurrences occurrence(s) of "$term" in $notes note(s)';
  @override
  String replaceSkipped(int skipped) => ' ($skipped open note(s) skipped)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'No exact whole-word match of "$term" '
      '${only == null ? 'was found' : 'found in $only'}';
  @override
  String get replaceScopeWholeLibrary => 'whole library';
  @override
  String replaceScopeNote(String note) => 'in $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'in 1 note' : 'in $count notes';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 note could not be written)'
      : ' ($count notes could not be written)';

  // About (issue #80).
  @override
  String get versionTitle => 'Version';
  @override
  String get changelogTitle => 'Changelog';
  @override
  String get changelogEmpty => 'No changelog entries available';
  @override
  String get changelogProjectsNotice =>
      'Projects are under heavy development: how they work may still change in '
      'future updates.';

  @override
  String changelogWhatsNew(String version) => "What's new in $version";

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'History';
  @override
  String get noteMenuTooltip => 'Note actions';
  @override
  String get historyCurrentVersion => 'Current version';
  @override
  String get historyCurrentSubtitle => 'The note as it is now';
  @override
  String get historyToday => 'Today';
  @override
  String get historyYesterday => 'Yesterday';
  @override
  String get historyReasonSession => 'before editing';
  @override
  String get historyReasonInterval => 'while editing';
  @override
  String get historyReasonRestore => 'before restore';
  @override
  String get historyReasonSync => 'before sync';
  @override
  String get historyReasonReplace => 'before replace';
  @override
  String get historyReasonExternal => 'changed outside Niman';
  @override
  String get historyReasonUnknown => 'recovered';
  @override
  String get historySyncBase => 'sync base';
  @override
  String get historyEmpty =>
      'No versions yet. Niman keeps one when you start editing the note, '
      'then at most one every few minutes while you write.';
  @override
  String historyKept(int kept, int limit) => '$kept of $limit versions kept';
  @override
  String get historyBaseKept => 'The sync base is kept beyond the limit.';
  @override
  String get historyOff =>
      'History is off for this library (Settings, Trash and history).';
  @override
  String get historyKeepAction => 'Keep this version…';
  @override
  String get historyKeepTitle => 'Keep this version as';
  @override
  String historyKeptDone(String name) => 'Kept as "$name"';
  @override
  String get historyReasonKept => 'kept by hand';
  @override
  String get historyKeptRelease => 'Stop keeping';
  @override
  String get historyCompareTooltip => 'Compare two versions';
  @override
  String get historyCompareAction => 'Compare';
  @override
  String get historyComparePick => 'Pick two versions to compare';
  @override
  String get historyCompareVersionsSubtitle =>
      'What changed from the older version to the newer';
  @override
  String get historyLoadFailed => 'Could not read the history';
  @override
  String get historyCompareSubtitle => 'Compared with the current version';
  @override
  String get historyTabChanges => 'Changes';
  @override
  String get historyTabVersion => 'Version';
  @override
  String get historyNoChanges => 'Same text as the current version.';
  @override
  String get historyRestoreAction => 'Restore this version';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Restore the version of $when?';
  @override
  String get historyRestoreConfirmBody =>
      'The current text is kept in the history first, so you can always '
      'go back.';
  @override
  String get historyRestoreConfirm => 'Restore';
  @override
  String historyRestored(String when) => 'Restored the version of $when';
  @override
  String get historyRestoreFailed => 'Could not restore the version';
  @override
  String get actionUndo => 'Undo';
  @override
  String diffLineRange(int start, int end) => 'Lines $start–$end';
  @override
  String diffLineSingle(int line) => 'Line $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 unchanged line' : '$count unchanged lines';
  @override
  String get historyTakeHunk => 'Restore this';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Restore 1 change' : 'Restore $count changes';
  @override
  String get historyRestoreSelectedConfirmBody =>
      "The changes you picked go back to this version's text. The note as it "
      'is now is kept as a version first, so you can undo this.';
  @override
  String get historyNoteChangedReloaded =>
      'The note changed while you were here — the comparison has been '
      'refreshed.';
  @override
  String get historyVersionsTitle => 'Versions to keep';
  @override
  String get historyVersionsSubtitle => 'For each note';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'None' : '$count';
  @override
  String get historyIntervalTitle => 'New version at most every';
  @override
  String get historyIntervalSubtitle =>
      'While you write; starting to edit a note always keeps one';
  @override
  String get historyIntervalOff => 'No versions are being kept';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transcription';
  @override
  String get transcriptionModelTitle => 'Model';
  @override
  String get transcriptionModelNone => 'None';
  @override
  String get transcriptionLanguageTitle => 'Language';
  @override
  String get transcriptionLanguageSubtitle =>
      'The language spoken in your recordings. Naming it is more accurate '
      'than detecting it.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Same as the app ($language)';
  @override
  String get transcriptionLanguageDetect => 'Detect automatically';
  @override
  String get transcriptionModelsTitle => 'Transcription models';
  @override
  String transcriptionModelsUsed(String size) => '$size used';
  @override
  String get transcriptionModelsInstalled => 'Downloaded';
  @override
  String get transcriptionModelsDownloading => 'Downloading';
  @override
  String get transcriptionModelsAvailable => 'Available';
  @override
  String get transcriptionModelsFooter =>
      "Models stay in the app's storage on this device. They are not copied "
      'into the library or synced.';
  @override
  String get transcriptionModelDefault => 'Default';
  @override
  String get transcriptionModelSlow => 'Slow';
  @override
  String get transcriptionModelHintTiny => 'Fastest, least accurate';
  @override
  String get transcriptionModelHintBase => 'Good balance of speed and accuracy';
  @override
  String get transcriptionModelHintSmall => 'More accurate, about 3× slower';
  @override
  String get transcriptionModelHintMedium => 'Very accurate, slow on a phone';
  @override
  String get transcriptionModelHintLarge =>
      'Most accurate, needs a lot of memory';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Delete the $model model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'This frees $size. You can download the model again later.';
  @override
  String get downloadFailed =>
      'Download failed. Check the connection and try again.';
  @override
  String get actionRetry => 'Retry';
  @override
  String get decimalSeparator => '.';
  @override
  String get downloadRetrying => 'Connection lost, trying again…';
  @override
  String downloadPaused(String progress) => 'Paused at $progress';
  @override
  String get actionResume => 'Resume';
  @override
  String get audioTranscribe => 'Transcribe';
  @override
  String get audioTrim => 'Trim';
  @override
  String get audioTrimWavOnly => 'Only WAV clips can be trimmed';
  @override
  String get audioTrimFailed => 'The clip could not be trimmed.';
  @override
  String get audioTrimReplaced => 'Replaced. The old clip is in the trash.';
  @override
  String get audioTranscriptNote => 'Save the transcript as a note';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name already exists. Replace it?';
  @override
  String get audioTranscriptNoteFailed => 'The note could not be saved.';
  @override
  String get audioTranscribeUnsupported => 'Only WAV recordings on this device';
  @override
  String get transcriptionQueued => 'Queued';
  @override
  String get transcriptionPreparing => 'Preparing the audio…';
  @override
  String transcriptionRunning(int percent) => 'Transcribing… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Downloading $model · $percent%';
  @override
  String get transcriptionSaved => 'Transcription added to the description';
  @override
  String get transcriptionNoSpeech => 'No speech recognized in this recording';
  @override
  String get transcriptionFailed => 'Transcription failed';
  @override
  String get transcriptionPickModelTitle => 'Choose a model';
  @override
  String get transcriptionPickModelBody =>
      'Transcription runs on this device and the recording is never uploaded. '
      'The model is downloaded once.';
  @override
  String get transcriptionPickModelAction => 'Download and transcribe';
  @override
  String get transcriptionModelRecommended => 'Recommended';
  @override
  String get transcriptionExistingTitle =>
      'This recording already has a description';
  @override
  String get transcriptionExistingBody =>
      'Put the transcription in its place, or add it below?';
  @override
  String get transcriptionAppend => 'Add below';
  @override
  String get transcriptionReplace => 'Replace';
  @override
  String get settingsSectionSync => 'Sync';
  @override
  String get syncNotConfigured => 'Not set up for this library';
  @override
  String get syncNeverSynced => 'Never synced';
  @override
  String syncLastSynced(String when) => 'Synced $when';
  @override
  String get syncRunning => 'Syncing…';
  @override
  String syncScreenSubtitle(String library) => 'Library $library';
  @override
  String get syncUrlLabel => 'Folder address';
  @override
  String get syncUrlRequired => 'Enter the server address';
  @override
  String get syncUrlHint =>
      'The folder must exist. Copy the address as the server '
      'shows it.';
  @override
  String get syncBackendWebdav => 'WebDAV server';
  @override
  String get syncBackendFolder => 'Local folder';
  @override
  String get syncFolderLabel => 'Folder';
  @override
  String get syncFolderChoose => 'Choose a folder…';
  @override
  String get syncFolderHint =>
      'A folder on this device that another tool keeps in sync — Syncthing, '
      'Dropbox, OneDrive, Google Drive. The library is synced with it as with '
      'a server.';
  @override
  String get syncFolderRequired => 'Choose a folder first';
  @override
  String get syncHttpWarning =>
      'Unencrypted connection: fine over a VPN or on your local '
      'network.';
  @override
  String get syncUserLabel => 'User';
  @override
  String get syncUserHint =>
      'Leave empty if the server asks for no credentials.';
  @override
  String get syncPasswordLabel => 'Password';
  @override
  String get syncPasswordHint =>
      "Kept in this device's keychain, never in the library "
      'files.';
  @override
  String get syncPasswordKeepHint => 'Leave empty to keep the saved password.';
  @override
  String get syncShowPassword => 'Show password';
  @override
  String get syncHidePassword => 'Hide password';
  @override
  String get syncTestAction => 'Test connection';
  @override
  String get syncTesting => 'Testing…';
  @override
  String get syncRetargetWarning =>
      'A new address or user makes the next sync start over as a '
      'first sync.';
  @override
  String get syncTestOk => 'Connection works';
  @override
  String get syncModeFull => 'Full mode';
  @override
  String get syncModeCompatible => 'Compatible mode';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Read, write and delete';
  @override
  String get syncCapEtags => 'File fingerprints (ETags)';
  @override
  String get syncCapNoEtags => 'No file fingerprints (ETags)';
  @override
  String get syncCapNoEtagsDetail =>
      'Compares size and date; downloads again when in doubt';
  @override
  String get syncCapGuarded => 'Protected writes';
  @override
  String get syncCapUnguarded => 'Unprotected writes';
  @override
  String get syncCapUnguardedDetail =>
      'Checks the file on the server right before writing';
  @override
  String get syncCapMove => 'Renames without uploading again';
  @override
  String get syncCapNoMove => 'No renames on the server';
  @override
  String get syncCapNoMoveDetail =>
      'A rename becomes a delete and a new upload';
  @override
  String get syncCompatibleNote =>
      'In compatible mode sync works the same, with a few more '
      'requests.';
  @override
  String get syncTestInvalidUrl => 'Not a valid address';
  @override
  String get syncTestInvalidUrlHint =>
      'Enter an http:// or https:// address, without user or '
      'password in it.';
  @override
  String get syncTestOffline => 'Server not reachable';
  @override
  String get syncTestOfflineHint =>
      'Is the VPN on? A 10.x or 192.168.x address only works '
      'from the same network.';
  @override
  String get syncTestAuth => 'User or password rejected';
  @override
  String get syncTestAuthHint => 'Check them, then test again.';
  @override
  String get syncTestNotFound => 'The folder does not exist';
  @override
  String get syncTestNotFoundHint =>
      'Create it on the server or fix the address.';
  @override
  String get syncTestUnsupported => 'Not a WebDAV folder';
  @override
  String get syncTestUnsupportedHint =>
      'The server answers, but not as WebDAV.';
  @override
  String get syncTestFailed => 'The test did not work';
  @override
  String get syncSaveFailed =>
      'The settings were not saved: the password could not be stored here.';
  @override
  String get syncTestCertificate => 'The certificate is not trusted';
  @override
  String get syncTestCertificateHint =>
      'The certificate cannot be verified. Trust it only if its fingerprint '
      'matches the one the server shows.';
  @override
  String get syncCertTrustTitle => 'Trust this certificate?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'The certificate for $host cannot be verified.\n\n'
      'SHA-256 fingerprint:\n$fingerprint\n\n'
      'Trust it only if this is the certificate you expect. Niman accepts '
      'this one certificate for this destination and no other.';
  @override
  String get syncCertTrustAction => 'Trust this certificate';
  @override
  String get syncCertTrustedTitle => 'Certificate trusted';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Forget this certificate?';
  @override
  String get syncCertForgetBody =>
      'This destination is tested against the device certificate store '
      'again, and a self-signed certificate will have to be confirmed once '
      'more. Nothing else changes.';
  @override
  String get syncCertForgetAction => 'Forget';
  @override
  String get syncNowAction => 'Sync now';
  @override
  String get syncSectionServer => 'Server';
  @override
  String get syncServerRow => 'Address, user and password';
  @override
  String get syncRetestTitle => 'Test the server again';
  @override
  String syncProbedAgo(String when) => 'Last test $when';
  @override
  String get syncDisconnectTitle => 'Disconnect this library';
  @override
  String get syncDisconnectSubtitle => 'Files stay here and on the server';
  @override
  String get syncDisconnectConfirmTitle => 'Disconnect sync?';
  @override
  String get syncDisconnectConfirmBody =>
      'This library stops syncing on this device. No file is '
      'deleted, here or on the server. If you connect it again, '
      'the first sync starts over.';
  @override
  String get syncDisconnectConfirm => 'Disconnect';
  @override
  String get syncFirstTitle => 'First sync';
  @override
  String get syncFirstIntro =>
      'I compared the library with the folder on the server:';
  @override
  String get syncFirstUpload => 'To upload';
  @override
  String get syncFirstDownload => 'To download';
  @override
  String get syncFirstBoth => 'On both sides';
  @override
  String get syncFirstBothHint =>
      'Identical: no transfer. Different: to resolve';
  @override
  String get syncFirstNoDelete =>
      'The first sync deletes nothing, here or on the server.';
  @override
  String get syncStartAction => 'Start';
  @override
  String syncMassTrashTitle(int count) => 'Move $count files to the trash?';
  @override
  String syncMassTrashBody(int count, int total) =>
      '$count of the $total synced files are missing on the '
      'server. That usually means a wrong address, an unmounted '
      'NAS disk or a folder emptied by mistake.';
  @override
  String get syncMassTrashHint =>
      'If you really deleted them on another device, confirm: '
      'here they go to the trash.';
  @override
  String get syncMassTrashConfirm => 'Move to trash';
  @override
  String syncMassDeleteTitle(int count) =>
      'Delete $count files from the server?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      '$count of the $total synced files are missing here. If '
      'you did not delete them, cancel and check the library '
      'folder.';
  @override
  String get syncMassDeleteConfirm => 'Delete from server';
  @override
  String get syncStageConnecting => 'Connecting to the server…';
  @override
  String get syncStageComparing => 'Comparing with the server…';
  @override
  String syncStageApplying(int done, int total) => 'Syncing · $done of $total';
  @override
  String get syncStatusWarnings => 'Synced with warnings';
  @override
  String syncConflictsHeader(int count) =>
      'Changed here and on the server · $count';
  @override
  String get syncConflictHint => 'Neither version was touched';
  @override
  String get syncResolveAction => 'Resolve';
  @override
  String syncFailuresHeader(int count) => 'Not synced · $count';
  @override
  String get syncFailuresHint => 'Tried again at the next sync';
  @override
  String get syncAbortAuth => 'Password rejected by the server';
  @override
  String get syncAbortMissingPassword => 'No password saved';
  @override
  String get syncAbortOffline => 'Server not reachable';
  @override
  String get syncAbortRemoteMissing => 'The folder on the server is gone';
  @override
  String get syncAbortUnsupported => 'The server no longer works as WebDAV';
  @override
  String get syncAbortFailed => 'Sync did not work';
  @override
  String get syncAbortNotConfirmed => 'Sync cancelled';
  @override
  String get syncAbortNothingTouched =>
      'No file was touched. Your changes stay here until the '
      'next successful sync.';
  @override
  String syncLastSuccess(String when) => 'Last successful sync $when';
  @override
  String get syncNoSuccessYet => 'No successful sync yet';
  @override
  String get syncUpdatePasswordAction => 'Update password';
  @override
  String get syncRetryAction => 'Try again';
  @override
  String get syncOpenSettingsAction => 'Settings';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Synced · 1 file deleted elsewhere is in the trash'
      : 'Synced · $count files deleted elsewhere are in the trash';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Synced · 1 conflict to resolve'
      : 'Synced · $count conflicts to resolve';
  @override
  String get syncShowAction => 'Show';
  @override
  String get syncConflictTitle => 'Resolve conflict';
  @override
  String get syncConflictBinary =>
      'Not a text file: choose which copy to keep.';
  @override
  String get syncConflictKeepNote =>
      'The copy you do not keep stays in the note history.';
  @override
  String get syncKeepLocal => "Keep this device's";
  @override
  String get syncKeepRemote => "Keep the server's";
  @override
  String get syncConflictLoadFailed => 'Could not read both versions';
  @override
  String get syncResolveFailed => 'Could not resolve the conflict';
  @override
  String get syncResolved => 'Conflict resolved';
  @override
  String get syncConflictMoved =>
      'One side changed meanwhile, so the conflict was read again: choose '
      'again.';
  @override
  String get syncSectionWhen => 'When to sync';
  @override
  String get syncAutoTitle => 'Automatically';
  @override
  String get syncAutoSubtitle => 'After edits, on opening and at intervals';
  @override
  String get syncIntervalTitle => 'Check the server every';
  @override
  String get syncIntervalSubtitle => 'Only while the app is open';
  @override
  String get syncIntervalDialogBody =>
      'To see changes made on other devices while the app is open. '
      'With “Never”, only after edits and on opening.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minute' : '$count minutes';
  @override
  String get syncIntervalNever => 'Never';
  @override
  String get syncWifiOnlyTitle => 'Wi-Fi only';
  @override
  String get syncWifiOnlySubtitle => 'On mobile data, sync only by hand';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 change waiting' : '$count changes waiting';
  @override
  String syncRetryIn(String wait) => 'retrying in $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Waiting for Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Waiting for a connection';
  @override
  String get syncMobileDataHint => '“Sync now” still uses mobile data.';
  @override
  String get syncQueueKeptHint =>
      'Changes stay here, even if you close the app, and go out by '
      'themselves when the server answers.';
  @override
  String get syncAutoPaused => 'Automatic sync paused';
  @override
  String get syncPausedAuthHint =>
      'It resumes when you update the password or sync by hand.';
  @override
  String get syncPausedServerHint =>
      'It resumes when you fix the address or sync by hand.';
  @override
  String get syncPausedConfirmHint =>
      '“Sync now” shows what would be removed and asks first.';
  @override
  String get syncNeedsConfirmation => 'Waiting for your confirmation';
  @override
  String get syncMergeIntro =>
      'Edits that do not overlap are already merged; choose what to keep '
      'where they do.';
  @override
  String get syncMergeClean =>
      'The two versions merge on their own: nothing overlaps.';
  @override
  String get syncMergeNoBase =>
      'No shared version to merge on: every place the two copies differ is '
      'yours to choose.';
  @override
  String syncMergeOverlap(int index, int total) => 'Overlap $index of $total';
  @override
  String get syncMergeFromLocal => 'From this device';
  @override
  String get syncMergeFromRemote => 'From the server';
  @override
  String get syncMergeRemovedLines => 'Lines removed';
  @override
  String get syncMergeAbsentLines => 'Not in this copy';
  @override
  String get syncMergeKeepLocal => 'Mine';
  @override
  String get syncMergeKeepRemote => 'Theirs';
  @override
  String get syncMergeKeepBoth => 'Both';
  @override
  String get syncMergeSave => 'Save the merge';
  @override
  String get syncMergeKeepWhole => 'Or keep one whole copy';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Skip';
  @override
  String get welcomeNext => 'Next';
  @override
  String get welcomeBack => 'Back';
  @override
  String get welcomeStart => 'Start writing';
  @override
  String get welcomeClose => 'Close';
  @override
  String get welcomeNotesTitle => 'Your notes are files';
  @override
  String get welcomeNotesBody =>
      'One note is one .md file, in folders you choose. No account and '
      'no format of ours: they stay yours without Niman too, and sync '
      'with your own server.';
  @override
  String get welcomeModesTitle => 'Write the way you like';
  @override
  String get welcomeModesBody =>
      'See the note formatted as you write it, or write its Markdown. '
      'Type [[ to link another note; formulas and diagrams draw '
      'themselves.';
  @override
  String get welcomeKindsTitle => 'A note can be more';
  @override
  String get welcomeKindsBody =>
      'A shopping list, a board, a deck of cards, a presentation. The '
      'way you see it changes: the file stays a note.';
  @override
  String get welcomeWorkTitle => 'Take on something big';
  @override
  String get welcomeWorkBody =>
      'A project holds together a novel, a course, a thesis or a piece '
      'of software. On a whiteboard you lay out notes and pictures and '
      'join them with arrows.';
  @override
  String get welcomeReadTitle => 'Read and study';
  @override
  String get welcomeReadBody =>
      'PDFs, books and comics open where you left them. What you '
      'highlight goes into a note, and can become cards to review.';
  @override
  String get welcomeDaysTitle => 'Keep track of your days';
  @override
  String get welcomeDaysBody =>
      'Tasks with due dates and reminders, a note a day in the journal, '
      'events on the calendar. Home gathers what you need today.';
  @override
  String get welcomeQuestionTitle => 'Have you written Markdown before?';
  @override
  String get welcomeQuestionNote =>
      'This only sets how the app starts. You can turn any editor '
      'on or off in Settings → Editor at any time.';
  @override
  String get welcomeAnswerNone => 'Never';
  @override
  String get welcomeAnswerNoneHint =>
      'The live editor, and the Markdown source is not offered '
      'until you turn it on.';
  @override
  String get welcomeAnswerSome => 'A little';
  @override
  String get welcomeAnswerSomeHint =>
      'The live editor opens notes; the Markdown source is one '
      'switch away.';
  @override
  String get welcomeAnswerFluent => 'All the time';
  @override
  String get welcomeAnswerFluentHint =>
      'The Markdown source, as the app comes.';
  @override
  String get welcomeTourOffer => 'Show me around the app';
  @override
  String get welcomeTourOfferNote =>
      'The tour starts once your first library is open, and points '
      'at the real controls.';
  @override
  String get welcomeDeckCommand => 'What Niman can do';
  @override
  String get welcomeTourCommand => 'Take the tour';
  @override
  String get tourDone => 'Done';
  @override
  String get tourOfferTitle => 'Show you around?';
  @override
  String get tourOfferBody =>
      'A few steps through the app, pointing at the real controls. '
      'You can stop at any step and pick it up later from the '
      'command palette.';
  @override
  String get tourOfferYes => 'Show me';
  @override
  String get tourOfferNo => 'Not now';
  @override
  String get tourTreeTitle => 'Your library';
  @override
  String get tourTreeBody =>
      'This is the folder you chose, folder by folder. Anything you '
      'do to a file outside Niman shows up here the moment it '
      'lands.';
  @override
  String get tourCreateTitle => 'Make a note';
  @override
  String get tourCreateBody =>
      'Notes, list notes, voice notes, templates, folders and the quick '
      'note all start here.';
  @override
  String get tourNoteTitle => 'One note at a time';
  @override
  String get tourNoteBody =>
      'The note on screen; the ones you opened stay in tabs above '
      'it, and a second pane can open beside it on a wide window.';
  @override
  String get tourModesTitle => 'Three ways to write';
  @override
  String get tourModesBody =>
      'Write the Markdown source, write it as it reads, or read it '
      '— this switch is per note, and the library setting decides '
      'what opens.';
  @override
  String get tourToolbarTitle => 'The toolbar';
  @override
  String get tourToolbarBody =>
      'Formatting on the line you are in, and the same actions on '
      'right-click. Every construct Niman reads is in the '
      'cheatsheet.';
  @override
  String get tourCheatsheetTitle => 'Every construct, written beside it';
  @override
  String get tourCheatsheetBody =>
      'This is the cheatsheet. Each example can be copied, and '
      'Insert puts it in the note you have open.';
  @override
  String get tourCheatsheetOpen => 'Open it';
  @override
  String get tourDockTitle => 'Outline, tags, history';
  @override
  String get tourDockBody =>
      'The outline of the note, its tags and its past versions, '
      'beside it. On a phone the note menu opens the same three.';
  @override
  String get tourLibraryTitle => 'The library menu';
  @override
  String get tourLibraryBody =>
      'Your library is named at the head of the rail. Its menu opens '
      'another library, shows the sync, imports a folder and closes this '
      'one.';
  @override
  String get tourPlacesBody =>
      'Home, Notes, Todo, Journal, Books, Study, Projects and '
      'Statistics, each with its name. A right click on one opens its '
      'menu: show it beside your notes, or hide it from the rail.';
  @override
  String get tourBarBody =>
      'The four places you use most; Settings → Navigation chooses them. '
      'The others are under More.';
  @override
  String get tourColumnTitle => 'A column for each place';
  @override
  String get tourColumnBody =>
      'Beside the notes, each place has its own column: the tree of '
      'Notes, the views of Todo, the month of the Journal, the shelves of '
      'Books, the decks of Study. Pressing the place you are on shows or '
      'hides it.';
  @override
  String get tourSearchBody =>
      'Notes, tasks, commands and settings in one search: type to jump to '
      'one, or to run it.';
  @override
  String get tourCreatePhoneBody =>
      "The + opens the New sheet: a note, a task, an event, today's "
      'journal entry and the rest. Held down, it makes what the place is '
      'for.';
  @override
  String get tourMoreBody =>
      'The places the bar leaves out, then the library — switch, sync, '
      'import, trash — and Settings.';
  @override
  String get tourNotePhoneBody =>
      'The note on screen. The notes you opened stay open: the count in '
      'its bar opens the list of them.';
  @override
  String welcomePageOf(int page, int of) => '$page of $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Tick nested checkboxes';
  @override
  String get cascadeChecklistSubtitle =>
      'Ticking a checkbox ticks every one nested under it. Clearing '
      'it leaves them as they are.';
  @override
  String get linkPreviewTitle => 'Preview links';
  @override
  String get linkPreviewSubtitle =>
      'Hover a link in the read view, or hold Ctrl (⌘ on a Mac) over one in '
      'the editor, to see the note it points at in a small card. On a touch '
      'screen, press and hold a link in the read view.';
  @override
  String get linkPreviewOpen => 'Open';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Rebuild index';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Did you mean $fix?';
  @override
  String get templateHintNoFix =>
      'No fix offered — the text is left as written.';
  @override
  String get templateHintFixAction => 'Fix';
  @override
  String get templateHintDismissAction => 'Dismiss';
  @override
  String templateProblems(int count) => count == 1
      ? '1 problem in this template'
      : '$count problems in this template';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Headings in $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blocks in $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Headings across the library';
  @override
  String get wikilinkBlocksEverywhere => 'Blocks across the library';
  @override
  String wikilinkPlacesIn(String named) => 'Places in $named';
  @override
  String get wikilinkThisNote => 'this note';
  @override
  String wikilinkNoMatchHeading(String query) => 'No heading matches “$query”.';
  @override
  String wikilinkNoMatchBlock(String query) => 'No block matches “$query”.';
  @override
  String wikilinkNoMatchNote(String query) => 'No note matches “$query”.';
  @override
  String wikilinkNoMatchFile(String query) => 'No file matches “$query”.';
  @override
  String get wikilinkNoHeading => 'this note has no heading with that name';
  @override
  String get wikilinkNoBlock => 'this note has no block with that id';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'no note in the library has a heading like that';
  @override
  String get wikilinkNoBlockAnywhere =>
      'no note in the library has a block with that id';
  @override
  String get wikilinkNoNote => 'nothing in the library has that name or alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'A page is picked, not named from a list: type its number.';
  @override
  String get wikilinkFooterMove => 'move';
  @override
  String get wikilinkFooterOr => 'or';
  @override
  String get wikilinkFooterInsert => 'insert';
  @override
  String get wikilinkFooterClose => 'close';
  @override
  String get suggesterPageHint => 'type a number';
  @override
  String get suggesterChapterHint => 'name a file in the book';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'unclosed opening braces: nothing closes this placeholder';
  @override
  String get templateProblemEmptyPlaceholder =>
      'empty placeholder: there is no name between the braces';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'unknown placeholder “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” has no label: it asks nothing, and the placeholder is left '
      'standing';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” has no name: it counts nothing, and the placeholder is left '
      'standing';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” takes no filters: the caret is not placed, and the placeholder '
      'is left standing';
  @override
  String get templateProblemUnclosedQuote =>
      'unclosed quote in the date format: everything after it is read as '
      'ordinary text';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'unknown date token “$token”';
  @override
  String get templateProblemEmptyFilter =>
      'empty filter: there is no name after the “|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” moves a date: only $formats take a move, and only before any '
      'other filter';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” is not a date move: a move is a count and a unit, like “+7d” '
      'or “-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” snaps to $units, not “$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” needs a number for its width, and “$argument” is not one';
  @override
  String templateProblemUnknownFilter(String name) => 'unknown filter “$name”';
  @override
  String get diagramTitle => 'Diagram';

  @override
  String get fullScreen => 'Full screen';
  @override
  String get commandInsertDiagram => 'Insert diagram…';

  @override
  String get toolbarDiagram => 'Diagram';

  @override
  String diagramAllKinds(int count) => 'All $count kinds';

  @override
  String get diagramCommonKinds => 'Common kinds';

  @override
  String diagramOpensBuilder(String kind) => '$kind, opens the builder';

  @override
  String diagramInsertsStarter(String kind) => '$kind, inserts a starter';

  @override
  String get diagramKindFlowchart => 'Flowchart';

  @override
  String get diagramHintFlowchart => 'Steps and choices';

  @override
  String get diagramKindSequence => 'Sequence';

  @override
  String get diagramHintSequence => 'Messages in turn';

  @override
  String get diagramKindPie => 'Pie';

  @override
  String get diagramHintPie => 'Shares of a whole';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Tasks on dates';

  @override
  String get diagramKindMindMap => 'Mind map';

  @override
  String get diagramHintMindMap => 'Ideas round a root';

  @override
  String get diagramKindTimeline => 'Timeline';

  @override
  String get diagramHintTimeline => 'Events in order';

  @override
  String get diagramKindClass => 'Class';

  @override
  String get diagramHintClass => 'Types and relations';

  @override
  String get diagramKindState => 'State';

  @override
  String get diagramHintState => 'States and moves';

  @override
  String get diagramKindEr => 'Entity-relationship';

  @override
  String get diagramHintEr => 'Entities and relations';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'People and systems';

  @override
  String get diagramKindRequirement => 'Requirements';

  @override
  String get diagramHintRequirement => 'Needs and what meets them';

  @override
  String get diagramKindJourney => 'User journey';

  @override
  String get diagramHintJourney => 'How a task went';

  @override
  String get diagramKindGitGraph => 'Git graph';

  @override
  String get diagramHintGitGraph => 'Branches and commits';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Cards in columns';

  @override
  String get diagramKindQuadrant => 'Quadrant';

  @override
  String get diagramHintQuadrant => 'Points on two axes';

  @override
  String get diagramKindXyChart => 'XY chart';

  @override
  String get diagramHintXyChart => 'Bars and lines';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Flows between nodes';

  @override
  String get diagramKindBlock => 'Block';

  @override
  String get diagramHintBlock => 'Blocks on a grid';

  @override
  String get diagramKindPacket => 'Packet';

  @override
  String get diagramHintPacket => 'Fields by their bits';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Curves over axes';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'A tree as areas';

  @override
  String get diagramKindArchitecture => 'Architecture';

  @override
  String get diagramHintArchitecture => 'Services and links';

  @override
  String get commandExpandSelection => 'Expand selection';

  @override
  String get commandShrinkSelection => 'Shrink selection';

  @override
  String get commandGoToHeading => 'Go to heading';

  @override
  String get commandGoToLine => 'Go to line';

  @override
  String get commandNextHeading => 'Next heading';

  @override
  String get commandPreviousHeading => 'Previous heading';

  @override
  String get commandToggleFold => 'Toggle fold';

  @override
  String get commandFoldAll => 'Fold all';

  @override
  String get commandUnfoldAll => 'Unfold all';

  @override
  String goToLineHint(int line, int lines) =>
      'Line $line of $lines. Type a line number, or line:column.';

  @override
  String get commandInsertTemplate => 'Insert template';
  @override
  String get commandInsertColumns => 'Insert columns';

  @override
  String get commandInsertEisenhower => 'Insert Eisenhower matrix';

  @override
  String get eisenhowerMatrix => 'Eisenhower matrix';

  @override
  String get commandInsertMindMap => 'Insert mind map';

  @override
  String get commandConvertListToMindMap => 'Convert list to mind map';
  @override
  String get commandMoveLineUp => 'Move line up';
  @override
  String get commandMoveLineDown => 'Move line down';
  @override
  String get commandDuplicateLineUp => 'Duplicate line up';
  @override
  String get commandDuplicateLineDown => 'Duplicate line down';
  @override
  String get commandDeleteLine => 'Delete line';
  @override
  String get commandInsertLineBelow => 'Insert line below';
  @override
  String get commandInsertLineAbove => 'Insert line above';
  @override
  String get commandSelectLine => 'Select line';

  @override
  String get commandFormatTable => 'Format table';
  @override
  String get commandGoToMatchingBracket => 'Go to matching bracket';
  @override
  String get commandToggleComment => 'Toggle comment';
  @override
  String get commandJoinLines => 'Join lines';
  @override
  String get commandUpperCase => 'Transform to upper case';
  @override
  String get commandLowerCase => 'Transform to lower case';
  @override
  String get commandTitleCase => 'Transform to title case';
  @override
  String get commandSortLinesAscending => 'Sort lines ascending';
  @override
  String get commandSortLinesDescending => 'Sort lines descending';
  @override
  String get toolMindMapSubtitle =>
      'Replace the list at the cursor with a mind map';

  @override
  String get toolMindMapNeedsList => 'The cursor is not in a list';

  @override
  String get toolEisenhowerSubtitle => 'A grid of urgent and important tasks';

  @override
  String get eisenhowerUrgent => 'Urgent';

  @override
  String get eisenhowerNotUrgent => 'Not urgent';

  @override
  String get eisenhowerImportant => 'Important';

  @override
  String get eisenhowerNotImportant => 'Not important';

  @override
  String get toolNeedsEditor => 'The note is not open in the editor';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Text recognition';

  @override
  String get ocrIntro =>
      'Reads the text of scanned PDFs and images into a note next '
      'to them. It runs on this device: the engine and each '
      'language are downloaded once, when first needed.';

  @override
  String get ocrEngineTitle => 'Engine';

  @override
  String get ocrEngineSystem => 'System library';

  @override
  String get ocrEngineBundled => 'Included in the app';

  @override
  String get ocrEngineUnavailable => 'No engine for this device';

  @override
  String get ocrEngineDeleteTitle => 'Delete the engine?';

  @override
  String get ocrQualityTitle => 'Quality';

  @override
  String get ocrQualityFast => 'Fast';

  @override
  String get ocrQualityBest => 'Best';

  @override
  String get ocrQualityHint =>
      'Fast: 1–4 MB per language, quick on any device. Best: 10–15 '
      'MB per language, better on hard scans, two or three times '
      'slower. Each quality keeps its own languages.';

  @override
  String get ocrLanguageTitle => 'Default language';

  @override
  String get ocrAlsoTitle => 'Second language';

  @override
  String get ocrAlsoSubtitle => 'For pages that mix two languages';

  @override
  String get ocrAlsoNone => 'None';

  @override
  String ocrOnDevice(String size) => 'On this device · $size';

  @override
  String get ocrOtherLanguages => 'Other languages';

  @override
  String ocrSearchLanguages(int count) => 'Search $count languages';

  @override
  String get ocrLanguageDefault => 'Default';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Delete $language?';

  @override
  String ocrDeleteBody(String size) =>
      'This frees $size. It is downloaded again when text '
      'recognition needs it.';

  @override
  String get ocrRecognizeAction => 'Recognize text';

  @override
  String get ocrPagesTitle => 'Pages';

  @override
  String ocrPagesAll(int count) => 'All $count';

  @override
  String ocrPagesThis(int page) => 'This page ($page)';

  @override
  String get ocrPagesFrom => 'From';

  @override
  String get ocrPagesTo => 'to';

  @override
  String get ocrSavedAs => 'Saved as';

  @override
  String get ocrSavedAsHint =>
      'A note next to the file, one section per page. Search finds '
      'it like any note.';

  @override
  String get ocrPdfHasText =>
      'This PDF already has text in it: it may not need recognizing.';

  @override
  String ocrNeedsDownload(String size) => 'First, a download of $size';

  @override
  String get ocrNeedsDownloadHint => 'Once only: then it works offline.';

  @override
  String get ocrDownloadAndRecognize => 'Download and recognize';

  @override
  String ocrRecognizing(int page, int total) =>
      'Recognizing p. $page of $total';

  @override
  String get ocrPreparing => 'Downloading what recognition needs…';

  @override
  String ocrRecognized(int words) => 'Text recognized · $words words';

  @override
  String get ocrOpenText => 'Open text';

  @override
  String get ocrFailed => 'Text recognition failed';

  @override
  String get commandNeedOcrFile => 'Needs a PDF or a picture on screen';

  @override
  String get ocrTextTitle => 'Text';

  @override
  String get ocrScanTitle => 'Scan';

  @override
  String get ocrOpenAsNote => 'Open as a note';

  @override
  String get ocrShowText => 'Show the text';

  @override
  String get ocrHideText => 'Hide the text';

  @override
  String get ocrCopyText => 'Copy';
  @override
  String get ocrAreaTitle => 'Recognized text';
  @override
  String get ocrAreaAction => 'Text of an area';
  @override
  String get ocrAreaNothing => 'No text found.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'p. $page: $lines lines lost their place on the scan. '
      'Annotations there attach to the whole page.';

  @override
  String ocrRecognizeAgain(int page) => 'Recognize p. $page again';

  @override
  String get captureWebPage => 'Capture web page';

  @override
  String get capturePageField => 'Page';

  @override
  String get captureFromClipboard => 'Taken from the clipboard.';

  @override
  String get captureInvalidUrl =>
      'A web address starts with http:// or https://.';

  @override
  String get captureRead => 'Read';

  @override
  String get captureDownloading => 'Downloading…';

  @override
  String captureDownloaded(String size) => 'Downloaded · $size';

  @override
  String captureFewWords(int words) => 'Only $words words found';

  @override
  String get captureRunningBrowser => 'Running the page in a browser…';

  @override
  String get captureBrowserPrivacy =>
      'The browser runs hidden, with a profile of its own that is deleted '
      'afterwards: your browser and its sign-ins are not touched.';

  @override
  String get captureReadInBrowser => 'Read after running the page in a browser';

  @override
  String get captureNoArticle =>
      'No article found: the note keeps the title, the description and the '
      'link.';

  @override
  String get captureTitleField => 'Title';

  @override
  String get captureFolderField => 'Folder';

  @override
  String get captureAddTag => 'Add a tag';

  @override
  String get capturePreview => 'Preview';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words words · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Download the $count images to $folder/';

  @override
  String get captureRemoved => 'Removed';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts scripts and $styles styles';

  @override
  String get captureRemovedMenu => 'The navigation menu';

  @override
  String get captureRemovedBanner => 'A cookie banner';

  @override
  String captureRemovedAround(int words) =>
      'The rest of the page · $words words';

  @override
  String get captureSaveNote => 'Save note';

  @override
  String get captureSaving => 'Saving…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman could not read this page: it shows its text only after a '
      'sign-in or a script it could not run. [Open the link](<$url>) to read '
      'it.';

  @override
  String get captureFailScheme => 'Only http and https pages can be captured.';

  @override
  String get captureFailRedirects => 'The page redirects too many times.';

  @override
  String get captureFailTimeout => 'The page did not answer in time.';

  @override
  String get captureFailTooLarge => 'The page is larger than 10 MB.';

  @override
  String get captureFailNotHtml =>
      'This is not a web page: a file, a PDF or a picture.';

  @override
  String captureFailStatus(String code) =>
      'The site answered with an error ($code).';

  @override
  String get captureFailNetwork =>
      'The page could not be reached: check the connection.';

  @override
  String get captureDropHint => 'Drop to capture this page';

  @override
  String get captureDropDetail => 'The capture dialog opens with it.';

  @override
  String get captureSaveToNiman => 'Save to Niman';

  @override
  String get captureBackgroundHint =>
      'You go back to the browser; a notification says when the note is ready.';

  @override
  String get captureAppendToNote => 'Append to note';

  @override
  String get captureAppend => 'Append';

  @override
  String captureReadingHost(String host) => 'Reading $host…';

  @override
  String captureSavedTitle(String title) => 'Saved: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words words · $images images';

  @override
  String get captureSavedUnreadable => 'Saved without the article';

  @override
  String captureUnreadableBody(String host) =>
      '$host could not be read: title, description and link kept';

  @override
  String captureQuoteAdded(String note) => 'Quote added to $note';

  @override
  String captureQuoteFrom(String title) => 'from $title';

  @override
  String captureFailedTitle(String host) => 'Could not capture $host';

  @override
  String get captureShowFolder => 'Show folder';

  @override
  String get captureOpen => 'Open';

  @override
  String get captureQuote => 'Quote';

  @override
  String captureNewNoteIn(String folder) => 'New note in $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Download its images to $folder/';

  @override
  String get highlightAction => 'Highlight';

  @override
  String get highlightMark => 'Highlight';
  @override
  String get gatherHighlightsAction => 'Gather highlights';
  @override
  String get gatherHighlightsEmpty => 'Nothing highlighted or annotated yet.';
  @override
  String get gatherHighlightsKeep => 'Keep in the annotation note';
  @override
  String get gatherHighlightsKept => 'Kept in the annotation note.';
  @override
  String get gatherHighlightsHeading => 'Highlights';

  @override
  String get highlightRemove => 'Remove highlight';

  @override
  String get highlightFailed => 'The highlight could not be saved';

  @override
  String get highlightYellow => 'Yellow';

  @override
  String get highlightGreen => 'Green';

  @override
  String get highlightBlue => 'Blue';

  @override
  String get highlightPink => 'Pink';

  @override
  String get selectionListen => 'Listen';

  @override
  String get highlightInYellow => 'Highlight in yellow';

  @override
  String get highlightInGreen => 'Highlight in green';

  @override
  String get highlightInBlue => 'Highlight in blue';

  @override
  String get highlightInPink => 'Highlight in pink';

  @override
  String get otherApps => 'Other apps';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Translators, assistants, search: 1 app'
      : 'Translators, assistants, search: $count apps';

  @override
  String get otherAppsPinned => 'Pinned';

  @override
  String get otherAppsAll => 'All';

  @override
  String get otherAppsPinHint =>
      'The pin puts an app on the first sheet, above “Other apps”.';

  @override
  String otherAppsFailed(String app) => '$app could not take the text';

  @override
  String get otherAppsBack => 'Back to More';

  @override
  String get highlightCopy => 'Copy';

  @override
  String get pasteAsMarkdown => 'Paste as Markdown';

  @override
  String get pastedAsTable => 'Pasted as a table';

  @override
  String get pastedAsLink => 'Pasted as a link';

  @override
  String get pasteAsText => 'Paste as text';

  @override
  String attachFailed(String name) => "Couldn't attach $name";

  @override
  String get pastedAsMarkdown => 'Pasted as Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Pasted as Markdown · with the link to $host';

  @override
  String get settingsAreaNavigation => 'Navigation';

  @override
  String get navigationIntro =>
      'Drag a place where you want it; a hidden one stays in the command '
      'palette. On a computer the column on the left shows all but the hidden '
      'ones, in this order.';

  @override
  String get navigationScopeLibrary => 'This library';

  @override
  String get navigationScopeDevice => 'Only on this device';

  @override
  String get tabMore => 'More';
  @override
  String get navigationPhoneBar => 'Phone bar';
  @override
  String get navigationSectionBar => 'In the bar';
  @override
  String get navigationSectionMore => 'Under More';
  @override
  String get navigationSectionHidden => 'Hidden';
  @override
  String get navigationNothingHidden => 'Nothing is hidden';
  @override
  String get navigationMoveToBar => 'Move to the bar';
  @override
  String get navigationMoveUnderMore => 'Move under More';
  @override
  String get navigationBarFull =>
      'The bar holds four places: take one out first';
  @override
  String get navigationLastInBar => 'One place stays in the bar';
  @override
  String navigationNotInBar(String place) => '$place cannot stand in the bar';
  @override
  String backToPlace(String place) => 'back to $place';
  @override
  String get morePlaces => 'Places';
  @override
  String get moreImportConvert => 'Import and convert';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 conflict' : '$count conflicts';
  @override
  String get navigationAlwaysShown => 'Always shown';
  @override
  String get featuresTitle => 'Features';
  @override
  String get featureOffInFeatures => 'Off in Features';
  @override
  String get featureOffInLibrary => 'Off in this library';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature is off in this library';
  @override
  String get featureNameSearch => 'Search';
  @override
  String get featureNameQuickNote => 'Quick note';
  @override
  String get featureNameTemplates => 'Templates';
  @override
  String get featureNameCapture => 'Web capture';
  @override
  String get featureNameTodo => 'Todo and reminders';
  @override
  String get featureNameJournal => 'Journal';
  @override
  String get featureNameCalendar => 'Calendar';
  @override
  String get featureNameLists => 'Lists';
  @override
  String get featureNameShopping => 'Shopping lists';
  @override
  String get featureNameAudio => 'Audio notes';
  @override
  String get featureNameTranscription => 'Transcription';
  @override
  String get featureNameSlides => 'Slides';
  @override
  String get featureNameFlashcards => 'Flashcards and Study';
  @override
  String get featureNameReaders => 'PDF, EPUB and comic readers';
  @override
  String get featureNameAnnotations => 'Annotations';
  @override
  String get featureNameOcr => 'Text recognition';
  @override
  String get featureNameHome => 'Home';
  @override
  String get featureNameWidgets => 'Home-screen widgets';
  @override
  String get featuresDescription =>
      'What this library uses. Turning something off deletes nothing from '
      'your files.';
  @override
  String get featuresPresetLabel => 'Preset';
  @override
  String get featurePresetEverything => 'Everything';
  @override
  String get featurePresetWriting => 'Writing';
  @override
  String get featurePresetNotesOnly => 'Notes only';
  @override
  String get featurePresetTasks => 'Tasks & journal';
  @override
  String get featurePresetCustom => 'Custom';
  @override
  String get featurePresetEverythingHint => 'the whole app';
  @override
  String get featurePresetWritingHint => 'notes, search, templates, readers';
  @override
  String get featurePresetNotesOnlyHint => 'notes, search, links';
  @override
  String get featurePresetTasksHint => 'todo, journal, calendar, Home';
  @override
  String get featuresSectionFinding => 'Finding and writing';
  @override
  String get featuresSectionPlanning => 'Planning';
  @override
  String get featuresSectionKinds => 'Note kinds';
  @override
  String get featuresSectionReading => 'Reading';
  @override
  String get featuresSectionAround => 'Around the app';
  @override
  String featureNeeds(String feature) => 'Needs $feature';
  @override
  String get featureAboutSearch => 'Finds words in all your notes';
  @override
  String get featureAboutQuickNote => 'One note always at hand';
  @override
  String get featureAboutTemplates => 'New notes that start already filled in';
  @override
  String get featureAboutCapture => 'Saves web pages and quotes as notes';
  @override
  String get featureAboutTodo => 'Things to do in todo.txt, with reminders';
  @override
  String get featureAboutJournal => 'One note a day';
  @override
  String get featureAboutCalendar => 'Events in calendar.txt, with reminders';
  @override
  String get featureAboutLists => 'Notes with items to tick off';
  @override
  String get featureAboutShopping => 'What to buy, and how much of it';
  @override
  String get featureAboutAudio => 'Voice recordings kept in a note';
  @override
  String get featureAboutTranscription => 'Turns voice recordings into text';
  @override
  String get featureAboutSlides => 'Notes shown as a presentation';
  @override
  String get featureAboutFlashcards =>
      'Question and answer cards, to learn by heart';
  @override
  String get featureAboutKanban =>
      'Cards that move from column to column as the work goes on';
  @override
  String get featureAboutReaders => 'Opens PDFs, books and comics in Niman';
  @override
  String get featureAboutAnnotations =>
      'Highlights and comments on what you read';
  @override
  String get featureAboutCatalogs =>
      'Finds and downloads books from online catalogs';
  @override
  String get featureAboutOcr => 'Reads the text in pictures and scans';
  @override
  String get featureAboutHome => 'A start page with the tiles you choose';
  @override
  String get featureAboutWidgets =>
      'Your tasks and notes on the phone’s home screen';
  @override
  String get featureOffSearch => 'Off: no search screen or commands';
  @override
  String get featureOffQuickNote => 'Off: shared text goes to Import instead';
  @override
  String get featureOffTemplates =>
      'Off: new notes and journal entries start with their default';
  @override
  String get featureOffCapture =>
      'Off: no page capture; links stay plain links';
  @override
  String get featureOffTodo => 'Off: todo.txt stays a plain file; no reminders';
  @override
  String get featureOffJournal => 'Off: entries stay ordinary notes';
  @override
  String get featureOffCalendar =>
      'Off: calendar.txt stays a plain file; no event reminders';
  @override
  String get featureOffKind => 'Off: these open as ordinary notes';
  @override
  String get featureOffTranscription =>
      'Off: no transcribe action; audio notes still record and play';
  @override
  String get featureOffReaders => 'Off: they open in the system app';
  @override
  String get featureOffAnnotations =>
      'Off: no highlights or marks; the notes already made stay';
  @override
  String get featureOffOcr => 'Off: no scanning; the text already read stays';
  @override
  String get featureOffHome => 'Off: no Home screen or tiles';
  @override
  String get featureOffWidgets => 'Off: widgets show that this is off';
  @override
  String get featuresIntroTitle => 'Choose what this library uses';
  @override
  String get featuresIntroBody =>
      'Niman now lets you choose what this library uses. Everything is on; '
      'turn off what you do not need. You can change it later in Settings → '
      'Features.';
  @override
  String get featuresIntroDone => 'Done';
  @override
  String get featuresCreatedTitle => 'What is this library for?';
  @override
  String get featuresCreatedBody =>
      'Pick a start. It only sets the switches below; you can flip any of '
      'them, now or later in Settings → Features.';
  @override
  String get featuresShowIntroTitle => 'Show this introduction again';
  @override
  String get featuresShowIntroBody =>
      'The card that explains this screen. It does not change any switch.';
  @override
  String get featuresShowIntroAction => 'Show';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 reminder cancelled' : '$count reminders cancelled';
  @override
  String get navigationStart => 'Opens on';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden is hidden: the app opens on $start.';

  @override
  String get newSlidesTitle => 'New slides';

  @override
  String get newSlidesDefault => 'My slides';

  @override
  String get showSlidesTooltip => 'Show slides';

  @override
  String get slidesPresent => 'Present';

  @override
  String get slidesPresenterView => 'Presenter view';

  @override
  String get slidesMarkdownPreview => 'Markdown preview';

  @override
  String get slidesExportPdf => 'Export slides as PDF';

  @override
  String get slidesSpeakerNotes => 'Speaker notes';

  @override
  String get slidesOverview => 'Overview';

  @override
  String get slidesNotes => 'Notes';

  @override
  String get slidesExit => 'Exit';

  @override
  String get slidesPrevious => 'Previous';

  @override
  String get slidesNext => 'Next';

  @override
  String get slidesNow => 'Now';

  @override
  String get slidesElapsed => 'Elapsed';

  @override
  String get slidesSlideOnly => 'Slide only';

  @override
  String get slidesPause => 'Pause';

  @override
  String get slidesRestart => 'Restart';

  @override
  String get slidesSwipeToExit => 'Swipe down to exit';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Needs an open slides note';

  @override
  String get slidesTemplateSecond => 'Second slide';

  @override
  String get slidesTemplatePoint => 'A point';

  @override
  String get slidesTemplateNote => 'what to say here — only you see it.';

  @override
  String get tabHome => 'Home';

  @override
  String get homeTileActions => 'Actions';

  @override
  String get homeTileJournalToday => "Today's journal";

  @override
  String get homeTileTasksDue => 'Tasks due';

  @override
  String get homeTileRecent => 'Recently modified';
  @override
  String get homeTileContinueReading => 'Continue reading';

  @override
  String get homeTilePinned => 'Pinned';

  @override
  String get homeTileJournalCalendar => 'Journal calendar';

  @override
  String get homeTileTopTags => 'Top tags';

  @override
  String get homeTileRandomNote => 'Random note';

  @override
  String get homeTileSearch => 'Saved search';

  @override
  String get homeJournalEmpty => 'Nothing written yet today.';

  @override
  String get homeJournalWrite => "Write today's entry";

  @override
  String get homeTasksEmpty => 'No open tasks.';
  @override
  String get homeTileEventsToday => 'Events today';
  @override
  String get homeEventsEmpty => 'No events today';

  @override
  String get homeNotesEmpty => 'No notes yet.';
  @override
  String get homeReadingEmpty => 'No book, comic or PDF started yet.';

  @override
  String get homePinnedEmpty => 'Pin a note and it shows here.';

  @override
  String get homeTagsEmpty => 'No tags yet.';

  @override
  String get homeSearchEmpty => 'Nothing matches.';

  @override
  String get homeSearchNoQuery => 'No query yet.';

  @override
  String get homeRandomAnother => 'Another one';

  @override
  String get homeEdit => 'Edit home';

  @override
  String get homeEditDone => 'Done';

  @override
  String get homeReset => 'Reset';

  @override
  String get homeResetTitle => 'Reset the Home?';

  @override
  String get homeResetBody => 'Every tile goes back to the default Home.';

  @override
  String get homeUseLibraryTitle => "Use the library's Home?";

  @override
  String get homeUseLibraryBody =>
      "This device's own Home is discarded, and the library's shows here "
      'again.';

  @override
  String get homeUseLibraryConfirm => 'Discard';

  @override
  String get homeAddTiles => 'Add tiles';

  @override
  String get homeHiddenTiles => 'Hidden';

  @override
  String get homeTileOnHome => 'On the Home';

  @override
  String get homeTileHide => 'Hide';

  @override
  String get homeTileShow => 'Show';

  @override
  String get homeTileMove => 'Move and size';

  @override
  String get homeMoveLeft => 'Move left';

  @override
  String get homeMoveRight => 'Move right';

  @override
  String get homeMoveUp => 'Move up';

  @override
  String get homeMoveDown => 'Move down';

  @override
  String get homeWider => 'Wider';

  @override
  String get homeNarrower => 'Narrower';

  @override
  String get homeTaller => 'Taller';

  @override
  String get homeShorter => 'Shorter';

  @override
  String get homeTileSettings => 'Tile settings';

  @override
  String get homeSearchName => 'Name';

  @override
  String get homeSearchQuery => 'Query';

  @override
  String get homeSearchQueryHint => 'Words, or key = value';

  @override
  String get homeGridHint => 'Drag a tile to move it, its corner to resize it.';

  @override
  String get homeColumnHint =>
      'Hold a tile, then drag it to move it. Drag its corner to resize it.';

  @override
  String get homeActionAdd => 'Add action';

  @override
  String get homeActionAsk => 'Ask';

  @override
  String get homeActionAskHint => 'Asked when the button is pressed';

  @override
  String get homeActionCaptureFolder => 'The capture folder';

  @override
  String get homeActionDefaultFolder => 'Where new notes go';

  @override
  String get homeActionContext => 'Context';

  @override
  String get homeActionEdit => 'Edit action';

  @override
  String get homeActionFieldAdd => 'Add field';

  @override
  String get homeActionFieldKey => 'Frontmatter key';

  @override
  String get homeActionFields => 'Fields';

  @override
  String get homeActionFixed => 'Fixed';

  @override
  String get homeActionFixedHint => 'Text, or {{date}}';

  @override
  String get homeActionFolder => 'Folder';

  @override
  String get homeActionIcon => 'Icon';

  @override
  String get homeActionKind => 'Does';

  @override
  String get homeActionKindOpenNote => 'Open a note';

  @override
  String get homeActionLabel => 'Label';

  @override
  String get homeActionNoNote => 'No note picked';

  @override
  String get homeActionNote => 'Note';

  @override
  String get homeActionNoTemplate => 'None: an empty note';

  @override
  String get homeActionNoteName => 'Name';

  @override
  String get homeActionOpenAfter => 'Open after creating';

  @override
  String get homeActionProject => 'Project';

  @override
  String get homeActionTemplate => 'Template';

  @override
  String homeActionMissing(String path) => '$path is no longer in the library';

  @override
  String get flashcardsName => 'Flashcards';
  @override
  String get newFlashcardsTitle => 'New flashcards';
  @override
  String get newFlashcardsDefault => 'My flashcards';
  @override
  String get showFlashcardsTooltip => 'Show flashcards';
  @override
  String get flashcardsNoCategory => 'No category';
  @override
  String flashcardsDueCount(int count) => '$count due';
  @override
  String flashcardsNewCount(int count) => '$count new';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 card' : '$count cards';
  @override
  String flashcardsStudyCount(int count) => 'Study $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Study 1 card' : 'Study $count cards';
  @override
  String get flashcardsStudyDeck => 'Study this deck';
  @override
  String get flashcardsAddCard => 'Add card';
  @override
  String get flashcardsQuestion => 'Question';
  @override
  String get flashcardsAnswer => 'Answer';
  @override
  String get flashcardsNextColumn => 'Next';
  @override
  String get flashcardsDue => 'Due';
  @override
  String get flashcardsNew => 'New';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'in 1 day' : 'in $count days';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'in 1 month' : 'in $count months';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'in 1 year' : 'in $count years';
  @override
  String get flashcardsRepeated => 'Repeated';
  @override
  String get flashcardsRepeatedTip =>
      'This question is asked more than once in the deck';
  @override
  String get flashcardsEmpty => 'No cards yet';
  @override
  String get flashcardsEditCard => 'Edit card';
  @override
  String get highlightCardsAction => 'Make a flashcard';
  @override
  String get highlightCardsCommand =>
      "Make flashcards from this book's highlights…";
  @override
  String get highlightCardsTitle => 'Flashcards from highlights';
  @override
  String get highlightCardsCategory => 'Deck category';
  @override
  String get highlightCardsExisting => 'An existing deck…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Cards made: $made · already there: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'That note is not a flashcard deck';
  @override
  String get highlightCardsNone => 'No highlight to make cards from';
  @override
  String get flashcardsSuspend => 'Suspend card';
  @override
  String get flashcardsResume => 'Resume card';
  @override
  String get flashcardsBury => 'Bury until tomorrow';
  @override
  String get flashcardsSuspended => 'Suspended';
  @override
  String get flashcardsBuried => 'Buried';
  @override
  String get flashcardsLeech => 'Difficult';
  @override
  String get flashcardsSentence => 'Sentence';
  @override
  String get flashcardsEditNote =>
      'Review progress is kept while the question stays the same. Niman '
      'rewrites this card in the note.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 table row' : '$count table rows';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 :: line' : '$count :: lines';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 cloze' : '$count clozes';
  @override
  String get flashcardsEditMarkdown => 'Edit as Markdown';
  @override
  String get flashcardsColumnsTitle => 'Question and answer columns';
  @override
  String get flashcardsQuestionColumn => 'Question column';
  @override
  String get flashcardsAnswerColumn => 'Answer column';
  @override
  String get flashcardsColumnsNone =>
      'No table in this note has more than two columns.';
  @override
  String get flashcardsResetAction => 'Reset the review of this deck';
  @override
  String get flashcardsResetTitle => 'Reset the review?';
  @override
  String get flashcardsResetBody =>
      'Every card of this deck becomes new again. The note is not '
      'changed.';
  @override
  String get flashcardsResetConfirm => 'Reset';
  @override
  String get commandNeedFlashcardNote => 'Needs an open flashcards note';

  @override
  String get flashcardsCardsLabel => 'Cards';
  @override
  String get flashcardsShowAnswer => 'Show answer';
  @override
  String get flashcardsGradeAgain => 'Again';
  @override
  String get flashcardsGradeHard => 'Hard';
  @override
  String get flashcardsGradeGood => 'Good';
  @override
  String get flashcardsGradeEasy => 'Easy';
  @override
  String get flashcardsToday => 'today';
  @override
  String get flashcardsTomorrow => 'tomorrow';
  @override
  String flashcardsReviewTitle(String deck) => 'Study · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count again';
  @override
  String get flashcardsDoneToday => 'Done for today';
  @override
  String flashcardsReviewedCount(int count) => '$count reviewed';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Next: $when';
  @override
  String get flashcardsNothingScheduled => 'No cards scheduled';
  @override
  String get flashcardsNextDeck => 'Next deck';
  @override
  String get flashcardsBackToDeck => 'Back to the deck';
  @override
  String get flashcardsEndReview => 'End review';
  @override
  String get tabStudy => 'Study';
  @override
  String get studyEmpty => 'No decks yet';
  @override
  String get studyEmptyHint =>
      'A note with type: flashcard is a deck of cards.';
  @override
  String get studyStatsTitle => 'Statistics';
  @override
  String get studyStatsForecast => 'Due in the next 14 days';
  @override
  String get studyStatsReviewed => 'Cards last reviewed in the past 14 days';
  @override
  String studyStatsRetention(int percent) => 'Remembered: $percent%';
  @override
  String studyStatsStreak(int days) => 'Streak in days: $days';
  @override
  String get studyStatsToday => 'Today';
  @override
  String get statisticsWeek => 'Week';
  @override
  String get statisticsMonth => 'Month';
  @override
  String get statisticsYear => 'Year';
  @override
  String get statisticsTasks => 'Tasks done';
  @override
  String get statisticsJournal => 'Journal days';
  @override
  String get statisticsBooks => 'Books finished';
  @override
  String get statisticsReading => 'Reading time';
  @override
  String get statisticsStudy => 'Study time';
  @override
  String get statisticsCards => 'Cards reviewed';
  @override
  String get statisticsWords => 'Words written';
  @override
  String get statisticsNotes => 'Notes created';
  @override
  String statisticsSince(String date) => 'since $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Tasks, journal days and finished books are counted from your '
      'files, as far back as they go.';
  @override
  String get statisticsFromRecord =>
      'The other numbers are counted from the day recording was turned '
      'on.';
  @override
  String get statisticsNothing => 'Nothing on this day';
  @override
  String statisticsActiveDays(int days) => 'Active days: $days';
  @override
  String get statisticsLess => 'Less';
  @override
  String get statisticsMore => 'More';
  @override
  String get statisticsRecorded => 'What is recorded';
  @override
  String get statisticsAskTitle => 'Record your activity in this library?';
  @override
  String get statisticsAskBody =>
      'Niman already counts tasks, journal days and finished books '
      'from your files. These it can only count from now on:';
  @override
  String get statisticsReadingHint =>
      'Minutes a day, in books, PDFs and comics';
  @override
  String get statisticsStudyHint => 'Minutes and cards a day';
  @override
  String get statisticsWordsHint =>
      'Words written and notes created a day, over all notes';
  @override
  String get statisticsAskPrivacy =>
      'Only daily totals are kept, in the library’s own folder: no '
      'titles, no text. They sync with the library. In a library '
      'shared with others they are everyone’s together, without names.';
  @override
  String get statisticsRecord => 'Record';
  @override
  String get statisticsPrevious => 'Previous period';
  @override
  String get statisticsNext => 'Next period';
  @override
  String get homeTileActivity => 'Activity';
  @override
  String get statisticsThisWeek => 'This week';
  @override
  String get studyStatsRecorded => 'Cards reviewed in the past 14 days';
  @override
  String get statisticsGoals => 'Goals';
  @override
  String get statisticsGoalsHint =>
      'Shown on the Statistics page and on the Activity tile. No notifications';
  @override
  String get statisticsGoalBooks => 'Books in a year';
  @override
  String get statisticsGoalMinutes => 'Minutes read a day';
  @override
  String statisticsBooksIn(String year) => 'Books in $year';
  @override
  String get statisticsReadToday => 'Read today';
  @override
  String statisticsOf(String done, String goal) => '$done of $goal';
  @override
  String get statisticsGoalNeedsReading => 'Needs Reading time to be recorded';
  @override
  String get featureAboutStatistics =>
      'Tasks done, journal days, books finished, and the time and '
      'words you let it count';
  @override
  String get featureOffStatistics =>
      'Off: no page, and nothing is recorded. What was recorded stays';
  @override
  String get settingsWordsStatistics =>
      'activity, tracking, reading time, words, privacy';
  @override
  String get settingsNewCardsPerDay => 'New cards per day';
  @override
  String get settingsNewCardsPerDayHint => 'Per deck. 0 shows no new cards.';
  @override
  String get settingsSuspendLeeches => 'Suspend difficult cards';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'A card you have forgotten $lapses times stops coming up.';
  @override
  String get settingsStudyStartOver => 'Start over';
  @override
  String get settingsResetAllReviews => 'Reset all reviews';
  @override
  String get resetAllReviewsTitle => 'Reset all reviews?';
  @override
  String get resetAllReviewsBody =>
      'Every card of every deck becomes new again. No note is changed.';
  @override
  String get makeFlashcardsTitle => 'Make flashcards';
  @override
  String get makeFlashcardsDeck => 'Deck';
  @override
  String get makeFlashcardsDeckHint =>
      'Categories separated by /. Empty: No category.';
  @override
  String get makeFlashcardsWrites => 'Written in the frontmatter';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? 'Make 1 card' : 'Make $count cards';
  @override
  String get makeFlashcardsNone =>
      'This note has no table, :: line or highlight to make cards from.';
  @override
  String get commandNeedPlainNote => 'Needs an open note of no particular type';
  @override
  String get commandNeedEditorOpen => 'Needs a note open in the editor';
  @override
  String get studyNothingToday => 'Nothing to study today';
  @override
  String get featureNameKanban => 'Kanban boards';
  @override
  String get newKanbanHere => 'New Kanban board here';
  @override
  String get newKanbanTitle => 'New Kanban board';
  @override
  String get newKanbanDefault => 'My board';
  @override
  String get featureNameWhiteboards => 'Whiteboards';
  @override
  String get featureAboutWhiteboards => 'A free surface of cards and arrows';
  @override
  String get featureNameProjects => 'Projects';
  @override
  String get featureAboutProjects =>
      'Novels and other work, with notes of their own kinds';
  @override
  String get novelType => 'Novel';
  @override
  String get novelManuscript => 'Manuscript';
  @override
  String get novelScenes => 'Scenes';
  @override
  String get novelCharacters => 'Characters';
  @override
  String get novelWorld => 'World';
  @override
  String get novelScene => 'Scene';
  @override
  String get novelCharacter => 'Character';
  @override
  String get novelPlace => 'Place';
  @override
  String get novelEvent => 'Event';
  @override
  String get newProjectTitle => 'New project';
  @override
  String get projectMakeFolder => 'Make this folder a project';
  @override
  String get projectFolderTaken => 'Something here already has that name';
  @override
  String get projectTypeEmpty => 'Empty';
  @override
  String get projectTypeEmptyAbout => 'A project note and nothing else';
  @override
  String get projectTypeNovelAbout =>
      'Scenes, characters, places, events and a manuscript';
  @override
  String get courseType => 'Course';
  @override
  String get projectTypeCourseAbout =>
      'Lessons, assignments, topics and materials';
  @override
  String get researchType => 'Research';
  @override
  String get projectTypeResearchAbout =>
      'Questions, sources, experiments and drafts';
  @override
  String get thesisType => 'Thesis';
  @override
  String get projectTypeThesisAbout =>
      'Questions, sources, experiments and a manuscript';
  @override
  String get softwareType => 'Software';
  @override
  String get projectTypeSoftwareAbout =>
      'Decisions, versions, work and problems';
  @override
  String get softwareBody => 'What the program does, and for whom.';
  @override
  String get softwareDecision => 'Decision';
  @override
  String get softwareDecisions => 'Decisions';
  @override
  String get softwareVersions => 'Versions';
  @override
  String get softwareWork => 'Work item';
  @override
  String get softwareWorks => 'Work';
  @override
  String get softwareProblem => 'Problem';
  @override
  String get softwareProblems => 'Problems';
  @override
  String get softwareTaken => 'Taken on';
  @override
  String get softwareWhy => 'Why';
  @override
  String get softwareProposed => 'Proposed';
  @override
  String get softwareInForce => 'In force';
  @override
  String get softwareSuperseded => 'Superseded';
  @override
  String get softwareReplaces => 'Replaces';
  @override
  String get softwareReleaseDay => 'Release day';
  @override
  String get softwarePlanned => 'Planned';
  @override
  String get softwareReleased => 'Released';
  @override
  String get softwareSeverity => 'Severity';
  @override
  String get softwareSevere => 'Severe';
  @override
  String get softwareMedium => 'Medium';
  @override
  String get softwareMinor => 'Minor';
  @override
  String get softwareOpen => 'Open';
  @override
  String get softwareSolved => 'Solved';
  @override
  String get softwareRejected => 'Rejected alternatives';
  @override
  String get softwareNews => 'What is new';
  @override
  String get softwareRepeat => 'How to repeat it';
  @override
  String get softwareCause => 'Cause';
  @override
  String get softwareOpenProblems => 'Open problems';
  @override
  String get softwareDecided => 'Decisions in force';
  @override
  String get softwareUnexplained => 'Decisions without a why';
  @override
  String get researchBody => 'What you want to find out, and why.';
  @override
  String get researchQuestions => 'Questions';
  @override
  String get researchSource => 'Source';
  @override
  String get researchSources => 'Sources';
  @override
  String get researchExperiment => 'Experiment';
  @override
  String get researchExperiments => 'Experiments';
  @override
  String get researchDraft => 'Draft';
  @override
  String get researchDrafts => 'Drafts';
  @override
  String get researchOpen => 'Open';
  @override
  String get researchPartly => 'Partly';
  @override
  String get researchSettled => 'Settled';
  @override
  String get researchAnswer => 'Answer so far';
  @override
  String get researchAgainst => 'Contradicts';
  @override
  String get researchToRead => 'To read';
  @override
  String get researchRead => 'Read';
  @override
  String get researchStart => 'Start';
  @override
  String get researchEnd => 'End';
  @override
  String get researchToPrepare => 'To prepare';
  @override
  String get researchConcluded => 'Concluded';
  @override
  String get researchResult => 'Result';
  @override
  String get researchCited => 'Sources cited';
  @override
  String get researchToWrite => 'To write';
  @override
  String get researchWriting => 'Writing';
  @override
  String get researchRevising => 'Revising';
  @override
  String get researchFinished => 'Finished';
  @override
  String get researchMethod => 'Method';
  @override
  String get researchObservations => 'Observations';
  @override
  String get researchUnderWay => 'Experiments under way';
  @override
  String get researchOpposing => 'Opposing sources';
  @override
  String get researchUnasked => 'Experiments with no question';
  @override
  String get courseBody => 'What the course is about.';
  @override
  String get courseProgress => 'Progress';
  @override
  String get courseNext => 'Next assignments';
  @override
  String get courseReview => 'To review';
  @override
  String get courseLesson => 'Lesson';
  @override
  String get courseLessons => 'Lessons';
  @override
  String get courseAssignment => 'Assignment';
  @override
  String get courseAssignments => 'Assignments';
  @override
  String get courseTopic => 'Topic';
  @override
  String get courseTopics => 'Topics';
  @override
  String get courseMaterial => 'Material';
  @override
  String get courseMaterials => 'Materials';
  @override
  String get courseDue => 'Due';
  @override
  String get courseToAttend => 'To attend';
  @override
  String get courseAttended => 'Attended';
  @override
  String get courseReviewed => 'Reviewed';
  @override
  String get courseDoing => 'In progress';
  @override
  String get courseHandedIn => 'Handed in';
  @override
  String get courseGrade => 'Grade';
  @override
  String get courseUnderstood => 'Understood';
  @override
  String get courseNo => 'No';
  @override
  String get coursePartly => 'Partly';
  @override
  String get courseYes => 'Yes';
  @override
  String get courseNeeds => 'Needs first';
  @override
  String get projectTypeOwnAbout => 'From your own templates';
  @override
  String get projectWillCreate => 'This will be created';
  @override
  String projectWordsOf(int words, int goal) => '$words of $goal words';
  @override
  String get projectsEmpty => 'No projects yet';
  @override
  String get projectsEmptyHint =>
      'A project keeps the notes of one work together: a novel with its '
      'scenes, characters and places';
  @override
  String get projectsFolderTitle => 'Projects folder';
  @override
  String get projectsFolderSubtitle => 'New projects';
  @override
  String sheetNoTemplate(String kind) =>
      "The project's type has no template for “$kind”";
  @override
  String get sheetBrokenTemplate =>
      'The fields of this kind of note cannot be read from its template';
  @override
  String get sheetOpenTemplate => 'Open the template';
  @override
  String get manuscriptColumns => 'Columns';
  @override
  String get manuscriptList => 'List';
  @override
  String get manuscriptOrder => 'Order by';
  @override
  String get manuscriptGroup => 'Group by';
  @override
  String get manuscriptNoGroup => 'No groups';
  @override
  String get manuscriptChapter => 'Chapter';
  @override
  String get manuscriptWords => 'Words';
  @override
  String get manuscriptAddChapter => 'Add a chapter';
  @override
  String get manuscriptChapterHint => 'Chapter title';
  @override
  String get manuscriptDeleteChapter => 'Delete chapter';
  @override
  String get manuscriptTakeOut => 'Take out of the book';
  @override
  String get manuscriptNotPlaced => 'Not placed';
  @override
  String get manuscriptNotPlacedAbout =>
      'Notes of the project that no chapter names';
  @override
  String get showManuscriptTooltip => 'Show the manuscript';
  @override
  String get whiteboardFromProject => 'From the project';
  @override
  String get whiteboardOnlyAbsent => 'Only what is not here';
  @override
  String get whiteboardTurnInto => 'Turn into';
  @override
  String get whiteboardPlainNote => 'Plain note';
  @override
  String get whiteboardLayOutScenes => 'Lay out by chapter';
  @override
  String get overviewLast => 'Pick up here';
  @override
  String get overviewChecks => 'To sort out';
  @override
  String get overviewCustomise => 'Customise';
  @override
  String get overviewAddPanel => 'Add a panel';
  @override
  String get overviewFromNotes => 'From the notes of the project';
  @override
  String get overviewFromScratch => 'From scratch';
  @override
  String get overviewOwnView => 'A view of yours';
  @override
  String get overviewOwnText => 'A text';
  @override
  String get overviewPresent => 'Already there';
  @override
  String get overviewStandard => 'Back to the standard one';
  @override
  String get overviewHalf => 'Half the width';
  @override
  String get overviewFull => 'The whole width';
  @override
  String get viewEdit => 'Edit view';
  @override
  String get viewInsert => 'View of the notes';
  @override
  String get viewHow => 'How to show them';
  @override
  String get viewParts => 'Ready parts';
  @override
  String get viewCounts => 'Counts';
  @override
  String get viewHintTable => 'A row for each note, a column for each property';
  @override
  String get viewHintCards =>
      'A card for each note, with its picture if it has one';
  @override
  String get viewHintColumns =>
      'A board: a card moved to another column changes its note';
  @override
  String get viewHintCounts => 'How many notes have each value';
  @override
  String get viewHintProgress => 'The words written, against the goal';
  @override
  String get viewHintProjects => 'The projects that are part of it';
  @override
  String get viewHintChapters => 'The chapters, with their words';
  @override
  String get viewHintTimeline => 'What happens, in the order it does';
  @override
  String get viewHintChecks => 'What is left to sort out';
  @override
  String get viewWhich => 'Which notes';
  @override
  String get viewWhichHint =>
      'One kind or more; with none, notes of every kind';
  @override
  String get viewAddCondition => 'Add a condition';
  @override
  String get viewIs => 'is';
  @override
  String get viewIsNot => 'is not';
  @override
  String get viewHas => 'is there';
  @override
  String get viewLacks => 'is missing';
  @override
  String get viewRest => 'Other words to look for';
  @override
  String get viewRestHint =>
      'As in the search box: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Where to look';
  @override
  String get viewHere => 'This project';
  @override
  String get viewEverywhere => 'The whole library';
  @override
  String get viewSees => 'What to show of each note';
  @override
  String get viewSeesHint => 'In this order; drag one to move it';
  @override
  String get viewOrder => 'Group and order';
  @override
  String get viewNoGroup => 'No groups';
  @override
  String get viewNoSort => 'As the search finds them';
  @override
  String get viewMost => 'At most';
  @override
  String get viewGroupHint => 'One heading, column or count for each value';
  @override
  String get viewShowText => 'Show the text in the note';
  @override
  String get viewFix => 'Fix with the editor';
  @override
  String get formatPanelNoView =>
      'Outside a library there are no notes to show';
  @override
  String get viewNoProject => 'This note is in no project.';
  @override
  String get projectTypesTitle => 'Project types';
  @override
  String get projectTypesAbout =>
      'The notes already written are not rewritten: a property taken off here '
      'stays in them.';
  @override
  String get projectOverview => 'Overview';
  @override
  String get typeOverviewAbout =>
      'Every new project of this type starts with these panels. The projects '
      'there already stay as they are.';
  @override
  String get typeOverviewNotesOf => 'With the notes of';
  @override
  String get kindNewAbout =>
      'A kind of note has properties of its own, as a scene has its status. '
      'You add them after.';
  @override
  String get kindOne => 'One is called';
  @override
  String get kindOneHint => 'The name of the button that makes one.';
  @override
  String get kindMany => 'Many are called';
  @override
  String get kindManyHint => 'The name of their folder and of their panel.';
  @override
  String get kindInOverview => 'Show them in the Overview';
  @override
  String get kindInOverviewHint => 'A panel in the new projects of this type.';
  @override
  String get kindInProjects => 'Also in the projects you already have';
  @override
  String get kindInProjectsHint =>
      'The panel goes at the end of their Overview.';
  @override
  String get fieldNameHint => "What you read on the note's sheet.";
  @override
  String get fieldTextHint => 'A few words, as you write them.';
  @override
  String get fieldNumberHint => 'A number, to compare and sort by.';
  @override
  String get fieldDateHint => 'A day of the calendar.';
  @override
  String get fieldStoryDateHint => 'A day of the story, in its own calendar.';
  @override
  String get fieldBooleanHint => 'Yes or no, with a box to tick.';
  @override
  String get fieldPictureHint =>
      'A picture of the library, shown on the sheet.';
  @override
  String get fieldFileHint => 'A file of the library, opened from the sheet.';
  @override
  String get fieldChoiceHint =>
      'For a status, a role, a priority: values that are always the same, to '
      'count and to put in columns.';
  @override
  String get fieldLinkHint => 'Another note, a press away.';
  @override
  String get fieldLinksHint => 'Several notes, each a press away.';
  @override
  String get fieldChoicesHint => 'Columns and counts follow this order.';
  @override
  String get fieldChoiceAdd => 'Add a value';
  @override
  String get fieldListHint => 'Beside the title, in the list of the notes.';
  @override
  String get fieldTimelineHint => 'On the card of its day: it needs a date.';
  @override
  String get fieldWhiteboardHint =>
      'Under the title, when the note is on a whiteboard.';
  @override
  String get fieldSheetHint => "It always shows on the note's sheet.";
  @override
  String get fieldExample => 'How it looks in the note';
  @override
  String get fieldWritten => 'How it is written in the note';
  @override
  String get typeIntro => 'What is a project type?';
  @override
  String get typeIntroOverview => 'The panels a new project opens with.';
  @override
  String get typeIntroKinds => 'Kinds of note';
  @override
  String get typeIntroKindsHint =>
      'Scenes, characters, places: the ones you need.';
  @override
  String get typeIntroFieldsHint =>
      'What you write down of each, and where it shows.';
  @override
  String get guideOpen => 'Open the guide';
  @override
  String get projectKindAdd => 'Add a kind of note';
  @override
  String get projectTypeNews => "New in the app's type";
  @override
  String get projectTypeNewsAbout =>
      'This type is a copy. What is ticked is added to it, and nothing else '
      'changes.';
  @override
  String get fieldStoryDate => 'story date';
  @override
  String get fieldPicture => 'picture';
  @override
  String get fieldFile => 'file';
  @override
  String get fileFromDevice => 'From this device…';
  @override
  String get fieldChoice => 'choice';
  @override
  String get fieldLink => 'link to a note';
  @override
  String get fieldLinks => 'links to notes';
  @override
  String get fieldChoices => 'Values, one to a line';
  @override
  String get fieldLinkAny => 'Any note';
  @override
  String get fieldShownIn => 'Also shown in';
  @override
  String get fieldRenameNotes => 'Rename it in the notes too?';
  @override
  String get projectPartOf => 'Part of';
  @override
  String get overviewMisplaced =>
      'Part of itself, or of a project that is not there';
  @override
  String get overviewLoose => 'Notes in no chapter';
  @override
  String get overviewAlone => 'Characters in no scene';
  @override
  String get manuscriptSceneTitles => 'Note titles';
  @override
  String get manuscriptGone => 'Notes that are gone';
  @override
  String get storyRealCalendar => 'Real calendar';
  @override
  String get storyNewCalendar => 'New calendar';
  @override
  String get storyMainCalendar => 'Main calendar';
  @override
  String get storyMakeMain => 'Make it the main calendar';
  @override
  String get storyOtherCalendar =>
      'A way to read a date and to type it: the notes keep the main '
      'calendar’s.';
  @override
  String get storyMonths => 'Months';
  @override
  String get storyAddMonth => 'Add a month';
  @override
  String get storyMonthBroken => 'No number of days';
  @override
  String get storyDays => 'Days';
  @override
  String get storyLeapDays => 'Leap days';
  @override
  String get storyLeapEvery => 'Every how many years';
  @override
  String get storyWeek => 'Days of the week';
  @override
  String get storyEra => 'After the year';
  @override
  String get storyEraBefore => 'Before the first year';
  @override
  String get storyFirstDay => 'Its first day falls on';
  @override
  String get storySharedDay => 'Give a day the two share';
  @override
  String get storySameDays => 'The same days, in both';
  @override
  String get storyTime => 'Time';
  @override
  String get storyOutside => 'Dates the calendar does not have';
  @override
  String get storyDatesMoved => 'These dates would name another day';
  @override
  String get storyDatesLeave => 'Leave the dates';
  @override
  String get storyDatesMove => 'Move the dates';
  @override
  String get timelineTitle => 'Timeline';
  @override
  String get timelineChronology => 'Chronology';
  @override
  String get timelinePlot => 'Plot';
  @override
  String get timelineCompact => 'Compact';
  @override
  String get timelineToScale => 'To scale';
  @override
  String get timelineOutOfOrder => 'Told out of order';
  @override
  String get timelineNoDate => 'No date';
  @override
  String get timelineAbout =>
      'Give a note a date and it is here, in the order things happen.';
  @override
  String get timelineChanged => 'Not done: the note has changed. Try again.';
  @override
  String get timelineBoth => 'Chronology and plot';
  @override
  String get timelinePresent => 'Present';
  @override
  String get timelineTwice => 'In two scenes at once';
  @override
  String get timelineSetTime => 'Set a time';
  @override
  String get timelineRows => 'Rows…';
  @override
  String get timelineAllRows => 'All';
  @override
  String get novelUntil => 'Until';
  @override
  String get novelWhen => 'When';
  @override
  String get novelPov => 'Point of view';
  @override
  String get novelStatus => 'Status';
  @override
  String get novelPortrait => 'Portrait';
  @override
  String get novelRole => 'Role';
  @override
  String get novelAge => 'Age';
  @override
  String get novelBorn => 'Born';
  @override
  String get novelHome => 'Lives at';
  @override
  String get novelWants => 'Wants';
  @override
  String get novelFears => 'Fears';
  @override
  String get novelTies => 'Ties';
  @override
  String get novelPicture => 'Picture';
  @override
  String get novelIdea => 'Idea';
  @override
  String get novelDraft => 'Draft';
  @override
  String get novelRevision => 'Revision';
  @override
  String get novelDone => 'Done';
  @override
  String get novelProtagonist => 'Protagonist';
  @override
  String get novelAlly => 'Ally';
  @override
  String get novelAntagonist => 'Antagonist';
  @override
  String get novelSpeaks => 'How they speak';
  @override
  String get novelChanges => 'What changes';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” needs its settings under it, such as label: Name';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'unknown kind of field “$name”; the kinds are: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'unknown setting “$name”; a field has: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: needs a list, such as [a, b]';
  @override
  String get newWhiteboardHere => 'New whiteboard here';
  @override
  String get newWhiteboardTitle => 'New whiteboard';
  @override
  String get newWhiteboardDefault => 'My whiteboard';
  @override
  String get whiteboardChangedSize => 'Resized';
  @override
  String get whiteboardChangedText => 'Text changed';
  @override
  String get whiteboardChangedColor => 'Color changed';
  @override
  String get whiteboardChangedName => 'Renamed';
  @override
  String get whiteboardChangedFile => 'Another file';
  @override
  String get whiteboardChangedPart => 'Another part of the file';
  @override
  String get whiteboardChangedAddress => 'Another address';
  @override
  String get whiteboardChangedBackground => 'Background changed';
  @override
  String get whiteboardChangedKind => 'Another kind of card';
  @override
  String get whiteboardChangedOther => 'Other details changed';
  @override
  String get whiteboardChangedLabel => 'Label changed';
  @override
  String get whiteboardChangedCards => 'Between other cards';
  @override
  String get whiteboardChangedEnds => 'Sides or ends changed';
  @override
  String get whiteboardEmpty => 'This whiteboard is empty.';
  @override
  String get whiteboardUnreadable => 'This whiteboard could not be read.';
  @override
  String whiteboardKeptTwice(String name) =>
      '"$name": a text was changed in two places. Both are kept, side by '
      'side.';
  @override
  String get whiteboardChangedOnDisk =>
      'Another program changed this whiteboard. That version is kept in '
      'History.';
  @override
  String get whiteboardSaveFailed =>
      'This whiteboard could not be saved. Niman will try again.';
  @override
  String get whiteboardGone =>
      'This whiteboard is no longer on disk. What it holds is kept here.';
  @override
  String get whiteboardSaveAgain => 'Save again';
  @override
  String get whiteboardAddText => 'Add text card';
  @override
  String get whiteboardFit => 'Fit to screen';
  @override
  String get whiteboardCards => 'Cards';
  @override
  String get whiteboardArrows => 'Arrows';
  @override
  String get whiteboardTurnUndoNotice =>
      'The card is text again; the note stays in the library.';
  @override
  String get whiteboardIdTwice =>
      'Not changed: another card or arrow in the file has the same id.';
  @override
  String get whiteboardOutsideGroups => 'Outside the groups';
  @override
  String get whiteboardNoteMissing => 'Note not found';
  @override
  String get whiteboardLookFor => 'Look for it';
  @override
  String whiteboardInGroup(String group) => 'In $group';
  @override
  String whiteboardArrowTo(String names) => 'Arrow to $names';
  @override
  String whiteboardArrowFrom(String names) => 'Arrow from $names';
  @override
  String whiteboardArrowBoth(String names) => 'Arrow both ways with $names';
  @override
  String whiteboardArrowLine(String names) => 'Line to $names';
  @override
  String get whiteboardConnectCard => 'Connect to another card';
  @override
  String get whiteboardMoveToGroup => 'Move to another group';
  @override
  String get whiteboardAddToGroup => 'Add a card here';
  @override
  String get whiteboardAddHere => 'Add in the middle of the screen';
  @override
  String get whiteboardAddLibraryNote => 'Note or file of the library';
  @override
  String get whiteboardAddSystemFile => 'Picture or file';
  @override
  String get whiteboardAddFromLibrary => 'Add a note or a file';
  @override
  String get whiteboardFindFile => 'Search notes and files';
  @override
  String get whiteboardAlreadyHere => 'Already on this whiteboard';
  @override
  String get whiteboardEditText => 'Edit the text';
  @override
  String get whiteboardFileMissing => 'File not found';
  @override
  String get whiteboardKindText => 'Text';
  @override
  String get whiteboardKindNote => 'Note';
  @override
  String get whiteboardKindPicture => 'Picture';
  @override
  String get whiteboardKindBook => 'Book';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Comic';
  @override
  String get whiteboardKindAudio => 'Audio';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Whiteboard';
  @override
  String get whiteboardKindFile => 'File';
  @override
  String get whiteboardKindPage => 'Web page';
  @override
  String get whiteboardKindGroup => 'Group';
  @override
  String get whiteboardKindOther => 'Card';
  @override
  String get whiteboardEmptyText => 'Empty text';
  @override
  String get whiteboardUnnamedGroup => 'Group without a name';
  @override
  String get whiteboardOpenAddressTitle => 'Open with another app?';
  @override
  String get whiteboardOpenAddressBody =>
      'This address is not a web page. Another app will open it:';
  @override
  String get whiteboardConnectPrompt => 'Tap the card it leads to';
  @override
  String get whiteboardAddCard => 'Add';
  @override
  String get whiteboardGroupName => 'Name of the group';
  @override
  String get whiteboardArrowLabel => 'Label of the arrow';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Arrow from “$from” to “$to”';
  @override
  String get whiteboardArrowHeadStart => 'Head at the start';
  @override
  String get whiteboardArrowHeadEnd => 'Head at the end';
  @override
  String get whiteboardConnect => 'Connect';
  @override
  String whiteboardConnectFrom(String name) => 'From “$name”';
  @override
  String get whiteboardBringToFront => 'Bring to front';
  @override
  String get whiteboardSendToBack => 'Send to back';
  @override
  String get whiteboardTurnIntoNote => 'Turn into a note';
  @override
  String get whiteboardCopyCards => 'Copy the cards';
  @override
  String get whiteboardPaste => 'Paste';
  @override
  String get whiteboardColorCyan => 'Cyan';
  @override
  String get whiteboardChooseText => 'Choose the text';
  @override
  String whiteboardTextsTwice(int count) => 'Texts kept twice: $count';
  @override
  String whiteboardChosen(int count) => 'Selected: $count';
  @override
  String get whiteboardFirstText => 'First text';
  @override
  String get whiteboardSecondText => 'Second text';
  @override
  String get whiteboardMergedAlready => 'Already merged';
  @override
  String get whiteboardFromElsewhere => 'From elsewhere';
  @override
  String get whiteboardExportPdf => 'Export as PDF';
  @override
  String get whiteboardZoomTo100 => 'Zoom to 100%';
  @override
  String get whiteboardNameNewNote => 'Name of the note';
  @override
  String get whiteboardWebAddress => 'Address of the page';
  @override
  String get whiteboardSelectionLabel => 'What is selected';
  @override
  String get kanbanColumnTodo => 'To do';
  @override
  String get kanbanColumnDoing => 'Doing';
  @override
  String get kanbanColumnDone => 'Done';
  @override
  String get showKanbanTooltip => 'Show board';
  @override
  String get kanbanAddCard => 'Add a card';
  @override
  String get kanbanAddColumn => 'Add a column';
  @override
  String get kanbanCardHint => 'Card title';
  @override
  String get kanbanColumnHint => 'Column name';
  @override
  String get kanbanCardActions => 'Card actions';
  @override
  String get kanbanColumnActions => 'Column actions';
  @override
  String get kanbanDeleteColumn => 'Delete column';
  @override
  String get kanbanMoveLeft => 'Move left';
  @override
  String get kanbanMoveRight => 'Move right';
  @override
  String get kanbanMoveUp => 'Move up';
  @override
  String get kanbanMoveDown => 'Move down';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Card $position of $total, column $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Moved to $column, position $position of $total';
  @override
  String get kanbanMoveTo => 'Move to…';
  @override
  String get kanbanLongPressHint => 'Long-press a card to move it';
  @override
  String get kanbanEmptyColumn => 'No cards in this column';
  @override
  String get kanbanEditCard => 'Edit card';
  @override
  String get kanbanSetLimit => 'Set card limit…';
  @override
  String get kanbanClearLimit => 'Clear the limit';
  @override
  String get kanbanLimitHint => 'Most cards in the column';
  @override
  String get kanbanCollapseColumn => 'Collapse column';
  @override
  String get kanbanExpandColumn => 'Expand column';
  @override
  String get kanbanUnsorted => 'No column';
  @override
  String get kanbanQueryNoColumns =>
      'Add a columns: list to the frontmatter to give the board its columns.';
  @override
  String kanbanQueryEmpty(String tag) => 'No note has the tag #$tag yet';
  @override
  String taskLinkOpenTooltip(String path) => 'Open $path';
  @override
  String get tasksForNoteTitle => 'Tasks for this note';
  @override
  String get tasksForNoteEmpty => 'No task links to this note';
  @override
  String get tasksForNoteNew => 'New task';
  @override
  String get tasksForNoteNewHere => 'New task for this note';
  @override
  String get moveToTasks => 'Move to tasks';
  @override
  String get moveToTasksConfirm => 'Move';
  @override
  String get movedToTasksOne => 'Moved to tasks';
  @override
  String movedToTasks(int n) => 'Moved $n to tasks';
  @override
  String get moveToTasksHasSubItems => 'Has sub-items — move them first';
  @override
  String get moveToTasksNeedsItem => 'Put the caret on a checkbox item';
  @override
  String get moveToTasksSubtitle =>
      'Turn checkbox items into tasks and take them out of the note';
  @override
  String get todoBlockTitle => 'Tasks';
  @override
  String get todoBlockLinkedHere => 'linked here';
  @override
  String todoBlockLinkedTo(String note) => 'linked to $note';
  @override
  String todoBlockProject(String name) => 'project $name';
  @override
  String todoBlockContext(String name) => 'context $name';
  @override
  String todoBlockTag(String name) => 'tag $name';
  @override
  String viewNot(String what) => 'not $what';
  @override
  String viewWith(String what) => 'with $what';
  @override
  String viewWithout(String what) => 'without $what';
  @override
  String get todoBlockDueOverdue => 'overdue';
  @override
  String get todoBlockDueToday => 'due today';
  @override
  String todoBlockDueWithin(int days) =>
      days == 1 ? 'due within 1 day' : 'due within $days days';
  @override
  String todoBlockDueOn(String date) => 'due $date';
  @override
  String todoBlockDueBetween(String from, String to) => 'due $from to $to';
  @override
  String todoBlockPriority(String range) => 'priority $range';
  @override
  String get todoBlockDoneOnly => 'done';
  @override
  String get todoBlockOpenAndDone => 'open and done';
  @override
  String get todoBlockSortPriority => 'by priority';
  @override
  String get todoBlockSortFile => 'in file order';
  @override
  String todoBlockUnknownKey(String key) => 'Unknown key $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Unknown key $key — did you mean $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Can’t read “$value” for $key. Expected: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key needs a value';
  @override
  String get todoBlockNoColon => 'Expected “key: value”';
  @override
  String todoBlockRepeatedKey(String key) => '$key is given twice';
  @override
  String todoBlockLine(int n) => 'Line $n of the block';
  @override
  String todoBlockNoNote(String name) => 'No note matches $name';
  @override
  String todoBlockSeveralNotes(String name) => 'Several notes match $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'every day' : 'every $n days';
  @override
  String recurWeeks(int n) => n == 1 ? 'every week' : 'every $n weeks';
  @override
  String recurMonths(int n) => n == 1 ? 'every month' : 'every $n months';
  @override
  String recurYears(int n) => n == 1 ? 'every year' : 'every $n years';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'every weekday' : 'every $n business days';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule on $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1st', '2nd', '3rd', '4th', 'last'][i];
    return '$rule on the $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule from the due date';
  @override
  String get todoRepeat => 'Repeat';
  @override
  String get todoRepeatNever => 'Never';
  @override
  String get todoRepeatCustom => 'Custom…';
  @override
  String get recurEvery => 'Every';
  @override
  String get recurUnitDays => 'Days';
  @override
  String get recurUnitWeeks => 'Weeks';
  @override
  String get recurUnitMonths => 'Months';
  @override
  String get recurUnitYears => 'Years';
  @override
  String get recurFromDueDate => 'From the due date';
  @override
  String get recurFromCompletion => 'From completion';

  @override
  String get settingsSectionDictionaries => 'Dictionaries';

  @override
  String get dictionariesIntro =>
      'Meanings are looked up in dictionaries kept on this device, one per '
      'language. A look-up never goes online.';

  @override
  String get dictionariesInstalled => 'Installed';

  @override
  String get dictionariesDownload => 'Download a dictionary';

  @override
  String get dictionariesSearchHint => 'Search for a language';

  @override
  String get dictionariesNoneInstalled => 'No dictionary is installed yet.';

  @override
  String get dictionariesUnavailable =>
      'No dictionary is available to download yet.';

  @override
  String get dictionariesNoMatch => 'No language matches your search.';

  @override
  String get dictionariesAllInstalled =>
      'Every available dictionary is installed.';

  @override
  String dictionaryDefinitions(String language) => 'Definitions: $language';

  @override
  String dictionaryServes(String languages) => 'For $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Delete the $language dictionary?';

  @override
  String dictionaryDeleteBody(String size) =>
      'It frees $size. You can download it again.';

  @override
  String get dictionaryUnpacking => 'Unpacking…';

  @override
  String dictionaryIndexing(int percent) => 'Building the index… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Cannot be used: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Could not delete the $language dictionary: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Language of a PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'A PDF does not say what language it is in, so the first spelling '
      'language of the library is used until you change it in the look-up '
      'panel. The choice is kept for that file.';

  @override
  String get dictionaryNotice =>
      "Dictionaries are kept in the app's data folder, not in the library: "
      "they do not sync and are not notes. A dictionary's index rebuilds "
      'itself if it is deleted.';

  @override
  String get dictionaryLicense =>
      'Texts from Wiktionary, CC BY-SA 4.0 and GFDL, extracted with '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'The index could not be built: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Look up';

  @override
  String get lookUpSelectWord => 'Select a word to look up';

  @override
  String get lookUpCopy => 'Copy the definition';

  @override
  String get lookUpAnnotate => 'Annotate with the definition';

  @override
  String get lookUpLanguageTitle => 'Look up in';

  @override
  String get lookUpBack => 'Back to the previous look-up';

  @override
  String lookUpFromForm(String form) => 'From «$form»';

  @override
  String lookUpFromFormTags(String form, String tags) => 'From «$form», $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags of «$lemma»';

  @override
  String lookUpFormOfPlain(String lemma) => 'Form of «$lemma»';

  @override
  String get lookUpForms => 'Forms';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Also written «$spelling»';

  @override
  String get lookUpDefinitionEnglish => 'Definition in English';

  @override
  String get lookUpDidYouMean => 'Did you mean';

  @override
  String get lookUpNearby => 'Nearby entries';

  @override
  String lookUpNoDefinition(String language) => '$language · no definition';

  @override
  String lookUpNotFound(String language) =>
      'The $language dictionary has no entry for this, nor a '
      'form to derive it from.';

  @override
  String lookUpNoPack(String language) =>
      'There is no $language dictionary on this device.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Download $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'or change the language';

  @override
  String lookUpNoPackOffered(String language) =>
      'No $language dictionary is available to download yet.';

  @override
  String lookUpUnavailable(String language) =>
      'The $language dictionary cannot be used.';

  @override
  String get lookUpOpenSettings => 'Open the dictionaries in Settings';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'noun',
    'name': 'proper noun',
    'verb': 'verb',
    'adj': 'adjective',
    'adv': 'adverb',
    'pron': 'pronoun',
    'det': 'determiner',
    'prep': 'preposition',
    'postp': 'postposition',
    'conj': 'conjunction',
    'intj': 'interjection',
    'num': 'numeral',
    'article': 'article',
    'particle': 'particle',
    'prefix': 'prefix',
    'suffix': 'suffix',
    'phrase': 'phrase',
    'proverb': 'proverb',
    'abbrev': 'abbreviation',
    'contraction': 'contraction',
    'masculine': 'masculine',
    'feminine': 'feminine',
    'neuter': 'neuter',
    'common': 'common gender',
    'singular': 'singular',
    'plural': 'plural',
    'dual': 'dual',
    'first-person': 'first person',
    'second-person': 'second person',
    'third-person': 'third person',
    'present': 'present',
    'past': 'past',
    'future': 'future',
    'imperfect': 'imperfect',
    'preterite': 'preterite',
    'participle': 'participle',
    'infinitive': 'infinitive',
    'gerund': 'gerund',
    'indicative': 'indicative',
    'subjunctive': 'subjunctive',
    'conditional': 'conditional',
    'imperative': 'imperative',
    'comparative': 'comparative',
    'superlative': 'superlative',
    'diminutive': 'diminutive',
    'nominative': 'nominative',
    'accusative': 'accusative',
    'genitive': 'genitive',
    'dative': 'dative',
    'definite': 'definite',
    'indefinite': 'indefinite',
    'active': 'active',
    'passive': 'passive',
    'alternative': 'alternative form',
  };

  @override
  String get shortcutReaderSection => 'Reading books and PDFs';

  @override
  String get diagramBuilderTitleFlowchart => 'New flowchart';
  @override
  String get diagramBuilderTitleSequence => 'New sequence diagram';
  @override
  String get diagramBuilderTitlePie => 'New pie chart';
  @override
  String get diagramBuilderTitleMindMap => 'New mind map';
  @override
  String get diagramBuilderEditTitleMindMap => 'Edit mind map';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Mind map. Topics: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Add a topic under this one';
  @override
  String get diagramBuilderAddTopicBeside => 'Add a topic beside this one';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Delete this topic?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Deleting it also deletes the topics under it: $count.';
  @override
  String get diagramBuilderShapePlain => 'No outline';
  @override
  String get diagramBuilderShapeCloud => 'Cloud';
  @override
  String get diagramBuilderShapeBang => 'Burst';
  @override
  String get diagramBuilderTitleGantt => 'New Gantt chart';
  @override
  String get diagramBuilderEditTitleGantt => 'Edit Gantt chart';
  @override
  String diagramBuilderSummaryGantt(int tasks) => 'Gantt chart. Tasks: $tasks.';
  @override
  String get diagramBuilderEmptyGantt => 'Add a task to see the chart.';
  @override
  String get diagramBuilderAddTask => 'Task';
  @override
  String get diagramBuilderAddTaskAfter => 'Add a task after this one';
  @override
  String get diagramBuilderTaskStarts => 'Starts';
  @override
  String get diagramBuilderTaskEnds => 'Ends';
  @override
  String get diagramBuilderTaskPrevious => 'When the one before ends';
  @override
  String get diagramBuilderTaskOnDate => 'On a date';
  @override
  String diagramBuilderTaskUntil(String name) => 'Until the start of: $name';
  @override
  String get diagramBuilderTaskLasts => 'Lasts';
  @override
  String get diagramBuilderTaskHours => 'Hours';
  @override
  String get diagramBuilderTaskMinutes => 'Minutes';
  @override
  String diagramBuilderTaskDateInvalid(String format) => 'Write it as $format';
  @override
  String get diagramBuilderTaskProgress => 'Progress';
  @override
  String get diagramBuilderTaskPlanned => 'Planned';
  @override
  String get diagramBuilderTaskActive => 'Under way';
  @override
  String get diagramBuilderTaskDone => 'Done';
  @override
  String get diagramBuilderTaskCritical => 'Critical';
  @override
  String get diagramBuilderTaskMilestone => 'Milestone';
  @override
  String get diagramBuilderDaysOff => 'Days off';
  @override
  String get diagramBuilderDayOff => 'Date';
  @override
  String get diagramBuilderAxisFormat => 'Dates along the axis';
  @override
  String get diagramBuilderTitleTimeline => 'New timeline';
  @override
  String get diagramBuilderEditTitleTimeline => 'Edit timeline';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Timeline. Periods: $periods. Events: $events.';
  @override
  String get diagramBuilderEmptyTimeline => 'Add a period to see the timeline.';
  @override
  String get diagramBuilderAddPeriod => 'Period';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Delete this period?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Deleting it also deletes its events: $count.';
  @override
  String get diagramBuilderTitleState => 'New state diagram';
  @override
  String get diagramBuilderEditTitleState => 'Edit state diagram';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'State diagram. States: $states. Arrows: $arrows.';
  @override
  String get diagramBuilderEmptyState => 'Add a state to see the diagram.';
  @override
  String diagramBuilderStatesTab(int count) => 'States $count';
  @override
  String get diagramBuilderAddState => 'State';
  @override
  String get diagramBuilderAddStateAfter => 'Add a state after this one';
  @override
  String get diagramBuilderAddStateBeside => 'Add a state beside this one';
  @override
  String get diagramBuilderShapeStart => 'Start';
  @override
  String get diagramBuilderShapeEnd => 'End';
  @override
  String get diagramBuilderShapeFork => 'Fork or join';
  @override
  String get diagramBuilderNoStates => 'No states yet. Add one below.';
  @override
  String get diagramBuilderNoStateArrows =>
      'No arrows yet. Join two states with Arrow.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Delete this state?';
  @override
  String diagramBuilderGroupStates(int count) => 'States in it: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'No groups yet. A group is a state that holds others.';
  @override
  String diagramBuilderNoteOn(String name) => 'Note on: $name';
  @override
  String get diagramBuilderClose => 'Close';
  @override
  String get diagramBuilderInsert => 'Insert';
  @override
  String get diagramBuilderDiscardTitle => 'Discard this diagram?';
  @override
  String get diagramBuilderDiscardBody =>
      'What you made here is not in the note yet.';
  @override
  String get diagramBuilderDiscard => 'Discard';
  @override
  String get diagramBuilderKeepEditing => 'Keep editing';
  @override
  String get diagramBuilderPreviewCaption =>
      'Drawn by Niman, as it will show in the note';
  @override
  String get diagramBuilderMermaidText => 'Mermaid text';
  @override
  String get diagramBuilderFit => 'Fit to view';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Flowchart. Steps: $steps. Arrows: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sequence diagram. Participants: $participants. Messages and notes: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) => 'Pie chart. Slices: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart => 'Add a step to see the flowchart.';
  @override
  String get diagramBuilderEmptySequence =>
      'Add a participant to see the diagram.';
  @override
  String get diagramBuilderEmptyPie =>
      'Add a slice with a value above zero to see the pie.';
  @override
  String get diagramBuilderCannotDraw => 'This cannot be drawn yet.';
  @override
  String get diagramBuilderMore => 'More actions';
  @override
  String get diagramBuilderDragHandle => 'Drag to reorder';
  @override
  String get diagramBuilderLabel => 'Label';
  @override
  String get diagramBuilderText => 'Text';
  @override
  String get diagramBuilderFrom => 'From';
  @override
  String get diagramBuilderTo => 'To';
  @override
  String get diagramBuilderTitle => 'Title';
  @override
  String get diagramBuilderShowValues => 'Show values';
  @override
  String get diagramBuilderSlices => 'Slices';
  @override
  String diagramBuilderTotal(String total) => '$total in all';
  @override
  String get diagramBuilderAddSlice => 'Slice';
  @override
  String get diagramBuilderValue => 'Value';
  @override
  String get diagramBuilderValueDown => 'Decrease value';
  @override
  String get diagramBuilderValueUp => 'Increase value';
  @override
  String get diagramBuilderValueInvalid => 'Enter a number above zero';
  @override
  String get diagramBuilderDirection => 'Direction';
  @override
  String get diagramBuilderDirectionDown => 'Down';
  @override
  String get diagramBuilderDirectionRight => 'Right';
  @override
  String get diagramBuilderDirectionUp => 'Up';
  @override
  String get diagramBuilderDirectionLeft => 'Left';
  @override
  String diagramBuilderStepsTab(int count) => 'Steps $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Arrows $count';
  @override
  String get diagramBuilderAddStep => 'Step';
  @override
  String get diagramBuilderAddChoice => 'Choice';
  @override
  String get diagramBuilderAddArrow => 'Arrow';
  @override
  String get diagramBuilderShape => 'Shape';
  @override
  String get diagramBuilderShapeBox => 'Box';
  @override
  String get diagramBuilderShapeRounded => 'Rounded box';
  @override
  String get diagramBuilderShapePill => 'Pill';
  @override
  String get diagramBuilderShapeChoice => 'Choice';
  @override
  String get diagramBuilderShapeCircle => 'Circle';
  @override
  String get diagramBuilderNoSteps => 'No steps yet. Add one below.';
  @override
  String get diagramBuilderNoArrows =>
      'No arrows yet. Join two steps with Arrow.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Delete this step?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Deleting it also deletes the arrows that touch it: $arrows.';
  @override
  String get diagramBuilderEdit => 'Edit';
  @override
  String get diagramBuilderNewArrow => 'New arrow';
  @override
  String get diagramBuilderEditArrow => 'Edit arrow';
  @override
  String get diagramBuilderSwap => 'Swap from and to';
  @override
  String get diagramBuilderLine => 'Line';
  @override
  String get diagramBuilderLineSolid => 'Solid';
  @override
  String get diagramBuilderLineDotted => 'Dotted';
  @override
  String get diagramBuilderLineThick => 'Thick';
  @override
  String get diagramBuilderLineHidden => 'Hidden';
  @override
  String get diagramBuilderEnds => 'Ends';
  @override
  String get diagramBuilderEndsArrow => 'Arrow';
  @override
  String get diagramBuilderEndsBoth => 'Both ways';
  @override
  String get diagramBuilderEndsNone => 'None';
  @override
  String get diagramBuilderEndsCircle => 'Circle';
  @override
  String get diagramBuilderEndsCross => 'Cross';
  @override
  String get diagramBuilderArrowAdd => 'Add arrow';
  @override
  String get diagramBuilderArrowSave => 'Save';
  @override
  String get diagramBuilderAddAfter => 'Add a step after this one';
  @override
  String get diagramBuilderAddBeside => 'Add a step beside this one';

  @override
  String get diagramBuilderDrawingTab => 'Drawing';

  @override
  String get diagramBuilderListTab => 'List';

  @override
  String get diagramBuilderDragToConnect => 'Drag to connect';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Add a participant after this one';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Double circle';
  @override
  String get diagramBuilderShapeSubroutine => 'Subroutine';
  @override
  String get diagramBuilderShapeDatabase => 'Database';
  @override
  String get diagramBuilderShapeHexagon => 'Hexagon';
  @override
  String get diagramBuilderShapeFlag => 'Flag';
  @override
  String get diagramBuilderShapeParallelogram => 'Parallelogram leaning right';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Parallelogram leaning left';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapezoid';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Upside-down trapezoid';
  @override
  String get diagramBuilderColour => 'Color';
  @override
  String get diagramBuilderColourNone => 'None';
  @override
  String get diagramBuilderColourGrey => 'Gray';
  @override
  String get diagramBuilderColourRed => 'Red';
  @override
  String get diagramBuilderColourOrange => 'Orange';
  @override
  String get diagramBuilderColourYellow => 'Yellow';
  @override
  String get diagramBuilderColourGreen => 'Green';
  @override
  String get diagramBuilderColourTeal => 'Teal';
  @override
  String get diagramBuilderColourBlue => 'Blue';
  @override
  String get diagramBuilderColourPurple => 'Purple';
  @override
  String get diagramBuilderColourOther => 'Other…';
  @override
  String get diagramBuilderColourCustom => 'Custom';
  @override
  String diagramBuilderColourClass(String name) => 'Class: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Groups $count';
  @override
  String get diagramBuilderGroup => 'Group';
  @override
  String get diagramBuilderGroupNone => 'No group';
  @override
  String get diagramBuilderGroupNew => 'New group';
  @override
  String diagramBuilderGroupSteps(int count) => 'Steps in it: $count';
  @override
  String get diagramBuilderNoGroups =>
      'No groups yet. A group is a titled frame around some steps.';
  @override
  String get diagramBuilderDirectionAsChart => 'Same as the chart';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Remove this group?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'What is in it stays. The arrows that touch the group go too: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Delete some arrows?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'An arrow cannot touch an empty group, nor join a group to what is '
      'inside it. Arrows to delete: $arrows.';
  @override
  String get diagramBuilderKept => 'Kept as written';
  @override
  String diagramBuilderKeptAfter(String name) => 'After: $name';
  @override
  String get diagramBuilderKeptAtStart => 'At the start';
  @override
  String get diagramBuilderBlock => 'Block';
  @override
  String get diagramBuilderBlockAlt => 'Alternatives';
  @override
  String get diagramBuilderBlockOpt => 'Optional';
  @override
  String get diagramBuilderBlockLoop => 'Loop';
  @override
  String get diagramBuilderBlockPar => 'In parallel';
  @override
  String get diagramBuilderBlockCritical => 'Critical';
  @override
  String get diagramBuilderBlockBreak => 'Break';
  @override
  String get diagramBuilderBlockRect => 'Shaded background';
  @override
  String get diagramBuilderBlockSection => 'Section';
  @override
  String get diagramBuilderBlockAddSection => 'Add a section';
  @override
  String diagramBuilderBlockEnd(String block) => 'End of block: $block';
  @override
  String get diagramBuilderBlockWrap => 'Put in a block';
  @override
  String get diagramBuilderActivationStart => 'Becomes active';
  @override
  String get diagramBuilderActivationEnd => 'No longer active';
  @override
  String get diagramBuilderActivity => 'Activity';
  @override
  String get diagramBuilderActivityNone => 'No change';
  @override
  String get diagramBuilderActivityReceiver => 'The receiver becomes active';
  @override
  String get diagramBuilderActivitySender => 'The sender is no longer active';
  @override
  String get diagramBuilderActivityStray =>
      'It was not active here, so other Mermaid apps refuse this diagram.';
  @override
  String get diagramBuilderNumbering => 'Message numbers';
  @override
  String get diagramBuilderNumberingOn => 'Shown from here';
  @override
  String get diagramBuilderNumberingOff => 'Hidden from here';
  @override
  String get diagramBuilderNumberingStart => 'First number';
  @override
  String get diagramBuilderNumberingStep => 'Count by';
  @override
  String get diagramBuilderBox => 'Box';
  @override
  String get diagramBuilderBoxNone => 'No box';
  @override
  String get diagramBuilderBoxNew => 'New box';
  @override
  String get diagramBuilderParticipants => 'Who takes part';
  @override
  String get diagramBuilderParticipant => 'Participant';
  @override
  String get diagramBuilderActor => 'Actor';
  @override
  String get diagramBuilderName => 'Name';
  @override
  String get diagramBuilderMoveLeft => 'Move left';
  @override
  String get diagramBuilderMoveRight => 'Move right';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'Remove this participant?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Removing it also removes the messages and notes that name it: $count.';
  @override
  String get diagramBuilderRemove => 'Remove';
  @override
  String get diagramBuilderMessages => 'Messages, in order';
  @override
  String get diagramBuilderNoMessages => 'No messages yet.';
  @override
  String get diagramBuilderAddMessage => 'Message';
  @override
  String get diagramBuilderAddNote => 'Note';
  @override
  String get diagramBuilderReply => 'Reply';
  @override
  String get diagramBuilderMessageKind => 'Arrow style';
  @override
  String get diagramBuilderMsgRequest => 'Request';
  @override
  String get diagramBuilderMsgLine => 'Line';
  @override
  String get diagramBuilderMsgDashedLine => 'Dashed line';
  @override
  String get diagramBuilderMsgCross => 'Cross';
  @override
  String get diagramBuilderMsgDashedCross => 'Dashed cross';
  @override
  String get diagramBuilderMsgAsync => 'Asynchronous';
  @override
  String get diagramBuilderMsgDashedAsync => 'Dashed asynchronous';
  @override
  String get diagramBuilderNotePlacement => 'Where';
  @override
  String get diagramBuilderNoteLeft => 'Left of';
  @override
  String get diagramBuilderNoteRight => 'Right of';
  @override
  String get diagramBuilderNoteOver => 'Over';
  @override
  String get diagramBuilderNoteAcross => 'Across to';
  @override
  String get diagramBuilderNoteAcrossNone => 'Just one';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Edit flowchart';
  @override
  String get diagramBuilderEditTitleSequence => 'Edit sequence diagram';
  @override
  String get diagramBuilderEditTitlePie => 'Edit pie chart';
  @override
  String get diagramBuilderSave => 'Save';
  @override
  String get diagramEdit => 'Edit diagram';
  @override
  String get diagramEditAsText => 'Edit as text';
  @override
  String get diagramSaveImage => 'Save as image';
  @override
  String get diagramRefusedTitle => 'This diagram cannot be edited here';
  @override
  String diagramRefusedLine(int line, String reason) => 'Line $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'This diagram has too many rows to edit comfortably here. Edit it as '
      'text.';
  @override
  String get diagramRefusedNested =>
      'This diagram sits inside a quote or a list, where the builder cannot '
      'reach it. Edit it as text.';
  @override
  String get diagramChangedTitle => 'The diagram changed';
  @override
  String get diagramChangedBody =>
      'The diagram in the note is not the one you opened: it was changed in '
      'the meantime. Saving would overwrite that change.';
  @override
  String get diagramChangedAddBelow => 'Add below as a new diagram';
  @override
  String get diagramIssueComment =>
      'It has a comment (a line that starts with %%).';
  @override
  String get diagramIssueDirective => 'It has a %%{ }%% directive.';
  @override
  String get diagramIssueFrontMatter => 'It has a front matter block (---).';
  @override
  String get diagramIssueStyling =>
      'It has a style line the builder cannot match to what it styles (class '
      'or linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'It has a subgraph the builder cannot keep: one with a name already '
      'used, an empty one with an arrow to it, or a direction outside any '
      'subgraph.';
  @override
  String get diagramIssueBlock =>
      'It has an else, and, option or end that does not match its block.';
  @override
  String get diagramIssueGroup =>
      'It has a box that is empty, or that holds more than participants side '
      'by side.';
  @override
  String get diagramIssueLifeline =>
      'A participant is created or destroyed along the way (create or '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'It has accessibility text that the builder does not keep.';
  @override
  String get diagramIssueEdge =>
      'An arrow is written in a style the builder does not offer.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Something is defined twice, in two different ways.';
  @override
  String get diagramIssueMessageArrow =>
      'A message uses an arrow the builder does not offer.';
  @override
  String get diagramIssueNotePlacement =>
      'A note sits on participants in a way the builder does not offer.';
  @override
  String get diagramIssueIdentifier => 'An id cannot be kept as it is.';
  @override
  String get diagramIssueValue => 'A slice has a value that is not above zero.';
  @override
  String get diagramIssueUnknownStatement =>
      'The builder does not know this statement.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid cannot read this line.';
  @override
  String get diagramIssueWrongKind =>
      'The builder has no form for this kind of diagram.';
  @override
  String get diagramIssueNotEquivalent =>
      'The builder could not write this diagram back exactly as it is drawn.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Needs the caret in a pie chart, flowchart or sequence diagram';
  @override
  String get commandNeedReadsAloud => 'Needs a device that can read aloud';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Page $page of $pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Pages $first–$last of $pages · $percent%';
  @override
  String get comicLookTitle => 'Comic appearance';
  @override
  String get comicMoreTooltip => 'More for this comic';
  @override
  String get comicProgressHint => 'Tap or drag to go to a page';
  @override
  String get comicAppliesTo => 'Applies to';
  @override
  String get comicScopeThis => 'This comic';
  @override
  String get comicScopeLibrary => 'All comics in this library';
  @override
  String get comicScopeDevice => 'All comics opened from outside';
  @override
  String comicScopeThisHint(String name) =>
      '$name: these choices apply only here.';
  @override
  String get comicScopeLibraryHint =>
      'The starting point of every comic in this library.';
  @override
  String get comicScopeDeviceHint =>
      'The starting point of every comic opened from outside a library, on '
      'this device.';
  @override
  String get comicModeTitle => 'Reading';
  @override
  String get comicModePages => 'One page at a time';
  @override
  String get comicModeStream => 'Continuous stream';
  @override
  String get comicWidthTitle => 'Page width';
  @override
  String get comicWidthAutomatic => 'Automatic';
  @override
  String get comicWidthCustom => 'Custom';
  @override
  String get comicWidthWindow => 'Whole window';
  @override
  String get comicWidthHint => 'On a narrower screen the pages fill it.';
  @override
  String get comicAxisTitle => 'Pages turn';
  @override
  String get comicAxisHorizontal => 'Horizontally';
  @override
  String get comicAxisVertical => 'Vertically';
  @override
  String get comicDirectionTitle => 'Direction';
  @override
  String get comicDirectionLtr => 'Left to right';
  @override
  String get comicDirectionRtl => 'Right to left';
  @override
  String get comicSpreadsTitle => 'Two-page spreads';
  @override
  String get comicSpreadsNever => 'Never';
  @override
  String get comicSpreadsWide => 'On a wide screen';
  @override
  String get comicSpreadsAlways => 'Always';
  @override
  String get comicCoverAloneTitle => 'The cover alone';
  @override
  String get comicCoverAloneHint =>
      'Shifts the pairs by a page, if the double pages do not line up.';
  @override
  String get comicRecognisedManga => 'Recognised as a manga from its ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Recognised as a webtoon';
  @override
  String get comicRecognisedStrips => 'Its pages are long strips';
  @override
  String get comicUseLibraryLook => "Use the library's look";
  @override
  String get comicUseDeviceLook =>
      'Use the look of the comics opened from outside';
  @override
  String get comicLookSubtitle => 'Pages or stream, direction, theme';
  @override
  String comicPageLabel(int page) => 'Page $page';
  @override
  String get comicCopyAreaLink => 'Copy link to this area';
  @override
  String get annotationPictureHint =>
      'The picture goes into the note, saved in the '
      'attachments folder, with the link back here.';
  @override
  String get annotationPictureFailed =>
      'No picture could be made for this annotation.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Catalogs';
  @override
  String get shelfYourLibrary => 'your library';
  @override
  String get featureOffCatalogs => 'Off: only the library’s own books';
  @override
  String get shelfAddCatalog => 'Add catalog';
  @override
  String get shelfNoCatalogs => 'No catalogs yet. Add one to browse its books.';
  @override
  String get catalogEdit => 'Edit';
  @override
  String get catalogEditTitle => 'Edit catalog';
  @override
  String get catalogRemove => 'Remove';
  @override
  String catalogRemoveTitle(String name) => 'Remove “$name”?';
  @override
  String get catalogRemoveBody =>
      'The catalog is removed from the library on every device, and its '
      'password from this one. Books already downloaded stay.';
  @override
  String get catalogAddressLabel => 'Catalog address';
  @override
  String get catalogName => 'Name';
  @override
  String get catalogPasswordNote =>
      "The password stays on this device, in the system's secure storage. The "
      "catalog's name, address and user travel with the library: other "
      'devices ask only for the password.';
  @override
  String get catalogTry => 'Try';
  @override
  String get catalogAdd => 'Add';
  @override
  String get catalogPlainWarning =>
      'The address is http://: the password and the books travel unencrypted. '
      'That is fine on a home network or a VPN.';
  @override
  String catalogFound(String title) => 'OPDS catalog “$title”.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS catalog “$title”. It asks for a user and password.';
  @override
  String get catalogNeedsCredentials =>
      'The catalog asks for a user and password.';
  @override
  String get catalogCredentialsRefused =>
      'The catalog did not accept this user and password.';
  @override
  String get catalogNotOpds =>
      'This address answers, but not with an OPDS catalog.';
  @override
  String get catalogNotFound => 'There is nothing at this address.';
  @override
  String get catalogUnreachable => 'The catalog could not be reached.';
  @override
  String get catalogAddressEmpty => "Type the catalog's address.";
  @override
  String get catalogAddressScheme =>
      'The address must start with http:// or https://.';
  @override
  String get catalogAddressCredentials =>
      'Leave the user and password out of the address: they have their own '
      'fields.';
  @override
  String get catalogAddressInvalid => 'This is not a web address.';
  @override
  String catalogPasswordTitle(String name) => 'Password for “$name”';
  @override
  String catalogPasswordPrompt(String user) =>
      'This device has no password for $user yet. It stays here, in the '
      "system's secure storage.";
  @override
  String get catalogEnterPassword => 'Enter password';
  @override
  String get catalogBack => 'Back';
  @override
  String get catalogSearchHint => 'Search this catalog';
  @override
  String get catalogEmpty => 'Nothing here.';
  @override
  String get catalogMoreFailed => 'The next page could not be loaded.';
  @override
  String get catalogStateDrm => 'Protected by DRM: Niman cannot open it';
  @override
  String get catalogStateNoFormat => 'No format that Niman can open';
  @override
  String catalogDownloading(String percent) => 'Downloading $percent%';
  @override
  String get catalogDownloadingUnknown => 'Downloading…';
  @override
  String get catalogFormats => 'Format';
  @override
  String get catalogFormatNoOpen => 'does not open in Niman';
  @override
  String catalogFromCatalog(String name) => 'From the catalog $name';
  @override
  String get catalogDownloadIntoLibrary => 'Download into the library';
  @override
  String get tabShelf => 'Books';
  @override
  String get shelfInLibrary => 'In the library';
  @override
  String shelfFromCatalog(String name) => 'from $name';
  @override
  String get shelfFromACatalog => 'from a catalog';
  @override
  String get shelfReading => 'Reading';
  @override
  String get shelfAll => 'All';
  @override
  String get shelfFound => 'Found';
  @override
  String get shelfUnread => 'Unread';
  @override
  String get shelfRead => 'Read';
  @override
  String get shelfComics => 'Comics';
  @override
  String get shelfKind => 'Format';
  @override
  String get shelfState => 'Reading state';
  @override
  String get shelfRating => 'Rating';
  @override
  String get shelfRatingAny => 'Any rating';
  @override
  String get shelfRated => 'Rated';
  @override
  String get shelfUnrated => 'Not rated';
  @override
  String shelfStarsAtLeast(int stars) => '$stars stars or more';
  @override
  String shelfStars(int stars) => '$stars out of 5 stars';

  @override
  String shelfChapters(int count) => '$count ch.';
  @override
  String get shelfWithReview => 'With a review';
  @override
  String get shelfWithHighlights => 'With highlights';
  @override
  String get shelfOrigin => 'Origin';
  @override
  String get shelfOriginAny => 'Any origin';
  @override
  String get shelfInFolderOnly => 'In the folder only';
  @override
  String get shelfAuthor => 'Author';
  @override
  String get shelfAuthorAny => 'Any author';
  @override
  String get shelfSeries => 'Series';
  @override
  String get shelfSeriesAny => 'Any series';
  @override
  String get shelfFindName => 'Find a name';
  @override
  String get shelfYourRating => 'Your rating';
  @override
  String get shelfRatingHint => 'Tap the chosen star again to clear it';
  @override
  String get shelfReview => 'Review';
  @override
  String get shelfReviewHint => 'What did you make of it?';
  @override
  String get shelfReviewWhere =>
      "Kept at the top of the book's annotation note";
  @override
  String shelfReadOn(String date) => 'Read on $date';
  @override
  String get shelfMarkRead => 'Mark as read';
  @override
  String get shelfMarkUnread => 'Mark as unread';
  @override
  String get shelfReadAgain => 'Read again from the start';
  @override
  String get shelfBookDetails => 'About the book';
  @override
  String get shelfVerdictFailed => "The book's note could not be written";
  @override
  String get shelfSaveCopy => 'Save a copy…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Failed for $failed of $total books';
  @override
  String get shelfTrashOff =>
      'The trash is off: a book deleted here could not come back';
  @override
  String get shelfOpenPlace => 'Open the place';
  @override
  String get shelfSearch => 'Search the books';
  @override
  String get shelfSearchHint => 'Title or author';
  @override
  String get shelfSort => 'Sort by';
  @override
  String get shelfSortLastRead => 'Last read';
  @override
  String get shelfSortUnread => 'Unread first';
  @override
  String get shelfSortTitle => 'Title';
  @override
  String get shelfSortAdded => 'Date added';
  @override
  String get shelfSortChapters => 'Chapters';
  @override
  String get shelfFilters => 'Filters';
  @override
  String get shelfClearFilters => 'Clear filters';
  @override
  String get shelfNoBooks =>
      "No books yet. The library's EPUBs, PDFs and comics show up here.";
  @override
  String get shelfNoMatch => 'No book matches these filters.';
  @override
  String get shelfLoadFailed => 'The books could not be read.';
  @override
  String get catalogStorageFull => 'There is no room left on this device.';
  @override
  String get catalogStorageFailed => "The library's folder cannot be written.";
  @override
  String get catalogDownloadNotBook => 'The catalog did not send a book.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '“$title” was not downloaded. $reason';
  @override
  String get booksFolderDefault => 'Books';
  @override
  String get unknownAuthorFolder => 'Unknown author';
  @override
  String get catalogDownloadFolderTitle => 'Download folder';
  @override
  String get catalogDownloadFolderHint =>
      'Books go here, one folder per author.';
  @override
  String get catalogReadOnline => 'Read online';
  @override
  String get catalogPageNotPicture => 'The catalog did not send a picture.';
  @override
  String get catalogPagesNotListed =>
      'The catalog did not list the pages of this comic.';
  @override
  String get catalogPublicTitle => 'Public catalogs';
  @override
  String get catalogPublicAdded => 'Added';
  @override
  String get catalogPublicGutenberg =>
      'Free public-domain books, in many languages';
  @override
  String get catalogPublicTextos => 'Free classics of literature, in Spanish';
  @override
  String get catalogPublicWolneLektury =>
      'Free Polish literature and school readings';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Format';
  @override
  String get convertHow => 'How';
  @override
  String get convertWhere => 'Where';
  @override
  String get convertHowBooks => 'How, for the books';
  @override
  String get convertHowFile => 'One file per note';
  @override
  String get convertHowFileDetail => 'Subfolders stay as they are';
  @override
  String get convertHowBook => 'One book';
  @override
  String get convertHowBookDetail => 'Each note is a chapter';
  @override
  String get convertHowZip => 'Everything in one zip';
  @override
  String get convertHowZipDetail => 'One file to send';
  @override
  String get convertHowOnePdf => 'One PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Each note on a new page, the contents first';
  @override
  String get convertReasonPdfTooLarge =>
      'The notes are too large for one PDF. Make a zip.';
  @override
  String get convertPerChapterBooks => 'A folder for each book';
  @override
  String get convertWhereOutsideFiles =>
      'In a new folder, in a place you choose';
  @override
  String get convertWhereOutsideMixed =>
      "Only the notes' files; books and pages become notes of the library";
  @override
  String convertWhereLibraryAt(String folder) => 'In $folder · tap to change';
  @override
  String get convertWhereBeside => 'Beside the originals';
  @override
  String get convertWhereBesideDetail => 'Each result next to its file';
  @override
  String convertLeftOut(String names) => 'Nothing to convert, left out: $names';
  @override
  String convertKindNotes(int n) => 'Notes: $n';
  @override
  String convertKindBooks(int n) => 'Books: $n';
  @override
  String convertKindPages(int n) => 'Web pages: $n';
  @override
  String get convertOriginalsStay => 'The originals stay where they are.';
  @override
  String get convertCounting => 'Counting the notes…';
  @override
  String get convertNoNotes => 'There is no note to convert here.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'The file could not be read.';
  @override
  String get convertReasonPrint => 'The page could not be printed.';
  @override
  String get convertReasonOther => 'Something went wrong with this file.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Stop';
  @override
  String get convertStopping => 'Stopping…';
  @override
  String get convertPaused => 'Paused while the app is in the background';
  @override
  String get convertPreparing => 'Preparing…';
  @override
  String get convertBusy => 'Another conversion is already running.';
  @override
  String get convertReportDone => 'Conversion done';
  @override
  String get convertReportProblems => 'Some files were not converted';
  @override
  String get convertReportStopped => 'Conversion stopped';
  @override
  String get convertReportNone => 'Nothing was converted';
  @override
  String convertReportConverted(int n) => 'Converted: $n';
  @override
  String convertReportIn(String place) => 'In $place';
  @override
  String convertReportFailed(int n) => 'Not converted: $n';
  @override
  String convertReportNotReached(int n) => 'Not reached: $n';
  @override
  String get convertReportDiskFull =>
      'The disk is full, so the rest was not converted.';
  @override
  String get convertReportNoEngine =>
      'The PDF printer is gone, so the rest was not converted.';
  @override
  String get convertClose => 'Close';
  @override
  String get convertNeedsLibrary => 'Open a library to convert files.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Conversion failed: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Convert…';
  @override
  String get convertLibraryCommand => 'Convert library…';
  @override
  String get convertBookCommand => 'Convert a book…';
  @override
  String get convertPageCommand => 'Convert a web page…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Attachments';
  @override
  String get attachmentsManage => 'Manage attachments';
  @override
  String get attachmentsManageSubtitle =>
      'Every file of the library, with its size and the notes that use it';
  @override
  String attachmentsSummary(int count, String size) =>
      '$count ${count == 1 ? 'file' : 'files'}, $size';
  @override
  String get attachmentsNone => 'No attachments yet';
  @override
  String get attachmentsImages => 'Images';
  @override
  String get attachmentsAudio => 'Audio';
  @override
  String get attachmentsDocuments => 'Documents';
  @override
  String get attachmentsOther => 'Other';
  @override
  String get attachmentsUnused => 'Unused';
  @override
  String get attachmentsDuplicates => 'Duplicates';
  @override
  String attachmentUsedIn(int notes) =>
      'Used in $notes ${notes == 1 ? 'note' : 'notes'}';
  @override
  String attachmentNotes(int notes) =>
      '$notes ${notes == 1 ? 'note' : 'notes'}';
  @override
  String get attachmentNotUsed => 'Not used';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      '$count unused ${count == 1 ? 'file' : 'files'}, $size';
  @override
  String get attachmentsUnusedNone => 'Every file is used';
  @override
  String get attachmentsUnusedWait =>
      'The library is still being read. Unused files are listed once it is '
      'done.';
  @override
  String get attachmentsUnusedBooks =>
      'Books, PDFs and comics are never listed here.';
  @override
  String get attachmentNoUse => 'No use found';
  @override
  String get attachmentsCheckFirst => 'Check first';
  @override
  String get attachmentsCheckFirstHint =>
      'No link points here, but a note has the name in its text.';
  @override
  String attachmentNamedIn(String note) => 'Named in $note';
  @override
  String get attachmentNamedInTrash => 'Named in a note in the trash';
  @override
  String attachmentsTrashed(int count) => 'Moved to trash: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      'Delete $count ${count == 1 ? 'file' : 'files'} for good ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'The trash is off in this library, so they cannot be brought back. '
      'Older versions of the notes are not looked at: one may still name them.';
  @override
  String attachmentsKept(int count) =>
      'Kept, because something uses them: $count';
  @override
  String get attachmentsNotSaved =>
      'An open note could not be saved, so nothing was moved.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      '$groups ${groups == 1 ? 'group' : 'groups'}, $size to gain';
  @override
  String get attachmentsDuplicatesHint =>
      'Files of the same size are read and compared.';
  @override
  String get attachmentsDuplicatesFind => 'Find duplicates';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Reading $done of $total files';
  @override
  String get attachmentsDuplicatesNone => 'No file is there twice';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count identical files, $size each';
  @override
  String get attachmentKeepOne => 'Keep one';
  @override
  String get attachmentsKeepOneHint =>
      'The notes that use the other copies are pointed at the one you keep, '
      'and the copies go to the trash.';
  @override
  String get attachmentsStayTitle => 'Some copies stay';
  @override
  String get attachmentUsedElsewhere => 'Used outside the notes';
  @override
  String get attachmentNameUnsure => 'Its name could not be looked for';
  @override
  String get attachmentsUnusedUnread =>
      'Not every file could be read, so it cannot be told which ones are '
      'unused. Nothing was moved.';
  @override
  String attachmentFrees(String size) => 'Frees $size';
  @override
  String get attachmentStayLink => 'A link to it could not be changed';
  @override
  String get attachmentStayNamed => 'A text still has its name';
  @override
  String get attachmentStayChanged => 'It is no longer the same file';
  @override
  String get attachmentStayFile => 'The file could not be moved';
  @override
  String attachmentsUndoLeft(int count) => 'Could not be put back: $count';
  @override
  String attachmentsUnread(int count) => 'Could not be read: $count';

  @override
  String get renameRulesTitle => 'Rename with rules';

  @override
  String get renameRulesHint => 'The rules are applied from the top down.';

  @override
  String get renameRulesRecipe => 'Recipe';

  @override
  String get renameRulesRecipeDateFirst => 'Date first';

  @override
  String get renameRulesRecipeNumbered => 'Numbered in order';

  @override
  String get renameRulesRecipeAuthorFirst => 'Author first';

  @override
  String get renameRulesRecipeNone => 'No rules';

  @override
  String get renameRulesRecipeSave => 'Save as a recipe';

  @override
  String get renameRulesRecipeDelete => 'Delete the recipe';

  @override
  String get renameRulesRuleClean => 'Clean up';

  @override
  String get renameRulesRuleDate => 'Date';

  @override
  String get renameRulesRuleCase => 'Capitals';

  @override
  String get renameRulesRuleNumber => 'Numbering';

  @override
  String get renameRulesCleanUnderscores => 'Underscores to spaces';

  @override
  String get renameRulesCleanSpaces => 'Extra spaces';

  @override
  String get renameRulesCleanCopies => 'The “(1)” of copies';

  @override
  String get renameRulesCleanAccents => 'Accents';

  @override
  String get renameRulesDateFormat => 'Write it as';

  @override
  String get renameRulesDateNone => 'Take it out';

  @override
  String get renameRulesPlace => 'Where';

  @override
  String get renameRulesPlaceStart => 'At the start';

  @override
  String get renameRulesPlaceEnd => 'At the end';

  @override
  String get renameRulesPlaceStay => 'Where it is';

  @override
  String get renameRulesCaseSentence => 'First letter capital';

  @override
  String get renameRulesCaseTitle => 'Each Word Capital';

  @override
  String get renameRulesCaseLower => 'all small letters';

  @override
  String get renameRulesCaseUpper => 'ALL CAPITALS';

  @override
  String get renameRulesFindBroken =>
      'The expression is not complete: the rule waits.';

  @override
  String get renameRulesTooSlow => 'The expression takes too long: change it.';

  @override
  String get renameRulesNumberFrom => 'Start from';

  @override
  String get renameRulesNumberDigits => 'Digits';

  @override
  String get renameRulesTwins => 'If two files would have the same name';

  @override
  String get renameRulesTwinsNumber => 'Add 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Keep the old name';

  @override
  String get renameRulesTwinNumbered => 'Name taken: numbered';

  @override
  String get renameRulesTwinLeft => 'Name taken: left as it is';

  @override
  String renameRulesLinksFollow(int count) => 'Links that will follow: $count';

  @override
  String get renameRulesNothing => 'No name changes';

  @override
  String renameRulesDone(int count) => 'Renamed: $count';

  @override
  String get renameRulesUndoAll => 'Undo all';

  @override
  String get renameRulesUndone => 'The names are back as they were.';

  @override
  String get renameRulesRules => 'Rules';

  @override
  String get renameRulesExample => 'From an example';

  @override
  String get renameRulesExampleHint =>
      'Write how you want one name: Niman finds the rules that give it.';

  @override
  String get renameRulesExampleAnother => 'Another example';

  @override
  String get renameRulesExampleFound => 'Rules found';

  @override
  String get renameRulesExampleNone =>
      'No rule gives this name: it is only for this file.';

  @override
  String get renameRulesExampleEdit => 'Edit the rules';

  @override
  String get renameRulesEmpty => 'No rule: choose a recipe, or add one.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman server';
  @override
  String get srvPreview =>
      'The Niman server is new: it works, but it is still being tried out. '
      'Your files stay on every device as always; keep a backup of them.';
  @override
  String get srvAddress => 'Address or link';
  @override
  String get srvAddressAbout =>
      'The address of your own server, or a link someone gave you: an '
      'invitation, or one made on another device of yours.';
  @override
  String get srvContinue => 'Continue';
  @override
  String get srvSetupAbout =>
      'This server is new. It printed a setup code when it started: whoever '
      'enters it owns the server.';
  @override
  String get srvSetupCode => 'Setup code';
  @override
  String get srvYourName => 'Your name, as others see it';
  @override
  String get srvRecoverAbout =>
      'This server is already in use. To enter with this device, make a link '
      'on another device of yours (Sync, “Your devices”, “Add a device”), or '
      'enter your recovery code here.';
  @override
  String srvInvited(String from, String title) =>
      '$from shares “$title” with you';
  @override
  String get srvJoinMerges =>
      'What is in this library and what is on the server become one. Nothing '
      'is deleted: where a file differs, you choose.';
  @override
  String get srvChooseLibrary => 'Which library';
  @override
  String get srvNewLibrary => 'This library, new on the server';
  @override
  String srvCopiedLibrary(String path) =>
      'A copy of the library as it was: $path';
  @override
  String get srvRecoveryTitle => 'Recovery code';
  @override
  String get srvRecoveryBody =>
      'Your notes are encrypted, and the server cannot open them. If you lose '
      'all your devices, this code is the only way back in. Write it on '
      'paper; whoever has it can read everything.';
  @override
  String get srvRecoveryKept => 'I have written it down';
  @override
  String get srvRecoveryAbout =>
      'The only way back in if you lose all your devices';
  @override
  String get srvRecoveryMissing =>
      'Not written down yet: without it, losing your devices means losing '
      'what is on the server';
  @override
  String get srvLinkQr => 'The link as a QR code';
  @override
  String get srvRoleOwner => 'Owner';
  @override
  String get srvRoleOwnerAbout => 'Reads, writes and decides who else is in';
  @override
  String get srvRoleEditor => 'Can write';
  @override
  String get srvRoleEditorAbout => 'Reads and changes everything';
  @override
  String get srvRoleReader => 'Can read';
  @override
  String get srvRoleReaderAbout => 'Reads, and cannot change anything';
  @override
  String get srvPeople => 'People';
  @override
  String srvYou(String name) => '$name (you)';
  @override
  String get srvThroughLibrary => 'from the library';
  @override
  String get srvInvite => 'Invite someone';
  @override
  String get srvInviteAbout => 'A link for one person, good for three days';
  @override
  String get srvInviteRole => 'What may they do?';
  @override
  String srvInviteTitle(String title) => 'Invitation to “$title”';
  @override
  String get srvInviteBody =>
      'Send this link to one person: it works once, within three days. They '
      'paste it in Niman, under Sync, Niman server.';
  @override
  String get srvChangeRole => 'Change what they may do';
  @override
  String srvRemovePersonTitle(String name) => 'Remove $name?';
  @override
  String get srvRemovePersonBody =>
      'From now on they receive nothing new. What they already have on their '
      'devices stays there.';
  @override
  String get srvLeave => 'Leave this library';
  @override
  String get srvLeaveAbout =>
      'It stops syncing with this device. Your files here stay.';
  @override
  String get srvDevices => 'Your devices';
  @override
  String get srvDevicesAbout => 'Add another, or remove one you lost';
  @override
  String get srvThisDevice => 'This device';
  @override
  String get srvUnnamedDevice => 'A device with no name';
  @override
  String srvSeen(String when) => 'Last here: $when';
  @override
  String get srvAddDevice => 'Add a device';
  @override
  String get srvAddDeviceAbout =>
      'A link for another device of yours, good for half an hour';
  @override
  String get srvAddDeviceBody =>
      'Open Niman on the other device, under Sync, Niman server, and paste '
      'this link, or frame it with the camera. It gives access to everything '
      'you have on the server: do not send it to anyone.';
  @override
  String get srvRemoveDevice => 'Remove this device';
  @override
  String get srvRemoveDeviceBody =>
      'It can no longer sync, and your keys are changed. You get a new '
      'recovery code: the old one stops working.';
  @override
  String get srvConnected => 'Connected';
  @override
  String get srvNotConnected => 'Not connected';
  @override
  String get srvSharedFolder => 'Shared folder';
  @override
  String get srvSharedNote => 'Shared note';
  @override
  String get srvShareAction => 'Share…';
  @override
  String get srvShare => 'Share';
  @override
  String srvShareTitle(String name) => 'Share “$name”?';
  @override
  String get srvShareFolderBody =>
      'It stays where it is in your library, with everything in it. Then you '
      'invite people, each to read or to write.';
  @override
  String get srvShareNoteBody =>
      'It stays where it is in your library, and the pictures it shows go '
      'with it. Then you invite people, each to read or to write.';
  @override
  String get srvUnshare => 'Stop sharing';
  @override
  String get srvUnshareAbout =>
      'Everyone else loses access; what they already have on their devices '
      'stays there. In your library nothing changes.';
  @override
  String get srvPage => 'The server’s page';
  @override
  String get srvPageAbout =>
      'Status, statistics and settings of the server, in the browser';
  @override
  String get srvLiveTitle => 'Write together live';
  @override
  String get srvLiveAbout =>
      'While a note is open in two places, each sees the other’s letters and '
      'cursor';
  @override
  String srvLiveWith(String names) => 'Here now: $names';
  @override
  String get srvReadOnly => 'You can read this note, not change it';
  @override
  String get srvPlainTitle => 'Readable copy on the server';
  @override
  String get srvPlainAbout =>
      'The server also writes the files in a folder, to open and back up. '
      'Whoever runs the server can read them.';
  @override
  String get srvPlainOff =>
      'The folder is deleted from the server, and the library gets a new key.';
  @override
  String get srvVersions => 'On the server';
  @override
  String get srvVersionsAbout => 'Versions from every device';
  @override
  String get srvDeleted => 'Deleted on the server';
  @override
  String get srvDeletedAbout => 'Files deleted from any device, to take back';
  @override
  String srvRestored(String path) => 'Restored: $path';
  @override
  String get srvEraseBody =>
      'The file and all its versions are deleted from the server, and nobody '
      'can take them back.';
  @override
  String get srvNothing => 'Nothing here';
  @override
  String get srvErrorOffline => 'The server does not answer.';
  @override
  String get srvErrorNoAccount =>
      'The server does not know this device, or no longer.';
  @override
  String get srvErrorLinkGone =>
      'This link was already used, or is too old. Ask for another.';
  @override
  String get srvErrorWrongCode => 'This code is not good, or no longer.';
  @override
  String get srvErrorWrongRecovery =>
      'This is not a recovery code of this server.';
  @override
  String get srvErrorAlreadySetUp => 'This server already has an owner.';
  @override
  String get srvErrorAlreadyIn => 'You are already in.';
  @override
  String get srvErrorLastOwner =>
      'There must be at least one owner. Make someone else an owner first.';
  @override
  String get srvErrorCreating =>
      'On this server only its owner may add libraries. Ask for an invitation.';
  @override
  String get srvErrorFull => 'The library has no space left on the server.';
  @override
  String get srvErrorSharedAlready =>
      'Something in it is already shared. Stop sharing that first.';
  @override
  String get srvErrorRights => 'You may not do this here.';
  @override
  String get srvErrorVersion =>
      'The app and the server are too far apart. Update the older one.';
  @override
  String get srvErrorNotAServer => 'There is no Niman server at this address.';
  @override
  String srvErrorOther(String why) => 'It did not work: $why';
  @override
  String get sealTitle => 'Encryption on this device';
  @override
  String get sealAbout =>
      'The files of this library are encrypted on this device, and only Niman '
      'opens them, with a password.';
  @override
  String get sealAboutOthers =>
      'Other programs can no longer open them here, and the names of files '
      'and folders can still be read. Your other devices and the server do '
      'not change.';
  @override
  String get sealAboutForget =>
      'Without the password nobody can open these files again. Write it down.';
  @override
  String get sealAboutLess =>
      'Widgets show nothing of this library, and reminders do not say what '
      'they are about.';
  @override
  String get sealAgain => 'The password again';
  @override
  String get sealDiffer => 'The two passwords are not the same.';
  @override
  String get sealShort => 'Use at least 8 characters.';
  @override
  String get sealWrong => 'This is not the password.';
  @override
  String get sealKeep => 'Open without asking on this device';
  @override
  String get sealKeepAbout =>
      'The key is kept by the system. Whoever can use this device can open '
      'the library.';
  @override
  String get sealStart => 'Encrypt the library';
  @override
  String get sealWorking => 'Encrypting the files';
  @override
  String get sealOpening => 'Removing the encryption';
  @override
  String get sealWait =>
      'Leave Niman open. If it is stopped, nothing is lost: it goes on the '
      'next time the library is opened.';
  @override
  String sealProgress(String done, String all) => '$done of $all files';
  @override
  String get sealDone => 'The library is encrypted.';
  @override
  String get sealUndone => 'The library is no longer encrypted.';
  @override
  String sealLeft(String files) =>
      'These files could not be changed and are as they were: $files';
  @override
  String sealAsk(String name) => '“$name” is encrypted';
  @override
  String get sealOthers => 'Other libraries';
  @override
  String get sealLock => 'Lock now';
  @override
  String get sealLockAbout =>
      'Closes the library, and asks for the password the next time';
  @override
  String get sealChange => 'Change the password';
  @override
  String get sealNew => 'New password';
  @override
  String get sealChanged => 'The password was changed.';
  @override
  String get sealStop => 'Remove the encryption';
  @override
  String get sealStopAbout =>
      'Whoever can use this device can read the files again.';
  @override
  String get sealReminder => 'A reminder';
  @override
  String get sealReminderAbout => 'Open Niman to read it.';
  @override
  String get sealCopied =>
      'This is a readable copy: what you change in it does not come back to '
      'the library.';
  @override
  String srvOutside(String files) =>
      'Its notes show files that are not in it: $files. Those you share it '
      'with would not see them.';
  @override
  String get srvBringIn => 'Move them into it and share';
  @override
  String get srvShareWithout => 'Share without them';
  @override
  String srvMoveIn(String folder) =>
      '“$folder” is shared: everyone in it will see what you move there.';
  @override
  String srvMoveOut(String folder) =>
      '“$folder” is shared: what you move out of it disappears for those you '
      'share it with.';
  // End of the sync server.
}
