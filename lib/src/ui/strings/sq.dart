// The Albanian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class AlbanianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'janar',
    'shkurt',
    'mars',
    'prill',
    'maj',
    'qershor',
    'korrik',
    'gusht',
    'shtator',
    'tetor',
    'nëntor',
    'dhjetor',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jan',
    'shk',
    'mar',
    'pri',
    'maj',
    'qer',
    'kor',
    'gsh',
    'sht',
    'tet',
    'nën',
    'dhj',
  ];
  @override
  List<String> get weekdayNames => const [
    'e hënë',
    'e martë',
    'e mërkurë',
    'e enjte',
    'e premte',
    'e shtunë',
    'e diel',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'hën',
    'mar',
    'mër',
    'enj',
    'pre',
    'sht',
    'die',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Koshi';
  @override
  String get trashOpenTitle => 'Hap koshin';
  @override
  String get trashUseTitle => 'Përdor koshin';
  @override
  String get trashSubtitle =>
      'Kur është çaktivizuar, fshirja është përfundimtare';
  @override
  String get trashAutoEmptyTitle => 'Zbrazje automatike e koshit';
  @override
  String get trashAutoEmptySubtitle =>
      'Fshirjet më të vjetra zhduken përgjithmonë kur hapet biblioteka';
  @override
  String trashAutoEmptyValue(int days) => days == 0 ? 'Kurrë' : '$days ditë';
  @override
  String get debugLogsTitle => 'Ditëzatat e diagnostikimit';
  @override
  String get debugLogsSubtitle =>
      'Regjistron ngjarjet e aplikacionit në një bufër në memorie';
  @override
  String get lineNumbersTitle => 'Numrat e rreshtave';
  @override
  String get lineNumbersSubtitle =>
      'Tregon shtyllën me numrat e rreshtave në redaktor';
  @override
  String get readableLineLengthTitle => 'Gjatësi rreshti e lexueshme';
  @override
  String get readableLineLengthSubtitle =>
      'Mbaje tekstin e shënimit në një kolonë në qendër në vend të gjithë '
      'gjerësisë së dritares';
  @override
  String get noteColumnWidthTitle => 'Gjerësia e kolonës';
  @override
  String get noteColumnWidthSubtitle =>
      'Sa e gjerë është kolona e shënimit; 100% është parazgjedhja';
  @override
  String get keyboardOnOpenTitle => 'Tastatura te hapja';
  @override
  String get keyboardOnOpenSubtitle =>
      'Shfaq tastierën sapo hapet një shënim. Kur është çaktivizuar, me '
      'prekjen e parë.';
  @override
  String get editorKindSource => 'Burimi Markdown';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Teksti me simbolet e tij, si # dhe **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Tekst i formatuar, redaktohet në vend';
  @override
  String get editorKindLastOn =>
      'Të paktën një redaktues duhet të mbetet i aktivizuar';
  @override
  String get settingsFolderToCreate => 'për t\u2019u krijuar';
  @override
  String get settingsFolderOnUse =>
      'Një dosje që mungon krijohet herën e parë që duhet.';
  @override
  String get settingsFolderIsFile => 'Ka një skedar me këtë emër';
  @override
  String get settingsFolderUnreadable => 'Nuk mund të lexohet';
  @override
  String get settingsSearchHint => 'Kërko në cilësimet';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 cilësim u gjet' : '$count cilësime u gjetën';
  @override
  String get settingsSearchNothing =>
      'Asnjë parametër nuk quhet kështu. Provo një fjalë më të shkurtër, ose '
      'hap:';
  @override
  String get settingsSearchFeaturesHint => 'Gjithçka që mund të aktivizosh';
  @override
  String get settingsWordsThemes => 'errët, çelët, temë e errët, natë, ngjyra';
  @override
  String get settingsWordsTextSize =>
      'tekst i madh, tekst i vogël, zmadhim, zoom, shkronja më të mëdha';
  @override
  String get settingsWordsSpelling =>
      'drejtshkrim, gabime shtypi, gabime, nënvizim i kuq';
  @override
  String get settingsWordsSync =>
      'kopje rezervë, re, fjalëkalim, llogari, pajisje të tjera';
  @override
  String get settingsWordsShortcuts => 'taste, kombinime tastesh';
  @override
  String get settingsWordsFolders =>
      'shteg, rrugë, vendndodhje, ku ruhen skedarët';
  @override
  String get settingsWordsClock => 'sahat, orar';
  @override
  String get settingsWordsTray => 'minimizo, sfond, ikonë, butoni i mbylljes';
  @override
  String get settingsWordsFeatures =>
      'paracaktim, aktivizo, çaktivizo, fshih, thjeshto';
  @override
  String get settingsWordsAbout =>
      'rreth, version, informacion, ndihmë, raporto një problem';
  @override
  String get settingsWordsProperties => 'metadata, krye, fusha';
  @override
  String get settingsWordsOcr => 'skano, foto, tekst nga figurat';
  @override
  String get settingsWordsTranscription =>
      'zë, diktim, të folur në tekst, regjistrim';
  @override
  String get settingsWordsTrash =>
      'rikthe, rikupero, shënime të fshira, versione të vjetra';
  @override
  String get settingsWordsReminders => 'njoftime, sinjalizime, alarm';
  @override
  String get settingsWordsNavigation =>
      'shiriti i poshtëm, skeda, meny, faqja e nisjes';
  @override
  String get settingsWordsStudy =>
      'karta mësimi, përsëritje me intervale, pako, përsëritje';
  @override
  String get settingsWordsIndex =>
      'riparo, shënime që mungojnë, kërkimi nuk gjen';
  @override
  String get settingsWordsDictionaries =>
      'kuptim, përkufizim, kërko një fjalë, fjalor';
  @override
  String get settingsToggleOn => 'Aktiv';
  @override
  String get settingsToggleOff => 'Joaktiv';
  @override
  String settingTurnOnFirst(String setting) => 'Aktivizoni më parë „$setting”';
  @override
  String get switchToWysiwygTooltip => 'Kalo te redaktori WYSIWYG';
  @override
  String get switchToSourceTooltip => 'Kalo te burimi Markdown';
  @override
  String get switchToSourceLabel => 'Burimi';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Pamja dhe leximi';
  @override
  String get settingsSectionEditor => 'Redaktues';
  @override
  String get settingsEditorLook => 'Pamja e redaktuesit';
  @override
  String get settingsEditorTidy => 'Rregullimi i Markdown-it';
  @override
  String get settingsSectionReminders => 'Kujtesat';
  @override
  String get keyboardShortcutsTitle => 'Shkurtoret e tastaturës';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Biblioteka $name';
  @override
  String get settingsGroupLibraryHint => 'vlen vetëm për këtë bibliotekë';
  @override
  String get settingsGroupAppHint => 'vlen për të gjitha bibliotekat';
  @override
  String get settingsAreaGeneral => 'Të përgjithshme';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Gjuha, zona e njoftimeve, përditësimet' : 'Gjuha, përditësimet';
  @override
  String get settingsAreaHelp => 'Ndihmë dhe info';
  @override
  String get settingsHelpHint =>
      'Komandat, përmbledhja e Markdown, ndryshimet, diagnostika';
  @override
  String get settingsAppearanceHint => 'Teksti, librat, komiket';
  @override
  String get settingsSectionDiagnostics => 'Diagnostika';
  @override
  String get settingsAreaJournal => 'Ditari dhe kalendari';
  @override
  String get settingsJournalHint => 'Hyrjet, ngjarjet, kujtesat';
  @override
  String get settingsAreaIndex => 'Indeksi dhe kërkimi';
  @override
  String get settingsIndexHint => 'PDF dhe libra, riparimi i indeksit';
  @override
  String get settingsSectionSearchMisses => 'Nëse kërkimi nuk gjen një shënim';
  @override
  String get reindexSubtitle =>
      'I rilexon shënimet nga disku. Provo së pari këtë.';
  @override
  String get rebuildIndexSubtitle => 'Nis nga zeroja. Shënimet nuk preken.';
  @override
  String get settingsAreaTransfer => 'Importimi, shndërrimi, eksportimi';
  @override
  String get settingsSectionImport => 'Importimi';
  @override
  String get settingsSectionConvert => 'Shndërrimi';
  @override
  String get settingsSectionCalendars => 'Kalendarët';
  @override
  String get settingsScopeDevice => 'vetëm në këtë pajisje';
  @override
  String get settingsScopeLibrary => 'për këtë bibliotekë, në çdo pajisje';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Tresët dhe rrugët';
  @override
  String get settingsAreaTrashHistory => 'Koshi e kronologjia';
  @override
  String get settingsAreaKeyboardDisabled => 'Kërkon tastierë fizike të lidhur';
  @override
  String get settingsSectionUpdates => 'Përditësime';
  @override
  String get autoUpdateTitle => 'Përditësime automatike';
  @override
  String get autoUpdateSubtitle =>
      'Kontrollon GitHub Releases në nisje dhe çdo 6 orë';
  @override
  String get checkForUpdatesTitle => 'Kontrollo për përditësime';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version është i disponueshëm';
  @override
  String get updateUpToDate => 'Niman është i përditësuar';
  @override
  String get updateNoneFound => 'Ende nuk është gjetur version i ri';
  @override
  String get updateCheckFailed => 'Kontrolli i përditësimeve dështoi';
  @override
  String get updateInstallerStarted => 'Instaluesi u nis';
  @override
  String updateDownloading(Object percent) => 'Po shkarkohet… $percent%';
  @override
  String get updateLater => 'Më vonë';
  @override
  String get updateInstallPermissionTitle => 'Lejo instalimin e përditësimit';
  @override
  String get updateInstallPermissionBody =>
      'Android pyet një herë përpara se Niman të mund të instalojë '
      'përditësimet e veta. Aktivizoni «Lejo nga ky burim» për Niman dhe '
      'kthehuni: instalimi vazhdon.';
  @override
  String get updateOpenSettings => 'Hap cilësimet';
  @override
  String get updateInstallerFailed => 'Instaluesi nuk u hap';
  @override
  String get updateInstallPermissionMissing =>
      'Përditësimi nuk mund të instalohet derisa Niman të ketë leje '
      'për të instaluar aplikacione. Skedari i shkarkuar ruhet: '
      '«Shkarko» e instalon pa e shkarkuar sërish.';
  @override
  String get updateReleasePage => 'Faqja e versionit';
  @override
  String get updateTestingBuild =>
      'Versionet provë nuk përditësohen vetë: instaloni tjetrin me dorë.';
  @override
  String get updateFromAppStore => 'App Store e mban Niman të përditësuar.';
  @override
  String get updateFromReleasePage =>
      'Në kompjuter Niman nuk përditësohet vetë: shkarkoni versionin e '
      'ri nga GitHub dhe instalojeni si këtë.';
  @override
  String get settingsSpellCheckTitle => 'Kontrolli i shkrimit';
  @override
  String get settingsSpellCheckSubtitle =>
      'Vidon nën fjalët e shkruara gabim ndërsa shkruani.';
  @override
  String get spellCheckDictionaryTitle => 'Fjalor';
  @override
  String get spellCheckDictionarySystem => 'Sistemi standard';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Zgjidh fjalorët';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Zgjidhni çdo gjuhë në të cilën është shkruar kjo bibliotekë. '
      'Fjala kalon kur njëri nga fjalorët e zgjedhur e njeh; pa të '
      'zgjedhura, e vendos sistemi.';
  @override
  String get spellCheckNoDictionaries =>
      "S'ka fjalorë të gjetur në këtë sistem.";

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Kontrolli i shkrimit';
  @override
  String get spellCheckTitle => 'Drejtshkrim';
  @override
  String get spellCheckEmpty => 'Nuk ka gabime shkrimi.';
  @override
  String get spellLanguageLabel => 'Gjuha e shënimit';
  @override
  String get spellLanguageAuto => 'Gjuhët e bibliotekës';
  @override
  String get spellLanguageMissing =>
      'Nuk ka fjalor për këtë gjuhë: shënimi nuk kontrollohet.';
  @override
  String get spellCheckUnavailable =>
      "hunspell s'është instaluar në këtë sistem.";
  @override
  String get spellCheckNoSuggestions => "S'ka sugjerime";
  @override
  String spellCheckCount(int count) => '$count për shqyrtim';
  @override
  String spellCheckLine(int line) => 'rreshti $line';
  @override
  String get addWordToDictionary => 'Shto në fjalor';
  @override
  String get spellCheckIgnore => 'Shpërfill';

  @override
  String indentWidthValue(int spaces) => '$spaces hapësira';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Dritësia';
  @override
  String get themeBrightnessSubtitle =>
      'E ndezur, e errët ose ashtu siç është vendosur pajisja';
  @override
  String get themeBrightnessSystem => 'Sistemi';
  @override
  String get themeBrightnessDay => 'Dritë';
  @override
  String get themeBrightnessNight => 'E errët';
  @override
  String get themeTitle => 'Tema';
  @override
  String get themePaletteSystem => 'Sistemi';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Temat';
  @override
  String get themesInUse => 'Në përdorim';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Temë e re';
  @override
  String get themeNewName => 'Emri';
  @override
  String get themeNewStartFrom => 'Nisur nga';
  @override
  String get themeNewRandom => 'Ngjyra të rastësishme';
  @override
  String get themeNameTaken => 'Ekziston tashmë një temë me këtë emër';
  @override
  String themeDeleteBody(String name) =>
      'Të fshihet „$name“? Ngjyrat e tij humbin përgjithmonë.';
  @override
  String get themeDuplicate => 'Dyfisho';
  @override
  String get themeMenuTooltip => 'Veprime për temën';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Modifiko';
  @override
  String get themeEditorTitle => 'Modifiko temën';
  @override
  String get themeEditorChrome => 'Ndërfaqja';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Lista detyrash (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalendari';
  @override
  String get calendarNewEvent => 'Ngjarje e re';
  @override
  String get calendarAdd => 'Shto';
  @override
  String get calendarEndOptional => 'Fundi (opsionale)';
  @override
  String get calendarRemindMe => 'Më kujto';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min para';
  @override
  String get calendarLinePreview => 'Rreshti, si do të shkruhet';
  @override
  String get calendarAddEvent => 'Shto ngjarje';
  @override
  String get calendarOpenInFile => 'Hap në calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Kujtesë në $time';
  @override
  String get calendarEndsNever => 'Nuk mbaron kurrë';
  @override
  String calendarEndsOn(String date) => 'Mbaron më $date';
  @override
  String get calendarSkipAction => 'Kapërce';
  @override
  String get calendarScopeEditTitle => 'Ndrysho ngjarjen që përsëritet';
  @override
  String get calendarScopeDeleteTitle => 'Fshi ngjarjen që përsëritet';
  @override
  String get calendarScopeThis => 'Kjo ngjarje';
  @override
  String get calendarScopeFollowing => 'Kjo dhe të tjerat pas saj';
  @override
  String get calendarScopeAll => 'Të gjitha ngjarjet';
  @override
  String get calendarEventDay => 'Dita';
  @override
  String get journalCalendarTitle => 'Kalendari';
  @override
  String get journalCalendarNewTabTitle => 'Hap hyrjet në skedë të re';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Një hyrje e hapur nga kalendari ka skedën e vet në vend që të zërë '
      'vendin e shënimit të hapur. Në telefon të gjitha shënimet mbeten '
      'gjithsesi të hapura.';
  @override
  String get journalEventTimesTitle => 'Oret e ngjarjeve';
  @override
  String get journalEventTimesSubtitle =>
      'Siç janë shkruar në skedar ose si orë në zonën tuaj';
  @override
  String get journalEventTimesWritten => 'Siç janë shkruar';
  @override
  String get journalEventTimesClock => 'Ora';
  @override
  String get themeEditorRolesHint =>
      'Çdo ngjyrë mban emrin që përdor skedari i eksportuar';
  @override
  String get themeEditorDiscardTitle => 'Hiq dorë nga ndryshimet';
  @override
  String get themeEditorDiscardBody => 'Ngjyrat që ndryshove nuk ruhen';
  @override
  String get themeEditorDiscard => 'Hiq';
  @override
  String get themeEditorBadColor => 'Përdor #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Eksporto';
  @override
  String themeExportDone(String where) => 'Tema u eksportua në $where';
  @override
  String themeFileFailed(String error) => 'Tema nuk mund të zhvendosej: $error';
  @override
  String get themeImport => 'Importo';
  @override
  String get themeImportInvalid => 'Ky skedar nuk është një temë Niman';
  @override
  String themeImportVersion(int version) =>
      'Kjo temë vjen nga një Niman më i re (versioni $version)';
  @override
  String themeImportBadRole(String role) =>
      'Skedari nuk jep ngjyrë për „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Madhësia e tekstit të ndërfaqes';
  @override
  String get uiTextScaleSubtitle =>
      'Pema, kartat dhe dialogjet; mbi vendosjen e sistemit';
  @override
  String get noteTextScaleTitle => 'Madhësia e tekstit të shënit';
  @override
  String get noteTextScaleSubtitle =>
      'Redaktori dhe parapamja, gjithmonë të bashkërenditura';
  @override
  String get sourceFontTitle => 'Shkronja e redaktuesit të burimit';
  @override
  String get sourceFontSubtitle =>
      'Shkronja me të cilën është vendosur paneli i burimit; parapamja mban '
      'atë të shënimit';
  @override
  String get sourceFontMonospace => 'Me gjerësi të njëjtë';
  @override
  String get sourceFontSansSerif => 'Pa serifa';
  @override
  String get sourceFontSerif => 'Me serifa';
  @override
  String get epubLookTitle => 'Pamja e librave';
  @override
  String get epubLookSubtitle =>
      'Tema, shkronja dhe madhësia e tekstit të librave EPUB, veçmas nga '
      'shënimet';
  @override
  String get epubSameAsApp => 'Si aplikacioni';
  @override
  String get epubFontTitle => 'Shkronja';
  @override
  String get epubFontSerif => 'Serif';
  @override
  String get epubFontSans => 'Sans serif';
  @override
  String get epubFontMono => 'Monospace';
  @override
  String get epubTextSizeTitle => 'Madhësia e tekstit';
  @override
  String get epubScopeThis => 'Ky libër';
  @override
  String get epubScopeAll => 'Të gjithë librat';
  @override
  String get epubScopeThisHint => "Ç'ndryshon këtu vlen vetëm për këtë libër";
  @override
  String get epubScopeAllHint => 'Për librat pa zgjedhje të tyret';
  @override
  String get epubUseSharedLook => 'Përdor vlerat e të gjithë librave';
  @override
  String get epubThemeForAll => 'Kjo skedë vlen për të gjithë librat';
  @override
  String get epubTwoPagesTitle => 'Dy faqe në ekran të gjerë';
  @override
  String get epubHyphenateTitle => 'Ndarja e fjalëve';
  @override
  String get epubHyphenateMissing => 'Nuk ka për gjuhën e këtij libri';
  @override
  String get epubIndentTitle => 'Kryeradha';
  @override
  String get epubWeightTitle => 'Trashësia e tekstit';
  @override
  String get epubWeightOnlyLiterata => 'Vetëm me Literata';
  @override
  String get epubTabText => 'Teksti';
  @override
  String get epubTabParagraphs => 'Paragrafët';
  @override
  String get epubTabPage => 'Faqja';
  @override
  String get epubLetterSpacingTitle => 'Hapësira midis shkronjave';
  @override
  String get epubWordSpacingTitle => 'Hapësira midis fjalëve';
  @override
  String get epubLineSpacingTitle => 'Hapësira midis rreshtave';
  @override
  String get epubParagraphSpacingTitle => 'Hapësira midis paragrafëve';
  @override
  String get epubMarginTitle => 'Anësoret';
  @override
  String get epubColumnAsNotes => 'Si shënimet';
  @override
  String get epubJustifyTitle => 'Tekst i përligjur';
  @override
  String get epubSpacingNone => 'Asnjë';
  @override
  String get epubResetTab => 'Rikthe këtë skedë';
  @override
  String get epubColumnFull => 'Teksti e mbush tashmë ekranin';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent% e librit · kapitulli $chapter nga $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Kapitulli ≈ $chapter · Libri ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours orë $minutes min';
  @override
  String get epubProgressShowBook => 'Shfaq përparimin në libër';
  @override
  String get epubProgressShowTime => 'Shfaq kohën e mbetur';
  @override
  String get epubProgressShowChapter => 'Shfaq përparimin në kapitull';
  @override
  String get epubMoreTooltip => 'Më shumë për këtë libër';

  @override
  String get epubEditAction => 'Ndrysho tekstin';

  @override
  String get epubEditFromHere => 'Ndrysho që këtu';

  @override
  String get epubEditPreviousChapter => 'Kapitulli i mëparshëm';

  @override
  String get epubEditNextChapter => 'Kapitulli tjetër';

  @override
  String get epubEditChecking =>
      'Po kontrollohet nëse ky libër mund të ndryshohet…';

  @override
  String get epubEditNeedsLibrary =>
      'Shtoni librin në bibliotekë që ta ndryshoni.';

  @override
  String get epubEditProtected =>
      'Ky libër është i mbrojtur (DRM): nuk mund të ndryshohet.';

  @override
  String get epubEditSigned =>
      'Ky libër është nënshkruar nga botuesi: një ndryshim do ta prishte '
      'nënshkrimin.';

  @override
  String get epubEditUnsupportedZip =>
      'Skedari i këtij libri është ndërtuar në mënyrë që nuk mund të '
      'rishkruhet me siguri.';

  @override
  String get epubEditNotABook => 'Ky skedar nuk është libër EPUB.';

  @override
  String get epubEditUnreadable =>
      'Ky libër nuk mund të lexohej për t’u kontrolluar.';

  @override
  String epubEditLocked(String reason) => 'Vetëm për lexim: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Ky kapitull nuk mund të ndryshohet: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Pa ndryshime'
      : count == 1
      ? '1 paragraf i ndryshuar'
      : '$count paragrafë të ndryshuar';

  @override
  String get epubEditDraftKept => 'Skica u mbajt në këtë pajisje';

  @override
  String epubEditStrip(int count) => count == 1
      ? '1 paragraf për t’u ruajtur'
      : '$count paragrafë për t’u ruajtur';

  @override
  String get epubEditStripMerged =>
      'Libri ndryshoi pasi i shkruatë këto ndryshime. Ato u zbatuan sërish '
      'aty ku teksti është i njëjtë.';

  @override
  String get epubEditContinue => 'Vazhdo ndryshimin';

  @override
  String get epubEditDiscard => 'Hiq';

  @override
  String get epubEditDiscardTitle => 'Të hiqen ndryshimet?';

  @override
  String get epubEditDiscardBody =>
      'Ndryshimet e këtij libri që nuk janë ruajtur do të humbasin. Kjo nuk '
      'mund të zhbëhet.';

  @override
  String epubEditUnplacedBanner(int count) => count == 1
      ? '1 nga paragrafët tuaj nuk u vendos dot në librin e ndryshuar'
      : '$count nga paragrafët tuaj nuk u vendosën dot në librin e ndryshuar';

  @override
  String get epubEditShow => 'Shfaq';

  @override
  String get epubEditUnplacedTitle => 'Paragrafë që nuk u vendosën dot';

  @override
  String get epubEditUnplacedBody =>
      'Libri ndryshoi pasi i shkruatë ata. Ata mbahen këtu derisa t’i '
      'vendosni në vendin e tyre ose t’i hiqni.';

  @override
  String get epubEditCopy => 'Kopjo';

  @override
  String get epubEditDismiss => 'Hiq';

  @override
  String get epubEditBookChanged =>
      'Libri ndryshoi në disk që nga hapja. Po lexohet sërish.';

  @override
  String get epubEditLoadFailed => 'Ky kapitull nuk u hap dot për ndryshim.';

  @override
  String epubEditEditorLabel(String chapter) => 'Po ndryshohet $chapter';

  @override
  String get epubEditLineBreak => 'Ndërprerje rreshti në paragraf';

  @override
  String get epubEditNewParagraph => 'Paragraf i ri';

  @override
  String get epubEditLeaveTitle => 'Të dilni me ndryshime të paruajtura?';

  @override
  String get epubEditLeaveBody =>
      'Ndryshimet tuaja nuk janë ruajtur ende në libër. Mbajini si skicë në '
      'këtë pajisje për të vazhduar më vonë, ose hiqini: kjo nuk mund të '
      'zhbëhet.';

  @override
  String get epubEditLeaveKeep => 'Mbaj skicën dhe dil';

  @override
  String get epubEditPreviousChange => 'Ndryshimi i mëparshëm';

  @override
  String get epubEditNextChange => 'Ndryshimi tjetër';

  @override
  String get epubEditNoChangeToShow =>
      'Nuk ka asgjë për të treguar në tekst: ndryshimet e mbetura janë '
      'paragrafë që keni hequr.';

  @override
  String get epubEditReadTooltip =>
      'Kthehu te leximi. Ndryshimet tuaja mbeten si skicë në këtë pajisje.';

  @override
  String get epubEditSaveTooltip =>
      'Shqyrtoni ndryshimet, pastaj ruajini në libër';

  @override
  String get epubEditCancelTooltip =>
      'Dil nga redaktori. Nëse ka ndryshime, ju zgjidhni çfarë bëhet me to.';

  @override
  String get epubReplaceTitle => 'Zëvendëso në libër';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 rezultat' : '$hits rezultate'} në '
      '${chapters == 1 ? '1 kapitull' : '$chapters kapituj'}';

  @override
  String epubReplaceChosen(int count) => 'të zgjedhura: $count';

  @override
  String get epubReplaceChooseAll => 'Zgjidh të gjitha rezultatet';

  @override
  String get epubReplaceScope =>
      'Kërkohet në tituj, paragrafë, elemente listash, citime dhe shënime në '
      'fund të faqes; jo në tabela dhe kod.';

  @override
  String epubReplaceButton(int count) => 'Zëvendëso të zgjedhurat ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '“$before” bëhet “$after”';

  @override
  String epubReplaceDone(int count) => 'Të zëvendësuara: $count.';

  @override
  String epubReplaceLeft(int count) => 'Të pazëvendësuara: $count';

  @override
  String get epubReplaceWhyLocked => 'në tekst që nuk mund të ndryshohet';

  @override
  String get epubReplaceWhyChanged => 'teksti ndryshoi ndërkohë';

  @override
  String get epubReplaceWhyEmpties => 'nuk do të mbetej asgjë nga paragrafi';

  @override
  String get epubReplaceWhyLink => 'një lidhje do të mbetej pa tekst';

  @override
  String get epubReplaceWhyUnwritable => 'fjalët nuk mund të shkruhen aty';

  @override
  String get epubReplaceWhyUnopened => 'kapitulli nuk u hap dot';

  @override
  String get epubLockBytes =>
      'teksti i tij nuk mund të shkruhet përsëri bajt pas bajti';

  @override
  String get epubLockNotXml => 'kapitulli nuk është i formuar saktë';

  @override
  String get epubLockNoBody => 'kapitulli nuk ka trup';

  @override
  String get epubLockNotTraced => 'vendi i tij në libër nuk u gjet';

  @override
  String get epubLockSeveralElements => 'përbëhet nga disa elemente të librit';

  @override
  String get epubLockMergedCells => 'një tabelë me qeliza të bashkuara';

  @override
  String get epubLockNestedTable => 'një tabelë brenda një tabele';

  @override
  String get epubLockUnevenRows =>
      'një tabelë me rreshta që kanë numër të ndryshëm qelizash';

  @override
  String get epubLockSvg => 'një vizatim vektorial';

  @override
  String get epubLockFormula => 'një formulë';

  @override
  String get epubLockForeign =>
      'përmban një element që teksti nuk mund ta ruajë';

  @override
  String get epubLockMissingPicture => 'një figurë që libri nuk e ka';

  @override
  String get epubLockCode => 'kod';

  @override
  String get epubLockTerm => 'një term i një liste përkufizimesh';

  @override
  String get epubLockCallout => 'një kuti e theksuar ose një diagram';

  @override
  String get epubLockTextAfterList => 'fjalë pas një liste të futur';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'një bllok HTML';

  @override
  String get epubLockLinkDefinition => 'një përkufizim lidhjeje';

  @override
  String get epubLockColumns => 'kolona';

  @override
  String get epubLockAppBlock => 'një bllok që një libër nuk mund ta mbajë';

  @override
  String get epubLockContents => 'përmbajtja e librit';

  @override
  String epubFailNotStorable(String what) =>
      'Një libër nuk mund ta ruajë këtë: $what.';

  @override
  String get epubFailNoteAdded =>
      'Nuk mund të shtohet një shënim në fund: shënimet në fund të një '
      'kapitulli i përkasin librit.';

  @override
  String get epubFailNoteStillCited =>
      'Teksti i një shënimi në fund u hoq ndërsa kapitulli e përmend ende.';

  @override
  String get epubFailDanglingNote =>
      'Ka një referencë te një shënim në fund që nuk ekziston.';

  @override
  String get epubFailTableColumns =>
      'Kolonat e një tabele nuk mund të shtohen ose hiqen.';

  @override
  String get epubFailTableAlignment =>
      'Kolonave të një tabele nuk mund t’u jepet rreshtim.';

  @override
  String get epubFailTaskBox =>
      'Një kuti zgjedhjeje nuk mund t’i shtohet një elementi liste dhe nuk '
      'mund t’i hiqet.';

  @override
  String get epubFailKindChange =>
      'Një bllok nuk mund të bëhet bllok i këtij lloji.';

  @override
  String get epubFailNoPlace => 'Në kapitull nuk ka vend për këtë bllok.';

  @override
  String get epubFailFormatting =>
      'Formatimi i këtij paragrafi nuk mund të ndryshohet.';

  @override
  String get epubFailRunsMerge =>
      'Heqja e tij do ta bashkonte tekstin nga të dyja anët në një paragraf '
      'të vetëm.';

  @override
  String get epubFailItemShape =>
      'Një element liste ose një shënim në fund mund të mbajë vetëm një bllok.';

  @override
  String get epubFailEmptyChapter => 'Kapitulli do të mbetej pa tekst.';

  @override
  String get epubFailUnreadable =>
      'Një bllok i librit nuk u lexua dot në mënyrë të sigurt.';

  @override
  String get epubFailMismatch =>
      'Kapitulli nuk do të lexohej mbrapsht ashtu siç u shkrua.';

  @override
  String get epubFailMalformed => 'Kapitulli nuk do të ishte i formuar saktë.';

  @override
  String get epubEditElsewhere => 'Ky libër po ndryshohet diku tjetër.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 paragraf i ndryshuar në “$book”'
      : '$count paragrafë të ndryshuar në “$book”';

  @override
  String get epubReviewWorking => 'Po lexohen ndryshimet tuaja…';

  @override
  String get epubReviewKindChanged => 'Ndryshuar';

  @override
  String get epubReviewKindReformatted => 'Formatimi u ndryshua';

  @override
  String get epubReviewKindAdded => 'Shtuar';

  @override
  String get epubReviewKindRemoved => 'Hequr';

  @override
  String get epubReviewKindMoved => 'Zhvendosur';

  @override
  String get epubReviewBefore => 'Para';

  @override
  String get epubReviewAfter => 'Pas';

  @override
  String get epubReviewUndo => 'Zhbëj këtë ndryshim';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 shenjë në shënimet tuaja përditësohet'
      : '$count shenja në shënimet tuaja përditësohen';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 shenjë mbetet në shënimin e saj, pa vend në libër'
      : '$count shenja mbeten në shënimet e tyre, pa vend në libër';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 theksim ndjek tekstin'
      : '$count theksime ndjekin tekstin';

  @override
  String epubReviewAnnotations(int count) =>
      count == 1 ? '1 anotim ndjek tekstin' : '$count anotime ndjekin tekstin';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 faqerojtës ndjek tekstin'
      : '$count faqerojtës ndjekin tekstin';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 lidhje për këtë libër përditësohet'
      : '$count lidhje për këtë libër përditësohen';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 pasazh nuk ka më vend në libër. Theksimi i tij mbetet në shënim.'
      : '$count pasazhe nuk kanë më vend në libër. Theksimet e tyre mbeten në '
            'shënime.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: “$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 citim që keni ndryshuar në shënimet tuaja lihet siç është.'
      : '$count citime që keni ndryshuar në shënimet tuaja lihen siç janë.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 shënim nuk u lexua dot. Do të provohet sërish kur të ruani.'
      : '$count shënime nuk u lexuan dot. Do të provohen sërish kur të ruani.';

  @override
  String get epubReviewTrash =>
      'Libri siç ishte shkon te koshi, ku mund ta riktheni.';

  @override
  String epubReviewSyncSize(String size) =>
      'Sinkronizimi do ta dërgojë sërish gjithë skedarin ($size).';

  @override
  String get epubReviewNoTrash =>
      'Koshi është çaktivizuar: nuk ka rrugë kthimi te libri siç ishte.';

  @override
  String get epubReviewNoTrashConfirm => 'Ruaj pa rrugë kthimi';

  @override
  String get epubReviewCannot => 'Ky paragraf nuk mund të shkruhet';

  @override
  String get epubReviewGoTo => 'Shko te paragrafi';

  @override
  String get epubReviewSave => 'Ruaj në libër';

  @override
  String get epubReviewDiscardAll => 'Hiq të gjitha';

  @override
  String get epubReviewKeepWriting => 'Vazhdo të shkruash';

  @override
  String get epubCoverMenu => 'Vendos kopertinën…';

  @override
  String get epubCoverTitle => 'Vendos kopertinën';

  @override
  String get epubCoverCurrent => 'Kopertina e tanishme';

  @override
  String get epubCoverNew => 'Kopertina e re';

  @override
  String get epubCoverChoose => 'Zgjidh një imazh…';

  @override
  String get epubCoverFromLibrary => 'Nga biblioteka…';

  @override
  String get epubCoverPaste => 'Ngjit një imazh';

  @override
  String get epubCoverLink => 'Adresa e një imazhi';

  @override
  String get epubCoverClipboardEmpty =>
      'Nuk ka imazh në kujtesën e fragmenteve.';

  @override
  String get epubCoverNotAPicture =>
      'Ky nuk është një imazh që Niman mund ta lexojë.';

  @override
  String get epubCoverTooLarge => 'Ky imazh është tepër i madh.';

  @override
  String get epubRewriteUnsaved =>
      'Ky libër po redaktohet ose ka ndryshime të paruajtura. Ruajini ose '
      'hiqini dhe pastaj provoni përsëri.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Ndërkohë libri ndryshoi në disk dhe nuk u shkrua asgjë. Provoni sërish.';

  @override
  String get epubCoverSet => 'Kopertina u vendos.';

  @override
  String get epubCoverSetTrash =>
      'Kopertina u vendos. Libri siç ishte është në kosh.';

  @override
  String get epubDetailsMenu => 'Redakto hollësitë…';

  @override
  String get epubDetailsTitle => 'Redakto hollësitë';

  @override
  String get epubDetailsTitleMissing => 'Një libër ka nevojë për titull.';

  @override
  String get epubDetailsAddAuthor => 'Shto autor';

  @override
  String get epubDetailsSortedAs => 'Renditur si';

  @override
  String get epubDetailsNumber => 'Numri';

  @override
  String get epubDetailsNumberWrong =>
      'Shkruani një numër, për shembull 3 ose 2.5.';

  @override
  String get epubDetailsYear => 'Viti';

  @override
  String get epubDetailsYearWrong =>
      'Shkruani vitin me shifra, për shembull 1923.';

  @override
  String get epubDetailsPublisher => 'Botuesi';

  @override
  String get epubDetailsLanguageWrong =>
      'Shkruani një kod gjuhe, për shembull sq, en ose pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifikuesi: $id';

  @override
  String get epubDetailsSubjects => 'Temat';

  @override
  String get epubDetailsAddSubject => 'Shto një temë';

  @override
  String get epubDetailsDescriptionNote =>
      'Ky përshkrim ka formatim, i cili humbet nëse e ndryshoni.';

  @override
  String get epubDetailsSavedTrash =>
      'U ruajt në libër. Libri siç ishte është në kosh.';

  @override
  String get epubContentsDamaged =>
      'Përmbajtja e këtij libri është në një skedar me gabime dhe nuk mund '
      'të redaktohet.';

  @override
  String get epubContentsEdit => 'Redakto përmbajtjen';

  @override
  String get epubContentsNone => 'Ky libër nuk ka përmbajtje.';

  @override
  String get epubContentsAddHere => 'Shto një zë këtu';

  @override
  String get epubContentsFind => 'Gjej titujt në tekst';

  @override
  String get epubContentsNoHeadings =>
      'Teksti nuk ka tituj që nuk janë tashmë në përmbajtje.';

  @override
  String get epubContentsNote =>
      'Heqja e një zëri nuk e heq kapitullin: teksti, theksimet dhe lidhjet '
      'mbeten aty ku janë.';

  @override
  String get epubContentsNotShown =>
      'Nuk shfaqet gjatë leximit: nuk ka titull ose nuk ka çfarë të hapë.';

  @override
  String get epubContentsFromText => 'Nga teksti';

  @override
  String get epubContentsDiffers =>
      'Ky libër ka dy përmbajtje, për lexues të rinj dhe të vjetër, dhe nuk '
      'thonë të njëjtën gjë. Pasi të ruhen, po.';

  @override
  String get epubContentsOnlyStart =>
      'Në këtë kapitull nuk mund të shënohet asgjë, prandaj zëri hapet në '
      'fillim të tij.';

  @override
  String get epubContentsEmpty => 'Përmbajtja ka nevojë për të paktën një zë.';

  @override
  String epubContentsLevel(int level) => 'Niveli $level';

  @override
  String get shelfDescriptionMore => 'Shfaq më shumë';

  @override
  String get shelfDescriptionLess => 'Shfaq më pak';

  @override
  String get epubReviewUnplacedNote => 'Nuk u vendos: mbetet në skicën tuaj';

  @override
  String get epubReviewEmpty => 'Nuk ka çfarë të ruhet.';

  @override
  String get epubReviewBroken => 'Ndryshimet nuk u shqyrtuan dot.';

  @override
  String get epubReviewBrokenChanged =>
      'Libri ndryshoi në disk. Kthehuni te redaktori: libri do të lexohet '
      'sërish.';

  @override
  String get epubSaving => 'Po ruhet…';

  @override
  String get epubSaved => 'U ruajt në libër.';

  @override
  String get epubSaveChanged =>
      'Libri ndryshoi në disk ndërsa shkruanit. Ndryshimet tuaja u zbatuan në '
      'tekstin e ri: shqyrtojini dhe ruajeni sërish.';

  @override
  String get epubSaveUnverified =>
      'Libri i ri nuk përputhej me të vjetrin, ndaj nuk u ndryshua asgjë.';

  @override
  String get epubSaveRefused =>
      'Ky libër nuk mund të ndryshohet më, ndaj nuk u ndryshua asgjë.';

  @override
  String get epubSaveUnwritable =>
      'Libri nuk u shkrua dot: nuk ka vend ose leje. Nuk u ndryshua asgjë.';

  @override
  String get epubSaveStale =>
      'Teksti ndryshoi ndërsa ndryshimet po kontrolloheshin. Shqyrtojini dhe '
      'ruajeni sërish.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Libri u ruajt, por 1 shënim nuk u përditësua dot.'
      : 'Libri u ruajt, por $count shënime nuk u përditësuan dot.';

  @override
  String get epubSaveTryAgain => 'Provo përsëri';

  @override
  String get epubSaveUnexpected =>
      'Libri nuk u ruajt dot. Nuk u ndryshua asgjë; hollësitë janë në '
      'regjistër.';

  @override
  String get epubShowControlsHint => 'Shfaq kontrollet';
  @override
  String get epubStatusClockTitle => 'Ora në ekran të plotë';
  @override
  String get epubStatusBatteryTitle => 'Bateria në ekran të plotë';
  @override
  String get epubStatusSubtitle =>
      'Gjatë leximit të një libri në ekran të plotë';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Lexo me zë';
  @override
  String get readAloudFromHere => 'Lexo me zë nga këtu';
  @override
  String get readAloudStop => 'Ndalo leximin';
  @override
  String get readAloudPrevious => 'Paragrafi i mëparshëm';
  @override
  String get readAloudNext => 'Paragrafi tjetër';
  @override
  String get readAloudPause => 'Pauzë';
  @override
  String get readAloudResume => 'Vazhdo';
  @override
  String readAloudSpeed(String speed) => 'Shpejtësia $speed';
  @override
  String get readAloudSpeedTitle => 'Shpejtësia';
  @override
  String get readAloudVoice => 'Zëri';
  @override
  String get readAloudVoiceTitle => 'Zëri dhe shpejtësia';
  @override
  String readAloudVoiceNumber(int n) => 'Zëri $n';
  @override
  String get readAloudDefault => 'Zëri i parazgjedhur';
  @override
  String get readAloudLanguage => 'Gjuha';
  @override
  String get readAloudFromBook => 'nga libri';
  @override
  String get readAloudOnDevice => 'në pajisje';
  @override
  String get readAloudNeedsNetwork => 'kërkon rrjet';
  @override
  String readAloudListen(String voice) => 'Dëgjo: $voice';
  @override
  String get readAloudSettings => 'Cilësimet e kthimit të tekstit në të folur';
  @override
  String get readAloudBackToVoice => 'Kthehu te zëri';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · paragrafi $paragraph nga $paragraphs';
  @override
  String get readAloudPaused => 'Në pauzë';
  @override
  String get readAloudDeviceVoice => 'zëri i pajisjes';
  @override
  String readAloudNoVoiceTitle(String language) => 'Nuk ka zë për $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Ky libër është në $language, por pajisja nuk ka zë për këtë gjuhë. Mund '
      'të instaloni një në cilësimet e sistemit për kthimin e tekstit në të '
      'folur, ose ta lexoni me zërin e parazgjedhur.';
  @override
  String get readAloudUseDefault => 'Përdor zërin e parazgjedhur';
  @override
  String get readAloudInstallVoice => 'Instalo një zë';
  @override
  String get readAloudSample => 'Kështu lexon ky zë.';
  @override
  String get readAloudChannel => 'Lexim me zë';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Formati i lidhjes';
  @override
  String get linkTypeSubtitle => 'Çfarë butoni i lidhjeve në redaktor shtyn';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Përditëso lidhjet pas riemërtimit ose zhvendosjes';
  @override
  String get linkUpdateSubtitle =>
      'Çfarë ndodh me lidhjet drejt një shënimi ose dosjeje që riemërtohet '
      'ose zhvendoset';
  @override
  String get linkUpdateAutomatic => 'Automatikisht';
  @override
  String get linkUpdateAsk => 'Pyet çdo herë';
  @override
  String get linkUpdateNever => 'Asnjëherë';
  @override
  String get linkUpdateAskTitle => 'Të përditësohen lidhjet?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Shënime që lidhen me atë që u zhvendos: $notes. Të përditësohen '
      'lidhjet e tyre?';
  @override
  String get linkUpdateConfirm => 'Përditëso';
  @override
  String get linkUpdateKeep => 'Lëri siç janë';
  @override
  String get newItemLocationTitle => 'Shënimet dhe tresat e reja shkojnë në';
  @override
  String get newItemLocationRoot => 'Rrënjë e bibliotekës';
  @override
  String get newItemLocationOpenNote => 'Tresa e shënimit të hapur';
  @override
  String get indentWidthTitle => 'Gjerësia e indenteve';
  @override
  String get indentWidthSubtitle =>
      'Hapësirat që shtohen për çdo nivel indente në redaktor';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Gjuha';
  @override
  String get languageSubtitle => 'Gjuha e tekstit të vetë aplikacionit';
  @override
  String get languageSystem => 'Sistemi';
  @override
  String get weekStartTitle => 'Dita e parë e javës';
  @override
  String get weekStartSubtitle =>
      'Nga cila ditë e nisin javën kalendarët. Ajo e sistemit si '
      'parazgjedhje; një ditë e zgjedhur këtu vlen në çdo pajisje të '
      'bibliotekës.';
  @override
  String get weekStartSystem => 'Sistemi';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Shto element';
  @override
  String get listAddTooltip => 'Shto element';
  @override
  String get listEmpty => "Ende s'ka elemente";
  @override
  String get listDragHandleLabel => 'Rirrendni elementin';
  @override
  String get shoppingListName => 'Listë pazari';
  @override
  String get checklistName => 'Listë kontrolli';
  @override
  String get shoppingQuantityLabel => 'Sasia';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => "Ende s'ka regjistrime";
  @override
  String get audioRecord => 'Regjistro';
  @override
  String get audioStop => 'Ndalo';
  @override
  String get audioPlay => 'Luaj';
  @override
  String get audioDelete => 'Fshi regjistrimin';
  @override
  String get audioImport => 'Importo një skedar audio';
  @override
  String get audioRecording => 'Po regjistrohet…';
  @override
  String get audioPermissionDenied =>
      'Leja për mikrofonin u refuzua — nevojitet për regjistrim.';
  @override
  String get newAudioNoteTitle => 'Shënim zanor i ri';
  @override
  String get newAudioNoteDefault => 'Regjistrimi im';
  @override
  String get showAudioTooltip => 'Shfaq regjistrimet';
  @override
  String get audioMessageHint => 'Shkruaj një shënim…';
  @override
  String get audioSend => 'Dërgo';
  @override
  String get audioRename => 'Riemërto regjistrimin';
  @override
  String get audioDescriptionHint => 'Përshkruaj këtë regjistrim…';
  @override
  String get audioEditDescription => 'Ndrysho përshkrimin';
  @override
  String get audioCopyDescription => 'Kopjo përshkrimin';
  @override
  String get audioDescriptionCopied => 'Përshkrimi u kopjua';
  @override
  String get audioDeleteNote => 'Fshi shënimin';
  @override
  String get audioEditNote => 'Ndrysho shënimin';
  @override
  String get audioPause => 'Pauzë';
  @override
  String get audioSpeed => 'Shpejtësia e luajtjes';
  @override
  String get audioEditTitle => 'Ndrysho titullin';
  @override
  String get audioTitleHint => 'Titulli i këtij regjistrimi…';
  @override
  String audioUntitled(int n) => 'Regjistrimi $n';
  @override
  String get audioMoreActions => 'Më shumë veprime';
  @override
  String get audioDiscardRecording => 'Hidh regjistrimin';
  @override
  String get audioPauseRecording => 'Pezullo regjistrimin';
  @override
  String get audioResumeRecording => 'Vazhdo regjistrimin';
  @override
  String get audioRecordingPaused => 'Në pauzë';
  @override
  String get audioSavingRecording => 'Po ruhet…';

  @override
  String get audioSlideUpToLock => 'Rrëshqit lart për të bllokuar';
  @override
  String get audioPlayFailed => 'Audioja nuk u luajt dot';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Shënim i shpejtë';
  @override
  String get trayOpen => 'Hap Niman';
  @override
  String get trayQuit => 'Dil';
  @override
  String get closeToTrayTitle => 'Mbyll në zonën e njoftimeve';
  @override
  String get closeToTraySubtitle =>
      '× e dritares fsheh Niman dhe e lë në punë, kështu kujtesat vijnë '
      'përsëri. Dilet nga menuja e ikonës.';
  @override
  String get shortcutNewTodo => 'Detyrë e re';
  @override
  String get shortcutNewNote => 'Shënim i ri';
  @override
  String get shortcutNewList => 'Listë e re';
  @override
  String get shortcutNewAudio => 'Shënim zanor i ri';
  @override
  String get shortcutToggleSidebar => 'Shfaq ose fsheh pemën e skedarëve';
  @override
  String get shortcutCloseTab => 'Mbyll shënimin aktual';
  @override
  String get shortcutReopenTab => 'Rihap skedën e mbyllur';
  @override
  String get shortcutNextTab => 'Shënimi i hapur pasues';
  @override
  String get shortcutPreviousTab => 'Shënimi i hapur paraardhës';
  @override
  String get shortcutNoteBack => 'Prapa';
  @override
  String get shortcutNoteForward => 'Përpara';
  @override
  String get shortcutEditorSection => 'Në redaktor';
  @override
  String get shortcutFormatSection => 'Formatimi';
  @override
  String get shortcutCursorSection => 'Kursori dhe përzgjedhja';
  @override
  String get cursorWordLeft => 'Fjala majtas';
  @override
  String get cursorWordRight => 'Fjala djathtas';
  @override
  String get cursorRowStart => 'Fillimi i rreshtit të shfaqur';
  @override
  String get cursorRowEnd => 'Fundi i rreshtit të shfaqur';
  @override
  String get cursorLineStart => 'Fillimi i rreshtit';
  @override
  String get cursorLineEnd => 'Fundi i rreshtit';
  @override
  String get cursorNoteStart => 'Fillimi i shënimit';
  @override
  String get cursorNoteEnd => 'Fundi i shënimit';
  @override
  String get cursorParagraphUp => 'Paragrafi i mëparshëm';
  @override
  String get cursorParagraphDown => 'Paragrafi tjetër';
  @override
  String get cursorPageUp => 'Faqja lart';
  @override
  String get cursorPageDown => 'Faqja poshtë';
  @override
  String get cursorDeleteWordBefore => 'Fshi fjalën para';
  @override
  String get cursorDeleteWordAfter => 'Fshi fjalën pas';
  @override
  String get cursorDeleteToLineStart => 'Fshi deri në fillim të rreshtit';
  @override
  String get cursorDeleteToLineEnd => 'Fshi deri në fund të rreshtit';
  @override
  String cursorSelect(String what) => 'Përzgjidh: $what';
  @override
  String get shortcutFind => 'Kërko';
  @override
  String get shortcutReplace => 'Gjej dhe zëvendëso';
  @override
  String get shortcutSavingNote =>
      'Ndryshimet ruhen automatikisht, pra nuk ka shkurtore për ruajtje.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Po ngarkohet…';
  @override
  String get noteStatusSaving => 'Po ruhet…';
  @override
  String get noteStatusUnsaved => 'E paruajtur';
  @override
  String get noteStatusSaved => 'E ruajtur';
  @override
  String get noteStatusError => 'Gabim';
  @override
  String get noteStatusSaveFailed => 'Pa ruajtur · provo sërish';
  @override
  String get noteSaveFailedSnack =>
      'Shënimi nuk u ruajt. Niman do të provojë sërish.';
  @override
  String get noteStatusGone => 'Nuk është në disk · ruaje përsëri';
  @override
  String get noteGoneSnack =>
      'Kjo shënim nuk është më në disk. Teksti i tij ruhet këtu — '
      'prekni statusin për ta ruajtur përsëri.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Nuk u ruajt "$name". Teksti i tij ruhet në memorie.';
  @override
  String get noteChangedOnDisk =>
      'Një program tjetër e ndryshoi këtë shënim. Ajo version ruhet në '
      'histori.';
  @override
  String get noteNotText =>
      'Ky skedar nuk është shënim teksti, ndaj Niman nuk mund ta shfaqë këtu.';
  @override
  String get noteReadAsWindows1252 =>
      'Ky skedar nuk është UTF-8, kështu që u lexua si Windows-1252. Kur '
      'ruhet, do të shkruhet si UTF-8.';
  @override
  String get noteLoadFailed => 'Ky shënim nuk mund të hapej.';
  @override
  String get noteLoadMissing => 'Skedari i këtij shënimi nuk është më në disk.';
  @override
  String get noteLoadDenied => 'Niman nuk ka leje ta lexojë këtë shënim.';
  @override
  String get noteLoadLocked =>
      'Një program tjetër po e përdor këtë shënim. Provo sërish pas pak.';
  @override
  String wordCount(int count) => '$count fjalë';
  @override
  String wordGoalTooltip(int count, int goal) =>
      'Synimi i fjalëve: $count / $goal';
  @override
  String get outlineTooltip => 'Përmbajtja';
  @override
  String get outlineNoHeadings => 'Nuk ka tituj';
  @override
  String get outlineNoTitle => '(pa titull)';

  // Editor toolbar: one name per button, used as its tooltip in the
  // editor and as its row title in the toolbar settings.
  @override
  String get toolbarBold => 'Të trashë';
  @override
  String get toolbarItalic => 'Kursiv';
  @override
  String get toolbarStrikethrough => 'E anashëzvarrë';

  @override
  String get toolbarHighlight => 'E theksuar';
  @override
  String get toolbarSuperscript => 'Superskript';
  @override
  String get toolbarUnderline => 'Nënsvizur';
  @override
  String get toolbarLink => 'Lidhje';
  @override
  String get toolbarCode => 'Bllok kodi';
  @override
  String get toolbarImage => 'Vendos foto';
  @override
  String get toolbarTable => 'Tabelë';

  @override
  String get toolbarColumns => 'Kolona';

  @override
  String get columnsLeft => 'Kolona e majtë';

  @override
  String get columnsRight => 'Kolona e djathtë';
  @override
  String get tableRow => 'Rresht';
  @override
  String get tableColumn => 'Kolonë';
  @override
  String get tableAddRowAbove => 'Shto rresht sipër';
  @override
  String get tableAddRowBelow => 'Shto rresht poshtë';
  @override
  String get tableMoveRowUp => 'Lëviz rreshtin lart';
  @override
  String get tableMoveRowDown => 'Lëviz rreshtin poshtë';
  @override
  String get tableDuplicateRow => 'Dyfisho rreshtin';
  @override
  String get tableDeleteRow => 'Fshi rreshtin';
  @override
  String get tableAddColumnLeft => 'Shto kolonë majtas';
  @override
  String get tableAddColumnRight => 'Shto kolonë djathtas';
  @override
  String get tableMoveColumnLeft => 'Lëviz kolonën majtas';
  @override
  String get tableMoveColumnRight => 'Lëviz kolonën djathtas';
  @override
  String get tableAlignLeft => 'Rreshto majtas';
  @override
  String get tableAlignCenter => 'Në qendër';
  @override
  String get tableAlignRight => 'Rreshto djathtas';
  @override
  String get tableDuplicateColumn => 'Dyfisho kolonën';
  @override
  String get tableDeleteColumn => 'Fshi kolonën';
  @override
  String get tableSortAscending => 'Rendit sipas kolonës (A → Z)';
  @override
  String get tableSortDescending => 'Rendit sipas kolonës (Z → A)';
  @override
  String get tableAddRow => 'Shto rresht';
  @override
  String get tableAddColumn => 'Shto kolonë';
  @override
  String get cheatsheetTitle => 'Përmbledhje e Markdown';
  @override
  String get cheatsheetCopy => 'Kopjo';
  @override
  String get cheatsheetCopied => 'U kopjua';
  @override
  String get copyCode => 'Kopjo kodin';
  @override
  String get codeCopied => 'Kodi u kopjua';
  @override
  String get cheatsheetInsert => 'Fut në shënim';
  @override
  String get cheatHeadings => 'Titujt';
  @override
  String get cheatEmphasis => 'I trashë, i pjerrët, i vijëzuar';
  @override
  String get cheatHtmlFormats => 'I nënvizuar, eksponent, indeks';
  @override
  String get cheatLists => 'Listat';
  @override
  String get cheatChecklists => 'Lista kontrolli';
  @override
  String get cheatQuotes => 'Citimet';

  @override
  String get cheatCallouts => 'Blloqe të theksuara';
  @override
  String get cheatLinks => 'Lidhjet';
  @override
  String get cheatWikilinks => 'Lidhje me shënime';
  @override
  String get cheatEmbeds => 'Imazhe dhe ngulitje';
  @override
  String get cheatTags => 'Etiketat';
  @override
  String get cheatInlineCode => 'Kod në fjali';
  @override
  String get cheatCodeBlocks => 'Blloqe kodi';
  @override
  String get cheatMath => 'Matematikë';
  @override
  String get cheatTables => 'Tabelat';

  @override
  String get cheatColumns => 'Kolona';
  @override
  String get cheatFootnotes => 'Shënimet në fund';
  @override
  String get cheatRule => 'Vijë horizontale';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'Metadata EPUB';
  @override
  String get cheatTemplates => 'Vendmbajtësit e shablloneve';
  @override
  String get menuAddLink => 'Shto lidhje';
  @override
  String get menuAddExternalLink => 'Shto lidhje të jashtme';
  @override
  String get menuOpenLink => 'Hap lidhjen';
  @override
  String get menuCopyLink => 'Kopjo lidhjen';
  @override
  String get menuFormat => 'Formati';
  @override
  String get menuParagraph => 'Paragrafi';
  @override
  String get menuInsert => 'Fut';
  @override
  String get menuBody => 'Tekst i thjeshtë';
  @override
  String get formatSubscript => 'Indeks';
  @override
  String get formatInlineCode => 'Kod';
  @override
  String get insertFootnote => 'Shënim në fund';
  @override
  String get insertCallout => 'Bllok i theksuar';
  @override
  String get insertRule => 'Vijë horizontale';
  @override
  String get insertCodeBlock => 'Bllok kodi';
  @override
  String get insertMathBlock => 'Bllok matematik';
  @override
  String get menuHeadingWord => 'Titull';
  @override
  String get toolbarHeading => 'Titull';
  @override
  String get toolbarList => 'Listë';
  @override
  String get toolbarOrderedList => 'Listë me numra';
  @override
  String get toolbarChecklist => 'Listë kontrolli';
  @override
  String get toolbarQuote => 'Citat';
  @override
  String get toolbarIndent => 'Indente';
  @override
  String get toolbarOutdent => 'Më pak indent';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Mjete';
  @override
  String get formatPanelOpen => 'Paneli i formatimit';
  @override
  String get toolbarInlineMath => 'Formulë brenda rreshtit';
  @override
  String get toolbarEmbedNote => 'Fut një shënim';
  @override
  String get formatPanelBack => 'Kthehu te tastiera';
  @override
  String get formatPanelBody => 'Tekst';
  @override
  String get formatPanelImage => 'Foto';
  @override
  String get formatPanelNoImage =>
      'Jashtë një biblioteke nuk ka ku të kopjohet fotoja';
  @override
  String get editorToolsTitle => 'Mjetet e redaktuesit';
  @override
  String get toolCountListTitle => 'Numëro një listë';
  @override
  String get toolCountListSubtitle =>
      'Mbledh atë që rendisin rreshtat, si listë kontrolli';
  @override
  String get toolCountListNeedsList => 'Ky shënim nuk ka listë për të numëruar';
  @override
  String get tallySourceLabel => 'Listë';
  @override
  String get tallyCutLabel => 'Lexo çdo rresht si';
  @override
  String get tallyCutDash => 'Emri - vlerat';
  @override
  String get tallyCutColon => 'Emri: vlerat';
  @override
  String get tallyCutCommas => 'Vlera të ndara me presje';
  @override
  String get tallyCutWhole => 'I gjithë rreshti, si një vlerë e vetme';
  @override
  String get tallySortLabel => 'Renditja';
  @override
  String get tallySortCount => 'Më të shumtat në fillim';
  @override
  String get tallySortAlphabetical => 'Alfabetike';
  @override
  String get tallySortFirstSeen => 'Sipas listës';
  @override
  String get tallyInsert => 'Fut';
  @override
  String get tallyUpdate => 'Përditëso';
  @override
  String get tallyNothingToCount => "Këtu s'ka asgjë për të numëruar";
  @override
  String get headingDialogTitle => 'Niveli i titullit';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Shiriti i redaktorit';
  @override
  String get toolbarSettingsHint =>
      "Tërhiq për t'i rirrendur; syu i shfaq ose i fsheh butonin.";
  @override
  String get toolbarShowButton => 'Shfaq';
  @override
  String get toolbarHideButton => 'Fshih';
  @override
  String get toolbarResetOrder => 'Kthe në fillim';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Shfaq parapamjen';
  @override
  String get showEditorTooltip => 'Shfaq redaktorin';
  @override
  String get noteModeEdit => 'Redakto';
  @override
  String get noteModeRead => 'Lexo';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Kërkim shënimesh';
  @override
  String get searchModeWords => 'Fjalë';
  @override
  String get searchModeContains => 'Përmban';
  @override
  String get searchEmptyHint =>
      'Shkruani për të kërkuar në bibliotekë. Shtoni filtra si #etiketa, '
      'in:dosja ose status:draft; butoni ? tregon sintaksën';
  @override
  String get searchTooShortHint => 'Shkruani të paktën 2 shenja';
  @override
  String get searchBooksTitle => 'Kërko brenda PDF-ve dhe librave';
  @override
  String get searchBooksSubtitle =>
      'Lexon në prapavijë tekstin e PDF-ve dhe EPUB-ve të bibliotekës '
      'që kërkimi ta gjejë. Zgjat nga minuta në orë, dhe fjalët ruhen '
      'në një skedar vetëm në këtë pajisje.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Libra të lexuar: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Nuk u lexuan: $count';
  @override
  String get searchBooksNone => 'Nuk ka PDF ose EPUB në bibliotekë';
  @override
  String get searchNoMatches => 'Nuk ka përputhje';
  @override
  String get searchLoadMore => 'Shfaq më shumë';
  @override
  String get searchFiltersTooltip => 'Filtrat';
  @override
  String get searchFilterTag => 'Etiketa';
  @override
  String get searchFilterFolder => 'Dosja';
  @override
  String get searchFilterModifiedSince => 'Ndryshuar që nga';
  @override
  String get searchFilterModifiedBefore => 'Ndryshuar para';
  @override
  String get searchFilterCreatedSince => 'Krijuar që nga';
  @override
  String get searchFilterCreatedBefore => 'Krijuar para';
  @override
  String get searchFilterHasLinks => 'Ka lidhje';
  @override
  String get searchFilterHasTasks => 'Ka detyra të hapura';
  @override
  String get searchFilterType => 'Lloji i shënimit';
  @override
  String get searchFilterLinksTo => 'Lidhet me';
  @override
  String get searchOrderRelevance => 'Përkatësia';
  @override
  String get searchHelpTitle => 'Sintaksa e kërkimit';
  @override
  String get searchHelpWords => 'Të dyja fjalët; e fundit edhe si fillim fjale';
  @override
  String get searchHelpPhrase => 'Fraza e saktë';
  @override
  String get searchHelpNot => 'Pa fjalën';
  @override
  String get searchHelpOr => 'Njëra ose tjetra (OR me shkronja të mëdha)';
  @override
  String get searchHelpTag => 'Ka etiketën';
  @override
  String get searchHelpField => 'Fusha frontmatter (vlen edhe status = draft)';
  @override
  String get searchHelpFolder => 'Brenda dosjes';
  @override
  String get searchHelpDates =>
      'Ndryshuar ose krijuar: një vit, një muaj ose një ditë, me > < >= <=';
  @override
  String get searchHelpCompare =>
      'shënime sipas numrit ose datës në një veti, edhe 18..30';
  @override
  String get searchHelpSort =>
      'sipas radhës së një vetie; me minus, më të mëdhatë të parat';
  @override
  String get searchHelpLinks => 'Ka një lidhje me një shënim tjetër';
  @override
  String get searchHelpType => 'Shënime të këtij lloji';
  @override
  String get searchHelpLinksTo => 'Shënime që lidhen me shënimin';
  @override
  String get searchHelpNotes =>
      'OR lidh dy fjalë ose dy filtra; mes një fjale dhe një filtri është '
      'thjesht fjala OR.';
  @override
  String get searchInFolderAction => 'Kërko në këtë dosje';
  @override
  String get searchRecentTitle => 'Kërkimet e fundit';
  @override
  String get searchSavedTitle => 'Kërkimet e ruajtura';
  @override
  String get searchRemoveRecent => 'Hiq nga kërkimet e fundit';
  @override
  String get searchSaveQuery => 'Ruaj këtë kërkim';
  @override
  String get searchUnsaveQuery => 'Hiq nga kërkimet e ruajtura';
  @override
  String get searchSavedMoveToTop => 'Lëviz në krye';
  @override
  String get searchStop => 'Ndalo';
  @override
  String searchScanning(int scanned, int total) =>
      'Po kërkohet… $scanned nga $total shënime';
  @override
  String searchShowingFirst(int shown, int total) =>
      'Të parat $shown nga $total';
  @override
  String searchTasksAndEvents(int count) => 'Detyrat dhe ngjarjet · $count';
  @override
  String searchInBooks(int count) => 'Në libra · $count';
  @override
  String searchBookPage(String page) => 'Faqja $page';
  @override
  String searchNotes(int count) => 'Shënime · $count';
  @override
  String searchMatches(int count) => '$count përputhje';
  @override
  String searchMatchesAtLeast(int count) => '$count+ përputhje';
  @override
  String get searchMatchesFurther => 'Përputhje më tej';
  @override
  String get searchLookingInIndex => 'Po kërkohet te fjalët e indeksit…';
  @override
  String get searchInsideWords =>
      'Nuk u gjetën fjalë të plota — po shfaqen përputhje brenda fjalëve';
  @override
  String get searchNoWholeWords => 'Nuk u gjetën fjalë të plota';
  @override
  String get searchInsideWordsScan => 'Kërko brenda fjalëve (lexon çdo shënim)';
  @override
  String searchDidYouMean(String text) => 'A donit të thoni $text?';
  @override
  String searchGoal(String scope) => 'Objektivi: $scope';

  // Replace (T-M3-10): the search screen's optional exact-word replace.
  @override
  String get replaceTooltip => 'Zëvendëso…';
  @override
  String get replaceInNoteAction => 'Zëvendëso në këtë shënim…';
  @override
  String get replaceInThisNote => 'Zëvendëso në këtë shënim';
  @override
  String get replaceWithLabel => 'Zëvendëso me';
  @override
  String get replaceCaseSensitive => 'Ndart shkrim të madh/të vogël';
  @override
  String get replaceWholeWordsHint =>
      'zëvendësohen vetëm përputhjet e plota të fjalëve të tëra';
  @override
  String get replaceConfirm => 'Zëvendëso';
  @override
  String get replaceCancel => 'Mbyll';
  @override
  String get replaceUnavailable =>
      "Zëvendësimi aktualisht s'është i disponueshëm";

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'zëvendësohet çdo shfaqje e tekstit, edhe brenda fjalëve';
  @override
  String get replaceRegexHint =>
      r'shprehja lexohet rresht pas rreshti; $1 fut një grup';
  @override
  String replaceRegexInvalid(String message) =>
      'Shprehje e pavlefshme: $message';

  @override
  String get replaceRegexEmpty =>
      'Shprehja mund të mos përputhet me asnjë tekst dhe do të zëvendësonte '
      'kudo: bëje të përputhet me ndonjë tekst';
  @override
  String replaceScopeCapped(int count) =>
      'në $count shënimet e para të gjetura: pamja paraprake ndalon aty, '
      'zëvendësimi arrin çdo shënim';
  // Editor find & replace (the classic in-note bar, re_editor's find
  // controller + NimanFindPanel).
  @override
  String get findInNoteTooltip => 'Gjej në shënim';
  @override
  String get editorFindHint => 'Gjej';
  @override
  String get editorReplaceHint => 'Zëvendëso';
  @override
  String get editorFindCaseTooltip => 'Përputhje e shkrimit';
  @override
  String get editorFindWholeWordTooltip => 'Fjalë të plota';
  @override
  String get editorFindRegexTooltip => 'Shprehje e rregullt';
  @override
  String get editorFindInSelectionTooltip => 'Në përzgjedhje';
  @override
  String get editorFindPreserveCaseTooltip => 'Ruaj shkronjat e mëdha/të vogla';
  @override
  String get editorFindInvalidPattern => 'Model i pavlefshëm';
  @override
  String get editorFindPreviousTooltip => 'Përputhja e mëparshme';
  @override
  String get editorFindNextTooltip => 'Përputhja tjetër';
  @override
  String get editorFindCloseTooltip => 'Mbyll kërkimin';
  @override
  String get readerFindListTooltip => 'Të gjitha përputhjet';
  @override
  String get readerContentsFilter => 'Filtro titujt';
  @override
  String get editorFindReplaceModeTooltip => 'Modi i zëvendësimit';
  @override
  String get editorReplaceOneTooltip => 'Zëvendëso këtë përputhje';
  @override
  String get editorReplaceAllTooltip => 'Zëvendëso të gjitha';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Etiketat';
  @override
  String get tagsTitle => 'Etiketat';
  @override
  String get tagsEmpty =>
      "Ende s'ka etiketa — shtoni #etiketë ose tags në frontmatter";
  @override
  String get tagsBackTooltip => 'Kthehu te kërkimi';
  @override
  String get tagsNotesEmpty => 'Nuk ka shënime me këtë etiketë';
  @override
  String tagsNotesCapped(int limit) =>
      'Shfaqen vetëm $limit të parat — kërkoni etiketën për ta ngjerrë';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Riemërto etiketën';
  @override
  String get tagRenameField => 'Emri i ri';
  @override
  String tagRenameCount(int notes) => 'Do të rishkruhen $notes shënime';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag ekziston tashmë: të dyja etiketat do të bashkohen';
  @override
  String get tagRenameMergeAction => 'Bashko';
  @override
  String get tagRenameInvalid =>
      'Një etiketë përbëhet nga shkronja, shifra, _ dhe -, me / mes pjesëve';
  @override
  String tagRenameDone(String tag, int notes) =>
      'U riemërtua në #$tag në $notes shënime';
  @override
  String tagRenameFailed(int failed) => ' ($failed nuk u shkruan dot)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Titulli "$from" tani është "$to": të përditësohen lidhjet në $notes '
      'shënime?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'U riemërtuan $headings tituj: të përditësohen lidhjet në $notes '
      'shënime?';
  @override
  String get headingLinksUpdate => 'Përditëso lidhjet';
  @override
  String headingLinksDone(int notes) =>
      'Lidhjet u përditësuan në $notes shënime';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Përmendje pa lidhje';
  @override
  String get unlinkedMentionsEmpty =>
      'Asnjë shënim tjetër nuk e përmend këtë pa lidhje';
  @override
  String get unlinkedMentionsLink => 'Lidhe';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => "Lidhja s'u gjet";
  @override
  String get headingNotFoundTitle => "Titulli s'u gjet";
  @override
  String get blockNotFoundTitle => "Blloku s'u gjet";
  @override
  String get ambiguousLinkTitle => 'Shënime të shumta përputhen';
  @override
  String get linksToNoteTitle => 'Lidhje me këtë shënim';
  @override
  String get linksToNoteEmpty => 'Asnjë shënim nuk lidhet ende këtu';
  @override
  String get linksToNoteEmbed => 'e ngulitur';
  @override
  String get linksToNoteFurther => 'Përmendur më poshtë';
  @override
  String linksUpdating(int done, int total) =>
      'Po përditësohen lidhjet: $done nga $total';
  @override
  String get openLinkFailed => "Lidhja s'u hap";

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Shënimi nuk ekziston';
  @override
  String missingNoteDialogBody(String path) => 'Krijoj „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Përfunduar';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Të gjitha datat';
  @override
  String get todoFilter => 'Filtrat';
  @override
  String get todoNoTokens => "S'ka tokene në këtë listë";
  @override
  String get todoEmptyOpen => "Ende s'ka detyra të hapura";
  @override
  String get todoEmptyFiltered => 'Nuk ka detyra që përputhen';
  @override
  String get todoTitle => 'Detyrat';
  @override
  String get todoAddTooltip => 'Shto detyrë';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'Formati todo.txt';
  @override
  String get todoHelpTooltip => 'Ndihmë për formatin';
  @override
  String get todoHelpIntro =>
      'Detyrat tuaja janë një skedar i thjeshtë teksti, një detyrë në '
      "rresht. Niman e shkruan sintaksën për ju, por s'fsheh asgjë: "
      'mund të ndryshoni skedarin në çdo redaktor, dhe Niman do ta '
      'lexojë prapa.';
  @override
  String get todoHelpFilesTitle => 'Dy skedarë';
  @override
  String get todoHelpFilesBody =>
      'Detyrat e hapura janë në todo.txt në rrënjën e bibliotekës. '
      'Përfundimi i një detyre e shton rreshtin në done.txt, kështu '
      'që todo.txt mbetet i shkurtër. Nëse një rresht i përfunduar '
      'përsëri zëvendësohet në todo.txt, Niman e arkivon në leximin '
      'tjetër.';
  @override
  String get todoHelpLineTitle => 'Anatomia e rreshtit';
  @override
  String get todoHelpLineBody =>
      'Gjithçka para përshkrimit është opsionale dhe duhet të vijë në '
      'këtë rend:';
  @override
  String get todoHelpDoneBody =>
      'E shënon detyrën e përfunduar. Niman e shton kur e shënon '
      'katrocin.';
  @override
  String get todoHelpPriority => '(A) te (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Përparësi. A është më e larta. Shfaqet si shenjë në listë.';
  @override
  String get todoHelpDatesBody =>
      'Data e përfundimit, pastaj data e kriimit. Me vetëm një datë, '
      'ajo është data e kriimit, përveç nëse rreshti fillon me x.';
  @override
  String get todoHelpTokensTitle => 'Projektet, kontekstet dhe etiketat';
  @override
  String get todoHelpTokensBody =>
      'Kudo në përshkrim, një fjalë me një prej këtyre prefikseve '
      "bëhet një etiketë me të cilën mund të filtroni. Gjithçka s'është "
      'e përcaktuar përpara: tokeni ekziston sapo e shkruani.';
  @override
  String get todoHelpProjectBody =>
      'Çfarë e bëhet detyra, p.sh. +ndërtim ose +tezë.';
  @override
  String get todoHelpContextBody =>
      'Ku ose si do ta kryeni, p.sh. @shtëpi ose @telefoni';
  @override
  String get todoHelpHashtagBody =>
      "Etiketë e lirë, për gjithçka që dy të tjerat s'e mbuluan";
  @override
  String get todoHelpTagsTitle => 'Datat dhe kujtesat';
  @override
  String get todoHelpTagsBody =>
      'Këto janë etiketa key:value. Niman i shkruan nga dialogu i '
      'detyrës, dhe i lexon kudo që të shfaqen në rresht.';
  @override
  String get todoHelpDueBody =>
      'Data e skadhencës. Vendos bojnë e shenjës dhe filtrat e '
      'skadhencës.';
  @override
  String get todoHelpRemBody =>
      'Kur dërgohet njoftimi, në orën tuaj lokale. Vihet edhe me ekran '
      'të fikur dhe me aplikacion të mbyllur.';
  @override
  String get todoHelpRemDesktop =>
      'Në desktop, Niman duhet të jetë duke punuar kur vjen koha: '
      'kujtesa shfaqet derisa aplikacioni është hapur, dhe kur është '
      "mbyllur asgjë s'vitet.";
  @override
  String get todoHelpOtherBody =>
      'Ruhen saktësisht siç janë të shkruara, pra etiketat nga '
      'aplikacione të tjera todo.txt kalojnë rrotën. Niman nuk vepron '
      "mbi të, rec: included: detyra përsëritëse ende s'përsëritet.";
  @override
  String get todoHelpEditTitle => 'Ndryshime jashtë Niman';
  @override
  String get todoHelpEditBody =>
      'Një detyrë që nuk e keni prekur kthehet bajt pas bajti, '
      'përfshirë hapësirat e çuditshme. Ndryshoni një rresht, dhe '
      'Niman e rishkruan vetëm atë rresht në formën e tij normale, '
      'duke lënë pjesën tjetër të skedarit të pandryshuar.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Shto detyrë';
  @override
  String get todoEditTitle => 'Ndrysho detyrë';
  @override
  String get todoDescriptionHint => 'Përshkrimi';
  @override
  String get todoCancel => 'Anulo';
  @override
  String get todoSave => 'Ruaj';
  @override
  String get todoEditAction => 'Ndrysho';
  @override
  String get todoDeleteAction => 'Fshi';
  @override
  String get todoSetDue => 'Cakto afatin';
  @override
  String get todoDueTomorrow => 'Nesër';
  @override
  String get todoDueNextWeek => 'Pas një jave';
  @override
  String get todoPickDate => 'Zgjidh një datë…';
  @override
  String get todoQuickAddHint => 'Shto një detyrë — +projekt @kontekst due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'E vonuar';
  @override
  String get todoDueToday => 'Sot';
  @override
  String get todoDueNext7 => '7 ditët e ardhshme';
  @override
  String get todoDueNoDate => 'Pa datë';
  @override
  String get todoSectionLater => 'Më vonë';
  @override
  String todoSectionPriority(String letter) => 'Përparësi $letter';
  @override
  String get todoSectionNoPriority => 'Pa përparësi';
  @override
  String get todoClearFilters => 'Pastro';
  @override
  String todoFilteredCount(int shown, int total) => '$shown nga $total';
  @override
  String todoFilterActive(int count) => 'Filtrat · $count';
  @override
  String todoDoneOn(String date) => 'Përfunduar $date';
  @override
  String get todoRowDue => 'Skadhencë';
  @override
  String get todoRowDueToday => 'Skadhencë sot';
  @override
  String get todoSortTooltip => 'Rendit';
  @override
  String get todoSortDue => 'Data e skadhencës';
  @override
  String get todoSortPriority => 'Përparësi';
  @override
  String get todoSortCreation => 'Data e kriimit';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => "S'ka";
  @override
  String get todoMorePriorities => 'Më shumë…';
  @override
  String get todoPriorityTitle => 'Përparësi';
  @override
  String get todoNoDueDate => 'Pa datë skadhencë';
  @override
  String get todoNoReminder => 'Pa kujtesë';
  @override
  String get todoAddProject => '+ Projekt';
  @override
  String get todoAddContext => '@ Kontekst';
  @override
  String get todoAddHashtag => '# Etiketë';
  @override
  String get todoColumnProjects => 'Projekte';
  @override
  String get todoColumnContexts => 'Kontekste';
  @override
  String get todoColumnTags => 'Etiketa';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Kujtesa për detyrat';
  @override
  String get todoReminderChannelDescription =>
      'Alarme të planifikuara për detyrat me kohë kujtese.';
  @override
  String get todoReminderBody => 'Kujtesë për detyrë';
  @override
  String get todoReminderFallbackTitle => 'Kujtesë për detyrë';
  @override
  String get todoReminderBlocked =>
      "Njoftimet janë të fikura, pra kujtesat s'do të shfaqen.";
  @override
  String get todoReminderBattery =>
      'Optimizimi i baterisë është i aktivizuar për Niman. Sistemi '
      "mund t'i vendosë aplikacionin në gjumë dhe t'i humbë kujtesat "
      'e pritura.';
  @override
  String get todoReminderInexact =>
      "Kjo pajisje s'lejon alarme të sakta, pra kujtesa mund të "
      'arrijë pas disa minuta me ekran të fikur.';
  @override
  String get reminderShowTokensTitle => 'Etiketa në njoftimet e kujtesave';
  @override
  String get reminderShowTokensSubtitle =>
      'Mban +projekt, @kontekst dhe #etiketë te njoftimi. Kur është '
      'çaktivizuar, vetëm tekstin e detyrës.';
  @override
  String get todoReminderFixAction => 'Hap vendosjet';
  @override
  String get todoReminderDismissAction => 'Hiq';
  @override
  String get todoReminderDue => 'Skadhencë';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Anulo';
  @override
  String get actionDownload => 'Shkarko';
  @override
  String get actionCreate => 'Krijo';
  @override
  String get actionNew => 'E re';
  @override
  String get actionSave => 'Ruaj';
  @override
  String get actionClear => 'Pastro';
  @override
  String get actionChoose => 'Zgjidh';
  @override
  String get actionDelete => 'Fshi';
  @override
  String get actionRename => 'Rimëmbaj';
  @override
  String get renameNameInvalid =>
      'Emri përmban një shenjë që sistemi i skedarëve e refuzon.';
  @override
  String renameNameTaken(String name) => 'Kjo dosje e ka tashmë “$name”.';
  @override
  String get actionMove => 'Lëviz';
  @override
  String get actionDuplicate => 'Dyfisho';
  @override
  String get saveAndClose => 'Ruaj dhe mbyll';
  @override
  String get closeUnsavedTitle => 'Ndryshime të patura';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return "„${names.first}“ ka ndryshime që ende s'ruhen. Ruaje "
          'para mbylljes?';
    }
    return "Në ${names.length} shënime ka ndryshime që ende s'ruhen. "
        'Ruanje para mbylljes?';
  }

  @override
  String get closeSaveFailed => 'Nuk u ruajt; është ende hapur.';
  @override
  String get actionRestore => 'Kthe';
  @override
  String get actionEmpty => 'Bosh';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Fshih panelin anësor';
  @override
  String get showSidebarTooltip => 'Shfaq panelin anësor';
  @override
  String get windowMinimizeTooltip => 'Minimizo';
  @override
  String get windowMaximizeTooltip => 'Maksimizo';
  @override
  String get windowRestoreTooltip => 'Kthe';
  @override
  String get windowCloseTooltip => 'Mbyll';
  @override
  String get tabFiles => 'Shënimet';
  @override
  String get tabSearch => 'Kërko';
  @override
  String get tabSettings => 'Vendosjet';
  @override
  String get quickNoteTitle => 'Shënim i shpejtë';
  @override
  String get treeEmpty => "Ende s'ka shënime";
  @override
  String get railHidePlace => 'Fshih nga shiriti';
  @override
  String get emptyLibraryTitle => 'Këtu nuk ka ende asgjë';
  @override
  String get emptyLibraryBody =>
      'Çdo shënim është një skedar Markdown në dosjen që zgjodhe.';
  @override
  String get emptyLibraryWrite => 'Shkruaj shënimin e parë';
  @override
  String get emptyLibraryWriteHint => 'Jepi një emër dhe fillo të shkruash';
  @override
  String get emptyLibraryImportFolderHint => 'Edhe një vault i Obsidian';
  @override
  String get emptyLibraryImportNotion => 'Importo nga Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Nga skedari i eksportuar';
  @override
  String get selectANote => 'Zgjidh një shënim';
  @override
  String get showListTooltip => 'Shfaq listën';
  @override
  String get editRawTooltip => 'Ndrysho e thjeshtë';

  @override
  String get sortLastModified => 'Ndryshimi i fundit';

  @override
  String get sortDateCreated => 'Data e krijimit';

  @override
  String get sortSize => 'Madhësia';

  @override
  String get sortAscending => 'Në rritje';

  @override
  String get sortDescending => 'Në zbritje';
  @override
  String get viewList => 'Listë';
  @override
  String get viewGrid => 'Rrjetë';
  @override
  String get viewGroup => 'Pamje';
  @override
  String get folderUpTooltip => 'Lart (Alt+Lart)';
  @override
  String get breadcrumbMoreTooltip => 'Më shumë dosje';
  @override
  String get libraryCrumb => 'Bibliotekë';
  @override
  String folderEmpty(String name) => 'Asgjë në $name ende';
  @override
  String get folderEmptyHint =>
      'Trokit + për të krijuar këtu një shënim ose dosje.';
  @override
  String get newNoteTitle => 'Shënim i ri';
  @override
  String get newItemTooltip => 'I ri';
  @override
  String get closeMenuTooltip => 'Mbyll';
  @override
  String get shellActionFailed => 'Veprimi nuk u përfundua dot';
  @override
  String get newFolderTitle => 'Tresë e re';
  @override
  String get newNoteSameFolder => 'Shënim i ri në të njëjtën dosje';
  @override
  String get newFromTemplateSameFolder =>
      'I ri nga shablloni në të njëjtën dosje';
  @override
  String trashOriginalPath(String path) => 'ishte në $path';
  @override
  String get trashOriginalRoot =>
      'ishte n\u00eb rr\u00ebnj\u00ebn e bibliotek\u00ebs';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 element' : '$count element\u00eb';
  @override
  String get newNoteHere => 'Shënim i ri këtu';
  @override
  String get newAudioNoteHere => 'Shënim zanor i ri këtu';
  @override
  String get newSlidesHere => 'Prezantim i ri këtu';
  @override
  String get newFlashcardsHere => 'Kartela të reja këtu';
  @override
  String get newFolderHere => 'Tresë e re këtu';
  @override
  String get newListNoteTitle => 'Shënim-listë i ri';
  @override
  String get newListNoteDefault => 'Lista ime';
  @override
  String get setAsQuickNote => 'Vendos si shënim i shpejtë';
  @override
  String get currentQuickNote => 'Shënim i shpejtë aktual';
  @override
  String pinnedSectionCount(int count) => 'Të ngjitur · $count';
  @override
  String get templateFolderTitle => 'Tresë e shablloneve';
  @override
  String get newFromTemplateTitle => 'E re nga shabllon';
  @override
  String get newFromTemplateHere => 'E re nga shabllon këtu';
  @override
  String get templateOpenFailed => 'Shablloni nuk u hap dot';
  @override
  String get templateFormTitle => 'Plotëso shabllonin';
  @override
  String get templateFormBacklink => 'Lidhur nga';
  @override
  String get templateFormNoNote => 'Pa shënim';
  @override
  String get templateFormPickNote => 'Zgjidh një shënim';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Vendëzëvendësuesit në shabllon';
  @override
  String get templateHelpSubtitle =>
      'Data, titulli dhe vlerat e tjera për të plotësuar';
  @override
  String get quickNoteSubtitle => 'Shënimi që hap skeda Shënim i shpejtë';
  @override
  String get listFolderSubtitle => 'Listat e reja të detyrave';
  @override
  String get templateFolderSubtitle => 'Burimi i „E re nga shablloni“';
  @override
  String get attachmentsFolderSubtitle =>
      'Imazhe dhe audio të futura në një shënim';
  @override
  String get templateHelpIntro =>
      'Një shabllon është një shënim i thjeshtë me boshnira. Krijimi i '
      'një shënimi nga ai kopjon tekstin e tij dhe i plotëson '
      'boshnirat.';
  @override
  String get templateHelpUnknown =>
      "Një vendëzëvendësues që Niman s'e njeh mbetet saktësisht siç "
      'është i shkruar, pra gabimi në shkrim shihet në shënim në '
      "vend që t'i thyej rreshtin.";
  @override
  String get templateHelpValuesTitle => 'Vlerat';
  @override
  String get templateHelpTitleBody => 'Emri nën të cilin krijohet shënimi.';
  @override
  String get templateHelpDateBody =>
      'Sot, dhe koha aktuale. Të dyja marrin format: {{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Data dhe koha së bashku.';
  @override
  String get templateHelpUuidBody =>
      'Një identifikues i ri, i ndryshëm në çdo shfaqje.';
  @override
  String get templateHelpCounterBody =>
      'Numër që rritet sipas emrit, i ruajtur përmes rifillimeve: '
      'shënimi i parë shkruan 1, tjetri 2. E njëjta emër në një '
      'shënim shkruan të njëjtin numër; kombinoni me |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Vendos kursirin këtu kur krijohet shënimi; shenjveti vetë '
      "s'shkruhet. Shenja e parë fiton, pa filtra, vetëm shënime të "
      'reja — dhe tastatura hapet edhe kur autofokusimi është i fikur.';
  @override
  String get templateHelpDatesTitle => 'Shkrimi i datave';
  @override
  String get templateHelpDatesBody =>
      'Këto përfaqësojnë pjesët e datës në format. Gjithçka tjetër '
      'është siç është, dhe teksti në thjesht vetëmbetjet është '
      'gjithashtu siç është. Emrat e muajve dhe ditëve ndjekin '
      'gjuhën e aplikacionit.';
  @override
  String get templateHelpYear => 'viti: 2026, 26';
  @override
  String get templateHelpMonth => 'muaji: 03, 3, Mars, Mar';
  @override
  String get templateHelpDay => 'dita: 09, 9, E hënë, Hën';
  @override
  String get templateHelpTime => 'orët, minutat, sekundat';
  @override
  String get templateHelpWeek => 'Java ISO dhe tregu: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtrat';
  @override
  String get templateHelpFiltersBody =>
      "Vlerës mund t'i ndjekin filtrat, të zbatuar nga e majta te e "
      'djathta.';
  @override
  String get templateHelpCaseBody =>
      'Me të madhe, me të vogël dhe letra e parë e çdo fjalë — fjalët '
      'që i shkruani vetë me të madhe mbeten të pandryshuara.';
  @override
  String get templateHelpSlugBody =>
      'Formati i tekstit për lidhjet, për ndërtimin e wikilink.';
  @override
  String get templateHelpPadBody =>
      'Pranon fundin; plotëson me zero deri te gjerësia; përdor '
      'rezervë kur vlera është bosh.';
  @override
  String get templateHelpShiftBody =>
      'Lëviz datën për ditë, javë, muaj ose vjet — ligjërata e javës '
      'tjetër, skedari i muajit të kaluar.';
  @override
  String get templateHelpSnapBody =>
      'E ngjyt datën në fillimin ose fundin e javës, muajit ose '
      'vitit të saj.';
  @override
  String get templateHelpAskTitle => "Diçka t'ju pyet";
  @override
  String get templateHelpAskBody =>
      'Një formë shfaqet para se shënimi të krijojë, një fushë për '
      'pyetje — dhe një për lidhje prapa, kur shablloni dëshiron një. '
      'E njëjta etiketë dy herë është një pyetje, dhe përgjigjja e '
      'plotëson të gjitha shfaqjet — tresë dhe emri i skedarit '
      'përfshirë.';
  @override
  String get templateHelpAskFieldBody =>
      'Fushë për shkrim; teksti pas dy dyshpulesh të tjetër është ajo '
      'me të cilën fillon.';
  @override
  String get templateHelpChoiceBody =>
      'Zgjedhje nga një listë, e ndarë me presje.';
  @override
  String get templateHelpWhereTitle => 'Ku shkon shënimi';
  @override
  String get templateHelpWhereBody =>
      "Kjo s'është tekst: janë udhëzime, dhe jetojnë në bllokun "
      'niman: në vetë frontmatter-in e shabllonit. Blloku respektohet '
      "dhe pastaj heqet, pra kurrë s'shfaqet në shënim. Vlerat e tyre "
      'mund të përmbajnë vendëzëvendësues.';
  @override
  String get templateHelpFolderBody =>
      "Tresë në të cilën krijohet shënimi, e krijuar nëse s'ekziston. "
      'Pa të, shënimi shkon aty ku ishit.';
  @override
  String get templateHelpFilenameBody =>
      "Si quhet shënimi. Shabllonit që e thotë atë s'i pyet për emër.";
  @override
  String get templateHelpAppendBody =>
      'Shto te shënimi nëse ai tashmë ekziston, në vend që të krijojë '
      'një tjetër. Kjo e bën një muaj takimesh një skedar.';
  @override
  String get templateHelpOpenBody =>
      'Çfarë ndodh pasi shënimi ekziston: redaktori (standard), '
      'parapamja ose asgjë — shënimi nënshkruhet dhe ju mbeni aty ku '
      'ishit.';
  @override
  String get templateHelpAroundTitle => 'Nga vjen';
  @override
  String get templateHelpParentBody =>
      'Shënimin që e zgjidhni në formë, e cila propozon atë në ekran; '
      'shkruani [[{{parent}}]] për lidhje prapa te ai.';
  @override
  String get templateHelpFolderValueBody => 'Tresë ku përfundon shënimi.';
  @override
  String get templateHelpProjectBody =>
      'Dosja e projektit ku krijohet shënimi; bosh jashtë një projekti.';
  @override
  String get templateHelpClipboardBody =>
      'Çfarë është në clipboard, dhe përzgjedhja e redaktorit kur '
      'shënimi fillon nga ajo.';
  @override
  String get templateHelpIncludeTitle => 'Përdorim i përsëritur i një pjese';
  @override
  String get templateHelpIncludeBody =>
      'E vendos një shabllon tjetër, kështu që dhjetë shabllone mund '
      'të përdorin të njëjtin checklist. Kërkon fillimisht në tresën '
      'e shablloneve, dhe .md mund të lihet. Pyetjet e tij i bashkohen '
      'të njëjtës formë.';
  @override
  String get templateHelpExampleTitle => 'Gjithçka së bashku';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ s\'ka shabllon „$path"';
  @override
  String includeCycle(String path) => '⚠ „$path" përfshin vetëveten';
  @override
  String includeTooDeep(String path) =>
      '⚠ „$path" është i vendosur tepër thellë';
  @override
  String get frontmatterTitle => 'Vetitë';
  @override
  String get frontmatterPanelTitle => 'Paneli i vetive';
  @override
  String get frontmatterPanelSubtitle =>
      'Shfaq vetitë e shënimit sipër tij. I mbyllur derisa ta hapësh.';

  @override
  String get frontmatterPanelInSourceTitle =>
      'Paneli i vetive në mënyrën burim';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Shfaqe edhe sipër tekstit burim, ku blloku frontmatter duket '
      'tashmë.';

  @override
  String get convertHtmlOnPasteTitle => 'Konverto HTML gjatë ngjitjes';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Teksti i kopjuar nga një faqe uebi ngjitet si Markdown. Komanda '
      '«Ngjit si Markdown» atëherë ngjit tekstin e thjeshtë.';
  @override
  String get smartTypographyTitle => 'Tipografi e zgjuar';
  @override
  String get smartTypographySubtitle =>
      'Gjatë shkrimit, thonjëzat e drejta bëhen tipografike sipas '
      'gjuhës së shënimit, -- bëhet viza e shkurtër (en), --- viza '
      'e gjatë (em) dhe ... tre pika. Kurrë në kod, formula ose '
      'veti.';
  @override
  String get frontmatterShowRaw => 'YAML i papërpunuar';
  @override
  String get frontmatterShowFields => 'Fushat';
  @override
  String get frontmatterAddField => 'Shto një veti';
  @override
  String get frontmatterNewField => 'Veti e re';
  @override
  String get frontmatterEditField => 'Ndrysho vetinë';
  @override
  String get frontmatterKeyLabel => 'Çelësi';
  @override
  String get frontmatterValueLabel => 'Vlera';
  @override
  String get frontmatterTypeLabel => 'Lloji';
  @override
  String get frontmatterListHint => 'Ndaji elementet me presje';
  @override
  String get frontmatterRemoveField => 'Hiq vetinë';
  @override
  String get frontmatterNoFields => 'Pa veti';
  @override
  String get frontmatterKeyUnavailable =>
      'Kjo veti ekziston tashmë dhe nuk mund të përpunohet këtu.';
  @override
  String get frontmatterTypeText => 'tekst';
  @override
  String get frontmatterTypeNumber => 'numër';
  @override
  String get frontmatterTypeDate => 'datë';
  @override
  String get frontmatterTypeBoolean => 'logjike';
  @override
  String get frontmatterTypeList => 'listë';
  @override
  String frontmatterInvalid(String reason) => "Frontmatter s'lexohet: $reason";
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatter i „$template" s\'lexohet, pra tresë dhe emri i '
      "skedarit të tij s'bënën asgjë: $reason";
  @override
  String get templatePickerTitle => 'Zgjidh shabllon';
  @override
  String templatePickerEmpty(String folder) =>
      "Ende s'ka shabllone. Vendi një shënim në $folder/ dhe do të "
      'bëhet një.';

  // Tree actions.
  @override
  String get actionPin => 'Ngjit';
  @override
  String get actionUnpin => 'Hiq ngjitjen';
  @override
  String get pinToWidget => 'Ngjit në widget-in e ekranit kryesor';
  @override
  String get pinnedForWidget =>
      'U ngjite: tani vendos widget-in Shënim në ekranin kryesor';
  @override
  String get pinWidgetUnavailable =>
      'Widget-et e ekranit kryesor janë të disponueshme në Android';

  @override
  String get widgetOffTodo => 'Detyrat janë çaktivizuar në këtë bibliotekë';
  @override
  String get widgetOffStudy => 'Studimi është çaktivizuar në këtë bibliotekë';
  @override
  String get widgetOffWidgets =>
      'Widget-et e ekranit kryesor janë çaktivizuar në këtë bibliotekë';
  @override
  String get widgetOpenFeatures => 'Hap funksionet';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Shfaq në menaxherin e skedarëve';
  @override
  String get openInDefaultApp => 'Hap me aplikacionin e parazgjedhur';
  @override
  String get newTab => 'Skedë e re';
  @override
  String get launcherRecent => 'Shënimet e fundit';
  @override
  String get openNotesTooltip => 'Shënime të hapura';
  @override
  String get closeTabTooltip => 'Mbyll';
  @override
  String get openInNewTab => 'Hape në skedë të re';
  @override
  String get splitRight => 'Ndaje djathtas';
  @override
  String get splitDown => 'Ndaje poshtë';
  @override
  String get moveToOtherPane => 'Zhvendose te paneli tjetër';
  @override
  String get openBeside => 'Hape anash';
  @override
  String get actionOpen => 'Hap';
  @override
  String get revealInTree => 'Shfaq në pemë';
  @override
  String get closeAllNotes => 'Mbyll të gjitha';
  @override
  String get tabCloseOthers => 'Mbyll të tjerat';
  @override
  String get tabCloseToRight => 'Mbyll djathtas';
  @override
  String get copyPathAction => 'Kopjo shtegun';
  @override
  String get copyAsWikilinkAction => 'Kopjo si wikilink';
  @override
  String get sidePanelTooltip => 'Shfaq ose fshih panelin anësor';
  @override
  String get historyAllVersions => 'Të gjitha versionet';
  @override
  String get commandPaletteTitle => 'Paleta e komandave';
  @override
  String get goToNoteTitle => 'Shko te shënimi';
  @override
  String get paletteGroupNote => 'Shënim';
  @override
  String get paletteGroupEditor => 'Redaktori';
  @override
  String get paletteGroupView => 'Pamja';
  @override
  String get paletteGroupLibrary => 'Biblioteka';
  @override
  String get paletteGroupGoTo => 'Shko te';
  @override
  String get appMenuTooltip => 'Menyja';
  @override
  String get appMenuHelp => 'Ndihmë';
  @override
  String get macMenuWindow => 'Dritarja';
  @override
  String get paletteGroupJournal => 'Ditari';
  @override
  String get journalToday => 'Hyrja e sotme';
  @override
  String get journalPrevious => 'Hyrja e mëparshme';
  @override
  String get journalNext => 'Hyrja tjetër';
  @override
  String get commandNeedJournalEntry => 'Kërkon një hyrje ditari të hapur';
  @override
  String journalCreateAsk(String day) =>
      'Ende nuk ka hyrje për $day. Ta krijoj?';
  @override
  String journalTemplateMissing(String path) =>
      'Shablloni i ditarit $path nuk u lexua dot: hyrja u krijua pa të.';
  @override
  String get journalIntro =>
      'Një shënim në ditë, i krijuar nga një shabllon herën e parë që hap atë '
      'ditë. Këto cilësime udhëtojnë me bibliotekën.';
  @override
  String get journalFolderTitle => 'Dosja e ditarit';
  @override
  String get journalFolderSubtitle => 'Ku shkojnë hyrjet';
  @override
  String get journalEntryNameTitle => 'Emri i hyrjes';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM ose M, DD ose D për datën; / krijon një dosje; teksti në '
      "'thonjëza' mbetet siç është";
  @override
  String journalEntryNamePreview(String path) => 'Hyrja e sotme: $path';
  @override
  String get journalEntryNameInvalid =>
      'Duhen YYYY, një muaj (MM ose M) dhe një ditë (DD ose D), dhe asgjë që '
      'një emër skedari nuk mund ta mbajë';
  @override
  String get journalTemplateTitle => 'Shabllon';
  @override
  String get journalTemplateSubtitle => 'Me çfarë fillon një hyrje e re';
  @override
  String get journalTemplateNone => 'Asnjë: një titull me datën';
  @override
  String get journalDayStartTitle => 'Një ditë e re fillon në';
  @override
  String get journalDayStartSubtitle =>
      'Vonë? Në 04:00 nata mbetet te dita e mëparshme';
  @override
  String get journalRecent => 'Së fundi';
  @override
  String journalStreak(int days) => 'Seri në ditë: $days';
  @override
  String get journalOnThisDay => 'Në këtë ditë';
  @override
  String get journalWeeklyReview => 'Rishikimi javor';
  @override
  String get journalTasksDone => 'Detyrat e kryera';
  @override
  String get journalWeekEmpty => 'Asgjë këtë javë';
  @override
  String get journalNoEntry => 'Asnjë hyrje për këtë ditë';
  @override
  String get journalOpenEntry => 'Hap';
  @override
  String get journalNewEntry => 'Hyrje e re në ditar';
  @override
  String get journalShowCalendar => 'Shfaq kalendarin';
  @override
  String get journalFabToday => 'Hyrja e sotme e ditarit';
  @override
  String get journalEvents => 'Ngjarjet';
  @override
  String get journalDayEntry => 'Hyrja e ditës';
  @override
  String get journalDayTasks => 'Detyrat e ditës';
  @override
  String journalWeek(int week) => 'Java $week';
  @override
  String journalDueOn(String day) => 'Afati $day';
  @override
  String get commandsTitle => 'Komandat';
  @override
  String get commandsIntro =>
      'Paleta e komandave ofron vetëm komandat që mund të ekzekutohen aty ku '
      'je. Këtu janë të gjitha, dhe kur shfaqet secila.';
  @override
  String get commandsKeysNote =>
      'Këtu nuk ndryshohet asgjë. Tastet janë ato të caktuara te „Shkurtoret '
      'e tastaturës“ dhe ndjekin çdo ndryshim të bërë atje.';
  @override
  String get commandsOpenShortcuts =>
      'Ndrysho tastet te „Shkurtoret e tastaturës“';
  @override
  String get commandsChangeKeyTooltip => 'Ndrysho te „Shkurtoret e tastaturës“';
  @override
  String get commandsSubtitle =>
      'Çfarë mund të ekzekutojë paleta e komandave, dhe kur';
  @override
  String get keyboardShortcutsSubtitle => 'Ndrysho tastet e çdo komande';
  @override
  String get commandNeedNone => 'Gjithmonë e disponueshme';
  @override
  String get commandNeedOpenNote => 'Kërkon një shënim të hapur';
  @override
  String get commandNeedTextNote => 'Kërkon një shënim teksti të hapur';
  @override
  String get commandNeedProseNote => 'Kërkon një shënim në prozë';
  @override
  String get commandNeedWideWindow => 'Vetëm në dritare të gjerë';
  @override
  String get commandNeedDesktop => 'Vetëm në desktop';
  @override
  String get commandNeedNotInZen => 'Jo në modalitetin Zen';
  @override
  String get commandNeedZenRoom =>
      'Desktop, me një shënim të hapur në një skedë';
  @override
  String get commandNeedPreview => 'Me parapamjen aktive, në një shënim teksti';
  @override
  String get commandNeedTwoEditors => 'Me të dy redaktuesit aktivë';
  @override
  String get searchBoxLabel => 'Kërko ose ekzekuto';
  @override
  String get searchCloseTooltip => 'Mbyll kërkimin';
  @override
  String get paletteAll => 'Të gjitha';
  @override
  String get paletteShowAllBeside => 'Shfaq të gjitha rezultatet anash';
  @override
  String get paletteShowAll => 'Shfaq të gjitha rezultatet';
  @override
  String paletteNewNote(String text) => 'Shënim i ri «$text»';
  @override
  String get paletteFilterFooter => 'tab për të filtruar';
  @override
  String get paletteHint => 'Kërko shënime, detyra dhe komanda';
  @override
  String get paletteNoResults => 'Asnjë përputhje';
  @override
  String get paletteCommands => 'Komandat';
  @override
  String get paletteNotes => 'Shënimet';
  @override
  String get paletteFooter =>
      '↑↓ për të lëvizur · ↵ për të përdorur · esc për ta mbyllur';
  @override
  String get paletteFooterTouch =>
      'Prek për ta përdorur · gjilpëra e mban lart';
  @override
  String get palettePinned => 'Të fiksuara';
  @override
  String get palettePin => 'Fikso';
  @override
  String get paletteUnpin => 'Shfikso';
  @override
  String get palettePinFooter => 'alt+P për t’i fiksuar';
  @override
  String get spellCheckScanning => 'Po kontrollohet shënimi…';
  @override
  String get spellCheckAgain => 'Kontrollo sërish';
  @override
  String spellCheckCapped(int count) =>
      'Shfaqen të parat $count: korrigjoni disa, pastaj kontrolloni sërish '
      'për të tjerat';
  @override
  String get dropHint =>
      'Lëshoni skedarë Markdown për t’i hapur, ose një dosje për ta importuar';
  @override
  String get dropNothing => 'Desktopi nuk dorëzoi asnjë skedar për atë lëshim.';
  @override
  String get importFolderAction => 'Importo';
  @override
  String get notionImportTitle => 'Importo eksportin e Notion';
  @override
  String get notionImportFailed => 'Eksporti i Notion nuk u importua dot';
  @override
  String get icsImportTitle => 'Importo ngjarje nga një skedar .ics';
  @override
  String get icsExportTitle => 'Eksporto ngjarjet si skedar .ics';
  @override
  String icsImported(int count) => 'Ngjarje të importuara: $count';
  @override
  String icsDuplicates(int count) => 'Tashmë në kalendar: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Ngjarje që përsëriten, të shkruara ditë pas dite: $events, si $lines '
      'ngjarje';
  @override
  String icsUnsupported(int count) =>
      'Ngjarje që përsëriten vetëm ditën e parë: $count';
  @override
  String icsSkipped(int count) => 'Të lëna jashtë: $count';
  @override
  String get icsImportFailed => 'Ai skedar nuk u importua dot';
  @override
  String icsExported(int count) => 'Ngjarje të eksportuara: $count';
  @override
  String get icsExportAll => 'Të gjitha ngjarjet';
  @override
  String get icsExportRange => 'Zgjidh një periudhë…';
  @override
  String get icsExportQuestion => 'Cilat ngjarje dëshironi të eksportoni?';
  @override
  String dropRejected(String names) =>
      'Këtu hapen vetëm skedarë Markdown, libra EPUB dhe dosje: $names';
  @override
  String importFolderTitle(String name) => 'Të importohet “$name”?';
  @override
  String importFolderBody(int count) =>
      'Skedarët e saj Markdown ($count) kopjohen në një dosje të re të '
      'bibliotekës. Dosja e lëshuar mbetet siç është.';
  @override
  String importFolderDone(String folder) => 'U importua në $folder';
  @override
  String importFolderEmpty(String name) => 'Nuk ka skedarë Markdown në $name';
  @override
  String get importFolderSettingsTitle => 'Importo një dosje';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Skedarët e saj Markdown ($notes) kopjohen dhe faqet e saj web ($pages) '
      'shndërrohen në shënime, në një dosje të re të bibliotekës. Dosja '
      'origjinale mbetet siç është.';
  @override
  String get importFolderTooLarge =>
      'Kjo dosje është shumë e madhe për importim';
  @override
  String get importFolderFailed => 'Dosja nuk u importua dot';
  @override
  String get importFolderReading => 'Po lexohet dosja…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'U importua në $folder (skedarë të lënë jashtë: $count)';
  @override
  String get epubConvertCommand => 'Shndërro EPUB në Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Shndërro një EPUB në Markdown';
  @override
  String get epubConvertReading => 'Po lexohet libri…';
  @override
  String get convertPerChapter => 'Një shënim për çdo kapitull';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Shënime: $notes · dosje: $folders';
  @override
  String get convertOneNote => 'Një shënim';
  @override
  String get convertOneNoteDetail => 'I gjithë libri në një shënim të vetëm';
  @override
  String get convertInto => 'Në';
  @override
  String get convertTargetNote => 'Shënim Markdown';
  @override
  String get convertStart => 'Shndërro';
  @override
  String convertProgress(int done, int total) => 'Po shkruhet $done nga $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'U shndërrua në $made (shënime: $notes, figura: $pictures)';
  @override
  String get epubConvertProtected =>
      'Ky libër është i mbrojtur (DRM): teksti i tij nuk mund të shndërrohet';
  @override
  String epubConvertNotABook(String name) =>
      '“$name” nuk është një EPUB i lexueshëm';
  @override
  String get epubConvertTooLarge =>
      'Ky libër është shumë i madh për t’u shndërruar';
  @override
  String get addBookToLibrary => 'Shto në bibliotekë';
  @override
  String addBookFailed(String name) =>
      '$name nuk mund të shtohej në bibliotekë';
  @override
  String get convertChapterName => 'Kapitulli {n}';
  @override
  String get convertOpening => 'Faqet hyrëse';
  @override
  String get convertContents => 'Përmbajtja';
  @override
  String get epubConvertPickTitle => 'Zgjidhni një EPUB për ta shndërruar';
  @override
  String get htmlConvertCommand => 'Shndërro HTML në Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Shndërro një skedar HTML në Markdown';
  @override
  String get htmlConvertPickTitle =>
      'Zgjidhni një skedar HTML për ta shndërruar';
  @override
  String get htmlConvertReading => 'Po lexohet faqja…';
  @override
  String htmlConvertMany(int count) => 'Skedarë HTML: $count';
  @override
  String htmlConvertUnreadable(String name) => '“$name” nuk u lexua dot';
  @override
  String get htmlConvertTooLarge =>
      'Kjo faqe është shumë e madhe për shndërrim';
  @override
  String get htmlConvertCharset =>
      'Kodimi i tekstit të kësaj faqeje nuk mbështetet';
  @override
  String get htmlDropTitle => 'Çfarë të bëhet me HTML-në e lëshuar?';
  @override
  String get htmlDropConvertDetail =>
      'Bëj një shënim nga faqja, bashkë me figurat e saj';
  @override
  String get htmlDropAttach => 'Bashkëngjit';
  @override
  String get htmlDropAttachDetail =>
      'Mbaje skedarin me shënimin e hapur, siç është';
  @override
  String get htmlDropBoth => 'Bashkëngjit dhe shndërro';
  @override
  String get htmlDropBothDetail =>
      'Mbaje skedarin me shënimin e hapur dhe bëj një shënim nga faqja';
  @override
  String get htmlDropNeedsNote =>
      'Për bashkëngjitje duhet një shënim i hapur në bibliotekë';
  @override
  String get openFileTitle => 'Hap skedar';
  @override
  String get outsideFileNote =>
      'Jashtë çdo biblioteke: ruhet aty ku është, pa indeks, pa histori, '
      'lidhjet nuk ndiqen';
  @override
  String get typewriterOn => 'Aktivizo mënyrën e makinës së shkrimit';
  @override
  String get typewriterOff => 'Çaktivizo mënyrën e makinës së shkrimit';
  @override
  String get typewriterTitle => 'Mënyra e makinës së shkrimit';
  @override
  String get formatNoteTitle => 'Rregullo Markdown-in';
  @override
  String get formatNoteDone => 'Shënimi u rregullua.';
  @override
  String get exportTitle => 'Eksporto';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Jashtë aplikacionit';
  @override
  String get exportDestinationOutsideDetail =>
      'Ruhet ku zgjidhni, me dialogun e sistemit';
  @override
  String get exportDestinationLibrary => 'Në bibliotekë';
  @override
  String get exportDestinationLibraryDetail =>
      'Shkruhet në një dosje të kësaj biblioteke';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Eksporto “$name” si $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Eksportimi';
  @override
  String get pdfPaperTitle => 'Letra e PDF-së';
  @override
  String get pdfPaperSubtitle =>
      'Fleta në të cilën shtypet një PDF i eksportuar, për të gjitha '
      'bibliotekat';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'U eksportua në $place';
  @override
  String exportFailed(Object error) => 'Eksportimi dështoi: $error';
  @override
  String get exportSelectionName => 'Përzgjedhja';
  @override
  String get exportLibraryTitle => 'Eksporto bibliotekën…';
  @override
  String get exportNoteTitle => 'Eksporto shënimin…';
  @override
  String get exportNoteOpenOne => 'Hap një shënim për ta eksportuar';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Libër pa metadata';
  @override
  String get exportEpubNoIndex =>
      'Kjo dosje nuk ka index.md në rrënjë. Libri do të mbajë emrin e '
      'dosjes dhe pa autor, kopertinë ose seri.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md nuk ka frontmatter. Libri do të mbajë emrin e dosjes '
      'dhe pa autor, kopertinë ose seri.';
  @override
  String get exportAnyway => 'Eksporto gjithsesi';
  @override
  String get exportPdfPicture =>
      'PDF-ja është një pamje e faqeve; instaloni një shfletues për tekst të '
      'zgjedhshëm.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'Motori PDF dështoi ($reason): shënimi u vizatua si imazh.';

  @override
  String get exportPdfNoEngineTitle => 'PDF si imazh';

  @override
  String get exportPdfNoEngine =>
      'Në këtë makinë nuk u gjet asnjë shfletues. Shënimi vizatohet '
      'si imazh i faqeve: teksti nuk mund të zgjidhet ose kërkohet, '
      'dhe një shënim i gjatë kërkon më shumë kohë.';
  @override
  String get lintFixAll => 'Rregulloji të gjitha';
  @override
  String get lintTooLong =>
      'Ky shënim është shumë i gjatë për t’u kontrolluar këtu.';
  @override
  String get formatNoteAlreadyTidy => 'Shënimi ishte tashmë i rregullt.';
  @override
  String get lintRulesTitle => 'Rregullat e Markdown';
  @override
  String get lintRulesSubtitle =>
      'Çfarë rregullon pastrimi: rreshta bosh në lista, kutitë e detyrave, '
      'hapësirat pas shënuesit dhe blloqet e kodit.';
  @override
  String get lintRulesReset => 'Ktheji te parazgjedhjet';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Të gjitha $all' : '$on nga $all';
  @override
  String get lintRuleTightLists => 'Lista të ngjitura';
  @override
  String get lintRuleTaskMarker => 'Shënues detyrash';
  @override
  String get lintRuleListSpacing => 'Hapësirat e listave';
  @override
  String get lintRuleClosingFence => 'Mbyllja e bllokut të kodit';
  @override
  String get lintRuleFenceLanguage => 'Gjuha e bllokut të kodit';
  @override
  String get lintRuleJoinWrappedItems => 'Bashko elementet e listës të ndara';
  @override
  String get lintRuleJoinParagraphLines => 'Bashko paragrafët e ndarë';
  @override
  String get lintRuleSplitParagraphLines => 'Ndaji rreshtat në paragrafë';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Ktheji ndërprerjet e detyruara të rreshtit në paragrafë';
  @override
  String get tidyOnCloseTitle => 'Rregullo Markdown-in në mbyllje';
  @override
  String get tidyOnCloseSubtitle =>
      'Kur mbyllni një shënim që keni ndryshuar, Markdown-i i tij '
      'rregullohet si me komandën „Rregullo Markdown-in“. Shënimet mbi 4 MB '
      'mbeten siç janë.';
  @override
  String get typewriterSubtitle =>
      'Rreshti që po shkruani mbetet në mes të redaktuesit';
  @override
  String get zenMode => 'Mënyra zen';
  @override
  String get zoomIn => 'Zmadho';
  @override
  String get zoomOut => 'Zvogëlo';
  @override
  String get zoomReset => 'Rivendos zmadhimin';
  @override
  String get zenModeEnter => 'Hyr në mënyrën zen';
  @override
  String get zenModeLeave => 'Dil nga mënyra zen';
  @override
  String get keySpace => 'Hapësirë';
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
  String get keyArrowUp => 'Lart';
  @override
  String get keyArrowDown => 'Poshtë';
  @override
  String get keyArrowLeft => 'Majtas';
  @override
  String get keyArrowRight => 'Djathtas';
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
  String get shortcutNone => 'Pa shkurtore';
  @override
  String get shortcutRestoreDefaults => 'Rikthe parazgjedhjet';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Të kthehen të gjitha shkurtoret siç i sjell Niman?';
  @override
  String get shortcutRevert => 'Kthehu te parazgjedhja';
  @override
  String get shortcutClear => 'Hiq shkurtoren';
  @override
  String get shortcutCapturePrompt =>
      'Shtyp tastet. Edhe Esc e Tab regjistrohen: dil me Anulo.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Shto Ctrl, Alt ose Meta: një tast i vetëm është për të shkruar.';
  @override
  String get shortcutMove => 'Zhvendose';
  @override
  String get shortcutUseAnyway => 'Përdore gjithsesi';
  @override
  String get shortcutUndo => 'Zhbëj';
  @override
  String get shortcutRedo => 'Ribëj';
  @override
  String shortcutCaptureTitle(String command) => 'Tastet për $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys i përket tashmë $other. Ta zhvendos këtu? $other do të mbetet '
      'pa shkurtore.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys është edhe $what në fushat e tekstit dhe në redaktor. Atje do '
      'ta marrë komanda jote.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys është edhe $what në fushat e tekstit dhe në redaktor. Atje do ta '
      'marrë ky tast i kursorit.';
  @override
  String get openFileMissing => 'Skedari i këtij shënimi nuk ndodhet në disk';
  @override
  String get openFileFailed => 'Ky shënim nuk u hap dot jashtë Niman';
  @override
  String get attachmentUnreadable => 'Ky skedar nuk mund të shfaqej.';
  @override
  String get attachmentMissing => 'Ky skedar nuk ndodhet në disk.';
  @override
  String get attachmentOpenFailed => 'Ky skedar nuk u hap dot jashtë Niman.';
  @override
  String get pictureEditAction => 'Rrotullo dhe preje';
  @override
  String get pictureRotateLeft => 'Rrotullo majtas';
  @override
  String get pictureRotateRight => 'Rrotullo djathtas';
  @override
  String get pictureSaveCopy => 'Ruaje si kopje';
  @override
  String get pictureReplace => 'Zëvendëso origjinalin';
  @override
  String pictureSaved(String name) => 'U ruajt si $name';
  @override
  String get pictureReplaced => 'U zëvendësua. Imazhi i vjetër është në kosh.';
  @override
  String get pictureEditFailed => 'Imazhi nuk u ruajt dot.';
  @override
  String get copyPlaceLink => 'Kopjo lidhjen për këtë vend';
  @override
  String get placeLinkCopied => 'Lidhja u kopjua';
  @override
  String pdfPageLabel(String name, int page) => '$name, f. $page';
  @override
  String get annotationsFolderTitle => 'Dosja e anotimeve';
  @override
  String get annotationsFolderSubtitle =>
      'Shënime që anotojnë një PDF ose një libër';
  @override
  String get captureFolderTitle => 'Dosja e ruajtjeve nga uebi';
  @override
  String get captureFolderSubtitle =>
      'Faqe uebi dhe citime të ruajtura si shënime të reja';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Dosja e eksportit';
  @override
  String get exportOpensInSubtitle =>
      'Ku hapet dritarja e ruajtjes së një eksporti';
  @override
  String get exportOpensInSystem => 'Aty ku e hap sistemi';
  @override
  String get exportOpensInLibrary => 'Dosja e kësaj biblioteke';
  @override
  String get annotationNoteSuffix => 'Anotim';
  @override
  String get annotateAction => 'Anoto';
  @override
  String get annotationCommentHint => 'Komenti yt';
  @override
  String get annotationSaved => 'Anotimi u ruajt';
  @override
  String get annotationOpenNote => 'Hap shënimin';
  @override
  String get annotationFailed => 'Anotimi nuk mund të ruhej';

  @override
  String get bookmarks => 'Faqerojtësit';

  @override
  String get bookmark => 'Faqerojtës';

  @override
  String get bookmarkAdd => 'Vendos një faqerojtës këtu';

  @override
  String get bookmarkRemove => 'Hiq faqerojtësin';

  @override
  String get bookmarkRemoved => 'Faqerojtësi u hoq';

  @override
  String get bookmarkFailed => 'Faqerojtësi nuk u ruajt dot';

  @override
  String get bookmarkNeedsLibrary =>
      'Shtojeni në bibliotekë që të mbani faqerojtës.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Lexo në modalitetin e fshehtë';

  @override
  String get incognitoStop => 'Çaktivizo modalitetin e fshehtë';

  @override
  String get incognitoOn => 'I fshehtë: vendi i leximit nuk ruhet';

  @override
  String get incognitoTurnOff => 'Çaktivizo';

  @override
  String get incognitoAsk =>
      'Të kthehesh te vendi i ruajtur apo të vazhdosh nga këtu? Nëse vazhdon, '
      'ky bëhet vendi i ruajtur.';

  @override
  String get incognitoGoBack => 'Kthehu te vendi i ruajtur';

  @override
  String get incognitoGoOn => 'Vazhdo nga këtu';

  @override
  String get bookmarksFilter => 'Filtro faqerojtësit';

  @override
  String get bookmarksEmpty =>
      'Ende s’ka faqerojtës. Butoni i faqerojtësit ruan vendin që po lexoni.';

  @override
  String get bookmarkRename => 'Riemërto faqerojtësin';

  @override
  String get movedToTrash => 'U zhvendos në kosh';
  @override
  String get movedMessage => 'U zhvendos';
  @override
  String treeMarkedCount(int count) => 'Të zgjedhura: $count';
  @override
  String get holidaysTitle => 'Festat';
  @override
  String get holidaysShownTitle => 'Zbukurime festash';
  @override
  String get holidaysShownSubtitle =>
      'Një vizatim te Kreu në ditët e festave, kurrë te shënimet';
  @override
  String get holidaysMotionTitle => 'Animacion';
  @override
  String get holidaysMotionSubtitle =>
      'Një herë në ditë, më pak se tri sekonda';
  @override
  String get holidaysDaysTitle => 'Ditët';
  @override
  String get holidaysDaysSubtitle =>
      'Në fillim ato të gjuhës sate, për t’i zgjedhur një nga një';
  @override
  String holidaysDaysValue(int on, int all) => '$on nga $all';
  @override
  String get holidaysForEveryone => 'Për të gjithë';
  @override
  String get holidaysForLanguage => 'Për gjuhën tënde';
  @override
  String get holidaysOthers => 'Të tjera';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Viti i Ri',
    Holiday.valentine => 'Shën Valentini',
    Holiday.easter => 'Pashkët',
    Holiday.bookDay => 'Dita e Librit',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Krishtlindjet',
    Holiday.epiphany => 'Ujët e Bekuar',
    Holiday.lunarNewYear => 'Viti i Ri Hënor',
    Holiday.carnival => 'Karnavalet',
    Holiday.firstMarch => 'Një marsi (Mărțișor)',
    Holiday.midsummer => 'Mesi i verës',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Shën Nikolla',
  };
  @override
  String get treeBoxesTitle => 'Kutitë e zgjedhjes gjithmonë të dukshme';
  @override
  String get treeBoxesSubtitle =>
      'Një kuti zgjedhjeje në fund të çdo rreshti të listës së skedarëve e '
      'shënon me një klik; hapja e një shënimi i ruan shenjat. Vetëm në '
      'kompjuter.';
  @override
  String get selectRowAction => 'Zgjidh';
  @override
  String get selectAllInFolderAction => 'Zgjidh të gjitha skedarët në dosje';
  @override
  String get deselectInFolderAction => 'Hiq zgjedhjen e skedarëve në dosje';
  @override
  String get selectionCloseTooltip => 'Hiq të gjithë zgjedhjen';
  @override
  String get deletedMessage => 'U fshi';
  @override
  String deleteForeverConfirm(String name) =>
      '$name do të fshihet përfundimisht';

  @override
  String deleteNotesToo(int count) => 'Fshi edhe shënimet përkatëse ($count)';

  @override
  String get deleteFileOnly => 'Fshi vetëm skedarin';
  @override
  String get chooseDestination => 'Zgjidh destinacionin';
  @override
  String get libraryRoot => 'Rrënjja e bibliotekës';
  @override
  String moveTitle(String name) => 'Lëviz $name';
  @override
  String headingLevelLabel(int level) => 'Niveli i titullit $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      "Ende s'ka shënim të shpejtë. Zgjidhni një shënim të "
      'qëndrueshëm ose krijoni një të ri — shënimi i shpejtë hapet '
      'këtu.';
  @override
  String get quickNoteChooseAction => 'Zgjidh shënim…';
  @override
  String get quickNoteCreateAction => 'Krijo një shënim të ri…';
  @override
  String get quickNoteNewTitle => 'Shënim i shpejtë i ri';
  @override
  String get quickNotePickerTitle => 'Zgjidh shënim të shpejtë';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Tresë e re';
  @override
  String get folderPickerEmpty => "Ende s'ka tresë";
  @override
  String get folderPickerFilter => 'Filtro tresat';
  @override
  String get listFolderTitle => 'Tresë e listës';
  @override
  String get attachmentsFolderTitle => 'Tresë e bashkëngjitjeve';

  // Trash (M1).
  @override
  String get trashEmpty => 'Koshi është bosh';
  @override
  String get trashFilterHint => 'Filtro sipas emrit';
  @override
  String get trashNoMatches => 'Nuk ka përputhje';
  @override
  String get trashEmptyAction => 'Boshatis koshin';
  @override
  String get trashEmptyConfirm =>
      'Kjo i fshin përfundimisht të gjitha gjërat në kosh, '
      "përfshirë objekte që Niman s'i vendosi aty.";
  @override
  String trashDeleteConfirm(String name) =>
      '$name do të fshihet përfundimisht (pa kthim)';
  @override
  String get trashDeletePermanently => 'Fshi përfundimisht';
  @override
  String get trashActionFailed => 'Shënimi nuk u rikthye ose fshi dot';
  @override
  String get trashEmptyFailed => 'Koshi nuk u zbraz dot';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Hapni një tresë me shënime Markdown si bibliotekë juaj';
  @override
  String get openLibraryExisting => 'Hap ekzistues';
  @override
  String get openLibraryCreate => 'Krijo të re';
  @override
  String get openLibraryCreateTitle => 'Krijo bibliotekë të re';
  @override
  String get openLibraryFolderName => 'Emri i tresës';
  @override
  String get openLibraryChooseFolder => 'Zgjidh tresën e bibliotekës';
  @override
  String get openLibraryNoneInDocuments =>
      'Këtu nuk ka ende bibliotekë: krijoni një.';
  @override
  String get openLibraryChooseParent =>
      'Zgjidh tresën në të cilën do të krijohet biblioteka';
  @override
  String get openLibraryUnsupported =>
      "Kjo tresë s'është e mbështetur. Zgjidhni një tresë në ruajtjen "
      'e redaktorit.';
  @override
  String get indexingTitle => 'Duke indeksuar…';
  @override
  String get indexingPartial =>
      'Indeksimi vazhdon ende: rezultatet mund të jenë të paplota.';
  @override
  String indexingCount(int done, int total) => '$done prej $total shënimesh';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Bibliotekat tuaja';
  @override
  String get libraryUnreachable => 'E papërmbajshme';
  @override
  String get libraryOpenedToday => 'Hapur sot';
  @override
  String get libraryOpenedYesterday => 'Hapur dje';
  @override
  String libraryOpenedDaysAgo(int days) => 'Hapur $days ditë më parë';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Hapur më ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Hap tani';
  @override
  String get switchLibraryTitle => 'Ndrysho bibliotekë';
  @override
  String get libraryForget => 'Harro';
  @override
  String libraryForgetTitle(String name) => 'Harron „$name"?';
  @override
  String get libraryForgetExplained =>
      'Ajo del nga ky listë. Tresë, shënimet dhe vendosjet e '
      'bibliotekës në të mbeten të pandryshuara, dhe hapja përsëri e '
      'kthen në vend.';

  @override
  String get libraryForgetOpenExplained =>
      'Kjo bibliotekë është e hapur tani: së pari mbyllet dhe pastaj del '
      'nga lista. Dosja, shënimet dhe vendosjet e bibliotekës brenda saj '
      'mbeten të paprekura, dhe hapja përsëri e kthen atë.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Lejo qasjen te skedarët';
  @override
  String get storageAccessNeeded =>
      "Niman s'mund t'i lexojë shënimet tuaja pa „qasje te të "
      'gjitha skedarët". Lejoje për të hapur një bibliotekë.';
  @override
  String get storageAccessExplained =>
      'Niman i lexon shënimet tuaja si skedarë të thjeshtë, pra '
      "Android duhet t'i lejojë qasjen te të gjitha skedarët. Asgjë "
      "s'u ngjit, dhe lexohet vetëm tresë e bibliotekës që e "
      'zgjidhni.';
  @override
  String folderAccessDenied(Object error) =>
      "Sistemi s'i dha qasje tresës: $error";
  @override
  String folderPickFailed(Object error) => "S'u zgjedh tresë: $error";

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Rruga e bibliotekës';
  @override
  String get reindexTitle => 'Rindekso tani';
  @override
  String get reindexDone => 'U rindeksua';
  @override
  String get reindexFailed => 'Biblioteka nuk u rilexua dot';
  @override
  String get closeLibraryTitle => 'Mbyll bibliotekën';
  @override
  String get exportLogTitle => 'Eksporto ditëzatin e diagnostikimit';
  @override
  String get exportLogSubtitle =>
      'Ruaj ngjarjet e regjistruara në një skedar që e zgjidhni';
  @override
  String get exportLogEmpty =>
      'Bufëri i ditëzativ të diagnostikimit është bosh';
  @override
  String get quickNoteUnset => "Ende s'është vendosur";
  @override
  String exportLogDone(Object target) => 'Ditëzati u eksportua te $target';
  @override
  String exportLogFailed(Object error) => "Eksporti s'u realizua: $error";

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'S\'u gjet përputhje e plotë e fjalës „$term"';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'U zëvendësuan $occurrences shfaqje të „$term" në $notes shënime';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped shënime të hapura u anashëvu)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'S\'ka përputhje të plotë të fjalës „$term"'
      '${only == null ? "s'u gjet" : 'u gjet në $only'}';
  @override
  String get replaceScopeWholeLibrary => 'e gjithë biblioteka';
  @override
  String replaceScopeNote(String note) => 'në $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'në 1 shënim' : 'në $count shënime';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 shënim nuk u shkrua dot)'
      : ' ($count shënime nuk u shkruan dot)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versioni';
  @override
  String get changelogTitle => 'Regjistri i ndryshimeve';
  @override
  String get changelogEmpty => 'Nuk ka hyrje të regjistrit të disponueshme';
  @override
  String get changelogProjectsNotice =>
      'Projektet janë në zhvillim intensiv: mënyra si funksionojnë mund të '
      'ndryshojë ende në përditësimet e ardhshme.';

  @override
  String changelogWhatsNew(String version) => 'E re në versionin $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historiku';
  @override
  String get noteMenuTooltip => 'Veprimet e shënimit';
  @override
  String get historyCurrentVersion => 'Versioni aktual';
  @override
  String get historyCurrentSubtitle => 'Shënimi siç është tani';
  @override
  String get historyToday => 'Sot';
  @override
  String get historyYesterday => 'Dje';
  @override
  String get historyReasonSession => 'para ndryshimit';
  @override
  String get historyReasonInterval => 'gjatë ndryshimit';
  @override
  String get historyReasonRestore => 'para rikthimit';
  @override
  String get historyReasonSync => 'para sinkronizimit';
  @override
  String get historyReasonReplace => 'para zëvendësimit';
  @override
  String get historyReasonExternal => 'ndryshuar jashtë Niman';
  @override
  String get historyReasonUnknown => 'i rikuperuar';
  @override
  String get historySyncBase => 'baza e sinkronizimit';
  @override
  String get historyEmpty =>
      'Ende nuk ka versione. Niman ruan një kur filloni të ndryshoni '
      'shënimin, pastaj më së shumti një në pak minuta ndërsa shkruani.';
  @override
  String historyKept(int kept, int limit) =>
      '$kept nga $limit versione të ruajtura';
  @override
  String get historyBaseKept =>
      'Baza e sinkronizimit ruhet edhe përtej kufirit.';
  @override
  String get historyOff =>
      'Historiku është i çaktivizuar për këtë bibliotekë '
      '(Vendosjet, Koshi e kronologjia).';
  @override
  String get historyKeepAction => 'Ruaje këtë version…';
  @override
  String get historyKeepTitle => 'Ruaje versionin si';
  @override
  String historyKeptDone(String name) => 'U ruajt si "$name"';
  @override
  String get historyReasonKept => 'e ruajtur me dorë';
  @override
  String get historyKeptRelease => 'Mos e ruaj më';
  @override
  String get historyCompareTooltip => 'Krahaso dy versione';
  @override
  String get historyCompareAction => 'Krahaso';
  @override
  String get historyComparePick => "Zgjidh dy versione për t'u krahasuar";
  @override
  String get historyCompareVersionsSubtitle =>
      'Çfarë ndryshoi nga versioni më i vjetër te më i riu';
  @override
  String get historyLoadFailed => 'Historiku nuk u lexua';
  @override
  String get historyCompareSubtitle => 'Krahasuar me versionin aktual';
  @override
  String get historyTabChanges => 'Ndryshimet';
  @override
  String get historyTabVersion => 'Versioni';
  @override
  String get historyNoChanges => 'I njëjti tekst si versioni aktual.';
  @override
  String get historyRestoreAction => 'Rikthe këtë version';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Të rikthehet versioni ($when)?';
  @override
  String get historyRestoreConfirmBody =>
      'Teksti aktual ruhet më parë në historik, kështu që mund të ktheheni '
      'gjithmonë pas.';
  @override
  String get historyRestoreConfirm => 'Rikthe';
  @override
  String historyRestored(String when) => 'Versioni ($when) u rikthye';
  @override
  String get historyRestoreFailed => 'Versioni nuk u rikthye';
  @override
  String get actionUndo => 'Zhbëj';
  @override
  String diffLineRange(int start, int end) => 'Rreshtat $start–$end';
  @override
  String diffLineSingle(int line) => 'Rreshti $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 rresht i pandryshuar' : '$count rreshta të pandryshuar';
  @override
  String get historyTakeHunk => 'Rikthe këtu';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Rikthe 1 ndryshim' : 'Rikthe $count ndryshime';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Ndryshimet e zgjedhura kthehen te teksti i këtij versioni. Shënimi '
      'ashtu siç është tani ruhet më parë si version, kështu që mund ta '
      'zhbësh.';
  @override
  String get historyNoteChangedReloaded =>
      'Shënimi ndryshoi ndërsa ishe këtu — krahasimi u rifreskua.';
  @override
  String get historyVersionsTitle => 'Versionet që ruhen';
  @override
  String get historyVersionsSubtitle => 'Për çdo shënim';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Asnjë' : '$count';
  @override
  String get historyIntervalTitle => 'Version i ri më së shumti çdo';
  @override
  String get historyIntervalSubtitle =>
      'Ndërsa shkruani; fillimi i ndryshimit të një shënimi ruan gjithmonë '
      'një';
  @override
  String get historyIntervalOff => 'Nuk ruhet asnjë version';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transkriptimi';
  @override
  String get transcriptionModelTitle => 'Modeli';
  @override
  String get transcriptionModelNone => 'Asnjë';
  @override
  String get transcriptionLanguageTitle => 'Gjuha';
  @override
  String get transcriptionLanguageSubtitle =>
      'Gjuha që flitet në regjistrimet tuaja. Ta tregoni është më e saktë se '
      'ta zbuloni automatikisht.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Si aplikacioni ($language)';
  @override
  String get transcriptionLanguageDetect => 'Zbuloje automatikisht';
  @override
  String get transcriptionModelsTitle => 'Modelet e transkriptimit';
  @override
  String transcriptionModelsUsed(String size) => '$size në përdorim';
  @override
  String get transcriptionModelsInstalled => 'Të shkarkuara';
  @override
  String get transcriptionModelsDownloading => 'Po shkarkohen';
  @override
  String get transcriptionModelsAvailable => 'Të disponueshme';
  @override
  String get transcriptionModelsFooter =>
      'Modelet mbeten në hapësirën e aplikacionit në këtë pajisje. Nuk '
      'kopjohen në bibliotekë dhe nuk sinkronizohen.';
  @override
  String get transcriptionModelDefault => 'Parazgjedhje';
  @override
  String get transcriptionModelSlow => 'I ngadaltë';
  @override
  String get transcriptionModelHintTiny => 'Më i shpejti, më pak i saktë';
  @override
  String get transcriptionModelHintBase =>
      'Ekuilibër i mirë mes shpejtësisë dhe saktësisë';
  @override
  String get transcriptionModelHintSmall =>
      'Më i saktë, rreth 3× më i ngadaltë';
  @override
  String get transcriptionModelHintMedium =>
      'Shumë i saktë, i ngadaltë në telefon';
  @override
  String get transcriptionModelHintLarge => 'Më i sakti, kërkon shumë memorie';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Të fshihet modeli $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Lirohen $size. Modelin mund ta shkarkoni sërish më vonë.';
  @override
  String get downloadFailed =>
      'Shkarkimi dështoi. Kontrolloni lidhjen dhe provoni sërish.';
  @override
  String get actionRetry => 'Provo sërish';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Lidhja u ndërpre, po provohet sërish…';
  @override
  String downloadPaused(String progress) => 'Në pauzë te $progress';
  @override
  String get actionResume => 'Vazhdo';
  @override
  String get audioTranscribe => 'Transkripto';
  @override
  String get audioTrim => 'Shkurto';
  @override
  String get audioTrimWavOnly => 'Mund të shkurtohen vetëm klipet WAV';
  @override
  String get audioTrimFailed => 'Klipi nuk u shkurtua dot.';
  @override
  String get audioTrimReplaced => 'U zëvendësua. Klipi i vjetër është në kosh.';
  @override
  String get audioTranscriptNote => 'Ruaje transkriptimin si shënim';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name ekziston tashmë. Ta zëvendësoj?';
  @override
  String get audioTranscriptNoteFailed => 'Shënimi nuk u ruajt dot.';
  @override
  String get audioTranscribeUnsupported =>
      'Vetëm regjistrime WAV në këtë pajisje';
  @override
  String get transcriptionQueued => 'Në radhë';
  @override
  String get transcriptionPreparing => 'Po përgatitet audioja…';
  @override
  String transcriptionRunning(int percent) => 'Po transkriptohet… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Po shkarkohet $model · $percent%';
  @override
  String get transcriptionSaved => 'Transkriptimi u shtua te përshkrimi';
  @override
  String get transcriptionNoSpeech => 'Nuk u njoh e folur në këtë regjistrim';
  @override
  String get transcriptionFailed => 'Transkriptimi dështoi';
  @override
  String get transcriptionPickModelTitle => 'Zgjidhni një model';
  @override
  String get transcriptionPickModelBody =>
      'Transkriptimi bëhet në këtë pajisje dhe regjistrimi nuk dërgohet '
      'kurrë. Modeli shkarkohet vetëm një herë.';
  @override
  String get transcriptionPickModelAction => 'Shkarko dhe transkripto';
  @override
  String get transcriptionModelRecommended => 'I rekomanduar';
  @override
  String get transcriptionExistingTitle =>
      'Ky regjistrim ka tashmë një përshkrim';
  @override
  String get transcriptionExistingBody =>
      'Ta zëvendësoni me transkriptimin apo ta shtoni transkriptimin poshtë?';
  @override
  String get transcriptionAppend => 'Shto poshtë';
  @override
  String get transcriptionReplace => 'Zëvendëso';
  @override
  String get settingsSectionSync => 'Sinkronizimi';
  @override
  String get syncNotConfigured => 'Nuk është konfiguruar për këtë bibliotekë';
  @override
  String get syncNeverSynced => 'Ende e pasinkronizuar';
  @override
  String syncLastSynced(String when) => 'Sinkronizuar $when';
  @override
  String get syncRunning => 'Po sinkronizohet…';
  @override
  String syncScreenSubtitle(String library) => 'Biblioteka $library';
  @override
  String get syncUrlLabel => 'Adresa e tresës';
  @override
  String get syncUrlRequired => 'Jep adresën e serverit';
  @override
  String get syncUrlHint =>
      'Tresa duhet të ekzistojë. Kopjojeni adresën ashtu siç e '
      'shfaq serveri.';
  @override
  String get syncBackendWebdav => 'Server WebDAV';
  @override
  String get syncBackendFolder => 'Dosje lokale';
  @override
  String get syncFolderLabel => 'Dosja';
  @override
  String get syncFolderChoose => 'Zgjidh një dosje…';
  @override
  String get syncFolderHint =>
      'Një dosje në këtë pajisje që një mjet tjetër e mban të sinkronizuar — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Biblioteka sinkronizohet me '
      'të si me një server.';
  @override
  String get syncFolderRequired => 'Zgjidh së pari një dosje';
  @override
  String get syncHttpWarning =>
      'Lidhje e pakriptuar: në rregull përmes një VPN ose në '
      'rrjetin lokal.';
  @override
  String get syncUserLabel => 'Përdoruesi';
  @override
  String get syncUserHint => 'Lëreni bosh nëse serveri nuk kërkon kredenciale.';
  @override
  String get syncPasswordLabel => 'Fjalëkalimi';
  @override
  String get syncPasswordHint =>
      'Ruhet në zinxhirin e çelësave të kësaj pajisjeje, kurrë '
      'në skedarët e bibliotekës.';
  @override
  String get syncPasswordKeepHint =>
      'Lëreni bosh për të mbajtur fjalëkalimin e ruajtur.';
  @override
  String get syncShowPassword => 'Shfaq fjalëkalimin';
  @override
  String get syncHidePassword => 'Fshih fjalëkalimin';
  @override
  String get syncTestAction => 'Testo lidhjen';
  @override
  String get syncTesting => 'Po testohet…';
  @override
  String get syncRetargetWarning =>
      'Me një adresë ose përdorues të ri, sinkronizimi i '
      'ardhshëm nis nga e para si sinkronizim i parë.';
  @override
  String get syncTestOk => 'Lidhja funksionon';
  @override
  String get syncModeFull => 'Modaliteti i plotë';
  @override
  String get syncModeCompatible => 'Modaliteti i përputhshëm';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lexim, shkrim dhe fshirje';
  @override
  String get syncCapEtags => 'Gjurmët e skedarëve (ETag)';
  @override
  String get syncCapNoEtags => 'Pa gjurmë skedarësh (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Krahason madhësinë dhe datën; në rast dyshimi shkarkon '
      'përsëri';
  @override
  String get syncCapGuarded => 'Shkrime të mbrojtura';
  @override
  String get syncCapUnguarded => 'Shkrime të pambrojtura';
  @override
  String get syncCapUnguardedDetail =>
      'Kontrollon skedarin në server pak para shkrimit';
  @override
  String get syncCapMove => 'Riemërton pa ngarkuar përsëri';
  @override
  String get syncCapNoMove => 'Pa riemërtime në server';
  @override
  String get syncCapNoMoveDetail =>
      'Një riemërtim bëhet fshirje dhe ngarkim i ri';
  @override
  String get syncCompatibleNote =>
      'Në modalitetin e përputhshëm sinkronizimi funksionon '
      'njësoj, me pak më shumë kërkesa.';
  @override
  String get syncTestInvalidUrl => 'Adresë e pavlefshme';
  @override
  String get syncTestInvalidUrlHint =>
      'Shkruani një adresë http:// ose https://, pa përdorues '
      'apo fjalëkalim brenda saj.';
  @override
  String get syncTestOffline => 'Serveri nuk arrihet';
  @override
  String get syncTestOfflineHint =>
      'A është aktiv VPN? Një adresë 10.x ose 192.168.x '
      'funksionon vetëm nga i njëjti rrjet.';
  @override
  String get syncTestAuth => 'Përdoruesi ose fjalëkalimi u refuzua';
  @override
  String get syncTestAuthHint => 'Kontrollojini dhe testoni përsëri.';
  @override
  String get syncTestNotFound => 'Tresa nuk ekziston';
  @override
  String get syncTestNotFoundHint =>
      'Krijojeni në server ose korrigjoni adresën.';
  @override
  String get syncTestUnsupported => 'Nuk është tresë WebDAV';
  @override
  String get syncTestUnsupportedHint => 'Serveri përgjigjet, por jo si WebDAV.';
  @override
  String get syncTestFailed => 'Testi nuk funksionoi';
  @override
  String get syncSaveFailed =>
      'Cilësimet nuk u ruajtën: fjalëkalimi nuk mund të ruhej këtu.';
  @override
  String get syncTestCertificate => 'Certifikata nuk është e besuar';
  @override
  String get syncTestCertificateHint =>
      'Certifikata nuk mund të verifikohet. Besoje vetëm nëse gjurma e saj '
      'përputhet me atë që tregon serveri.';
  @override
  String get syncCertTrustTitle => 'Të besohet kjo certifikatë?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Certifikata për $host nuk mund të verifikohet.\n\nGjurma '
      'SHA-256:\n$fingerprint\n\nBesoje vetëm nëse është certifikata që '
      'pret. Niman pranon vetëm këtë certifikatë për këtë destinacion '
      'dhe asnjë tjetër.';
  @override
  String get syncCertTrustAction => 'Besoju kësaj certifikate';
  @override
  String get syncCertTrustedTitle => 'Certifikata e besuar';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Të harrohet kjo certifikatë?';
  @override
  String get syncCertForgetBody =>
      'Ky destinacion testohet përsëri kundër depos së certifikatave të '
      'pajisjes dhe një certifikatë e vetë-nënshkruar do të duhet të '
      'konfirmohet edhe një herë. Asgjë tjetër nuk ndryshon.';
  @override
  String get syncCertForgetAction => 'Harroje';
  @override
  String get syncNowAction => 'Sinkronizo tani';
  @override
  String get syncSectionServer => 'Serveri';
  @override
  String get syncServerRow => 'Adresa, përdoruesi dhe fjalëkalimi';
  @override
  String get syncRetestTitle => 'Testo përsëri serverin';
  @override
  String syncProbedAgo(String when) => 'Testi i fundit $when';
  @override
  String get syncDisconnectTitle => 'Shkëput këtë bibliotekë';
  @override
  String get syncDisconnectSubtitle => 'Skedarët mbeten këtu dhe në server';
  @override
  String get syncDisconnectConfirmTitle => 'Të shkëputet sinkronizimi?';
  @override
  String get syncDisconnectConfirmBody =>
      'Kjo bibliotekë nuk sinkronizohet më në këtë pajisje. '
      'Asnjë skedar nuk fshihet, as këtu as në server. Nëse e '
      'lidhni përsëri, sinkronizimi i parë nis nga e para.';
  @override
  String get syncDisconnectConfirm => 'Shkëput';
  @override
  String get syncFirstTitle => 'Sinkronizimi i parë';
  @override
  String get syncFirstIntro => 'Krahasova bibliotekën me tresën në server:';
  @override
  String get syncFirstUpload => "Për t'u ngarkuar";
  @override
  String get syncFirstDownload => "Për t'u shkarkuar";
  @override
  String get syncFirstBoth => 'Në të dyja anët';
  @override
  String get syncFirstBothHint =>
      "Të njëjtë: pa transferim. Të ndryshëm: për t'u zgjidhur";
  @override
  String get syncFirstNoDelete =>
      'Sinkronizimi i parë nuk fshin asgjë, as këtu as në server.';
  @override
  String get syncStartAction => 'Nis';
  @override
  String syncMassTrashTitle(int count) => count == 1
      ? 'Të zhvendoset 1 skedar në kosh?'
      : 'Të zhvendosen $count skedarë në kosh?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Në server mungojnë $count nga $total skedarët e '
      'sinkronizuar. Zakonisht kjo do të thotë adresë e gabuar, '
      'disk NAS i pamontuar ose tresë e zbrazur gabimisht.';
  @override
  String get syncMassTrashHint =>
      'Nëse vërtet i fshitë në një pajisje tjetër, konfirmoni: '
      'këtu shkojnë në kosh.';
  @override
  String get syncMassTrashConfirm => 'Zhvendos në kosh';
  @override
  String syncMassDeleteTitle(int count) => count == 1
      ? 'Të fshihet 1 skedar nga serveri?'
      : 'Të fshihen $count skedarë nga serveri?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Këtu mungojnë $count nga $total skedarët e sinkronizuar. '
      'Nëse nuk i fshitë ju, anuloni dhe kontrolloni tresën e '
      'bibliotekës.';
  @override
  String get syncMassDeleteConfirm => 'Fshi nga serveri';
  @override
  String get syncStageConnecting => 'Po lidhet me serverin…';
  @override
  String get syncStageComparing => 'Po krahasohet me serverin…';
  @override
  String syncStageApplying(int done, int total) =>
      'Po sinkronizohet · $done nga $total';
  @override
  String get syncStatusWarnings => 'Sinkronizuar me paralajmërime';
  @override
  String syncConflictsHeader(int count) =>
      'Ndryshuar këtu dhe në server · $count';
  @override
  String get syncConflictHint => 'Asnjë version nuk u prek';
  @override
  String get syncResolveAction => 'Zgjidh';
  @override
  String syncFailuresHeader(int count) => 'Të pasinkronizuar · $count';
  @override
  String get syncFailuresHint =>
      'Do të provohen përsëri në sinkronizimin e ardhshëm';
  @override
  String get syncAbortAuth => 'Serveri e refuzoi fjalëkalimin';
  @override
  String get syncAbortMissingPassword => 'Nuk ka fjalëkalim të ruajtur';
  @override
  String get syncAbortOffline => 'Serveri nuk arrihet';
  @override
  String get syncAbortRemoteMissing => 'Tresa në server nuk ekziston më';
  @override
  String get syncAbortUnsupported => 'Serveri nuk funksionon më si WebDAV';
  @override
  String get syncAbortFailed => 'Sinkronizimi nuk funksionoi';
  @override
  String get syncAbortNotConfirmed => 'Sinkronizimi u anulua';
  @override
  String get syncAbortNothingTouched =>
      'Asnjë skedar nuk u prek. Ndryshimet tuaja mbeten këtu '
      'deri në sinkronizimin e ardhshëm të suksesshëm.';
  @override
  String syncLastSuccess(String when) =>
      'Sinkronizimi i fundit i suksesshëm $when';
  @override
  String get syncNoSuccessYet => 'Ende asnjë sinkronizim i suksesshëm';
  @override
  String get syncUpdatePasswordAction => 'Përditëso fjalëkalimin';
  @override
  String get syncRetryAction => 'Provo përsëri';
  @override
  String get syncOpenSettingsAction => 'Vendosjet';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Sinkronizuar · 1 skedar i fshirë diku tjetër është në kosh'
      : 'Sinkronizuar · $count skedarë të fshirë diku tjetër janë '
            'në kosh';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? "Sinkronizuar · 1 konflikt për t'u zgjidhur"
      : "Sinkronizuar · $count konflikte për t'u zgjidhur";
  @override
  String get syncShowAction => 'Shfaq';
  @override
  String get syncConflictTitle => 'Zgjidh konfliktin';
  @override
  String get syncConflictBinary =>
      'Nuk është skedar teksti: zgjidhni cilën kopje të mbani.';
  @override
  String get syncConflictKeepNote =>
      'Kopja që nuk mbani mbetet në historikun e shënimit.';
  @override
  String get syncKeepLocal => 'Mbaj versionin e kësaj pajisjeje';
  @override
  String get syncKeepRemote => 'Mbaj versionin e serverit';
  @override
  String get syncConflictLoadFailed => 'Nuk u lexuan dot të dy versionet';
  @override
  String get syncResolveFailed => 'Konflikti nuk u zgjidh dot';
  @override
  String get syncResolved => 'Konflikti u zgjidh';
  @override
  String get syncConflictMoved =>
      'Njëri nga versionet ndryshoi ndërkohë: konflikti u lexua sërish, '
      'zgjidhni përsëri.';
  @override
  String get syncSectionWhen => 'Kur të sinkronizohet';
  @override
  String get syncAutoTitle => 'Automatikisht';
  @override
  String get syncAutoSubtitle => 'Pas ndryshimeve, në hapje dhe në intervale';
  @override
  String get syncIntervalTitle => 'Kontrollo serverin çdo';
  @override
  String get syncIntervalSubtitle => 'Vetëm kur aplikacioni është i hapur';
  @override
  String get syncIntervalDialogBody =>
      'Për të parë ndryshimet e bëra në pajisje të tjera kur aplikacioni '
      'është i hapur. Me „Kurrë", vetëm pas ndryshimeve dhe në hapje.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minutë' : '$count minuta';
  @override
  String get syncIntervalNever => 'Kurrë';
  @override
  String get syncWifiOnlyTitle => 'Vetëm me Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'Me të dhëna celulare, sinkronizoni vetëm me dorë';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 ndryshim në pritje' : '$count ndryshime në pritje';
  @override
  String syncRetryIn(String wait) => 'provë e re pas $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Në pritje të Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Në pritje të një lidhjeje';
  @override
  String get syncMobileDataHint =>
      '„Sinkronizo tani" përdor sidoqoftë të dhëna celulare.';
  @override
  String get syncQueueKeptHint =>
      'Ndryshimet mbeten këtu, edhe nëse e mbyllni aplikacionin, dhe nisen '
      'vetë kur serveri përgjigjet.';
  @override
  String get syncAutoPaused => 'Sinkronizimi automatik është në pauzë';
  @override
  String get syncPausedAuthHint =>
      'Rifillon kur përditësoni fjalëkalimin ose sinkronizoni me dorë.';
  @override
  String get syncPausedServerHint =>
      'Rifillon kur korrigjoni adresën ose sinkronizoni me dorë.';
  @override
  String get syncPausedConfirmHint =>
      '„Sinkronizo tani" tregon çfarë do të hiqej dhe pyet më parë.';
  @override
  String get syncNeedsConfirmation => 'Në pritje të konfirmimit tuaj';
  @override
  String get syncMergeIntro =>
      'Ndryshimet që nuk mbivendosen janë bashkuar tashmë; zgjidhni çfarë të '
      'mbani aty ku mbivendosen.';
  @override
  String get syncMergeClean =>
      'Dy versionet bashkohen vetë: asgjë nuk mbivendoset.';
  @override
  String get syncMergeNoBase =>
      'Nuk ka version të përbashkët për bashkim: kudo ku dy kopjet '
      'ndryshojnë, zgjidhni ju.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Mbivendosja $index nga $total';
  @override
  String get syncMergeFromLocal => 'Nga kjo pajisje';
  @override
  String get syncMergeFromRemote => 'Nga serveri';
  @override
  String get syncMergeRemovedLines => 'Rreshta të hequr';
  @override
  String get syncMergeAbsentLines => 'Nuk është në këtë kopje';
  @override
  String get syncMergeKeepLocal => 'Të miat';
  @override
  String get syncMergeKeepRemote => 'Të serverit';
  @override
  String get syncMergeKeepBoth => 'Të dyja';
  @override
  String get syncMergeSave => 'Ruaj bashkimin';
  @override
  String get syncMergeKeepWhole => 'Ose mbaj një kopje të plotë';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Kapërce';
  @override
  String get welcomeNext => 'Tjetra';
  @override
  String get welcomeBack => 'Prapa';
  @override
  String get welcomeStart => 'Fillo të shkruash';
  @override
  String get welcomeClose => 'Mbyll';
  @override
  String get welcomeNotesTitle => 'Shënimet e tua janë skedarë';
  @override
  String get welcomeNotesBody =>
      'Një shënim është një skedar .md, në dosjet që zgjedh. Pa llogari '
      'dhe pa një format tonin: mbeten të tutë edhe pa Niman, dhe '
      'sinkronizohen me serverin tënd.';
  @override
  String get welcomeModesTitle => 'Shkruaj si të pëlqen';
  @override
  String get welcomeModesBody =>
      'Shihe shënimin të formatuar ndërsa e shkruan, ose shkruaj '
      'Markdown-in e tij. Me [[ lidh një shënim tjetër; formulat dhe '
      'diagramet vizatohen vetë.';
  @override
  String get welcomeKindsTitle => 'Një shënim mund të jetë më shumë';
  @override
  String get welcomeKindsBody =>
      'Një listë blerjesh, një tabelë, një pako kartelash, një '
      'prezantim. Ndryshon vetëm pamja: skedari mbetet shënim.';
  @override
  String get welcomeWorkTitle => 'Merr përsipër diçka të madhe';
  @override
  String get welcomeWorkBody =>
      'Një projekt mban bashkë një roman, një kurs, një tezë ose një '
      'softuer. Në një tabelë të bardhë vendos shënime dhe figura dhe i '
      'lidh me shigjeta.';
  @override
  String get welcomeReadTitle => 'Lexo dhe studio';
  @override
  String get welcomeReadBody =>
      'PDF-të, librat dhe komiket hapen aty ku i le. Ajo që thekson '
      'shkon në një shënim dhe mund të bëhet kartela për përsëritje.';
  @override
  String get welcomeDaysTitle => 'Mbaj fillin e ditëve';
  @override
  String get welcomeDaysBody =>
      'Detyra me afate dhe kujtesa, një shënim në ditë te ditari, '
      'ngjarjet në kalendar. Kreu mbledh atë që të duhet sot.';
  @override
  String get welcomeQuestionTitle => 'Ke shkruar ndonjëherë Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Kjo vendos vetëm si niset aplikacioni. Mund të ndezësh ose '
      'fikësh çdo redaktor në Cilësimet → Redaktor në çdo moment.';
  @override
  String get welcomeAnswerNone => 'Kurrë';
  @override
  String get welcomeAnswerNoneHint =>
      'Redaktori i drejtpërdrejtë, dhe burimi Markdown nuk ofrohet '
      'derisa ta ndezësh.';
  @override
  String get welcomeAnswerSome => 'Pak';
  @override
  String get welcomeAnswerSomeHint =>
      'Redaktori i drejtpërdrejtë hap shënimet; burimi Markdown '
      'është një çelës larg.';
  @override
  String get welcomeAnswerFluent => 'Gjithë kohën';
  @override
  String get welcomeAnswerFluentHint =>
      'Burimi Markdown, siç vjen aplikacioni.';
  @override
  String get welcomeTourOffer => 'Më trego aplikacionin';
  @override
  String get welcomeTourOfferNote =>
      'Turneu nis kur biblioteka jote e parë është e hapur, dhe '
      'tregon kontrollet e vërteta.';
  @override
  String get welcomeDeckCommand => 'Çfarë di Niman';
  @override
  String get welcomeTourCommand => 'Bëj turneun';
  @override
  String get tourDone => 'Përfundoi';
  @override
  String get tourOfferTitle => 'Të të tregoj përreth?';
  @override
  String get tourOfferBody =>
      'Disa hapa nëpër aplikacion, duke treguar kontrollet e '
      'vërteta. Mund të ndalosh në çdo hap dhe ta vazhdosh më vonë '
      'nga paleta e komandave.';
  @override
  String get tourOfferYes => 'Më trego';
  @override
  String get tourOfferNo => 'Jo tani';
  @override
  String get tourTreeTitle => 'Biblioteka jote';
  @override
  String get tourTreeBody =>
      'Kjo është dosja që zgjodhe, dosje pas dosje. Çdo gjë që bën '
      'me një skedar jashtë Niman shfaqet këtu në çastin që arrin.';
  @override
  String get tourCreateTitle => 'Krijo një shënim';
  @override
  String get tourCreateBody =>
      'Shënimet, listat, shënimet zanore, shabllonët, dosjet dhe shënimi '
      'i shpejtë nisin të gjitha këtu.';
  @override
  String get tourNoteTitle => 'Një shënim në një herë';
  @override
  String get tourNoteBody =>
      'Shënimi në ekran; ata që hape mbeten në skeda sipër tij, dhe '
      'një panel i dytë mund të hapet pranë në një dritare të '
      'gjerë.';
  @override
  String get tourModesTitle => 'Tri mënyra për të shkruar';
  @override
  String get tourModesBody =>
      'Shkruaj burimin Markdown, shkruaje ashtu si lexohet, ose '
      'lexoje — ky çelës është për shënim, dhe cilësimi i '
      'bibliotekës vendos çfarë hapet.';
  @override
  String get tourToolbarTitle => 'Shiriti i veglave';
  @override
  String get tourToolbarBody =>
      'Formatimi në rreshtin ku je, dhe të njëjtat veprime me klik '
      'të djathtë. Çdo konstrukt që lexon Niman është në fletën e '
      'mashtrimit.';
  @override
  String get tourCheatsheetTitle => 'Çdo konstrukt, i shkruar pranë';
  @override
  String get tourCheatsheetBody =>
      'Kjo është fleta e mashtrimit. Çdo shembull mund të kopjohet, '
      'dhe Fut e vendos në shënimin që ke hapur.';
  @override
  String get tourCheatsheetOpen => 'Hape';
  @override
  String get tourDockTitle => 'Struktura, etiketat, historia';
  @override
  String get tourDockBody =>
      'Struktura e shënimit, etiketat dhe versionet e tij të '
      'kaluara, pranë. Në telefon menuja e shënimit hap të njëjtat '
      'tre.';
  @override
  String get tourLibraryTitle => 'Menuja e bibliotekës';
  @override
  String get tourLibraryBody =>
      'Biblioteka jote ka emrin në krye të shiritit. Menuja e saj hap një '
      'bibliotekë tjetër, tregon sinkronizimin, importon një dosje dhe e '
      'mbyll këtë.';
  @override
  String get tourPlacesBody =>
      'Kreu, Shënimet, Detyrat, Ditari, Libra, Studim, Projektet dhe '
      'Statistika, secili me emrin e vet. Një klikim i djathtë mbi '
      'njërin hap menunë e tij: hapeni pranë shënimeve të tua, ose '
      'fshihe nga shiriti.';
  @override
  String get tourBarBody =>
      'Katër vendet që përdor më shumë; i zgjedh Vendosjet → Navigimi. Të '
      'tjerët janë te Më shumë.';
  @override
  String get tourColumnTitle => 'Një kolonë për çdo vend';
  @override
  String get tourColumnBody =>
      'Pranë shënimeve, çdo vend ka kolonën e vet: pema e Shënimeve, '
      'pamjet e Detyrave, muaji i Ditarit, raftet e Librave, pako e '
      'Studimit. Shtypja e vendit ku je e shfaq ose e fsheh.';
  @override
  String get tourSearchBody =>
      'Shënime, detyra, komanda dhe vendosje në një kërkim të vetëm: '
      'shkruaj për të kaluar te njëri ose për ta ekzekutuar.';
  @override
  String get tourCreatePhoneBody =>
      'Plusi hap fletën E re: një shënim, një detyrë, një ngjarje, hyrjen '
      'e sotme të ditarit dhe të tjerat. I mbajtur shtypur, bën atë për '
      'të cilën është vendi.';
  @override
  String get tourMoreBody =>
      'Vendet që shiriti i lë jashtë, pastaj biblioteka — ndërrimi, '
      'sinkronizimi, importimi, koshi — dhe Vendosjet.';
  @override
  String get tourNotePhoneBody =>
      'Shënimi në ekran. Shënimet që ke hapur mbeten të hapura: numri në '
      'shiritin e tij hap listën e tyre.';
  @override
  String welcomePageOf(int page, int of) => '$page nga $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Shëno kutitë e futura';
  @override
  String get cascadeChecklistSubtitle =>
      'Shënimi i një kutie shënon edhe ato të futura poshtë saj. '
      'Heqja e shënimit i lë ashtu.';
  @override
  String get linkPreviewTitle => 'Paraqitje paraprake e lidhjeve';
  @override
  String get linkPreviewSubtitle =>
      'Kaloje miun mbi një lidhje në pamjen e leximit, ose mbaj shtypur '
      'Ctrl (⌘ në Mac) mbi një në redaktor, për të parë shënimin ku të çon '
      'në një kartë të vogël. Në ekran me prekje, mbaj të shtypur një '
      'lidhje në pamjen e leximit.';
  @override
  String get linkPreviewOpen => 'Hap';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Rindërto indeksin';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'A e kishit fjalën $fix?';
  @override
  String get templateHintNoFix =>
      'Nuk ofrohet rregullim — teksti mbetet ashtu si është shkruar.';
  @override
  String get templateHintFixAction => 'Rregullo';
  @override
  String get templateHintDismissAction => 'Hiq';
  @override
  String templateProblems(int count) => count == 1
      ? '1 problem në këtë shabllon'
      : '$count probleme në këtë shabllon';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Titujt në $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blloqet në $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Titujt në të gjithë bibliotekën';
  @override
  String get wikilinkBlocksEverywhere => 'Blloqet në të gjithë bibliotekën';
  @override
  String wikilinkPlacesIn(String named) => 'Vendndodhjet në $named';
  @override
  String get wikilinkThisNote => 'ky shënim';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Asnjë titull nuk përputhet me „$query".';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Asnjë bllok nuk përputhet me „$query".';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Asnjë shënim nuk përputhet me „$query".';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Asnjë skedar nuk përputhet me “$query”.';
  @override
  String get wikilinkNoHeading => 'ky shënim nuk ka titull me atë emër';
  @override
  String get wikilinkNoBlock => 'ky shënim nuk ka bllok me atë ID';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'asnjë shënim në bibliotekë nuk ka një titull të tillë';
  @override
  String get wikilinkNoBlockAnywhere =>
      'asnjë shënim në bibliotekë nuk ka bllok me atë ID';
  @override
  String get wikilinkNoNote =>
      'asgjë në bibliotekë nuk e ka atë emër ose alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'Një faqe zgjidhet, nuk emërtohet nga një listë: shkruaj numrin e saj.';
  @override
  String get wikilinkFooterMove => 'lëviz';
  @override
  String get wikilinkFooterOr => 'ose';
  @override
  String get wikilinkFooterInsert => 'fut';
  @override
  String get wikilinkFooterClose => 'mbyll';
  @override
  String get suggesterPageHint => 'shkruaj një numër';
  @override
  String get suggesterChapterHint => 'emërto një skedar në libër';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'kllapa hapëse pa mbyllje: asgjë nuk e mbyll këtë vendëzëvendësues';
  @override
  String get templateProblemEmptyPlaceholder =>
      'vendëzëvendësues bosh: nuk ka emër midis kllapave';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'vendëzëvendësues i panjohur „$name"';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name" nuk ka etiketë: nuk pyet asgjë dhe vendëzëvendësuesi mbetet në '
      'vend';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name" nuk ka emër: nuk numëron asgjë dhe vendëzëvendësuesi mbetet në '
      'vend';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name" nuk pranon filtra: kursori nuk vendoset dhe vendëzëvendësuesi '
      'mbetet në vend';
  @override
  String get templateProblemUnclosedQuote =>
      'kuotë e pambyllur në formatin e datës: gjithçka pas saj lexohet si '
      'tekst '
      'i zakonshëm';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'token date i panjohur „$token"';
  @override
  String get templateProblemEmptyFilter => 'filtër bosh: nuk ka emër pas „|"';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter" lëviz një datë: lëvizjen e pranojnë vetëm $formats, dhe vetëm '
      'përpara çdo filtri tjetër';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter" nuk është lëvizje date: një lëvizje është një numër dhe një '
      'njësi, si „+7d" ose „-1w"';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter" kapet në $units, jo në „$unit"';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter" kërkon një numër për gjerësinë e vet, dhe „$argument" nuk '
      'është një i tillë';
  @override
  String templateProblemUnknownFilter(String name) =>
      'filtër i panjohur „$name"';
  @override
  String get diagramTitle => 'Diagram';

  @override
  String get fullScreen => 'Ekran i plotë';
  @override
  String get commandInsertDiagram => 'Fut diagramë…';

  @override
  String get toolbarDiagram => 'Diagramë';

  @override
  String diagramAllKinds(int count) => 'Të $count llojet';

  @override
  String get diagramCommonKinds => 'Llojet e zakonshme';

  @override
  String diagramOpensBuilder(String kind) => '$kind, hap ndërtuesin';

  @override
  String diagramInsertsStarter(String kind) => '$kind, fut një model';

  @override
  String get diagramKindFlowchart => 'Diagramë rrjedhe';

  @override
  String get diagramHintFlowchart => 'Hapa dhe zgjedhje';

  @override
  String get diagramKindSequence => 'Sekuencë';

  @override
  String get diagramHintSequence => 'Mesazhe me radhë';

  @override
  String get diagramKindPie => 'Grafik qarkor';

  @override
  String get diagramHintPie => 'Pjesë të një tërësie';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Detyra me data';

  @override
  String get diagramKindMindMap => 'Hartë mendore';

  @override
  String get diagramHintMindMap => 'Ide rreth një teme';

  @override
  String get diagramKindTimeline => 'Vijë kohore';

  @override
  String get diagramHintTimeline => 'Ngjarje me radhë';

  @override
  String get diagramKindClass => 'Klasa';

  @override
  String get diagramHintClass => 'Tipe dhe lidhje';

  @override
  String get diagramKindState => 'Gjendje';

  @override
  String get diagramHintState => 'Gjendje dhe kalime';

  @override
  String get diagramKindEr => 'Entitet-lidhje';

  @override
  String get diagramHintEr => 'Entitete dhe lidhje';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Njerëz dhe sisteme';

  @override
  String get diagramKindRequirement => 'Kërkesa';

  @override
  String get diagramHintRequirement => 'Nevoja dhe plotësimi';

  @override
  String get diagramKindJourney => 'Udhëtimi i përdoruesit';

  @override
  String get diagramHintJourney => 'Si ecën një detyrë';

  @override
  String get diagramKindGitGraph => 'Grafi Git';

  @override
  String get diagramHintGitGraph => 'Degë dhe commit-e';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Karta në kolona';

  @override
  String get diagramKindQuadrant => 'Kuadrant';

  @override
  String get diagramHintQuadrant => 'Pika në dy akse';

  @override
  String get diagramKindXyChart => 'Grafik XY';

  @override
  String get diagramHintXyChart => 'Shtylla dhe vija';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Rrjedha mes nyjeve';

  @override
  String get diagramKindBlock => 'Bllok';

  @override
  String get diagramHintBlock => 'Blloqe në rrjetë';

  @override
  String get diagramKindPacket => 'Paketë';

  @override
  String get diagramHintPacket => 'Fusha sipas biteve';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Kurba mbi akse';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Një pemë si sipërfaqe';

  @override
  String get diagramKindArchitecture => 'Arkitekturë';

  @override
  String get diagramHintArchitecture => 'Shërbime dhe lidhje';

  @override
  String get commandExpandSelection => 'Zgjero përzgjedhjen';

  @override
  String get commandShrinkSelection => 'Ngushto përzgjedhjen';

  @override
  String get commandGoToHeading => 'Shko te titulli';

  @override
  String get commandGoToLine => 'Shko te rreshti';

  @override
  String get commandNextHeading => 'Titulli tjetër';

  @override
  String get commandPreviousHeading => 'Titulli i mëparshëm';

  @override
  String get commandToggleFold => 'Palos ose hap';

  @override
  String get commandFoldAll => 'Palos të gjitha';

  @override
  String get commandUnfoldAll => 'Hap të gjitha';

  @override
  String goToLineHint(int line, int lines) =>
      'Rreshti $line nga $lines. '
      'Shkruani një numër rreshti ose rreshti:kolona.';

  @override
  String get commandInsertTemplate => 'Fut shabllon';
  @override
  String get commandInsertColumns => 'Fut kolona';

  @override
  String get commandInsertEisenhower => 'Fut matricën e Eisenhower';

  @override
  String get eisenhowerMatrix => 'Matrica e Eisenhower';

  @override
  String get commandInsertMindMap => 'Fut hartë mendore';

  @override
  String get commandConvertListToMindMap => 'Shndërro listën në hartë mendore';
  @override
  String get commandMoveLineUp => 'Zhvendos rreshtin lart';
  @override
  String get commandMoveLineDown => 'Zhvendos rreshtin poshtë';
  @override
  String get commandDuplicateLineUp => 'Dyfisho rreshtin lart';
  @override
  String get commandDuplicateLineDown => 'Dyfisho rreshtin poshtë';
  @override
  String get commandDeleteLine => 'Fshi rreshtin';
  @override
  String get commandInsertLineBelow => 'Fut një rresht poshtë';
  @override
  String get commandInsertLineAbove => 'Fut një rresht sipër';
  @override
  String get commandSelectLine => 'Zgjidh rreshtin';

  @override
  String get commandFormatTable => 'Formato tabelën';
  @override
  String get commandGoToMatchingBracket => 'Shko te kllapa përkatëse';
  @override
  String get commandToggleComment => 'Ndërro komentin';
  @override
  String get commandJoinLines => 'Bashko rreshtat';
  @override
  String get commandUpperCase => 'Shndërro në shkronja të mëdha';
  @override
  String get commandLowerCase => 'Shndërro në shkronja të vogla';
  @override
  String get commandTitleCase => 'Shndërro në shkronja titulli';
  @override
  String get commandSortLinesAscending => 'Rendit rreshtat në rritje';
  @override
  String get commandSortLinesDescending => 'Rendit rreshtat në zbritje';
  @override
  String get toolMindMapSubtitle =>
      'Zëvendëson listën te kursori me një hartë mendore';

  @override
  String get toolMindMapNeedsList => 'Kursori nuk është në një listë';

  @override
  String get toolEisenhowerSubtitle =>
      'Një rrjet detyrash urgjente dhe të rëndësishme';

  @override
  String get eisenhowerUrgent => 'Urgjente';

  @override
  String get eisenhowerNotUrgent => 'Jo urgjente';

  @override
  String get eisenhowerImportant => 'E rëndësishme';

  @override
  String get eisenhowerNotImportant => 'Jo e rëndësishme';

  @override
  String get toolNeedsEditor => 'Shënimi nuk është i hapur në redaktues';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Njohja e tekstit';

  @override
  String get ocrIntro =>
      'Lexon tekstin e PDF-ve të skanuara dhe të imazheve në një '
      'shënim pranë tyre. Gjithçka punon në këtë pajisje: motori '
      'dhe çdo gjuhë shkarkohen një herë, kur nevojiten për herë të '
      'parë.';

  @override
  String get ocrEngineTitle => 'Motori';

  @override
  String get ocrEngineSystem => 'Biblioteka e sistemit';

  @override
  String get ocrEngineBundled => 'Përfshirë në aplikacion';

  @override
  String get ocrEngineUnavailable => 'Nuk ka motor për këtë pajisje';

  @override
  String get ocrEngineDeleteTitle => 'Të fshihet motori?';

  @override
  String get ocrQualityTitle => 'Cilësia';

  @override
  String get ocrQualityFast => 'E shpejtë';

  @override
  String get ocrQualityBest => 'Më e mira';

  @override
  String get ocrQualityHint =>
      'E shpejtë: 1–4 MB për gjuhë, e shkathët në çdo pajisje. Më e '
      'mira: 10–15 MB për gjuhë, më e saktë në skanime të vështira, '
      'dy deri në tre herë më e ngadaltë. Çdo cilësi ka gjuhët e '
      'veta.';

  @override
  String get ocrLanguageTitle => 'Gjuha e parazgjedhur';

  @override
  String get ocrAlsoTitle => 'Gjuha e dytë';

  @override
  String get ocrAlsoSubtitle => 'Për faqe që përziejnë dy gjuhë';

  @override
  String get ocrAlsoNone => 'Asnjë';

  @override
  String ocrOnDevice(String size) => 'Në këtë pajisje · $size';

  @override
  String get ocrOtherLanguages => 'Gjuhë të tjera';

  @override
  String ocrSearchLanguages(int count) => 'Kërko mes $count gjuhëve';

  @override
  String get ocrLanguageDefault => 'E parazgjedhur';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Të fshihet $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Kjo liron $size. Skedari shkarkohet përsëri kur njohja e '
      'tekstit ka nevojë për të.';

  @override
  String get ocrRecognizeAction => 'Njih tekstin';

  @override
  String get ocrPagesTitle => 'Faqet';

  @override
  String ocrPagesAll(int count) => 'Të gjitha $count';

  @override
  String ocrPagesThis(int page) => 'Kjo faqe ($page)';

  @override
  String get ocrPagesFrom => 'Nga';

  @override
  String get ocrPagesTo => 'deri';

  @override
  String get ocrSavedAs => 'Ruhet si';

  @override
  String get ocrSavedAsHint =>
      'Një shënim pranë skedarit, një seksion për faqe. Kërkimi e '
      'gjen si çdo shënim.';

  @override
  String get ocrPdfHasText =>
      'Ky PDF përmban tashmë tekst: ndoshta nuk ka nevojë të njihet.';

  @override
  String ocrNeedsDownload(String size) => 'Së pari, një shkarkim prej $size';

  @override
  String get ocrNeedsDownloadHint => 'Vetëm një herë: pastaj punon pa lidhje.';

  @override
  String get ocrDownloadAndRecognize => 'Shkarko dhe njih';

  @override
  String ocrRecognizing(int page, int total) =>
      'Po njihet faqja $page nga $total';

  @override
  String get ocrPreparing => 'Po shkarkohet ajo që i duhet njohjes…';

  @override
  String ocrRecognized(int words) => 'Teksti u njoh · $words fjalë';

  @override
  String get ocrOpenText => 'Hap tekstin';

  @override
  String get ocrFailed => 'Njohja e tekstit dështoi';

  @override
  String get commandNeedOcrFile => 'Kërkon një PDF ose një figurë në ekran';

  @override
  String get ocrTextTitle => 'Teksti';

  @override
  String get ocrScanTitle => 'Skanimi';

  @override
  String get ocrOpenAsNote => 'Hap si shënim';

  @override
  String get ocrShowText => 'Shfaq tekstin';

  @override
  String get ocrHideText => 'Fshih tekstin';

  @override
  String get ocrCopyText => 'Kopjo';
  @override
  String get ocrAreaTitle => 'Teksti i njohur';
  @override
  String get ocrAreaAction => 'Teksti i një zone';
  @override
  String get ocrAreaNothing => 'Nuk u gjet tekst.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      'f. $page: $lines rreshta humbën vendin në skanim. Shënimet '
      'aty lidhen me gjithë faqen.';

  @override
  String ocrRecognizeAgain(int page) => 'Njih sërish f. $page';

  @override
  String get captureWebPage => 'Ruaj faqen e uebit';

  @override
  String get capturePageField => 'Faqja';

  @override
  String get captureFromClipboard => 'Marrë nga kujtesa e fragmenteve.';

  @override
  String get captureInvalidUrl =>
      'Një adresë uebi fillon me http:// ose https://.';

  @override
  String get captureRead => 'Lexo';

  @override
  String get captureDownloading => 'Po shkarkohet…';

  @override
  String captureDownloaded(String size) => 'U shkarkua · $size';

  @override
  String captureFewWords(int words) => 'U gjetën vetëm $words fjalë';

  @override
  String get captureRunningBrowser => 'Faqja po ekzekutohet në një shfletues…';

  @override
  String get captureBrowserPrivacy =>
      'Shfletuesi punon i fshehur, me një profil të vetin që fshihet më pas: '
      'shfletuesi juaj dhe hyrjet e tij nuk preken.';

  @override
  String get captureReadInBrowser =>
      'U lexua pasi faqja u ekzekutua në një shfletues';

  @override
  String get captureNoArticle =>
      'Nuk u gjet asnjë artikull: shënimi mban titullin, përshkrimin dhe '
      'lidhjen.';

  @override
  String get captureTitleField => 'Titulli';

  @override
  String get captureFolderField => 'Dosja';

  @override
  String get captureAddTag => 'Shto një etiketë';

  @override
  String get capturePreview => 'Pamje paraprake';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words fjalë · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Shkarko $count figurat te $folder/';

  @override
  String get captureRemoved => 'U hoq';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts skripte dhe $styles stile';

  @override
  String get captureRemovedMenu => 'Menyja e lundrimit';

  @override
  String get captureRemovedBanner => 'Një banderolë për cookies';

  @override
  String captureRemovedAround(int words) =>
      'Pjesa tjetër e faqes · $words fjalë';

  @override
  String get captureSaveNote => 'Ruaj shënimin';

  @override
  String get captureSaving => 'Po ruhet…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman nuk e lexoi dot këtë faqe: e tregon tekstin vetëm pas hyrjes '
      'ose pas një skripti që nuk u ekzekutua dot. [Hapni lidhjen](<$url>) '
      'për ta lexuar.';

  @override
  String get captureFailScheme => 'Mund të ruhen vetëm faqe http dhe https.';

  @override
  String get captureFailRedirects => 'Faqja ridrejton shumë herë.';

  @override
  String get captureFailTimeout => 'Faqja nuk u përgjigj në kohë.';

  @override
  String get captureFailTooLarge => 'Faqja është më e madhe se 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Kjo nuk është faqe uebi: është skedar, PDF ose figurë.';

  @override
  String captureFailStatus(String code) =>
      'Sajti u përgjigj me një gabim ($code).';

  @override
  String get captureFailNetwork => 'Faqja nuk u arrit: kontrolloni lidhjen.';

  @override
  String get captureDropHint => 'Lëshojeni për ta ruajtur këtë faqe';

  @override
  String get captureDropDetail => 'Me të hapet dritarja e ruajtjes.';

  @override
  String get captureSaveToNiman => 'Ruaje në Niman';

  @override
  String get captureBackgroundHint =>
      'Ktheheni te shfletuesi; një njoftim ju tregon kur shënimi është gati.';

  @override
  String get captureAppendToNote => 'Shto te një shënim';

  @override
  String get captureAppend => 'Shto';

  @override
  String captureReadingHost(String host) => 'Po lexohet $host…';

  @override
  String captureSavedTitle(String title) => 'U ruajt: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words fjalë · $images figura';

  @override
  String get captureSavedUnreadable => 'U ruajt pa artikullin';

  @override
  String captureUnreadableBody(String host) =>
      '$host nuk u lexua dot: u mbajtën titulli, përshkrimi dhe lidhja';

  @override
  String captureQuoteAdded(String note) => 'Citati u shtua te $note';

  @override
  String captureQuoteFrom(String title) => 'nga «$title»';

  @override
  String captureFailedTitle(String host) => '$host nuk u ruajt dot';

  @override
  String get captureShowFolder => 'Shfaq dosjen';

  @override
  String get captureOpen => 'Hap';

  @override
  String get captureQuote => 'Citim';

  @override
  String captureNewNoteIn(String folder) => 'Shënim i ri te $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Shkarko figurat te $folder/';

  @override
  String get highlightAction => 'Thekso';

  @override
  String get highlightMark => 'Theksim';
  @override
  String get gatherHighlightsAction => 'Mblidh theksimet';
  @override
  String get gatherHighlightsEmpty =>
      'Ende nuk ka asgjë të theksuar ose me shënime.';
  @override
  String get gatherHighlightsKeep => 'Ruaje te shënimi i shënimeve';
  @override
  String get gatherHighlightsKept => 'U ruajt te shënimi i shënimeve.';
  @override
  String get gatherHighlightsHeading => 'Theksime';

  @override
  String get highlightRemove => 'Hiq theksimin';

  @override
  String get highlightFailed => 'Theksimi nuk mund të ruhej';

  @override
  String get highlightYellow => 'E verdhë';

  @override
  String get highlightGreen => 'E gjelbër';

  @override
  String get highlightBlue => 'Blu';

  @override
  String get highlightPink => 'Rozë';

  @override
  String get selectionListen => 'Dëgjo';

  @override
  String get highlightInYellow => 'Thekso me të verdhë';

  @override
  String get highlightInGreen => 'Thekso me të gjelbër';

  @override
  String get highlightInBlue => 'Thekso me blu';

  @override
  String get highlightInPink => 'Thekso me rozë';

  @override
  String get otherApps => 'Aplikacione të tjera';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Përkthyes, asistentë, kërkim: 1 aplikacion'
      : 'Përkthyes, asistentë, kërkim: $count aplikacione';

  @override
  String get otherAppsPinned => 'Të fiksuara';

  @override
  String get otherAppsAll => 'Të gjitha';

  @override
  String get otherAppsPinHint =>
      'Gjilpëra e vendos një aplikacion në fletën e parë, mbi «Aplikacione të '
      'tjera».';

  @override
  String otherAppsFailed(String app) => '$app nuk mundi ta merrte tekstin';

  @override
  String get otherAppsBack => 'Kthehu te Më shumë';

  @override
  String get highlightCopy => 'Kopjo';

  @override
  String get pasteAsMarkdown => 'Ngjit si Markdown';

  @override
  String get pastedAsTable => 'U ngjit si tabelë';

  @override
  String get pastedAsLink => 'U ngjit si lidhje';

  @override
  String get pasteAsText => 'Ngjite si tekst';

  @override
  String attachFailed(String name) => '$name nuk mund të bashkëngjitej';

  @override
  String get pastedAsMarkdown => 'U ngjit si Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'U ngjit si Markdown · me lidhjen te $host';

  @override
  String get settingsAreaNavigation => 'Navigimi';

  @override
  String get navigationIntro =>
      'Tërhiqni një vend ku e doni; një i fshehur mbetet në paletën e '
      'komandave. Në kompjuter, shtylla majtas i shfaq të gjitha përveç të '
      'fshehurave, në këtë renditje.';

  @override
  String get navigationScopeLibrary => 'Kjo bibliotekë';

  @override
  String get navigationScopeDevice => 'Vetëm në këtë pajisje';

  @override
  String get tabMore => 'Më shumë';
  @override
  String get navigationPhoneBar => 'Shiriti i telefonit';
  @override
  String get navigationSectionBar => 'Në shirit';
  @override
  String get navigationSectionMore => 'Te «Më shumë»';
  @override
  String get navigationSectionHidden => 'Të fshehura';
  @override
  String get navigationNothingHidden => 'Asgjë nuk është fshehur';
  @override
  String get navigationMoveToBar => 'Zhvendos në shirit';
  @override
  String get navigationMoveUnderMore => 'Zhvendos te «Më shumë»';
  @override
  String get navigationBarFull => 'Shiriti mban katër vende: hiqni një më parë';
  @override
  String get navigationLastInBar => 'Një vend mbetet gjithmonë në shirit';
  @override
  String navigationNotInBar(String place) =>
      '$place nuk mund të rrijë në shirit';
  @override
  String backToPlace(String place) => 'kthehu te $place';
  @override
  String get morePlaces => 'Vende';
  @override
  String get moreImportConvert => 'Importo dhe konverto';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 konflikt' : '$count konflikte';
  @override
  String get navigationAlwaysShown => 'Gjithmonë i dukshëm';
  @override
  String get featuresTitle => 'Veçoritë';
  @override
  String get featureOffInFeatures => 'Çaktivizuar te Veçoritë';
  @override
  String get featureOffInLibrary => 'Çaktivizuar në këtë bibliotekë';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature është çaktivizuar në këtë bibliotekë';
  @override
  String get featureNameSearch => 'Kërkimi';
  @override
  String get featureNameQuickNote => 'Shënim i shpejtë';
  @override
  String get featureNameTemplates => 'Shabllonet';
  @override
  String get featureNameCapture => 'Ruajtja e faqeve të uebit';
  @override
  String get featureNameTodo => 'Detyra dhe kujtesa';
  @override
  String get featureNameJournal => 'Ditari';
  @override
  String get featureNameCalendar => 'Kalendari';
  @override
  String get featureNameLists => 'Listat';
  @override
  String get featureNameShopping => 'Listat e pazarit';
  @override
  String get featureNameAudio => 'Shënime zanore';
  @override
  String get featureNameTranscription => 'Transkriptimi';
  @override
  String get featureNameSlides => 'Prezantimet';
  @override
  String get featureNameFlashcards => 'Kartela dhe studim';
  @override
  String get featureNameReaders => 'Lexuesit e PDF, EPUB dhe komikeve';
  @override
  String get featureNameAnnotations => 'Anotimet';
  @override
  String get featureNameOcr => 'Njohja e tekstit';
  @override
  String get featureNameHome => 'Kreu';
  @override
  String get featureNameWidgets => 'Widget-et e ekranit kryesor';
  @override
  String get featuresDescription =>
      'Çfarë përdor kjo bibliotekë. Çaktivizimi nuk fshin asgjë nga skedarët '
      'tuaj.';
  @override
  String get featuresPresetLabel => 'Paravendosje';
  @override
  String get featurePresetEverything => 'Gjithçka';
  @override
  String get featurePresetWriting => 'Shkrim';
  @override
  String get featurePresetNotesOnly => 'Vetëm shënime';
  @override
  String get featurePresetTasks => 'Detyra dhe ditar';
  @override
  String get featurePresetCustom => 'E personalizuar';
  @override
  String get featurePresetEverythingHint => 'e gjithë aplikacioni';
  @override
  String get featurePresetWritingHint => 'shënime, kërkim, shabllone, lexues';
  @override
  String get featurePresetNotesOnlyHint => 'shënime, kërkim, lidhje';
  @override
  String get featurePresetTasksHint => 'detyra, ditar, kalendar, Kreu';
  @override
  String get featuresSectionFinding => 'Gjetje dhe shkrim';
  @override
  String get featuresSectionPlanning => 'Planifikim';
  @override
  String get featuresSectionKinds => 'Llojet e shënimeve';
  @override
  String get featuresSectionReading => 'Leximi';
  @override
  String get featuresSectionAround => 'Rreth aplikacionit';
  @override
  String featureNeeds(String feature) => 'Kërkon: $feature';
  @override
  String get featureAboutSearch => 'Gjen fjalë në të gjitha shënimet';
  @override
  String get featureAboutQuickNote => 'Një shënim gjithmonë pranë jush';
  @override
  String get featureAboutTemplates =>
      'Shënime të reja që nisin tashmë të plotësuara';
  @override
  String get featureAboutCapture => 'Ruan faqe uebi dhe citime si shënime';
  @override
  String get featureAboutTodo => 'Gjëra për të bërë në todo.txt, me kujtesa';
  @override
  String get featureAboutJournal => 'Një shënim në ditë';
  @override
  String get featureAboutCalendar => 'Ngjarje në calendar.txt, me kujtesa';
  @override
  String get featureAboutLists => 'Shënime me zëra për t’u shënuar si të kryer';
  @override
  String get featureAboutShopping => 'Çfarë të blini dhe sa';
  @override
  String get featureAboutAudio => 'Regjistrime zanore brenda një shënimi';
  @override
  String get featureAboutTranscription =>
      'I kthen regjistrimet zanore në tekst';
  @override
  String get featureAboutSlides => 'Shënime të shfaqura si prezantim';
  @override
  String get featureAboutFlashcards =>
      'Karta me pyetje dhe përgjigje, për të mësuar përmendësh';
  @override
  String get featureAboutKanban =>
      'Karta që kalojnë nga një kolonë në tjetrën ndërsa puna ecën përpara';
  @override
  String get featureAboutReaders => 'Hap PDF, libra dhe komike brenda Niman';
  @override
  String get featureAboutAnnotations =>
      'Theksime dhe komente për atë që lexoni';
  @override
  String get featureAboutCatalogs =>
      'Gjen dhe shkarkon libra nga katalogë në internet';
  @override
  String get featureAboutOcr => 'Lexon tekstin në figura dhe skanime';
  @override
  String get featureAboutHome => 'Një faqe fillestare me pllakat që zgjidhni';
  @override
  String get featureAboutWidgets =>
      'Detyrat dhe shënimet tuaja në ekranin kryesor të telefonit';
  @override
  String get featureOffSearch => 'Çaktivizuar: pa ekran e komanda kërkimi';
  @override
  String get featureOffQuickNote =>
      'Çaktivizuar: teksti i ndarë shkon te Importo';
  @override
  String get featureOffTemplates =>
      'Çaktivizuar: shënimet e reja dhe shënimet e ditarit nisin me '
      'përmbajtjen e tyre të paracaktuar';
  @override
  String get featureOffCapture =>
      'Çaktivizuar: pa ruajtje faqesh; lidhjet mbeten lidhje të zakonshme';
  @override
  String get featureOffTodo =>
      'Çaktivizuar: todo.txt mbetet skedar i zakonshëm; pa kujtesa';
  @override
  String get featureOffJournal =>
      'Çaktivizuar: shënimet mbeten shënime të zakonshme';
  @override
  String get featureOffCalendar =>
      'Çaktivizuar: calendar.txt mbetet skedar i zakonshëm; pa kujtesa për '
      'ngjarje';
  @override
  String get featureOffKind => 'Çaktivizuar: hapen si shënime të zakonshme';
  @override
  String get featureOffTranscription =>
      'Çaktivizuar: pa veprim transkriptimi; shënimet zanore regjistrohen e '
      'luhen ende';
  @override
  String get featureOffReaders =>
      'Çaktivizuar: hapen në aplikacionin e sistemit';
  @override
  String get featureOffAnnotations =>
      'Çaktivizuar: pa theksime e shenja; shënimet e bëra tashmë mbeten';
  @override
  String get featureOffOcr =>
      'Çaktivizuar: pa skanim; teksti i lexuar tashmë mbetet';
  @override
  String get featureOffHome => 'Çaktivizuar: pa ekran e pllaka Kreu';
  @override
  String get featureOffWidgets =>
      'Çaktivizuar: miniaplikacionet tregojnë se kjo është çaktivizuar';
  @override
  String get featuresIntroTitle => 'Zgjidhni çfarë përdor kjo bibliotekë';
  @override
  String get featuresIntroBody =>
      'Niman tani ju lejon të zgjidhni çfarë përdor kjo bibliotekë. Gjithçka '
      'është aktive; çaktivizoni atë që nuk ju duhet. Mund ta ndryshoni më '
      'vonë te Vendosjet → Veçoritë.';
  @override
  String get featuresIntroDone => 'U krye';
  @override
  String get featuresCreatedTitle => 'Për çfarë është kjo bibliotekë?';
  @override
  String get featuresCreatedBody =>
      'Zgjidhni një fillim. Ai vendos vetëm çelësat më poshtë; mund të '
      'ndryshoni cilindo, tani ose më vonë te Vendosjet → Veçoritë.';
  @override
  String get featuresShowIntroTitle => 'Shfaqe sërish këtë hyrje';
  @override
  String get featuresShowIntroBody =>
      'Karta që shpjegon këtë ekran. Nuk ndryshon asnjë çelës.';
  @override
  String get featuresShowIntroAction => 'Shfaq';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 kujtesë u anulua' : '$count kujtesa u anuluan';
  @override
  String get navigationStart => 'Hapet në';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden është i fshehur: aplikacioni hapet në $start.';

  @override
  String get newSlidesTitle => 'Prezantim i ri';

  @override
  String get newSlidesDefault => 'Prezantimi im';

  @override
  String get showSlidesTooltip => 'Shfaq rrëshqitjet';

  @override
  String get slidesPresent => 'Prezanto';

  @override
  String get slidesPresenterView => 'Pamja e prezantuesit';

  @override
  String get slidesMarkdownPreview => 'Parapamje Markdown';

  @override
  String get slidesExportPdf => 'Eksporto rrëshqitjet si PDF';

  @override
  String get slidesSpeakerNotes => 'Shënimet e folësit';

  @override
  String get slidesOverview => 'Përmbledhje';

  @override
  String get slidesNotes => 'Shënime';

  @override
  String get slidesExit => 'Dil';

  @override
  String get slidesPrevious => 'E mëparshmja';

  @override
  String get slidesNext => 'Tjetra';

  @override
  String get slidesNow => 'Tani';

  @override
  String get slidesElapsed => 'Kaluar';

  @override
  String get slidesSlideOnly => 'Vetëm rrëshqitja';

  @override
  String get slidesPause => 'Pushim';

  @override
  String get slidesRestart => 'Rifillo';

  @override
  String get slidesSwipeToExit => 'Rrëshqit poshtë për të dalë';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Kërkon një prezantim të hapur';

  @override
  String get slidesTemplateSecond => 'Rrëshqitja e dytë';

  @override
  String get slidesTemplatePoint => 'Një pikë';

  @override
  String get slidesTemplateNote => 'çfarë të thuash këtu — e sheh vetëm ti.';

  @override
  String get tabHome => 'Kreu';

  @override
  String get homeTileActions => 'Veprime';

  @override
  String get homeTileJournalToday => 'Ditari i sotëm';

  @override
  String get homeTileTasksDue => 'Detyra në afat';

  @override
  String get homeTileRecent => 'Ndryshuar së fundmi';
  @override
  String get homeTileContinueReading => 'Vazhdo leximin';

  @override
  String get homeTilePinned => 'Të fiksuara';

  @override
  String get homeTileJournalCalendar => 'Kalendari i ditarit';

  @override
  String get homeTileTopTags => 'Etiketat kryesore';

  @override
  String get homeTileRandomNote => 'Shënim i rastësishëm';

  @override
  String get homeTileSearch => 'Kërkim i ruajtur';

  @override
  String get homeJournalEmpty => 'Asgjë e shkruar sot ende.';

  @override
  String get homeJournalWrite => 'Shkruaj hyrjen e sotme';

  @override
  String get homeTasksEmpty => 'Asnjë detyrë e hapur.';
  @override
  String get homeTileEventsToday => 'Ngjarjet e sotme';
  @override
  String get homeEventsEmpty => 'Asnjë ngjarje sot';

  @override
  String get homeNotesEmpty => 'Ende nuk ka shënime.';
  @override
  String get homeReadingEmpty =>
      'Ende nuk është nisur asnjë libër, strip apo PDF.';

  @override
  String get homePinnedEmpty => 'Fikso një shënim dhe do të shfaqet këtu.';

  @override
  String get homeTagsEmpty => 'Ende nuk ka etiketa.';

  @override
  String get homeSearchEmpty => 'Asnjë përputhje.';

  @override
  String get homeSearchNoQuery => 'Ende nuk ka kërkim.';

  @override
  String get homeRandomAnother => 'Një tjetër';

  @override
  String get homeEdit => 'Ndrysho kreun';

  @override
  String get homeEditDone => 'U krye';

  @override
  String get homeReset => 'Rivendos';

  @override
  String get homeResetTitle => 'Të rivendoset kreu?';

  @override
  String get homeResetBody =>
      'Të gjitha pllakat kthehen te kreu i parazgjedhur.';

  @override
  String get homeUseLibraryTitle => 'Të përdoret kreu i bibliotekës?';

  @override
  String get homeUseLibraryBody =>
      'Kreu i vetë i kësaj pajisjeje hidhet poshtë dhe këtu shfaqet sërish '
      'ai i bibliotekës.';

  @override
  String get homeUseLibraryConfirm => 'Hidh poshtë';

  @override
  String get homeAddTiles => 'Shto pllaka';

  @override
  String get homeHiddenTiles => 'Të fshehura';

  @override
  String get homeTileOnHome => 'Në kreu';

  @override
  String get homeTileHide => 'Fshih';

  @override
  String get homeTileShow => 'Shfaq';

  @override
  String get homeTileMove => 'Lëviz dhe ndrysho madhësinë';

  @override
  String get homeMoveLeft => 'Lëviz majtas';

  @override
  String get homeMoveRight => 'Lëviz djathtas';

  @override
  String get homeMoveUp => 'Lëviz lart';

  @override
  String get homeMoveDown => 'Lëviz poshtë';

  @override
  String get homeWider => 'Më i gjerë';

  @override
  String get homeNarrower => 'Më i ngushtë';

  @override
  String get homeTaller => 'Më i lartë';

  @override
  String get homeShorter => 'Më i ulët';

  @override
  String get homeTileSettings => 'Cilësimet e pllakës';

  @override
  String get homeSearchName => 'Emri';

  @override
  String get homeSearchQuery => 'Kërkim';

  @override
  String get homeSearchQueryHint => 'Fjalë, ose çelës = vlerë';

  @override
  String get homeGridHint =>
      'Tërhiqni një pllakë për ta lëvizur, dhe këndin e saj për ta ndryshuar '
      'madhësinë.';

  @override
  String get homeColumnHint =>
      'Mbani shtypur një pllakë dhe tërhiqeni për ta lëvizur. Tërhiqni '
      'këndin e saj për ta ndryshuar madhësinë.';

  @override
  String get homeActionAdd => 'Shto veprim';

  @override
  String get homeActionAsk => 'Pyet';

  @override
  String get homeActionAskHint => 'Pyetet kur shtypet butoni';

  @override
  String get homeActionCaptureFolder => 'Dosja e kapjeve';

  @override
  String get homeActionDefaultFolder => 'Ku shkojnë shënimet e reja';

  @override
  String get homeActionContext => 'Konteksti';

  @override
  String get homeActionEdit => 'Ndrysho veprimin';

  @override
  String get homeActionFieldAdd => 'Shto fushë';

  @override
  String get homeActionFieldKey => 'Çelësi i frontmatter';

  @override
  String get homeActionFields => 'Fushat';

  @override
  String get homeActionFixed => 'Fiks';

  @override
  String get homeActionFixedHint => 'Tekst, ose {{date}}';

  @override
  String get homeActionFolder => 'Dosja';

  @override
  String get homeActionIcon => 'Ikona';

  @override
  String get homeActionKind => 'Bën';

  @override
  String get homeActionKindOpenNote => 'Hap një shënim';

  @override
  String get homeActionLabel => 'Etiketa';

  @override
  String get homeActionNoNote => 'Asnjë shënim i zgjedhur';

  @override
  String get homeActionNote => 'Shënim';

  @override
  String get homeActionNoTemplate => 'Asnjë: një shënim bosh';

  @override
  String get homeActionNoteName => 'Emri';

  @override
  String get homeActionOpenAfter => 'Hape pas krijimit';

  @override
  String get homeActionProject => 'Projekt';

  @override
  String get homeActionTemplate => 'Shabllon';

  @override
  String homeActionMissing(String path) => '$path nuk është më në bibliotekë';

  @override
  String get flashcardsName => 'Kartela';
  @override
  String get newFlashcardsTitle => 'Kartela të reja';
  @override
  String get newFlashcardsDefault => 'Kartelat e mia';
  @override
  String get showFlashcardsTooltip => 'Shfaq kartelat';
  @override
  String get flashcardsNoCategory => 'Pa kategori';
  @override
  String flashcardsDueCount(int count) => '$count për përsëritje';
  @override
  String flashcardsNewCount(int count) => '$count të reja';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 kartelë' : '$count kartela';
  @override
  String flashcardsStudyCount(int count) => 'Mëso $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Mëso 1 kartelë' : 'Mëso $count kartela';
  @override
  String get flashcardsStudyDeck => 'Mëso këtë pako';
  @override
  String get flashcardsAddCard => 'Shto kartelë';
  @override
  String get flashcardsQuestion => 'Pyetje';
  @override
  String get flashcardsAnswer => 'Përgjigje';
  @override
  String get flashcardsNextColumn => 'Tjetra';
  @override
  String get flashcardsDue => 'Për përsëritje';
  @override
  String get flashcardsNew => 'E re';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'pas 1 dite' : 'pas $count ditësh';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'pas 1 muaji' : 'pas $count muajsh';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'pas 1 viti' : 'pas $count vitesh';
  @override
  String get flashcardsRepeated => 'E përsëritur';
  @override
  String get flashcardsRepeatedTip =>
      'Kjo pyetje shfaqet më shumë se një herë në pako';
  @override
  String get flashcardsEmpty => 'Ende pa kartela';
  @override
  String get flashcardsEditCard => 'Ndrysho kartelën';
  @override
  String get highlightCardsAction => 'Krijo një kartë';
  @override
  String get highlightCardsCommand =>
      'Krijo karta nga theksimet e këtij libri…';
  @override
  String get highlightCardsTitle => 'Karta nga theksimet';
  @override
  String get highlightCardsCategory => 'Kategoria e pakos';
  @override
  String get highlightCardsExisting => 'Një pako ekzistuese…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Karta të krijuara: $made · ishin tashmë: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Ajo shënim nuk është pako kartash';
  @override
  String get highlightCardsNone => 'Asnjë theksim për karta';
  @override
  String get flashcardsSuspend => 'Pezullo kartën';
  @override
  String get flashcardsResume => 'Rifillo kartën';
  @override
  String get flashcardsBury => 'Shtyje deri nesër';
  @override
  String get flashcardsSuspended => 'E pezulluar';
  @override
  String get flashcardsBuried => 'E shtyrë';
  @override
  String get flashcardsLeech => 'E vështirë';
  @override
  String get flashcardsSentence => 'Fjali';
  @override
  String get flashcardsEditNote =>
      'Ecuria ruhet për sa kohë pyetja mbetet e njëjtë. Niman e '
      'rishkruan këtë kartelë në shënim.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 rresht tabele' : '$count rreshta tabele';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 rresht ::' : '$count rreshta ::';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 boshllëk' : '$count boshllëqe';
  @override
  String get flashcardsEditMarkdown => 'Ndrysho si Markdown';
  @override
  String get flashcardsColumnsTitle => 'Kolonat e pyetjes dhe përgjigjes';
  @override
  String get flashcardsQuestionColumn => 'Kolona e pyetjes';
  @override
  String get flashcardsAnswerColumn => 'Kolona e përgjigjes';
  @override
  String get flashcardsColumnsNone =>
      'Asnjë tabelë e këtij shënimi nuk ka më shumë se dy kolona.';
  @override
  String get flashcardsResetAction => 'Rivendos përsëritjen e kësaj pako';
  @override
  String get flashcardsResetTitle => 'Të rivendoset përsëritja?';
  @override
  String get flashcardsResetBody =>
      'Çdo kartelë e pakos bëhet sërish e re. Shënimi nuk ndryshon.';
  @override
  String get flashcardsResetConfirm => 'Rivendos';
  @override
  String get commandNeedFlashcardNote => 'Kërkon një shënim kartelash të hapur';

  @override
  String get flashcardsCardsLabel => 'Kartela';
  @override
  String get flashcardsShowAnswer => 'Shfaq përgjigjen';
  @override
  String get flashcardsGradeAgain => 'Përsëri';
  @override
  String get flashcardsGradeHard => 'Vështirë';
  @override
  String get flashcardsGradeGood => 'Mirë';
  @override
  String get flashcardsGradeEasy => 'Lehtë';
  @override
  String get flashcardsToday => 'sot';
  @override
  String get flashcardsTomorrow => 'nesër';
  @override
  String flashcardsReviewTitle(String deck) => 'Studim · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Përsëri: $count';
  @override
  String get flashcardsDoneToday => 'Mbaruat për sot';
  @override
  String flashcardsReviewedCount(int count) => 'Të përsëritura: $count';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Të tjerat: $when';
  @override
  String get flashcardsNothingScheduled => 'Asnjë kartë e planifikuar';
  @override
  String get flashcardsNextDeck => 'Pakoja tjetër';
  @override
  String get flashcardsBackToDeck => 'Kthehu te pakoja';
  @override
  String get flashcardsEndReview => 'Përfundo përsëritjen';
  @override
  String get tabStudy => 'Studim';
  @override
  String get studyEmpty => 'Ende nuk ka pako';
  @override
  String get studyEmptyHint =>
      'Një shënim me type: flashcard është një pako kartash.';
  @override
  String get studyStatsTitle => 'Statistika';
  @override
  String get studyStatsForecast => 'Për përsëritje në 14 ditët e ardhshme';
  @override
  String get studyStatsReviewed =>
      'Kartat e përsëritura së fundmi në 14 ditët e fundit';
  @override
  String studyStatsRetention(int percent) => 'Të mbajtura mend: $percent%';
  @override
  String studyStatsStreak(int days) => 'Seri në ditë: $days';
  @override
  String get studyStatsToday => 'Sot';
  @override
  String get statisticsWeek => 'Java';
  @override
  String get statisticsMonth => 'Muaji';
  @override
  String get statisticsYear => 'Viti';
  @override
  String get statisticsTasks => 'Detyra të kryera';
  @override
  String get statisticsJournal => 'Ditë ditari';
  @override
  String get statisticsBooks => 'Libra të përfunduar';
  @override
  String get statisticsReading => 'Koha e leximit';
  @override
  String get statisticsStudy => 'Koha e studimit';
  @override
  String get statisticsCards => 'Karta të përsëritura';
  @override
  String get statisticsWords => 'Fjalë të shkruara';
  @override
  String get statisticsNotes => 'Shënime të krijuara';
  @override
  String statisticsSince(String date) => 'që nga $date';
  @override
  String statisticsHours(int hours) => '$hours orë';
  @override
  String get statisticsFromFiles =>
      'Detyrat, ditët e ditarit dhe librat e përfunduar numërohen nga '
      'skedarët e tu, deri ku arrijnë ata.';
  @override
  String get statisticsFromRecord =>
      'Numrat e tjerë numërohen nga dita kur u aktivizua regjistrimi.';
  @override
  String get statisticsNothing => 'Asgjë këtë ditë';
  @override
  String statisticsActiveDays(int days) => 'Ditë aktive: $days';
  @override
  String get statisticsLess => 'Më pak';
  @override
  String get statisticsMore => 'Më shumë';
  @override
  String get statisticsRecorded => 'Çfarë regjistrohet';
  @override
  String get statisticsAskTitle =>
      'Të regjistrohet aktiviteti yt në këtë bibliotekë?';
  @override
  String get statisticsAskBody =>
      'Niman i numëron tashmë detyrat, ditët e ditarit dhe librat e '
      'përfunduar nga skedarët e tu. Këto mund t’i numërojë vetëm nga '
      'tani e tutje:';
  @override
  String get statisticsReadingHint =>
      'Minuta në ditë, në libra, PDF dhe komike';
  @override
  String get statisticsStudyHint => 'Minuta dhe karta në ditë';
  @override
  String get statisticsWordsHint =>
      'Fjalë të shkruara dhe shënime të krijuara në ditë, në të gjitha '
      'shënimet';
  @override
  String get statisticsAskPrivacy =>
      'Ruhen vetëm shumat ditore, në dosjen e bibliotekës: pa tituj, '
      'pa tekst. Ato sinkronizohen me bibliotekën. Në një bibliotekë '
      'të përbashkët janë të të gjithëve bashkë, pa emra.';
  @override
  String get statisticsRecord => 'Regjistro';
  @override
  String get statisticsPrevious => 'Periudha e mëparshme';
  @override
  String get statisticsNext => 'Periudha tjetër';
  @override
  String get homeTileActivity => 'Veprimtaria';
  @override
  String get statisticsThisWeek => 'Këtë javë';
  @override
  String get studyStatsRecorded => 'Kartat e përsëritura në 14 ditët e fundit';
  @override
  String get statisticsGoals => 'Objektivat';
  @override
  String get statisticsGoalsHint =>
      'Shfaqen te faqja Statistika dhe te pllaka Veprimtaria. Pa njoftime';
  @override
  String get statisticsGoalBooks => 'Libra në vit';
  @override
  String get statisticsGoalMinutes => 'Minuta leximi në ditë';
  @override
  String statisticsBooksIn(String year) => 'Libra në $year';
  @override
  String get statisticsReadToday => 'Lexuar sot';
  @override
  String statisticsOf(String done, String goal) => '$done nga $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Kërkon regjistrimin e kohës së leximit';
  @override
  String get featureAboutStatistics =>
      'Detyra të kryera, ditë ditari, libra të përfunduar, si dhe koha '
      'dhe fjalët që i lejon të numërojë';
  @override
  String get featureOffStatistics =>
      'Çaktivizuar: pa faqe dhe asgjë nuk regjistrohet. Çfarë u '
      'regjistrua mbetet';
  @override
  String get settingsWordsStatistics =>
      'aktivitet, ndjekje, koha e leximit, fjalë, privatësi';
  @override
  String get settingsNewCardsPerDay => 'Karta të reja në ditë';
  @override
  String get settingsNewCardsPerDayHint =>
      'Për pako. 0 nuk shfaq karta të reja.';
  @override
  String get settingsSuspendLeeches => 'Pezullo kartat e vështira';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Një kartë që e keni harruar $lapses herë nuk shfaqet më.';
  @override
  String get settingsStudyStartOver => 'Fillo nga e para';
  @override
  String get settingsResetAllReviews => 'Rivendos të gjitha përsëritjet';
  @override
  String get resetAllReviewsTitle => 'Të rivendosen të gjitha përsëritjet?';
  @override
  String get resetAllReviewsBody =>
      'Çdo kartë e çdo pakoje bëhet sërish e re. Asnjë shënim nuk ndryshon.';
  @override
  String get makeFlashcardsTitle => 'Krijo kartela';
  @override
  String get makeFlashcardsDeck => 'Pako';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategori të ndara me /. Bosh: Pa kategori.';
  @override
  String get makeFlashcardsWrites => 'Shkruhet në frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Krijo kartela: $count';
  @override
  String get makeFlashcardsNone =>
      'Ky shënim nuk ka tabelë, rresht :: ose theksim nga të krijohen kartela.';
  @override
  String get commandNeedPlainNote => 'Kërkon një shënim të hapur pa lloj';
  @override
  String get commandNeedEditorOpen => 'Kërkon një shënim të hapur në redaktues';
  @override
  String get studyNothingToday => 'Asgjë për të studiuar sot';
  @override
  String get featureNameKanban => 'Tabela Kanban';
  @override
  String get newKanbanHere => 'Tabelë e re Kanban këtu';
  @override
  String get newKanbanTitle => 'Tabelë e re Kanban';
  @override
  String get newKanbanDefault => 'Tabela ime';
  @override
  String get featureNameWhiteboards => 'Tabela të bardha';
  @override
  String get featureAboutWhiteboards =>
      'Një sipërfaqe e lirë me karta dhe shigjeta';
  @override
  String get featureNameProjects => 'Projektet';
  @override
  String get featureAboutProjects =>
      'Romane dhe punë të tjera, me lloje të vetat shënimesh';
  @override
  String get novelType => 'Roman';
  @override
  String get novelManuscript => 'Dorëshkrimi';
  @override
  String get novelScenes => 'Skenat';
  @override
  String get novelCharacters => 'Personazhet';
  @override
  String get novelWorld => 'Bota';
  @override
  String get novelScene => 'Skenë';
  @override
  String get novelCharacter => 'Personazh';
  @override
  String get novelPlace => 'Vend';
  @override
  String get novelEvent => 'Ngjarje';
  @override
  String get newProjectTitle => 'Projekt i ri';
  @override
  String get projectMakeFolder => 'Bëje këtë dosje projekt';
  @override
  String get projectFolderTaken => 'Këtu ka tashmë diçka me këtë emër';
  @override
  String get projectTypeEmpty => 'Bosh';
  @override
  String get projectTypeEmptyAbout => 'Një shënim projekti dhe asgjë tjetër';
  @override
  String get projectTypeNovelAbout =>
      'Skena, personazhe, vende, ngjarje dhe një dorëshkrim';
  @override
  String get courseType => 'Kurs';
  @override
  String get projectTypeCourseAbout => 'Mësime, detyra, tema dhe materiale';
  @override
  String get researchType => 'Kërkim';
  @override
  String get projectTypeResearchAbout =>
      'Pyetje, burime, eksperimente dhe drafte';
  @override
  String get thesisType => 'Tezë';
  @override
  String get projectTypeThesisAbout =>
      'Pyetje, burime, eksperimente dhe një dorëshkrim';
  @override
  String get softwareType => 'Program kompjuterik';
  @override
  String get projectTypeSoftwareAbout => 'Vendime, versione, punë dhe probleme';
  @override
  String get softwareBody => 'Çfarë bën programi, dhe për kë.';
  @override
  String get softwareDecision => 'Vendim';
  @override
  String get softwareDecisions => 'Vendimet';
  @override
  String get softwareVersions => 'Versionet';
  @override
  String get softwareWork => 'Punë';
  @override
  String get softwareWorks => 'Punët';
  @override
  String get softwareProblem => 'Problem';
  @override
  String get softwareProblems => 'Problemet';
  @override
  String get softwareTaken => 'Marrë më';
  @override
  String get softwareWhy => 'Pse';
  @override
  String get softwareProposed => 'I propozuar';
  @override
  String get softwareInForce => 'Në fuqi';
  @override
  String get softwareSuperseded => 'I kapërcyer';
  @override
  String get softwareReplaces => 'Zëvendëson';
  @override
  String get softwareReleaseDay => 'Dita e daljes';
  @override
  String get softwarePlanned => 'I planifikuar';
  @override
  String get softwareReleased => 'I dalë';
  @override
  String get softwareSeverity => 'Rëndësia';
  @override
  String get softwareSevere => 'I rëndë';
  @override
  String get softwareMedium => 'Mesatar';
  @override
  String get softwareMinor => 'I lehtë';
  @override
  String get softwareOpen => 'I hapur';
  @override
  String get softwareSolved => 'I zgjidhur';
  @override
  String get softwareRejected => 'Alternativa të hedhura poshtë';
  @override
  String get softwareNews => 'Të rejat';
  @override
  String get softwareRepeat => 'Si përsëritet';
  @override
  String get softwareCause => 'Shkaku';
  @override
  String get softwareOpenProblems => 'Probleme të hapura';
  @override
  String get softwareDecided => 'Vendime në fuqi';
  @override
  String get softwareUnexplained => 'Vendime pa një pse';
  @override
  String get researchBody => 'Çfarë do të zbulosh, dhe pse.';
  @override
  String get researchQuestions => 'Pyetjet';
  @override
  String get researchSource => 'Burim';
  @override
  String get researchSources => 'Burimet';
  @override
  String get researchExperiment => 'Eksperiment';
  @override
  String get researchExperiments => 'Eksperimentet';
  @override
  String get researchDraft => 'Draft';
  @override
  String get researchDrafts => 'Draftet';
  @override
  String get researchOpen => 'E hapur';
  @override
  String get researchPartly => 'Pjesërisht';
  @override
  String get researchSettled => 'E zgjidhur';
  @override
  String get researchAnswer => 'Përgjigjja deri tani';
  @override
  String get researchAgainst => 'Kundërshton';
  @override
  String get researchToRead => 'Për t’u lexuar';
  @override
  String get researchRead => 'I lexuar';
  @override
  String get researchStart => 'Fillimi';
  @override
  String get researchEnd => 'Fundi';
  @override
  String get researchToPrepare => 'Për t’u përgatitur';
  @override
  String get researchConcluded => 'I përfunduar';
  @override
  String get researchResult => 'Rezultati';
  @override
  String get researchCited => 'Burimet e cituara';
  @override
  String get researchToWrite => 'Për t’u shkruar';
  @override
  String get researchWriting => 'Në shkrim';
  @override
  String get researchRevising => 'Në rishikim';
  @override
  String get researchFinished => 'I mbaruar';
  @override
  String get researchMethod => 'Metoda';
  @override
  String get researchObservations => 'Vëzhgime';
  @override
  String get researchUnderWay => 'Eksperimente në vazhdim';
  @override
  String get researchOpposing => 'Burime kundërshtuese';
  @override
  String get researchUnasked => 'Eksperimente pa pyetje';
  @override
  String get courseBody => 'Për çfarë është kursi.';
  @override
  String get courseProgress => 'Përparimi';
  @override
  String get courseNext => 'Detyrat e ardhshme';
  @override
  String get courseReview => 'Për përsëritje';
  @override
  String get courseLesson => 'Mësim';
  @override
  String get courseLessons => 'Mësimet';
  @override
  String get courseAssignment => 'Detyrë';
  @override
  String get courseAssignments => 'Detyrat';
  @override
  String get courseTopic => 'Temë';
  @override
  String get courseTopics => 'Temat';
  @override
  String get courseMaterial => 'Material';
  @override
  String get courseMaterials => 'Materialet';
  @override
  String get courseDue => 'Afati';
  @override
  String get courseToAttend => 'Për t’u ndjekur';
  @override
  String get courseAttended => 'I ndjekur';
  @override
  String get courseReviewed => 'I përsëritur';
  @override
  String get courseDoing => 'Në punë';
  @override
  String get courseHandedIn => 'E dorëzuar';
  @override
  String get courseGrade => 'Nota';
  @override
  String get courseUnderstood => 'E kuptuar';
  @override
  String get courseNo => 'Jo';
  @override
  String get coursePartly => 'Pjesërisht';
  @override
  String get courseYes => 'Po';
  @override
  String get courseNeeds => 'Kërkon më parë';
  @override
  String get projectTypeOwnAbout => 'Nga shabllonet e tua';
  @override
  String get projectWillCreate => 'Do të krijohen';
  @override
  String projectWordsOf(int words, int goal) => '$words nga $goal fjalë';
  @override
  String get projectsEmpty => 'Ende asnjë projekt';
  @override
  String get projectsEmptyHint =>
      'Një projekt i mban bashkë shënimet e një pune: një roman me skenat, '
      'personazhet dhe vendet e tij';
  @override
  String get projectsFolderTitle => 'Dosja e projekteve';
  @override
  String get projectsFolderSubtitle => 'Projektet e reja';
  @override
  String sheetNoTemplate(String kind) =>
      'Lloji i projektit nuk ka model për „$kind"';
  @override
  String get sheetBrokenTemplate =>
      'Fushat e këtij lloji shënimi nuk lexohen dot nga modeli i tij';
  @override
  String get sheetOpenTemplate => 'Hap modelin';
  @override
  String get manuscriptColumns => 'Shtylla';
  @override
  String get manuscriptList => 'Listë';
  @override
  String get manuscriptOrder => 'Rendit sipas';
  @override
  String get manuscriptGroup => 'Grupo sipas';
  @override
  String get manuscriptNoGroup => 'Pa grupe';
  @override
  String get manuscriptChapter => 'Kapitull';
  @override
  String get manuscriptWords => 'Fjalë';
  @override
  String get manuscriptAddChapter => 'Shto një kapitull';
  @override
  String get manuscriptChapterHint => 'Titulli i kapitullit';
  @override
  String get manuscriptDeleteChapter => 'Fshi kapitullin';
  @override
  String get manuscriptTakeOut => 'Hiqe nga libri';
  @override
  String get manuscriptNotPlaced => 'Të pavendosura';
  @override
  String get manuscriptNotPlacedAbout =>
      'Shënime të projektit që asnjë kapitull nuk i përmend';
  @override
  String get showManuscriptTooltip => 'Shfaq dorëshkrimin';
  @override
  String get whiteboardFromProject => 'Nga projekti';
  @override
  String get whiteboardOnlyAbsent => 'Vetëm ajo që nuk është këtu';
  @override
  String get whiteboardTurnInto => 'Ktheje në';
  @override
  String get whiteboardPlainNote => 'Shënim i thjeshtë';
  @override
  String get whiteboardLayOutScenes => 'Rendit sipas kapitujve';
  @override
  String get overviewLast => 'Vazhdo nga këtu';
  @override
  String get overviewChecks => 'Për t’u rregulluar';
  @override
  String get overviewCustomise => 'Përshtat';
  @override
  String get overviewAddPanel => 'Shto një panel';
  @override
  String get overviewFromNotes => 'Nga shënimet e projektit';
  @override
  String get overviewFromScratch => 'Nga e para';
  @override
  String get overviewOwnView => 'Një pamje e jotja';
  @override
  String get overviewOwnText => 'Një tekst';
  @override
  String get overviewPresent => 'Është tashmë';
  @override
  String get overviewStandard => 'Kthehu te standardja';
  @override
  String get overviewHalf => 'Gjysma e gjerësisë';
  @override
  String get overviewFull => 'E gjithë gjerësia';
  @override
  String get viewEdit => 'Ndrysho pamjen';
  @override
  String get viewInsert => 'Pamje e shënimeve';
  @override
  String get viewHow => 'Si të shfaqen';
  @override
  String get viewParts => 'Pjesë të gatshme';
  @override
  String get viewCounts => 'Numërime';
  @override
  String get viewHintTable =>
      'Një rresht për çdo shënim, një kolonë për çdo veti';
  @override
  String get viewHintCards =>
      'Një kartë për çdo shënim, me figurën e tij nëse ka';
  @override
  String get viewHintColumns =>
      'Një tabelë: karta e zhvendosur në një kolonë tjetër ndryshon shënimin e '
      'saj';
  @override
  String get viewHintCounts => 'Sa shënime e kanë çdo vlerë';
  @override
  String get viewHintProgress => 'Fjalët e shkruara, kundrejt synimit';
  @override
  String get viewHintProjects => 'Projektet që janë pjesë e tij';
  @override
  String get viewHintChapters => 'Kapitujt, me fjalët e tyre';
  @override
  String get viewHintTimeline => 'Çfarë ndodh, në rendin që ndodh';
  @override
  String get viewHintChecks => "Çfarë mbetet për t'u rregulluar";
  @override
  String get viewWhich => 'Cilat shënime';
  @override
  String get viewWhichHint =>
      'Një lloj ose më shumë; pa asnjë, shënime të çdo lloji';
  @override
  String get viewAddCondition => 'Shto një kusht';
  @override
  String get viewIs => 'është';
  @override
  String get viewIsNot => 'nuk është';
  @override
  String get viewHas => 'ekziston';
  @override
  String get viewLacks => 'mungon';
  @override
  String get viewRest => 'Fjalë të tjera për kërkim';
  @override
  String get viewRestHint =>
      'Si në kutinë e kërkimit: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Ku të kërkohet';
  @override
  String get viewHere => 'Ky projekt';
  @override
  String get viewEverywhere => 'E gjithë biblioteka';
  @override
  String get viewSees => 'Çfarë të shfaqet nga çdo shënim';
  @override
  String get viewSeesHint => 'Në këtë rend; tërhiqe për ta zhvendosur';
  @override
  String get viewOrder => 'Grupo dhe rendit';
  @override
  String get viewNoGroup => 'Pa grupe';
  @override
  String get viewNoSort => 'Siç i gjen kërkimi';
  @override
  String get viewMost => 'Më së shumti';
  @override
  String get viewGroupHint => 'Një titull, kolonë ose numërim për çdo vlerë';
  @override
  String get viewShowText => 'Shfaq tekstin në shënim';
  @override
  String get viewFix => 'Ndreqe me redaktuesin';
  @override
  String get formatPanelNoView =>
      'Jashtë një biblioteke nuk ka shënime për të shfaqur';
  @override
  String get viewNoProject => 'Ky shënim nuk është në asnjë projekt.';
  @override
  String get projectTypesTitle => 'Llojet e projekteve';
  @override
  String get projectTypesAbout =>
      'Shënimet e shkruara nuk rishkruhen: një veti e hequr këtu mbetet në to.';
  @override
  String get projectOverview => 'Përmbledhje';
  @override
  String get typeOverviewAbout =>
      'Çdo projekt i ri i këtij lloji nis me këto panele. Ata që ekzistojnë '
      'mbeten siç janë.';
  @override
  String get typeOverviewNotesOf => 'Me shënimet e';
  @override
  String get kindNewAbout =>
      'Një lloj shënimi ka vetitë e veta, siç ka skena gjendjen. I shton më '
      'pas.';
  @override
  String get kindOne => 'Një quhet';
  @override
  String get kindOneHint => 'Emri i butonit që krijon një.';
  @override
  String get kindMany => 'Shumë quhen';
  @override
  String get kindManyHint => 'Emri i dosjes dhe i panelit të tyre.';
  @override
  String get kindInOverview => 'Shfaqi te përmbledhja';
  @override
  String get kindInOverviewHint =>
      'Një panel në projektet e reja të këtij lloji.';
  @override
  String get kindInProjects => 'Edhe në projektet që ke tashmë';
  @override
  String get kindInProjectsHint =>
      'Paneli shkon në fund të përmbledhjes së tyre.';
  @override
  String get fieldNameHint => 'Ajo që lexon në fletën e shënimit.';
  @override
  String get fieldTextHint => 'Disa fjalë, siç i shkruan.';
  @override
  String get fieldNumberHint => 'Një numër, për të krahasuar dhe renditur.';
  @override
  String get fieldDateHint => 'Një ditë e kalendarit.';
  @override
  String get fieldStoryDateHint => 'Një ditë e historisë, në kalendarin e vet.';
  @override
  String get fieldBooleanHint => 'Po ose jo, me një kuti për të shënuar.';
  @override
  String get fieldPictureHint =>
      'Një figurë e bibliotekës, e shfaqur në fletë.';
  @override
  String get fieldFileHint => 'Një skedar i bibliotekës, i hapur nga fleta.';
  @override
  String get fieldChoiceHint =>
      "Për gjendje, rol, përparësi: vlera gjithmonë të njëjta, për t'i "
      'numëruar dhe vënë në kolona.';
  @override
  String get fieldLinkHint => 'Një shënim tjetër, një prekje larg.';
  @override
  String get fieldLinksHint => 'Disa shënime, secili një prekje larg.';
  @override
  String get fieldChoicesHint => 'Kolonat dhe numërimet ndjekin këtë radhë.';
  @override
  String get fieldChoiceAdd => 'Shto një vlerë';
  @override
  String get fieldListHint => 'Pranë titullit, në listën e shënimeve.';
  @override
  String get fieldTimelineHint => 'Në kartën e ditës së vet: i duhet një datë.';
  @override
  String get fieldWhiteboardHint =>
      'Nën titull, kur shënimi është në një tabelë.';
  @override
  String get fieldSheetHint => 'Në fletën e shënimit shihet gjithmonë.';
  @override
  String get fieldExample => 'Si duket në shënim';
  @override
  String get fieldWritten => 'Si shkruhet në shënim';
  @override
  String get typeIntro => 'Çfarë është një lloj projekti?';
  @override
  String get typeIntroOverview => 'Panelet me të cilat hapet një projekt i ri.';
  @override
  String get typeIntroKinds => 'Lloje shënimesh';
  @override
  String get typeIntroKindsHint => 'Skena, personazhe, vende: ato që të duhen.';
  @override
  String get typeIntroFieldsHint => 'Çfarë shënon për secilin dhe ku shihet.';
  @override
  String get guideOpen => 'Hap udhëzuesin';
  @override
  String get projectKindAdd => 'Shto një lloj shënimi';
  @override
  String get projectTypeNews => 'Të reja në llojin e aplikacionit';
  @override
  String get projectTypeNewsAbout =>
      'Ky lloj është një kopje. Ajo që është zgjedhur i shtohet, dhe asgjë '
      'tjetër nuk ndryshon.';
  @override
  String get fieldStoryDate => 'datë e historisë';
  @override
  String get fieldPicture => 'figurë';
  @override
  String get fieldFile => 'skedar';
  @override
  String get fileFromDevice => 'Nga kjo pajisje…';
  @override
  String get fieldChoice => 'zgjedhje';
  @override
  String get fieldLink => 'lidhje te një shënim';
  @override
  String get fieldLinks => 'lidhje te shënime';
  @override
  String get fieldChoices => 'Vlerat, një për rresht';
  @override
  String get fieldLinkAny => 'Çdo shënim';
  @override
  String get fieldShownIn => 'Shfaqet edhe te';
  @override
  String get fieldRenameNotes => 'Të riemërtohet edhe te shënimet?';
  @override
  String get projectPartOf => 'Pjesë e';
  @override
  String get overviewMisplaced =>
      'Pjesë e vetvetes, ose e një projekti që nuk ekziston';
  @override
  String get overviewLoose => 'Shënime jashtë kapitujve';
  @override
  String get overviewAlone => 'Personazhe pa skenë';
  @override
  String get manuscriptSceneTitles => 'Titujt e shënimeve';
  @override
  String get manuscriptGone => 'Shënime që nuk janë më';
  @override
  String get storyRealCalendar => 'Kalendar real';
  @override
  String get storyNewCalendar => 'Kalendar i ri';
  @override
  String get storyMainCalendar => 'Kalendari kryesor';
  @override
  String get storyMakeMain => 'Bëje kalendarin kryesor';
  @override
  String get storyOtherCalendar =>
      'Një mënyrë për të lexuar dhe shkruar një datë: shënimet mbajnë atë të '
      'kalendarit kryesor.';
  @override
  String get storyMonths => 'Muaj';
  @override
  String get storyAddMonth => 'Shto një muaj';
  @override
  String get storyMonthBroken => 'Mungon numri i ditëve';
  @override
  String get storyDays => 'Ditë';
  @override
  String get storyLeapDays => 'Ditë të brishta';
  @override
  String get storyLeapEvery => 'Çdo sa vjet';
  @override
  String get storyWeek => 'Ditët e javës';
  @override
  String get storyEra => 'Pas vitit';
  @override
  String get storyEraBefore => 'Para vitit të parë';
  @override
  String get storyFirstDay => 'Dita e tij e parë bie më';
  @override
  String get storySharedDay => 'Jep një ditë të përbashkët';
  @override
  String get storySameDays => 'Të njëjtat ditë, në të dy';
  @override
  String get storyTime => 'Ora';
  @override
  String get storyOutside => 'Data që kalendari nuk i ka';
  @override
  String get storyDatesMoved => 'Këto data do të tregonin një ditë tjetër';
  @override
  String get storyDatesLeave => 'Lëri datat';
  @override
  String get storyDatesMove => 'Zhvendosi datat';
  @override
  String get timelineTitle => 'Vija kohore';
  @override
  String get timelineChronology => 'Kronologjia';
  @override
  String get timelinePlot => 'Subjekti';
  @override
  String get timelineCompact => 'Kompakte';
  @override
  String get timelineToScale => 'Në shkallë';
  @override
  String get timelineOutOfOrder => 'Treguar jashtë radhës';
  @override
  String get timelineNoDate => 'Pa datë';
  @override
  String get timelineAbout =>
      'Jepi një datë një shënimi dhe do të jetë këtu, sipas radhës që ndodhin '
      'gjërat.';
  @override
  String get timelineChanged =>
      'Nuk u bë: shënimi ka ndryshuar. Provo përsëri.';
  @override
  String get timelineBoth => 'Kronologjia dhe subjekti';
  @override
  String get timelinePresent => 'I pranishëm';
  @override
  String get timelineTwice => 'Në dy skena njëkohësisht';
  @override
  String get timelineSetTime => 'Cakto një orë';
  @override
  String get timelineRows => 'Rreshtat…';
  @override
  String get timelineAllRows => 'Të gjithë';
  @override
  String get novelUntil => 'Deri më';
  @override
  String get novelWhen => 'Kur';
  @override
  String get novelPov => 'Këndvështrimi';
  @override
  String get novelStatus => 'Gjendja';
  @override
  String get novelPortrait => 'Portreti';
  @override
  String get novelRole => 'Roli';
  @override
  String get novelAge => 'Mosha';
  @override
  String get novelBorn => 'Lindja';
  @override
  String get novelHome => 'Jeton në';
  @override
  String get novelWants => 'Dëshiron';
  @override
  String get novelFears => 'Ka frikë nga';
  @override
  String get novelTies => 'Lidhjet';
  @override
  String get novelPicture => 'Figura';
  @override
  String get novelIdea => 'Ide';
  @override
  String get novelDraft => 'Skicë';
  @override
  String get novelRevision => 'Rishikim';
  @override
  String get novelDone => 'Gati';
  @override
  String get novelProtagonist => 'Protagonist';
  @override
  String get novelAlly => 'Aleat';
  @override
  String get novelAntagonist => 'Antagonist';
  @override
  String get novelSpeaks => 'Si flet';
  @override
  String get novelChanges => 'Çfarë ndryshon';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name" kërkon cilësimet e veta poshtë, për shembull label: Emri';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'lloj fushe i panjohur „$name"; llojet janë: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'cilësim i panjohur „$name"; një fushë ka: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: kërkon një listë, për shembull [a, b]';
  @override
  String get newWhiteboardHere => 'Tabelë e re e bardhë këtu';
  @override
  String get newWhiteboardTitle => 'Tabelë e re e bardhë';
  @override
  String get newWhiteboardDefault => 'Tabela ime e bardhë';
  @override
  String get whiteboardChangedSize => 'Madhësia u ndryshua';
  @override
  String get whiteboardChangedText => 'Teksti u ndryshua';
  @override
  String get whiteboardChangedColor => 'Ngjyra u ndryshua';
  @override
  String get whiteboardChangedName => 'U riemërtua';
  @override
  String get whiteboardChangedFile => 'Skedar tjetër';
  @override
  String get whiteboardChangedPart => 'Pjesë tjetër e skedarit';
  @override
  String get whiteboardChangedAddress => 'Adresë tjetër';
  @override
  String get whiteboardChangedBackground => 'Sfondi u ndryshua';
  @override
  String get whiteboardChangedKind => 'Lloj tjetër karte';
  @override
  String get whiteboardChangedOther => 'U ndryshuan hollësi të tjera';
  @override
  String get whiteboardChangedLabel => 'Etiketa u ndryshua';
  @override
  String get whiteboardChangedCards => 'Midis kartave të tjera';
  @override
  String get whiteboardChangedEnds => 'Anët ose skajet u ndryshuan';
  @override
  String get whiteboardEmpty => 'Kjo tabelë e bardhë është bosh.';
  @override
  String get whiteboardUnreadable => 'Kjo tabelë e bardhë nuk mund të lexohej.';
  @override
  String whiteboardKeptTwice(String name) =>
      '«$name»: një tekst u ndryshua në dy vende. Ruhen të dy, krah për krah.';
  @override
  String get whiteboardChangedOnDisk =>
      'Një program tjetër e ndryshoi këtë tabelë të bardhë. Ai version ruhet '
      'te historiku.';
  @override
  String get whiteboardSaveFailed =>
      'Kjo tabelë e bardhë nuk mund të ruhej. Niman do të provojë sërish.';
  @override
  String get whiteboardGone =>
      'Kjo tabelë e bardhë nuk është më në disk. Përmbajtja e saj mbetet këtu.';
  @override
  String get whiteboardSaveAgain => 'Ruaj sërish';
  @override
  String get whiteboardAddText => 'Shto kartë teksti';
  @override
  String get whiteboardFit => 'Përshtat në ekran';
  @override
  String get whiteboardCards => 'Karta';
  @override
  String get whiteboardArrows => 'Shigjeta';
  @override
  String get whiteboardTurnUndoNotice =>
      'Karta është sërish tekst; shënimi mbetet në bibliotekë.';
  @override
  String get whiteboardIdTwice =>
      'Nuk u ndryshua: një kartë ose shigjetë tjetër në skedar ka të '
      'njëjtën id.';
  @override
  String get whiteboardOutsideGroups => 'Jashtë grupeve';
  @override
  String get whiteboardNoteMissing => 'Shënimi nuk u gjet';
  @override
  String get whiteboardLookFor => 'Kërkoje';
  @override
  String whiteboardInGroup(String group) => 'Në grupin: $group';
  @override
  String whiteboardArrowTo(String names) => 'Shigjetë drejt: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Shigjetë nga: $names';
  @override
  String whiteboardArrowBoth(String names) =>
      'Shigjetë në të dy drejtimet: $names';
  @override
  String whiteboardArrowLine(String names) => 'Vijë deri te: $names';
  @override
  String get whiteboardConnectCard => 'Lidh me një kartë tjetër';
  @override
  String get whiteboardMoveToGroup => 'Zhvendos në një grup tjetër';
  @override
  String get whiteboardAddToGroup => 'Shto një kartë këtu';
  @override
  String get whiteboardAddHere => 'Shto në mes të ekranit';
  @override
  String get whiteboardAddLibraryNote => 'Shënim ose skedar i bibliotekës';
  @override
  String get whiteboardAddSystemFile => 'Figurë ose skedar';
  @override
  String get whiteboardAddFromLibrary => 'Shto një shënim ose një skedar';
  @override
  String get whiteboardFindFile => 'Kërko shënime dhe skedarë';
  @override
  String get whiteboardAlreadyHere => 'Tashmë në këtë tabelë të bardhë';
  @override
  String get whiteboardEditText => 'Ndrysho tekstin';
  @override
  String get whiteboardFileMissing => 'Skedari nuk u gjet';
  @override
  String get whiteboardKindText => 'Tekst';
  @override
  String get whiteboardKindNote => 'Shënim';
  @override
  String get whiteboardKindPicture => 'Figurë';
  @override
  String get whiteboardKindBook => 'Libër';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Komik';
  @override
  String get whiteboardKindAudio => 'Audio';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Tabelë e bardhë';
  @override
  String get whiteboardKindFile => 'Skedar';
  @override
  String get whiteboardKindPage => 'Faqe uebi';
  @override
  String get whiteboardKindGroup => 'Grup';
  @override
  String get whiteboardKindOther => 'Kartë';
  @override
  String get whiteboardEmptyText => 'Tekst bosh';
  @override
  String get whiteboardUnnamedGroup => 'Grup pa emër';
  @override
  String get whiteboardOpenAddressTitle => 'Ta hap me një aplikacion tjetër?';
  @override
  String get whiteboardOpenAddressBody =>
      'Kjo adresë nuk është faqe uebi. Do ta hapë një aplikacion tjetër:';
  @override
  String get whiteboardConnectPrompt => 'Prek kartën ku të çon';
  @override
  String get whiteboardAddCard => 'Shto';
  @override
  String get whiteboardGroupName => 'Emri i grupit';
  @override
  String get whiteboardArrowLabel => 'Etiketa e shigjetës';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Shigjetë nga «$from» te «$to»';
  @override
  String get whiteboardArrowHeadStart => 'Majë në fillim';
  @override
  String get whiteboardArrowHeadEnd => 'Majë në fund';
  @override
  String get whiteboardConnect => 'Lidh';
  @override
  String whiteboardConnectFrom(String name) => 'Nga «$name»';
  @override
  String get whiteboardBringToFront => 'Sill përpara';
  @override
  String get whiteboardSendToBack => 'Dërgo prapa';
  @override
  String get whiteboardTurnIntoNote => 'Ktheje në shënim';
  @override
  String get whiteboardCopyCards => 'Kopjo kartat';
  @override
  String get whiteboardPaste => 'Ngjit';
  @override
  String get whiteboardColorCyan => 'Cian';
  @override
  String get whiteboardChooseText => 'Zgjidh tekstin';
  @override
  String whiteboardTextsTwice(int count) =>
      'Tekste të ruajtura dy herë: $count';
  @override
  String whiteboardChosen(int count) => 'Zgjedhur: $count';
  @override
  String get whiteboardFirstText => 'Teksti i parë';
  @override
  String get whiteboardSecondText => 'Teksti i dytë';
  @override
  String get whiteboardMergedAlready => 'Tashmë të bashkuara';
  @override
  String get whiteboardFromElsewhere => 'Nga diku tjetër';
  @override
  String get whiteboardExportPdf => 'Eksporto si PDF';
  @override
  String get whiteboardZoomTo100 => 'Zmadho në 100%';
  @override
  String get whiteboardNameNewNote => 'Emri i shënimit';
  @override
  String get whiteboardWebAddress => 'Adresa e faqes';
  @override
  String get whiteboardSelectionLabel => 'Çfarë është zgjedhur';
  @override
  String get kanbanColumnTodo => 'Për të bërë';
  @override
  String get kanbanColumnDoing => 'Në proces';
  @override
  String get kanbanColumnDone => 'Përfunduar';
  @override
  String get showKanbanTooltip => 'Shfaq tabelën';
  @override
  String get kanbanAddCard => 'Shto një kartë';
  @override
  String get kanbanAddColumn => 'Shto një kolonë';
  @override
  String get kanbanCardHint => 'Titulli i kartës';
  @override
  String get kanbanColumnHint => 'Emri i kolonës';
  @override
  String get kanbanCardActions => 'Veprimet e kartës';
  @override
  String get kanbanColumnActions => 'Veprimet e kolonës';
  @override
  String get kanbanDeleteColumn => 'Fshi kolonën';
  @override
  String get kanbanMoveLeft => 'Zhvendos majtas';
  @override
  String get kanbanMoveRight => 'Zhvendos djathtas';
  @override
  String get kanbanMoveUp => 'Zhvendos lart';
  @override
  String get kanbanMoveDown => 'Zhvendos poshtë';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Karta $position nga $total, kolona $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'U zhvendos te $column, pozicioni $position nga $total';
  @override
  String get kanbanMoveTo => 'Zhvendos te…';
  @override
  String get kanbanLongPressHint => 'Mbaj shtypur një kartë për ta zhvendosur';
  @override
  String get kanbanEmptyColumn => 'Nuk ka karta në këtë kolonë';
  @override
  String get kanbanEditCard => 'Redakto kartën';
  @override
  String get kanbanSetLimit => 'Cakto kufirin e kartave…';
  @override
  String get kanbanClearLimit => 'Hiq kufirin';
  @override
  String get kanbanLimitHint => 'Numri më i lartë i kartave në kolonë';
  @override
  String get kanbanCollapseColumn => 'Palos kolonën';
  @override
  String get kanbanExpandColumn => 'Zgjero kolonën';
  @override
  String get kanbanUnsorted => 'Pa kolonë';
  @override
  String get kanbanQueryNoColumns =>
      'Shtoni një listë columns: te frontmatter për të përcaktuar kolonat e '
      'tabelës.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Asnjë shënim nuk ka ende etiketën #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Hap $path';
  @override
  String get tasksForNoteTitle => 'Detyrat e këtij shënimi';
  @override
  String get tasksForNoteEmpty => 'Asnjë detyrë nuk lidhet me këtë shënim';
  @override
  String get tasksForNoteNew => 'Detyrë e re';
  @override
  String get tasksForNoteNewHere => 'Detyrë e re për këtë shënim';
  @override
  String get moveToTasks => 'Zhvendos te detyrat';
  @override
  String get moveToTasksConfirm => 'Zhvendos';
  @override
  String get movedToTasksOne => 'U zhvendos te detyrat';
  @override
  String movedToTasks(int n) => 'U zhvendosën $n te detyrat';
  @override
  String get moveToTasksHasSubItems => 'Ka nënelemente — zhvendosi ata së pari';
  @override
  String get moveToTasksNeedsItem => 'Vendos kursorin te një element me kuti';
  @override
  String get moveToTasksSubtitle =>
      'I kthen elementet me kuti në detyra dhe i heq nga shënimi';
  @override
  String get todoBlockTitle => 'Detyra';
  @override
  String get todoBlockLinkedHere => 'të lidhura këtu';
  @override
  String todoBlockLinkedTo(String note) => 'të lidhura me $note';
  @override
  String todoBlockProject(String name) => 'projekti $name';
  @override
  String todoBlockContext(String name) => 'konteksti $name';
  @override
  String todoBlockTag(String name) => 'etiketa $name';
  @override
  String viewNot(String what) => 'jo $what';
  @override
  String viewWith(String what) => 'me «$what»';
  @override
  String viewWithout(String what) => 'pa «$what»';
  @override
  String get todoBlockDueOverdue => 'me afat të kaluar';
  @override
  String get todoBlockDueToday => 'afati sot';
  @override
  String todoBlockDueWithin(int days) => 'afati brenda $days ditëve';
  @override
  String todoBlockDueOn(String date) => 'afati $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'afati nga $from deri më $to';
  @override
  String todoBlockPriority(String range) => 'përparësia $range';
  @override
  String get todoBlockDoneOnly => 'të kryera';
  @override
  String get todoBlockOpenAndDone => 'të hapura dhe të kryera';
  @override
  String get todoBlockSortPriority => 'sipas përparësisë';
  @override
  String get todoBlockSortFile => 'sipas rendit të skedarit';
  @override
  String todoBlockUnknownKey(String key) => 'Çelës i panjohur $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Çelës i panjohur $key — mos donit të thoshit $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      '“$value” nuk lexohet për $key. Pritet: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key ka nevojë për një vlerë';
  @override
  String get todoBlockNoColon => 'Pritet “çelësi: vlera”';
  @override
  String todoBlockRepeatedKey(String key) => '$key është dhënë dy herë';
  @override
  String todoBlockLine(int n) => 'Rreshti $n i bllokut';
  @override
  String todoBlockNoNote(String name) => 'Asnjë shënim nuk përputhet me $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Disa shënime përputhen me $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'çdo ditë' : 'çdo $n ditë';
  @override
  String recurWeeks(int n) => n == 1 ? 'çdo javë' : 'çdo $n javë';
  @override
  String recurMonths(int n) => n == 1 ? 'çdo muaj' : 'çdo $n muaj';
  @override
  String recurYears(int n) => n == 1 ? 'çdo vit' : 'çdo $n vite';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'çdo ditë pune' : 'çdo $n ditë pune';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const [
      'e para',
      'e dyta',
      'e treta',
      'e katërta',
      'e fundit',
    ][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, nga afati';
  @override
  String get todoRepeat => 'Përsërit';
  @override
  String get todoRepeatNever => 'Kurrë';
  @override
  String get todoRepeatCustom => 'E personalizuar…';
  @override
  String get recurEvery => 'Çdo';
  @override
  String get recurUnitDays => 'Ditë';
  @override
  String get recurUnitWeeks => 'Javë';
  @override
  String get recurUnitMonths => 'Muaj';
  @override
  String get recurUnitYears => 'Vite';
  @override
  String get recurFromDueDate => 'Nga afati';
  @override
  String get recurFromCompletion => 'Nga përfundimi';

  @override
  String get settingsSectionDictionaries => 'Fjalorë';

  @override
  String get dictionariesIntro =>
      'Kuptimet kërkohen në fjalorë të ruajtur në këtë pajisje, nga një për '
      'çdo gjuhë. Një kërkim nuk shkon kurrë në internet.';

  @override
  String get dictionariesInstalled => 'Të instaluar';

  @override
  String get dictionariesDownload => 'Shkarko një fjalor';

  @override
  String get dictionariesSearchHint => 'Kërko një gjuhë';

  @override
  String get dictionariesNoneInstalled =>
      'Ende nuk është instaluar asnjë fjalor.';

  @override
  String get dictionariesUnavailable =>
      "Ende nuk ka fjalorë për t'u shkarkuar.";

  @override
  String get dictionariesNoMatch => 'Asnjë gjuhë nuk përputhet me kërkimin.';

  @override
  String get dictionariesAllInstalled =>
      'Të gjithë fjalorët e disponueshëm janë instaluar.';

  @override
  String dictionaryDefinitions(String language) => 'Përkufizime: $language';

  @override
  String dictionaryServes(String languages) => 'Për $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Të fshihet fjalori i $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Liron $size. Mund ta shkarkosh përsëri.';

  @override
  String get dictionaryUnpacking => 'Po çarkivohet…';

  @override
  String dictionaryIndexing(int percent) => 'Po ndërtohet indeksi… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Nuk mund të përdoret: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Fjalori i $language nuk u fshi dot: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Gjuha e një PDF-je';

  @override
  String get dictionaryPdfLanguageNote =>
      'Një PDF nuk thotë në çfarë gjuhe është: përdoret gjuha e parë e '
      'drejtshkrimit të bibliotekës derisa ta ndryshosh te paneli i '
      'kuptimeve. Zgjedhja ruhet për atë skedar.';

  @override
  String get dictionaryNotice =>
      'Fjalorët ruhen në dosjen e të dhënave të aplikacionit, jo në '
      'bibliotekë: nuk sinkronizohen dhe nuk janë shënime. Indeksi i një '
      'fjalori rindërtohet vetë nëse fshihet.';

  @override
  String get dictionaryLicense =>
      'Tekste nga Wiktionary, CC BY-SA 4.0 dhe GFDL, të nxjerra me '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Indeksi nuk u ndërtua dot: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Kuptimi';

  @override
  String get lookUpSelectWord =>
      'Zgjidhni një fjalë për të parë kuptimin e saj';

  @override
  String get lookUpCopy => 'Kopjo përkufizimin';

  @override
  String get lookUpAnnotate => 'Shënoje me përkufizimin';

  @override
  String get lookUpLanguageTitle => 'Kërko në';

  @override
  String get lookUpBack => 'Mbrapa te kërkimi i mëparshëm';

  @override
  String lookUpFromForm(String form) => 'Nga «$form»';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Nga «$form», $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => 'Formë e «$lemma» ($tags)';

  @override
  String lookUpFormOfPlain(String lemma) => 'Formë e «$lemma»';

  @override
  String get lookUpForms => 'Format';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Shkruhet edhe «$spelling»';

  @override
  String get lookUpDefinitionEnglish => 'Përkufizim në anglisht';

  @override
  String get lookUpDidYouMean => 'Mos e keni fjalën për';

  @override
  String get lookUpNearby => 'Hyrje të afërta';

  @override
  String lookUpNoDefinition(String language) => '$language · pa përkufizim';

  @override
  String lookUpNotFound(String language) =>
      'Fjalori: $language — nuk ka hyrje për këtë, as formë nga e cila të '
      'rrjedhë.';

  @override
  String lookUpNoPack(String language) =>
      'Në këtë pajisje nuk ka fjalor: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Shkarko $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'ose ndrysho gjuhën';

  @override
  String lookUpNoPackOffered(String language) =>
      'Fjalori: $language — ende nuk ofrohet për shkarkim.';

  @override
  String lookUpUnavailable(String language) =>
      'Fjalori: $language — nuk mund të përdoret.';

  @override
  String get lookUpOpenSettings => 'Hap fjalorët te Cilësimet';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'emër',
    'name': 'emër i përveçëm',
    'verb': 'folje',
    'adj': 'mbiemër',
    'adv': 'ndajfolje',
    'pron': 'përemër',
    'det': 'përcaktues',
    'prep': 'parafjalë',
    'postp': 'pasfjalë',
    'conj': 'lidhëz',
    'intj': 'pasthirrmë',
    'num': 'numëror',
    'article': 'nyje',
    'particle': 'pjesëz',
    'prefix': 'parashtesë',
    'suffix': 'prapashtesë',
    'phrase': 'frazë',
    'proverb': 'proverb',
    'abbrev': 'shkurtesë',
    'contraction': 'tkurrje',
    'masculine': 'mashkullore',
    'feminine': 'femërore',
    'neuter': 'asnjanëse',
    'common': 'gjini e përbashkët',
    'singular': 'njëjës',
    'plural': 'shumës',
    'dual': 'dual',
    'first-person': 'vetë e parë',
    'second-person': 'vetë e dytë',
    'third-person': 'vetë e tretë',
    'present': 'e tashme',
    'past': 'e shkuar',
    'future': 'e ardhme',
    'imperfect': 'e pakryer',
    'preterite': 'e kryer e thjeshtë',
    'participle': 'pjesore',
    'infinitive': 'paskajore',
    'gerund': 'përcjellore',
    'indicative': 'dëftore',
    'subjunctive': 'lidhore',
    'conditional': 'kushtore',
    'imperative': 'urdhërore',
    'comparative': 'krahasore',
    'superlative': 'sipërore',
    'diminutive': 'zvogëluese',
    'nominative': 'emërore',
    'accusative': 'kallëzore',
    'genitive': 'gjinore',
    'dative': 'dhanore',
    'definite': 'e shquar',
    'indefinite': 'e pashquar',
    'active': 'veprore',
    'passive': 'pësore',
    'alternative': 'formë alternative',
  };

  @override
  String get shortcutReaderSection => 'Leximi i librave dhe PDF-ve';

  @override
  String get diagramBuilderTitleFlowchart => 'Diagramë e re rrjedhe';
  @override
  String get diagramBuilderTitleSequence => 'Diagramë e re sekuence';
  @override
  String get diagramBuilderTitlePie => 'Grafik i ri qarkor';
  @override
  String get diagramBuilderTitleMindMap => 'Hartë mendore e re';
  @override
  String get diagramBuilderEditTitleMindMap => 'Redakto hartën mendore';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Hartë mendore. Tema: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Shto një temë nën këtë';
  @override
  String get diagramBuilderAddTopicBeside => 'Shto një temë pranë kësaj';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Ta fshish këtë temë?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Fshirja e saj fshin edhe temat nën të: $count.';
  @override
  String get diagramBuilderShapePlain => 'Pa kontur';
  @override
  String get diagramBuilderShapeCloud => 'Re';
  @override
  String get diagramBuilderShapeBang => 'Shpërthim';
  @override
  String get diagramBuilderTitleGantt => 'Diagramë e re Gantt';
  @override
  String get diagramBuilderEditTitleGantt => 'Redakto diagramën Gantt';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Diagramë Gantt. Detyra: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Shto një detyrë për të parë diagramën.';
  @override
  String get diagramBuilderAddTask => 'Detyrë';
  @override
  String get diagramBuilderAddTaskAfter => 'Shto një detyrë pas kësaj';
  @override
  String get diagramBuilderTaskStarts => 'Fillon';
  @override
  String get diagramBuilderTaskEnds => 'Mbaron';
  @override
  String get diagramBuilderTaskPrevious => 'Kur mbaron e mëparshmja';
  @override
  String get diagramBuilderTaskOnDate => 'Në një datë';
  @override
  String diagramBuilderTaskUntil(String name) => 'Deri kur fillon: $name';
  @override
  String get diagramBuilderTaskLasts => 'Zgjat';
  @override
  String get diagramBuilderTaskHours => 'Orë';
  @override
  String get diagramBuilderTaskMinutes => 'Minuta';
  @override
  String diagramBuilderTaskDateInvalid(String format) => 'Shkruaje si $format';
  @override
  String get diagramBuilderTaskProgress => 'Ecuria';
  @override
  String get diagramBuilderTaskPlanned => 'E planifikuar';
  @override
  String get diagramBuilderTaskActive => 'Në vazhdim';
  @override
  String get diagramBuilderTaskDone => 'E kryer';
  @override
  String get diagramBuilderTaskCritical => 'Kritike';
  @override
  String get diagramBuilderTaskMilestone => 'Pikë kyçe';
  @override
  String get diagramBuilderDaysOff => 'Ditë pushimi';
  @override
  String get diagramBuilderDayOff => 'Datë';
  @override
  String get diagramBuilderAxisFormat => 'Datat në bosht';
  @override
  String get diagramBuilderTitleTimeline => 'Vijë kohore e re';
  @override
  String get diagramBuilderEditTitleTimeline => 'Redakto vijën kohore';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Vijë kohore. Periudha: $periods. Ngjarje: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Shto një periudhë për të parë vijën kohore.';
  @override
  String get diagramBuilderAddPeriod => 'Periudhë';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Ta fshish këtë periudhë?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Fshirja e saj fshin edhe ngjarjet e saj: $count.';
  @override
  String get diagramBuilderTitleState => 'Diagramë e re gjendjesh';
  @override
  String get diagramBuilderEditTitleState => 'Redakto diagramën e gjendjeve';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Diagramë gjendjesh. Gjendje: $states. Shigjeta: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Shto një gjendje për të parë diagramën.';
  @override
  String diagramBuilderStatesTab(int count) => 'Gjendje $count';
  @override
  String get diagramBuilderAddState => 'Gjendje';
  @override
  String get diagramBuilderAddStateAfter => 'Shto një gjendje pas kësaj';
  @override
  String get diagramBuilderAddStateBeside => 'Shto një gjendje pranë kësaj';
  @override
  String get diagramBuilderShapeStart => 'Fillimi';
  @override
  String get diagramBuilderShapeEnd => 'Fundi';
  @override
  String get diagramBuilderShapeFork => 'Ndarje ose bashkim';
  @override
  String get diagramBuilderNoStates => 'Ende pa gjendje. Shto një më poshtë.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Ende pa shigjeta. Lidh dy gjendje me Shigjetë.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Ta fshish këtë gjendje?';
  @override
  String diagramBuilderGroupStates(int count) => 'Gjendje në grup: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Ende pa grupe. Një grup është një gjendje që përmban të tjera.';
  @override
  String diagramBuilderNoteOn(String name) => 'Shënim për: $name';
  @override
  String get diagramBuilderClose => 'Mbyll';
  @override
  String get diagramBuilderInsert => 'Fut';
  @override
  String get diagramBuilderDiscardTitle => 'Ta heqësh këtë diagramë?';
  @override
  String get diagramBuilderDiscardBody =>
      'Ajo që ke bërë këtu nuk është ende në shënim.';
  @override
  String get diagramBuilderDiscard => 'Hiq';
  @override
  String get diagramBuilderKeepEditing => 'Vazhdo redaktimin';
  @override
  String get diagramBuilderPreviewCaption =>
      'Vizatuar nga Niman, ashtu siç do të shfaqet në shënim';
  @override
  String get diagramBuilderMermaidText => 'Teksti Mermaid';
  @override
  String get diagramBuilderFit => 'Përshtat në pamje';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Diagramë rrjedhe. Hapa: $steps. Shigjeta: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Diagramë sekuence. Pjesëmarrës: $participants. Mesazhe dhe shënime: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Grafik qarkor. Fetë: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Shto një hap për të parë diagramën e rrjedhës.';
  @override
  String get diagramBuilderEmptySequence =>
      'Shto një pjesëmarrës për të parë diagramën.';
  @override
  String get diagramBuilderEmptyPie =>
      'Shto një fetë me vlerë mbi zero për të parë grafikun.';
  @override
  String get diagramBuilderCannotDraw => 'Kjo nuk mund të vizatohet ende.';
  @override
  String get diagramBuilderMore => 'Më shumë veprime';
  @override
  String get diagramBuilderDragHandle => 'Zvarrit për të ndryshuar renditjen';
  @override
  String get diagramBuilderLabel => 'Etiketa';
  @override
  String get diagramBuilderText => 'Teksti';
  @override
  String get diagramBuilderFrom => 'Nga';
  @override
  String get diagramBuilderTo => 'Te';
  @override
  String get diagramBuilderTitle => 'Titulli';
  @override
  String get diagramBuilderShowValues => 'Shfaq vlerat';
  @override
  String get diagramBuilderSlices => 'Fetë';
  @override
  String diagramBuilderTotal(String total) => '$total gjithsej';
  @override
  String get diagramBuilderAddSlice => 'Fetë';
  @override
  String get diagramBuilderValue => 'Vlera';
  @override
  String get diagramBuilderValueDown => 'Ul vlerën';
  @override
  String get diagramBuilderValueUp => 'Rrit vlerën';
  @override
  String get diagramBuilderValueInvalid => 'Fut një numër mbi zero';
  @override
  String get diagramBuilderDirection => 'Drejtimi';
  @override
  String get diagramBuilderDirectionDown => 'Poshtë';
  @override
  String get diagramBuilderDirectionRight => 'Djathtas';
  @override
  String get diagramBuilderDirectionUp => 'Lart';
  @override
  String get diagramBuilderDirectionLeft => 'Majtas';
  @override
  String diagramBuilderStepsTab(int count) => 'Hapa $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Shigjeta $count';
  @override
  String get diagramBuilderAddStep => 'Hap';
  @override
  String get diagramBuilderAddChoice => 'Zgjedhje';
  @override
  String get diagramBuilderAddArrow => 'Shigjetë';
  @override
  String get diagramBuilderShape => 'Forma';
  @override
  String get diagramBuilderShapeBox => 'Kuti';
  @override
  String get diagramBuilderShapeRounded => 'Kuti e rrumbullakët';
  @override
  String get diagramBuilderShapePill => 'Kapsulë';
  @override
  String get diagramBuilderShapeChoice => 'Zgjedhje';
  @override
  String get diagramBuilderShapeCircle => 'Rreth';
  @override
  String get diagramBuilderNoSteps => 'Ende pa hapa. Shto një më poshtë.';
  @override
  String get diagramBuilderNoArrows =>
      'Ende pa shigjeta. Lidh dy hapa me Shigjetë.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Ta fshish këtë hap?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Fshirja e tij fshin edhe shigjetat që e prekin: $arrows.';
  @override
  String get diagramBuilderEdit => 'Redakto';
  @override
  String get diagramBuilderNewArrow => 'Shigjetë e re';
  @override
  String get diagramBuilderEditArrow => 'Redakto shigjetën';
  @override
  String get diagramBuilderSwap => 'Ndërro Nga dhe Te';
  @override
  String get diagramBuilderLine => 'Vija';
  @override
  String get diagramBuilderLineSolid => 'E plotë';
  @override
  String get diagramBuilderLineDotted => 'Me pika';
  @override
  String get diagramBuilderLineThick => 'E trashë';
  @override
  String get diagramBuilderLineHidden => 'E fshehur';
  @override
  String get diagramBuilderEnds => 'Skajet';
  @override
  String get diagramBuilderEndsArrow => 'Shigjetë';
  @override
  String get diagramBuilderEndsBoth => 'Në të dy drejtimet';
  @override
  String get diagramBuilderEndsNone => 'Asnjë';
  @override
  String get diagramBuilderEndsCircle => 'Rreth';
  @override
  String get diagramBuilderEndsCross => 'Kryq';
  @override
  String get diagramBuilderArrowAdd => 'Shto shigjetën';
  @override
  String get diagramBuilderArrowSave => 'Ruaj';
  @override
  String get diagramBuilderAddAfter => 'Shto një hap pas këtij';
  @override
  String get diagramBuilderAddBeside => 'Shto një hap pranë këtij';

  @override
  String get diagramBuilderDrawingTab => 'Vizatimi';

  @override
  String get diagramBuilderListTab => 'Lista';

  @override
  String get diagramBuilderDragToConnect => 'Zvarrit për të lidhur';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Shto një pjesëmarrës pas këtij';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Rreth i dyfishtë';
  @override
  String get diagramBuilderShapeSubroutine => 'Nënproces';
  @override
  String get diagramBuilderShapeDatabase => 'Bazë të dhënash';
  @override
  String get diagramBuilderShapeHexagon => 'Gjashtëkëndësh';
  @override
  String get diagramBuilderShapeFlag => 'Flamur';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Paralelogram i pjerrët djathtas';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Paralelogram i pjerrët majtas';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapez';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Trapez i përmbysur';
  @override
  String get diagramBuilderColour => 'Ngjyra';
  @override
  String get diagramBuilderColourNone => 'Asnjë';
  @override
  String get diagramBuilderColourGrey => 'Gri';
  @override
  String get diagramBuilderColourRed => 'E kuqe';
  @override
  String get diagramBuilderColourOrange => 'Portokalli';
  @override
  String get diagramBuilderColourYellow => 'E verdhë';
  @override
  String get diagramBuilderColourGreen => 'E gjelbër';
  @override
  String get diagramBuilderColourTeal => 'Bruz';
  @override
  String get diagramBuilderColourBlue => 'Blu';
  @override
  String get diagramBuilderColourPurple => 'Vjollcë';
  @override
  String get diagramBuilderColourOther => 'Tjetër…';
  @override
  String get diagramBuilderColourCustom => 'E personalizuar';
  @override
  String diagramBuilderColourClass(String name) => 'Klasa: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grupe $count';
  @override
  String get diagramBuilderGroup => 'Grup';
  @override
  String get diagramBuilderGroupNone => 'Pa grup';
  @override
  String get diagramBuilderGroupNew => 'Grup i ri';
  @override
  String diagramBuilderGroupSteps(int count) => 'Hapa në grup: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Ende pa grupe. Një grup është një kornizë me titull rreth disa hapave.';
  @override
  String get diagramBuilderDirectionAsChart => 'Njësoj si diagrama';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Ta heqësh këtë grup?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Përmbajtja e tij mbetet. Hiqen edhe shigjetat që e prekin grupin: '
      '$arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Të fshihen disa shigjeta?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Një shigjetë nuk mund të prekë një grup bosh, as të lidhë një grup me '
      'atë që ka brenda. Shigjeta për t’u fshirë: $arrows.';
  @override
  String get diagramBuilderKept => 'Ruajtur siç është shkruar';
  @override
  String diagramBuilderKeptAfter(String name) => 'Pas: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Në fillim';
  @override
  String get diagramBuilderBlock => 'Bllok';
  @override
  String get diagramBuilderBlockAlt => 'Alternativa';
  @override
  String get diagramBuilderBlockOpt => 'Opsionale';
  @override
  String get diagramBuilderBlockLoop => 'Cikël';
  @override
  String get diagramBuilderBlockPar => 'Paralelisht';
  @override
  String get diagramBuilderBlockCritical => 'Kritike';
  @override
  String get diagramBuilderBlockBreak => 'Ndërprerje';
  @override
  String get diagramBuilderBlockRect => 'Sfond me ngjyrë';
  @override
  String get diagramBuilderBlockSection => 'Seksion';
  @override
  String get diagramBuilderBlockAddSection => 'Shto një seksion';
  @override
  String diagramBuilderBlockEnd(String block) => 'Fundi i bllokut: $block';
  @override
  String get diagramBuilderBlockWrap => 'Vendos në një bllok';
  @override
  String get diagramBuilderActivationStart => 'Bëhet aktiv';
  @override
  String get diagramBuilderActivationEnd => 'Nuk është më aktiv';
  @override
  String get diagramBuilderActivity => 'Aktiviteti';
  @override
  String get diagramBuilderActivityNone => 'Pa ndryshim';
  @override
  String get diagramBuilderActivityReceiver => 'Marrësi bëhet aktiv';
  @override
  String get diagramBuilderActivitySender => 'Dërguesi nuk është më aktiv';
  @override
  String get diagramBuilderActivityStray =>
      'Nuk ishte aktiv këtu, prandaj aplikacionet e tjera Mermaid e refuzojnë '
      'këtë diagramë.';
  @override
  String get diagramBuilderNumbering => 'Numrat e mesazheve';
  @override
  String get diagramBuilderNumberingOn => 'Të shfaqur që këtu';
  @override
  String get diagramBuilderNumberingOff => 'Të fshehur që këtu';
  @override
  String get diagramBuilderNumberingStart => 'Numri i parë';
  @override
  String get diagramBuilderNumberingStep => 'Rritja';
  @override
  String get diagramBuilderBox => 'Kornizë';
  @override
  String get diagramBuilderBoxNone => 'Pa kornizë';
  @override
  String get diagramBuilderBoxNew => 'Kornizë e re';
  @override
  String get diagramBuilderParticipants => 'Kush merr pjesë';
  @override
  String get diagramBuilderParticipant => 'Pjesëmarrës';
  @override
  String get diagramBuilderActor => 'Aktor';
  @override
  String get diagramBuilderName => 'Emri';
  @override
  String get diagramBuilderMoveLeft => 'Lëviz majtas';
  @override
  String get diagramBuilderMoveRight => 'Lëviz djathtas';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Ta heqësh këtë pjesëmarrës?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Heqja e tij heq edhe mesazhet dhe shënimet që e përmendin: $count.';
  @override
  String get diagramBuilderRemove => 'Hiq';
  @override
  String get diagramBuilderMessages => 'Mesazhet, me radhë';
  @override
  String get diagramBuilderNoMessages => 'Ende pa mesazhe.';
  @override
  String get diagramBuilderAddMessage => 'Mesazh';
  @override
  String get diagramBuilderAddNote => 'Shënim';
  @override
  String get diagramBuilderReply => 'Përgjigje';
  @override
  String get diagramBuilderMessageKind => 'Stili i shigjetës';
  @override
  String get diagramBuilderMsgRequest => 'Kërkesë';
  @override
  String get diagramBuilderMsgLine => 'Vijë';
  @override
  String get diagramBuilderMsgDashedLine => 'Vijë e ndërprerë';
  @override
  String get diagramBuilderMsgCross => 'Kryq';
  @override
  String get diagramBuilderMsgDashedCross => 'Kryq i ndërprerë';
  @override
  String get diagramBuilderMsgAsync => 'Asinkron';
  @override
  String get diagramBuilderMsgDashedAsync => 'Asinkron i ndërprerë';
  @override
  String get diagramBuilderNotePlacement => 'Ku';
  @override
  String get diagramBuilderNoteLeft => 'Në të majtë të';
  @override
  String get diagramBuilderNoteRight => 'Në të djathtë të';
  @override
  String get diagramBuilderNoteOver => 'Mbi';
  @override
  String get diagramBuilderNoteAcross => 'Përtej deri te';
  @override
  String get diagramBuilderNoteAcrossNone => 'Vetëm një';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Redakto diagramën e rrjedhës';
  @override
  String get diagramBuilderEditTitleSequence => 'Redakto diagramën e sekuencës';
  @override
  String get diagramBuilderEditTitlePie => 'Redakto grafikun qarkor';
  @override
  String get diagramBuilderSave => 'Ruaj';
  @override
  String get diagramEdit => 'Redakto diagramën';
  @override
  String get diagramEditAsText => 'Redakto si tekst';
  @override
  String get diagramSaveImage => 'Ruaje si imazh';
  @override
  String get diagramRefusedTitle => 'Kjo diagramë nuk mund të redaktohet këtu';
  @override
  String diagramRefusedLine(int line, String reason) =>
      'Rreshti $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      "Kjo diagramë ka shumë rreshta për t'u redaktuar rehat këtu. Redakto si "
      'tekst.';
  @override
  String get diagramRefusedNested =>
      'Kjo diagramë ndodhet brenda një citimi ose liste, ku redaktuesi vizual '
      'nuk mund ta arrijë. Redakto si tekst.';
  @override
  String get diagramChangedTitle => 'Diagrama ka ndryshuar';
  @override
  String get diagramChangedBody =>
      'Diagrama në shënim nuk është ajo që ke hapur: ka ndryshuar ndërkohë. '
      'Ruajtja do ta mbishkruante atë ndryshim.';
  @override
  String get diagramChangedAddBelow => 'Shto më poshtë si diagramë të re';
  @override
  String get diagramIssueComment =>
      'Ka një koment (një rresht që fillon me %%).';
  @override
  String get diagramIssueDirective => 'Ka një direktivë %%{ }%%.';
  @override
  String get diagramIssueFrontMatter => 'Ka një bllok front matter (---).';
  @override
  String get diagramIssueStyling =>
      'Ka një rresht stili që redaktuesi vizual nuk mund ta lidhë me atë që '
      'stilizon (class ose linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Ka një subgraph që redaktuesi vizual nuk mund ta ruajë: një me emër '
      'tashmë të përdorur, një bosh me një shigjetë drejt tij ose një drejtim '
      'jashtë çdo subgraph.';
  @override
  String get diagramIssueBlock =>
      'Ka një else, and, option ose end që nuk përputhet me bllokun e vet.';
  @override
  String get diagramIssueGroup =>
      'Ka një box që është bosh ose që përmban më shumë se pjesëmarrës krah '
      'për krah.';
  @override
  String get diagramIssueLifeline =>
      'Një pjesëmarrës krijohet ose shkatërrohet gjatë rrugës (create ose '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Ka tekst aksesueshmërie që redaktuesi vizual nuk e ruan.';
  @override
  String get diagramIssueEdge =>
      'Një shigjetë është shkruar në një stil që redaktuesi vizual nuk e '
      'ofron.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Diçka është përcaktuar dy herë, në dy mënyra të ndryshme.';
  @override
  String get diagramIssueMessageArrow =>
      'Një mesazh përdor një shigjetë që redaktuesi vizual nuk e ofron.';
  @override
  String get diagramIssueNotePlacement =>
      'Një shënim është vendosur te pjesëmarrësit në një mënyrë që redaktuesi '
      'vizual nuk e ofron.';
  @override
  String get diagramIssueIdentifier => 'Një id nuk mund të ruhet siç është.';
  @override
  String get diagramIssueValue =>
      'Një fetë ka një vlerë që nuk është mbi zero.';
  @override
  String get diagramIssueUnknownStatement =>
      'Redaktuesi vizual nuk e njeh këtë deklaratë.';
  @override
  String get diagramIssueSyntaxError =>
      'Mermaid nuk mund ta lexojë këtë rresht.';
  @override
  String get diagramIssueWrongKind => 'Nuk ka formular për këtë lloj diagrame.';
  @override
  String get diagramIssueNotEquivalent =>
      'Redaktuesi vizual nuk mundi ta shkruante diagramën përsëri saktësisht '
      'siç është vizatuar.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Kërkon kursorin në një grafik qarkor, një diagramë rrjedhe ose një '
      'diagramë sekuence';
  @override
  String get commandNeedReadsAloud =>
      'Kërkon një pajisje që mund të lexojë me zë';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Faqja $page nga $pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Faqet $first–$last nga $pages · $percent%';
  @override
  String get comicLookTitle => 'Pamja e komikseve';
  @override
  String get comicMoreTooltip => 'Më shumë për këtë komik';
  @override
  String get comicProgressHint =>
      'Prekni ose tërhiqni për të shkuar te një faqe';
  @override
  String get comicAppliesTo => 'Vlen për';
  @override
  String get comicScopeThis => 'Këtë komik';
  @override
  String get comicScopeLibrary => 'Të gjithë komiksat e kësaj biblioteke';
  @override
  String get comicScopeDevice => 'Të gjithë komiksat e hapur nga jashtë';
  @override
  String comicScopeThisHint(String name) =>
      '$name: këto zgjedhje vlejnë vetëm këtu.';
  @override
  String get comicScopeLibraryHint =>
      'Pika e nisjes e çdo komiku të kësaj biblioteke.';
  @override
  String get comicScopeDeviceHint =>
      'Pika e nisjes e çdo komiku të hapur jashtë një biblioteke, në këtë '
      'pajisje.';
  @override
  String get comicModeTitle => 'Leximi';
  @override
  String get comicModePages => 'Një faqe në herë';
  @override
  String get comicModeStream => 'Rrjedhë e vazhdueshme';
  @override
  String get comicWidthTitle => 'Gjerësia e faqeve';
  @override
  String get comicWidthAutomatic => 'Automatike';
  @override
  String get comicWidthCustom => 'E përshtatur';
  @override
  String get comicWidthWindow => 'E gjithë dritarja';
  @override
  String get comicWidthHint =>
      'Në një ekran më të ngushtë, faqet e mbushin atë.';
  @override
  String get comicAxisTitle => 'Faqet kthehen';
  @override
  String get comicAxisHorizontal => 'Horizontalisht';
  @override
  String get comicAxisVertical => 'Vertikalisht';
  @override
  String get comicDirectionTitle => 'Drejtimi';
  @override
  String get comicDirectionLtr => 'Nga e majta në të djathtë';
  @override
  String get comicDirectionRtl => 'Nga e djathta në të majtë';
  @override
  String get comicSpreadsTitle => 'Dy faqe krah për krah';
  @override
  String get comicSpreadsNever => 'Kurrë';
  @override
  String get comicSpreadsWide => 'Në ekran të gjerë';
  @override
  String get comicSpreadsAlways => 'Gjithmonë';
  @override
  String get comicCoverAloneTitle => 'Kopertina vetëm';
  @override
  String get comicCoverAloneHint =>
      'I zhvendos çiftet me një faqe, nëse faqet e dyfishta nuk përputhen.';
  @override
  String get comicRecognisedManga => 'Njohur si manga nga ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Njohur si webtoon';
  @override
  String get comicRecognisedStrips => 'Faqet e tij janë shirita të gjatë';
  @override
  String get comicUseLibraryLook => 'Përdor pamjen e bibliotekës';
  @override
  String get comicUseDeviceLook =>
      'Përdor pamjen e komiksave të hapur nga jashtë';
  @override
  String get comicLookSubtitle => 'Faqe ose rrjedhë, drejtimi, tema';
  @override
  String comicPageLabel(int page) => 'Faqja $page';
  @override
  String get comicCopyAreaLink => 'Kopjo lidhjen për këtë zonë';
  @override
  String get annotationPictureHint =>
      'Imazhi shkon në shënim, i ruajtur në tresën e '
      'bashkëngjitjeve, me lidhjen që kthen këtu.';
  @override
  String get annotationPictureFailed =>
      'Për këtë shënim nuk u krijua dot imazh.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Katalogët';
  @override
  String get shelfYourLibrary => 'biblioteka juaj';
  @override
  String get featureOffCatalogs =>
      'Çaktivizuar: vetëm librat e vetë bibliotekës';
  @override
  String get shelfAddCatalog => 'Shto katalog';
  @override
  String get shelfNoCatalogs =>
      'Ende pa katalogë. Shto një për të shfletuar librat e tij.';
  @override
  String get catalogEdit => 'Ndrysho';
  @override
  String get catalogEditTitle => 'Ndrysho katalogun';
  @override
  String get catalogRemove => 'Hiq';
  @override
  String catalogRemoveTitle(String name) => 'Të hiqet «$name»?';
  @override
  String get catalogRemoveBody =>
      'Katalogu hiqet nga biblioteka në çdo pajisje, dhe fjalëkalimi i tij '
      'nga kjo. Librat e shkarkuar tashmë mbeten.';
  @override
  String get catalogAddressLabel => 'Adresa e katalogut';
  @override
  String get catalogName => 'Emri';
  @override
  String get catalogPasswordNote =>
      'Fjalëkalimi mbetet në këtë pajisje, në hapësirën e sigurt të sistemit. '
      'Emri, adresa dhe përdoruesi i katalogut udhëtojnë me bibliotekën: '
      'pajisjet e tjera kërkojnë vetëm fjalëkalimin.';
  @override
  String get catalogTry => 'Provo';
  @override
  String get catalogAdd => 'Shto';
  @override
  String get catalogPlainWarning =>
      'Adresa është http://: fjalëkalimi dhe librat udhëtojnë pa enkriptim. '
      'Kjo është në rregull në një rrjet shtëpie ose me VPN.';
  @override
  String catalogFound(String title) => 'Katalog OPDS «$title».';
  @override
  String catalogFoundAccount(String title) =>
      'Katalog OPDS «$title». Kërkon përdorues dhe fjalëkalim.';
  @override
  String get catalogNeedsCredentials =>
      'Katalogu kërkon përdorues dhe fjalëkalim.';
  @override
  String get catalogCredentialsRefused =>
      'Katalogu nuk e pranoi këtë përdorues dhe fjalëkalim.';
  @override
  String get catalogNotOpds =>
      'Kjo adresë përgjigjet, por jo me një katalog OPDS.';
  @override
  String get catalogNotFound => 'Në këtë adresë nuk ka asgjë.';
  @override
  String get catalogUnreachable => 'Katalogu nuk arrihet.';
  @override
  String get catalogAddressEmpty => 'Shkruaj adresën e katalogut.';
  @override
  String get catalogAddressScheme =>
      'Adresa duhet të fillojë me http:// ose https://.';
  @override
  String get catalogAddressCredentials =>
      'Mos vendos përdoruesin dhe fjalëkalimin në adresë: kanë fushat e tyre.';
  @override
  String get catalogAddressInvalid => 'Kjo nuk është adresë uebi.';
  @override
  String catalogPasswordTitle(String name) => 'Fjalëkalimi për «$name»';
  @override
  String catalogPasswordPrompt(String user) =>
      'Kjo pajisje nuk ka ende fjalëkalim për $user. Do të mbetet këtu, në '
      'hapësirën e sigurt të sistemit.';
  @override
  String get catalogEnterPassword => 'Fut fjalëkalimin';
  @override
  String get catalogBack => 'Mbrapa';
  @override
  String get catalogSearchHint => 'Kërko në katalog';
  @override
  String get catalogEmpty => 'Këtu nuk ka asgjë.';
  @override
  String get catalogMoreFailed => 'Faqja tjetër nuk u ngarkua.';
  @override
  String get catalogStateDrm => 'E mbrojtur me DRM: Niman nuk mund ta hapë';
  @override
  String get catalogStateNoFormat => 'Asnjë format që Niman mund ta hapë';
  @override
  String catalogDownloading(String percent) => 'Po shkarkohet $percent%';
  @override
  String get catalogDownloadingUnknown => 'Po shkarkohet…';
  @override
  String get catalogFormats => 'Formati';
  @override
  String get catalogFormatNoOpen => 'nuk hapet në Niman';
  @override
  String catalogFromCatalog(String name) => 'Nga katalogu $name';
  @override
  String get catalogDownloadIntoLibrary => 'Shkarko në bibliotekë';
  @override
  String get tabShelf => 'Libra';
  @override
  String get shelfInLibrary => 'Në bibliotekë';
  @override
  String shelfFromCatalog(String name) => 'nga $name';
  @override
  String get shelfFromACatalog => 'nga një katalog';
  @override
  String get shelfReading => 'Duke lexuar';
  @override
  String get shelfAll => 'Të gjitha';
  @override
  String get shelfFound => 'Të gjetura';
  @override
  String get shelfUnread => 'Të palexuara';
  @override
  String get shelfRead => 'Të lexuara';
  @override
  String get shelfComics => 'Komiksa';
  @override
  String get shelfKind => 'Formati';
  @override
  String get shelfState => 'Gjendja e leximit';
  @override
  String get shelfRating => 'Vlerësimi';
  @override
  String get shelfRatingAny => 'Çdo vlerësim';
  @override
  String get shelfRated => 'Të vlerësuara';
  @override
  String get shelfUnrated => 'Pa vlerësim';
  @override
  String shelfStarsAtLeast(int stars) => '$stars yje ose më shumë';
  @override
  String shelfStars(int stars) => '$stars nga 5 yje';

  @override
  String shelfChapters(int count) => '$count kap.';
  @override
  String get shelfWithReview => 'Me recension';
  @override
  String get shelfWithHighlights => 'Me theksime';
  @override
  String get shelfOrigin => 'Burimi';
  @override
  String get shelfOriginAny => 'Çdo burim';
  @override
  String get shelfInFolderOnly => 'Vetëm në dosje';
  @override
  String get shelfAuthor => 'Autori';
  @override
  String get shelfAuthorAny => 'Çdo autor';
  @override
  String get shelfSeries => 'Seria';
  @override
  String get shelfSeriesAny => 'Çdo seri';
  @override
  String get shelfFindName => 'Gjej një emër';
  @override
  String get shelfYourRating => 'Vlerësimi juaj';
  @override
  String get shelfRatingHint => 'Prekni sërish yllin e zgjedhur për ta hequr';
  @override
  String get shelfReview => 'Recensioni';
  @override
  String get shelfReviewHint => 'Si ju duk?';
  @override
  String get shelfReviewWhere =>
      'Ruhet në krye të shënimit me anotimet e librit';
  @override
  String shelfReadOn(String date) => 'Lexuar më $date';
  @override
  String get shelfMarkRead => 'Shëno si të lexuar';
  @override
  String get shelfMarkUnread => 'Shëno si të palexuar';
  @override
  String get shelfReadAgain => 'Lexo sërish nga fillimi';
  @override
  String get shelfBookDetails => 'Rreth librit';
  @override
  String get shelfVerdictFailed => 'Shënimi i librit nuk mund të shkruhej';
  @override
  String get shelfSaveCopy => 'Ruaj një kopje…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Dështoi për $failed nga $total libra';
  @override
  String get shelfTrashOff =>
      'Koshi është çaktivizuar: një libër i fshirë këtu nuk do të mund të '
      'kthehej';
  @override
  String get shelfOpenPlace => 'Hap vendin';
  @override
  String get shelfSearch => 'Kërko te librat';
  @override
  String get shelfSearchHint => 'Titulli ose autori';
  @override
  String get shelfSort => 'Rendit sipas';
  @override
  String get shelfSortLastRead => 'Leximi i fundit';
  @override
  String get shelfSortUnread => 'Të palexuarat së pari';
  @override
  String get shelfSortTitle => 'Titulli';
  @override
  String get shelfSortAdded => 'Data e shtimit';
  @override
  String get shelfSortChapters => 'Kapitujt';
  @override
  String get shelfFilters => 'Filtrat';
  @override
  String get shelfClearFilters => 'Pastro filtrat';
  @override
  String get shelfNoBooks =>
      'Ende pa libra. EPUB-et, PDF-të dhe komiksat e bibliotekës shfaqen '
      'këtu.';
  @override
  String get shelfNoMatch => 'Asnjë libër nuk përputhet me këta filtra.';
  @override
  String get shelfLoadFailed => 'Librat nuk u lexuan dot.';
  @override
  String get catalogStorageFull => 'Në pajisje nuk ka më vend.';
  @override
  String get catalogStorageFailed =>
      'Në dosjen e bibliotekës nuk mund të shkruhet.';
  @override
  String get catalogDownloadNotBook => 'Katalogu nuk dërgoi një libër.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '«$title» nuk u shkarkua. $reason';
  @override
  String get booksFolderDefault => 'Libra';
  @override
  String get unknownAuthorFolder => 'Autor i panjohur';
  @override
  String get catalogDownloadFolderTitle => 'Dosja e shkarkimeve';
  @override
  String get catalogDownloadFolderHint =>
      'Librat vendosen këtu, një dosje për çdo autor.';
  @override
  String get catalogReadOnline => 'Lexo në linjë';
  @override
  String get catalogPageNotPicture => 'Katalogu nuk dërgoi një imazh.';
  @override
  String get catalogPagesNotListed =>
      'Katalogu nuk dërgoi listën e faqeve të këtij komiku.';
  @override
  String get catalogPublicTitle => 'Katalogë publikë';
  @override
  String get catalogPublicAdded => 'U shtua';
  @override
  String get catalogPublicGutenberg =>
      'Libra falas në domenin publik, në shumë gjuhë';
  @override
  String get catalogPublicTextos => 'Klasikë falas të letërsisë, në spanjisht';
  @override
  String get catalogPublicWolneLektury =>
      'Letërsi polake falas dhe lektura shkollore';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Formati';
  @override
  String get convertHow => 'Si';
  @override
  String get convertWhere => 'Ku';
  @override
  String get convertHowBooks => 'Si, për librat';
  @override
  String get convertHowFile => 'Një skedar për çdo shënim';
  @override
  String get convertHowFileDetail => 'Nëndosjet mbeten siç janë';
  @override
  String get convertHowBook => 'Një libër';
  @override
  String get convertHowBookDetail => 'Çdo shënim është një kapitull';
  @override
  String get convertHowZip => 'Gjithçka në një zip';
  @override
  String get convertHowZipDetail => 'Një skedar për ta dërguar';
  @override
  String get convertHowOnePdf => 'Një PDF i vetëm';
  @override
  String get convertHowOnePdfDetail =>
      'Çdo shënim në një faqe të re, së pari përmbajtja';
  @override
  String get convertReasonPdfTooLarge =>
      'Shënimet janë shumë të mëdha për një PDF të vetëm. Bëni një zip.';
  @override
  String get convertPerChapterBooks => 'Një dosje për çdo libër';
  @override
  String get convertWhereOutsideFiles =>
      'Në një dosje të re, në një vend që zgjidhni';
  @override
  String get convertWhereOutsideMixed =>
      'Vetëm skedarët e shënimeve; librat dhe faqet bëhen shënime të '
      'bibliotekës';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Në $folder · trokitni për ta ndryshuar';
  @override
  String get convertWhereBeside => 'Pranë origjinaleve';
  @override
  String get convertWhereBesideDetail => 'Çdo rezultat pranë skedarit të vet';
  @override
  String convertLeftOut(String names) =>
      'Asgjë për të shndërruar, lënë jashtë: $names';
  @override
  String convertKindNotes(int n) => 'Shënime: $n';
  @override
  String convertKindBooks(int n) => 'Libra: $n';
  @override
  String convertKindPages(int n) => 'Faqe uebi: $n';
  @override
  String get convertOriginalsStay => 'Origjinalet mbeten aty ku janë.';
  @override
  String get convertCounting => 'Po numërohen shënimet…';
  @override
  String get convertNoNotes => 'Këtu nuk ka asnjë shënim për të shndërruar.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Skedari nuk mund të lexohej.';
  @override
  String get convertReasonPrint => 'Faqja nuk mund të printohej.';
  @override
  String get convertReasonOther => 'Diçka shkoi keq me këtë skedar.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Ndalo';
  @override
  String get convertStopping => 'Po ndalet…';
  @override
  String get convertPaused => 'Në pauzë ndërsa aplikacioni është në sfond';
  @override
  String get convertPreparing => 'Po përgatitet…';
  @override
  String get convertBusy => 'Një shndërrim tjetër është tashmë në ecuri.';
  @override
  String get convertReportDone => 'Shndërrimi u krye';
  @override
  String get convertReportProblems => 'Disa skedarë nuk u shndërruan';
  @override
  String get convertReportStopped => 'Shndërrimi u ndal';
  @override
  String get convertReportNone => 'Asgjë nuk u shndërrua';
  @override
  String convertReportConverted(int n) => 'Të shndërruara: $n';
  @override
  String convertReportIn(String place) => 'Në $place';
  @override
  String convertReportFailed(int n) => 'Të pashndërruara: $n';
  @override
  String convertReportNotReached(int n) => 'Të paarritura: $n';
  @override
  String get convertReportDiskFull =>
      'Disku është plot, ndaj pjesa tjetër nuk u shndërrua.';
  @override
  String get convertReportNoEngine =>
      'Printeri PDF nuk ekziston më, ndaj pjesa tjetër nuk u shndërrua.';
  @override
  String get convertClose => 'Mbyll';
  @override
  String get convertNeedsLibrary =>
      'Hapni një bibliotekë për të shndërruar skedarë.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Shndërrimi dështoi: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Shndërro…';
  @override
  String get convertLibraryCommand => 'Shndërro bibliotekën…';
  @override
  String get convertBookCommand => 'Shndërro një libër…';
  @override
  String get convertPageCommand => 'Shndërro një faqe uebi…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Bashkëngjitjet';
  @override
  String get attachmentsManage => 'Menaxho bashkëngjitjet';
  @override
  String get attachmentsManageSubtitle =>
      'Të gjithë skedarët e bibliotekës, me madhësinë dhe shënimet që i '
      'përdorin';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count skedar, $size' : '$count skedarë, $size';
  @override
  String get attachmentsNone => 'Ende pa bashkëngjitje';
  @override
  String get attachmentsImages => 'Imazhe';
  @override
  String get attachmentsAudio => 'Audio';
  @override
  String get attachmentsDocuments => 'Dokumente';
  @override
  String get attachmentsOther => 'Të tjera';
  @override
  String get attachmentsUnused => 'Të papërdorur';
  @override
  String get attachmentsDuplicates => 'Dublikatë';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Përdoret në $notes shënim' : 'Përdoret në $notes shënime';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes shënim' : '$notes shënime';
  @override
  String get attachmentNotUsed => 'Nuk përdoret';
  @override
  String attachmentsUnusedSummary(int count, String size) => count == 1
      ? '$count skedar i papërdorur, $size'
      : '$count skedarë të papërdorur, $size';
  @override
  String get attachmentsUnusedNone => 'Të gjithë skedarët përdoren';
  @override
  String get attachmentsUnusedWait =>
      'Biblioteka ende po lexohet. Skedarët e papërdorur shfaqen kur të '
      'mbarojë.';
  @override
  String get attachmentsUnusedBooks =>
      'Librat, PDF-të dhe komiksat nuk shfaqen kurrë këtu.';
  @override
  String get attachmentNoUse => 'Nuk u gjet asnjë përdorim';
  @override
  String get attachmentsCheckFirst => 'Kontrolloji më parë';
  @override
  String get attachmentsCheckFirstHint =>
      'Asnjë lidhje nuk të sjell këtu, por një shënim e ka emrin në tekst.';
  @override
  String attachmentNamedIn(String note) => 'Përmendet te $note';
  @override
  String get attachmentNamedInTrash => 'Përmendet në një shënim në kosh';
  @override
  String attachmentsTrashed(int count) => 'U zhvendosën në kosh: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Të fshihet përgjithmonë $count skedar ($size)?'
      : 'Të fshihen përgjithmonë $count skedarë ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Koshi është çaktivizuar në këtë bibliotekë, ndaj nuk mund të kthehen '
      'më. Versionet e vjetra të shënimeve nuk kontrollohen: ndonjëri mund '
      't’i përmendë ende.';
  @override
  String attachmentsKept(int count) =>
      'U mbajtën, sepse diçka i përdor: $count';
  @override
  String get attachmentsNotSaved =>
      'Një shënim i hapur nuk u ruajt dot, ndaj nuk u zhvendos asgjë.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups grup, $size për t’u liruar'
      : '$groups grupe, $size për t’u liruar';
  @override
  String get attachmentsDuplicatesHint =>
      'Skedarët me të njëjtën madhësi lexohen dhe krahasohen.';
  @override
  String get attachmentsDuplicatesFind => 'Gjej dublikatët';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Po lexohen skedarët: $done nga $total';
  @override
  String get attachmentsDuplicatesNone => 'Asnjë skedar nuk përsëritet';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count skedarë identikë, $size secili';
  @override
  String get attachmentKeepOne => 'Mbaj një';
  @override
  String get attachmentsKeepOneHint =>
      'Shënimet që përdorin kopjet e tjera do të çojnë te ajo që mbani, dhe '
      'kopjet shkojnë në kosh.';
  @override
  String get attachmentsStayTitle => 'Disa kopje mbeten';
  @override
  String get attachmentUsedElsewhere => 'Përdoret jashtë shënimeve';
  @override
  String get attachmentNameUnsure => 'Emri i tij nuk mund të kërkohet';
  @override
  String get attachmentsUnusedUnread =>
      'Nuk u lexuan dot të gjithë skedarët, ndaj nuk dihet cilët janë të '
      'papërdorur. Nuk u zhvendos asgjë.';
  @override
  String attachmentFrees(String size) => 'Liron $size';
  @override
  String get attachmentStayLink => 'Një lidhje me skedarin nuk u ndryshua dot';
  @override
  String get attachmentStayNamed => 'Një tekst e ka ende emrin e tij';
  @override
  String get attachmentStayChanged => 'Nuk është më i njëjti skedar';
  @override
  String get attachmentStayFile => 'Skedari nuk u zhvendos dot';
  @override
  String attachmentsUndoLeft(int count) => 'Nuk u rikthyen: $count';
  @override
  String attachmentsUnread(int count) => 'Nuk u lexuan: $count';

  @override
  String get renameRulesTitle => 'Riemërto me rregulla';

  @override
  String get renameRulesHint => 'Rregullat zbatohen nga lart poshtë.';

  @override
  String get renameRulesRecipe => 'Recetë';

  @override
  String get renameRulesRecipeDateFirst => 'Data në fillim';

  @override
  String get renameRulesRecipeNumbered => 'Numëruar me radhë';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autori në fillim';

  @override
  String get renameRulesRecipeNone => 'Pa rregulla';

  @override
  String get renameRulesRecipeSave => 'Ruaj si recetë';

  @override
  String get renameRulesRecipeDelete => 'Fshi recetën';

  @override
  String get renameRulesRuleClean => 'Pastro';

  @override
  String get renameRulesRuleDate => 'Data';

  @override
  String get renameRulesRuleCase => 'Shkronja të mëdha';

  @override
  String get renameRulesRuleNumber => 'Numërimi';

  @override
  String get renameRulesCleanUnderscores => 'Nënvizat në hapësira';

  @override
  String get renameRulesCleanSpaces => 'Hapësira të tepërta';

  @override
  String get renameRulesCleanCopies => '“(1)” e kopjeve';

  @override
  String get renameRulesCleanAccents => 'Theksat';

  @override
  String get renameRulesDateFormat => 'Shkruaje kështu';

  @override
  String get renameRulesDateNone => 'Hiqe';

  @override
  String get renameRulesPlace => 'Ku';

  @override
  String get renameRulesPlaceStart => 'Në fillim';

  @override
  String get renameRulesPlaceEnd => 'Në fund';

  @override
  String get renameRulesPlaceStay => 'Aty ku është';

  @override
  String get renameRulesCaseSentence => 'Shkronja e parë e madhe';

  @override
  String get renameRulesCaseTitle => 'Çdo Fjalë Me Të Madhe';

  @override
  String get renameRulesCaseLower => 'gjithçka me të vogla';

  @override
  String get renameRulesCaseUpper => 'GJITHÇKA ME TË MËDHA';

  @override
  String get renameRulesFindBroken =>
      'Shprehja nuk është e plotë: rregulla pret.';

  @override
  String get renameRulesTooSlow => 'Shprehja zgjat shumë: ndryshojeni.';

  @override
  String get renameRulesNumberFrom => 'Fillo nga';

  @override
  String get renameRulesNumberDigits => 'Shifra';

  @override
  String get renameRulesTwins => 'Nëse dy skedarë do të kishin të njëjtin emër';

  @override
  String get renameRulesTwinsNumber => 'Shto 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Mbaj emrin e vjetër';

  @override
  String get renameRulesTwinNumbered => 'Emri i zënë: me numër';

  @override
  String get renameRulesTwinLeft => 'Emri i zënë: mbetet siç është';

  @override
  String renameRulesLinksFollow(int count) => 'Lidhje që do të ndjekin: $count';

  @override
  String get renameRulesNothing => 'Asnjë emër nuk ndryshon';

  @override
  String renameRulesDone(int count) => 'Riemërtuar: $count';

  @override
  String get renameRulesUndoAll => 'Zhbëj gjithçka';

  @override
  String get renameRulesUndone => 'Emrat janë përsëri si më parë.';

  @override
  String get renameRulesRules => 'Rregullat';

  @override
  String get renameRulesExample => 'Nga një shembull';

  @override
  String get renameRulesExampleHint =>
      'Shkruani një emër si e doni: Niman gjen rregullat që e japin.';

  @override
  String get renameRulesExampleAnother => 'Një shembull tjetër';

  @override
  String get renameRulesExampleFound => 'Rregullat e gjetura';

  @override
  String get renameRulesExampleNone =>
      'Asnjë rregull nuk e jep këtë emër: vlen vetëm për këtë skedar.';

  @override
  String get renameRulesExampleEdit => 'Ndrysho rregullat';

  @override
  String get renameRulesEmpty =>
      'Asnjë rregull: zgjidhni një recetë ose shtoni një.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Serveri Niman';
  @override
  String get srvPreview =>
      'Serveri Niman është i ri: funksionon, por është ende në provë. '
      'Skedarët e tu mbeten si gjithmonë në çdo pajisje; mbaj një kopje '
      'rezervë të tyre.';
  @override
  String get srvAddress => 'Adresa ose lidhja';
  @override
  String get srvAddressAbout =>
      'Adresa e serverit tënd, ose një lidhje që të kanë dhënë: një ftesë, '
      'ose një e krijuar në një pajisje tjetër tënden.';
  @override
  String get srvContinue => 'Vazhdo';
  @override
  String get srvSetupAbout =>
      'Ky server është i ri. Kur u nis, shfaqi një kod konfigurimi: kush e '
      'shkruan bëhet pronar i serverit.';
  @override
  String get srvSetupCode => 'Kodi i konfigurimit';
  @override
  String get srvYourName => 'Emri yt, siç e shohin të tjerët';
  @override
  String get srvRecoverAbout =>
      'Ky server është tashmë në përdorim. Për të hyrë me këtë pajisje, krijo '
      'një lidhje në një pajisje tjetër tënden (Sinkronizimi, “Pajisjet e '
      'tua”, “Shto një pajisje”) ose shkruaj këtu kodin e rikuperimit.';
  @override
  String srvInvited(String from, String title) => '$from ndan “$title” me ty';
  @override
  String get srvJoinMerges =>
      'Ajo që është në këtë bibliotekë dhe ajo që është në server bëhen një. '
      'Asgjë nuk fshihet: ku një skedar ndryshon, zgjedh ti.';
  @override
  String get srvChooseLibrary => 'Cila bibliotekë';
  @override
  String get srvNewLibrary => 'Kjo bibliotekë, e re në server';
  @override
  String srvCopiedLibrary(String path) =>
      'Një kopje e bibliotekës siç ishte: $path';
  @override
  String get srvRecoveryTitle => 'Kodi i rikuperimit';
  @override
  String get srvRecoveryBody =>
      'Shënimet e tua janë të koduara dhe serveri nuk mund t’i hapë. Nëse '
      'humb të gjitha pajisjet, ky kod është e vetmja rrugë kthimi. Shkruaje '
      'në letër; kush e ka mund të lexojë gjithçka.';
  @override
  String get srvRecoveryKept => 'E kam shkruar';
  @override
  String get srvRecoveryAbout =>
      'E vetmja rrugë kthimi nëse humb të gjitha pajisjet';
  @override
  String get srvRecoveryMissing =>
      'Ende i pashkruar: pa të, humbja e pajisjeve do të thotë humbja e asaj '
      'që është në server';
  @override
  String get srvLinkQr => 'Lidhja si kod QR';
  @override
  String get srvRoleOwner => 'Pronar';
  @override
  String get srvRoleOwnerAbout =>
      'Lexon, shkruan dhe vendos kush tjetër merr pjesë';
  @override
  String get srvRoleEditor => 'Mund të shkruajë';
  @override
  String get srvRoleEditorAbout => 'Lexon dhe ndryshon gjithçka';
  @override
  String get srvRoleReader => 'Mund të lexojë';
  @override
  String get srvRoleReaderAbout => 'Lexon, dhe nuk mund të ndryshojë asgjë';
  @override
  String get srvPeople => 'Njerëzit';
  @override
  String srvYou(String name) => '$name (ti)';
  @override
  String get srvThroughLibrary => 'nga biblioteka';
  @override
  String get srvInvite => 'Fto dikë';
  @override
  String get srvInviteAbout => 'Një lidhje për një person, e vlefshme tri ditë';
  @override
  String get srvInviteRole => 'Çfarë mund të bëjë?';
  @override
  String srvInviteTitle(String title) => 'Ftesë në “$title”';
  @override
  String get srvInviteBody =>
      'Dërgoja këtë lidhje një personi: funksionon një herë, brenda tri '
      'ditëve. Ngjitet në Niman, te Sinkronizimi, Serveri Niman.';
  @override
  String get srvChangeRole => 'Ndrysho çfarë mund të bëjë';
  @override
  String srvRemovePersonTitle(String name) => 'Të hiqet $name?';
  @override
  String get srvRemovePersonBody =>
      'Tani e tutje nuk merr asgjë të re. Ajo që ka tashmë në pajisjet e veta '
      'mbetet atje.';
  @override
  String get srvLeave => 'Largohu nga kjo bibliotekë';
  @override
  String get srvLeaveAbout =>
      'Nuk sinkronizohet më me këtë pajisje. Skedarët e tu këtu mbeten.';
  @override
  String get srvDevices => 'Pajisjet e tua';
  @override
  String get srvDevicesAbout => 'Shto një tjetër, ose hiq një të humbur';
  @override
  String get srvThisDevice => 'Kjo pajisje';
  @override
  String get srvUnnamedDevice => 'Një pajisje pa emër';
  @override
  String srvSeen(String when) => 'Herën e fundit këtu: $when';
  @override
  String get srvAddDevice => 'Shto një pajisje';
  @override
  String get srvAddDeviceAbout =>
      'Një lidhje për një pajisje tjetër tënden, e vlefshme gjysmë ore';
  @override
  String get srvAddDeviceBody =>
      'Hap Niman në pajisjen tjetër, te Sinkronizimi, Serveri Niman, dhe '
      'ngjit këtë lidhje, ose drejtoje kamerën mbi të. Jep hyrje te gjithçka '
      'që ke në server: mos ia dërgo askujt.';
  @override
  String get srvRemoveDevice => 'Hiq këtë pajisje';
  @override
  String get srvRemoveDeviceBody =>
      'Nuk mund të sinkronizohet më, dhe çelësat e tu ndryshohen. Merr një '
      'kod të ri rikuperimi: i vjetri nuk vlen më.';
  @override
  String get srvConnected => 'I lidhur';
  @override
  String get srvNotConnected => 'Jo i lidhur';
  @override
  String get srvSharedFolder => 'Dosje e ndarë';
  @override
  String get srvSharedNote => 'Shënim i ndarë';
  @override
  String get srvShareAction => 'Ndaj…';
  @override
  String get srvShare => 'Ndaj';
  @override
  String srvShareTitle(String name) => 'Të ndahet “$name”?';
  @override
  String get srvShareFolderBody =>
      'Mbetet aty ku është në bibliotekën tënde, me gjithçka brenda. Pastaj '
      'fton njerëz, secilin për të lexuar ose për të shkruar.';
  @override
  String get srvShareNoteBody =>
      'Mbetet aty ku është në bibliotekën tënde, dhe figurat që tregon '
      'shkojnë me të. Pastaj fton njerëz, secilin për të lexuar ose për të '
      'shkruar.';
  @override
  String get srvUnshare => 'Ndalo ndarjen';
  @override
  String get srvUnshareAbout =>
      'Të gjithë të tjerët humbin hyrjen; ajo që kanë tashmë në pajisjet e '
      'tyre mbetet atje. Në bibliotekën tënde nuk ndryshon asgjë.';
  @override
  String get srvPage => 'Faqja e serverit';
  @override
  String get srvPageAbout =>
      'Gjendja, statistikat dhe cilësimet e serverit, në shfletues';
  @override
  String get srvLiveTitle => 'Shkruani bashkë drejtpërdrejt';
  @override
  String get srvLiveAbout =>
      'Kur një shënim është i hapur në dy vende, secili sheh shkronjat dhe '
      'kursorin e tjetrit';
  @override
  String srvLiveWith(String names) => 'Këtu tani: $names';
  @override
  String get srvReadOnly => 'Mund ta lexosh këtë shënim, jo ta ndryshosh';
  @override
  String get srvPlainTitle => 'Kopje e lexueshme në server';
  @override
  String get srvPlainAbout =>
      'Serveri i shkruan skedarët edhe në një dosje, për t’i hapur dhe '
      'ruajtur. Kush e drejton serverin mund t’i lexojë.';
  @override
  String get srvPlainOff =>
      'Dosja fshihet nga serveri, dhe biblioteka merr një çelës të ri.';
  @override
  String get srvVersions => 'Në server';
  @override
  String get srvVersionsAbout => 'Versione nga të gjitha pajisjet';
  @override
  String get srvDeleted => 'Të fshira në server';
  @override
  String get srvDeletedAbout =>
      'Skedarë të fshirë nga cilado pajisje, për t’i rimarrë';
  @override
  String srvRestored(String path) => 'U rikthye: $path';
  @override
  String get srvEraseBody =>
      'Skedari dhe të gjitha versionet e tij fshihen nga serveri, dhe askush '
      'nuk mund t’i rimarrë.';
  @override
  String get srvNothing => 'Këtu s’ka asgjë';
  @override
  String get srvErrorOffline => 'Serveri nuk përgjigjet.';
  @override
  String get srvErrorNoAccount =>
      'Serveri nuk e njeh këtë pajisje, ose nuk e njeh më.';
  @override
  String get srvErrorLinkGone =>
      'Kjo lidhje është përdorur tashmë, ose është tepër e vjetër. Kërko një '
      'tjetër.';
  @override
  String get srvErrorWrongCode => 'Ky kod nuk vlen, ose nuk vlen më.';
  @override
  String get srvErrorWrongRecovery =>
      'Ky nuk është kod rikuperimi i këtij serveri.';
  @override
  String get srvErrorAlreadySetUp => 'Ky server ka tashmë një pronar.';
  @override
  String get srvErrorAlreadyIn => 'Je tashmë brenda.';
  @override
  String get srvErrorLastOwner =>
      'Duhet të ketë të paktën një pronar. Bëj më parë pronar dikë tjetër.';
  @override
  String get srvErrorCreating =>
      'Në këtë server vetëm pronari mund të shtojë biblioteka. Kërko një '
      'ftesë.';
  @override
  String get srvErrorFull => 'Biblioteka nuk ka më vend në server.';
  @override
  String get srvErrorSharedAlready =>
      'Diçka brenda saj ndahet tashmë. Ndalo më parë ndarjen e saj.';
  @override
  String get srvErrorRights => 'Këtu nuk mund ta bësh këtë.';
  @override
  String get srvErrorVersion =>
      'Versionet e aplikacionit dhe të serverit janë tepër larg. Përditëso më '
      'të vjetrin.';
  @override
  String get srvErrorNotAServer => 'Në këtë adresë nuk ka server Niman.';
  @override
  String srvErrorOther(String why) => 'Nuk funksionoi: $why';
  @override
  String get sealTitle => 'Kodimi në këtë pajisje';
  @override
  String get sealAbout =>
      'Skedarët e kësaj biblioteke janë të koduar në këtë pajisje, dhe vetëm '
      'Niman i hap, me një fjalëkalim.';
  @override
  String get sealAboutOthers =>
      'Programet e tjera nuk mund t’i hapin më këtu, dhe emrat e skedarëve '
      'dhe dosjeve ende mund të lexohen. Pajisjet e tua të tjera dhe serveri '
      'nuk ndryshojnë.';
  @override
  String get sealAboutForget =>
      'Pa fjalëkalimin askush nuk mund t’i hapë më këta skedarë. Shkruaje '
      'diku.';
  @override
  String get sealAboutLess =>
      'Widget-et nuk tregojnë asgjë nga kjo bibliotekë, dhe kujtesat nuk '
      'thonë për çfarë janë.';
  @override
  String get sealAgain => 'Fjalëkalimi përsëri';
  @override
  String get sealDiffer => 'Dy fjalëkalimet nuk janë njësoj.';
  @override
  String get sealShort => 'Përdor të paktën 8 shenja.';
  @override
  String get sealWrong => 'Ky nuk është fjalëkalimi.';
  @override
  String get sealKeep => 'Hap pa pyetur në këtë pajisje';
  @override
  String get sealKeepAbout =>
      'Çelësin e ruan sistemi. Kush mund ta përdorë këtë pajisje mund ta hapë '
      'bibliotekën.';
  @override
  String get sealStart => 'Kodo bibliotekën';
  @override
  String get sealWorking => 'Po kodohen skedarët';
  @override
  String get sealOpening => 'Po hiqet kodimi';
  @override
  String get sealWait =>
      'Lëre Niman hapur. Nëse ndërpritet, asgjë nuk humbet: vazhdon herën '
      'tjetër që hapet biblioteka.';
  @override
  String sealProgress(String done, String all) => '$done nga $all skedarë';
  @override
  String get sealDone => 'Biblioteka është e koduar.';
  @override
  String get sealUndone => 'Biblioteka nuk është më e koduar.';
  @override
  String sealLeft(String files) =>
      'Këta skedarë nuk u ndryshuan dot dhe janë siç ishin: $files';
  @override
  String sealAsk(String name) => '“$name” është e koduar';
  @override
  String get sealOthers => 'Biblioteka të tjera';
  @override
  String get sealLock => 'Kyçe tani';
  @override
  String get sealLockAbout =>
      'Mbyll bibliotekën, dhe kërkon fjalëkalimin herën tjetër';
  @override
  String get sealChange => 'Ndrysho fjalëkalimin';
  @override
  String get sealNew => 'Fjalëkalim i ri';
  @override
  String get sealChanged => 'Fjalëkalimi u ndryshua.';
  @override
  String get sealStop => 'Hiq kodimin';
  @override
  String get sealStopAbout =>
      'Kush mund ta përdorë këtë pajisje mund t’i lexojë përsëri skedarët.';
  @override
  String get sealReminder => 'Një kujtesë';
  @override
  String get sealReminderAbout => 'Hap Niman për ta lexuar.';
  @override
  String get sealCopied =>
      'Kjo është një kopje e lexueshme: ajo që ndryshon në të nuk kthehet në '
      'bibliotekë.';
  @override
  String srvOutside(String files) =>
      'Shënimet e saj tregojnë skedarë që nuk janë në të: $files. Ata me të '
      'cilët e ndani nuk do t’i shihnin.';
  @override
  String get srvBringIn => 'Zhvendosi në të dhe ndaje';
  @override
  String get srvShareWithout => 'Ndaje pa to';
  @override
  String srvMoveIn(String folder) =>
      '“$folder” është e ndarë: të gjithë në të do të shohin atë që '
      'zhvendosni atje.';
  @override
  String srvMoveOut(String folder) =>
      '“$folder” është e ndarë: ajo që nxirrni prej saj zhduket për ata me të '
      'cilët e ndani.';
  // End of the sync server.
}
