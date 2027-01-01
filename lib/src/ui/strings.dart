/// The single file for UI strings — every user-visible label resolves here,
/// in whatever language the app speaks.
library;

import 'package:niman/src/core/language.dart';
import 'package:niman/src/core/settings/library_config.dart';
import 'package:niman/src/core/settings/library_settings.dart'
    show ExportFolder;
import 'package:niman/src/core/week_start.dart';
// The getters need no per-member docs: their names are the labels', and
// the class doc explains where each label comes from.
// ignore_for_file: public_member_api_docs

import 'package:niman/src/export/paper_size.dart';
import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/transcription/transcription_model.dart';
import 'package:niman/src/ui/strings/base.dart';
import 'package:niman/src/ui/strings/be.dart';
import 'package:niman/src/ui/strings/bg.dart';
import 'package:niman/src/ui/strings/bs.dart';
import 'package:niman/src/ui/strings/ca.dart';
import 'package:niman/src/ui/strings/cs.dart';
import 'package:niman/src/ui/strings/da.dart';
import 'package:niman/src/ui/strings/de.dart';
import 'package:niman/src/ui/strings/el.dart';
import 'package:niman/src/ui/strings/en.dart';
import 'package:niman/src/ui/strings/es.dart';
import 'package:niman/src/ui/strings/et.dart';
import 'package:niman/src/ui/strings/eu.dart';
import 'package:niman/src/ui/strings/fi.dart';
import 'package:niman/src/ui/strings/fr.dart';
import 'package:niman/src/ui/strings/gl.dart';
import 'package:niman/src/ui/strings/hi.dart';
import 'package:niman/src/ui/strings/hr.dart';
import 'package:niman/src/ui/strings/hu.dart';
import 'package:niman/src/ui/strings/is.dart';
import 'package:niman/src/ui/strings/it.dart';
import 'package:niman/src/ui/strings/ja.dart';
import 'package:niman/src/ui/strings/lt.dart';
import 'package:niman/src/ui/strings/lv.dart';
import 'package:niman/src/ui/strings/mk.dart';
import 'package:niman/src/ui/strings/nb.dart';
import 'package:niman/src/ui/strings/nl.dart';
import 'package:niman/src/ui/strings/pl.dart';
import 'package:niman/src/ui/strings/pt.dart';
import 'package:niman/src/ui/strings/ro.dart';
import 'package:niman/src/ui/strings/sk.dart';
import 'package:niman/src/ui/strings/sl.dart';
import 'package:niman/src/ui/strings/sq.dart';
import 'package:niman/src/ui/strings/sr.dart';
import 'package:niman/src/ui/strings/sv.dart';
import 'package:niman/src/ui/strings/tr.dart';
import 'package:niman/src/ui/strings/uk.dart';
import 'package:niman/src/ui/strings/zh.dart';

/// All user-visible app strings, one getter per label.
///
/// The labels live in `ui/strings/<locale>.dart`, one class per language;
/// this facade dispatches to the class of the active language. Each entry
/// is a getter rather than a constant because the answer depends on the
/// active language; call sites never pass a locale and never need a
/// `BuildContext`.
///
/// The locale-independent pieces — brand names, palette names, the
/// task-list format examples, and the plain percent/space formatters —
/// stay in this file.
final class AppStrings {
  const new _();

  /// One strings instance per language, in [AppLanguage] order.
  static const Map<AppLanguage, Strings> _byLanguage = {
    AppLanguage.english: EnglishStrings(),
    AppLanguage.french: FrenchStrings(),
    AppLanguage.german: GermanStrings(),
    AppLanguage.spanish: SpanishStrings(),
    AppLanguage.portuguese: PortugueseStrings(),
    AppLanguage.chinese: ChineseStrings(),
    AppLanguage.japanese: JapaneseStrings(),
    AppLanguage.hindi: HindiStrings(),
    AppLanguage.italian: ItalianStrings(),
    AppLanguage.dutch: DutchStrings(),
    AppLanguage.swedish: SwedishStrings(),
    AppLanguage.norwegian: NorwegianStrings(),
    AppLanguage.danish: DanishStrings(),
    AppLanguage.basque: BasqueStrings(),
    AppLanguage.catalan: CatalanStrings(),
    AppLanguage.galician: GalicianStrings(),
    AppLanguage.czech: CzechStrings(),
    AppLanguage.finnish: FinnishStrings(),
    AppLanguage.polish: PolishStrings(),
    AppLanguage.romanian: RomanianStrings(),
    AppLanguage.slovak: SlovakStrings(),
    AppLanguage.slovenian: SlovenianStrings(),
    AppLanguage.estonian: EstonianStrings(),
    AppLanguage.latvian: LatvianStrings(),
    AppLanguage.lithuanian: LithuanianStrings(),
    AppLanguage.bulgarian: BulgarianStrings(),
    AppLanguage.ukrainian: UkrainianStrings(),
    AppLanguage.belarusian: BelarusianStrings(),
    AppLanguage.serbian: SerbianStrings(),
    AppLanguage.bosnian: BosnianStrings(),
    AppLanguage.macedonian: MacedonianStrings(),
    AppLanguage.albanian: AlbanianStrings(),
    AppLanguage.greek: GreekStrings(),
    AppLanguage.icelandic: IcelandicStrings(),
    AppLanguage.turkish: TurkishStrings(),
    AppLanguage.hungarian: HungarianStrings(),
    AppLanguage.croatian: CroatianStrings(),
  };

  /// The strings of every language the app ships, in [AppLanguage] order:
  /// what the calendar file's parser reads weekday names from (#730).
  static Iterable<Strings> get allStrings => _byLanguage.values;

  /// The strings of the language actually in use.
  static Strings get _s =>
      _byLanguage[AppLanguages.resolved] ?? const EnglishStrings();

  // Dates written out (template placeholders, T-TPL-01). Indexed from
  // zero: month 1 is [0].
  static List<String> get monthNames => _s.monthNames;
  static List<String> get monthNamesShort => _s.monthNamesShort;

  /// Monday first, as `DateTime.weekday` counts: weekday 1 is [0].
  static List<String> get weekdayNames => _s.weekdayNames;
  static List<String> get weekdayNamesShort => _s.weekdayNamesShort;

  // Settings: editor toggles.
  static String get trashTitle => _s.trashTitle;
  static String get trashOpenTitle => _s.trashOpenTitle;
  static String get trashUseTitle => _s.trashUseTitle;
  static String get trashSubtitle => _s.trashSubtitle;
  static String get trashAutoEmptyTitle => _s.trashAutoEmptyTitle;
  static String get trashAutoEmptySubtitle => _s.trashAutoEmptySubtitle;
  static String trashAutoEmptyValue(int days) => _s.trashAutoEmptyValue(days);
  static String get debugLogsTitle => _s.debugLogsTitle;
  static String get debugLogsSubtitle => _s.debugLogsSubtitle;
  static String get lineNumbersTitle => _s.lineNumbersTitle;
  static String get lineNumbersSubtitle => _s.lineNumbersSubtitle;
  static String get readableLineLengthTitle => _s.readableLineLengthTitle;
  static String get readableLineLengthSubtitle => _s.readableLineLengthSubtitle;
  static String get noteColumnWidthTitle => _s.noteColumnWidthTitle;
  static String get noteColumnWidthSubtitle => _s.noteColumnWidthSubtitle;

  /// A note column [width] as a row's value, e.g. "120%": a share of the
  /// default column, the way the text sizes read.
  static String noteColumnWidthValue(double width) =>
      '${(width / defaultNoteColumnWidth * 100).round()}%';
  static String get keyboardOnOpenTitle => _s.keyboardOnOpenTitle;
  static String get keyboardOnOpenSubtitle => _s.keyboardOnOpenSubtitle;
  static String get editorKindSource => _s.editorKindSource;
  static String get editorKindWysiwyg => _s.editorKindWysiwyg;
  static String get editorKindSourceSubtitle => _s.editorKindSourceSubtitle;
  static String get editorKindWysiwygSubtitle => _s.editorKindWysiwygSubtitle;
  static String get editorKindLastOn => _s.editorKindLastOn;
  static String get settingsFolderToCreate => _s.settingsFolderToCreate;
  static String get settingsFolderOnUse => _s.settingsFolderOnUse;
  static String get settingsFolderIsFile => _s.settingsFolderIsFile;
  static String get settingsFolderUnreadable => _s.settingsFolderUnreadable;
  static String get settingsSearchHint => _s.settingsSearchHint;
  static String settingsSearchResults(int count) =>
      _s.settingsSearchResults(count);
  static String get settingsSearchNothing => _s.settingsSearchNothing;
  static String get settingsSearchFeaturesHint => _s.settingsSearchFeaturesHint;
  static String get settingsWordsThemes => _s.settingsWordsThemes;
  static String get settingsWordsTextSize => _s.settingsWordsTextSize;
  static String get settingsWordsSpelling => _s.settingsWordsSpelling;
  static String get settingsWordsSync => _s.settingsWordsSync;
  static String get settingsWordsShortcuts => _s.settingsWordsShortcuts;
  static String get settingsWordsFolders => _s.settingsWordsFolders;
  static String get settingsWordsClock => _s.settingsWordsClock;
  static String get settingsWordsTray => _s.settingsWordsTray;
  static String get settingsWordsFeatures => _s.settingsWordsFeatures;
  static String get settingsWordsAbout => _s.settingsWordsAbout;
  static String get settingsWordsProperties => _s.settingsWordsProperties;
  static String get settingsWordsOcr => _s.settingsWordsOcr;
  static String get settingsWordsTranscription => _s.settingsWordsTranscription;
  static String get settingsWordsTrash => _s.settingsWordsTrash;
  static String get settingsWordsReminders => _s.settingsWordsReminders;
  static String get settingsWordsNavigation => _s.settingsWordsNavigation;
  static String get settingsWordsStudy => _s.settingsWordsStudy;
  static String get settingsWordsIndex => _s.settingsWordsIndex;
  static String get settingsWordsDictionaries => _s.settingsWordsDictionaries;
  static String get settingsToggleOn => _s.settingsToggleOn;
  static String get settingsToggleOff => _s.settingsToggleOff;
  static String settingTurnOnFirst(String setting) =>
      _s.settingTurnOnFirst(setting);
  static String get switchToWysiwygTooltip => _s.switchToWysiwygTooltip;
  static String get switchToSourceTooltip => _s.switchToSourceTooltip;
  static String get switchToSourceLabel => _s.switchToSourceLabel;
  static String get switchToWysiwygLabel => _s.switchToWysiwygLabel;

  // Settings: the section headings the list is grouped under.
  static String get settingsSectionAppearance => _s.settingsSectionAppearance;
  static String get settingsSectionEditor => _s.settingsSectionEditor;
  static String get settingsEditorLook => _s.settingsEditorLook;
  static String get settingsEditorTidy => _s.settingsEditorTidy;
  static String get settingsSectionReminders => _s.settingsSectionReminders;
  static String get keyboardShortcutsTitle => _s.keyboardShortcutsTitle;

  // Settings home (issue #104): the groups the areas sit under.
  static String get settingsGroupApp => _s.settingsGroupApp;
  static String settingsGroupLibrary(String name) =>
      _s.settingsGroupLibrary(name);
  static String get settingsGroupLibraryHint => _s.settingsGroupLibraryHint;
  static String get settingsGroupAppHint => _s.settingsGroupAppHint;
  static String get settingsAreaGeneral => _s.settingsAreaGeneral;
  static String settingsGeneralHint({required bool tray}) =>
      _s.settingsGeneralHint(tray: tray);
  static String get settingsAreaHelp => _s.settingsAreaHelp;
  static String get settingsHelpHint => _s.settingsHelpHint;
  static String get settingsAppearanceHint => _s.settingsAppearanceHint;
  static String get settingsSectionDiagnostics => _s.settingsSectionDiagnostics;
  static String get settingsAreaJournal => _s.settingsAreaJournal;
  static String get settingsJournalHint => _s.settingsJournalHint;
  static String get settingsAreaIndex => _s.settingsAreaIndex;
  static String get settingsIndexHint => _s.settingsIndexHint;
  static String get settingsSectionSearchMisses =>
      _s.settingsSectionSearchMisses;
  static String get reindexSubtitle => _s.reindexSubtitle;
  static String get rebuildIndexSubtitle => _s.rebuildIndexSubtitle;
  static String get settingsAreaTransfer => _s.settingsAreaTransfer;
  static String get settingsSectionImport => _s.settingsSectionImport;
  static String get settingsSectionConvert => _s.settingsSectionConvert;
  static String get settingsSectionCalendars => _s.settingsSectionCalendars;
  static String get settingsScopeDevice => _s.settingsScopeDevice;
  static String get settingsScopeLibrary => _s.settingsScopeLibrary;

  // Settings home rows.
  static String get settingsAreaFolders => _s.settingsAreaFolders;
  static String get settingsAreaTrashHistory => _s.settingsAreaTrashHistory;
  static String get settingsAreaKeyboardDisabled =>
      _s.settingsAreaKeyboardDisabled;

  static String get settingsSectionUpdates => _s.settingsSectionUpdates;
  static String get autoUpdateTitle => _s.autoUpdateTitle;
  static String get autoUpdateSubtitle => _s.autoUpdateSubtitle;
  static String get checkForUpdatesTitle => _s.checkForUpdatesTitle;
  static String updateAvailableMessage(Object version) =>
      _s.updateAvailableMessage(version);
  static String get updateUpToDate => _s.updateUpToDate;
  static String get updateNoneFound => _s.updateNoneFound;
  static String get updateCheckFailed => _s.updateCheckFailed;
  static String get updateInstallerStarted => _s.updateInstallerStarted;
  static String updateDownloading(Object percent) =>
      _s.updateDownloading(percent);
  static String get updateLater => _s.updateLater;
  static String get updateInstallPermissionTitle =>
      _s.updateInstallPermissionTitle;
  static String get updateInstallPermissionBody =>
      _s.updateInstallPermissionBody;
  static String get updateOpenSettings => _s.updateOpenSettings;
  static String get updateInstallerFailed => _s.updateInstallerFailed;
  static String get updateInstallPermissionMissing =>
      _s.updateInstallPermissionMissing;
  static String get updateReleasePage => _s.updateReleasePage;
  static String get updateTestingBuild => _s.updateTestingBuild;
  static String get updateFromAppStore => _s.updateFromAppStore;
  static String get updateFromReleasePage => _s.updateFromReleasePage;
  static String get settingsSpellCheckTitle => _s.settingsSpellCheckTitle;
  static String get settingsSpellCheckSubtitle => _s.settingsSpellCheckSubtitle;
  static String get spellCheckDictionaryTitle => _s.spellCheckDictionaryTitle;
  static String get spellCheckDictionarySystem => _s.spellCheckDictionarySystem;
  static String get spellCheckDictionaryChoiceTitle =>
      _s.spellCheckDictionaryChoiceTitle;
  static String get spellCheckDictionaryChoiceSubtitle =>
      _s.spellCheckDictionaryChoiceSubtitle;
  static String get spellCheckNoDictionaries => _s.spellCheckNoDictionaries;

  // Spelling review (T-PP-09).
  static String get spellCheckTooltip => _s.spellCheckTooltip;
  static String get spellCheckTitle => _s.spellCheckTitle;
  static String get spellCheckEmpty => _s.spellCheckEmpty;
  static String get spellLanguageLabel => _s.spellLanguageLabel;
  static String get spellLanguageAuto => _s.spellLanguageAuto;
  static String get spellLanguageMissing => _s.spellLanguageMissing;
  static String get spellCheckUnavailable => _s.spellCheckUnavailable;
  static String get spellCheckNoSuggestions => _s.spellCheckNoSuggestions;
  static String spellCheckCount(int count) => _s.spellCheckCount(count);
  static String spellCheckLine(int line) => _s.spellCheckLine(line);

  static String get addWordToDictionary => _s.addWordToDictionary;
  static String get spellCheckIgnore => _s.spellCheckIgnore;

  /// The indent width as a row's value, e.g. "4 spaces".
  static String indentWidthValue(int spaces) => _s.indentWidthValue(spaces);

  // Settings: theme (T-M6-05).
  static String get themeBrightnessTitle => _s.themeBrightnessTitle;
  static String get themeBrightnessSubtitle => _s.themeBrightnessSubtitle;
  static String get themeBrightnessSystem => _s.themeBrightnessSystem;
  static String get themeBrightnessDay => _s.themeBrightnessDay;
  static String get themeBrightnessNight => _s.themeBrightnessNight;
  static String get themeTitle => _s.themeTitle;
  static String get settingsSectionThemes => _s.settingsSectionThemes;
  static String get themesInUse => _s.themesInUse;
  static String get themeNewTitle => _s.themeNewTitle;
  static String get themeNewName => _s.themeNewName;
  static String get themeNewStartFrom => _s.themeNewStartFrom;
  static String get themeNewRandom => _s.themeNewRandom;
  static String get themeNameTaken => _s.themeNameTaken;
  static String themeDeleteBody(String name) => _s.themeDeleteBody(name);
  static String get themeDuplicate => _s.themeDuplicate;
  static String get themeMenuTooltip => _s.themeMenuTooltip;
  static String get themeEdit => _s.themeEdit;
  static String get themeEditorTitle => _s.themeEditorTitle;
  static String get themeEditorChrome => _s.themeEditorChrome;
  static String get themeEditorMarkdown => _s.themeEditorMarkdown;
  static String get themeEditorTaskLists => _s.themeEditorTaskLists;
  static String get themeEditorCalendar => _s.themeEditorCalendar;

  // The Add event form (#730).
  static String get calendarNewEvent => _s.calendarNewEvent;
  static String get calendarAdd => _s.calendarAdd;
  static String get calendarEndOptional => _s.calendarEndOptional;
  static String get calendarRemindMe => _s.calendarRemindMe;
  static String calendarRemindBefore(int minutes) =>
      _s.calendarRemindBefore(minutes);
  static String get calendarLinePreview => _s.calendarLinePreview;
  static String get calendarAddEvent => _s.calendarAddEvent;
  static String get calendarOpenInFile => _s.calendarOpenInFile;
  static String calendarReminderAt(String time) => _s.calendarReminderAt(time);
  static String get calendarEndsNever => _s.calendarEndsNever;
  static String calendarEndsOn(String date) => _s.calendarEndsOn(date);
  static String get calendarSkipAction => _s.calendarSkipAction;
  static String get calendarScopeEditTitle => _s.calendarScopeEditTitle;
  static String get calendarScopeDeleteTitle => _s.calendarScopeDeleteTitle;
  static String get calendarScopeThis => _s.calendarScopeThis;
  static String get calendarScopeFollowing => _s.calendarScopeFollowing;
  static String get calendarScopeAll => _s.calendarScopeAll;
  static String get calendarEventDay => _s.calendarEventDay;
  static String get journalCalendarTitle => _s.journalCalendarTitle;
  static String get journalCalendarNewTabTitle => _s.journalCalendarNewTabTitle;
  static String get journalCalendarNewTabSubtitle =>
      _s.journalCalendarNewTabSubtitle;
  static String get journalEventTimesTitle => _s.journalEventTimesTitle;
  static String get journalEventTimesSubtitle => _s.journalEventTimesSubtitle;
  static String get journalEventTimesWritten => _s.journalEventTimesWritten;
  static String get journalEventTimesClock => _s.journalEventTimesClock;
  static String get themeEditorRolesHint => _s.themeEditorRolesHint;
  static String get themeEditorDiscardTitle => _s.themeEditorDiscardTitle;
  static String get themeEditorDiscardBody => _s.themeEditorDiscardBody;
  static String get themeEditorDiscard => _s.themeEditorDiscard;
  static String get themeEditorBadColor => _s.themeEditorBadColor;
  static String get themeExport => _s.themeExport;
  static String themeExportDone(String where) => _s.themeExportDone(where);
  static String themeFileFailed(String error) => _s.themeFileFailed(error);
  static String get themeImport => _s.themeImport;
  static String get themeImportInvalid => _s.themeImportInvalid;
  static String themeImportVersion(int version) =>
      _s.themeImportVersion(version);
  static String themeImportBadRole(String role) => _s.themeImportBadRole(role);

  /// The device-colors palette. Named for what it does rather than for
  /// Material You: on a device that offers nothing it is the colors the
  /// app ships with, and calling that "Material You" would be a promise
  /// the device did not keep.
  static String get themePaletteSystem => _s.themePaletteSystem;

  // The named palettes keep their names: they are what their authors
  // published, and someone looking for Catppuccin is looking for the
  // word.
  static String get themePaletteCatppuccin => 'Catppuccin';
  static String get themePaletteSolarized => 'Solarized';
  static String get themePaletteGruvbox => 'Gruvbox';
  static String get themePaletteNiman => 'Niman';

  /// Sepia is the color's own name in every language the app speaks.
  static String get themePaletteSepia => 'Sepia';

  // Settings: text size (T-M6-12).
  static String get uiTextScaleTitle => _s.uiTextScaleTitle;
  static String get uiTextScaleSubtitle => _s.uiTextScaleSubtitle;
  static String get noteTextScaleTitle => _s.noteTextScaleTitle;
  static String get noteTextScaleSubtitle => _s.noteTextScaleSubtitle;
  static String get sourceFontTitle => _s.sourceFontTitle;
  static String get sourceFontSubtitle => _s.sourceFontSubtitle;
  static String get sourceFontMonospace => _s.sourceFontMonospace;
  static String get sourceFontSansSerif => _s.sourceFontSansSerif;
  static String get sourceFontSerif => _s.sourceFontSerif;
  static String get epubLookTitle => _s.epubLookTitle;
  static String get epubLookSubtitle => _s.epubLookSubtitle;
  static String get epubSameAsApp => _s.epubSameAsApp;
  static String get epubFontTitle => _s.epubFontTitle;
  static String get epubFontSerif => _s.epubFontSerif;
  static String get epubFontSans => _s.epubFontSans;
  static String get epubFontMono => _s.epubFontMono;
  static String get epubTextSizeTitle => _s.epubTextSizeTitle;
  static String get epubScopeThis => _s.epubScopeThis;
  static String get epubScopeAll => _s.epubScopeAll;
  static String get epubScopeThisHint => _s.epubScopeThisHint;
  static String get epubScopeAllHint => _s.epubScopeAllHint;
  static String get epubUseSharedLook => _s.epubUseSharedLook;
  static String get epubThemeForAll => _s.epubThemeForAll;
  static String get epubTwoPagesTitle => _s.epubTwoPagesTitle;
  static String get epubHyphenateTitle => _s.epubHyphenateTitle;
  static String get epubHyphenateMissing => _s.epubHyphenateMissing;
  static String get epubIndentTitle => _s.epubIndentTitle;
  static String get epubWeightTitle => _s.epubWeightTitle;
  static String get epubWeightOnlyLiterata => _s.epubWeightOnlyLiterata;
  static String get epubTabText => _s.epubTabText;
  static String get epubTabParagraphs => _s.epubTabParagraphs;
  static String get epubTabPage => _s.epubTabPage;
  static String get epubLetterSpacingTitle => _s.epubLetterSpacingTitle;
  static String get epubWordSpacingTitle => _s.epubWordSpacingTitle;
  static String get epubLineSpacingTitle => _s.epubLineSpacingTitle;
  static String get epubParagraphSpacingTitle => _s.epubParagraphSpacingTitle;
  static String get epubMarginTitle => _s.epubMarginTitle;
  static String get epubColumnAsNotes => _s.epubColumnAsNotes;
  static String get epubJustifyTitle => _s.epubJustifyTitle;
  static String get epubSpacingNone => _s.epubSpacingNone;
  static String get epubResetTab => _s.epubResetTab;
  static String get epubColumnFull => _s.epubColumnFull;

  // Books: reading progress (#1275).
  static String epubProgressBook(int percent, int chapter, int chapters) =>
      _s.epubProgressBook(percent, chapter, chapters);
  static String epubProgressTime(String chapter, String book) =>
      _s.epubProgressTime(chapter, book);

  /// A reading time: the minutes alone under an hour.
  static String readingTimeValue(int hours, int minutes) =>
      _s.readingTimeValue(hours, minutes);
  static String get epubProgressShowBook => _s.epubProgressShowBook;
  static String get epubProgressShowTime => _s.epubProgressShowTime;
  static String get epubProgressShowChapter => _s.epubProgressShowChapter;
  static String get epubMoreTooltip => _s.epubMoreTooltip;
  static String get epubShowControlsHint => _s.epubShowControlsHint;

  // Books: editing the text (#1535).
  static String get epubEditAction => _s.epubEditAction;
  static String get epubEditFromHere => _s.epubEditFromHere;
  static String get epubEditPreviousChapter => _s.epubEditPreviousChapter;
  static String get epubEditNextChapter => _s.epubEditNextChapter;
  static String get epubEditChecking => _s.epubEditChecking;
  static String get epubEditNeedsLibrary => _s.epubEditNeedsLibrary;
  static String get epubEditProtected => _s.epubEditProtected;
  static String get epubEditSigned => _s.epubEditSigned;
  static String get epubEditUnsupportedZip => _s.epubEditUnsupportedZip;
  static String get epubEditNotABook => _s.epubEditNotABook;
  static String get epubEditUnreadable => _s.epubEditUnreadable;
  static String epubEditLocked(String reason) => _s.epubEditLocked(reason);
  static String epubEditChapterLocked(String reason) =>
      _s.epubEditChapterLocked(reason);
  static String epubEditChanged(int count) => _s.epubEditChanged(count);
  static String get epubEditDraftKept => _s.epubEditDraftKept;
  static String epubEditStrip(int count) => _s.epubEditStrip(count);
  static String get epubEditStripMerged => _s.epubEditStripMerged;
  static String get epubEditContinue => _s.epubEditContinue;
  static String get epubEditDiscard => _s.epubEditDiscard;
  static String get epubEditDiscardTitle => _s.epubEditDiscardTitle;
  static String get epubEditDiscardBody => _s.epubEditDiscardBody;
  static String epubEditUnplacedBanner(int count) =>
      _s.epubEditUnplacedBanner(count);
  static String get epubEditShow => _s.epubEditShow;
  static String get epubEditUnplacedTitle => _s.epubEditUnplacedTitle;
  static String get epubEditUnplacedBody => _s.epubEditUnplacedBody;
  static String get epubEditCopy => _s.epubEditCopy;
  static String get epubEditDismiss => _s.epubEditDismiss;
  static String get epubEditBookChanged => _s.epubEditBookChanged;
  static String get epubEditLoadFailed => _s.epubEditLoadFailed;
  static String epubEditEditorLabel(String chapter) =>
      _s.epubEditEditorLabel(chapter);
  static String get epubEditLineBreak => _s.epubEditLineBreak;
  static String get epubEditNewParagraph => _s.epubEditNewParagraph;
  static String get epubEditLeaveTitle => _s.epubEditLeaveTitle;
  static String get epubEditLeaveBody => _s.epubEditLeaveBody;
  static String get epubEditLeaveKeep => _s.epubEditLeaveKeep;
  static String get epubEditPreviousChange => _s.epubEditPreviousChange;
  static String get epubEditNextChange => _s.epubEditNextChange;
  static String get epubEditNoChangeToShow => _s.epubEditNoChangeToShow;
  static String get epubEditReadTooltip => _s.epubEditReadTooltip;
  static String get epubEditSaveTooltip => _s.epubEditSaveTooltip;
  static String get epubEditCancelTooltip => _s.epubEditCancelTooltip;
  static String get epubReplaceTitle => _s.epubReplaceTitle;
  static String epubReplaceFound(int hits, int chapters) =>
      _s.epubReplaceFound(hits, chapters);
  static String epubReplaceChosen(int count) => _s.epubReplaceChosen(count);
  static String get epubReplaceChooseAll => _s.epubReplaceChooseAll;
  static String get epubReplaceScope => _s.epubReplaceScope;
  static String epubReplaceButton(int count) => _s.epubReplaceButton(count);
  static String epubReplaceRow(String before, String after) =>
      _s.epubReplaceRow(before, after);
  static String epubReplaceDone(int count) => _s.epubReplaceDone(count);
  static String epubReplaceLeft(int count) => _s.epubReplaceLeft(count);
  static String get epubReplaceWhyLocked => _s.epubReplaceWhyLocked;
  static String get epubReplaceWhyChanged => _s.epubReplaceWhyChanged;
  static String get epubReplaceWhyEmpties => _s.epubReplaceWhyEmpties;
  static String get epubReplaceWhyLink => _s.epubReplaceWhyLink;
  static String get epubReplaceWhyUnwritable => _s.epubReplaceWhyUnwritable;
  static String get epubReplaceWhyUnopened => _s.epubReplaceWhyUnopened;
  static String get epubLockBytes => _s.epubLockBytes;
  static String get epubLockNotXml => _s.epubLockNotXml;
  static String get epubLockNoBody => _s.epubLockNoBody;
  static String get epubLockNotTraced => _s.epubLockNotTraced;
  static String get epubLockSeveralElements => _s.epubLockSeveralElements;
  static String get epubLockMergedCells => _s.epubLockMergedCells;
  static String get epubLockNestedTable => _s.epubLockNestedTable;
  static String get epubLockUnevenRows => _s.epubLockUnevenRows;
  static String get epubLockSvg => _s.epubLockSvg;
  static String get epubLockFormula => _s.epubLockFormula;
  static String get epubLockForeign => _s.epubLockForeign;
  static String get epubLockMissingPicture => _s.epubLockMissingPicture;
  static String get epubLockCode => _s.epubLockCode;
  static String get epubLockTerm => _s.epubLockTerm;
  static String get epubLockCallout => _s.epubLockCallout;
  static String get epubLockTextAfterList => _s.epubLockTextAfterList;
  static String get epubLockFrontMatter => _s.epubLockFrontMatter;
  static String get epubLockHtmlBlock => _s.epubLockHtmlBlock;
  static String get epubLockLinkDefinition => _s.epubLockLinkDefinition;
  static String get epubLockColumns => _s.epubLockColumns;
  static String get epubLockAppBlock => _s.epubLockAppBlock;
  static String get epubLockContents => _s.epubLockContents;
  static String epubFailNotStorable(String what) =>
      _s.epubFailNotStorable(what);
  static String get epubFailNoteAdded => _s.epubFailNoteAdded;
  static String get epubFailNoteStillCited => _s.epubFailNoteStillCited;
  static String get epubFailDanglingNote => _s.epubFailDanglingNote;
  static String get epubFailTableColumns => _s.epubFailTableColumns;
  static String get epubFailTableAlignment => _s.epubFailTableAlignment;
  static String get epubFailTaskBox => _s.epubFailTaskBox;
  static String get epubFailKindChange => _s.epubFailKindChange;
  static String get epubFailNoPlace => _s.epubFailNoPlace;
  static String get epubFailFormatting => _s.epubFailFormatting;
  static String get epubFailRunsMerge => _s.epubFailRunsMerge;
  static String get epubFailItemShape => _s.epubFailItemShape;
  static String get epubFailEmptyChapter => _s.epubFailEmptyChapter;
  static String get epubFailUnreadable => _s.epubFailUnreadable;
  static String get epubFailMismatch => _s.epubFailMismatch;
  static String get epubFailMalformed => _s.epubFailMalformed;
  static String get epubEditElsewhere => _s.epubEditElsewhere;
  static String epubReviewTitleIn(int count, String book) =>
      _s.epubReviewTitleIn(count, book);
  static String get epubReviewWorking => _s.epubReviewWorking;
  static String get epubReviewKindChanged => _s.epubReviewKindChanged;
  static String get epubReviewKindReformatted => _s.epubReviewKindReformatted;
  static String get epubReviewKindAdded => _s.epubReviewKindAdded;
  static String get epubReviewKindRemoved => _s.epubReviewKindRemoved;
  static String get epubReviewKindMoved => _s.epubReviewKindMoved;
  static String get epubReviewBefore => _s.epubReviewBefore;
  static String get epubReviewAfter => _s.epubReviewAfter;
  static String get epubReviewUndo => _s.epubReviewUndo;
  static String epubReviewHintFollow(int count) =>
      _s.epubReviewHintFollow(count);
  static String epubReviewHintLost(int count) => _s.epubReviewHintLost(count);
  static String epubReviewHighlights(int count) =>
      _s.epubReviewHighlights(count);
  static String epubReviewAnnotations(int count) =>
      _s.epubReviewAnnotations(count);
  static String epubReviewBookmarks(int count) => _s.epubReviewBookmarks(count);
  static String epubReviewLinks(int count) => _s.epubReviewLinks(count);
  static String epubReviewLost(int count) => _s.epubReviewLost(count);
  static String epubReviewLostItem(String note, String quote) =>
      _s.epubReviewLostItem(note, quote);
  static String epubReviewQuotesKept(int count) =>
      _s.epubReviewQuotesKept(count);
  static String epubReviewUnread(int count) => _s.epubReviewUnread(count);
  static String get epubReviewTrash => _s.epubReviewTrash;
  static String epubReviewSyncSize(String size) => _s.epubReviewSyncSize(size);
  static String get epubReviewNoTrash => _s.epubReviewNoTrash;
  static String get epubReviewNoTrashConfirm => _s.epubReviewNoTrashConfirm;
  static String get epubReviewCannot => _s.epubReviewCannot;
  static String get epubReviewGoTo => _s.epubReviewGoTo;
  static String get epubReviewSave => _s.epubReviewSave;
  static String get epubReviewDiscardAll => _s.epubReviewDiscardAll;
  static String get epubReviewKeepWriting => _s.epubReviewKeepWriting;

  // A cover written into the book.
  static String get epubCoverMenu => _s.epubCoverMenu;
  static String get epubCoverTitle => _s.epubCoverTitle;
  static String get epubCoverCurrent => _s.epubCoverCurrent;
  static String get epubCoverNew => _s.epubCoverNew;
  static String get epubCoverChoose => _s.epubCoverChoose;
  static String get epubCoverFromLibrary => _s.epubCoverFromLibrary;
  static String get epubCoverPaste => _s.epubCoverPaste;
  static String get epubCoverLink => _s.epubCoverLink;
  static String get epubCoverClipboardEmpty => _s.epubCoverClipboardEmpty;
  static String get epubCoverNotAPicture => _s.epubCoverNotAPicture;
  static String get epubCoverTooLarge => _s.epubCoverTooLarge;
  static String get epubRewriteUnsaved => _s.epubRewriteUnsaved;
  static String get epubRewriteChangedOnDisk => _s.epubRewriteChangedOnDisk;
  static String get epubCoverSet => _s.epubCoverSet;
  static String get epubCoverSetTrash => _s.epubCoverSetTrash;
  static String get epubDetailsMenu => _s.epubDetailsMenu;
  static String get epubDetailsTitle => _s.epubDetailsTitle;
  static String get epubDetailsTitleMissing => _s.epubDetailsTitleMissing;
  static String get epubDetailsAddAuthor => _s.epubDetailsAddAuthor;
  static String get epubDetailsSortedAs => _s.epubDetailsSortedAs;
  static String get epubDetailsNumber => _s.epubDetailsNumber;
  static String get epubDetailsNumberWrong => _s.epubDetailsNumberWrong;
  static String get epubDetailsYear => _s.epubDetailsYear;
  static String get epubDetailsYearWrong => _s.epubDetailsYearWrong;
  static String get epubDetailsPublisher => _s.epubDetailsPublisher;
  static String get epubDetailsLanguageWrong => _s.epubDetailsLanguageWrong;
  static String epubDetailsIdentifier(String id) =>
      _s.epubDetailsIdentifier(id);
  static String get epubDetailsSubjects => _s.epubDetailsSubjects;
  static String get epubDetailsAddSubject => _s.epubDetailsAddSubject;
  static String get epubDetailsDescriptionNote => _s.epubDetailsDescriptionNote;
  static String get epubDetailsSavedTrash => _s.epubDetailsSavedTrash;
  static String get epubContentsDamaged => _s.epubContentsDamaged;
  static String get epubContentsEdit => _s.epubContentsEdit;
  static String get epubContentsNone => _s.epubContentsNone;
  static String get epubContentsAddHere => _s.epubContentsAddHere;
  static String get epubContentsFind => _s.epubContentsFind;
  static String get epubContentsNoHeadings => _s.epubContentsNoHeadings;
  static String get epubContentsNote => _s.epubContentsNote;
  static String get epubContentsNotShown => _s.epubContentsNotShown;
  static String get epubContentsFromText => _s.epubContentsFromText;
  static String get epubContentsDiffers => _s.epubContentsDiffers;
  static String get epubContentsOnlyStart => _s.epubContentsOnlyStart;
  static String get epubContentsEmpty => _s.epubContentsEmpty;
  static String epubContentsLevel(int level) => _s.epubContentsLevel(level);
  static String get shelfDescriptionMore => _s.shelfDescriptionMore;
  static String get shelfDescriptionLess => _s.shelfDescriptionLess;
  static String get epubReviewUnplacedNote => _s.epubReviewUnplacedNote;
  static String get epubReviewEmpty => _s.epubReviewEmpty;
  static String get epubReviewBroken => _s.epubReviewBroken;
  static String get epubReviewBrokenChanged => _s.epubReviewBrokenChanged;
  static String get epubSaving => _s.epubSaving;
  static String get epubSaved => _s.epubSaved;
  static String get epubSaveChanged => _s.epubSaveChanged;
  static String get epubSaveUnverified => _s.epubSaveUnverified;
  static String get epubSaveRefused => _s.epubSaveRefused;
  static String get epubSaveUnwritable => _s.epubSaveUnwritable;
  static String get epubSaveStale => _s.epubSaveStale;
  static String epubSavedNotesFailed(int count) =>
      _s.epubSavedNotesFailed(count);
  static String get epubSaveTryAgain => _s.epubSaveTryAgain;
  static String get epubSaveUnexpected => _s.epubSaveUnexpected;

  /// The clock and the battery in full screen (#1414).
  static String get epubStatusClockTitle => _s.epubStatusClockTitle;
  static String get epubStatusBatteryTitle => _s.epubStatusBatteryTitle;
  static String get epubStatusSubtitle => _s.epubStatusSubtitle;

  // Books: read aloud (#1276).
  static String get readAloud => _s.readAloud;
  static String get readAloudFromHere => _s.readAloudFromHere;
  static String get readAloudStop => _s.readAloudStop;
  static String get readAloudPrevious => _s.readAloudPrevious;
  static String get readAloudNext => _s.readAloudNext;
  static String get readAloudPause => _s.readAloudPause;
  static String get readAloudResume => _s.readAloudResume;
  static String readAloudSpeed(String speed) => _s.readAloudSpeed(speed);
  static String get readAloudSpeedTitle => _s.readAloudSpeedTitle;
  static String get readAloudVoice => _s.readAloudVoice;
  static String get readAloudVoiceTitle => _s.readAloudVoiceTitle;
  static String readAloudVoiceNumber(int n) => _s.readAloudVoiceNumber(n);
  static String get readAloudDefault => _s.readAloudDefault;
  static String get readAloudLanguage => _s.readAloudLanguage;
  static String get readAloudFromBook => _s.readAloudFromBook;
  static String get readAloudOnDevice => _s.readAloudOnDevice;
  static String get readAloudNeedsNetwork => _s.readAloudNeedsNetwork;
  static String readAloudListen(String voice) => _s.readAloudListen(voice);
  static String get readAloudSettings => _s.readAloudSettings;
  static String get readAloudBackToVoice => _s.readAloudBackToVoice;
  static String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      _s.readAloudWhere(chapter, paragraph, paragraphs);
  static String get readAloudPaused => _s.readAloudPaused;
  static String get readAloudDeviceVoice => _s.readAloudDeviceVoice;
  static String readAloudNoVoiceTitle(String language) =>
      _s.readAloudNoVoiceTitle(language);
  static String readAloudNoVoiceBody(String language) =>
      _s.readAloudNoVoiceBody(language);
  static String get readAloudUseDefault => _s.readAloudUseDefault;
  static String get readAloudInstallVoice => _s.readAloudInstallVoice;
  static String get readAloudSample => _s.readAloudSample;
  static String get readAloudChannel => _s.readAloudChannel;

  /// A reading pace, e.g. "1.25×", in the language's decimal separator.
  static String readAloudRate(double rate) {
    final text = rate == rate.roundToDouble()
        ? rate.toStringAsFixed(0)
        : rate.toString();
    return '${text.replaceAll('.', _s.decimalSeparator)}×';
  }

  /// A plain number of the books' look, e.g. "1.5", in the language's
  /// decimal separator.
  static String epubNumber(double value) =>
      readAloudRate(value).replaceAll('×', '');

  /// A text size as a row's value, e.g. "120%".
  static String textScaleValue(double scale) => '${(scale * 100).round()}%';

  // Settings: editor formatting.
  static String get linkTypeTitle => _s.linkTypeTitle;
  static String get linkTypeSubtitle => _s.linkTypeSubtitle;
  static String get linkTypeWikilink => _s.linkTypeWikilink;
  static String get linkTypeMarkdown => _s.linkTypeMarkdown;
  static String get linkUpdateTitle => _s.linkUpdateTitle;
  static String get linkUpdateSubtitle => _s.linkUpdateSubtitle;
  static String get linkUpdateAutomatic => _s.linkUpdateAutomatic;
  static String get linkUpdateAsk => _s.linkUpdateAsk;
  static String get linkUpdateNever => _s.linkUpdateNever;
  static String get linkUpdateAskTitle => _s.linkUpdateAskTitle;
  static String linkUpdateAskBody(int notes) => _s.linkUpdateAskBody(notes);
  static String get linkUpdateConfirm => _s.linkUpdateConfirm;
  static String get linkUpdateKeep => _s.linkUpdateKeep;
  static String get indentWidthTitle => _s.indentWidthTitle;
  static String get indentWidthSubtitle => _s.indentWidthSubtitle;

  // Settings: language (T-L10N-04).
  static String get languageTitle => _s.languageTitle;
  static String get languageSubtitle => _s.languageSubtitle;

  /// How a language reads as in the language picker: in its own language,
  /// because someone who landed in the wrong one has to be able to find
  /// their way back.
  static String get weekStartTitle => _s.weekStartTitle;
  static String get weekStartSubtitle => _s.weekStartSubtitle;

  /// [start] as the settings row names it: a weekday in the app's language,
  /// and for the system's choice the day it stands for (#566).
  static String weekStartName(WeekStart start) {
    String day(int materialIndex) =>
        weekdayName(materialIndex, AppLanguages.resolved.id);

    return switch (start) {
      WeekStart.system =>
        '${_s.weekStartSystem} (${day(systemFirstDayIndex())})',
      WeekStart.monday => day(1),
      WeekStart.saturday => day(6),
      WeekStart.sunday => day(0),
    };
  }

  static String languageName(AppLanguage language) => switch (language) {
    AppLanguage.system => _s.languageSystem,
    AppLanguage.english => 'English',
    AppLanguage.french => 'Français',
    AppLanguage.german => 'Deutsch',
    AppLanguage.spanish => 'Español',
    AppLanguage.portuguese => 'Português',
    AppLanguage.chinese => '中文',
    AppLanguage.japanese => '日本語',
    AppLanguage.hindi => 'हिन्दी',
    AppLanguage.italian => 'Italiano',
    AppLanguage.dutch => 'Nederlands',
    AppLanguage.swedish => 'Svenska',
    AppLanguage.norwegian => 'Norsk bokmål',
    AppLanguage.danish => 'Dansk',
    AppLanguage.basque => 'Euskara',
    AppLanguage.catalan => 'Català',
    AppLanguage.galician => 'Galego',
    AppLanguage.czech => 'Čeština',
    AppLanguage.finnish => 'Suomi',
    AppLanguage.polish => 'Polski',
    AppLanguage.romanian => 'Română',
    AppLanguage.hungarian => 'Magyar',
    AppLanguage.croatian => 'Hrvatski',
    AppLanguage.slovak => 'Slovenčina',
    AppLanguage.slovenian => 'Slovenščina',
    AppLanguage.estonian => 'Eesti',
    AppLanguage.latvian => 'Latviešu',
    AppLanguage.lithuanian => 'Lietuvių',
    AppLanguage.bulgarian => 'Български',
    AppLanguage.ukrainian => 'Українська',
    AppLanguage.belarusian => 'Беларуская',
    AppLanguage.serbian => 'Српски',
    AppLanguage.bosnian => 'Bosanski',
    AppLanguage.macedonian => 'Македонски',
    AppLanguage.albanian => 'Shqip',
    AppLanguage.greek => 'Ελληνικά',
    AppLanguage.icelandic => 'Íslenska',
    AppLanguage.turkish => 'Türkçe',
  };

  // List note kind (T-TK-02).
  static String get listAddHint => _s.listAddHint;
  static String get listAddTooltip => _s.listAddTooltip;
  static String get listEmpty => _s.listEmpty;
  static String get listDragHandleLabel => _s.listDragHandleLabel;
  static String get shoppingListName => _s.shoppingListName;
  static String get checklistName => _s.checklistName;
  static String get shoppingQuantityLabel => _s.shoppingQuantityLabel;

  // Audio note kind (issue #56).
  static String get audioEmpty => _s.audioEmpty;
  static String get audioRecord => _s.audioRecord;
  static String get audioStop => _s.audioStop;
  static String get audioPlay => _s.audioPlay;
  static String get audioDelete => _s.audioDelete;
  static String get audioImport => _s.audioImport;
  static String get audioRecording => _s.audioRecording;
  static String get audioPermissionDenied => _s.audioPermissionDenied;
  static String get newAudioNoteTitle => _s.newAudioNoteTitle;
  static String get newAudioNoteDefault => _s.newAudioNoteDefault;
  static String get showAudioTooltip => _s.showAudioTooltip;
  static String get audioMessageHint => _s.audioMessageHint;
  static String get audioSend => _s.audioSend;
  static String get audioRename => _s.audioRename;
  static String get audioDescriptionHint => _s.audioDescriptionHint;
  static String get audioEditDescription => _s.audioEditDescription;
  static String get audioCopyDescription => _s.audioCopyDescription;
  static String get audioDescriptionCopied => _s.audioDescriptionCopied;
  static String get audioDeleteNote => _s.audioDeleteNote;
  static String get audioEditNote => _s.audioEditNote;
  static String get audioPause => _s.audioPause;
  static String get audioSpeed => _s.audioSpeed;
  static String get audioEditTitle => _s.audioEditTitle;
  static String get audioTitleHint => _s.audioTitleHint;
  static String audioUntitled(int n) => _s.audioUntitled(n);
  static String get audioMoreActions => _s.audioMoreActions;
  static String get audioDiscardRecording => _s.audioDiscardRecording;
  static String get audioPauseRecording => _s.audioPauseRecording;
  static String get audioResumeRecording => _s.audioResumeRecording;
  static String get audioRecordingPaused => _s.audioRecordingPaused;
  static String get audioSavingRecording => _s.audioSavingRecording;

  static String get audioSlideUpToLock => _s.audioSlideUpToLock;
  static String get audioPlayFailed => _s.audioPlayFailed;

  // Launcher quick actions (T-SC-02), in the order they are published.
  static String get shortcutQuickNote => _s.shortcutQuickNote;
  static String get trayOpen => _s.trayOpen;
  static String get trayQuit => _s.trayQuit;
  static String get closeToTrayTitle => _s.closeToTrayTitle;
  static String get closeToTraySubtitle => _s.closeToTraySubtitle;
  static String get shortcutNewTodo => _s.shortcutNewTodo;
  static String get shortcutNewNote => _s.shortcutNewNote;
  static String get shortcutNewList => _s.shortcutNewList;
  static String get shortcutNewAudio => _s.shortcutNewAudio;
  static String get shortcutToggleSidebar => _s.shortcutToggleSidebar;
  static String get shortcutCloseTab => _s.shortcutCloseTab;
  static String get shortcutReopenTab => _s.shortcutReopenTab;
  static String get shortcutNextTab => _s.shortcutNextTab;
  static String get shortcutPreviousTab => _s.shortcutPreviousTab;
  static String get shortcutNoteBack => _s.shortcutNoteBack;
  static String get shortcutNoteForward => _s.shortcutNoteForward;
  static String get shortcutEditorSection => _s.shortcutEditorSection;
  static String get shortcutFormatSection => _s.shortcutFormatSection;
  static String get shortcutCursorSection => _s.shortcutCursorSection;
  static String get cursorWordLeft => _s.cursorWordLeft;
  static String get cursorWordRight => _s.cursorWordRight;
  static String get cursorRowStart => _s.cursorRowStart;
  static String get cursorRowEnd => _s.cursorRowEnd;
  static String get cursorLineStart => _s.cursorLineStart;
  static String get cursorLineEnd => _s.cursorLineEnd;
  static String get cursorNoteStart => _s.cursorNoteStart;
  static String get cursorNoteEnd => _s.cursorNoteEnd;
  static String get cursorParagraphUp => _s.cursorParagraphUp;
  static String get cursorParagraphDown => _s.cursorParagraphDown;
  static String get cursorPageUp => _s.cursorPageUp;
  static String get cursorPageDown => _s.cursorPageDown;
  static String get cursorDeleteWordBefore => _s.cursorDeleteWordBefore;
  static String get cursorDeleteWordAfter => _s.cursorDeleteWordAfter;
  static String get cursorDeleteToLineStart => _s.cursorDeleteToLineStart;
  static String get cursorDeleteToLineEnd => _s.cursorDeleteToLineEnd;
  static String cursorSelect(String what) => _s.cursorSelect(what);
  static String get shortcutFind => _s.shortcutFind;
  static String get shortcutReplace => _s.shortcutReplace;
  static String get shortcutSavingNote => _s.shortcutSavingNote;

  // Editor status bar.
  static String get noteStatusLoading => _s.noteStatusLoading;
  static String get noteStatusSaving => _s.noteStatusSaving;
  static String get noteStatusUnsaved => _s.noteStatusUnsaved;
  static String get noteStatusSaved => _s.noteStatusSaved;
  static String get noteStatusError => _s.noteStatusError;
  static String get noteStatusSaveFailed => _s.noteStatusSaveFailed;
  static String get noteSaveFailedSnack => _s.noteSaveFailedSnack;
  static String get noteStatusGone => _s.noteStatusGone;
  static String get noteGoneSnack => _s.noteGoneSnack;
  static String noteHeldSaveFailed(String name) => _s.noteHeldSaveFailed(name);
  static String get noteChangedOnDisk => _s.noteChangedOnDisk;
  static String get noteNotText => _s.noteNotText;
  static String get noteReadAsWindows1252 => _s.noteReadAsWindows1252;
  static String get noteLoadFailed => _s.noteLoadFailed;
  static String get noteLoadMissing => _s.noteLoadMissing;
  static String get noteLoadDenied => _s.noteLoadDenied;
  static String get noteLoadLocked => _s.noteLoadLocked;
  static String wordCount(int count) => _s.wordCount(count);
  static String wordGoalTooltip(int count, int goal) =>
      _s.wordGoalTooltip(count, goal);
  static String get outlineTooltip => _s.outlineTooltip;
  static String get outlineNoHeadings => _s.outlineNoHeadings;
  static String get outlineNoTitle => _s.outlineNoTitle;

  // Editor toolbar: one name per button, used as its tooltip in the
  // editor and as its row title in the toolbar settings.
  static String get toolbarBold => _s.toolbarBold;
  static String get toolbarItalic => _s.toolbarItalic;
  static String get toolbarStrikethrough => _s.toolbarStrikethrough;
  static String get toolbarHighlight => _s.toolbarHighlight;
  static String get toolbarSuperscript => _s.toolbarSuperscript;
  static String get toolbarUnderline => _s.toolbarUnderline;
  static String get toolbarLink => _s.toolbarLink;
  static String get toolbarCode => _s.toolbarCode;
  static String get toolbarImage => _s.toolbarImage;
  static String get toolbarTable => _s.toolbarTable;
  static String get toolbarColumns => _s.toolbarColumns;
  static String get columnsLeft => _s.columnsLeft;
  static String get columnsRight => _s.columnsRight;
  static String get tableRow => _s.tableRow;
  static String get tableColumn => _s.tableColumn;
  static String get tableAddRowAbove => _s.tableAddRowAbove;
  static String get tableAddRowBelow => _s.tableAddRowBelow;
  static String get tableMoveRowUp => _s.tableMoveRowUp;
  static String get tableMoveRowDown => _s.tableMoveRowDown;
  static String get tableDuplicateRow => _s.tableDuplicateRow;
  static String get tableDeleteRow => _s.tableDeleteRow;
  static String get tableAddColumnLeft => _s.tableAddColumnLeft;
  static String get tableAddColumnRight => _s.tableAddColumnRight;
  static String get tableMoveColumnLeft => _s.tableMoveColumnLeft;
  static String get tableMoveColumnRight => _s.tableMoveColumnRight;
  static String get tableAlignLeft => _s.tableAlignLeft;
  static String get tableAlignCenter => _s.tableAlignCenter;
  static String get tableAlignRight => _s.tableAlignRight;
  static String get tableDuplicateColumn => _s.tableDuplicateColumn;
  static String get tableDeleteColumn => _s.tableDeleteColumn;
  static String get tableSortAscending => _s.tableSortAscending;
  static String get tableSortDescending => _s.tableSortDescending;
  static String get tableAddRow => _s.tableAddRow;
  static String get tableAddColumn => _s.tableAddColumn;
  static String get cheatsheetTitle => _s.cheatsheetTitle;
  static String get cheatsheetCopy => _s.cheatsheetCopy;
  static String get cheatsheetCopied => _s.cheatsheetCopied;
  static String get copyCode => _s.copyCode;
  static String get codeCopied => _s.codeCopied;
  static String get cheatsheetInsert => _s.cheatsheetInsert;
  static String get cheatHeadings => _s.cheatHeadings;
  static String get cheatEmphasis => _s.cheatEmphasis;
  static String get cheatHtmlFormats => _s.cheatHtmlFormats;
  static String get cheatLists => _s.cheatLists;
  static String get cheatChecklists => _s.cheatChecklists;
  static String get cheatQuotes => _s.cheatQuotes;
  static String get cheatCallouts => _s.cheatCallouts;
  static String get cheatLinks => _s.cheatLinks;
  static String get cheatWikilinks => _s.cheatWikilinks;
  static String get cheatEmbeds => _s.cheatEmbeds;
  static String get cheatTags => _s.cheatTags;
  static String get cheatInlineCode => _s.cheatInlineCode;
  static String get cheatCodeBlocks => _s.cheatCodeBlocks;
  static String get cheatMath => _s.cheatMath;
  static String get cheatTables => _s.cheatTables;
  static String get cheatColumns => _s.cheatColumns;
  static String get cheatFootnotes => _s.cheatFootnotes;
  static String get cheatRule => _s.cheatRule;
  static String get cheatFrontmatter => _s.cheatFrontmatter;
  static String get cheatEpubMetadata => _s.cheatEpubMetadata;
  static String get cheatTemplates => _s.cheatTemplates;
  static String get menuAddLink => _s.menuAddLink;
  static String get menuAddExternalLink => _s.menuAddExternalLink;
  static String get menuOpenLink => _s.menuOpenLink;
  static String get menuCopyLink => _s.menuCopyLink;
  static String get menuFormat => _s.menuFormat;
  static String get menuParagraph => _s.menuParagraph;
  static String get menuInsert => _s.menuInsert;
  static String get menuBody => _s.menuBody;
  static String get formatSubscript => _s.formatSubscript;
  static String get formatInlineCode => _s.formatInlineCode;
  static String get insertFootnote => _s.insertFootnote;
  static String get insertCallout => _s.insertCallout;
  static String get insertRule => _s.insertRule;
  static String get insertCodeBlock => _s.insertCodeBlock;
  static String get insertMathBlock => _s.insertMathBlock;
  static String get menuHeadingWord => _s.menuHeadingWord;
  static String get toolbarHeading => _s.toolbarHeading;
  static String get toolbarList => _s.toolbarList;
  static String get toolbarOrderedList => _s.toolbarOrderedList;
  static String get toolbarChecklist => _s.toolbarChecklist;
  static String get toolbarQuote => _s.toolbarQuote;
  static String get toolbarIndent => _s.toolbarIndent;
  static String get toolbarOutdent => _s.toolbarOutdent;
  static String get toolbarInlineMath => _s.toolbarInlineMath;
  static String get toolbarEmbedNote => _s.toolbarEmbedNote;

  // Editor tools (#136).
  static String get toolbarTools => _s.toolbarTools;
  static String get formatPanelOpen => _s.formatPanelOpen;
  static String get formatPanelBack => _s.formatPanelBack;
  static String get formatPanelBody => _s.formatPanelBody;
  static String get formatPanelImage => _s.formatPanelImage;
  static String get formatPanelNoImage => _s.formatPanelNoImage;
  static String get editorToolsTitle => _s.editorToolsTitle;
  static String get toolCountListTitle => _s.toolCountListTitle;
  static String get toolCountListSubtitle => _s.toolCountListSubtitle;
  static String get toolCountListNeedsList => _s.toolCountListNeedsList;
  static String get toolMindMapSubtitle => _s.toolMindMapSubtitle;
  static String get toolMindMapNeedsList => _s.toolMindMapNeedsList;
  static String get toolEisenhowerSubtitle => _s.toolEisenhowerSubtitle;
  static String get eisenhowerUrgent => _s.eisenhowerUrgent;
  static String get eisenhowerNotUrgent => _s.eisenhowerNotUrgent;
  static String get eisenhowerImportant => _s.eisenhowerImportant;
  static String get eisenhowerNotImportant => _s.eisenhowerNotImportant;
  static String get toolNeedsEditor => _s.toolNeedsEditor;
  static String get diagramTitle => _s.diagramTitle;
  static String get fullScreen => _s.fullScreen;
  static String get commandInsertDiagram => _s.commandInsertDiagram;
  static String get toolbarDiagram => _s.toolbarDiagram;
  static String diagramAllKinds(int count) => _s.diagramAllKinds(count);
  static String get diagramCommonKinds => _s.diagramCommonKinds;
  static String diagramOpensBuilder(String kind) =>
      _s.diagramOpensBuilder(kind);
  static String diagramInsertsStarter(String kind) =>
      _s.diagramInsertsStarter(kind);
  static String get diagramKindFlowchart => _s.diagramKindFlowchart;
  static String get diagramHintFlowchart => _s.diagramHintFlowchart;
  static String get diagramKindSequence => _s.diagramKindSequence;
  static String get diagramHintSequence => _s.diagramHintSequence;
  static String get diagramKindPie => _s.diagramKindPie;
  static String get diagramHintPie => _s.diagramHintPie;
  static String get diagramKindGantt => _s.diagramKindGantt;
  static String get diagramHintGantt => _s.diagramHintGantt;
  static String get diagramKindMindMap => _s.diagramKindMindMap;
  static String get diagramHintMindMap => _s.diagramHintMindMap;
  static String get diagramKindTimeline => _s.diagramKindTimeline;
  static String get diagramHintTimeline => _s.diagramHintTimeline;
  static String get diagramKindClass => _s.diagramKindClass;
  static String get diagramHintClass => _s.diagramHintClass;
  static String get diagramKindState => _s.diagramKindState;
  static String get diagramHintState => _s.diagramHintState;
  static String get diagramKindEr => _s.diagramKindEr;
  static String get diagramHintEr => _s.diagramHintEr;
  static String get diagramKindC4 => _s.diagramKindC4;
  static String get diagramHintC4 => _s.diagramHintC4;
  static String get diagramKindRequirement => _s.diagramKindRequirement;
  static String get diagramHintRequirement => _s.diagramHintRequirement;
  static String get diagramKindJourney => _s.diagramKindJourney;
  static String get diagramHintJourney => _s.diagramHintJourney;
  static String get diagramKindGitGraph => _s.diagramKindGitGraph;
  static String get diagramHintGitGraph => _s.diagramHintGitGraph;
  static String get diagramKindKanban => _s.diagramKindKanban;
  static String get diagramHintKanban => _s.diagramHintKanban;
  static String get diagramKindQuadrant => _s.diagramKindQuadrant;
  static String get diagramHintQuadrant => _s.diagramHintQuadrant;
  static String get diagramKindXyChart => _s.diagramKindXyChart;
  static String get diagramHintXyChart => _s.diagramHintXyChart;
  static String get diagramKindSankey => _s.diagramKindSankey;
  static String get diagramHintSankey => _s.diagramHintSankey;
  static String get diagramKindBlock => _s.diagramKindBlock;
  static String get diagramHintBlock => _s.diagramHintBlock;
  static String get diagramKindPacket => _s.diagramKindPacket;
  static String get diagramHintPacket => _s.diagramHintPacket;
  static String get diagramKindRadar => _s.diagramKindRadar;
  static String get diagramHintRadar => _s.diagramHintRadar;
  static String get diagramKindTreemap => _s.diagramKindTreemap;
  static String get diagramHintTreemap => _s.diagramHintTreemap;
  static String get diagramKindArchitecture => _s.diagramKindArchitecture;
  static String get diagramHintArchitecture => _s.diagramHintArchitecture;
  static String get commandExpandSelection => _s.commandExpandSelection;
  static String get commandShrinkSelection => _s.commandShrinkSelection;
  static String get commandGoToHeading => _s.commandGoToHeading;
  static String get commandGoToLine => _s.commandGoToLine;
  static String get commandNextHeading => _s.commandNextHeading;
  static String get commandPreviousHeading => _s.commandPreviousHeading;
  static String get commandToggleFold => _s.commandToggleFold;
  static String get commandFoldAll => _s.commandFoldAll;
  static String get commandUnfoldAll => _s.commandUnfoldAll;
  static String goToLineHint(int line, int lines) =>
      _s.goToLineHint(line, lines);
  static String get commandInsertTemplate => _s.commandInsertTemplate;
  static String get commandInsertColumns => _s.commandInsertColumns;
  static String get commandInsertEisenhower => _s.commandInsertEisenhower;
  static String get eisenhowerMatrix => _s.eisenhowerMatrix;
  static String get commandInsertMindMap => _s.commandInsertMindMap;
  static String get commandConvertListToMindMap =>
      _s.commandConvertListToMindMap;
  static String get commandMoveLineUp => _s.commandMoveLineUp;
  static String get commandMoveLineDown => _s.commandMoveLineDown;
  static String get commandDuplicateLineUp => _s.commandDuplicateLineUp;
  static String get commandDuplicateLineDown => _s.commandDuplicateLineDown;
  static String get commandDeleteLine => _s.commandDeleteLine;
  static String get commandInsertLineBelow => _s.commandInsertLineBelow;
  static String get commandInsertLineAbove => _s.commandInsertLineAbove;
  static String get commandSelectLine => _s.commandSelectLine;
  static String get commandGoToMatchingBracket => _s.commandGoToMatchingBracket;
  static String get commandFormatTable => _s.commandFormatTable;
  static String get commandToggleComment => _s.commandToggleComment;
  static String get commandJoinLines => _s.commandJoinLines;
  static String get commandUpperCase => _s.commandUpperCase;
  static String get commandLowerCase => _s.commandLowerCase;
  static String get commandTitleCase => _s.commandTitleCase;
  static String get commandSortLinesAscending => _s.commandSortLinesAscending;
  static String get commandSortLinesDescending => _s.commandSortLinesDescending;
  static String get tallySourceLabel => _s.tallySourceLabel;
  static String get tallyCutLabel => _s.tallyCutLabel;
  static String get tallyCutDash => _s.tallyCutDash;
  static String get tallyCutColon => _s.tallyCutColon;
  static String get tallyCutCommas => _s.tallyCutCommas;
  static String get tallyCutWhole => _s.tallyCutWhole;
  static String get tallySortLabel => _s.tallySortLabel;
  static String get tallySortCount => _s.tallySortCount;
  static String get tallySortAlphabetical => _s.tallySortAlphabetical;
  static String get tallySortFirstSeen => _s.tallySortFirstSeen;
  static String get tallyInsert => _s.tallyInsert;
  static String get tallyUpdate => _s.tallyUpdate;
  static String get tallyNothingToCount => _s.tallyNothingToCount;
  static String get headingDialogTitle => _s.headingDialogTitle;

  // Toolbar settings (T-TB-05).
  static String get toolbarSettingsTitle => _s.toolbarSettingsTitle;
  static String get toolbarSettingsHint => _s.toolbarSettingsHint;
  static String get toolbarShowButton => _s.toolbarShowButton;
  static String get toolbarHideButton => _s.toolbarHideButton;
  static String get toolbarResetOrder => _s.toolbarResetOrder;

  // Preview switch (phone mode).
  static String get showPreviewTooltip => _s.showPreviewTooltip;
  static String get showEditorTooltip => _s.showEditorTooltip;
  static String get noteModeEdit => _s.noteModeEdit;
  static String get noteModeRead => _s.noteModeRead;
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  static String get searchHint => _s.searchHint;
  static String get searchModeWords => _s.searchModeWords;
  static String get searchModeContains => _s.searchModeContains;
  static String get searchEmptyHint => _s.searchEmptyHint;
  static String get searchTooShortHint => _s.searchTooShortHint;
  static String get searchBooksTitle => _s.searchBooksTitle;
  static String get searchBooksSubtitle => _s.searchBooksSubtitle;
  static String searchBooksProgress(int done, int total) =>
      _s.searchBooksProgress(done, total);
  static String searchBooksUnreadable(int count) =>
      _s.searchBooksUnreadable(count);
  static String get searchBooksNone => _s.searchBooksNone;
  static String get searchNoMatches => _s.searchNoMatches;
  static String get searchLoadMore => _s.searchLoadMore;
  static String searchShowingFirst(int shown, int total) =>
      _s.searchShowingFirst(shown, total);
  static String get searchStop => _s.searchStop;
  static String get searchFiltersTooltip => _s.searchFiltersTooltip;
  static String get searchFilterTag => _s.searchFilterTag;
  static String get searchFilterFolder => _s.searchFilterFolder;
  static String get searchFilterModifiedSince => _s.searchFilterModifiedSince;
  static String get searchFilterModifiedBefore => _s.searchFilterModifiedBefore;
  static String get searchFilterCreatedSince => _s.searchFilterCreatedSince;
  static String get searchFilterCreatedBefore => _s.searchFilterCreatedBefore;
  static String get searchFilterHasLinks => _s.searchFilterHasLinks;
  static String get searchFilterHasTasks => _s.searchFilterHasTasks;
  static String get searchFilterType => _s.searchFilterType;
  static String get searchFilterLinksTo => _s.searchFilterLinksTo;
  static String get searchOrderRelevance => _s.searchOrderRelevance;
  static String get searchHelpTitle => _s.searchHelpTitle;
  static String get searchHelpWords => _s.searchHelpWords;
  static String get searchHelpPhrase => _s.searchHelpPhrase;
  static String get searchHelpNot => _s.searchHelpNot;
  static String get searchHelpOr => _s.searchHelpOr;
  static String get searchHelpTag => _s.searchHelpTag;
  static String get searchHelpField => _s.searchHelpField;
  static String get searchHelpFolder => _s.searchHelpFolder;
  static String get searchHelpDates => _s.searchHelpDates;
  static String get searchHelpCompare => _s.searchHelpCompare;
  static String get searchHelpSort => _s.searchHelpSort;
  static String get searchHelpLinks => _s.searchHelpLinks;
  static String get searchHelpType => _s.searchHelpType;
  static String get searchHelpLinksTo => _s.searchHelpLinksTo;
  static String get searchHelpNotes => _s.searchHelpNotes;
  static String get searchInFolderAction => _s.searchInFolderAction;
  static String get searchRecentTitle => _s.searchRecentTitle;
  static String get searchSavedTitle => _s.searchSavedTitle;
  static String get searchRemoveRecent => _s.searchRemoveRecent;
  static String get searchSaveQuery => _s.searchSaveQuery;
  static String get searchUnsaveQuery => _s.searchUnsaveQuery;
  static String get searchSavedMoveToTop => _s.searchSavedMoveToTop;
  static String searchScanning(int scanned, int total) =>
      _s.searchScanning(scanned, total);

  /// The Tasks and events group of a lone `+project`/`@context` (#730).
  static String searchTasksAndEvents(int count) =>
      _s.searchTasksAndEvents(count);
  static String searchInBooks(int count) => _s.searchInBooks(count);
  static String searchBookPage(String page) => _s.searchBookPage(page);
  static String searchNotes(int count) => _s.searchNotes(count);
  static String searchMatches(int count) => _s.searchMatches(count);
  static String searchMatchesAtLeast(int count) =>
      _s.searchMatchesAtLeast(count);
  static String get searchMatchesFurther => _s.searchMatchesFurther;
  static String get searchLookingInIndex => _s.searchLookingInIndex;
  static String get searchInsideWords => _s.searchInsideWords;
  static String get searchNoWholeWords => _s.searchNoWholeWords;
  static String get searchInsideWordsScan => _s.searchInsideWordsScan;
  static String searchDidYouMean(String text) => _s.searchDidYouMean(text);
  static String searchGoal(String scope) => _s.searchGoal(scope);

  // Replace (T-M3-10): the search screen's optional exact-word replace.
  static String get replaceTooltip => _s.replaceTooltip;
  static String get replaceInNoteAction => _s.replaceInNoteAction;
  static String get replaceInThisNote => _s.replaceInThisNote;
  static String get replaceWithLabel => _s.replaceWithLabel;
  static String get replaceCaseSensitive => _s.replaceCaseSensitive;
  static String get replaceWholeWordsHint => _s.replaceWholeWordsHint;
  static String get replaceConfirm => _s.replaceConfirm;
  static String get replaceCancel => _s.replaceCancel;
  static String get replaceUnavailable => _s.replaceUnavailable;

  // Replace in Contains mode and with a regular expression (#1463).
  static String get replaceContainsHint => _s.replaceContainsHint;
  static String get replaceRegexHint => _s.replaceRegexHint;
  static String replaceRegexInvalid(String message) =>
      _s.replaceRegexInvalid(message);

  static String get replaceRegexEmpty => _s.replaceRegexEmpty;
  static String replaceScopeCapped(int count) => _s.replaceScopeCapped(count);
  // Editor find & replace (the in-note bar).
  static String get findInNoteTooltip => _s.findInNoteTooltip;
  static String get editorFindHint => _s.editorFindHint;
  static String get editorReplaceHint => _s.editorReplaceHint;
  static String get editorFindCaseTooltip => _s.editorFindCaseTooltip;
  static String get editorFindWholeWordTooltip => _s.editorFindWholeWordTooltip;
  static String get editorFindRegexTooltip => _s.editorFindRegexTooltip;
  static String get editorFindInSelectionTooltip =>
      _s.editorFindInSelectionTooltip;
  static String get editorFindPreserveCaseTooltip =>
      _s.editorFindPreserveCaseTooltip;
  static String get editorFindInvalidPattern => _s.editorFindInvalidPattern;
  static String get editorFindPreviousTooltip => _s.editorFindPreviousTooltip;
  static String get editorFindNextTooltip => _s.editorFindNextTooltip;
  static String get editorFindCloseTooltip => _s.editorFindCloseTooltip;
  static String get readerFindListTooltip => _s.readerFindListTooltip;
  static String get readerContentsFilter => _s.readerContentsFilter;
  static String get editorFindReplaceModeTooltip =>
      _s.editorFindReplaceModeTooltip;
  static String get editorReplaceOneTooltip => _s.editorReplaceOneTooltip;
  static String get editorReplaceAllTooltip => _s.editorReplaceAllTooltip;

  // Tags (T-M3-06).
  static String get openTagsTooltip => _s.openTagsTooltip;
  static String get tagsTitle => _s.tagsTitle;
  static String get tagsEmpty => _s.tagsEmpty;
  static String get tagsBackTooltip => _s.tagsBackTooltip;
  static String get tagsNotesEmpty => _s.tagsNotesEmpty;

  /// The last row of a tag's note list when the tag has more notes than
  /// the list shows (T-M6-01).
  static String tagsNotesCapped(int limit) => _s.tagsNotesCapped(limit);

  // Renaming and merging a tag (#1459).
  static String get tagRenameTitle => _s.tagRenameTitle;
  static String get tagRenameField => _s.tagRenameField;
  static String tagRenameCount(int notes) => _s.tagRenameCount(notes);
  static String tagRenameMerge(String tag) => _s.tagRenameMerge(tag);
  static String get tagRenameMergeAction => _s.tagRenameMergeAction;
  static String get tagRenameInvalid => _s.tagRenameInvalid;
  static String tagRenameDone(String tag, int notes) =>
      _s.tagRenameDone(tag, notes);
  static String tagRenameFailed(int failed) => _s.tagRenameFailed(failed);

  // Following a renamed heading in the links to it (#1460).
  static String headingLinksOffer(String from, String to, int notes) =>
      _s.headingLinksOffer(from, to, notes);
  static String headingLinksOfferMany(int headings, int notes) =>
      _s.headingLinksOfferMany(headings, notes);
  static String get headingLinksUpdate => _s.headingLinksUpdate;
  static String headingLinksDone(int notes) => _s.headingLinksDone(notes);

  // Unlinked mentions of a note (#1461).
  static String get unlinkedMentionsTitle => _s.unlinkedMentionsTitle;
  static String get unlinkedMentionsEmpty => _s.unlinkedMentionsEmpty;
  static String get unlinkedMentionsLink => _s.unlinkedMentionsLink;

  // Link navigation (T-M3-07).
  static String get unresolvedLinkTitle => _s.unresolvedLinkTitle;
  static String get headingNotFoundTitle => _s.headingNotFoundTitle;
  static String get blockNotFoundTitle => _s.blockNotFoundTitle;
  static String get ambiguousLinkTitle => _s.ambiguousLinkTitle;
  static String get linksToNoteTitle => _s.linksToNoteTitle;
  static String get linksToNoteEmpty => _s.linksToNoteEmpty;
  static String get linksToNoteEmbed => _s.linksToNoteEmbed;
  static String get linksToNoteFurther => _s.linksToNoteFurther;
  static String linksUpdating(int done, int total) =>
      _s.linksUpdating(done, total);
  static String get openLinkFailed => _s.openLinkFailed;

  // Where new notes and folders go (issue #850).
  static String get newItemLocationTitle => _s.newItemLocationTitle;
  static String get newItemLocationRoot => _s.newItemLocationRoot;
  static String get newItemLocationOpenNote => _s.newItemLocationOpenNote;
  // Dead-link note creation (issue #78).
  static String get missingNoteDialogTitle => _s.missingNoteDialogTitle;
  static String missingNoteDialogBody(String path) =>
      _s.missingNoteDialogBody(path);

  // Task lists (T-TD-04).
  static String get todoDone => _s.todoDone;

  // Filter row + sheet (T-TDM-03).
  static String get todoAllDates => _s.todoAllDates;
  static String get todoFilter => _s.todoFilter;
  static String get todoNoTokens => _s.todoNoTokens;

  // The "N open" / "N done" count (T-TDM-03).
  static String get todoEmptyOpen => _s.todoEmptyOpen;
  static String get todoEmptyFiltered => _s.todoEmptyFiltered;
  static String get todoColumnProjects => _s.todoColumnProjects;
  static String get todoColumnContexts => _s.todoColumnContexts;
  static String get todoColumnTags => _s.todoColumnTags;
  static String get todoTitle => _s.todoTitle;
  static String get todoAddTooltip => _s.todoAddTooltip;

  // The todo.txt format help (T-TD-08).
  static String get todoHelpTitle => _s.todoHelpTitle;
  static String get todoHelpTooltip => _s.todoHelpTooltip;
  static String get todoHelpIntro => _s.todoHelpIntro;
  static String get todoHelpFilesTitle => _s.todoHelpFilesTitle;
  static String get todoHelpFilesBody => _s.todoHelpFilesBody;
  static String get todoHelpLineTitle => _s.todoHelpLineTitle;
  static String get todoHelpLineBody => _s.todoHelpLineBody;
  // The format examples themselves are not text: they are the syntax,
  // written the same in every language.
  static String get todoHelpDone => 'x';
  static String get todoHelpDoneBody => _s.todoHelpDoneBody;
  static String get todoHelpPriority => _s.todoHelpPriority;
  static String get todoHelpPriorityBody => _s.todoHelpPriorityBody;
  static String get todoHelpDates => '2026-09-08 2026-09-01';
  static String get todoHelpDatesBody => _s.todoHelpDatesBody;
  static String get todoHelpTokensTitle => _s.todoHelpTokensTitle;
  static String get todoHelpTokensBody => _s.todoHelpTokensBody;
  static String get todoHelpProject => '+project';
  static String get todoHelpProjectBody => _s.todoHelpProjectBody;
  static String get todoHelpContext => '@context';
  static String get todoHelpContextBody => _s.todoHelpContextBody;
  static String get todoHelpHashtag => '#tag';
  static String get todoHelpHashtagBody => _s.todoHelpHashtagBody;
  static String get todoHelpTagsTitle => _s.todoHelpTagsTitle;
  static String get todoHelpTagsBody => _s.todoHelpTagsBody;
  static String get todoHelpDue => 'due:2026-09-09';
  static String get todoHelpDueBody => _s.todoHelpDueBody;
  static String get todoHelpRem => 'rem:2026-09-08T14:30';
  static String get todoHelpRemBody => _s.todoHelpRemBody;
  static String get todoHelpRemDesktop => _s.todoHelpRemDesktop;
  static String get todoHelpOther => 'anything:else';
  static String get todoHelpOtherBody => _s.todoHelpOtherBody;
  static String get todoHelpEditTitle => _s.todoHelpEditTitle;
  static String get todoHelpEditBody => _s.todoHelpEditBody;
  static String get todoAddTitle => _s.todoAddTitle;
  static String get todoEditTitle => _s.todoEditTitle;
  static String get todoDescriptionHint => _s.todoDescriptionHint;
  static String get todoCancel => _s.todoCancel;
  static String get todoSave => _s.todoSave;
  static String get todoEditAction => _s.todoEditAction;
  static String get todoDeleteAction => _s.todoDeleteAction;
  static String get todoSetDue => _s.todoSetDue;
  static String get todoDueTomorrow => _s.todoDueTomorrow;
  static String get todoDueNextWeek => _s.todoDueNextWeek;
  static String get todoPickDate => _s.todoPickDate;
  static String get todoQuickAddHint => _s.todoQuickAddHint;

  // Task filters (T-TD-05).
  static String get todoDueOverdue => _s.todoDueOverdue;
  static String get todoDueToday => _s.todoDueToday;
  static String get todoDueNext7 => _s.todoDueNext7;
  static String get todoDueNoDate => _s.todoDueNoDate;
  static String get todoSectionLater => _s.todoSectionLater;
  static String todoSectionPriority(String letter) =>
      _s.todoSectionPriority(letter);
  static String get todoSectionNoPriority => _s.todoSectionNoPriority;
  static String get todoClearFilters => _s.todoClearFilters;
  static String todoFilteredCount(int shown, int total) =>
      _s.todoFilteredCount(shown, total);
  static String todoFilterActive(int count) => _s.todoFilterActive(count);
  static String todoDoneOn(String date) => _s.todoDoneOn(date);
  // The row's due labels (the range menu above names the ranges): the
  // prefix keeps the due date from being read as the reminder's date.
  static String get todoRowDue => _s.todoRowDue;
  static String get todoRowDueToday => _s.todoRowDueToday;
  static String get todoSortTooltip => _s.todoSortTooltip;
  static String get todoSortDue => _s.todoSortDue;
  static String get todoSortPriority => _s.todoSortPriority;
  static String get todoSortCreation => _s.todoSortCreation;

  // Task dialog pickers (T-TD-06).
  static String get todoNoPriorityShort => _s.todoNoPriorityShort;
  static String get todoMorePriorities => _s.todoMorePriorities;
  static String get todoPriorityTitle => _s.todoPriorityTitle;
  static String get todoNoDueDate => _s.todoNoDueDate;
  static String get todoNoReminder => _s.todoNoReminder;
  static String get todoAddProject => _s.todoAddProject;
  static String get todoAddContext => _s.todoAddContext;
  static String get todoAddHashtag => _s.todoAddHashtag;

  // Task reminders (T-TD-07).
  static String get todoReminderChannel => _s.todoReminderChannel;
  static String get todoReminderChannelDescription =>
      _s.todoReminderChannelDescription;
  static String get todoReminderBody => _s.todoReminderBody;
  static String get todoReminderFallbackTitle => _s.todoReminderFallbackTitle;
  static String get todoReminderBlocked => _s.todoReminderBlocked;
  static String get todoReminderBattery => _s.todoReminderBattery;
  static String get todoReminderInexact => _s.todoReminderInexact;
  static String get reminderShowTokensTitle => _s.reminderShowTokensTitle;
  static String get reminderShowTokensSubtitle => _s.reminderShowTokensSubtitle;
  static String get todoReminderFixAction => _s.todoReminderFixAction;
  static String get todoReminderDismissAction => _s.todoReminderDismissAction;
  static String get todoReminderDue => _s.todoReminderDue;

  // Actions and buttons shared by the dialogs (T-L10N-06).
  static String get actionOk => _s.actionOk;
  static String get actionCancel => _s.actionCancel;
  static String get actionDownload => _s.actionDownload;
  static String get actionCreate => _s.actionCreate;

  /// The desktop tree footer's create menu (T-PP-22).
  static String get actionNew => _s.actionNew;
  static String get actionSave => _s.actionSave;
  static String get actionClear => _s.actionClear;
  static String get actionChoose => _s.actionChoose;
  static String get actionDelete => _s.actionDelete;
  static String get actionRename => _s.actionRename;
  static String get renameNameInvalid => _s.renameNameInvalid;
  static String renameNameTaken(String name) => _s.renameNameTaken(name);
  static String get actionMove => _s.actionMove;
  static String get actionDuplicate => _s.actionDuplicate;

  /// The close-with-unsaved-edits ask (T-PP-11).
  static String get saveAndClose => _s.saveAndClose;
  static String get closeUnsavedTitle => _s.closeUnsavedTitle;

  /// The close ask's body, for the unsaved notes' names.
  static String closeUnsavedBody(List<String> names) =>
      _s.closeUnsavedBody(names);

  /// The save-before-close failed, so the window stays open.
  static String get closeSaveFailed => _s.closeSaveFailed;
  static String get actionRestore => _s.actionRestore;
  static String get actionEmpty => _s.actionEmpty;

  // The shell: app bar, tabs and tree actions.
  static const String appTitle = 'Niman';

  // The window's own title bar (T-PP-22).
  static String get hideSidebarTooltip => _s.hideSidebarTooltip;
  static String get showSidebarTooltip => _s.showSidebarTooltip;
  static String get windowMinimizeTooltip => _s.windowMinimizeTooltip;
  static String get windowMaximizeTooltip => _s.windowMaximizeTooltip;
  static String get windowRestoreTooltip => _s.windowRestoreTooltip;
  static String get windowCloseTooltip => _s.windowCloseTooltip;

  static String get tabFiles => _s.tabFiles;
  static String get tabSearch => _s.tabSearch;
  static String get tabSettings => _s.tabSettings;
  static String get quickNoteTitle => _s.quickNoteTitle;
  static String get treeEmpty => _s.treeEmpty;
  static String get railHidePlace => _s.railHidePlace;
  static String get emptyLibraryTitle => _s.emptyLibraryTitle;
  static String get emptyLibraryBody => _s.emptyLibraryBody;
  static String get emptyLibraryWrite => _s.emptyLibraryWrite;
  static String get emptyLibraryWriteHint => _s.emptyLibraryWriteHint;
  static String get emptyLibraryImportFolderHint =>
      _s.emptyLibraryImportFolderHint;
  static String get emptyLibraryImportNotion => _s.emptyLibraryImportNotion;
  static String get emptyLibraryImportNotionHint =>
      _s.emptyLibraryImportNotionHint;
  static String get selectANote => _s.selectANote;
  static String get showListTooltip => _s.showListTooltip;
  static String get editRawTooltip => _s.editRawTooltip;

  static String get sortLastModified => _s.sortLastModified;
  static String get sortDateCreated => _s.sortDateCreated;
  static String get sortSize => _s.sortSize;
  static String get sortAscending => _s.sortAscending;
  static String get sortDescending => _s.sortDescending;
  static String get viewList => _s.viewList;
  static String get viewGrid => _s.viewGrid;
  static String get viewGroup => _s.viewGroup;
  static String get folderUpTooltip => _s.folderUpTooltip;
  static String get breadcrumbMoreTooltip => _s.breadcrumbMoreTooltip;
  static String get libraryCrumb => _s.libraryCrumb;
  static String folderEmpty(String name) => _s.folderEmpty(name);
  static String get folderEmptyHint => _s.folderEmptyHint;
  static String get newNoteTitle => _s.newNoteTitle;
  static String get newItemTooltip => _s.newItemTooltip;
  static String get closeMenuTooltip => _s.closeMenuTooltip;
  static String get shellActionFailed => _s.shellActionFailed;
  static String get newFolderTitle => _s.newFolderTitle;
  static String get newNoteHere => _s.newNoteHere;
  static String get newAudioNoteHere => _s.newAudioNoteHere;
  static String get newSlidesHere => _s.newSlidesHere;
  static String get newFlashcardsHere => _s.newFlashcardsHere;
  static String get newNoteSameFolder => _s.newNoteSameFolder;
  static String get newFromTemplateSameFolder => _s.newFromTemplateSameFolder;
  static String trashOriginalPath(String path) => _s.trashOriginalPath(path);
  static String get trashOriginalRoot => _s.trashOriginalRoot;
  static String trashItemCount(int count) => _s.trashItemCount(count);
  static String get newFolderHere => _s.newFolderHere;
  static String get newListNoteTitle => _s.newListNoteTitle;
  static String get newListNoteDefault => _s.newListNoteDefault;
  static String get setAsQuickNote => _s.setAsQuickNote;
  static String get currentQuickNote => _s.currentQuickNote;
  static String pinnedSectionCount(int count) => _s.pinnedSectionCount(count);
  static String get templateFolderTitle => _s.templateFolderTitle;
  static String get newFromTemplateTitle => _s.newFromTemplateTitle;
  static String get newFromTemplateHere => _s.newFromTemplateHere;
  static String get templateOpenFailed => _s.templateOpenFailed;
  static String get templateFormTitle => _s.templateFormTitle;
  static String get templateFormBacklink => _s.templateFormBacklink;
  static String get templateFormNoNote => _s.templateFormNoNote;
  static String get templateFormPickNote => _s.templateFormPickNote;

  // The template placeholder reference (T-TPL-08).
  static String get templateHelpTitle => _s.templateHelpTitle;
  static String get templateHelpSubtitle => _s.templateHelpSubtitle;
  static String get quickNoteSubtitle => _s.quickNoteSubtitle;
  static String get listFolderSubtitle => _s.listFolderSubtitle;
  static String get templateFolderSubtitle => _s.templateFolderSubtitle;
  static String get attachmentsFolderSubtitle => _s.attachmentsFolderSubtitle;
  static String get templateHelpIntro => _s.templateHelpIntro;
  static String get templateHelpUnknown => _s.templateHelpUnknown;

  static String get templateHelpValuesTitle => _s.templateHelpValuesTitle;
  static String get templateHelpTitleBody => _s.templateHelpTitleBody;
  static String get templateHelpDateBody => _s.templateHelpDateBody;
  static String get templateHelpNowBody => _s.templateHelpNowBody;
  static String get templateHelpUuidBody => _s.templateHelpUuidBody;
  static String get templateHelpCounterBody => _s.templateHelpCounterBody;
  static String get templateHelpCursorBody => _s.templateHelpCursorBody;

  static String get templateHelpDatesTitle => _s.templateHelpDatesTitle;
  static String get templateHelpDatesBody => _s.templateHelpDatesBody;
  static String get templateHelpYear => _s.templateHelpYear;
  static String get templateHelpMonth => _s.templateHelpMonth;
  static String get templateHelpDay => _s.templateHelpDay;
  static String get templateHelpTime => _s.templateHelpTime;
  static String get templateHelpWeek => _s.templateHelpWeek;

  static String get templateHelpFiltersTitle => _s.templateHelpFiltersTitle;
  static String get templateHelpFiltersBody => _s.templateHelpFiltersBody;
  static String get templateHelpCaseBody => _s.templateHelpCaseBody;
  static String get templateHelpSlugBody => _s.templateHelpSlugBody;
  static String get templateHelpPadBody => _s.templateHelpPadBody;
  static String get templateHelpShiftBody => _s.templateHelpShiftBody;
  static String get templateHelpSnapBody => _s.templateHelpSnapBody;

  static String get templateHelpAskTitle => _s.templateHelpAskTitle;
  static String get templateHelpAskBody => _s.templateHelpAskBody;
  static String get templateHelpAskFieldBody => _s.templateHelpAskFieldBody;
  static String get templateHelpChoiceBody => _s.templateHelpChoiceBody;

  static String get templateHelpWhereTitle => _s.templateHelpWhereTitle;
  static String get templateHelpWhereBody => _s.templateHelpWhereBody;
  static String get templateHelpFolderBody => _s.templateHelpFolderBody;
  static String get templateHelpFilenameBody => _s.templateHelpFilenameBody;
  static String get templateHelpAppendBody => _s.templateHelpAppendBody;
  static String get templateHelpOpenBody => _s.templateHelpOpenBody;

  static String get templateHelpAroundTitle => _s.templateHelpAroundTitle;
  static String get templateHelpParentBody => _s.templateHelpParentBody;
  static String get templateHelpFolderValueBody =>
      _s.templateHelpFolderValueBody;
  static String get templateHelpProjectBody => _s.templateHelpProjectBody;
  static String get templateHelpClipboardBody => _s.templateHelpClipboardBody;

  static String get templateHelpIncludeTitle => _s.templateHelpIncludeTitle;
  static String get templateHelpIncludeBody => _s.templateHelpIncludeBody;

  static String get templateHelpExampleTitle => _s.templateHelpExampleTitle;

  // The wikilink suggester panel (#475), and the two book forms it offers
  // after `#`.
  static String wikilinkHeadingsIn(String named) =>
      _s.wikilinkHeadingsIn(named);
  static String wikilinkBlocksIn(String named) => _s.wikilinkBlocksIn(named);
  static String get wikilinkHeadingsEverywhere => _s.wikilinkHeadingsEverywhere;
  static String get wikilinkBlocksEverywhere => _s.wikilinkBlocksEverywhere;
  static String wikilinkPlacesIn(String named) => _s.wikilinkPlacesIn(named);
  static String get wikilinkThisNote => _s.wikilinkThisNote;
  static String wikilinkNoMatchHeading(String query) =>
      _s.wikilinkNoMatchHeading(query);
  static String wikilinkNoMatchBlock(String query) =>
      _s.wikilinkNoMatchBlock(query);
  static String wikilinkNoMatchNote(String query) =>
      _s.wikilinkNoMatchNote(query);
  static String wikilinkNoMatchFile(String query) =>
      _s.wikilinkNoMatchFile(query);
  static String get wikilinkNoHeading => _s.wikilinkNoHeading;
  static String get wikilinkNoBlock => _s.wikilinkNoBlock;
  static String get wikilinkNoHeadingAnywhere => _s.wikilinkNoHeadingAnywhere;
  static String get wikilinkNoBlockAnywhere => _s.wikilinkNoBlockAnywhere;
  static String get wikilinkNoNote => _s.wikilinkNoNote;
  static String wikilinkAlias(String alias) => _s.wikilinkAlias(alias);
  static String get wikilinkBookNote => _s.wikilinkBookNote;
  static String get wikilinkFooterMove => _s.wikilinkFooterMove;
  static String get wikilinkFooterOr => _s.wikilinkFooterOr;
  static String get wikilinkFooterInsert => _s.wikilinkFooterInsert;
  static String get wikilinkFooterClose => _s.wikilinkFooterClose;
  static String get suggesterPageHint => _s.suggesterPageHint;
  static String get suggesterChapterHint => _s.suggesterChapterHint;

  // What the template checker found, as the hint says it (T-TPL-09).
  static String get templateProblemUnclosedBraces =>
      _s.templateProblemUnclosedBraces;
  static String get templateProblemEmptyPlaceholder =>
      _s.templateProblemEmptyPlaceholder;
  static String templateProblemUnknownPlaceholder(String name) =>
      _s.templateProblemUnknownPlaceholder(name);
  static String templateProblemAskNoLabel(String name) =>
      _s.templateProblemAskNoLabel(name);
  static String templateProblemCounterNoName(String name) =>
      _s.templateProblemCounterNoName(name);
  static String templateProblemCursorFilters(String name) =>
      _s.templateProblemCursorFilters(name);
  static String get templateProblemUnclosedQuote =>
      _s.templateProblemUnclosedQuote;
  static String templateProblemUnknownDateToken(String token) =>
      _s.templateProblemUnknownDateToken(token);
  static String get templateProblemEmptyFilter => _s.templateProblemEmptyFilter;
  static String templateProblemDateMove(String filter, String formats) =>
      _s.templateProblemDateMove(filter, formats);
  static String templateProblemNotADateMove(String filter) =>
      _s.templateProblemNotADateMove(filter);
  static String templateProblemSnapUnit(
    String filter,
    String units,
    String unit,
  ) => _s.templateProblemSnapUnit(filter, units, unit);
  static String templateProblemPadWidth(String filter, String argument) =>
      _s.templateProblemPadWidth(filter, argument);
  static String templateProblemUnknownFilter(String name) =>
      _s.templateProblemUnknownFilter(name);

  // What the template checker says as a template is edited (T-TPL-09).
  static String templateHintDidYouMean(String fix) =>
      _s.templateHintDidYouMean(fix);
  static String get templateHintNoFix => _s.templateHintNoFix;
  static String get templateHintFixAction => _s.templateHintFixAction;
  static String get templateHintDismissAction => _s.templateHintDismissAction;
  static String templateProblems(int count) => _s.templateProblems(count);

  // What an {{include:…}} that could not be pasted leaves behind, beside
  // the placeholder it could not replace (T-TPL-06).
  static String includeMissing(String path) => _s.includeMissing(path);
  static String includeCycle(String path) => _s.includeCycle(path);
  static String includeTooDeep(String path) => _s.includeTooDeep(path);
  static String get frontmatterTitle => _s.frontmatterTitle;
  static String get frontmatterPanelTitle => _s.frontmatterPanelTitle;
  static String get frontmatterPanelSubtitle => _s.frontmatterPanelSubtitle;
  static String get frontmatterPanelInSourceTitle =>
      _s.frontmatterPanelInSourceTitle;
  static String get frontmatterPanelInSourceSubtitle =>
      _s.frontmatterPanelInSourceSubtitle;
  static String get convertHtmlOnPasteTitle => _s.convertHtmlOnPasteTitle;
  static String get convertHtmlOnPasteSubtitle => _s.convertHtmlOnPasteSubtitle;
  static String get smartTypographyTitle => _s.smartTypographyTitle;
  static String get smartTypographySubtitle => _s.smartTypographySubtitle;
  static String get frontmatterShowRaw => _s.frontmatterShowRaw;
  static String get frontmatterShowFields => _s.frontmatterShowFields;
  static String get frontmatterAddField => _s.frontmatterAddField;
  static String get frontmatterNewField => _s.frontmatterNewField;
  static String get frontmatterEditField => _s.frontmatterEditField;
  static String get frontmatterKeyLabel => _s.frontmatterKeyLabel;
  static String get frontmatterValueLabel => _s.frontmatterValueLabel;
  static String get frontmatterTypeLabel => _s.frontmatterTypeLabel;
  static String get frontmatterListHint => _s.frontmatterListHint;
  static String get frontmatterRemoveField => _s.frontmatterRemoveField;
  static String get frontmatterNoFields => _s.frontmatterNoFields;
  static String get frontmatterKeyUnavailable => _s.frontmatterKeyUnavailable;
  static String get frontmatterTypeText => _s.frontmatterTypeText;
  static String get frontmatterTypeNumber => _s.frontmatterTypeNumber;
  static String get frontmatterTypeDate => _s.frontmatterTypeDate;
  static String get frontmatterTypeBoolean => _s.frontmatterTypeBoolean;
  static String get frontmatterTypeList => _s.frontmatterTypeList;
  static String frontmatterInvalid(String reason) =>
      _s.frontmatterInvalid(reason);
  static String templateFrontmatterInvalid(String template, String reason) =>
      _s.templateFrontmatterInvalid(template, reason);
  static String get templatePickerTitle => _s.templatePickerTitle;
  static String templatePickerEmpty(String folder) =>
      _s.templatePickerEmpty(folder);
  static String get actionPin => _s.actionPin;
  static String get actionUnpin => _s.actionUnpin;
  static String get pinToWidget => _s.pinToWidget;
  static String get pinnedForWidget => _s.pinnedForWidget;
  static String get pinWidgetUnavailable => _s.pinWidgetUnavailable;
  static String get widgetOffTodo => _s.widgetOffTodo;
  static String get widgetOffStudy => _s.widgetOffStudy;
  static String get widgetOffWidgets => _s.widgetOffWidgets;
  static String get widgetOpenFeatures => _s.widgetOpenFeatures;

  /// Handing a note's file to the OS (issue #76).
  static String get openInFileManager => _s.openInFileManager;
  static String get openInDefaultApp => _s.openInDefaultApp;
  static String get newTab => _s.newTab;
  static String get launcherRecent => _s.launcherRecent;
  static String get openNotesTooltip => _s.openNotesTooltip;
  static String get closeTabTooltip => _s.closeTabTooltip;
  static String get openInNewTab => _s.openInNewTab;
  static String get splitRight => _s.splitRight;
  static String get splitDown => _s.splitDown;
  static String get moveToOtherPane => _s.moveToOtherPane;
  static String get openBeside => _s.openBeside;
  static String get actionOpen => _s.actionOpen;
  static String get revealInTree => _s.revealInTree;
  static String get closeAllNotes => _s.closeAllNotes;
  static String get tabCloseOthers => _s.tabCloseOthers;
  static String get tabCloseToRight => _s.tabCloseToRight;
  static String get copyPathAction => _s.copyPathAction;
  static String get copyAsWikilinkAction => _s.copyAsWikilinkAction;
  static String get sidePanelTooltip => _s.sidePanelTooltip;
  static String get historyAllVersions => _s.historyAllVersions;
  static String get commandPaletteTitle => _s.commandPaletteTitle;
  static String get goToNoteTitle => _s.goToNoteTitle;
  static String get paletteGroupNote => _s.paletteGroupNote;
  static String get paletteGroupEditor => _s.paletteGroupEditor;
  static String get paletteGroupView => _s.paletteGroupView;
  static String get paletteGroupLibrary => _s.paletteGroupLibrary;
  static String get paletteGroupGoTo => _s.paletteGroupGoTo;
  static String get appMenuTooltip => _s.appMenuTooltip;
  static String get appMenuHelp => _s.appMenuHelp;
  static String get macMenuWindow => _s.macMenuWindow;
  static String get paletteGroupJournal => _s.paletteGroupJournal;
  static String get journalToday => _s.journalToday;
  static String get journalPrevious => _s.journalPrevious;
  static String get journalNext => _s.journalNext;
  static String get commandNeedJournalEntry => _s.commandNeedJournalEntry;
  static String journalCreateAsk(String day) => _s.journalCreateAsk(day);
  static String journalTemplateMissing(String path) =>
      _s.journalTemplateMissing(path);
  static String get journalIntro => _s.journalIntro;
  static String get journalFolderTitle => _s.journalFolderTitle;
  static String get journalFolderSubtitle => _s.journalFolderSubtitle;
  static String get journalEntryNameTitle => _s.journalEntryNameTitle;
  static String get journalEntryNameSubtitle => _s.journalEntryNameSubtitle;
  static String journalEntryNamePreview(String path) =>
      _s.journalEntryNamePreview(path);
  static String get journalEntryNameInvalid => _s.journalEntryNameInvalid;
  static String get journalTemplateTitle => _s.journalTemplateTitle;
  static String get journalTemplateSubtitle => _s.journalTemplateSubtitle;
  static String get journalTemplateNone => _s.journalTemplateNone;
  static String get journalDayStartTitle => _s.journalDayStartTitle;
  static String get journalDayStartSubtitle => _s.journalDayStartSubtitle;
  static String get journalRecent => _s.journalRecent;
  static String journalStreak(int days) => _s.journalStreak(days);
  static String get journalOnThisDay => _s.journalOnThisDay;
  static String get journalWeeklyReview => _s.journalWeeklyReview;
  static String get journalTasksDone => _s.journalTasksDone;
  static String get journalWeekEmpty => _s.journalWeekEmpty;
  static String get journalNoEntry => _s.journalNoEntry;
  static String get journalOpenEntry => _s.journalOpenEntry;
  static String get journalNewEntry => _s.journalNewEntry;
  static String get journalShowCalendar => _s.journalShowCalendar;
  static String get journalFabToday => _s.journalFabToday;
  static String journalDueOn(String day) => _s.journalDueOn(day);
  static String get journalEvents => _s.journalEvents;
  static String get journalDayEntry => _s.journalDayEntry;
  static String get journalDayTasks => _s.journalDayTasks;
  static String journalWeek(int week) => _s.journalWeek(week);
  static String get commandsTitle => _s.commandsTitle;
  static String get commandsIntro => _s.commandsIntro;
  static String get commandsKeysNote => _s.commandsKeysNote;
  static String get commandsOpenShortcuts => _s.commandsOpenShortcuts;
  static String get commandsChangeKeyTooltip => _s.commandsChangeKeyTooltip;
  static String get commandsSubtitle => _s.commandsSubtitle;
  static String get keyboardShortcutsSubtitle => _s.keyboardShortcutsSubtitle;
  static String get commandNeedNone => _s.commandNeedNone;
  static String get commandNeedOpenNote => _s.commandNeedOpenNote;
  static String get commandNeedTextNote => _s.commandNeedTextNote;
  static String get commandNeedProseNote => _s.commandNeedProseNote;
  static String get commandNeedWideWindow => _s.commandNeedWideWindow;
  static String get commandNeedDesktop => _s.commandNeedDesktop;
  static String get commandNeedNotInZen => _s.commandNeedNotInZen;
  static String get commandNeedZenRoom => _s.commandNeedZenRoom;
  static String get commandNeedPreview => _s.commandNeedPreview;
  static String get commandNeedTwoEditors => _s.commandNeedTwoEditors;
  static String get searchBoxLabel => _s.searchBoxLabel;
  static String get searchCloseTooltip => _s.searchCloseTooltip;
  static String get paletteAll => _s.paletteAll;
  static String get paletteShowAllBeside => _s.paletteShowAllBeside;
  static String get paletteShowAll => _s.paletteShowAll;
  static String paletteNewNote(String text) => _s.paletteNewNote(text);
  static String get paletteFilterFooter => _s.paletteFilterFooter;
  static String get paletteHint => _s.paletteHint;
  static String get paletteNoResults => _s.paletteNoResults;
  static String get paletteCommands => _s.paletteCommands;
  static String get paletteNotes => _s.paletteNotes;
  static String get paletteFooter => _s.paletteFooter;
  static String get paletteFooterTouch => _s.paletteFooterTouch;
  static String get palettePinned => _s.palettePinned;
  static String get palettePin => _s.palettePin;
  static String get paletteUnpin => _s.paletteUnpin;
  static String get palettePinFooter => _s.palettePinFooter;
  static String get spellCheckScanning => _s.spellCheckScanning;
  static String get spellCheckAgain => _s.spellCheckAgain;
  static String spellCheckCapped(int count) => _s.spellCheckCapped(count);
  static String get dropHint => _s.dropHint;
  static String get dropNothing => _s.dropNothing;
  static String get importFolderAction => _s.importFolderAction;
  static String get notionImportTitle => _s.notionImportTitle;
  static String get notionImportFailed => _s.notionImportFailed;
  static String get icsImportTitle => _s.icsImportTitle;
  static String get icsExportTitle => _s.icsExportTitle;
  static String icsImported(int count) => _s.icsImported(count);
  static String icsDuplicates(int count) => _s.icsDuplicates(count);
  static String icsExpanded(int events, int lines) =>
      _s.icsExpanded(events, lines);
  static String icsUnsupported(int count) => _s.icsUnsupported(count);
  static String icsSkipped(int count) => _s.icsSkipped(count);
  static String get icsImportFailed => _s.icsImportFailed;
  static String icsExported(int count) => _s.icsExported(count);
  static String get icsExportAll => _s.icsExportAll;
  static String get icsExportRange => _s.icsExportRange;
  static String get icsExportQuestion => _s.icsExportQuestion;
  static String dropRejected(String names) => _s.dropRejected(names);
  static String importFolderTitle(String name) => _s.importFolderTitle(name);
  static String importFolderBody(int count) => _s.importFolderBody(count);
  static String importFolderDone(String folder) => _s.importFolderDone(folder);
  static String importFolderEmpty(String name) => _s.importFolderEmpty(name);
  static String get importFolderSettingsTitle => _s.importFolderSettingsTitle;
  static String importFolderBodyPages(int notes, int pages) =>
      _s.importFolderBodyPages(notes, pages);
  static String get importFolderTooLarge => _s.importFolderTooLarge;
  static String get importFolderFailed => _s.importFolderFailed;
  static String get importFolderReading => _s.importFolderReading;
  static String importFolderSkipped(String folder, int count) =>
      _s.importFolderSkipped(folder, count);
  static String get epubConvertCommand => _s.epubConvertCommand;
  static String get epubConvertSettingsTitle => _s.epubConvertSettingsTitle;
  static String get epubConvertReading => _s.epubConvertReading;
  static String get convertPerChapter => _s.convertPerChapter;
  static String convertPerChapterDetail(int notes, int folders) =>
      _s.convertPerChapterDetail(notes, folders);
  static String get convertOneNote => _s.convertOneNote;
  static String get convertOneNoteDetail => _s.convertOneNoteDetail;
  static String get convertInto => _s.convertInto;
  static String get convertTargetNote => _s.convertTargetNote;
  static String get convertStart => _s.convertStart;
  static String convertProgress(int done, int total) =>
      _s.convertProgress(done, total);
  static String convertDone(String made, int notes, int pictures) =>
      _s.convertDone(made, notes, pictures);
  static String get epubConvertProtected => _s.epubConvertProtected;
  static String epubConvertNotABook(String name) =>
      _s.epubConvertNotABook(name);
  static String get epubConvertTooLarge => _s.epubConvertTooLarge;
  static String get addBookToLibrary => _s.addBookToLibrary;
  static String addBookFailed(String name) => _s.addBookFailed(name);
  static String get convertChapterName => _s.convertChapterName;
  static String get convertOpening => _s.convertOpening;
  static String get convertContents => _s.convertContents;
  static String get epubConvertPickTitle => _s.epubConvertPickTitle;
  static String get htmlConvertCommand => _s.htmlConvertCommand;
  static String get htmlConvertSettingsTitle => _s.htmlConvertSettingsTitle;
  static String get htmlConvertPickTitle => _s.htmlConvertPickTitle;
  static String get htmlConvertReading => _s.htmlConvertReading;
  static String htmlConvertMany(int count) => _s.htmlConvertMany(count);
  static String htmlConvertUnreadable(String name) =>
      _s.htmlConvertUnreadable(name);
  static String get htmlConvertTooLarge => _s.htmlConvertTooLarge;
  static String get htmlConvertCharset => _s.htmlConvertCharset;
  static String get htmlDropTitle => _s.htmlDropTitle;
  static String get htmlDropConvertDetail => _s.htmlDropConvertDetail;
  static String get htmlDropAttach => _s.htmlDropAttach;
  static String get htmlDropAttachDetail => _s.htmlDropAttachDetail;
  static String get htmlDropBoth => _s.htmlDropBoth;
  static String get htmlDropBothDetail => _s.htmlDropBothDetail;
  static String get htmlDropNeedsNote => _s.htmlDropNeedsNote;
  static String get openFileTitle => _s.openFileTitle;
  static String get outsideFileNote => _s.outsideFileNote;
  static String get typewriterOn => _s.typewriterOn;
  static String get typewriterOff => _s.typewriterOff;
  static String get typewriterTitle => _s.typewriterTitle;
  static String get formatNoteTitle => _s.formatNoteTitle;
  static String get formatNoteDone => _s.formatNoteDone;
  static String get lintFixAll => _s.lintFixAll;
  static String get lintTooLong => _s.lintTooLong;
  static String get formatNoteAlreadyTidy => _s.formatNoteAlreadyTidy;
  static String get exportTitle => _s.exportTitle;
  static String get exportDestinationOutside => _s.exportDestinationOutside;
  static String get exportDestinationOutsideDetail =>
      _s.exportDestinationOutsideDetail;
  static String get exportDestinationLibrary => _s.exportDestinationLibrary;
  static String get exportDestinationLibraryDetail =>
      _s.exportDestinationLibraryDetail;
  static String exportDestinationWhat(String format, String name) =>
      _s.exportDestinationWhat(format, name);

  // Settings: export (#1285).
  static String get settingsSectionExport => _s.settingsSectionExport;
  static String get pdfPaperTitle => _s.pdfPaperTitle;
  static String get pdfPaperSubtitle => _s.pdfPaperSubtitle;

  /// A paper's name and its sides, in its own units and the language's
  /// decimal separator: `A4 · 210 × 297 mm`, `Letter · 8.5 × 11 in`.
  static String paperSizeName(PaperSize size) {
    String number(double value) {
      // To a tenth first: Legal's 355.6 mm is 13.9999… inches.
      final tenths = (value * 10).round() / 10;
      final text = tenths == tenths.roundToDouble()
          ? tenths.toStringAsFixed(0)
          : tenths.toStringAsFixed(1);
      return text.replaceAll('.', _s.decimalSeparator);
    }

    final name = switch (size) {
      PaperSize.letter => 'Letter',
      PaperSize.legal => 'Legal',
      PaperSize.tabloid => 'Tabloid',
      _ => size.name.toUpperCase(),
    };
    final unit = size.inches ? 25.4 : 1.0;
    return '$name · ${number(size.widthMm / unit)} × '
        '${number(size.heightMm / unit)} ${size.inches ? 'in' : 'mm'}';
  }

  static String get exportFormatMarkdown => _s.exportFormatMarkdown;
  static String get exportFormatHtml => _s.exportFormatHtml;
  static String get exportSelectionName => _s.exportSelectionName;
  static String get exportLibraryTitle => _s.exportLibraryTitle;
  static String get exportNoteTitle => _s.exportNoteTitle;
  static String get exportNoteOpenOne => _s.exportNoteOpenOne;
  static String get exportFormatPdf => _s.exportFormatPdf;
  static String get exportFormatEpub => _s.exportFormatEpub;
  static String get exportEpubNoMetadataTitle => _s.exportEpubNoMetadataTitle;
  static String get exportEpubNoIndex => _s.exportEpubNoIndex;
  static String get exportEpubNoFrontmatter => _s.exportEpubNoFrontmatter;
  static String get exportAnyway => _s.exportAnyway;
  static String get exportPdfNoEngineTitle => _s.exportPdfNoEngineTitle;
  static String exportPdfEngineFailed(Object reason) =>
      _s.exportPdfEngineFailed(reason);
  static String get exportPdfNoEngine => _s.exportPdfNoEngine;
  static String get exportPdfPicture => _s.exportPdfPicture;
  static String exportDone(String place) => _s.exportDone(place);
  static String exportFailed(Object error) => _s.exportFailed(error);
  static String get tidyOnCloseTitle => _s.tidyOnCloseTitle;
  static String get tidyOnCloseSubtitle => _s.tidyOnCloseSubtitle;
  static String get lintRulesTitle => _s.lintRulesTitle;
  static String get lintRulesSubtitle => _s.lintRulesSubtitle;
  static String get lintRulesReset => _s.lintRulesReset;
  static String lintRulesValue(int on, int all) => _s.lintRulesValue(on, all);
  static String get lintRuleTightLists => _s.lintRuleTightLists;
  static String get lintRuleTaskMarker => _s.lintRuleTaskMarker;
  static String get lintRuleListSpacing => _s.lintRuleListSpacing;
  static String get lintRuleClosingFence => _s.lintRuleClosingFence;
  static String get lintRuleFenceLanguage => _s.lintRuleFenceLanguage;
  static String get lintRuleJoinWrappedItems => _s.lintRuleJoinWrappedItems;
  static String get lintRuleJoinParagraphLines => _s.lintRuleJoinParagraphLines;
  static String get lintRuleSplitParagraphLines =>
      _s.lintRuleSplitParagraphLines;
  static String get lintRuleHardBreaksAsParagraphs =>
      _s.lintRuleHardBreaksAsParagraphs;
  static String get typewriterSubtitle => _s.typewriterSubtitle;
  static String get zenMode => _s.zenMode;
  static String get zoomIn => _s.zoomIn;
  static String get zoomOut => _s.zoomOut;
  static String get zoomReset => _s.zoomReset;
  static String get zenModeEnter => _s.zenModeEnter;
  static String get zenModeLeave => _s.zenModeLeave;
  static String get keySpace => _s.keySpace;
  static String get keyEnter => _s.keyEnter;
  static String get keyTab => _s.keyTab;
  static String get keyEscape => _s.keyEscape;
  static String get keyBackspace => _s.keyBackspace;
  static String get keyDelete => _s.keyDelete;
  static String get keyArrowUp => _s.keyArrowUp;
  static String get keyArrowDown => _s.keyArrowDown;
  static String get keyArrowLeft => _s.keyArrowLeft;
  static String get keyArrowRight => _s.keyArrowRight;
  static String get keyHome => _s.keyHome;
  static String get keyEnd => _s.keyEnd;
  static String get keyPageUp => _s.keyPageUp;
  static String get keyPageDown => _s.keyPageDown;
  static String get keyInsert => _s.keyInsert;
  static String get shortcutNone => _s.shortcutNone;
  static String get shortcutRestoreDefaults => _s.shortcutRestoreDefaults;
  static String get shortcutRestoreDefaultsConfirm =>
      _s.shortcutRestoreDefaultsConfirm;
  static String get shortcutRevert => _s.shortcutRevert;
  static String get shortcutClear => _s.shortcutClear;
  static String get shortcutCapturePrompt => _s.shortcutCapturePrompt;
  static String get shortcutCaptureNeedsModifier =>
      _s.shortcutCaptureNeedsModifier;
  static String get shortcutMove => _s.shortcutMove;
  static String get shortcutUseAnyway => _s.shortcutUseAnyway;
  static String get shortcutUndo => _s.shortcutUndo;
  static String get shortcutRedo => _s.shortcutRedo;
  static String shortcutCaptureTitle(String command) =>
      _s.shortcutCaptureTitle(command);
  static String shortcutConflict(String keys, String other) =>
      _s.shortcutConflict(keys, other);
  static String shortcutTakesEditorKey(String keys, String what) =>
      _s.shortcutTakesEditorKey(keys, what);
  static String shortcutCursorTakesEditorKey(String keys, String what) =>
      _s.shortcutCursorTakesEditorKey(keys, what);
  static String get openFileMissing => _s.openFileMissing;
  static String get openFileFailed => _s.openFileFailed;
  static String get attachmentUnreadable => _s.attachmentUnreadable;
  static String get attachmentMissing => _s.attachmentMissing;
  static String get attachmentOpenFailed => _s.attachmentOpenFailed;
  static String get pictureEditAction => _s.pictureEditAction;
  static String get pictureRotateLeft => _s.pictureRotateLeft;
  static String get pictureRotateRight => _s.pictureRotateRight;
  static String get pictureSaveCopy => _s.pictureSaveCopy;
  static String get pictureReplace => _s.pictureReplace;
  static String pictureSaved(String name) => _s.pictureSaved(name);
  static String get pictureReplaced => _s.pictureReplaced;
  static String get pictureEditFailed => _s.pictureEditFailed;
  static String get copyPlaceLink => _s.copyPlaceLink;
  static String get placeLinkCopied => _s.placeLinkCopied;
  static String pdfPageLabel(String name, int page) =>
      _s.pdfPageLabel(name, page);
  static String get annotationsFolderTitle => _s.annotationsFolderTitle;
  static String get annotationsFolderSubtitle => _s.annotationsFolderSubtitle;
  static String get captureFolderTitle => _s.captureFolderTitle;
  static String get captureFolderSubtitle => _s.captureFolderSubtitle;

  // Settings: export folder (#1286).
  static String get exportOpensInTitle => _s.exportOpensInTitle;
  static String get exportOpensInSubtitle => _s.exportOpensInSubtitle;

  /// Where an export's save dialog opens, as the row and its choices say it.
  static String exportFolderName(ExportFolder folder) => switch (folder) {
    ExportFolder.system => _s.exportOpensInSystem,
    ExportFolder.library => _s.exportOpensInLibrary,
  };
  static String get annotationNoteSuffix => _s.annotationNoteSuffix;
  static String get annotateAction => _s.annotateAction;
  static String get annotationCommentHint => _s.annotationCommentHint;
  static String get annotationSaved => _s.annotationSaved;
  static String get annotationOpenNote => _s.annotationOpenNote;
  static String get annotationFailed => _s.annotationFailed;
  static String get incognitoRead => _s.incognitoRead;
  static String get incognitoStop => _s.incognitoStop;
  static String get incognitoOn => _s.incognitoOn;
  static String get incognitoTurnOff => _s.incognitoTurnOff;
  static String get incognitoAsk => _s.incognitoAsk;
  static String get incognitoGoBack => _s.incognitoGoBack;
  static String get incognitoGoOn => _s.incognitoGoOn;
  static String get bookmarks => _s.bookmarks;
  static String get bookmark => _s.bookmark;
  static String get bookmarkAdd => _s.bookmarkAdd;
  static String get bookmarkRemove => _s.bookmarkRemove;
  static String get bookmarkRemoved => _s.bookmarkRemoved;
  static String get bookmarkFailed => _s.bookmarkFailed;
  static String get bookmarkNeedsLibrary => _s.bookmarkNeedsLibrary;
  static String get bookmarksFilter => _s.bookmarksFilter;
  static String get bookmarksEmpty => _s.bookmarksEmpty;
  static String get bookmarkRename => _s.bookmarkRename;
  static String get movedToTrash => _s.movedToTrash;
  static String get movedMessage => _s.movedMessage;
  static String treeMarkedCount(int count) => _s.treeMarkedCount(count);
  static String get holidaysTitle => _s.holidaysTitle;
  static String get holidaysShownTitle => _s.holidaysShownTitle;
  static String get holidaysShownSubtitle => _s.holidaysShownSubtitle;
  static String get holidaysMotionTitle => _s.holidaysMotionTitle;
  static String get holidaysMotionSubtitle => _s.holidaysMotionSubtitle;
  static String get holidaysDaysTitle => _s.holidaysDaysTitle;
  static String get holidaysDaysSubtitle => _s.holidaysDaysSubtitle;
  static String holidaysDaysValue(int on, int all) =>
      _s.holidaysDaysValue(on, all);
  static String get holidaysForEveryone => _s.holidaysForEveryone;
  static String get holidaysForLanguage => _s.holidaysForLanguage;
  static String get holidaysOthers => _s.holidaysOthers;
  static String holidayName(Holiday holiday) => _s.holidayName(holiday);
  static String get treeBoxesTitle => _s.treeBoxesTitle;
  static String get treeBoxesSubtitle => _s.treeBoxesSubtitle;
  static String get selectRowAction => _s.selectRowAction;
  static String get selectAllInFolderAction => _s.selectAllInFolderAction;
  static String get deselectInFolderAction => _s.deselectInFolderAction;
  static String get selectionCloseTooltip => _s.selectionCloseTooltip;
  static String get deletedMessage => _s.deletedMessage;
  static String deleteForeverConfirm(String name) =>
      _s.deleteForeverConfirm(name);

  static String deleteNotesToo(int count) => _s.deleteNotesToo(count);

  static String get deleteFileOnly => _s.deleteFileOnly;
  static String get chooseDestination => _s.chooseDestination;
  static String get libraryRoot => _s.libraryRoot;
  static String moveTitle(String name) => _s.moveTitle(name);
  static String headingLevelLabel(int level) => _s.headingLevelLabel(level);

  // Quick note tab and picker.
  static String get quickNoteEmpty => _s.quickNoteEmpty;
  static String get quickNoteChooseAction => _s.quickNoteChooseAction;
  static String get quickNoteCreateAction => _s.quickNoteCreateAction;
  static String get quickNoteNewTitle => _s.quickNoteNewTitle;
  static String get quickNotePickerTitle => _s.quickNotePickerTitle;

  // Folder picker (T-TK-07).
  static String get folderPickerNewFolder => _s.folderPickerNewFolder;
  static String get folderPickerEmpty => _s.folderPickerEmpty;
  static String get folderPickerFilter => _s.folderPickerFilter;
  static String get listFolderTitle => _s.listFolderTitle;
  static String get attachmentsFolderTitle => _s.attachmentsFolderTitle;

  // Trash (M1).
  static String get trashEmpty => _s.trashEmpty;
  static String get trashFilterHint => _s.trashFilterHint;
  static String get trashNoMatches => _s.trashNoMatches;
  static String get trashEmptyAction => _s.trashEmptyAction;
  static String get trashEmptyConfirm => _s.trashEmptyConfirm;
  static String trashDeleteConfirm(String name) => _s.trashDeleteConfirm(name);
  static String get trashDeletePermanently => _s.trashDeletePermanently;
  static String get trashActionFailed => _s.trashActionFailed;
  static String get trashEmptyFailed => _s.trashEmptyFailed;

  // The open/create library screen.
  static String get openLibraryIntro => _s.openLibraryIntro;
  static String get openLibraryExisting => _s.openLibraryExisting;
  static String get openLibraryCreate => _s.openLibraryCreate;
  static String get openLibraryCreateTitle => _s.openLibraryCreateTitle;
  static String get openLibraryFolderName => _s.openLibraryFolderName;
  static String get openLibraryChooseFolder => _s.openLibraryChooseFolder;
  static String get openLibraryNoneInDocuments => _s.openLibraryNoneInDocuments;
  static String get openLibraryChooseParent => _s.openLibraryChooseParent;
  static String get openLibraryUnsupported => _s.openLibraryUnsupported;

  /// The first index's counter, e.g. "412 of 10000 notes".
  static String indexingCount(int done, int total) =>
      _s.indexingCount(done, total);
  static String get indexingTitle => _s.indexingTitle;
  static String get indexingPartial => _s.indexingPartial;

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  static String get knownLibrariesTitle => _s.knownLibrariesTitle;
  static String get libraryUnreachable => _s.libraryUnreachable;
  static String get libraryOpenedToday => _s.libraryOpenedToday;
  static String get libraryOpenedYesterday => _s.libraryOpenedYesterday;
  static String libraryOpenedDaysAgo(int days) => _s.libraryOpenedDaysAgo(days);
  static String libraryOpenedOn(DateTime when) => _s.libraryOpenedOn(when);

  static String get libraryOpenNow => _s.libraryOpenNow;
  static String get switchLibraryTitle => _s.switchLibraryTitle;
  static String get libraryForget => _s.libraryForget;
  static String libraryForgetTitle(String name) => _s.libraryForgetTitle(name);
  static String get libraryForgetExplained => _s.libraryForgetExplained;
  static String get libraryForgetOpenExplained => _s.libraryForgetOpenExplained;

  // Android storage access.
  static String get storageAccessAction => _s.storageAccessAction;
  static String get storageAccessNeeded => _s.storageAccessNeeded;
  static String get storageAccessExplained => _s.storageAccessExplained;
  static String folderAccessDenied(Object error) =>
      _s.folderAccessDenied(error);
  static String folderPickFailed(Object error) => _s.folderPickFailed(error);

  // Settings screen rows and messages.
  static String get libraryPathTitle => _s.libraryPathTitle;
  static String get reindexTitle => _s.reindexTitle;
  static String get reindexDone => _s.reindexDone;
  static String get rebuildIndexTitle => _s.rebuildIndexTitle;
  static String get reindexFailed => _s.reindexFailed;
  static String get closeLibraryTitle => _s.closeLibraryTitle;
  static String get exportLogTitle => _s.exportLogTitle;
  static String get exportLogSubtitle => _s.exportLogSubtitle;
  static String get exportLogEmpty => _s.exportLogEmpty;
  static String get quickNoteUnset => _s.quickNoteUnset;
  static String exportLogDone(Object target) => _s.exportLogDone(target);
  static String exportLogFailed(Object error) => _s.exportLogFailed(error);

  // Replace results (T-M3-10).
  static String replaceNoMatch(String term) => _s.replaceNoMatch(term);
  static String replaceDone(int occurrences, String term, int notes) =>
      _s.replaceDone(occurrences, term, notes);
  static String replaceSkipped(int skipped) => _s.replaceSkipped(skipped);
  static String replacePreviewEmpty(String term, String? only) =>
      _s.replacePreviewEmpty(term, only);
  static String get replaceScopeWholeLibrary => _s.replaceScopeWholeLibrary;
  static String replaceScopeNote(String note) => _s.replaceScopeNote(note);
  static String replaceScopeNotes(int count) => _s.replaceScopeNotes(count);
  static String replaceWriteFailed(int count) => _s.replaceWriteFailed(count);

  // About (issue #80): the app's version and its changelog.
  static String get versionTitle => _s.versionTitle;
  static String get changelogTitle => _s.changelogTitle;
  static String get changelogEmpty => _s.changelogEmpty;
  static String get changelogProjectsNotice => _s.changelogProjectsNotice;
  static String changelogWhatsNew(String version) =>
      _s.changelogWhatsNew(version);

  // Note history (issues #13, #55, #67).
  static String get noteHistoryTitle => _s.noteHistoryTitle;
  static String get noteMenuTooltip => _s.noteMenuTooltip;
  static String get historyCurrentVersion => _s.historyCurrentVersion;
  static String get historyCurrentSubtitle => _s.historyCurrentSubtitle;
  static String get historyToday => _s.historyToday;
  static String get historyYesterday => _s.historyYesterday;
  static String get historyReasonSession => _s.historyReasonSession;
  static String get historyReasonInterval => _s.historyReasonInterval;
  static String get historyReasonRestore => _s.historyReasonRestore;
  static String get historyReasonSync => _s.historyReasonSync;
  static String get historyReasonReplace => _s.historyReasonReplace;
  static String get historyReasonExternal => _s.historyReasonExternal;
  static String get historyReasonUnknown => _s.historyReasonUnknown;
  static String get historySyncBase => _s.historySyncBase;
  static String get historyEmpty => _s.historyEmpty;
  static String historyKept(int kept, int limit) => _s.historyKept(kept, limit);
  static String get historyBaseKept => _s.historyBaseKept;
  static String get historyOff => _s.historyOff;
  static String get historyKeepAction => _s.historyKeepAction;
  static String get historyKeepTitle => _s.historyKeepTitle;
  static String historyKeptDone(String name) => _s.historyKeptDone(name);
  static String get historyReasonKept => _s.historyReasonKept;
  static String get historyKeptRelease => _s.historyKeptRelease;
  static String get historyCompareTooltip => _s.historyCompareTooltip;
  static String get historyCompareAction => _s.historyCompareAction;
  static String get historyComparePick => _s.historyComparePick;
  static String get historyCompareVersionsSubtitle =>
      _s.historyCompareVersionsSubtitle;
  static String get historyLoadFailed => _s.historyLoadFailed;
  static String get historyCompareSubtitle => _s.historyCompareSubtitle;
  static String get historyTabChanges => _s.historyTabChanges;
  static String get historyTabVersion => _s.historyTabVersion;
  static String get historyNoChanges => _s.historyNoChanges;
  static String get historyRestoreAction => _s.historyRestoreAction;
  static String historyRestoreConfirmTitle(String when) =>
      _s.historyRestoreConfirmTitle(when);
  static String get historyRestoreConfirmBody => _s.historyRestoreConfirmBody;
  static String get historyRestoreConfirm => _s.historyRestoreConfirm;
  static String historyRestored(String when) => _s.historyRestored(when);
  static String get historyRestoreFailed => _s.historyRestoreFailed;
  static String get actionUndo => _s.actionUndo;
  static String diffLineRange(int start, int end) =>
      _s.diffLineRange(start, end);
  static String diffLineSingle(int line) => _s.diffLineSingle(line);
  static String diffUnchanged(int count) => _s.diffUnchanged(count);
  static String get historyTakeHunk => _s.historyTakeHunk;
  static String historyRestoreSelectedAction(int count) =>
      _s.historyRestoreSelectedAction(count);
  static String get historyRestoreSelectedConfirmBody =>
      _s.historyRestoreSelectedConfirmBody;
  static String get historyNoteChangedReloaded => _s.historyNoteChangedReloaded;
  static String get historyVersionsTitle => _s.historyVersionsTitle;
  static String get historyVersionsSubtitle => _s.historyVersionsSubtitle;
  static String historyVersionsValue(int count) =>
      _s.historyVersionsValue(count);
  static String get historyIntervalTitle => _s.historyIntervalTitle;
  static String get historyIntervalSubtitle => _s.historyIntervalSubtitle;
  static String get historyIntervalOff => _s.historyIntervalOff;
  static String historyIntervalValue(int minutes) =>
      _s.historyIntervalValue(minutes);

  // Transcription: the settings section and the models page.
  static String get settingsSectionTranscription =>
      _s.settingsSectionTranscription;
  static String get transcriptionModelTitle => _s.transcriptionModelTitle;
  static String get transcriptionModelNone => _s.transcriptionModelNone;
  static String get transcriptionLanguageTitle => _s.transcriptionLanguageTitle;
  static String get transcriptionLanguageSubtitle =>
      _s.transcriptionLanguageSubtitle;
  static String transcriptionLanguageApp(String language) =>
      _s.transcriptionLanguageApp(language);
  static String get transcriptionLanguageDetect =>
      _s.transcriptionLanguageDetect;
  static String get transcriptionModelsTitle => _s.transcriptionModelsTitle;
  static String transcriptionModelsUsed(String size) =>
      _s.transcriptionModelsUsed(size);
  static String get transcriptionModelsInstalled =>
      _s.transcriptionModelsInstalled;
  static String get transcriptionModelsDownloading =>
      _s.transcriptionModelsDownloading;
  static String get transcriptionModelsAvailable =>
      _s.transcriptionModelsAvailable;
  static String get transcriptionModelsFooter => _s.transcriptionModelsFooter;
  static String get transcriptionModelDefault => _s.transcriptionModelDefault;
  static String get transcriptionModelSlow => _s.transcriptionModelSlow;
  static String transcriptionModelDeleteTitle(String model) =>
      _s.transcriptionModelDeleteTitle(model);
  static String transcriptionModelDeleteBody(String size) =>
      _s.transcriptionModelDeleteBody(size);
  static String get downloadFailed => _s.downloadFailed;
  static String get actionRetry => _s.actionRetry;
  static String get downloadRetrying => _s.downloadRetrying;
  static String downloadPaused(String progress) => _s.downloadPaused(progress);
  static String get actionResume => _s.actionResume;
  static String get audioTranscribe => _s.audioTranscribe;
  static String get audioTrim => _s.audioTrim;
  static String get audioTrimWavOnly => _s.audioTrimWavOnly;
  static String get audioTrimFailed => _s.audioTrimFailed;
  static String get audioTrimReplaced => _s.audioTrimReplaced;
  static String get audioTranscriptNote => _s.audioTranscriptNote;
  static String audioTranscriptNoteExists(String name) =>
      _s.audioTranscriptNoteExists(name);
  static String get audioTranscriptNoteFailed => _s.audioTranscriptNoteFailed;
  static String get audioTranscribeUnsupported => _s.audioTranscribeUnsupported;
  static String get transcriptionQueued => _s.transcriptionQueued;
  static String get transcriptionPreparing => _s.transcriptionPreparing;
  static String transcriptionRunning(int percent) =>
      _s.transcriptionRunning(percent);
  static String transcriptionWaitingForModel(String model, int percent) =>
      _s.transcriptionWaitingForModel(model, percent);
  static String get transcriptionSaved => _s.transcriptionSaved;
  static String get transcriptionNoSpeech => _s.transcriptionNoSpeech;
  static String get transcriptionFailed => _s.transcriptionFailed;
  static String get transcriptionPickModelTitle =>
      _s.transcriptionPickModelTitle;
  static String get transcriptionPickModelBody => _s.transcriptionPickModelBody;
  static String get transcriptionPickModelAction =>
      _s.transcriptionPickModelAction;
  static String get transcriptionModelRecommended =>
      _s.transcriptionModelRecommended;
  static String get transcriptionExistingTitle => _s.transcriptionExistingTitle;
  static String get transcriptionExistingBody => _s.transcriptionExistingBody;
  static String get transcriptionAppend => _s.transcriptionAppend;
  static String get transcriptionReplace => _s.transcriptionReplace;

  /// Whisper's own model names, the same in every language.
  static String transcriptionModelName(TranscriptionModel model) =>
      switch (model.id) {
        'tiny' => 'Tiny',
        'base' => 'Base',
        'small' => 'Small',
        'medium' => 'Medium',
        'large-v3' => 'Large v3',
        final id => id,
      };

  /// What choosing [model] trades: speed against accuracy and memory.
  static String transcriptionModelHint(TranscriptionModel model) =>
      switch (model.id) {
        'tiny' => _s.transcriptionModelHintTiny,
        'base' => _s.transcriptionModelHintBase,
        'small' => _s.transcriptionModelHintSmall,
        'medium' => _s.transcriptionModelHintMedium,
        _ => _s.transcriptionModelHintLarge,
      };

  /// A file size: whole megabytes below a gigabyte, gigabytes with one
  /// decimal (in the language's separator) above. Binary units, as the
  /// model downloads are published.
  static String byteSize(int bytes) {
    const mb = 1024 * 1024;
    const gb = 1024 * mb;
    if (bytes < gb) return '${(bytes / mb).round()} MB';
    final value = (bytes / gb).toStringAsFixed(1);
    return '${value.replaceAll('.', _s.decimalSeparator)} GB';
  }

  static String get settingsSectionSync => _s.settingsSectionSync;
  static String get syncNotConfigured => _s.syncNotConfigured;
  static String get syncNeverSynced => _s.syncNeverSynced;
  static String syncLastSynced(String when) => _s.syncLastSynced(when);
  static String get syncRunning => _s.syncRunning;
  static String syncScreenSubtitle(String library) =>
      _s.syncScreenSubtitle(library);
  static String get syncUrlLabel => _s.syncUrlLabel;
  static String get syncUrlRequired => _s.syncUrlRequired;
  static String get syncUrlHint => _s.syncUrlHint;
  static String get syncBackendWebdav => _s.syncBackendWebdav;
  static String get syncBackendFolder => _s.syncBackendFolder;
  static String get syncFolderLabel => _s.syncFolderLabel;
  static String get syncFolderChoose => _s.syncFolderChoose;
  static String get syncFolderHint => _s.syncFolderHint;
  static String get syncFolderRequired => _s.syncFolderRequired;
  static String get syncHttpWarning => _s.syncHttpWarning;
  static String get syncUserLabel => _s.syncUserLabel;
  static String get syncUserHint => _s.syncUserHint;
  static String get syncPasswordLabel => _s.syncPasswordLabel;
  static String get syncPasswordHint => _s.syncPasswordHint;
  static String get syncPasswordKeepHint => _s.syncPasswordKeepHint;
  static String get syncShowPassword => _s.syncShowPassword;
  static String get syncHidePassword => _s.syncHidePassword;
  static String get syncTestAction => _s.syncTestAction;
  static String get syncTesting => _s.syncTesting;
  static String get syncRetargetWarning => _s.syncRetargetWarning;
  static String get syncTestOk => _s.syncTestOk;
  static String get syncModeFull => _s.syncModeFull;
  static String get syncModeCompatible => _s.syncModeCompatible;
  static String syncTestOkSubtitle(String mode, int ms) =>
      _s.syncTestOkSubtitle(mode, ms);
  static String get syncCapBasic => _s.syncCapBasic;
  static String get syncCapEtags => _s.syncCapEtags;
  static String get syncCapNoEtags => _s.syncCapNoEtags;
  static String get syncCapNoEtagsDetail => _s.syncCapNoEtagsDetail;
  static String get syncCapGuarded => _s.syncCapGuarded;
  static String get syncCapUnguarded => _s.syncCapUnguarded;
  static String get syncCapUnguardedDetail => _s.syncCapUnguardedDetail;
  static String get syncCapMove => _s.syncCapMove;
  static String get syncCapNoMove => _s.syncCapNoMove;
  static String get syncCapNoMoveDetail => _s.syncCapNoMoveDetail;
  static String get syncCompatibleNote => _s.syncCompatibleNote;
  static String get syncTestInvalidUrl => _s.syncTestInvalidUrl;
  static String get syncTestInvalidUrlHint => _s.syncTestInvalidUrlHint;
  static String get syncTestOffline => _s.syncTestOffline;
  static String get syncTestOfflineHint => _s.syncTestOfflineHint;
  static String get syncTestAuth => _s.syncTestAuth;
  static String get syncTestAuthHint => _s.syncTestAuthHint;
  static String get syncTestNotFound => _s.syncTestNotFound;
  static String get syncTestNotFoundHint => _s.syncTestNotFoundHint;
  static String get syncTestUnsupported => _s.syncTestUnsupported;
  static String get syncTestUnsupportedHint => _s.syncTestUnsupportedHint;
  static String get syncTestFailed => _s.syncTestFailed;
  static String get syncSaveFailed => _s.syncSaveFailed;
  static String get syncTestCertificate => _s.syncTestCertificate;
  static String get syncTestCertificateHint => _s.syncTestCertificateHint;
  static String get syncCertTrustTitle => _s.syncCertTrustTitle;
  static String syncCertTrustBody(String host, String fingerprint) =>
      _s.syncCertTrustBody(host, fingerprint);
  static String get syncCertTrustAction => _s.syncCertTrustAction;
  static String get syncCertTrustedTitle => _s.syncCertTrustedTitle;
  static String syncCertTrustedSubtitle(String fingerprint) =>
      _s.syncCertTrustedSubtitle(fingerprint);
  static String get syncCertForgetTitle => _s.syncCertForgetTitle;
  static String get syncCertForgetBody => _s.syncCertForgetBody;
  static String get syncCertForgetAction => _s.syncCertForgetAction;
  static String get syncNowAction => _s.syncNowAction;
  static String get syncSectionServer => _s.syncSectionServer;
  static String get syncServerRow => _s.syncServerRow;
  static String get syncRetestTitle => _s.syncRetestTitle;
  static String syncProbedAgo(String when) => _s.syncProbedAgo(when);
  static String get syncDisconnectTitle => _s.syncDisconnectTitle;
  static String get syncDisconnectSubtitle => _s.syncDisconnectSubtitle;
  static String get syncDisconnectConfirmTitle => _s.syncDisconnectConfirmTitle;
  static String get syncDisconnectConfirmBody => _s.syncDisconnectConfirmBody;
  static String get syncDisconnectConfirm => _s.syncDisconnectConfirm;
  static String get syncFirstTitle => _s.syncFirstTitle;
  static String get syncFirstIntro => _s.syncFirstIntro;
  static String get syncFirstUpload => _s.syncFirstUpload;
  static String get syncFirstDownload => _s.syncFirstDownload;
  static String get syncFirstBoth => _s.syncFirstBoth;
  static String get syncFirstBothHint => _s.syncFirstBothHint;
  static String get syncFirstNoDelete => _s.syncFirstNoDelete;
  static String get syncStartAction => _s.syncStartAction;
  static String syncMassTrashTitle(int count) => _s.syncMassTrashTitle(count);
  static String syncMassTrashBody(int count, int total) =>
      _s.syncMassTrashBody(count, total);
  static String get syncMassTrashHint => _s.syncMassTrashHint;
  static String get syncMassTrashConfirm => _s.syncMassTrashConfirm;
  static String syncMassDeleteTitle(int count) => _s.syncMassDeleteTitle(count);
  static String syncMassDeleteBody(int count, int total) =>
      _s.syncMassDeleteBody(count, total);
  static String get syncMassDeleteConfirm => _s.syncMassDeleteConfirm;
  static String get syncStageConnecting => _s.syncStageConnecting;
  static String get syncStageComparing => _s.syncStageComparing;
  static String syncStageApplying(int done, int total) =>
      _s.syncStageApplying(done, total);
  static String get syncStatusWarnings => _s.syncStatusWarnings;
  static String syncConflictsHeader(int count) => _s.syncConflictsHeader(count);
  static String get syncConflictHint => _s.syncConflictHint;
  static String get syncResolveAction => _s.syncResolveAction;
  static String syncFailuresHeader(int count) => _s.syncFailuresHeader(count);
  static String get syncFailuresHint => _s.syncFailuresHint;
  static String get syncAbortAuth => _s.syncAbortAuth;
  static String get syncAbortMissingPassword => _s.syncAbortMissingPassword;
  static String get syncAbortOffline => _s.syncAbortOffline;
  static String get syncAbortRemoteMissing => _s.syncAbortRemoteMissing;
  static String get syncAbortUnsupported => _s.syncAbortUnsupported;
  static String get syncAbortFailed => _s.syncAbortFailed;
  static String get syncAbortNotConfirmed => _s.syncAbortNotConfirmed;
  static String get syncAbortNothingTouched => _s.syncAbortNothingTouched;
  static String syncLastSuccess(String when) => _s.syncLastSuccess(when);
  static String get syncNoSuccessYet => _s.syncNoSuccessYet;
  static String get syncUpdatePasswordAction => _s.syncUpdatePasswordAction;
  static String get syncRetryAction => _s.syncRetryAction;
  static String get syncOpenSettingsAction => _s.syncOpenSettingsAction;
  static String syncTrashedSnack(int count) => _s.syncTrashedSnack(count);
  static String syncConflictsSnack(int count) => _s.syncConflictsSnack(count);
  static String get syncShowAction => _s.syncShowAction;
  static String get syncConflictTitle => _s.syncConflictTitle;
  static String get syncConflictBinary => _s.syncConflictBinary;
  static String get syncConflictKeepNote => _s.syncConflictKeepNote;
  static String get syncKeepLocal => _s.syncKeepLocal;
  static String get syncKeepRemote => _s.syncKeepRemote;
  static String get syncConflictLoadFailed => _s.syncConflictLoadFailed;
  static String get syncResolveFailed => _s.syncResolveFailed;
  static String get syncResolved => _s.syncResolved;
  static String get syncConflictMoved => _s.syncConflictMoved;
  static String get syncSectionWhen => _s.syncSectionWhen;
  static String get syncAutoTitle => _s.syncAutoTitle;
  static String get syncAutoSubtitle => _s.syncAutoSubtitle;
  static String get syncIntervalTitle => _s.syncIntervalTitle;
  static String get syncIntervalSubtitle => _s.syncIntervalSubtitle;
  static String get syncIntervalDialogBody => _s.syncIntervalDialogBody;
  static String syncIntervalMinutes(int count) => _s.syncIntervalMinutes(count);
  static String get syncIntervalNever => _s.syncIntervalNever;
  static String get syncWifiOnlyTitle => _s.syncWifiOnlyTitle;
  static String get syncWifiOnlySubtitle => _s.syncWifiOnlySubtitle;
  static String syncPendingChanges(int count) => _s.syncPendingChanges(count);
  static String syncRetryIn(String wait) => _s.syncRetryIn(wait);
  static String syncWaitSeconds(int seconds) => _s.syncWaitSeconds(seconds);
  static String syncWaitMinutes(int minutes) => _s.syncWaitMinutes(minutes);
  static String get syncWaitingForWifi => _s.syncWaitingForWifi;
  static String get syncWaitingForNetwork => _s.syncWaitingForNetwork;
  static String get syncMobileDataHint => _s.syncMobileDataHint;
  static String get syncQueueKeptHint => _s.syncQueueKeptHint;
  static String get syncAutoPaused => _s.syncAutoPaused;
  static String get syncPausedAuthHint => _s.syncPausedAuthHint;
  static String get syncPausedServerHint => _s.syncPausedServerHint;
  static String get syncPausedConfirmHint => _s.syncPausedConfirmHint;
  static String get syncNeedsConfirmation => _s.syncNeedsConfirmation;
  static String get syncMergeIntro => _s.syncMergeIntro;
  static String get syncMergeClean => _s.syncMergeClean;
  static String get syncMergeNoBase => _s.syncMergeNoBase;
  static String syncMergeOverlap(int index, int total) =>
      _s.syncMergeOverlap(index, total);
  static String get syncMergeFromLocal => _s.syncMergeFromLocal;
  static String get syncMergeFromRemote => _s.syncMergeFromRemote;
  static String get syncMergeRemovedLines => _s.syncMergeRemovedLines;
  static String get syncMergeAbsentLines => _s.syncMergeAbsentLines;
  static String get syncMergeKeepLocal => _s.syncMergeKeepLocal;
  static String get syncMergeKeepRemote => _s.syncMergeKeepRemote;
  static String get syncMergeKeepBoth => _s.syncMergeKeepBoth;
  static String get syncMergeSave => _s.syncMergeSave;
  static String get syncMergeKeepWhole => _s.syncMergeKeepWhole;

  // The welcome deck and the guided tour (#308).

  static String get welcomeSkip => _s.welcomeSkip;
  static String get welcomeNext => _s.welcomeNext;
  static String get welcomeBack => _s.welcomeBack;
  static String get welcomeStart => _s.welcomeStart;
  static String get welcomeClose => _s.welcomeClose;
  static String get welcomeNotesTitle => _s.welcomeNotesTitle;
  static String get welcomeNotesBody => _s.welcomeNotesBody;
  static String get welcomeModesTitle => _s.welcomeModesTitle;
  static String get welcomeModesBody => _s.welcomeModesBody;
  static String get welcomeKindsTitle => _s.welcomeKindsTitle;
  static String get welcomeKindsBody => _s.welcomeKindsBody;
  static String get welcomeWorkTitle => _s.welcomeWorkTitle;
  static String get welcomeWorkBody => _s.welcomeWorkBody;
  static String get welcomeReadTitle => _s.welcomeReadTitle;
  static String get welcomeReadBody => _s.welcomeReadBody;
  static String get welcomeDaysTitle => _s.welcomeDaysTitle;
  static String get welcomeDaysBody => _s.welcomeDaysBody;
  static String get welcomeQuestionTitle => _s.welcomeQuestionTitle;
  static String get welcomeQuestionNote => _s.welcomeQuestionNote;
  static String get welcomeAnswerNone => _s.welcomeAnswerNone;
  static String get welcomeAnswerNoneHint => _s.welcomeAnswerNoneHint;
  static String get welcomeAnswerSome => _s.welcomeAnswerSome;
  static String get welcomeAnswerSomeHint => _s.welcomeAnswerSomeHint;
  static String get welcomeAnswerFluent => _s.welcomeAnswerFluent;
  static String get welcomeAnswerFluentHint => _s.welcomeAnswerFluentHint;
  static String get welcomeTourOffer => _s.welcomeTourOffer;
  static String get welcomeTourOfferNote => _s.welcomeTourOfferNote;
  static String get welcomeDeckCommand => _s.welcomeDeckCommand;
  static String get welcomeTourCommand => _s.welcomeTourCommand;
  static String get tourDone => _s.tourDone;
  static String get tourOfferTitle => _s.tourOfferTitle;
  static String get tourOfferBody => _s.tourOfferBody;
  static String get tourOfferYes => _s.tourOfferYes;
  static String get tourOfferNo => _s.tourOfferNo;
  static String get tourTreeTitle => _s.tourTreeTitle;
  static String get tourTreeBody => _s.tourTreeBody;
  static String get tourCreateTitle => _s.tourCreateTitle;
  static String get tourCreateBody => _s.tourCreateBody;
  static String get tourNoteTitle => _s.tourNoteTitle;
  static String get tourNoteBody => _s.tourNoteBody;
  static String get tourModesTitle => _s.tourModesTitle;
  static String get tourModesBody => _s.tourModesBody;
  static String get tourToolbarTitle => _s.tourToolbarTitle;
  static String get tourToolbarBody => _s.tourToolbarBody;
  static String get tourCheatsheetTitle => _s.tourCheatsheetTitle;
  static String get tourCheatsheetBody => _s.tourCheatsheetBody;
  static String get tourCheatsheetOpen => _s.tourCheatsheetOpen;
  static String get tourLibraryTitle => _s.tourLibraryTitle;
  static String get tourLibraryBody => _s.tourLibraryBody;
  static String get tourPlacesBody => _s.tourPlacesBody;
  static String get tourBarBody => _s.tourBarBody;
  static String get tourColumnTitle => _s.tourColumnTitle;
  static String get tourColumnBody => _s.tourColumnBody;
  static String get tourSearchBody => _s.tourSearchBody;
  static String get tourCreatePhoneBody => _s.tourCreatePhoneBody;
  static String get tourMoreBody => _s.tourMoreBody;
  static String get tourNotePhoneBody => _s.tourNotePhoneBody;
  static String get tourDockTitle => _s.tourDockTitle;
  static String get tourDockBody => _s.tourDockBody;
  static String welcomePageOf(int page, int of) => _s.welcomePageOf(page, of);

  // Cascading a checklist tick (#326).

  static String get cascadeChecklistTitle => _s.cascadeChecklistTitle;
  static String get cascadeChecklistSubtitle => _s.cascadeChecklistSubtitle;
  static String get linkPreviewTitle => _s.linkPreviewTitle;
  static String get linkPreviewSubtitle => _s.linkPreviewSubtitle;
  static String get linkPreviewOpen => _s.linkPreviewOpen;

  // Text recognition (#593).

  static String ocrEngineName(String version) => _s.ocrEngineName(version);
  static String get settingsSectionTextRecognition =>
      _s.settingsSectionTextRecognition;
  static String get ocrIntro => _s.ocrIntro;
  static String get ocrEngineTitle => _s.ocrEngineTitle;
  static String get ocrEngineSystem => _s.ocrEngineSystem;
  static String get ocrEngineBundled => _s.ocrEngineBundled;
  static String get ocrEngineUnavailable => _s.ocrEngineUnavailable;
  static String get ocrEngineDeleteTitle => _s.ocrEngineDeleteTitle;
  static String get ocrQualityTitle => _s.ocrQualityTitle;
  static String get ocrQualityFast => _s.ocrQualityFast;
  static String get ocrQualityBest => _s.ocrQualityBest;
  static String get ocrQualityHint => _s.ocrQualityHint;
  static String get ocrLanguageTitle => _s.ocrLanguageTitle;
  static String get ocrAlsoTitle => _s.ocrAlsoTitle;
  static String get ocrAlsoSubtitle => _s.ocrAlsoSubtitle;
  static String get ocrAlsoNone => _s.ocrAlsoNone;
  static String ocrOnDevice(String size) => _s.ocrOnDevice(size);
  static String get ocrOtherLanguages => _s.ocrOtherLanguages;
  static String ocrSearchLanguages(int count) => _s.ocrSearchLanguages(count);
  static String get ocrLanguageDefault => _s.ocrLanguageDefault;
  static String ocrLanguageDeleteTitle(String language) =>
      _s.ocrLanguageDeleteTitle(language);
  static String ocrDeleteBody(String size) => _s.ocrDeleteBody(size);

  // Recognize text (#594).

  static String get ocrRecognizeAction => _s.ocrRecognizeAction;
  static String get ocrPagesTitle => _s.ocrPagesTitle;
  static String ocrPagesAll(int count) => _s.ocrPagesAll(count);
  static String ocrPagesThis(int page) => _s.ocrPagesThis(page);
  static String get ocrPagesFrom => _s.ocrPagesFrom;
  static String get ocrPagesTo => _s.ocrPagesTo;
  static String get ocrSavedAs => _s.ocrSavedAs;
  static String get ocrSavedAsHint => _s.ocrSavedAsHint;
  static String get ocrPdfHasText => _s.ocrPdfHasText;
  static String ocrNeedsDownload(String size) => _s.ocrNeedsDownload(size);
  static String get ocrNeedsDownloadHint => _s.ocrNeedsDownloadHint;
  static String get ocrDownloadAndRecognize => _s.ocrDownloadAndRecognize;
  static String ocrRecognizing(int page, int total) =>
      _s.ocrRecognizing(page, total);
  static String get ocrPreparing => _s.ocrPreparing;
  static String ocrRecognized(int words) => _s.ocrRecognized(words);
  static String get ocrOpenText => _s.ocrOpenText;
  static String get ocrFailed => _s.ocrFailed;
  static String get commandNeedOcrFile => _s.commandNeedOcrFile;

  // The scan and its text (#595).

  static String get ocrTextTitle => _s.ocrTextTitle;
  static String get ocrScanTitle => _s.ocrScanTitle;
  static String get ocrOpenAsNote => _s.ocrOpenAsNote;
  static String get ocrShowText => _s.ocrShowText;
  static String get ocrHideText => _s.ocrHideText;
  static String get ocrCopyText => _s.ocrCopyText;
  static String get ocrAreaTitle => _s.ocrAreaTitle;
  static String get ocrAreaAction => _s.ocrAreaAction;
  static String get ocrAreaNothing => _s.ocrAreaNothing;

  // Recognized lines on the scan (#596).

  static String ocrLostPlaces(int page, int lines) =>
      _s.ocrLostPlaces(page, lines);
  static String ocrRecognizeAgain(int page) => _s.ocrRecognizeAgain(page);
  static String get captureWebPage => _s.captureWebPage;
  static String get capturePageField => _s.capturePageField;
  static String get captureFromClipboard => _s.captureFromClipboard;
  static String get captureInvalidUrl => _s.captureInvalidUrl;
  static String get captureRead => _s.captureRead;
  static String get captureDownloading => _s.captureDownloading;
  static String captureDownloaded(String size) => _s.captureDownloaded(size);
  static String captureFewWords(int words) => _s.captureFewWords(words);
  static String get captureRunningBrowser => _s.captureRunningBrowser;
  static String get captureBrowserPrivacy => _s.captureBrowserPrivacy;
  static String get captureReadInBrowser => _s.captureReadInBrowser;
  static String get captureNoArticle => _s.captureNoArticle;
  static String get captureTitleField => _s.captureTitleField;
  static String get captureFolderField => _s.captureFolderField;
  static String get captureAddTag => _s.captureAddTag;
  static String get capturePreview => _s.capturePreview;
  static String captureWordsMinutes(int words, int minutes) =>
      _s.captureWordsMinutes(words, minutes);
  static String captureDownloadPictures(int count, String folder) =>
      _s.captureDownloadPictures(count, folder);
  static String get captureRemoved => _s.captureRemoved;
  static String captureRemovedCode(int scripts, int styles) =>
      _s.captureRemovedCode(scripts, styles);
  static String get captureRemovedMenu => _s.captureRemovedMenu;
  static String get captureRemovedBanner => _s.captureRemovedBanner;
  static String captureRemovedAround(int words) =>
      _s.captureRemovedAround(words);
  static String get captureSaveNote => _s.captureSaveNote;
  static String get captureSaving => _s.captureSaving;
  static String captureUnreadableNotice(String url) =>
      _s.captureUnreadableNotice(url);
  static String get captureFailScheme => _s.captureFailScheme;
  static String get captureFailRedirects => _s.captureFailRedirects;
  static String get captureFailTimeout => _s.captureFailTimeout;
  static String get captureFailTooLarge => _s.captureFailTooLarge;
  static String get captureFailNotHtml => _s.captureFailNotHtml;
  static String captureFailStatus(String code) => _s.captureFailStatus(code);
  static String get captureFailNetwork => _s.captureFailNetwork;
  static String get captureDropHint => _s.captureDropHint;
  static String get captureDropDetail => _s.captureDropDetail;
  static String get captureSaveToNiman => _s.captureSaveToNiman;
  static String get captureBackgroundHint => _s.captureBackgroundHint;
  static String get captureAppendToNote => _s.captureAppendToNote;
  static String get captureAppend => _s.captureAppend;
  static String captureReadingHost(String host) => _s.captureReadingHost(host);
  static String captureSavedTitle(String title) => _s.captureSavedTitle(title);
  static String captureSavedBody(String folder, int words, int images) =>
      _s.captureSavedBody(folder, words, images);
  static String get captureSavedUnreadable => _s.captureSavedUnreadable;
  static String captureUnreadableBody(String host) =>
      _s.captureUnreadableBody(host);
  static String captureQuoteAdded(String note) => _s.captureQuoteAdded(note);
  static String captureQuoteFrom(String title) => _s.captureQuoteFrom(title);
  static String captureFailedTitle(String host) => _s.captureFailedTitle(host);
  static String get captureShowFolder => _s.captureShowFolder;
  static String get captureOpen => _s.captureOpen;
  static String get captureQuote => _s.captureQuote;
  static String captureNewNoteIn(String folder) => _s.captureNewNoteIn(folder);
  static String captureDownloadPicturesTo(String folder) =>
      _s.captureDownloadPicturesTo(folder);
  static String get highlightAction => _s.highlightAction;
  static String get highlightMark => _s.highlightMark;
  static String get gatherHighlightsAction => _s.gatherHighlightsAction;
  static String get gatherHighlightsEmpty => _s.gatherHighlightsEmpty;
  static String get gatherHighlightsKeep => _s.gatherHighlightsKeep;
  static String get gatherHighlightsKept => _s.gatherHighlightsKept;
  static String get gatherHighlightsHeading => _s.gatherHighlightsHeading;
  static String get highlightRemove => _s.highlightRemove;
  static String get highlightFailed => _s.highlightFailed;
  static String get highlightYellow => _s.highlightYellow;
  static String get highlightGreen => _s.highlightGreen;
  static String get highlightBlue => _s.highlightBlue;
  static String get highlightPink => _s.highlightPink;
  static String get selectionListen => _s.selectionListen;
  static String get highlightInYellow => _s.highlightInYellow;
  static String get highlightInGreen => _s.highlightInGreen;
  static String get highlightInBlue => _s.highlightInBlue;
  static String get highlightInPink => _s.highlightInPink;
  static String get otherApps => _s.otherApps;
  static String otherAppsCount(int count) => _s.otherAppsCount(count);
  static String get otherAppsPinned => _s.otherAppsPinned;
  static String get otherAppsAll => _s.otherAppsAll;
  static String get otherAppsPinHint => _s.otherAppsPinHint;
  static String otherAppsFailed(String app) => _s.otherAppsFailed(app);
  static String get otherAppsBack => _s.otherAppsBack;
  static String get highlightCopy => _s.highlightCopy;
  static String get pasteAsMarkdown => _s.pasteAsMarkdown;
  static String get pastedAsMarkdown => _s.pastedAsMarkdown;
  static String get pastedAsTable => _s.pastedAsTable;
  static String get pastedAsLink => _s.pastedAsLink;
  static String get pasteAsText => _s.pasteAsText;
  static String attachFailed(String name) => _s.attachFailed(name);
  static String pastedAsMarkdownWithLink(String host) =>
      _s.pastedAsMarkdownWithLink(host);
  static String get settingsAreaNavigation => _s.settingsAreaNavigation;
  static String get navigationIntro => _s.navigationIntro;
  static String get navigationScopeLibrary => _s.navigationScopeLibrary;
  static String get navigationScopeDevice => _s.navigationScopeDevice;
  static String get tabMore => _s.tabMore;
  static String get navigationPhoneBar => _s.navigationPhoneBar;
  static String get navigationSectionBar => _s.navigationSectionBar;
  static String get navigationSectionMore => _s.navigationSectionMore;
  static String get navigationSectionHidden => _s.navigationSectionHidden;
  static String get navigationNothingHidden => _s.navigationNothingHidden;
  static String get navigationMoveToBar => _s.navigationMoveToBar;
  static String get navigationMoveUnderMore => _s.navigationMoveUnderMore;
  static String get navigationBarFull => _s.navigationBarFull;
  static String get navigationLastInBar => _s.navigationLastInBar;
  static String navigationNotInBar(String place) =>
      _s.navigationNotInBar(place);
  static String backToPlace(String place) => _s.backToPlace(place);
  static String get morePlaces => _s.morePlaces;
  static String get moreImportConvert => _s.moreImportConvert;
  static String moreSyncConflicts(int count) => _s.moreSyncConflicts(count);
  static String get navigationAlwaysShown => _s.navigationAlwaysShown;
  static String get featuresTitle => _s.featuresTitle;
  static String get featureOffInFeatures => _s.featureOffInFeatures;
  static String get featureOffInLibrary => _s.featureOffInLibrary;
  static String featureOffInLibraryNamed(String feature) =>
      _s.featureOffInLibraryNamed(feature);
  static String get featureNameSearch => _s.featureNameSearch;
  static String get featureNameQuickNote => _s.featureNameQuickNote;
  static String get featureNameTemplates => _s.featureNameTemplates;
  static String get featureNameCapture => _s.featureNameCapture;
  static String get featureNameTodo => _s.featureNameTodo;
  static String get featureNameJournal => _s.featureNameJournal;
  static String get featureNameCalendar => _s.featureNameCalendar;
  static String get featureNameLists => _s.featureNameLists;
  static String get featureNameShopping => _s.featureNameShopping;
  static String get featureNameAudio => _s.featureNameAudio;
  static String get featureNameTranscription => _s.featureNameTranscription;
  static String get featureNameSlides => _s.featureNameSlides;
  static String get featureNameFlashcards => _s.featureNameFlashcards;
  static String get featureNameReaders => _s.featureNameReaders;
  static String get featureNameAnnotations => _s.featureNameAnnotations;
  static String get featureNameOcr => _s.featureNameOcr;
  static String get featureNameHome => _s.featureNameHome;
  static String get featureNameWidgets => _s.featureNameWidgets;
  static String get featuresDescription => _s.featuresDescription;
  static String get featuresPresetLabel => _s.featuresPresetLabel;
  static String get featurePresetEverything => _s.featurePresetEverything;
  static String get featurePresetWriting => _s.featurePresetWriting;
  static String get featurePresetNotesOnly => _s.featurePresetNotesOnly;
  static String get featurePresetTasks => _s.featurePresetTasks;
  static String get featurePresetCustom => _s.featurePresetCustom;
  static String get featurePresetEverythingHint =>
      _s.featurePresetEverythingHint;
  static String get featurePresetWritingHint => _s.featurePresetWritingHint;
  static String get featurePresetNotesOnlyHint => _s.featurePresetNotesOnlyHint;
  static String get featurePresetTasksHint => _s.featurePresetTasksHint;
  static String get featuresSectionFinding => _s.featuresSectionFinding;
  static String get featuresSectionPlanning => _s.featuresSectionPlanning;
  static String get featuresSectionKinds => _s.featuresSectionKinds;
  static String get featuresSectionReading => _s.featuresSectionReading;
  static String get featuresSectionAround => _s.featuresSectionAround;
  static String featureNeeds(String feature) => _s.featureNeeds(feature);
  static String get featureAboutSearch => _s.featureAboutSearch;
  static String get featureAboutQuickNote => _s.featureAboutQuickNote;
  static String get featureAboutTemplates => _s.featureAboutTemplates;
  static String get featureAboutCapture => _s.featureAboutCapture;
  static String get featureAboutTodo => _s.featureAboutTodo;
  static String get featureAboutJournal => _s.featureAboutJournal;
  static String get featureAboutCalendar => _s.featureAboutCalendar;
  static String get featureAboutLists => _s.featureAboutLists;
  static String get featureAboutShopping => _s.featureAboutShopping;
  static String get featureAboutAudio => _s.featureAboutAudio;
  static String get featureAboutTranscription => _s.featureAboutTranscription;
  static String get featureAboutSlides => _s.featureAboutSlides;
  static String get featureAboutFlashcards => _s.featureAboutFlashcards;
  static String get featureAboutKanban => _s.featureAboutKanban;
  static String get featureAboutReaders => _s.featureAboutReaders;
  static String get featureAboutAnnotations => _s.featureAboutAnnotations;
  static String get featureAboutCatalogs => _s.featureAboutCatalogs;
  static String get featureAboutOcr => _s.featureAboutOcr;
  static String get featureAboutHome => _s.featureAboutHome;
  static String get featureAboutWidgets => _s.featureAboutWidgets;
  static String get featureOffSearch => _s.featureOffSearch;
  static String get featureOffQuickNote => _s.featureOffQuickNote;
  static String get featureOffTemplates => _s.featureOffTemplates;
  static String get featureOffCapture => _s.featureOffCapture;
  static String get featureOffTodo => _s.featureOffTodo;
  static String get featureOffJournal => _s.featureOffJournal;
  static String get featureOffCalendar => _s.featureOffCalendar;
  static String get featureOffKind => _s.featureOffKind;
  static String get featureOffTranscription => _s.featureOffTranscription;
  static String get featureOffReaders => _s.featureOffReaders;
  static String get featureOffAnnotations => _s.featureOffAnnotations;
  static String get featureOffOcr => _s.featureOffOcr;
  static String get featureOffHome => _s.featureOffHome;
  static String get featureOffWidgets => _s.featureOffWidgets;
  static String get featuresIntroTitle => _s.featuresIntroTitle;
  static String get featuresIntroBody => _s.featuresIntroBody;
  static String get featuresIntroDone => _s.featuresIntroDone;
  static String get featuresCreatedTitle => _s.featuresCreatedTitle;
  static String get featuresCreatedBody => _s.featuresCreatedBody;
  static String get featuresShowIntroTitle => _s.featuresShowIntroTitle;
  static String get featuresShowIntroBody => _s.featuresShowIntroBody;
  static String get featuresShowIntroAction => _s.featuresShowIntroAction;
  static String featuresRemindersCancelled(int count) =>
      _s.featuresRemindersCancelled(count);
  static String get navigationStart => _s.navigationStart;
  static String navigationStartHidden(String hidden, String start) =>
      _s.navigationStartHidden(hidden, start);
  // Slide notes (#534).
  static String get newSlidesTitle => _s.newSlidesTitle;
  static String get newSlidesDefault => _s.newSlidesDefault;
  static String get showSlidesTooltip => _s.showSlidesTooltip;
  static String get slidesPresent => _s.slidesPresent;
  static String get slidesPresenterView => _s.slidesPresenterView;
  static String get slidesMarkdownPreview => _s.slidesMarkdownPreview;
  static String get slidesExportPdf => _s.slidesExportPdf;
  static String get slidesSpeakerNotes => _s.slidesSpeakerNotes;
  static String get slidesOverview => _s.slidesOverview;
  static String get slidesNotes => _s.slidesNotes;
  static String get slidesExit => _s.slidesExit;
  static String get slidesPrevious => _s.slidesPrevious;
  static String get slidesNext => _s.slidesNext;
  static String get slidesNow => _s.slidesNow;
  static String get slidesElapsed => _s.slidesElapsed;
  static String get slidesSlideOnly => _s.slidesSlideOnly;
  static String get slidesPause => _s.slidesPause;
  static String get slidesRestart => _s.slidesRestart;
  static String get slidesSwipeToExit => _s.slidesSwipeToExit;
  static String get slidesMarkdown => _s.slidesMarkdown;
  static String get commandNeedSlidesNote => _s.commandNeedSlidesNote;
  static String get slidesTemplateSecond => _s.slidesTemplateSecond;
  static String get slidesTemplatePoint => _s.slidesTemplatePoint;
  static String get slidesTemplateNote => _s.slidesTemplateNote;
  // Home (#535): the destination, its tiles, and what they say empty.
  static String get tabHome => _s.tabHome;
  static String get homeTileActions => _s.homeTileActions;
  static String get homeTileJournalToday => _s.homeTileJournalToday;
  static String get homeTileTasksDue => _s.homeTileTasksDue;
  static String get homeTileRecent => _s.homeTileRecent;
  static String get homeTileContinueReading => _s.homeTileContinueReading;
  static String get homeTilePinned => _s.homeTilePinned;
  static String get homeTileJournalCalendar => _s.homeTileJournalCalendar;
  static String get homeTileTopTags => _s.homeTileTopTags;
  static String get homeTileRandomNote => _s.homeTileRandomNote;
  static String get homeTileSearch => _s.homeTileSearch;
  static String get homeJournalEmpty => _s.homeJournalEmpty;
  static String get homeJournalWrite => _s.homeJournalWrite;
  static String get homeTasksEmpty => _s.homeTasksEmpty;
  static String get homeTileEventsToday => _s.homeTileEventsToday;
  static String get homeEventsEmpty => _s.homeEventsEmpty;
  static String get homeNotesEmpty => _s.homeNotesEmpty;
  static String get homeReadingEmpty => _s.homeReadingEmpty;
  static String get homePinnedEmpty => _s.homePinnedEmpty;
  static String get homeTagsEmpty => _s.homeTagsEmpty;
  static String get homeSearchEmpty => _s.homeSearchEmpty;
  static String get homeSearchNoQuery => _s.homeSearchNoQuery;
  static String get homeRandomAnother => _s.homeRandomAnother;
  // Home (#535): editing it — the grid, the list, where it is kept.
  static String get homeEdit => _s.homeEdit;
  static String get homeEditDone => _s.homeEditDone;
  static String get homeReset => _s.homeReset;
  static String get homeResetTitle => _s.homeResetTitle;
  static String get homeResetBody => _s.homeResetBody;
  static String get homeUseLibraryTitle => _s.homeUseLibraryTitle;
  static String get homeUseLibraryBody => _s.homeUseLibraryBody;
  static String get homeUseLibraryConfirm => _s.homeUseLibraryConfirm;
  static String get homeAddTiles => _s.homeAddTiles;
  static String get homeHiddenTiles => _s.homeHiddenTiles;
  static String get homeTileOnHome => _s.homeTileOnHome;
  static String get homeTileHide => _s.homeTileHide;
  static String get homeTileShow => _s.homeTileShow;
  static String get homeTileMove => _s.homeTileMove;
  static String get homeMoveLeft => _s.homeMoveLeft;
  static String get homeMoveRight => _s.homeMoveRight;
  static String get homeMoveUp => _s.homeMoveUp;
  static String get homeMoveDown => _s.homeMoveDown;
  static String get homeWider => _s.homeWider;
  static String get homeNarrower => _s.homeNarrower;
  static String get homeTaller => _s.homeTaller;
  static String get homeShorter => _s.homeShorter;
  static String get homeTileSettings => _s.homeTileSettings;
  static String get homeSearchName => _s.homeSearchName;
  static String get homeSearchQuery => _s.homeSearchQuery;
  static String get homeSearchQueryHint => _s.homeSearchQueryHint;
  static String get homeGridHint => _s.homeGridHint;
  static String get homeColumnHint => _s.homeColumnHint;
  // Home (#535): its actions, their editor and what breaks them.
  static String get homeActionAdd => _s.homeActionAdd;
  static String get homeActionAsk => _s.homeActionAsk;
  static String get homeActionAskHint => _s.homeActionAskHint;
  static String get homeActionCaptureFolder => _s.homeActionCaptureFolder;
  static String get homeActionDefaultFolder => _s.homeActionDefaultFolder;
  static String get homeActionContext => _s.homeActionContext;
  static String get homeActionEdit => _s.homeActionEdit;
  static String get homeActionFieldAdd => _s.homeActionFieldAdd;
  static String get homeActionFieldKey => _s.homeActionFieldKey;
  static String get homeActionFields => _s.homeActionFields;
  static String get homeActionFixed => _s.homeActionFixed;
  static String get homeActionFixedHint => _s.homeActionFixedHint;
  static String get homeActionFolder => _s.homeActionFolder;
  static String get homeActionIcon => _s.homeActionIcon;
  static String get homeActionKind => _s.homeActionKind;
  static String get homeActionKindOpenNote => _s.homeActionKindOpenNote;
  static String get homeActionLabel => _s.homeActionLabel;
  static String get homeActionNoNote => _s.homeActionNoNote;
  static String get homeActionNote => _s.homeActionNote;
  static String get homeActionNoTemplate => _s.homeActionNoTemplate;
  static String get homeActionNoteName => _s.homeActionNoteName;
  static String get homeActionOpenAfter => _s.homeActionOpenAfter;
  static String get homeActionProject => _s.homeActionProject;
  static String get homeActionTemplate => _s.homeActionTemplate;
  static String homeActionMissing(String path) => _s.homeActionMissing(path);
  static String get flashcardsCardsLabel => _s.flashcardsCardsLabel;
  static String get flashcardsName => _s.flashcardsName;
  static String get newFlashcardsTitle => _s.newFlashcardsTitle;
  static String get newFlashcardsDefault => _s.newFlashcardsDefault;
  static String get showFlashcardsTooltip => _s.showFlashcardsTooltip;
  static String get flashcardsNoCategory => _s.flashcardsNoCategory;
  static String flashcardsDueCount(int count) => _s.flashcardsDueCount(count);
  static String flashcardsNewCount(int count) => _s.flashcardsNewCount(count);
  static String flashcardsCardCount(int count) => _s.flashcardsCardCount(count);
  static String flashcardsStudyCount(int count) =>
      _s.flashcardsStudyCount(count);
  static String flashcardsStudyCards(int count) =>
      _s.flashcardsStudyCards(count);
  static String get flashcardsStudyDeck => _s.flashcardsStudyDeck;
  static String get flashcardsAddCard => _s.flashcardsAddCard;
  static String get flashcardsQuestion => _s.flashcardsQuestion;
  static String get flashcardsAnswer => _s.flashcardsAnswer;
  static String get flashcardsNextColumn => _s.flashcardsNextColumn;
  static String get flashcardsDue => _s.flashcardsDue;
  static String get flashcardsNew => _s.flashcardsNew;
  static String flashcardsInDays(int count) => _s.flashcardsInDays(count);
  static String flashcardsInMonths(int count) => _s.flashcardsInMonths(count);
  static String flashcardsInYears(int count) => _s.flashcardsInYears(count);
  static String get flashcardsRepeated => _s.flashcardsRepeated;
  static String get flashcardsRepeatedTip => _s.flashcardsRepeatedTip;
  static String get flashcardsEmpty => _s.flashcardsEmpty;
  static String get flashcardsEditCard => _s.flashcardsEditCard;
  static String get highlightCardsAction => _s.highlightCardsAction;
  static String get highlightCardsCommand => _s.highlightCardsCommand;
  static String get highlightCardsTitle => _s.highlightCardsTitle;
  static String get highlightCardsCategory => _s.highlightCardsCategory;
  static String get highlightCardsExisting => _s.highlightCardsExisting;
  static String highlightCardsDone(int made, int already, String deck) =>
      _s.highlightCardsDone(made, already, deck);
  static String get highlightCardsNotDeck => _s.highlightCardsNotDeck;
  static String get highlightCardsNone => _s.highlightCardsNone;
  static String get flashcardsSuspend => _s.flashcardsSuspend;
  static String get flashcardsResume => _s.flashcardsResume;
  static String get flashcardsBury => _s.flashcardsBury;
  static String get flashcardsSuspended => _s.flashcardsSuspended;
  static String get flashcardsBuried => _s.flashcardsBuried;
  static String get flashcardsLeech => _s.flashcardsLeech;
  static String get flashcardsSentence => _s.flashcardsSentence;
  static String get flashcardsEditNote => _s.flashcardsEditNote;
  static String flashcardsKindRows(int count) => _s.flashcardsKindRows(count);
  static String flashcardsKindLines(int count) => _s.flashcardsKindLines(count);
  static String flashcardsKindClozes(int count) =>
      _s.flashcardsKindClozes(count);
  static String get flashcardsEditMarkdown => _s.flashcardsEditMarkdown;
  static String get flashcardsColumnsTitle => _s.flashcardsColumnsTitle;
  static String get flashcardsQuestionColumn => _s.flashcardsQuestionColumn;
  static String get flashcardsAnswerColumn => _s.flashcardsAnswerColumn;
  static String get flashcardsColumnsNone => _s.flashcardsColumnsNone;
  static String get flashcardsResetAction => _s.flashcardsResetAction;
  static String get flashcardsResetTitle => _s.flashcardsResetTitle;
  static String get flashcardsResetBody => _s.flashcardsResetBody;
  static String get flashcardsResetConfirm => _s.flashcardsResetConfirm;
  static String get commandNeedFlashcardNote => _s.commandNeedFlashcardNote;
  static String get flashcardsShowAnswer => _s.flashcardsShowAnswer;
  static String get flashcardsGradeAgain => _s.flashcardsGradeAgain;
  static String get flashcardsGradeHard => _s.flashcardsGradeHard;
  static String get flashcardsGradeGood => _s.flashcardsGradeGood;
  static String get flashcardsGradeEasy => _s.flashcardsGradeEasy;
  static String get flashcardsToday => _s.flashcardsToday;
  static String get flashcardsTomorrow => _s.flashcardsTomorrow;
  static String flashcardsReviewTitle(String deck) =>
      _s.flashcardsReviewTitle(deck);
  static String flashcardsAgainCount(int count) =>
      _s.flashcardsAgainCount(count);
  static String get flashcardsDoneToday => _s.flashcardsDoneToday;
  static String flashcardsReviewedCount(int count) =>
      _s.flashcardsReviewedCount(count);
  static String flashcardsMinutes(int count) => _s.flashcardsMinutes(count);
  static String flashcardsNextOn(String when) => _s.flashcardsNextOn(when);
  static String get flashcardsNothingScheduled => _s.flashcardsNothingScheduled;
  static String get flashcardsNextDeck => _s.flashcardsNextDeck;
  static String get flashcardsBackToDeck => _s.flashcardsBackToDeck;
  static String get flashcardsEndReview => _s.flashcardsEndReview;
  static String get tabStudy => _s.tabStudy;
  static String get studyEmpty => _s.studyEmpty;
  static String get studyEmptyHint => _s.studyEmptyHint;
  static String get studyStatsTitle => _s.studyStatsTitle;
  static String get studyStatsForecast => _s.studyStatsForecast;
  static String get studyStatsReviewed => _s.studyStatsReviewed;
  static String studyStatsRetention(int percent) =>
      _s.studyStatsRetention(percent);
  static String studyStatsStreak(int days) => _s.studyStatsStreak(days);
  static String get studyStatsToday => _s.studyStatsToday;
  static String get statisticsWeek => _s.statisticsWeek;
  static String get statisticsMonth => _s.statisticsMonth;
  static String get statisticsYear => _s.statisticsYear;
  static String get statisticsTasks => _s.statisticsTasks;
  static String get statisticsJournal => _s.statisticsJournal;
  static String get statisticsBooks => _s.statisticsBooks;
  static String get statisticsReading => _s.statisticsReading;
  static String get statisticsStudy => _s.statisticsStudy;
  static String get statisticsCards => _s.statisticsCards;
  static String get statisticsWords => _s.statisticsWords;
  static String get statisticsNotes => _s.statisticsNotes;
  static String statisticsSince(String date) => _s.statisticsSince(date);
  static String statisticsHours(int hours) => _s.statisticsHours(hours);
  static String get statisticsFromFiles => _s.statisticsFromFiles;
  static String get statisticsFromRecord => _s.statisticsFromRecord;
  static String get statisticsNothing => _s.statisticsNothing;
  static String statisticsActiveDays(int days) => _s.statisticsActiveDays(days);
  static String get statisticsLess => _s.statisticsLess;
  static String get statisticsMore => _s.statisticsMore;
  static String get statisticsRecorded => _s.statisticsRecorded;
  static String get statisticsAskTitle => _s.statisticsAskTitle;
  static String get statisticsAskBody => _s.statisticsAskBody;
  static String get statisticsReadingHint => _s.statisticsReadingHint;
  static String get statisticsStudyHint => _s.statisticsStudyHint;
  static String get statisticsWordsHint => _s.statisticsWordsHint;
  static String get statisticsAskPrivacy => _s.statisticsAskPrivacy;
  static String get statisticsRecord => _s.statisticsRecord;
  static String get statisticsPrevious => _s.statisticsPrevious;
  static String get statisticsNext => _s.statisticsNext;
  static String get homeTileActivity => _s.homeTileActivity;
  static String get statisticsThisWeek => _s.statisticsThisWeek;
  static String get studyStatsRecorded => _s.studyStatsRecorded;
  static String get statisticsGoals => _s.statisticsGoals;
  static String get statisticsGoalsHint => _s.statisticsGoalsHint;
  static String get statisticsGoalBooks => _s.statisticsGoalBooks;
  static String get statisticsGoalMinutes => _s.statisticsGoalMinutes;
  static String statisticsBooksIn(String year) => _s.statisticsBooksIn(year);
  static String get statisticsReadToday => _s.statisticsReadToday;
  static String statisticsOf(String done, String goal) =>
      _s.statisticsOf(done, goal);
  static String get statisticsGoalNeedsReading => _s.statisticsGoalNeedsReading;
  static String get featureAboutStatistics => _s.featureAboutStatistics;
  static String get featureOffStatistics => _s.featureOffStatistics;
  static String get settingsWordsStatistics => _s.settingsWordsStatistics;
  static String get settingsNewCardsPerDay => _s.settingsNewCardsPerDay;
  static String get settingsNewCardsPerDayHint => _s.settingsNewCardsPerDayHint;
  static String get settingsSuspendLeeches => _s.settingsSuspendLeeches;
  static String settingsSuspendLeechesHint(int lapses) =>
      _s.settingsSuspendLeechesHint(lapses);
  static String get settingsStudyStartOver => _s.settingsStudyStartOver;
  static String get settingsResetAllReviews => _s.settingsResetAllReviews;
  static String get resetAllReviewsTitle => _s.resetAllReviewsTitle;
  static String get resetAllReviewsBody => _s.resetAllReviewsBody;
  static String get makeFlashcardsTitle => _s.makeFlashcardsTitle;
  static String get makeFlashcardsDeck => _s.makeFlashcardsDeck;
  static String get makeFlashcardsDeckHint => _s.makeFlashcardsDeckHint;
  static String get makeFlashcardsWrites => _s.makeFlashcardsWrites;
  static String makeFlashcardsAction(int count) =>
      _s.makeFlashcardsAction(count);
  static String get makeFlashcardsNone => _s.makeFlashcardsNone;
  static String get commandNeedPlainNote => _s.commandNeedPlainNote;
  static String get commandNeedEditorOpen => _s.commandNeedEditorOpen;
  static String get studyNothingToday => _s.studyNothingToday;
  static String get featureNameKanban => _s.featureNameKanban;
  static String get newKanbanHere => _s.newKanbanHere;
  static String get newKanbanTitle => _s.newKanbanTitle;
  static String get newKanbanDefault => _s.newKanbanDefault;
  static String get featureNameWhiteboards => _s.featureNameWhiteboards;
  static String get featureAboutWhiteboards => _s.featureAboutWhiteboards;
  static String get featureNameProjects => _s.featureNameProjects;
  static String get featureAboutProjects => _s.featureAboutProjects;
  static String get novelType => _s.novelType;
  static String get novelManuscript => _s.novelManuscript;
  static String get novelScenes => _s.novelScenes;
  static String get novelCharacters => _s.novelCharacters;
  static String get novelWorld => _s.novelWorld;
  static String get novelScene => _s.novelScene;
  static String get novelCharacter => _s.novelCharacter;
  static String get novelPlace => _s.novelPlace;
  static String get novelEvent => _s.novelEvent;
  static String get newProjectTitle => _s.newProjectTitle;
  static String get projectMakeFolder => _s.projectMakeFolder;
  static String get projectFolderTaken => _s.projectFolderTaken;
  static String get projectTypeEmpty => _s.projectTypeEmpty;
  static String get projectTypeEmptyAbout => _s.projectTypeEmptyAbout;
  static String get projectTypeNovelAbout => _s.projectTypeNovelAbout;
  static String get courseType => _s.courseType;
  static String get projectTypeCourseAbout => _s.projectTypeCourseAbout;
  static String get researchType => _s.researchType;
  static String get projectTypeResearchAbout => _s.projectTypeResearchAbout;
  static String get thesisType => _s.thesisType;
  static String get projectTypeThesisAbout => _s.projectTypeThesisAbout;
  static String get softwareType => _s.softwareType;
  static String get projectTypeSoftwareAbout => _s.projectTypeSoftwareAbout;
  static String get softwareBody => _s.softwareBody;
  static String get softwareDecision => _s.softwareDecision;
  static String get softwareDecisions => _s.softwareDecisions;
  static String get softwareVersions => _s.softwareVersions;
  static String get softwareWork => _s.softwareWork;
  static String get softwareWorks => _s.softwareWorks;
  static String get softwareProblem => _s.softwareProblem;
  static String get softwareProblems => _s.softwareProblems;
  static String get softwareTaken => _s.softwareTaken;
  static String get softwareWhy => _s.softwareWhy;
  static String get softwareProposed => _s.softwareProposed;
  static String get softwareInForce => _s.softwareInForce;
  static String get softwareSuperseded => _s.softwareSuperseded;
  static String get softwareReplaces => _s.softwareReplaces;
  static String get softwareReleaseDay => _s.softwareReleaseDay;
  static String get softwarePlanned => _s.softwarePlanned;
  static String get softwareReleased => _s.softwareReleased;
  static String get softwareSeverity => _s.softwareSeverity;
  static String get softwareSevere => _s.softwareSevere;
  static String get softwareMedium => _s.softwareMedium;
  static String get softwareMinor => _s.softwareMinor;
  static String get softwareOpen => _s.softwareOpen;
  static String get softwareSolved => _s.softwareSolved;
  static String get softwareRejected => _s.softwareRejected;
  static String get softwareNews => _s.softwareNews;
  static String get softwareRepeat => _s.softwareRepeat;
  static String get softwareCause => _s.softwareCause;
  static String get softwareOpenProblems => _s.softwareOpenProblems;
  static String get softwareDecided => _s.softwareDecided;
  static String get softwareUnexplained => _s.softwareUnexplained;
  static String get researchBody => _s.researchBody;
  static String get researchQuestions => _s.researchQuestions;
  static String get researchSource => _s.researchSource;
  static String get researchSources => _s.researchSources;
  static String get researchExperiment => _s.researchExperiment;
  static String get researchExperiments => _s.researchExperiments;
  static String get researchDraft => _s.researchDraft;
  static String get researchDrafts => _s.researchDrafts;
  static String get researchOpen => _s.researchOpen;
  static String get researchPartly => _s.researchPartly;
  static String get researchSettled => _s.researchSettled;
  static String get researchAnswer => _s.researchAnswer;
  static String get researchAgainst => _s.researchAgainst;
  static String get researchToRead => _s.researchToRead;
  static String get researchRead => _s.researchRead;
  static String get researchStart => _s.researchStart;
  static String get researchEnd => _s.researchEnd;
  static String get researchToPrepare => _s.researchToPrepare;
  static String get researchConcluded => _s.researchConcluded;
  static String get researchResult => _s.researchResult;
  static String get researchCited => _s.researchCited;
  static String get researchToWrite => _s.researchToWrite;
  static String get researchWriting => _s.researchWriting;
  static String get researchRevising => _s.researchRevising;
  static String get researchFinished => _s.researchFinished;
  static String get researchMethod => _s.researchMethod;
  static String get researchObservations => _s.researchObservations;
  static String get researchUnderWay => _s.researchUnderWay;
  static String get researchOpposing => _s.researchOpposing;
  static String get researchUnasked => _s.researchUnasked;
  static String get courseBody => _s.courseBody;
  static String get courseProgress => _s.courseProgress;
  static String get courseNext => _s.courseNext;
  static String get courseReview => _s.courseReview;
  static String get courseLesson => _s.courseLesson;
  static String get courseLessons => _s.courseLessons;
  static String get courseAssignment => _s.courseAssignment;
  static String get courseAssignments => _s.courseAssignments;
  static String get courseTopic => _s.courseTopic;
  static String get courseTopics => _s.courseTopics;
  static String get courseMaterial => _s.courseMaterial;
  static String get courseMaterials => _s.courseMaterials;
  static String get courseDue => _s.courseDue;
  static String get courseToAttend => _s.courseToAttend;
  static String get courseAttended => _s.courseAttended;
  static String get courseReviewed => _s.courseReviewed;
  static String get courseDoing => _s.courseDoing;
  static String get courseHandedIn => _s.courseHandedIn;
  static String get courseGrade => _s.courseGrade;
  static String get courseUnderstood => _s.courseUnderstood;
  static String get courseNo => _s.courseNo;
  static String get coursePartly => _s.coursePartly;
  static String get courseYes => _s.courseYes;
  static String get courseNeeds => _s.courseNeeds;
  static String get projectTypeOwnAbout => _s.projectTypeOwnAbout;
  static String get projectWillCreate => _s.projectWillCreate;
  static String projectWordsOf(int words, int goal) =>
      _s.projectWordsOf(words, goal);
  static String get projectsEmpty => _s.projectsEmpty;
  static String get projectsEmptyHint => _s.projectsEmptyHint;
  static String get projectsFolderTitle => _s.projectsFolderTitle;
  static String get projectsFolderSubtitle => _s.projectsFolderSubtitle;
  static String sheetNoTemplate(String kind) => _s.sheetNoTemplate(kind);
  static String get sheetBrokenTemplate => _s.sheetBrokenTemplate;
  static String get sheetOpenTemplate => _s.sheetOpenTemplate;
  static String get manuscriptColumns => _s.manuscriptColumns;
  static String get manuscriptList => _s.manuscriptList;
  static String get manuscriptOrder => _s.manuscriptOrder;
  static String get manuscriptGroup => _s.manuscriptGroup;
  static String get manuscriptNoGroup => _s.manuscriptNoGroup;
  static String get manuscriptChapter => _s.manuscriptChapter;
  static String get manuscriptWords => _s.manuscriptWords;
  static String get manuscriptAddChapter => _s.manuscriptAddChapter;
  static String get manuscriptChapterHint => _s.manuscriptChapterHint;
  static String get manuscriptDeleteChapter => _s.manuscriptDeleteChapter;
  static String get manuscriptTakeOut => _s.manuscriptTakeOut;
  static String get manuscriptNotPlaced => _s.manuscriptNotPlaced;
  static String get manuscriptNotPlacedAbout => _s.manuscriptNotPlacedAbout;
  static String get showManuscriptTooltip => _s.showManuscriptTooltip;
  static String get whiteboardFromProject => _s.whiteboardFromProject;
  static String get whiteboardOnlyAbsent => _s.whiteboardOnlyAbsent;
  static String get whiteboardTurnInto => _s.whiteboardTurnInto;
  static String get whiteboardPlainNote => _s.whiteboardPlainNote;
  static String get whiteboardLayOutScenes => _s.whiteboardLayOutScenes;
  static String get overviewLast => _s.overviewLast;
  static String get overviewChecks => _s.overviewChecks;
  static String get overviewCustomise => _s.overviewCustomise;
  static String get overviewAddPanel => _s.overviewAddPanel;
  static String get overviewFromNotes => _s.overviewFromNotes;
  static String get overviewFromScratch => _s.overviewFromScratch;
  static String get overviewOwnView => _s.overviewOwnView;
  static String get overviewOwnText => _s.overviewOwnText;
  static String get overviewPresent => _s.overviewPresent;
  static String get overviewStandard => _s.overviewStandard;
  static String get overviewHalf => _s.overviewHalf;
  static String get overviewFull => _s.overviewFull;
  static String get viewEdit => _s.viewEdit;
  static String get viewInsert => _s.viewInsert;
  static String get viewHow => _s.viewHow;
  static String get viewParts => _s.viewParts;
  static String get viewCounts => _s.viewCounts;
  static String get viewHintTable => _s.viewHintTable;
  static String get viewHintCards => _s.viewHintCards;
  static String get viewHintColumns => _s.viewHintColumns;
  static String get viewHintCounts => _s.viewHintCounts;
  static String get viewHintProgress => _s.viewHintProgress;
  static String get viewHintProjects => _s.viewHintProjects;
  static String get viewHintChapters => _s.viewHintChapters;
  static String get viewHintTimeline => _s.viewHintTimeline;
  static String get viewHintChecks => _s.viewHintChecks;
  static String get viewWhich => _s.viewWhich;
  static String get viewWhichHint => _s.viewWhichHint;
  static String get viewAddCondition => _s.viewAddCondition;
  static String get viewIs => _s.viewIs;
  static String get viewIsNot => _s.viewIsNot;
  static String get viewHas => _s.viewHas;
  static String get viewLacks => _s.viewLacks;
  static String get viewRest => _s.viewRest;
  static String get viewRestHint => _s.viewRestHint;
  static String get viewWhere => _s.viewWhere;
  static String get viewHere => _s.viewHere;
  static String get viewEverywhere => _s.viewEverywhere;
  static String get viewSees => _s.viewSees;
  static String get viewSeesHint => _s.viewSeesHint;
  static String get viewOrder => _s.viewOrder;
  static String get viewNoGroup => _s.viewNoGroup;
  static String get viewNoSort => _s.viewNoSort;
  static String get viewMost => _s.viewMost;
  static String get viewGroupHint => _s.viewGroupHint;
  static String get viewShowText => _s.viewShowText;
  static String get viewFix => _s.viewFix;
  static String get formatPanelNoView => _s.formatPanelNoView;
  static String get viewNoProject => _s.viewNoProject;
  static String get projectTypesTitle => _s.projectTypesTitle;
  static String get projectTypesAbout => _s.projectTypesAbout;
  static String get projectOverview => _s.projectOverview;
  static String get typeOverviewAbout => _s.typeOverviewAbout;
  static String get typeOverviewNotesOf => _s.typeOverviewNotesOf;
  static String get kindNewAbout => _s.kindNewAbout;
  static String get kindOne => _s.kindOne;
  static String get kindOneHint => _s.kindOneHint;
  static String get kindMany => _s.kindMany;
  static String get kindManyHint => _s.kindManyHint;
  static String get kindInOverview => _s.kindInOverview;
  static String get kindInOverviewHint => _s.kindInOverviewHint;
  static String get kindInProjects => _s.kindInProjects;
  static String get kindInProjectsHint => _s.kindInProjectsHint;
  static String get fieldNameHint => _s.fieldNameHint;
  static String get fieldTextHint => _s.fieldTextHint;
  static String get fieldNumberHint => _s.fieldNumberHint;
  static String get fieldDateHint => _s.fieldDateHint;
  static String get fieldStoryDateHint => _s.fieldStoryDateHint;
  static String get fieldBooleanHint => _s.fieldBooleanHint;
  static String get fieldPictureHint => _s.fieldPictureHint;
  static String get fieldFileHint => _s.fieldFileHint;
  static String get fieldChoiceHint => _s.fieldChoiceHint;
  static String get fieldLinkHint => _s.fieldLinkHint;
  static String get fieldLinksHint => _s.fieldLinksHint;
  static String get fieldChoicesHint => _s.fieldChoicesHint;
  static String get fieldChoiceAdd => _s.fieldChoiceAdd;
  static String get fieldListHint => _s.fieldListHint;
  static String get fieldTimelineHint => _s.fieldTimelineHint;
  static String get fieldWhiteboardHint => _s.fieldWhiteboardHint;
  static String get fieldSheetHint => _s.fieldSheetHint;
  static String get fieldExample => _s.fieldExample;
  static String get fieldWritten => _s.fieldWritten;
  static String get typeIntro => _s.typeIntro;
  static String get typeIntroOverview => _s.typeIntroOverview;
  static String get typeIntroKinds => _s.typeIntroKinds;
  static String get typeIntroKindsHint => _s.typeIntroKindsHint;
  static String get typeIntroFieldsHint => _s.typeIntroFieldsHint;
  static String get guideOpen => _s.guideOpen;
  static String get projectKindAdd => _s.projectKindAdd;
  static String get projectTypeNews => _s.projectTypeNews;
  static String get projectTypeNewsAbout => _s.projectTypeNewsAbout;
  static String get fieldStoryDate => _s.fieldStoryDate;
  static String get fieldPicture => _s.fieldPicture;
  static String get fieldFile => _s.fieldFile;
  static String get fileFromDevice => _s.fileFromDevice;
  static String get fieldChoice => _s.fieldChoice;
  static String get fieldLink => _s.fieldLink;
  static String get fieldLinks => _s.fieldLinks;
  static String get fieldChoices => _s.fieldChoices;
  static String get fieldLinkAny => _s.fieldLinkAny;
  static String get fieldShownIn => _s.fieldShownIn;
  static String get fieldRenameNotes => _s.fieldRenameNotes;
  static String get projectPartOf => _s.projectPartOf;
  static String get overviewMisplaced => _s.overviewMisplaced;
  static String get overviewLoose => _s.overviewLoose;
  static String get overviewAlone => _s.overviewAlone;
  static String get manuscriptSceneTitles => _s.manuscriptSceneTitles;
  static String get manuscriptGone => _s.manuscriptGone;
  static String get storyRealCalendar => _s.storyRealCalendar;
  static String get storyNewCalendar => _s.storyNewCalendar;
  static String get storyMainCalendar => _s.storyMainCalendar;
  static String get storyMakeMain => _s.storyMakeMain;
  static String get storyOtherCalendar => _s.storyOtherCalendar;
  static String get storyMonths => _s.storyMonths;
  static String get storyAddMonth => _s.storyAddMonth;
  static String get storyMonthBroken => _s.storyMonthBroken;
  static String get storyDays => _s.storyDays;
  static String get storyLeapDays => _s.storyLeapDays;
  static String get storyLeapEvery => _s.storyLeapEvery;
  static String get storyWeek => _s.storyWeek;
  static String get storyEra => _s.storyEra;
  static String get storyEraBefore => _s.storyEraBefore;
  static String get storyFirstDay => _s.storyFirstDay;
  static String get storySharedDay => _s.storySharedDay;
  static String get storySameDays => _s.storySameDays;
  static String get storyTime => _s.storyTime;
  static String get storyOutside => _s.storyOutside;
  static String get storyDatesMoved => _s.storyDatesMoved;
  static String get storyDatesLeave => _s.storyDatesLeave;
  static String get storyDatesMove => _s.storyDatesMove;
  static String get timelineTitle => _s.timelineTitle;
  static String get timelineChronology => _s.timelineChronology;
  static String get timelinePlot => _s.timelinePlot;
  static String get timelineCompact => _s.timelineCompact;
  static String get timelineToScale => _s.timelineToScale;
  static String get timelineOutOfOrder => _s.timelineOutOfOrder;
  static String get timelineNoDate => _s.timelineNoDate;
  static String get timelineAbout => _s.timelineAbout;
  static String get timelineChanged => _s.timelineChanged;
  static String get timelineBoth => _s.timelineBoth;
  static String get timelinePresent => _s.timelinePresent;
  static String get timelineTwice => _s.timelineTwice;
  static String get timelineSetTime => _s.timelineSetTime;
  static String get timelineRows => _s.timelineRows;
  static String get timelineAllRows => _s.timelineAllRows;
  static String get novelUntil => _s.novelUntil;
  static String get novelWhen => _s.novelWhen;
  static String get novelPov => _s.novelPov;
  static String get novelStatus => _s.novelStatus;
  static String get novelPortrait => _s.novelPortrait;
  static String get novelRole => _s.novelRole;
  static String get novelAge => _s.novelAge;
  static String get novelBorn => _s.novelBorn;
  static String get novelHome => _s.novelHome;
  static String get novelWants => _s.novelWants;
  static String get novelFears => _s.novelFears;
  static String get novelTies => _s.novelTies;
  static String get novelPicture => _s.novelPicture;
  static String get novelIdea => _s.novelIdea;
  static String get novelDraft => _s.novelDraft;
  static String get novelRevision => _s.novelRevision;
  static String get novelDone => _s.novelDone;
  static String get novelProtagonist => _s.novelProtagonist;
  static String get novelAlly => _s.novelAlly;
  static String get novelAntagonist => _s.novelAntagonist;
  static String get novelSpeaks => _s.novelSpeaks;
  static String get novelChanges => _s.novelChanges;
  static String templateProblemFieldEmpty(String name) =>
      _s.templateProblemFieldEmpty(name);
  static String templateProblemFieldKind(String name, String kinds) =>
      _s.templateProblemFieldKind(name, kinds);
  static String templateProblemFieldSetting(String name, String settings) =>
      _s.templateProblemFieldSetting(name, settings);
  static String get templateProblemFieldChoice => _s.templateProblemFieldChoice;
  static String get newWhiteboardHere => _s.newWhiteboardHere;
  static String get newWhiteboardTitle => _s.newWhiteboardTitle;
  static String get newWhiteboardDefault => _s.newWhiteboardDefault;
  static String get whiteboardChangedSize => _s.whiteboardChangedSize;
  static String get whiteboardChangedText => _s.whiteboardChangedText;
  static String get whiteboardChangedColor => _s.whiteboardChangedColor;
  static String get whiteboardChangedName => _s.whiteboardChangedName;
  static String get whiteboardChangedFile => _s.whiteboardChangedFile;
  static String get whiteboardChangedPart => _s.whiteboardChangedPart;
  static String get whiteboardChangedAddress => _s.whiteboardChangedAddress;
  static String get whiteboardChangedBackground =>
      _s.whiteboardChangedBackground;
  static String get whiteboardChangedKind => _s.whiteboardChangedKind;
  static String get whiteboardChangedOther => _s.whiteboardChangedOther;
  static String get whiteboardChangedLabel => _s.whiteboardChangedLabel;
  static String get whiteboardChangedCards => _s.whiteboardChangedCards;
  static String get whiteboardChangedEnds => _s.whiteboardChangedEnds;
  static String get whiteboardEmpty => _s.whiteboardEmpty;
  static String get whiteboardUnreadable => _s.whiteboardUnreadable;
  static String whiteboardKeptTwice(String name) =>
      _s.whiteboardKeptTwice(name);
  static String get whiteboardChangedOnDisk => _s.whiteboardChangedOnDisk;
  static String get whiteboardSaveFailed => _s.whiteboardSaveFailed;
  static String get whiteboardGone => _s.whiteboardGone;
  static String get whiteboardSaveAgain => _s.whiteboardSaveAgain;
  static String get whiteboardAddText => _s.whiteboardAddText;
  static String get whiteboardFit => _s.whiteboardFit;
  static String get whiteboardCards => _s.whiteboardCards;
  static String get whiteboardArrows => _s.whiteboardArrows;
  static String get whiteboardTurnUndoNotice => _s.whiteboardTurnUndoNotice;
  static String get whiteboardIdTwice => _s.whiteboardIdTwice;
  static String get whiteboardOutsideGroups => _s.whiteboardOutsideGroups;
  static String get whiteboardNoteMissing => _s.whiteboardNoteMissing;
  static String get whiteboardLookFor => _s.whiteboardLookFor;
  static String whiteboardInGroup(String group) => _s.whiteboardInGroup(group);
  static String whiteboardArrowTo(String names) => _s.whiteboardArrowTo(names);
  static String whiteboardArrowFrom(String names) =>
      _s.whiteboardArrowFrom(names);
  static String whiteboardArrowBoth(String names) =>
      _s.whiteboardArrowBoth(names);
  static String whiteboardArrowLine(String names) =>
      _s.whiteboardArrowLine(names);
  static String get whiteboardConnectCard => _s.whiteboardConnectCard;
  static String get whiteboardMoveToGroup => _s.whiteboardMoveToGroup;
  static String get whiteboardAddToGroup => _s.whiteboardAddToGroup;
  static String get whiteboardAddHere => _s.whiteboardAddHere;
  static String get whiteboardAddLibraryNote => _s.whiteboardAddLibraryNote;
  static String get whiteboardAddSystemFile => _s.whiteboardAddSystemFile;
  static String get whiteboardAddFromLibrary => _s.whiteboardAddFromLibrary;
  static String get whiteboardFindFile => _s.whiteboardFindFile;
  static String get whiteboardAlreadyHere => _s.whiteboardAlreadyHere;
  static String get whiteboardEditText => _s.whiteboardEditText;
  static String get whiteboardFileMissing => _s.whiteboardFileMissing;
  static String get whiteboardKindText => _s.whiteboardKindText;
  static String get whiteboardKindNote => _s.whiteboardKindNote;
  static String get whiteboardKindPicture => _s.whiteboardKindPicture;
  static String get whiteboardKindBook => _s.whiteboardKindBook;
  static String get whiteboardKindPdf => _s.whiteboardKindPdf;
  static String get whiteboardKindComic => _s.whiteboardKindComic;
  static String get whiteboardKindAudio => _s.whiteboardKindAudio;
  static String get whiteboardKindVideo => _s.whiteboardKindVideo;
  static String get whiteboardKindWhiteboard => _s.whiteboardKindWhiteboard;
  static String get whiteboardKindFile => _s.whiteboardKindFile;
  static String get whiteboardKindPage => _s.whiteboardKindPage;
  static String get whiteboardKindGroup => _s.whiteboardKindGroup;
  static String get whiteboardKindOther => _s.whiteboardKindOther;
  static String get whiteboardEmptyText => _s.whiteboardEmptyText;
  static String get whiteboardUnnamedGroup => _s.whiteboardUnnamedGroup;
  static String get whiteboardOpenAddressTitle => _s.whiteboardOpenAddressTitle;
  static String get whiteboardOpenAddressBody => _s.whiteboardOpenAddressBody;
  static String get whiteboardConnectPrompt => _s.whiteboardConnectPrompt;
  static String get whiteboardAddCard => _s.whiteboardAddCard;
  static String get whiteboardGroupName => _s.whiteboardGroupName;
  static String get whiteboardArrowLabel => _s.whiteboardArrowLabel;
  static String whiteboardArrowFromTo(String from, String to) =>
      _s.whiteboardArrowFromTo(from, to);
  static String get whiteboardArrowHeadStart => _s.whiteboardArrowHeadStart;
  static String get whiteboardArrowHeadEnd => _s.whiteboardArrowHeadEnd;
  static String get whiteboardConnect => _s.whiteboardConnect;
  static String whiteboardConnectFrom(String name) =>
      _s.whiteboardConnectFrom(name);
  static String get whiteboardBringToFront => _s.whiteboardBringToFront;
  static String get whiteboardSendToBack => _s.whiteboardSendToBack;
  static String get whiteboardTurnIntoNote => _s.whiteboardTurnIntoNote;
  static String get whiteboardCopyCards => _s.whiteboardCopyCards;
  static String get whiteboardPaste => _s.whiteboardPaste;
  static String get whiteboardColorCyan => _s.whiteboardColorCyan;
  static String get whiteboardChooseText => _s.whiteboardChooseText;
  static String whiteboardTextsTwice(int count) =>
      _s.whiteboardTextsTwice(count);
  static String whiteboardChosen(int count) => _s.whiteboardChosen(count);
  static String get whiteboardFirstText => _s.whiteboardFirstText;
  static String get whiteboardSecondText => _s.whiteboardSecondText;
  static String get whiteboardMergedAlready => _s.whiteboardMergedAlready;
  static String get whiteboardFromElsewhere => _s.whiteboardFromElsewhere;
  static String get whiteboardExportPdf => _s.whiteboardExportPdf;
  static String get whiteboardZoomTo100 => _s.whiteboardZoomTo100;
  static String get whiteboardNameNewNote => _s.whiteboardNameNewNote;
  static String get whiteboardWebAddress => _s.whiteboardWebAddress;
  static String get whiteboardSelectionLabel => _s.whiteboardSelectionLabel;
  static String get kanbanColumnTodo => _s.kanbanColumnTodo;
  static String get kanbanColumnDoing => _s.kanbanColumnDoing;
  static String get kanbanColumnDone => _s.kanbanColumnDone;
  static String get showKanbanTooltip => _s.showKanbanTooltip;
  static String get kanbanAddCard => _s.kanbanAddCard;
  static String get kanbanAddColumn => _s.kanbanAddColumn;
  static String get kanbanCardHint => _s.kanbanCardHint;
  static String get kanbanColumnHint => _s.kanbanColumnHint;
  static String get kanbanCardActions => _s.kanbanCardActions;
  static String get kanbanColumnActions => _s.kanbanColumnActions;
  static String get kanbanDeleteColumn => _s.kanbanDeleteColumn;
  static String get kanbanMoveLeft => _s.kanbanMoveLeft;
  static String get kanbanMoveRight => _s.kanbanMoveRight;
  static String get kanbanMoveUp => _s.kanbanMoveUp;
  static String get kanbanMoveDown => _s.kanbanMoveDown;
  static String kanbanCardLabel(int position, int total, String column) =>
      _s.kanbanCardLabel(position, total, column);
  static String kanbanMovedTo(String column, int position, int total) =>
      _s.kanbanMovedTo(column, position, total);
  static String get kanbanMoveTo => _s.kanbanMoveTo;
  static String get kanbanLongPressHint => _s.kanbanLongPressHint;
  static String get kanbanEmptyColumn => _s.kanbanEmptyColumn;
  static String get kanbanEditCard => _s.kanbanEditCard;
  static String get kanbanSetLimit => _s.kanbanSetLimit;
  static String get kanbanClearLimit => _s.kanbanClearLimit;
  static String get kanbanLimitHint => _s.kanbanLimitHint;
  static String get kanbanCollapseColumn => _s.kanbanCollapseColumn;
  static String get kanbanExpandColumn => _s.kanbanExpandColumn;
  static String get kanbanUnsorted => _s.kanbanUnsorted;
  static String get kanbanQueryNoColumns => _s.kanbanQueryNoColumns;
  static String kanbanQueryEmpty(String tag) => _s.kanbanQueryEmpty(tag);
  static String taskLinkOpenTooltip(String path) =>
      _s.taskLinkOpenTooltip(path);
  static String get tasksForNoteTitle => _s.tasksForNoteTitle;
  static String get tasksForNoteEmpty => _s.tasksForNoteEmpty;
  static String get tasksForNoteNew => _s.tasksForNoteNew;
  static String get tasksForNoteNewHere => _s.tasksForNoteNewHere;
  static String get moveToTasks => _s.moveToTasks;
  static String get moveToTasksConfirm => _s.moveToTasksConfirm;
  static String get movedToTasksOne => _s.movedToTasksOne;
  static String movedToTasks(int n) => _s.movedToTasks(n);
  static String get moveToTasksHasSubItems => _s.moveToTasksHasSubItems;
  static String get moveToTasksNeedsItem => _s.moveToTasksNeedsItem;
  static String get moveToTasksSubtitle => _s.moveToTasksSubtitle;
  static String get todoBlockTitle => _s.todoBlockTitle;
  static String get todoBlockLinkedHere => _s.todoBlockLinkedHere;
  static String todoBlockLinkedTo(String note) => _s.todoBlockLinkedTo(note);
  static String todoBlockProject(String name) => _s.todoBlockProject(name);
  static String todoBlockContext(String name) => _s.todoBlockContext(name);
  static String todoBlockTag(String name) => _s.todoBlockTag(name);
  static String viewNot(String what) => _s.viewNot(what);
  static String viewWith(String what) => _s.viewWith(what);
  static String viewWithout(String what) => _s.viewWithout(what);
  static String get todoBlockDueOverdue => _s.todoBlockDueOverdue;
  static String get todoBlockDueToday => _s.todoBlockDueToday;
  static String todoBlockDueWithin(int days) => _s.todoBlockDueWithin(days);
  static String todoBlockDueOn(String date) => _s.todoBlockDueOn(date);
  static String todoBlockDueBetween(String from, String to) =>
      _s.todoBlockDueBetween(from, to);
  static String todoBlockPriority(String range) => _s.todoBlockPriority(range);
  static String get todoBlockDoneOnly => _s.todoBlockDoneOnly;
  static String get todoBlockOpenAndDone => _s.todoBlockOpenAndDone;
  static String get todoBlockSortPriority => _s.todoBlockSortPriority;
  static String get todoBlockSortFile => _s.todoBlockSortFile;
  static String todoBlockUnknownKey(String key) => _s.todoBlockUnknownKey(key);
  static String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      _s.todoBlockUnknownKeySuggest(key, suggestion);
  static String todoBlockBadValue(String key, String value, String expected) =>
      _s.todoBlockBadValue(key, value, expected);
  static String todoBlockMissingValue(String key) =>
      _s.todoBlockMissingValue(key);
  static String get todoBlockNoColon => _s.todoBlockNoColon;
  static String todoBlockRepeatedKey(String key) =>
      _s.todoBlockRepeatedKey(key);
  static String todoBlockLine(int n) => _s.todoBlockLine(n);
  static String todoBlockNoNote(String name) => _s.todoBlockNoNote(name);
  static String todoBlockSeveralNotes(String name) =>
      _s.todoBlockSeveralNotes(name);

  static String recurDays(int n) => _s.recurDays(n);
  static String recurWeeks(int n) => _s.recurWeeks(n);
  static String recurMonths(int n) => _s.recurMonths(n);
  static String recurYears(int n) => _s.recurYears(n);
  static String recurBusinessDays(int n) => _s.recurBusinessDays(n);
  static String recurOnWeekdays(String rule, String days) =>
      _s.recurOnWeekdays(rule, days);
  static String recurNthWeekday(String rule, int nth, int weekday) =>
      _s.recurNthWeekday(rule, nth, weekday);
  static String recurFromDue(String rule) => _s.recurFromDue(rule);
  static String get todoRepeat => _s.todoRepeat;
  static String get todoRepeatNever => _s.todoRepeatNever;
  static String get todoRepeatCustom => _s.todoRepeatCustom;
  static String get recurEvery => _s.recurEvery;
  static String get recurUnitDays => _s.recurUnitDays;
  static String get recurUnitWeeks => _s.recurUnitWeeks;
  static String get recurUnitMonths => _s.recurUnitMonths;
  static String get recurUnitYears => _s.recurUnitYears;
  static String get recurFromDueDate => _s.recurFromDueDate;
  static String get recurFromCompletion => _s.recurFromCompletion;

  // Settings: dictionaries (#1382).
  static String get settingsSectionDictionaries =>
      _s.settingsSectionDictionaries;
  static String get dictionariesIntro => _s.dictionariesIntro;
  static String get dictionariesInstalled => _s.dictionariesInstalled;
  static String get dictionariesDownload => _s.dictionariesDownload;
  static String get dictionariesSearchHint => _s.dictionariesSearchHint;
  static String get dictionariesNoneInstalled => _s.dictionariesNoneInstalled;
  static String get dictionariesUnavailable => _s.dictionariesUnavailable;
  static String get dictionariesNoMatch => _s.dictionariesNoMatch;
  static String get dictionariesAllInstalled => _s.dictionariesAllInstalled;
  static String dictionaryDefinitions(String language) =>
      _s.dictionaryDefinitions(language);
  static String dictionaryServes(String languages) =>
      _s.dictionaryServes(languages);
  static String dictionaryDeleteTitle(String language) =>
      _s.dictionaryDeleteTitle(language);
  static String dictionaryDeleteBody(String size) =>
      _s.dictionaryDeleteBody(size);
  static String get dictionaryUnpacking => _s.dictionaryUnpacking;
  static String dictionaryIndexing(int percent) =>
      _s.dictionaryIndexing(percent);
  static String dictionaryUnusable(String reason) =>
      _s.dictionaryUnusable(reason);
  static String dictionaryRemoveFailed(String language, String reason) =>
      _s.dictionaryRemoveFailed(language, reason);
  static String get dictionaryPdfLanguageTitle => _s.dictionaryPdfLanguageTitle;
  static String get dictionaryPdfLanguageNote => _s.dictionaryPdfLanguageNote;
  static String get dictionaryNotice => _s.dictionaryNotice;
  static String get dictionaryLicense => _s.dictionaryLicense;
  static String dictionaryIndexFailed(String reason) =>
      _s.dictionaryIndexFailed(reason);

  // Look up (#1383).
  static String get lookUpAction => _s.lookUpAction;
  static String get lookUpSelectWord => _s.lookUpSelectWord;
  static String get lookUpCopy => _s.lookUpCopy;
  static String get lookUpAnnotate => _s.lookUpAnnotate;
  static String get lookUpLanguageTitle => _s.lookUpLanguageTitle;
  static String get lookUpBack => _s.lookUpBack;
  static String lookUpFromForm(String form) => _s.lookUpFromForm(form);
  static String lookUpFromFormTags(String form, String tags) =>
      _s.lookUpFromFormTags(form, tags);
  static String lookUpFormOf(String tags, String lemma) =>
      _s.lookUpFormOf(tags, lemma);
  static String lookUpFormOfPlain(String lemma) => _s.lookUpFormOfPlain(lemma);
  static String get lookUpForms => _s.lookUpForms;
  static String lookUpAlsoSpelled(String spelling) =>
      _s.lookUpAlsoSpelled(spelling);
  static String get lookUpDefinitionEnglish => _s.lookUpDefinitionEnglish;
  static String get lookUpDidYouMean => _s.lookUpDidYouMean;
  static String get lookUpNearby => _s.lookUpNearby;
  static String lookUpNoDefinition(String language) =>
      _s.lookUpNoDefinition(language);
  static String lookUpNotFound(String language) => _s.lookUpNotFound(language);
  static String lookUpNoPack(String language) => _s.lookUpNoPack(language);
  static String lookUpDownloadPack(String language, String size) =>
      _s.lookUpDownloadPack(language, size);
  static String get lookUpOrChangeLanguage => _s.lookUpOrChangeLanguage;
  static String lookUpNoPackOffered(String language) =>
      _s.lookUpNoPackOffered(language);
  static String lookUpUnavailable(String language) =>
      _s.lookUpUnavailable(language);
  static String get lookUpOpenSettings => _s.lookUpOpenSettings;
  static Map<String, String> get lookUpGrammar => _s.lookUpGrammar;
  static String get shortcutReaderSection => _s.shortcutReaderSection;

  static String get diagramBuilderTitleFlowchart =>
      _s.diagramBuilderTitleFlowchart;
  static String get diagramBuilderTitleSequence =>
      _s.diagramBuilderTitleSequence;
  static String get diagramBuilderTitlePie => _s.diagramBuilderTitlePie;
  static String get diagramBuilderTitleMindMap => _s.diagramBuilderTitleMindMap;
  static String get diagramBuilderEditTitleMindMap =>
      _s.diagramBuilderEditTitleMindMap;
  static String diagramBuilderSummaryMindMap(int topics) =>
      _s.diagramBuilderSummaryMindMap(topics);
  static String get diagramBuilderAddTopicUnder =>
      _s.diagramBuilderAddTopicUnder;
  static String get diagramBuilderAddTopicBeside =>
      _s.diagramBuilderAddTopicBeside;
  static String get diagramBuilderDeleteTopicTitle =>
      _s.diagramBuilderDeleteTopicTitle;
  static String diagramBuilderDeleteTopicBody(int count) =>
      _s.diagramBuilderDeleteTopicBody(count);
  static String get diagramBuilderShapePlain => _s.diagramBuilderShapePlain;
  static String get diagramBuilderShapeCloud => _s.diagramBuilderShapeCloud;
  static String get diagramBuilderShapeBang => _s.diagramBuilderShapeBang;
  static String get diagramBuilderTitleGantt => _s.diagramBuilderTitleGantt;
  static String get diagramBuilderEditTitleGantt =>
      _s.diagramBuilderEditTitleGantt;
  static String diagramBuilderSummaryGantt(int tasks) =>
      _s.diagramBuilderSummaryGantt(tasks);
  static String get diagramBuilderEmptyGantt => _s.diagramBuilderEmptyGantt;
  static String get diagramBuilderAddTask => _s.diagramBuilderAddTask;
  static String get diagramBuilderAddTaskAfter => _s.diagramBuilderAddTaskAfter;
  static String get diagramBuilderTaskStarts => _s.diagramBuilderTaskStarts;
  static String get diagramBuilderTaskEnds => _s.diagramBuilderTaskEnds;
  static String get diagramBuilderTaskPrevious => _s.diagramBuilderTaskPrevious;
  static String get diagramBuilderTaskOnDate => _s.diagramBuilderTaskOnDate;
  static String diagramBuilderTaskUntil(String name) =>
      _s.diagramBuilderTaskUntil(name);
  static String get diagramBuilderTaskLasts => _s.diagramBuilderTaskLasts;
  static String get diagramBuilderTaskHours => _s.diagramBuilderTaskHours;
  static String get diagramBuilderTaskMinutes => _s.diagramBuilderTaskMinutes;
  static String diagramBuilderTaskDateInvalid(String format) =>
      _s.diagramBuilderTaskDateInvalid(format);
  static String get diagramBuilderTaskProgress => _s.diagramBuilderTaskProgress;
  static String get diagramBuilderTaskPlanned => _s.diagramBuilderTaskPlanned;
  static String get diagramBuilderTaskActive => _s.diagramBuilderTaskActive;
  static String get diagramBuilderTaskDone => _s.diagramBuilderTaskDone;
  static String get diagramBuilderTaskCritical => _s.diagramBuilderTaskCritical;
  static String get diagramBuilderTaskMilestone =>
      _s.diagramBuilderTaskMilestone;
  static String get diagramBuilderDaysOff => _s.diagramBuilderDaysOff;
  static String get diagramBuilderDayOff => _s.diagramBuilderDayOff;
  static String get diagramBuilderAxisFormat => _s.diagramBuilderAxisFormat;
  static String get diagramBuilderTitleTimeline =>
      _s.diagramBuilderTitleTimeline;
  static String get diagramBuilderEditTitleTimeline =>
      _s.diagramBuilderEditTitleTimeline;
  static String diagramBuilderSummaryTimeline(int periods, int events) =>
      _s.diagramBuilderSummaryTimeline(periods, events);
  static String get diagramBuilderEmptyTimeline =>
      _s.diagramBuilderEmptyTimeline;
  static String get diagramBuilderAddPeriod => _s.diagramBuilderAddPeriod;
  static String get diagramBuilderDeletePeriodTitle =>
      _s.diagramBuilderDeletePeriodTitle;
  static String diagramBuilderDeletePeriodBody(int count) =>
      _s.diagramBuilderDeletePeriodBody(count);
  static String get diagramBuilderTitleState => _s.diagramBuilderTitleState;
  static String get diagramBuilderEditTitleState =>
      _s.diagramBuilderEditTitleState;
  static String diagramBuilderSummaryState(int states, int arrows) =>
      _s.diagramBuilderSummaryState(states, arrows);
  static String get diagramBuilderEmptyState => _s.diagramBuilderEmptyState;
  static String diagramBuilderStatesTab(int count) =>
      _s.diagramBuilderStatesTab(count);
  static String get diagramBuilderAddState => _s.diagramBuilderAddState;
  static String get diagramBuilderAddStateAfter =>
      _s.diagramBuilderAddStateAfter;
  static String get diagramBuilderAddStateBeside =>
      _s.diagramBuilderAddStateBeside;
  static String get diagramBuilderShapeStart => _s.diagramBuilderShapeStart;
  static String get diagramBuilderShapeEnd => _s.diagramBuilderShapeEnd;
  static String get diagramBuilderShapeFork => _s.diagramBuilderShapeFork;
  static String get diagramBuilderNoStates => _s.diagramBuilderNoStates;
  static String get diagramBuilderNoStateArrows =>
      _s.diagramBuilderNoStateArrows;
  static String get diagramBuilderDeleteStateTitle =>
      _s.diagramBuilderDeleteStateTitle;
  static String diagramBuilderGroupStates(int count) =>
      _s.diagramBuilderGroupStates(count);
  static String get diagramBuilderNoStateGroups =>
      _s.diagramBuilderNoStateGroups;
  static String diagramBuilderNoteOn(String name) =>
      _s.diagramBuilderNoteOn(name);
  static String get diagramBuilderClose => _s.diagramBuilderClose;
  static String get diagramBuilderInsert => _s.diagramBuilderInsert;
  static String get diagramBuilderDiscardTitle => _s.diagramBuilderDiscardTitle;
  static String get diagramBuilderDiscardBody => _s.diagramBuilderDiscardBody;
  static String get diagramBuilderDiscard => _s.diagramBuilderDiscard;
  static String get diagramBuilderKeepEditing => _s.diagramBuilderKeepEditing;
  static String get diagramBuilderPreviewCaption =>
      _s.diagramBuilderPreviewCaption;
  static String get diagramBuilderMermaidText => _s.diagramBuilderMermaidText;
  static String get diagramBuilderFit => _s.diagramBuilderFit;
  static String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      _s.diagramBuilderSummaryFlowchart(steps, arrows);
  static String diagramBuilderSummarySequence(int participants, int items) =>
      _s.diagramBuilderSummarySequence(participants, items);
  static String diagramBuilderSummaryPie(int slices) =>
      _s.diagramBuilderSummaryPie(slices);
  static String get diagramBuilderEmptyFlowchart =>
      _s.diagramBuilderEmptyFlowchart;
  static String get diagramBuilderEmptySequence =>
      _s.diagramBuilderEmptySequence;
  static String get diagramBuilderEmptyPie => _s.diagramBuilderEmptyPie;
  static String get diagramBuilderCannotDraw => _s.diagramBuilderCannotDraw;
  static String get diagramBuilderMore => _s.diagramBuilderMore;
  static String get diagramBuilderDragHandle => _s.diagramBuilderDragHandle;
  static String get diagramBuilderLabel => _s.diagramBuilderLabel;
  static String get diagramBuilderText => _s.diagramBuilderText;
  static String get diagramBuilderFrom => _s.diagramBuilderFrom;
  static String get diagramBuilderTo => _s.diagramBuilderTo;
  static String get diagramBuilderTitle => _s.diagramBuilderTitle;
  static String get diagramBuilderShowValues => _s.diagramBuilderShowValues;
  static String get diagramBuilderSlices => _s.diagramBuilderSlices;
  static String diagramBuilderTotal(String total) =>
      _s.diagramBuilderTotal(total);
  static String get diagramBuilderAddSlice => _s.diagramBuilderAddSlice;
  static String get diagramBuilderValue => _s.diagramBuilderValue;
  static String get diagramBuilderValueDown => _s.diagramBuilderValueDown;
  static String get diagramBuilderValueUp => _s.diagramBuilderValueUp;
  static String get diagramBuilderValueInvalid => _s.diagramBuilderValueInvalid;
  static String get diagramBuilderDirection => _s.diagramBuilderDirection;
  static String get diagramBuilderDirectionDown =>
      _s.diagramBuilderDirectionDown;
  static String get diagramBuilderDirectionRight =>
      _s.diagramBuilderDirectionRight;
  static String get diagramBuilderDirectionUp => _s.diagramBuilderDirectionUp;
  static String get diagramBuilderDirectionLeft =>
      _s.diagramBuilderDirectionLeft;
  static String diagramBuilderStepsTab(int count) =>
      _s.diagramBuilderStepsTab(count);
  static String diagramBuilderArrowsTab(int count) =>
      _s.diagramBuilderArrowsTab(count);
  static String get diagramBuilderAddStep => _s.diagramBuilderAddStep;
  static String get diagramBuilderAddChoice => _s.diagramBuilderAddChoice;
  static String get diagramBuilderAddArrow => _s.diagramBuilderAddArrow;
  static String get diagramBuilderShape => _s.diagramBuilderShape;
  static String get diagramBuilderShapeBox => _s.diagramBuilderShapeBox;
  static String get diagramBuilderShapeRounded => _s.diagramBuilderShapeRounded;
  static String get diagramBuilderShapePill => _s.diagramBuilderShapePill;
  static String get diagramBuilderShapeChoice => _s.diagramBuilderShapeChoice;
  static String get diagramBuilderShapeCircle => _s.diagramBuilderShapeCircle;
  static String get diagramBuilderNoSteps => _s.diagramBuilderNoSteps;
  static String get diagramBuilderNoArrows => _s.diagramBuilderNoArrows;
  static String get diagramBuilderDeleteStepTitle =>
      _s.diagramBuilderDeleteStepTitle;
  static String diagramBuilderDeleteStepBody(int arrows) =>
      _s.diagramBuilderDeleteStepBody(arrows);
  static String get diagramBuilderEdit => _s.diagramBuilderEdit;
  static String get diagramBuilderNewArrow => _s.diagramBuilderNewArrow;
  static String get diagramBuilderEditArrow => _s.diagramBuilderEditArrow;
  static String get diagramBuilderSwap => _s.diagramBuilderSwap;
  static String get diagramBuilderLine => _s.diagramBuilderLine;
  static String get diagramBuilderLineSolid => _s.diagramBuilderLineSolid;
  static String get diagramBuilderLineDotted => _s.diagramBuilderLineDotted;
  static String get diagramBuilderLineThick => _s.diagramBuilderLineThick;
  static String get diagramBuilderLineHidden => _s.diagramBuilderLineHidden;
  static String get diagramBuilderEnds => _s.diagramBuilderEnds;
  static String get diagramBuilderEndsArrow => _s.diagramBuilderEndsArrow;
  static String get diagramBuilderEndsBoth => _s.diagramBuilderEndsBoth;
  static String get diagramBuilderEndsNone => _s.diagramBuilderEndsNone;
  static String get diagramBuilderEndsCircle => _s.diagramBuilderEndsCircle;
  static String get diagramBuilderEndsCross => _s.diagramBuilderEndsCross;
  static String get diagramBuilderArrowAdd => _s.diagramBuilderArrowAdd;
  static String get diagramBuilderArrowSave => _s.diagramBuilderArrowSave;
  static String get diagramBuilderAddAfter => _s.diagramBuilderAddAfter;
  static String get diagramBuilderAddBeside => _s.diagramBuilderAddBeside;
  static String get diagramBuilderDrawingTab => _s.diagramBuilderDrawingTab;
  static String get diagramBuilderListTab => _s.diagramBuilderListTab;
  static String get diagramBuilderDragToConnect =>
      _s.diagramBuilderDragToConnect;
  static String get diagramBuilderAddParticipantAfter =>
      _s.diagramBuilderAddParticipantAfter;
  static String get diagramBuilderShapeDoubleCircle =>
      _s.diagramBuilderShapeDoubleCircle;
  static String get diagramBuilderShapeSubroutine =>
      _s.diagramBuilderShapeSubroutine;
  static String get diagramBuilderShapeDatabase =>
      _s.diagramBuilderShapeDatabase;
  static String get diagramBuilderShapeHexagon => _s.diagramBuilderShapeHexagon;
  static String get diagramBuilderShapeFlag => _s.diagramBuilderShapeFlag;
  static String get diagramBuilderShapeParallelogram =>
      _s.diagramBuilderShapeParallelogram;
  static String get diagramBuilderShapeParallelogramAlt =>
      _s.diagramBuilderShapeParallelogramAlt;
  static String get diagramBuilderShapeTrapezoid =>
      _s.diagramBuilderShapeTrapezoid;
  static String get diagramBuilderShapeTrapezoidAlt =>
      _s.diagramBuilderShapeTrapezoidAlt;
  static String get diagramBuilderColour => _s.diagramBuilderColour;
  static String get diagramBuilderColourNone => _s.diagramBuilderColourNone;
  static String get diagramBuilderColourGrey => _s.diagramBuilderColourGrey;
  static String get diagramBuilderColourRed => _s.diagramBuilderColourRed;
  static String get diagramBuilderColourOrange => _s.diagramBuilderColourOrange;
  static String get diagramBuilderColourYellow => _s.diagramBuilderColourYellow;
  static String get diagramBuilderColourGreen => _s.diagramBuilderColourGreen;
  static String get diagramBuilderColourTeal => _s.diagramBuilderColourTeal;
  static String get diagramBuilderColourBlue => _s.diagramBuilderColourBlue;
  static String get diagramBuilderColourPurple => _s.diagramBuilderColourPurple;
  static String get diagramBuilderColourOther => _s.diagramBuilderColourOther;
  static String get diagramBuilderColourCustom => _s.diagramBuilderColourCustom;
  static String diagramBuilderColourClass(String name) =>
      _s.diagramBuilderColourClass(name);
  static String diagramBuilderGroupsTab(int count) =>
      _s.diagramBuilderGroupsTab(count);
  static String get diagramBuilderGroup => _s.diagramBuilderGroup;
  static String get diagramBuilderGroupNone => _s.diagramBuilderGroupNone;
  static String get diagramBuilderGroupNew => _s.diagramBuilderGroupNew;
  static String diagramBuilderGroupSteps(int count) =>
      _s.diagramBuilderGroupSteps(count);
  static String get diagramBuilderNoGroups => _s.diagramBuilderNoGroups;
  static String get diagramBuilderDirectionAsChart =>
      _s.diagramBuilderDirectionAsChart;
  static String get diagramBuilderRemoveGroupTitle =>
      _s.diagramBuilderRemoveGroupTitle;
  static String diagramBuilderRemoveGroupBody(int arrows) =>
      _s.diagramBuilderRemoveGroupBody(arrows);
  static String get diagramBuilderEmptyGroupTitle =>
      _s.diagramBuilderEmptyGroupTitle;
  static String diagramBuilderEmptyGroupBody(int arrows) =>
      _s.diagramBuilderEmptyGroupBody(arrows);
  static String get diagramBuilderKept => _s.diagramBuilderKept;
  static String diagramBuilderKeptAfter(String name) =>
      _s.diagramBuilderKeptAfter(name);
  static String get diagramBuilderKeptAtStart => _s.diagramBuilderKeptAtStart;
  static String get diagramBuilderBlock => _s.diagramBuilderBlock;
  static String get diagramBuilderBlockAlt => _s.diagramBuilderBlockAlt;
  static String get diagramBuilderBlockOpt => _s.diagramBuilderBlockOpt;
  static String get diagramBuilderBlockLoop => _s.diagramBuilderBlockLoop;
  static String get diagramBuilderBlockPar => _s.diagramBuilderBlockPar;
  static String get diagramBuilderBlockCritical =>
      _s.diagramBuilderBlockCritical;
  static String get diagramBuilderBlockBreak => _s.diagramBuilderBlockBreak;
  static String get diagramBuilderBlockRect => _s.diagramBuilderBlockRect;
  static String get diagramBuilderBlockSection => _s.diagramBuilderBlockSection;
  static String get diagramBuilderBlockAddSection =>
      _s.diagramBuilderBlockAddSection;
  static String diagramBuilderBlockEnd(String block) =>
      _s.diagramBuilderBlockEnd(block);
  static String get diagramBuilderBlockWrap => _s.diagramBuilderBlockWrap;
  static String get diagramBuilderActivationStart =>
      _s.diagramBuilderActivationStart;
  static String get diagramBuilderActivationEnd =>
      _s.diagramBuilderActivationEnd;
  static String get diagramBuilderActivity => _s.diagramBuilderActivity;
  static String get diagramBuilderActivityNone => _s.diagramBuilderActivityNone;
  static String get diagramBuilderActivityReceiver =>
      _s.diagramBuilderActivityReceiver;
  static String get diagramBuilderActivitySender =>
      _s.diagramBuilderActivitySender;
  static String get diagramBuilderActivityStray =>
      _s.diagramBuilderActivityStray;
  static String get diagramBuilderNumbering => _s.diagramBuilderNumbering;
  static String get diagramBuilderNumberingOn => _s.diagramBuilderNumberingOn;
  static String get diagramBuilderNumberingOff => _s.diagramBuilderNumberingOff;
  static String get diagramBuilderNumberingStart =>
      _s.diagramBuilderNumberingStart;
  static String get diagramBuilderNumberingStep =>
      _s.diagramBuilderNumberingStep;
  static String get diagramBuilderBox => _s.diagramBuilderBox;
  static String get diagramBuilderBoxNone => _s.diagramBuilderBoxNone;
  static String get diagramBuilderBoxNew => _s.diagramBuilderBoxNew;
  static String get diagramBuilderParticipants => _s.diagramBuilderParticipants;
  static String get diagramBuilderParticipant => _s.diagramBuilderParticipant;
  static String get diagramBuilderActor => _s.diagramBuilderActor;
  static String get diagramBuilderName => _s.diagramBuilderName;
  static String get diagramBuilderMoveLeft => _s.diagramBuilderMoveLeft;
  static String get diagramBuilderMoveRight => _s.diagramBuilderMoveRight;
  static String get diagramBuilderRemoveParticipantTitle =>
      _s.diagramBuilderRemoveParticipantTitle;
  static String diagramBuilderRemoveParticipantBody(int count) =>
      _s.diagramBuilderRemoveParticipantBody(count);
  static String get diagramBuilderRemove => _s.diagramBuilderRemove;
  static String get diagramBuilderMessages => _s.diagramBuilderMessages;
  static String get diagramBuilderNoMessages => _s.diagramBuilderNoMessages;
  static String get diagramBuilderAddMessage => _s.diagramBuilderAddMessage;
  static String get diagramBuilderAddNote => _s.diagramBuilderAddNote;
  static String get diagramBuilderReply => _s.diagramBuilderReply;
  static String get diagramBuilderMessageKind => _s.diagramBuilderMessageKind;
  static String get diagramBuilderMsgRequest => _s.diagramBuilderMsgRequest;
  static String get diagramBuilderMsgLine => _s.diagramBuilderMsgLine;
  static String get diagramBuilderMsgDashedLine =>
      _s.diagramBuilderMsgDashedLine;
  static String get diagramBuilderMsgCross => _s.diagramBuilderMsgCross;
  static String get diagramBuilderMsgDashedCross =>
      _s.diagramBuilderMsgDashedCross;
  static String get diagramBuilderMsgAsync => _s.diagramBuilderMsgAsync;
  static String get diagramBuilderMsgDashedAsync =>
      _s.diagramBuilderMsgDashedAsync;
  static String get diagramBuilderNotePlacement =>
      _s.diagramBuilderNotePlacement;
  static String get diagramBuilderNoteLeft => _s.diagramBuilderNoteLeft;
  static String get diagramBuilderNoteRight => _s.diagramBuilderNoteRight;
  static String get diagramBuilderNoteOver => _s.diagramBuilderNoteOver;
  static String get diagramBuilderNoteAcross => _s.diagramBuilderNoteAcross;
  static String get diagramBuilderNoteAcrossNone =>
      _s.diagramBuilderNoteAcrossNone;

  static String get diagramBuilderEditTitleFlowchart =>
      _s.diagramBuilderEditTitleFlowchart;
  static String get diagramBuilderEditTitleSequence =>
      _s.diagramBuilderEditTitleSequence;
  static String get diagramBuilderEditTitlePie => _s.diagramBuilderEditTitlePie;
  static String get diagramBuilderSave => _s.diagramBuilderSave;
  static String get diagramEdit => _s.diagramEdit;
  static String get diagramEditAsText => _s.diagramEditAsText;
  static String get diagramSaveImage => _s.diagramSaveImage;
  static String get diagramRefusedTitle => _s.diagramRefusedTitle;
  static String diagramRefusedLine(int line, String reason) =>
      _s.diagramRefusedLine(line, reason);
  static String get diagramRefusedTooLarge => _s.diagramRefusedTooLarge;
  static String get diagramRefusedNested => _s.diagramRefusedNested;
  static String get diagramChangedTitle => _s.diagramChangedTitle;
  static String get diagramChangedBody => _s.diagramChangedBody;
  static String get diagramChangedAddBelow => _s.diagramChangedAddBelow;
  static String get diagramIssueComment => _s.diagramIssueComment;
  static String get diagramIssueDirective => _s.diagramIssueDirective;
  static String get diagramIssueFrontMatter => _s.diagramIssueFrontMatter;
  static String get diagramIssueStyling => _s.diagramIssueStyling;
  static String get diagramIssueSubgraph => _s.diagramIssueSubgraph;
  static String get diagramIssueBlock => _s.diagramIssueBlock;
  static String get diagramIssueGroup => _s.diagramIssueGroup;
  static String get diagramIssueLifeline => _s.diagramIssueLifeline;
  static String get diagramIssueMetadata => _s.diagramIssueMetadata;
  static String get diagramIssueEdge => _s.diagramIssueEdge;
  static String get diagramIssueRepeatedDefinition =>
      _s.diagramIssueRepeatedDefinition;
  static String get diagramIssueMessageArrow => _s.diagramIssueMessageArrow;
  static String get diagramIssueNotePlacement => _s.diagramIssueNotePlacement;
  static String get diagramIssueIdentifier => _s.diagramIssueIdentifier;
  static String get diagramIssueValue => _s.diagramIssueValue;
  static String get diagramIssueUnknownStatement =>
      _s.diagramIssueUnknownStatement;
  static String get diagramIssueSyntaxError => _s.diagramIssueSyntaxError;
  static String get diagramIssueWrongKind => _s.diagramIssueWrongKind;
  static String get diagramIssueNotEquivalent => _s.diagramIssueNotEquivalent;
  static String get commandNeedDiagramAtCaret => _s.commandNeedDiagramAtCaret;
  static String get commandNeedReadsAloud => _s.commandNeedReadsAloud;
  static String comicPageOf(int page, int pages, int percent) =>
      _s.comicPageOf(page, pages, percent);
  static String comicPagesOf(int first, int last, int pages, int percent) =>
      _s.comicPagesOf(first, last, pages, percent);
  static String get comicLookTitle => _s.comicLookTitle;
  static String get comicMoreTooltip => _s.comicMoreTooltip;
  static String get comicProgressHint => _s.comicProgressHint;
  static String get comicAppliesTo => _s.comicAppliesTo;
  static String get comicScopeThis => _s.comicScopeThis;
  static String get comicScopeLibrary => _s.comicScopeLibrary;
  static String get comicScopeDevice => _s.comicScopeDevice;
  static String comicScopeThisHint(String name) => _s.comicScopeThisHint(name);
  static String get comicScopeLibraryHint => _s.comicScopeLibraryHint;
  static String get comicScopeDeviceHint => _s.comicScopeDeviceHint;
  static String get comicModeTitle => _s.comicModeTitle;
  static String get comicModePages => _s.comicModePages;
  static String get comicModeStream => _s.comicModeStream;
  static String get comicWidthTitle => _s.comicWidthTitle;
  static String get comicWidthAutomatic => _s.comicWidthAutomatic;
  static String get comicWidthCustom => _s.comicWidthCustom;
  static String get comicWidthWindow => _s.comicWidthWindow;
  static String get comicWidthHint => _s.comicWidthHint;

  /// A width in logical pixels, as the slider reads it.
  static String comicWidthValue(double width) => '${width.round()} px';
  static String get comicAxisTitle => _s.comicAxisTitle;
  static String get comicAxisHorizontal => _s.comicAxisHorizontal;
  static String get comicAxisVertical => _s.comicAxisVertical;
  static String get comicDirectionTitle => _s.comicDirectionTitle;
  static String get comicDirectionLtr => _s.comicDirectionLtr;
  static String get comicDirectionRtl => _s.comicDirectionRtl;
  static String get comicSpreadsTitle => _s.comicSpreadsTitle;
  static String get comicSpreadsNever => _s.comicSpreadsNever;
  static String get comicSpreadsWide => _s.comicSpreadsWide;
  static String get comicSpreadsAlways => _s.comicSpreadsAlways;
  static String get comicCoverAloneTitle => _s.comicCoverAloneTitle;
  static String get comicCoverAloneHint => _s.comicCoverAloneHint;
  static String get comicRecognisedManga => _s.comicRecognisedManga;
  static String get comicRecognisedWebtoon => _s.comicRecognisedWebtoon;
  static String get comicRecognisedStrips => _s.comicRecognisedStrips;
  static String get comicUseLibraryLook => _s.comicUseLibraryLook;
  static String get comicUseDeviceLook => _s.comicUseDeviceLook;
  static String get comicLookSubtitle => _s.comicLookSubtitle;
  static String comicPageLabel(int page) => _s.comicPageLabel(page);
  static String get comicCopyAreaLink => _s.comicCopyAreaLink;
  static String get annotationPictureHint => _s.annotationPictureHint;
  static String get annotationPictureFailed => _s.annotationPictureFailed;

  // Shelf and catalogs (#1523).

  /// [number], written with a point, in the language's decimal separator.
  static String decimal(String number) =>
      number.replaceAll('.', _s.decimalSeparator);

  static String get shelfCatalogs => _s.shelfCatalogs;
  static String get shelfYourLibrary => _s.shelfYourLibrary;
  static String get featureOffCatalogs => _s.featureOffCatalogs;
  static String get shelfAddCatalog => _s.shelfAddCatalog;
  static String get shelfNoCatalogs => _s.shelfNoCatalogs;
  static String get catalogEdit => _s.catalogEdit;
  static String get catalogEditTitle => _s.catalogEditTitle;
  static String get catalogRemove => _s.catalogRemove;
  static String catalogRemoveTitle(String name) => _s.catalogRemoveTitle(name);
  static String get catalogRemoveBody => _s.catalogRemoveBody;
  static String get catalogAddressLabel => _s.catalogAddressLabel;
  static String get catalogName => _s.catalogName;
  static String get catalogPasswordNote => _s.catalogPasswordNote;
  static String get catalogTry => _s.catalogTry;
  static String get catalogAdd => _s.catalogAdd;
  static String get catalogPlainWarning => _s.catalogPlainWarning;
  static String catalogFound(String title) => _s.catalogFound(title);
  static String catalogFoundAccount(String title) =>
      _s.catalogFoundAccount(title);
  static String get catalogNeedsCredentials => _s.catalogNeedsCredentials;
  static String get catalogCredentialsRefused => _s.catalogCredentialsRefused;
  static String get catalogNotOpds => _s.catalogNotOpds;
  static String get catalogNotFound => _s.catalogNotFound;
  static String get catalogUnreachable => _s.catalogUnreachable;
  static String get catalogAddressEmpty => _s.catalogAddressEmpty;
  static String get catalogAddressScheme => _s.catalogAddressScheme;
  static String get catalogAddressCredentials => _s.catalogAddressCredentials;
  static String get catalogAddressInvalid => _s.catalogAddressInvalid;
  static String catalogPasswordTitle(String name) =>
      _s.catalogPasswordTitle(name);
  static String catalogPasswordPrompt(String user) =>
      _s.catalogPasswordPrompt(user);
  static String get catalogEnterPassword => _s.catalogEnterPassword;
  static String get catalogBack => _s.catalogBack;
  static String get catalogSearchHint => _s.catalogSearchHint;
  static String get catalogEmpty => _s.catalogEmpty;
  static String get catalogMoreFailed => _s.catalogMoreFailed;
  static String get catalogStateDrm => _s.catalogStateDrm;
  static String get catalogStateNoFormat => _s.catalogStateNoFormat;
  static String catalogDownloading(String percent) =>
      _s.catalogDownloading(percent);
  static String get catalogDownloadingUnknown => _s.catalogDownloadingUnknown;
  static String get catalogFormats => _s.catalogFormats;
  static String get catalogFormatNoOpen => _s.catalogFormatNoOpen;
  static String catalogFromCatalog(String name) => _s.catalogFromCatalog(name);
  static String get catalogDownloadIntoLibrary => _s.catalogDownloadIntoLibrary;
  static String get tabShelf => _s.tabShelf;
  static String get shelfInLibrary => _s.shelfInLibrary;
  static String shelfFromCatalog(String name) => _s.shelfFromCatalog(name);
  static String get shelfFromACatalog => _s.shelfFromACatalog;
  static String get shelfReading => _s.shelfReading;
  static String get shelfAll => _s.shelfAll;
  static String get shelfFound => _s.shelfFound;
  static String get shelfUnread => _s.shelfUnread;
  static String get shelfRead => _s.shelfRead;
  static String get shelfComics => _s.shelfComics;
  static String get shelfKind => _s.shelfKind;
  static String get shelfState => _s.shelfState;
  static String get shelfRating => _s.shelfRating;
  static String get shelfRatingAny => _s.shelfRatingAny;
  static String get shelfRated => _s.shelfRated;
  static String get shelfUnrated => _s.shelfUnrated;
  static String shelfStarsAtLeast(int stars) => _s.shelfStarsAtLeast(stars);
  static String shelfStars(int stars) => _s.shelfStars(stars);
  static String shelfChapters(int count) => _s.shelfChapters(count);
  static String get shelfWithReview => _s.shelfWithReview;
  static String get shelfWithHighlights => _s.shelfWithHighlights;
  static String get shelfOrigin => _s.shelfOrigin;
  static String get shelfOriginAny => _s.shelfOriginAny;
  static String get shelfInFolderOnly => _s.shelfInFolderOnly;
  static String get shelfAuthor => _s.shelfAuthor;
  static String get shelfAuthorAny => _s.shelfAuthorAny;
  static String get shelfSeries => _s.shelfSeries;
  static String get shelfSeriesAny => _s.shelfSeriesAny;
  static String get shelfFindName => _s.shelfFindName;
  static String get shelfYourRating => _s.shelfYourRating;
  static String get shelfRatingHint => _s.shelfRatingHint;
  static String get shelfReview => _s.shelfReview;
  static String get shelfReviewHint => _s.shelfReviewHint;
  static String get shelfReviewWhere => _s.shelfReviewWhere;
  static String shelfReadOn(String date) => _s.shelfReadOn(date);
  static String get shelfMarkRead => _s.shelfMarkRead;
  static String get shelfMarkUnread => _s.shelfMarkUnread;
  static String get shelfReadAgain => _s.shelfReadAgain;
  static String get shelfBookDetails => _s.shelfBookDetails;
  static String get shelfVerdictFailed => _s.shelfVerdictFailed;
  static String get shelfSaveCopy => _s.shelfSaveCopy;
  static String shelfBatchFailed(int failed, int total) =>
      _s.shelfBatchFailed(failed, total);
  static String get shelfTrashOff => _s.shelfTrashOff;
  static String get shelfOpenPlace => _s.shelfOpenPlace;
  static String get shelfSearch => _s.shelfSearch;
  static String get shelfSearchHint => _s.shelfSearchHint;
  static String get shelfSort => _s.shelfSort;
  static String get shelfSortLastRead => _s.shelfSortLastRead;
  static String get shelfSortUnread => _s.shelfSortUnread;
  static String get shelfSortTitle => _s.shelfSortTitle;
  static String get shelfSortAdded => _s.shelfSortAdded;
  static String get shelfSortChapters => _s.shelfSortChapters;
  static String get shelfFilters => _s.shelfFilters;
  static String get shelfClearFilters => _s.shelfClearFilters;
  static String get shelfNoBooks => _s.shelfNoBooks;
  static String get shelfNoMatch => _s.shelfNoMatch;
  static String get shelfLoadFailed => _s.shelfLoadFailed;
  static String get catalogStorageFull => _s.catalogStorageFull;
  static String get catalogStorageFailed => _s.catalogStorageFailed;
  static String get catalogDownloadNotBook => _s.catalogDownloadNotBook;
  static String catalogDownloadFailed(String title, String reason) =>
      _s.catalogDownloadFailed(title, reason);
  static String get booksFolderDefault => _s.booksFolderDefault;
  static String get unknownAuthorFolder => _s.unknownAuthorFolder;
  static String get catalogDownloadFolderTitle => _s.catalogDownloadFolderTitle;
  static String get catalogDownloadFolderHint => _s.catalogDownloadFolderHint;
  static String get catalogReadOnline => _s.catalogReadOnline;
  static String get catalogPageNotPicture => _s.catalogPageNotPicture;
  static String get catalogPagesNotListed => _s.catalogPagesNotListed;
  static String get catalogPublicTitle => _s.catalogPublicTitle;
  static String get catalogPublicAdded => _s.catalogPublicAdded;
  static String get catalogPublicGutenberg => _s.catalogPublicGutenberg;
  static String get catalogPublicTextos => _s.catalogPublicTextos;
  static String get catalogPublicWolneLektury => _s.catalogPublicWolneLektury;

  // Convert: its dialog, its run and its report (#1548).
  static String get convertFormat => _s.convertFormat;
  static String get convertHow => _s.convertHow;
  static String get convertWhere => _s.convertWhere;
  static String get convertHowBooks => _s.convertHowBooks;
  static String get convertHowFile => _s.convertHowFile;
  static String get convertHowFileDetail => _s.convertHowFileDetail;
  static String get convertHowBook => _s.convertHowBook;
  static String get convertHowBookDetail => _s.convertHowBookDetail;
  static String get convertHowZip => _s.convertHowZip;
  static String get convertHowZipDetail => _s.convertHowZipDetail;
  static String get convertHowOnePdf => _s.convertHowOnePdf;
  static String get convertHowOnePdfDetail => _s.convertHowOnePdfDetail;
  static String get convertReasonPdfTooLarge => _s.convertReasonPdfTooLarge;
  static String get convertPerChapterBooks => _s.convertPerChapterBooks;
  static String get convertWhereOutsideFiles => _s.convertWhereOutsideFiles;
  static String get convertWhereOutsideMixed => _s.convertWhereOutsideMixed;
  static String convertWhereLibraryAt(String folder) =>
      _s.convertWhereLibraryAt(folder);
  static String get convertWhereBeside => _s.convertWhereBeside;
  static String get convertWhereBesideDetail => _s.convertWhereBesideDetail;
  static String convertLeftOut(String names) => _s.convertLeftOut(names);
  static String convertKindNotes(int n) => _s.convertKindNotes(n);
  static String convertKindBooks(int n) => _s.convertKindBooks(n);
  static String convertKindPages(int n) => _s.convertKindPages(n);
  static String get convertOriginalsStay => _s.convertOriginalsStay;
  static String get convertCounting => _s.convertCounting;
  static String get convertNoNotes => _s.convertNoNotes;

  // Convert: its dialog, its run and its report (#1548).
  static String get convertReasonUnreadable => _s.convertReasonUnreadable;
  static String get convertReasonPrint => _s.convertReasonPrint;
  static String get convertReasonOther => _s.convertReasonOther;

  // Convert: its dialog, its run and its report (#1548).
  static String get convertStop => _s.convertStop;
  static String get convertStopping => _s.convertStopping;
  static String get convertPaused => _s.convertPaused;
  static String get convertPreparing => _s.convertPreparing;
  static String get convertBusy => _s.convertBusy;
  static String get convertReportDone => _s.convertReportDone;
  static String get convertReportProblems => _s.convertReportProblems;
  static String get convertReportStopped => _s.convertReportStopped;
  static String get convertReportNone => _s.convertReportNone;
  static String convertReportConverted(int n) => _s.convertReportConverted(n);
  static String convertReportIn(String place) => _s.convertReportIn(place);
  static String convertReportFailed(int n) => _s.convertReportFailed(n);
  static String convertReportNotReached(int n) => _s.convertReportNotReached(n);
  static String get convertReportDiskFull => _s.convertReportDiskFull;
  static String get convertReportNoEngine => _s.convertReportNoEngine;
  static String get convertClose => _s.convertClose;
  static String get convertNeedsLibrary => _s.convertNeedsLibrary;

  // Convert: its dialog, its run and its report (#1548).
  static String convertFailed(Object error) => _s.convertFailed(error);

  // Convert: its dialog, its run and its report (#1548).
  static String get convertCommand => _s.convertCommand;
  static String get convertLibraryCommand => _s.convertLibraryCommand;
  static String get convertBookCommand => _s.convertBookCommand;
  static String get convertPageCommand => _s.convertPageCommand;

  // The attachment manager (#1580).
  static String get attachmentsTitle => _s.attachmentsTitle;
  static String get attachmentsManage => _s.attachmentsManage;
  static String get attachmentsManageSubtitle => _s.attachmentsManageSubtitle;
  static String attachmentsSummary(int count, String size) =>
      _s.attachmentsSummary(count, size);
  static String get attachmentsNone => _s.attachmentsNone;
  static String get attachmentsImages => _s.attachmentsImages;
  static String get attachmentsAudio => _s.attachmentsAudio;
  static String get attachmentsDocuments => _s.attachmentsDocuments;
  static String get attachmentsOther => _s.attachmentsOther;
  static String get attachmentsUnused => _s.attachmentsUnused;
  static String get attachmentsDuplicates => _s.attachmentsDuplicates;
  static String attachmentUsedIn(int notes) => _s.attachmentUsedIn(notes);
  static String attachmentNotes(int notes) => _s.attachmentNotes(notes);
  static String get attachmentNotUsed => _s.attachmentNotUsed;
  static String attachmentsUnusedSummary(int count, String size) =>
      _s.attachmentsUnusedSummary(count, size);
  static String get attachmentsUnusedNone => _s.attachmentsUnusedNone;
  static String get attachmentsUnusedWait => _s.attachmentsUnusedWait;
  static String get attachmentsUnusedBooks => _s.attachmentsUnusedBooks;
  static String get attachmentNoUse => _s.attachmentNoUse;
  static String get attachmentsCheckFirst => _s.attachmentsCheckFirst;
  static String get attachmentsCheckFirstHint => _s.attachmentsCheckFirstHint;
  static String attachmentNamedIn(String note) => _s.attachmentNamedIn(note);
  static String get attachmentNamedInTrash => _s.attachmentNamedInTrash;
  static String attachmentsTrashed(int count) => _s.attachmentsTrashed(count);
  static String attachmentsDeleteTitle(int count, String size) =>
      _s.attachmentsDeleteTitle(count, size);
  static String get attachmentsDeleteBody => _s.attachmentsDeleteBody;
  static String attachmentsKept(int count) => _s.attachmentsKept(count);
  static String get attachmentsNotSaved => _s.attachmentsNotSaved;
  static String attachmentsDuplicatesSummary(int groups, String size) =>
      _s.attachmentsDuplicatesSummary(groups, size);
  static String get attachmentsDuplicatesHint => _s.attachmentsDuplicatesHint;
  static String get attachmentsDuplicatesFind => _s.attachmentsDuplicatesFind;
  static String attachmentsDuplicatesReading(int done, int total) =>
      _s.attachmentsDuplicatesReading(done, total);
  static String get attachmentsDuplicatesNone => _s.attachmentsDuplicatesNone;
  static String attachmentIdentical(int count, String size) =>
      _s.attachmentIdentical(count, size);
  static String get attachmentKeepOne => _s.attachmentKeepOne;
  static String get attachmentsKeepOneHint => _s.attachmentsKeepOneHint;
  static String get attachmentsStayTitle => _s.attachmentsStayTitle;
  static String get attachmentUsedElsewhere => _s.attachmentUsedElsewhere;
  static String get attachmentNameUnsure => _s.attachmentNameUnsure;
  static String get attachmentsUnusedUnread => _s.attachmentsUnusedUnread;
  static String attachmentFrees(String size) => _s.attachmentFrees(size);
  static String get attachmentStayLink => _s.attachmentStayLink;
  static String get attachmentStayNamed => _s.attachmentStayNamed;
  static String get attachmentStayChanged => _s.attachmentStayChanged;
  static String get attachmentStayFile => _s.attachmentStayFile;
  static String attachmentsUndoLeft(int count) => _s.attachmentsUndoLeft(count);
  static String attachmentsUnread(int count) => _s.attachmentsUnread(count);
  static String get renameRulesTitle => _s.renameRulesTitle;
  static String get renameRulesHint => _s.renameRulesHint;
  static String get renameRulesRecipe => _s.renameRulesRecipe;
  static String get renameRulesRecipeDateFirst => _s.renameRulesRecipeDateFirst;
  static String get renameRulesRecipeNumbered => _s.renameRulesRecipeNumbered;
  static String get renameRulesRecipeAuthorFirst =>
      _s.renameRulesRecipeAuthorFirst;
  static String get renameRulesRecipeNone => _s.renameRulesRecipeNone;
  static String get renameRulesRecipeSave => _s.renameRulesRecipeSave;
  static String get renameRulesRecipeDelete => _s.renameRulesRecipeDelete;
  static String get renameRulesRuleClean => _s.renameRulesRuleClean;
  static String get renameRulesRuleDate => _s.renameRulesRuleDate;
  static String get renameRulesRuleCase => _s.renameRulesRuleCase;
  static String get renameRulesRuleNumber => _s.renameRulesRuleNumber;
  static String get renameRulesCleanUnderscores =>
      _s.renameRulesCleanUnderscores;
  static String get renameRulesCleanSpaces => _s.renameRulesCleanSpaces;
  static String get renameRulesCleanCopies => _s.renameRulesCleanCopies;
  static String get renameRulesCleanAccents => _s.renameRulesCleanAccents;
  static String get renameRulesDateFormat => _s.renameRulesDateFormat;
  static String get renameRulesDateNone => _s.renameRulesDateNone;
  static String get renameRulesPlace => _s.renameRulesPlace;
  static String get renameRulesPlaceStart => _s.renameRulesPlaceStart;
  static String get renameRulesPlaceEnd => _s.renameRulesPlaceEnd;
  static String get renameRulesPlaceStay => _s.renameRulesPlaceStay;
  static String get renameRulesCaseSentence => _s.renameRulesCaseSentence;
  static String get renameRulesCaseTitle => _s.renameRulesCaseTitle;
  static String get renameRulesCaseLower => _s.renameRulesCaseLower;
  static String get renameRulesCaseUpper => _s.renameRulesCaseUpper;
  static String get renameRulesFindBroken => _s.renameRulesFindBroken;
  static String get renameRulesTooSlow => _s.renameRulesTooSlow;
  static String get renameRulesNumberFrom => _s.renameRulesNumberFrom;
  static String get renameRulesNumberDigits => _s.renameRulesNumberDigits;
  static String get renameRulesTwins => _s.renameRulesTwins;
  static String get renameRulesTwinsNumber => _s.renameRulesTwinsNumber;
  static String get renameRulesTwinsLeave => _s.renameRulesTwinsLeave;
  static String get renameRulesTwinNumbered => _s.renameRulesTwinNumbered;
  static String get renameRulesTwinLeft => _s.renameRulesTwinLeft;
  static String renameRulesLinksFollow(int count) =>
      _s.renameRulesLinksFollow(count);
  static String get renameRulesNothing => _s.renameRulesNothing;
  static String renameRulesDone(int count) => _s.renameRulesDone(count);
  static String get renameRulesUndoAll => _s.renameRulesUndoAll;
  static String get renameRulesUndone => _s.renameRulesUndone;
  static String get renameRulesRules => _s.renameRulesRules;
  static String get renameRulesExample => _s.renameRulesExample;
  static String get renameRulesExampleHint => _s.renameRulesExampleHint;
  static String get renameRulesExampleAnother => _s.renameRulesExampleAnother;
  static String get renameRulesExampleFound => _s.renameRulesExampleFound;
  static String get renameRulesExampleNone => _s.renameRulesExampleNone;
  static String get renameRulesExampleEdit => _s.renameRulesExampleEdit;
  static String get renameRulesEmpty => _s.renameRulesEmpty;

  // The sync server and the encryption on the device.
  static String get srvBackend => _s.srvBackend;
  static String get srvPreview => _s.srvPreview;
  static String get srvAddress => _s.srvAddress;
  static String get srvAddressAbout => _s.srvAddressAbout;
  static String get srvContinue => _s.srvContinue;
  static String get srvSetupAbout => _s.srvSetupAbout;
  static String get srvSetupCode => _s.srvSetupCode;
  static String get srvYourName => _s.srvYourName;
  static String get srvRecoverAbout => _s.srvRecoverAbout;
  static String srvInvited(String from, String title) =>
      _s.srvInvited(from, title);
  static String get srvJoinMerges => _s.srvJoinMerges;
  static String get srvChooseLibrary => _s.srvChooseLibrary;
  static String get srvNewLibrary => _s.srvNewLibrary;
  static String srvCopiedLibrary(String path) => _s.srvCopiedLibrary(path);
  static String get srvRecoveryTitle => _s.srvRecoveryTitle;
  static String get srvRecoveryBody => _s.srvRecoveryBody;
  static String get srvRecoveryKept => _s.srvRecoveryKept;
  static String get srvRecoveryAbout => _s.srvRecoveryAbout;
  static String get srvRecoveryMissing => _s.srvRecoveryMissing;
  static String get srvLinkQr => _s.srvLinkQr;
  static String get srvRoleOwner => _s.srvRoleOwner;
  static String get srvRoleOwnerAbout => _s.srvRoleOwnerAbout;
  static String get srvRoleEditor => _s.srvRoleEditor;
  static String get srvRoleEditorAbout => _s.srvRoleEditorAbout;
  static String get srvRoleReader => _s.srvRoleReader;
  static String get srvRoleReaderAbout => _s.srvRoleReaderAbout;
  static String get srvPeople => _s.srvPeople;
  static String srvYou(String name) => _s.srvYou(name);
  static String get srvThroughLibrary => _s.srvThroughLibrary;
  static String get srvInvite => _s.srvInvite;
  static String get srvInviteAbout => _s.srvInviteAbout;
  static String get srvInviteRole => _s.srvInviteRole;
  static String srvInviteTitle(String title) => _s.srvInviteTitle(title);
  static String get srvInviteBody => _s.srvInviteBody;
  static String get srvChangeRole => _s.srvChangeRole;
  static String srvRemovePersonTitle(String name) =>
      _s.srvRemovePersonTitle(name);
  static String get srvRemovePersonBody => _s.srvRemovePersonBody;
  static String get srvLeave => _s.srvLeave;
  static String get srvLeaveAbout => _s.srvLeaveAbout;
  static String get srvDevices => _s.srvDevices;
  static String get srvDevicesAbout => _s.srvDevicesAbout;
  static String get srvThisDevice => _s.srvThisDevice;
  static String get srvUnnamedDevice => _s.srvUnnamedDevice;
  static String srvSeen(String when) => _s.srvSeen(when);
  static String get srvAddDevice => _s.srvAddDevice;
  static String get srvAddDeviceAbout => _s.srvAddDeviceAbout;
  static String get srvAddDeviceBody => _s.srvAddDeviceBody;
  static String get srvRemoveDevice => _s.srvRemoveDevice;
  static String get srvRemoveDeviceBody => _s.srvRemoveDeviceBody;
  static String get srvConnected => _s.srvConnected;
  static String get srvNotConnected => _s.srvNotConnected;
  static String get srvSharedFolder => _s.srvSharedFolder;
  static String get srvSharedNote => _s.srvSharedNote;
  static String get srvShareAction => _s.srvShareAction;
  static String get srvShare => _s.srvShare;
  static String srvShareTitle(String name) => _s.srvShareTitle(name);
  static String get srvShareFolderBody => _s.srvShareFolderBody;
  static String get srvShareNoteBody => _s.srvShareNoteBody;
  static String get srvUnshare => _s.srvUnshare;
  static String get srvUnshareAbout => _s.srvUnshareAbout;
  static String get srvPage => _s.srvPage;
  static String get srvPageAbout => _s.srvPageAbout;
  static String get srvLiveTitle => _s.srvLiveTitle;
  static String get srvLiveAbout => _s.srvLiveAbout;
  static String srvLiveWith(String names) => _s.srvLiveWith(names);
  static String get srvReadOnly => _s.srvReadOnly;
  static String get srvPlainTitle => _s.srvPlainTitle;
  static String get srvPlainAbout => _s.srvPlainAbout;
  static String get srvPlainOff => _s.srvPlainOff;
  static String get srvVersions => _s.srvVersions;
  static String get srvVersionsAbout => _s.srvVersionsAbout;
  static String get srvDeleted => _s.srvDeleted;
  static String get srvDeletedAbout => _s.srvDeletedAbout;
  static String srvRestored(String path) => _s.srvRestored(path);
  static String get srvEraseBody => _s.srvEraseBody;
  static String get srvNothing => _s.srvNothing;
  static String get srvErrorOffline => _s.srvErrorOffline;
  static String get srvErrorNoAccount => _s.srvErrorNoAccount;
  static String get srvErrorLinkGone => _s.srvErrorLinkGone;
  static String get srvErrorWrongCode => _s.srvErrorWrongCode;
  static String get srvErrorWrongRecovery => _s.srvErrorWrongRecovery;
  static String get srvErrorAlreadySetUp => _s.srvErrorAlreadySetUp;
  static String get srvErrorAlreadyIn => _s.srvErrorAlreadyIn;
  static String get srvErrorLastOwner => _s.srvErrorLastOwner;
  static String get srvErrorCreating => _s.srvErrorCreating;
  static String get srvErrorFull => _s.srvErrorFull;
  static String get srvErrorSharedAlready => _s.srvErrorSharedAlready;
  static String get srvErrorRights => _s.srvErrorRights;
  static String get srvErrorVersion => _s.srvErrorVersion;
  static String get srvErrorNotAServer => _s.srvErrorNotAServer;
  static String srvErrorOther(String why) => _s.srvErrorOther(why);
  static String get sealTitle => _s.sealTitle;
  static String get sealAbout => _s.sealAbout;
  static String get sealAboutOthers => _s.sealAboutOthers;
  static String get sealAboutForget => _s.sealAboutForget;
  static String get sealAboutLess => _s.sealAboutLess;
  static String get sealAgain => _s.sealAgain;
  static String get sealDiffer => _s.sealDiffer;
  static String get sealShort => _s.sealShort;
  static String get sealWrong => _s.sealWrong;
  static String get sealKeep => _s.sealKeep;
  static String get sealKeepAbout => _s.sealKeepAbout;
  static String get sealStart => _s.sealStart;
  static String get sealWorking => _s.sealWorking;
  static String get sealOpening => _s.sealOpening;
  static String get sealWait => _s.sealWait;
  static String sealProgress(String done, String all) =>
      _s.sealProgress(done, all);
  static String get sealDone => _s.sealDone;
  static String get sealUndone => _s.sealUndone;
  static String sealLeft(String files) => _s.sealLeft(files);
  static String sealAsk(String name) => _s.sealAsk(name);
  static String get sealOthers => _s.sealOthers;
  static String get sealLock => _s.sealLock;
  static String get sealLockAbout => _s.sealLockAbout;
  static String get sealChange => _s.sealChange;
  static String get sealNew => _s.sealNew;
  static String get sealChanged => _s.sealChanged;
  static String get sealStop => _s.sealStop;
  static String get sealStopAbout => _s.sealStopAbout;
  static String get sealReminder => _s.sealReminder;
  static String get sealReminderAbout => _s.sealReminderAbout;
  static String get sealCopied => _s.sealCopied;
  static String srvOutside(String files) => _s.srvOutside(files);
  static String get srvBringIn => _s.srvBringIn;
  static String get srvShareWithout => _s.srvShareWithout;
  static String srvMoveIn(String folder) => _s.srvMoveIn(folder);
  static String srvMoveOut(String folder) => _s.srvMoveOut(folder);
  // End of the sync server.
}
