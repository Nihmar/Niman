/// The contract every language file of `ui/strings/` implements.
///
/// One abstract member per user-visible label. A locale that forgets a
/// translation is a compile error, which is what keeps "every label
/// resolves in every locale" true: there is no English fallback to hide
/// behind.
library;

// The members need no per-member docs: their names are the labels', and
// the implementations in `ui/strings/<locale>.dart` answer them.
// ignore_for_file: public_member_api_docs

import 'package:niman/src/holidays/holiday.dart';

/// Every user-visible label, in the language of one implementation.
///
/// Implementations live in `ui/strings/<locale>.dart`, one class per
/// file; `ui/strings.dart` (the `AppStrings` facade) dispatches to the
/// one that matches the active language.
abstract base class Strings {
  const new();

  // Dates written out (template placeholders, T-TPL-01). Indexed from
  // zero: month 1 is [0], and [weekdayNames] is Monday first as
  // `DateTime.weekday` counts: weekday 1 is [0].
  List<String> get monthNames;
  List<String> get monthNamesShort;
  List<String> get weekdayNames;
  List<String> get weekdayNamesShort;

  // Settings: editor toggles.
  String get trashTitle;
  String get trashOpenTitle;
  String get trashUseTitle;
  String get trashSubtitle;
  String get trashAutoEmptyTitle;
  String get trashAutoEmptySubtitle;
  // Zero days = never, the way `historyVersionsValue(0)` is "none".
  String trashAutoEmptyValue(int days);
  String get debugLogsTitle;
  String get debugLogsSubtitle;
  String get lineNumbersTitle;
  String get lineNumbersSubtitle;
  String get readableLineLengthTitle;
  String get readableLineLengthSubtitle;
  String get noteColumnWidthTitle;
  String get noteColumnWidthSubtitle;
  String get keyboardOnOpenTitle;
  String get keyboardOnOpenSubtitle;
  String get editorKindSource;
  String get editorKindWysiwyg;
  String get editorKindSourceSubtitle;
  String get editorKindWysiwygSubtitle;
  String get editorKindLastOn;
  String get settingsFolderToCreate;
  String get settingsFolderOnUse;
  String get settingsFolderIsFile;
  String get settingsFolderUnreadable;
  String get settingsSearchHint;
  String settingsSearchResults(int count);
  String get settingsSearchNothing;
  String get settingsSearchFeaturesHint;
  // What people type in the settings search for a page or a row that is
  // called something else: phrases separated by commas, in the words of the
  // language rather than translated from the English.
  String get settingsWordsThemes;
  String get settingsWordsTextSize;
  String get settingsWordsSpelling;
  String get settingsWordsSync;
  String get settingsWordsShortcuts;
  String get settingsWordsFolders;
  String get settingsWordsClock;
  String get settingsWordsTray;
  String get settingsWordsFeatures;
  String get settingsWordsAbout;
  String get settingsWordsProperties;
  String get settingsWordsOcr;
  String get settingsWordsTranscription;
  String get settingsWordsTrash;
  String get settingsWordsReminders;
  String get settingsWordsNavigation;
  String get settingsWordsStudy;
  String get settingsWordsIndex;
  String get settingsWordsDictionaries;
  String get settingsToggleOn;
  String get settingsToggleOff;
  String settingTurnOnFirst(String setting);
  String get switchToWysiwygTooltip;
  String get switchToSourceTooltip;
  String get switchToSourceLabel;
  String get switchToWysiwygLabel;

  // Settings: the section headings the list is grouped under.
  String get settingsSectionAppearance;
  String get settingsSectionEditor;

  // The Editor area's sections.
  String get settingsEditorLook;
  String get settingsEditorTidy;
  String get settingsSectionReminders;
  String get keyboardShortcutsTitle;

  // Settings home (issue #104): the groups the areas sit under.
  String get settingsGroupApp;
  String settingsGroupLibrary(String name);
  String get settingsGroupLibraryHint;
  String get settingsGroupAppHint;
  String get settingsAreaGeneral;

  /// Under General in the list: what is in it, `tray` where there is one.
  String settingsGeneralHint({required bool tray});
  String get settingsAreaHelp;

  /// Under Help and info in the list: what is in it.
  String get settingsHelpHint;

  /// Under Look and reading in the list, with the readers on.
  String get settingsAppearanceHint;
  String get settingsSectionDiagnostics;
  String get settingsAreaJournal;

  /// Under Journal and calendar in the list, with all it is about on.
  String get settingsJournalHint;
  String get settingsAreaIndex;

  /// Under Index and search in the list, with the search on.
  String get settingsIndexHint;

  /// Over the two ways of reading the notes into the index again.
  String get settingsSectionSearchMisses;
  String get reindexSubtitle;
  String get rebuildIndexSubtitle;
  String get settingsAreaTransfer;
  String get settingsSectionImport;
  String get settingsSectionConvert;
  String get settingsSectionCalendars;

  // Under a settings section: where its rows are kept.
  String get settingsScopeDevice;
  String get settingsScopeLibrary;

  // Under a settings section: where its rows are kept.

  // Settings home rows.
  String get settingsAreaFolders;
  String get settingsAreaTrashHistory;
  String get settingsAreaKeyboardDisabled;
  String get settingsSectionUpdates;
  String get autoUpdateTitle;
  String get autoUpdateSubtitle;
  String get checkForUpdatesTitle;
  String updateAvailableMessage(Object version);
  String get updateUpToDate;
  String get updateNoneFound;
  String get updateCheckFailed;
  String get updateInstallerStarted;
  String updateDownloading(Object percent);
  String get updateLater;
  String get updateInstallPermissionTitle;
  String get updateInstallPermissionBody;
  String get updateOpenSettings;
  String get updateInstallerFailed;
  String get updateInstallPermissionMissing;
  String get updateReleasePage;
  String get updateTestingBuild;
  String get updateFromAppStore;
  String get updateFromReleasePage;
  String get settingsSpellCheckTitle;
  String get settingsSpellCheckSubtitle;
  String get spellCheckDictionaryTitle;
  String get spellCheckDictionarySystem;
  String get spellCheckDictionaryChoiceTitle;
  String get spellCheckDictionaryChoiceSubtitle;
  String get spellCheckNoDictionaries;

  // Spelling review (T-PP-09).
  String get spellCheckTooltip;
  String get spellCheckTitle;
  String get spellCheckEmpty;

  /// The spelling pane's choice of the language a note is checked in
  /// (issue #1470).
  String get spellLanguageLabel;

  /// The choice that leaves the note to the library's own languages.
  String get spellLanguageAuto;

  /// Says a note whose language has no dictionary here is not checked.
  String get spellLanguageMissing;
  String get spellCheckUnavailable;
  String get spellCheckNoSuggestions;
  String spellCheckCount(int count);
  String spellCheckLine(int line);

  /// The context-menu entry that adds a word to the personal dictionary
  /// (issue #60).
  String get addWordToDictionary;
  String get spellCheckIgnore;

  /// The indent width as a row's value, e.g. "4 spaces".
  String indentWidthValue(int spaces);

  // Settings: theme (T-M6-05).
  String get themeBrightnessTitle;
  String get themeBrightnessSubtitle;
  String get themeBrightnessSystem;
  String get themeBrightnessDay;
  String get themeBrightnessNight;
  String get themeTitle;

  /// The settings area the colors live in, and the mark on the
  /// theme in use (issue #269).
  String get settingsSectionThemes;
  String get themesInUse;
  String get themeNewTitle;
  String get themeNewName;
  String get themeNewStartFrom;
  String get themeNewRandom;
  String get themeNameTaken;
  String themeDeleteBody(String name);
  String get themeDuplicate;
  String get themeMenuTooltip;
  String get themeEdit;
  String get themeEditorTitle;
  String get themeEditorChrome;
  String get themeEditorMarkdown;
  String get themeEditorTaskLists;

  /// The section heading over the calendar.txt roles (#730).
  String get themeEditorCalendar;
  // The Add event form (#730): a day's own event is written from it, in
  // the dock's journal pane or a phone's sheet.
  String get calendarNewEvent;
  String get calendarAdd;
  String get calendarEndOptional;
  String get calendarRemindMe;

  /// The lead time before an event, `15 min before`.
  String calendarRemindBefore(int minutes);
  String get calendarLinePreview;

  /// The button that opens the form, `Add event`.
  String get calendarAddEvent;

  /// A phone's event sheet: the way into the file itself, and the
  /// reminder it carries (#730).
  String get calendarOpenInFile;

  /// The reminder's own clock time, `Reminder at 15:15`.
  String calendarReminderAt(String time);

  /// Repeating events (#1191): the form's Ends row with no end, `Never ends`.
  String get calendarEndsNever;

  /// The Ends row with an end, `Ends on 2026-12-31`.
  String calendarEndsOn(String date);

  /// The row of an event's menu that leaves one occurrence out, `Skip`.
  String get calendarSkipAction;

  /// The heading over the three choices an Edit and a Delete of a
  /// repeating event ask, `Edit repeating event`, `Delete repeating event`.
  String get calendarScopeEditTitle;
  String get calendarScopeDeleteTitle;

  /// The three choices: this occurrence, it and every later one, all.
  String get calendarScopeThis;
  String get calendarScopeFollowing;
  String get calendarScopeAll;

  /// The event form's Day row (#1191): the label of the button that moves
  /// an event to another day, `Day`.
  String get calendarEventDay;

  /// Settings › Journal's calendar heading and its one setting (#730):
  /// the times as written, or as a clock in the reader's own zone.
  String get journalCalendarTitle;
  String get journalCalendarNewTabTitle;
  String get journalCalendarNewTabSubtitle;
  String get journalEventTimesTitle;
  String get journalEventTimesSubtitle;
  String get journalEventTimesWritten;
  String get journalEventTimesClock;
  String get themeEditorRolesHint;
  String get themeEditorDiscardTitle;
  String get themeEditorDiscardBody;
  String get themeEditorDiscard;
  String get themeEditorBadColor;
  String get themeExport;
  String themeExportDone(String where);
  String themeFileFailed(String error);
  String get themeImport;
  String get themeImportInvalid;
  String themeImportVersion(int version);
  String themeImportBadRole(String role);
  String get themePaletteSystem;

  // Settings: text size (T-M6-12).
  String get uiTextScaleTitle;
  String get uiTextScaleSubtitle;
  String get noteTextScaleTitle;
  String get noteTextScaleSubtitle;
  String get sourceFontTitle;
  String get sourceFontSubtitle;
  String get sourceFontMonospace;
  String get sourceFontSansSerif;
  String get sourceFontSerif;
  String get epubLookTitle;
  String get epubLookSubtitle;
  String get epubSameAsApp;
  String get epubFontTitle;
  String get epubFontSerif;
  String get epubFontSans;
  String get epubFontMono;
  String get epubTextSizeTitle;

  // Books: reading progress (#1275).
  String epubProgressBook(int percent, int chapter, int chapters);
  String epubProgressTime(String chapter, String book);
  String readingTimeValue(int hours, int minutes);
  String get epubProgressShowBook;
  String get epubProgressShowTime;
  String get epubProgressShowChapter;
  String get epubMoreTooltip;

  String get epubEditAction;
  String get epubEditFromHere;
  String get epubEditPreviousChapter;
  String get epubEditNextChapter;
  String get epubEditChecking;
  String get epubEditNeedsLibrary;
  String get epubEditProtected;
  String get epubEditSigned;
  String get epubEditUnsupportedZip;
  String get epubEditNotABook;
  String get epubEditUnreadable;
  String epubEditLocked(String reason);
  String epubEditChapterLocked(String reason);
  String epubEditChanged(int count);
  String get epubEditDraftKept;
  String epubEditStrip(int count);
  String get epubEditStripMerged;
  String get epubEditContinue;
  String get epubEditDiscard;
  String get epubEditDiscardTitle;
  String get epubEditDiscardBody;
  String epubEditUnplacedBanner(int count);
  String get epubEditShow;
  String get epubEditUnplacedTitle;
  String get epubEditUnplacedBody;
  String get epubEditCopy;
  String get epubEditDismiss;
  String get epubEditBookChanged;
  String get epubEditLoadFailed;
  String epubEditEditorLabel(String chapter);
  String get epubEditLineBreak;
  String get epubEditNewParagraph;
  String get epubEditLeaveTitle;
  String get epubEditLeaveBody;
  String get epubEditLeaveKeep;
  String get epubEditPreviousChange;
  String get epubEditNextChange;
  String get epubEditNoChangeToShow;
  String get epubEditReadTooltip;
  String get epubEditSaveTooltip;
  String get epubEditCancelTooltip;

  String get epubReplaceTitle;
  String epubReplaceFound(int hits, int chapters);
  String epubReplaceChosen(int count);
  String get epubReplaceChooseAll;
  String get epubReplaceScope;
  String epubReplaceButton(int count);
  String epubReplaceRow(String before, String after);
  String epubReplaceDone(int count);
  String epubReplaceLeft(int count);
  String get epubReplaceWhyLocked;
  String get epubReplaceWhyChanged;
  String get epubReplaceWhyEmpties;
  String get epubReplaceWhyLink;
  String get epubReplaceWhyUnwritable;
  String get epubReplaceWhyUnopened;
  String get epubLockBytes;
  String get epubLockNotXml;
  String get epubLockNoBody;
  String get epubLockNotTraced;
  String get epubLockSeveralElements;
  String get epubLockMergedCells;
  String get epubLockNestedTable;
  String get epubLockUnevenRows;
  String get epubLockSvg;
  String get epubLockFormula;
  String get epubLockForeign;
  String get epubLockMissingPicture;
  String get epubLockCode;
  String get epubLockTerm;
  String get epubLockCallout;
  String get epubLockTextAfterList;
  String get epubLockFrontMatter;
  String get epubLockHtmlBlock;
  String get epubLockLinkDefinition;
  String get epubLockColumns;
  String get epubLockAppBlock;
  String get epubLockContents;
  String epubFailNotStorable(String what);
  String get epubFailNoteAdded;
  String get epubFailNoteStillCited;
  String get epubFailDanglingNote;
  String get epubFailTableColumns;
  String get epubFailTableAlignment;
  String get epubFailTaskBox;
  String get epubFailKindChange;
  String get epubFailNoPlace;
  String get epubFailFormatting;
  String get epubFailRunsMerge;
  String get epubFailItemShape;
  String get epubFailEmptyChapter;
  String get epubFailUnreadable;
  String get epubFailMismatch;
  String get epubFailMalformed;
  String get epubEditElsewhere;
  String epubReviewTitleIn(int count, String book);
  String get epubReviewWorking;
  String get epubReviewKindChanged;
  String get epubReviewKindReformatted;
  String get epubReviewKindAdded;
  String get epubReviewKindRemoved;
  String get epubReviewKindMoved;
  String get epubReviewBefore;
  String get epubReviewAfter;
  String get epubReviewUndo;
  String epubReviewHintFollow(int count);
  String epubReviewHintLost(int count);
  String epubReviewHighlights(int count);
  String epubReviewAnnotations(int count);
  String epubReviewBookmarks(int count);
  String epubReviewLinks(int count);
  String epubReviewLost(int count);
  String epubReviewLostItem(String note, String quote);
  String epubReviewQuotesKept(int count);
  String epubReviewUnread(int count);
  String get epubReviewTrash;
  String epubReviewSyncSize(String size);
  String get epubReviewNoTrash;
  String get epubReviewNoTrashConfirm;
  String get epubReviewCannot;
  String get epubReviewGoTo;
  String get epubReviewSave;
  String get epubReviewDiscardAll;
  String get epubReviewKeepWriting;

  // A cover written into the book.
  String get epubCoverMenu;
  String get epubCoverTitle;
  String get epubCoverCurrent;
  String get epubCoverNew;
  String get epubCoverChoose;
  String get epubCoverFromLibrary;
  String get epubCoverPaste;
  String get epubCoverLink;
  String get epubCoverClipboardEmpty;
  String get epubCoverNotAPicture;
  String get epubCoverTooLarge;
  String get epubRewriteUnsaved;
  String get epubRewriteChangedOnDisk;
  String get epubCoverSet;
  String get epubCoverSetTrash;
  String get epubDetailsMenu;
  String get epubDetailsTitle;
  String get epubDetailsTitleMissing;
  String get epubDetailsAddAuthor;
  String get epubDetailsSortedAs;
  String get epubDetailsNumber;
  String get epubDetailsNumberWrong;
  String get epubDetailsYear;
  String get epubDetailsYearWrong;
  String get epubDetailsPublisher;
  String get epubDetailsLanguageWrong;
  String epubDetailsIdentifier(String id);
  String get epubDetailsSubjects;
  String get epubDetailsAddSubject;
  String get epubDetailsDescriptionNote;
  String get epubDetailsSavedTrash;
  String get epubContentsDamaged;
  String get epubContentsEdit;
  String get epubContentsNone;
  String get epubContentsAddHere;
  String get epubContentsFind;
  String get epubContentsNoHeadings;
  String get epubContentsNote;
  String get epubContentsNotShown;
  String get epubContentsFromText;
  String get epubContentsDiffers;
  String get epubContentsOnlyStart;
  String get epubContentsEmpty;
  String epubContentsLevel(int level);
  String get shelfDescriptionMore;
  String get shelfDescriptionLess;
  String get epubReviewUnplacedNote;
  String get epubReviewEmpty;
  String get epubReviewBroken;
  String get epubReviewBrokenChanged;
  String get epubSaving;
  String get epubSaved;
  String get epubSaveChanged;
  String get epubSaveUnverified;
  String get epubSaveRefused;
  String get epubSaveUnwritable;
  String get epubSaveStale;
  String epubSavedNotesFailed(int count);
  String get epubSaveTryAgain;
  String get epubSaveUnexpected;

  String get epubShowControlsHint;

  // Books: the clock and the battery in full screen (#1414).
  String get epubStatusClockTitle;
  String get epubStatusBatteryTitle;
  String get epubStatusSubtitle;

  // Books: read aloud (#1276).
  String get readAloud;
  String get readAloudFromHere;
  String get readAloudStop;
  String get readAloudPrevious;
  String get readAloudNext;
  String get readAloudPause;
  String get readAloudResume;
  String readAloudSpeed(String speed);
  String get readAloudSpeedTitle;
  String get readAloudVoice;
  String get readAloudVoiceTitle;
  String readAloudVoiceNumber(int n);
  String get readAloudDefault;
  String get readAloudLanguage;
  String get readAloudFromBook;
  String get readAloudOnDevice;
  String get readAloudNeedsNetwork;
  String readAloudListen(String voice);
  String get readAloudSettings;
  String get readAloudBackToVoice;
  String readAloudWhere(String chapter, int paragraph, int paragraphs);
  String get readAloudPaused;
  String get readAloudDeviceVoice;
  String readAloudNoVoiceTitle(String language);
  String readAloudNoVoiceBody(String language);
  String get readAloudUseDefault;
  String get readAloudInstallVoice;
  String get readAloudSample;
  String get readAloudChannel;

  // Settings: preview mode.
  // Settings: editor formatting.
  String get linkTypeTitle;
  String get linkTypeSubtitle;
  String get linkTypeWikilink;
  String get linkTypeMarkdown;
  String get linkUpdateTitle;
  String get linkUpdateSubtitle;
  String get linkUpdateAutomatic;
  String get linkUpdateAsk;
  String get linkUpdateNever;
  String get linkUpdateAskTitle;
  String linkUpdateAskBody(int notes);
  String get linkUpdateConfirm;
  String get linkUpdateKeep;
  String get indentWidthTitle;
  String get indentWidthSubtitle;

  // Settings: language (T-L10N-04).
  String get languageTitle;
  String get languageSubtitle;
  String get languageSystem;
  String get weekStartTitle;
  String get weekStartSubtitle;
  String get weekStartSystem;

  // List note kind (T-TK-02).
  String get listAddHint;
  String get listAddTooltip;
  String get listEmpty;
  String get listDragHandleLabel;
  // The shopping-list subtype: the ⋮ entries that turn a list into one
  // and back, and the quantity a shopping item carries.
  String get shoppingListName;
  String get checklistName;
  String get shoppingQuantityLabel;

  // Audio note kind (issue #56).
  String get audioEmpty;
  String get audioRecord;
  String get audioStop;
  String get audioPlay;
  String get audioDelete;
  String get audioImport;
  String get audioRecording;
  String get audioPermissionDenied;
  String get newAudioNoteTitle;
  String get newAudioNoteDefault;
  String get showAudioTooltip;
  String get audioMessageHint;
  String get audioSend;
  String get audioRename;
  String get audioDescriptionHint;
  String get audioEditDescription;

  /// The clip ⋮ menu's copy entry (#839): the transcript a transcription
  /// wrote, or the comment typed by hand, as it stands. The label names
  /// neither — the model does not tell them apart.
  String get audioCopyDescription;

  /// The confirmation [audioCopyDescription] shows.
  String get audioDescriptionCopied;
  String get audioDeleteNote;
  String get audioEditNote;
  String get audioPause;

  /// The tooltip of the chip that sets how fast clips play (#1478).
  String get audioSpeed;
  String get audioEditTitle;
  String get audioTitleHint;
  String audioUntitled(int n);
  String get audioMoreActions;
  String get audioDiscardRecording;
  String get audioPauseRecording;
  String get audioResumeRecording;
  String get audioRecordingPaused;
  String get audioSavingRecording;

  /// The hint under a held record button (#737).
  String get audioSlideUpToLock;

  /// A recording that would not play (#381): the error itself names a
  /// class and a stack, so it goes to the log and this sentence goes on
  /// screen.
  String get audioPlayFailed;

  // Launcher quick actions (T-SC-02), in the order they are published.
  String get shortcutQuickNote;
  String get trayOpen;
  String get trayQuit;
  String get closeToTrayTitle;
  String get closeToTraySubtitle;

  String get shortcutNewTodo;
  String get shortcutNewNote;
  String get shortcutNewList;
  String get shortcutNewAudio;
  String get shortcutToggleSidebar;
  String get shortcutCloseTab;
  String get shortcutReopenTab;
  String get shortcutNextTab;
  String get shortcutPreviousTab;
  String get shortcutNoteBack;
  String get shortcutNoteForward;
  String get shortcutEditorSection;
  String get shortcutFormatSection;
  String get shortcutCursorSection;
  String get cursorWordLeft;
  String get cursorWordRight;
  String get cursorRowStart;
  String get cursorRowEnd;
  String get cursorLineStart;
  String get cursorLineEnd;
  String get cursorNoteStart;
  String get cursorNoteEnd;
  String get cursorParagraphUp;
  String get cursorParagraphDown;
  String get cursorPageUp;
  String get cursorPageDown;
  String get cursorDeleteWordBefore;
  String get cursorDeleteWordAfter;
  String get cursorDeleteToLineStart;
  String get cursorDeleteToLineEnd;
  String cursorSelect(String what);
  String get shortcutFind;
  String get shortcutReplace;
  String get shortcutSavingNote;

  // Editor status bar.
  String get noteStatusLoading;
  String get noteStatusSaving;
  String get noteStatusUnsaved;
  String get noteStatusSaved;
  String get noteStatusError;
  String get noteStatusSaveFailed;
  String get noteSaveFailedSnack;
  String get noteStatusGone;
  String get noteGoneSnack;
  String noteHeldSaveFailed(String name);
  String get noteChangedOnDisk;
  String get noteNotText;
  String get noteReadAsWindows1252;
  String get noteLoadFailed;
  String get noteLoadMissing;
  String get noteLoadDenied;
  String get noteLoadLocked;
  String wordCount(int count);

  /// The status row's progress towards a note's `goal:` (issue #1471).
  String wordGoalTooltip(int count, int goal);
  String get outlineTooltip;
  String get outlineNoHeadings;
  String get outlineNoTitle;

  // Editor toolbar: one name per button, used as its tooltip in the
  // editor and as its row title in the toolbar settings.
  String get toolbarBold;
  String get toolbarItalic;
  String get toolbarStrikethrough;
  String get toolbarHighlight;
  String get toolbarSuperscript;
  String get toolbarUnderline;
  String get toolbarLink;
  String get toolbarCode;
  String get toolbarImage;
  String get toolbarTable;

  /// The Columns button and menu entry (#729).
  String get toolbarColumns;

  /// The text Insert columns writes in its first column, selected.
  String get columnsLeft;

  /// The text Insert columns writes in its second column.
  String get columnsRight;
  String get tableRow;
  String get tableColumn;
  String get tableAddRowAbove;
  String get tableAddRowBelow;
  String get tableMoveRowUp;
  String get tableMoveRowDown;
  String get tableDuplicateRow;
  String get tableDeleteRow;
  String get tableAddColumnLeft;
  String get tableAddColumnRight;
  String get tableMoveColumnLeft;
  String get tableMoveColumnRight;
  String get tableAlignLeft;
  String get tableAlignCenter;
  String get tableAlignRight;
  String get tableDuplicateColumn;
  String get tableDeleteColumn;
  String get tableSortAscending;
  String get tableSortDescending;
  String get tableAddRow;
  String get tableAddColumn;
  String get cheatsheetTitle;
  String get cheatsheetCopy;
  String get cheatsheetCopied;
  String get copyCode;
  String get codeCopied;
  String get cheatsheetInsert;
  String get cheatHeadings;
  String get cheatEmphasis;
  String get cheatHtmlFormats;
  String get cheatLists;
  String get cheatChecklists;
  String get cheatQuotes;
  String get cheatCallouts;
  String get cheatLinks;
  String get cheatWikilinks;
  String get cheatEmbeds;
  String get cheatTags;
  String get cheatInlineCode;
  String get cheatCodeBlocks;
  String get cheatMath;
  String get cheatTables;

  /// The cheatsheet's note columns (#729).
  String get cheatColumns;
  String get cheatFootnotes;
  String get cheatRule;
  String get cheatFrontmatter;
  String get cheatEpubMetadata;
  String get cheatTemplates;
  String get menuAddLink;
  String get menuAddExternalLink;
  String get menuOpenLink;
  String get menuCopyLink;
  String get menuFormat;
  String get menuParagraph;
  String get menuInsert;
  String get menuBody;
  String get formatSubscript;
  String get formatInlineCode;
  String get insertFootnote;
  String get insertCallout;
  String get insertRule;
  String get insertCodeBlock;
  String get insertMathBlock;
  String get menuHeadingWord;
  String get toolbarHeading;
  String get toolbarList;
  String get toolbarOrderedList;
  String get toolbarChecklist;
  String get toolbarQuote;
  String get toolbarIndent;
  String get toolbarOutdent;
  String get toolbarInlineMath;
  String get toolbarEmbedNote;

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  String get toolbarTools;
  // The format panel's button: closed, and open (#1413).
  String get formatPanelOpen;
  String get formatPanelBack;
  // The panel's own, shorter words for Body and Insert image, and why the
  // image cannot be put in a file outside a library.
  String get formatPanelBody;
  String get formatPanelImage;
  String get formatPanelNoImage;
  String get editorToolsTitle;
  String get toolCountListTitle;
  String get toolCountListSubtitle;
  String get toolCountListNeedsList;
  String get toolMindMapSubtitle;
  String get toolMindMapNeedsList;

  // An Eisenhower matrix (#1139): the tool that inserts one and the four
  // axis labels it writes, in the app's language.
  String get toolEisenhowerSubtitle;
  String get eisenhowerUrgent;
  String get eisenhowerNotUrgent;
  String get eisenhowerImportant;
  String get eisenhowerNotImportant;

  /// Why the tools cannot run at all: the note is not open in the editor,
  /// which is all the Eisenhower matrix asks (#1139).
  String get toolNeedsEditor;

  // Diagrams (#530): the full-screen view and the window that holds it.
  String get diagramTitle;
  String get fullScreen;
  String get commandInsertDiagram;
  String get toolbarDiagram;
  String diagramAllKinds(int count);
  String get diagramCommonKinds;
  String diagramOpensBuilder(String kind);
  String diagramInsertsStarter(String kind);
  String get diagramKindFlowchart;
  String get diagramHintFlowchart;
  String get diagramKindSequence;
  String get diagramHintSequence;
  String get diagramKindPie;
  String get diagramHintPie;
  String get diagramKindGantt;
  String get diagramHintGantt;
  String get diagramKindMindMap;
  String get diagramHintMindMap;
  String get diagramKindTimeline;
  String get diagramHintTimeline;
  String get diagramKindClass;
  String get diagramHintClass;
  String get diagramKindState;
  String get diagramHintState;
  String get diagramKindEr;
  String get diagramHintEr;
  String get diagramKindC4;
  String get diagramHintC4;
  String get diagramKindRequirement;
  String get diagramHintRequirement;
  String get diagramKindJourney;
  String get diagramHintJourney;
  String get diagramKindGitGraph;
  String get diagramHintGitGraph;
  String get diagramKindKanban;
  String get diagramHintKanban;
  String get diagramKindQuadrant;
  String get diagramHintQuadrant;
  String get diagramKindXyChart;
  String get diagramHintXyChart;
  String get diagramKindSankey;
  String get diagramHintSankey;
  String get diagramKindBlock;
  String get diagramHintBlock;
  String get diagramKindPacket;
  String get diagramHintPacket;
  String get diagramKindRadar;
  String get diagramHintRadar;
  String get diagramKindTreemap;
  String get diagramHintTreemap;
  String get diagramKindArchitecture;
  String get diagramHintArchitecture;

  /// The palette's Expand selection (#1398): one step more of the note
  /// selected.
  String get commandExpandSelection;

  /// The palette's Shrink selection (#1398): the last Expand taken back.
  String get commandShrinkSelection;

  /// The palette's Go to heading (#1395), and the hint of its field.
  String get commandGoToHeading;

  /// The palette's Go to line (#1395), and the hint of its field.
  String get commandGoToLine;

  /// The palette's Next heading (#1395).
  String get commandNextHeading;

  /// The palette's Previous heading (#1395).
  String get commandPreviousHeading;

  /// The palette's Toggle fold (#1396): the range at the caret folded, or
  /// unfolded.
  String get commandToggleFold;

  /// The palette's Fold all (#1396).
  String get commandFoldAll;

  /// The palette's Unfold all (#1396).
  String get commandUnfoldAll;

  /// Under Go to line's field (#1395): the caret is on [line] of [lines], and
  /// what can be typed.
  String goToLineHint(int line, int lines);

  /// The palette's Insert columns (#729).
  /// The command that writes a template at the open note's caret
  /// (issue #1466).
  String get commandInsertTemplate;
  String get commandInsertColumns;

  /// The palette's Insert Eisenhower matrix (#1139).
  String get commandInsertEisenhower;

  /// The editor menu's entry for the matrix, beside Table and Columns
  /// (#1139): the Insert group already says Insert.
  String get eisenhowerMatrix;
  String get commandInsertMindMap;
  String get commandConvertListToMindMap;

  /// The palette's Move line up (#1391).
  String get commandMoveLineUp;

  /// The palette's Move line down.
  String get commandMoveLineDown;

  /// The palette's Duplicate line up.
  String get commandDuplicateLineUp;

  /// The palette's Duplicate line down.
  String get commandDuplicateLineDown;

  /// The palette's Delete line.
  String get commandDeleteLine;

  /// The palette's Insert line below.
  String get commandInsertLineBelow;

  /// The palette's Insert line above.
  String get commandInsertLineAbove;

  /// The palette's Select line.
  String get commandSelectLine;

  /// The palette's Go to matching bracket (#1405).
  String get commandGoToMatchingBracket;

  /// Format table: pad the table at the caret so its pipes stand under one
  /// another (issue #1407).
  String get commandFormatTable;

  /// The palette's Toggle comment (#1392).
  String get commandToggleComment;

  /// The palette's Join lines.
  String get commandJoinLines;

  /// The palette's Transform to upper case.
  String get commandUpperCase;

  /// The palette's Transform to lower case.
  String get commandLowerCase;

  /// The palette's Transform to title case.
  String get commandTitleCase;

  /// The palette's Sort lines ascending.
  String get commandSortLinesAscending;

  /// The palette's Sort lines descending.
  String get commandSortLinesDescending;
  String get tallySourceLabel;
  String get tallyCutLabel;
  String get tallyCutDash;
  String get tallyCutColon;
  String get tallyCutCommas;
  String get tallyCutWhole;
  String get tallySortLabel;
  String get tallySortCount;
  String get tallySortAlphabetical;
  String get tallySortFirstSeen;
  String get tallyInsert;
  String get tallyUpdate;
  String get tallyNothingToCount;
  String get headingDialogTitle;

  // Toolbar settings (T-TB-05).
  String get toolbarSettingsTitle;
  String get toolbarSettingsHint;
  String get toolbarShowButton;
  String get toolbarHideButton;
  String get toolbarResetOrder;

  // Preview switch (phone mode).
  String get showPreviewTooltip;
  String get showEditorTooltip;

  // The note's Edit | Read pair on a tablet (#1266).
  String get noteModeEdit;
  String get noteModeRead;

  // Search (T-M3-05).
  String get searchHint;
  String get searchModeWords;
  String get searchModeContains;
  String get searchEmptyHint;
  String get searchTooShortHint;
  // Search inside PDFs and books (#1510).
  String get searchBooksTitle;
  String get searchBooksSubtitle;
  String searchBooksProgress(int done, int total);
  String searchBooksUnreadable(int count);
  String get searchBooksNone;
  String get searchNoMatches;
  String get searchLoadMore;
  String get searchStop;

  // The filters and the grammar of the search box (#1502).
  String get searchFiltersTooltip;
  String get searchFilterTag;
  String get searchFilterFolder;
  String get searchFilterModifiedSince;
  String get searchFilterModifiedBefore;
  String get searchFilterCreatedSince;
  String get searchFilterCreatedBefore;
  String get searchFilterHasLinks;

  /// A note with a box still to tick, `has:task` (#1529).
  String get searchFilterHasTasks;
  String get searchFilterType;
  String get searchFilterLinksTo;

  /// The search's own order, beside the tree's (#1506).
  String get searchOrderRelevance;

  String get searchHelpTitle;
  String get searchHelpWords;
  String get searchHelpPhrase;
  String get searchHelpNot;
  String get searchHelpOr;
  String get searchHelpTag;
  String get searchHelpField;
  String get searchHelpFolder;
  String get searchHelpDates;

  /// What a property is worth, in the search (#1598).
  String get searchHelpCompare;
  String get searchHelpSort;
  String get searchHelpLinks;
  String get searchHelpType;
  String get searchHelpLinksTo;
  String get searchHelpNotes;

  // Searching in a folder, recent and saved searches (#1462).

  /// The folder menu's entry: Search with the folder as its scope.
  String get searchInFolderAction;

  /// The heading over the recent searches listed while the box is empty.
  String get searchRecentTitle;

  /// The heading over the saved searches.
  String get searchSavedTitle;

  /// The tooltip of the button that takes one recent search out.
  String get searchRemoveRecent;

  /// The tooltip of the bookmark of a query that is not saved.
  String get searchSaveQuery;

  /// The tooltip of the bookmark of a saved query, and the menu entry that
  /// takes a saved search out.
  String get searchUnsaveQuery;

  /// The saved search's menu entry that moves it to the top of the list.
  String get searchSavedMoveToTop;
  String searchScanning(int scanned, int total);
  String searchShowingFirst(int shown, int total);

  // The Tasks and events group of a lone `+project`/`@context` (#730).

  /// The heading over the group, with how many rows it holds:
  /// `Tasks and events · 6`.
  String searchTasksAndEvents(int count);

  /// The heading over the notes below it (`Notes · 3`).
  String searchInBooks(int count);
  String searchBookPage(String page);
  String searchNotes(int count);

  /// How many matches a note holds, under its result (`3 matches`).
  String searchMatches(int count);

  /// The same when the note goes on past what was read (`256+ matches`).
  String searchMatchesAtLeast(int count);

  /// What a result says when its first match is past the part of the note that
  /// was read, so there is no number to give.
  String get searchMatchesFurther;

  /// The scan bar's wording while the index's words are looked through,
  /// before any note is read (Contains, #1504).
  String get searchLookingInIndex;

  /// The line over results a word search that found no whole word gave when
  /// run again inside words by itself (#1504).
  String get searchInsideWords;

  /// The line over a word search that found no whole word, when the index
  /// could not look inside words and the notes would have to be read (#1504).
  String get searchNoWholeWords;

  /// The button next to it: it switches Contains on and reads every note.
  String get searchInsideWordsScan;

  /// "Did you mean [text]?" over the results of a word search that found
  /// little, [text] being the query with its misspelt words corrected
  /// (#1503); the text sits in the sentence wherever the language puts it.
  String searchDidYouMean(String text);

  /// What a goal's row covers, [scope] being `Week 42`, `October`,
  /// `2026` (`Week 42 goal`).
  String searchGoal(String scope);

  // Replace (T-M3-10): the search screen's optional exact-word replace.
  String get replaceTooltip;
  String get replaceInNoteAction;
  String get replaceInThisNote;
  String get replaceWithLabel;
  String get replaceCaseSensitive;
  String get replaceWholeWordsHint;
  String get replaceConfirm;
  String get replaceCancel;
  String get replaceUnavailable;

  // Replace in Contains mode and with a regular expression (#1463).
  String get replaceContainsHint;
  String get replaceRegexHint;
  String replaceRegexInvalid(String message);

  String get replaceRegexEmpty;
  String replaceScopeCapped(int count);
  // Editor find & replace (the classic in-note bar, re_editor's find
  // controller + NimanFindPanel).
  String get findInNoteTooltip;
  String get editorFindHint;
  String get editorReplaceHint;
  String get editorFindCaseTooltip;
  String get editorFindWholeWordTooltip;
  String get editorFindRegexTooltip;
  String get editorFindInSelectionTooltip;
  String get editorFindPreserveCaseTooltip;
  String get editorFindInvalidPattern;
  String get editorFindPreviousTooltip;
  String get editorFindNextTooltip;
  String get editorFindCloseTooltip;

  /// The list of every hit of a book's find (#1498).
  String get readerFindListTooltip;
  String get readerContentsFilter;
  String get editorFindReplaceModeTooltip;
  String get editorReplaceOneTooltip;
  String get editorReplaceAllTooltip;

  // Tags (T-M3-06).
  String get openTagsTooltip;
  String get tagsTitle;
  String get tagsEmpty;
  String get tagsBackTooltip;
  String get tagsNotesEmpty;

  /// The last row of a tag's note list when the tag has more notes than
  /// the list shows (T-M6-01).
  String tagsNotesCapped(int limit);

  // Renaming and merging a tag (#1459).
  String get tagRenameTitle;
  String get tagRenameField;
  String tagRenameCount(int notes);
  String tagRenameMerge(String tag);
  String get tagRenameMergeAction;
  String get tagRenameInvalid;
  String tagRenameDone(String tag, int notes);
  String tagRenameFailed(int failed);

  // Following a renamed heading in the links to it (#1460).
  String headingLinksOffer(String from, String to, int notes);
  String headingLinksOfferMany(int headings, int notes);
  String get headingLinksUpdate;
  String headingLinksDone(int notes);

  // Unlinked mentions of a note (#1461).
  String get unlinkedMentionsTitle;
  String get unlinkedMentionsEmpty;
  String get unlinkedMentionsLink;

  // Link navigation (T-M3-07).
  String get unresolvedLinkTitle;
  String get headingNotFoundTitle;
  String get blockNotFoundTitle;
  String get ambiguousLinkTitle;
  String get linksToNoteTitle;
  String get linksToNoteEmpty;
  String get linksToNoteEmbed;
  String get linksToNoteFurther;
  String linksUpdating(int done, int total);
  String get openLinkFailed;

  // Where new notes and folders go (issue #850, which absorbed the
  // dead-link setting of issue #78).
  String get newItemLocationTitle;
  String get newItemLocationRoot;
  String get newItemLocationOpenNote;
  // Dead-link note creation (issue #78).
  String get missingNoteDialogTitle;
  String missingNoteDialogBody(String path);

  // Task lists (T-TD-04).
  String get todoDone;

  // Filter row + sheet (T-TDM-03).
  String get todoAllDates;
  String get todoFilter;
  String get todoNoTokens;
  String get todoEmptyOpen;
  String get todoEmptyFiltered;
  String get todoTitle;
  String get todoAddTooltip;

  // The todo.txt format help (T-TD-08).
  String get todoHelpTitle;
  String get todoHelpTooltip;
  String get todoHelpIntro;
  String get todoHelpFilesTitle;
  String get todoHelpFilesBody;
  String get todoHelpLineTitle;
  String get todoHelpLineBody;
  String get todoHelpDoneBody;
  String get todoHelpPriority;
  String get todoHelpPriorityBody;
  String get todoHelpDatesBody;
  String get todoHelpTokensTitle;
  String get todoHelpTokensBody;
  String get todoHelpProjectBody;
  String get todoHelpContextBody;
  String get todoHelpHashtagBody;
  String get todoHelpTagsTitle;
  String get todoHelpTagsBody;
  String get todoHelpDueBody;
  String get todoHelpRemBody;
  String get todoHelpRemDesktop;
  String get todoHelpOtherBody;
  String get todoHelpEditTitle;
  String get todoHelpEditBody;

  // Task dialog (T-TD-06).
  String get todoAddTitle;
  String get todoEditTitle;
  String get todoDescriptionHint;
  String get todoCancel;
  String get todoSave;
  String get todoEditAction;
  String get todoDeleteAction;
  String get todoSetDue;
  String get todoDueTomorrow;
  String get todoDueNextWeek;
  String get todoPickDate;
  String get todoQuickAddHint;

  // Task filters (T-TD-05).
  String get todoDueOverdue;
  String get todoDueToday;
  String get todoDueNext7;
  String get todoDueNoDate;
  String get todoSectionLater;
  String todoSectionPriority(String letter);
  String get todoSectionNoPriority;
  String get todoClearFilters;
  String todoFilteredCount(int shown, int total);
  String todoFilterActive(int count);
  String todoDoneOn(String date);
  String get todoRowDue;
  String get todoRowDueToday;
  String get todoSortTooltip;
  String get todoSortDue;
  String get todoSortPriority;
  String get todoSortCreation;

  // Task dialog pickers (T-TD-06).
  String get todoNoPriorityShort;
  String get todoMorePriorities;
  String get todoPriorityTitle;
  String get todoNoDueDate;
  String get todoNoReminder;
  String get todoAddProject;
  String get todoAddContext;
  String get todoAddHashtag;
  String get todoColumnProjects;
  String get todoColumnContexts;
  String get todoColumnTags;

  // Task reminders (T-TD-07).
  String get todoReminderChannel;
  String get todoReminderChannelDescription;
  String get todoReminderBody;
  String get todoReminderFallbackTitle;
  String get todoReminderBlocked;
  String get todoReminderBattery;
  String get todoReminderInexact;
  String get reminderShowTokensTitle;
  String get reminderShowTokensSubtitle;
  String get todoReminderFixAction;
  String get todoReminderDismissAction;
  String get todoReminderDue;

  // Actions and buttons shared by the dialogs (T-L10N-06).
  String get actionOk;
  String get actionCancel;
  String get actionDownload;
  String get actionCreate;
  String get actionNew;
  String get actionSave;
  String get actionClear;
  String get actionChoose;
  String get actionDelete;
  String get actionRename;
  String get renameNameInvalid;
  String renameNameTaken(String name);
  String get actionMove;
  String get actionDuplicate;
  String get saveAndClose;
  String get closeUnsavedTitle;

  /// The close ask's body, for the unsaved notes' names.
  String closeUnsavedBody(List<String> names);

  /// The save-before-close failed, so the window stays open.
  String get closeSaveFailed;
  String get actionRestore;
  String get actionEmpty;

  // The shell: app bar, tabs and tree actions.
  String get hideSidebarTooltip;
  String get showSidebarTooltip;
  String get windowMinimizeTooltip;
  String get windowMaximizeTooltip;
  String get windowRestoreTooltip;
  String get windowCloseTooltip;
  String get tabFiles;
  String get tabSearch;
  String get tabSettings;
  String get quickNoteTitle;
  String get treeEmpty;
  String get railHidePlace;
  String get emptyLibraryTitle;
  String get emptyLibraryBody;
  String get emptyLibraryWrite;
  String get emptyLibraryWriteHint;
  String get emptyLibraryImportFolderHint;
  String get emptyLibraryImportNotion;
  String get emptyLibraryImportNotionHint;
  String get selectANote;
  String get showListTooltip;
  String get editRawTooltip;

  /// The tree's sort menu (#726): the orders and the way.
  String get sortLastModified;
  String get sortDateCreated;
  String get sortSize;
  String get sortAscending;
  String get sortDescending;

  /// The Files pane's view switch (#727): the pair's tooltips, the sort
  /// menu's group header, and the grid's own words.
  String get viewList;
  String get viewGrid;
  String get viewGroup;
  String get folderUpTooltip;
  String get breadcrumbMoreTooltip;
  String get libraryCrumb;
  String folderEmpty(String name);
  String get folderEmptyHint;
  String get newNoteTitle;
  String get newItemTooltip;
  String get closeMenuTooltip;

  /// A shell action that threw (issue #381): the sentence the snackbar
  /// shows, while the error itself goes to the log.
  String get shellActionFailed;
  String get newFolderTitle;
  String get newNoteSameFolder;
  String get newFromTemplateSameFolder;
  String trashOriginalPath(String path);
  String get trashOriginalRoot;
  String trashItemCount(int count);
  String get newNoteHere;
  String get newAudioNoteHere;
  String get newSlidesHere;
  String get newFlashcardsHere;
  String get newFolderHere;
  String get newListNoteTitle;
  String get newListNoteDefault;
  String get setAsQuickNote;
  String get currentQuickNote;

  /// The pinned section's heading, with its count, e.g. "Pinned · 3".
  String pinnedSectionCount(int count);

  String get templateFolderTitle;
  String get newFromTemplateTitle;
  String get newFromTemplateHere;

  /// A template that could not be read, or whose includes could not be
  /// pasted, before its form opened (#381).
  String get templateOpenFailed;
  String get templateFormTitle;
  String get templateFormBacklink;
  String get templateFormNoNote;
  String get templateFormPickNote;

  // The template placeholder reference (T-TPL-08).
  String get templateHelpTitle;
  String get templateHelpSubtitle;
  String get quickNoteSubtitle;
  String get listFolderSubtitle;
  String get templateFolderSubtitle;
  String get attachmentsFolderSubtitle;
  String get templateHelpIntro;
  String get templateHelpUnknown;
  String get templateHelpValuesTitle;
  String get templateHelpTitleBody;
  String get templateHelpDateBody;
  String get templateHelpNowBody;
  String get templateHelpUuidBody;
  String get templateHelpCounterBody;
  String get templateHelpCursorBody;
  String get templateHelpDatesTitle;
  String get templateHelpDatesBody;
  String get templateHelpYear;
  String get templateHelpMonth;
  String get templateHelpDay;
  String get templateHelpTime;
  String get templateHelpWeek;
  String get templateHelpFiltersTitle;
  String get templateHelpFiltersBody;
  String get templateHelpCaseBody;
  String get templateHelpSlugBody;
  String get templateHelpPadBody;
  String get templateHelpShiftBody;
  String get templateHelpSnapBody;
  String get templateHelpAskTitle;
  String get templateHelpAskBody;
  String get templateHelpAskFieldBody;
  String get templateHelpChoiceBody;
  String get templateHelpWhereTitle;
  String get templateHelpWhereBody;
  String get templateHelpFolderBody;
  String get templateHelpFilenameBody;
  String get templateHelpAppendBody;
  String get templateHelpOpenBody;
  String get templateHelpAroundTitle;
  String get templateHelpParentBody;
  String get templateHelpFolderValueBody;

  /// What {{project}} answers.
  String get templateHelpProjectBody;
  String get templateHelpClipboardBody;
  String get templateHelpIncludeTitle;
  String get templateHelpIncludeBody;
  String get templateHelpExampleTitle;

  // What the template checker says as a template is edited (T-TPL-09).

  /// The hint's fix line, with the corrected text inside the sentence: the
  /// hint draws [fix] apart from the words around it.
  String templateHintDidYouMean(String fix);
  String get templateHintNoFix;
  String get templateHintFixAction;
  String get templateHintDismissAction;

  /// The problems a template has, for the count in the status row: what the
  /// number beside it counts.
  String templateProblems(int count);

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  String includeMissing(String path);
  String includeCycle(String path);
  String includeTooDeep(String path);
  String get frontmatterTitle;
  String get frontmatterPanelTitle;
  String get frontmatterPanelSubtitle;

  /// The Editor row under it: whether source mode shows the panel too.
  String get frontmatterPanelInSourceTitle;
  String get frontmatterPanelInSourceSubtitle;

  /// The Editor row that converts a web page's HTML to Markdown on paste
  /// (issue #1397).
  String get convertHtmlOnPasteTitle;

  /// Says what converting HTML on paste does, and what Paste as Markdown
  /// does then.
  String get convertHtmlOnPasteSubtitle;

  /// The setting that sets quotes, dashes and ellipses typographically
  /// as they are typed (issue #1469).
  String get smartTypographyTitle;

  /// Says what smart typography replaces, and where it never does.
  String get smartTypographySubtitle;
  String get frontmatterShowRaw;
  String get frontmatterShowFields;
  String get frontmatterAddField;
  String get frontmatterNewField;
  String get frontmatterEditField;
  String get frontmatterKeyLabel;
  String get frontmatterValueLabel;
  String get frontmatterTypeLabel;
  String get frontmatterListHint;
  String get frontmatterRemoveField;
  String get frontmatterNoFields;
  String get frontmatterKeyUnavailable;
  String get frontmatterTypeText;
  String get frontmatterTypeNumber;
  String get frontmatterTypeDate;
  String get frontmatterTypeBoolean;
  String get frontmatterTypeList;
  String frontmatterInvalid(String reason);
  String templateFrontmatterInvalid(String template, String reason);
  String get templatePickerTitle;
  String templatePickerEmpty(String folder);

  // Tree actions.
  String get actionPin;
  String get actionUnpin;

  // Home-screen note widget (issue 6).
  String get pinToWidget;
  String get pinnedForWidget;
  String get pinWidgetUnavailable;

  // A home-screen widget whose feature is off (#1109).
  String get widgetOffTodo;
  String get widgetOffStudy;
  String get widgetOffWidgets;
  String get widgetOpenFeatures;

  // Handing a note's file to the OS (issue #76).
  String get openInFileManager;
  String get openInDefaultApp;
  String get newTab;
  String get launcherRecent;
  String get openNotesTooltip;
  String get closeTabTooltip;
  String get openInNewTab;
  String get splitRight;
  String get splitDown;
  String get moveToOtherPane;
  String get openBeside;
  String get actionOpen;
  String get revealInTree;
  String get closeAllNotes;
  String get tabCloseOthers;
  String get tabCloseToRight;
  String get copyPathAction;
  String get copyAsWikilinkAction;
  String get sidePanelTooltip;
  String get historyAllVersions;
  String get commandPaletteTitle;
  String get goToNoteTitle;
  String get paletteGroupNote;
  String get paletteGroupEditor;
  String get paletteGroupView;
  String get paletteGroupLibrary;
  String get paletteGroupGoTo;
  String get appMenuTooltip;
  String get appMenuHelp;
  String get macMenuWindow;
  String get paletteGroupJournal;
  String get journalToday;
  String get journalPrevious;
  String get journalNext;
  String get commandNeedJournalEntry;
  String journalCreateAsk(String day);
  String journalTemplateMissing(String path);
  String get journalIntro;
  String get journalFolderTitle;
  String get journalFolderSubtitle;
  String get journalEntryNameTitle;
  String get journalEntryNameSubtitle;
  String journalEntryNamePreview(String path);
  String get journalEntryNameInvalid;
  String get journalTemplateTitle;
  String get journalTemplateSubtitle;
  String get journalTemplateNone;
  String get journalDayStartTitle;
  String get journalDayStartSubtitle;
  String get journalRecent;
  String journalStreak(int days);
  String get journalOnThisDay;
  String get journalWeeklyReview;
  String get journalTasksDone;
  String get journalWeekEmpty;
  String get journalNoEntry;
  String get journalOpenEntry;
  String get journalNewEntry;
  String get journalShowCalendar;
  String get journalFabToday;
  String journalDueOn(String day);

  /// The journal's own heading over a day's events (#730).
  String get journalEvents;

  /// The day page's heading over the day's entry.
  String get journalDayEntry;

  /// The day page's heading over the tasks due that day.
  String get journalDayTasks;

  /// The week a goal covers: `Week 42` (#730).
  String journalWeek(int week);
  String get commandsTitle;
  String get commandsIntro;
  String get commandsKeysNote;
  String get commandsOpenShortcuts;
  String get commandsChangeKeyTooltip;
  String get commandsSubtitle;
  String get keyboardShortcutsSubtitle;
  String get commandNeedNone;
  String get commandNeedOpenNote;
  String get commandNeedTextNote;
  String get commandNeedProseNote;
  String get commandNeedWideWindow;
  String get commandNeedDesktop;
  String get commandNeedNotInZen;
  String get commandNeedZenRoom;
  String get commandNeedPreview;
  String get commandNeedTwoEditors;
  String get searchBoxLabel;
  String get searchCloseTooltip;
  String get paletteAll;
  String get paletteShowAllBeside;
  String get paletteShowAll;
  String paletteNewNote(String text);
  String get paletteFilterFooter;
  String get paletteHint;
  String get paletteNoResults;
  String get paletteCommands;
  String get paletteNotes;
  String get paletteFooter;
  String get paletteFooterTouch;
  String get palettePinned;
  String get palettePin;
  String get paletteUnpin;
  String get palettePinFooter;
  String get spellCheckScanning;
  String get spellCheckAgain;
  String spellCheckCapped(int count);
  String get dropHint;
  String get dropNothing;
  String get importFolderAction;
  String get notionImportTitle;

  /// A Notion export that could not be imported (#381).
  String get notionImportFailed;
  String get icsImportTitle;
  String get icsExportTitle;
  String icsImported(int count);
  String icsDuplicates(int count);
  String icsExpanded(int events, int lines);
  String icsUnsupported(int count);
  String icsSkipped(int count);
  String get icsImportFailed;
  String icsExported(int count);
  String get icsExportAll;
  String get icsExportRange;
  String get icsExportQuestion;
  String dropRejected(String names);
  String importFolderTitle(String name);
  String importFolderBody(int count);
  String importFolderDone(String folder);
  String importFolderEmpty(String name);

  // Importing a folder of Markdown files and web pages (#1295).
  String get importFolderSettingsTitle;
  String importFolderBodyPages(int notes, int pages);
  String get importFolderTooLarge;
  String get importFolderFailed;
  String get importFolderReading;
  String importFolderSkipped(String folder, int count);
  // Converting an EPUB into notes (#1138). The chapter name keeps `{n}`
  // for the number: the conversion fills it in on its isolate.
  String get epubConvertCommand;
  String get epubConvertSettingsTitle;
  String get epubConvertReading;
  String get convertPerChapter;
  String convertPerChapterDetail(int notes, int folders);
  String get convertOneNote;
  String get convertOneNoteDetail;
  String get convertInto;
  String get convertTargetNote;
  String get convertStart;
  String convertProgress(int done, int total);
  String convertDone(String made, int notes, int pictures);
  String get epubConvertProtected;
  String epubConvertNotABook(String name);
  String get epubConvertTooLarge;
  String get addBookToLibrary;
  String addBookFailed(String name);
  String get convertChapterName;
  String get convertOpening;
  String get convertContents;
  String get epubConvertPickTitle;
  String get htmlConvertCommand;
  String get htmlConvertSettingsTitle;
  String get htmlConvertPickTitle;
  String get htmlConvertReading;
  String htmlConvertMany(int count);
  String htmlConvertUnreadable(String name);
  String get htmlConvertTooLarge;
  String get htmlConvertCharset;
  String get htmlDropTitle;
  String get htmlDropConvertDetail;
  String get htmlDropAttach;
  String get htmlDropAttachDetail;
  String get htmlDropBoth;
  String get htmlDropBothDetail;
  String get htmlDropNeedsNote;
  String get openFileTitle;
  String get outsideFileNote;
  String get typewriterOn;
  String get typewriterOff;
  String get typewriterTitle;
  String get formatNoteTitle;
  String get formatNoteDone;

  /// The Markdown check's button that fixes every place at once
  /// (issue #1464).
  String get lintFixAll;

  /// Says a note is too long for the Markdown check to read.
  String get lintTooLong;
  String get formatNoteAlreadyTidy;
  String get exportTitle;

  // Where an export goes: outside the app or into the library.
  String get exportDestinationOutside;
  String get exportDestinationOutsideDetail;
  String get exportDestinationLibrary;
  String get exportDestinationLibraryDetail;
  String exportDestinationWhat(String format, String name);

  // Settings: export (#1285).
  String get settingsSectionExport;
  String get pdfPaperTitle;
  String get pdfPaperSubtitle;
  String get exportFormatMarkdown;
  String get exportFormatHtml;
  String get exportSelectionName;
  String get exportLibraryTitle;
  String get exportNoteTitle;
  String get exportNoteOpenOne;
  String get exportFormatPdf;
  String get exportFormatEpub;

  /// The title of the pre-flight dialog a folder's EPUB export shows when
  /// the folder has no metadata source (#303, E3).
  String get exportEpubNoMetadataTitle;

  /// The dialog's message when the exported folder has no `index.md`.
  String get exportEpubNoIndex;

  /// The dialog's message when `index.md` has no frontmatter.
  String get exportEpubNoFrontmatter;

  /// The dialog's proceed action: export anyway, without what the message
  /// said is missing. Both pre-flight dialogs end with it — a book without
  /// metadata (#303, E3), a note drawn as a picture (#63).
  String get exportAnyway;

  /// The title of the pre-flight dialog a note's PDF export shows when the
  /// machine has no browser engine to print the page with (#63): what is
  /// written is a picture of the pages, drawn here.
  String get exportPdfNoEngineTitle;

  /// Why the engine could not print, when it was found and failed: the
  /// note came out as a picture of its pages, and this says why (device
  /// report, 2026-09-29 — the failure used to be silent).
  String exportPdfEngineFailed(Object reason);

  /// The dialog's message: drawn page by page, with no text to select or
  /// search, and slower on a long note.
  String get exportPdfNoEngine;

  String get exportPdfPicture;
  String exportDone(String place);
  String exportFailed(Object error);
  String get tidyOnCloseTitle;
  String get tidyOnCloseSubtitle;
  String get lintRulesTitle;
  String get lintRulesSubtitle;
  String get lintRulesReset;
  String lintRulesValue(int on, int all);
  String get lintRuleTightLists;
  String get lintRuleTaskMarker;
  String get lintRuleListSpacing;
  String get lintRuleClosingFence;
  String get lintRuleFenceLanguage;
  String get lintRuleJoinWrappedItems;
  String get lintRuleJoinParagraphLines;
  String get lintRuleSplitParagraphLines;
  String get lintRuleHardBreaksAsParagraphs;
  String get typewriterSubtitle;
  String get zenMode;
  String get zoomIn;
  String get zoomOut;
  String get zoomReset;
  String get zenModeEnter;
  String get zenModeLeave;
  String get keySpace;
  String get keyEnter;
  String get keyTab;
  String get keyEscape;
  String get keyBackspace;
  String get keyDelete;
  String get keyArrowUp;
  String get keyArrowDown;
  String get keyArrowLeft;
  String get keyArrowRight;
  String get keyHome;
  String get keyEnd;
  String get keyPageUp;
  String get keyPageDown;
  String get keyInsert;
  String get shortcutNone;
  String get shortcutRestoreDefaults;
  String get shortcutRestoreDefaultsConfirm;
  String get shortcutRevert;
  String get shortcutClear;
  String get shortcutCapturePrompt;
  String get shortcutCaptureNeedsModifier;
  String get shortcutMove;
  String get shortcutUseAnyway;
  String get shortcutUndo;
  String get shortcutRedo;
  String shortcutCaptureTitle(String command);
  String shortcutConflict(String keys, String other);
  String shortcutTakesEditorKey(String keys, String what);
  String shortcutCursorTakesEditorKey(String keys, String what);
  String get openFileMissing;
  String get openFileFailed;
  String get attachmentUnreadable;
  String get attachmentMissing;
  String get attachmentOpenFailed;

  /// The picture row's button to rotate and crop it (#1480).
  String get pictureEditAction;

  /// Rotates the picture a quarter turn left.
  String get pictureRotateLeft;

  /// Rotates the picture a quarter turn right.
  String get pictureRotateRight;

  /// Keeps the edited picture as a file beside the original.
  String get pictureSaveCopy;

  /// Keeps the edited picture in the original's place.
  String get pictureReplace;

  /// Said once the copy is written, with its name.
  String pictureSaved(String name);

  /// Said once the original is replaced.
  String get pictureReplaced;

  /// Said when the edited picture could not be written.
  String get pictureEditFailed;

  /// The button that copies a link to the place of a PDF or a book
  /// being read (#282).
  String get copyPlaceLink;
  String get placeLinkCopied;

  /// A link's label for [page] of the PDF [name]: `Dune, p. 34`.
  String pdfPageLabel(String name, int page);

  // Annotating a PDF or a book in a note of its own (#284).
  String get annotationsFolderTitle;
  String get annotationsFolderSubtitle;

  // Where a captured web page or quote goes as a new note.
  String get captureFolderTitle;
  String get captureFolderSubtitle;

  // Settings: export folder (#1286).
  String get exportOpensInTitle;
  String get exportOpensInSubtitle;
  String get exportOpensInSystem;
  String get exportOpensInLibrary;

  /// Ends the name of a note made to annotate a file:
  /// `Dune - Annotation.md`.
  String get annotationNoteSuffix;
  String get annotateAction;
  String get annotationCommentHint;
  String get annotationSaved;
  String get annotationOpenNote;
  String get annotationFailed;

  // Reading in incognito.
  /// Opens a book, a PDF or a comic, or goes on with it, leaving its saved
  /// place and progress as they are.
  String get incognitoRead;

  /// Ends it; also the title of the question about where to go on from.
  String get incognitoStop;

  /// The strip over the page while it is on.
  String get incognitoOn;

  /// The strip’s button.
  String get incognitoTurnOff;

  /// Asked when it is ended at another place than the saved one, answered
  /// with the next two.
  String get incognitoAsk;

  /// Goes back to the saved place.
  String get incognitoGoBack;

  /// Stays, and saves this place.
  String get incognitoGoOn;

  // Bookmarks of a book, a PDF or a comic (#1573).
  String get bookmarks;
  String get bookmark;
  String get bookmarkAdd;
  String get bookmarkRemove;
  String get bookmarkRemoved;
  String get bookmarkFailed;
  String get bookmarkNeedsLibrary;
  String get bookmarksFilter;
  String get bookmarksEmpty;
  String get bookmarkRename;
  String get movedToTrash;
  String get movedMessage;
  String treeMarkedCount(int count);
  String get holidaysTitle;
  String get holidaysShownTitle;
  String get holidaysShownSubtitle;
  String get holidaysMotionTitle;
  String get holidaysMotionSubtitle;
  String get holidaysDaysTitle;
  String get holidaysDaysSubtitle;
  String holidaysDaysValue(int on, int all);
  String get holidaysForEveryone;
  String get holidaysForLanguage;
  String get holidaysOthers;
  String holidayName(Holiday holiday);
  String get treeBoxesTitle;
  String get treeBoxesSubtitle;
  String get selectRowAction;
  String get selectAllInFolderAction;
  String get deselectInFolderAction;
  String get selectionCloseTooltip;
  String get deletedMessage;
  String deleteForeverConfirm(String name);

  /// The delete question's action that takes the file's own notes with it
  /// (#717), with how many there are.
  String deleteNotesToo(int count);

  /// The delete question's action that leaves the file's notes alone.
  String get deleteFileOnly;
  String get chooseDestination;
  String get libraryRoot;
  String moveTitle(String name);
  String headingLevelLabel(int level);

  // Quick note tab and picker.
  String get quickNoteEmpty;
  String get quickNoteChooseAction;
  String get quickNoteCreateAction;
  String get quickNoteNewTitle;
  String get quickNotePickerTitle;

  // Folder picker (T-TK-07).
  String get folderPickerNewFolder;
  String get folderPickerEmpty;
  String get folderPickerFilter;
  String get listFolderTitle;
  String get attachmentsFolderTitle;

  // Trash (M1).
  String get trashEmpty;
  String get trashFilterHint;
  String get trashNoMatches;
  String get trashEmptyAction;
  String get trashEmptyConfirm;
  String trashDeleteConfirm(String name);
  String get trashDeletePermanently;

  /// A restore or a permanent delete of a trashed note failed (#381):
  /// the sentence replaces the caught error's `toString()`.
  String get trashActionFailed;

  /// Emptying the trash failed (#381).
  String get trashEmptyFailed;

  // The open/create library screen.
  String get openLibraryIntro;
  String get openLibraryExisting;
  String get openLibraryCreate;
  String get openLibraryCreateTitle;
  String get openLibraryFolderName;
  String get openLibraryChooseFolder;
  String get openLibraryNoneInDocuments;
  String get openLibraryChooseParent;
  String get openLibraryUnsupported;

  /// The first index's counter, e.g. "412 of 10000 notes".
  String indexingCount(int done, int total);

  /// The word in front of that counter in the tree's footer, e.g.
  /// "Indexing…" (#1068).
  String get indexingTitle;

  /// What Search, Tags and Links say while the notes are still being read
  /// into the index (#1068).
  String get indexingPartial;

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  String get knownLibrariesTitle;
  String get libraryUnreachable;
  String get libraryOpenedToday;
  String get libraryOpenedYesterday;
  String libraryOpenedDaysAgo(int days);
  String libraryOpenedOn(DateTime when);
  String get libraryOpenNow;
  String get switchLibraryTitle;
  String get libraryForget;
  String libraryForgetTitle(String name);
  String get libraryForgetExplained;

  String get libraryForgetOpenExplained;

  // Android storage access.
  String get storageAccessAction;
  String get storageAccessNeeded;
  String get storageAccessExplained;
  String folderAccessDenied(Object error);
  String folderPickFailed(Object error);

  // Settings screen rows and messages.
  String get libraryPathTitle;
  String get reindexTitle;
  String get reindexDone;
  // Rebuilding deletes the index file and re-reads the notes into a fresh
  // one (#368), where re-indexing works on the index already there.
  String get rebuildIndexTitle;

  /// Re-reading the library from disk failed (issue #381).
  String get reindexFailed;
  String get closeLibraryTitle;
  String get exportLogTitle;
  String get exportLogSubtitle;
  String get exportLogEmpty;
  String get quickNoteUnset;
  String exportLogDone(Object target);
  String exportLogFailed(Object error);

  // Replace results (T-M3-10).
  String replaceNoMatch(String term);
  String replaceDone(int occurrences, String term, int notes);
  String replaceSkipped(int skipped);
  String replacePreviewEmpty(String term, String? only);

  // The replace panel's scope line (#381): what the run covers, built
  // from the table instead of the pairs "note"/"notes" composed here.
  String get replaceScopeWholeLibrary;

  /// The scope when the run is narrowed to one note: [note] is its path.
  String replaceScopeNote(String note);

  /// The scope when the run covers [count] matching notes.
  String replaceScopeNotes(int count);

  /// The notes that could not be written, appended to a run's outcome.
  String replaceWriteFailed(int count);

  // The about section (issue #80): the app's version and its changelog.
  String get versionTitle;
  String get changelogTitle;
  String get changelogEmpty;
  String get changelogProjectsNotice;
  String changelogWhatsNew(String version);

  // Note history (issues #13, #55, #67).
  String get noteHistoryTitle;
  String get noteMenuTooltip;
  String get historyCurrentVersion;
  String get historyCurrentSubtitle;
  String get historyToday;
  String get historyYesterday;
  String get historyReasonSession;
  String get historyReasonInterval;
  String get historyReasonRestore;
  String get historyReasonSync;
  String get historyReasonReplace;
  String get historyReasonExternal;
  String get historyReasonUnknown;
  String get historySyncBase;
  String get historyEmpty;
  String historyKept(int kept, int limit);
  String get historyBaseKept;
  String get historyOff;
  String get historyKeepAction;
  String get historyKeepTitle;
  String historyKeptDone(String name);
  String get historyReasonKept;
  String get historyKeptRelease;
  String get historyCompareTooltip;
  String get historyCompareAction;
  String get historyComparePick;
  String get historyCompareVersionsSubtitle;
  String get historyLoadFailed;
  String get historyCompareSubtitle;
  String get historyTabChanges;
  String get historyTabVersion;
  String get historyNoChanges;
  String get historyRestoreAction;
  String historyRestoreConfirmTitle(String when);
  String get historyRestoreConfirmBody;
  String get historyRestoreConfirm;
  String historyRestored(String when);
  String get historyRestoreFailed;
  String get actionUndo;
  String diffLineRange(int start, int end);
  String diffLineSingle(int line);
  String diffUnchanged(int count);
  String get historyTakeHunk;
  String historyRestoreSelectedAction(int count);
  String get historyRestoreSelectedConfirmBody;
  String get historyNoteChangedReloaded;
  String get historyVersionsTitle;
  String get historyVersionsSubtitle;
  String historyVersionsValue(int count);
  String get historyIntervalTitle;
  String get historyIntervalSubtitle;
  String get historyIntervalOff;
  String historyIntervalValue(int minutes);
  String get settingsSectionTranscription;
  String get transcriptionModelTitle;
  String get transcriptionModelNone;
  String get transcriptionLanguageTitle;
  String get transcriptionLanguageSubtitle;
  String transcriptionLanguageApp(String language);
  String get transcriptionLanguageDetect;
  String get transcriptionModelsTitle;
  String transcriptionModelsUsed(String size);
  String get transcriptionModelsInstalled;
  String get transcriptionModelsDownloading;
  String get transcriptionModelsAvailable;
  String get transcriptionModelsFooter;
  String get transcriptionModelDefault;
  String get transcriptionModelSlow;
  String get transcriptionModelHintTiny;
  String get transcriptionModelHintBase;
  String get transcriptionModelHintSmall;
  String get transcriptionModelHintMedium;
  String get transcriptionModelHintLarge;
  String transcriptionModelDeleteTitle(String model);
  String transcriptionModelDeleteBody(String size);
  String get downloadFailed;
  String get actionRetry;
  String get downloadRetrying;
  String downloadPaused(String progress);
  String get actionResume;
  String get audioTranscribe;

  /// A clip's menu entry and dialog to trim it (#1478).
  String get audioTrim;

  /// Why the trim entry is off for a clip that is not a WAV.
  String get audioTrimWavOnly;

  /// Said when a clip could not be trimmed.
  String get audioTrimFailed;

  /// Said once the original clip is replaced.
  String get audioTrimReplaced;

  /// A clip's menu entry saving its transcript as a note (#1477).
  String get audioTranscriptNote;

  /// Asks before the note of a transcript is replaced.
  String audioTranscriptNoteExists(String name);

  /// Said when a transcript's note could not be written.
  String get audioTranscriptNoteFailed;
  String get audioTranscribeUnsupported;
  String get transcriptionQueued;
  String get transcriptionPreparing;
  String transcriptionRunning(int percent);
  String transcriptionWaitingForModel(String model, int percent);
  String get transcriptionSaved;
  String get transcriptionNoSpeech;
  String get transcriptionFailed;
  String get transcriptionPickModelTitle;
  String get transcriptionPickModelBody;
  String get transcriptionPickModelAction;
  String get transcriptionModelRecommended;
  String get transcriptionExistingTitle;
  String get transcriptionExistingBody;
  String get transcriptionAppend;
  String get transcriptionReplace;

  /// The decimal separator of the language's numbers (`1.5` / `1,5`).
  String get decimalSeparator;
  String get settingsSectionSync;
  String get syncNotConfigured;
  String get syncNeverSynced;
  String syncLastSynced(String when);
  String get syncRunning;
  String syncScreenSubtitle(String library);
  String get syncUrlLabel;
  String get syncUrlRequired;
  String get syncUrlHint;
  String get syncBackendWebdav;
  String get syncBackendFolder;
  String get syncFolderLabel;
  String get syncFolderChoose;
  String get syncFolderHint;
  String get syncFolderRequired;
  String get syncHttpWarning;
  String get syncUserLabel;
  String get syncUserHint;
  String get syncPasswordLabel;
  String get syncPasswordHint;
  String get syncPasswordKeepHint;
  String get syncShowPassword;
  String get syncHidePassword;
  String get syncTestAction;
  String get syncTesting;
  String get syncRetargetWarning;
  String get syncTestOk;
  String get syncModeFull;
  String get syncModeCompatible;
  String syncTestOkSubtitle(String mode, int ms);
  String get syncCapBasic;
  String get syncCapEtags;
  String get syncCapNoEtags;
  String get syncCapNoEtagsDetail;
  String get syncCapGuarded;
  String get syncCapUnguarded;
  String get syncCapUnguardedDetail;
  String get syncCapMove;
  String get syncCapNoMove;
  String get syncCapNoMoveDetail;
  String get syncCompatibleNote;
  String get syncTestInvalidUrl;
  String get syncTestInvalidUrlHint;
  String get syncTestOffline;
  String get syncTestOfflineHint;
  String get syncTestAuth;
  String get syncTestAuthHint;
  String get syncTestNotFound;
  String get syncTestNotFoundHint;
  String get syncTestUnsupported;
  String get syncTestUnsupportedHint;
  String get syncTestFailed;

  /// The destination could not be stored: the secure storage refused the
  /// password (issue #1244).
  String get syncSaveFailed;
  // A self-signed destination, trusted once by fingerprint (#454).
  String get syncTestCertificate;
  String get syncTestCertificateHint;
  String get syncCertTrustTitle;
  String syncCertTrustBody(String host, String fingerprint);
  String get syncCertTrustAction;
  String get syncCertTrustedTitle;
  String syncCertTrustedSubtitle(String fingerprint);
  String get syncCertForgetTitle;
  String get syncCertForgetBody;
  String get syncCertForgetAction;
  String get syncNowAction;
  String get syncSectionServer;
  String get syncServerRow;
  String get syncRetestTitle;
  String syncProbedAgo(String when);
  String get syncDisconnectTitle;
  String get syncDisconnectSubtitle;
  String get syncDisconnectConfirmTitle;
  String get syncDisconnectConfirmBody;
  String get syncDisconnectConfirm;
  String get syncFirstTitle;
  String get syncFirstIntro;
  String get syncFirstUpload;
  String get syncFirstDownload;
  String get syncFirstBoth;
  String get syncFirstBothHint;
  String get syncFirstNoDelete;
  String get syncStartAction;
  String syncMassTrashTitle(int count);
  String syncMassTrashBody(int count, int total);
  String get syncMassTrashHint;
  String get syncMassTrashConfirm;
  String syncMassDeleteTitle(int count);
  String syncMassDeleteBody(int count, int total);
  String get syncMassDeleteConfirm;
  String get syncStageConnecting;
  String get syncStageComparing;
  String syncStageApplying(int done, int total);
  String get syncStatusWarnings;
  String syncConflictsHeader(int count);
  String get syncConflictHint;
  String get syncResolveAction;
  String syncFailuresHeader(int count);
  String get syncFailuresHint;
  String get syncAbortAuth;
  String get syncAbortMissingPassword;
  String get syncAbortOffline;
  String get syncAbortRemoteMissing;
  String get syncAbortUnsupported;
  String get syncAbortFailed;
  String get syncAbortNotConfirmed;
  String get syncAbortNothingTouched;
  String syncLastSuccess(String when);
  String get syncNoSuccessYet;
  String get syncUpdatePasswordAction;
  String get syncRetryAction;
  String get syncOpenSettingsAction;
  String syncTrashedSnack(int count);
  String syncConflictsSnack(int count);
  String get syncShowAction;
  String get syncConflictTitle;
  String get syncConflictBinary;
  String get syncConflictKeepNote;
  String get syncKeepLocal;
  String get syncKeepRemote;
  String get syncConflictLoadFailed;
  String get syncResolveFailed;
  String get syncResolved;
  String get syncConflictMoved;
  String get syncSectionWhen;
  String get syncAutoTitle;
  String get syncAutoSubtitle;
  String get syncIntervalTitle;
  String get syncIntervalSubtitle;
  String get syncIntervalDialogBody;
  String syncIntervalMinutes(int count);
  String get syncIntervalNever;
  String get syncWifiOnlyTitle;
  String get syncWifiOnlySubtitle;
  String syncPendingChanges(int count);
  String syncRetryIn(String wait);
  String syncWaitSeconds(int seconds);
  String syncWaitMinutes(int minutes);
  String get syncWaitingForWifi;
  String get syncWaitingForNetwork;
  String get syncMobileDataHint;
  String get syncQueueKeptHint;
  String get syncAutoPaused;
  String get syncPausedAuthHint;
  String get syncPausedServerHint;
  String get syncPausedConfirmHint;
  String get syncNeedsConfirmation;
  String get syncMergeIntro;
  String get syncMergeClean;
  String get syncMergeNoBase;
  String syncMergeOverlap(int index, int total);
  String get syncMergeFromLocal;
  String get syncMergeFromRemote;
  String get syncMergeRemovedLines;
  String get syncMergeAbsentLines;
  String get syncMergeKeepLocal;
  String get syncMergeKeepRemote;
  String get syncMergeKeepBoth;
  String get syncMergeSave;
  String get syncMergeKeepWhole;

  // The welcome deck and the guided tour (#308).

  String get welcomeSkip;
  String get welcomeNext;
  String get welcomeBack;
  String get welcomeStart;
  String get welcomeClose;
  String get welcomeNotesTitle;
  String get welcomeNotesBody;
  String get welcomeModesTitle;
  String get welcomeModesBody;
  String get welcomeKindsTitle;
  String get welcomeKindsBody;
  String get welcomeWorkTitle;
  String get welcomeWorkBody;
  String get welcomeReadTitle;
  String get welcomeReadBody;
  String get welcomeDaysTitle;
  String get welcomeDaysBody;
  String get welcomeQuestionTitle;
  String get welcomeQuestionNote;
  String get welcomeAnswerNone;
  String get welcomeAnswerNoneHint;
  String get welcomeAnswerSome;
  String get welcomeAnswerSomeHint;
  String get welcomeAnswerFluent;
  String get welcomeAnswerFluentHint;
  String get welcomeTourOffer;
  String get welcomeTourOfferNote;
  String get welcomeDeckCommand;
  String get welcomeTourCommand;
  String get tourDone;
  String get tourOfferTitle;
  String get tourOfferBody;
  String get tourOfferYes;
  String get tourOfferNo;
  String get tourTreeTitle;
  String get tourTreeBody;
  String get tourCreateTitle;
  String get tourCreateBody;
  String get tourNoteTitle;
  String get tourNoteBody;
  String get tourModesTitle;
  String get tourModesBody;
  String get tourToolbarTitle;
  String get tourToolbarBody;
  String get tourCheatsheetTitle;
  String get tourCheatsheetBody;
  String get tourCheatsheetOpen;
  String get tourLibraryTitle;
  String get tourLibraryBody;
  String get tourPlacesBody;
  String get tourBarBody;
  String get tourColumnTitle;
  String get tourColumnBody;
  String get tourSearchBody;
  String get tourCreatePhoneBody;
  String get tourMoreBody;
  String get tourNotePhoneBody;
  String get tourDockTitle;
  String get tourDockBody;
  String welcomePageOf(int page, int of);

  // Cascading a checklist tick (#326).

  String get cascadeChecklistTitle;
  String get cascadeChecklistSubtitle;
  String get linkPreviewTitle;
  String get linkPreviewSubtitle;
  String get linkPreviewOpen;

  // The wikilink suggester panel (#475): the caption over the list, its own
  // words when nothing matched, the alias a row was found through, the form
  // a book offers, and the keys drawn in its footer.
  //
  // The named things come in as arguments: the caption names the note (or
  // the book) being linked to, and the empty sentence quotes what was
  // typed. A language writes them where its own grammar puts them, and its
  // own quotes around them.

  /// `Headings in <name>`, drawn over the headings a `#` offers.
  String wikilinkHeadingsIn(String named);
  String wikilinkBlocksIn(String named);
  String get wikilinkHeadingsEverywhere;
  String get wikilinkBlocksEverywhere;

  /// `Places in <name>`, drawn over the places a book offers.
  String wikilinkPlacesIn(String named);

  /// The name a caption carries when the note being linked to is the one
  /// being edited.
  String get wikilinkThisNote;

  /// The panel's sentence when no heading matched [query].
  String wikilinkNoMatchHeading(String query);
  String wikilinkNoMatchBlock(String query);

  /// The panel's sentence when no note matched [query].
  String wikilinkNoMatchNote(String query);
  String wikilinkNoMatchFile(String query);

  /// What stands under [wikilinkNoMatchHeading].
  String get wikilinkNoHeading;
  String get wikilinkNoBlock;
  String get wikilinkNoHeadingAnywhere;
  String get wikilinkNoBlockAnywhere;

  /// What stands under [wikilinkNoMatchNote].
  String get wikilinkNoNote;

  /// The pill on a row that was found through an alias.
  String wikilinkAlias(String alias);

  /// The note over a book's place form, which is a form and not a list.
  String get wikilinkBookNote;

  /// The footer's words, beside the keys that do them.
  String get wikilinkFooterMove;
  String get wikilinkFooterOr;
  String get wikilinkFooterInsert;
  String get wikilinkFooterClose;

  /// The dimmed note beside a book's `page=`.
  String get suggesterPageHint;

  /// The dimmed note beside a book's `chapter=`.
  String get suggesterChapterHint;

  // What the template checker found, in the words of the hint (T-TPL-09).
  //
  // The checker reports what is wrong as data — the problem and the pieces
  // it names — and the hint builds the sentence here, so it reads in the
  // active language. The pieces are code the template is written in (a
  // placeholder or filter name, a date token, a date format), so they stay
  // as written.

  /// Braces that open and never close.
  String get templateProblemUnclosedBraces;

  /// Braces that close with nothing open before them.

  /// A `{{…}}` with no name in it.
  String get templateProblemEmptyPlaceholder;

  /// A placeholder name the engine does not answer.
  String templateProblemUnknownPlaceholder(String name);

  /// An `{{ask}}` or `{{choice}}` with no label to ask with.
  String templateProblemAskNoLabel(String name);

  /// A `{{counter}}` with no name to count under.
  String templateProblemCounterNoName(String name);

  /// A `{{cursor}}` with filters, which the caret has nothing to apply.
  String templateProblemCursorFilters(String name);

  /// A date format whose quote never closes.
  String get templateProblemUnclosedQuote;

  /// A date-format token the engine does not know.
  String templateProblemUnknownDateToken(String token);

  /// A `|` with no filter name after it.
  String get templateProblemEmptyFilter;

  /// A date move where the engine reads text, with the placeholders that
  /// take one.
  String templateProblemDateMove(String filter, String formats);

  /// A `+…`/`-…` filter that is not a count and a unit.
  String templateProblemNotADateMove(String filter);

  /// A `startof:`/`endof:` the engine does not snap to, with the units it
  /// does.
  String templateProblemSnapUnit(String filter, String units, String unit);

  /// A `pad:` whose width is not a number.
  String templateProblemPadWidth(String filter, String argument);

  /// A filter name the engine does not answer.
  String templateProblemUnknownFilter(String name);

  // Text recognition (#593).

  /// The engine and its version.
  String ocrEngineName(String version);

  /// The Text recognition area (#593).
  String get settingsSectionTextRecognition;

  /// What text recognition does, atop its settings.
  String get ocrIntro;

  /// The engine section.
  String get ocrEngineTitle;

  /// The engine row's state: the distribution's library.
  String get ocrEngineSystem;

  /// The engine row's state: shipped in the package.
  String get ocrEngineBundled;

  /// The engine row's state: no build for this device.
  String get ocrEngineUnavailable;

  /// Asks before deleting the downloaded engine.
  String get ocrEngineDeleteTitle;

  /// The models’ quality setting.
  String get ocrQualityTitle;

  /// tessdata_fast.
  String get ocrQualityFast;

  /// tessdata_best.
  String get ocrQualityBest;

  /// What the two qualities trade.
  String get ocrQualityHint;

  /// The default recognition language.
  String get ocrLanguageTitle;

  /// The second language read with the default.
  String get ocrAlsoTitle;

  /// What "Also" is for.
  String get ocrAlsoSubtitle;

  /// No second language.
  String get ocrAlsoNone;

  /// The downloaded languages’ heading, with their size.
  String ocrOnDevice(String size);

  /// The heading of the languages to download.
  String get ocrOtherLanguages;

  /// The language search field’s hint.
  String ocrSearchLanguages(int count);

  /// The badge on the default language.
  String get ocrLanguageDefault;

  /// Asks before deleting a language.
  String ocrLanguageDeleteTitle(String language);

  /// What deleting an OCR file frees.
  String ocrDeleteBody(String size);

  // Recognize text (#594).

  /// The command, and the dialog that asks how (#594).
  String get ocrRecognizeAction;

  /// The dialog's pages choice.
  String get ocrPagesTitle;

  /// Every page of the PDF.
  String ocrPagesAll(int count);

  /// The page on screen.
  String ocrPagesThis(int page);

  /// A range of pages: its first.
  String get ocrPagesFrom;

  /// A range of pages: its last.
  String get ocrPagesTo;

  /// Where the text goes.
  String get ocrSavedAs;

  /// What the sidecar is.
  String get ocrSavedAsHint;

  /// A PDF that already carries text, so it may not need recognizing.
  String get ocrPdfHasText;

  /// What a first recognition downloads.
  String ocrNeedsDownload(String size);

  /// That the download happens once.
  String get ocrNeedsDownloadHint;

  /// Recognizes after the download it needs.
  String get ocrDownloadAndRecognize;

  /// The progress of a recognition.
  String ocrRecognizing(int page, int total);

  /// A recognition fetching its engine or languages.
  String get ocrPreparing;

  /// A recognition finished.
  String ocrRecognized(int words);

  /// Opens the recognized text.
  String get ocrOpenText;

  /// A recognition that failed.
  String get ocrFailed;

  /// Why the Recognize text command is off.
  String get commandNeedOcrFile;

  // The scan and its text (#595).

  /// The pane, or the switch side, showing the recognized text (#595).
  String get ocrTextTitle;

  /// The switch side showing the scan.
  String get ocrScanTitle;

  /// Opens the recognized text as a note.
  String get ocrOpenAsNote;

  /// Shows the Text pane beside the scan.
  String get ocrShowText;

  /// Hides the Text pane.
  String get ocrHideText;

  /// Copies the recognized text.
  String get ocrCopyText;

  /// The title of the text read from an area (#1479).
  String get ocrAreaTitle;

  /// Reads the text of a part of the picture, page or comic page.
  String get ocrAreaAction;

  /// Said when the area held no text.
  String get ocrAreaNothing;

  // Recognized lines on the scan (#596).

  /// Lines a hand edit left without their place on the scan (#596).
  String ocrLostPlaces(int page, int lines);

  /// Reads that page again.
  String ocrRecognizeAgain(int page);

  /// Capturing a web page as a note (#531): the command, the dialog's title.
  String get captureWebPage;

  /// The field of the page's address.
  String get capturePageField;

  /// Under the address, when it came from the clipboard.
  String get captureFromClipboard;

  /// An address that is not a web page's.
  String get captureInvalidUrl;

  /// Reads the page at the address typed.
  String get captureRead;

  /// The page is downloading.
  String get captureDownloading;

  /// The page downloaded, and how large it was.
  String captureDownloaded(String size);

  /// The download had too little text.
  String captureFewWords(int words);

  /// The page runs in a browser, after too little text.
  String get captureRunningBrowser;

  /// What the browser a page runs in can reach.
  String get captureBrowserPrivacy;

  /// The article was found by running the page in a browser.
  String get captureReadInBrowser;

  /// A page read with no article in it.
  String get captureNoArticle;

  /// The field of the note's title.
  String get captureTitleField;

  /// The field of the folder the note goes in.
  String get captureFolderField;

  /// The field a tag is added from.
  String get captureAddTag;

  /// The heading of what the note will be.
  String get capturePreview;

  /// How long the article is, and how long it takes to read.
  String captureWordsMinutes(int words, int minutes);

  /// Whether the article's pictures are downloaded into the attachments
  /// folder.
  String captureDownloadPictures(int count, String folder);

  /// The heading of what was left out of the page.
  String get captureRemoved;

  /// The page's scripts and styles, left out.
  String captureRemovedCode(int scripts, int styles);

  /// The page's navigation menu, left out.
  String get captureRemovedMenu;

  /// The page's cookie banner, left out.
  String get captureRemovedBanner;

  /// The rest of the page around the article — its footer, related posts —
  /// left out.
  String captureRemovedAround(int words);

  /// Saves the captured page as a note.
  String get captureSaveNote;

  /// The note is being saved, its pictures downloaded.
  String get captureSaving;

  /// The notice a captured page with no article gets in its note, as
  /// Markdown:
  /// its link to the page is kept.
  String captureUnreadableNotice(String url);

  /// A capture refused: the address is not http or https.
  String get captureFailScheme;

  /// A capture failed: too many redirects.
  String get captureFailRedirects;

  /// A capture failed: no answer in time.
  String get captureFailTimeout;

  /// A capture failed: the page is too large.
  String get captureFailTooLarge;

  /// A capture failed: the address is a file, not a page.
  String get captureFailNotHtml;

  /// A capture failed: the site answered with an error status.
  String captureFailStatus(String code);

  /// A capture failed: the page could not be reached.
  String get captureFailNetwork;

  /// A link dragged over the window.
  String get captureDropHint;

  /// What a link dropped on the window does.
  String get captureDropDetail;

  /// The title of the sheet a browser's share opens (#531).
  String get captureSaveToNiman;

  /// Under the share sheet's Save: the capture goes on without the app on
  /// screen.
  String get captureBackgroundHint;

  /// A shared quote goes at the end of a note the user picks.
  String get captureAppendToNote;

  /// Appends the shared quote.
  String get captureAppend;

  /// The notification while a shared page is read.
  String captureReadingHost(String host);

  /// The notification once a shared page is a note.
  String captureSavedTitle(String title);

  /// Under it: where the note is, how long, and how many pictures came.
  String captureSavedBody(String folder, int words, int images);

  /// The notification once a shared page with no article is a note.
  String get captureSavedUnreadable;

  /// Under it: what such a note keeps.
  String captureUnreadableBody(String host);

  /// The notification once a shared quote is in a note.
  String captureQuoteAdded(String note);

  /// Under it: the page the quote came from.
  String captureQuoteFrom(String title);

  /// The notification when a shared page could not be captured.
  String captureFailedTitle(String host);

  /// A notification's button: the app, the note's folder in the tree.
  String get captureShowFolder;

  /// A notification's button: opens the note a capture made (#531).
  String get captureOpen;

  /// The share sheet's tab for text selected on a page.
  String get captureQuote;

  /// A shared quote goes in a new note in [folder].
  String captureNewNoteIn(String folder);

  /// Downloads a page's pictures into [folder], before their number is
  /// known.
  String captureDownloadPicturesTo(String folder);

  /// Highlights the selected passage of a PDF or a book (#626).
  String get highlightAction;

  /// A highlight, among the marks a tap asks between.
  String get highlightMark;

  /// Gathers a file's highlights and annotations (#1474).
  String get gatherHighlightsAction;

  /// What gathering says with nothing to gather.
  String get gatherHighlightsEmpty;

  /// Keeps the gathering in the file's companion note.
  String get gatherHighlightsKeep;

  /// Said once it is kept.
  String get gatherHighlightsKept;

  /// The heading of the gathered section in a note.
  String get gatherHighlightsHeading;

  /// A highlight's action: takes it out of its note.
  String get highlightRemove;

  /// A highlight could not be written into its note.
  String get highlightFailed;

  /// A highlight colour, as a swatch is named.
  String get highlightYellow;

  /// A highlight colour, as a swatch is named.
  String get highlightGreen;

  /// A highlight colour, as a swatch is named.
  String get highlightBlue;

  /// A highlight colour, as a swatch is named.
  String get highlightPink;

  /// The selection bar's button that reads aloud from the selection.
  String get selectionListen;

  /// The selection bar's dot that highlights the passage in a colour.
  String get highlightInYellow;

  /// The selection bar's dot that highlights the passage in a colour.
  String get highlightInGreen;

  /// The selection bar's dot that highlights the passage in a colour.
  String get highlightInBlue;

  /// The selection bar's dot that highlights the passage in a colour.
  String get highlightInPink;

  /// The Android apps that take a selection's text: the row and its sheet.
  String get otherApps;

  /// Under [otherApps]: what they are, and [count] of them.
  String otherAppsCount(int count);

  /// Over the pinned ones, in the sheet of [otherApps].
  String get otherAppsPinned;

  /// Over the others, in the sheet of [otherApps].
  String get otherAppsAll;

  /// At the foot of the sheet of [otherApps]: what its pins do.
  String get otherAppsPinHint;

  /// [app], a name, is gone or did not take the text handed to it.
  String otherAppsFailed(String app);

  /// The arrow from [otherApps] to the sheet of [tabMore].
  String get otherAppsBack;

  /// A highlight's action: copies its passage.
  String get highlightCopy;

  /// Paste as Markdown (#531): the clipboard's HTML pasted as Markdown —
  /// the command, and the editor menu's entry.
  String get pasteAsMarkdown;

  /// Said once the clipboard's HTML is pasted as Markdown, with Undo.
  String get pastedAsMarkdown;

  /// The same, when the paste links to the page at [host].
  String pastedAsMarkdownWithLink(String host);

  /// Spreadsheet cells, or a CSV file's lines, pasted as a Markdown table
  /// (issue #1248).
  String get pastedAsTable;

  /// A URL pasted over a line of text, which became a link to it (issue #1397).
  String get pastedAsLink;

  /// The action that puts the clipboard's text back in place of the table.
  String get pasteAsText;

  /// A pasted or dropped file could not be copied into the attachments
  /// folder (issues #1249, #1250).
  String attachFailed(String name);

  /// Settings → Navigation (#536): the area, its intro, the two homes of
  /// the layout, and what the locked destination says.
  String get settingsAreaNavigation;
  String get navigationIntro;
  String get navigationScopeLibrary;
  String get navigationScopeDevice;
  String get tabMore;
  String get navigationPhoneBar;

  /// The sections of Settings → Navigation, the moves of a place's menu, and
  /// why one is refused.
  String get navigationSectionBar;
  String get navigationSectionMore;
  String get navigationSectionHidden;
  String get navigationNothingHidden;
  String get navigationMoveToBar;
  String get navigationMoveUnderMore;
  String get navigationBarFull;
  String get navigationLastInBar;
  String navigationNotInBar(String place);
  String backToPlace(String place);
  String get morePlaces;
  String get moreImportConvert;
  String moreSyncConflicts(int count);
  String get navigationAlwaysShown;
  String get featuresTitle;
  String get featureOffInFeatures;
  String get featureOffInLibrary;
  String featureOffInLibraryNamed(String feature);
  String get featureNameSearch;
  String get featureNameQuickNote;
  String get featureNameTemplates;
  String get featureNameCapture;
  String get featureNameTodo;
  String get featureNameJournal;
  String get featureNameCalendar;
  String get featureNameLists;
  String get featureNameShopping;
  String get featureNameAudio;
  String get featureNameTranscription;
  String get featureNameSlides;
  String get featureNameFlashcards;
  String get featureNameReaders;
  String get featureNameAnnotations;
  String get featureNameOcr;
  String get featureNameHome;
  String get featureNameWidgets;
  String get featuresDescription;
  String get featuresPresetLabel;
  String get featurePresetEverything;
  String get featurePresetWriting;
  String get featurePresetNotesOnly;
  String get featurePresetTasks;
  String get featurePresetCustom;
  String get featurePresetEverythingHint;
  String get featurePresetWritingHint;
  String get featurePresetNotesOnlyHint;
  String get featurePresetTasksHint;
  String get featuresSectionFinding;
  String get featuresSectionPlanning;
  String get featuresSectionKinds;
  String get featuresSectionReading;
  String get featuresSectionAround;
  String featureNeeds(String feature);
  String get featureAboutSearch;
  String get featureAboutQuickNote;
  String get featureAboutTemplates;
  String get featureAboutCapture;
  String get featureAboutTodo;
  String get featureAboutJournal;
  String get featureAboutCalendar;
  String get featureAboutLists;
  String get featureAboutShopping;
  String get featureAboutAudio;
  String get featureAboutTranscription;
  String get featureAboutSlides;
  String get featureAboutFlashcards;
  String get featureAboutKanban;
  String get featureAboutReaders;
  String get featureAboutAnnotations;
  String get featureAboutCatalogs;
  String get featureAboutOcr;
  String get featureAboutHome;
  String get featureAboutWidgets;
  String get featureOffSearch;
  String get featureOffQuickNote;
  String get featureOffTemplates;
  String get featureOffCapture;
  String get featureOffTodo;
  String get featureOffJournal;
  String get featureOffCalendar;
  String get featureOffKind;
  String get featureOffTranscription;
  String get featureOffReaders;
  String get featureOffAnnotations;
  String get featureOffOcr;
  String get featureOffHome;
  String get featureOffWidgets;
  String get featuresIntroTitle;
  String get featuresIntroBody;
  String get featuresIntroDone;
  String get featuresCreatedTitle;
  String get featuresCreatedBody;
  String get featuresShowIntroTitle;
  String get featuresShowIntroBody;
  String get featuresShowIntroAction;
  String featuresRemindersCancelled(int count);
  String get navigationStart;
  String navigationStartHidden(String hidden, String start);

  // Slide notes (#534).
  String get newSlidesTitle;
  String get newSlidesDefault;
  String get showSlidesTooltip;
  String get slidesPresent;
  String get slidesPresenterView;
  String get slidesMarkdownPreview;
  String get slidesExportPdf;
  String get slidesSpeakerNotes;
  String get slidesOverview;
  String get slidesNotes;
  String get slidesExit;
  String get slidesPrevious;
  String get slidesNext;
  String get slidesNow;
  String get slidesElapsed;
  String get slidesSlideOnly;
  String get slidesPause;
  String get slidesRestart;
  String get slidesSwipeToExit;
  String get slidesMarkdown;
  String get commandNeedSlidesNote;
  String get slidesTemplateSecond;
  String get slidesTemplatePoint;
  String get slidesTemplateNote;

  // Home (#535): the destination, its tiles, and what they say empty.
  String get tabHome;
  String get homeTileActions;
  String get homeTileJournalToday;
  String get homeTileTasksDue;
  String get homeTileRecent;

  /// The Home's Continue reading tile (#1473).
  String get homeTileContinueReading;
  String get homeTilePinned;
  String get homeTileJournalCalendar;
  String get homeTileTopTags;
  String get homeTileRandomNote;
  String get homeTileSearch;
  String get homeJournalEmpty;
  String get homeJournalWrite;
  String get homeTasksEmpty;

  /// The Home's events tile (#730).
  String get homeTileEventsToday;

  /// What the events tile says on a day with nothing on it.
  String get homeEventsEmpty;
  String get homeNotesEmpty;

  /// What Continue reading says with no file started (#1473).
  String get homeReadingEmpty;
  String get homePinnedEmpty;
  String get homeTagsEmpty;
  String get homeSearchEmpty;
  String get homeSearchNoQuery;
  String get homeRandomAnother;

  // Home (#535): editing it — the grid, the list, where it is kept.
  String get homeEdit;
  String get homeEditDone;
  String get homeReset;
  String get homeResetTitle;
  String get homeResetBody;
  String get homeUseLibraryTitle;
  String get homeUseLibraryBody;
  String get homeUseLibraryConfirm;
  String get homeAddTiles;
  String get homeHiddenTiles;
  String get homeTileOnHome;
  String get homeTileHide;
  String get homeTileShow;
  String get homeTileMove;
  String get homeMoveLeft;
  String get homeMoveRight;
  String get homeMoveUp;
  String get homeMoveDown;
  String get homeWider;
  String get homeNarrower;
  String get homeTaller;
  String get homeShorter;
  String get homeTileSettings;
  String get homeSearchName;
  String get homeSearchQuery;
  String get homeSearchQueryHint;
  String get homeGridHint;
  String get homeColumnHint;

  // Home (#535): its actions, their editor and what breaks them.
  String get homeActionAdd;
  String get homeActionAsk;
  String get homeActionAskHint;
  String get homeActionCaptureFolder;
  String get homeActionDefaultFolder;
  String get homeActionContext;
  String get homeActionEdit;
  String get homeActionFieldAdd;
  String get homeActionFieldKey;
  String get homeActionFields;
  String get homeActionFixed;
  String get homeActionFixedHint;
  String get homeActionFolder;
  String get homeActionIcon;
  String get homeActionKind;
  String get homeActionKindOpenNote;
  String get homeActionLabel;
  String get homeActionNoNote;
  String get homeActionNote;
  String get homeActionNoTemplate;
  String get homeActionNoteName;
  String get homeActionOpenAfter;
  String get homeActionProject;
  String get homeActionTemplate;
  String homeActionMissing(String path);
  String get flashcardsName;
  String get newFlashcardsTitle;
  String get newFlashcardsDefault;
  String get showFlashcardsTooltip;
  String get flashcardsNoCategory;
  String flashcardsDueCount(int count);
  String flashcardsNewCount(int count);
  String flashcardsCardCount(int count);
  String flashcardsStudyCount(int count);
  String flashcardsStudyCards(int count);
  String get flashcardsStudyDeck;
  String get flashcardsAddCard;
  String get flashcardsQuestion;
  String get flashcardsAnswer;
  String get flashcardsNextColumn;
  String get flashcardsDue;
  String get flashcardsNew;
  String flashcardsInDays(int count);
  String flashcardsInMonths(int count);
  String flashcardsInYears(int count);
  String get flashcardsRepeated;
  String get flashcardsRepeatedTip;
  String get flashcardsEmpty;
  String get flashcardsEditCard;
  String get highlightCardsAction;
  String get highlightCardsCommand;
  String get highlightCardsTitle;
  String get highlightCardsCategory;
  String get highlightCardsExisting;
  String highlightCardsDone(int made, int already, String deck);
  String get highlightCardsNotDeck;
  String get highlightCardsNone;
  String get flashcardsSuspend;
  String get flashcardsResume;
  String get flashcardsBury;
  String get flashcardsSuspended;
  String get flashcardsBuried;
  String get flashcardsLeech;
  String get flashcardsSentence;
  String get flashcardsEditNote;
  String flashcardsKindRows(int count);
  String flashcardsKindLines(int count);
  String flashcardsKindClozes(int count);
  String get flashcardsEditMarkdown;
  String get flashcardsColumnsTitle;
  String get flashcardsQuestionColumn;
  String get flashcardsAnswerColumn;
  String get flashcardsColumnsNone;
  String get flashcardsResetAction;
  String get flashcardsResetTitle;
  String get flashcardsResetBody;
  String get flashcardsResetConfirm;
  String get commandNeedFlashcardNote;
  String get flashcardsCardsLabel;
  String get flashcardsShowAnswer;
  String get flashcardsGradeAgain;
  String get flashcardsGradeHard;
  String get flashcardsGradeGood;
  String get flashcardsGradeEasy;
  String get flashcardsToday;
  String get flashcardsTomorrow;
  String flashcardsReviewTitle(String deck);
  String flashcardsAgainCount(int count);
  String get flashcardsDoneToday;
  String flashcardsReviewedCount(int count);
  String flashcardsMinutes(int count);
  String flashcardsNextOn(String when);
  String get flashcardsNothingScheduled;
  String get flashcardsNextDeck;
  String get flashcardsBackToDeck;
  String get flashcardsEndReview;
  String get tabStudy;
  String get studyEmpty;
  String get studyEmptyHint;
  String get studyStatsTitle;
  String get studyStatsForecast;
  String get studyStatsReviewed;
  String studyStatsRetention(int percent);
  String studyStatsStreak(int days);
  String get studyStatsToday;

  // Statistics: the page, the question and the switches (#1576).
  String get statisticsWeek;
  String get statisticsMonth;
  String get statisticsYear;
  String get statisticsTasks;
  String get statisticsJournal;
  String get statisticsBooks;
  String get statisticsReading;
  String get statisticsStudy;
  String get statisticsCards;
  String get statisticsWords;
  String get statisticsNotes;
  String statisticsSince(String date);
  String statisticsHours(int hours);
  String get statisticsFromFiles;
  String get statisticsFromRecord;
  String get statisticsNothing;
  String statisticsActiveDays(int days);
  String get statisticsLess;
  String get statisticsMore;
  String get statisticsRecorded;
  String get statisticsAskTitle;
  String get statisticsAskBody;
  String get statisticsReadingHint;
  String get statisticsStudyHint;
  String get statisticsWordsHint;
  String get statisticsAskPrivacy;
  String get statisticsRecord;
  String get statisticsPrevious;
  String get statisticsNext;
  String get homeTileActivity;
  String get statisticsThisWeek;
  String get studyStatsRecorded;
  String get statisticsGoals;
  String get statisticsGoalsHint;
  String get statisticsGoalBooks;
  String get statisticsGoalMinutes;
  String statisticsBooksIn(String year);
  String get statisticsReadToday;
  String statisticsOf(String done, String goal);
  String get statisticsGoalNeedsReading;
  String get featureAboutStatistics;
  String get featureOffStatistics;
  String get settingsWordsStatistics;

  String get settingsNewCardsPerDay;
  String get settingsNewCardsPerDayHint;
  String get settingsSuspendLeeches;
  String settingsSuspendLeechesHint(int lapses);
  String get settingsStudyStartOver;
  String get settingsResetAllReviews;
  String get resetAllReviewsTitle;
  String get resetAllReviewsBody;
  String get makeFlashcardsTitle;
  String get makeFlashcardsDeck;
  String get makeFlashcardsDeckHint;
  String get makeFlashcardsWrites;
  String makeFlashcardsAction(int count);
  String get makeFlashcardsNone;
  String get commandNeedPlainNote;

  /// What the line commands wait on (#1391): the note is open in an editor,
  /// not shown only as its preview.
  String get commandNeedEditorOpen;
  String get studyNothingToday;
  // Kanban boards (#1166).
  String get featureNameKanban;
  String get newKanbanHere;
  String get newKanbanTitle;
  String get newKanbanDefault;
  String get featureNameWhiteboards;
  String get featureAboutWhiteboards;

  /// The switch, and the place, of the projects (#1587).
  String get featureNameProjects;
  String get featureAboutProjects;

  /// The app's own project type, and the names of its notes, folders and
  /// fields: written into the library's templates once, in the language in use
  /// (#1589).
  String get novelType;
  String get novelManuscript;
  String get novelScenes;
  String get novelCharacters;
  String get novelWorld;
  String get novelScene;
  String get novelCharacter;
  String get novelPlace;
  String get novelEvent;

  /// The New project form and the ways to it (#1590).
  String get newProjectTitle;

  /// A folder's menu: it becomes a project where it is (#1590).
  String get projectMakeFolder;
  String get projectFolderTaken;

  /// The types of the New project form, and what each is for.
  String get projectTypeEmpty;
  String get projectTypeEmptyAbout;
  String get projectTypeNovelAbout;

  /// The Course type (#1603): its templates are written in these.
  String get courseType;
  String get projectTypeCourseAbout;

  /// The Research type (#1604): its templates are written in these.
  String get researchType;
  String get projectTypeResearchAbout;

  /// The Thesis type: a research whose text is a book.
  String get thesisType;
  String get projectTypeThesisAbout;

  /// The Software type (#1604): its templates are written in these.
  String get softwareType;
  String get projectTypeSoftwareAbout;
  String get softwareBody;
  String get softwareDecision;
  String get softwareDecisions;
  String get softwareVersions;
  String get softwareWork;
  String get softwareWorks;
  String get softwareProblem;
  String get softwareProblems;
  String get softwareTaken;
  String get softwareWhy;
  String get softwareProposed;
  String get softwareInForce;
  String get softwareSuperseded;
  String get softwareReplaces;
  String get softwareReleaseDay;
  String get softwarePlanned;
  String get softwareReleased;
  String get softwareSeverity;
  String get softwareSevere;
  String get softwareMedium;
  String get softwareMinor;
  String get softwareOpen;
  String get softwareSolved;
  String get softwareRejected;
  String get softwareNews;
  String get softwareRepeat;
  String get softwareCause;
  String get softwareOpenProblems;
  String get softwareDecided;
  String get softwareUnexplained;
  String get researchBody;
  String get researchQuestions;
  String get researchSource;
  String get researchSources;
  String get researchExperiment;
  String get researchExperiments;
  String get researchDraft;
  String get researchDrafts;
  String get researchOpen;
  String get researchPartly;
  String get researchSettled;
  String get researchAnswer;
  String get researchAgainst;
  String get researchToRead;
  String get researchRead;
  String get researchStart;
  String get researchEnd;
  String get researchToPrepare;
  String get researchConcluded;
  String get researchResult;
  String get researchCited;
  String get researchToWrite;
  String get researchWriting;
  String get researchRevising;
  String get researchFinished;
  String get researchMethod;
  String get researchObservations;
  String get researchUnderWay;
  String get researchOpposing;
  String get researchUnasked;
  String get courseBody;
  String get courseProgress;
  String get courseNext;
  String get courseReview;
  String get courseLesson;
  String get courseLessons;
  String get courseAssignment;
  String get courseAssignments;
  String get courseTopic;
  String get courseTopics;
  String get courseMaterial;
  String get courseMaterials;
  String get courseDue;
  String get courseToAttend;
  String get courseAttended;
  String get courseReviewed;
  String get courseDoing;
  String get courseHandedIn;
  String get courseGrade;
  String get courseUnderstood;
  String get courseNo;
  String get coursePartly;
  String get courseYes;
  String get courseNeeds;
  String get projectTypeOwnAbout;

  /// Above the list of the notes and folders a new project makes.
  String get projectWillCreate;

  /// How much of a project is written, against its goal.
  String projectWordsOf(int words, int goal);

  /// The Projects place in a library with none.
  String get projectsEmpty;
  String get projectsEmptyHint;

  /// The library's folder for new projects.
  String get projectsFolderTitle;
  String get projectsFolderSubtitle;

  /// Over the properties of a project's note that has no sheet, and why
  /// (#1591).
  String sheetNoTemplate(String kind);
  String get sheetBrokenTemplate;
  String get sheetOpenTemplate;

  /// The Manuscript of a project: its two views, its actions, its words
  /// (#1592).
  String get manuscriptColumns;
  String get manuscriptList;
  String get manuscriptOrder;
  String get manuscriptGroup;
  String get manuscriptNoGroup;
  String get manuscriptChapter;
  String get manuscriptWords;
  String get manuscriptAddChapter;
  String get manuscriptChapterHint;
  String get manuscriptDeleteChapter;
  String get manuscriptTakeOut;

  /// The scenes of a project that no chapter names.
  String get manuscriptNotPlaced;
  String get manuscriptNotPlacedAbout;
  String get showManuscriptTooltip;

  /// The notes of the project a whiteboard is in, in its panel (#1617).
  String get whiteboardFromProject;
  String get whiteboardOnlyAbsent;

  /// What a text card of a project's whiteboard can become (#1618).
  String get whiteboardTurnInto;
  String get whiteboardPlainNote;

  /// Makes a whiteboard of the scenes of a Manuscript (#1619).
  String get whiteboardLayOutScenes;

  /// The Overview of a project (#1593).
  String get overviewLast;
  String get overviewChecks;

  /// The Overview written out as blocks, and a block of one outside a project
  /// (#1600).
  String get overviewCustomise;

  /// An Overview while it is changed (#1600).
  String get overviewAddPanel;
  String get overviewFromNotes;
  String get overviewFromScratch;
  String get overviewOwnView;
  String get overviewOwnText;
  String get overviewPresent;
  String get overviewStandard;
  String get overviewHalf;
  String get overviewFull;

  /// The editor of a `view` block (#1599).
  String get viewEdit;
  String get viewInsert;
  String get viewHow;
  String get viewParts;
  String get viewCounts;
  String get viewHintTable;
  String get viewHintCards;
  String get viewHintColumns;
  String get viewHintCounts;
  String get viewHintProgress;
  String get viewHintProjects;
  String get viewHintChapters;
  String get viewHintTimeline;
  String get viewHintChecks;
  String get viewWhich;
  String get viewWhichHint;
  String get viewAddCondition;
  String get viewIs;
  String get viewIsNot;
  String get viewHas;
  String get viewLacks;
  String get viewRest;
  String get viewRestHint;
  String get viewWhere;
  String get viewHere;
  String get viewEverywhere;
  String get viewSees;
  String get viewSeesHint;
  String get viewOrder;
  String get viewNoGroup;
  String get viewNoSort;
  String get viewMost;
  String get viewGroupHint;
  String get viewShowText;
  String get viewFix;

  /// The view tile of the format panel, off outside a library.
  String get formatPanelNoView;
  String get viewNoProject;

  /// The screen of the project types: their kinds of note and their fields
  /// (#1601).
  String get projectTypesTitle;
  String get projectTypesAbout;

  /// The Overview of a type, and a kind of note of its own (#1601).
  String get projectOverview;
  String get typeOverviewAbout;
  String get typeOverviewNotesOf;
  String get kindNewAbout;
  String get kindOne;
  String get kindOneHint;
  String get kindMany;
  String get kindManyHint;
  String get kindInOverview;
  String get kindInOverviewHint;
  String get kindInProjects;
  String get kindInProjectsHint;

  /// What a field of a type is, said where it is chosen (#1601).
  String get fieldNameHint;
  String get fieldTextHint;
  String get fieldNumberHint;
  String get fieldDateHint;
  String get fieldStoryDateHint;
  String get fieldBooleanHint;
  String get fieldPictureHint;
  String get fieldFileHint;
  String get fieldChoiceHint;
  String get fieldLinkHint;
  String get fieldLinksHint;
  String get fieldChoicesHint;
  String get fieldChoiceAdd;
  String get fieldListHint;
  String get fieldTimelineHint;
  String get fieldWhiteboardHint;
  String get fieldSheetHint;
  String get fieldExample;
  String get fieldWritten;
  String get typeIntro;
  String get typeIntroOverview;
  String get typeIntroKinds;
  String get typeIntroKindsHint;
  String get typeIntroFieldsHint;
  String get guideOpen;
  String get projectKindAdd;

  /// What the app's type has more than the library's copy (#1601).
  String get projectTypeNews;
  String get projectTypeNewsAbout;
  String get fieldStoryDate;
  String get fieldPicture;

  /// A field that names a file (#1604), and picking one from outside the
  /// library.
  String get fieldFile;
  String get fileFromDevice;
  String get fieldChoice;
  String get fieldLink;
  String get fieldLinks;
  String get fieldChoices;
  String get fieldLinkAny;
  String get fieldShownIn;
  String get fieldRenameNotes;

  /// A project that is part of another, as a book is of its series (#1602).
  String get projectPartOf;
  String get overviewMisplaced;
  String get overviewLoose;
  String get overviewAlone;

  /// The book of a project (#1594).
  String get manuscriptSceneTitles;
  String get manuscriptGone;

  /// The dates of a story, and its calendars (#1595).
  String get storyRealCalendar;
  String get storyNewCalendar;
  String get storyMainCalendar;
  String get storyMakeMain;
  String get storyOtherCalendar;
  String get storyMonths;
  String get storyAddMonth;
  String get storyMonthBroken;
  String get storyDays;

  /// The days a month has more in a leap year, and which years those are.
  String get storyLeapDays;
  String get storyLeapEvery;
  String get storyWeek;
  String get storyEra;

  /// What is written after a year before the first (#1595).
  String get storyEraBefore;
  String get storyFirstDay;
  String get storySharedDay;
  String get storySameDays;
  String get storyTime;
  String get storyOutside;
  String get storyDatesMoved;
  String get storyDatesLeave;
  String get storyDatesMove;

  /// The timeline of a project (#1596).
  String get timelineTitle;
  String get timelineChronology;
  String get timelinePlot;
  String get timelineCompact;
  String get timelineToScale;
  String get timelineOutOfOrder;
  String get timelineNoDate;
  String get timelineAbout;
  String get timelineChanged;

  /// The timeline by who is in it (#1597).
  String get timelineBoth;
  String get timelinePresent;
  String get timelineTwice;
  String get timelineSetTime;
  String get timelineRows;
  String get timelineAllRows;
  String get novelUntil;
  String get novelWhen;
  String get novelPov;
  String get novelStatus;
  String get novelPortrait;
  String get novelRole;
  String get novelAge;
  String get novelBorn;
  String get novelHome;
  String get novelWants;
  String get novelFears;
  String get novelTies;
  String get novelPicture;
  String get novelIdea;
  String get novelDraft;
  String get novelRevision;
  String get novelDone;
  String get novelProtagonist;
  String get novelAlly;
  String get novelAntagonist;
  String get novelSpeaks;
  String get novelChanges;

  /// What the template checker says of a field declared for a note type.
  String templateProblemFieldEmpty(String name);
  String templateProblemFieldKind(String name, String kinds);
  String templateProblemFieldSetting(String name, String settings);
  String get templateProblemFieldChoice;
  String get newWhiteboardHere;
  String get newWhiteboardTitle;
  String get newWhiteboardDefault;
  String get whiteboardChangedSize;
  String get whiteboardChangedText;
  String get whiteboardChangedColor;
  String get whiteboardChangedName;
  String get whiteboardChangedFile;
  String get whiteboardChangedPart;
  String get whiteboardChangedAddress;
  String get whiteboardChangedBackground;
  String get whiteboardChangedKind;
  String get whiteboardChangedOther;
  String get whiteboardChangedLabel;
  String get whiteboardChangedCards;
  String get whiteboardChangedEnds;
  String get whiteboardEmpty;
  String get whiteboardUnreadable;
  String whiteboardKeptTwice(String name);
  String get whiteboardChangedOnDisk;
  String get whiteboardSaveFailed;
  String get whiteboardGone;
  String get whiteboardSaveAgain;
  String get whiteboardAddText;
  String get whiteboardFit;
  String get whiteboardCards;
  String get whiteboardArrows;
  String get whiteboardTurnUndoNotice;
  String get whiteboardIdTwice;
  String get whiteboardOutsideGroups;
  String get whiteboardNoteMissing;
  String get whiteboardLookFor;
  String whiteboardInGroup(String group);
  String whiteboardArrowTo(String names);
  String whiteboardArrowFrom(String names);
  String whiteboardArrowBoth(String names);
  String whiteboardArrowLine(String names);
  String get whiteboardConnectCard;
  String get whiteboardMoveToGroup;
  String get whiteboardAddToGroup;
  String get whiteboardAddHere;
  String get whiteboardAddLibraryNote;
  String get whiteboardAddSystemFile;
  String get whiteboardAddFromLibrary;
  String get whiteboardFindFile;
  String get whiteboardAlreadyHere;
  String get whiteboardEditText;
  String get whiteboardFileMissing;
  String get whiteboardKindText;
  String get whiteboardKindNote;
  String get whiteboardKindPicture;
  String get whiteboardKindBook;
  String get whiteboardKindPdf;
  String get whiteboardKindComic;
  String get whiteboardKindAudio;
  String get whiteboardKindVideo;
  String get whiteboardKindWhiteboard;
  String get whiteboardKindFile;
  String get whiteboardKindPage;
  String get whiteboardKindGroup;
  String get whiteboardKindOther;
  String get whiteboardEmptyText;
  String get whiteboardUnnamedGroup;
  String get whiteboardOpenAddressTitle;
  String get whiteboardOpenAddressBody;
  String get whiteboardConnectPrompt;
  String get whiteboardAddCard;
  String get whiteboardGroupName;
  String get whiteboardArrowLabel;
  String whiteboardArrowFromTo(String from, String to);
  String get whiteboardArrowHeadStart;
  String get whiteboardArrowHeadEnd;
  String get whiteboardConnect;
  String whiteboardConnectFrom(String name);
  String get whiteboardBringToFront;
  String get whiteboardSendToBack;
  String get whiteboardTurnIntoNote;
  String get whiteboardCopyCards;
  String get whiteboardPaste;
  String get whiteboardColorCyan;

  /// What settles a text a merge kept twice (#1616).
  String get whiteboardChooseText;

  /// How many texts a whiteboard has twice.
  String whiteboardTextsTwice(int count);

  /// How many cards a finger has chosen on a whiteboard.
  String whiteboardChosen(int count);

  /// The text on the card itself.
  String get whiteboardFirstText;

  /// The text on the card put beside it.
  String get whiteboardSecondText;

  /// The heading of what two versions had that was merged by itself.
  String get whiteboardMergedAlready;

  /// What came from another device or another program.
  String get whiteboardFromElsewhere;

  /// Saves the whiteboard, or its selected cards, as a PDF of one page.
  String get whiteboardExportPdf;
  String get whiteboardZoomTo100;
  String get whiteboardNameNewNote;
  String get whiteboardWebAddress;
  String get whiteboardSelectionLabel;
  String get kanbanColumnTodo;
  String get kanbanColumnDoing;
  String get kanbanColumnDone;
  String get showKanbanTooltip;
  // The kanban board view (#1167).
  String get kanbanAddCard;
  String get kanbanAddColumn;
  String get kanbanCardHint;
  String get kanbanColumnHint;
  String get kanbanCardActions;
  String get kanbanColumnActions;
  String get kanbanDeleteColumn;
  String get kanbanMoveLeft;
  String get kanbanMoveRight;
  String get kanbanMoveUp;
  String get kanbanMoveDown;
  String kanbanCardLabel(int position, int total, String column);
  String kanbanMovedTo(String column, int position, int total);
  // The kanban board on a phone (#1168).
  String get kanbanMoveTo;
  String get kanbanLongPressHint;
  String get kanbanEmptyColumn;
  String get kanbanEditCard;
  // Limits, collapsed columns and a board over a tag query (#1489).
  String get kanbanSetLimit;
  String get kanbanClearLimit;
  String get kanbanLimitHint;
  String get kanbanCollapseColumn;
  String get kanbanExpandColumn;
  String get kanbanUnsorted;
  String get kanbanQueryNoColumns;
  String kanbanQueryEmpty(String tag);

  String taskLinkOpenTooltip(String path);
  String get tasksForNoteTitle;
  String get tasksForNoteEmpty;
  String get tasksForNoteNew;
  String get tasksForNoteNewHere;
  String get moveToTasks;
  String get moveToTasksConfirm;
  String get movedToTasksOne;
  String movedToTasks(int n);
  String get moveToTasksHasSubItems;
  String get moveToTasksNeedsItem;
  String get moveToTasksSubtitle;
  String get todoBlockTitle;
  String get todoBlockLinkedHere;
  String todoBlockLinkedTo(String note);
  String todoBlockProject(String name);
  String todoBlockContext(String name);
  String todoBlockTag(String name);

  /// What a `view` block leaves out, in its head (#1599).
  String viewNot(String what);

  /// What a `view` block looks for: the notes that say something in a field
  /// (#1604).
  String viewWith(String what);

  /// The notes that say nothing in it.
  String viewWithout(String what);
  String get todoBlockDueOverdue;
  String get todoBlockDueToday;
  String todoBlockDueWithin(int days);
  String todoBlockDueOn(String date);
  String todoBlockDueBetween(String from, String to);
  String todoBlockPriority(String range);
  String get todoBlockDoneOnly;
  String get todoBlockOpenAndDone;
  String get todoBlockSortPriority;
  String get todoBlockSortFile;
  String todoBlockUnknownKey(String key);
  String todoBlockUnknownKeySuggest(String key, String suggestion);
  String todoBlockBadValue(String key, String value, String expected);
  String todoBlockMissingValue(String key);
  String get todoBlockNoColon;
  String todoBlockRepeatedKey(String key);
  String todoBlockLine(int n);
  String todoBlockNoNote(String name);
  String todoBlockSeveralNotes(String name);

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  String recurDays(int n);
  String recurWeeks(int n);
  String recurMonths(int n);
  String recurYears(int n);
  String recurBusinessDays(int n);
  String recurOnWeekdays(String rule, String days);
  String recurNthWeekday(String rule, int nth, int weekday);
  String recurFromDue(String rule);
  String get todoRepeat;
  String get todoRepeatNever;
  String get todoRepeatCustom;
  String get recurEvery;
  String get recurUnitDays;
  String get recurUnitWeeks;
  String get recurUnitMonths;
  String get recurUnitYears;
  String get recurFromDueDate;
  String get recurFromCompletion;

  // Settings: dictionaries (#1382).
  String get settingsSectionDictionaries;
  String get dictionariesIntro;
  String get dictionariesInstalled;
  String get dictionariesDownload;
  String get dictionariesSearchHint;
  String get dictionariesNoneInstalled;
  String get dictionariesUnavailable;
  String get dictionariesNoMatch;
  String get dictionariesAllInstalled;
  String dictionaryDefinitions(String language);
  String dictionaryServes(String languages);
  String dictionaryDeleteTitle(String language);
  String dictionaryDeleteBody(String size);
  String get dictionaryUnpacking;
  String dictionaryIndexing(int percent);
  String dictionaryUnusable(String reason);
  String dictionaryRemoveFailed(String language, String reason);
  String get dictionaryPdfLanguageTitle;
  String get dictionaryPdfLanguageNote;
  String get dictionaryNotice;
  String get dictionaryLicense;
  String dictionaryIndexFailed(String reason);

  // Look up (#1383).
  String get lookUpAction;
  String get lookUpSelectWord;
  String get lookUpCopy;
  String get lookUpAnnotate;
  String get lookUpLanguageTitle;
  String get lookUpBack;
  String lookUpFromForm(String form);
  String lookUpFromFormTags(String form, String tags);
  String lookUpFormOf(String tags, String lemma);
  String lookUpFormOfPlain(String lemma);
  String get lookUpForms;
  String lookUpAlsoSpelled(String spelling);
  String get lookUpDefinitionEnglish;
  String get lookUpDidYouMean;
  String get lookUpNearby;
  String lookUpNoDefinition(String language);
  String lookUpNotFound(String language);
  String lookUpNoPack(String language);
  String lookUpDownloadPack(String language, String size);
  String get lookUpOrChangeLanguage;
  String lookUpNoPackOffered(String language);
  String lookUpUnavailable(String language);
  String get lookUpOpenSettings;
  Map<String, String> get lookUpGrammar;
  String get shortcutReaderSection;

  String get diagramBuilderTitleFlowchart;
  String get diagramBuilderTitleSequence;
  String get diagramBuilderTitlePie;
  String get diagramBuilderTitleMindMap;
  String get diagramBuilderEditTitleMindMap;
  String diagramBuilderSummaryMindMap(int topics);
  String get diagramBuilderAddTopicUnder;
  String get diagramBuilderAddTopicBeside;
  String get diagramBuilderDeleteTopicTitle;
  String diagramBuilderDeleteTopicBody(int count);
  String get diagramBuilderShapePlain;
  String get diagramBuilderShapeCloud;
  String get diagramBuilderShapeBang;
  String get diagramBuilderTitleGantt;
  String get diagramBuilderEditTitleGantt;
  String diagramBuilderSummaryGantt(int tasks);
  String get diagramBuilderEmptyGantt;
  String get diagramBuilderAddTask;
  String get diagramBuilderAddTaskAfter;
  String get diagramBuilderTaskStarts;
  String get diagramBuilderTaskEnds;
  String get diagramBuilderTaskPrevious;
  String get diagramBuilderTaskOnDate;
  String diagramBuilderTaskUntil(String name);
  String get diagramBuilderTaskLasts;
  String get diagramBuilderTaskHours;
  String get diagramBuilderTaskMinutes;
  String diagramBuilderTaskDateInvalid(String format);
  String get diagramBuilderTaskProgress;
  String get diagramBuilderTaskPlanned;
  String get diagramBuilderTaskActive;
  String get diagramBuilderTaskDone;
  String get diagramBuilderTaskCritical;
  String get diagramBuilderTaskMilestone;
  String get diagramBuilderDaysOff;
  String get diagramBuilderDayOff;
  String get diagramBuilderAxisFormat;
  String get diagramBuilderTitleTimeline;
  String get diagramBuilderEditTitleTimeline;
  String diagramBuilderSummaryTimeline(int periods, int events);
  String get diagramBuilderEmptyTimeline;
  String get diagramBuilderAddPeriod;
  String get diagramBuilderDeletePeriodTitle;
  String diagramBuilderDeletePeriodBody(int count);
  String get diagramBuilderTitleState;
  String get diagramBuilderEditTitleState;
  String diagramBuilderSummaryState(int states, int arrows);
  String get diagramBuilderEmptyState;
  String diagramBuilderStatesTab(int count);
  String get diagramBuilderAddState;
  String get diagramBuilderAddStateAfter;
  String get diagramBuilderAddStateBeside;
  String get diagramBuilderShapeStart;
  String get diagramBuilderShapeEnd;
  String get diagramBuilderShapeFork;
  String get diagramBuilderNoStates;
  String get diagramBuilderNoStateArrows;
  String get diagramBuilderDeleteStateTitle;
  String diagramBuilderGroupStates(int count);
  String get diagramBuilderNoStateGroups;
  String diagramBuilderNoteOn(String name);
  String get diagramBuilderClose;
  String get diagramBuilderInsert;
  String get diagramBuilderDiscardTitle;
  String get diagramBuilderDiscardBody;
  String get diagramBuilderDiscard;
  String get diagramBuilderKeepEditing;
  String get diagramBuilderPreviewCaption;
  String get diagramBuilderMermaidText;
  String get diagramBuilderFit;
  String diagramBuilderSummaryFlowchart(int steps, int arrows);
  String diagramBuilderSummarySequence(int participants, int items);
  String diagramBuilderSummaryPie(int slices);
  String get diagramBuilderEmptyFlowchart;
  String get diagramBuilderEmptySequence;
  String get diagramBuilderEmptyPie;
  String get diagramBuilderCannotDraw;
  String get diagramBuilderMore;
  String get diagramBuilderDragHandle;
  String get diagramBuilderLabel;
  String get diagramBuilderText;
  String get diagramBuilderFrom;
  String get diagramBuilderTo;
  String get diagramBuilderTitle;
  String get diagramBuilderShowValues;
  String get diagramBuilderSlices;
  String diagramBuilderTotal(String total);
  String get diagramBuilderAddSlice;
  String get diagramBuilderValue;
  String get diagramBuilderValueDown;
  String get diagramBuilderValueUp;
  String get diagramBuilderValueInvalid;
  String get diagramBuilderDirection;
  String get diagramBuilderDirectionDown;
  String get diagramBuilderDirectionRight;
  String get diagramBuilderDirectionUp;
  String get diagramBuilderDirectionLeft;
  String diagramBuilderStepsTab(int count);
  String diagramBuilderArrowsTab(int count);
  String get diagramBuilderAddStep;
  String get diagramBuilderAddChoice;
  String get diagramBuilderAddArrow;
  String get diagramBuilderShape;
  String get diagramBuilderShapeBox;
  String get diagramBuilderShapeRounded;
  String get diagramBuilderShapePill;
  String get diagramBuilderShapeChoice;
  String get diagramBuilderShapeCircle;
  String get diagramBuilderNoSteps;
  String get diagramBuilderNoArrows;
  String get diagramBuilderDeleteStepTitle;
  String diagramBuilderDeleteStepBody(int arrows);
  String get diagramBuilderEdit;
  String get diagramBuilderNewArrow;
  String get diagramBuilderEditArrow;
  String get diagramBuilderSwap;
  String get diagramBuilderLine;
  String get diagramBuilderLineSolid;
  String get diagramBuilderLineDotted;
  String get diagramBuilderLineThick;
  String get diagramBuilderLineHidden;
  String get diagramBuilderEnds;
  String get diagramBuilderEndsArrow;
  String get diagramBuilderEndsBoth;
  String get diagramBuilderEndsNone;
  String get diagramBuilderEndsCircle;
  String get diagramBuilderEndsCross;
  String get diagramBuilderArrowAdd;
  String get diagramBuilderArrowSave;
  String get diagramBuilderAddAfter;
  String get diagramBuilderAddBeside;
  String get diagramBuilderDrawingTab;
  String get diagramBuilderListTab;
  String get diagramBuilderDragToConnect;
  String get diagramBuilderAddParticipantAfter;
  String get diagramBuilderShapeDoubleCircle;
  String get diagramBuilderShapeSubroutine;
  String get diagramBuilderShapeDatabase;
  String get diagramBuilderShapeHexagon;
  String get diagramBuilderShapeFlag;
  String get diagramBuilderShapeParallelogram;
  String get diagramBuilderShapeParallelogramAlt;
  String get diagramBuilderShapeTrapezoid;
  String get diagramBuilderShapeTrapezoidAlt;
  String get diagramBuilderColour;
  String get diagramBuilderColourNone;
  String get diagramBuilderColourGrey;
  String get diagramBuilderColourRed;
  String get diagramBuilderColourOrange;
  String get diagramBuilderColourYellow;
  String get diagramBuilderColourGreen;
  String get diagramBuilderColourTeal;
  String get diagramBuilderColourBlue;
  String get diagramBuilderColourPurple;
  String get diagramBuilderColourOther;
  String get diagramBuilderColourCustom;
  String diagramBuilderColourClass(String name);
  String diagramBuilderGroupsTab(int count);
  String get diagramBuilderGroup;
  String get diagramBuilderGroupNone;
  String get diagramBuilderGroupNew;
  String diagramBuilderGroupSteps(int count);
  String get diagramBuilderNoGroups;
  String get diagramBuilderDirectionAsChart;
  String get diagramBuilderRemoveGroupTitle;
  String diagramBuilderRemoveGroupBody(int arrows);
  String get diagramBuilderEmptyGroupTitle;
  String diagramBuilderEmptyGroupBody(int arrows);
  String get diagramBuilderKept;
  String diagramBuilderKeptAfter(String name);
  String get diagramBuilderKeptAtStart;
  String get diagramBuilderBlock;
  String get diagramBuilderBlockAlt;
  String get diagramBuilderBlockOpt;
  String get diagramBuilderBlockLoop;
  String get diagramBuilderBlockPar;
  String get diagramBuilderBlockCritical;
  String get diagramBuilderBlockBreak;
  String get diagramBuilderBlockRect;
  String get diagramBuilderBlockSection;
  String get diagramBuilderBlockAddSection;
  String diagramBuilderBlockEnd(String block);
  String get diagramBuilderBlockWrap;
  String get diagramBuilderActivationStart;
  String get diagramBuilderActivationEnd;
  String get diagramBuilderActivity;
  String get diagramBuilderActivityNone;
  String get diagramBuilderActivityReceiver;
  String get diagramBuilderActivitySender;
  String get diagramBuilderActivityStray;
  String get diagramBuilderNumbering;
  String get diagramBuilderNumberingOn;
  String get diagramBuilderNumberingOff;
  String get diagramBuilderNumberingStart;
  String get diagramBuilderNumberingStep;
  String get diagramBuilderBox;
  String get diagramBuilderBoxNone;
  String get diagramBuilderBoxNew;
  String get diagramBuilderParticipants;
  String get diagramBuilderParticipant;
  String get diagramBuilderActor;
  String get diagramBuilderName;
  String get diagramBuilderMoveLeft;
  String get diagramBuilderMoveRight;
  String get diagramBuilderRemoveParticipantTitle;
  String diagramBuilderRemoveParticipantBody(int count);
  String get diagramBuilderRemove;
  String get diagramBuilderMessages;
  String get diagramBuilderNoMessages;
  String get diagramBuilderAddMessage;
  String get diagramBuilderAddNote;
  String get diagramBuilderReply;
  String get diagramBuilderMessageKind;
  String get diagramBuilderMsgRequest;
  String get diagramBuilderMsgLine;
  String get diagramBuilderMsgDashedLine;
  String get diagramBuilderMsgCross;
  String get diagramBuilderMsgDashedCross;
  String get diagramBuilderMsgAsync;
  String get diagramBuilderMsgDashedAsync;
  String get diagramBuilderNotePlacement;
  String get diagramBuilderNoteLeft;
  String get diagramBuilderNoteRight;
  String get diagramBuilderNoteOver;
  String get diagramBuilderNoteAcross;
  String get diagramBuilderNoteAcrossNone;

  String get diagramBuilderEditTitleFlowchart;
  String get diagramBuilderEditTitleSequence;
  String get diagramBuilderEditTitlePie;
  String get diagramBuilderSave;
  String get diagramEdit;
  String get diagramEditAsText;
  String get diagramSaveImage;
  String get diagramRefusedTitle;
  String diagramRefusedLine(int line, String reason);
  String get diagramRefusedTooLarge;
  String get diagramRefusedNested;
  String get diagramChangedTitle;
  String get diagramChangedBody;
  String get diagramChangedAddBelow;
  String get diagramIssueComment;
  String get diagramIssueDirective;
  String get diagramIssueFrontMatter;
  String get diagramIssueStyling;
  String get diagramIssueSubgraph;
  String get diagramIssueBlock;
  String get diagramIssueGroup;
  String get diagramIssueLifeline;
  String get diagramIssueMetadata;
  String get diagramIssueEdge;
  String get diagramIssueRepeatedDefinition;
  String get diagramIssueMessageArrow;
  String get diagramIssueNotePlacement;
  String get diagramIssueIdentifier;
  String get diagramIssueValue;
  String get diagramIssueUnknownStatement;
  String get diagramIssueSyntaxError;
  String get diagramIssueWrongKind;
  String get diagramIssueNotEquivalent;
  String get commandNeedDiagramAtCaret;

  /// Why Read aloud is off where the device has no voice.
  String get commandNeedReadsAloud;

  String comicPageOf(int page, int pages, int percent);
  String comicPagesOf(int first, int last, int pages, int percent);
  String get comicLookTitle;
  String get comicMoreTooltip;
  String get comicProgressHint;
  String get comicAppliesTo;
  String get comicScopeThis;
  String get comicScopeLibrary;
  String get comicScopeDevice;
  String comicScopeThisHint(String name);
  String get comicScopeLibraryHint;
  String get comicScopeDeviceHint;
  String get comicModeTitle;
  String get comicModePages;
  String get comicModeStream;
  String get comicWidthTitle;
  String get comicWidthAutomatic;
  String get comicWidthCustom;
  String get comicWidthWindow;
  String get comicWidthHint;
  String get comicAxisTitle;
  String get comicAxisHorizontal;
  String get comicAxisVertical;
  String get comicDirectionTitle;
  String get comicDirectionLtr;
  String get comicDirectionRtl;
  String get comicSpreadsTitle;
  String get comicSpreadsNever;
  String get comicSpreadsWide;
  String get comicSpreadsAlways;
  String get comicCoverAloneTitle;
  String get comicCoverAloneHint;
  String get comicRecognisedManga;
  String get comicRecognisedWebtoon;
  String get comicRecognisedStrips;
  String get comicUseLibraryLook;
  String get comicUseDeviceLook;
  String get comicLookSubtitle;

  /// A comic's page named for a heading or a menu: `Page 12`.
  String comicPageLabel(int page);

  /// Copies a link to the area drawn on a comic's page.
  String get comicCopyAreaLink;

  /// Under the picture the annotation sheet shows for a comic's page or area.
  String get annotationPictureHint;

  /// Said when an annotation of a comic has no picture, because none could be
  /// made or stored.
  String get annotationPictureFailed;

  // Shelf and catalogs (#1523).
  String get shelfCatalogs;
  String get shelfYourLibrary;
  String get featureOffCatalogs;
  String get shelfAddCatalog;
  String get shelfNoCatalogs;
  String get catalogEdit;
  String get catalogEditTitle;
  String get catalogRemove;
  String catalogRemoveTitle(String name);
  String get catalogRemoveBody;
  String get catalogAddressLabel;
  String get catalogName;
  String get catalogPasswordNote;
  String get catalogTry;
  String get catalogAdd;
  String get catalogPlainWarning;
  String catalogFound(String title);
  String catalogFoundAccount(String title);
  String get catalogNeedsCredentials;
  String get catalogCredentialsRefused;
  String get catalogNotOpds;
  String get catalogNotFound;
  String get catalogUnreachable;
  String get catalogAddressEmpty;
  String get catalogAddressScheme;
  String get catalogAddressCredentials;
  String get catalogAddressInvalid;
  String catalogPasswordTitle(String name);
  String catalogPasswordPrompt(String user);
  String get catalogEnterPassword;
  String get catalogBack;
  String get catalogSearchHint;
  String get catalogEmpty;
  String get catalogMoreFailed;
  String get catalogStateDrm;
  String get catalogStateNoFormat;
  String catalogDownloading(String percent);
  String get catalogDownloadingUnknown;
  String get catalogFormats;
  String get catalogFormatNoOpen;
  String catalogFromCatalog(String name);
  String get catalogDownloadIntoLibrary;
  String get tabShelf;
  String get shelfInLibrary;
  String shelfFromCatalog(String name);
  String get shelfFromACatalog;
  String get shelfReading;
  String get shelfAll;
  String get shelfFound;
  String get shelfUnread;
  String get shelfRead;
  String get shelfComics;
  String get shelfKind;
  String get shelfState;
  String get shelfRating;
  String get shelfRatingAny;
  String get shelfRated;
  String get shelfUnrated;
  String shelfStarsAtLeast(int stars);
  String shelfStars(int stars);

  /// How many chapters a book has, short enough for a cover: `52 ch.`.
  String shelfChapters(int count);
  String get shelfWithReview;
  String get shelfWithHighlights;
  String get shelfOrigin;
  String get shelfOriginAny;
  String get shelfInFolderOnly;
  String get shelfAuthor;
  String get shelfAuthorAny;
  String get shelfSeries;
  String get shelfSeriesAny;
  String get shelfFindName;

  /// A library book's page (#1524): over the stars.
  String get shelfYourRating;

  /// Beside the stars, what a second tap does.
  String get shelfRatingHint;

  /// Over the review.
  String get shelfReview;

  /// In the empty review field.
  String get shelfReviewHint;

  /// Under the review: where it is kept.
  String get shelfReviewWhere;

  /// The day the book was read, as the language writes a date.
  String shelfReadOn(String date);

  /// Says the book was read today.
  String get shelfMarkRead;

  /// Says it was not.
  String get shelfMarkUnread;

  /// Opens the book at its start, its place forgotten.
  String get shelfReadAgain;

  /// Opens a library book's page.
  String get shelfBookDetails;

  /// Stars, a review or a read state could not be written.
  String get shelfVerdictFailed;

  /// Puts a copy of a book, or of the books selected, where the user says.
  String get shelfSaveCopy;

  /// What was asked of [total] books was not done to [failed] of them.
  String shelfBatchFailed(int failed, int total);

  /// Why a book cannot be deleted from the Books while the library's trash is
  /// off.
  String get shelfTrashOff;

  /// Opens the book at a passage marked.
  String get shelfOpenPlace;

  String get shelfSearch;
  String get shelfSearchHint;
  String get shelfSort;
  String get shelfSortLastRead;
  String get shelfSortUnread;
  String get shelfSortTitle;
  String get shelfSortAdded;
  String get shelfSortChapters;
  String get shelfFilters;
  String get shelfClearFilters;
  String get shelfNoBooks;
  String get shelfNoMatch;
  String get shelfLoadFailed;
  String get catalogStorageFull;
  String get catalogStorageFailed;
  String get catalogDownloadNotBook;
  String catalogDownloadFailed(String title, String reason);
  String get booksFolderDefault;
  String get unknownAuthorFolder;
  String get catalogDownloadFolderTitle;
  String get catalogDownloadFolderHint;
  String get catalogReadOnline;
  String get catalogPageNotPicture;
  String get catalogPagesNotListed;
  String get catalogPublicTitle;
  String get catalogPublicAdded;
  String get catalogPublicGutenberg;
  String get catalogPublicTextos;
  String get catalogPublicWolneLektury;

  // Convert: its dialog, its run and its report (#1548).
  String get convertFormat;
  String get convertHow;
  String get convertWhere;
  String get convertHowBooks;
  String get convertHowFile;
  String get convertHowFileDetail;
  String get convertHowBook;
  String get convertHowBookDetail;
  String get convertHowZip;
  String get convertHowZipDetail;
  String get convertHowOnePdf;
  String get convertHowOnePdfDetail;
  String get convertReasonPdfTooLarge;
  String get convertPerChapterBooks;
  String get convertWhereOutsideFiles;
  String get convertWhereOutsideMixed;
  String convertWhereLibraryAt(String folder);
  String get convertWhereBeside;
  String get convertWhereBesideDetail;
  String convertLeftOut(String names);
  String convertKindNotes(int n);
  String convertKindBooks(int n);
  String convertKindPages(int n);
  String get convertOriginalsStay;
  String get convertCounting;
  String get convertNoNotes;

  // Convert: its dialog, its run and its report (#1548).
  String get convertReasonUnreadable;
  String get convertReasonPrint;
  String get convertReasonOther;

  // Convert: its dialog, its run and its report (#1548).
  String get convertStop;
  String get convertStopping;
  String get convertPaused;
  String get convertPreparing;
  String get convertBusy;
  String get convertReportDone;
  String get convertReportProblems;
  String get convertReportStopped;
  String get convertReportNone;
  String convertReportConverted(int n);
  String convertReportIn(String place);
  String convertReportFailed(int n);
  String convertReportNotReached(int n);
  String get convertReportDiskFull;
  String get convertReportNoEngine;
  String get convertClose;
  String get convertNeedsLibrary;

  // Convert: its dialog, its run and its report (#1548).
  String convertFailed(Object error);

  // Convert: its dialog, its run and its report (#1548).
  String get convertCommand;
  String get convertLibraryCommand;
  String get convertBookCommand;
  String get convertPageCommand;

  // The attachment manager (#1580).
  /// The attachment manager's window, and what opens it.
  String get attachmentsTitle;

  /// The settings' row that opens the manager.
  String get attachmentsManage;
  String get attachmentsManageSubtitle;

  /// What the filter lists, and the space it takes.
  String attachmentsSummary(int count, String size);
  String get attachmentsNone;
  String get attachmentsImages;
  String get attachmentsAudio;
  String get attachmentsDocuments;

  /// The filter of the files of no other kind.
  String get attachmentsOther;

  /// The filter of the files nothing uses.
  String get attachmentsUnused;

  /// The filter of the files that are there more than once.
  String get attachmentsDuplicates;
  String attachmentUsedIn(int notes);

  /// The same under a picture of the grid, where there is less room.
  String attachmentNotes(int notes);
  String get attachmentNotUsed;
  String attachmentsUnusedSummary(int count, String size);
  String get attachmentsUnusedNone;
  String get attachmentsUnusedWait;
  String get attachmentsUnusedBooks;
  String get attachmentNoUse;

  /// The files no link points to, but whose name a note has in its text.
  String get attachmentsCheckFirst;
  String get attachmentsCheckFirstHint;
  String attachmentNamedIn(String note);
  String get attachmentNamedInTrash;
  String attachmentsTrashed(int count);

  /// Asked with the library's trash off.
  String attachmentsDeleteTitle(int count, String size);
  String get attachmentsDeleteBody;

  /// Files that got a use between the list and the trash.
  String attachmentsKept(int count);
  String get attachmentsNotSaved;
  String attachmentsDuplicatesSummary(int groups, String size);
  String get attachmentsDuplicatesHint;
  String get attachmentsDuplicatesFind;
  String attachmentsDuplicatesReading(int done, int total);
  String get attachmentsDuplicatesNone;
  String attachmentIdentical(int count, String size);

  /// Merges a group of identical files into the one picked.
  String get attachmentKeepOne;
  String get attachmentsKeepOneHint;
  String get attachmentsStayTitle;
  String get attachmentUsedElsewhere;
  String get attachmentNameUnsure;
  String get attachmentsUnusedUnread;
  String attachmentFrees(String size);
  String get attachmentStayLink;
  String get attachmentStayNamed;
  String get attachmentStayChanged;
  String get attachmentStayFile;
  String attachmentsUndoLeft(int count);

  /// Files the search for duplicates left out.
  String attachmentsUnread(int count);

  // The rename by rules.
  String get renameRulesTitle;
  String get renameRulesHint;
  String get renameRulesRecipe;
  String get renameRulesRecipeDateFirst;
  String get renameRulesRecipeNumbered;
  String get renameRulesRecipeAuthorFirst;
  String get renameRulesRecipeNone;
  String get renameRulesRecipeSave;
  String get renameRulesRecipeDelete;
  String get renameRulesRuleClean;
  String get renameRulesRuleDate;
  String get renameRulesRuleCase;
  String get renameRulesRuleNumber;
  String get renameRulesCleanUnderscores;
  String get renameRulesCleanSpaces;
  String get renameRulesCleanCopies;
  String get renameRulesCleanAccents;
  String get renameRulesDateFormat;
  String get renameRulesDateNone;
  String get renameRulesPlace;
  String get renameRulesPlaceStart;
  String get renameRulesPlaceEnd;
  String get renameRulesPlaceStay;
  String get renameRulesCaseSentence;
  String get renameRulesCaseTitle;
  String get renameRulesCaseLower;
  String get renameRulesCaseUpper;
  String get renameRulesFindBroken;
  String get renameRulesTooSlow;
  String get renameRulesNumberFrom;
  String get renameRulesNumberDigits;
  String get renameRulesTwins;
  String get renameRulesTwinsNumber;
  String get renameRulesTwinsLeave;
  String get renameRulesTwinNumbered;
  String get renameRulesTwinLeft;
  String renameRulesLinksFollow(int count);
  String get renameRulesNothing;
  String renameRulesDone(int count);
  String get renameRulesUndoAll;
  String get renameRulesUndone;
  String get renameRulesRules;
  String get renameRulesExample;
  String get renameRulesExampleHint;
  String get renameRulesExampleAnother;
  String get renameRulesExampleFound;
  String get renameRulesExampleNone;
  String get renameRulesExampleEdit;
  String get renameRulesEmpty;

  // The sync server.
  String get srvBackend => 'Niman server';
  String get srvPreview =>
      'The Niman server is new: it works, but it is still being tried out. Your files stay on every device as always; keep a backup of them.';
  String get srvAddress => 'Address or link';
  String get srvAddressAbout =>
      'The address of your own server, or a link someone gave you: an invitation, or one made on another device of yours.';
  String get srvBack => 'Back';
  String get srvContinue => 'Continue';
  String get srvRetry => 'Try again';
  String get srvDone => 'Done';
  String get srvLater => 'Later';
  String get srvCopy => 'Copy';
  String get srvCopied => 'Copied';
  String get srvSetupAbout =>
      'This server is new. It printed a setup code when it started: whoever enters it owns the server.';
  String get srvSetupCode => 'Setup code';
  String get srvYourName => 'Your name, as others see it';
  String get srvRecoverAbout =>
      'This server is already in use. To enter with this device, make a link on another device of yours (Sync, Devices, Add a device), or enter your recovery code here.';
  String srvInvited(String from, String title) =>
      '$from shares “$title” with you';
  String get srvJoinMerges =>
      'What is in this library and what is on the server become one. Nothing is deleted: where a file differs, you choose.';
  String get srvChooseLibrary => 'Which library';
  String get srvNewLibrary => 'This library, new on the server';
  String srvCopiedLibrary(String path) =>
      'A copy of the library as it was: $path';
  String get srvRecoveryTitle => 'Recovery code';
  String get srvRecoveryBody =>
      'Your notes are encrypted, and the server cannot open them. If you lose all your devices, this code is the only way back in. Write it on paper; whoever has it can read everything.';
  String get srvRecoveryKept => 'I have written it down';
  String get srvRecoveryAbout =>
      'The only way back in if you lose all your devices';
  String get srvRecoveryMissing =>
      'Not written down yet: without it, losing your devices means losing what is on the server';
  String get srvLinkQr => 'The link as a QR code';
  String get srvRoleOwner => 'Owner';
  String get srvRoleOwnerAbout => 'Reads, writes and decides who else is in';
  String get srvRoleEditor => 'Can write';
  String get srvRoleEditorAbout => 'Reads and changes everything';
  String get srvRoleReader => 'Can read';
  String get srvRoleReaderAbout => 'Reads, and cannot change anything';
  String get srvPeople => 'People';
  String srvYou(String name) => '$name (you)';
  String get srvThroughLibrary => 'from the library';
  String get srvInvite => 'Invite someone';
  String get srvInviteAbout => 'A link for one person, good for three days';
  String get srvInviteRole => 'What may they do?';
  String srvInviteTitle(String title) => 'Invitation to “$title”';
  String get srvInviteBody =>
      'Send this link to one person: it works once, within three days. They paste it in Niman, under Sync, Niman server.';
  String get srvChangeRole => 'Change what they may do';
  String get srvRemovePerson => 'Remove';
  String srvRemovePersonTitle(String name) => 'Remove $name?';
  String get srvRemovePersonBody =>
      'From now on they receive nothing new. What they already have on their devices stays there.';
  String get srvLeave => 'Leave this library';
  String get srvLeaveAbout =>
      'It stops syncing with this device. Your files here stay.';
  String get srvDevices => 'Your devices';
  String get srvDevicesAbout => 'Add another, or remove one you lost';
  String get srvThisDevice => 'This device';
  String get srvUnnamedDevice => 'A device with no name';
  String srvSeen(String when) => 'Last here: $when';
  String get srvAddDevice => 'Add a device';
  String get srvAddDeviceAbout =>
      'A link for another device of yours, good for half an hour';
  String get srvAddDeviceBody =>
      'Open Niman on the other device, under Sync, Niman server, and paste this link, or frame it with the camera. It gives access to everything you have on the server: do not send it to anyone.';
  String get srvRemoveDevice => 'Remove this device';
  String srvRemoveDeviceTitle(String name) => 'Remove $name?';
  String get srvRemoveDeviceBody =>
      'It can no longer sync, and your keys are changed. You get a new recovery code: the old one stops working.';
  String get srvConnected => 'Connected';
  String get srvNotConnected => 'Not connected';
  String get srvSharedFolder => 'Shared folder';
  String get srvSharedNote => 'Shared note';
  String get srvShareAction => 'Share…';
  String get srvShare => 'Share';
  String srvShareTitle(String name) => 'Share “$name”?';
  String get srvShareFolderBody =>
      'It stays where it is in your library, with everything in it. Then you invite people, each to read or to write.';
  String get srvShareNoteBody =>
      'It stays where it is in your library, and the pictures it shows go with it. Then you invite people, each to read or to write.';
  String get srvUnshare => 'Stop sharing';
  String get srvUnshareAbout =>
      'Everyone else loses access; what they already have on their devices stays there. In your library nothing changes.';
  String get srvPage => 'The server’s page';
  String get srvPageAbout =>
      'Status, statistics and settings of the server, in the browser';
  String get srvLiveTitle => 'Write together live';
  String get srvLiveAbout =>
      'While a note is open in two places, each sees the other’s letters and cursor';
  String srvLiveWith(String names) => 'Here now: $names';
  String get srvReadOnly => 'You can read this note, not change it';
  String get srvPlainTitle => 'Readable copy on the server';
  String get srvPlainAbout =>
      'The server also writes the files in a folder, to open and back up. Whoever runs the server can read them.';
  String get srvPlainOff =>
      'The folder is deleted from the server, and the library gets a new key.';
  String get srvVersions => 'On the server';
  String get srvVersionsAbout => 'Versions from every device';
  String get srvDeleted => 'Deleted on the server';
  String get srvDeletedAbout => 'Files deleted from any device, to take back';
  String srvBy(String name, String when) => '$name, $when';
  String get srvRestore => 'Restore';
  String srvRestored(String path) => 'Restored: $path';
  String get srvErase => 'Delete for ever';
  String get srvEraseBody =>
      'The file and all its versions are deleted from the server, and nobody can take them back.';
  String get srvNothing => 'Nothing here';
  String get srvErrorOffline => 'The server does not answer.';
  String get srvErrorNoAccount =>
      'The server does not know this device, or no longer.';
  String get srvErrorLinkGone =>
      'This link was already used, or is too old. Ask for another.';
  String get srvErrorWrongCode => 'This code is not good, or no longer.';
  String get srvErrorWrongRecovery =>
      'This is not a recovery code of this server.';
  String get srvErrorAlreadySetUp => 'This server already has an owner.';
  String get srvErrorAlreadyIn => 'You are already in.';
  String get srvErrorLastOwner =>
      'There must be at least one owner. Make someone else an owner first.';
  String get srvErrorCreating =>
      'On this server only its owner may add libraries. Ask for an invitation.';
  String get srvErrorFull => 'The library has no space left on the server.';
  String get srvErrorSharedAlready =>
      'Something in it is already shared. Stop sharing that first.';
  String get srvErrorRights => 'You may not do this here.';
  String get srvErrorVersion =>
      'The app and the server are too far apart. Update the older one.';
  String get srvErrorNotAServer => 'There is no Niman server at this address.';
  String srvErrorOther(String why) => 'It did not work: $why';
  String get sealTitle => 'Encryption on this device';
  String get sealOn => 'On';
  String get sealOff => 'Off';
  String get sealAbout =>
      'The files of this library are encrypted on this device, and only Niman opens them, with a password.';
  String get sealAboutOthers =>
      'Other programs can no longer open them here, and the names of files and folders can still be read. Your other devices and the server do not change.';
  String get sealAboutForget =>
      'Without the password nobody can open these files again. Write it down.';
  String get sealAboutLess =>
      'Widgets show nothing of this library, and reminders do not say what they are about.';
  String get sealPassword => 'Password';
  String get sealAgain => 'The password again';
  String get sealDiffer => 'The two passwords are not the same.';
  String get sealShort => 'Use at least 8 characters.';
  String get sealWrong => 'This is not the password.';
  String get sealKeep => 'Open without asking on this device';
  String get sealKeepAbout =>
      'The key is kept by the system. Whoever can use this device can open the library.';
  String get sealStart => 'Encrypt the library';
  String get sealWorking => 'Encrypting the files';
  String get sealOpening => 'Removing the encryption';
  String get sealWait =>
      'Leave Niman open. If it is stopped, nothing is lost: it goes on the next time the library is opened.';
  String sealProgress(String done, String all) => '$done of $all files';
  String get sealDone => 'The library is encrypted.';
  String get sealUndone => 'The library is no longer encrypted.';
  String sealLeft(String files) =>
      'These files could not be changed and are as they were: $files';
  String sealAsk(String name) => '“$name” is encrypted';
  String get sealUnlock => 'Open';
  String get sealOthers => 'Other libraries';
  String get sealLock => 'Lock now';
  String get sealLockAbout =>
      'Closes the library, and asks for the password the next time';
  String get sealChange => 'Change the password';
  String get sealNew => 'New password';
  String get sealChanged => 'The password was changed.';
  String get sealStop => 'Remove the encryption';
  String get sealStopAbout =>
      'Whoever can use this device can read the files again.';
  String get sealReminder => 'A reminder';
  String get sealReminderAbout => 'Open Niman to read it.';
  String get sealCopied =>
      'This is a readable copy: what you change in it does not come back to the library.';
  // End of the sync server.
}
