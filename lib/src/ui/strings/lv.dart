// The Latvian strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class LatvianStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'janvāris',
    'februāris',
    'marts',
    'aprīlis',
    'maijs',
    'jūnijs',
    'jūlijs',
    'augusts',
    'septembris',
    'oktobris',
    'novembris',
    'decembris',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jan',
    'feb',
    'mar',
    'apr',
    'mai',
    'jūn',
    'jūl',
    'aug',
    'sep',
    'okt',
    'nov',
    'dec',
  ];
  @override
  List<String> get weekdayNames => const [
    'pirmdiena',
    'otrdiena',
    'trešdiena',
    'ceturtdiena',
    'piektdiena',
    'sestdiena',
    'svētdiena',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'pr',
    'ot',
    'tr',
    'ct',
    'pk',
    'st',
    'sv',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Konteiners';
  @override
  String get trashOpenTitle => 'Atvērt konteineru';
  @override
  String get trashUseTitle => 'Izmantot konteineru';
  @override
  String get trashSubtitle => 'Ja izslēgts, dzēšana ir neatgriezeniska';
  @override
  String get trashAutoEmptyTitle => 'Automātiski iztukšot konteineru';
  @override
  String get trashAutoEmptySubtitle =>
      'Vecāki dzēsumi pazūd neatgriezeniski, atverot bibliotēku';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Nekad'
      : days % 10 == 1 && days % 100 != 11
      ? '$days diena'
      : '$days dienas';
  @override
  String get debugLogsTitle => 'Atkļūdošanas žurnāls';
  @override
  String get debugLogsSubtitle => 'Fiksē programmas notikumus atmiņas buferī';
  @override
  String get lineNumbersTitle => 'Rindu numuri';
  @override
  String get lineNumbersSubtitle =>
      'Rāda rindu numuru kolonnu piezīmju redaktorā';
  @override
  String get readableLineLengthTitle => 'Lasāms rindas garums';
  @override
  String get readableLineLengthSubtitle =>
      'Turēt piezīmes tekstu centrētā kolonnā, nevis visā loga platumā';
  @override
  String get noteColumnWidthTitle => 'Kolonnas platums';
  @override
  String get noteColumnWidthSubtitle =>
      'Cik plata ir piezīmes kolonna; 100% ir noklusējums';
  @override
  String get keyboardOnOpenTitle => 'Tastatūra atverot';
  @override
  String get keyboardOnOpenSubtitle =>
      'Parāda tastatūru, tiklīdz tiek atvērta piezīme. Ja izslēgts, tad pie '
      'pirmā pieskāriena.';
  @override
  String get editorKindSource => 'Markdown avots';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Teksts ar tā simboliem, piemēram, # un **';
  @override
  String get editorKindWysiwygSubtitle =>
      'Formatēts teksts, rediģēts uz vietas';
  @override
  String get editorKindLastOn => 'Vismaz vienam redaktoram jāpaliek ieslēgtam';
  @override
  String get settingsFolderToCreate => 'jāizveido';
  @override
  String get settingsFolderOnUse =>
      'Trūkstoša mape tiek izveidota, kad tā pirmoreiz ir vajadzīga.';
  @override
  String get settingsFolderIsFile => 'Ir fails ar šādu nosaukumu';
  @override
  String get settingsFolderUnreadable => 'Nevar nolasīt';
  @override
  String get settingsSearchHint => 'Meklēt iestatījumos';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 iestatījums atrasts' : '$count iestatījumi atrasti';
  @override
  String get settingsSearchNothing =>
      'Neviens iestatījums tā nesaucas. Mēģiniet īsāku vārdu vai atveriet:';
  @override
  String get settingsSearchFeaturesHint => 'Viss, ko var ieslēgt';
  @override
  String get settingsWordsThemes =>
      'tumšs, gaišs, tumšais režīms, nakts, krāsas';
  @override
  String get settingsWordsTextSize =>
      'liels teksts, mazs teksts, tālummaiņa, palielināt, lielāki burti';
  @override
  String get settingsWordsSpelling =>
      'pareizrakstība, drukas kļūdas, kļūdas, sarkans pasvītrojums';
  @override
  String get settingsWordsSync =>
      'dublējums, rezerves kopija, mākonis, parole, konts, citas ierīces';
  @override
  String get settingsWordsShortcuts => 'taustiņi, taustiņu kombinācijas';
  @override
  String get settingsWordsFolders =>
      'ceļš, atrašanās vieta, kur glabājas faili';
  @override
  String get settingsWordsClock => 'pulkstenis, stunda';
  @override
  String get settingsWordsTray => 'minimizēt, fons, ikona, aizvēršanas poga';
  @override
  String get settingsWordsFeatures =>
      'sagatave, ieslēgt, izslēgt, paslēpt, vienkāršot';
  @override
  String get settingsWordsAbout =>
      'par, versija, informācija, palīdzība, ziņot par problēmu';
  @override
  String get settingsWordsProperties => 'metadati, galvene, lauki';
  @override
  String get settingsWordsOcr => 'skenēt, fotoattēls, teksts no attēliem';
  @override
  String get settingsWordsTranscription =>
      'balss, diktēšana, runa uz tekstu, ieraksts';
  @override
  String get settingsWordsTrash =>
      'atgūt, atjaunot, dzēstās piezīmes, vecās versijas';
  @override
  String get settingsWordsReminders => 'paziņojumi, brīdinājumi, modinātājs';
  @override
  String get settingsWordsNavigation =>
      'apakšējā josla, cilnes, izvēlne, sākuma lapa';
  @override
  String get settingsWordsStudy =>
      'mācību kartītes, atkārtošana ar intervāliem, komplekti, atkārtošana';
  @override
  String get settingsWordsIndex =>
      'labot, trūkstošas piezīmes, meklēšana neatrod';
  @override
  String get settingsWordsDictionaries =>
      'nozīme, definīcija, meklēt vārdu, vārdu krājums';
  @override
  String get settingsToggleOn => 'Ieslēgts';
  @override
  String get settingsToggleOff => 'Izslēgts';
  @override
  String settingTurnOnFirst(String setting) => 'Vispirms ieslēdziet „$setting“';
  @override
  String get switchToWysiwygTooltip => 'Pārslēgt uz WYSIWYG redaktoru';
  @override
  String get switchToSourceTooltip => 'Pārslēgt uz Markdown avotu';
  @override
  String get switchToSourceLabel => 'Avots';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Izskats un lasīšana';
  @override
  String get settingsSectionEditor => 'Redaktors';
  @override
  String get settingsEditorLook => 'Redaktora izskats';
  @override
  String get settingsEditorTidy => 'Markdown sakārtošana';
  @override
  String get settingsSectionReminders => 'Atgādinājumi';
  @override
  String get keyboardShortcutsTitle => 'Tastatūras saīsinājumi';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Bibliotēka $name';
  @override
  String get settingsGroupLibraryHint => 'piemērojams tikai šai bibliotēkai';
  @override
  String get settingsGroupAppHint => 'attiecas uz visām bibliotēkām';
  @override
  String get settingsAreaGeneral => 'Vispārīgi';
  @override
  String settingsGeneralHint({required bool tray}) => tray
      ? 'Valoda, paziņojumu josla, atjauninājumi'
      : 'Valoda, atjauninājumi';
  @override
  String get settingsAreaHelp => 'Palīdzība un info';
  @override
  String get settingsHelpHint =>
      'Komandas, Markdown špikeris, izmaiņu žurnāls, diagnostika';
  @override
  String get settingsAppearanceHint => 'Teksts, grāmatas, komiksi';
  @override
  String get settingsSectionDiagnostics => 'Diagnostika';
  @override
  String get settingsAreaJournal => 'Dienasgrāmata un kalendārs';
  @override
  String get settingsJournalHint => 'Ieraksti, notikumi, atgādinājumi';
  @override
  String get settingsAreaIndex => 'Indekss un meklēšana';
  @override
  String get settingsIndexHint => 'PDF faili un grāmatas, indeksa labošana';
  @override
  String get settingsSectionSearchMisses => 'Ja meklēšana neatrod piezīmi';
  @override
  String get reindexSubtitle =>
      'Vēlreiz nolasa piezīmes no diska. Vispirms izmēģiniet šo.';
  @override
  String get rebuildIndexSubtitle =>
      'Sāk no nulles. Piezīmes netiek aiztiktas.';
  @override
  String get settingsAreaTransfer => 'Importēšana, pārvēršana, eksportēšana';
  @override
  String get settingsSectionImport => 'Importēšana';
  @override
  String get settingsSectionConvert => 'Pārvēršana';
  @override
  String get settingsSectionCalendars => 'Kalendāri';
  @override
  String get settingsScopeDevice => 'tikai šajā ierīcē';
  @override
  String get settingsScopeLibrary => 'šai bibliotēkai, visās ierīcēs';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Katalogi un ceļi';
  @override
  String get settingsAreaTrashHistory => 'Konteiners un hronoloģija';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Nepieciešams pieslēgts fizisks tastatūrs';
  @override
  String get settingsSectionUpdates => 'Atjauninājumi';
  @override
  String get autoUpdateTitle => 'Automātiskie atjauninājumi';
  @override
  String get autoUpdateSubtitle =>
      'Pārbaudīt GitHub Releases palaišanas brīdī un ik pēc 6 stundām';
  @override
  String get checkForUpdatesTitle => 'Pārbaudīt atjauninājumus';
  @override
  String updateAvailableMessage(Object version) => 'Pieejama Niman $version';
  @override
  String get updateUpToDate => 'Jums ir jaunākā Niman versija';
  @override
  String get updateNoneFound => 'Jauna versija vēl nav atrasta';
  @override
  String get updateCheckFailed => 'Neizdevās pārbaudīt atjauninājumus';
  @override
  String get updateInstallerStarted => 'Instalētājs palaists';
  @override
  String updateDownloading(Object percent) => 'Lejupielādē… $percent%';
  @override
  String get updateLater => 'Vēlāk';
  @override
  String get updateInstallPermissionTitle => 'Atļaujiet instalēt atjauninājumu';
  @override
  String get updateInstallPermissionBody =>
      'Android vienreiz pajautā, pirms Niman var instalēt savus '
      'atjauninājumus. Ieslēdziet Niman iestatījumu “Atļaut no šī avota” un '
      'atgriezieties: instalēšana turpināsies.';
  @override
  String get updateOpenSettings => 'Atvērt iestatījumus';
  @override
  String get updateInstallerFailed => 'Instalētāju neizdevās atvērt';
  @override
  String get updateInstallPermissionMissing =>
      'Atjauninājumu nevar instalēt, kamēr Niman nav atļauts instalēt '
      'lietotnes. Lejupielādētais fails ir saglabāts: „Lejupielādēt“ '
      'to instalē, to atkārtoti nelejupielādējot.';
  @override
  String get updateReleasePage => 'Laidiena lapa';
  @override
  String get updateTestingBuild =>
      'Testa versijas pašas neatjauninās: nākamo instalējiet manuāli.';
  @override
  String get updateFromAppStore => 'App Store atjaunina Niman.';
  @override
  String get updateFromReleasePage =>
      'Datorā Niman pats neatjaunojas: lejupielādējiet jauno versiju no '
      'GitHub un instalējiet to tāpat kā šo.';
  @override
  String get settingsSpellCheckTitle => 'Orfogrāfiskā pārbaude';
  @override
  String get settingsSpellCheckSubtitle =>
      'Pasvītro ortogrāfiskās kļūdas rakstīšanas laikā.';
  @override
  String get spellCheckDictionaryTitle => 'Vārdnīca';
  @override
  String get spellCheckDictionarySystem => 'Sistēmas noklusējums';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Vārdnīcu izvēle';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Izvēlieties visas valodas, kādās ir uzrakstīta bibliotēka. Vārds '
      'ieiet, ja kāda no izvēlētajām vārdnīcām to atpazīst; bez izvēles '
      'izdodas sistēmas valoda.';
  @override
  String get spellCheckNoDictionaries =>
      'Šajā sistēmā vārdnīcas netika atrastas.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Orfogrāfiskā pārbaude';
  @override
  String get spellCheckTitle => 'Orfogrāfija';
  @override
  String get spellCheckEmpty => 'Nav ortogrāfisko kļūdu.';
  @override
  String get spellLanguageLabel => 'Piezīmes valoda';
  @override
  String get spellLanguageAuto => 'Bibliotēkas valodas';
  @override
  String get spellLanguageMissing =>
      'Šai valodai nav vārdnīcas: piezīme netiek pārbaudīta.';
  @override
  String get spellCheckUnavailable => 'hunspell nav instalēts šajā sistēmā.';
  @override
  String get spellCheckNoSuggestions => 'Nav ieteikumu';
  @override
  String spellCheckCount(int count) => '$count pārbaudei';
  @override
  String spellCheckLine(int line) => 'rinda $line';
  @override
  String get addWordToDictionary => 'Pievienot vārdnīcai';
  @override
  String get spellCheckIgnore => 'Ignorēt';

  @override
  String indentWidthValue(int spaces) => '$spaces atstarpes';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Gaišums';
  @override
  String get themeBrightnessSubtitle => 'Gaiša, tumša vai ierīces iestatījums';
  @override
  String get themeBrightnessSystem => 'Sistēma';
  @override
  String get themeBrightnessDay => 'Gaiša';
  @override
  String get themeBrightnessNight => 'Tumša';
  @override
  String get themeTitle => 'Tēma';
  @override
  String get themePaletteSystem => 'Sistēma';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Tēmas';
  @override
  String get themesInUse => 'Lieto';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Jauna tēma';
  @override
  String get themeNewName => 'Nosaukums';
  @override
  String get themeNewStartFrom => 'Sākt no';
  @override
  String get themeNewRandom => 'Nejaušas krāsas';
  @override
  String get themeNameTaken => 'Tēma ar šādu nosaukumu jau ir';
  @override
  String themeDeleteBody(String name) =>
      'Dzēst „$name“? Tās krāsas pazudīs neatgriezeniski.';
  @override
  String get themeDuplicate => 'Dublēt';
  @override
  String get themeMenuTooltip => 'Tēmas darbības';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Rediģēt';
  @override
  String get themeEditorTitle => 'Rediģēt tēmu';
  @override
  String get themeEditorChrome => 'Saskarne';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Uzdevumu saraksti (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalendārs';
  @override
  String get calendarNewEvent => 'Jauns notikums';
  @override
  String get calendarAdd => 'Pievienot';
  @override
  String get calendarEndOptional => 'Beigas (nav obligāts)';
  @override
  String get calendarRemindMe => 'Atgādināt';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min. pirms';
  @override
  String get calendarLinePreview => 'Rinda, kā tā tiks ierakstīta';
  @override
  String get calendarAddEvent => 'Pievienot notikumu';
  @override
  String get calendarOpenInFile => 'Atvērt calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Atgādinājums plkst. $time';
  @override
  String get calendarEndsNever => 'Nekad nebeidzas';
  @override
  String calendarEndsOn(String date) => 'Beidzas $date';
  @override
  String get calendarSkipAction => 'Izlaist';
  @override
  String get calendarScopeEditTitle => 'Rediģēt atkārtotu notikumu';
  @override
  String get calendarScopeDeleteTitle => 'Dzēst atkārtotu notikumu';
  @override
  String get calendarScopeThis => 'Šis notikums';
  @override
  String get calendarScopeFollowing => 'Šis un nākamie notikumi';
  @override
  String get calendarScopeAll => 'Visi notikumi';
  @override
  String get calendarEventDay => 'Diena';
  @override
  String get journalCalendarTitle => 'Kalendārs';
  @override
  String get journalCalendarNewTabTitle => 'Atvērt ierakstus jaunā cilnē';
  @override
  String get journalCalendarNewTabSubtitle =>
      'No kalendāra atvērts ieraksts iegūst savu cilni, nevis aizņem '
      'atvērtās piezīmes vietu. Tālrunī visas piezīmes tāpat paliek '
      'atvērtas.';
  @override
  String get journalEventTimesTitle => 'Notikumu laiki';
  @override
  String get journalEventTimesSubtitle =>
      'Kā ierakstīts failā vai kā pulkstenis jūsu laika joslā';
  @override
  String get journalEventTimesWritten => 'Kā ierakstīts';
  @override
  String get journalEventTimesClock => 'Pulkstenis';
  @override
  String get themeEditorRolesHint =>
      'Katrai krāsai ir tāds nosaukums kā eksportētajā failā';
  @override
  String get themeEditorDiscardTitle => 'Atmest izmaiņas';
  @override
  String get themeEditorDiscardBody => 'Mainītās krāsas netiks saglabātas';
  @override
  String get themeEditorDiscard => 'Atmest';
  @override
  String get themeEditorBadColor => 'Lieto #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Eksportēt';
  @override
  String themeExportDone(String where) => 'Tēma eksportēta uz $where';
  @override
  String themeFileFailed(String error) => 'Tēmu neizdevās pārvietot: $error';
  @override
  String get themeImport => 'Importēt';
  @override
  String get themeImportInvalid => 'Šis fails nav Niman tēma';
  @override
  String themeImportVersion(int version) =>
      'Šī tēma ir no jaunāka Niman (versija $version)';
  @override
  String themeImportBadRole(String role) => 'Fails nenorāda krāsu „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Saskarnes teksta izmērs';
  @override
  String get uiTextScaleSubtitle =>
      'Koks, cilnes un dialogi; virs sistēmas iestatījuma';
  @override
  String get noteTextScaleTitle => 'Piezīmju teksta izmērs';
  @override
  String get noteTextScaleSubtitle =>
      'Redaktors un priekšskatījums vienmēr ir saskaņā';
  @override
  String get sourceFontTitle => 'Pirmkoda redaktora fonts';
  @override
  String get sourceFontSubtitle =>
      'Fonts, kādā salikts pirmkoda panelis; priekšskatījums patur piezīmes '
      'pašas fontu';
  @override
  String get sourceFontMonospace => 'Vienplatumā';
  @override
  String get sourceFontSansSerif => 'Bez serifiem';
  @override
  String get sourceFontSerif => 'Ar serifiem';
  @override
  String get epubLookTitle => 'Grāmatu izskats';
  @override
  String get epubLookSubtitle =>
      'EPUB grāmatu motīvs, fonts un teksta lielums, atsevišķi no piezīmēm';
  @override
  String get epubSameAsApp => 'Kā lietotnē';
  @override
  String get epubFontTitle => 'Fonts';
  @override
  String get epubFontSerif => 'Ar serifiem';
  @override
  String get epubFontSans => 'Bez serifiem';
  @override
  String get epubFontMono => 'Vienplatuma';
  @override
  String get epubTextSizeTitle => 'Teksta lielums';
  @override
  String get epubScopeThis => 'Šī grāmata';
  @override
  String get epubScopeAll => 'Visas grāmatas';
  @override
  String get epubScopeThisHint => 'Šeit mainītais attiecas tikai uz šo grāmatu';
  @override
  String get epubScopeAllHint => 'Grāmatām bez savām izvēlēm';
  @override
  String get epubUseSharedLook => 'Lietot visu grāmatu vērtības';
  @override
  String get epubThemeForAll => 'Šī cilne attiecas uz visām grāmatām';
  @override
  String get epubTwoPagesTitle => 'Divas lappuses platā ekrānā';
  @override
  String get epubHyphenateTitle => 'Zilbju dalīšana';
  @override
  String get epubHyphenateMissing => 'Nav pieejama šīs grāmatas valodai';
  @override
  String get epubIndentTitle => 'Pirmās rindas atkāpe';
  @override
  String get epubWeightTitle => 'Teksta biezums';
  @override
  String get epubWeightOnlyLiterata => 'Tikai ar Literata';
  @override
  String get epubTabText => 'Teksts';
  @override
  String get epubTabParagraphs => 'Rindkopas';
  @override
  String get epubTabPage => 'Lappuse';
  @override
  String get epubLetterSpacingTitle => 'Atstarpe starp burtiem';
  @override
  String get epubWordSpacingTitle => 'Atstarpe starp vārdiem';
  @override
  String get epubLineSpacingTitle => 'Rindstarpa';
  @override
  String get epubParagraphSpacingTitle => 'Atstarpe starp rindkopām';
  @override
  String get epubMarginTitle => 'Piemales';
  @override
  String get epubColumnAsNotes => 'Kā piezīmēm';
  @override
  String get epubJustifyTitle => 'Abpusēji līdzināts teksts';
  @override
  String get epubSpacingNone => 'Nav';
  @override
  String get epubResetTab => 'Atiestatīt šo cilni';
  @override
  String get epubColumnFull => 'Teksts jau aizpilda ekrānu';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent% no grāmatas · $chapter. nodaļa no $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Nodaļa ≈ $chapter · Grāmata ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours st. $minutes min';
  @override
  String get epubProgressShowBook => 'Rādīt progresu grāmatā';
  @override
  String get epubProgressShowTime => 'Rādīt atlikušo laiku';
  @override
  String get epubProgressShowChapter => 'Rādīt progresu nodaļā';
  @override
  String get epubMoreTooltip => 'Vairāk šai grāmatai';

  @override
  String get epubEditAction => 'Rediģēt tekstu';

  @override
  String get epubEditFromHere => 'Rediģēt no šejienes';

  @override
  String get epubEditPreviousChapter => 'Iepriekšējā nodaļa';

  @override
  String get epubEditNextChapter => 'Nākamā nodaļa';

  @override
  String get epubEditChecking => 'Notiek pārbaude, vai šo grāmatu var rediģēt…';

  @override
  String get epubEditNeedsLibrary =>
      'Pievienojiet grāmatu bibliotēkai, lai to rediģētu.';

  @override
  String get epubEditProtected =>
      'Šī grāmata ir aizsargāta (DRM): to nevar rediģēt.';

  @override
  String get epubEditSigned =>
      'Šo grāmatu ir parakstījis izdevējs: izmaiņas sabojātu parakstu.';

  @override
  String get epubEditUnsupportedZip =>
      'Šīs grāmatas fails ir veidots tā, ka to nevar droši pārrakstīt.';

  @override
  String get epubEditNotABook => 'Šis fails nav EPUB grāmata.';

  @override
  String get epubEditUnreadable =>
      'Šo grāmatu neizdevās nolasīt, lai to pārbaudītu.';

  @override
  String epubEditLocked(String reason) => 'Tikai lasīšanai: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Šo nodaļu nevar rediģēt: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Izmaiņu nav'
      : count % 10 == 0 || (count % 100 >= 11 && count % 100 <= 19)
      ? 'Mainītas $count rindkopu'
      : count % 10 == 1 && count % 100 != 11
      ? 'Mainīta $count rindkopa'
      : 'Mainītas $count rindkopas';

  @override
  String get epubEditDraftKept => 'Melnraksts saglabāts šajā ierīcē';

  @override
  String epubEditStrip(int count) =>
      count % 10 == 0 || (count % 100 >= 11 && count % 100 <= 19)
      ? 'Jāsaglabā: $count rindkopu'
      : count % 10 == 1 && count % 100 != 11
      ? 'Jāsaglabā: $count rindkopa'
      : 'Jāsaglabā: $count rindkopas';

  @override
  String get epubEditStripMerged =>
      'Grāmata mainījās pēc tam, kad uzrakstījāt šīs izmaiņas. Tās tika '
      'piemērotas atkārtoti tur, kur teksts ir tāds pats.';

  @override
  String get epubEditContinue => 'Turpināt rediģēt';

  @override
  String get epubEditDiscard => 'Atmest';

  @override
  String get epubEditDiscardTitle => 'Atmest izmaiņas?';

  @override
  String get epubEditDiscardBody =>
      'Šīs grāmatas nesaglabātās izmaiņas tiks zaudētas. To nevar atsaukt.';

  @override
  String epubEditUnplacedBanner(int count) =>
      'Mainītajā grāmatā neizdevās ievietot jūsu rindkopas: $count';

  @override
  String get epubEditShow => 'Rādīt';

  @override
  String get epubEditUnplacedTitle => 'Rindkopas, kuras neizdevās ievietot';

  @override
  String get epubEditUnplacedBody =>
      'Grāmata mainījās pēc tam, kad tās uzrakstījāt. Tās tiek glabātas šeit, '
      'līdz ievietosiet tās īstajā vietā vai noraidīsiet.';

  @override
  String get epubEditCopy => 'Kopēt';

  @override
  String get epubEditDismiss => 'Noraidīt';

  @override
  String get epubEditBookChanged =>
      'Grāmata diskā ir mainījusies kopš atvēršanas. Tā tiek lasīta atkārtoti.';

  @override
  String get epubEditLoadFailed => 'Šo nodaļu neizdevās atvērt rediģēšanai.';

  @override
  String epubEditEditorLabel(String chapter) => 'Tiek rediģēts: $chapter';

  @override
  String get epubEditLineBreak => 'Rindas pārnesums rindkopā';

  @override
  String get epubEditNewParagraph => 'Jauna rindkopa';

  @override
  String get epubEditLeaveTitle => 'Iziet ar nesaglabātām izmaiņām?';

  @override
  String get epubEditLeaveBody =>
      'Jūsu izmaiņas vēl nav saglabātas grāmatā. Paturiet tās kā melnrakstu '
      'šajā ierīcē, lai turpinātu vēlāk, vai atmetiet tās: to nevar atsaukt.';

  @override
  String get epubEditLeaveKeep => 'Paturēt melnrakstu un iziet';

  @override
  String get epubEditPreviousChange => 'Iepriekšējā izmaiņa';

  @override
  String get epubEditNextChange => 'Nākamā izmaiņa';

  @override
  String get epubEditNoChangeToShow =>
      'Tekstā nav ko parādīt: atlikušās izmaiņas ir rindkopas, ko noņēmāt.';

  @override
  String get epubEditReadTooltip =>
      'Atpakaļ uz lasīšanu. Jūsu izmaiņas paliek kā melnraksts šajā ierīcē.';

  @override
  String get epubEditSaveTooltip =>
      'Pārskatiet izmaiņas, tad saglabājiet tās grāmatā';

  @override
  String get epubEditCancelTooltip =>
      'Iziet no redaktora. Ja ir izmaiņas, jūs izvēlaties, ko ar tām darīt.';

  @override
  String get epubReplaceTitle => 'Aizstāt grāmatā';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      'Rezultāti: $hits · nodaļas: $chapters';

  @override
  String epubReplaceChosen(int count) => 'izvēlēti: $count';

  @override
  String get epubReplaceChooseAll => 'Izvēlēties visus rezultātus';

  @override
  String get epubReplaceScope =>
      'Meklē virsrakstos, rindkopās, sarakstu vienumos, citātos un vērēs; '
      'tabulās un kodā nemeklē.';

  @override
  String epubReplaceButton(int count) => 'Aizstāt izvēlētos ($count)';

  @override
  String epubReplaceRow(String before, String after) =>
      '“$before” kļūst par “$after”';

  @override
  String epubReplaceDone(int count) => 'Aizstāts: $count.';

  @override
  String epubReplaceLeft(int count) => 'Nav aizstāts: $count';

  @override
  String get epubReplaceWhyLocked => 'tekstā, ko nevar rediģēt';

  @override
  String get epubReplaceWhyChanged => 'teksts pa to laiku ir mainījies';

  @override
  String get epubReplaceWhyEmpties => 'no rindkopas nekas nepaliktu pāri';

  @override
  String get epubReplaceWhyLink => 'saite paliktu bez teksta';

  @override
  String get epubReplaceWhyUnwritable => 'vārdus tur nevar ierakstīt';

  @override
  String get epubReplaceWhyUnopened => 'nodaļu neizdevās atvērt';

  @override
  String get epubLockBytes =>
      'tās tekstu nevar ierakstīt atpakaļ baits pa baitam';

  @override
  String get epubLockNotXml => 'nodaļa nav pareizi veidota';

  @override
  String get epubLockNoBody => 'nodaļai nav pamatdaļas';

  @override
  String get epubLockNotTraced => 'tās vietu grāmatā neizdevās atrast';

  @override
  String get epubLockSeveralElements =>
      'tā sastāv no vairākiem grāmatas elementiem';

  @override
  String get epubLockMergedCells => 'tabula ar apvienotām šūnām';

  @override
  String get epubLockNestedTable => 'tabula tabulā';

  @override
  String get epubLockUnevenRows => 'tabula, kuras rindās ir dažāds šūnu skaits';

  @override
  String get epubLockSvg => 'vektorzīmējums';

  @override
  String get epubLockFormula => 'formula';

  @override
  String get epubLockForeign => 'tajā ir elements, ko teksts nevar saglabāt';

  @override
  String get epubLockMissingPicture => 'attēls, kura grāmatā nav';

  @override
  String get epubLockCode => 'kods';

  @override
  String get epubLockTerm => 'definīciju saraksta termins';

  @override
  String get epubLockCallout => 'izcelts lodziņš vai diagramma';

  @override
  String get epubLockTextAfterList => 'vārdi pēc ligzdota saraksta';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'HTML bloks';

  @override
  String get epubLockLinkDefinition => 'saites definīcija';

  @override
  String get epubLockColumns => 'kolonnas';

  @override
  String get epubLockAppBlock => 'bloks, ko grāmata nevar saturēt';

  @override
  String get epubLockContents => 'grāmatas saturs';

  @override
  String epubFailNotStorable(String what) =>
      'Grāmata nevar saglabāt šo: $what.';

  @override
  String get epubFailNoteAdded =>
      'Vēri pievienot nevar: nodaļas vēres pieder grāmatai.';

  @override
  String get epubFailNoteStillCited =>
      'Vēres teksts tika noņemts, kamēr nodaļa uz to vēl atsaucas.';

  @override
  String get epubFailDanglingNote => 'Ir atsauce uz vēri, kuras nav.';

  @override
  String get epubFailTableColumns =>
      'Tabulas kolonnas nevar pievienot vai noņemt.';

  @override
  String get epubFailTableAlignment =>
      'Tabulas kolonnām nevar iestatīt līdzinājumu.';

  @override
  String get epubFailTaskBox =>
      'Saraksta vienumam nevar pievienot izvēles rūtiņu vai to noņemt.';

  @override
  String get epubFailKindChange => 'Bloku nevar pārvērst par šāda veida bloku.';

  @override
  String get epubFailNoPlace => 'Nodaļā šim blokam nav vietas.';

  @override
  String get epubFailFormatting => 'Šīs rindkopas formatējumu nevar mainīt.';

  @override
  String get epubFailRunsMerge =>
      'Noņemot to, teksts abās pusēs saplūstu vienā rindkopā.';

  @override
  String get epubFailItemShape =>
      'Saraksta vienums vai vēre var saturēt tikai vienu bloku.';

  @override
  String get epubFailEmptyChapter => 'Nodaļā nepaliktu teksta.';

  @override
  String get epubFailUnreadable => 'Grāmatas bloku neizdevās droši nolasīt.';

  @override
  String get epubFailMismatch =>
      'Nodaļa netiktu nolasīta atpakaļ tā, kā tā tika uzrakstīta.';

  @override
  String get epubFailMalformed => 'Nodaļa nebūtu pareizi veidota.';

  @override
  String get epubEditElsewhere => 'Šī grāmata tiek rediģēta citā vietā.';

  @override
  String epubReviewTitleIn(int count, String book) =>
      'Grāmatā “$book” mainītas rindkopas: $count';

  @override
  String get epubReviewWorking => 'Notiek jūsu izmaiņu nolasīšana…';

  @override
  String get epubReviewKindChanged => 'Mainīts';

  @override
  String get epubReviewKindReformatted => 'Formatējums mainīts';

  @override
  String get epubReviewKindAdded => 'Pievienots';

  @override
  String get epubReviewKindRemoved => 'Noņemts';

  @override
  String get epubReviewKindMoved => 'Pārvietots';

  @override
  String get epubReviewBefore => 'Pirms';

  @override
  String get epubReviewAfter => 'Pēc';

  @override
  String get epubReviewUndo => 'Atsaukt šīs izmaiņas';

  @override
  String epubReviewHintFollow(int count) =>
      'Atjaunināmo jūsu piezīmju atzīmju skaits: $count';

  @override
  String epubReviewHintLost(int count) =>
      'Atzīmes, kas paliek savās piezīmēs bez vietas grāmatā: $count';

  @override
  String epubReviewHighlights(int count) =>
      'Izceltie fragmenti, kas seko tekstam: $count';

  @override
  String epubReviewAnnotations(int count) =>
      'Anotācijas, kas seko tekstam: $count';

  @override
  String epubReviewBookmarks(int count) =>
      'Grāmatzīmes, kas seko tekstam: $count';

  @override
  String epubReviewLinks(int count) =>
      'Atjaunināmās saites uz šo grāmatu: $count';

  @override
  String epubReviewLost(int count) =>
      count % 10 == 0 || (count % 100 >= 11 && count % 100 <= 19)
      ? '$count fragmentiem grāmatā vairs nav vietas. To izcēlumi paliek '
            'piezīmēs.'
      : count % 10 == 1 && count % 100 != 11
      ? '$count fragmentam grāmatā vairs nav vietas. Tā izcēlums paliek '
            'piezīmē.'
      : '$count fragmentiem grāmatā vairs nav vietas. To izcēlumi paliek '
            'piezīmēs.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: “$quote”';

  @override
  String epubReviewQuotesKept(int count) =>
      'Citāti, ko mainījāt piezīmēs, tiek atstāti kā ir: $count';

  @override
  String epubReviewUnread(int count) =>
      'Piezīmes, kuras neizdevās nolasīt: $count. Saglabājot tiks mēģināts '
      'vēlreiz.';

  @override
  String get epubReviewTrash =>
      'Grāmata tādā veidā, kāda tā bija, tiek pārvietota uz konteineru, no '
      'kurienes varat to atjaunot.';

  @override
  String epubReviewSyncSize(String size) =>
      'Sinhronizācija vēlreiz nosūtīs visu failu ($size).';

  @override
  String get epubReviewNoTrash =>
      'Konteiners ir izslēgts: ceļa atpakaļ uz grāmatu, kāda tā bija, nav.';

  @override
  String get epubReviewNoTrashConfirm => 'Saglabāt bez ceļa atpakaļ';

  @override
  String get epubReviewCannot => 'Šo rindkopu nevar ierakstīt';

  @override
  String get epubReviewGoTo => 'Pāriet uz rindkopu';

  @override
  String get epubReviewSave => 'Saglabāt grāmatā';

  @override
  String get epubReviewDiscardAll => 'Atmest visu';

  @override
  String get epubReviewKeepWriting => 'Rakstīt tālāk';

  @override
  String get epubCoverMenu => 'Iestatīt vāku…';

  @override
  String get epubCoverTitle => 'Iestatīt vāku';

  @override
  String get epubCoverCurrent => 'Pašreizējais vāks';

  @override
  String get epubCoverNew => 'Jaunais vāks';

  @override
  String get epubCoverChoose => 'Izvēlēties attēlu…';

  @override
  String get epubCoverFromLibrary => 'No bibliotēkas…';

  @override
  String get epubCoverPaste => 'Ielīmēt attēlu';

  @override
  String get epubCoverLink => 'Attēla adrese';

  @override
  String get epubCoverClipboardEmpty => 'Starpliktuvē nav attēla.';

  @override
  String get epubCoverNotAPicture => 'Šis nav attēls, ko Niman var nolasīt.';

  @override
  String get epubCoverTooLarge => 'Šis attēls ir pārāk liels.';

  @override
  String get epubRewriteUnsaved =>
      'Šī grāmata tiek rediģēta vai tajā ir nesaglabātas izmaiņas. '
      'Saglabājiet vai atmetiet tās un pēc tam mēģiniet vēlreiz.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Pa to laiku grāmata diskā mainījās, un nekas netika ierakstīts. '
      'Mēģiniet vēlreiz.';

  @override
  String get epubCoverSet => 'Vāks iestatīts.';

  @override
  String get epubCoverSetTrash =>
      'Vāks iestatīts. Grāmata tādā veidā, kāda tā bija, ir atkritnē.';

  @override
  String get epubDetailsMenu => 'Rediģēt informāciju…';

  @override
  String get epubDetailsTitle => 'Rediģēt informāciju';

  @override
  String get epubDetailsTitleMissing => 'Grāmatai ir vajadzīgs nosaukums.';

  @override
  String get epubDetailsAddAuthor => 'Pievienot autoru';

  @override
  String get epubDetailsSortedAs => 'Kārtot kā';

  @override
  String get epubDetailsNumber => 'Numurs';

  @override
  String get epubDetailsNumberWrong =>
      'Ierakstiet skaitli, piemēram, 3 vai 2.5.';

  @override
  String get epubDetailsYear => 'Gads';

  @override
  String get epubDetailsYearWrong =>
      'Ierakstiet gadu ar cipariem, piemēram, 1923.';

  @override
  String get epubDetailsPublisher => 'Izdevējs';

  @override
  String get epubDetailsLanguageWrong =>
      'Ierakstiet valodas kodu, piemēram, lv, en vai pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifikators: $id';

  @override
  String get epubDetailsSubjects => 'Temati';

  @override
  String get epubDetailsAddSubject => 'Pievienot tematu';

  @override
  String get epubDetailsDescriptionNote =>
      'Šim aprakstam ir formatējums, kas zūd, ja to maināt.';

  @override
  String get epubDetailsSavedTrash =>
      'Saglabāts grāmatā. Grāmata tādā veidā, kāda tā bija, ir atkritnē.';

  @override
  String get epubContentsDamaged =>
      'Šīs grāmatas saturs ir failā ar kļūdām, un to nevar rediģēt.';

  @override
  String get epubContentsEdit => 'Rediģēt saturu';

  @override
  String get epubContentsNone => 'Šai grāmatai nav satura rādītāja.';

  @override
  String get epubContentsAddHere => 'Pievienot ierakstu šeit';

  @override
  String get epubContentsFind => 'Atrast virsrakstus tekstā';

  @override
  String get epubContentsNoHeadings =>
      'Tekstā nav virsrakstu, kuru vēl nebūtu saturā.';

  @override
  String get epubContentsNote =>
      'Ieraksta noņemšana nenoņem nodaļu: teksts, izcēlumi un saites paliek '
      'savās vietās.';

  @override
  String get epubContentsNotShown =>
      'Lasot netiek rādīts: tam nav nosaukuma vai nav, ko atvērt.';

  @override
  String get epubContentsFromText => 'No teksta';

  @override
  String get epubContentsDiffers =>
      'Šai grāmatai ir divi satura rādītāji, jaunākiem un vecākiem '
      'lasītājiem, un tie nesakrīt. Pēc saglabāšanas tie sakritīs.';

  @override
  String get epubContentsOnlyStart =>
      'Šajā nodaļā neko nevar atzīmēt, tāpēc ieraksts atver tās sākumu.';

  @override
  String get epubContentsEmpty =>
      'Satura rādītājā jābūt vismaz vienam ierakstam.';

  @override
  String epubContentsLevel(int level) => '$level. līmenis';

  @override
  String get shelfDescriptionMore => 'Rādīt vairāk';

  @override
  String get shelfDescriptionLess => 'Rādīt mazāk';

  @override
  String get epubReviewUnplacedNote => 'Nenovietots: paliek jūsu melnrakstā';

  @override
  String get epubReviewEmpty => 'Nav, ko saglabāt.';

  @override
  String get epubReviewBroken => 'Izmaiņas neizdevās pārskatīt.';

  @override
  String get epubReviewBrokenChanged =>
      'Grāmata diskā ir mainījusies. Atgriezieties redaktorā: grāmata tiks '
      'nolasīta atkārtoti.';

  @override
  String get epubSaving => 'Notiek saglabāšana…';

  @override
  String get epubSaved => 'Saglabāts grāmatā.';

  @override
  String get epubSaveChanged =>
      'Grāmata diskā mainījās, kamēr rakstījāt. Jūsu izmaiņas tika piemērotas '
      'tās jaunajam tekstam: pārskatiet tās un saglabājiet vēlreiz.';

  @override
  String get epubSaveUnverified =>
      'Jaunā grāmata neatbilda vecajai, tāpēc nekas netika mainīts.';

  @override
  String get epubSaveRefused =>
      'Šo grāmatu vairs nevar rediģēt, tāpēc nekas netika mainīts.';

  @override
  String get epubSaveUnwritable =>
      'Grāmatu neizdevās ierakstīt: nav vietas vai atļaujas. Nekas netika '
      'mainīts.';

  @override
  String get epubSaveStale =>
      'Teksts mainījās, kamēr tika pārbaudītas izmaiņas. Pārskatiet tās un '
      'saglabājiet vēlreiz.';

  @override
  String epubSavedNotesFailed(int count) =>
      'Grāmata saglabāta, bet neizdevās atjaunināt piezīmes: $count.';

  @override
  String get epubSaveTryAgain => 'Mēģināt vēlreiz';

  @override
  String get epubSaveUnexpected =>
      'Grāmatu neizdevās saglabāt. Nekas netika mainīts; sīkāka informācija '
      'ir žurnālā.';

  @override
  String get epubShowControlsHint => 'Rādīt vadīklas';
  @override
  String get epubStatusClockTitle => 'Laiks pilnekrānā';
  @override
  String get epubStatusBatteryTitle => 'Akumulators pilnekrānā';
  @override
  String get epubStatusSubtitle => 'Lasot grāmatu pilnekrānā';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Lasīt skaļi';
  @override
  String get readAloudFromHere => 'Lasīt skaļi no šejienes';
  @override
  String get readAloudStop => 'Pārtraukt lasīšanu';
  @override
  String get readAloudPrevious => 'Iepriekšējā rindkopa';
  @override
  String get readAloudNext => 'Nākamā rindkopa';
  @override
  String get readAloudPause => 'Pauze';
  @override
  String get readAloudResume => 'Turpināt';
  @override
  String readAloudSpeed(String speed) => 'Ātrums $speed';
  @override
  String get readAloudSpeedTitle => 'Ātrums';
  @override
  String get readAloudVoice => 'Balss';
  @override
  String get readAloudVoiceTitle => 'Balss un ātrums';
  @override
  String readAloudVoiceNumber(int n) => 'Balss $n';
  @override
  String get readAloudDefault => 'Noklusējuma balss';
  @override
  String get readAloudLanguage => 'Valoda';
  @override
  String get readAloudFromBook => 'no grāmatas';
  @override
  String get readAloudOnDevice => 'ierīcē';
  @override
  String get readAloudNeedsNetwork => 'vajag tīklu';
  @override
  String readAloudListen(String voice) => 'Klausīties: $voice';
  @override
  String get readAloudSettings => 'Teksta pārveides runā iestatījumi';
  @override
  String get readAloudBackToVoice => 'Atpakaļ pie balss';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · $paragraph. rindkopa no $paragraphs';
  @override
  String get readAloudPaused => 'Pauzēts';
  @override
  String get readAloudDeviceVoice => 'ierīces balss';
  @override
  String readAloudNoVoiceTitle(String language) =>
      'Nav balss valodai: $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Šī grāmata ir valodā $language, bet ierīcei nav tai balss. Varat to '
      'instalēt sistēmas teksta pārveides runā iestatījumos vai lasīt ar '
      'noklusējuma balsi.';
  @override
  String get readAloudUseDefault => 'Izmantot noklusējuma balsi';
  @override
  String get readAloudInstallVoice => 'Instalēt balsi';
  @override
  String get readAloudSample => 'Lūk, kā lasa šī balss.';
  @override
  String get readAloudChannel => 'Lasīšana skaļi';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Saites formāts';
  @override
  String get linkTypeSubtitle => 'Ko saites poga ieraksta redaktorā';
  @override
  String get linkTypeWikilink => 'Viki saite';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle =>
      'Atjaunināt saites pēc pārdēvēšanas vai pārvietošanas';
  @override
  String get linkUpdateSubtitle =>
      'Kas notiek ar saitēm uz pārdēvētu vai pārvietotu piezīmi vai mapi';
  @override
  String get linkUpdateAutomatic => 'Automātiski';
  @override
  String get linkUpdateAsk => 'Jautāt katru reizi';
  @override
  String get linkUpdateNever => 'Nekad';
  @override
  String get linkUpdateAskTitle => 'Vai atjaunināt saites?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Piezīmes, kas saista ar pārvietoto: $notes. Vai atjaunināt to saites?';
  @override
  String get linkUpdateConfirm => 'Atjaunināt';
  @override
  String get linkUpdateKeep => 'Atstāt kā ir';
  @override
  String get newItemLocationTitle => 'Jaunu piezīmju un mapju izveide';
  @override
  String get newItemLocationRoot => 'Bibliotēkes saknē';
  @override
  String get newItemLocationOpenNote => 'Atvērtās piezīmes mapē';
  @override
  String get indentWidthTitle => 'Ielādes platums';
  @override
  String get indentWidthSubtitle =>
      'Atstarpju skaits, kas tiek pievienots katram ielādes līmenim '
      'redaktorā';
  @override
  String get languageTitle => 'Valoda';
  @override
  String get languageSubtitle => 'Pašas programmas teksta valoda';
  @override
  String get languageSystem => 'Sistēma';
  @override
  String get weekStartTitle => 'Nedēļas pirmā diena';
  @override
  String get weekStartSubtitle =>
      'No kuras dienas kalendāri sāk nedēļu. Pēc noklusējuma sistēmas; šeit '
      'izvēlētā diena attiecas uz visām bibliotēkas ierīcēm.';
  @override
  String get weekStartSystem => 'Sistēma';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Pievienot elementu';
  @override
  String get listAddTooltip => 'Pievienot elementu';
  @override
  String get listEmpty => 'Vēl nav elementu';
  @override
  String get listDragHandleLabel => 'Mainīt elementa secību';
  @override
  String get shoppingListName => 'Iepirkumu saraksts';
  @override
  String get checklistName => 'Kontrolsaraksts';
  @override
  String get shoppingQuantityLabel => 'Daudzums';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Vēl nav ierakstu';
  @override
  String get audioRecord => 'Ierakstīt';
  @override
  String get audioStop => 'Apturēt';
  @override
  String get audioPlay => 'Atskaņot';
  @override
  String get audioDelete => 'Dzēst ierakstu';
  @override
  String get audioImport => 'Importēt audio failu';
  @override
  String get audioRecording => 'Notiek ierakstīšana…';
  @override
  String get audioPermissionDenied =>
      'Nav atļaujas izmantot mikrofonu — tā nepieciešama ierakstīšanai.';
  @override
  String get newAudioNoteTitle => 'Jauna balss piezīme';
  @override
  String get newAudioNoteDefault => 'Mans ieraksts';
  @override
  String get showAudioTooltip => 'Rādīt ierakstus';
  @override
  String get audioMessageHint => 'Uzrakstiet piezīmi…';
  @override
  String get audioSend => 'Sūtīt';
  @override
  String get audioRename => 'Pārsaukt ierakstu';
  @override
  String get audioDescriptionHint => 'Aprakstiet šo ierakstu…';
  @override
  String get audioEditDescription => 'Rediģēt aprakstu';
  @override
  String get audioCopyDescription => 'Kopēt aprakstu';
  @override
  String get audioDescriptionCopied => 'Apraksts nokopēts';
  @override
  String get audioDeleteNote => 'Dzēst piezīmi';
  @override
  String get audioEditNote => 'Rediģēt piezīmi';
  @override
  String get audioPause => 'Pauze';
  @override
  String get audioSpeed => 'Atskaņošanas ātrums';
  @override
  String get audioEditTitle => 'Rediģēt nosaukumu';
  @override
  String get audioTitleHint => 'Ieraksta nosaukums…';
  @override
  String audioUntitled(int n) => 'Ieraksts $n';
  @override
  String get audioMoreActions => 'Citas darbības';
  @override
  String get audioDiscardRecording => 'Atmest ierakstu';
  @override
  String get audioPauseRecording => 'Pauzēt ierakstīšanu';
  @override
  String get audioResumeRecording => 'Turpināt ierakstīšanu';
  @override
  String get audioRecordingPaused => 'Pauzēts';
  @override
  String get audioSavingRecording => 'Saglabā…';

  @override
  String get audioSlideUpToLock => 'Pavelciet uz augšu, lai aizslēgtu';
  @override
  String get audioPlayFailed => 'Neizdevās atskaņot audio';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Ātrā piezīme';
  @override
  String get trayOpen => 'Atvērt Niman';
  @override
  String get trayQuit => 'Iziet';
  @override
  String get closeToTrayTitle => 'Aizvērt uz paziņojumu joslu';
  @override
  String get closeToTraySubtitle =>
      'Loga × paslēpj Niman un atstāj to darboties, tāpēc atgādinājumi '
      'joprojām pienāk. Iziet var no ikonas izvēlnes.';
  @override
  String get shortcutNewTodo => 'Jauns uzdevums';
  @override
  String get shortcutNewNote => 'Jauna piezīme';
  @override
  String get shortcutNewList => 'Jauns saraksts';
  @override
  String get shortcutNewAudio => 'Jauna balss piezīme';
  @override
  String get shortcutToggleSidebar => 'Rādīt vai paslēpt filtru';
  @override
  String get shortcutCloseTab => 'Aizvērt pašreizējo piezīmi';
  @override
  String get shortcutReopenTab => 'Atvērt aizvērto cilni vēlreiz';
  @override
  String get shortcutNextTab => 'Nākamā atvērtā piezīme';
  @override
  String get shortcutPreviousTab => 'Iepriekšējā atvērtā piezīme';
  @override
  String get shortcutNoteBack => 'Atpakaļ';
  @override
  String get shortcutNoteForward => 'Uz priekšu';
  @override
  String get shortcutEditorSection => 'Redaktorā';
  @override
  String get shortcutFormatSection => 'Formatējums';
  @override
  String get shortcutCursorSection => 'Kursors un atlase';
  @override
  String get cursorWordLeft => 'Vārds pa kreisi';
  @override
  String get cursorWordRight => 'Vārds pa labi';
  @override
  String get cursorRowStart => 'Parādītās rindas sākums';
  @override
  String get cursorRowEnd => 'Parādītās rindas beigas';
  @override
  String get cursorLineStart => 'Rindas sākums';
  @override
  String get cursorLineEnd => 'Rindas beigas';
  @override
  String get cursorNoteStart => 'Piezīmes sākums';
  @override
  String get cursorNoteEnd => 'Piezīmes beigas';
  @override
  String get cursorParagraphUp => 'Iepriekšējā rindkopa';
  @override
  String get cursorParagraphDown => 'Nākamā rindkopa';
  @override
  String get cursorPageUp => 'Lapa uz augšu';
  @override
  String get cursorPageDown => 'Lapa uz leju';
  @override
  String get cursorDeleteWordBefore => 'Dzēst vārdu pirms';
  @override
  String get cursorDeleteWordAfter => 'Dzēst vārdu pēc';
  @override
  String get cursorDeleteToLineStart => 'Dzēst līdz rindas sākumam';
  @override
  String get cursorDeleteToLineEnd => 'Dzēst līdz rindas beigām';
  @override
  String cursorSelect(String what) => 'Atlasīt: $what';
  @override
  String get shortcutFind => 'Meklēt';
  @override
  String get shortcutReplace => 'Meklēt un aizstāt';
  @override
  String get shortcutSavingNote =>
      'Izmēnas tiek saglabātas automātiski, tāpēc saglabāšanas saīsinājuma '
      'nav.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Ielādē…';
  @override
  String get noteStatusSaving => 'Saglabā…';
  @override
  String get noteStatusUnsaved => 'Nesaglabāts';
  @override
  String get noteStatusSaved => 'Saglabāts';
  @override
  String get noteStatusError => 'Kļūda';
  @override
  String get noteStatusSaveFailed => 'Nav saglabāts · mēģināt vēlreiz';
  @override
  String get noteSaveFailedSnack =>
      'Piezīmi neizdevās saglabāt. Niman mēģinās vēlreiz.';
  @override
  String get noteStatusGone => 'Nav diskā · saglabāt vēlreiz';
  @override
  String get noteGoneSnack =>
      'Šīs piezīmes diskā vairs nav. Tās teksts ir saglabāts šeit — '
      'pieskarieties statusam, lai saglabātu vēlreiz.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Neizdevās saglabāt „$name”. Tās teksts ir saglabāts atmiņā.';
  @override
  String get noteChangedOnDisk =>
      'Cita programma mainīja šo piezīmi. Šī versija ir saglabāta vēsturē.';
  @override
  String get noteNotText =>
      'Šis fails nav teksta piezīme, tāpēc Niman to šeit nevar parādīt.';
  @override
  String get noteReadAsWindows1252 =>
      'Šis fails nav UTF-8, tāpēc tas tika nolasīts kā Windows-1252. '
      'Saglabājot tas tiks ierakstīts UTF-8 formātā.';
  @override
  String get noteLoadFailed => 'Šo piezīmi neizdevās atvērt.';
  @override
  String get noteLoadMissing => 'Šīs piezīmes faila diskā vairs nav.';
  @override
  String get noteLoadDenied => 'Niman nav atļaujas lasīt šo piezīmi.';
  @override
  String get noteLoadLocked =>
      'Šo piezīmi izmanto cita programma. Mēģiniet vēlreiz pēc brīža.';
  @override
  String wordCount(int count) =>
      count % 10 == 0 || (count % 100 >= 11 && count % 100 <= 19)
      ? '$count vārdu'
      : count % 10 == 1 && count % 100 != 11
      ? '$count vārds'
      : '$count vārdi';
  @override
  String wordGoalTooltip(int count, int goal) => 'Vārdu mērķis: $count / $goal';
  @override
  String get outlineTooltip => 'Struktūra';
  @override
  String get outlineNoHeadings => 'Nav virsrakstu';
  @override
  String get outlineNoTitle => '(bez virsraksta)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Treļns';
  @override
  String get toolbarItalic => 'Slīps';
  @override
  String get toolbarStrikethrough => 'Nodzīsvilkt';

  @override
  String get toolbarHighlight => 'Izcelts';
  @override
  String get toolbarSuperscript => 'Augšindekss';
  @override
  String get toolbarUnderline => 'Nospīdēt';
  @override
  String get toolbarLink => 'Saite';
  @override
  String get toolbarCode => 'Koda bloks';
  @override
  String get toolbarImage => 'Ievietot attēlu';
  @override
  String get toolbarTable => 'Tabula';

  @override
  String get toolbarColumns => 'Kolonnas';

  @override
  String get columnsLeft => 'Kreisā kolonna';

  @override
  String get columnsRight => 'Labā kolonna';
  @override
  String get tableRow => 'Rinda';
  @override
  String get tableColumn => 'Kolonna';
  @override
  String get tableAddRowAbove => 'Ievietot rindu virs';
  @override
  String get tableAddRowBelow => 'Ievietot rindu zem';
  @override
  String get tableMoveRowUp => 'Pārvietot rindu augšup';
  @override
  String get tableMoveRowDown => 'Pārvietot rindu lejup';
  @override
  String get tableDuplicateRow => 'Dublēt rindu';
  @override
  String get tableDeleteRow => 'Dzēst rindu';
  @override
  String get tableAddColumnLeft => 'Ievietot kolonnu pa kreisi';
  @override
  String get tableAddColumnRight => 'Ievietot kolonnu pa labi';
  @override
  String get tableMoveColumnLeft => 'Pārvietot kolonnu pa kreisi';
  @override
  String get tableMoveColumnRight => 'Pārvietot kolonnu pa labi';
  @override
  String get tableAlignLeft => 'Līdzināt pa kreisi';
  @override
  String get tableAlignCenter => 'Centrēt';
  @override
  String get tableAlignRight => 'Līdzināt pa labi';
  @override
  String get tableDuplicateColumn => 'Dublēt kolonnu';
  @override
  String get tableDeleteColumn => 'Dzēst kolonnu';
  @override
  String get tableSortAscending => 'Kārtot pēc kolonnas (A → Z)';
  @override
  String get tableSortDescending => 'Kārtot pēc kolonnas (Z → A)';
  @override
  String get tableAddRow => 'Pievienot rindu';
  @override
  String get tableAddColumn => 'Pievienot kolonnu';
  @override
  String get cheatsheetTitle => 'Markdown špikeris';
  @override
  String get cheatsheetCopy => 'Kopēt';
  @override
  String get cheatsheetCopied => 'Nokopēts';
  @override
  String get copyCode => 'Kopēt kodu';
  @override
  String get codeCopied => 'Kods nokopēts';
  @override
  String get cheatsheetInsert => 'Ievietot piezīmē';
  @override
  String get cheatHeadings => 'Virsraksti';
  @override
  String get cheatEmphasis => 'Treknraksts, slīpraksts, pārsvītrots';
  @override
  String get cheatHtmlFormats => 'Pasvītrots, augšraksts, apakšraksts';
  @override
  String get cheatLists => 'Saraksti';
  @override
  String get cheatChecklists => 'Kontrolsaraksti';
  @override
  String get cheatQuotes => 'Citāti';

  @override
  String get cheatCallouts => 'Izcelti bloki';
  @override
  String get cheatLinks => 'Saites';
  @override
  String get cheatWikilinks => 'Saites uz piezīmēm';
  @override
  String get cheatEmbeds => 'Attēli un iegulumi';
  @override
  String get cheatTags => 'Birkas';
  @override
  String get cheatInlineCode => 'Kods teikumā';
  @override
  String get cheatCodeBlocks => 'Koda bloki';
  @override
  String get cheatMath => 'Matemātika';
  @override
  String get cheatTables => 'Tabulas';

  @override
  String get cheatColumns => 'Kolonnas';
  @override
  String get cheatFootnotes => 'Vēres';
  @override
  String get cheatRule => 'Horizontāla līnija';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB metadati';
  @override
  String get cheatTemplates => 'Veidņu vietturi';
  @override
  String get menuAddLink => 'Pievienot saiti';
  @override
  String get menuAddExternalLink => 'Pievienot ārēju saiti';
  @override
  String get menuOpenLink => 'Atvērt saiti';
  @override
  String get menuCopyLink => 'Kopēt saiti';
  @override
  String get menuFormat => 'Formāts';
  @override
  String get menuParagraph => 'Rindkopa';
  @override
  String get menuInsert => 'Ievietot';
  @override
  String get menuBody => 'Pamatteksts';
  @override
  String get formatSubscript => 'Apakšraksts';
  @override
  String get formatInlineCode => 'Kods';
  @override
  String get insertFootnote => 'Vēre';
  @override
  String get insertCallout => 'Izcelts bloks';
  @override
  String get insertRule => 'Horizontāla līnija';
  @override
  String get insertCodeBlock => 'Koda bloks';
  @override
  String get insertMathBlock => 'Matemātikas bloks';
  @override
  String get menuHeadingWord => 'Virsraksts';
  @override
  String get toolbarHeading => 'Virsraksts';
  @override
  String get toolbarList => 'Saraksts';
  @override
  String get toolbarOrderedList => 'Numurēts saraksts';
  @override
  String get toolbarChecklist => 'Kontrolsaraksts';
  @override
  String get toolbarQuote => 'Citāts';
  @override
  String get toolbarIndent => 'Ielāde';
  @override
  String get toolbarOutdent => 'Atcelt ielādi';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Rīki';
  @override
  String get formatPanelOpen => 'Formatēšanas panelis';
  @override
  String get toolbarInlineMath => 'Formula rindā';
  @override
  String get toolbarEmbedNote => 'Iegult piezīmi';
  @override
  String get formatPanelBack => 'Atpakaļ uz tastatūru';
  @override
  String get formatPanelBody => 'Teksts';
  @override
  String get formatPanelImage => 'Attēls';
  @override
  String get formatPanelNoImage => 'Ārpus bibliotēkas nav kur kopēt attēlu';
  @override
  String get editorToolsTitle => 'Redaktora rīki';
  @override
  String get toolCountListTitle => 'Saskaitīt sarakstu';
  @override
  String get toolCountListSubtitle =>
      'Saskaita to, ko rindas uzskaita, kā atzīmju sarakstu';
  @override
  String get toolCountListNeedsList =>
      'Šajā piezīmē nav saraksta, ko saskaitīt';
  @override
  String get tallySourceLabel => 'Saraksts';
  @override
  String get tallyCutLabel => 'Lasīt katru rindu kā';
  @override
  String get tallyCutDash => 'Vārds - vērtības';
  @override
  String get tallyCutColon => 'Vārds: vērtības';
  @override
  String get tallyCutCommas => 'Ar komatu atdalītas vērtības';
  @override
  String get tallyCutWhole => 'Visa rinda kā viena vērtība';
  @override
  String get tallySortLabel => 'Kārtība';
  @override
  String get tallySortCount => 'Vispirms biežākie';
  @override
  String get tallySortAlphabetical => 'Alfabēta secībā';
  @override
  String get tallySortFirstSeen => 'Saraksta secībā';
  @override
  String get tallyInsert => 'Ievietot';
  @override
  String get tallyUpdate => 'Atjaunināt';
  @override
  String get tallyNothingToCount => 'Šeit nav ko skaitīt';
  @override
  String get headingDialogTitle => 'Virsraksta līmenis';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Redaktora rīku josla';
  @override
  String get toolbarSettingsHint =>
      'Velciet, lai mainītu secību; acs rāda vai paslēpj pogu.';
  @override
  String get toolbarShowButton => 'Rādīt';
  @override
  String get toolbarHideButton => 'Paslēpt';
  @override
  String get toolbarResetOrder => 'Atjaunot noklusēto';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Rādīt priekšskatījumu';
  @override
  String get showEditorTooltip => 'Rādīt redaktoru';
  @override
  String get noteModeEdit => 'Rediģēt';
  @override
  String get noteModeRead => 'Lasīt';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Meklēt piezīmēs';
  @override
  String get searchModeWords => 'Vārdi';
  @override
  String get searchModeContains => 'Satur';
  @override
  String get searchEmptyHint =>
      'Raksti, lai meklētu bibliotēkā. Pievieno filtrus, piemēram, #cilpa, '
      'in:mape vai status:draft; poga ? parāda sintaksi';
  @override
  String get searchTooShortHint => 'Rakstiet vismaz 2 rakstzīmes';
  @override
  String get searchBooksTitle => 'Meklēt PDF failos un grāmatās';
  @override
  String get searchBooksSubtitle =>
      'Fonā nolasa bibliotēkas PDF un EPUB failu tekstu, lai '
      'meklēšana to varētu atrast. Tas aizņem no minūtēm līdz '
      'stundām, un vārdi tiek glabāti failā tikai šajā ierīcē.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Izlasītās grāmatas: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Nevarēja nolasīt: $count';
  @override
  String get searchBooksNone => 'Bibliotēkā nav PDF vai EPUB failu';
  @override
  String get searchNoMatches => 'Nav rezultātu';
  @override
  String get searchLoadMore => 'Rādīt vairāk';
  @override
  String get searchFiltersTooltip => 'Filtri';
  @override
  String get searchFilterTag => 'Cilpa';
  @override
  String get searchFilterFolder => 'Mape';
  @override
  String get searchFilterModifiedSince => 'Mainīts kopš';
  @override
  String get searchFilterModifiedBefore => 'Mainīts pirms';
  @override
  String get searchFilterCreatedSince => 'Izveidots kopš';
  @override
  String get searchFilterCreatedBefore => 'Izveidots pirms';
  @override
  String get searchFilterHasLinks => 'Ir saites';
  @override
  String get searchFilterHasTasks => 'Ir nepabeigti uzdevumi';
  @override
  String get searchFilterType => 'Piezīmes veids';
  @override
  String get searchFilterLinksTo => 'Saistās ar';
  @override
  String get searchOrderRelevance => 'Atbilstība';
  @override
  String get searchHelpTitle => 'Meklēšanas sintakse';
  @override
  String get searchHelpWords => 'Abi vārdi; pēdējais arī kā vārda sākums';
  @override
  String get searchHelpPhrase => 'Precīza frāze';
  @override
  String get searchHelpNot => 'Bez vārda';
  @override
  String get searchHelpOr => 'Viens vai otrs (OR ar lielajiem burtiem)';
  @override
  String get searchHelpTag => 'Ir cilpa';
  @override
  String get searchHelpField => 'Frontmatter lauks (der arī status = draft)';
  @override
  String get searchHelpFolder => 'Mapes iekšienē';
  @override
  String get searchHelpDates =>
      'Mainīts vai izveidots: gads, mēnesis vai diena, ar > < >= <=';
  @override
  String get searchHelpCompare =>
      'piezīmes pēc īpašības skaitļa vai datuma, arī 18..30';
  @override
  String get searchHelpSort => 'īpašības secībā; ar mīnusu lielākās vispirms';
  @override
  String get searchHelpLinks => 'Ir saite uz citu piezīmi';
  @override
  String get searchHelpType => 'Šāda veida piezīmes';
  @override
  String get searchHelpLinksTo => 'Piezīmes, kas saistās ar piezīmi';
  @override
  String get searchHelpNotes =>
      'OR savieno divus vārdus vai divus filtrus; starp vārdu un filtru tas ir '
      'tikai vārds OR.';
  @override
  String get searchInFolderAction => 'Meklēt šajā mapē';
  @override
  String get searchRecentTitle => 'Nesenie meklējumi';
  @override
  String get searchSavedTitle => 'Saglabātie meklējumi';
  @override
  String get searchRemoveRecent => 'Noņemt no nesenajiem meklējumiem';
  @override
  String get searchSaveQuery => 'Saglabāt šo meklējumu';
  @override
  String get searchUnsaveQuery => 'Noņemt no saglabātajiem meklējumiem';
  @override
  String get searchSavedMoveToTop => 'Pārvietot uz augšu';
  @override
  String get searchStop => 'Apturēt';
  @override
  String searchScanning(int scanned, int total) =>
      'Meklēšana… $scanned no $total piezīmēm';
  @override
  String searchShowingFirst(int shown, int total) => 'Pirmie $shown no $total';
  @override
  String searchTasksAndEvents(int count) => 'Uzdevumi un notikumi · $count';
  @override
  String searchInBooks(int count) => 'Grāmatās · $count';
  @override
  String searchBookPage(String page) => 'Lappuse $page';
  @override
  String searchNotes(int count) => 'Piezīmes · $count';
  @override
  String searchMatches(int count) => 'Atbilstības: $count';
  @override
  String searchMatchesAtLeast(int count) => 'Atbilstības: $count+';
  @override
  String get searchMatchesFurther => 'Atbilstības tālāk';
  @override
  String get searchLookingInIndex => 'Meklē indeksa vārdos…';
  @override
  String get searchInsideWords =>
      'Veselu vārdu nav — rāda sakritības vārdu iekšpusē';
  @override
  String get searchNoWholeWords => 'Veselu vārdu nav';
  @override
  String get searchInsideWordsScan =>
      'Meklēt vārdu iekšpusē (nolasa visas piezīmes)';
  @override
  String searchDidYouMean(String text) => 'Vai jūs domājāt $text?';
  @override
  String searchGoal(String scope) => 'Mērķis: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Aizstāt…';
  @override
  String get replaceInNoteAction => 'Aizstāt šajā piezīmē…';
  @override
  String get replaceInThisNote => 'Aizstāt šajā piezīmē';
  @override
  String get replaceWithLabel => 'Aizstāt ar';
  @override
  String get replaceCaseSensitive => 'Atšķirt lielos un mazos burtus';
  @override
  String get replaceWholeWordsHint =>
      'aizstājami tikai precīzi visu vārdu sakritījumi';
  @override
  String get replaceConfirm => 'Aizstāt';
  @override
  String get replaceCancel => 'Aizvērt';
  @override
  String get replaceUnavailable => 'Aizstāšana pašlaik nav pieejama';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'tiek aizvietots katrs teksta gadījums, arī vārdu iekšpusē';
  @override
  String get replaceRegexHint =>
      r'izteiksme tiek lasīta rindu pa rindai; $1 ievieto grupu';
  @override
  String replaceRegexInvalid(String message) => 'Nederīga izteiksme: $message';

  @override
  String get replaceRegexEmpty =>
      'Izteiksme var neatbilst nevienam tekstam un aizvietotu visur: '
      'izveidojiet to tā, lai tā atbilstu kādam tekstam';
  @override
  String replaceScopeCapped(int count) =>
      'pirmajās $count atrastajās piezīmēs: priekšskatījums tur apstājas, '
      'aizvietošana skar katru piezīmi';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Meklēt piezīmē';
  @override
  String get editorFindHint => 'Meklēt';
  @override
  String get editorReplaceHint => 'Aizstāt';
  @override
  String get editorFindCaseTooltip => 'Atšķirt lielos un mazos burtus';
  @override
  String get editorFindWholeWordTooltip => 'Veseli vārdi';
  @override
  String get editorFindRegexTooltip => 'Regulārā izteiksme';
  @override
  String get editorFindInSelectionTooltip => 'Atlasē';
  @override
  String get editorFindPreserveCaseTooltip => 'Saglabāt burtu reģistru';
  @override
  String get editorFindInvalidPattern => 'Nederīgs šablons';
  @override
  String get editorFindPreviousTooltip => 'Iepriekšējais rezultāts';
  @override
  String get editorFindNextTooltip => 'Nākamais rezultāts';
  @override
  String get editorFindCloseTooltip => 'Aizvērt meklēšanu';
  @override
  String get readerFindListTooltip => 'Visas atbilsmes';
  @override
  String get readerContentsFilter => 'Filtrēt nosaukumus';
  @override
  String get editorFindReplaceModeTooltip => 'Aizstāšanas režīms';
  @override
  String get editorReplaceOneTooltip => 'Aizstāt šo rezultātu';
  @override
  String get editorReplaceAllTooltip => 'Aizstāt visus rezultātus';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Cilpes';
  @override
  String get tagsTitle => 'Cilpes';
  @override
  String get tagsEmpty =>
      'Vēl nav cilpu — pievienojiet piezīmē #cilpe vai frontmatterā cilpes';
  @override
  String get tagsBackTooltip => 'Atpakaļ uz meklēšanu';
  @override
  String get tagsNotesEmpty => 'Nav piezīmes ar šo cilpi';
  @override
  String tagsNotesCapped(int limit) =>
      'Tiek rādītas tikai pirmās $limit — meklējiet, lai ierobežotu';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Pārdēvēt tagu';
  @override
  String get tagRenameField => 'Jaunais nosaukums';
  @override
  String tagRenameCount(int notes) => 'Tiks pārrakstītas $notes piezīmes';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag jau pastāv: abi tagi tiks apvienoti';
  @override
  String get tagRenameMergeAction => 'Apvienot';
  @override
  String get tagRenameInvalid =>
      'Tags sastāv no burtiem, cipariem, _ un -, daļu starpā /';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Pārdēvēts par #$tag piezīmēs: $notes';
  @override
  String tagRenameFailed(int failed) => ' ($failed nevarēja ierakstīt)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Virsraksts "$from" tagad ir "$to": atjaunināt saites $notes piezīmēs?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      'Pārdēvēti virsraksti ($headings): atjaunināt saites $notes piezīmēs?';
  @override
  String get headingLinksUpdate => 'Atjaunināt saites';
  @override
  String headingLinksDone(int notes) => 'Saites atjauninātas $notes piezīmēs';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Pieminējumi bez saites';
  @override
  String get unlinkedMentionsEmpty =>
      'Neviena cita piezīme nepiemin šo bez saites';
  @override
  String get unlinkedMentionsLink => 'Saistīt';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Saite netika atrasta';
  @override
  String get headingNotFoundTitle => 'Virsraksts netika atrasts';
  @override
  String get blockNotFoundTitle => 'Bloks netika atrasts';
  @override
  String get ambiguousLinkTitle => 'Vairākas piezīmes atbilst';
  @override
  String get linksToNoteTitle => 'Saites uz šo piezīmi';
  @override
  String get linksToNoteEmpty => 'Neviena piezīme vēl nesaistās ar šo';
  @override
  String get linksToNoteEmbed => 'iegulta';
  @override
  String get linksToNoteFurther => 'Minēts tālāk';
  @override
  String linksUpdating(int done, int total) =>
      'Atjaunina saites: $done no $total';
  @override
  String get openLinkFailed => 'Nevarēja atvērt saiti';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Piezīme neeksistē';
  @override
  String missingNoteDialogBody(String path) => 'Izveidot „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Pabeigti';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Visi datumi';
  @override
  String get todoFilter => 'Filtrēt';
  @override
  String get todoNoTokens => 'Šajā sarakstā nav žetonu';
  @override
  String get todoEmptyOpen => 'Vēl nav atvērtu uzdevumu';
  @override
  String get todoEmptyFiltered => 'Neviens uzdevums neattiecas';
  @override
  String get todoTitle => 'Uzdevumi';
  @override
  String get todoAddTooltip => 'Pievienot uzdevumu';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt formāts';
  @override
  String get todoHelpTooltip => 'Informācija par formātu';
  @override
  String get todoHelpIntro =>
      'Jūsu uzdevumi ir parasts teksta fails, viens uzdevums rindā. Niman '
      'raksta sintaksi jūsu vietā, bet failu var rediģēt jebkurā redaktorā, '
      'un Niman to atkal izlasīs.';
  @override
  String get todoHelpFilesTitle => 'Divi faili';
  @override
  String get todoHelpFilesBody =>
      'Atvērti uzdevumi dzīvo todo.txt bibliotēkas saknē. Pabeidzot vienu, '
      'rinda tiek pārvietota uz done.txt, lai todo.txt paliktu īss. Pabeigta '
      'rinda, kas atkal nonāk todo.txt, Niman arhivē nākamajā failu '
      'lasīšanā.';
  @override
  String get todoHelpLineTitle => 'Rindas anatomija';
  @override
  String get todoHelpLineBody =>
      'Viss, kas ir pirms apraksta, ir izvēles un tam jābūt šajā secībā:';
  @override
  String get todoHelpDoneBody =>
      'Atzīmē uzdevumu kā pabeigtu. Niman to pievieno, kad jūs pārbaudāt '
      'lauku.';
  @override
  String get todoHelpPriority => '(A)–(Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioritāte. A ir augstākā. Tiek rādīta kā emblema sarakstā.';
  @override
  String get todoHelpDatesBody =>
      'Termiņš, pēc tam izveidošanas datums. Ar vienu datumu tas ir '
      'izveidošanas datums, ja rinda nesākas ar x.';
  @override
  String get todoHelpTokensTitle => 'Projekti, konteksti un cilpes';
  @override
  String get todoHelpTokensBody =>
      'Jebkurš vārds aprakstā ar kādu no šīm priekšlikumiem kļūst par '
      'filtrējamu cilpi. Nekas nav iepriekš definēts: žetons eksistē, kamēr '
      'to neraksta.';
  @override
  String get todoHelpProjectBody =>
      'Kurai projektam uzdevums pieder, piemēram, +virtuve vai +darbs.';
  @override
  String get todoHelpContextBody =>
      'Kur vai kā to izdarīt, piemēram, @mājās vai @satikšanās.';
  @override
  String get todoHelpHashtagBody =>
      'Brīva cilpe tam, ko pārējie divi nepaklāj.';
  @override
  String get todoHelpTagsTitle => 'Datumi un atgādinājumi';
  @override
  String get todoHelpTagsBody =>
      'Šīs ir atslēga:vērtība cilpes. Niman tās raksta no uzdevuma dialoga '
      'un lasa tās jebkurā vietā, kur tās parādās rindā.';
  @override
  String get todoHelpDueBody =>
      'Termiņš. Vada emblemas krāsu un datuma filtrus.';
  @override
  String get todoHelpRemBody =>
      'Kad jānosūta ziņojums, jūsu laika joslā. Palaižas, kad ekrāns ir '
      'izslēgts un programma ir aizvērts.';
  @override
  String get todoHelpRemDesktop =>
      'Datorā Nimanam jādarbojas, kad laiks ir pienācis: atgādinājums tiek '
      'rādīts, kamēr programma ir atvērta, un nekas nenotiek, kad tā ir '
      'aizvērts.';
  @override
  String get todoHelpOtherBody =>
      'Tas tiek saglabāts tieši tā, kā tas ir uzrakstīts, lai citu todo.txt '
      'programmu cilpes izdzīvotu ceļu. Niman tos neizlieto, rec: included: '
      'atkārtojošs uzdevums vēl neatkārtojas.';
  @override
  String get todoHelpEditTitle => 'Rediģēšana ārpus Nimana';
  @override
  String get todoHelpEditBody =>
      'Rindas, kuras jūs nešķērsojat, tiek saglabātas baitu pa baitu. Niman '
      'pārraksta tikai to rindu kanoniskajā secībā, un pārējā faila daļa '
      'paliek neskartra.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Pievienot uzdevumu';
  @override
  String get todoEditTitle => 'Rediģēt uzdevumu';
  @override
  String get todoDescriptionHint => 'Apraksts';
  @override
  String get todoCancel => 'Atcelt';
  @override
  String get todoSave => 'Saglabāt';
  @override
  String get todoEditAction => 'Rediģēt';
  @override
  String get todoDeleteAction => 'Dzēst';
  @override
  String get todoSetDue => 'Iestatīt termiņu';
  @override
  String get todoDueTomorrow => 'Rīt';
  @override
  String get todoDueNextWeek => 'Pēc nedēļas';
  @override
  String get todoPickDate => 'Izvēlēties datumu…';
  @override
  String get todoQuickAddHint =>
      'Pievienot uzdevumu — +projekts @konteksts due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Termiņš ir pārgājis';
  @override
  String get todoDueToday => 'Šodien';
  @override
  String get todoDueNext7 => 'Nākošās 7 dienas';
  @override
  String get todoDueNoDate => 'Bez datuma';
  @override
  String get todoSectionLater => 'Vēlāk';
  @override
  String todoSectionPriority(String letter) => 'Prioritāte $letter';
  @override
  String get todoSectionNoPriority => 'Bez prioritātes';
  @override
  String get todoClearFilters => 'Notīrīt';
  @override
  String todoFilteredCount(int shown, int total) => '$shown no $total';
  @override
  String todoFilterActive(int count) => 'Filtrēt · $count';
  @override
  String todoDoneOn(String date) => 'Pabeigts $date';
  @override
  String get todoRowDue => 'Termiņš';
  @override
  String get todoRowDueToday => 'Termiņš šodien';
  @override
  String get todoSortTooltip => 'Kārtot';
  @override
  String get todoSortDue => 'Termiņa datums';
  @override
  String get todoSortPriority => 'Prioritāte';
  @override
  String get todoSortCreation => 'Izveidošanas datums';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Nav';
  @override
  String get todoMorePriorities => 'Vairāk…';
  @override
  String get todoPriorityTitle => 'Prioritāte';
  @override
  String get todoNoDueDate => 'Bez termiņa';
  @override
  String get todoNoReminder => 'Bez atgādinājuma';
  @override
  String get todoAddProject => '+ Projekts';
  @override
  String get todoAddContext => '@ Konteksts';
  @override
  String get todoAddHashtag => '# Cilpe';
  @override
  String get todoColumnProjects => 'Projekti';
  @override
  String get todoColumnContexts => 'Konteksti';
  @override
  String get todoColumnTags => 'Birkas';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Uzdevumu atgādinājumi';
  @override
  String get todoReminderChannelDescription =>
      'Plānoti ziņojumi uzdevumiem ar atgādinājuma laiku.';
  @override
  String get todoReminderBody => 'Uzdevuma atgādinājums';
  @override
  String get todoReminderFallbackTitle => 'Uzdevuma atgādinājums';
  @override
  String get todoReminderBlocked =>
      'Ziņojumi ir izslēgti, tāpēc atgādinājumi netiks rādīti.';
  @override
  String get todoReminderBattery =>
      'Akumulatora optimizācijai Niman ir piekļuve. Sistēma var apturēt '
      'programmu un zaudēt gaidītos atgādinājumus.';
  @override
  String get todoReminderInexact =>
      'Šī ierīce neatbalžo precīzus alarmus, tāpēc atgādinājums var '
      'ierasties dažas minūtes vēlāk, ja ekrāns ir izslēgts.';
  @override
  String get reminderShowTokensTitle => 'Cilpes atgādinājumu ziņojumos';
  @override
  String get reminderShowTokensSubtitle =>
      'Paziņojumā atstāj +projektu, @kontekstu un #tagu. Ja izslēgts, tikai '
      'uzdevuma tekstu.';
  @override
  String get todoReminderFixAction => 'Atvērt iestatījumus';
  @override
  String get todoReminderDismissAction => 'Noraidīt';
  @override
  String get todoReminderDue => 'Termiņš';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'Labi';
  @override
  String get actionCancel => 'Atcelt';
  @override
  String get actionDownload => 'Lejupielādēt';
  @override
  String get actionCreate => 'Izveidot';
  @override
  String get actionNew => 'Jauns';
  @override
  String get actionSave => 'Saglabāt';
  @override
  String get actionClear => 'Notīrīt';
  @override
  String get actionChoose => 'Izvēlēties';
  @override
  String get actionDelete => 'Dzēst';
  @override
  String get actionRename => 'Pārsaukt';
  @override
  String get renameNameInvalid =>
      'Nosaukumā ir rakstzīme, ko failu sistēma neatļauj.';
  @override
  String renameNameTaken(String name) => 'Šajā mapē jau ir “$name”.';
  @override
  String get actionMove => 'Pārvietot';
  @override
  String get actionDuplicate => 'Dublēt';
  @override
  String get saveAndClose => 'Saglabāt un aizvērt';
  @override
  String get closeUnsavedTitle => 'Nesaglabātas izmēnas';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '„${names.first}” ir nesaglabātas izmēnas. '
          'Saglabāt pirms aizvēršanas?';
    }
    return '${names.length} piezīmēm ir nesaglabātas izmēnas. '
        'Saglabāt pirms aizvēršanas?';
  }

  @override
  String get closeSaveFailed =>
      'Saglabāšana neizdevās; piezīme paliek atvērta.';
  @override
  String get actionRestore => 'Atjaunot';
  @override
  String get actionEmpty => 'Iztukšot';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Paslēpt sānpaneli';
  @override
  String get showSidebarTooltip => 'Rādīt sānpaneli';
  @override
  String get windowMinimizeTooltip => 'Minimizēt';
  @override
  String get windowMaximizeTooltip => 'Maksimizēt';
  @override
  String get windowRestoreTooltip => 'Atjaunot';
  @override
  String get windowCloseTooltip => 'Aizvērt';
  @override
  String get tabFiles => 'Piezīmes';
  @override
  String get tabSearch => 'Meklēšana';
  @override
  String get tabSettings => 'Iestatījumi';
  @override
  String get quickNoteTitle => 'Ātrā piezīme';
  @override
  String get treeEmpty => 'Vēl nav piezīmes';
  @override
  String get railHidePlace => 'Paslēpt no joslas';
  @override
  String get emptyLibraryTitle => 'Šeit vēl nekā nav';
  @override
  String get emptyLibraryBody =>
      'Katra piezīme ir Markdown fails jūsu izvēlētajā mapē.';
  @override
  String get emptyLibraryWrite => 'Uzrakstīt pirmo piezīmi';
  @override
  String get emptyLibraryWriteHint => 'Nosauciet to un sāciet rakstīt';
  @override
  String get emptyLibraryImportFolderHint => 'Arī Obsidian glabātava';
  @override
  String get emptyLibraryImportNotion => 'Importēt no Notion';
  @override
  String get emptyLibraryImportNotionHint => 'No eksportētā faila';
  @override
  String get selectANote => 'Izvēlieties piezīmi';
  @override
  String get showListTooltip => 'Rādīt sarakstu';
  @override
  String get editRawTooltip => 'Rediģēt neapstrādātu';

  @override
  String get sortLastModified => 'Pēdējās izmaiņas';

  @override
  String get sortDateCreated => 'Izveides datums';

  @override
  String get sortSize => 'Izmērs';

  @override
  String get sortAscending => 'Augošā';

  @override
  String get sortDescending => 'Dilstošā';
  @override
  String get viewList => 'Saraksts';
  @override
  String get viewGrid => 'Režģis';
  @override
  String get viewGroup => 'Skats';
  @override
  String get folderUpTooltip => 'Augšup (Alt+Augšup)';
  @override
  String get breadcrumbMoreTooltip => 'Vairāk mapju';
  @override
  String get libraryCrumb => 'Bibliotēka';
  @override
  String folderEmpty(String name) => '$name vēl ir tukša';
  @override
  String get folderEmptyHint =>
      'Pieskarieties +, lai šeit izveidotu piezīmi vai mapi.';
  @override
  String get newNoteTitle => 'Jauna piezīme';
  @override
  String get newItemTooltip => 'Jauns';
  @override
  String get closeMenuTooltip => 'Aizvērt';
  @override
  String get shellActionFailed => 'Neizdevās pabeigt darbību';
  @override
  String get newFolderTitle => 'Jauns katalogs';
  @override
  String get newNoteSameFolder => 'Jauna piezīme tajā pašā mapē';
  @override
  String get newFromTemplateSameFolder => 'Jauna no veidnes tajā pašā mapē';
  @override
  String trashOriginalPath(String path) => 'atradās: $path';
  @override
  String get trashOriginalRoot => 'bija bibliot\u0113kas sakn\u0113';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 vienums' : '$count vienumi';
  @override
  String get newNoteHere => 'Jauna piezīme šeit';
  @override
  String get newAudioNoteHere => 'Jauna balss piezīme šeit';
  @override
  String get newSlidesHere => 'Jauna prezentācija šeit';
  @override
  String get newFlashcardsHere => 'Jaunas kartītes šeit';
  @override
  String get newFolderHere => 'Jauns katalogs šeit';
  @override
  String get newListNoteTitle => 'Jauna piezīme ar sarakstu';
  @override
  String get newListNoteDefault => 'Mans saraksts';
  @override
  String get setAsQuickNote => 'Iestatīt kā ātro piezīmi';
  @override
  String get currentQuickNote => 'Pašreizējā ātrā piezīme';
  @override
  String pinnedSectionCount(int count) => 'Piestiprināts · $count';
  @override
  String get templateFolderTitle => 'Šablonu katalogs';
  @override
  String get newFromTemplateTitle => 'Jauns no šablona';
  @override
  String get newFromTemplateHere => 'Jauns no šablona šeit';
  @override
  String get templateOpenFailed => 'Neizdevās atvērt veidni';
  @override
  String get templateFormTitle => 'Aizpildīt šablonu';
  @override
  String get templateFormBacklink => 'Atpakaļsaite';
  @override
  String get templateFormNoNote => 'Bez piezīmes';
  @override
  String get templateFormPickNote => 'Izvēlēties piezīmi';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Šablona aizstājējzīmes';
  @override
  String get templateHelpSubtitle =>
      'Datums, nosaukums un pārējās aizpildāmās vērtības';
  @override
  String get quickNoteSubtitle => 'Piezīme, ko atver ātrās piezīmes cilne';
  @override
  String get listFolderSubtitle => 'Jaunie uzdevumu saraksti';
  @override
  String get templateFolderSubtitle => 'Avots „Jauns no veidnes“';
  @override
  String get attachmentsFolderSubtitle => 'Piezīmē ievietoti attēli un audio';
  @override
  String get templateHelpIntro =>
      'Šablons ir parasta piezīme ar atverēm. Izveidojot piezīmi no tā, '
      'teksts tiek kopēts un atveres tiek aizpildītas.';
  @override
  String get templateHelpUnknown =>
      'Aizstājējzīme, ko Niman nezin, paliek tieši tā, kā tā ir uzrakstīta, '
      'lai klaviatūras kļūda būtu redzama piezīmē, nevis lai klusāi '
      'izdārtu rindu.';
  @override
  String get templateHelpValuesTitle => 'Vērtības';
  @override
  String get templateHelpTitleBody => 'Nosaukums, ar kuru piezīme jāizveido.';
  @override
  String get templateHelpDateBody =>
      'Šodien un pašreizējais laiks. Abi pītvadī formatu: '
      '{{date:DD.MM.YYYY}}.';
  @override
  String get templateHelpNowBody => 'Datums un laiks kopā.';
  @override
  String get templateHelpUuidBody =>
      'Jauns identifikators, kas atšķiras katrā lietojumā.';
  @override
  String get templateHelpCounterBody =>
      'Skaitlis, kas tiek skaitīts pēc nosaukuma, tiek saglabāts starp '
      'palaišķiem: pirmā piezīme uzraksta 1, nākošā 2. Tāds pats nosaukums '
      'piezīmē uzraksta to pašu skaitli; kombinējiet ar |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Novietojiet kursoru šeit, izveidojot piezīmi; zīme netiek uzrakstīta. '
      'Pirmā zīme uzvar, bez filtriem, tikai jaunās piezīmes — un klaviatūra '
      'atveras arī, ja autofocus ir izslēgts.';
  @override
  String get templateHelpDatesTitle => 'Datuma uzrakstīšana';
  @override
  String get templateHelpDatesBody =>
      'Šīs apzīmē datuma daļas formātā. Viss, kas nav, ir doslovno, '
      'ieskaitot tekstu vienkāršās pēdās. Mēneša un nedēļas dienu nosaukumi '
      'izmanto programmas valodu.';
  @override
  String get templateHelpYear => 'gads: 2026, 26';
  @override
  String get templateHelpMonth => 'mēnesis: 03, 3, marts, mar';
  @override
  String get templateHelpDay => 'diena: 09, 9, pirmdiena, pr';
  @override
  String get templateHelpTime => 'stundas, minūtes, sekundes';
  @override
  String get templateHelpWeek => 'ISO nedēļa un ceturksnis: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtrs';
  @override
  String get templateHelpFiltersBody =>
      'Pēc vērtības var sekot filtri, kas tiek piemēroti no kreisās uz '
      'labo pusi.';
  @override
  String get templateHelpCaseBody =>
      'Lielie burti, mazie burti un katra vārda pirmais burts — vārds, kas '
      'ir uzrakstīts ar lielo burtu, nemainās.';
  @override
  String get templateHelpSlugBody =>
      'Teksta saites forma, lai izveidotu viki saiti.';
  @override
  String get templateHelpPadBody =>
      'Noņem galus; aizpilda ar nullām līdz vēlamajam platumam; '
      'alternatīva, ja vērtība ir tukša.';
  @override
  String get templateHelpShiftBody =>
      'Pārvietojiet datumu par dienām, nedēļām, mēnešiem vai gadiem — '
      'konference pēc nedēļas, dokuments no pagājušā mēneša.';
  @override
  String get templateHelpSnapBody =>
      'Piestipriniet datumu nedēļas, mēneša vai gada sākumam vai galam.';
  @override
  String get templateHelpAskTitle => 'Jautājam jums kaut ko';
  @override
  String get templateHelpAskBody =>
      'Pirms piezīmes izveidošanas tiek rādīts form, jautājuma lauki — un '
      'viena atpakaļsaite, ja šablons to pieprasa. Tāda pati zīme divas '
      'reizes ir jautājums, un tās atbilde aizpilda visus parādījumus — '
      'katalogu un faila nosaukumu.';
  @override
  String get templateHelpAskFieldBody =>
      'Lauks, par ko jautā; teksts pēc otrā komata ir sākuma vērtība.';
  @override
  String get templateHelpChoiceBody =>
      'Izvēle no saraksta, atdalīta ar komatiem.';
  @override
  String get templateHelpWhereTitle => 'Kur piezīme nonāk';
  @override
  String get templateHelpWhereBody =>
      'Šis nav teksts: tie ir norādījumi, kas dzīvo šablona frontmattera '
      'niman: blokā. Bloks tiek palaists un dzēsts, lai tas nekad netiktu '
      'rādīts piezīmē. Vērtība var saturēt aizstājējzīmes.';
  @override
  String get templateHelpFolderBody =>
      'Katalogs, kurā piezīme tiek izveidota, tiek izveidots, ja tas '
      'neeksistē. Bez tā piezīme nonāk tur, kur jūs bijāt.';
  @override
  String get templateHelpFilenameBody =>
      'Kā piezīme tiek nosaukta. Šablons, kas to saka, nejautā par nosaukumu.';
  @override
  String get templateHelpAppendBody =>
      'Pievieno piezīmei, ja tā jau eksistē, nevis izveido jaunu. Tā mēneša '
      'sanāksmes kļūst par vienu failu.';
  @override
  String get templateHelpOpenBody =>
      'Kas notiek, ja piezīme eksistē: redaktors (noklusēts), priekšskatījums '
      'vai nekas — piezīme tiek arhivēta un jūs paliekat tur, kur bijāt.';
  @override
  String get templateHelpAroundTitle => 'No kurienes tā nāk';
  @override
  String get templateHelpParentBody =>
      'Piezīme, kuru jūs izvēlaties formā; uzrakstiet [[{{parent}}]] '
      'kā atpakaļsaite.';
  @override
  String get templateHelpFolderValueBody => 'Katalogs, kurā piezīme nonāk.';
  @override
  String get templateHelpProjectBody =>
      'Tā projekta mape, kurā piezīme tiek izveidota; ārpus projekta tukša.';
  @override
  String get templateHelpClipboardBody =>
      'Kas ir starpliktuvē un kas ir izvēlēts redaktorā, ja piezīme sāka '
      'turienes.';
  @override
  String get templateHelpIncludeTitle => 'Daļu atkārtota izlietošana';
  @override
  String get templateHelpIncludeBody =>
      'Ievietojiet citu šablonu, lai daži šabloni dalītu vienu pārbaudes '
      'sarakstu. Meklēšana vispirms notiek šablonu katalogā, .md var būt '
      'izlaista. Tā paši jautājumi iet uz to pašu formu.';
  @override
  String get templateHelpExampleTitle => 'Viskas vienā vietā';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ šablons „$path” neeksistē';
  @override
  String includeCycle(String path) => '⚠ „$path” ievietojas sevī';
  @override
  String includeTooDeep(String path) => '⚠ „$path” ir pārāk dziļi ievietots';
  @override
  String get frontmatterTitle => 'Īpašības';
  @override
  String get frontmatterPanelTitle => 'Rekvizītu panelis';
  @override
  String get frontmatterPanelSubtitle =>
      'Rāda piezīmes rekvizītus virs tās. Aizvērts, līdz to atverat.';

  @override
  String get frontmatterPanelInSourceTitle => 'Rekvizītu panelis avota režīmā';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Rādīt to arī virs avota teksta, kur frontmatter bloks jau ir '
      'redzams.';

  @override
  String get convertHtmlOnPasteTitle => 'Pārvērst HTML ielīmējot';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'No tīmekļa lapas nokopēts teksts tiek ielīmēts kā Markdown. '
      'Komanda “Ielīmēt kā Markdown” tad ielīmē vienkāršu tekstu.';
  @override
  String get smartTypographyTitle => 'Gudra tipogrāfija';
  @override
  String get smartTypographySubtitle =>
      'Rakstot taisnās pēdiņas pārvēršas tipogrāfiskās pēc piezīmes '
      'valodas, -- kļūst par īso domuzīmi (en), --- par garo '
      'domuzīmi (em) un ... par daudzpunkti. Nekad kodā, formulās '
      'vai rekvizītos.';
  @override
  String get frontmatterShowRaw => 'Neapstrādāts YAML';
  @override
  String get frontmatterShowFields => 'Lauki';
  @override
  String get frontmatterAddField => 'Pievienot īpašību';
  @override
  String get frontmatterNewField => 'Jauna īpašība';
  @override
  String get frontmatterEditField => 'Rediģēt īpašību';
  @override
  String get frontmatterKeyLabel => 'Atslēga';
  @override
  String get frontmatterValueLabel => 'Vērtība';
  @override
  String get frontmatterTypeLabel => 'Tips';
  @override
  String get frontmatterListHint => 'Atdala vienumus ar komatiem';
  @override
  String get frontmatterRemoveField => 'Noņemt īpašību';
  @override
  String get frontmatterNoFields => 'Nav īpašību';
  @override
  String get frontmatterKeyUnavailable =>
      'Šāds rekvizīts jau pastāv, un to šeit nevar rediģēt.';
  @override
  String get frontmatterTypeText => 'teksts';
  @override
  String get frontmatterTypeNumber => 'skaitlis';
  @override
  String get frontmatterTypeDate => 'datums';
  @override
  String get frontmatterTypeBoolean => 'loģisks';
  @override
  String get frontmatterTypeList => 'saraksts';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatteru nevarēja izlasīt: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Šablona „$template” frontmatteru nevarēja izlasīt, tāpēc katalogs un '
      'faila nosaukums neko neatdarināja: $reason';
  @override
  String get templatePickerTitle => 'Šablonu izvēle';
  @override
  String templatePickerEmpty(String folder) =>
      'Vēl nav šablonu. Ievietojiet piezīmi $folder/ un tas būs šablons.';

  // Tree actions.
  @override
  String get actionPin => 'Piestiprināt';
  @override
  String get actionUnpin => 'Atdzīt';
  @override
  String get pinToWidget => 'Piestiprināt sākumekrāna vidžetā';
  @override
  String get pinnedForWidget =>
      'Piestiprināts: tagad novietojiet Notis vidžetu sākumekrānā';
  @override
  String get pinWidgetUnavailable => 'Sākumekrāna vidžeti ir pieejami Android';

  @override
  String get widgetOffTodo => 'Uzdevumi šajā bibliotēkā ir izslēgti';
  @override
  String get widgetOffStudy => 'Mācības šajā bibliotēkā ir izslēgtas';
  @override
  String get widgetOffWidgets =>
      'Sākumekrāna vidžeti šajā bibliotēkā ir izslēgti';
  @override
  String get widgetOpenFeatures => 'Atvērt funkcijas';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Rādīt failu pārvaldniekā';
  @override
  String get openInDefaultApp => 'Atvērt noklusējuma lietotnē';
  @override
  String get newTab => 'Jauna cilne';
  @override
  String get launcherRecent => 'Nesenās piezīmes';
  @override
  String get openNotesTooltip => 'Atvērtās piezīmes';
  @override
  String get closeTabTooltip => 'Aizvērt';
  @override
  String get openInNewTab => 'Atvērt jaunā cilnē';
  @override
  String get splitRight => 'Sadalīt pa labi';
  @override
  String get splitDown => 'Sadalīt uz leju';
  @override
  String get moveToOtherPane => 'Pārvietot uz otru rūti';
  @override
  String get openBeside => 'Atvērt blakus';
  @override
  String get actionOpen => 'Atvērt';
  @override
  String get revealInTree => 'Rādīt kokā';
  @override
  String get closeAllNotes => 'Aizvērt visas';
  @override
  String get tabCloseOthers => 'Aizvērt pārējās';
  @override
  String get tabCloseToRight => 'Aizvērt pa labi';
  @override
  String get copyPathAction => 'Kopēt ceļu';
  @override
  String get copyAsWikilinkAction => 'Kopēt kā viki saiti';
  @override
  String get sidePanelTooltip => 'Rādīt vai slēpt sānu paneli';
  @override
  String get historyAllVersions => 'Visas versijas';
  @override
  String get commandPaletteTitle => 'Komandu palete';
  @override
  String get goToNoteTitle => 'Doties uz piezīmi';
  @override
  String get paletteGroupNote => 'Piezīme';
  @override
  String get paletteGroupEditor => 'Redaktors';
  @override
  String get paletteGroupView => 'Skats';
  @override
  String get paletteGroupLibrary => 'Bibliotēka';
  @override
  String get paletteGroupGoTo => 'Doties uz';
  @override
  String get appMenuTooltip => 'Izvēlne';
  @override
  String get appMenuHelp => 'Palīdzība';
  @override
  String get macMenuWindow => 'Logs';
  @override
  String get paletteGroupJournal => 'Dienasgrāmata';
  @override
  String get journalToday => 'Šodienas ieraksts';
  @override
  String get journalPrevious => 'Iepriekšējais ieraksts';
  @override
  String get journalNext => 'Nākamais ieraksts';
  @override
  String get commandNeedJournalEntry =>
      'Nepieciešams atvērts dienasgrāmatas ieraksts';
  @override
  String journalCreateAsk(String day) =>
      'Dienai $day vēl nav ieraksta. Izveidot?';
  @override
  String journalTemplateMissing(String path) =>
      'Dienasgrāmatas veidni $path neizdevās nolasīt: ieraksts izveidots bez '
      'tās.';
  @override
  String get journalIntro =>
      'Viena piezīme dienā, izveidota no veidnes, kad pirmo reizi atver '
      'attiecīgo dienu. Šie iestatījumi ceļo kopā ar bibliotēku.';
  @override
  String get journalFolderTitle => 'Dienasgrāmatas mape';
  @override
  String get journalFolderSubtitle => 'Kur nonāk ieraksti';
  @override
  String get journalEntryNameTitle => 'Ieraksta nosaukums';
  @override
  String get journalEntryNameSubtitle =>
      "YYYY, MM vai M, DD vai D datumam; / izveido mapi; teksts 'pēdiņās' "
      'paliek, kā ir';
  @override
  String journalEntryNamePreview(String path) => 'Šodienas ieraksts: $path';
  @override
  String get journalEntryNameInvalid =>
      'Vajag YYYY, mēnesi (MM vai M) un dienu (DD vai D), un neko, ko faila '
      'nosaukums nevar saturēt';
  @override
  String get journalTemplateTitle => 'Veidne';
  @override
  String get journalTemplateSubtitle => 'Ar ko sākas jauns ieraksts';
  @override
  String get journalTemplateNone => 'Nav: virsraksts ar datumu';
  @override
  String get journalDayStartTitle => 'Jauna diena sākas plkst.';
  @override
  String get journalDayStartSubtitle =>
      'Ilgi nomodā? Plkst. 04:00 nakts vēl pieder iepriekšējai dienai';
  @override
  String get journalRecent => 'Nesenie';
  @override
  String journalStreak(int days) => 'Sērija dienās: $days';
  @override
  String get journalOnThisDay => 'Šajā dienā';
  @override
  String get journalWeeklyReview => 'Nedēļas pārskats';
  @override
  String get journalTasksDone => 'Paveiktie uzdevumi';
  @override
  String get journalWeekEmpty => 'Šonedēļ nekā nav';
  @override
  String get journalNoEntry => 'Šai dienai nav ieraksta';
  @override
  String get journalOpenEntry => 'Atvērt';
  @override
  String get journalNewEntry => 'Jauns dienasgrāmatas ieraksts';
  @override
  String get journalShowCalendar => 'Rādīt kalendāru';
  @override
  String get journalFabToday => 'Šodienas dienasgrāmatas ieraksts';
  @override
  String get journalEvents => 'Notikumi';
  @override
  String get journalDayEntry => 'Dienas ieraksts';
  @override
  String get journalDayTasks => 'Dienas uzdevumi';
  @override
  String journalWeek(int week) => 'Nedēļa $week';
  @override
  String journalDueOn(String day) => 'Termiņš $day';
  @override
  String get commandsTitle => 'Komandas';
  @override
  String get commandsIntro =>
      'Komandu palete piedāvā tikai tās komandas, kuras var izpildīt tur, kur '
      'tu esi. Šeit ir visas, un kad katra parādās.';
  @override
  String get commandsKeysNote =>
      'Šeit nekas netiek mainīts. Taustiņi ir tie, kas iestatīti sadaļā '
      '“Tastatūras saīsinājumi”, un seko katrai tur veiktajai izmaiņai.';
  @override
  String get commandsOpenShortcuts =>
      'Mainīt taustiņus sadaļā “Tastatūras saīsinājumi”';
  @override
  String get commandsChangeKeyTooltip =>
      'Mainīt sadaļā “Tastatūras saīsinājumi”';
  @override
  String get commandsSubtitle => 'Ko komandu palete var izpildīt, un kad';
  @override
  String get keyboardShortcutsSubtitle => 'Mainīt katras komandas taustiņus';
  @override
  String get commandNeedNone => 'Vienmēr pieejama';
  @override
  String get commandNeedOpenNote => 'Nepieciešama atvērta piezīme';
  @override
  String get commandNeedTextNote => 'Nepieciešama atvērta teksta piezīme';
  @override
  String get commandNeedProseNote => 'Nepieciešama prozas piezīme';
  @override
  String get commandNeedWideWindow => 'Tikai platā logā';
  @override
  String get commandNeedDesktop => 'Tikai datorā';
  @override
  String get commandNeedNotInZen => 'Ne Zen režīmā';
  @override
  String get commandNeedZenRoom => 'Dators, ar piezīmi atvērtu cilnē';
  @override
  String get commandNeedPreview =>
      'Ar ieslēgtu priekšskatījumu, teksta piezīmē';
  @override
  String get commandNeedTwoEditors => 'Ar abiem redaktoriem ieslēgtiem';
  @override
  String get searchBoxLabel => 'Meklēt vai izpildīt';
  @override
  String get searchCloseTooltip => 'Aizvērt meklēšanu';
  @override
  String get paletteAll => 'Viss';
  @override
  String get paletteShowAllBeside => 'Rādīt visus rezultātus blakus';
  @override
  String get paletteShowAll => 'Rādīt visus rezultātus';
  @override
  String paletteNewNote(String text) => 'Jauna piezīme „$text“';
  @override
  String get paletteFilterFooter => 'tab filtrē';
  @override
  String get paletteHint => 'Meklēt piezīmes, uzdevumus un komandas';
  @override
  String get paletteNoResults => 'Nekas neatbilst';
  @override
  String get paletteCommands => 'Komandas';
  @override
  String get paletteNotes => 'Piezīmes';
  @override
  String get paletteFooter => '↑↓ pārvietoties · ↵ izmantot · esc aizvērt';
  @override
  String get paletteFooterTouch =>
      'Pieskaries, lai izmantotu · spraudīte tur to augšā';
  @override
  String get palettePinned => 'Piesprausti';
  @override
  String get palettePin => 'Piespraust';
  @override
  String get paletteUnpin => 'Noņemt';
  @override
  String get palettePinFooter => 'alt+P piesprauž';
  @override
  String get spellCheckScanning => 'Pārbauda piezīmi…';
  @override
  String get spellCheckAgain => 'Pārbaudīt vēlreiz';
  @override
  String spellCheckCapped(int count) =>
      'Parādīti pirmie $count: izlabojiet dažus un pārbaudiet vēlreiz, lai '
      'redzētu pārējos';
  @override
  String get dropHint =>
      'Nometiet Markdown failus, lai tos atvērtu, vai mapi, lai to importētu';
  @override
  String get dropNothing => 'Darbvirsma šajā nomešanā nenodeva nevienu failu.';
  @override
  String get importFolderAction => 'Importēt';
  @override
  String get notionImportTitle => 'Importēt Notion eksportu';
  @override
  String get notionImportFailed => 'Neizdevās importēt Notion eksportu';
  @override
  String get icsImportTitle => 'Importēt notikumus no .ics faila';
  @override
  String get icsExportTitle => 'Eksportēt notikumus kā .ics failu';
  @override
  String icsImported(int count) => 'Importēti notikumi: $count';
  @override
  String icsDuplicates(int count) => 'Jau kalendārā: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Atkārtoti notikumi, uzrakstīti pa dienām: $events, kopā $lines notikumi';
  @override
  String icsUnsupported(int count) =>
      'Atkārtoti notikumi tikai pirmajā dienā: $count';
  @override
  String icsSkipped(int count) => 'Izlaisti: $count';
  @override
  String get icsImportFailed => 'Šo failu neizdevās importēt';
  @override
  String icsExported(int count) => 'Eksportēti notikumi: $count';
  @override
  String get icsExportAll => 'Visi notikumi';
  @override
  String get icsExportRange => 'Izvēlēties periodu…';
  @override
  String get icsExportQuestion => 'Kurus notikumus eksportēt?';
  @override
  String dropRejected(String names) =>
      'Šeit atveras tikai Markdown faili, EPUB grāmatas un mapes: $names';
  @override
  String importFolderTitle(String name) => 'Vai importēt “$name”?';
  @override
  String importFolderBody(int count) =>
      'Tās Markdown faili ($count) tiek nokopēti jaunā bibliotēkas mapē. '
      'Nomestā mape paliek nemainīga.';
  @override
  String importFolderDone(String folder) => 'Importēts mapē $folder';
  @override
  String importFolderEmpty(String name) => 'Mapē $name nav Markdown failu';
  @override
  String get importFolderSettingsTitle => 'Importēt mapi';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Tās Markdown faili ($notes) tiek nokopēti, bet tīmekļa lapas ($pages) '
      'pārvērstas piezīmēs, jaunā bibliotēkas mapē. Sākotnējā mape paliek '
      'nemainīga.';
  @override
  String get importFolderTooLarge => 'Šī mape ir pārāk liela, lai to importētu';
  @override
  String get importFolderFailed => 'Mapi nevarēja importēt';
  @override
  String get importFolderReading => 'Lasa mapi…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importēts mapē $folder (izlaisti faili: $count)';
  @override
  String get epubConvertCommand => 'Pārvērst EPUB Markdown formātā…';
  @override
  String get epubConvertSettingsTitle => 'Pārvērst EPUB Markdown formātā';
  @override
  String get epubConvertReading => 'Notiek grāmatas lasīšana…';
  @override
  String get convertPerChapter => 'Viena piezīme katrai nodaļai';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Piezīmes: $notes · mapes: $folders';
  @override
  String get convertOneNote => 'Viena piezīme';
  @override
  String get convertOneNoteDetail => 'Visa grāmata vienā piezīmē';
  @override
  String get convertInto => 'Uz';
  @override
  String get convertTargetNote => 'Markdown piezīme';
  @override
  String get convertStart => 'Pārvērst';
  @override
  String convertProgress(int done, int total) => 'Raksta $done no $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Pārvērsts uz $made (piezīmes: $notes, attēli: $pictures)';
  @override
  String get epubConvertProtected =>
      'Šī grāmata ir aizsargāta (DRM): tās tekstu nevar pārvērst';
  @override
  String epubConvertNotABook(String name) => '“$name” nav lasāms EPUB';
  @override
  String get epubConvertTooLarge =>
      'Šī grāmata ir pārāk liela, lai to pārvērstu';
  @override
  String get addBookToLibrary => 'Pievienot bibliotēkai';
  @override
  String addBookFailed(String name) => 'Neizdevās pievienot $name bibliotēkai';
  @override
  String get convertChapterName => '{n}. nodaļa';
  @override
  String get convertOpening => 'Ievada lapas';
  @override
  String get convertContents => 'Saturs';
  @override
  String get epubConvertPickTitle => 'Izvēlieties pārvēršamo EPUB';
  @override
  String get htmlConvertCommand => 'Pārvērst HTML par Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Pārvērst HTML failu par Markdown';
  @override
  String get htmlConvertPickTitle => 'Izvēlieties pārvēršamo HTML failu';
  @override
  String get htmlConvertReading => 'Lasa lapu…';
  @override
  String htmlConvertMany(int count) => 'HTML faili: $count';
  @override
  String htmlConvertUnreadable(String name) => '“$name” nevarēja nolasīt';
  @override
  String get htmlConvertTooLarge => 'Šī lapa ir pārāk liela, lai to pārvērstu';
  @override
  String get htmlConvertCharset =>
      'Šīs lapas teksta kodējums netiek atbalstīts';
  @override
  String get htmlDropTitle => 'Ko darīt ar nomesto HTML?';
  @override
  String get htmlDropConvertDetail => 'Izveidot lapas piezīmi kopā ar attēliem';
  @override
  String get htmlDropAttach => 'Pievienot';
  @override
  String get htmlDropAttachDetail =>
      'Atstāt failu pie atvērtās piezīmes tādu, kāds tas ir';
  @override
  String get htmlDropBoth => 'Pievienot un pārvērst';
  @override
  String get htmlDropBothDetail =>
      'Atstāt failu pie atvērtās piezīmes un izveidot lapas piezīmi';
  @override
  String get htmlDropNeedsNote =>
      'Lai pievienotu, bibliotēkā jābūt atvērtai piezīmei';
  @override
  String get openFileTitle => 'Atvērt failu';
  @override
  String get outsideFileNote =>
      'Ārpus bibliotēkas: saglabā turpat, bez indeksa, bez vēstures, saites '
      'netiek sekotas';
  @override
  String get typewriterOn => 'Ieslēgt rakstāmmašīnas režīmu';
  @override
  String get typewriterOff => 'Izslēgt rakstāmmašīnas režīmu';
  @override
  String get typewriterTitle => 'Rakstāmmašīnas režīms';
  @override
  String get formatNoteTitle => 'Sakārtot Markdown';
  @override
  String get formatNoteDone => 'Piezīme tika sakārtota.';
  @override
  String get exportTitle => 'Eksportēt';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Ārpus lietotnes';
  @override
  String get exportDestinationOutsideDetail =>
      'Saglabā jūsu izvēlētajā vietā, izmantojot sistēmas dialogu';
  @override
  String get exportDestinationLibrary => 'Bibliotēkā';
  @override
  String get exportDestinationLibraryDetail => 'Ieraksta šīs bibliotēkas mapē';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Eksportēt “$name” kā $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Eksportēšana';
  @override
  String get pdfPaperTitle => 'PDF papīrs';
  @override
  String get pdfPaperSubtitle =>
      'Lapa, uz kuras drukā eksportētu PDF, visām bibliotēkām';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Eksportēts uz $place';
  @override
  String exportFailed(Object error) => 'Eksportēšana neizdevās: $error';
  @override
  String get exportSelectionName => 'Atlase';
  @override
  String get exportLibraryTitle => 'Eksportēt bibliotēku…';
  @override
  String get exportNoteTitle => 'Eksportēt piezīmi…';
  @override
  String get exportNoteOpenOne => 'Atveriet piezīmi, lai to eksportētu';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Grāmata bez metadatiem';
  @override
  String get exportEpubNoIndex =>
      'Šai mapei saknē nav index.md. Grāmatai būs mapes nosaukums, un '
      'tai nebūs autora, vāka vai sērijas.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md nav frontmatter. Grāmatai būs mapes nosaukums, un tai '
      'nebūs autora, vāka vai sērijas.';
  @override
  String get exportAnyway => 'Tomēr eksportēt';
  @override
  String get exportPdfPicture =>
      'PDF ir lapu attēls; instalē pārlūku, lai tekstu varētu atlasīt.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF dzinējs neizdevās ($reason): piezīme tika uzzīmēta kā '
      'attēls.';

  @override
  String get exportPdfNoEngineTitle => 'PDF kā attēls';

  @override
  String get exportPdfNoEngine =>
      'Šajā datorā netika atrasta pārlūkprogramma. Piezīme tiek '
      'zīmēta kā lappušu attēls: tekstu nevar atlasīt vai meklēt, '
      'un gara piezīme aizņem ilgāku laiku.';
  @override
  String get lintFixAll => 'Labot visu';
  @override
  String get lintTooLong => 'Šī piezīme ir pārāk gara, lai to pārbaudītu šeit.';
  @override
  String get formatNoteAlreadyTidy => 'Piezīme jau bija kārtībā.';
  @override
  String get lintRulesTitle => 'Markdown noteikumi';
  @override
  String get lintRulesSubtitle =>
      'Ko sakārto sakārtošana: tukšas rindas sarakstos, uzdevumu rūtiņas, '
      'atstarpes pēc marķiera un koda bloki.';
  @override
  String get lintRulesReset => 'Atjaunot noklusējumu';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Visi $all' : '$on no $all';
  @override
  String get lintRuleTightLists => 'Blīvi saraksti';
  @override
  String get lintRuleTaskMarker => 'Uzdevumu atzīmes';
  @override
  String get lintRuleListSpacing => 'Sarakstu atstarpes';
  @override
  String get lintRuleClosingFence => 'Koda bloka aizvēršana';
  @override
  String get lintRuleFenceLanguage => 'Koda bloka valoda';
  @override
  String get lintRuleJoinWrappedItems => 'Apvienot pārnestus saraksta vienumus';
  @override
  String get lintRuleJoinParagraphLines => 'Apvienot pārnestas rindkopas';
  @override
  String get lintRuleSplitParagraphLines => 'Sadalīt rindas rindkopās';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Pārvērst piespiedu rindu pārtraukumus rindkopās';
  @override
  String get tidyOnCloseTitle => 'Sakārtot Markdown, aizverot';
  @override
  String get tidyOnCloseSubtitle =>
      'Kad aizverat piezīmi, kuru rediģējāt, tās Markdown tiek sakārtots kā '
      'ar komandu „Sakārtot Markdown“. Piezīmes, kas lielākas par 4 MB, '
      'paliek, kā ir.';
  @override
  String get typewriterSubtitle => 'Rinda, kuru rakstāt, paliek redaktora vidū';
  @override
  String get zenMode => 'Zen režīms';
  @override
  String get zoomIn => 'Tuvināt';
  @override
  String get zoomOut => 'Tālināt';
  @override
  String get zoomReset => 'Atiestatīt tālummaiņu';
  @override
  String get zenModeEnter => 'Ieslēgt zen režīmu';
  @override
  String get zenModeLeave => 'Iziet no zen režīma';
  @override
  String get keySpace => 'Atstarpe';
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
  String get keyArrowUp => 'Augšup';
  @override
  String get keyArrowDown => 'Lejup';
  @override
  String get keyArrowLeft => 'Pa kreisi';
  @override
  String get keyArrowRight => 'Pa labi';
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
  String get shortcutNone => 'Nav īsinājumtaustiņa';
  @override
  String get shortcutRestoreDefaults => 'Atjaunot noklusējumus';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Atjaunot visus īsinājumtaustiņus, kā tos piegādā Niman?';
  @override
  String get shortcutRevert => 'Atpakaļ uz noklusējumu';
  @override
  String get shortcutClear => 'Noņemt īsinājumtaustiņu';
  @override
  String get shortcutCapturePrompt =>
      'Nospiediet taustiņus. Arī Esc un Tab tiek ierakstīti: izeja ir poga '
      'Atcelt.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Pievienojiet Ctrl, Alt vai Meta: viens taustiņš ir rakstīšanai.';
  @override
  String get shortcutMove => 'Pārvietot';
  @override
  String get shortcutUseAnyway => 'Tomēr izmantot';
  @override
  String get shortcutUndo => 'Atsaukt';
  @override
  String get shortcutRedo => 'Atkārtot';
  @override
  String shortcutCaptureTitle(String command) => 'Taustiņi: $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys jau pieder $other. Pārvietot šeit? $other paliks bez '
      'īsinājumtaustiņa.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys teksta laukos un redaktorā ir arī $what. Tur to pārņems jūsu '
      'komanda.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys teksta laukos un redaktorā ir arī $what. Tur to pārņems šis '
      'kursora taustiņš.';
  @override
  String get openFileMissing => 'Šīs piezīmes faila diskā nav';
  @override
  String get openFileFailed => 'Šo piezīmi neizdevās atvērt ārpus Niman';
  @override
  String get attachmentUnreadable => 'Šo failu neizdevās parādīt.';
  @override
  String get attachmentMissing => 'Šī faila diskā nav.';
  @override
  String get attachmentOpenFailed => 'Šo failu neizdevās atvērt ārpus Niman.';
  @override
  String get pictureEditAction => 'Pagriezt un apgriezt';
  @override
  String get pictureRotateLeft => 'Pagriezt pa kreisi';
  @override
  String get pictureRotateRight => 'Pagriezt pa labi';
  @override
  String get pictureSaveCopy => 'Saglabāt kā kopiju';
  @override
  String get pictureReplace => 'Aizstāt oriģinālu';
  @override
  String pictureSaved(String name) => 'Saglabāts kā $name';
  @override
  String get pictureReplaced => 'Aizstāts. Vecais attēls ir atkritnē.';
  @override
  String get pictureEditFailed => 'Attēlu neizdevās saglabāt.';
  @override
  String get copyPlaceLink => 'Kopēt saiti uz šo vietu';
  @override
  String get placeLinkCopied => 'Saite nokopēta';
  @override
  String pdfPageLabel(String name, int page) => '$name, $page. lpp.';
  @override
  String get annotationsFolderTitle => 'Anotāciju mape';
  @override
  String get annotationsFolderSubtitle => 'Piezīmes, kas anotē PDF vai grāmatu';
  @override
  String get captureFolderTitle => 'Tīmekļa saglabājumu mape';
  @override
  String get captureFolderSubtitle =>
      'Tīmekļa lapas un citāti, saglabāti kā jaunas piezīmes';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Eksporta mape';
  @override
  String get exportOpensInSubtitle => 'Kur atveras eksporta saglabāšanas logs';
  @override
  String get exportOpensInSystem => 'Kur to atver sistēma';
  @override
  String get exportOpensInLibrary => 'Šīs bibliotēkas mape';
  @override
  String get annotationNoteSuffix => 'Anotācija';
  @override
  String get annotateAction => 'Anotēt';
  @override
  String get annotationCommentHint => 'Jūsu komentārs';
  @override
  String get annotationSaved => 'Anotācija saglabāta';
  @override
  String get annotationOpenNote => 'Atvērt piezīmi';
  @override
  String get annotationFailed => 'Anotāciju neizdevās saglabāt';

  @override
  String get bookmarks => 'Grāmatzīmes';

  @override
  String get bookmark => 'Grāmatzīme';

  @override
  String get bookmarkAdd => 'Ielikt šeit grāmatzīmi';

  @override
  String get bookmarkRemove => 'Noņemt grāmatzīmi';

  @override
  String get bookmarkRemoved => 'Grāmatzīme noņemta';

  @override
  String get bookmarkFailed => 'Grāmatzīmi neizdevās saglabāt';

  @override
  String get bookmarkNeedsLibrary =>
      'Pievienojiet bibliotēkai, lai saglabātu grāmatzīmes.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Lasīt inkognito režīmā';

  @override
  String get incognitoStop => 'Izslēgt inkognito režīmu';

  @override
  String get incognitoOn => 'Inkognito: lasīšanas vieta netiek saglabāta';

  @override
  String get incognitoTurnOff => 'Izslēgt';

  @override
  String get incognitoAsk =>
      'Atgriezties saglabātajā vietā vai turpināt no šejienes? Turpinot šī '
      'kļūs par saglabāto vietu.';

  @override
  String get incognitoGoBack => 'Atgriezties saglabātajā vietā';

  @override
  String get incognitoGoOn => 'Turpināt no šejienes';

  @override
  String get bookmarksFilter => 'Filtrēt grāmatzīmes';

  @override
  String get bookmarksEmpty =>
      'Grāmatzīmju vēl nav. Grāmatzīmes poga saglabā vietu, kuru lasāt.';

  @override
  String get bookmarkRename => 'Pārdēvēt grāmatzīmi';

  @override
  String get movedToTrash => 'Pārvietots konteinerā';
  @override
  String get movedMessage => 'Pārvietots';
  @override
  String treeMarkedCount(int count) => 'Atlasīti: $count';
  @override
  String get holidaysTitle => 'Svētki';
  @override
  String get holidaysShownTitle => 'Svētku rotājumi';
  @override
  String get holidaysShownSubtitle =>
      'Zīmējums sākumlapā svētku dienās, nekad piezīmēs';
  @override
  String get holidaysMotionTitle => 'Animācija';
  @override
  String get holidaysMotionSubtitle => 'Reizi dienā, mazāk par trim sekundēm';
  @override
  String get holidaysDaysTitle => 'Dienas';
  @override
  String get holidaysDaysSubtitle =>
      'Sākumā tavas valodas svētki, izvēlami pa vienam';
  @override
  String holidaysDaysValue(int on, int all) => '$on no $all';
  @override
  String get holidaysForEveryone => 'Visiem';
  @override
  String get holidaysForLanguage => 'Tavai valodai';
  @override
  String get holidaysOthers => 'Citi';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Jaunais gads',
    Holiday.valentine => 'Valentīna diena',
    Holiday.easter => 'Lieldienas',
    Holiday.bookDay => 'Grāmatu diena',
    Holiday.halloween => 'Helovīns',
    Holiday.christmas => 'Ziemassvētki',
    Holiday.epiphany => 'Zvaigznes diena',
    Holiday.lunarNewYear => 'Mēness Jaunais gads',
    Holiday.carnival => 'Karnevāls',
    Holiday.firstMarch => 'Pirmais marts (Mărțișor)',
    Holiday.midsummer => 'Līgo un Jāņi',
    Holiday.diwali => 'Divali',
    Holiday.saintNicholas => 'Svētā Nikolaja diena',
  };
  @override
  String get treeBoxesTitle => 'Izvēles rūtiņas vienmēr redzamas';
  @override
  String get treeBoxesSubtitle =>
      'Izvēles rūtiņa katras failu saraksta rindas beigās atzīmē to ar '
      'klikšķi; piezīmes atvēršana atzīmes saglabā. Tikai datorā.';
  @override
  String get selectRowAction => 'Atlasīt';
  @override
  String get selectAllInFolderAction => 'Atlasīt visus mapes esošos failus';
  @override
  String get deselectInFolderAction => 'Noņemt mapes failu atlasi';
  @override
  String get selectionCloseTooltip => 'Noņemt visu atlasi';
  @override
  String get deletedMessage => 'Dzēsts';
  @override
  String deleteForeverConfirm(String name) =>
      '$name tiks neatgriezeniski dzēsts';

  @override
  String deleteNotesToo(int count) => 'Dzēst arī saistītās piezīmes ($count)';

  @override
  String get deleteFileOnly => 'Dzēst tikai failu';
  @override
  String get chooseDestination => 'Izvēlēties mērķi';
  @override
  String get libraryRoot => 'Bibliotēkas sakne';
  @override
  String moveTitle(String name) => 'Pārvietot $name';
  @override
  String headingLevelLabel(int level) => 'Virsraksta līmenis $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Vēl nav ātrās piezīmes. Izvēlieties esošo piezīmi vai izveidojiet '
      'jaunu — ātrā piezīme atvērsies šeit.';
  @override
  String get quickNoteChooseAction => 'Izvēlēties piezīmi…';
  @override
  String get quickNoteCreateAction => 'Izveidot jaunu piezīmi…';
  @override
  String get quickNoteNewTitle => 'Jauna ātrā piezīme';
  @override
  String get quickNotePickerTitle => 'Ātrās piezīmes izvēle';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Jauns katalogs';
  @override
  String get folderPickerEmpty => 'Vēl nav kataloga';
  @override
  String get folderPickerFilter => 'Filtrēt katalogus';
  @override
  String get listFolderTitle => 'Sarakstu katalogs';
  @override
  String get attachmentsFolderTitle => 'Pielikumu katalogs';

  // Trash (M1).
  @override
  String get trashEmpty => 'Konteiners ir tukšs';
  @override
  String get trashFilterHint => 'Filtrēt pēc nosaukuma';
  @override
  String get trashNoMatches => 'Nekas netika atrasts';
  @override
  String get trashEmptyAction => 'Iztukšot konteineru';
  @override
  String get trashEmptyConfirm =>
      'Tas neatgriezeniski izdzēs visu, kas ir konteinerā, ieskaitot '
      'elementus, ko Niman tur neielika.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name tiks neatgriezeniski dzēsts (bez atjaunošanas)';
  @override
  String get trashDeletePermanently => 'Dzēst neatgriezeniski';
  @override
  String get trashActionFailed => 'Neizdevās atjaunot vai dzēst piezīmi';
  @override
  String get trashEmptyFailed => 'Neizdevās iztukšot konteineru';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Atveriet Markdown piezīmju katalogu kā bibliotēku';
  @override
  String get openLibraryExisting => 'Atvērt esošo';
  @override
  String get openLibraryCreate => 'Izveidot jaunu';
  @override
  String get openLibraryCreateTitle => 'Izveidot jaunu bibliotēku';
  @override
  String get openLibraryFolderName => 'Kataloga nosaukums';
  @override
  String get openLibraryChooseFolder => 'Izvēlēties bibliotēkas katalogu';
  @override
  String get openLibraryNoneInDocuments =>
      'Šeit vēl nav bibliotēkas: izveidojiet to.';
  @override
  String get openLibraryChooseParent =>
      'Izvēlēties katalogu, kurā bibliotēka tiks izveidota';
  @override
  String get openLibraryUnsupported =>
      'Šis katalogs netiek atbalstīts. Izvēlieties katalogu no ierīces '
      'uzglabāšanas.';
  @override
  String get indexingTitle => 'Indeksē…';
  @override
  String get indexingPartial =>
      'Indeksēšana vēl turpinās: rezultāti var būt nepilnīgi.';
  @override
  String indexingCount(int done, int total) => '$done / $total piezīmes';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Jūsu bibliotēkas';
  @override
  String get libraryUnreachable => 'Neiedarāms';
  @override
  String get libraryOpenedToday => 'Atvērta šodien';
  @override
  String get libraryOpenedYesterday => 'Atvērta vakar';
  @override
  String libraryOpenedDaysAgo(int days) => 'Atvērta pirms $days dienām';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Atvērta ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Pašlaik atvērta';
  @override
  String get switchLibraryTitle => 'Pārslēgt bibliotēku';
  @override
  String get libraryForget => 'Aizmirst';
  @override
  String libraryForgetTitle(String name) => 'Aizmirst „$name”?';
  @override
  String get libraryForgetExplained =>
      'Tā pazudīs no šī saraksta. Katalogs, piezīmes un bibliotēkas '
      'iestatījumi paliek neskartri, un atkārtota atvēršana atgriež uz '
      'vietu.';

  @override
  String get libraryForgetOpenExplained =>
      'Šī bibliotēka pašlaik ir atvērta: tā vispirms tiek aizvērta un pēc '
      'tam pazūd no saraksta. Mape, piezīmes un tajā esošie bibliotēkas '
      'iestatījumi paliek neskarti, un atkārtota atvēršana to atgriež.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Atļaut piekļuvi failiem';
  @override
  String get storageAccessNeeded =>
      'Niman nevar lasīt jūsu piezīmes bez „Piekļuve visiem failiem”. '
      'Atļaujiet to, lai atvērtu bibliotēku.';
  @override
  String get storageAccessExplained =>
      'Niman lasa jūsu piezīmes kā parastus failus, tāpēc Android jāsniedz '
      'piekļuve visiem failiem. Nekas netiek sūtīts; lasa tikai izvēlēto '
      'bibliotēkas katalogu.';
  @override
  String folderAccessDenied(Object error) =>
      'Sistēma neļāva piekļūt katalogam: $error';
  @override
  String folderPickFailed(Object error) => 'Kataloga izvēle neizdevās: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Bibliotēkas ceļš';
  @override
  String get reindexTitle => 'Pārraudzīt tagad';
  @override
  String get reindexDone => 'Pārraudzīšana pabeigta';
  @override
  String get reindexFailed => 'Neizdevās no jauna nolasīt bibliotēku';
  @override
  String get closeLibraryTitle => 'Aizvērt bibliotēku';
  @override
  String get exportLogTitle => 'Eksportēt atkļūdošanas žurnālu';
  @override
  String get exportLogSubtitle =>
      'Saglabiet reģistrētos notikumus failā, ko jūs izvēlaties';
  @override
  String get exportLogEmpty => 'Žurnāla buferis ir tukšs';
  @override
  String get quickNoteUnset => 'Niestatīts';
  @override
  String exportLogDone(Object target) => 'Žurnāls eksportēts uz $target';
  @override
  String exportLogFailed(Object error) => 'Eksports neizdevās: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      '„$term” nav precīza visa vārda sakritējuma';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Aizstāti $occurrences parādījumi „$term” $notes piezīmēs';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped atvērtas piezīmes izlaistas)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      '„$term” nav precīza visa vārda sakritējuma'
      '${only == null ? '' : ' netika atrasts $only'}';
  @override
  String get replaceScopeWholeLibrary => 'visa bibliotēka';
  @override
  String replaceScopeNote(String note) => 'failā $note';
  @override
  String replaceScopeNotes(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count piezīmē'
      : '$count piezīmēs';
  @override
  String replaceWriteFailed(int count) =>
      count % 10 == 0 || (count % 100 >= 11 && count % 100 <= 19)
      ? ' ($count piezīmju neizdevās ierakstīt)'
      : count % 10 == 1
      ? ' ($count piezīmi neizdevās ierakstīt)'
      : ' ($count piezīmes neizdevās ierakstīt)';

  // About (issue #80).
  @override
  String get versionTitle => 'Versija';
  @override
  String get changelogTitle => 'Izmaiņu žurnāls';
  @override
  String get changelogEmpty => 'Izmaiņu žurnāls ieraksti nav pieejami';
  @override
  String get changelogProjectsNotice =>
      'Projekti tiek aktīvi izstrādāti: to darbība nākamajos '
      'atjauninājumos vēl var mainīties.';

  @override
  String changelogWhatsNew(String version) => 'Jaunums versijā $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Vēsture';
  @override
  String get noteMenuTooltip => 'Piezīmes darbības';
  @override
  String get historyCurrentVersion => 'Pašreizējā versija';
  @override
  String get historyCurrentSubtitle => 'Piezīme tāda, kāda tā ir tagad';
  @override
  String get historyToday => 'Šodien';
  @override
  String get historyYesterday => 'Vakar';
  @override
  String get historyReasonSession => 'pirms rediģēšanas';
  @override
  String get historyReasonInterval => 'rediģējot';
  @override
  String get historyReasonRestore => 'pirms atjaunošanas';
  @override
  String get historyReasonSync => 'pirms sinhronizācijas';
  @override
  String get historyReasonReplace => 'pirms aizstāšanas';
  @override
  String get historyReasonExternal => 'mainīts ārpus Niman';
  @override
  String get historyReasonUnknown => 'atgūta';
  @override
  String get historySyncBase => 'sinhronizācijas bāze';
  @override
  String get historyEmpty =>
      'Versiju vēl nav. Niman saglabā vienu, kad sākat rediģēt piezīmi, un '
      'pēc tam ne biežāk kā reizi dažās minūtēs, kamēr rakstāt.';
  @override
  String historyKept(int kept, int limit) =>
      'Saglabātas versijas: $kept no $limit';
  @override
  String get historyBaseKept =>
      'Sinhronizācijas bāze tiek saglabāta arī pāri limitam.';
  @override
  String get historyOff =>
      'Šai bibliotēkai vēsture ir izslēgta '
      '(Iestatījumi, Konteiners un hronoloģija).';
  @override
  String get historyKeepAction => 'Saglabāt šo versiju…';
  @override
  String get historyKeepTitle => 'Saglabāt versiju kā';
  @override
  String historyKeptDone(String name) => 'Saglabāta kā "$name"';
  @override
  String get historyReasonKept => 'saglabāta manuāli';
  @override
  String get historyKeptRelease => 'Pārtraukt saglabāt';
  @override
  String get historyCompareTooltip => 'Salīdzināt divas versijas';
  @override
  String get historyCompareAction => 'Salīdzināt';
  @override
  String get historyComparePick => 'Izvēlieties divas versijas salīdzināšanai';
  @override
  String get historyCompareVersionsSubtitle =>
      'Kas mainījies no vecākās uz jaunāko versiju';
  @override
  String get historyLoadFailed => 'Nevarēja nolasīt vēsturi';
  @override
  String get historyCompareSubtitle => 'Salīdzinājumā ar pašreizējo versiju';
  @override
  String get historyTabChanges => 'Izmaiņas';
  @override
  String get historyTabVersion => 'Versija';
  @override
  String get historyNoChanges => 'Teksts ir tāds pats kā pašreizējā versijā.';
  @override
  String get historyRestoreAction => 'Atjaunot šo versiju';
  @override
  String historyRestoreConfirmTitle(String when) => 'Atjaunot versiju ($when)?';
  @override
  String get historyRestoreConfirmBody =>
      'Pašreizējais teksts vispirms tiek saglabāts vēsturē, tāpēc vienmēr '
      'varēsiet atgriezties.';
  @override
  String get historyRestoreConfirm => 'Atjaunot';
  @override
  String historyRestored(String when) => 'Versija atjaunota ($when)';
  @override
  String get historyRestoreFailed => 'Nevarēja atjaunot versiju';
  @override
  String get actionUndo => 'Atsaukt';
  @override
  String diffLineRange(int start, int end) => 'Rindas $start–$end';
  @override
  String diffLineSingle(int line) => 'Rinda $line';
  @override
  String diffUnchanged(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count nemainīta rinda'
      : '$count nemainītas rindas';
  @override
  String get historyTakeHunk => 'Atjaunot šeit';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Atjaunot 1 izmaiņu' : 'Atjaunot $count izmaiņas';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'Izvēlētās izmaiņas atgriežas pie šīs versijas teksta. Piezīme tās '
      'pašreizējā veidā vispirms tiek saglabāta kā versija, tāpēc vari to '
      'atsaukt.';
  @override
  String get historyNoteChangedReloaded =>
      'Piezīme mainījās, kamēr biji šeit — salīdzinājums ir atjaunināts.';
  @override
  String get historyVersionsTitle => 'Cik versiju glabāt';
  @override
  String get historyVersionsSubtitle => 'Katrai piezīmei';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Nevienu' : '$count';
  @override
  String get historyIntervalTitle => 'Jauna versija ne biežāk kā ik pēc';
  @override
  String get historyIntervalSubtitle =>
      'Rakstot; sākot rediģēt piezīmi, versija tiek saglabāta vienmēr';
  @override
  String get historyIntervalOff => 'Netiek glabāta neviena versija';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transkripcija';
  @override
  String get transcriptionModelTitle => 'Modelis';
  @override
  String get transcriptionModelNone => 'Nav';
  @override
  String get transcriptionLanguageTitle => 'Valoda';
  @override
  String get transcriptionLanguageSubtitle =>
      'Valoda, kurā runā jūsu ierakstos. Norādīt to ir precīzāk nekā ļaut to '
      'noteikt.';
  @override
  String transcriptionLanguageApp(String language) => 'Kā lietotnē ($language)';
  @override
  String get transcriptionLanguageDetect => 'Noteikt automātiski';
  @override
  String get transcriptionModelsTitle => 'Transkripcijas modeļi';
  @override
  String transcriptionModelsUsed(String size) => 'Aizņemti $size';
  @override
  String get transcriptionModelsInstalled => 'Lejupielādēti';
  @override
  String get transcriptionModelsDownloading => 'Notiek lejupielāde';
  @override
  String get transcriptionModelsAvailable => 'Pieejami';
  @override
  String get transcriptionModelsFooter =>
      'Modeļi paliek lietotnes krātuvē šajā ierīcē. Tie netiek kopēti '
      'bibliotēkā un netiek sinhronizēti.';
  @override
  String get transcriptionModelDefault => 'Noklusējums';
  @override
  String get transcriptionModelSlow => 'Lēns';
  @override
  String get transcriptionModelHintTiny => 'Ātrākais, vismazāk precīzs';
  @override
  String get transcriptionModelHintBase =>
      'Labs ātruma un precizitātes līdzsvars';
  @override
  String get transcriptionModelHintSmall => 'Precīzāks, apmēram 3× lēnāks';
  @override
  String get transcriptionModelHintMedium => 'Ļoti precīzs, tālrunī lēns';
  @override
  String get transcriptionModelHintLarge =>
      'Visprecīzākais, vajag daudz atmiņas';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Vai dzēst modeli $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Tiks atbrīvoti $size. Modeli vēlāk varēsiet lejupielādēt atkārtoti.';
  @override
  String get downloadFailed =>
      'Lejupielāde neizdevās. Pārbaudiet savienojumu un mēģiniet vēlreiz.';
  @override
  String get actionRetry => 'Mēģināt vēlreiz';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying =>
      'Savienojums pārtrūka, notiek atkārtots mēģinājums…';
  @override
  String downloadPaused(String progress) => 'Pauzēts: $progress';
  @override
  String get actionResume => 'Turpināt';
  @override
  String get audioTranscribe => 'Transkribēt';
  @override
  String get audioTrim => 'Apgriezt';
  @override
  String get audioTrimWavOnly => 'Apgriezt var tikai WAV ierakstus';
  @override
  String get audioTrimFailed => 'Ierakstu neizdevās apgriezt.';
  @override
  String get audioTrimReplaced => 'Aizstāts. Vecais ieraksts ir atkritnē.';
  @override
  String get audioTranscriptNote => 'Saglabāt transkripciju kā piezīmi';
  @override
  String audioTranscriptNoteExists(String name) => '$name jau pastāv. Aizstāt?';
  @override
  String get audioTranscriptNoteFailed => 'Piezīmi neizdevās saglabāt.';
  @override
  String get audioTranscribeUnsupported => 'Šajā ierīcē tikai WAV ieraksti';
  @override
  String get transcriptionQueued => 'Rindā';
  @override
  String get transcriptionPreparing => 'Sagatavo audio…';
  @override
  String transcriptionRunning(int percent) => 'Transkribē… $percent%';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Lejupielādē $model · $percent%';
  @override
  String get transcriptionSaved => 'Transkripcija pievienota aprakstam';
  @override
  String get transcriptionNoSpeech => 'Šajā ierakstā runa netika atpazīta';
  @override
  String get transcriptionFailed => 'Transkripcija neizdevās';
  @override
  String get transcriptionPickModelTitle => 'Izvēlieties modeli';
  @override
  String get transcriptionPickModelBody =>
      'Transkripcija notiek šajā ierīcē, un ieraksts netiek nekur sūtīts. '
      'Modelis tiek lejupielādēts tikai vienreiz.';
  @override
  String get transcriptionPickModelAction => 'Lejupielādēt un transkribēt';
  @override
  String get transcriptionModelRecommended => 'Ieteicams';
  @override
  String get transcriptionExistingTitle => 'Šim ierakstam jau ir apraksts';
  @override
  String get transcriptionExistingBody =>
      'Aizstāt to ar transkripciju vai pievienot transkripciju zem tā?';
  @override
  String get transcriptionAppend => 'Pievienot zem';
  @override
  String get transcriptionReplace => 'Aizstāt';
  @override
  String get settingsSectionSync => 'Sinhronizācija';
  @override
  String get syncNotConfigured => 'Šai bibliotēkai nav iestatīta';
  @override
  String get syncNeverSynced => 'Vēl nav sinhronizēta';
  @override
  String syncLastSynced(String when) => 'Sinhronizēta $when';
  @override
  String get syncRunning => 'Notiek sinhronizācija…';
  @override
  String syncScreenSubtitle(String library) => 'Bibliotēka $library';
  @override
  String get syncUrlLabel => 'Kataloga adrese';
  @override
  String get syncUrlRequired => 'Ievadiet servera adresi';
  @override
  String get syncUrlHint =>
      'Katalogam jau jābūt izveidotam. Nokopējiet adresi tā, kā '
      'to rāda serveris.';
  @override
  String get syncBackendWebdav => 'WebDAV serveris';
  @override
  String get syncBackendFolder => 'Vietējā mape';
  @override
  String get syncFolderLabel => 'Mape';
  @override
  String get syncFolderChoose => 'Izvēlēties mapi…';
  @override
  String get syncFolderHint =>
      'Šīs ierīces mape, ko sinhronizētu uztur cits rīks — Syncthing, Dropbox, '
      'OneDrive, Google Drive. Bibliotēka ar to sinhronizējas kā ar serveri.';
  @override
  String get syncFolderRequired => 'Vispirms izvēlieties mapi';
  @override
  String get syncHttpWarning =>
      'Nešifrēts savienojums: der caur VPN vai lokālajā tīklā.';
  @override
  String get syncUserLabel => 'Lietotājs';
  @override
  String get syncUserHint =>
      'Atstājiet tukšu, ja serveris neprasa pieteikšanās datus.';
  @override
  String get syncPasswordLabel => 'Parole';
  @override
  String get syncPasswordHint =>
      'Tiek glabāta šīs ierīces atslēgu glabātuvē, nekad '
      'bibliotēkas failos.';
  @override
  String get syncPasswordKeepHint =>
      'Atstājiet tukšu, lai paturētu saglabāto paroli.';
  @override
  String get syncShowPassword => 'Rādīt paroli';
  @override
  String get syncHidePassword => 'Slēpt paroli';
  @override
  String get syncTestAction => 'Pārbaudīt savienojumu';
  @override
  String get syncTesting => 'Notiek pārbaude…';
  @override
  String get syncRetargetWarning =>
      'Mainot adresi vai lietotāju, nākamā sinhronizācija '
      'sāksies no jauna kā pirmā.';
  @override
  String get syncTestOk => 'Savienojums darbojas';
  @override
  String get syncModeFull => 'Pilnais režīms';
  @override
  String get syncModeCompatible => 'Saderības režīms';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Lasīšana, rakstīšana un dzēšana';
  @override
  String get syncCapEtags => 'Failu nospiedumi (ETag)';
  @override
  String get syncCapNoEtags => 'Nav failu nospiedumu (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Salīdzina izmēru un datumu; šaubu gadījumā lejupielādē '
      'vēlreiz';
  @override
  String get syncCapGuarded => 'Aizsargāta rakstīšana';
  @override
  String get syncCapUnguarded => 'Neaizsargāta rakstīšana';
  @override
  String get syncCapUnguardedDetail =>
      'Tieši pirms rakstīšanas pārbauda failu serverī';
  @override
  String get syncCapMove => 'Pārsauc bez atkārtotas augšupielādes';
  @override
  String get syncCapNoMove => 'Serverī nevar pārsaukt';
  @override
  String get syncCapNoMoveDetail =>
      'Pārsaukšana kļūst par dzēšanu un jaunu augšupielādi';
  @override
  String get syncCompatibleNote =>
      'Saderības režīmā sinhronizācija darbojas tāpat, tikai ar '
      'dažiem papildu pieprasījumiem.';
  @override
  String get syncTestInvalidUrl => 'Nederīga adrese';
  @override
  String get syncTestInvalidUrlHint =>
      'Ievadiet http:// vai https:// adresi bez lietotāja un '
      'paroles.';
  @override
  String get syncTestOffline => 'Serveris nav sasniedzams';
  @override
  String get syncTestOfflineHint =>
      'Vai VPN ir ieslēgts? 10.x vai 192.168.x adrese darbojas '
      'tikai no tā paša tīkla.';
  @override
  String get syncTestAuth => 'Lietotājs vai parole noraidīta';
  @override
  String get syncTestAuthHint => 'Pārbaudiet tos un mēģiniet vēlreiz.';
  @override
  String get syncTestNotFound => 'Katalogs neeksistē';
  @override
  String get syncTestNotFoundHint =>
      'Izveidojiet to serverī vai izlabojiet adresi.';
  @override
  String get syncTestUnsupported => 'Tas nav WebDAV katalogs';
  @override
  String get syncTestUnsupportedHint => 'Serveris atbild, bet ne kā WebDAV.';
  @override
  String get syncTestFailed => 'Pārbaude neizdevās';
  @override
  String get syncSaveFailed =>
      'Iestatījumi netika saglabāti: paroli šeit neizdevās saglabāt.';
  @override
  String get syncTestCertificate => 'Sertifikātam neuzticas';
  @override
  String get syncTestCertificateHint =>
      'Sertifikātu nevar pārbaudīt. Uzticieties tam tikai tad, ja tā '
      'nospiedums sakrīt ar to, ko rāda serveris.';
  @override
  String get syncCertTrustTitle => 'Uzticēties šim sertifikātam?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Sertifikātu $host nevar pārbaudīt.\n\nSHA-256 '
      'nospiedums:\n$fingerprint\n\nUzticieties tam tikai tad, ja tas ir '
      'gaidītais sertifikāts. Niman šim galamērķim pieņem tikai šo '
      'sertifikātu un nevienu citu.';
  @override
  String get syncCertTrustAction => 'Uzticēties šim sertifikātam';
  @override
  String get syncCertTrustedTitle => 'Sertifikātam uzticas';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Aizmirst šo sertifikātu?';
  @override
  String get syncCertForgetBody =>
      'Šis galamērķis atkal tiek pārbaudīts pret ierīces sertifikātu krātuvi, '
      'un pašparakstīts sertifikāts būs jāapstiprina vēlreiz. Nekas cits '
      'nemainās.';
  @override
  String get syncCertForgetAction => 'Aizmirst';
  @override
  String get syncNowAction => 'Sinhronizēt tagad';
  @override
  String get syncSectionServer => 'Serveris';
  @override
  String get syncServerRow => 'Adrese, lietotājs un parole';
  @override
  String get syncRetestTitle => 'Vēlreiz pārbaudīt serveri';
  @override
  String syncProbedAgo(String when) => 'Pēdējā pārbaude $when';
  @override
  String get syncDisconnectTitle => 'Atvienot šo bibliotēku';
  @override
  String get syncDisconnectSubtitle => 'Faili paliek šeit un serverī';
  @override
  String get syncDisconnectConfirmTitle => 'Atvienot sinhronizāciju?';
  @override
  String get syncDisconnectConfirmBody =>
      'Šī bibliotēka šajā ierīcē vairs netiks sinhronizēta. '
      'Neviens fails netiek dzēsts ne šeit, ne serverī. Ja to '
      'pievienosiet atkārtoti, pirmā sinhronizācija sāksies no '
      'jauna.';
  @override
  String get syncDisconnectConfirm => 'Atvienot';
  @override
  String get syncFirstTitle => 'Pirmā sinhronizācija';
  @override
  String get syncFirstIntro => 'Bibliotēka salīdzināta ar katalogu serverī:';
  @override
  String get syncFirstUpload => 'Augšupielādēt';
  @override
  String get syncFirstDownload => 'Lejupielādēt';
  @override
  String get syncFirstBoth => 'Abās pusēs';
  @override
  String get syncFirstBothHint =>
      'Vienādi: bez pārsūtīšanas. Atšķirīgi: jāatrisina';
  @override
  String get syncFirstNoDelete =>
      'Pirmā sinhronizācija neko nedzēš ne šeit, ne serverī.';
  @override
  String get syncStartAction => 'Sākt';
  @override
  String syncMassTrashTitle(int count) =>
      'Pārvietot failus uz konteineru ($count)?';
  @override
  String syncMassTrashBody(int count, int total) =>
      'Serverī trūkst $count no $total sinhronizētajiem failiem. '
      'Parasti tas nozīmē nepareizu adresi, nepievienotu NAS '
      'disku vai kļūdas pēc iztukšotu katalogu.';
  @override
  String get syncMassTrashHint =>
      'Ja tiešām tos izdzēsāt citā ierīcē, apstipriniet: šeit '
      'tie tiks pārvietoti uz konteineru.';
  @override
  String get syncMassTrashConfirm => 'Pārvietot uz konteineru';
  @override
  String syncMassDeleteTitle(int count) => 'Dzēst failus no servera ($count)?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      'Šeit trūkst $count no $total sinhronizētajiem failiem. Ja '
      'neesat tos dzēsis, atceliet un pārbaudiet bibliotēkas '
      'katalogu.';
  @override
  String get syncMassDeleteConfirm => 'Dzēst no servera';
  @override
  String get syncStageConnecting => 'Savienojas ar serveri…';
  @override
  String get syncStageComparing => 'Salīdzina ar serveri…';
  @override
  String syncStageApplying(int done, int total) =>
      'Sinhronizē · $done no $total';
  @override
  String get syncStatusWarnings => 'Sinhronizēta ar brīdinājumiem';
  @override
  String syncConflictsHeader(int count) => 'Mainīti šeit un serverī · $count';
  @override
  String get syncConflictHint => 'Neviena versija netika aizskarta';
  @override
  String get syncResolveAction => 'Atrisināt';
  @override
  String syncFailuresHeader(int count) => 'Nav sinhronizēti · $count';
  @override
  String get syncFailuresHint =>
      'Tiks mēģināts vēlreiz nākamajā sinhronizācijā';
  @override
  String get syncAbortAuth => 'Serveris noraidīja paroli';
  @override
  String get syncAbortMissingPassword => 'Parole nav saglabāta';
  @override
  String get syncAbortOffline => 'Serveris nav sasniedzams';
  @override
  String get syncAbortRemoteMissing => 'Katalogs serverī vairs nepastāv';
  @override
  String get syncAbortUnsupported => 'Serveris vairs nedarbojas kā WebDAV';
  @override
  String get syncAbortFailed => 'Sinhronizācija neizdevās';
  @override
  String get syncAbortNotConfirmed => 'Sinhronizācija atcelta';
  @override
  String get syncAbortNothingTouched =>
      'Neviens fails netika aizskarts. Jūsu izmaiņas paliek šeit '
      'līdz nākamajai veiksmīgajai sinhronizācijai.';
  @override
  String syncLastSuccess(String when) =>
      'Pēdējā veiksmīgā sinhronizācija $when';
  @override
  String get syncNoSuccessYet => 'Vēl nav nevienas veiksmīgas sinhronizācijas';
  @override
  String get syncUpdatePasswordAction => 'Atjaunināt paroli';
  @override
  String get syncRetryAction => 'Mēģināt vēlreiz';
  @override
  String get syncOpenSettingsAction => 'Iestatījumi';
  @override
  String syncTrashedSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Sinhronizēta · $count citur izdzēsts fails ir konteinerā'
      : 'Sinhronizēta · $count citur izdzēsti faili ir konteinerā';
  @override
  String syncConflictsSnack(int count) => count % 10 == 1 && count % 100 != 11
      ? 'Sinhronizēta · $count konflikts jāatrisina'
      : 'Sinhronizēta · $count konflikti jāatrisina';
  @override
  String get syncShowAction => 'Rādīt';
  @override
  String get syncConflictTitle => 'Atrisināt konfliktu';
  @override
  String get syncConflictBinary =>
      'Tas nav teksta fails: izvēlieties, kuru kopiju paturēt.';
  @override
  String get syncConflictKeepNote =>
      'Kopija, ko nepaturat, paliek piezīmes vēsturē.';
  @override
  String get syncKeepLocal => 'Paturēt šīs ierīces versiju';
  @override
  String get syncKeepRemote => 'Paturēt servera versiju';
  @override
  String get syncConflictLoadFailed => 'Nevarēja nolasīt abas versijas';
  @override
  String get syncResolveFailed => 'Nevarēja atrisināt konfliktu';
  @override
  String get syncResolved => 'Konflikts atrisināts';
  @override
  String get syncConflictMoved =>
      'Viena no versijām pa to laiku mainījās: konflikts nolasīts no jauna, '
      'izvēlies vēlreiz.';
  @override
  String get syncSectionWhen => 'Kad sinhronizēt';
  @override
  String get syncAutoTitle => 'Automātiski';
  @override
  String get syncAutoSubtitle =>
      'Pēc izmaiņām, atverot un ik pēc noteikta laika';
  @override
  String get syncIntervalTitle => 'Servera pārbaudes intervāls';
  @override
  String get syncIntervalSubtitle => 'Tikai kamēr lietotne ir atvērta';
  @override
  String get syncIntervalDialogBody =>
      'Lai redzētu citās ierīcēs veiktās izmaiņas, kamēr lietotne ir atvērta. '
      'Ar „Nekad“ – tikai pēc izmaiņām un atverot.';
  @override
  String syncIntervalMinutes(int count) =>
      count % 10 == 1 && count % 100 != 11 ? '$count minūte' : '$count minūtes';
  @override
  String get syncIntervalNever => 'Nekad';
  @override
  String get syncWifiOnlyTitle => 'Tikai Wi-Fi tīklā';
  @override
  String get syncWifiOnlySubtitle =>
      'Ar mobilajiem datiem sinhronizēt tikai manuāli';
  @override
  String syncPendingChanges(int count) => count % 10 == 1 && count % 100 != 11
      ? '$count izmaiņa gaida'
      : '$count izmaiņas gaida';
  @override
  String syncRetryIn(String wait) => 'atkārtots mēģinājums pēc $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Gaida Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Gaida savienojumu';
  @override
  String get syncMobileDataHint =>
      '„Sinhronizēt tagad“ tomēr izmanto mobilos datus.';
  @override
  String get syncQueueKeptHint =>
      'Izmaiņas paliek šeit, pat ja aizverat lietotni, un tiek nosūtītas '
      'pašas, kad serveris atbild.';
  @override
  String get syncAutoPaused => 'Automātiskā sinhronizācija apturēta';
  @override
  String get syncPausedAuthHint =>
      'Tā atsāksies, kad atjaunināsiet paroli vai sinhronizēsiet manuāli.';
  @override
  String get syncPausedServerHint =>
      'Tā atsāksies, kad izlabosiet adresi vai sinhronizēsiet manuāli.';
  @override
  String get syncPausedConfirmHint =>
      '„Sinhronizēt tagad“ parāda, kas tiktu noņemts, un vispirms pajautā.';
  @override
  String get syncNeedsConfirmation => 'Gaida jūsu apstiprinājumu';
  @override
  String get syncMergeIntro =>
      'Izmaiņas, kas nepārklājas, jau ir sapludinātas; tur, kur tās pārklājas, '
      'izvēlieties, ko paturēt.';
  @override
  String get syncMergeClean =>
      'Abas versijas sapludinās pašas: nekas nepārklājas.';
  @override
  String get syncMergeNoBase =>
      'Nav kopīgas versijas, uz kuras apvienot: katrā vietā, kur abas kopijas '
      'atšķiras, izvēlies tu.';
  @override
  String syncMergeOverlap(int index, int total) =>
      'Pārklājums $index no $total';
  @override
  String get syncMergeFromLocal => 'No šīs ierīces';
  @override
  String get syncMergeFromRemote => 'No servera';
  @override
  String get syncMergeRemovedLines => 'Noņemtās rindas';
  @override
  String get syncMergeAbsentLines => 'Nav šajā kopijā';
  @override
  String get syncMergeKeepLocal => 'Manas';
  @override
  String get syncMergeKeepRemote => 'Servera';
  @override
  String get syncMergeKeepBoth => 'Abas';
  @override
  String get syncMergeSave => 'Saglabāt sapludinājumu';
  @override
  String get syncMergeKeepWhole => 'Vai paturiet vienu veselu kopiju';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Izlaist';
  @override
  String get welcomeNext => 'Tālāk';
  @override
  String get welcomeBack => 'Atpakaļ';
  @override
  String get welcomeStart => 'Sāc rakstīt';
  @override
  String get welcomeClose => 'Aizvērt';
  @override
  String get welcomeNotesTitle => 'Tavi pieraksti ir faili';
  @override
  String get welcomeNotesBody =>
      'Viens pieraksts ir viens .md fails mapēs, kuras izvēlies. Nav '
      'konta un nav mūsu formāta: tie paliek tavi arī bez Niman un '
      'sinhronizējas ar tavu serveri.';
  @override
  String get welcomeModesTitle => 'Raksti, kā tev patīk';
  @override
  String get welcomeModesBody =>
      'Redzi pierakstu jau noformētu, kamēr raksti, vai raksti tā '
      'Markdown. Ar [[ pievieno saiti uz citu pierakstu; formulas un '
      'diagrammas uzzīmējas pašas.';
  @override
  String get welcomeKindsTitle => 'Pieraksts var būt kas vairāk';
  @override
  String get welcomeKindsBody =>
      'Iepirkumu saraksts, dēlis, kartīšu kava, prezentācija. Mainās '
      'tikai skats: fails paliek pieraksts.';
  @override
  String get welcomeWorkTitle => 'Ķeries pie kaut kā liela';
  @override
  String get welcomeWorkBody =>
      'Projekts satur kopā romānu, kursu, diplomdarbu vai programmatūru. '
      'Uz tāfeles izkārto pierakstus un attēlus un savieno tos ar '
      'bultiņām.';
  @override
  String get welcomeReadTitle => 'Lasi un mācies';
  @override
  String get welcomeReadBody =>
      'PDF, grāmatas un komiksi atveras tur, kur beidzi lasīt. Tas, ko '
      'izcel, nonāk pierakstā un var kļūt par kartītēm atkārtošanai.';
  @override
  String get welcomeDaysTitle => 'Seko savām dienām';
  @override
  String get welcomeDaysBody =>
      'Uzdevumi ar termiņiem un atgādinājumiem, pieraksts dienā '
      'dienasgrāmatā, notikumi kalendārā. Sākums savāc to, kas vajadzīgs '
      'šodien.';
  @override
  String get welcomeQuestionTitle => 'Vai esi jau rakstījis Markdown?';
  @override
  String get welcomeQuestionNote =>
      'Tas tikai nosaka, kā lietotne startē. Jebkuru redaktoru vari '
      'ieslēgt vai izslēgt sadaļā Iestatījumi → Redaktors jebkurā '
      'laikā.';
  @override
  String get welcomeAnswerNone => 'Nekad';
  @override
  String get welcomeAnswerNoneHint =>
      'Tiešraides redaktors, un Markdown avots netiek piedāvāts, '
      'kamēr to neieslēdz.';
  @override
  String get welcomeAnswerSome => 'Mazliet';
  @override
  String get welcomeAnswerSomeHint =>
      'Tiešraides redaktors atver piezīmes; Markdown avots ir vienu '
      'slēdzi tālāk.';
  @override
  String get welcomeAnswerFluent => 'Visu laiku';
  @override
  String get welcomeAnswerFluentHint => 'Markdown avots, kā lietotne nāk.';
  @override
  String get welcomeTourOffer => 'Parādi man lietotni';
  @override
  String get welcomeTourOfferNote =>
      'Apskats sākas, kad tava pirmā bibliotēka ir atvērta, un '
      'norāda uz īstajiem vadības elementiem.';
  @override
  String get welcomeDeckCommand => 'Ko Niman prot';
  @override
  String get welcomeTourCommand => 'Veic apskatu';
  @override
  String get tourDone => 'Gatavs';
  @override
  String get tourOfferTitle => 'Vai pavadīt tevi?';
  @override
  String get tourOfferBody =>
      'Daži soļi cauri lietotnei, norādot uz īstajiem vadības '
      'elementiem. Vari apstāties jebkurā solī un vēlāk turpināt no '
      'komandu paletes.';
  @override
  String get tourOfferYes => 'Parādi';
  @override
  String get tourOfferNo => 'Ne tagad';
  @override
  String get tourTreeTitle => 'Tava bibliotēka';
  @override
  String get tourTreeBody =>
      'Šī ir mape, ko izvēlējies, mape pa mapei. Viss, ko dari '
      'failam ārpus Nimana, parādās šeit tajā mirklī, kad tas '
      'nonāk.';
  @override
  String get tourCreateTitle => 'Izveido piezīmi';
  @override
  String get tourCreateBody =>
      'Piezīmes, saraksti, balss piezīmes, veidnes, mapes un ātrā piezīme '
      'sākas visas šeit.';
  @override
  String get tourNoteTitle => 'Viena piezīme vienlaikus';
  @override
  String get tourNoteBody =>
      'Piezīme uz ekrāna; atvērtās paliek cilnēs virs tās, un platā '
      'logā blakus var atvērties otrs panelis.';
  @override
  String get tourModesTitle => 'Trīs veidi, kā rakstīt';
  @override
  String get tourModesBody =>
      'Raksti Markdown avotu, raksti to tā, kā tas lasās, vai lasi '
      'to — šis slēdzis ir pa piezīmei, un bibliotēkas iestatījums '
      'izlemj, kas atveras.';
  @override
  String get tourToolbarTitle => 'Rīkjosla';
  @override
  String get tourToolbarBody =>
      'Formatēšana rindā, kurā esi, un tās pašas darbības ar labo '
      'klikšķi. Katra konstrukcija, ko Niman lasa, ir špikerī.';
  @override
  String get tourCheatsheetTitle => 'Katra konstrukcija, rakstīta blakus';
  @override
  String get tourCheatsheetBody =>
      'Šis ir špikeris. Katru piemēru var kopēt, un Ievietot '
      'ievieto to atvērtajā piezīmē.';
  @override
  String get tourCheatsheetOpen => 'Atver to';
  @override
  String get tourDockTitle => 'Struktūra, cilpes, vēsture';
  @override
  String get tourDockBody =>
      'Piezīmes struktūra, tās cilpes un iepriekšējās versijas, '
      'blakus. Tālrunī piezīmes izvēlne atver tos pašus trīs.';
  @override
  String get tourLibraryTitle => 'Bibliotēkas izvēlne';
  @override
  String get tourLibraryBody =>
      'Tava bibliotēka ir nosaukta joslas sākumā. Tās izvēlne atver citu '
      'bibliotēku, parāda sinhronizāciju, importē mapi un aizver šo.';
  @override
  String get tourPlacesBody =>
      'Sākums, Piezīmes, Uzdevumi, Dienasgrāmata, Grāmatas, Mācības, '
      'Projekti un Statistika, katrs ar savu nosaukumu. Labais klikšķis '
      'uz viena atver tā izvēlni: atver to blakus piezīmēm vai paslēp no '
      'joslas.';
  @override
  String get tourBarBody =>
      'Četras vietas, ko lieto visvairāk; tās izvēlas Iestatījumi → '
      'Navigācija. Pārējās ir sadaļā Vairāk.';
  @override
  String get tourColumnTitle => 'Sleja katrai vietai';
  @override
  String get tourColumnBody =>
      'Blakus piezīmēm katrai vietai ir sava sleja: Piezīmju koks, '
      'Uzdevumu skati, Dienasgrāmatas mēnesis, Grāmatu plaukti, Mācību '
      'komplekti. Nospiežot vietu, kurā esi, sleja tiek parādīta vai '
      'paslēpta.';
  @override
  String get tourSearchBody =>
      'Piezīmes, uzdevumi, komandas un iestatījumi vienā meklēšanā: '
      'raksti, lai pārietu uz vienu no tiem vai to izpildītu.';
  @override
  String get tourCreatePhoneBody =>
      'Pluss atver lapu Jauns: piezīmi, uzdevumu, notikumu, šodienas '
      'dienasgrāmatas ierakstu un citu. Turot nospiestu, tas veido to, '
      'kam vieta paredzēta.';
  @override
  String get tourMoreBody =>
      'Vietas, ko josla izlaiž, pēc tam bibliotēka — pārslēgšana, '
      'sinhronizācija, imports, konteiners — un Iestatījumi.';
  @override
  String get tourNotePhoneBody =>
      'Piezīme ekrānā. Atvērtās piezīmes paliek atvērtas: skaitlis tās '
      'joslā atver to sarakstu.';
  @override
  String welcomePageOf(int page, int of) => '$page / $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Atzīmēt iegultos ķekstiņus';
  @override
  String get cascadeChecklistSubtitle =>
      'Ķekstiņa atzīmēšana atzīmē arī zem tā iegultos. Atzīmes '
      'noņemšana tos atstāj kā ir.';
  @override
  String get linkPreviewTitle => 'Saišu priekšskatījums';
  @override
  String get linkPreviewSubtitle =>
      'Virziet peli virs saites lasīšanas skatā vai turiet nospiestu Ctrl '
      '(Mac datorā ⌘) virs saites redaktorā, lai mazā kartītē redzētu '
      'piezīmi, uz kuru tā norāda. Skārienekrānā lasīšanas skatā ilgi '
      'nospiediet saiti.';
  @override
  String get linkPreviewOpen => 'Atvērt';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Pārbūvēt indeksu';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Vai domājāt $fix?';
  @override
  String get templateHintNoFix =>
      'Labojums netiek piedāvāts — teksts paliek tāds, kā rakstīts.';
  @override
  String get templateHintFixAction => 'Labot';
  @override
  String get templateHintDismissAction => 'Noraidīt';
  @override
  String templateProblems(int count) =>
      count % 10 == 0 || (count % 100 >= 11 && count % 100 <= 19)
      ? '$count problēmu šajā šablonā'
      : count % 10 == 1
      ? '$count problēma šajā šablonā'
      : '$count problēmas šajā šablonā';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Virsraksti: $named';
  @override
  String wikilinkBlocksIn(String named) => 'Bloki: $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Virsraksti visā bibliotēkā';
  @override
  String get wikilinkBlocksEverywhere => 'Bloki visā bibliotēkā';
  @override
  String wikilinkPlacesIn(String named) => 'Vietas: $named';
  @override
  String get wikilinkThisNote => 'šī piezīme';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Neviens virsraksts neatbilst „$query”.';
  @override
  String wikilinkNoMatchBlock(String query) =>
      'Neviens bloks neatbilst „$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Neviena piezīme neatbilst „$query”.';
  @override
  String wikilinkNoMatchFile(String query) =>
      'Neviens fails neatbilst “$query”.';
  @override
  String get wikilinkNoHeading =>
      'šai piezīmei nav virsraksta ar šādu nosaukumu';
  @override
  String get wikilinkNoBlock => 'šai piezīmei nav bloka ar šādu ID';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'nevienai bibliotēkas piezīmei nav šāda virsraksta';
  @override
  String get wikilinkNoBlockAnywhere =>
      'nevienai bibliotēkas piezīmei nav bloka ar šādu ID';
  @override
  String get wikilinkNoNote =>
      'bibliotēkā nekas nav ar šādu nosaukumu vai aizstājvārdu';
  @override
  String wikilinkAlias(String alias) => 'aizstājvārds $alias';
  @override
  String get wikilinkBookNote =>
      'Lappuse tiek izvēlēta, nevis nosaukta no saraksta: ierakstiet tās '
      'numuru.';
  @override
  String get wikilinkFooterMove => 'pārvietot';
  @override
  String get wikilinkFooterOr => 'vai';
  @override
  String get wikilinkFooterInsert => 'ievietot';
  @override
  String get wikilinkFooterClose => 'aizvērt';
  @override
  String get suggesterPageHint => 'ierakstiet skaitli';
  @override
  String get suggesterChapterHint => 'nosauciet failu grāmatā';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'atvērtas krokainās iekavas bez aizvēršanas: nekas neaizver šo vietturi';
  @override
  String get templateProblemEmptyPlaceholder =>
      'tukšs vietturis: starp iekavām nav nosaukuma';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'nezināms vietturis „$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '„$name” bez etiķetes: tas neko nejautā, un vietturis paliek savā vietā';
  @override
  String templateProblemCounterNoName(String name) =>
      '„$name” bez nosaukuma: tas neko neskaita, un vietturis paliek savā '
      'vietā';
  @override
  String templateProblemCursorFilters(String name) =>
      '„$name” nepieņem filtrus: kursors netiek novietots, un vietturis paliek '
      'savā vietā';
  @override
  String get templateProblemUnclosedQuote =>
      'neaizvērtas pēdiņas datuma formātā: viss pēc tām tiek lasīts kā parasts '
      'teksts';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'nezināms datuma tokens „$token”';
  @override
  String get templateProblemEmptyFilter =>
      'tukšs filtrs: pēc „|” nav nosaukuma';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '„$filter” pārvieto datumu: pārvietošanu pieņem tikai $formats, un tikai '
      'pirms jebkura cita filtra';
  @override
  String templateProblemNotADateMove(String filter) =>
      '„$filter” nav datuma pārvietošana: pārvietošana ir skaitlis un vienība, '
      'piemēram, „+7d” vai „-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '„$filter” pieskaņojas $units, nevis „$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '„$filter” platuma dēļ vajag skaitli, un „$argument” nav skaitlis';
  @override
  String templateProblemUnknownFilter(String name) => 'nezināms filtrs „$name”';
  @override
  String get diagramTitle => 'Diagramma';

  @override
  String get fullScreen => 'Pilnekrāns';
  @override
  String get commandInsertDiagram => 'Ievietot diagrammu…';

  @override
  String get toolbarDiagram => 'Diagramma';

  @override
  String diagramAllKinds(int count) => 'Visi veidi ($count)';

  @override
  String get diagramCommonKinds => 'Biežākie veidi';

  @override
  String diagramOpensBuilder(String kind) => '$kind, atver veidotāju';

  @override
  String diagramInsertsStarter(String kind) => '$kind, ievieto sākuma paraugu';

  @override
  String get diagramKindFlowchart => 'Blokshēma';

  @override
  String get diagramHintFlowchart => 'Soļi un izvēles';

  @override
  String get diagramKindSequence => 'Secības diagramma';

  @override
  String get diagramHintSequence => 'Ziņojumi pēc kārtas';

  @override
  String get diagramKindPie => 'Sektoru diagramma';

  @override
  String get diagramHintPie => 'Daļas no veseluma';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Uzdevumi pa datumiem';

  @override
  String get diagramKindMindMap => 'Prāta karte';

  @override
  String get diagramHintMindMap => 'Idejas ap sakni';

  @override
  String get diagramKindTimeline => 'Laika josla';

  @override
  String get diagramHintTimeline => 'Notikumi pēc kārtas';

  @override
  String get diagramKindClass => 'Klašu diagramma';

  @override
  String get diagramHintClass => 'Tipi un saites';

  @override
  String get diagramKindState => 'Stāvokļu diagramma';

  @override
  String get diagramHintState => 'Stāvokļi un pārejas';

  @override
  String get diagramKindEr => 'Entītiju attiecības';

  @override
  String get diagramHintEr => 'Entītijas un saites';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Cilvēki un sistēmas';

  @override
  String get diagramKindRequirement => 'Prasības';

  @override
  String get diagramHintRequirement => 'Vajadzības un atbilstība';

  @override
  String get diagramKindJourney => 'Lietotāja ceļojums';

  @override
  String get diagramHintJourney => 'Kā noritēja uzdevums';

  @override
  String get diagramKindGitGraph => 'Git grafs';

  @override
  String get diagramHintGitGraph => 'Zari un commit';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Kartes kolonnās';

  @override
  String get diagramKindQuadrant => 'Kvadranti';

  @override
  String get diagramHintQuadrant => 'Punkti uz divām asīm';

  @override
  String get diagramKindXyChart => 'XY diagramma';

  @override
  String get diagramHintXyChart => 'Joslas un līnijas';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Plūsmas starp mezgliem';

  @override
  String get diagramKindBlock => 'Bloki';

  @override
  String get diagramHintBlock => 'Bloki režģī';

  @override
  String get diagramKindPacket => 'Pakete';

  @override
  String get diagramHintPacket => 'Lauki pa bitiem';

  @override
  String get diagramKindRadar => 'Radars';

  @override
  String get diagramHintRadar => 'Līknes pa asīm';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Koks kā laukumi';

  @override
  String get diagramKindArchitecture => 'Arhitektūra';

  @override
  String get diagramHintArchitecture => 'Pakalpojumi un saites';

  @override
  String get commandExpandSelection => 'Izvērst atlasi';

  @override
  String get commandShrinkSelection => 'Sašaurināt atlasi';

  @override
  String get commandGoToHeading => 'Pāriet uz virsrakstu';

  @override
  String get commandGoToLine => 'Pāriet uz rindu';

  @override
  String get commandNextHeading => 'Nākamais virsraksts';

  @override
  String get commandPreviousHeading => 'Iepriekšējais virsraksts';

  @override
  String get commandToggleFold => 'Pārslēgt sakļaušanu';

  @override
  String get commandFoldAll => 'Sakļaut visu';

  @override
  String get commandUnfoldAll => 'Izvērst visu';

  @override
  String goToLineHint(int line, int lines) =>
      'Rinda $line no $lines. Ievadiet rindas numuru vai rinda:kolonna.';

  @override
  String get commandInsertTemplate => 'Ievietot šablonu';
  @override
  String get commandInsertColumns => 'Ievietot kolonnas';

  @override
  String get commandInsertEisenhower => 'Ievietot Eisengauera matricu';

  @override
  String get eisenhowerMatrix => 'Eisengauera matrica';

  @override
  String get commandInsertMindMap => 'Ievietot prāta karti';

  @override
  String get commandConvertListToMindMap => 'Pārvērst sarakstu prāta kartē';
  @override
  String get commandMoveLineUp => 'Pārvietot rindu uz augšu';
  @override
  String get commandMoveLineDown => 'Pārvietot rindu uz leju';
  @override
  String get commandDuplicateLineUp => 'Dublēt rindu uz augšu';
  @override
  String get commandDuplicateLineDown => 'Dublēt rindu uz leju';
  @override
  String get commandDeleteLine => 'Dzēst rindu';
  @override
  String get commandInsertLineBelow => 'Ievietot rindu zemāk';
  @override
  String get commandInsertLineAbove => 'Ievietot rindu augstāk';
  @override
  String get commandSelectLine => 'Atlasīt rindu';

  @override
  String get commandFormatTable => 'Formatēt tabulu';
  @override
  String get commandGoToMatchingBracket => 'Pāriet uz atbilstošo iekavu';
  @override
  String get commandToggleComment => 'Pārslēgt komentāru';
  @override
  String get commandJoinLines => 'Apvienot rindas';
  @override
  String get commandUpperCase => 'Pārveidot par lielajiem burtiem';
  @override
  String get commandLowerCase => 'Pārveidot par mazajiem burtiem';
  @override
  String get commandTitleCase => 'Pārveidot uz virsraksta burtiem';
  @override
  String get commandSortLinesAscending => 'Kārtot rindas augošā secībā';
  @override
  String get commandSortLinesDescending => 'Kārtot rindas dilstošā secībā';
  @override
  String get toolMindMapSubtitle =>
      'Aizstāj sarakstu pie kursora ar prāta karti';

  @override
  String get toolMindMapNeedsList => 'Kursors nav sarakstā';

  @override
  String get toolEisenhowerSubtitle =>
      'Režģis ar steidzamiem un svarīgiem uzdevumiem';

  @override
  String get eisenhowerUrgent => 'Steidzami';

  @override
  String get eisenhowerNotUrgent => 'Nav steidzami';

  @override
  String get eisenhowerImportant => 'Svarīgi';

  @override
  String get eisenhowerNotImportant => 'Nav svarīgi';

  @override
  String get toolNeedsEditor => 'Piezīme nav atvērta redaktorā';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Teksta atpazīšana';

  @override
  String get ocrIntro =>
      'Nolasa skenētu PDF un attēlu tekstu piezīmē blakus tiem. '
      'Viss darbojas šajā ierīcē: dzinējs un katra valoda tiek '
      'lejupielādēti vienreiz, kad pirmo reizi vajadzīgi.';

  @override
  String get ocrEngineTitle => 'Dzinējs';

  @override
  String get ocrEngineSystem => 'Sistēmas bibliotēka';

  @override
  String get ocrEngineBundled => 'Iekļauts lietotnē';

  @override
  String get ocrEngineUnavailable => 'Šai ierīcei nav dzinēja';

  @override
  String get ocrEngineDeleteTitle => 'Vai dzēst dzinēju?';

  @override
  String get ocrQualityTitle => 'Kvalitāte';

  @override
  String get ocrQualityFast => 'Ātrā';

  @override
  String get ocrQualityBest => 'Labākā';

  @override
  String get ocrQualityHint =>
      'Ātrā: 1–4 MB katrai valodai, žigla jebkurā ierīcē. Labākā: '
      '10–15 MB katrai valodai, labāka grūtiem skenējumiem, divas '
      'līdz trīs reizes lēnāka. Katrai kvalitātei ir savas valodas.';

  @override
  String get ocrLanguageTitle => 'Noklusējuma valoda';

  @override
  String get ocrAlsoTitle => 'Otrā valoda';

  @override
  String get ocrAlsoSubtitle => 'Lapām, kurās jaucas divas valodas';

  @override
  String get ocrAlsoNone => 'Nav';

  @override
  String ocrOnDevice(String size) => 'Šajā ierīcē · $size';

  @override
  String get ocrOtherLanguages => 'Citas valodas';

  @override
  String ocrSearchLanguages(int count) => 'Meklēt starp $count valodām';

  @override
  String get ocrLanguageDefault => 'Noklusējums';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Vai dzēst $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Tiks atbrīvoti $size. Fails tiks lejupielādēts vēlreiz, kad '
      'tas būs vajadzīgs teksta atpazīšanai.';

  @override
  String get ocrRecognizeAction => 'Atpazīt tekstu';

  @override
  String get ocrPagesTitle => 'Lapas';

  @override
  String ocrPagesAll(int count) => 'Visas $count';

  @override
  String ocrPagesThis(int page) => 'Šī lapa ($page)';

  @override
  String get ocrPagesFrom => 'No';

  @override
  String get ocrPagesTo => 'līdz';

  @override
  String get ocrSavedAs => 'Tiks saglabāts kā';

  @override
  String get ocrSavedAsHint =>
      'Piezīme blakus failam, viena sadaļa katrai lapai. Meklēšana '
      'to atrod kā jebkuru piezīmi.';

  @override
  String get ocrPdfHasText =>
      'Šajā PDF jau ir teksts: iespējams, to nav jāatpazīst.';

  @override
  String ocrNeedsDownload(String size) => 'Vispirms lejupielāde $size';

  @override
  String get ocrNeedsDownloadHint =>
      'Tikai vienreiz: pēc tam darbojas bezsaistē.';

  @override
  String get ocrDownloadAndRecognize => 'Lejupielādēt un atpazīt';

  @override
  String ocrRecognizing(int page, int total) => 'Atpazīst lp. $page no $total';

  @override
  String get ocrPreparing => 'Lejupielādē to, kas vajadzīgs atpazīšanai…';

  @override
  String ocrRecognized(int words) => 'Teksts atpazīts · vārdi: $words';

  @override
  String get ocrOpenText => 'Atvērt tekstu';

  @override
  String get ocrFailed => 'Teksta atpazīšana neizdevās';

  @override
  String get commandNeedOcrFile => 'Ekrānā jābūt PDF vai attēlam';

  @override
  String get ocrTextTitle => 'Teksts';

  @override
  String get ocrScanTitle => 'Skenējums';

  @override
  String get ocrOpenAsNote => 'Atvērt kā piezīmi';

  @override
  String get ocrShowText => 'Rādīt tekstu';

  @override
  String get ocrHideText => 'Paslēpt tekstu';

  @override
  String get ocrCopyText => 'Kopēt';
  @override
  String get ocrAreaTitle => 'Atpazītais teksts';
  @override
  String get ocrAreaAction => 'Apgabala teksts';
  @override
  String get ocrAreaNothing => 'Teksts nav atrasts.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      '$page. lp.: $lines rindas zaudēja vietu skenējumā. Piezīmes '
      'tur attiecas uz visu lapu.';

  @override
  String ocrRecognizeAgain(int page) => 'Atpazīt $page. lp. vēlreiz';

  @override
  String get captureWebPage => 'Saglabāt tīmekļa lapu';

  @override
  String get capturePageField => 'Lapa';

  @override
  String get captureFromClipboard => 'Ņemts no starpliktuves.';

  @override
  String get captureInvalidUrl =>
      'Tīmekļa adrese sākas ar http:// vai https://.';

  @override
  String get captureRead => 'Lasīt';

  @override
  String get captureDownloading => 'Lejupielādē…';

  @override
  String captureDownloaded(String size) => 'Lejupielādēts · $size';

  @override
  String captureFewWords(int words) => 'Atrasti tikai $words vārdi';

  @override
  String get captureRunningBrowser => 'Lapa tiek palaista pārlūkā…';

  @override
  String get captureBrowserPrivacy =>
      'Pārlūks darbojas slēpti, ar savu profilu, kas pēc tam tiek dzēsts: '
      'jūsu pārlūks un tā pierakstīšanās netiek skarta.';

  @override
  String get captureReadInBrowser => 'Nolasīts pēc lapas palaišanas pārlūkā';

  @override
  String get captureNoArticle =>
      'Raksts nav atrasts: piezīmē paliek virsraksts, apraksts un saite.';

  @override
  String get captureTitleField => 'Virsraksts';

  @override
  String get captureFolderField => 'Mape';

  @override
  String get captureAddTag => 'Pievienot cilpi';

  @override
  String get capturePreview => 'Priekšskatījums';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words vārdi · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Lejupielādēt attēlus ($count) mapē $folder/';

  @override
  String get captureRemoved => 'Noņemts';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      'Skripti: $scripts, stili: $styles';

  @override
  String get captureRemovedMenu => 'Navigācijas izvēlne';

  @override
  String get captureRemovedBanner => 'Sīkdatņu paziņojums';

  @override
  String captureRemovedAround(int words) => 'Pārējā lapa · $words vārdi';

  @override
  String get captureSaveNote => 'Saglabāt piezīmi';

  @override
  String get captureSaving => 'Saglabā…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman nevarēja nolasīt šo lapu: tā rāda tekstu tikai pēc '
      'pierakstīšanās vai skripta, ko neizdevās palaist. [Atveriet '
      'saiti](<$url>), lai to izlasītu.';

  @override
  String get captureFailScheme => 'Saglabāt var tikai http un https lapas.';

  @override
  String get captureFailRedirects => 'Lapa pārvirza pārāk daudz reižu.';

  @override
  String get captureFailTimeout => 'Lapa neatbildēja laikā.';

  @override
  String get captureFailTooLarge => 'Lapa ir lielāka par 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Tā nav tīmekļa lapa: fails, PDF vai attēls.';

  @override
  String captureFailStatus(String code) => 'Vietne atbildēja ar kļūdu ($code).';

  @override
  String get captureFailNetwork =>
      'Lapai nevarēja piekļūt: pārbaudiet savienojumu.';

  @override
  String get captureDropHint => 'Nometiet, lai saglabātu šo lapu';

  @override
  String get captureDropDetail => 'Ar to atvērsies saglabāšanas logs.';

  @override
  String get captureSaveToNiman => 'Saglabāt Niman';

  @override
  String get captureBackgroundHint =>
      'Jūs atgriezīsieties pārlūkā; paziņojums ziņos, kad piezīme būs gatava.';

  @override
  String get captureAppendToNote => 'Pievienot piezīmei';

  @override
  String get captureAppend => 'Pievienot';

  @override
  String captureReadingHost(String host) => 'Lasa $host…';

  @override
  String captureSavedTitle(String title) => 'Saglabāts: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words vārdi · $images attēli';

  @override
  String get captureSavedUnreadable => 'Saglabāts bez raksta';

  @override
  String captureUnreadableBody(String host) =>
      '$host nevarēja nolasīt: saglabāts virsraksts, apraksts un saite';

  @override
  String captureQuoteAdded(String note) => 'Citāts pievienots piezīmei $note';

  @override
  String captureQuoteFrom(String title) => 'no “$title”';

  @override
  String captureFailedTitle(String host) => 'Neizdevās saglabāt $host';

  @override
  String get captureShowFolder => 'Rādīt mapi';

  @override
  String get captureOpen => 'Atvērt';

  @override
  String get captureQuote => 'Citāts';

  @override
  String captureNewNoteIn(String folder) => 'Jauna piezīme mapē $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Lejupielādēt attēlus mapē $folder/';

  @override
  String get highlightAction => 'Izcelt';

  @override
  String get highlightMark => 'Izcēlums';
  @override
  String get gatherHighlightsAction => 'Savākt izceltos fragmentus';
  @override
  String get gatherHighlightsEmpty => 'Vēl nekas nav izcelts vai komentēts.';
  @override
  String get gatherHighlightsKeep => 'Saglabāt anotāciju piezīmē';
  @override
  String get gatherHighlightsKept => 'Saglabāts anotāciju piezīmē.';
  @override
  String get gatherHighlightsHeading => 'Izceltie fragmenti';

  @override
  String get highlightRemove => 'Noņemt izcēlumu';

  @override
  String get highlightFailed => 'Izcēlumu neizdevās saglabāt';

  @override
  String get highlightYellow => 'Dzeltena';

  @override
  String get highlightGreen => 'Zaļa';

  @override
  String get highlightBlue => 'Zila';

  @override
  String get highlightPink => 'Rozā';

  @override
  String get selectionListen => 'Klausīties';

  @override
  String get highlightInYellow => 'Izcelt dzeltenā krāsā';

  @override
  String get highlightInGreen => 'Izcelt zaļā krāsā';

  @override
  String get highlightInBlue => 'Izcelt zilā krāsā';

  @override
  String get highlightInPink => 'Izcelt rozā krāsā';

  @override
  String get otherApps => 'Citas lietotnes';

  @override
  String otherAppsCount(int count) => 'Tulkotāji, palīgi, meklēšana · $count';

  @override
  String get otherAppsPinned => 'Piespraustās';

  @override
  String get otherAppsAll => 'Visas';

  @override
  String get otherAppsPinHint =>
      'Kniepadata novieto lietotni pirmajā lapā, virs “Citas lietotnes”.';

  @override
  String otherAppsFailed(String app) => '$app nevarēja saņemt tekstu';

  @override
  String get otherAppsBack => 'Atpakaļ uz Vairāk';

  @override
  String get highlightCopy => 'Kopēt';

  @override
  String get pasteAsMarkdown => 'Ielīmēt kā Markdown';

  @override
  String get pastedAsTable => 'Ielīmēts kā tabula';

  @override
  String get pastedAsLink => 'Ielīmēts kā saite';

  @override
  String get pasteAsText => 'Ielīmēt kā tekstu';

  @override
  String attachFailed(String name) => 'Neizdevās pievienot $name';

  @override
  String get pastedAsMarkdown => 'Ielīmēts kā Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Ielīmēts kā Markdown · ar saiti uz $host';

  @override
  String get settingsAreaNavigation => 'Navigācija';

  @override
  String get navigationIntro =>
      'Velc vietu tur, kur to vēlies; paslēpta vieta paliek komandu paletē. '
      'Datorā kolonna pa kreisi rāda visas, izņemot paslēptās, šādā secībā.';

  @override
  String get navigationScopeLibrary => 'Šī bibliotēka';

  @override
  String get navigationScopeDevice => 'Tikai šajā ierīcē';

  @override
  String get tabMore => 'Vairāk';
  @override
  String get navigationPhoneBar => 'Tālruņa josla';
  @override
  String get navigationSectionBar => 'Joslā';
  @override
  String get navigationSectionMore => 'Sadaļā „Vairāk“';
  @override
  String get navigationSectionHidden => 'Paslēptās';
  @override
  String get navigationNothingHidden => 'Nekas nav paslēpts';
  @override
  String get navigationMoveToBar => 'Pārvietot uz joslu';
  @override
  String get navigationMoveUnderMore => 'Pārvietot uz „Vairāk“';
  @override
  String get navigationBarFull =>
      'Joslā ietilpst četras vietas: vispirms izņem vienu';
  @override
  String get navigationLastInBar => 'Viena vieta vienmēr paliek joslā';
  @override
  String navigationNotInBar(String place) => '$place nevar atrasties joslā';
  @override
  String backToPlace(String place) => 'atpakaļ uz $place';
  @override
  String get morePlaces => 'Vietas';
  @override
  String get moreImportConvert => 'Importēt un pārvērst';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 konflikts' : '$count konflikti';
  @override
  String get navigationAlwaysShown => 'Vienmēr redzams';
  @override
  String get featuresTitle => 'Funkcijas';
  @override
  String get featureOffInFeatures => 'Izslēgts sadaļā Funkcijas';
  @override
  String get featureOffInLibrary => 'Izslēgts šajā bibliotēkā';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Izslēgts šajā bibliotēkā: $feature';
  @override
  String get featureNameSearch => 'Meklēšana';
  @override
  String get featureNameQuickNote => 'Ātrā piezīme';
  @override
  String get featureNameTemplates => 'Šabloni';
  @override
  String get featureNameCapture => 'Tīmekļa lapu saglabāšana';
  @override
  String get featureNameTodo => 'Uzdevumi un atgādinājumi';
  @override
  String get featureNameJournal => 'Dienasgrāmata';
  @override
  String get featureNameCalendar => 'Kalendārs';
  @override
  String get featureNameLists => 'Saraksti';
  @override
  String get featureNameShopping => 'Iepirkumu saraksti';
  @override
  String get featureNameAudio => 'Balss piezīmes';
  @override
  String get featureNameTranscription => 'Transkripcija';
  @override
  String get featureNameSlides => 'Prezentācijas';
  @override
  String get featureNameFlashcards => 'Kartītes un mācības';
  @override
  String get featureNameReaders => 'PDF, EPUB un komiksu lasītāji';
  @override
  String get featureNameAnnotations => 'Anotācijas';
  @override
  String get featureNameOcr => 'Teksta atpazīšana';
  @override
  String get featureNameHome => 'Sākums';
  @override
  String get featureNameWidgets => 'Sākumekrāna vidžeti';
  @override
  String get featuresDescription =>
      'Ko izmanto šī bibliotēka. Izslēgšana neko neizdzēš no jūsu failiem.';
  @override
  String get featuresPresetLabel => 'Sagatave';
  @override
  String get featurePresetEverything => 'Viss';
  @override
  String get featurePresetWriting => 'Rakstīšana';
  @override
  String get featurePresetNotesOnly => 'Tikai piezīmes';
  @override
  String get featurePresetTasks => 'Uzdevumi un dienasgrāmata';
  @override
  String get featurePresetCustom => 'Pielāgota';
  @override
  String get featurePresetEverythingHint => 'visa lietotne';
  @override
  String get featurePresetWritingHint =>
      'piezīmes, meklēšana, veidnes, lasītāji';
  @override
  String get featurePresetNotesOnlyHint => 'piezīmes, meklēšana, saites';
  @override
  String get featurePresetTasksHint =>
      'uzdevumi, dienasgrāmata, kalendārs, Sākums';
  @override
  String get featuresSectionFinding => 'Meklēšana un rakstīšana';
  @override
  String get featuresSectionPlanning => 'Plānošana';
  @override
  String get featuresSectionKinds => 'Piezīmju veidi';
  @override
  String get featuresSectionReading => 'Lasīšana';
  @override
  String get featuresSectionAround => 'Ap lietotni';
  @override
  String featureNeeds(String feature) => 'Nepieciešams: $feature';
  @override
  String get featureAboutSearch => 'Atrod vārdus visās piezīmēs';
  @override
  String get featureAboutQuickNote => 'Viena piezīme vienmēr pa rokai';
  @override
  String get featureAboutTemplates =>
      'Jaunas piezīmes, kas jau sākumā ir aizpildītas';
  @override
  String get featureAboutCapture =>
      'Saglabā tīmekļa lapas un citātus kā piezīmes';
  @override
  String get featureAboutTodo =>
      'Darāmie darbi failā todo.txt, ar atgādinājumiem';
  @override
  String get featureAboutJournal => 'Viena piezīme dienā';
  @override
  String get featureAboutCalendar =>
      'Notikumi failā calendar.txt, ar atgādinājumiem';
  @override
  String get featureAboutLists => 'Piezīmes ar atzīmējamiem punktiem';
  @override
  String get featureAboutShopping => 'Ko pirkt un cik daudz';
  @override
  String get featureAboutAudio => 'Balss ieraksti piezīmē';
  @override
  String get featureAboutTranscription => 'Pārvērš balss ierakstus tekstā';
  @override
  String get featureAboutSlides => 'Piezīmes, kas rādītas kā prezentācija';
  @override
  String get featureAboutFlashcards =>
      'Kartītes ar jautājumu un atbildi, lai iemācītos no galvas';
  @override
  String get featureAboutKanban =>
      'Kartītes, kas darba gaitā pāriet no kolonnas uz kolonnu';
  @override
  String get featureAboutReaders =>
      'Atver PDF, grāmatas un komiksus programmā Niman';
  @override
  String get featureAboutAnnotations =>
      'Izcēlumi un komentāri par to, ko lasāt';
  @override
  String get featureAboutCatalogs =>
      'Atrod un lejupielādē grāmatas no tiešsaistes katalogiem';
  @override
  String get featureAboutOcr => 'Nolasa tekstu attēlos un skenētās lapās';
  @override
  String get featureAboutHome => 'Sākumlapa ar jūsu izvēlētajiem elementiem';
  @override
  String get featureAboutWidgets =>
      'Jūsu uzdevumi un piezīmes tālruņa sākumekrānā';
  @override
  String get featureOffSearch => 'Izslēgts: nav meklēšanas ekrāna un komandu';
  @override
  String get featureOffQuickNote =>
      'Izslēgts: kopīgotais teksts tiek nosūtīts uz: Importēt';
  @override
  String get featureOffTemplates =>
      'Izslēgts: jaunas piezīmes un dienasgrāmatas ieraksti sākas ar '
      'noklusējuma saturu';
  @override
  String get featureOffCapture =>
      'Izslēgts: lapas netiek saglabātas; saites paliek parastas saites';
  @override
  String get featureOffTodo =>
      'Izslēgts: todo.txt paliek parasts fails; atgādinājumu nav';
  @override
  String get featureOffJournal => 'Izslēgts: ieraksti paliek parastas piezīmes';
  @override
  String get featureOffCalendar =>
      'Izslēgts: calendar.txt paliek parasts fails; atgādinājumu par '
      'notikumiem nav';
  @override
  String get featureOffKind =>
      'Izslēgts: tās tiek atvērtas kā parastas piezīmes';
  @override
  String get featureOffTranscription =>
      'Izslēgts: nav atšifrēšanas darbības; audio piezīmes joprojām var '
      'ierakstīt un atskaņot';
  @override
  String get featureOffReaders =>
      'Izslēgts: tie tiek atvērti sistēmas lietotnē';
  @override
  String get featureOffAnnotations =>
      'Izslēgts: nav izcēlumu un atzīmju; jau izveidotās piezīmes paliek';
  @override
  String get featureOffOcr =>
      'Izslēgts: nav skenēšanas; jau nolasītais teksts paliek';
  @override
  String get featureOffHome => 'Izslēgts: nav Sākums ekrāna un flīžu';
  @override
  String get featureOffWidgets => 'Izslēgts: logrīki rāda, ka tas ir izslēgts';
  @override
  String get featuresIntroTitle => 'Izvēlieties, ko izmanto šī bibliotēka';
  @override
  String get featuresIntroBody =>
      'Niman tagad ļauj izvēlēties, ko izmanto šī bibliotēka. Viss ir '
      'ieslēgts; izslēdziet to, kas nav vajadzīgs. To var mainīt vēlāk '
      'sadaļā: Iestatījumi → Funkcijas.';
  @override
  String get featuresIntroDone => 'Gatavs';
  @override
  String get featuresCreatedTitle => 'Kam paredzēta šī bibliotēka?';
  @override
  String get featuresCreatedBody =>
      'Izvēlieties sākumu. Tas iestata tikai tālāk redzamos slēdžus; jebkuru '
      'no tiem var pārslēgt, tagad vai vēlāk sadaļā: Iestatījumi → Funkcijas.';
  @override
  String get featuresShowIntroTitle => 'Rādīt šo ievadu vēlreiz';
  @override
  String get featuresShowIntroBody =>
      'Kartīte, kas izskaidro šo ekrānu. Tā nemaina nevienu slēdzi.';
  @override
  String get featuresShowIntroAction => 'Rādīt';
  @override
  String featuresRemindersCancelled(int count) =>
      'Atcelti atgādinājumi: $count';
  @override
  String get navigationStart => 'Atveras sadaļā';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden ir paslēpts: lietotne atveras sadaļā $start.';

  @override
  String get newSlidesTitle => 'Jauna prezentācija';

  @override
  String get newSlidesDefault => 'Mana prezentācija';

  @override
  String get showSlidesTooltip => 'Rādīt slaidus';

  @override
  String get slidesPresent => 'Prezentēt';

  @override
  String get slidesPresenterView => 'Prezentētāja skats';

  @override
  String get slidesMarkdownPreview => 'Markdown priekšskatījums';

  @override
  String get slidesExportPdf => 'Eksportēt slaidus kā PDF';

  @override
  String get slidesSpeakerNotes => 'Runātāja piezīmes';

  @override
  String get slidesOverview => 'Pārskats';

  @override
  String get slidesNotes => 'Piezīmes';

  @override
  String get slidesExit => 'Iziet';

  @override
  String get slidesPrevious => 'Iepriekšējais';

  @override
  String get slidesNext => 'Nākamais';

  @override
  String get slidesNow => 'Tagad';

  @override
  String get slidesElapsed => 'Pagājis';

  @override
  String get slidesSlideOnly => 'Tikai slaids';

  @override
  String get slidesPause => 'Pauze';

  @override
  String get slidesRestart => 'Sākt no jauna';

  @override
  String get slidesSwipeToExit => 'Velciet uz leju, lai izietu';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Nepieciešama atvērta prezentācija';

  @override
  String get slidesTemplateSecond => 'Otrais slaids';

  @override
  String get slidesTemplatePoint => 'Punkts';

  @override
  String get slidesTemplateNote => 'ko šeit teikt — to redzat tikai jūs.';

  @override
  String get tabHome => 'Sākums';

  @override
  String get homeTileActions => 'Darbības';

  @override
  String get homeTileJournalToday => 'Šodienas dienasgrāmata';

  @override
  String get homeTileTasksDue => 'Termiņa uzdevumi';

  @override
  String get homeTileRecent => 'Nesen mainītas';
  @override
  String get homeTileContinueReading => 'Turpināt lasīt';

  @override
  String get homeTilePinned => 'Piespraustās';

  @override
  String get homeTileJournalCalendar => 'Dienasgrāmatas kalendārs';

  @override
  String get homeTileTopTags => 'Biežākās birkas';

  @override
  String get homeTileRandomNote => 'Nejauša piezīme';

  @override
  String get homeTileSearch => 'Saglabāta meklēšana';

  @override
  String get homeJournalEmpty => 'Šodien vēl nekas nav uzrakstīts.';

  @override
  String get homeJournalWrite => 'Rakstīt šodienas ierakstu';

  @override
  String get homeTasksEmpty => 'Nav atvērtu uzdevumu.';
  @override
  String get homeTileEventsToday => 'Šodienas notikumi';
  @override
  String get homeEventsEmpty => 'Šodien nav notikumu';

  @override
  String get homeNotesEmpty => 'Piezīmju vēl nav.';
  @override
  String get homeReadingEmpty =>
      'Vēl nav sākta neviena grāmata, komikss vai PDF.';

  @override
  String get homePinnedEmpty => 'Piespraud piezīmi, un tā parādīsies šeit.';

  @override
  String get homeTagsEmpty => 'Birku vēl nav.';

  @override
  String get homeSearchEmpty => 'Nekas neatbilst.';

  @override
  String get homeSearchNoQuery => 'Vaicājuma vēl nav.';

  @override
  String get homeRandomAnother => 'Citu';

  @override
  String get homeEdit => 'Rediģēt sākumu';

  @override
  String get homeEditDone => 'Gatavs';

  @override
  String get homeReset => 'Atiestatīt';

  @override
  String get homeResetTitle => 'Atiestatīt sākumu?';

  @override
  String get homeResetBody => 'Visas flīzes atgriežas noklusējuma sākumā.';

  @override
  String get homeUseLibraryTitle => 'Izmantot bibliotēkas sākumu?';

  @override
  String get homeUseLibraryBody =>
      'Šīs ierīces sākums tiek atmests, un šeit atkal tiek rādīts '
      'bibliotēkas sākums.';

  @override
  String get homeUseLibraryConfirm => 'Atmest';

  @override
  String get homeAddTiles => 'Pievienot flīzes';

  @override
  String get homeHiddenTiles => 'Paslēptās';

  @override
  String get homeTileOnHome => 'Sākumā';

  @override
  String get homeTileHide => 'Paslēpt';

  @override
  String get homeTileShow => 'Rādīt';

  @override
  String get homeTileMove => 'Pārvietot un mainīt izmēru';

  @override
  String get homeMoveLeft => 'Pārvietot pa kreisi';

  @override
  String get homeMoveRight => 'Pārvietot pa labi';

  @override
  String get homeMoveUp => 'Pārvietot uz augšu';

  @override
  String get homeMoveDown => 'Pārvietot uz leju';

  @override
  String get homeWider => 'Platāks';

  @override
  String get homeNarrower => 'Šaurāks';

  @override
  String get homeTaller => 'Augstāks';

  @override
  String get homeShorter => 'Zemāks';

  @override
  String get homeTileSettings => 'Flīzes iestatījumi';

  @override
  String get homeSearchName => 'Nosaukums';

  @override
  String get homeSearchQuery => 'Vaicājums';

  @override
  String get homeSearchQueryHint => 'Vārdi vai atslēga = vērtība';

  @override
  String get homeGridHint =>
      'Velciet flīzi, lai to pārvietotu, un tās stūri, lai mainītu izmēru.';

  @override
  String get homeColumnHint =>
      'Turiet flīzi nospiestu un velciet, lai to pārvietotu. Velciet tās '
      'stūri, lai mainītu izmēru.';

  @override
  String get homeActionAdd => 'Pievienot darbību';

  @override
  String get homeActionAsk => 'Jautāt';

  @override
  String get homeActionAskHint => 'Jautā, nospiežot pogu';

  @override
  String get homeActionCaptureFolder => 'Saglabāto lapu mape';

  @override
  String get homeActionDefaultFolder => 'Kur tiek veidotas jaunas piezīmes';

  @override
  String get homeActionContext => 'Konteksts';

  @override
  String get homeActionEdit => 'Rediģēt darbību';

  @override
  String get homeActionFieldAdd => 'Pievienot lauku';

  @override
  String get homeActionFieldKey => 'Frontmatter atslēga';

  @override
  String get homeActionFields => 'Lauki';

  @override
  String get homeActionFixed => 'Fiksēta';

  @override
  String get homeActionFixedHint => 'Teksts vai {{date}}';

  @override
  String get homeActionFolder => 'Mape';

  @override
  String get homeActionIcon => 'Ikona';

  @override
  String get homeActionKind => 'Dara';

  @override
  String get homeActionKindOpenNote => 'Atvērt piezīmi';

  @override
  String get homeActionLabel => 'Etiķete';

  @override
  String get homeActionNoNote => 'Piezīme nav izvēlēta';

  @override
  String get homeActionNote => 'Piezīme';

  @override
  String get homeActionNoTemplate => 'Nav: tukša piezīme';

  @override
  String get homeActionNoteName => 'Nosaukums';

  @override
  String get homeActionOpenAfter => 'Atvērt pēc izveides';

  @override
  String get homeActionProject => 'Projekts';

  @override
  String get homeActionTemplate => 'Veidne';

  @override
  String homeActionMissing(String path) => '$path vairs nav bibliotēkā';

  @override
  String get flashcardsName => 'Kartītes';
  @override
  String get newFlashcardsTitle => 'Jaunas kartītes';
  @override
  String get newFlashcardsDefault => 'Manas kartītes';
  @override
  String get showFlashcardsTooltip => 'Rādīt kartītes';
  @override
  String get flashcardsNoCategory => 'Bez kategorijas';
  @override
  String flashcardsDueCount(int count) => 'Jāatkārto: $count';
  @override
  String flashcardsNewCount(int count) => 'Jaunas: $count';
  @override
  String flashcardsCardCount(int count) => 'Kartīšu: $count';
  @override
  String flashcardsStudyCount(int count) => 'Mācīties: $count';
  @override
  String flashcardsStudyCards(int count) => 'Mācīties kartīšu: $count';
  @override
  String get flashcardsStudyDeck => 'Mācīties šo komplektu';
  @override
  String get flashcardsAddCard => 'Pievienot kartīti';
  @override
  String get flashcardsQuestion => 'Jautājums';
  @override
  String get flashcardsAnswer => 'Atbilde';
  @override
  String get flashcardsNextColumn => 'Nākamā';
  @override
  String get flashcardsDue => 'Jāatkārto';
  @override
  String get flashcardsNew => 'Jauna';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'pēc 1 dienas' : 'pēc $count d.';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'pēc 1 mēneša' : 'pēc $count mēn.';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'pēc 1 gada' : 'pēc $count g.';
  @override
  String get flashcardsRepeated => 'Atkārtojas';
  @override
  String get flashcardsRepeatedTip =>
      'Šis jautājums komplektā ir vairāk nekā vienu reizi';
  @override
  String get flashcardsEmpty => 'Kartīšu vēl nav';
  @override
  String get flashcardsEditCard => 'Rediģēt kartīti';
  @override
  String get highlightCardsAction => 'Izveidot kartīti';
  @override
  String get highlightCardsCommand =>
      'Izveidot kartītes no šīs grāmatas izcēlumiem…';
  @override
  String get highlightCardsTitle => 'Kartītes no izcēlumiem';
  @override
  String get highlightCardsCategory => 'Komplekta kategorija';
  @override
  String get highlightCardsExisting => 'Esošs komplekts…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Izveidotas kartītes: $made · jau bija: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Šī piezīme nav kartīšu komplekts';
  @override
  String get highlightCardsNone => 'Nav izcēlumu, no kuriem veidot kartītes';
  @override
  String get flashcardsSuspend => 'Apturēt kartīti';
  @override
  String get flashcardsResume => 'Atsākt kartīti';
  @override
  String get flashcardsBury => 'Atlikt līdz rītdienai';
  @override
  String get flashcardsSuspended => 'Apturēta';
  @override
  String get flashcardsBuried => 'Atlikta';
  @override
  String get flashcardsLeech => 'Grūta';
  @override
  String get flashcardsSentence => 'Teikums';
  @override
  String get flashcardsEditNote =>
      'Progress saglabājas, kamēr jautājums nemainās. Niman pārraksta '
      'šo kartīti piezīmē.';
  @override
  String flashcardsKindRows(int count) => 'Tabulas rindu: $count';
  @override
  String flashcardsKindLines(int count) => 'Rindu „::“: $count';
  @override
  String flashcardsKindClozes(int count) => 'Izlaidumu: $count';
  @override
  String get flashcardsEditMarkdown => 'Rediģēt kā Markdown';
  @override
  String get flashcardsColumnsTitle => 'Jautājuma un atbildes kolonnas';
  @override
  String get flashcardsQuestionColumn => 'Jautājuma kolonna';
  @override
  String get flashcardsAnswerColumn => 'Atbildes kolonna';
  @override
  String get flashcardsColumnsNone =>
      'Nevienā šīs piezīmes tabulā nav vairāk par divām kolonnām.';
  @override
  String get flashcardsResetAction => 'Atiestatīt šī komplekta atkārtošanu';
  @override
  String get flashcardsResetTitle => 'Atiestatīt atkārtošanu?';
  @override
  String get flashcardsResetBody =>
      'Katra komplekta kartīte atkal kļūs jauna. Piezīme nemainās.';
  @override
  String get flashcardsResetConfirm => 'Atiestatīt';
  @override
  String get commandNeedFlashcardNote => 'Nepieciešama atvērta kartīšu piezīme';

  @override
  String get flashcardsCardsLabel => 'Kartītes';
  @override
  String get flashcardsShowAnswer => 'Rādīt atbildi';
  @override
  String get flashcardsGradeAgain => 'Vēlreiz';
  @override
  String get flashcardsGradeHard => 'Grūti';
  @override
  String get flashcardsGradeGood => 'Labi';
  @override
  String get flashcardsGradeEasy => 'Viegli';
  @override
  String get flashcardsToday => 'šodien';
  @override
  String get flashcardsTomorrow => 'rīt';
  @override
  String flashcardsReviewTitle(String deck) => 'Mācības · $deck';
  @override
  String flashcardsAgainCount(int count) => 'Vēlreiz: $count';
  @override
  String get flashcardsDoneToday => 'Šodienai pabeigts';
  @override
  String flashcardsReviewedCount(int count) => 'Atkārtotas: $count';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Nākamās: $when';
  @override
  String get flashcardsNothingScheduled => 'Nav ieplānotu kartīšu';
  @override
  String get flashcardsNextDeck => 'Nākamais komplekts';
  @override
  String get flashcardsBackToDeck => 'Atpakaļ uz komplektu';
  @override
  String get flashcardsEndReview => 'Beigt atkārtošanu';
  @override
  String get tabStudy => 'Mācības';
  @override
  String get studyEmpty => 'Vēl nav neviena komplekta';
  @override
  String get studyEmptyHint =>
      'Piezīme ar type: flashcard ir kartīšu komplekts.';
  @override
  String get studyStatsTitle => 'Statistika';
  @override
  String get studyStatsForecast => 'Jāatkārto tuvāko 14 dienu laikā';
  @override
  String get studyStatsReviewed =>
      'Kartītes, kas pēdējoreiz atkārtotas pēdējo 14 dienu laikā';
  @override
  String studyStatsRetention(int percent) => 'Atcerēts: $percent%';
  @override
  String studyStatsStreak(int days) => 'Sērija dienās: $days';
  @override
  String get studyStatsToday => 'Šodien';
  @override
  String get statisticsWeek => 'Nedēļa';
  @override
  String get statisticsMonth => 'Mēnesis';
  @override
  String get statisticsYear => 'Gads';
  @override
  String get statisticsTasks => 'Paveiktie uzdevumi';
  @override
  String get statisticsJournal => 'Dienasgrāmatas dienas';
  @override
  String get statisticsBooks => 'Izlasītās grāmatas';
  @override
  String get statisticsReading => 'Lasīšanas laiks';
  @override
  String get statisticsStudy => 'Mācību laiks';
  @override
  String get statisticsCards => 'Atkārtotās kartītes';
  @override
  String get statisticsWords => 'Uzrakstītie vārdi';
  @override
  String get statisticsNotes => 'Izveidotās piezīmes';
  @override
  String statisticsSince(String date) => 'kopš $date';
  @override
  String statisticsHours(int hours) => '$hours h';
  @override
  String get statisticsFromFiles =>
      'Uzdevumi, dienasgrāmatas dienas un izlasītās grāmatas tiek '
      'skaitītas no jūsu failiem, cik tālu tie sniedzas.';
  @override
  String get statisticsFromRecord =>
      'Pārējie skaitļi tiek skaitīti no dienas, kad ieslēgta '
      'reģistrēšana.';
  @override
  String get statisticsNothing => 'Šajā dienā nekā';
  @override
  String statisticsActiveDays(int days) => 'Aktīvās dienas: $days';
  @override
  String get statisticsLess => 'Mazāk';
  @override
  String get statisticsMore => 'Vairāk';
  @override
  String get statisticsRecorded => 'Kas tiek reģistrēts';
  @override
  String get statisticsAskTitle => 'Reģistrēt jūsu aktivitāti šajā bibliotēkā?';
  @override
  String get statisticsAskBody =>
      'Niman jau skaita uzdevumus, dienasgrāmatas dienas un izlasītās '
      'grāmatas no jūsu failiem. Šo var skaitīt tikai no šī brīža:';
  @override
  String get statisticsReadingHint =>
      'Minūtes dienā, grāmatās, PDF un komiksos';
  @override
  String get statisticsStudyHint => 'Minūtes un kartītes dienā';
  @override
  String get statisticsWordsHint =>
      'Uzrakstītie vārdi un izveidotās piezīmes dienā, visās piezīmēs';
  @override
  String get statisticsAskPrivacy =>
      'Tiek glabātas tikai dienas summas, bibliotēkas mapē: bez '
      'nosaukumiem un bez teksta. Tās tiek sinhronizētas ar '
      'bibliotēku. Koplietotā bibliotēkā tās ir visu kopā, bez vārdiem.';
  @override
  String get statisticsRecord => 'Reģistrēt';
  @override
  String get statisticsPrevious => 'Iepriekšējais periods';
  @override
  String get statisticsNext => 'Nākamais periods';
  @override
  String get homeTileActivity => 'Aktivitāte';
  @override
  String get statisticsThisWeek => 'Šī nedēļa';
  @override
  String get studyStatsRecorded =>
      'Kartītes, kas atkārtotas pēdējo 14 dienu laikā';
  @override
  String get statisticsGoals => 'Mērķi';
  @override
  String get statisticsGoalsHint =>
      'Redzami lapā Statistika un flīzē Aktivitāte. Bez paziņojumiem';
  @override
  String get statisticsGoalBooks => 'Grāmatas gadā';
  @override
  String get statisticsGoalMinutes => 'Lasīšanas minūtes dienā';
  @override
  String statisticsBooksIn(String year) => 'Grāmatas $year. gadā';
  @override
  String get statisticsReadToday => 'Šodien lasīts';
  @override
  String statisticsOf(String done, String goal) => '$done no $goal';
  @override
  String get statisticsGoalNeedsReading =>
      'Nepieciešama lasīšanas laika reģistrēšana';
  @override
  String get featureAboutStatistics =>
      'Paveiktie uzdevumi, dienasgrāmatas dienas, izlasītās grāmatas, '
      'kā arī laiks un vārdi, kurus ļaujat skaitīt';
  @override
  String get featureOffStatistics =>
      'Izslēgts: nav lapas un nekas netiek reģistrēts. Reģistrētais '
      'paliek';
  @override
  String get settingsWordsStatistics =>
      'aktivitāte, izsekošana, lasīšanas laiks, vārdi, privātums';
  @override
  String get settingsNewCardsPerDay => 'Jaunas kartītes dienā';
  @override
  String get settingsNewCardsPerDayHint =>
      'Katram komplektam. 0 nerāda jaunas kartītes.';
  @override
  String get settingsSuspendLeeches => 'Apturēt grūtās kartītes';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Kartīte, ko esat aizmirsis $lapses reizes, vairs netiek rādīta.';
  @override
  String get settingsStudyStartOver => 'Sākt no jauna';
  @override
  String get settingsResetAllReviews => 'Atiestatīt visu atkārtošanu';
  @override
  String get resetAllReviewsTitle => 'Vai atiestatīt visu atkārtošanu?';
  @override
  String get resetAllReviewsBody =>
      'Katra komplekta katra kartīte atkal kļūst jauna. Neviena piezīme '
      'netiek mainīta.';
  @override
  String get makeFlashcardsTitle => 'Izveidot kartītes';
  @override
  String get makeFlashcardsDeck => 'Komplekts';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategorijas atdalītas ar /. Tukšs: Bez kategorijas.';
  @override
  String get makeFlashcardsWrites => 'Tiek ierakstīts frontmatter';
  @override
  String makeFlashcardsAction(int count) => 'Izveidot kartītes: $count';
  @override
  String get makeFlashcardsNone =>
      'Šajā piezīmē nav tabulas, :: rindas vai izcēluma, no kā veidot '
      'kartītes.';
  @override
  String get commandNeedPlainNote => 'Nepieciešama atvērta piezīme bez veida';
  @override
  String get commandNeedEditorOpen =>
      'Nepieciešama piezīme, kas atvērta redaktorā';
  @override
  String get studyNothingToday => 'Šodien nav ko mācīties';
  @override
  String get featureNameKanban => 'Kanban dēļi';
  @override
  String get newKanbanHere => 'Jauns kanban dēlis šeit';
  @override
  String get newKanbanTitle => 'Jauns kanban dēlis';
  @override
  String get newKanbanDefault => 'Mans dēlis';
  @override
  String get featureNameWhiteboards => 'Tāfeles';
  @override
  String get featureAboutWhiteboards => 'Brīva virsma ar kartītēm un bultiņām';
  @override
  String get featureNameProjects => 'Projekti';
  @override
  String get featureAboutProjects =>
      'Romāni un citi darbi ar saviem piezīmju veidiem';
  @override
  String get novelType => 'Romāns';
  @override
  String get novelManuscript => 'Manuskripts';
  @override
  String get novelScenes => 'Ainas';
  @override
  String get novelCharacters => 'Tēli';
  @override
  String get novelWorld => 'Pasaule';
  @override
  String get novelScene => 'Aina';
  @override
  String get novelCharacter => 'Tēls';
  @override
  String get novelPlace => 'Vieta';
  @override
  String get novelEvent => 'Notikums';
  @override
  String get newProjectTitle => 'Jauns projekts';
  @override
  String get projectMakeFolder => 'Pārvērst šo mapi par projektu';
  @override
  String get projectFolderTaken => 'Šeit jau ir kaut kas ar šādu nosaukumu';
  @override
  String get projectTypeEmpty => 'Tukšs';
  @override
  String get projectTypeEmptyAbout => 'Projekta piezīme un nekas cits';
  @override
  String get projectTypeNovelAbout =>
      'Ainas, tēli, vietas, notikumi un manuskripts';
  @override
  String get courseType => 'Kurss';
  @override
  String get projectTypeCourseAbout =>
      'Nodarbības, uzdevumi, temati un materiāli';
  @override
  String get researchType => 'Pētījums';
  @override
  String get projectTypeResearchAbout =>
      'Jautājumi, avoti, eksperimenti un melnraksti';
  @override
  String get thesisType => 'Diplomdarbs';
  @override
  String get projectTypeThesisAbout =>
      'Jautājumi, avoti, eksperimenti un manuskripts';
  @override
  String get softwareType => 'Programmatūra';
  @override
  String get projectTypeSoftwareAbout => 'Lēmumi, versijas, darbi un problēmas';
  @override
  String get softwareBody => 'Ko programma dara, un kam.';
  @override
  String get softwareDecision => 'Lēmums';
  @override
  String get softwareDecisions => 'Lēmumi';
  @override
  String get softwareVersions => 'Versijas';
  @override
  String get softwareWork => 'Darbs';
  @override
  String get softwareWorks => 'Darbi';
  @override
  String get softwareProblem => 'Problēma';
  @override
  String get softwareProblems => 'Problēmas';
  @override
  String get softwareTaken => 'Pieņemts';
  @override
  String get softwareWhy => 'Kāpēc';
  @override
  String get softwareProposed => 'Ierosināts';
  @override
  String get softwareInForce => 'Spēkā';
  @override
  String get softwareSuperseded => 'Novecojis';
  @override
  String get softwareReplaces => 'Aizstāj';
  @override
  String get softwareReleaseDay => 'Izlaišanas diena';
  @override
  String get softwarePlanned => 'Plānota';
  @override
  String get softwareReleased => 'Izlaista';
  @override
  String get softwareSeverity => 'Smagums';
  @override
  String get softwareSevere => 'Smaga';
  @override
  String get softwareMedium => 'Vidēja';
  @override
  String get softwareMinor => 'Viegla';
  @override
  String get softwareOpen => 'Atklāta';
  @override
  String get softwareSolved => 'Atrisināta';
  @override
  String get softwareRejected => 'Noraidītās alternatīvas';
  @override
  String get softwareNews => 'Jaunumi';
  @override
  String get softwareRepeat => 'Kā to atkārtot';
  @override
  String get softwareCause => 'Cēlonis';
  @override
  String get softwareOpenProblems => 'Atklātās problēmas';
  @override
  String get softwareDecided => 'Spēkā esošie lēmumi';
  @override
  String get softwareUnexplained => 'Lēmumi bez pamatojuma';
  @override
  String get researchBody => 'Ko vēlies noskaidrot, un kāpēc.';
  @override
  String get researchQuestions => 'Jautājumi';
  @override
  String get researchSource => 'Avots';
  @override
  String get researchSources => 'Avoti';
  @override
  String get researchExperiment => 'Eksperiments';
  @override
  String get researchExperiments => 'Eksperimenti';
  @override
  String get researchDraft => 'Melnraksts';
  @override
  String get researchDrafts => 'Melnraksti';
  @override
  String get researchOpen => 'Atklāts';
  @override
  String get researchPartly => 'Daļēji';
  @override
  String get researchSettled => 'Atrisināts';
  @override
  String get researchAnswer => 'Pašreizējā atbilde';
  @override
  String get researchAgainst => 'Ir pretrunā';
  @override
  String get researchToRead => 'Jāizlasa';
  @override
  String get researchRead => 'Izlasīts';
  @override
  String get researchStart => 'Sākums';
  @override
  String get researchEnd => 'Beigas';
  @override
  String get researchToPrepare => 'Jāsagatavo';
  @override
  String get researchConcluded => 'Noslēgts';
  @override
  String get researchResult => 'Rezultāts';
  @override
  String get researchCited => 'Citētie avoti';
  @override
  String get researchToWrite => 'Jāuzraksta';
  @override
  String get researchWriting => 'Tiek rakstīts';
  @override
  String get researchRevising => 'Tiek pārskatīts';
  @override
  String get researchFinished => 'Pabeigts';
  @override
  String get researchMethod => 'Metode';
  @override
  String get researchObservations => 'Novērojumi';
  @override
  String get researchUnderWay => 'Notiekošie eksperimenti';
  @override
  String get researchOpposing => 'Pretrunīgie avoti';
  @override
  String get researchUnasked => 'Eksperimenti bez jautājuma';
  @override
  String get courseBody => 'Par ko ir kurss.';
  @override
  String get courseProgress => 'Progress';
  @override
  String get courseNext => 'Nākamie uzdevumi';
  @override
  String get courseReview => 'Jāatkārto';
  @override
  String get courseLesson => 'Nodarbība';
  @override
  String get courseLessons => 'Nodarbības';
  @override
  String get courseAssignment => 'Uzdevums';
  @override
  String get courseAssignments => 'Uzdevumi';
  @override
  String get courseTopic => 'Temats';
  @override
  String get courseTopics => 'Temati';
  @override
  String get courseMaterial => 'Materiāls';
  @override
  String get courseMaterials => 'Materiāli';
  @override
  String get courseDue => 'Termiņš';
  @override
  String get courseToAttend => 'Jāapmeklē';
  @override
  String get courseAttended => 'Apmeklēta';
  @override
  String get courseReviewed => 'Atkārtota';
  @override
  String get courseDoing => 'Procesā';
  @override
  String get courseHandedIn => 'Iesniegts';
  @override
  String get courseGrade => 'Atzīme';
  @override
  String get courseUnderstood => 'Saprasts';
  @override
  String get courseNo => 'Nē';
  @override
  String get coursePartly => 'Daļēji';
  @override
  String get courseYes => 'Jā';
  @override
  String get courseNeeds => 'Vispirms vajag';
  @override
  String get projectTypeOwnAbout => 'No jūsu veidnēm';
  @override
  String get projectWillCreate => 'Tiks izveidots';
  @override
  String projectWordsOf(int words, int goal) => '$words no $goal vārdiem';
  @override
  String get projectsEmpty => 'Projektu vēl nav';
  @override
  String get projectsEmptyHint =>
      'Projekts tur kopā viena darba piezīmes: romānu ar tā ainām, tēliem un '
      'vietām';
  @override
  String get projectsFolderTitle => 'Projektu mape';
  @override
  String get projectsFolderSubtitle => 'Jaunie projekti';
  @override
  String sheetNoTemplate(String kind) => 'Projekta tipam nav veidnes: „$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Šāda veida piezīmes laukus nevar nolasīt no tās veidnes';
  @override
  String get sheetOpenTemplate => 'Atvērt veidni';
  @override
  String get manuscriptColumns => 'Kolonnas';
  @override
  String get manuscriptList => 'Saraksts';
  @override
  String get manuscriptOrder => 'Kārtot pēc';
  @override
  String get manuscriptGroup => 'Grupēt pēc';
  @override
  String get manuscriptNoGroup => 'Bez grupām';
  @override
  String get manuscriptChapter => 'Nodaļa';
  @override
  String get manuscriptWords => 'Vārdi';
  @override
  String get manuscriptAddChapter => 'Pievienot nodaļu';
  @override
  String get manuscriptChapterHint => 'Nodaļas nosaukums';
  @override
  String get manuscriptDeleteChapter => 'Dzēst nodaļu';
  @override
  String get manuscriptTakeOut => 'Izņemt no grāmatas';
  @override
  String get manuscriptNotPlaced => 'Nav ievietotas';
  @override
  String get manuscriptNotPlacedAbout =>
      'Projekta piezīmes, ko nemin neviena nodaļa';
  @override
  String get showManuscriptTooltip => 'Rādīt manuskriptu';
  @override
  String get whiteboardFromProject => 'No projekta';
  @override
  String get whiteboardOnlyAbsent => 'Tikai tas, kā šeit nav';
  @override
  String get whiteboardTurnInto => 'Pārvērst par';
  @override
  String get whiteboardPlainNote => 'Parasta piezīme';
  @override
  String get whiteboardLayOutScenes => 'Izkārtot pa nodaļām';
  @override
  String get overviewLast => 'Turpināt no šejienes';
  @override
  String get overviewChecks => 'Jāsakārto';
  @override
  String get overviewCustomise => 'Pielāgot';
  @override
  String get overviewAddPanel => 'Pievienot paneli';
  @override
  String get overviewFromNotes => 'No projekta piezīmēm';
  @override
  String get overviewFromScratch => 'No nulles';
  @override
  String get overviewOwnView => 'Savs skats';
  @override
  String get overviewOwnText => 'Teksts';
  @override
  String get overviewPresent => 'Jau ir';
  @override
  String get overviewStandard => 'Atpakaļ uz standarta';
  @override
  String get overviewHalf => 'Puse platuma';
  @override
  String get overviewFull => 'Viss platums';
  @override
  String get viewEdit => 'Rediģēt skatu';
  @override
  String get viewInsert => 'Piezīmju skats';
  @override
  String get viewHow => 'Kā tās rādīt';
  @override
  String get viewParts => 'Gatavas daļas';
  @override
  String get viewCounts => 'Skaits';
  @override
  String get viewHintTable => 'Rinda katrai piezīmei, kolonna katrai īpašībai';
  @override
  String get viewHintCards => 'Kartīte katrai piezīmei, ar attēlu, ja tāds ir';
  @override
  String get viewHintColumns =>
      'Tāfele: uz citu kolonnu pārvietota kartīte maina savu piezīmi';
  @override
  String get viewHintCounts => 'Cik piezīmēm ir katra vērtība';
  @override
  String get viewHintProgress => 'Uzrakstītie vārdi pret mērķi';
  @override
  String get viewHintProjects => 'Projekti, kas ir tā daļa';
  @override
  String get viewHintChapters => 'Nodaļas ar to vārdiem';
  @override
  String get viewHintTimeline => 'Kas notiek, notikumu secībā';
  @override
  String get viewHintChecks => 'Kas vēl jāsakārto';
  @override
  String get viewWhich => 'Kuras piezīmes';
  @override
  String get viewWhichHint =>
      'Viens veids vai vairāki; bez izvēles visu veidu piezīmes';
  @override
  String get viewAddCondition => 'Pievienot nosacījumu';
  @override
  String get viewIs => 'ir';
  @override
  String get viewIsNot => 'nav';
  @override
  String get viewHas => 'ir norādīts';
  @override
  String get viewLacks => 'trūkst';
  @override
  String get viewRest => 'Citi meklējamie vārdi';
  @override
  String get viewRestHint =>
      'Kā meklēšanas laukā: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Kur meklēt';
  @override
  String get viewHere => 'Šis projekts';
  @override
  String get viewEverywhere => 'Visa bibliotēka';
  @override
  String get viewSees => 'Ko rādīt no katras piezīmes';
  @override
  String get viewSeesHint => 'Šādā secībā; velciet, lai pārvietotu';
  @override
  String get viewOrder => 'Grupēt un kārtot';
  @override
  String get viewNoGroup => 'Bez grupām';
  @override
  String get viewNoSort => 'Kā tās atrod meklēšana';
  @override
  String get viewMost => 'Ne vairāk kā';
  @override
  String get viewGroupHint =>
      'Viens virsraksts, kolonna vai skaits katrai vērtībai';
  @override
  String get viewShowText => 'Rādīt tekstu piezīmē';
  @override
  String get viewFix => 'Labot redaktorā';
  @override
  String get formatPanelNoView => 'Ārpus bibliotēkas nav piezīmju, ko rādīt';
  @override
  String get viewNoProject => 'Šī piezīme nav nevienā projektā.';
  @override
  String get projectTypesTitle => 'Projektu veidi';
  @override
  String get projectTypesAbout =>
      'Jau uzrakstītās piezīmes netiek pārrakstītas: šeit noņemta īpašība '
      'tajās paliek.';
  @override
  String get projectOverview => 'Pārskats';
  @override
  String get typeOverviewAbout =>
      'Katrs jauns šī tipa projekts sākas ar šiem paneļiem. Esošie projekti '
      'paliek, kādi ir.';
  @override
  String get typeOverviewNotesOf => 'Ar projekta piezīmēm';
  @override
  String get kindNewAbout =>
      'Piezīmju veidam ir savas īpašības, kā ainai ir statuss. Tās '
      'pievienosiet pēc tam.';
  @override
  String get kindOne => 'Vienu sauc';
  @override
  String get kindOneHint => 'Pogas nosaukums, kas to izveido.';
  @override
  String get kindMany => 'Vairākas sauc';
  @override
  String get kindManyHint => 'To mapes un paneļa nosaukums.';
  @override
  String get kindInOverview => 'Rādīt tās pārskatā';
  @override
  String get kindInOverviewHint => 'Panelis jaunajos šī tipa projektos.';
  @override
  String get kindInProjects => 'Arī projektos, kas jau ir';
  @override
  String get kindInProjectsHint => 'Panelis nonāk to pārskata beigās.';
  @override
  String get fieldNameHint => 'Tas, ko lasāt piezīmes lapā.';
  @override
  String get fieldTextHint => 'Daži vārdi, kā tos rakstāt.';
  @override
  String get fieldNumberHint => 'Skaitlis salīdzināšanai un kārtošanai.';
  @override
  String get fieldDateHint => 'Kalendāra diena.';
  @override
  String get fieldStoryDateHint => 'Stāsta diena tā paša kalendārā.';
  @override
  String get fieldBooleanHint => 'Jā vai nē, ar izvēles rūtiņu.';
  @override
  String get fieldPictureHint => 'Bibliotēkas attēls, redzams lapā.';
  @override
  String get fieldFileHint => 'Bibliotēkas fails, atverams no lapas.';
  @override
  String get fieldChoiceHint =>
      'Statusam, lomai, prioritātei: vienmēr vienādas vērtības, ko skaitīt un '
      'likt kolonnās.';
  @override
  String get fieldLinkHint => 'Cita piezīme, viena pieskāriena attālumā.';
  @override
  String get fieldLinksHint =>
      'Vairākas piezīmes, katra viena pieskāriena attālumā.';
  @override
  String get fieldChoicesHint => 'Kolonnas un skaiti seko šai secībai.';
  @override
  String get fieldChoiceAdd => 'Pievienot vērtību';
  @override
  String get fieldListHint => 'Blakus nosaukumam, piezīmju sarakstā.';
  @override
  String get fieldTimelineHint => 'Savas dienas kartītē: vajadzīgs datums.';
  @override
  String get fieldWhiteboardHint => 'Zem nosaukuma, kad piezīme ir uz tāfeles.';
  @override
  String get fieldSheetHint => 'Piezīmes lapā tā redzama vienmēr.';
  @override
  String get fieldExample => 'Kā tas izskatās piezīmē';
  @override
  String get fieldWritten => 'Kā tas ir ierakstīts piezīmē';
  @override
  String get typeIntro => 'Kas ir projekta tips?';
  @override
  String get typeIntroOverview => 'Paneļi, ar kuriem atveras jauns projekts.';
  @override
  String get typeIntroKinds => 'Piezīmju veidi';
  @override
  String get typeIntroKindsHint => 'Ainas, tēli, vietas: tie, kas vajadzīgi.';
  @override
  String get typeIntroFieldsHint =>
      'Ko par katru pierakstāt un kur tas redzams.';
  @override
  String get guideOpen => 'Atvērt rokasgrāmatu';
  @override
  String get projectKindAdd => 'Pievienot piezīmes veidu';
  @override
  String get projectTypeNews => 'Jaunumi lietotnes tipā';
  @override
  String get projectTypeNewsAbout =>
      'Šis tips ir kopija. Atzīmētais tiek pievienots, un nekas cits nemainās.';
  @override
  String get fieldStoryDate => 'stāsta datums';
  @override
  String get fieldPicture => 'attēls';
  @override
  String get fieldFile => 'fails';
  @override
  String get fileFromDevice => 'No šīs ierīces…';
  @override
  String get fieldChoice => 'izvēle';
  @override
  String get fieldLink => 'saite uz piezīmi';
  @override
  String get fieldLinks => 'saites uz piezīmēm';
  @override
  String get fieldChoices => 'Vērtības, pa vienai rindā';
  @override
  String get fieldLinkAny => 'Jebkura piezīme';
  @override
  String get fieldShownIn => 'Rāda arī';
  @override
  String get fieldRenameNotes => 'Vai pārdēvēt to arī piezīmēs?';
  @override
  String get projectPartOf => 'Daļa no';
  @override
  String get overviewMisplaced =>
      'Daļa no sevis paša vai no projekta, kura nav';
  @override
  String get overviewLoose => 'Piezīmes ārpus nodaļām';
  @override
  String get overviewAlone => 'Tēli bez ainas';
  @override
  String get manuscriptSceneTitles => 'Piezīmju virsraksti';
  @override
  String get manuscriptGone => 'Piezīmes, kuru vairs nav';
  @override
  String get storyRealCalendar => 'Īstais kalendārs';
  @override
  String get storyNewCalendar => 'Jauns kalendārs';
  @override
  String get storyMainCalendar => 'Galvenais kalendārs';
  @override
  String get storyMakeMain => 'Padarīt par galveno kalendāru';
  @override
  String get storyOtherCalendar =>
      'Veids, kā lasīt un rakstīt datumu: piezīmes patur galvenā kalendāra '
      'datumu.';
  @override
  String get storyMonths => 'Mēneši';
  @override
  String get storyAddMonth => 'Pievienot mēnesi';
  @override
  String get storyMonthBroken => 'Trūkst dienu skaita';
  @override
  String get storyDays => 'Dienas';
  @override
  String get storyLeapDays => 'Garā gada dienas';
  @override
  String get storyLeapEvery => 'Ik pēc cik gadiem';
  @override
  String get storyWeek => 'Nedēļas dienas';
  @override
  String get storyEra => 'Aiz gada';
  @override
  String get storyEraBefore => 'Pirms pirmā gada';
  @override
  String get storyFirstDay => 'Tā pirmā diena ir';
  @override
  String get storySharedDay => 'Norādīt kopīgu dienu';
  @override
  String get storySameDays => 'Tās pašas dienas abos';
  @override
  String get storyTime => 'Laiks';
  @override
  String get storyOutside => 'Datumi, kuru kalendārā nav';
  @override
  String get storyDatesMoved => 'Šie datumi nozīmētu citu dienu';
  @override
  String get storyDatesLeave => 'Atstāt datumus';
  @override
  String get storyDatesMove => 'Pārcelt datumus';
  @override
  String get timelineTitle => 'Laika līnija';
  @override
  String get timelineChronology => 'Hronoloģija';
  @override
  String get timelinePlot => 'Sižets';
  @override
  String get timelineCompact => 'Kompakti';
  @override
  String get timelineToScale => 'Mērogā';
  @override
  String get timelineOutOfOrder => 'Stāstīta ārpus kārtas';
  @override
  String get timelineNoDate => 'Bez datuma';
  @override
  String get timelineAbout =>
      'Piešķir piezīmei datumu, un tā būs šeit, notikumu secībā.';
  @override
  String get timelineChanged =>
      'Nav izdarīts: piezīme ir mainījusies. Mēģini vēlreiz.';
  @override
  String get timelineBoth => 'Hronoloģija un sižets';
  @override
  String get timelinePresent => 'Klāt';
  @override
  String get timelineTwice => 'Divās ainās vienlaikus';
  @override
  String get timelineSetTime => 'Norādīt laiku';
  @override
  String get timelineRows => 'Rindas…';
  @override
  String get timelineAllRows => 'Visas';
  @override
  String get novelUntil => 'Līdz';
  @override
  String get novelWhen => 'Kad';
  @override
  String get novelPov => 'Skatpunkts';
  @override
  String get novelStatus => 'Statuss';
  @override
  String get novelPortrait => 'Portrets';
  @override
  String get novelRole => 'Loma';
  @override
  String get novelAge => 'Vecums';
  @override
  String get novelBorn => 'Dzimšana';
  @override
  String get novelHome => 'Dzīvesvieta';
  @override
  String get novelWants => 'Vēlas';
  @override
  String get novelFears => 'Baidās no';
  @override
  String get novelTies => 'Saites';
  @override
  String get novelPicture => 'Attēls';
  @override
  String get novelIdea => 'Ideja';
  @override
  String get novelDraft => 'Melnraksts';
  @override
  String get novelRevision => 'Pārstrāde';
  @override
  String get novelDone => 'Pabeigta';
  @override
  String get novelProtagonist => 'Galvenais varonis';
  @override
  String get novelAlly => 'Sabiedrotais';
  @override
  String get novelAntagonist => 'Pretinieks';
  @override
  String get novelSpeaks => 'Runas veids';
  @override
  String get novelChanges => 'Kas mainās';
  @override
  String templateProblemFieldEmpty(String name) =>
      '„$name” zem sevis vajag savus iestatījumus, piemēram, label: Vārds';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'nezināms lauka veids „$name”; veidi ir: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'nezināms iestatījums „$name”; laukam ir: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: vajag sarakstu, piemēram, [a, b]';
  @override
  String get newWhiteboardHere => 'Jauna tāfele šeit';
  @override
  String get newWhiteboardTitle => 'Jauna tāfele';
  @override
  String get newWhiteboardDefault => 'Mana tāfele';
  @override
  String get whiteboardChangedSize => 'Mainīts izmērs';
  @override
  String get whiteboardChangedText => 'Mainīts teksts';
  @override
  String get whiteboardChangedColor => 'Mainīta krāsa';
  @override
  String get whiteboardChangedName => 'Pārdēvēts';
  @override
  String get whiteboardChangedFile => 'Cits fails';
  @override
  String get whiteboardChangedPart => 'Cita faila daļa';
  @override
  String get whiteboardChangedAddress => 'Cita adrese';
  @override
  String get whiteboardChangedBackground => 'Mainīts fons';
  @override
  String get whiteboardChangedKind => 'Cita veida kartīte';
  @override
  String get whiteboardChangedOther => 'Mainītas citas ziņas';
  @override
  String get whiteboardChangedLabel => 'Mainīta etiķete';
  @override
  String get whiteboardChangedCards => 'Starp citām kartītēm';
  @override
  String get whiteboardChangedEnds => 'Mainītas malas vai gali';
  @override
  String get whiteboardEmpty => 'Šī tāfele ir tukša.';
  @override
  String get whiteboardUnreadable => 'Šo tāfeli nevarēja nolasīt.';
  @override
  String whiteboardKeptTwice(String name) =>
      '“$name”: teksts mainīts divās vietās. Saglabāti abi, blakus viens '
      'otram.';
  @override
  String get whiteboardChangedOnDisk =>
      'Cita programma mainīja šo tāfeli. Tā versija ir saglabāta vēsturē.';
  @override
  String get whiteboardSaveFailed =>
      'Tāfeli neizdevās saglabāt. Niman mēģinās vēlreiz.';
  @override
  String get whiteboardGone =>
      'Šīs tāfeles diskā vairs nav. Tās saturs paliek šeit.';
  @override
  String get whiteboardSaveAgain => 'Saglabāt vēlreiz';
  @override
  String get whiteboardAddText => 'Pievienot teksta kartīti';
  @override
  String get whiteboardFit => 'Pielāgot ekrānam';
  @override
  String get whiteboardCards => 'Kartītes';
  @override
  String get whiteboardArrows => 'Bultiņas';
  @override
  String get whiteboardTurnUndoNotice =>
      'Kartīte atkal ir teksts; piezīme paliek bibliotēkā.';
  @override
  String get whiteboardIdTwice =>
      'Nav mainīts: citai kartītei vai bultiņai failā ir tas pats id.';
  @override
  String get whiteboardOutsideGroups => 'Ārpus grupām';
  @override
  String get whiteboardNoteMissing => 'Piezīme nav atrasta';
  @override
  String get whiteboardLookFor => 'Meklēt to';
  @override
  String whiteboardInGroup(String group) => 'Grupā: $group';
  @override
  String whiteboardArrowTo(String names) => 'Bultiņa uz: $names';
  @override
  String whiteboardArrowFrom(String names) => 'Bultiņa no: $names';
  @override
  String whiteboardArrowBoth(String names) => 'Bultiņa abos virzienos: $names';
  @override
  String whiteboardArrowLine(String names) => 'Līnija uz: $names';
  @override
  String get whiteboardConnectCard => 'Savienot ar citu kartīti';
  @override
  String get whiteboardMoveToGroup => 'Pārvietot uz citu grupu';
  @override
  String get whiteboardAddToGroup => 'Pievienot kartīti šeit';
  @override
  String get whiteboardAddHere => 'Pievienot ekrāna vidū';
  @override
  String get whiteboardAddLibraryNote => 'Bibliotēkas piezīme vai fails';
  @override
  String get whiteboardAddSystemFile => 'Attēls vai fails';
  @override
  String get whiteboardAddFromLibrary => 'Pievienot piezīmi vai failu';
  @override
  String get whiteboardFindFile => 'Meklēt piezīmes un failus';
  @override
  String get whiteboardAlreadyHere => 'Jau ir uz šīs tāfeles';
  @override
  String get whiteboardEditText => 'Rediģēt tekstu';
  @override
  String get whiteboardFileMissing => 'Fails nav atrasts';
  @override
  String get whiteboardKindText => 'Teksts';
  @override
  String get whiteboardKindNote => 'Piezīme';
  @override
  String get whiteboardKindPicture => 'Attēls';
  @override
  String get whiteboardKindBook => 'Grāmata';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Komikss';
  @override
  String get whiteboardKindAudio => 'Audio';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Tāfele';
  @override
  String get whiteboardKindFile => 'Fails';
  @override
  String get whiteboardKindPage => 'Tīmekļa lapa';
  @override
  String get whiteboardKindGroup => 'Grupa';
  @override
  String get whiteboardKindOther => 'Kartīte';
  @override
  String get whiteboardEmptyText => 'Tukšs teksts';
  @override
  String get whiteboardUnnamedGroup => 'Grupa bez nosaukuma';
  @override
  String get whiteboardOpenAddressTitle => 'Vai atvērt ar citu lietotni?';
  @override
  String get whiteboardOpenAddressBody =>
      'Šī adrese nav tīmekļa lapa. To atvērs cita lietotne:';
  @override
  String get whiteboardConnectPrompt =>
      'Pieskarieties kartītei, uz kuru tā ved';
  @override
  String get whiteboardAddCard => 'Pievienot';
  @override
  String get whiteboardGroupName => 'Grupas nosaukums';
  @override
  String get whiteboardArrowLabel => 'Bultiņas etiķete';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Bultiņa: “$from” → “$to”';
  @override
  String get whiteboardArrowHeadStart => 'Smaile sākumā';
  @override
  String get whiteboardArrowHeadEnd => 'Smaile beigās';
  @override
  String get whiteboardConnect => 'Savienot';
  @override
  String whiteboardConnectFrom(String name) => 'No: “$name”';
  @override
  String get whiteboardBringToFront => 'Pārvietot priekšplānā';
  @override
  String get whiteboardSendToBack => 'Pārvietot fonā';
  @override
  String get whiteboardTurnIntoNote => 'Pārvērst par piezīmi';
  @override
  String get whiteboardCopyCards => 'Kopēt kartītes';
  @override
  String get whiteboardPaste => 'Ielīmēt';
  @override
  String get whiteboardColorCyan => 'Ciāna';
  @override
  String get whiteboardChooseText => 'Izvēlēties tekstu';
  @override
  String whiteboardTextsTwice(int count) => 'Divreiz saglabātie teksti: $count';
  @override
  String whiteboardChosen(int count) => 'Atlasīts: $count';
  @override
  String get whiteboardFirstText => 'Pirmais teksts';
  @override
  String get whiteboardSecondText => 'Otrais teksts';
  @override
  String get whiteboardMergedAlready => 'Jau apvienots';
  @override
  String get whiteboardFromElsewhere => 'No citurienes';
  @override
  String get whiteboardExportPdf => 'Eksportēt kā PDF';
  @override
  String get whiteboardZoomTo100 => 'Tālummaiņa 100 %';
  @override
  String get whiteboardNameNewNote => 'Piezīmes nosaukums';
  @override
  String get whiteboardWebAddress => 'Lapas adrese';
  @override
  String get whiteboardSelectionLabel => 'Kas ir atlasīts';
  @override
  String get kanbanColumnTodo => 'Darāmie';
  @override
  String get kanbanColumnDoing => 'Procesā';
  @override
  String get kanbanColumnDone => 'Pabeigti';
  @override
  String get showKanbanTooltip => 'Rādīt dēli';
  @override
  String get kanbanAddCard => 'Pievienot karti';
  @override
  String get kanbanAddColumn => 'Pievienot kolonnu';
  @override
  String get kanbanCardHint => 'Kartes nosaukums';
  @override
  String get kanbanColumnHint => 'Kolonnas nosaukums';
  @override
  String get kanbanCardActions => 'Kartes darbības';
  @override
  String get kanbanColumnActions => 'Kolonnas darbības';
  @override
  String get kanbanDeleteColumn => 'Dzēst kolonnu';
  @override
  String get kanbanMoveLeft => 'Pārvietot pa kreisi';
  @override
  String get kanbanMoveRight => 'Pārvietot pa labi';
  @override
  String get kanbanMoveUp => 'Pārvietot uz augšu';
  @override
  String get kanbanMoveDown => 'Pārvietot uz leju';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Karte $position no $total, kolonna $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Pārvietota uz $column, pozīcija $position no $total';
  @override
  String get kanbanMoveTo => 'Pārvietot uz…';
  @override
  String get kanbanLongPressHint => 'Turiet nospiestu karti, lai to pārvietotu';
  @override
  String get kanbanEmptyColumn => 'Šajā kolonnā nav karšu';
  @override
  String get kanbanEditCard => 'Rediģēt karti';
  @override
  String get kanbanSetLimit => 'Iestatīt kartīšu ierobežojumu…';
  @override
  String get kanbanClearLimit => 'Noņemt ierobežojumu';
  @override
  String get kanbanLimitHint => 'Lielākais kartīšu skaits kolonnā';
  @override
  String get kanbanCollapseColumn => 'Sakļaut kolonnu';
  @override
  String get kanbanExpandColumn => 'Izvērst kolonnu';
  @override
  String get kanbanUnsorted => 'Bez kolonnas';
  @override
  String get kanbanQueryNoColumns =>
      'Pievienojiet frontmatter sarakstu columns:, lai noteiktu dēļa '
      'kolonnas.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Nevienai piezīmei vēl nav atzīmes #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Atvērt $path';
  @override
  String get tasksForNoteTitle => 'Šīs piezīmes uzdevumi';
  @override
  String get tasksForNoteEmpty => 'Neviens uzdevums nesaistās ar šo piezīmi';
  @override
  String get tasksForNoteNew => 'Jauns uzdevums';
  @override
  String get tasksForNoteNewHere => 'Jauns uzdevums šai piezīmei';
  @override
  String get moveToTasks => 'Pārvietot uz uzdevumiem';
  @override
  String get moveToTasksConfirm => 'Pārvietot';
  @override
  String get movedToTasksOne => 'Pārvietots uz uzdevumiem';
  @override
  String movedToTasks(int n) => 'Pārvietoti uz uzdevumiem: $n';
  @override
  String get moveToTasksHasSubItems =>
      'Ir apakšpunkti — vispirms pārvietojiet tos';
  @override
  String get moveToTasksNeedsItem =>
      'Novietojiet kursoru uz punkta ar izvēles rūtiņu';
  @override
  String get moveToTasksSubtitle =>
      'Pārvērš punktus ar izvēles rūtiņu uzdevumos un noņem tos no piezīmes';
  @override
  String get todoBlockTitle => 'Uzdevumi';
  @override
  String get todoBlockLinkedHere => 'saistīti ar šo';
  @override
  String todoBlockLinkedTo(String note) => 'saistīti ar $note';
  @override
  String todoBlockProject(String name) => 'projekts $name';
  @override
  String todoBlockContext(String name) => 'konteksts $name';
  @override
  String todoBlockTag(String name) => 'birka $name';
  @override
  String viewNot(String what) => 'nav $what';
  @override
  String viewWith(String what) => 'ar lauku „$what”';
  @override
  String viewWithout(String what) => 'bez lauka „$what”';
  @override
  String get todoBlockDueOverdue => 'nokavēti';
  @override
  String get todoBlockDueToday => 'termiņš šodien';
  @override
  String todoBlockDueWithin(int days) => 'termiņš tuvāko $days dienu laikā';
  @override
  String todoBlockDueOn(String date) => 'termiņš $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'termiņš no $from līdz $to';
  @override
  String todoBlockPriority(String range) => 'prioritāte $range';
  @override
  String get todoBlockDoneOnly => 'izpildīti';
  @override
  String get todoBlockOpenAndDone => 'atvērti un izpildīti';
  @override
  String get todoBlockSortPriority => 'pēc prioritātes';
  @override
  String get todoBlockSortFile => 'faila secībā';
  @override
  String todoBlockUnknownKey(String key) => 'Nezināma atslēga $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Nezināma atslēga $key — vai domājāt $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Nevar nolasīt “$value” atslēgai $key. Gaidīts: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key vajag vērtību';
  @override
  String get todoBlockNoColon => 'Gaidīts “atslēga: vērtība”';
  @override
  String todoBlockRepeatedKey(String key) => '$key norādīta divreiz';
  @override
  String todoBlockLine(int n) => 'Bloka $n. rindiņa';
  @override
  String todoBlockNoNote(String name) => 'Neviena piezīme neatbilst $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Vairākas piezīmes atbilst $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1
      ? 'katru dienu'
      : (n % 10 == 1 && n % 100 != 11)
      ? 'ik pēc $n dienas'
      : 'ik pēc $n dienām';
  @override
  String recurWeeks(int n) => n == 1
      ? 'katru nedēļu'
      : (n % 10 == 1 && n % 100 != 11)
      ? 'ik pēc $n nedēļas'
      : 'ik pēc $n nedēļām';
  @override
  String recurMonths(int n) => n == 1
      ? 'katru mēnesi'
      : (n % 10 == 1 && n % 100 != 11)
      ? 'ik pēc $n mēneša'
      : 'ik pēc $n mēnešiem';
  @override
  String recurYears(int n) => n == 1
      ? 'katru gadu'
      : (n % 10 == 1 && n % 100 != 11)
      ? 'ik pēc $n gada'
      : 'ik pēc $n gadiem';
  @override
  String recurBusinessDays(int n) => n == 1
      ? 'katru darbdienu'
      : (n % 10 == 1 && n % 100 != 11)
      ? 'ik pēc $n darbdienas'
      : 'ik pēc $n darbdienām';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule: $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.', '2.', '3.', '4.', 'pēdējā'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, no termiņa';
  @override
  String get todoRepeat => 'Atkārtot';
  @override
  String get todoRepeatNever => 'Nekad';
  @override
  String get todoRepeatCustom => 'Pielāgots…';
  @override
  String get recurEvery => 'Ik';
  @override
  String get recurUnitDays => 'Dienas';
  @override
  String get recurUnitWeeks => 'Nedēļas';
  @override
  String get recurUnitMonths => 'Mēneši';
  @override
  String get recurUnitYears => 'Gadi';
  @override
  String get recurFromDueDate => 'No termiņa';
  @override
  String get recurFromCompletion => 'No pabeigšanas';

  @override
  String get settingsSectionDictionaries => 'Vārdnīcas';

  @override
  String get dictionariesIntro =>
      'Nozīmes meklē šajā ierīcē glabātās vārdnīcās, pa vienai katrai '
      'valodai. Meklēšana nekad neiet uz tīklu.';

  @override
  String get dictionariesInstalled => 'Instalētās';

  @override
  String get dictionariesDownload => 'Lejupielādēt vārdnīcu';

  @override
  String get dictionariesSearchHint => 'Meklēt valodu';

  @override
  String get dictionariesNoneInstalled => 'Neviena vārdnīca vēl nav instalēta.';

  @override
  String get dictionariesUnavailable =>
      'Lejupielādei vēl nav pieejamu vārdnīcu.';

  @override
  String get dictionariesNoMatch => 'Neviena valoda neatbilst meklēšanai.';

  @override
  String get dictionariesAllInstalled =>
      'Visas pieejamās vārdnīcas ir instalētas.';

  @override
  String dictionaryDefinitions(String language) => 'Definīcijas: $language';

  @override
  String dictionaryServes(String languages) => 'Valodām: $languages';

  @override
  String dictionaryDeleteTitle(String language) => 'Dzēst vārdnīcu: $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Atbrīvo $size. Varēsiet to lejupielādēt vēlreiz.';

  @override
  String get dictionaryUnpacking => 'Izpako…';

  @override
  String dictionaryIndexing(int percent) => 'Veido indeksu… $percent%';

  @override
  String dictionaryUnusable(String reason) => 'Nevar izmantot: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Neizdevās izdzēst vārdnīcu ($language): $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'PDF valoda';

  @override
  String get dictionaryPdfLanguageNote =>
      'PDF nenorāda, kādā valodā tas ir, tāpēc tiek izmantota bibliotēkas '
      'pirmā pareizrakstības valoda, kamēr to nomainīsiet nozīmju panelī. '
      'Izvēle tiek saglabāta šim failam.';

  @override
  String get dictionaryNotice =>
      'Vārdnīcas atrodas lietotnes datu mapē, nevis bibliotēkā: tās netiek '
      'sinhronizētas un nav piezīmes. Vārdnīcas indekss pats atjaunojas, ja '
      'to izdzēš.';

  @override
  String get dictionaryLicense =>
      'Teksti no Wiktionary, CC BY-SA 4.0 un GFDL, iegūti ar wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Neizdevās izveidot indeksu: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Nozīme';

  @override
  String get lookUpSelectWord => 'Atlasiet vārdu, lai uzzinātu tā nozīmi';

  @override
  String get lookUpCopy => 'Kopēt definīciju';

  @override
  String get lookUpAnnotate => 'Anotēt ar definīciju';

  @override
  String get lookUpLanguageTitle => 'Meklēt valodā';

  @override
  String get lookUpBack => 'Atpakaļ uz iepriekšējo meklējumu';

  @override
  String lookUpFromForm(String form) => 'No „$form“';

  @override
  String lookUpFromFormTags(String form, String tags) => 'No „$form“, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => 'Vārda „$lemma“ $tags';

  @override
  String lookUpFormOfPlain(String lemma) => 'Vārda „$lemma“ forma';

  @override
  String get lookUpForms => 'Formas';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Raksta arī „$spelling“';

  @override
  String get lookUpDefinitionEnglish => 'Definīcija angļu valodā';

  @override
  String get lookUpDidYouMean => 'Vai domājāt';

  @override
  String get lookUpNearby => 'Tuvumā esošie šķirkļi';

  @override
  String lookUpNoDefinition(String language) => '$language · nav definīcijas';

  @override
  String lookUpNotFound(String language) =>
      'Vārdnīca $language: nav šāda šķirkļa un nav formas, no kuras to '
      'atvasināt.';

  @override
  String lookUpNoPack(String language) =>
      'Šajā ierīcē nav vārdnīcas $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Lejupielādēt $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'vai mainīt valodu';

  @override
  String lookUpNoPackOffered(String language) =>
      'Vārdnīca $language vēl nav pieejama lejupielādei.';

  @override
  String lookUpUnavailable(String language) =>
      'Vārdnīcu $language nevar izmantot.';

  @override
  String get lookUpOpenSettings => 'Atvērt vārdnīcas iestatījumos';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'lietvārds',
    'name': 'īpašvārds',
    'verb': 'darbības vārds',
    'adj': 'īpašības vārds',
    'adv': 'apstākļa vārds',
    'pron': 'vietniekvārds',
    'det': 'determinants',
    'prep': 'prievārds',
    'postp': 'postpozīcija',
    'conj': 'saiklis',
    'intj': 'izsauksmes vārds',
    'num': 'skaitļa vārds',
    'article': 'artikuls',
    'particle': 'partikula',
    'prefix': 'prefikss',
    'suffix': 'sufikss',
    'phrase': 'frāze',
    'proverb': 'paruna',
    'abbrev': 'saīsinājums',
    'contraction': 'kontrakcija',
    'masculine': 'vīriešu dzimte',
    'feminine': 'sieviešu dzimte',
    'neuter': 'neitrāla dzimte',
    'common': 'kopdzimte',
    'singular': 'vienskaitlis',
    'plural': 'daudzskaitlis',
    'dual': 'divskaitlis',
    'first-person': 'pirmā persona',
    'second-person': 'otrā persona',
    'third-person': 'trešā persona',
    'present': 'tagadne',
    'past': 'pagātne',
    'future': 'nākotne',
    'imperfect': 'imperfekts',
    'preterite': 'pretērits',
    'participle': 'divdabis',
    'infinitive': 'nenoteiksme',
    'gerund': 'gerundijs',
    'indicative': 'īstenības izteiksme',
    'subjunctive': 'subjunktīvs',
    'conditional': 'vēlējuma izteiksme',
    'imperative': 'pavēles izteiksme',
    'comparative': 'pārākā pakāpe',
    'superlative': 'vispārākā pakāpe',
    'diminutive': 'deminutīvs',
    'nominative': 'nominatīvs',
    'accusative': 'akuzatīvs',
    'genitive': 'ģenitīvs',
    'dative': 'datīvs',
    'definite': 'noteiktā forma',
    'indefinite': 'nenoteiktā forma',
    'active': 'darāmā kārta',
    'passive': 'ciešamā kārta',
    'alternative': 'alternatīvā forma',
  };

  @override
  String get shortcutReaderSection => 'Grāmatu un PDF lasīšana';

  @override
  String get diagramBuilderTitleFlowchart => 'Jauna blokshēma';
  @override
  String get diagramBuilderTitleSequence => 'Jauna secības diagramma';
  @override
  String get diagramBuilderTitlePie => 'Jauna sektoru diagramma';
  @override
  String get diagramBuilderTitleMindMap => 'Jauna prāta karte';
  @override
  String get diagramBuilderEditTitleMindMap => 'Rediģēt prāta karti';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Prāta karte. Temati: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Pievienot tematu zem šī';
  @override
  String get diagramBuilderAddTopicBeside => 'Pievienot tematu blakus šim';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Dzēst šo tematu?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Tiks dzēsti arī temati zem tā: $count.';
  @override
  String get diagramBuilderShapePlain => 'Bez kontūras';
  @override
  String get diagramBuilderShapeCloud => 'Mākonis';
  @override
  String get diagramBuilderShapeBang => 'Sprādziens';
  @override
  String get diagramBuilderTitleGantt => 'Jauna Ganta diagramma';
  @override
  String get diagramBuilderEditTitleGantt => 'Rediģēt Ganta diagrammu';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Ganta diagramma. Uzdevumi: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Pievienojiet uzdevumu, lai redzētu diagrammu.';
  @override
  String get diagramBuilderAddTask => 'Uzdevums';
  @override
  String get diagramBuilderAddTaskAfter => 'Pievienot uzdevumu pēc šī';
  @override
  String get diagramBuilderTaskStarts => 'Sākas';
  @override
  String get diagramBuilderTaskEnds => 'Beidzas';
  @override
  String get diagramBuilderTaskPrevious => 'Kad beidzas iepriekšējais';
  @override
  String get diagramBuilderTaskOnDate => 'Datumā';
  @override
  String diagramBuilderTaskUntil(String name) => 'Līdz sākas: $name';
  @override
  String get diagramBuilderTaskLasts => 'Ilgst';
  @override
  String get diagramBuilderTaskHours => 'Stundas';
  @override
  String get diagramBuilderTaskMinutes => 'Minūtes';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Rakstiet to kā $format';
  @override
  String get diagramBuilderTaskProgress => 'Norise';
  @override
  String get diagramBuilderTaskPlanned => 'Plānots';
  @override
  String get diagramBuilderTaskActive => 'Notiek';
  @override
  String get diagramBuilderTaskDone => 'Pabeigts';
  @override
  String get diagramBuilderTaskCritical => 'Kritisks';
  @override
  String get diagramBuilderTaskMilestone => 'Atskaites punkts';
  @override
  String get diagramBuilderDaysOff => 'Brīvdienas';
  @override
  String get diagramBuilderDayOff => 'Datums';
  @override
  String get diagramBuilderAxisFormat => 'Datumi uz ass';
  @override
  String get diagramBuilderTitleTimeline => 'Jauna laika josla';
  @override
  String get diagramBuilderEditTitleTimeline => 'Rediģēt laika joslu';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Laika josla. Periodi: $periods. Notikumi: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Pievienojiet periodu, lai redzētu laika joslu.';
  @override
  String get diagramBuilderAddPeriod => 'Periods';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Dzēst šo periodu?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Tiks dzēsti arī tā notikumi: $count.';
  @override
  String get diagramBuilderTitleState => 'Jauna stāvokļu diagramma';
  @override
  String get diagramBuilderEditTitleState => 'Rediģēt stāvokļu diagrammu';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Stāvokļu diagramma. Stāvokļi: $states. Bultas: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Pievienojiet stāvokli, lai redzētu diagrammu.';
  @override
  String diagramBuilderStatesTab(int count) => 'Stāvokļi $count';
  @override
  String get diagramBuilderAddState => 'Stāvoklis';
  @override
  String get diagramBuilderAddStateAfter => 'Pievienot stāvokli pēc šī';
  @override
  String get diagramBuilderAddStateBeside => 'Pievienot stāvokli blakus šim';
  @override
  String get diagramBuilderShapeStart => 'Sākums';
  @override
  String get diagramBuilderShapeEnd => 'Beigas';
  @override
  String get diagramBuilderShapeFork => 'Sazarošanās vai apvienošanās';
  @override
  String get diagramBuilderNoStates => 'Stāvokļu vēl nav. Pievienojiet zemāk.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Bultu vēl nav. Savienojiet divus stāvokļus ar Bulta.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Dzēst šo stāvokli?';
  @override
  String diagramBuilderGroupStates(int count) => 'Stāvokļi tajā: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Grupu vēl nav. Grupa ir stāvoklis, kas ietver citus.';
  @override
  String diagramBuilderNoteOn(String name) => 'Piezīme pie: $name';
  @override
  String get diagramBuilderClose => 'Aizvērt';
  @override
  String get diagramBuilderInsert => 'Ievietot';
  @override
  String get diagramBuilderDiscardTitle => 'Atmest šo diagrammu?';
  @override
  String get diagramBuilderDiscardBody =>
      'Tas, ko šeit izveidojāt, vēl nav piezīmē.';
  @override
  String get diagramBuilderDiscard => 'Atmest';
  @override
  String get diagramBuilderKeepEditing => 'Turpināt rediģēt';
  @override
  String get diagramBuilderPreviewCaption =>
      'Zīmējusi Niman, tāda, kāda tā būs piezīmē';
  @override
  String get diagramBuilderMermaidText => 'Mermaid teksts';
  @override
  String get diagramBuilderFit => 'Ietilpināt skatā';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Blokshēma. Soļi: $steps. Bultas: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Secības diagramma. Dalībnieki: $participants. Ziņojumi un piezīmes: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Sektoru diagramma. Sektori: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Pievienojiet soli, lai redzētu blokshēmu.';
  @override
  String get diagramBuilderEmptySequence =>
      'Pievienojiet dalībnieku, lai redzētu diagrammu.';
  @override
  String get diagramBuilderEmptyPie =>
      'Pievienojiet sektoru ar vērtību virs nulles, lai redzētu diagrammu.';
  @override
  String get diagramBuilderCannotDraw => 'Šo vēl nevar uzzīmēt.';
  @override
  String get diagramBuilderMore => 'Citas darbības';
  @override
  String get diagramBuilderDragHandle => 'Velciet, lai mainītu secību';
  @override
  String get diagramBuilderLabel => 'Etiķete';
  @override
  String get diagramBuilderText => 'Teksts';
  @override
  String get diagramBuilderFrom => 'No';
  @override
  String get diagramBuilderTo => 'Uz';
  @override
  String get diagramBuilderTitle => 'Virsraksts';
  @override
  String get diagramBuilderShowValues => 'Rādīt vērtības';
  @override
  String get diagramBuilderSlices => 'Sektori';
  @override
  String diagramBuilderTotal(String total) => 'Kopā: $total';
  @override
  String get diagramBuilderAddSlice => 'Sektors';
  @override
  String get diagramBuilderValue => 'Vērtība';
  @override
  String get diagramBuilderValueDown => 'Samazināt vērtību';
  @override
  String get diagramBuilderValueUp => 'Palielināt vērtību';
  @override
  String get diagramBuilderValueInvalid =>
      'Ievadiet skaitli, kas lielāks par nulli';
  @override
  String get diagramBuilderDirection => 'Virziens';
  @override
  String get diagramBuilderDirectionDown => 'Uz leju';
  @override
  String get diagramBuilderDirectionRight => 'Pa labi';
  @override
  String get diagramBuilderDirectionUp => 'Uz augšu';
  @override
  String get diagramBuilderDirectionLeft => 'Pa kreisi';
  @override
  String diagramBuilderStepsTab(int count) => 'Soļi $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Bultas $count';
  @override
  String get diagramBuilderAddStep => 'Solis';
  @override
  String get diagramBuilderAddChoice => 'Izvēle';
  @override
  String get diagramBuilderAddArrow => 'Bulta';
  @override
  String get diagramBuilderShape => 'Forma';
  @override
  String get diagramBuilderShapeBox => 'Taisnstūris';
  @override
  String get diagramBuilderShapeRounded => 'Noapaļots taisnstūris';
  @override
  String get diagramBuilderShapePill => 'Tablete';
  @override
  String get diagramBuilderShapeChoice => 'Izvēle';
  @override
  String get diagramBuilderShapeCircle => 'Aplis';
  @override
  String get diagramBuilderNoSteps => 'Soļu vēl nav. Pievienojiet vienu zemāk.';
  @override
  String get diagramBuilderNoArrows =>
      'Bultu vēl nav. Savienojiet divus soļus ar Bulta.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Dzēst šo soli?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Tiks dzēstas arī bultas, kas to skar: $arrows.';
  @override
  String get diagramBuilderEdit => 'Rediģēt';
  @override
  String get diagramBuilderNewArrow => 'Jauna bulta';
  @override
  String get diagramBuilderEditArrow => 'Rediģēt bultu';
  @override
  String get diagramBuilderSwap => 'Apmainīt no un uz';
  @override
  String get diagramBuilderLine => 'Līnija';
  @override
  String get diagramBuilderLineSolid => 'Nepārtraukta';
  @override
  String get diagramBuilderLineDotted => 'Punktēta';
  @override
  String get diagramBuilderLineThick => 'Bieza';
  @override
  String get diagramBuilderLineHidden => 'Paslēpta';
  @override
  String get diagramBuilderEnds => 'Gali';
  @override
  String get diagramBuilderEndsArrow => 'Bulta';
  @override
  String get diagramBuilderEndsBoth => 'Abos virzienos';
  @override
  String get diagramBuilderEndsNone => 'Nav';
  @override
  String get diagramBuilderEndsCircle => 'Aplis';
  @override
  String get diagramBuilderEndsCross => 'Krustiņš';
  @override
  String get diagramBuilderArrowAdd => 'Pievienot bultu';
  @override
  String get diagramBuilderArrowSave => 'Saglabāt';
  @override
  String get diagramBuilderAddAfter => 'Pievienot soli pēc šī';
  @override
  String get diagramBuilderAddBeside => 'Pievienot soli blakus šim';

  @override
  String get diagramBuilderDrawingTab => 'Zīmējums';

  @override
  String get diagramBuilderListTab => 'Saraksts';

  @override
  String get diagramBuilderDragToConnect => 'Velciet, lai savienotu';

  @override
  String get diagramBuilderAddParticipantAfter => 'Pievienot dalībnieku pēc šī';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Dubults aplis';
  @override
  String get diagramBuilderShapeSubroutine => 'Apakšprocess';
  @override
  String get diagramBuilderShapeDatabase => 'Datubāze';
  @override
  String get diagramBuilderShapeHexagon => 'Sešstūris';
  @override
  String get diagramBuilderShapeFlag => 'Karogs';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Pa labi sasvērts paralelograms';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Pa kreisi sasvērts paralelograms';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapece';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Apgriezta trapece';
  @override
  String get diagramBuilderColour => 'Krāsa';
  @override
  String get diagramBuilderColourNone => 'Nav';
  @override
  String get diagramBuilderColourGrey => 'Pelēka';
  @override
  String get diagramBuilderColourRed => 'Sarkana';
  @override
  String get diagramBuilderColourOrange => 'Oranža';
  @override
  String get diagramBuilderColourYellow => 'Dzeltena';
  @override
  String get diagramBuilderColourGreen => 'Zaļa';
  @override
  String get diagramBuilderColourTeal => 'Zilganzaļa';
  @override
  String get diagramBuilderColourBlue => 'Zila';
  @override
  String get diagramBuilderColourPurple => 'Violeta';
  @override
  String get diagramBuilderColourOther => 'Cita…';
  @override
  String get diagramBuilderColourCustom => 'Pielāgota';
  @override
  String diagramBuilderColourClass(String name) => 'Klase: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grupas $count';
  @override
  String get diagramBuilderGroup => 'Grupa';
  @override
  String get diagramBuilderGroupNone => 'Bez grupas';
  @override
  String get diagramBuilderGroupNew => 'Jauna grupa';
  @override
  String diagramBuilderGroupSteps(int count) => 'Soļi tajā: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Grupu vēl nav. Grupa ir ietvars ar virsrakstu ap dažiem soļiem.';
  @override
  String get diagramBuilderDirectionAsChart => 'Kā diagrammai';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Noņemt šo grupu?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Tās saturs paliek. Tiks dzēstas arī bultas, kas skar grupu: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Vai dzēst dažas bultas?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'Bulta nevar skart tukšu grupu vai savienot grupu ar to, kas ir tajā. '
      'Dzēšamās bultas: $arrows.';
  @override
  String get diagramBuilderKept => 'Saglabāts, kā uzrakstīts';
  @override
  String diagramBuilderKeptAfter(String name) => 'Pēc: $name';
  @override
  String get diagramBuilderKeptAtStart => 'Sākumā';
  @override
  String get diagramBuilderBlock => 'Bloks';
  @override
  String get diagramBuilderBlockAlt => 'Alternatīvas';
  @override
  String get diagramBuilderBlockOpt => 'Nav obligāts';
  @override
  String get diagramBuilderBlockLoop => 'Cikls';
  @override
  String get diagramBuilderBlockPar => 'Paralēli';
  @override
  String get diagramBuilderBlockCritical => 'Kritisks';
  @override
  String get diagramBuilderBlockBreak => 'Pārtraukums';
  @override
  String get diagramBuilderBlockRect => 'Krāsains fons';
  @override
  String get diagramBuilderBlockSection => 'Sadaļa';
  @override
  String get diagramBuilderBlockAddSection => 'Pievienot sadaļu';
  @override
  String diagramBuilderBlockEnd(String block) => 'Bloka beigas: $block';
  @override
  String get diagramBuilderBlockWrap => 'Ievietot blokā';
  @override
  String get diagramBuilderActivationStart => 'Kļūst aktīvs';
  @override
  String get diagramBuilderActivationEnd => 'Vairs nav aktīvs';
  @override
  String get diagramBuilderActivity => 'Aktivitāte';
  @override
  String get diagramBuilderActivityNone => 'Bez izmaiņām';
  @override
  String get diagramBuilderActivityReceiver => 'Saņēmējs kļūst aktīvs';
  @override
  String get diagramBuilderActivitySender => 'Sūtītājs vairs nav aktīvs';
  @override
  String get diagramBuilderActivityStray =>
      'Šeit tas nebija aktīvs, tāpēc citas Mermaid lietotnes šo diagrammu '
      'nepieņem.';
  @override
  String get diagramBuilderNumbering => 'Ziņojumu numuri';
  @override
  String get diagramBuilderNumberingOn => 'Redzami no šejienes';
  @override
  String get diagramBuilderNumberingOff => 'Paslēpti no šejienes';
  @override
  String get diagramBuilderNumberingStart => 'Pirmais numurs';
  @override
  String get diagramBuilderNumberingStep => 'Palielināt par';
  @override
  String get diagramBuilderBox => 'Ietvars';
  @override
  String get diagramBuilderBoxNone => 'Bez ietvara';
  @override
  String get diagramBuilderBoxNew => 'Jauns ietvars';
  @override
  String get diagramBuilderParticipants => 'Kas piedalās';
  @override
  String get diagramBuilderParticipant => 'Dalībnieks';
  @override
  String get diagramBuilderActor => 'Aktieris';
  @override
  String get diagramBuilderName => 'Nosaukums';
  @override
  String get diagramBuilderMoveLeft => 'Pārvietot pa kreisi';
  @override
  String get diagramBuilderMoveRight => 'Pārvietot pa labi';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'Noņemt šo dalībnieku?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Tiks noņemti arī ziņojumi un piezīmes, kas to min: $count.';
  @override
  String get diagramBuilderRemove => 'Noņemt';
  @override
  String get diagramBuilderMessages => 'Ziņojumi secībā';
  @override
  String get diagramBuilderNoMessages => 'Ziņojumu vēl nav.';
  @override
  String get diagramBuilderAddMessage => 'Ziņojums';
  @override
  String get diagramBuilderAddNote => 'Piezīme';
  @override
  String get diagramBuilderReply => 'Atbilde';
  @override
  String get diagramBuilderMessageKind => 'Bultas stils';
  @override
  String get diagramBuilderMsgRequest => 'Pieprasījums';
  @override
  String get diagramBuilderMsgLine => 'Līnija';
  @override
  String get diagramBuilderMsgDashedLine => 'Raustīta līnija';
  @override
  String get diagramBuilderMsgCross => 'Krustiņš';
  @override
  String get diagramBuilderMsgDashedCross => 'Raustīts krustiņš';
  @override
  String get diagramBuilderMsgAsync => 'Asinhrons';
  @override
  String get diagramBuilderMsgDashedAsync => 'Raustīts asinhrons';
  @override
  String get diagramBuilderNotePlacement => 'Kur';
  @override
  String get diagramBuilderNoteLeft => 'Pa kreisi no';
  @override
  String get diagramBuilderNoteRight => 'Pa labi no';
  @override
  String get diagramBuilderNoteOver => 'Virs';
  @override
  String get diagramBuilderNoteAcross => 'Līdz';
  @override
  String get diagramBuilderNoteAcrossNone => 'Tikai viens';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Rediģēt blokshēmu';
  @override
  String get diagramBuilderEditTitleSequence => 'Rediģēt secības diagrammu';
  @override
  String get diagramBuilderEditTitlePie => 'Rediģēt sektoru diagrammu';
  @override
  String get diagramBuilderSave => 'Saglabāt';
  @override
  String get diagramEdit => 'Rediģēt diagrammu';
  @override
  String get diagramEditAsText => 'Rediģēt kā tekstu';
  @override
  String get diagramSaveImage => 'Saglabāt kā attēlu';
  @override
  String get diagramRefusedTitle => 'Šo diagrammu šeit nevar rediģēt';
  @override
  String diagramRefusedLine(int line, String reason) => '$line. rinda: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Šajā diagrammā ir pārāk daudz rindu, lai to ērti rediģētu šeit. '
      'Rediģējiet to kā tekstu.';
  @override
  String get diagramRefusedNested =>
      'Šī diagramma atrodas citātā vai sarakstā, kam vizuālais redaktors nevar '
      'piekļūt. Rediģējiet to kā tekstu.';
  @override
  String get diagramChangedTitle => 'Diagramma ir mainīta';
  @override
  String get diagramChangedBody =>
      'Piezīmē esošā diagramma nav tā, ko atvērāt: tā tikmēr tika mainīta. '
      'Saglabājot šīs izmaiņas tiktu pārrakstītas.';
  @override
  String get diagramChangedAddBelow => 'Pievienot zemāk kā jaunu diagrammu';
  @override
  String get diagramIssueComment =>
      'Tajā ir komentārs (rinda, kas sākas ar %%).';
  @override
  String get diagramIssueDirective => 'Tajā ir %%{ }%% direktīva.';
  @override
  String get diagramIssueFrontMatter => 'Tajā ir front matter bloks (---).';
  @override
  String get diagramIssueStyling =>
      'Tajā ir stila rinda, ko vizuālais redaktors nevar sasaistīt ar to, uz '
      'ko tā attiecas (class vai linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Tajā ir subgraph, ko vizuālais redaktors nevar saglabāt: ar jau '
      'izmantotu nosaukumu, tukšs, uz kuru ved bulta, vai virziens ārpus '
      'jebkura subgraph.';
  @override
  String get diagramIssueBlock =>
      'Tajā ir else, and, option vai end, kas neatbilst savam blokam.';
  @override
  String get diagramIssueGroup =>
      'Tajā ir box, kas ir tukšs vai satur ne tikai blakus esošus dalībniekus.';
  @override
  String get diagramIssueLifeline =>
      'Dalībnieks tiek izveidots vai iznīcināts norises gaitā (create vai '
      'destroy).';
  @override
  String get diagramIssueMetadata =>
      'Tajā ir pieejamības teksts, ko vizuālais redaktors neglabā.';
  @override
  String get diagramIssueEdge =>
      'Bulta ir uzrakstīta stilā, ko vizuālais redaktors nepiedāvā.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Kaut kas ir definēts divreiz, divos dažādos veidos.';
  @override
  String get diagramIssueMessageArrow =>
      'Ziņojumā izmantota bulta, ko vizuālais redaktors nepiedāvā.';
  @override
  String get diagramIssueNotePlacement =>
      'Piezīme novietota pie dalībniekiem tādā veidā, ko vizuālais redaktors '
      'nepiedāvā.';
  @override
  String get diagramIssueIdentifier =>
      'Identifikatoru nevar saglabāt tādu, kāds tas ir.';
  @override
  String get diagramIssueValue => 'Sektora vērtība nav lielāka par nulli.';
  @override
  String get diagramIssueUnknownStatement =>
      'Vizuālais redaktors šo komandu nepazīst.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid nevar nolasīt šo rindu.';
  @override
  String get diagramIssueWrongKind => 'Šāda veida diagrammai nav veidlapas.';
  @override
  String get diagramIssueNotEquivalent =>
      'Vizuālais redaktors nevarēja ierakstīt šo diagrammu atpakaļ tieši tādu, '
      'kāda tā ir uzzīmēta.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Nepieciešams kursors sektoru diagrammā, blokshēmā vai secības diagrammā';
  @override
  String get commandNeedReadsAloud =>
      'Nepieciešama ierīce, kas var lasīt skaļi';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      '$page. lapa no $pages · $percent%';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      '$first.–$last. lapa no $pages · $percent%';
  @override
  String get comicLookTitle => 'Komiksu izskats';
  @override
  String get comicMoreTooltip => 'Vairāk šim komiksam';
  @override
  String get comicProgressHint =>
      'Pieskarieties vai velciet, lai pārietu uz lapu';
  @override
  String get comicAppliesTo => 'Attiecas uz';
  @override
  String get comicScopeThis => 'Šo komiksu';
  @override
  String get comicScopeLibrary => 'Visiem šīs bibliotēkas komiksiem';
  @override
  String get comicScopeDevice => 'Visiem no ārpuses atvērtajiem komiksiem';
  @override
  String comicScopeThisHint(String name) =>
      '$name: šīs izvēles attiecas tikai uz šo komiksu.';
  @override
  String get comicScopeLibraryHint =>
      'Katra šīs bibliotēkas komiksa sākuma punkts.';
  @override
  String get comicScopeDeviceHint =>
      'Katra ārpus bibliotēkas atvērta komiksa sākuma punkts šajā ierīcē.';
  @override
  String get comicModeTitle => 'Lasīšana';
  @override
  String get comicModePages => 'Viena lappuse vienlaikus';
  @override
  String get comicModeStream => 'Nepārtraukta plūsma';
  @override
  String get comicWidthTitle => 'Lappušu platums';
  @override
  String get comicWidthAutomatic => 'Automātisks';
  @override
  String get comicWidthCustom => 'Pielāgots';
  @override
  String get comicWidthWindow => 'Viss logs';
  @override
  String get comicWidthHint => 'Šaurākā ekrānā lappuses to aizpilda.';
  @override
  String get comicAxisTitle => 'Lappuses šķir';
  @override
  String get comicAxisHorizontal => 'Horizontāli';
  @override
  String get comicAxisVertical => 'Vertikāli';
  @override
  String get comicDirectionTitle => 'Virziens';
  @override
  String get comicDirectionLtr => 'No kreisās uz labo';
  @override
  String get comicDirectionRtl => 'No labās uz kreiso';
  @override
  String get comicSpreadsTitle => 'Divu lappušu izvērsumi';
  @override
  String get comicSpreadsNever => 'Nekad';
  @override
  String get comicSpreadsWide => 'Platā ekrānā';
  @override
  String get comicSpreadsAlways => 'Vienmēr';
  @override
  String get comicCoverAloneTitle => 'Vāks atsevišķi';
  @override
  String get comicCoverAloneHint =>
      'Pārbīda pārus par vienu lappusi, ja dubultlappuses nesakrīt.';
  @override
  String get comicRecognisedManga => 'Atpazīts kā manga pēc ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Atpazīts kā webtoon';
  @override
  String get comicRecognisedStrips => 'Tā lappuses ir garas sloksnes';
  @override
  String get comicUseLibraryLook => 'Izmantot bibliotēkas izskatu';
  @override
  String get comicUseDeviceLook =>
      'Izmantot no ārpuses atvērto komiksu izskatu';
  @override
  String get comicLookSubtitle => 'Lappuses vai plūsma, virziens, motīvs';
  @override
  String comicPageLabel(int page) => '$page. lappuse';
  @override
  String get comicCopyAreaLink => 'Kopēt saiti uz šo apgabalu';
  @override
  String get annotationPictureHint =>
      'Attēls nonāk piezīmē, saglabāts pielikumu '
      'katalogā, ar saiti atpakaļ uz šejieni.';
  @override
  String get annotationPictureFailed =>
      'Šai anotācijai neizdevās izveidot attēlu.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Katalogi';
  @override
  String get shelfYourLibrary => 'jūsu bibliotēka';
  @override
  String get featureOffCatalogs => 'Izslēgts: tikai pašas bibliotēkas grāmatas';
  @override
  String get shelfAddCatalog => 'Pievienot katalogu';
  @override
  String get shelfNoCatalogs =>
      'Katalogu vēl nav. Pievienojiet vienu, lai pārlūkotu tā grāmatas.';
  @override
  String get catalogEdit => 'Rediģēt';
  @override
  String get catalogEditTitle => 'Katalogu rediģēšana';
  @override
  String get catalogRemove => 'Noņemt';
  @override
  String catalogRemoveTitle(String name) => 'Vai noņemt “$name”?';
  @override
  String get catalogRemoveBody =>
      'Katalogs tiks noņemts no bibliotēkas visās ierīcēs, bet tā parole — no '
      'šīs. Jau lejupielādētās grāmatas paliek.';
  @override
  String get catalogAddressLabel => 'Kataloga adrese';
  @override
  String get catalogName => 'Nosaukums';
  @override
  String get catalogPasswordNote =>
      'Parole paliek šajā ierīcē, sistēmas drošajā krātuvē. Kataloga '
      'nosaukums, adrese un lietotājs ceļo kopā ar bibliotēku: citas ierīces '
      'prasa tikai paroli.';
  @override
  String get catalogTry => 'Pārbaudīt';
  @override
  String get catalogAdd => 'Pievienot';
  @override
  String get catalogPlainWarning =>
      'Adrese ir http://: parole un grāmatas tiek sūtītas nešifrētas. Mājas '
      'tīklā vai VPN tas ir pieņemami.';
  @override
  String catalogFound(String title) => 'OPDS katalogs “$title”.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS katalogs “$title”. Tas prasa lietotāju un paroli.';
  @override
  String get catalogNeedsCredentials => 'Katalogs prasa lietotāju un paroli.';
  @override
  String get catalogCredentialsRefused =>
      'Katalogs nepieņēma šo lietotāju un paroli.';
  @override
  String get catalogNotOpds => 'Šī adrese atbild, taču ne ar OPDS katalogu.';
  @override
  String get catalogNotFound => 'Šajā adresē nekā nav.';
  @override
  String get catalogUnreachable => 'Katalogam neizdevās pieslēgties.';
  @override
  String get catalogAddressEmpty => 'Ievadiet kataloga adresi.';
  @override
  String get catalogAddressScheme => 'Adresei jāsākas ar http:// vai https://.';
  @override
  String get catalogAddressCredentials =>
      'Neievadiet lietotāju un paroli adresē: tiem ir savi lauki.';
  @override
  String get catalogAddressInvalid => 'Šī nav tīmekļa adrese.';
  @override
  String catalogPasswordTitle(String name) => '“$name” parole';
  @override
  String catalogPasswordPrompt(String user) =>
      'Šajā ierīcē vēl nav $user paroles. Tā paliks šeit, sistēmas drošajā '
      'krātuvē.';
  @override
  String get catalogEnterPassword => 'Ievadīt paroli';
  @override
  String get catalogBack => 'Atpakaļ';
  @override
  String get catalogSearchHint => 'Meklēt katalogā';
  @override
  String get catalogEmpty => 'Šeit nekā nav.';
  @override
  String get catalogMoreFailed => 'Nākamo lapu neizdevās ielādēt.';
  @override
  String get catalogStateDrm => 'Aizsargāts ar DRM: Niman to nevar atvērt';
  @override
  String get catalogStateNoFormat => 'Nav formāta, ko Niman var atvērt';
  @override
  String catalogDownloading(String percent) => 'Lejupielāde $percent%';
  @override
  String get catalogDownloadingUnknown => 'Lejupielāde…';
  @override
  String get catalogFormats => 'Formāts';
  @override
  String get catalogFormatNoOpen => 'Niman to neatver';
  @override
  String catalogFromCatalog(String name) => 'No kataloga $name';
  @override
  String get catalogDownloadIntoLibrary => 'Lejupielādēt bibliotēkā';
  @override
  String get tabShelf => 'Grāmatas';
  @override
  String get shelfInLibrary => 'Bibliotēkā';
  @override
  String shelfFromCatalog(String name) => 'no $name';
  @override
  String get shelfFromACatalog => 'no kataloga';
  @override
  String get shelfReading => 'Lasāmās';
  @override
  String get shelfAll => 'Visas';
  @override
  String get shelfFound => 'Atrastās';
  @override
  String get shelfUnread => 'Nelasītās';
  @override
  String get shelfRead => 'Izlasītās';
  @override
  String get shelfComics => 'Komiksi';
  @override
  String get shelfKind => 'Formāts';
  @override
  String get shelfState => 'Lasīšanas stāvoklis';
  @override
  String get shelfRating => 'Vērtējums';
  @override
  String get shelfRatingAny => 'Jebkurš vērtējums';
  @override
  String get shelfRated => 'Novērtētās';
  @override
  String get shelfUnrated => 'Bez vērtējuma';
  @override
  String shelfStarsAtLeast(int stars) => '$stars zvaigznes vai vairāk';
  @override
  String shelfStars(int stars) => '$stars no 5 zvaigznēm';

  @override
  String shelfChapters(int count) => '$count nod.';
  @override
  String get shelfWithReview => 'Ar recenziju';
  @override
  String get shelfWithHighlights => 'Ar izcēlumiem';
  @override
  String get shelfOrigin => 'Izcelsme';
  @override
  String get shelfOriginAny => 'Jebkāda izcelsme';
  @override
  String get shelfInFolderOnly => 'Tikai mapē';
  @override
  String get shelfAuthor => 'Autors';
  @override
  String get shelfAuthorAny => 'Jebkurš autors';
  @override
  String get shelfSeries => 'Sērija';
  @override
  String get shelfSeriesAny => 'Jebkura sērija';
  @override
  String get shelfFindName => 'Atrast vārdu';
  @override
  String get shelfYourRating => 'Jūsu vērtējums';
  @override
  String get shelfRatingHint =>
      'Pieskarieties izvēlētajai zvaigznei vēlreiz, lai to noņemtu';
  @override
  String get shelfReview => 'Atsauksme';
  @override
  String get shelfReviewHint => 'Ko jūs par to domājat?';
  @override
  String get shelfReviewWhere => 'Glabājas grāmatas anotāciju piezīmes sākumā';
  @override
  String shelfReadOn(String date) => 'Izlasīta $date';
  @override
  String get shelfMarkRead => 'Atzīmēt kā izlasītu';
  @override
  String get shelfMarkUnread => 'Atzīmēt kā neizlasītu';
  @override
  String get shelfReadAgain => 'Lasīt vēlreiz no sākuma';
  @override
  String get shelfBookDetails => 'Par grāmatu';
  @override
  String get shelfVerdictFailed => 'Grāmatas piezīmi neizdevās ierakstīt';
  @override
  String get shelfSaveCopy => 'Saglabāt kopiju…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Neizdevās $failed no $total grāmatām';
  @override
  String get shelfTrashOff =>
      'Konteiners ir izslēgts: šeit izdzēstu grāmatu nevarētu atgūt';
  @override
  String get shelfOpenPlace => 'Atvērt vietu';
  @override
  String get shelfSearch => 'Meklēt grāmatās';
  @override
  String get shelfSearchHint => 'Nosaukums vai autors';
  @override
  String get shelfSort => 'Kārtot pēc';
  @override
  String get shelfSortLastRead => 'Pēdējā lasīšana';
  @override
  String get shelfSortUnread => 'Vispirms nelasītās';
  @override
  String get shelfSortTitle => 'Nosaukums';
  @override
  String get shelfSortAdded => 'Pievienošanas datums';
  @override
  String get shelfSortChapters => 'Nodaļas';
  @override
  String get shelfFilters => 'Filtri';
  @override
  String get shelfClearFilters => 'Notīrīt filtrus';
  @override
  String get shelfNoBooks =>
      'Grāmatu vēl nav. Šeit parādās bibliotēkas EPUB, PDF un komiksi.';
  @override
  String get shelfNoMatch => 'Neviena grāmata neatbilst šiem filtriem.';
  @override
  String get shelfLoadFailed => 'Grāmatas neizdevās nolasīt.';
  @override
  String get catalogStorageFull => 'Ierīcē vairs nav vietas.';
  @override
  String get catalogStorageFailed => 'Bibliotēkas mapē rakstīt nevar.';
  @override
  String get catalogDownloadNotBook => 'Katalogs neatsūtīja grāmatu.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '“$title” netika lejupielādēta. $reason';
  @override
  String get booksFolderDefault => 'Grāmatas';
  @override
  String get unknownAuthorFolder => 'Nezināms autors';
  @override
  String get catalogDownloadFolderTitle => 'Lejupielāžu mape';
  @override
  String get catalogDownloadFolderHint =>
      'Grāmatas nonāk šeit, katram autoram sava mape.';
  @override
  String get catalogReadOnline => 'Lasīt tiešsaistē';
  @override
  String get catalogPageNotPicture => 'Katalogs neatsūtīja attēlu.';
  @override
  String get catalogPagesNotListed =>
      'Katalogs neatsūtīja šī komiksa lappušu sarakstu.';
  @override
  String get catalogPublicTitle => 'Publiskie katalogi';
  @override
  String get catalogPublicAdded => 'Pievienots';
  @override
  String get catalogPublicGutenberg =>
      'Bezmaksas grāmatas publiskajā īpašumā daudzās valodās';
  @override
  String get catalogPublicTextos =>
      'Bezmaksas literatūras klasika spāņu valodā';
  @override
  String get catalogPublicWolneLektury =>
      'Bezmaksas poļu literatūra un skolas lasāmviela';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Formāts';
  @override
  String get convertHow => 'Kā';
  @override
  String get convertWhere => 'Kur';
  @override
  String get convertHowBooks => 'Kā, grāmatām';
  @override
  String get convertHowFile => 'Viens fails katrai piezīmei';
  @override
  String get convertHowFileDetail => 'Apakšmapes paliek tādas, kādas ir';
  @override
  String get convertHowBook => 'Viena grāmata';
  @override
  String get convertHowBookDetail => 'Katra piezīme ir nodaļa';
  @override
  String get convertHowZip => 'Viss vienā zip failā';
  @override
  String get convertHowZipDetail => 'Viens fails nosūtīšanai';
  @override
  String get convertHowOnePdf => 'Viens PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Katra piezīme jaunā lapā, vispirms saturs';
  @override
  String get convertReasonPdfTooLarge =>
      'Piezīmes ir pārāk lielas vienam PDF. Izveidojiet zip.';
  @override
  String get convertPerChapterBooks => 'Mape katrai grāmatai';
  @override
  String get convertWhereOutsideFiles => 'Jaunā mapē, jūsu izvēlētā vietā';
  @override
  String get convertWhereOutsideMixed =>
      'Tikai piezīmju faili; grāmatas un tīmekļa lapas kļūst par bibliotēkas '
      'piezīmēm';
  @override
  String convertWhereLibraryAt(String folder) =>
      'Mapē $folder · pieskarieties, lai mainītu';
  @override
  String get convertWhereBeside => 'Blakus oriģināliem';
  @override
  String get convertWhereBesideDetail => 'Katrs rezultāts blakus savam failam';
  @override
  String convertLeftOut(String names) => 'Nav ko pārvērst, izlaists: $names';
  @override
  String convertKindNotes(int n) => 'Piezīmes: $n';
  @override
  String convertKindBooks(int n) => 'Grāmatas: $n';
  @override
  String convertKindPages(int n) => 'Tīmekļa lapas: $n';
  @override
  String get convertOriginalsStay => 'Oriģināli paliek savā vietā.';
  @override
  String get convertCounting => 'Notiek piezīmju skaitīšana…';
  @override
  String get convertNoNotes => 'Šeit nav piezīmju, ko pārvērst.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Failu neizdevās nolasīt.';
  @override
  String get convertReasonPrint => 'Lapu neizdevās izdrukāt.';
  @override
  String get convertReasonOther => 'Ar šo failu kaut kas nogāja greizi.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Apturēt';
  @override
  String get convertStopping => 'Notiek apturēšana…';
  @override
  String get convertPaused => 'Apturēts, kamēr lietotne ir fonā';
  @override
  String get convertPreparing => 'Notiek sagatavošana…';
  @override
  String get convertBusy => 'Jau tiek veikta cita pārvēršana.';
  @override
  String get convertReportDone => 'Pārvēršana pabeigta';
  @override
  String get convertReportProblems => 'Daži faili netika pārvērsti';
  @override
  String get convertReportStopped => 'Pārvēršana apturēta';
  @override
  String get convertReportNone => 'Nekas netika pārvērsts';
  @override
  String convertReportConverted(int n) => 'Pārvērsti: $n';
  @override
  String convertReportIn(String place) => 'Mapē $place';
  @override
  String convertReportFailed(int n) => 'Nav pārvērsti: $n';
  @override
  String convertReportNotReached(int n) => 'Nesasniegti: $n';
  @override
  String get convertReportDiskFull =>
      'Disks ir pilns, tāpēc pārējais netika pārvērsts.';
  @override
  String get convertReportNoEngine =>
      'PDF drukāšanas rīka vairs nav, tāpēc pārējais netika pārvērsts.';
  @override
  String get convertClose => 'Aizvērt';
  @override
  String get convertNeedsLibrary =>
      'Lai pārvērstu failus, atveriet bibliotēku.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Pārvēršana neizdevās: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Pārvērst…';
  @override
  String get convertLibraryCommand => 'Pārvērst bibliotēku…';
  @override
  String get convertBookCommand => 'Pārvērst grāmatu…';
  @override
  String get convertPageCommand => 'Pārvērst tīmekļa lapu…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Pielikumi';
  @override
  String get attachmentsManage => 'Pārvaldīt pielikumus';
  @override
  String get attachmentsManageSubtitle =>
      'Visi bibliotēkas faili ar izmēru un piezīmēm, kurās tie izmantoti';
  @override
  String attachmentsSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count fails, $size'
      : '$count faili, $size';
  @override
  String get attachmentsNone => 'Pielikumu vēl nav';
  @override
  String get attachmentsImages => 'Attēli';
  @override
  String get attachmentsAudio => 'Audio';
  @override
  String get attachmentsDocuments => 'Dokumenti';
  @override
  String get attachmentsOther => 'Citi';
  @override
  String get attachmentsUnused => 'Neizmantotie';
  @override
  String get attachmentsDuplicates => 'Dublikāti';
  @override
  String attachmentUsedIn(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? 'Izmantots $notes piezīmē'
      : 'Izmantots $notes piezīmēs';
  @override
  String attachmentNotes(int notes) => notes % 10 == 1 && notes % 100 != 11
      ? '$notes piezīme'
      : '$notes piezīmes';
  @override
  String get attachmentNotUsed => 'Nav izmantots';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? '$count neizmantots fails, $size'
      : '$count neizmantoti faili, $size';
  @override
  String get attachmentsUnusedNone => 'Visi faili tiek izmantoti';
  @override
  String get attachmentsUnusedWait =>
      'Bibliotēka vēl tiek lasīta. Neizmantotie faili parādīsies, kad tas '
      'būs pabeigts.';
  @override
  String get attachmentsUnusedBooks =>
      'Grāmatas, PDF un komiksi šeit nekad netiek rādīti.';
  @override
  String get attachmentNoUse => 'Lietojums nav atrasts';
  @override
  String get attachmentsCheckFirst => 'Vispirms pārbaudiet';
  @override
  String get attachmentsCheckFirstHint =>
      'Neviena saite uz šejieni neved, bet nosaukums ir kādas piezīmes '
      'tekstā.';
  @override
  String attachmentNamedIn(String note) => 'Minēts piezīmē $note';
  @override
  String get attachmentNamedInTrash => 'Minēts piezīmē konteinerā';
  @override
  String attachmentsTrashed(int count) => 'Pārvietoti konteinerā: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) =>
      count % 10 == 1 && count % 100 != 11
      ? 'Neatgriezeniski dzēst $count failu ($size)?'
      : 'Neatgriezeniski dzēst $count failus ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Konteiners šajā bibliotēkā ir izslēgts, tāpēc failus nevarēs atgūt. '
      'Vecākas piezīmju versijas netiek pārbaudītas: kāda tos vēl var '
      'pieminēt.';
  @override
  String attachmentsKept(int count) => 'Paturēti, jo tiek izmantoti: $count';
  @override
  String get attachmentsNotSaved =>
      'Atvērtu piezīmi neizdevās saglabāt, tāpēc nekas netika pārvietots.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) =>
      groups % 10 == 1 && groups % 100 != 11
      ? '$groups grupa, var atbrīvot $size'
      : '$groups grupas, var atbrīvot $size';
  @override
  String get attachmentsDuplicatesHint =>
      'Vienāda izmēra faili tiek nolasīti un salīdzināti.';
  @override
  String get attachmentsDuplicatesFind => 'Meklēt dublikātus';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Failu lasīšana: $done no $total';
  @override
  String get attachmentsDuplicatesNone => 'Neviens fails neatkārtojas';
  @override
  String attachmentIdentical(int count, String size) =>
      'Vienādi faili: $count, katrs $size';
  @override
  String get attachmentKeepOne => 'Paturēt vienu';
  @override
  String get attachmentsKeepOneHint =>
      'Piezīmes, kurās izmantotas citas kopijas, norādīs uz paturēto, un '
      'kopijas nonāks konteinerā.';
  @override
  String get attachmentsStayTitle => 'Dažas kopijas paliek';
  @override
  String get attachmentUsedElsewhere => 'Izmantots ārpus piezīmēm';
  @override
  String get attachmentNameUnsure => 'Šo nosaukumu nevar meklēt';
  @override
  String get attachmentsUnusedUnread =>
      'Ne visus failus izdevās nolasīt, tāpēc nevar pateikt, kuri ir '
      'neizmantoti. Nekas netika pārvietots.';
  @override
  String attachmentFrees(String size) => 'Atbrīvo $size';
  @override
  String get attachmentStayLink => 'Saiti uz failu neizdevās mainīt';
  @override
  String get attachmentStayNamed => 'Nosaukums vēl ir kādā tekstā';
  @override
  String get attachmentStayChanged => 'Tas vairs nav tas pats fails';
  @override
  String get attachmentStayFile => 'Failu neizdevās pārvietot';
  @override
  String attachmentsUndoLeft(int count) => 'Neizdevās atjaunot: $count';
  @override
  String attachmentsUnread(int count) => 'Nevarēja nolasīt: $count';

  @override
  String get renameRulesTitle => 'Pārdēvēt ar kārtulām';

  @override
  String get renameRulesHint => 'Kārtulas tiek lietotas no augšas uz leju.';

  @override
  String get renameRulesRecipe => 'Recepte';

  @override
  String get renameRulesRecipeDateFirst => 'Datums sākumā';

  @override
  String get renameRulesRecipeNumbered => 'Numurēti pēc kārtas';

  @override
  String get renameRulesRecipeAuthorFirst => 'Autors sākumā';

  @override
  String get renameRulesRecipeNone => 'Bez kārtulām';

  @override
  String get renameRulesRecipeSave => 'Saglabāt kā recepti';

  @override
  String get renameRulesRecipeDelete => 'Dzēst recepti';

  @override
  String get renameRulesRuleClean => 'Iztīrīt';

  @override
  String get renameRulesRuleDate => 'Datums';

  @override
  String get renameRulesRuleCase => 'Lielie burti';

  @override
  String get renameRulesRuleNumber => 'Numurēšana';

  @override
  String get renameRulesCleanUnderscores => 'Pasvītras par atstarpēm';

  @override
  String get renameRulesCleanSpaces => 'Liekās atstarpes';

  @override
  String get renameRulesCleanCopies => 'Kopiju “(1)”';

  @override
  String get renameRulesCleanAccents => 'Diakritiskās zīmes';

  @override
  String get renameRulesDateFormat => 'Rakstīt šādi';

  @override
  String get renameRulesDateNone => 'Izņemt';

  @override
  String get renameRulesPlace => 'Kur';

  @override
  String get renameRulesPlaceStart => 'Sākumā';

  @override
  String get renameRulesPlaceEnd => 'Beigās';

  @override
  String get renameRulesPlaceStay => 'Kur tas ir';

  @override
  String get renameRulesCaseSentence => 'Pirmais burts lielais';

  @override
  String get renameRulesCaseTitle => 'Katrs Vārds Ar Lielo';

  @override
  String get renameRulesCaseLower => 'viss ar mazajiem';

  @override
  String get renameRulesCaseUpper => 'VISS AR LIELAJIEM';

  @override
  String get renameRulesFindBroken => 'Izteiksme nav pilnīga: kārtula gaida.';

  @override
  String get renameRulesTooSlow =>
      'Izteiksme prasa pārāk ilgu laiku: mainiet to.';

  @override
  String get renameRulesNumberFrom => 'Sākt no';

  @override
  String get renameRulesNumberDigits => 'Cipari';

  @override
  String get renameRulesTwins => 'Ja diviem failiem būtu vienāds nosaukums';

  @override
  String get renameRulesTwinsNumber => 'Pievienot 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Atstāt veco nosaukumu';

  @override
  String get renameRulesTwinNumbered => 'Nosaukums aizņemts: numurēts';

  @override
  String get renameRulesTwinLeft => 'Nosaukums aizņemts: nemainīts';

  @override
  String renameRulesLinksFollow(int count) => 'Saites, kas sekos: $count';

  @override
  String get renameRulesNothing => 'Neviens nosaukums nemainās';

  @override
  String renameRulesDone(int count) => 'Pārdēvēti: $count';

  @override
  String get renameRulesUndoAll => 'Atsaukt visu';

  @override
  String get renameRulesUndone => 'Nosaukumi atkal ir kā iepriekš.';

  @override
  String get renameRulesRules => 'Kārtulas';

  @override
  String get renameRulesExample => 'Pēc parauga';

  @override
  String get renameRulesExampleHint =>
      'Uzrakstiet vienu nosaukumu, kā vēlaties: Niman atradīs kārtulas, '
      'kas to dod.';

  @override
  String get renameRulesExampleAnother => 'Vēl viens paraugs';

  @override
  String get renameRulesExampleFound => 'Atrastās kārtulas';

  @override
  String get renameRulesExampleNone =>
      'Neviena kārtula nedod šo nosaukumu: tas ir tikai šim failam.';

  @override
  String get renameRulesExampleEdit => 'Rediģēt kārtulas';

  @override
  String get renameRulesEmpty =>
      'Nav kārtulu: izvēlieties recepti vai pievienojiet kārtulu.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman serveris';
  @override
  String get srvPreview =>
      'Niman serveris ir jauns: tas darbojas, bet vēl tiek izmēģināts. Jūsu '
      'faili kā vienmēr paliek katrā ierīcē; glabājiet to rezerves kopiju.';
  @override
  String get srvAddress => 'Adrese vai saite';
  @override
  String get srvAddressAbout =>
      'Jūsu paša servera adrese vai saņemta saite: ielūgums vai saite, kas '
      'izveidota citā jūsu ierīcē.';
  @override
  String get srvContinue => 'Turpināt';
  @override
  String get srvSetupAbout =>
      'Šis serveris ir jauns. Startējot tas parādīja iestatīšanas kodu: kas '
      'to ievada, kļūst par servera īpašnieku.';
  @override
  String get srvSetupCode => 'Iestatīšanas kods';
  @override
  String get srvYourName => 'Jūsu vārds, kā to redz citi';
  @override
  String get srvRecoverAbout =>
      'Šis serveris jau tiek lietots. Lai iekļūtu ar šo ierīci, izveidojiet '
      'saiti citā savā ierīcē (Sinhronizācija, “Jūsu ierīces”, “Pievienot '
      'ierīci”) vai ievadiet šeit savu atkopšanas kodu.';
  @override
  String srvInvited(String from, String title) =>
      '$from kopīgo ar jums “$title”';
  @override
  String get srvJoinMerges =>
      'Šīs bibliotēkas un servera saturs kļūst par vienu. Nekas netiek '
      'dzēsts: ja fails atšķiras, izvēlaties jūs.';
  @override
  String get srvChooseLibrary => 'Kura bibliotēka';
  @override
  String get srvNewLibrary => 'Šī bibliotēka, serverī jauna';
  @override
  String srvCopiedLibrary(String path) =>
      'Bibliotēkas kopija, kāda tā bija: $path';
  @override
  String get srvRecoveryTitle => 'Atkopšanas kods';
  @override
  String get srvRecoveryBody =>
      'Jūsu piezīmes ir šifrētas, un serveris nevar tās atvērt. Ja '
      'pazaudēsiet visas ierīces, šis kods ir vienīgais ceļš atpakaļ. '
      'Uzrakstiet to uz papīra; kam tas ir, var izlasīt visu.';
  @override
  String get srvRecoveryKept => 'Kods ir pierakstīts';
  @override
  String get srvRecoveryAbout =>
      'Vienīgais ceļš atpakaļ, ja pazaudējat visas ierīces';
  @override
  String get srvRecoveryMissing =>
      'Vēl nav pierakstīts: bez tā, pazaudējot ierīces, pazūd arī viss, kas '
      'ir serverī';
  @override
  String get srvLinkQr => 'Saite kā QR kods';
  @override
  String get srvRoleOwner => 'Īpašnieks';
  @override
  String get srvRoleOwnerAbout => 'Lasa, raksta un izlemj, kurš vēl piedalās';
  @override
  String get srvRoleEditor => 'Var rakstīt';
  @override
  String get srvRoleEditorAbout => 'Lasa un maina visu';
  @override
  String get srvRoleReader => 'Var lasīt';
  @override
  String get srvRoleReaderAbout => 'Lasa un neko nevar mainīt';
  @override
  String get srvPeople => 'Cilvēki';
  @override
  String srvYou(String name) => '$name (jūs)';
  @override
  String get srvThroughLibrary => 'no bibliotēkas';
  @override
  String get srvInvite => 'Uzaicināt kādu';
  @override
  String get srvInviteAbout => 'Saite vienam cilvēkam, derīga trīs dienas';
  @override
  String get srvInviteRole => 'Ko šis cilvēks drīkst?';
  @override
  String srvInviteTitle(String title) => 'Ielūgums uz “$title”';
  @override
  String get srvInviteBody =>
      'Nosūtiet šo saiti vienam cilvēkam: tā darbojas vienu reizi, trīs dienu '
      'laikā. To ielīmē programmā Niman: Sinhronizācija, Niman serveris.';
  @override
  String get srvChangeRole => 'Mainīt, ko šis cilvēks drīkst';
  @override
  String srvRemovePersonTitle(String name) => 'Noņemt $name?';
  @override
  String get srvRemovePersonBody =>
      'Turpmāk šis cilvēks nesaņem neko jaunu. Tas, kas jau ir viņa ierīcēs, '
      'tur arī paliek.';
  @override
  String get srvLeave => 'Pamest šo bibliotēku';
  @override
  String get srvLeaveAbout =>
      'Tā vairs netiek sinhronizēta ar šo ierīci. Jūsu faili šeit paliek.';
  @override
  String get srvDevices => 'Jūsu ierīces';
  @override
  String get srvDevicesAbout => 'Pievienojiet vēl vienu vai noņemiet pazaudēto';
  @override
  String get srvThisDevice => 'Šī ierīce';
  @override
  String get srvUnnamedDevice => 'Ierīce bez nosaukuma';
  @override
  String srvSeen(String when) => 'Pēdējoreiz šeit: $when';
  @override
  String get srvAddDevice => 'Pievienot ierīci';
  @override
  String get srvAddDeviceAbout => 'Saite citai jūsu ierīcei, derīga pusstundu';
  @override
  String get srvAddDeviceBody =>
      'Atveriet Niman otrā ierīcē, Sinhronizācija, Niman serveris, un '
      'ielīmējiet šo saiti vai pavērsiet pret to kameru. Tā dod piekļuvi '
      'visam, kas jums ir serverī: nesūtiet to nevienam.';
  @override
  String get srvRemoveDevice => 'Noņemt šo ierīci';
  @override
  String get srvRemoveDeviceBody =>
      'Tā vairs nevar sinhronizēties, un jūsu atslēgas tiek nomainītas. Jūs '
      'saņemat jaunu atkopšanas kodu: vecais vairs neder.';
  @override
  String get srvConnected => 'Savienots';
  @override
  String get srvNotConnected => 'Nav savienojuma';
  @override
  String get srvSharedFolder => 'Kopīgots katalogs';
  @override
  String get srvSharedNote => 'Kopīgota piezīme';
  @override
  String get srvShareAction => 'Kopīgot…';
  @override
  String get srvShare => 'Kopīgot';
  @override
  String srvShareTitle(String name) => 'Vai kopīgot “$name”?';
  @override
  String get srvShareFolderBody =>
      'Tas paliek savā vietā jūsu bibliotēkā ar visu, kas tajā ir. Pēc tam '
      'jūs aicināt cilvēkus, katru lasīt vai rakstīt.';
  @override
  String get srvShareNoteBody =>
      'Tā paliek savā vietā jūsu bibliotēkā, un tajā redzamie attēli iet '
      'līdzi. Pēc tam jūs aicināt cilvēkus, katru lasīt vai rakstīt.';
  @override
  String get srvUnshare => 'Pārtraukt kopīgošanu';
  @override
  String get srvUnshareAbout =>
      'Visi pārējie zaudē piekļuvi; tas, kas jau ir viņu ierīcēs, tur arī '
      'paliek. Jūsu bibliotēkā nekas nemainās.';
  @override
  String get srvPage => 'Servera lapa';
  @override
  String get srvPageAbout =>
      'Servera stāvoklis, statistika un iestatījumi pārlūkā';
  @override
  String get srvLiveTitle => 'Rakstīt kopā tiešraidē';
  @override
  String get srvLiveAbout =>
      'Kad piezīme ir atvērta divās vietās, katrs redz otra burtus un kursoru';
  @override
  String srvLiveWith(String names) => 'Tagad šeit: $names';
  @override
  String get srvReadOnly => 'Šo piezīmi varat lasīt, bet ne mainīt';
  @override
  String get srvPlainTitle => 'Lasāma kopija serverī';
  @override
  String get srvPlainAbout =>
      'Serveris raksta failus arī katalogā, lai tos varētu atvērt un dublēt. '
      'Kas pārvalda serveri, var tos lasīt.';
  @override
  String get srvPlainOff =>
      'Katalogs tiek dzēsts no servera, un bibliotēka saņem jaunu atslēgu.';
  @override
  String get srvVersions => 'Serverī';
  @override
  String get srvVersionsAbout => 'Versijas no visām ierīcēm';
  @override
  String get srvDeleted => 'Dzēsts serverī';
  @override
  String get srvDeletedAbout =>
      'No jebkuras ierīces dzēsti faili, ko var atgūt';
  @override
  String srvRestored(String path) => 'Atjaunots: $path';
  @override
  String get srvEraseBody =>
      'Fails un visas tā versijas tiek dzēstas no servera, un neviens nevar '
      'tās atgūt.';
  @override
  String get srvNothing => 'Šeit nekā nav';
  @override
  String get srvErrorOffline => 'Serveris neatbild.';
  @override
  String get srvErrorNoAccount =>
      'Serveris nepazīst šo ierīci vai vairs nepazīst.';
  @override
  String get srvErrorLinkGone =>
      'Šī saite jau ir izmantota vai ir pārāk veca. Palūdziet citu.';
  @override
  String get srvErrorWrongCode => 'Šis kods neder vai vairs neder.';
  @override
  String get srvErrorWrongRecovery => 'Šis nav šī servera atkopšanas kods.';
  @override
  String get srvErrorAlreadySetUp => 'Šim serverim jau ir īpašnieks.';
  @override
  String get srvErrorAlreadyIn => 'Jūs jau piedalāties.';
  @override
  String get srvErrorLastOwner =>
      'Jābūt vismaz vienam īpašniekam. Vispirms padariet par īpašnieku kādu '
      'citu.';
  @override
  String get srvErrorCreating =>
      'Šajā serverī bibliotēkas var pievienot tikai īpašnieks. Palūdziet '
      'ielūgumu.';
  @override
  String get srvErrorFull => 'Bibliotēkai serverī vairs nav vietas.';
  @override
  String get srvErrorSharedAlready =>
      'Kaut kas tajā jau tiek kopīgots. Vispirms pārtrauciet to kopīgot.';
  @override
  String get srvErrorRights => 'Šeit jūs to nedrīkstat.';
  @override
  String get srvErrorVersion =>
      'Lietotnes un servera versijas ir pārāk atšķirīgas. Atjauniniet vecāko.';
  @override
  String get srvErrorNotAServer => 'Šajā adresē nav Niman servera.';
  @override
  String srvErrorOther(String why) => 'Neizdevās: $why';
  @override
  String get sealTitle => 'Šifrēšana šajā ierīcē';
  @override
  String get sealAbout =>
      'Šīs bibliotēkas faili šajā ierīcē ir šifrēti, un tos atver tikai '
      'Niman, ar paroli.';
  @override
  String get sealAboutOthers =>
      'Citas programmas tos šeit vairs nevar atvērt, bet failu un katalogu '
      'nosaukumi joprojām ir lasāmi. Jūsu citas ierīces un serveris nemainās.';
  @override
  String get sealAboutForget =>
      'Bez paroles neviens vairs nevar atvērt šos failus. Pierakstiet to.';
  @override
  String get sealAboutLess =>
      'Logrīki nerāda neko no šīs bibliotēkas, un atgādinājumi nesaka, par ko '
      'tie ir.';
  @override
  String get sealAgain => 'Parole vēlreiz';
  @override
  String get sealDiffer => 'Paroles nav vienādas.';
  @override
  String get sealShort => 'Izmantojiet vismaz 8 rakstzīmes.';
  @override
  String get sealWrong => 'Tā nav pareizā parole.';
  @override
  String get sealKeep => 'Šajā ierīcē atvērt bez jautāšanas';
  @override
  String get sealKeepAbout =>
      'Atslēgu glabā sistēma. Kas var lietot šo ierīci, var atvērt bibliotēku.';
  @override
  String get sealStart => 'Šifrēt bibliotēku';
  @override
  String get sealWorking => 'Šifrē failus';
  @override
  String get sealOpening => 'Noņem šifrēšanu';
  @override
  String get sealWait =>
      'Atstājiet Niman atvērtu. Ja darbs tiek pārtraukts, nekas nepazūd: tas '
      'turpinās, kad bibliotēka tiek atvērta nākamreiz.';
  @override
  String sealProgress(String done, String all) => '$done no $all failiem';
  @override
  String get sealDone => 'Bibliotēka ir šifrēta.';
  @override
  String get sealUndone => 'Bibliotēka vairs nav šifrēta.';
  @override
  String sealLeft(String files) =>
      'Šos failus neizdevās mainīt, un tie ir tādi, kādi bija: $files';
  @override
  String sealAsk(String name) => '“$name” ir šifrēta';
  @override
  String get sealOthers => 'Citas bibliotēkas';
  @override
  String get sealLock => 'Slēgt tagad';
  @override
  String get sealLockAbout => 'Aizver bibliotēku un nākamreiz prasa paroli';
  @override
  String get sealChange => 'Mainīt paroli';
  @override
  String get sealNew => 'Jauna parole';
  @override
  String get sealChanged => 'Parole ir nomainīta.';
  @override
  String get sealStop => 'Noņemt šifrēšanu';
  @override
  String get sealStopAbout =>
      'Kas var lietot šo ierīci, atkal varēs lasīt failus.';
  @override
  String get sealReminder => 'Atgādinājums';
  @override
  String get sealReminderAbout => 'Atveriet Niman, lai to izlasītu.';
  @override
  String get sealCopied =>
      'Šī ir lasāma kopija: tas, ko tajā maināt, bibliotēkā neatgriežas.';
  @override
  String srvOutside(String files) =>
      'Tās piezīmes rāda failus, kuru tajā nav: $files. Tie, ar kuriem to '
      'kopīgojat, tos neredzētu.';
  @override
  String get srvBringIn => 'Pārvietot tos uz to un kopīgot';
  @override
  String get srvShareWithout => 'Kopīgot bez tiem';
  @override
  String srvMoveIn(String folder) =>
      '“$folder” ir kopīgota: visi, kas tajā ir, redzēs, ko tur pārvietojat.';
  @override
  String srvMoveOut(String folder) =>
      '“$folder” ir kopīgota: tas, ko no tās izņemat, pazūd tiem, ar kuriem '
      'to kopīgojat.';
  // End of the sync server.
}
