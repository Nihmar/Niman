// The Swedish strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class SwedishStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'januari',
    'februari',
    'mars',
    'april',
    'maj',
    'juni',
    'juli',
    'augusti',
    'september',
    'oktober',
    'november',
    'december',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jan',
    'feb',
    'mars',
    'apr',
    'maj',
    'jun',
    'jul',
    'aug',
    'sep',
    'okt',
    'nov',
    'dec',
  ];
  @override
  List<String> get weekdayNames => const [
    'måndag',
    'tisdag',
    'onsdag',
    'torsdag',
    'fredag',
    'lördag',
    'söndag',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'mån',
    'tis',
    'ons',
    'tors',
    'fre',
    'lör',
    'sön',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Papperskorgen';
  @override
  String get trashOpenTitle => 'Öppna papperskorgen';
  @override
  String get trashUseTitle => 'Använd papperskorgen';
  @override
  String get trashSubtitle => 'När detta är av tas allt bort permanent';
  @override
  String get trashAutoEmptyTitle => 'Töm papperskorgen automatiskt';
  @override
  String get trashAutoEmptySubtitle =>
      'Äldre raderingar försvinner för gott när biblioteket öppnas';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Aldrig'
      : days == 1
      ? '1 dag'
      : '$days dagar';
  @override
  String get debugLogsTitle => 'Felsökningsloggar';
  @override
  String get debugLogsSubtitle =>
      'Registrera appens händelser i en buffert i minnet';
  @override
  String get lineNumbersTitle => 'Radnummer';
  @override
  String get lineNumbersSubtitle =>
      'Visa radnumrerkolumnen i anteckningseditorn';
  @override
  String get readableLineLengthTitle => 'Läsbar radlängd';
  @override
  String get readableLineLengthSubtitle =>
      'Håll anteckningens text i en centrerad kolumn i stället för hela '
      'fönstrets bredd';
  @override
  String get noteColumnWidthTitle => 'Kolumnbredd';
  @override
  String get noteColumnWidthSubtitle =>
      'Hur bred anteckningens kolumn är; 100% är standard';
  @override
  String get keyboardOnOpenTitle => 'Tangentbord vid öppning';
  @override
  String get keyboardOnOpenSubtitle =>
      'Visar tangentbordet så snart en anteckning öppnas. När detta är av: '
      'vid första tryckningen.';
  @override
  String get editorKindSource => 'Markdown-källa';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle => 'Texten med sina tecken, som # och **';
  @override
  String get editorKindWysiwygSubtitle => 'Formaterad text, redigeras direkt';
  @override
  String get editorKindLastOn => 'Minst en redigerare måste vara på';
  @override
  String get settingsFolderToCreate => 'skapas';
  @override
  String get settingsFolderOnUse =>
      'En mapp som saknas skapas första gången den behövs.';
  @override
  String get settingsFolderIsFile => 'Det finns en fil med det namnet';
  @override
  String get settingsFolderUnreadable => 'Kan inte läsas';
  @override
  String get settingsSearchHint => 'Sök i inställningar';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 inställning hittades' : '$count inställningar hittades';
  @override
  String get settingsSearchNothing =>
      'Ingen inställning heter så. Prova ett kortare ord, eller öppna:';
  @override
  String get settingsSearchFeaturesHint => 'Allt du kan slå på';
  @override
  String get settingsWordsThemes =>
      'mörkt, ljust, mörkt tema, nattläge, färger';
  @override
  String get settingsWordsTextSize =>
      'stor text, liten text, zooma, förstora, större bokstäver';
  @override
  String get settingsWordsSpelling =>
      'stavning, rättstavning, stavfel, fel, röd understrykning';
  @override
  String get settingsWordsSync =>
      'säkerhetskopia, backup, moln, lösenord, konto, andra enheter';
  @override
  String get settingsWordsShortcuts =>
      'tangenter, tangentkombinationer, snabbtangenter';
  @override
  String get settingsWordsFolders => 'sökväg, plats, var filer sparas';
  @override
  String get settingsWordsClock => 'klocka, tid';
  @override
  String get settingsWordsTray => 'minimera, bakgrund, ikon, stängknapp';
  @override
  String get settingsWordsFeatures =>
      'förval, slå på, stänga av, dölja, förenkla';
  @override
  String get settingsWordsAbout =>
      'om, version, information, hjälp, rapportera ett problem';
  @override
  String get settingsWordsProperties => 'metadata, sidhuvud, fält';
  @override
  String get settingsWordsOcr => 'skanna, foto, text i bilder';
  @override
  String get settingsWordsTranscription =>
      'röst, diktering, tal till text, inspelning';
  @override
  String get settingsWordsTrash =>
      'återställa, raderade anteckningar, gamla versioner, ångra';
  @override
  String get settingsWordsReminders => 'aviseringar, notiser, larm';
  @override
  String get settingsWordsNavigation => 'nedre fältet, flikar, meny, startsida';
  @override
  String get settingsWordsStudy =>
      'minneskort, spridd repetition, kortlekar, repetera';
  @override
  String get settingsWordsIndex =>
      'reparera, saknade anteckningar, sökningen hittar inget';
  @override
  String get settingsWordsDictionaries =>
      'betydelse, definition, slå upp, ordförråd';
  @override
  String get settingsToggleOn => 'På';
  @override
  String get settingsToggleOff => 'Av';
  @override
  String settingTurnOnFirst(String setting) => 'Slå på ”$setting” först';
  @override
  String get switchToWysiwygTooltip => 'Byt till WYSIWYG-editorn';
  @override
  String get switchToSourceTooltip => 'Byt till Markdown-källan';
  @override
  String get switchToSourceLabel => 'Källa';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Utseende och läsning';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Editorns utseende';
  @override
  String get settingsEditorTidy => 'Uppstädning av Markdown';
  @override
  String get settingsSectionReminders => 'Påminnelser';
  @override
  String get keyboardShortcutsTitle => 'Tangentbordsgenvägar';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Bibliotek $name';
  @override
  String get settingsGroupLibraryHint => 'gäller bara för det här biblioteket';
  @override
  String get settingsGroupAppHint => 'gäller för alla bibliotek';
  @override
  String get settingsAreaGeneral => 'Allmänt';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Språk, meddelandefält, uppdateringar' : 'Språk, uppdateringar';
  @override
  String get settingsAreaHelp => 'Hjälp och info';
  @override
  String get settingsHelpHint =>
      'Kommandon, Markdown-fusklapp, ändringslogg, diagnostik';
  @override
  String get settingsAppearanceHint => 'Text, böcker, serier';
  @override
  String get settingsSectionDiagnostics => 'Diagnostik';
  @override
  String get settingsAreaJournal => 'Dagbok och kalender';
  @override
  String get settingsJournalHint =>
      'Dagboksanteckningar, händelser, påminnelser';
  @override
  String get settingsAreaIndex => 'Index och sökning';
  @override
  String get settingsIndexHint => 'PDF-filer och böcker, reparation av indexet';
  @override
  String get settingsSectionSearchMisses =>
      'Om sökningen inte hittar en anteckning';
  @override
  String get reindexSubtitle =>
      'Läser anteckningarna från disken igen. Prova det här först.';
  @override
  String get rebuildIndexSubtitle =>
      'Börjar om från noll. Anteckningarna rörs inte.';
  @override
  String get settingsAreaTransfer => 'Importera, konvertera, exportera';
  @override
  String get settingsSectionImport => 'Importera';
  @override
  String get settingsSectionConvert => 'Konvertera';
  @override
  String get settingsSectionCalendars => 'Kalendrar';
  @override
  String get settingsScopeDevice => 'bara på den här enheten';
  @override
  String get settingsScopeLibrary => 'för det här biblioteket, på alla enheter';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Mappar och sökvägar';
  @override
  String get settingsAreaTrashHistory => 'Papperskorgen och kronologi';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Kräver ett anslutet fysiskt tangentbord';
  @override
  String get settingsSectionUpdates => 'Uppdateringar';
  @override
  String get autoUpdateTitle => 'Automatiska uppdateringar';
  @override
  String get autoUpdateSubtitle =>
      'Kontrollera GitHub Releases vid start och var 6:e timme';
  @override
  String get checkForUpdatesTitle => 'Sök efter uppdateringar';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version finns tillgänglig';
  @override
  String get updateUpToDate => 'Niman är uppdaterad';
  @override
  String get updateNoneFound => 'Ingen ny version har hittats än';
  @override
  String get updateCheckFailed => 'Det gick inte att söka efter uppdateringar';
  @override
  String get updateInstallerStarted => 'Installationsprogrammet har startats';
  @override
  String updateDownloading(Object percent) => 'Hämtar … $percent %';
  @override
  String get updateLater => 'Senare';
  @override
  String get updateInstallPermissionTitle =>
      'Tillåt installation av uppdateringen';
  @override
  String get updateInstallPermissionBody =>
      'Android frågar en gång innan Niman kan installera sina egna '
      'uppdateringar. Slå på ”Tillåt från den här källan” för Niman och kom '
      'tillbaka: installationen fortsätter.';
  @override
  String get updateOpenSettings => 'Öppna inställningar';
  @override
  String get updateInstallerFailed => 'Installationsprogrammet öppnades inte';
  @override
  String get updateInstallPermissionMissing =>
      'Uppdateringen kan inte installeras förrän Niman får installera '
      'appar. Den nedladdade filen sparas: Ladda ned installerar den '
      'utan att hämta den igen.';
  @override
  String get updateReleasePage => 'Versionssida';
  @override
  String get updateTestingBuild =>
      'Testversioner uppdaterar inte sig själva: installera nästa för hand.';
  @override
  String get updateFromAppStore => 'App Store håller Niman uppdaterat.';
  @override
  String get updateFromReleasePage =>
      'På en dator uppdaterar Niman inte sig själv: ladda ner den nya '
      'versionen från GitHub och installera den som du installerade den '
      'här.';
  @override
  String get settingsSpellCheckTitle => 'Stavkontroll';
  @override
  String get settingsSpellCheckSubtitle =>
      'Understryka felstavningar medan du skriver.';
  @override
  String get spellCheckDictionaryTitle => 'Ordbok';
  @override
  String get spellCheckDictionarySystem => 'Systemstandard';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Välj ordböcker';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Välj alla språk som biblioteket är skrivet på. Ett ord går igenom '
      'när någon vald ordbok känner till det; utan val avgör '
      'systemspråket.';
  @override
  String get spellCheckNoDictionaries =>
      'Inga ordböcker hittades på det här systemet.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Stavkontroll';
  @override
  String get spellCheckTitle => 'Stavning';
  @override
  String get spellCheckEmpty => 'Inga stavfel.';
  @override
  String get spellLanguageLabel => 'Anteckningens språk';
  @override
  String get spellLanguageAuto => 'Bibliotekets språk';
  @override
  String get spellLanguageMissing =>
      'Ingen ordbok för det här språket: anteckningen kontrolleras '
      'inte.';
  @override
  String get spellCheckUnavailable =>
      'hunspell är inte installerad på det här systemet.';
  @override
  String get spellCheckNoSuggestions => 'Inga förslag';
  @override
  String spellCheckCount(int count) => '$count att granska';
  @override
  String spellCheckLine(int line) => 'rad $line';
  @override
  String get addWordToDictionary => 'Lägg till i ordboken';
  @override
  String get spellCheckIgnore => 'Ignorera';

  @override
  String indentWidthValue(int spaces) => '$spaces mellanslag';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Ljusstyrka';
  @override
  String get themeBrightnessSubtitle =>
      'Ljus, mörk eller vad enheten är inställd på';
  @override
  String get themeBrightnessSystem => 'System';
  @override
  String get themeBrightnessDay => 'Ljus';
  @override
  String get themeBrightnessNight => 'Mörk';
  @override
  String get themeTitle => 'Tema';
  @override
  String get themePaletteSystem => 'System';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Teman';
  @override
  String get themesInUse => 'Används';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nytt tema';
  @override
  String get themeNewName => 'Namn';
  @override
  String get themeNewStartFrom => 'Utgå från';
  @override
  String get themeNewRandom => 'Slumpmässiga färger';
  @override
  String get themeNameTaken => 'Det finns redan ett tema med det namnet';
  @override
  String themeDeleteBody(String name) =>
      'Ta bort ”$name”? Dess färger försvinner för gott.';
  @override
  String get themeDuplicate => 'Duplicera';
  @override
  String get themeMenuTooltip => 'Temaåtgärder';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Redigera';
  @override
  String get themeEditorTitle => 'Redigera tema';
  @override
  String get themeEditorChrome => 'Gränssnitt';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Uppgiftslistor (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalender';
  @override
  String get calendarNewEvent => 'Ny händelse';
  @override
  String get calendarAdd => 'Lägg till';
  @override
  String get calendarEndOptional => 'Slut valfritt';
  @override
  String get calendarRemindMe => 'Påminn mig';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min innan';
  @override
  String get calendarLinePreview => 'Raden som den skrivs';
  @override
  String get calendarAddEvent => 'Lägg till händelse';
  @override
  String get calendarOpenInFile => 'Öppna i calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Påminnelse kl. $time';
  @override
  String get calendarEndsNever => 'Slutar aldrig';
  @override
  String calendarEndsOn(String date) => 'Slutar den $date';
  @override
  String get calendarSkipAction => 'Hoppa över';
  @override
  String get calendarScopeEditTitle => 'Redigera återkommande händelse';
  @override
  String get calendarScopeDeleteTitle => 'Ta bort återkommande händelse';
  @override
  String get calendarScopeThis => 'Denna händelse';
  @override
  String get calendarScopeFollowing => 'Denna och följande händelser';
  @override
  String get calendarScopeAll => 'Alla händelser';
  @override
  String get calendarEventDay => 'Dag';
  @override
  String get journalCalendarTitle => 'Kalender';
  @override
  String get journalCalendarNewTabTitle =>
      'Öppna dagboksanteckningar i en ny flik';
  @override
  String get journalCalendarNewTabSubtitle =>
      'En dagboksanteckning som öppnas från kalendern får en egen flik i '
      'stället för att ta den öppna anteckningens plats. På en telefon förblir '
      'alla anteckningar öppna ändå.';
  @override
  String get journalEventTimesTitle => 'Händelsetider';
  @override
  String get journalEventTimesSubtitle =>
      'Som skrivet i filen, eller som en klocka i din tidszon';
  @override
  String get journalEventTimesWritten => 'Som skrivet';
  @override
  String get journalEventTimesClock => 'Klocka';
  @override
  String get themeEditorRolesHint =>
      'Varje färg heter det den exporterade filen kallar den';
  @override
  String get themeEditorDiscardTitle => 'Kasta ändringarna';
  @override
  String get themeEditorDiscardBody => 'Färgerna du ändrade sparas inte';
  @override
  String get themeEditorDiscard => 'Kasta';
  @override
  String get themeEditorBadColor => 'Använd #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Exportera';
  @override
  String themeExportDone(String where) => 'Temat exporterades till $where';
  @override
  String themeFileFailed(String error) => 'Temat kunde inte flyttas: $error';
  @override
  String get themeImport => 'Importera';
  @override
  String get themeImportInvalid => 'Den filen är inte ett Niman-tema';
  @override
  String themeImportVersion(int version) =>
      'Detta tema kommer från en nyare Niman (version $version)';
  @override
  String themeImportBadRole(String role) =>
      'Filen anger ingen färg för ”$role”';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Gränssnittstextens storlek';
  @override
  String get uiTextScaleSubtitle =>
      'Trädet, flikarna och dialogrutor; ovanpå systeminställningen';
  @override
  String get noteTextScaleTitle => 'Anteckningarnas textstorlek';
  @override
  String get noteTextScaleSubtitle =>
      'Editorn och förhandsvisningen, som alltid håller ihop';
  @override
  String get sourceFontTitle => 'Källkodredigerarens typsnitt';
  @override
  String get sourceFontSubtitle =>
      'Typsnittet som källkodsrutan är satt i; förhandsvisningen behåller '
      'anteckningens eget';
  @override
  String get sourceFontMonospace => 'Fast bredd';
  @override
  String get sourceFontSansSerif => 'Utan seriffer';
  @override
  String get sourceFontSerif => 'Med seriffer';
  @override
  String get epubLookTitle => 'Böckernas utseende';
  @override
  String get epubLookSubtitle =>
      'Tema, typsnitt och textstorlek för EPUB-böcker, skilt från '
      'anteckningarna';
  @override
  String get epubSameAsApp => 'Som appen';
  @override
  String get epubFontTitle => 'Typsnitt';
  @override
  String get epubFontSerif => 'Serif';
  @override
  String get epubFontSans => 'Sans serif';
  @override
  String get epubFontMono => 'Monospace';
  @override
  String get epubTextSizeTitle => 'Textstorlek';
  @override
  String get epubScopeThis => 'Den här boken';
  @override
  String get epubScopeAll => 'Alla böcker';
  @override
  String get epubScopeThisHint => 'Det du ändrar här gäller bara den här boken';
  @override
  String get epubScopeAllHint => 'För böcker utan egna val';
  @override
  String get epubUseSharedLook => 'Använd värdena för alla böcker';
  @override
  String get epubThemeForAll => 'Den här fliken gäller alla böcker';
  @override
  String get epubTwoPagesTitle => 'Två sidor på bred skärm';
  @override
  String get epubHyphenateTitle => 'Avstavning';
  @override
  String get epubHyphenateMissing => 'Finns inte för den här bokens språk';
  @override
  String get epubIndentTitle => 'Indrag på första raden';
  @override
  String get epubWeightTitle => 'Textens tjocklek';
  @override
  String get epubWeightOnlyLiterata => 'Endast med Literata';
  @override
  String get epubTabText => 'Text';
  @override
  String get epubTabParagraphs => 'Stycken';
  @override
  String get epubTabPage => 'Sida';
  @override
  String get epubLetterSpacingTitle => 'Avstånd mellan bokstäver';
  @override
  String get epubWordSpacingTitle => 'Avstånd mellan ord';
  @override
  String get epubLineSpacingTitle => 'Radavstånd';
  @override
  String get epubParagraphSpacingTitle => 'Avstånd mellan stycken';
  @override
  String get epubMarginTitle => 'Marginaler';
  @override
  String get epubColumnAsNotes => 'Som anteckningarna';
  @override
  String get epubJustifyTitle => 'Marginaljusterad text';
  @override
  String get epubSpacingNone => 'Inget';
  @override
  String get epubResetTab => 'Återställ den här fliken';
  @override
  String get epubColumnFull => 'Texten fyller redan skärmen';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % av boken · kapitel $chapter av $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Kapitel ≈ $chapter · Bok ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours h $minutes min';
  @override
  String get epubProgressShowBook => 'Visa förlopp i boken';
  @override
  String get epubProgressShowTime => 'Visa återstående tid';
  @override
  String get epubProgressShowChapter => 'Visa förlopp i kapitlet';
  @override
  String get epubMoreTooltip => 'Mer för den här boken';

  @override
  String get epubEditAction => 'Redigera text';

  @override
  String get epubEditFromHere => 'Redigera härifrån';

  @override
  String get epubEditPreviousChapter => 'Föregående kapitel';

  @override
  String get epubEditNextChapter => 'Nästa kapitel';

  @override
  String get epubEditChecking => 'Kontrollerar om den här boken kan redigeras…';

  @override
  String get epubEditNeedsLibrary =>
      'Lägg till boken i biblioteket för att redigera den.';

  @override
  String get epubEditProtected =>
      'Den här boken är skyddad (DRM): den kan inte redigeras.';

  @override
  String get epubEditSigned =>
      'Den här boken är signerad av utgivaren: en ändring skulle bryta '
      'signaturen.';

  @override
  String get epubEditUnsupportedZip =>
      'Bokens fil är uppbyggd på ett sätt som gör att den inte kan skrivas om '
      'på ett säkert sätt.';

  @override
  String get epubEditNotABook => 'Den här filen är inte en EPUB-bok.';

  @override
  String get epubEditUnreadable =>
      'Den här boken kunde inte läsas för att kontrolleras.';

  @override
  String epubEditLocked(String reason) => 'Skrivskyddad: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Det här kapitlet kan inte redigeras: $reason';

  @override
  String epubEditChanged(int count) => count == 0
      ? 'Inga ändringar'
      : count == 1
      ? '1 stycke ändrat'
      : '$count stycken ändrade';

  @override
  String get epubEditDraftKept => 'Utkast sparat på den här enheten';

  @override
  String epubEditStrip(int count) =>
      count == 1 ? '1 stycke att spara' : '$count stycken att spara';

  @override
  String get epubEditStripMerged =>
      'Boken ändrades efter att du skrev de här ändringarna. De har använts '
      'igen där texten är densamma.';

  @override
  String get epubEditContinue => 'Fortsätt redigera';

  @override
  String get epubEditDiscard => 'Kasta';

  @override
  String get epubEditDiscardTitle => 'Kasta ändringarna?';

  @override
  String get epubEditDiscardBody =>
      'Ändringarna i den här boken som inte är sparade går förlorade. Det går '
      'inte att ångra.';

  @override
  String epubEditUnplacedBanner(int count) =>
      '$count av dina stycken kunde inte placeras i den ändrade boken';

  @override
  String get epubEditShow => 'Visa';

  @override
  String get epubEditUnplacedTitle => 'Stycken som inte kunde placeras';

  @override
  String get epubEditUnplacedBody =>
      'Boken ändrades efter att du skrev dem. De sparas här tills du lägger '
      'dem där de hör hemma eller ignorerar dem.';

  @override
  String get epubEditCopy => 'Kopiera';

  @override
  String get epubEditDismiss => 'Ignorera';

  @override
  String get epubEditBookChanged =>
      'Boken har ändrats på disken sedan den öppnades. Den läses om.';

  @override
  String get epubEditLoadFailed =>
      'Det här kapitlet kunde inte öppnas för redigering.';

  @override
  String epubEditEditorLabel(String chapter) => 'Redigerar $chapter';

  @override
  String get epubEditLineBreak => 'Radbrytning i stycket';

  @override
  String get epubEditNewParagraph => 'Nytt stycke';

  @override
  String get epubEditLeaveTitle => 'Lämna med ändringar som inte är sparade?';

  @override
  String get epubEditLeaveBody =>
      'Dina ändringar är inte sparade i boken än. Behåll dem som ett utkast på '
      'den här enheten för att fortsätta senare, eller kasta dem: Det går inte '
      'att ångra.';

  @override
  String get epubEditLeaveKeep => 'Behåll utkastet och lämna';

  @override
  String get epubEditPreviousChange => 'Föregående ändring';

  @override
  String get epubEditNextChange => 'Nästa ändring';

  @override
  String get epubEditNoChangeToShow =>
      'Det finns inget att visa i texten: de återstående ändringarna är '
      'stycken du tog bort.';

  @override
  String get epubEditReadTooltip =>
      'Tillbaka till läsning. Dina ändringar finns kvar som ett utkast på den '
      'här enheten.';

  @override
  String get epubEditSaveTooltip =>
      'Granska ändringarna och spara dem sedan i boken';

  @override
  String get epubEditCancelTooltip =>
      'Lämna redigeringen. Om det finns ändringar väljer du vad som händer med '
      'dem.';

  @override
  String get epubReplaceTitle => 'Ersätt i boken';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 träff' : '$hits träffar'} i '
      '${chapters == 1 ? '1 kapitel' : '$chapters kapitel'}';

  @override
  String epubReplaceChosen(int count) => count == 1 ? '1 vald' : '$count valda';

  @override
  String get epubReplaceChooseAll => 'Välj alla träffar';

  @override
  String get epubReplaceScope =>
      'Sökningen gäller rubriker, stycken, listpunkter, citat och fotnoter; '
      'inte tabeller och kod.';

  @override
  String epubReplaceButton(int count) =>
      count == 1 ? 'Ersätt den valda' : 'Ersätt de $count valda';

  @override
  String epubReplaceRow(String before, String after) =>
      '”$before” blir ”$after”';

  @override
  String epubReplaceDone(int count) => 'Ersatta: $count.';

  @override
  String epubReplaceLeft(int count) => 'Inte ersatta: $count';

  @override
  String get epubReplaceWhyLocked => 'i text som inte kan redigeras';

  @override
  String get epubReplaceWhyChanged => 'texten har ändrats under tiden';

  @override
  String get epubReplaceWhyEmpties => 'inget skulle bli kvar av stycket';

  @override
  String get epubReplaceWhyLink => 'en länk skulle stå utan text';

  @override
  String get epubReplaceWhyUnwritable => 'orden kan inte skrivas där';

  @override
  String get epubReplaceWhyUnopened => 'kapitlet kunde inte öppnas';

  @override
  String get epubLockBytes => 'texten kan inte skrivas tillbaka byte för byte';

  @override
  String get epubLockNotXml => 'kapitlet är inte välformat';

  @override
  String get epubLockNoBody => 'kapitlet har ingen brödtext';

  @override
  String get epubLockNotTraced => 'platsen i boken hittades inte';

  @override
  String get epubLockSeveralElements => 'den består av flera element i boken';

  @override
  String get epubLockMergedCells => 'en tabell med sammanslagna celler';

  @override
  String get epubLockNestedTable => 'en tabell i en tabell';

  @override
  String get epubLockUnevenRows =>
      'en tabell vars rader har olika antal celler';

  @override
  String get epubLockSvg => 'en vektorteckning';

  @override
  String get epubLockFormula => 'en formel';

  @override
  String get epubLockForeign =>
      'den innehåller ett element som texten inte kan behålla';

  @override
  String get epubLockMissingPicture => 'en bild som boken inte har';

  @override
  String get epubLockCode => 'kod';

  @override
  String get epubLockTerm => 'en term i en definitionslista';

  @override
  String get epubLockCallout => 'en framhävd ruta eller ett diagram';

  @override
  String get epubLockTextAfterList => 'ord efter en nästlad lista';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'ett HTML-block';

  @override
  String get epubLockLinkDefinition => 'en länkdefinition';

  @override
  String get epubLockColumns => 'kolumner';

  @override
  String get epubLockAppBlock => 'ett block som en bok inte kan rymma';

  @override
  String get epubLockContents => 'bokens innehållsförteckning';

  @override
  String epubFailNotStorable(String what) =>
      'En bok kan inte spara detta: $what.';

  @override
  String get epubFailNoteAdded =>
      'En fotnot kan inte läggas till: ett kapitels fotnoter tillhör boken.';

  @override
  String get epubFailNoteStillCited =>
      'En fotnots text togs bort medan kapitlet fortfarande hänvisar till den.';

  @override
  String get epubFailDanglingNote =>
      'Det finns en hänvisning till en fotnot som inte finns.';

  @override
  String get epubFailTableColumns =>
      'En tabells kolumner kan inte läggas till eller tas bort.';

  @override
  String get epubFailTableAlignment =>
      'En tabells kolumner kan inte få någon justering.';

  @override
  String get epubFailTaskBox =>
      'En kryssruta kan inte läggas till ett listobjekt eller tas bort från '
      'det.';

  @override
  String get epubFailKindChange =>
      'Ett block kan inte göras till den här sortens block.';

  @override
  String get epubFailNoPlace =>
      'Det finns ingen plats i kapitlet för det här blocket.';

  @override
  String get epubFailFormatting =>
      'Formateringen av det här stycket kan inte ändras.';

  @override
  String get epubFailRunsMerge =>
      'Om det tas bort skulle texten på båda sidor flyta ihop till ett stycke.';

  @override
  String get epubFailItemShape =>
      'Ett listobjekt eller en fotnot kan bara rymma ett block.';

  @override
  String get epubFailEmptyChapter => 'Kapitlet skulle stå utan text.';

  @override
  String get epubFailUnreadable =>
      'Ett block i boken kunde inte läsas på ett säkert sätt.';

  @override
  String get epubFailMismatch =>
      'Kapitlet skulle inte läsas tillbaka som det skrevs.';

  @override
  String get epubFailMalformed => 'Kapitlet skulle inte vara välformat.';

  @override
  String get epubEditElsewhere =>
      'Den här boken redigeras på ett annat ställe.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 stycke ändrat i ”$book”'
      : '$count stycken ändrade i ”$book”';

  @override
  String get epubReviewWorking => 'Läser dina ändringar…';

  @override
  String get epubReviewKindChanged => 'Ändrad';

  @override
  String get epubReviewKindReformatted => 'Formatering ändrad';

  @override
  String get epubReviewKindAdded => 'Tillagd';

  @override
  String get epubReviewKindRemoved => 'Borttagen';

  @override
  String get epubReviewKindMoved => 'Flyttad';

  @override
  String get epubReviewBefore => 'Före';

  @override
  String get epubReviewAfter => 'Efter';

  @override
  String get epubReviewUndo => 'Ångra den här ändringen';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 markering i dina anteckningar uppdateras'
      : '$count markeringar i dina anteckningar uppdateras';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 markering blir kvar i sin anteckning, utan plats i boken'
      : '$count markeringar blir kvar i sina anteckningar, utan plats i boken';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 markering följer texten'
      : '$count markeringar följer texten';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 annotering följer texten'
      : '$count annoteringar följer texten';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 bokmärke följer texten'
      : '$count bokmärken följer texten';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 länk till den här boken uppdateras'
      : '$count länkar till den här boken uppdateras';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 textställe har inte längre någon plats i boken. Markeringen blir '
            'kvar i anteckningen.'
      : '$count textställen har inte längre någon plats i boken. '
            'Markeringarna blir kvar i anteckningarna.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: ”$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 citat som du ändrade i dina anteckningar lämnas som det är.'
      : '$count citat som du ändrade i dina anteckningar lämnas som de är.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 anteckning kunde inte läsas. Den prövas igen när du sparar.'
      : '$count anteckningar kunde inte läsas. De prövas igen när du sparar.';

  @override
  String get epubReviewTrash =>
      'Boken som den var hamnar i papperskorgen, där du kan återställa den.';

  @override
  String epubReviewSyncSize(String size) =>
      'Synkroniseringen skickar hela filen igen ($size).';

  @override
  String get epubReviewNoTrash =>
      'Papperskorgen är av: det finns ingen väg tillbaka till boken som den '
      'var.';

  @override
  String get epubReviewNoTrashConfirm => 'Spara utan väg tillbaka';

  @override
  String get epubReviewCannot => 'Det här stycket kan inte skrivas';

  @override
  String get epubReviewGoTo => 'Gå till stycket';

  @override
  String get epubReviewSave => 'Spara i boken';

  @override
  String get epubReviewDiscardAll => 'Kasta alla';

  @override
  String get epubReviewKeepWriting => 'Fortsätt skriva';

  @override
  String get epubCoverMenu => 'Ange omslag…';

  @override
  String get epubCoverTitle => 'Ange omslag';

  @override
  String get epubCoverCurrent => 'Nuvarande omslag';

  @override
  String get epubCoverNew => 'Nytt omslag';

  @override
  String get epubCoverChoose => 'Välj en bild…';

  @override
  String get epubCoverFromLibrary => 'Från biblioteket…';

  @override
  String get epubCoverPaste => 'Klistra in en bild';

  @override
  String get epubCoverLink => 'Adress till en bild';

  @override
  String get epubCoverClipboardEmpty => 'Det finns ingen bild i urklipp.';

  @override
  String get epubCoverNotAPicture =>
      'Det här är ingen bild som Niman kan läsa.';

  @override
  String get epubCoverTooLarge => 'Bilden är för stor.';

  @override
  String get epubRewriteUnsaved =>
      'Boken redigeras eller har ändringar som inte är sparade. Spara eller '
      'kasta dem och försök sedan igen.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Boken ändrades på disken under tiden och inget skrevs. Försök igen.';

  @override
  String get epubCoverSet => 'Omslaget har angetts.';

  @override
  String get epubCoverSetTrash =>
      'Omslaget har angetts. Boken som den var ligger i papperskorgen.';

  @override
  String get epubDetailsMenu => 'Redigera detaljer…';

  @override
  String get epubDetailsTitle => 'Redigera detaljer';

  @override
  String get epubDetailsTitleMissing => 'En bok behöver en titel.';

  @override
  String get epubDetailsAddAuthor => 'Lägg till författare';

  @override
  String get epubDetailsSortedAs => 'Sorteras som';

  @override
  String get epubDetailsNumber => 'Nummer';

  @override
  String get epubDetailsNumberWrong =>
      'Skriv ett tal, till exempel 3 eller 2.5.';

  @override
  String get epubDetailsYear => 'År';

  @override
  String get epubDetailsYearWrong =>
      'Skriv året med siffror, till exempel 1923.';

  @override
  String get epubDetailsPublisher => 'Förlag';

  @override
  String get epubDetailsLanguageWrong =>
      'Skriv en språkkod, till exempel sv, en eller pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifierare: $id';

  @override
  String get epubDetailsSubjects => 'Ämnen';

  @override
  String get epubDetailsAddSubject => 'Lägg till ett ämne';

  @override
  String get epubDetailsDescriptionNote =>
      'Beskrivningen har formatering, som försvinner om du ändrar den.';

  @override
  String get epubDetailsSavedTrash =>
      'Sparad i boken. Boken som den var ligger i papperskorgen.';

  @override
  String get epubContentsDamaged =>
      'Bokens innehållsförteckning ligger i en fil med fel och kan inte '
      'redigeras.';

  @override
  String get epubContentsEdit => 'Redigera innehållet';

  @override
  String get epubContentsNone =>
      'Den här boken har ingen innehållsförteckning.';

  @override
  String get epubContentsAddHere => 'Lägg till en post här';

  @override
  String get epubContentsFind => 'Hitta rubrikerna i texten';

  @override
  String get epubContentsNoHeadings =>
      'Texten har inga rubriker som inte redan finns i innehållet.';

  @override
  String get epubContentsNote =>
      'Att ta bort en post tar inte bort kapitlet: texten, markeringarna och '
      'länkarna stannar där de är.';

  @override
  String get epubContentsNotShown =>
      'Visas inte vid läsning: den har ingen titel eller inget att öppna.';

  @override
  String get epubContentsFromText => 'Från texten';

  @override
  String get epubContentsDiffers =>
      'Boken har två innehållsförteckningar, för nyare och för äldre läsare, '
      'och de säger inte samma sak. När de har sparats gör de det.';

  @override
  String get epubContentsOnlyStart =>
      'Inget i det här kapitlet kan märkas, så posten öppnas vid dess början.';

  @override
  String get epubContentsEmpty =>
      'En innehållsförteckning behöver minst en post.';

  @override
  String epubContentsLevel(int level) => 'Nivå $level';

  @override
  String get shelfDescriptionMore => 'Visa mer';

  @override
  String get shelfDescriptionLess => 'Visa mindre';

  @override
  String get epubReviewUnplacedNote =>
      'Inte placerad: den blir kvar i ditt utkast';

  @override
  String get epubReviewEmpty => 'Det finns inget att spara.';

  @override
  String get epubReviewBroken => 'Ändringarna kunde inte granskas.';

  @override
  String get epubReviewBrokenChanged =>
      'Boken har ändrats på disken. Gå tillbaka till redigeraren: boken läses '
      'om.';

  @override
  String get epubSaving => 'Sparar…';

  @override
  String get epubSaved => 'Sparad i boken.';

  @override
  String get epubSaveChanged =>
      'Boken ändrades på disken medan du skrev. Dina ändringar har använts på '
      'den nya texten: titta igenom dem och spara igen.';

  @override
  String get epubSaveUnverified =>
      'Den nya boken stämde inte med den gamla, så ingenting ändrades.';

  @override
  String get epubSaveRefused =>
      'Den här boken kan inte redigeras längre, så ingenting ändrades.';

  @override
  String get epubSaveUnwritable =>
      'Boken kunde inte skrivas: det finns inget utrymme eller ingen '
      'behörighet. Ingenting ändrades.';

  @override
  String get epubSaveStale =>
      'Texten ändrades medan ändringarna kontrollerades. Titta igenom dem och '
      'spara igen.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Boken är sparad, men 1 anteckning kunde inte uppdateras.'
      : 'Boken är sparad, men $count anteckningar kunde inte uppdateras.';

  @override
  String get epubSaveTryAgain => 'Försök igen';

  @override
  String get epubSaveUnexpected =>
      'Boken kunde inte sparas. Ingenting ändrades; detaljerna finns i loggen.';

  @override
  String get epubShowControlsHint => 'Visa kontrollerna';
  @override
  String get epubStatusClockTitle => 'Klocka i helskärm';
  @override
  String get epubStatusBatteryTitle => 'Batteri i helskärm';
  @override
  String get epubStatusSubtitle => 'När du läser en bok i helskärm';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Läs upp';
  @override
  String get readAloudFromHere => 'Läs upp härifrån';
  @override
  String get readAloudStop => 'Sluta läsa upp';
  @override
  String get readAloudPrevious => 'Föregående stycke';
  @override
  String get readAloudNext => 'Nästa stycke';
  @override
  String get readAloudPause => 'Pausa';
  @override
  String get readAloudResume => 'Fortsätt';
  @override
  String readAloudSpeed(String speed) => 'Hastighet $speed';
  @override
  String get readAloudSpeedTitle => 'Hastighet';
  @override
  String get readAloudVoice => 'Röst';
  @override
  String get readAloudVoiceTitle => 'Röst och hastighet';
  @override
  String readAloudVoiceNumber(int n) => 'Röst $n';
  @override
  String get readAloudDefault => 'Standardröst';
  @override
  String get readAloudLanguage => 'Språk';
  @override
  String get readAloudFromBook => 'från boken';
  @override
  String get readAloudOnDevice => 'på enheten';
  @override
  String get readAloudNeedsNetwork => 'kräver nätverk';
  @override
  String readAloudListen(String voice) => 'Lyssna på $voice';
  @override
  String get readAloudSettings => 'Inställningar för text till tal';
  @override
  String get readAloudBackToVoice => 'Tillbaka till rösten';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · stycke $paragraph av $paragraphs';
  @override
  String get readAloudPaused => 'Pausad';
  @override
  String get readAloudDeviceVoice => 'enhetens röst';
  @override
  String readAloudNoVoiceTitle(String language) => 'Ingen röst på $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Den här boken är på $language, men enheten har ingen röst för det. Du '
      'kan installera en i systemets inställningar för text till tal eller '
      'läsa upp den med standardrösten.';
  @override
  String get readAloudUseDefault => 'Använd standardrösten';
  @override
  String get readAloudInstallVoice => 'Installera en röst';
  @override
  String get readAloudSample => 'Så här läser den här rösten.';
  @override
  String get readAloudChannel => 'Uppläsning';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Länkformat';
  @override
  String get linkTypeSubtitle => 'Vad länkknappen i editorn inserar';
  @override
  String get linkTypeWikilink => 'Wikilänk';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => 'Uppdatera länkar efter namnbyte eller flytt';
  @override
  String get linkUpdateSubtitle =>
      'Vad som händer med länkar till en anteckning eller mapp som byter namn '
      'eller flyttas';
  @override
  String get linkUpdateAutomatic => 'Automatiskt';
  @override
  String get linkUpdateAsk => 'Fråga varje gång';
  @override
  String get linkUpdateNever => 'Aldrig';
  @override
  String get linkUpdateAskTitle => 'Uppdatera länkarna?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Anteckningar som länkar till det som flyttats: $notes. Uppdatera deras '
      'länkar?';
  @override
  String get linkUpdateConfirm => 'Uppdatera';
  @override
  String get linkUpdateKeep => 'Lämna som de är';
  @override
  String get newItemLocationTitle => 'Nya anteckningar och mappar hamnar i';
  @override
  String get newItemLocationRoot => 'Bibliotekets rotmapp';
  @override
  String get newItemLocationOpenNote => 'Mappen för den öppna anteckningen';
  @override
  String get indentWidthTitle => 'Indenteringsbredd';
  @override
  String get indentWidthSubtitle =>
      'Mellanslag som läggs till per indenteringsnivå i editorn';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Språk';
  @override
  String get languageSubtitle => 'Språket på appens egen text';
  @override
  String get languageSystem => 'System';
  @override
  String get weekStartTitle => 'Veckans första dag';
  @override
  String get weekStartSubtitle =>
      'Där kalendrarna börjar veckan. Systemets som standard; en dag som '
      'väljs här gäller på alla bibliotekets enheter.';
  @override
  String get weekStartSystem => 'System';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Lägg till ett objekt';
  @override
  String get listAddTooltip => 'Lägg till ett objekt';
  @override
  String get listEmpty => 'Inga objekt ännu';
  @override
  String get listDragHandleLabel => 'Byt ordning på objektet';
  @override
  String get shoppingListName => 'Inköpslista';
  @override
  String get checklistName => 'Checklista';
  @override
  String get shoppingQuantityLabel => 'Antal';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Inga inspelningar ännu';
  @override
  String get audioRecord => 'Spela in';
  @override
  String get audioStop => 'Stoppa';
  @override
  String get audioPlay => 'Spela upp';
  @override
  String get audioDelete => 'Ta bort inspelning';
  @override
  String get audioImport => 'Importera en ljudfil';
  @override
  String get audioRecording => 'Spelar in…';
  @override
  String get audioPermissionDenied =>
      'Mikrofonåtkomst nekad — den behövs för inspelning.';
  @override
  String get newAudioNoteTitle => 'Ny röstanteckning';
  @override
  String get newAudioNoteDefault => 'Min inspelning';
  @override
  String get showAudioTooltip => 'Visa inspelningar';
  @override
  String get audioMessageHint => 'Skriv en anteckning…';
  @override
  String get audioSend => 'Skicka';
  @override
  String get audioRename => 'Byt namn på inspelning';
  @override
  String get audioDescriptionHint => 'Beskriv den här inspelningen…';
  @override
  String get audioEditDescription => 'Redigera beskrivning';
  @override
  String get audioCopyDescription => 'Kopiera beskrivning';
  @override
  String get audioDescriptionCopied => 'Beskrivning kopierad';
  @override
  String get audioDeleteNote => 'Ta bort anteckning';
  @override
  String get audioEditNote => 'Redigera anteckning';
  @override
  String get audioPause => 'Pausa';
  @override
  String get audioSpeed => 'Uppspelningshastighet';
  @override
  String get audioEditTitle => 'Redigera titel';
  @override
  String get audioTitleHint => 'Ge inspelningen en titel…';
  @override
  String audioUntitled(int n) => 'Inspelning $n';
  @override
  String get audioMoreActions => 'Fler åtgärder';
  @override
  String get audioDiscardRecording => 'Kasta inspelning';
  @override
  String get audioPauseRecording => 'Pausa inspelningen';
  @override
  String get audioResumeRecording => 'Återuppta inspelningen';
  @override
  String get audioRecordingPaused => 'Pausad';
  @override
  String get audioSavingRecording => 'Sparar…';

  @override
  String get audioSlideUpToLock => 'Dra uppåt för att låsa';
  @override
  String get audioPlayFailed => 'Ljudet kunde inte spelas upp';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Snabbanteckning';
  @override
  String get trayOpen => 'Öppna Niman';
  @override
  String get trayQuit => 'Avsluta';
  @override
  String get closeToTrayTitle => 'Stäng till aktivitetsfältet';
  @override
  String get closeToTraySubtitle =>
      'Fönstrets × gömmer Niman och låter det fortsätta, så påminnelser '
      'kommer fortfarande. Avsluta från ikonens meny.';
  @override
  String get shortcutNewTodo => 'Ny uppgift';
  @override
  String get shortcutNewNote => 'Ny anteckning';
  @override
  String get shortcutNewList => 'Ny lista';
  @override
  String get shortcutNewAudio => 'Ny röstanteckning';
  @override
  String get shortcutToggleSidebar => 'Visa eller dölj filträdet';
  @override
  String get shortcutCloseTab => 'Stäng den aktuella anteckningen';
  @override
  String get shortcutReopenTab => 'Öppna stängd flik igen';
  @override
  String get shortcutNextTab => 'Nästa öppna anteckning';
  @override
  String get shortcutPreviousTab => 'Föregående öppna anteckning';
  @override
  String get shortcutNoteBack => 'Bakåt';
  @override
  String get shortcutNoteForward => 'Framåt';
  @override
  String get shortcutEditorSection => 'I editorn';
  @override
  String get shortcutFormatSection => 'Formatering';
  @override
  String get shortcutCursorSection => 'Markör och markering';
  @override
  String get cursorWordLeft => 'Ord åt vänster';
  @override
  String get cursorWordRight => 'Ord åt höger';
  @override
  String get cursorRowStart => 'Radens början';
  @override
  String get cursorRowEnd => 'Radens slut';
  @override
  String get cursorLineStart => 'Linjens början';
  @override
  String get cursorLineEnd => 'Linjens slut';
  @override
  String get cursorNoteStart => 'Anteckningens början';
  @override
  String get cursorNoteEnd => 'Anteckningens slut';
  @override
  String get cursorParagraphUp => 'Föregående stycke';
  @override
  String get cursorParagraphDown => 'Nästa stycke';
  @override
  String get cursorPageUp => 'Sida upp';
  @override
  String get cursorPageDown => 'Sida ned';
  @override
  String get cursorDeleteWordBefore => 'Ta bort ordet före';
  @override
  String get cursorDeleteWordAfter => 'Ta bort ordet efter';
  @override
  String get cursorDeleteToLineStart => 'Ta bort till linjens början';
  @override
  String get cursorDeleteToLineEnd => 'Ta bort till linjens slut';
  @override
  String cursorSelect(String what) => 'Markera: $what';
  @override
  String get shortcutFind => 'Sök';
  @override
  String get shortcutReplace => 'Sök och ersätt';
  @override
  String get shortcutSavingNote =>
      'Ändringar sparas automatiskt, så det finns ingen genväg för att '
      'spara.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Läser in…';
  @override
  String get noteStatusSaving => 'Sparar…';
  @override
  String get noteStatusUnsaved => 'Osparat';
  @override
  String get noteStatusSaved => 'Sparat';
  @override
  String get noteStatusError => 'Fel';
  @override
  String get noteStatusSaveFailed => 'Inte sparad · försök igen';
  @override
  String get noteSaveFailedSnack =>
      'Anteckningen kunde inte sparas. Niman försöker igen.';
  @override
  String get noteStatusGone => 'Finns inte på disken · spara igen';
  @override
  String get noteGoneSnack =>
      'Den här anteckningen finns inte längre på disken. Texten är kvar '
      'här – tryck på statusen för att spara den igen.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Det gick inte att spara "$name". Texten finns kvar i minnet.';
  @override
  String get noteChangedOnDisk =>
      'Ett annat program ändrade anteckningen. Den versionen finns kvar i '
      'historiken.';
  @override
  String get noteNotText =>
      'Den här filen är inte en textanteckning, så '
      'Niman kan inte visa den här.';
  @override
  String get noteReadAsWindows1252 =>
      'Den här filen är inte UTF-8, så den lästes som Windows-1252. Vid '
      'sparning skrivs den som UTF-8.';
  @override
  String get noteLoadFailed => 'Anteckningen kunde inte öppnas.';
  @override
  String get noteLoadMissing =>
      'Anteckningens fil finns inte längre på disken.';
  @override
  String get noteLoadDenied =>
      'Niman har inte behörighet att läsa anteckningen.';
  @override
  String get noteLoadLocked =>
      'Ett annat program använder anteckningen. Försök igen om en stund.';
  @override
  String wordCount(int count) => '$count ord';
  @override
  String wordGoalTooltip(int count, int goal) => 'Ordmål: $count / $goal';
  @override
  String get outlineTooltip => 'Struktur';
  @override
  String get outlineNoHeadings => 'Inga rubriker';
  @override
  String get outlineNoTitle => '(ingen titel)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Fet';
  @override
  String get toolbarItalic => 'Kursiv';
  @override
  String get toolbarStrikethrough => 'Genomstrykning';

  @override
  String get toolbarHighlight => 'Markering';
  @override
  String get toolbarSuperscript => 'Upphöjd';
  @override
  String get toolbarUnderline => 'Understrykning';
  @override
  String get toolbarLink => 'Länk';
  @override
  String get toolbarCode => 'Kodblock';
  @override
  String get toolbarImage => 'Infoga bild';
  @override
  String get toolbarTable => 'Tabell';

  @override
  String get toolbarColumns => 'Kolumner';

  @override
  String get columnsLeft => 'Vänster kolumn';

  @override
  String get columnsRight => 'Höger kolumn';
  @override
  String get tableRow => 'Rad';
  @override
  String get tableColumn => 'Kolumn';
  @override
  String get tableAddRowAbove => 'Infoga rad ovanför';
  @override
  String get tableAddRowBelow => 'Infoga rad nedanför';
  @override
  String get tableMoveRowUp => 'Flytta rad uppåt';
  @override
  String get tableMoveRowDown => 'Flytta rad nedåt';
  @override
  String get tableDuplicateRow => 'Duplicera rad';
  @override
  String get tableDeleteRow => 'Ta bort rad';
  @override
  String get tableAddColumnLeft => 'Infoga kolumn till vänster';
  @override
  String get tableAddColumnRight => 'Infoga kolumn till höger';
  @override
  String get tableMoveColumnLeft => 'Flytta kolumn åt vänster';
  @override
  String get tableMoveColumnRight => 'Flytta kolumn åt höger';
  @override
  String get tableAlignLeft => 'Vänsterjustera';
  @override
  String get tableAlignCenter => 'Centrera';
  @override
  String get tableAlignRight => 'Högerjustera';
  @override
  String get tableDuplicateColumn => 'Duplicera kolumn';
  @override
  String get tableDeleteColumn => 'Ta bort kolumn';
  @override
  String get tableSortAscending => 'Sortera efter kolumn (A → Ö)';
  @override
  String get tableSortDescending => 'Sortera efter kolumn (Ö → A)';
  @override
  String get tableAddRow => 'Lägg till rad';
  @override
  String get tableAddColumn => 'Lägg till kolumn';
  @override
  String get cheatsheetTitle => 'Markdown-fusklapp';
  @override
  String get cheatsheetCopy => 'Kopiera';
  @override
  String get cheatsheetCopied => 'Kopierat';
  @override
  String get copyCode => 'Kopiera kod';
  @override
  String get codeCopied => 'Kod kopierad';
  @override
  String get cheatsheetInsert => 'Infoga i anteckningen';
  @override
  String get cheatHeadings => 'Rubriker';
  @override
  String get cheatEmphasis => 'Fet, kursiv, genomstruken';
  @override
  String get cheatHtmlFormats => 'Understruken, upphöjd, nedsänkt';
  @override
  String get cheatLists => 'Listor';
  @override
  String get cheatChecklists => 'Checklistor';
  @override
  String get cheatQuotes => 'Citat';

  @override
  String get cheatCallouts => 'Framhävda block';
  @override
  String get cheatLinks => 'Länkar';
  @override
  String get cheatWikilinks => 'Länkar till anteckningar';
  @override
  String get cheatEmbeds => 'Bilder och inbäddningar';
  @override
  String get cheatTags => 'Taggar';
  @override
  String get cheatInlineCode => 'Kod i en mening';
  @override
  String get cheatCodeBlocks => 'Kodblock';
  @override
  String get cheatMath => 'Matematik';
  @override
  String get cheatTables => 'Tabeller';

  @override
  String get cheatColumns => 'Kolumner';
  @override
  String get cheatFootnotes => 'Fotnoter';
  @override
  String get cheatRule => 'Horisontell linje';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB-metadata';
  @override
  String get cheatTemplates => 'Mallplatshållare';
  @override
  String get menuAddLink => 'Lägg till länk';
  @override
  String get menuAddExternalLink => 'Lägg till extern länk';
  @override
  String get menuOpenLink => 'Öppna länk';
  @override
  String get menuCopyLink => 'Kopiera länk';
  @override
  String get menuFormat => 'Format';
  @override
  String get menuParagraph => 'Stycke';
  @override
  String get menuInsert => 'Infoga';
  @override
  String get menuBody => 'Brödtext';
  @override
  String get formatSubscript => 'Nedsänkt';
  @override
  String get formatInlineCode => 'Kod';
  @override
  String get insertFootnote => 'Fotnot';
  @override
  String get insertCallout => 'Framhävt block';
  @override
  String get insertRule => 'Horisontell linje';
  @override
  String get insertCodeBlock => 'Kodblock';
  @override
  String get insertMathBlock => 'Matematikblock';
  @override
  String get menuHeadingWord => 'Rubrik';
  @override
  String get toolbarHeading => 'Rubrik';
  @override
  String get toolbarList => 'Lista';
  @override
  String get toolbarOrderedList => 'Numrerad lista';
  @override
  String get toolbarChecklist => 'Checklista';
  @override
  String get toolbarQuote => 'Citat';
  @override
  String get toolbarIndent => 'Indentera';
  @override
  String get toolbarOutdent => 'Ta bort indentering';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Verktyg';
  @override
  String get formatPanelOpen => 'Formateringspanel';
  @override
  String get toolbarInlineMath => 'Formel i texten';
  @override
  String get toolbarEmbedNote => 'Bädda in en anteckning';
  @override
  String get formatPanelBack => 'Tillbaka till tangentbordet';
  @override
  String get formatPanelBody => 'Text';
  @override
  String get formatPanelImage => 'Bild';
  @override
  String get formatPanelNoImage =>
      'Utanför ett bibliotek finns det ingenstans att kopiera bilden till';
  @override
  String get editorToolsTitle => 'Redigerarverktyg';
  @override
  String get toolCountListTitle => 'Räkna en lista';
  @override
  String get toolCountListSubtitle =>
      'Summerar det raderna räknar upp, som en checklista';
  @override
  String get toolCountListNeedsList =>
      'Den här anteckningen har ingen lista att räkna';
  @override
  String get tallySourceLabel => 'Lista';
  @override
  String get tallyCutLabel => 'Läs varje rad som';
  @override
  String get tallyCutDash => 'Namn - värden';
  @override
  String get tallyCutColon => 'Namn: värden';
  @override
  String get tallyCutCommas => 'Värden åtskilda med komma';
  @override
  String get tallyCutWhole => 'Hela raden, som ett värde';
  @override
  String get tallySortLabel => 'Ordning';
  @override
  String get tallySortCount => 'Flest först';
  @override
  String get tallySortAlphabetical => 'Alfabetisk';
  @override
  String get tallySortFirstSeen => 'Som de står';
  @override
  String get tallyInsert => 'Infoga';
  @override
  String get tallyUpdate => 'Uppdatera';
  @override
  String get tallyNothingToCount => 'Här finns inget att räkna';
  @override
  String get headingDialogTitle => 'Rubriknivå';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Editorverktygsfält';
  @override
  String get toolbarSettingsHint =>
      'Dra för att byta ordning; ögat visar eller döljer en knapp.';
  @override
  String get toolbarShowButton => 'Visa';
  @override
  String get toolbarHideButton => 'Dölj';
  @override
  String get toolbarResetOrder => 'Återställ standard';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Visa förhandsvisning';
  @override
  String get showEditorTooltip => 'Visa editor';
  @override
  String get noteModeEdit => 'Redigera';
  @override
  String get noteModeRead => 'Läs';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Sök i anteckningar';
  @override
  String get searchModeWords => 'Ord';
  @override
  String get searchModeContains => 'Innehåller';
  @override
  String get searchEmptyHint =>
      'Skriv för att söka i biblioteket. Lägg till filter som #tagg, in:mapp '
      'eller status:draft; knappen ? visar syntaxen';
  @override
  String get searchTooShortHint => 'Skriv minst 2 tecken';
  @override
  String get searchBooksTitle => 'Sök i PDF-filer och böcker';
  @override
  String get searchBooksSubtitle =>
      'Läser texten i bibliotekets PDF-filer och EPUB-böcker i '
      'bakgrunden så att sökningen kan hitta den. Det tar minuter '
      'till timmar, och orden sparas i en fil enbart på den här '
      'enheten.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Lästa böcker: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Kunde inte läsas: $count';
  @override
  String get searchBooksNone =>
      'Inga PDF-filer eller EPUB-böcker i biblioteket';
  @override
  String get searchNoMatches => 'Inga träffar';
  @override
  String get searchLoadMore => 'Visa mer';
  @override
  String get searchFiltersTooltip => 'Filter';
  @override
  String get searchFilterTag => 'Tagg';
  @override
  String get searchFilterFolder => 'Mapp';
  @override
  String get searchFilterModifiedSince => 'Ändrad sedan';
  @override
  String get searchFilterModifiedBefore => 'Ändrad före';
  @override
  String get searchFilterCreatedSince => 'Skapad sedan';
  @override
  String get searchFilterCreatedBefore => 'Skapad före';
  @override
  String get searchFilterHasLinks => 'Har länkar';
  @override
  String get searchFilterHasTasks => 'Har öppna uppgifter';
  @override
  String get searchFilterType => 'Anteckningstyp';
  @override
  String get searchFilterLinksTo => 'Länkar till';
  @override
  String get searchOrderRelevance => 'Relevans';
  @override
  String get searchHelpTitle => 'Söksyntax';
  @override
  String get searchHelpWords =>
      'Båda orden; det sista också som början på ett ord';
  @override
  String get searchHelpPhrase => 'Den exakta frasen';
  @override
  String get searchHelpNot => 'Utan ordet';
  @override
  String get searchHelpOr => 'Det ena eller det andra (OR med versaler)';
  @override
  String get searchHelpTag => 'Har taggen';
  @override
  String get searchHelpField =>
      'Frontmatter-fält (status = draft fungerar också)';
  @override
  String get searchHelpFolder => 'I mappen';
  @override
  String get searchHelpDates =>
      'Ändrad eller skapad: ett år, en månad eller en dag, med > < >= <=';
  @override
  String get searchHelpCompare =>
      'anteckningar efter talet eller datumet i en egenskap, även 18..30';
  @override
  String get searchHelpSort =>
      'i en egenskaps ordning; med minus de största först';
  @override
  String get searchHelpLinks => 'Har en länk till en annan anteckning';
  @override
  String get searchHelpType => 'Anteckningar av den typen';
  @override
  String get searchHelpLinksTo => 'Anteckningar som länkar till anteckningen';
  @override
  String get searchHelpNotes =>
      'OR förenar två ord eller två filter; mellan ett ord och ett filter är '
      'det bara ordet OR.';
  @override
  String get searchInFolderAction => 'Sök i den här mappen';
  @override
  String get searchRecentTitle => 'Senaste sökningar';
  @override
  String get searchSavedTitle => 'Sparade sökningar';
  @override
  String get searchRemoveRecent => 'Ta bort från senaste sökningar';
  @override
  String get searchSaveQuery => 'Spara den här sökningen';
  @override
  String get searchUnsaveQuery => 'Ta bort från sparade sökningar';
  @override
  String get searchSavedMoveToTop => 'Flytta högst upp';
  @override
  String get searchStop => 'Stoppa';
  @override
  String searchScanning(int scanned, int total) =>
      'Söker… $scanned av $total anteckningar';
  @override
  String searchShowingFirst(int shown, int total) =>
      'De första $shown av $total';
  @override
  String searchTasksAndEvents(int count) => 'Uppgifter och händelser · $count';
  @override
  String searchInBooks(int count) => 'I böcker · $count';
  @override
  String searchBookPage(String page) => 'Sida $page';
  @override
  String searchNotes(int count) => 'Anteckningar · $count';
  @override
  String searchMatches(int count) => count == 1 ? '1 träff' : '$count träffar';
  @override
  String searchMatchesAtLeast(int count) => '$count+ träffar';
  @override
  String get searchMatchesFurther => 'Träffar längre fram';
  @override
  String get searchLookingInIndex => 'Söker bland indexets ord…';
  @override
  String get searchInsideWords =>
      'Inga hela ord hittades — visar träffar inuti ord';
  @override
  String get searchNoWholeWords => 'Inga hela ord hittades';
  @override
  String get searchInsideWordsScan => 'Sök inuti ord (läser alla anteckningar)';
  @override
  String searchDidYouMean(String text) => 'Menade du $text?';
  @override
  String searchGoal(String scope) => 'Mål: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Ersätt…';
  @override
  String get replaceInNoteAction => 'Ersätt i den här anteckningen…';
  @override
  String get replaceInThisNote => 'Ersätt i den här anteckningen';
  @override
  String get replaceWithLabel => 'Ersätt med';
  @override
  String get replaceCaseSensitive => 'Skiftlägeskänsligt';
  @override
  String get replaceWholeWordsHint => 'bara exakta helt-ord-träffar ersätts';
  @override
  String get replaceConfirm => 'Ersätt';
  @override
  String get replaceCancel => 'Stäng';
  @override
  String get replaceUnavailable => 'Ersätt är inte tillgängligt just nu';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'varje förekomst av texten ersätts, även inuti ord';
  @override
  String get replaceRegexHint =>
      r'uttrycket läses rad för rad; $1 sätter in en grupp';
  @override
  String replaceRegexInvalid(String message) =>
      'Inget giltigt uttryck: $message';

  @override
  String get replaceRegexEmpty =>
      'Uttrycket kan matcha ingen text alls och skulle ersätta överallt: låt '
      'det matcha någon text';
  @override
  String replaceScopeCapped(int count) =>
      'i de första $count anteckningarna som hittats: förhandsvisningen '
      'slutar där, ersättningen når varje anteckning';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Sök i anteckning';
  @override
  String get editorFindHint => 'Sök';
  @override
  String get editorReplaceHint => 'Ersätt';
  @override
  String get editorFindCaseTooltip => 'Skiftlägeskänsligt';
  @override
  String get editorFindWholeWordTooltip => 'Hela ord';
  @override
  String get editorFindRegexTooltip => 'Reguljärt uttryck';
  @override
  String get editorFindInSelectionTooltip => 'I markeringen';
  @override
  String get editorFindPreserveCaseTooltip => 'Behåll skiftläge';
  @override
  String get editorFindInvalidPattern => 'Ogiltigt mönster';
  @override
  String get editorFindPreviousTooltip => 'Föregående träff';
  @override
  String get editorFindNextTooltip => 'Nästa träff';
  @override
  String get editorFindCloseTooltip => 'Stäng sök';
  @override
  String get readerFindListTooltip => 'Alla träffar';
  @override
  String get readerContentsFilter => 'Filtrera titlar';
  @override
  String get editorFindReplaceModeTooltip => 'Ersättningsläge';
  @override
  String get editorReplaceOneTooltip => 'Ersätt den här träffen';
  @override
  String get editorReplaceAllTooltip => 'Ersätt alla träffar';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Taggar';
  @override
  String get tagsTitle => 'Taggar';
  @override
  String get tagsEmpty =>
      'Inga taggar ännu — lägg till en #tag eller taggar i frontmatter';
  @override
  String get tagsBackTooltip => 'Tillbaka till sökning';
  @override
  String get tagsNotesEmpty => 'Inga anteckningar med den här taggen';
  @override
  String tagsNotesCapped(int limit) =>
      'Bara de första $limit listas — sök taggen för att begränsa';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Byt namn på tagg';
  @override
  String get tagRenameField => 'Nytt namn';
  @override
  String tagRenameCount(int notes) => '$notes anteckning(ar) skrivs om';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag finns redan: de två taggarna slås ihop';
  @override
  String get tagRenameMergeAction => 'Slå ihop';
  @override
  String get tagRenameInvalid =>
      'En tagg består av bokstäver, siffror, _ och -, med / mellan delarna';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Bytt namn till #$tag i $notes anteckning(ar)';
  @override
  String tagRenameFailed(int failed) => ' ($failed kunde inte skrivas)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Rubriken "$from" heter nu "$to": uppdatera länkarna i $notes '
      'anteckning(ar)?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings rubriker fick nya namn: uppdatera länkarna i $notes '
      'anteckning(ar)?';
  @override
  String get headingLinksUpdate => 'Uppdatera länkar';
  @override
  String headingLinksDone(int notes) =>
      'Länkar uppdaterade i $notes anteckning(ar)';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Omnämnanden utan länk';
  @override
  String get unlinkedMentionsEmpty =>
      'Ingen annan anteckning nämner denna utan länk';
  @override
  String get unlinkedMentionsLink => 'Länka';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Länken hittades inte';
  @override
  String get headingNotFoundTitle => 'Rubriken hittades inte';
  @override
  String get blockNotFoundTitle => 'Blocket hittades inte';
  @override
  String get ambiguousLinkTitle => 'Flera anteckningar matchar';
  @override
  String get linksToNoteTitle => 'Länkar till den här anteckningen';
  @override
  String get linksToNoteEmpty => 'Ingen anteckning länkar hit ännu';
  @override
  String get linksToNoteEmbed => 'inbäddad';
  @override
  String get linksToNoteFurther => 'Nämnd längre ner';
  @override
  String linksUpdating(int done, int total) =>
      'Uppdaterar länkar: $done av $total';
  @override
  String get openLinkFailed => 'Kunde inte öppna länken';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Anteckningen finns inte';
  @override
  String missingNoteDialogBody(String path) => 'Skapa „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Klart';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Alla datum';
  @override
  String get todoFilter => 'Filtrera';
  @override
  String get todoNoTokens => 'Inga token i den här listan';
  @override
  String get todoEmptyOpen => 'Inga pågående uppgifter ännu';
  @override
  String get todoEmptyFiltered => 'Inga uppgifter matchar';
  @override
  String get todoTitle => 'Att göra';
  @override
  String get todoAddTooltip => 'Lägg till uppgift';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt-formatet';
  @override
  String get todoHelpTooltip => 'Formatinformation';
  @override
  String get todoHelpIntro =>
      'Dina uppgifter är en vanlig textfil, en uppgift per rad. Niman '
      'skriver syntaxen åt dig, men ingenting göms: du kan redigera filen '
      'i valfri editor och Niman läser den igen.';
  @override
  String get todoHelpFilesTitle => 'De två filerna';
  @override
  String get todoHelpFilesBody =>
      'Öppna uppgifter ligger i todo.txt i roten av biblioteket. '
      'Slutför en och raden flyttas till done.txt, så att todo.txt hålls '
      'kort. Om en slutförd rad hamnar tillbaka i todo.txt arkiverar '
      'Niman den nästa gång den läser filerna.';
  @override
  String get todoHelpLineTitle => 'En rads anatomi';
  @override
  String get todoHelpLineBody =>
      'Allt före beskrivningen är valfritt och måste komma i denna '
      'ordning:';
  @override
  String get todoHelpDoneBody =>
      'Markerar uppgiften som klar. Niman lägger till den när du bockar i '
      'rutchen.';
  @override
  String get todoHelpPriority => '(A) till (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioritet. A är den högsta. Visas som en märke i listan.';
  @override
  String get todoHelpDatesBody =>
      'Slutdatum, sedan skapadatum. Med bara ett datum är det skapadatum, '
      'om raden inte börjar med x.';
  @override
  String get todoHelpTokensTitle => 'Projekt, kontexter och taggar';
  @override
  String get todoHelpTokensBody =>
      'Var som helst i beskrivningen blir ett ord med ett av dessa prefix '
      'en chip du kan filtrera på. Inget är fördefinierat: ett token finns '
      'så snart du skriver det.';
  @override
  String get todoHelpProjectBody =>
      'Vad uppgiften ingår i, till exempel +kök eller +examensarbete.';
  @override
  String get todoHelpContextBody =>
      'Var eller hur du kommer att göra den, till exempel @hemma eller '
      '@samtal.';
  @override
  String get todoHelpHashtagBody =>
      'En fri etikett, för allt det andra två inte täcker.';
  @override
  String get todoHelpTagsTitle => 'Datum och påminnelser';
  @override
  String get todoHelpTagsBody =>
      'De här är nyckel: värde-taggar. Niman skriver dem från '
      'uppgiftdialogen och läser dem var de än förekommer på raden.';
  @override
  String get todoHelpDueBody =>
      'Förfallsdatumet. Styrs av den färgade märken och datumfilterna.';
  @override
  String get todoHelpRemBody =>
      'När en avisering ska skickas, i din lokala tid. Den utlöses med '
      'skärmen avstängd och appen stängd.';
  @override
  String get todoHelpRemDesktop =>
      'På skrivbord måste Niman vara i gång när tiden är inne: påminnelsen '
      'visas medan appen är öppen, och ingenting utlöses när den är '
      'stängd.';
  @override
  String get todoHelpOtherBody =>
      'Bevaras exakt som skrivet, så att taggar från andra todo.txt-appar '
      'överlever en omväg. Niman agerar inte på dem, rec: included: en '
      'återkommande uppgift upprepas inte än.';
  @override
  String get todoHelpEditTitle => 'Redigering utanför Niman';
  @override
  String get todoHelpEditBody =>
      'En uppgift du inte rört skrivs tillbaka byte för byte, konstiga '
      'avstånd medräknade. Redigera en rad och Niman skriver om just den '
      'raden i sin kanoniska form och rör inte resten av filen.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Lägg till uppgift';
  @override
  String get todoEditTitle => 'Redigera uppgift';
  @override
  String get todoDescriptionHint => 'Beskrivning';
  @override
  String get todoCancel => 'Avbryt';
  @override
  String get todoSave => 'Spara';
  @override
  String get todoEditAction => 'Redigera';
  @override
  String get todoDeleteAction => 'Ta bort';
  @override
  String get todoSetDue => 'Ange förfallodag';
  @override
  String get todoDueTomorrow => 'I morgon';
  @override
  String get todoDueNextWeek => 'Om en vecka';
  @override
  String get todoPickDate => 'Välj ett datum…';
  @override
  String get todoQuickAddHint =>
      'Lägg till en uppgift — +projekt @kontext due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Över tid';
  @override
  String get todoDueToday => 'Idag';
  @override
  String get todoDueNext7 => 'Nästa 7 dagar';
  @override
  String get todoDueNoDate => 'Inget datum';
  @override
  String get todoSectionLater => 'Senare';
  @override
  String todoSectionPriority(String letter) => 'Prioritet $letter';
  @override
  String get todoSectionNoPriority => 'Ingen prioritet';
  @override
  String get todoClearFilters => 'Rensa';
  @override
  String todoFilteredCount(int shown, int total) => '$shown av $total';
  @override
  String todoFilterActive(int count) => 'Filtrera · $count';
  @override
  String todoDoneOn(String date) => 'Klart $date';
  @override
  String get todoRowDue => 'Förfällig';
  @override
  String get todoRowDueToday => 'Förfällig idag';
  @override
  String get todoSortTooltip => 'Sortera';
  @override
  String get todoSortDue => 'Förfallsdatum';
  @override
  String get todoSortPriority => 'Prioritet';
  @override
  String get todoSortCreation => 'Skapadatum';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Ingen';
  @override
  String get todoMorePriorities => 'Fler…';
  @override
  String get todoPriorityTitle => 'Prioritet';
  @override
  String get todoNoDueDate => 'Inget förfallsdatum';
  @override
  String get todoNoReminder => 'Ingen påminnelse';
  @override
  String get todoAddProject => '+ Projekt';
  @override
  String get todoAddContext => '@ Kontext';
  @override
  String get todoAddHashtag => '# Tagg';
  @override
  String get todoColumnProjects => 'Projekt';
  @override
  String get todoColumnContexts => 'Kontexter';
  @override
  String get todoColumnTags => 'Taggar';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Uppgiftspåminnelser';
  @override
  String get todoReminderChannelDescription =>
      'Schemalagda aviseringar för uppgifter med påminnelsestid.';
  @override
  String get todoReminderBody => 'Att-göra-påminnelse';
  @override
  String get todoReminderFallbackTitle => 'Uppgiftspåminnelse';
  @override
  String get todoReminderBlocked =>
      'Aviseringar är avstängda, så påminnelser visas inte.';
  @override
  String get todoReminderBattery =>
      'Batterioptimering är påslagen för Niman. Systemet kan låta appen '
      'sova och tappa väntande påminnelser.';
  @override
  String get todoReminderInexact =>
      'Den här enheten tillåter inte exakta alarmer, så en påminnelse kan '
      'komma flera minuter sent med skärmen avstängd.';
  @override
  String get reminderShowTokensTitle => 'Taggar i påminnelseaviseringar';
  @override
  String get reminderShowTokensSubtitle =>
      'Behåller +projekt, @kontext och #tag i aviseringen. När detta är av: '
      'bara uppgiftens text.';
  @override
  String get todoReminderFixAction => 'Öppna inställningar';
  @override
  String get todoReminderDismissAction => 'Ignorera';
  @override
  String get todoReminderDue => 'Förfällig';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Avbryt';
  @override
  String get actionDownload => 'Ladda ned';
  @override
  String get actionCreate => 'Skapa';
  @override
  String get actionNew => 'Ny';
  @override
  String get actionSave => 'Spara';
  @override
  String get actionClear => 'Rensa';
  @override
  String get actionChoose => 'Välj';
  @override
  String get actionDelete => 'Ta bort';
  @override
  String get actionRename => 'Byt namn';
  @override
  String get renameNameInvalid =>
      'Namnet innehåller ett tecken som filsystemet inte godtar.';
  @override
  String renameNameTaken(String name) => 'Mappen har redan ”$name”.';
  @override
  String get actionMove => 'Flytta';
  @override
  String get actionDuplicate => 'Duplicera';
  @override
  String get saveAndClose => 'Spara och stäng';
  @override
  String get closeUnsavedTitle => 'OSparade ändringar';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '“${names.first}” har ändringar som inte är sparade ännu. '
          'Spara dem innan stängning?';
    }
    return '${names.length} anteckningar har ändringar som inte är sparade '
        'ännu. Spara dem innan stängning?';
  }

  @override
  String get closeSaveFailed => 'Kunde inte spara; fortfarande öppen.';
  @override
  String get actionRestore => 'Återställ';
  @override
  String get actionEmpty => 'Töm';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Dölj sidopanelen';
  @override
  String get showSidebarTooltip => 'Visa sidopanelen';
  @override
  String get windowMinimizeTooltip => 'Minimera';
  @override
  String get windowMaximizeTooltip => 'Maximera';
  @override
  String get windowRestoreTooltip => 'Återställ';
  @override
  String get windowCloseTooltip => 'Stäng';
  @override
  String get tabFiles => 'Anteckningar';
  @override
  String get tabSearch => 'Sök';
  @override
  String get tabSettings => 'Inställningar';
  @override
  String get quickNoteTitle => 'Snabbanteckning';
  @override
  String get treeEmpty => 'Inga anteckningar ännu';
  @override
  String get railHidePlace => 'Dölj från fältet';
  @override
  String get emptyLibraryTitle => 'Det finns inget här än';
  @override
  String get emptyLibraryBody =>
      'Varje anteckning är en Markdown-fil i den mapp du valde.';
  @override
  String get emptyLibraryWrite => 'Skriv den första anteckningen';
  @override
  String get emptyLibraryWriteHint => 'Ge den ett namn och börja skriva';
  @override
  String get emptyLibraryImportFolderHint => 'Även ett Obsidian-valv';
  @override
  String get emptyLibraryImportNotion => 'Importera från Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Från den exporterade filen';
  @override
  String get selectANote => 'Välj en anteckning';
  @override
  String get showListTooltip => 'Visa lista';
  @override
  String get editRawTooltip => 'Redigera rå';

  @override
  String get sortLastModified => 'Senast ändrad';

  @override
  String get sortDateCreated => 'Skapad';

  @override
  String get sortSize => 'Storlek';

  @override
  String get sortAscending => 'Stigande';

  @override
  String get sortDescending => 'Fallande';
  @override
  String get viewList => 'Lista';
  @override
  String get viewGrid => 'Rutnät';
  @override
  String get viewGroup => 'Vy';
  @override
  String get folderUpTooltip => 'Upp (Alt+Upp)';
  @override
  String get breadcrumbMoreTooltip => 'Fler mappar';
  @override
  String get libraryCrumb => 'Bibliotek';
  @override
  String folderEmpty(String name) => 'Inget i $name ännu';
  @override
  String get folderEmptyHint =>
      'Tryck + för att skapa en anteckning eller mapp här.';
  @override
  String get newNoteTitle => 'Ny anteckning';
  @override
  String get newItemTooltip => 'Ny';
  @override
  String get closeMenuTooltip => 'Stäng';
  @override
  String get shellActionFailed => 'Åtgärden kunde inte slutföras';
  @override
  String get newFolderTitle => 'Ny mapp';
  @override
  String get newNoteSameFolder => 'Ny anteckning i samma mapp';
  @override
  String get newFromTemplateSameFolder => 'Ny från mall i samma mapp';
  @override
  String trashOriginalPath(String path) => 'låg i $path';
  @override
  String get trashOriginalRoot => 'var i bibliotekets rot';
  @override
  String trashItemCount(int count) => count == 1 ? '1 objekt' : '$count objekt';
  @override
  String get newNoteHere => 'Ny anteckning här';
  @override
  String get newAudioNoteHere => 'Ny röstanteckning här';
  @override
  String get newSlidesHere => 'Ny presentation här';
  @override
  String get newFlashcardsHere => 'Nya flashcards här';
  @override
  String get newFolderHere => 'Ny mapp här';
  @override
  String get newListNoteTitle => 'Ny listaanteckning';
  @override
  String get newListNoteDefault => 'Min lista';
  @override
  String get setAsQuickNote => 'Sätt som snabbanteckning';
  @override
  String get currentQuickNote => 'Aktuell snabbanteckning';
  @override
  String pinnedSectionCount(int count) => 'Fästa · $count';
  @override
  String get templateFolderTitle => 'Mallmapp';
  @override
  String get newFromTemplateTitle => 'Ny från mall';
  @override
  String get newFromTemplateHere => 'Ny från mall här';
  @override
  String get templateOpenFailed => 'Mallen kunde inte öppnas';
  @override
  String get templateFormTitle => 'Fyll i mallen';
  @override
  String get templateFormBacklink => 'Länkad från';
  @override
  String get templateFormNoNote => 'Ingen anteckning';
  @override
  String get templateFormPickNote => 'Välj anteckningen';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Mallplatshållare';
  @override
  String get templateHelpSubtitle =>
      'Datum, titel och övriga värden att fylla i';
  @override
  String get quickNoteSubtitle =>
      'Anteckningen som fliken Snabbanteckning öppnar';
  @override
  String get listFolderSubtitle => 'De nya uppgiftslistorna';
  @override
  String get templateFolderSubtitle => 'Källan till „Ny från mall“';
  @override
  String get attachmentsFolderSubtitle =>
      'Bilder och ljud infogade i en anteckning';
  @override
  String get templateHelpIntro =>
      'En mall är en vanlig anteckning med hål i. Att skapa en anteckning '
      'ur en kopierar texten och fyller hålen.';
  @override
  String get templateHelpUnknown =>
      'En platshållare Niman inte känner till lämnas exakt som skrivet, '
      'så ett stavfel syns i anteckningen i stället för att tyst äta en '
      'rad.';
  @override
  String get templateHelpValuesTitle => 'Värden';
  @override
  String get templateHelpTitleBody => 'Namnet anteckningen skapas med.';
  @override
  String get templateHelpDateBody =>
      'Idag, och klockan nu. Båda tar ett format: {{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Datum och klocka tillsammans.';
  @override
  String get templateHelpUuidBody =>
      'En ny identifierare, en annan vid varje förekomst.';
  @override
  String get templateHelpCounterBody =>
      'Ett tal som räknar upp per namn, bevarat över omstartar: den första '
      'anteckningen skriver 1, nästa 2. Samma namn i en anteckning skriver '
      'samma tal; kombinera med |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Sätter markören här när anteckningen skapas; markören själv '
      'skrivs inte. Första markören vinner, inga filter, bara nya '
      'anteckningar — och tangentbordet öppnas även med autofokus '
      'avstängt.';
  @override
  String get templateHelpDatesTitle => 'Att skriva ett datum';
  @override
  String get templateHelpDatesBody =>
      'De här står för delar av datumen i ett format. Allt annat är '
      'bokstavligt, och text i enkelcitat är också bokstavligt. Månads- '
      'och veckodagsnamn följer appens språk.';
  @override
  String get templateHelpYear => 'året: 2026, 26';
  @override
  String get templateHelpMonth => 'månaden: 03, 3, mars, mar';
  @override
  String get templateHelpDay => 'dagen: 09, 9, måndag, mån';
  @override
  String get templateHelpTime => 'timmar, minuter, sekunder';
  @override
  String get templateHelpWeek => 'ISO-vecka och kvartal: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filter';
  @override
  String get templateHelpFiltersBody =>
      'Ett värde kan följas av filter, tillämpade vänster till höger.';
  @override
  String get templateHelpCaseBody =>
      'Versaler, gemener och den första bokstaven i varje ord — ett ord '
      'du själv högbokstävat lämnas orört.';
  @override
  String get templateHelpSlugBody =>
      'Länkformen av texten, för att bygga en wikilänk.';
  @override
  String get templateHelpPadBody =>
      'Boka av ändarna; fylla med nollor till en bredd; använd ett '
      'alternativ när värdet är tomt.';
  @override
  String get templateHelpShiftBody =>
      'Flytta ett datum med dagar, veckor, månader eller år — nästa '
      'veckas föreläsning, förra månadens fil.';
  @override
  String get templateHelpSnapBody =>
      'Ställ in ett datum på början eller slutet av dess vecka, månad '
      'eller år.';
  @override
  String get templateHelpAskTitle => 'Att fråga dig något';
  @override
  String get templateHelpAskBody =>
      'Ett formulär visas innan anteckningen skapas, en ruta per fråga — '
      'och en för baklänken, när mallen vill ha en. Samma etikett två '
      'gånger är en fråga, och svaret fyller varje förekomst — mapp och '
      'filnamn medräknade.';
  @override
  String get templateHelpAskFieldBody =>
      'En ruta att skriva i; texten efter det andra kolontecknet är vad '
      'den börjar med.';
  @override
  String get templateHelpChoiceBody =>
      'Ett val ur en lista, separerat med kommas.';
  @override
  String get templateHelpWhereTitle => 'Vär anteckningen hamnar';
  @override
  String get templateHelpWhereBody =>
      'De här är inte text: de är instruktioner, och de bor i en niman: '
      'block i mallens egen frontmatter. Blocket lydnas och tas sedan '
      'bort, så det visas aldrig i anteckningen. Deras värden kan '
      'innehålla platshållare.';
  @override
  String get templateHelpFolderBody =>
      'Mappen anteckningen skapas i, skapas om den inte finns. Utan den '
      'landar anteckningen där du var.';
  @override
  String get templateHelpFilenameBody =>
      'Vad anteckningen heter. En mall som anger det här frågas inte om '
      'ett namn.';
  @override
  String get templateHelpAppendBody =>
      'Lägg till i anteckningen om den redan finns, i stället för att '
      'göra en andra. Det är det som gör en månad av möten till en fil.';
  @override
  String get templateHelpOpenBody =>
      'Vad som händer när anteckningen finns: editorn (standard), '
      'förhandsvisningen, eller ingenting — anteckningen arkiveras och du '
      'stannar där du var.';
  @override
  String get templateHelpAroundTitle => 'Var det kom ifrån';
  @override
  String get templateHelpParentBody =>
      'En anteckning du väljer i formuläret, som föreslår den på skärmen; '
      'skriv [[{{parent}}]] för en länk tillbaka.';
  @override
  String get templateHelpFolderValueBody => 'Mappen anteckningen hamnade i.';
  @override
  String get templateHelpProjectBody =>
      'Mappen för projektet där anteckningen skapas; tom utanför ett projekt.';
  @override
  String get templateHelpClipboardBody =>
      'Vad som ligger i klippbordet, och editorvalen när anteckningen '
      'startades från en.';
  @override
  String get templateHelpIncludeTitle => 'Återanvända ett stycke';
  @override
  String get templateHelpIncludeBody =>
      'Klistrar in en annan mall, så tio mallar kan dela en checklista. '
      'Den söks upp i mallmappen först, och .md kan utelämnas. Dens egna '
      'frågor går med i samma formulär.';
  @override
  String get templateHelpExampleTitle => 'Allt tillsammans';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ ingen mall “$path”';
  @override
  String includeCycle(String path) => '⚠ “$path” inkluderar sig själv';
  @override
  String includeTooDeep(String path) => '⚠ “$path” är för djupt nästlad';
  @override
  String get frontmatterTitle => 'Egenskaper';
  @override
  String get frontmatterPanelTitle => 'Egenskapspanel';
  @override
  String get frontmatterPanelSubtitle =>
      'Visar anteckningens egenskaper ovanför den. Stängt tills du '
      'öppnar det.';

  @override
  String get frontmatterPanelInSourceTitle => 'Egenskapspanel i källäge';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Visa det även ovanför källtexten, där frontmatter-blocket '
      'redan syns.';

  @override
  String get convertHtmlOnPasteTitle => 'Konvertera HTML vid inklistring';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Text som kopierats från en webbsida klistras in som Markdown. '
      'Kommandot ”Klistra in som Markdown” klistrar då in oformaterad '
      'text.';
  @override
  String get smartTypographyTitle => 'Smart typografi';
  @override
  String get smartTypographySubtitle =>
      'När du skriver blir raka citattecken typografiska efter '
      'anteckningens språk, -- ett tankstreck (en), --- ett långt '
      'tankstreck (em) och ... tre punkter. Aldrig i kod, formler '
      'eller egenskaper.';
  @override
  String get frontmatterShowRaw => 'Rå YAML';
  @override
  String get frontmatterShowFields => 'Fält';
  @override
  String get frontmatterAddField => 'Lägg till en egenskap';
  @override
  String get frontmatterNewField => 'Ny egenskap';
  @override
  String get frontmatterEditField => 'Redigera egenskap';
  @override
  String get frontmatterKeyLabel => 'Nyckel';
  @override
  String get frontmatterValueLabel => 'Värde';
  @override
  String get frontmatterTypeLabel => 'Typ';
  @override
  String get frontmatterListHint => 'Separera poster med kommatecken';
  @override
  String get frontmatterRemoveField => 'Ta bort egenskap';
  @override
  String get frontmatterNoFields => 'Inga egenskaper';
  @override
  String get frontmatterKeyUnavailable =>
      'Den här egenskapen finns redan och kan inte redigeras här.';
  @override
  String get frontmatterTypeText => 'text';
  @override
  String get frontmatterTypeNumber => 'tal';
  @override
  String get frontmatterTypeDate => 'datum';
  @override
  String get frontmatterTypeBoolean => 'booleskt';
  @override
  String get frontmatterTypeList => 'lista';
  @override
  String frontmatterInvalid(String reason) => 'Frontmatter inte läst: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatter för “$template” lästes inte, så mapp och filnamn gjorde '
      'ingenting: $reason';
  @override
  String get templatePickerTitle => 'Välj en mall';
  @override
  String templatePickerEmpty(String folder) =>
      'Inga mallar ännu. Lägg en anteckning i $folder/ och den blir en.';

  // Tree actions.
  @override
  String get actionPin => 'Fäst';
  @override
  String get actionUnpin => 'Lösen';
  @override
  String get pinToWidget => 'Fäst på startskärmswidget';
  @override
  String get pinnedForWidget =>
      'Fäst: placera nu Notis-widgeten på startskärmen';
  @override
  String get pinWidgetUnavailable =>
      'Startskärmswidgets är tillgängliga på Android';

  @override
  String get widgetOffTodo => 'Att göra är avstängt i det här biblioteket';
  @override
  String get widgetOffStudy => 'Studera är avstängt i det här biblioteket';
  @override
  String get widgetOffWidgets =>
      'Startskärmswidgets är avstängda i det här biblioteket';
  @override
  String get widgetOpenFeatures => 'Öppna funktioner';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Visa i filhanteraren';
  @override
  String get openInDefaultApp => 'Öppna i standardappen';
  @override
  String get newTab => 'Ny flik';
  @override
  String get launcherRecent => 'Senaste anteckningar';
  @override
  String get openNotesTooltip => 'Öppna anteckningar';
  @override
  String get closeTabTooltip => 'Stäng';
  @override
  String get openInNewTab => 'Öppna i ny flik';
  @override
  String get splitRight => 'Dela åt höger';
  @override
  String get splitDown => 'Dela nedåt';
  @override
  String get moveToOtherPane => 'Flytta till den andra rutan';
  @override
  String get openBeside => 'Öppna vid sidan';
  @override
  String get actionOpen => 'Öppna';
  @override
  String get revealInTree => 'Visa i trädet';
  @override
  String get closeAllNotes => 'Stäng alla';
  @override
  String get tabCloseOthers => 'Stäng andra';
  @override
  String get tabCloseToRight => 'Stäng till höger';
  @override
  String get copyPathAction => 'Kopiera sökväg';
  @override
  String get copyAsWikilinkAction => 'Kopiera som wikilänk';
  @override
  String get sidePanelTooltip => 'Visa eller dölj sidopanelen';
  @override
  String get historyAllVersions => 'Alla versioner';
  @override
  String get commandPaletteTitle => 'Kommandopalett';
  @override
  String get goToNoteTitle => 'Gå till anteckning';
  @override
  String get paletteGroupNote => 'Anteckning';
  @override
  String get paletteGroupEditor => 'Redigerare';
  @override
  String get paletteGroupView => 'Visning';
  @override
  String get paletteGroupLibrary => 'Bibliotek';
  @override
  String get paletteGroupGoTo => 'Gå till';
  @override
  String get appMenuTooltip => 'Meny';
  @override
  String get appMenuHelp => 'Hjälp';
  @override
  String get macMenuWindow => 'Fönster';
  @override
  String get paletteGroupJournal => 'Dagbok';
  @override
  String get journalToday => 'Dagens anteckning';
  @override
  String get journalPrevious => 'Föregående anteckning';
  @override
  String get journalNext => 'Nästa anteckning';
  @override
  String get commandNeedJournalEntry => 'Kräver en öppen dagboksanteckning';
  @override
  String journalCreateAsk(String day) =>
      'Det finns ingen anteckning för $day än. Skapa den?';
  @override
  String journalTemplateMissing(String path) =>
      'Dagboksmallen $path gick inte att läsa: anteckningen skapades utan den.';
  @override
  String get journalIntro =>
      'En anteckning per dag, skapad från en mall första gången du öppnar '
      'dagen. De här inställningarna följer med biblioteket.';
  @override
  String get journalFolderTitle => 'Dagboksmapp';
  @override
  String get journalFolderSubtitle => 'Var anteckningarna hamnar';
  @override
  String get journalEntryNameTitle => 'Anteckningens namn';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM eller M, DD eller D för datumet; / skapar en mapp; text inom '
      "'citattecken' står kvar som den är";
  @override
  String journalEntryNamePreview(String path) => 'Dagens anteckning: $path';
  @override
  String get journalEntryNameInvalid =>
      'Kräver YYYY, en månad (MM eller M) och en dag (DD eller D), och inget '
      'ett filnamn inte kan innehålla';
  @override
  String get journalTemplateTitle => 'Mall';
  @override
  String get journalTemplateSubtitle => 'Vad en ny anteckning börjar med';
  @override
  String get journalTemplateNone => 'Ingen: en rubrik med datumet';
  @override
  String get journalDayStartTitle => 'En ny dag börjar kl.';
  @override
  String get journalDayStartSubtitle =>
      'Uppe sent? Kl. 04:00 hör natten fortfarande till dagen innan';
  @override
  String get journalRecent => 'Senaste';
  @override
  String journalStreak(int days) => 'Svit i dagar: $days';
  @override
  String get journalOnThisDay => 'På den här dagen';
  @override
  String get journalWeeklyReview => 'Veckoöversikt';
  @override
  String get journalTasksDone => 'Slutförda uppgifter';
  @override
  String get journalWeekEmpty => 'Inget den här veckan';
  @override
  String get journalNoEntry => 'Ingen anteckning för den här dagen';
  @override
  String get journalOpenEntry => 'Öppna';
  @override
  String get journalNewEntry => 'Ny dagboksanteckning';
  @override
  String get journalShowCalendar => 'Visa kalendern';
  @override
  String get journalFabToday => 'Dagens dagboksanteckning';
  @override
  String get journalEvents => 'Händelser';
  @override
  String get journalDayEntry => 'Dagens anteckning';
  @override
  String get journalDayTasks => 'Dagens uppgifter';
  @override
  String journalWeek(int week) => 'Vecka $week';
  @override
  String journalDueOn(String day) => 'Förfaller $day';
  @override
  String get commandsTitle => 'Kommandon';
  @override
  String get commandsIntro =>
      'Kommandopaletten erbjuder bara de kommandon som kan köras där du är. '
      'Här är alla, och när vart och ett visas.';
  @override
  String get commandsKeysNote =>
      'Här ändras ingenting. Tangenterna är de som är inställda i '
      '”Tangentbordsgenvägar” och följer varje ändring där.';
  @override
  String get commandsOpenShortcuts =>
      'Ändra tangenter i ”Tangentbordsgenvägar”';
  @override
  String get commandsChangeKeyTooltip => 'Ändra i ”Tangentbordsgenvägar”';
  @override
  String get commandsSubtitle => 'Vad kommandopaletten kan köra, och när';
  @override
  String get keyboardShortcutsSubtitle =>
      'Ändra tangenterna för varje kommando';
  @override
  String get commandNeedNone => 'Alltid tillgängligt';
  @override
  String get commandNeedOpenNote => 'Kräver en öppen anteckning';
  @override
  String get commandNeedTextNote => 'Kräver en öppen textanteckning';
  @override
  String get commandNeedProseNote => 'Kräver en prosaanteckning';
  @override
  String get commandNeedWideWindow => 'Bara i brett fönster';
  @override
  String get commandNeedDesktop => 'Bara på datorn';
  @override
  String get commandNeedNotInZen => 'Inte i Zen-läge';
  @override
  String get commandNeedZenRoom => 'Dator, med en anteckning öppen i en flik';
  @override
  String get commandNeedPreview =>
      'Med förhandsgranskning på, i en textanteckning';
  @override
  String get commandNeedTwoEditors => 'Med båda redigerarna aktiverade';
  @override
  String get searchBoxLabel => 'Sök eller kör';
  @override
  String get searchCloseTooltip => 'Stäng sökningen';
  @override
  String get paletteAll => 'Alla';
  @override
  String get paletteShowAllBeside => 'Visa alla resultat bredvid';
  @override
  String get paletteShowAll => 'Visa alla resultat';
  @override
  String paletteNewNote(String text) => 'Ny anteckning ”$text”';
  @override
  String get paletteFilterFooter => 'tab för att filtrera';
  @override
  String get paletteHint => 'Sök anteckningar, uppgifter och kommandon';
  @override
  String get paletteNoResults => 'Inga träffar';
  @override
  String get paletteCommands => 'Kommandon';
  @override
  String get paletteNotes => 'Anteckningar';
  @override
  String get paletteFooter =>
      '↑↓ för att flytta · ↵ för att använda · esc för att stänga';
  @override
  String get paletteFooterTouch =>
      'Tryck för att använda · nålen håller den överst';
  @override
  String get palettePinned => 'Fästa';
  @override
  String get palettePin => 'Fäst';
  @override
  String get paletteUnpin => 'Lossa';
  @override
  String get palettePinFooter => 'alt+P för att fästa';
  @override
  String get spellCheckScanning => 'Kontrollerar anteckningen…';
  @override
  String get spellCheckAgain => 'Kontrollera igen';
  @override
  String spellCheckCapped(int count) =>
      'De första $count visas: rätta några och kontrollera igen för resten';
  @override
  String get dropHint =>
      'Släpp Markdown-filer för att öppna dem, eller en mapp för att '
      'importera den';
  @override
  String get dropNothing =>
      'Skrivbordet lämnade inte över några filer vid släppet.';
  @override
  String get importFolderAction => 'Importera';
  @override
  String get notionImportTitle => 'Importera Notion-export';
  @override
  String get notionImportFailed => 'Notion-exporten kunde inte importeras';
  @override
  String get icsImportTitle => 'Importera händelser från en .ics-fil';
  @override
  String get icsExportTitle => 'Exportera händelser som en .ics-fil';
  @override
  String icsImported(int count) => 'Importerade händelser: $count';
  @override
  String icsDuplicates(int count) => 'Redan i kalendern: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Återkommande händelser skrivna dag för dag: $events, som $lines '
      'händelser';
  @override
  String icsUnsupported(int count) =>
      'Återkommande händelser bara första dagen: $count';
  @override
  String icsSkipped(int count) => 'Utelämnade: $count';
  @override
  String get icsImportFailed => 'Filen kunde inte importeras';
  @override
  String icsExported(int count) => 'Exporterade händelser: $count';
  @override
  String get icsExportAll => 'Alla händelser';
  @override
  String get icsExportRange => 'Välj en period…';
  @override
  String get icsExportQuestion => 'Vilka händelser vill du exportera?';
  @override
  String dropRejected(String names) =>
      'Här öppnas bara Markdown-filer, EPUB-böcker och mappar: $names';
  @override
  String importFolderTitle(String name) => 'Importera ”$name”?';
  @override
  String importFolderBody(int count) =>
      'Dess Markdown-filer ($count) kopieras till en ny mapp i biblioteket. '
      'Mappen du släppte förblir som den är.';
  @override
  String importFolderDone(String folder) => 'Importerad till $folder';
  @override
  String importFolderEmpty(String name) => 'Inga Markdown-filer i $name';
  @override
  String get importFolderSettingsTitle => 'Importera en mapp';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Dess Markdown-filer ($notes) kopieras och webbsidorna ($pages) '
      'konverteras till anteckningar, i en ny mapp i biblioteket. Den '
      'ursprungliga mappen förblir som den är.';
  @override
  String get importFolderTooLarge =>
      'Den här mappen är för stor för att importeras';
  @override
  String get importFolderFailed => 'Mappen kunde inte importeras';
  @override
  String get importFolderReading => 'Läser mappen…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importerad till $folder (utelämnade filer: $count)';
  @override
  String get epubConvertCommand => 'Konvertera EPUB till Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Konvertera en EPUB till Markdown';
  @override
  String get epubConvertReading => 'Läser boken…';
  @override
  String get convertPerChapter => 'En anteckning per kapitel';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Anteckningar: $notes · mappar: $folders';
  @override
  String get convertOneNote => 'En anteckning';
  @override
  String get convertOneNoteDetail => 'Hela boken i en enda anteckning';
  @override
  String get convertInto => 'Till';
  @override
  String get convertTargetNote => 'Markdown-anteckning';
  @override
  String get convertStart => 'Konvertera';
  @override
  String convertProgress(int done, int total) => 'Skriver $done av $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Konverterad till $made (anteckningar: $notes, bilder: $pictures)';
  @override
  String get epubConvertProtected =>
      'Den här boken är skyddad (DRM): texten kan inte konverteras';
  @override
  String epubConvertNotABook(String name) => '”$name” är inte en läsbar EPUB';
  @override
  String get epubConvertTooLarge =>
      'Den här boken är för stor för att konverteras';
  @override
  String get addBookToLibrary => 'Lägg till i biblioteket';
  @override
  String addBookFailed(String name) =>
      'Det gick inte att lägga till $name i biblioteket';
  @override
  String get convertChapterName => 'Kapitel {n}';
  @override
  String get convertOpening => 'Försättsblad';
  @override
  String get convertContents => 'Innehåll';
  @override
  String get epubConvertPickTitle => 'Välj en EPUB att konvertera';
  @override
  String get htmlConvertCommand => 'Konvertera HTML till Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Konvertera en HTML-fil till Markdown';
  @override
  String get htmlConvertPickTitle => 'Välj en HTML-fil att konvertera';
  @override
  String get htmlConvertReading => 'Läser sidan…';
  @override
  String htmlConvertMany(int count) => 'HTML-filer: $count';
  @override
  String htmlConvertUnreadable(String name) => '”$name” kunde inte läsas';
  @override
  String get htmlConvertTooLarge =>
      'Den här sidan är för stor för att konverteras';
  @override
  String get htmlConvertCharset => 'Textkodningen för den här sidan stöds inte';
  @override
  String get htmlDropTitle => 'Vad ska göras med den släppta HTML-filen?';
  @override
  String get htmlDropConvertDetail =>
      'Gör en anteckning av sidan, med dess bilder';
  @override
  String get htmlDropAttach => 'Bifoga';
  @override
  String get htmlDropAttachDetail =>
      'Behåll filen vid den öppna anteckningen, som den är';
  @override
  String get htmlDropBoth => 'Bifoga och konvertera';
  @override
  String get htmlDropBothDetail =>
      'Behåll filen vid den öppna anteckningen och gör en anteckning av sidan';
  @override
  String get htmlDropNeedsNote =>
      'För att bifoga måste en anteckning vara öppen i biblioteket';
  @override
  String get openFileTitle => 'Öppna fil';
  @override
  String get outsideFileNote =>
      'Utanför bibliotek: sparas där den ligger, inte indexerad, ingen '
      'historik, länkar följs inte';
  @override
  String get typewriterOn => 'Slå på skrivmaskinsläge';
  @override
  String get typewriterOff => 'Slå av skrivmaskinsläge';
  @override
  String get typewriterTitle => 'Skrivmaskinsläge';
  @override
  String get formatNoteTitle => 'Städa upp i Markdown';
  @override
  String get formatNoteDone => 'Anteckningen städades.';
  @override
  String get exportTitle => 'Exportera';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Utanför appen';
  @override
  String get exportDestinationOutsideDetail =>
      'Sparas där du väljer, med systemets dialogruta';
  @override
  String get exportDestinationLibrary => 'In i biblioteket';
  @override
  String get exportDestinationLibraryDetail =>
      'Skrivs till en mapp i det här biblioteket';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Exportera ”$name” som $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Exportera';
  @override
  String get pdfPaperTitle => 'PDF-papper';
  @override
  String get pdfPaperSubtitle =>
      'Arket som en exporterad PDF skrivs ut på, för alla bibliotek';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Exporterat till $place';
  @override
  String exportFailed(Object error) => 'Exporten misslyckades: $error';
  @override
  String get exportSelectionName => 'Markering';
  @override
  String get exportLibraryTitle => 'Exportera bibliotek…';
  @override
  String get exportNoteTitle => 'Exportera anteckning…';
  @override
  String get exportNoteOpenOne => 'Öppna en anteckning för att exportera den';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Bok utan metadata';
  @override
  String get exportEpubNoIndex =>
      'Den här mappen har ingen index.md i roten. Boken får mappens '
      'namn och ingen författare, omslag eller serie.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md har ingen frontmatter. Boken får mappens namn och '
      'ingen författare, omslag eller serie.';
  @override
  String get exportAnyway => 'Exportera ändå';
  @override
  String get exportPdfPicture =>
      'PDF:en är en bild av sidorna; installera en webbläsare för valbar text.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF-motorn misslyckades ($reason): anteckningen ritades som '
      'en bild.';

  @override
  String get exportPdfNoEngineTitle => 'PDF som bild';

  @override
  String get exportPdfNoEngine =>
      'Ingen webbläsare hittades på den här datorn. Anteckningen '
      'ritas som en bild av sidorna: texten kan varken markeras '
      'eller sökas, och en lång anteckning tar längre tid.';
  @override
  String get lintFixAll => 'Rätta alla';
  @override
  String get lintTooLong =>
      'Den här anteckningen är för lång för att kontrolleras här.';
  @override
  String get formatNoteAlreadyTidy => 'Anteckningen var redan städad.';
  @override
  String get lintRulesTitle => 'Markdown-regler';
  @override
  String get lintRulesSubtitle =>
      'Vad städningen ordnar: tomma rader i listor, kryssrutor, mellanslag '
      'efter markören och kodblock.';
  @override
  String get lintRulesReset => 'Återställ standard';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Alla $all' : '$on av $all';
  @override
  String get lintRuleTightLists => 'Täta listor';
  @override
  String get lintRuleTaskMarker => 'Kryssrutor';
  @override
  String get lintRuleListSpacing => 'Listavstånd';
  @override
  String get lintRuleClosingFence => 'Stängning av kodblock';
  @override
  String get lintRuleFenceLanguage => 'Språk i kodblock';
  @override
  String get lintRuleJoinWrappedItems => 'Slå ihop radbrutna listpunkter';
  @override
  String get lintRuleJoinParagraphLines => 'Slå ihop radbrutna stycken';
  @override
  String get lintRuleSplitParagraphLines => 'Dela upp rader i stycken';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Gör tvingade radbrytningar till stycken';
  @override
  String get tidyOnCloseTitle => 'Städa upp i Markdown vid stängning';
  @override
  String get tidyOnCloseSubtitle =>
      'När du stänger en anteckning som du har redigerat städas dess '
      'Markdown upp som med kommandot ”Städa upp i Markdown”. Anteckningar '
      'större än 4 MB lämnas som de är.';
  @override
  String get typewriterSubtitle =>
      'Håll raden du skriver på mitt i redigeraren';
  @override
  String get zenMode => 'Zenläge';
  @override
  String get zoomIn => 'Zooma in';
  @override
  String get zoomOut => 'Zooma ut';
  @override
  String get zoomReset => 'Återställ zoom';
  @override
  String get zenModeEnter => 'Gå till zenläge';
  @override
  String get zenModeLeave => 'Lämna zenläge';
  @override
  String get keySpace => 'Blanksteg';
  @override
  String get keyEnter => 'Enter';
  @override
  String get keyTab => 'Tab';
  @override
  String get keyEscape => 'Esc';
  @override
  String get keyBackspace => 'Backsteg';
  @override
  String get keyDelete => 'Delete';
  @override
  String get keyArrowUp => 'Upp';
  @override
  String get keyArrowDown => 'Ned';
  @override
  String get keyArrowLeft => 'Vänster';
  @override
  String get keyArrowRight => 'Höger';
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
  String get shortcutNone => 'Inget kortkommando';
  @override
  String get shortcutRestoreDefaults => 'Återställ standard';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Sätta tillbaka alla kortkommandon som Niman levererar dem?';
  @override
  String get shortcutRevert => 'Tillbaka till standard';
  @override
  String get shortcutClear => 'Ta bort kortkommandot';
  @override
  String get shortcutCapturePrompt =>
      'Tryck på tangenterna. Även Esc och Tab fångas: Avbryt är vägen ut.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Lägg till Ctrl, Alt eller Meta: en tangent ensam är för att skriva.';
  @override
  String get shortcutMove => 'Flytta det';
  @override
  String get shortcutUseAnyway => 'Använd ändå';
  @override
  String get shortcutUndo => 'Ångra';
  @override
  String get shortcutRedo => 'Gör om';
  @override
  String shortcutCaptureTitle(String command) => 'Tangenter för $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys tillhör redan $other. Flytta hit? $other får inget kortkommando.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys är även $what i textfält och redigeraren. Där tar ditt kommando '
      'det.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys är även $what i textfält och redigeraren. Där tar denna '
      'markörtangent den.';
  @override
  String get openFileMissing =>
      'Den här anteckningens fil finns inte på disken';
  @override
  String get openFileFailed =>
      'Det gick inte att öppna anteckningen utanför Niman';
  @override
  String get attachmentUnreadable => 'Den här filen kunde inte visas.';
  @override
  String get attachmentMissing => 'Den här filen finns inte på disken.';
  @override
  String get attachmentOpenFailed =>
      'Det gick inte att öppna filen utanför Niman.';
  @override
  String get pictureEditAction => 'Rotera och beskär';
  @override
  String get pictureRotateLeft => 'Rotera åt vänster';
  @override
  String get pictureRotateRight => 'Rotera åt höger';
  @override
  String get pictureSaveCopy => 'Spara som kopia';
  @override
  String get pictureReplace => 'Ersätt originalet';
  @override
  String pictureSaved(String name) => 'Sparad som $name';
  @override
  String get pictureReplaced =>
      'Ersatt. Den gamla bilden ligger i papperskorgen.';
  @override
  String get pictureEditFailed => 'Bilden kunde inte sparas.';
  @override
  String get copyPlaceLink => 'Kopiera länk till det här stället';
  @override
  String get placeLinkCopied => 'Länk kopierad';
  @override
  String pdfPageLabel(String name, int page) => '$name, s. $page';
  @override
  String get annotationsFolderTitle => 'Mapp för annoteringar';
  @override
  String get annotationsFolderSubtitle =>
      'Anteckningar som annoterar en PDF eller en bok';
  @override
  String get captureFolderTitle => 'Mapp för webbklipp';
  @override
  String get captureFolderSubtitle =>
      'Webbsidor och citat sparade som nya anteckningar';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Exportmapp';
  @override
  String get exportOpensInSubtitle => 'Var en exports spara-dialog öppnas';
  @override
  String get exportOpensInSystem => 'Där systemet öppnar den';
  @override
  String get exportOpensInLibrary => 'Det här bibliotekets mapp';
  @override
  String get annotationNoteSuffix => 'Annotering';
  @override
  String get annotateAction => 'Annotera';
  @override
  String get annotationCommentHint => 'Din kommentar';
  @override
  String get annotationSaved => 'Annotering sparad';
  @override
  String get annotationOpenNote => 'Öppna anteckning';
  @override
  String get annotationFailed => 'Annoteringen kunde inte sparas';

  @override
  String get bookmarks => 'Bokmärken';

  @override
  String get bookmark => 'Bokmärke';

  @override
  String get bookmarkAdd => 'Sätt ett bokmärke här';

  @override
  String get bookmarkRemove => 'Ta bort bokmärket';

  @override
  String get bookmarkRemoved => 'Bokmärket har tagits bort';

  @override
  String get bookmarkFailed => 'Bokmärket kunde inte sparas';

  @override
  String get bookmarkNeedsLibrary =>
      'Lägg till i biblioteket för att spara bokmärken.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Läs i inkognitoläge';

  @override
  String get incognitoStop => 'Stäng av inkognitoläget';

  @override
  String get incognitoOn => 'Inkognito: läsplatsen sparas inte';

  @override
  String get incognitoTurnOff => 'Stäng av';

  @override
  String get incognitoAsk =>
      'Vill du gå tillbaka till den sparade platsen eller fortsätta härifrån? '
      'Om du fortsätter blir detta den sparade platsen.';

  @override
  String get incognitoGoBack => 'Gå tillbaka till den sparade platsen';

  @override
  String get incognitoGoOn => 'Fortsätt härifrån';

  @override
  String get bookmarksFilter => 'Filtrera bokmärken';

  @override
  String get bookmarksEmpty =>
      'Inga bokmärken än. Bokmärkesknappen sparar stället du läser.';

  @override
  String get bookmarkRename => 'Byt namn på bokmärket';

  @override
  String get movedToTrash => 'Flyttad till papperskorgen';
  @override
  String get movedMessage => 'Flyttad';
  @override
  String treeMarkedCount(int count) => 'Markerade: $count';
  @override
  String get holidaysTitle => 'Högtider';
  @override
  String get holidaysShownTitle => 'Högtidsdekorationer';
  @override
  String get holidaysShownSubtitle =>
      'En teckning på Hem på högtider, aldrig i anteckningarna';
  @override
  String get holidaysMotionTitle => 'Animering';
  @override
  String get holidaysMotionSubtitle => 'En gång om dagen, under tre sekunder';
  @override
  String get holidaysDaysTitle => 'Dagar';
  @override
  String get holidaysDaysSubtitle =>
      'Från början de som hör till ditt språk, välj en i taget';
  @override
  String holidaysDaysValue(int on, int all) => '$on av $all';
  @override
  String get holidaysForEveryone => 'För alla';
  @override
  String get holidaysForLanguage => 'För ditt språk';
  @override
  String get holidaysOthers => 'Övriga';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Nyår',
    Holiday.valentine => 'Alla hjärtans dag',
    Holiday.easter => 'Påsk',
    Holiday.bookDay => 'Världsbokdagen',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Jul',
    Holiday.epiphany => 'Trettondedagen',
    Holiday.lunarNewYear => 'Månnyåret',
    Holiday.carnival => 'Karneval',
    Holiday.firstMarch => 'Första mars (Mărțișor)',
    Holiday.midsummer => 'Midsommar',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Sankt Nikolaus',
  };
  @override
  String get treeBoxesTitle => 'Kryssrutor alltid synliga';
  @override
  String get treeBoxesSubtitle =>
      'En kryssruta i slutet av varje rad i fillistan markerar raden med ett '
      'klick; att öppna en anteckning behåller markeringarna. Bara på datorn.';
  @override
  String get selectRowAction => 'Markera';
  @override
  String get selectAllInFolderAction => 'Markera alla filer i mappen';
  @override
  String get deselectInFolderAction => 'Avmarkera filerna i mappen';
  @override
  String get selectionCloseTooltip => 'Avmarkera alla';
  @override
  String get deletedMessage => 'Togs bort';
  @override
  String deleteForeverConfirm(String name) => '$name tas bort permanent';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Ta bort den tillhörande anteckningen också'
      : 'Ta bort de $count tillhörande anteckningarna också';

  @override
  String get deleteFileOnly => 'Ta bort bara filen';
  @override
  String get chooseDestination => 'Välj mål';
  @override
  String get libraryRoot => 'Bibliotekets rot';
  @override
  String moveTitle(String name) => 'Flytta $name';
  @override
  String headingLevelLabel(int level) => 'Rubrik $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Ingen snabbanteckning ännu. Välj en befintlig anteckning, eller '
      'skapa en ny — snabbanteckningen öppnas här.';
  @override
  String get quickNoteChooseAction => 'Välj en anteckning…';
  @override
  String get quickNoteCreateAction => 'Skapa en ny anteckning…';
  @override
  String get quickNoteNewTitle => 'Ny snabbanteckning';
  @override
  String get quickNotePickerTitle => 'Välj snabbanteckning';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Ny mapp';
  @override
  String get folderPickerEmpty => 'Inga mappar ännu';
  @override
  String get folderPickerFilter => 'Filtrera mappar';
  @override
  String get listFolderTitle => 'Listmapp';
  @override
  String get attachmentsFolderTitle => 'Mapp för bilagor';

  // Trash (M1).
  @override
  String get trashEmpty => 'Papperskorgen är tom';
  @override
  String get trashFilterHint => 'Filtrera på namn';
  @override
  String get trashNoMatches => 'Inga träffar';
  @override
  String get trashEmptyAction => 'Töm papperskorgen';
  @override
  String get trashEmptyConfirm =>
      'Det här raderar allt i papperskorgen permanent, inklusive objekt '
      'Niman inte lagt dit.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name raderas permanent (ingen återställning)';
  @override
  String get trashDeletePermanently => 'Radera permanent';
  @override
  String get trashActionFailed =>
      'Anteckningen kunde inte återställas eller tas bort';
  @override
  String get trashEmptyFailed => 'Papperskorgen kunde inte tömmas';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Öppna en mapp med Markdown-anteckningar som bibliotek';
  @override
  String get openLibraryExisting => 'Öppna befintlig';
  @override
  String get openLibraryCreate => 'Skapa ny';
  @override
  String get openLibraryCreateTitle => 'Skapa nytt bibliotek';
  @override
  String get openLibraryFolderName => 'Mappnamn';
  @override
  String get openLibraryChooseFolder => 'Välj biblioteksmappen';
  @override
  String get openLibraryNoneInDocuments => 'Inget bibliotek här än: skapa ett.';
  @override
  String get openLibraryChooseParent => 'Välj mappen biblioteket ska skapas i';
  @override
  String get openLibraryUnsupported =>
      'Den mappen stöds inte. Välj en mapp i enhetens lagring.';
  @override
  String get indexingTitle => 'Indexerar…';
  @override
  String get indexingPartial =>
      'Indexeringen pågår fortfarande: resultaten kan vara ofullständiga.';
  @override
  String indexingCount(int done, int total) => '$done av $total anteckningar';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Dina bibliotek';
  @override
  String get libraryUnreachable => 'Onåbar';
  @override
  String get libraryOpenedToday => 'Öppnad idag';
  @override
  String get libraryOpenedYesterday => 'Öppnad igår';
  @override
  String libraryOpenedDaysAgo(int days) => 'Öppnad för $days dagar sedan';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Öppnad ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Öppen nu';
  @override
  String get switchLibraryTitle => 'Byt bibliotek';
  @override
  String get libraryForget => 'Glöm';
  @override
  String libraryForgetTitle(String name) => 'Glömma “$name”?';
  @override
  String get libraryForgetExplained =>
      'Den försvinner ur den här listan. Mappen, anteckningarna och '
      'biblioteksinställningarna i den rör inte, och att öppna den igen '
      'tar den tillbaka.';

  @override
  String get libraryForgetOpenExplained =>
      'Det här biblioteket är öppet nu: det stängs först och försvinner '
      'sedan från listan. Mappen, anteckningarna och '
      'biblioteksinställningarna i det lämnas orörda, och att öppna det '
      'igen för tillbaka det.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Bevilja filåtkomst';
  @override
  String get storageAccessNeeded =>
      'Niman kan inte läsa dina anteckningar utan “All filåtkomst”. '
      'Bevilja det för att öppna ett bibliotek.';
  @override
  String get storageAccessExplained =>
      'Niman läser dina anteckningar som vanliga filer, så Android behöver '
      'ge det åtkomst till alla filer. Inget laddas upp, och bara den '
      'biblioteksmapp du väljer läses.';
  @override
  String folderAccessDenied(Object error) =>
      'Systemet gav ingen åtkomst till mappen: $error';
  @override
  String folderPickFailed(Object error) => 'Kunde inte välja en mapp: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Bibliotekspath';
  @override
  String get reindexTitle => 'Indexera om nu';
  @override
  String get reindexDone => 'Omindexering klar';
  @override
  String get reindexFailed => 'Biblioteket kunde inte läsas igen';
  @override
  String get closeLibraryTitle => 'Stäng biblioteket';
  @override
  String get exportLogTitle => 'Exportera felsökningsloggen';
  @override
  String get exportLogSubtitle =>
      'Spara de registrerade händelserna till en fil du väljer';
  @override
  String get exportLogEmpty => 'Felsökningsloggbufferten är tom';
  @override
  String get quickNoteUnset => 'Inte satt ännu';
  @override
  String exportLogDone(Object target) =>
      'Felsökningsloggen exporterad till $target';
  @override
  String exportLogFailed(Object error) => 'Exporten misslyckades: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Ingen exakt helt-ord-träff på “$term” hittades';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Ersatte $occurrences förekomster av “$term” i $notes anteckningar';
  @override
  String replaceSkipped(int skipped) =>
      ' ($skipped öppna anteckningar hoppade över)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Ingen exakt helt-ord-träff på “$term” '
      '${only == null ? 'hittades' : 'hittad i $only'}';
  @override
  String get replaceScopeWholeLibrary => 'hela biblioteket';
  @override
  String replaceScopeNote(String note) => 'i $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'i 1 anteckning' : 'i $count anteckningar';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 anteckning kunde inte skrivas)'
      : ' ($count anteckningar kunde inte skrivas)';

  // About (issue #80).
  @override
  String get versionTitle => 'Version';
  @override
  String get changelogTitle => 'Ändringslogg';
  @override
  String get changelogEmpty => 'Inga ändringsloggsposter tillgängliga';
  @override
  String get changelogProjectsNotice =>
      'Projekt är under intensiv utveckling: hur de fungerar kan fortfarande '
      'ändras i kommande uppdateringar.';

  @override
  String changelogWhatsNew(String version) => 'Nytt i version $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historik';
  @override
  String get noteMenuTooltip => 'Anteckningsåtgärder';
  @override
  String get historyCurrentVersion => 'Aktuell version';
  @override
  String get historyCurrentSubtitle => 'Anteckningen som den är nu';
  @override
  String get historyToday => 'I dag';
  @override
  String get historyYesterday => 'I går';
  @override
  String get historyReasonSession => 'före redigering';
  @override
  String get historyReasonInterval => 'under redigering';
  @override
  String get historyReasonRestore => 'före återställning';
  @override
  String get historyReasonSync => 'före synk';
  @override
  String get historyReasonReplace => 'före ersättning';
  @override
  String get historyReasonExternal => 'ändrad utanför Niman';
  @override
  String get historyReasonUnknown => 'återfunnen';
  @override
  String get historySyncBase => 'synkbas';
  @override
  String get historyEmpty =>
      'Inga versioner än. Niman sparar en när du börjar redigera anteckningen '
      'och sedan högst en med några minuters mellanrum medan du skriver.';
  @override
  String historyKept(int kept, int limit) =>
      '$kept av $limit versioner sparade';
  @override
  String get historyBaseKept => 'Synkbasen sparas även utöver gränsen.';
  @override
  String get historyOff =>
      'Historiken är avstängd för det här biblioteket '
      '(Inställningar, Papperskorgen och kronologi).';
  @override
  String get historyKeepAction => 'Behåll den här versionen…';
  @override
  String get historyKeepTitle => 'Behåll versionen som';
  @override
  String historyKeptDone(String name) => 'Behölls som "$name"';
  @override
  String get historyReasonKept => 'behållen manuellt';
  @override
  String get historyKeptRelease => 'Behåll inte längre';
  @override
  String get historyCompareTooltip => 'Jämför två versioner';
  @override
  String get historyCompareAction => 'Jämför';
  @override
  String get historyComparePick => 'Välj två versioner att jämföra';
  @override
  String get historyCompareVersionsSubtitle =>
      'Vad som ändrats från den äldre till den nyare versionen';
  @override
  String get historyLoadFailed => 'Kunde inte läsa historiken';
  @override
  String get historyCompareSubtitle => 'Jämförd med den aktuella versionen';
  @override
  String get historyTabChanges => 'Ändringar';
  @override
  String get historyTabVersion => 'Version';
  @override
  String get historyNoChanges => 'Samma text som den aktuella versionen.';
  @override
  String get historyRestoreAction => 'Återställ den här versionen';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Återställa versionen från $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Den aktuella texten sparas först i historiken, så du kan alltid gå '
      'tillbaka.';
  @override
  String get historyRestoreConfirm => 'Återställ';
  @override
  String historyRestored(String when) => 'Versionen från $when återställdes';
  @override
  String get historyRestoreFailed => 'Kunde inte återställa versionen';
  @override
  String get actionUndo => 'Ångra';
  @override
  String diffLineRange(int start, int end) => 'Rader $start–$end';
  @override
  String diffLineSingle(int line) => 'Rad $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 oförändrad rad' : '$count oförändrade rader';
  @override
  String get historyTakeHunk => 'Återställ här';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Återställ 1 ändring' : 'Återställ $count ändringar';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'De valda ändringarna går tillbaka till den här versionens text. '
      'Anteckningen som den är nu sparas först som en version, så du kan ångra '
      'det.';
  @override
  String get historyNoteChangedReloaded =>
      'Anteckningen ändrades medan du var här — jämförelsen har uppdaterats.';
  @override
  String get historyVersionsTitle => 'Versioner att spara';
  @override
  String get historyVersionsSubtitle => 'För varje anteckning';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Inga' : '$count';
  @override
  String get historyIntervalTitle => 'Ny version högst var';
  @override
  String get historyIntervalSubtitle =>
      'Medan du skriver; när du börjar redigera en anteckning sparas alltid en';
  @override
  String get historyIntervalOff => 'Inga versioner sparas';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transkribering';
  @override
  String get transcriptionModelTitle => 'Modell';
  @override
  String get transcriptionModelNone => 'Ingen';
  @override
  String get transcriptionLanguageTitle => 'Språk';
  @override
  String get transcriptionLanguageSubtitle =>
      'Språket som talas i dina inspelningar. Att ange det är mer exakt än '
      'att låta det identifieras.';
  @override
  String transcriptionLanguageApp(String language) =>
      'Samma som appen ($language)';
  @override
  String get transcriptionLanguageDetect => 'Identifiera automatiskt';
  @override
  String get transcriptionModelsTitle => 'Transkriberingsmodeller';
  @override
  String transcriptionModelsUsed(String size) => '$size används';
  @override
  String get transcriptionModelsInstalled => 'Nedladdade';
  @override
  String get transcriptionModelsDownloading => 'Laddas ned';
  @override
  String get transcriptionModelsAvailable => 'Tillgängliga';
  @override
  String get transcriptionModelsFooter =>
      'Modellerna ligger i appens lagring på den här enheten. De kopieras '
      'inte till biblioteket och synkas inte.';
  @override
  String get transcriptionModelDefault => 'Standard';
  @override
  String get transcriptionModelSlow => 'Långsam';
  @override
  String get transcriptionModelHintTiny => 'Snabbast, minst exakt';
  @override
  String get transcriptionModelHintBase =>
      'Bra balans mellan hastighet och precision';
  @override
  String get transcriptionModelHintSmall => 'Mer exakt, ungefär 3× långsammare';
  @override
  String get transcriptionModelHintMedium =>
      'Mycket exakt, långsam på en telefon';
  @override
  String get transcriptionModelHintLarge => 'Mest exakt, kräver mycket minne';
  @override
  String transcriptionModelDeleteTitle(String model) =>
      'Ta bort modellen $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Det frigör $size. Du kan ladda ned modellen igen senare.';
  @override
  String get downloadFailed =>
      'Nedladdningen misslyckades. Kontrollera anslutningen och försök igen.';
  @override
  String get actionRetry => 'Försök igen';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Anslutningen bröts, försöker igen…';
  @override
  String downloadPaused(String progress) => 'Pausad vid $progress';
  @override
  String get actionResume => 'Återuppta';
  @override
  String get audioTranscribe => 'Transkribera';
  @override
  String get audioTrim => 'Trimma';
  @override
  String get audioTrimWavOnly => 'Bara WAV-klipp kan trimmas';
  @override
  String get audioTrimFailed => 'Klippet kunde inte trimmas.';
  @override
  String get audioTrimReplaced =>
      'Ersatt. Det gamla klippet ligger i papperskorgen.';
  @override
  String get audioTranscriptNote => 'Spara transkriptionen som en anteckning';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name finns redan. Vill du ersätta den?';
  @override
  String get audioTranscriptNoteFailed => 'Anteckningen kunde inte sparas.';
  @override
  String get audioTranscribeUnsupported =>
      'Endast WAV-inspelningar på den här enheten';
  @override
  String get transcriptionQueued => 'I kö';
  @override
  String get transcriptionPreparing => 'Förbereder ljudet…';
  @override
  String transcriptionRunning(int percent) => 'Transkriberar… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Laddar ned $model · $percent %';
  @override
  String get transcriptionSaved =>
      'Transkriberingen lades till i beskrivningen';
  @override
  String get transcriptionNoSpeech =>
      'Inget tal kändes igen i den här inspelningen';
  @override
  String get transcriptionFailed => 'Transkriberingen misslyckades';
  @override
  String get transcriptionPickModelTitle => 'Välj en modell';
  @override
  String get transcriptionPickModelBody =>
      'Transkriberingen sker på den här enheten och inspelningen laddas '
      'aldrig upp. Modellen laddas ned en gång.';
  @override
  String get transcriptionPickModelAction => 'Ladda ned och transkribera';
  @override
  String get transcriptionModelRecommended => 'Rekommenderad';
  @override
  String get transcriptionExistingTitle =>
      'Inspelningen har redan en beskrivning';
  @override
  String get transcriptionExistingBody =>
      'Ersätta den med transkriberingen, eller lägga till transkriberingen '
      'under?';
  @override
  String get transcriptionAppend => 'Lägg till under';
  @override
  String get transcriptionReplace => 'Ersätt';
  @override
  String get settingsSectionSync => 'Synkronisering';
  @override
  String get syncNotConfigured => 'Inte konfigurerad för det här biblioteket';
  @override
  String get syncNeverSynced => 'Aldrig synkat';
  @override
  String syncLastSynced(String when) => 'Synkat $when';
  @override
  String get syncRunning => 'Synkar…';
  @override
  String syncScreenSubtitle(String library) => 'Bibliotek $library';
  @override
  String get syncUrlLabel => 'Mappens adress';
  @override
  String get syncUrlRequired => 'Ange serverns adress';
  @override
  String get syncUrlHint =>
      'Mappen måste finnas. Kopiera adressen så som servern '
      'visar den.';
  @override
  String get syncBackendWebdav => 'WebDAV-server';
  @override
  String get syncBackendFolder => 'Lokal mapp';
  @override
  String get syncFolderLabel => 'Mapp';
  @override
  String get syncFolderChoose => 'Välj en mapp…';
  @override
  String get syncFolderHint =>
      'En mapp på den här enheten som ett annat verktyg håller synkroniserad — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Biblioteket synkroniseras '
      'med den som med en server.';
  @override
  String get syncFolderRequired => 'Välj en mapp först';
  @override
  String get syncHttpWarning =>
      'Okrypterad anslutning: okej via VPN eller i ditt lokala '
      'nätverk.';
  @override
  String get syncUserLabel => 'Användare';
  @override
  String get syncUserHint =>
      'Lämna tomt om servern inte kräver inloggningsuppgifter.';
  @override
  String get syncPasswordLabel => 'Lösenord';
  @override
  String get syncPasswordHint =>
      'Sparas i enhetens nyckelring, aldrig i bibliotekets filer.';
  @override
  String get syncPasswordKeepHint =>
      'Lämna tomt för att behålla det sparade lösenordet.';
  @override
  String get syncShowPassword => 'Visa lösenord';
  @override
  String get syncHidePassword => 'Dölj lösenord';
  @override
  String get syncTestAction => 'Testa anslutningen';
  @override
  String get syncTesting => 'Testar…';
  @override
  String get syncRetargetWarning =>
      'Med en ny adress eller användare börjar nästa synk om som '
      'en första synk.';
  @override
  String get syncTestOk => 'Anslutningen fungerar';
  @override
  String get syncModeFull => 'Fullständigt läge';
  @override
  String get syncModeCompatible => 'Kompatibelt läge';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Läsa, skriva och ta bort';
  @override
  String get syncCapEtags => 'Filfingeravtryck (ETag)';
  @override
  String get syncCapNoEtags => 'Inga filfingeravtryck (ETag)';
  @override
  String get syncCapNoEtagsDetail =>
      'Jämför storlek och datum; laddar ner igen vid tvekan';
  @override
  String get syncCapGuarded => 'Skyddade skrivningar';
  @override
  String get syncCapUnguarded => 'Oskyddade skrivningar';
  @override
  String get syncCapUnguardedDetail =>
      'Kontrollerar filen på servern precis innan den skrivs';
  @override
  String get syncCapMove => 'Byter namn utan att ladda upp igen';
  @override
  String get syncCapNoMove => 'Inga namnbyten på servern';
  @override
  String get syncCapNoMoveDetail =>
      'Ett namnbyte blir en borttagning och en ny uppladdning';
  @override
  String get syncCompatibleNote =>
      'I kompatibelt läge fungerar synken likadant, med några '
      'fler anrop.';
  @override
  String get syncTestInvalidUrl => 'Ogiltig adress';
  @override
  String get syncTestInvalidUrlHint =>
      'Ange en adress med http:// eller https://, utan användare '
      'eller lösenord i den.';
  @override
  String get syncTestOffline => 'Servern kan inte nås';
  @override
  String get syncTestOfflineHint =>
      'Är VPN på? En adress som 10.x eller 192.168.x fungerar '
      'bara från samma nätverk.';
  @override
  String get syncTestAuth => 'Användare eller lösenord avvisades';
  @override
  String get syncTestAuthHint => 'Kontrollera dem och testa igen.';
  @override
  String get syncTestNotFound => 'Mappen finns inte';
  @override
  String get syncTestNotFoundHint =>
      'Skapa den på servern eller rätta adressen.';
  @override
  String get syncTestUnsupported => 'Inte en WebDAV-mapp';
  @override
  String get syncTestUnsupportedHint => 'Servern svarar, men inte som WebDAV.';
  @override
  String get syncTestFailed => 'Testet fungerade inte';
  @override
  String get syncSaveFailed =>
      'Inställningarna sparades inte: lösenordet kunde inte sparas här.';
  @override
  String get syncTestCertificate => 'Certifikatet är inte betrott';
  @override
  String get syncTestCertificateHint =>
      'Certifikatet kan inte verifieras. Lita bara på det om dess '
      'fingeravtryck stämmer med det servern visar.';
  @override
  String get syncCertTrustTitle => 'Lita på detta certifikat?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Certifikatet för $host kan inte '
      'verifieras.\n\nSHA-256-fingeravtryck:\n$fingerprint\n\nLita på '
      'det bara om det är certifikatet du förväntar dig. Niman '
      'accepterar bara det här certifikatet för den här destinationen, '
      'och inga andra.';
  @override
  String get syncCertTrustAction => 'Lita på detta certifikat';
  @override
  String get syncCertTrustedTitle => 'Certifikatet är betrott';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Glöm detta certifikat?';
  @override
  String get syncCertForgetBody =>
      'Den här destinationen testas mot enhetens certifikatarkiv igen, och ett '
      'självsignerat certifikat måste bekräftas en gång till. Inget annat '
      'ändras.';
  @override
  String get syncCertForgetAction => 'Glöm';
  @override
  String get syncNowAction => 'Synka nu';
  @override
  String get syncSectionServer => 'Server';
  @override
  String get syncServerRow => 'Adress, användare och lösenord';
  @override
  String get syncRetestTitle => 'Testa servern igen';
  @override
  String syncProbedAgo(String when) => 'Senaste test $when';
  @override
  String get syncDisconnectTitle => 'Koppla från det här biblioteket';
  @override
  String get syncDisconnectSubtitle => 'Filerna finns kvar här och på servern';
  @override
  String get syncDisconnectConfirmTitle => 'Koppla från synken?';
  @override
  String get syncDisconnectConfirmBody =>
      'Det här biblioteket slutar synkas på den här enheten. '
      'Ingen fil tas bort, varken här eller på servern. Om du '
      'ansluter det igen börjar den första synken om.';
  @override
  String get syncDisconnectConfirm => 'Koppla från';
  @override
  String get syncFirstTitle => 'Första synken';
  @override
  String get syncFirstIntro =>
      'Jag jämförde biblioteket med mappen på servern:';
  @override
  String get syncFirstUpload => 'Att ladda upp';
  @override
  String get syncFirstDownload => 'Att ladda ner';
  @override
  String get syncFirstBoth => 'På båda sidor';
  @override
  String get syncFirstBothHint =>
      'Identiska: ingen överföring. Olika: att lösa';
  @override
  String get syncFirstNoDelete =>
      'Den första synken tar inte bort något, varken här eller '
      'på servern.';
  @override
  String get syncStartAction => 'Starta';
  @override
  String syncMassTrashTitle(int count) => count == 1
      ? 'Flytta 1 fil till papperskorgen?'
      : 'Flytta $count filer till papperskorgen?';
  @override
  String syncMassTrashBody(int count, int total) =>
      '$count av de $total synkade filerna saknas på servern. '
      'Det betyder oftast en felaktig adress, en NAS-disk som '
      'inte är monterad eller en mapp som tömts av misstag.';
  @override
  String get syncMassTrashHint =>
      'Om du verkligen tog bort dem på en annan enhet, bekräfta: '
      'här hamnar de i papperskorgen.';
  @override
  String get syncMassTrashConfirm => 'Flytta till papperskorgen';
  @override
  String syncMassDeleteTitle(int count) => count == 1
      ? 'Ta bort 1 fil från servern?'
      : 'Ta bort $count filer från servern?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      '$count av de $total synkade filerna saknas här. Om du '
      'inte tog bort dem, avbryt och kontrollera '
      'biblioteksmappen.';
  @override
  String get syncMassDeleteConfirm => 'Ta bort från servern';
  @override
  String get syncStageConnecting => 'Ansluter till servern…';
  @override
  String get syncStageComparing => 'Jämför med servern…';
  @override
  String syncStageApplying(int done, int total) => 'Synkar · $done av $total';
  @override
  String get syncStatusWarnings => 'Synkat med varningar';
  @override
  String syncConflictsHeader(int count) =>
      'Ändrade här och på servern · $count';
  @override
  String get syncConflictHint => 'Ingen av versionerna har rörts';
  @override
  String get syncResolveAction => 'Lös';
  @override
  String syncFailuresHeader(int count) => 'Inte synkade · $count';
  @override
  String get syncFailuresHint => 'Försöker igen vid nästa synk';
  @override
  String get syncAbortAuth => 'Servern avvisade lösenordet';
  @override
  String get syncAbortMissingPassword => 'Inget sparat lösenord';
  @override
  String get syncAbortOffline => 'Servern kan inte nås';
  @override
  String get syncAbortRemoteMissing => 'Mappen på servern finns inte längre';
  @override
  String get syncAbortUnsupported => 'Servern fungerar inte längre som WebDAV';
  @override
  String get syncAbortFailed => 'Synken fungerade inte';
  @override
  String get syncAbortNotConfirmed => 'Synken avbröts';
  @override
  String get syncAbortNothingTouched =>
      'Ingen fil har rörts. Dina ändringar finns kvar här till '
      'nästa lyckade synk.';
  @override
  String syncLastSuccess(String when) => 'Senaste lyckade synk $when';
  @override
  String get syncNoSuccessYet => 'Ingen lyckad synk än';
  @override
  String get syncUpdatePasswordAction => 'Uppdatera lösenord';
  @override
  String get syncRetryAction => 'Försök igen';
  @override
  String get syncOpenSettingsAction => 'Inställningar';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Synkat · 1 fil som tagits bort på annat håll ligger i '
            'papperskorgen'
      : 'Synkat · $count filer som tagits bort på annat håll '
            'ligger i papperskorgen';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Synkat · 1 konflikt att lösa'
      : 'Synkat · $count konflikter att lösa';
  @override
  String get syncShowAction => 'Visa';
  @override
  String get syncConflictTitle => 'Lös konflikt';
  @override
  String get syncConflictBinary =>
      'Inte en textfil: välj vilken kopia du vill behålla.';
  @override
  String get syncConflictKeepNote =>
      'Kopian du inte behåller finns kvar i anteckningens '
      'historik.';
  @override
  String get syncKeepLocal => 'Behåll den här enhetens';
  @override
  String get syncKeepRemote => 'Behåll serverns';
  @override
  String get syncConflictLoadFailed => 'Kunde inte läsa båda versionerna';
  @override
  String get syncResolveFailed => 'Kunde inte lösa konflikten';
  @override
  String get syncResolved => 'Konflikten är löst';
  @override
  String get syncConflictMoved =>
      'En av versionerna har ändrats under tiden: konflikten har lästs in '
      'igen, välj igen.';
  @override
  String get syncSectionWhen => 'När det ska synkas';
  @override
  String get syncAutoTitle => 'Automatiskt';
  @override
  String get syncAutoSubtitle =>
      'Efter ändringar, vid öppning och med jämna mellanrum';
  @override
  String get syncIntervalTitle => 'Intervall för serverkontroll';
  @override
  String get syncIntervalSubtitle => 'Bara medan appen är öppen';
  @override
  String get syncIntervalDialogBody =>
      'För att se ändringar från andra enheter medan appen är öppen. Med '
      '”Aldrig” bara efter ändringar och vid öppning.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minut' : '$count minuter';
  @override
  String get syncIntervalNever => 'Aldrig';
  @override
  String get syncWifiOnlyTitle => 'Bara via wifi';
  @override
  String get syncWifiOnlySubtitle => 'På mobildata synkas det bara manuellt';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 ändring väntar' : '$count ändringar väntar';
  @override
  String syncRetryIn(String wait) => 'nytt försök om $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Väntar på wifi';
  @override
  String get syncWaitingForNetwork => 'Väntar på anslutning';
  @override
  String get syncMobileDataHint => '”Synka nu” använder ändå mobildata.';
  @override
  String get syncQueueKeptHint =>
      'Ändringarna finns kvar här, även om du stänger appen, och skickas av '
      'sig själva när servern svarar.';
  @override
  String get syncAutoPaused => 'Automatisk synk pausad';
  @override
  String get syncPausedAuthHint =>
      'Den återupptas när du uppdaterar lösenordet eller synkar manuellt.';
  @override
  String get syncPausedServerHint =>
      'Den återupptas när du rättar adressen eller synkar manuellt.';
  @override
  String get syncPausedConfirmHint =>
      '”Synka nu” visar vad som skulle tas bort och frågar först.';
  @override
  String get syncNeedsConfirmation => 'Väntar på din bekräftelse';
  @override
  String get syncMergeIntro =>
      'Ändringar som inte överlappar är redan sammanfogade; välj vad du vill '
      'behålla där de överlappar.';
  @override
  String get syncMergeClean =>
      'De två versionerna sammanfogas av sig själva: inget överlappar.';
  @override
  String get syncMergeNoBase =>
      'Det finns ingen gemensam version att sammanfoga från: där de två '
      'kopiorna skiljer sig väljer du.';
  @override
  String syncMergeOverlap(int index, int total) => 'Överlapp $index av $total';
  @override
  String get syncMergeFromLocal => 'Från den här enheten';
  @override
  String get syncMergeFromRemote => 'Från servern';
  @override
  String get syncMergeRemovedLines => 'Rader borttagna';
  @override
  String get syncMergeAbsentLines => 'Inte i den här kopian';
  @override
  String get syncMergeKeepLocal => 'Mina';
  @override
  String get syncMergeKeepRemote => 'Serverns';
  @override
  String get syncMergeKeepBoth => 'Båda';
  @override
  String get syncMergeSave => 'Spara sammanfogningen';
  @override
  String get syncMergeKeepWhole => 'Eller behåll en hel kopia';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Hoppa över';
  @override
  String get welcomeNext => 'Nästa';
  @override
  String get welcomeBack => 'Tillbaka';
  @override
  String get welcomeStart => 'Börja skriva';
  @override
  String get welcomeClose => 'Stäng';
  @override
  String get welcomeNotesTitle => 'Dina anteckningar är filer';
  @override
  String get welcomeNotesBody =>
      'En anteckning är en .md-fil, i mappar du väljer. Inget konto och '
      'inget eget format: de är dina även utan Niman, och synkroniseras '
      'med din egen server.';
  @override
  String get welcomeModesTitle => 'Skriv som du vill';
  @override
  String get welcomeModesBody =>
      'Se anteckningen formaterad medan du skriver, eller skriv dess '
      'Markdown. Med [[ länkar du en annan anteckning; formler och '
      'diagram ritar sig själva.';
  @override
  String get welcomeKindsTitle => 'En anteckning kan vara mer';
  @override
  String get welcomeKindsBody =>
      'En inköpslista, en tavla, en bunt flashcards, en presentation. '
      'Bara vyn ändras: filen är fortfarande en anteckning.';
  @override
  String get welcomeWorkTitle => 'Ta dig an något stort';
  @override
  String get welcomeWorkBody =>
      'Ett projekt håller ihop en roman, en kurs, en avhandling eller en '
      'programvara. På en whiteboard lägger du ut anteckningar och '
      'bilder och binder ihop dem med pilar.';
  @override
  String get welcomeReadTitle => 'Läs och studera';
  @override
  String get welcomeReadBody =>
      'PDF:er, böcker och serier öppnas där du slutade. Det du markerar '
      'hamnar i en anteckning och kan bli flashcards att repetera.';
  @override
  String get welcomeDaysTitle => 'Håll koll på dina dagar';
  @override
  String get welcomeDaysBody =>
      'Uppgifter med förfallodatum och påminnelser, en anteckning om '
      'dagen i dagboken, händelser i kalendern. Hem samlar det du '
      'behöver i dag.';
  @override
  String get welcomeQuestionTitle => 'Har du skrivit Markdown förut?';
  @override
  String get welcomeQuestionNote =>
      'Detta avgör bara hur appen startar. Du kan slå på eller av '
      'vilken redigerare som helst i Inställningar → Redigerare när '
      'som helst.';
  @override
  String get welcomeAnswerNone => 'Aldrig';
  @override
  String get welcomeAnswerNoneHint =>
      'Live-redigeraren, och Markdown-källan erbjuds inte förrän du '
      'slår på den.';
  @override
  String get welcomeAnswerSome => 'Lite';
  @override
  String get welcomeAnswerSomeHint =>
      'Live-redigeraren öppnar anteckningar; Markdown-källan är en '
      'växel bort.';
  @override
  String get welcomeAnswerFluent => 'Hela tiden';
  @override
  String get welcomeAnswerFluentHint => 'Markdown-källan, som appen kommer.';
  @override
  String get welcomeTourOffer => 'Visa mig runt i appen';
  @override
  String get welcomeTourOfferNote =>
      'Rundturen börjar när ditt första bibliotek är öppet, och '
      'pekar på de riktiga kontrollerna.';
  @override
  String get welcomeDeckCommand => 'Vad Niman kan';
  @override
  String get welcomeTourCommand => 'Ta rundturen';
  @override
  String get tourDone => 'Klar';
  @override
  String get tourOfferTitle => 'Ska jag visa dig runt?';
  @override
  String get tourOfferBody =>
      'Några steg genom appen, som pekar på de riktiga '
      'kontrollerna. Du kan stanna vid vilket steg som helst och '
      'fortsätta senare från kommandopaletten.';
  @override
  String get tourOfferYes => 'Visa mig';
  @override
  String get tourOfferNo => 'Inte nu';
  @override
  String get tourTreeTitle => 'Ditt bibliotek';
  @override
  String get tourTreeBody =>
      'Det här är mappen du valde, mapp för mapp. Allt du gör med '
      'en fil utanför Niman dyker upp här så fort den landar.';
  @override
  String get tourCreateTitle => 'Skapa en anteckning';
  @override
  String get tourCreateBody =>
      'Anteckningar, listor, röstanteckningar, mallar, mappar och '
      'snabbanteckningen börjar alla här.';
  @override
  String get tourNoteTitle => 'En anteckning i taget';
  @override
  String get tourNoteBody =>
      'Anteckningen på skärmen; de du öppnat stannar i flikar '
      'ovanför, och en andra panel kan öppnas bredvid i ett brett '
      'fönster.';
  @override
  String get tourModesTitle => 'Tre sätt att skriva';
  @override
  String get tourModesBody =>
      'Skriv Markdown-källan, skriv den som den läses, eller läs '
      'den — den här växeln gäller per anteckning, och '
      'biblioteksinställningen avgör vad som öppnas.';
  @override
  String get tourToolbarTitle => 'Verktygsfältet';
  @override
  String get tourToolbarBody =>
      'Formatering på raden du står i, och samma åtgärder vid '
      'högerklick. Varje konstruktion Niman läser finns i '
      'fusklappen.';
  @override
  String get tourCheatsheetTitle => 'Varje konstruktion, skriven bredvid';
  @override
  String get tourCheatsheetBody =>
      'Det här är fusklappen. Varje exempel kan kopieras, och '
      'Infoga lägger in det i anteckningen du har öppen.';
  @override
  String get tourCheatsheetOpen => 'Öppna den';
  @override
  String get tourDockTitle => 'Disposition, taggar, historik';
  @override
  String get tourDockBody =>
      'Anteckningens disposition, dess taggar och tidigare '
      'versioner, bredvid. I telefonen öppnar anteckningsmenyn '
      'samma tre.';
  @override
  String get tourLibraryTitle => 'Biblioteksmenyn';
  @override
  String get tourLibraryBody =>
      'Ditt bibliotek står med sitt namn överst i fältet. Dess meny '
      'öppnar ett annat bibliotek, visar synkroniseringen, importerar en '
      'mapp och stänger det här.';
  @override
  String get tourPlacesBody =>
      'Hem, Anteckningar, Att göra, Dagbok, Böcker, Studera, Projekt och '
      'Statistik, var och en med sitt namn. Ett högerklick på en plats '
      'öppnar dess meny: öppna den vid sidan av dina anteckningar, eller '
      'dölj den från fältet.';
  @override
  String get tourBarBody =>
      'De fyra platser du använder mest; Inställningar → Navigering '
      'väljer dem. De andra finns under Mer.';
  @override
  String get tourColumnTitle => 'En kolumn för varje plats';
  @override
  String get tourColumnBody =>
      'Bredvid anteckningarna har varje plats sin egen kolumn: trädet i '
      'Anteckningar, vyerna i Att göra, månaden i Dagbok, hyllorna i '
      'Böcker, högarna i Studera. Ett tryck på platsen du är på visar '
      'eller döljer den.';
  @override
  String get tourSearchBody =>
      'Anteckningar, uppgifter, kommandon och inställningar i en sökning: '
      'skriv för att hoppa till en av dem eller köra den.';
  @override
  String get tourCreatePhoneBody =>
      'Plustecknet öppnar bladet Ny: en anteckning, en uppgift, en '
      'händelse, dagens dagboksanteckning och resten. Hållet nedtryckt '
      'gör det det platsen är till för.';
  @override
  String get tourMoreBody =>
      'Platserna som fältet lämnar utanför, sedan biblioteket — byt, '
      'synkronisering, import, papperskorg — och Inställningar.';
  @override
  String get tourNotePhoneBody =>
      'Anteckningen på skärmen. Anteckningarna du öppnat förblir öppna: '
      'talet i dess fält öppnar listan.';
  @override
  String welcomePageOf(int page, int of) => '$page av $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Markera nästlade rutor';
  @override
  String get cascadeChecklistSubtitle =>
      'Att markera en ruta markerar dem som är nästlade under. Att '
      'avmarkera lämnar dem som de är.';
  @override
  String get linkPreviewTitle => 'Förhandsgranska länkar';
  @override
  String get linkPreviewSubtitle =>
      'Håll muspekaren över en länk i läsvyn, eller håll ned Ctrl (⌘ på '
      'Mac) över en i redigeraren, för att se anteckningen den pekar på i '
      'ett litet kort. På en pekskärm: tryck och håll på en länk i läsvyn.';
  @override
  String get linkPreviewOpen => 'Öppna';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Bygg om indexet';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Menade du $fix?';
  @override
  String get templateHintNoFix =>
      'Ingen rättning föreslås — texten står kvar som den skrevs.';
  @override
  String get templateHintFixAction => 'Rätta';
  @override
  String get templateHintDismissAction => 'Ignorera';
  @override
  String templateProblems(int count) => count == 1
      ? '1 problem i den här mallen'
      : '$count problem i den här mallen';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Rubriker i $named';
  @override
  String wikilinkBlocksIn(String named) => 'Block i $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Rubriker i hela biblioteket';
  @override
  String get wikilinkBlocksEverywhere => 'Block i hela biblioteket';
  @override
  String wikilinkPlacesIn(String named) => 'Platser i $named';
  @override
  String get wikilinkThisNote => 'den här anteckningen';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Ingen rubrik matchar “$query”.';
  @override
  String wikilinkNoMatchBlock(String query) => 'Inget block matchar “$query”.';
  @override
  String wikilinkNoMatchNote(String query) =>
      'Ingen anteckning matchar “$query”.';
  @override
  String wikilinkNoMatchFile(String query) => 'Ingen fil matchar ”$query”.';
  @override
  String get wikilinkNoHeading =>
      'den här anteckningen har ingen rubrik med det namnet';
  @override
  String get wikilinkNoBlock =>
      'den här anteckningen har inget block med det id:t';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'ingen anteckning i biblioteket har en sådan rubrik';
  @override
  String get wikilinkNoBlockAnywhere =>
      'ingen anteckning i biblioteket har ett block med det id:t';
  @override
  String get wikilinkNoNote =>
      'inget i biblioteket har det namnet eller aliaset';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'En sida väljs, den namnges inte i en lista: skriv dess nummer.';
  @override
  String get wikilinkFooterMove => 'flytta';
  @override
  String get wikilinkFooterOr => 'eller';
  @override
  String get wikilinkFooterInsert => 'infoga';
  @override
  String get wikilinkFooterClose => 'stäng';
  @override
  String get suggesterPageHint => 'skriv ett nummer';
  @override
  String get suggesterChapterHint => 'namnge en fil i boken';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'öppnade klammerparenteser utan slut: inget stänger den här '
      'platshållaren';
  @override
  String get templateProblemEmptyPlaceholder =>
      'tom platshållare: inget namn mellan klammerparenteserna';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'okänd platshållare “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” har ingen etikett: den frågar inget, och platshållaren står '
      'kvar';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” har inget namn: den räknar inget, och platshållaren står kvar';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” tar inga filter: markören placeras inte, och platshållaren står '
      'kvar';
  @override
  String get templateProblemUnclosedQuote =>
      'ostängt citattecken i datumformatet: allt efter det läses som vanlig '
      'text';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'okänd datumtoken “$token”';
  @override
  String get templateProblemEmptyFilter => 'tomt filter: inget namn efter “|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” flyttar ett datum: bara $formats tar en förskjutning, och '
      'bara '
      'före varje annat filter';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” är ingen datumförskjutning: en förskjutning är ett antal och '
      'en enhet, som “+7d” eller “-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” ställer in på $units, inte “$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” behöver ett tal för sin bredd, och “$argument” är inget';
  @override
  String templateProblemUnknownFilter(String name) => 'okänt filter “$name”';
  @override
  String get diagramTitle => 'Diagram';

  @override
  String get fullScreen => 'Helskärm';
  @override
  String get commandInsertDiagram => 'Infoga diagram…';

  @override
  String get toolbarDiagram => 'Diagram';

  @override
  String diagramAllKinds(int count) => 'Alla $count typer';

  @override
  String get diagramCommonKinds => 'Vanliga typer';

  @override
  String diagramOpensBuilder(String kind) => '$kind, öppnar byggaren';

  @override
  String diagramInsertsStarter(String kind) => '$kind, infogar en startmall';

  @override
  String get diagramKindFlowchart => 'Flödesschema';

  @override
  String get diagramHintFlowchart => 'Steg och val';

  @override
  String get diagramKindSequence => 'Sekvens';

  @override
  String get diagramHintSequence => 'Meddelanden i tur';

  @override
  String get diagramKindPie => 'Cirkeldiagram';

  @override
  String get diagramHintPie => 'Andelar av en helhet';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Uppgifter på datum';

  @override
  String get diagramKindMindMap => 'Tankekarta';

  @override
  String get diagramHintMindMap => 'Idéer kring ett ämne';

  @override
  String get diagramKindTimeline => 'Tidslinje';

  @override
  String get diagramHintTimeline => 'Händelser i ordning';

  @override
  String get diagramKindClass => 'Klass';

  @override
  String get diagramHintClass => 'Typer och relationer';

  @override
  String get diagramKindState => 'Tillstånd';

  @override
  String get diagramHintState => 'Tillstånd och övergångar';

  @override
  String get diagramKindEr => 'Entitet-relation';

  @override
  String get diagramHintEr => 'Entiteter och relationer';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Personer och system';

  @override
  String get diagramKindRequirement => 'Krav';

  @override
  String get diagramHintRequirement => 'Behov och det som möter dem';

  @override
  String get diagramKindJourney => 'Användarresa';

  @override
  String get diagramHintJourney => 'Hur en uppgift gick';

  @override
  String get diagramKindGitGraph => 'Git-graf';

  @override
  String get diagramHintGitGraph => 'Grenar och commits';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Kort i kolumner';

  @override
  String get diagramKindQuadrant => 'Kvadrant';

  @override
  String get diagramHintQuadrant => 'Punkter på två axlar';

  @override
  String get diagramKindXyChart => 'XY-diagram';

  @override
  String get diagramHintXyChart => 'Staplar och linjer';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Flöden mellan noder';

  @override
  String get diagramKindBlock => 'Block';

  @override
  String get diagramHintBlock => 'Block i ett rutnät';

  @override
  String get diagramKindPacket => 'Paket';

  @override
  String get diagramHintPacket => 'Fält efter bitar';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Kurvor över axlar';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Ett träd som ytor';

  @override
  String get diagramKindArchitecture => 'Arkitektur';

  @override
  String get diagramHintArchitecture => 'Tjänster och länkar';

  @override
  String get commandExpandSelection => 'Utöka markeringen';

  @override
  String get commandShrinkSelection => 'Krymp markeringen';

  @override
  String get commandGoToHeading => 'Gå till rubrik';

  @override
  String get commandGoToLine => 'Gå till rad';

  @override
  String get commandNextHeading => 'Nästa rubrik';

  @override
  String get commandPreviousHeading => 'Föregående rubrik';

  @override
  String get commandToggleFold => 'Fäll ihop eller ut';

  @override
  String get commandFoldAll => 'Fäll ihop alla';

  @override
  String get commandUnfoldAll => 'Fäll ut alla';

  @override
  String goToLineHint(int line, int lines) =>
      'Rad $line av $lines. Skriv ett radnummer, eller rad:kolumn.';

  @override
  String get commandInsertTemplate => 'Infoga mall';
  @override
  String get commandInsertColumns => 'Infoga kolumner';

  @override
  String get commandInsertEisenhower => 'Infoga Eisenhower-matris';

  @override
  String get eisenhowerMatrix => 'Eisenhower-matris';

  @override
  String get commandInsertMindMap => 'Infoga tankekarta';

  @override
  String get commandConvertListToMindMap => 'Omvandla lista till tankekarta';
  @override
  String get commandMoveLineUp => 'Flytta rad uppåt';
  @override
  String get commandMoveLineDown => 'Flytta rad nedåt';
  @override
  String get commandDuplicateLineUp => 'Duplicera rad uppåt';
  @override
  String get commandDuplicateLineDown => 'Duplicera rad nedåt';
  @override
  String get commandDeleteLine => 'Ta bort rad';
  @override
  String get commandInsertLineBelow => 'Infoga rad nedanför';
  @override
  String get commandInsertLineAbove => 'Infoga rad ovanför';
  @override
  String get commandSelectLine => 'Markera rad';

  @override
  String get commandFormatTable => 'Formatera tabell';
  @override
  String get commandGoToMatchingBracket => 'Gå till matchande parentes';
  @override
  String get commandToggleComment => 'Växla kommentar';
  @override
  String get commandJoinLines => 'Sammanfoga rader';
  @override
  String get commandUpperCase => 'Konvertera till versaler';
  @override
  String get commandLowerCase => 'Konvertera till gemener';
  @override
  String get commandTitleCase => 'Konvertera till titelformat';
  @override
  String get commandSortLinesAscending => 'Sortera rader stigande';
  @override
  String get commandSortLinesDescending => 'Sortera rader fallande';
  @override
  String get toolMindMapSubtitle =>
      'Ersätter listan vid markören med en tankekarta';

  @override
  String get toolMindMapNeedsList => 'Markören står inte i en lista';

  @override
  String get toolEisenhowerSubtitle =>
      'Ett rutnät av brådskande och viktiga uppgifter';

  @override
  String get eisenhowerUrgent => 'Brådskande';

  @override
  String get eisenhowerNotUrgent => 'Inte brådskande';

  @override
  String get eisenhowerImportant => 'Viktigt';

  @override
  String get eisenhowerNotImportant => 'Inte viktigt';

  @override
  String get toolNeedsEditor => 'Anteckningen är inte öppen i redigeraren';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Textigenkänning';

  @override
  String get ocrIntro =>
      'Läser texten i skannade PDF:er och bilder till en anteckning '
      'bredvid dem. Allt körs på den här enheten: motorn och varje '
      'språk laddas ned en gång, första gången de behövs.';

  @override
  String get ocrEngineTitle => 'Motor';

  @override
  String get ocrEngineSystem => 'Systembibliotek';

  @override
  String get ocrEngineBundled => 'Ingår i appen';

  @override
  String get ocrEngineUnavailable => 'Ingen motor för den här enheten';

  @override
  String get ocrEngineDeleteTitle => 'Ta bort motorn?';

  @override
  String get ocrQualityTitle => 'Kvalitet';

  @override
  String get ocrQualityFast => 'Snabb';

  @override
  String get ocrQualityBest => 'Bäst';

  @override
  String get ocrQualityHint =>
      'Snabb: 1–4 MB per språk, kvick på alla enheter. Bäst: 10–15 '
      'MB per språk, bättre på svåra skanningar, två till tre '
      'gånger långsammare. Varje kvalitet har sina egna språk.';

  @override
  String get ocrLanguageTitle => 'Standardspråk';

  @override
  String get ocrAlsoTitle => 'Andra språk';

  @override
  String get ocrAlsoSubtitle => 'För sidor som blandar två språk';

  @override
  String get ocrAlsoNone => 'Inget';

  @override
  String ocrOnDevice(String size) => 'På den här enheten · $size';

  @override
  String get ocrOtherLanguages => 'Andra språk';

  @override
  String ocrSearchLanguages(int count) => 'Sök bland $count språk';

  @override
  String get ocrLanguageDefault => 'Standard';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Ta bort $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Det frigör $size. Filen laddas ned igen när '
      'textigenkänningen behöver den.';

  @override
  String get ocrRecognizeAction => 'Känn igen text';

  @override
  String get ocrPagesTitle => 'Sidor';

  @override
  String ocrPagesAll(int count) => 'Alla $count';

  @override
  String ocrPagesThis(int page) => 'Den här sidan ($page)';

  @override
  String get ocrPagesFrom => 'Från';

  @override
  String get ocrPagesTo => 'till';

  @override
  String get ocrSavedAs => 'Sparas som';

  @override
  String get ocrSavedAsHint =>
      'En anteckning bredvid filen, ett avsnitt per sida. Sökningen '
      'hittar den som alla anteckningar.';

  @override
  String get ocrPdfHasText =>
      'Den här PDF:en innehåller redan text: den behöver kanske inte '
      'kännas igen.';

  @override
  String ocrNeedsDownload(String size) => 'Först en nedladdning på $size';

  @override
  String get ocrNeedsDownloadHint =>
      'Bara en gång: sedan fungerar det offline.';

  @override
  String get ocrDownloadAndRecognize => 'Ladda ned och känn igen';

  @override
  String ocrRecognizing(int page, int total) =>
      'Känner igen s. $page av $total';

  @override
  String get ocrPreparing => 'Laddar ned det som textigenkänningen behöver…';

  @override
  String ocrRecognized(int words) => 'Text igenkänd · $words ord';

  @override
  String get ocrOpenText => 'Öppna texten';

  @override
  String get ocrFailed => 'Textigenkänningen misslyckades';

  @override
  String get commandNeedOcrFile => 'Kräver en PDF eller en bild på skärmen';

  @override
  String get ocrTextTitle => 'Text';

  @override
  String get ocrScanTitle => 'Skanning';

  @override
  String get ocrOpenAsNote => 'Öppna som anteckning';

  @override
  String get ocrShowText => 'Visa texten';

  @override
  String get ocrHideText => 'Dölj texten';

  @override
  String get ocrCopyText => 'Kopiera';
  @override
  String get ocrAreaTitle => 'Igenkänd text';
  @override
  String get ocrAreaAction => 'Text från ett område';
  @override
  String get ocrAreaNothing => 'Ingen text hittades.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      's. $page: $lines rader har tappat sin plats på skanningen. '
      'Anteckningar där gäller hela sidan.';

  @override
  String ocrRecognizeAgain(int page) => 'Känn igen s. $page igen';

  @override
  String get captureWebPage => 'Spara webbsida';

  @override
  String get capturePageField => 'Sida';

  @override
  String get captureFromClipboard => 'Hämtad från urklipp.';

  @override
  String get captureInvalidUrl =>
      'En webbadress börjar med http:// eller https://.';

  @override
  String get captureRead => 'Läs';

  @override
  String get captureDownloading => 'Hämtar…';

  @override
  String captureDownloaded(String size) => 'Hämtad · $size';

  @override
  String captureFewWords(int words) => 'Bara $words ord hittades';

  @override
  String get captureRunningBrowser => 'Sidan körs i en webbläsare…';

  @override
  String get captureBrowserPrivacy =>
      'Webbläsaren körs dold, med en egen profil som raderas efteråt: din '
      'webbläsare och dess inloggningar rörs inte.';

  @override
  String get captureReadInBrowser =>
      'Läst efter att sidan körts i en webbläsare';

  @override
  String get captureNoArticle =>
      'Ingen artikel hittades: anteckningen behåller titeln, beskrivningen '
      'och länken.';

  @override
  String get captureTitleField => 'Titel';

  @override
  String get captureFolderField => 'Mapp';

  @override
  String get captureAddTag => 'Lägg till en tagg';

  @override
  String get capturePreview => 'Förhandsgranskning';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words ord · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Hämta de $count bilderna till $folder/';

  @override
  String get captureRemoved => 'Borttaget';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts skript och $styles stilar';

  @override
  String get captureRemovedMenu => 'Navigeringsmenyn';

  @override
  String get captureRemovedBanner => 'En cookiebanner';

  @override
  String captureRemovedAround(int words) => 'Resten av sidan · $words ord';

  @override
  String get captureSaveNote => 'Spara anteckning';

  @override
  String get captureSaving => 'Sparar…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman kunde inte läsa sidan: den visar sin text först efter en '
      'inloggning eller ett skript som inte kunde köras. [Öppna '
      'länken](<$url>) för att läsa den.';

  @override
  String get captureFailScheme => 'Bara http- och https-sidor kan sparas.';

  @override
  String get captureFailRedirects => 'Sidan omdirigerar för många gånger.';

  @override
  String get captureFailTimeout => 'Sidan svarade inte i tid.';

  @override
  String get captureFailTooLarge => 'Sidan är större än 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Det här är ingen webbsida: en fil, en PDF eller en bild.';

  @override
  String captureFailStatus(String code) =>
      'Webbplatsen svarade med ett fel ($code).';

  @override
  String get captureFailNetwork =>
      'Sidan kunde inte nås: kontrollera anslutningen.';

  @override
  String get captureDropHint => 'Släpp för att spara den här sidan';

  @override
  String get captureDropDetail => 'Spara-dialogen öppnas med den.';

  @override
  String get captureSaveToNiman => 'Spara i Niman';

  @override
  String get captureBackgroundHint =>
      'Du går tillbaka till webbläsaren; en avisering säger till när '
      'anteckningen är klar.';

  @override
  String get captureAppendToNote => 'Lägg till i anteckning';

  @override
  String get captureAppend => 'Lägg till';

  @override
  String captureReadingHost(String host) => 'Läser $host…';

  @override
  String captureSavedTitle(String title) => 'Sparad: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words ord · $images bilder';

  @override
  String get captureSavedUnreadable => 'Sparad utan artikeln';

  @override
  String captureUnreadableBody(String host) =>
      '$host kunde inte läsas: titel, beskrivning och länk behålls';

  @override
  String captureQuoteAdded(String note) => 'Citat tillagt i $note';

  @override
  String captureQuoteFrom(String title) => 'från ”$title”';

  @override
  String captureFailedTitle(String host) => 'Kunde inte spara $host';

  @override
  String get captureShowFolder => 'Visa mapp';

  @override
  String get captureOpen => 'Öppna';

  @override
  String get captureQuote => 'Citat';

  @override
  String captureNewNoteIn(String folder) => 'Ny anteckning i $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Hämta bilderna till $folder/';

  @override
  String get highlightAction => 'Markera';

  @override
  String get highlightMark => 'Markering';
  @override
  String get gatherHighlightsAction => 'Samla markeringar';
  @override
  String get gatherHighlightsEmpty =>
      'Inget är markerat eller kommenterat ännu.';
  @override
  String get gatherHighlightsKeep => 'Behåll i anteckningsanteckningen';
  @override
  String get gatherHighlightsKept => 'Behållen i anteckningsanteckningen.';
  @override
  String get gatherHighlightsHeading => 'Markeringar';

  @override
  String get highlightRemove => 'Ta bort markering';

  @override
  String get highlightFailed => 'Markeringen kunde inte sparas';

  @override
  String get highlightYellow => 'Gul';

  @override
  String get highlightGreen => 'Grön';

  @override
  String get highlightBlue => 'Blå';

  @override
  String get highlightPink => 'Rosa';

  @override
  String get selectionListen => 'Lyssna';

  @override
  String get highlightInYellow => 'Markera i gult';

  @override
  String get highlightInGreen => 'Markera i grönt';

  @override
  String get highlightInBlue => 'Markera i blått';

  @override
  String get highlightInPink => 'Markera i rosa';

  @override
  String get otherApps => 'Andra appar';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Översättare, assistenter, sökning: 1 app'
      : 'Översättare, assistenter, sökning: $count appar';

  @override
  String get otherAppsPinned => 'Fästa';

  @override
  String get otherAppsAll => 'Alla';

  @override
  String get otherAppsPinHint =>
      'Nålen sätter en app på det första bladet, ovanför ”Andra appar”.';

  @override
  String otherAppsFailed(String app) => '$app kunde inte ta emot texten';

  @override
  String get otherAppsBack => 'Tillbaka till Mer';

  @override
  String get highlightCopy => 'Kopiera';

  @override
  String get pasteAsMarkdown => 'Klistra in som Markdown';

  @override
  String get pastedAsTable => 'Inklistrat som tabell';

  @override
  String get pastedAsLink => 'Inklistrat som länk';

  @override
  String get pasteAsText => 'Klistra in som text';

  @override
  String attachFailed(String name) => 'Det gick inte att bifoga $name';

  @override
  String get pastedAsMarkdown => 'Inklistrat som Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Inklistrat som Markdown · med länk till $host';

  @override
  String get settingsAreaNavigation => 'Navigering';

  @override
  String get navigationIntro =>
      'Dra en plats dit du vill ha den; en dold finns kvar i '
      'kommandopaletten. På en dator visar kolumnen till vänster alla utom de '
      'dolda, i den här ordningen.';

  @override
  String get navigationScopeLibrary => 'Det här biblioteket';

  @override
  String get navigationScopeDevice => 'Bara på den här enheten';

  @override
  String get tabMore => 'Mer';
  @override
  String get navigationPhoneBar => 'Telefonens fält';
  @override
  String get navigationSectionBar => 'I fältet';
  @override
  String get navigationSectionMore => 'Under Mer';
  @override
  String get navigationSectionHidden => 'Dolda';
  @override
  String get navigationNothingHidden => 'Inget är dolt';
  @override
  String get navigationMoveToBar => 'Flytta till fältet';
  @override
  String get navigationMoveUnderMore => 'Flytta under Mer';
  @override
  String get navigationBarFull =>
      'Fältet rymmer fyra platser: ta bort en först';
  @override
  String get navigationLastInBar => 'En plats finns alltid kvar i fältet';
  @override
  String navigationNotInBar(String place) => '$place kan inte ligga i fältet';
  @override
  String backToPlace(String place) => 'tillbaka till $place';
  @override
  String get morePlaces => 'Platser';
  @override
  String get moreImportConvert => 'Importera och konvertera';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 konflikt' : '$count konflikter';
  @override
  String get navigationAlwaysShown => 'Visas alltid';
  @override
  String get featuresTitle => 'Funktioner';
  @override
  String get featureOffInFeatures => 'Avstängt i Funktioner';
  @override
  String get featureOffInLibrary => 'Avstängt i det här biblioteket';
  @override
  String featureOffInLibraryNamed(String feature) =>
      'Avstängt i det här biblioteket: $feature';
  @override
  String get featureNameSearch => 'Sök';
  @override
  String get featureNameQuickNote => 'Snabbanteckning';
  @override
  String get featureNameTemplates => 'Mallar';
  @override
  String get featureNameCapture => 'Spara webbsidor';
  @override
  String get featureNameTodo => 'Att göra och påminnelser';
  @override
  String get featureNameJournal => 'Dagbok';
  @override
  String get featureNameCalendar => 'Kalender';
  @override
  String get featureNameLists => 'Listor';
  @override
  String get featureNameShopping => 'Inköpslistor';
  @override
  String get featureNameAudio => 'Röstanteckningar';
  @override
  String get featureNameTranscription => 'Transkribering';
  @override
  String get featureNameSlides => 'Presentationer';
  @override
  String get featureNameFlashcards => 'Flashcards och studier';
  @override
  String get featureNameReaders => 'PDF-, EPUB- och serieläsare';
  @override
  String get featureNameAnnotations => 'Annoteringar';
  @override
  String get featureNameOcr => 'Textigenkänning';
  @override
  String get featureNameHome => 'Hem';
  @override
  String get featureNameWidgets => 'Startskärmswidgetar';
  @override
  String get featuresDescription =>
      'Vad det här biblioteket använder. Att stänga av något tar inte bort '
      'något ur dina filer.';
  @override
  String get featuresPresetLabel => 'Förval';
  @override
  String get featurePresetEverything => 'Allt';
  @override
  String get featurePresetWriting => 'Skrivande';
  @override
  String get featurePresetNotesOnly => 'Bara anteckningar';
  @override
  String get featurePresetTasks => 'Uppgifter och dagbok';
  @override
  String get featurePresetCustom => 'Anpassat';
  @override
  String get featurePresetEverythingHint => 'hela appen';
  @override
  String get featurePresetWritingHint => 'anteckningar, sök, mallar, läsare';
  @override
  String get featurePresetNotesOnlyHint => 'anteckningar, sök, länkar';
  @override
  String get featurePresetTasksHint => 'att göra, dagbok, kalender, Hem';
  @override
  String get featuresSectionFinding => 'Hitta och skriva';
  @override
  String get featuresSectionPlanning => 'Planering';
  @override
  String get featuresSectionKinds => 'Anteckningstyper';
  @override
  String get featuresSectionReading => 'Läsning';
  @override
  String get featuresSectionAround => 'Runt appen';
  @override
  String featureNeeds(String feature) => 'Kräver $feature';
  @override
  String get featureAboutSearch => 'Hittar ord i alla dina anteckningar';
  @override
  String get featureAboutQuickNote =>
      'En anteckning som alltid är nära till hands';
  @override
  String get featureAboutTemplates =>
      'Nya anteckningar som är ifyllda från början';
  @override
  String get featureAboutCapture =>
      'Sparar webbsidor och citat som anteckningar';
  @override
  String get featureAboutTodo => 'Saker att göra i todo.txt, med påminnelser';
  @override
  String get featureAboutJournal => 'En anteckning om dagen';
  @override
  String get featureAboutCalendar =>
      'Händelser i calendar.txt, med påminnelser';
  @override
  String get featureAboutLists => 'Anteckningar med punkter att bocka av';
  @override
  String get featureAboutShopping => 'Vad du ska köpa, och hur mycket';
  @override
  String get featureAboutAudio => 'Röstinspelningar i en anteckning';
  @override
  String get featureAboutTranscription => 'Gör om röstinspelningar till text';
  @override
  String get featureAboutSlides => 'Anteckningar som visas som en presentation';
  @override
  String get featureAboutFlashcards =>
      'Kort med fråga och svar, för att lära sig utantill';
  @override
  String get featureAboutKanban =>
      'Kort som flyttas från kolumn till kolumn allteftersom arbetet går '
      'framåt';
  @override
  String get featureAboutReaders =>
      'Öppnar PDF-filer, böcker och serier i Niman';
  @override
  String get featureAboutAnnotations =>
      'Markeringar och kommentarer till det du läser';
  @override
  String get featureAboutCatalogs =>
      'Hittar och laddar ned böcker från kataloger på nätet';
  @override
  String get featureAboutOcr => 'Läser texten i bilder och skanningar';
  @override
  String get featureAboutHome => 'En startsida med de rutor du väljer';
  @override
  String get featureAboutWidgets =>
      'Dina uppgifter och anteckningar på telefonens startskärm';
  @override
  String get featureOffSearch => 'Av: ingen sökvy eller sökkommandon';
  @override
  String get featureOffQuickNote =>
      'Av: delad text går till Importera i stället';
  @override
  String get featureOffTemplates =>
      'Av: nya anteckningar och dagboksinlägg börjar med sitt standardinnehåll';
  @override
  String get featureOffCapture =>
      'Av: ingen sidhämtning; länkar förblir vanliga länkar';
  @override
  String get featureOffTodo =>
      'Av: todo.txt förblir en vanlig fil; inga påminnelser';
  @override
  String get featureOffJournal => 'Av: inlägg förblir vanliga anteckningar';
  @override
  String get featureOffCalendar =>
      'Av: calendar.txt förblir en vanlig fil; inga påminnelser om händelser';
  @override
  String get featureOffKind => 'Av: de öppnas som vanliga anteckningar';
  @override
  String get featureOffTranscription =>
      'Av: ingen transkriberingsåtgärd; ljudanteckningar kan fortfarande '
      'spelas in och spelas upp';
  @override
  String get featureOffReaders => 'Av: de öppnas i systemets app';
  @override
  String get featureOffAnnotations =>
      'Av: inga markeringar eller tecken; de anteckningar som redan gjorts '
      'finns kvar';
  @override
  String get featureOffOcr =>
      'Av: ingen skanning; den text som redan lästs finns kvar';
  @override
  String get featureOffHome => 'Av: ingen Hem-vy eller brickor';
  @override
  String get featureOffWidgets => 'Av: widgetar visar att det här är avstängt';
  @override
  String get featuresIntroTitle => 'Välj vad det här biblioteket använder';
  @override
  String get featuresIntroBody =>
      'Niman låter dig nu välja vad det här biblioteket använder. Allt är på; '
      'stäng av det du inte behöver. Du kan ändra det senare i Inställningar '
      '→ Funktioner.';
  @override
  String get featuresIntroDone => 'Klart';
  @override
  String get featuresCreatedTitle =>
      'Vad ska det här biblioteket användas till?';
  @override
  String get featuresCreatedBody =>
      'Välj en start. Den ställer bara in reglagen nedan; du kan växla vilket '
      'som helst av dem, nu eller senare i Inställningar → Funktioner.';
  @override
  String get featuresShowIntroTitle => 'Visa den här introduktionen igen';
  @override
  String get featuresShowIntroBody =>
      'Kortet som förklarar den här vyn. Det ändrar inget reglage.';
  @override
  String get featuresShowIntroAction => 'Visa';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 påminnelse avbruten' : '$count påminnelser avbrutna';
  @override
  String get navigationStart => 'Öppnas på';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden är dold: appen öppnas på $start.';

  @override
  String get newSlidesTitle => 'Ny presentation';

  @override
  String get newSlidesDefault => 'Min presentation';

  @override
  String get showSlidesTooltip => 'Visa bilder';

  @override
  String get slidesPresent => 'Presentera';

  @override
  String get slidesPresenterView => 'Presentatörsvy';

  @override
  String get slidesMarkdownPreview => 'Markdown-förhandsvisning';

  @override
  String get slidesExportPdf => 'Exportera bilder som PDF';

  @override
  String get slidesSpeakerNotes => 'Talaranteckningar';

  @override
  String get slidesOverview => 'Översikt';

  @override
  String get slidesNotes => 'Anteckningar';

  @override
  String get slidesExit => 'Avsluta';

  @override
  String get slidesPrevious => 'Föregående';

  @override
  String get slidesNext => 'Nästa';

  @override
  String get slidesNow => 'Nu';

  @override
  String get slidesElapsed => 'Förfluten tid';

  @override
  String get slidesSlideOnly => 'Bara bilden';

  @override
  String get slidesPause => 'Pausa';

  @override
  String get slidesRestart => 'Börja om';

  @override
  String get slidesSwipeToExit => 'Svep nedåt för att avsluta';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Kräver en öppen presentation';

  @override
  String get slidesTemplateSecond => 'Andra bilden';

  @override
  String get slidesTemplatePoint => 'En punkt';

  @override
  String get slidesTemplateNote => 'vad du ska säga här — bara du ser det.';

  @override
  String get tabHome => 'Hem';

  @override
  String get homeTileActions => 'Åtgärder';

  @override
  String get homeTileJournalToday => 'Dagens dagbok';

  @override
  String get homeTileTasksDue => 'Uppgifter med förfallodag';

  @override
  String get homeTileRecent => 'Nyligen ändrade';
  @override
  String get homeTileContinueReading => 'Fortsätt läsa';

  @override
  String get homeTilePinned => 'Fästa';

  @override
  String get homeTileJournalCalendar => 'Dagbokskalender';

  @override
  String get homeTileTopTags => 'Vanligaste taggar';

  @override
  String get homeTileRandomNote => 'Slumpad anteckning';

  @override
  String get homeTileSearch => 'Sparad sökning';

  @override
  String get homeJournalEmpty => 'Inget skrivet i dag än.';

  @override
  String get homeJournalWrite => 'Skriv dagens anteckning';

  @override
  String get homeTasksEmpty => 'Inga öppna uppgifter.';
  @override
  String get homeTileEventsToday => 'Dagens händelser';
  @override
  String get homeEventsEmpty => 'Inga händelser i dag';

  @override
  String get homeNotesEmpty => 'Inga anteckningar än.';
  @override
  String get homeReadingEmpty => 'Ingen bok, serie eller PDF är påbörjad ännu.';

  @override
  String get homePinnedEmpty => 'Fäst en anteckning så visas den här.';

  @override
  String get homeTagsEmpty => 'Inga taggar än.';

  @override
  String get homeSearchEmpty => 'Inga träffar.';

  @override
  String get homeSearchNoQuery => 'Ingen sökning än.';

  @override
  String get homeRandomAnother => 'En annan';

  @override
  String get homeEdit => 'Redigera hem';

  @override
  String get homeEditDone => 'Klar';

  @override
  String get homeReset => 'Återställ';

  @override
  String get homeResetTitle => 'Återställa hem?';

  @override
  String get homeResetBody => 'Alla rutor går tillbaka till standardhemmet.';

  @override
  String get homeUseLibraryTitle => 'Använda bibliotekets hem?';

  @override
  String get homeUseLibraryBody =>
      'Den här enhetens eget hem kastas, och bibliotekets visas här igen.';

  @override
  String get homeUseLibraryConfirm => 'Kasta';

  @override
  String get homeAddTiles => 'Lägg till rutor';

  @override
  String get homeHiddenTiles => 'Dolda';

  @override
  String get homeTileOnHome => 'På hem';

  @override
  String get homeTileHide => 'Dölj';

  @override
  String get homeTileShow => 'Visa';

  @override
  String get homeTileMove => 'Flytta och ändra storlek';

  @override
  String get homeMoveLeft => 'Flytta vänster';

  @override
  String get homeMoveRight => 'Flytta höger';

  @override
  String get homeMoveUp => 'Flytta upp';

  @override
  String get homeMoveDown => 'Flytta ned';

  @override
  String get homeWider => 'Bredare';

  @override
  String get homeNarrower => 'Smalare';

  @override
  String get homeTaller => 'Högre';

  @override
  String get homeShorter => 'Lägre';

  @override
  String get homeTileSettings => 'Ruteinställningar';

  @override
  String get homeSearchName => 'Namn';

  @override
  String get homeSearchQuery => 'Sökning';

  @override
  String get homeSearchQueryHint => 'Ord, eller nyckel = värde';

  @override
  String get homeGridHint =>
      'Dra en ruta för att flytta den, och dess hörn för att ändra storlek.';

  @override
  String get homeColumnHint =>
      'Håll in en ruta och dra för att flytta den. Dra i dess hörn för att '
      'ändra storlek.';

  @override
  String get homeActionAdd => 'Lägg till åtgärd';

  @override
  String get homeActionAsk => 'Fråga';

  @override
  String get homeActionAskHint => 'Frågas när knappen trycks';

  @override
  String get homeActionCaptureFolder => 'Mappen för sparade sidor';

  @override
  String get homeActionDefaultFolder => 'Var nya anteckningar hamnar';

  @override
  String get homeActionContext => 'Kontext';

  @override
  String get homeActionEdit => 'Redigera åtgärd';

  @override
  String get homeActionFieldAdd => 'Lägg till fält';

  @override
  String get homeActionFieldKey => 'Frontmatter-nyckel';

  @override
  String get homeActionFields => 'Fält';

  @override
  String get homeActionFixed => 'Fast';

  @override
  String get homeActionFixedHint => 'Text eller {{date}}';

  @override
  String get homeActionFolder => 'Mapp';

  @override
  String get homeActionIcon => 'Ikon';

  @override
  String get homeActionKind => 'Gör';

  @override
  String get homeActionKindOpenNote => 'Öppna en anteckning';

  @override
  String get homeActionLabel => 'Etikett';

  @override
  String get homeActionNoNote => 'Ingen anteckning vald';

  @override
  String get homeActionNote => 'Anteckning';

  @override
  String get homeActionNoTemplate => 'Ingen: en tom anteckning';

  @override
  String get homeActionNoteName => 'Namn';

  @override
  String get homeActionOpenAfter => 'Öppna efter att den skapats';

  @override
  String get homeActionProject => 'Projekt';

  @override
  String get homeActionTemplate => 'Mall';

  @override
  String homeActionMissing(String path) =>
      '$path finns inte längre i biblioteket';

  @override
  String get flashcardsName => 'Flashcards';
  @override
  String get newFlashcardsTitle => 'Nya flashcards';
  @override
  String get newFlashcardsDefault => 'Mina flashcards';
  @override
  String get showFlashcardsTooltip => 'Visa flashcards';
  @override
  String get flashcardsNoCategory => 'Ingen kategori';
  @override
  String flashcardsDueCount(int count) => '$count att repetera';
  @override
  String flashcardsNewCount(int count) => '$count nya';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 kort' : '$count kort';
  @override
  String flashcardsStudyCount(int count) => 'Studera $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Studera 1 kort' : 'Studera $count kort';
  @override
  String get flashcardsStudyDeck => 'Studera den här kortleken';
  @override
  String get flashcardsAddCard => 'Lägg till kort';
  @override
  String get flashcardsQuestion => 'Fråga';
  @override
  String get flashcardsAnswer => 'Svar';
  @override
  String get flashcardsNextColumn => 'Nästa';
  @override
  String get flashcardsDue => 'Dags';
  @override
  String get flashcardsNew => 'Nytt';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'om 1 dag' : 'om $count dagar';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'om 1 månad' : 'om $count månader';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'om 1 år' : 'om $count år';
  @override
  String get flashcardsRepeated => 'Upprepad';
  @override
  String get flashcardsRepeatedTip =>
      'Den här frågan förekommer mer än en gång i kortleken';
  @override
  String get flashcardsEmpty => 'Inga kort ännu';
  @override
  String get flashcardsEditCard => 'Redigera kort';
  @override
  String get highlightCardsAction => 'Skapa ett kort';
  @override
  String get highlightCardsCommand =>
      'Skapa kort av markeringarna i den här boken…';
  @override
  String get highlightCardsTitle => 'Kort av markeringar';
  @override
  String get highlightCardsCategory => 'Kortlekens kategori';
  @override
  String get highlightCardsExisting => 'En befintlig kortlek…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Skapade kort: $made · fanns redan: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Den anteckningen är ingen kortlek';
  @override
  String get highlightCardsNone => 'Ingen markering att göra kort av';
  @override
  String get flashcardsSuspend => 'Pausa kortet';
  @override
  String get flashcardsResume => 'Återuppta kortet';
  @override
  String get flashcardsBury => 'Skjut upp till i morgon';
  @override
  String get flashcardsSuspended => 'Pausad';
  @override
  String get flashcardsBuried => 'Uppskjutet';
  @override
  String get flashcardsLeech => 'Svårt';
  @override
  String get flashcardsSentence => 'Mening';
  @override
  String get flashcardsEditNote =>
      'Repetitionen behålls så länge frågan är densamma. Niman skriver '
      'om det här kortet i anteckningen.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 tabellrad' : '$count tabellrader';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 ::-rad' : '$count ::-rader';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 lucktext' : '$count lucktexter';
  @override
  String get flashcardsEditMarkdown => 'Redigera som Markdown';
  @override
  String get flashcardsColumnsTitle => 'Fråge- och svarskolumner';
  @override
  String get flashcardsQuestionColumn => 'Frågekolumn';
  @override
  String get flashcardsAnswerColumn => 'Svarskolumn';
  @override
  String get flashcardsColumnsNone =>
      'Ingen tabell i anteckningen har fler än två kolumner.';
  @override
  String get flashcardsResetAction =>
      'Nollställ repetitionen för den här kortleken';
  @override
  String get flashcardsResetTitle => 'Nollställa repetitionen?';
  @override
  String get flashcardsResetBody =>
      'Varje kort i kortleken blir nytt igen. Anteckningen ändras inte.';
  @override
  String get flashcardsResetConfirm => 'Nollställ';
  @override
  String get commandNeedFlashcardNote => 'Kräver en öppen flashcard-anteckning';

  @override
  String get flashcardsCardsLabel => 'Kort';
  @override
  String get flashcardsShowAnswer => 'Visa svar';
  @override
  String get flashcardsGradeAgain => 'Igen';
  @override
  String get flashcardsGradeHard => 'Svårt';
  @override
  String get flashcardsGradeGood => 'Bra';
  @override
  String get flashcardsGradeEasy => 'Lätt';
  @override
  String get flashcardsToday => 'i dag';
  @override
  String get flashcardsTomorrow => 'i morgon';
  @override
  String flashcardsReviewTitle(String deck) => 'Studera · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count igen';
  @override
  String get flashcardsDoneToday => 'Klart för i dag';
  @override
  String flashcardsReviewedCount(int count) => '$count repeterade';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Nästa: $when';
  @override
  String get flashcardsNothingScheduled => 'Inga kort schemalagda';
  @override
  String get flashcardsNextDeck => 'Nästa kortlek';
  @override
  String get flashcardsBackToDeck => 'Tillbaka till kortleken';
  @override
  String get flashcardsEndReview => 'Avsluta repetitionen';
  @override
  String get tabStudy => 'Studera';
  @override
  String get studyEmpty => 'Inga kortlekar ännu';
  @override
  String get studyEmptyHint =>
      'En anteckning med type: flashcard är en kortlek.';
  @override
  String get studyStatsTitle => 'Statistik';
  @override
  String get studyStatsForecast => 'Att repetera de kommande 14 dagarna';
  @override
  String get studyStatsReviewed =>
      'Kort senast repeterade de senaste 14 dagarna';
  @override
  String studyStatsRetention(int percent) => 'Ihågkommet: $percent%';
  @override
  String studyStatsStreak(int days) => 'Svit i dagar: $days';
  @override
  String get studyStatsToday => 'Idag';
  @override
  String get statisticsWeek => 'Vecka';
  @override
  String get statisticsMonth => 'Månad';
  @override
  String get statisticsYear => 'År';
  @override
  String get statisticsTasks => 'Utförda uppgifter';
  @override
  String get statisticsJournal => 'Dagboksdagar';
  @override
  String get statisticsBooks => 'Utlästa böcker';
  @override
  String get statisticsReading => 'Lästid';
  @override
  String get statisticsStudy => 'Studietid';
  @override
  String get statisticsCards => 'Repeterade kort';
  @override
  String get statisticsWords => 'Skrivna ord';
  @override
  String get statisticsNotes => 'Skapade anteckningar';
  @override
  String statisticsSince(String date) => 'sedan $date';
  @override
  String statisticsHours(int hours) => '$hours tim';
  @override
  String get statisticsFromFiles =>
      'Uppgifter, dagboksdagar och utlästa böcker räknas från dina '
      'filer, så långt tillbaka som de går.';
  @override
  String get statisticsFromRecord =>
      'De andra talen räknas från dagen då registreringen slogs på.';
  @override
  String get statisticsNothing => 'Inget den här dagen';
  @override
  String statisticsActiveDays(int days) => 'Aktiva dagar: $days';
  @override
  String get statisticsLess => 'Mindre';
  @override
  String get statisticsMore => 'Mer';
  @override
  String get statisticsRecorded => 'Vad som registreras';
  @override
  String get statisticsAskTitle =>
      'Registrera din aktivitet i det här biblioteket?';
  @override
  String get statisticsAskBody =>
      'Niman räknar redan uppgifter, dagboksdagar och utlästa böcker '
      'från dina filer. Det här kan bara räknas från och med nu:';
  @override
  String get statisticsReadingHint =>
      'Minuter per dag, i böcker, PDF:er och serier';
  @override
  String get statisticsStudyHint => 'Minuter och kort per dag';
  @override
  String get statisticsWordsHint =>
      'Skrivna ord och skapade anteckningar per dag, över alla '
      'anteckningar';
  @override
  String get statisticsAskPrivacy =>
      'Bara dagssummor sparas, i bibliotekets egen mapp: inga titlar, '
      'ingen text. De synkas med biblioteket. I ett delat bibliotek är '
      'de allas tillsammans, utan namn.';
  @override
  String get statisticsRecord => 'Registrera';
  @override
  String get statisticsPrevious => 'Föregående period';
  @override
  String get statisticsNext => 'Nästa period';
  @override
  String get homeTileActivity => 'Aktivitet';
  @override
  String get statisticsThisWeek => 'Den här veckan';
  @override
  String get studyStatsRecorded => 'Kort repeterade de senaste 14 dagarna';
  @override
  String get statisticsGoals => 'Mål';
  @override
  String get statisticsGoalsHint =>
      'Visas på sidan Statistik och på rutan Aktivitet. Inga aviseringar';
  @override
  String get statisticsGoalBooks => 'Böcker på ett år';
  @override
  String get statisticsGoalMinutes => 'Läsminuter per dag';
  @override
  String statisticsBooksIn(String year) => 'Böcker $year';
  @override
  String get statisticsReadToday => 'Läst i dag';
  @override
  String statisticsOf(String done, String goal) => '$done av $goal';
  @override
  String get statisticsGoalNeedsReading => 'Kräver att lästiden registreras';
  @override
  String get featureAboutStatistics =>
      'Utförda uppgifter, dagboksdagar, utlästa böcker, och den tid '
      'och de ord du låter den räkna';
  @override
  String get featureOffStatistics =>
      'Av: ingen sida, och inget registreras. Det som registrerats '
      'finns kvar';
  @override
  String get settingsWordsStatistics =>
      'aktivitet, spårning, lästid, ord, integritet';
  @override
  String get settingsNewCardsPerDay => 'Nya kort per dag';
  @override
  String get settingsNewCardsPerDayHint =>
      'Per kortlek. 0 visar inga nya kort.';
  @override
  String get settingsSuspendLeeches => 'Pausa svåra kort';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Ett kort som du har glömt $lapses gånger dyker inte upp längre.';
  @override
  String get settingsStudyStartOver => 'Börja om';
  @override
  String get settingsResetAllReviews => 'Nollställ all repetition';
  @override
  String get resetAllReviewsTitle => 'Nollställa all repetition?';
  @override
  String get resetAllReviewsBody =>
      'Varje kort i varje kortlek blir nytt igen. Ingen anteckning ändras.';
  @override
  String get makeFlashcardsTitle => 'Gör flashcards';
  @override
  String get makeFlashcardsDeck => 'Kortlek';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategorier åtskilda med /. Tomt: Ingen kategori.';
  @override
  String get makeFlashcardsWrites => 'Skrivs i frontmatter';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? 'Gör 1 kort' : 'Gör $count kort';
  @override
  String get makeFlashcardsNone =>
      'Den här anteckningen har ingen tabell, ::-rad eller markering att göra '
      'kort av.';
  @override
  String get commandNeedPlainNote => 'Kräver en öppen anteckning utan typ';
  @override
  String get commandNeedEditorOpen =>
      'Kräver en anteckning öppen i redigeraren';
  @override
  String get studyNothingToday => 'Inget att studera i dag';
  @override
  String get featureNameKanban => 'Kanbantavlor';
  @override
  String get newKanbanHere => 'Ny kanbantavla här';
  @override
  String get newKanbanTitle => 'Ny kanbantavla';
  @override
  String get newKanbanDefault => 'Min tavla';
  @override
  String get featureNameWhiteboards => 'Whiteboards';
  @override
  String get featureAboutWhiteboards => 'En fri yta av kort och pilar';
  @override
  String get featureNameProjects => 'Projekt';
  @override
  String get featureAboutProjects =>
      'Romaner och annat arbete, med egna sorters anteckningar';
  @override
  String get novelType => 'Roman';
  @override
  String get novelManuscript => 'Manuskript';
  @override
  String get novelScenes => 'Scener';
  @override
  String get novelCharacters => 'Karaktärer';
  @override
  String get novelWorld => 'Värld';
  @override
  String get novelScene => 'Scen';
  @override
  String get novelCharacter => 'Karaktär';
  @override
  String get novelPlace => 'Plats';
  @override
  String get novelEvent => 'Händelse';
  @override
  String get newProjectTitle => 'Nytt projekt';
  @override
  String get projectMakeFolder => 'Gör den här mappen till ett projekt';
  @override
  String get projectFolderTaken => 'Det finns redan något med det namnet här';
  @override
  String get projectTypeEmpty => 'Tomt';
  @override
  String get projectTypeEmptyAbout => 'En projektanteckning och inget annat';
  @override
  String get projectTypeNovelAbout =>
      'Scener, personer, platser, händelser och ett manuskript';
  @override
  String get courseType => 'Kurs';
  @override
  String get projectTypeCourseAbout =>
      'Lektioner, uppgifter, ämnen och material';
  @override
  String get researchType => 'Forskning';
  @override
  String get projectTypeResearchAbout =>
      'Frågor, källor, experiment och utkast';
  @override
  String get thesisType => 'Avhandling';
  @override
  String get projectTypeThesisAbout =>
      'Frågor, källor, experiment och ett manuskript';
  @override
  String get softwareType => 'Programvara';
  @override
  String get projectTypeSoftwareAbout =>
      'Beslut, versioner, arbete och problem';
  @override
  String get softwareBody => 'Vad programmet gör, och för vem.';
  @override
  String get softwareDecision => 'Beslut';
  @override
  String get softwareDecisions => 'Alla beslut';
  @override
  String get softwareVersions => 'Versioner';
  @override
  String get softwareWork => 'Uppgift';
  @override
  String get softwareWorks => 'Arbete';
  @override
  String get softwareProblem => 'Problem';
  @override
  String get softwareProblems => 'Alla problem';
  @override
  String get softwareTaken => 'Fattat den';
  @override
  String get softwareWhy => 'Varför';
  @override
  String get softwareProposed => 'Föreslaget';
  @override
  String get softwareInForce => 'Gällande';
  @override
  String get softwareSuperseded => 'Inaktuellt';
  @override
  String get softwareReplaces => 'Ersätter';
  @override
  String get softwareReleaseDay => 'Utgivningsdag';
  @override
  String get softwarePlanned => 'Planerad';
  @override
  String get softwareReleased => 'Utgiven';
  @override
  String get softwareSeverity => 'Allvar';
  @override
  String get softwareSevere => 'Allvarligt';
  @override
  String get softwareMedium => 'Medel';
  @override
  String get softwareMinor => 'Lindrigt';
  @override
  String get softwareOpen => 'Öppet';
  @override
  String get softwareSolved => 'Löst';
  @override
  String get softwareRejected => 'Förkastade alternativ';
  @override
  String get softwareNews => 'Nyheter';
  @override
  String get softwareRepeat => 'Så upprepas det';
  @override
  String get softwareCause => 'Orsak';
  @override
  String get softwareOpenProblems => 'Öppna problem';
  @override
  String get softwareDecided => 'Gällande beslut';
  @override
  String get softwareUnexplained => 'Beslut utan ett varför';
  @override
  String get researchBody => 'Vad du vill ta reda på, och varför.';
  @override
  String get researchQuestions => 'Frågor';
  @override
  String get researchSource => 'Källa';
  @override
  String get researchSources => 'Källor';
  @override
  String get researchExperiment => 'Experiment';
  @override
  String get researchExperiments => 'Alla experiment';
  @override
  String get researchDraft => 'Utkast';
  @override
  String get researchDrafts => 'Alla utkast';
  @override
  String get researchOpen => 'Öppen';
  @override
  String get researchPartly => 'Delvis';
  @override
  String get researchSettled => 'Avgjord';
  @override
  String get researchAnswer => 'Svar hittills';
  @override
  String get researchAgainst => 'Motsäger';
  @override
  String get researchToRead => 'Att läsa';
  @override
  String get researchRead => 'Läst';
  @override
  String get researchStart => 'Start';
  @override
  String get researchEnd => 'Slut';
  @override
  String get researchToPrepare => 'Att förbereda';
  @override
  String get researchConcluded => 'Avslutat';
  @override
  String get researchResult => 'Resultat';
  @override
  String get researchCited => 'Citerade källor';
  @override
  String get researchToWrite => 'Att skriva';
  @override
  String get researchWriting => 'Skrivs';
  @override
  String get researchRevising => 'Revideras';
  @override
  String get researchFinished => 'Färdigt';
  @override
  String get researchMethod => 'Metod';
  @override
  String get researchObservations => 'Observationer';
  @override
  String get researchUnderWay => 'Pågående experiment';
  @override
  String get researchOpposing => 'Motstridiga källor';
  @override
  String get researchUnasked => 'Experiment utan fråga';
  @override
  String get courseBody => 'Vad kursen handlar om.';
  @override
  String get courseProgress => 'Framsteg';
  @override
  String get courseNext => 'Nästa uppgifter';
  @override
  String get courseReview => 'Att repetera';
  @override
  String get courseLesson => 'Lektion';
  @override
  String get courseLessons => 'Lektioner';
  @override
  String get courseAssignment => 'Uppgift';
  @override
  String get courseAssignments => 'Uppgifter';
  @override
  String get courseTopic => 'Ämne';
  @override
  String get courseTopics => 'Ämnen';
  @override
  String get courseMaterial => 'Material';
  @override
  String get courseMaterials => 'Kursmaterial';
  @override
  String get courseDue => 'Förfaller';
  @override
  String get courseToAttend => 'Att följa';
  @override
  String get courseAttended => 'Följd';
  @override
  String get courseReviewed => 'Repeterad';
  @override
  String get courseDoing => 'Pågår';
  @override
  String get courseHandedIn => 'Inlämnad';
  @override
  String get courseGrade => 'Betyg';
  @override
  String get courseUnderstood => 'Förstått';
  @override
  String get courseNo => 'Nej';
  @override
  String get coursePartly => 'Delvis';
  @override
  String get courseYes => 'Ja';
  @override
  String get courseNeeds => 'Kräver först';
  @override
  String get projectTypeOwnAbout => 'Från dina egna mallar';
  @override
  String get projectWillCreate => 'Detta skapas';
  @override
  String projectWordsOf(int words, int goal) => '$words av $goal ord';
  @override
  String get projectsEmpty => 'Inga projekt än';
  @override
  String get projectsEmptyHint =>
      'Ett projekt håller ihop anteckningarna för ett arbete: en roman med '
      'dess scener, personer och platser';
  @override
  String get projectsFolderTitle => 'Mapp för projekt';
  @override
  String get projectsFolderSubtitle => 'Nya projekt';
  @override
  String sheetNoTemplate(String kind) =>
      'Projekttypen har ingen mall för “$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Fälten för den här sortens anteckning kan inte läsas från mallen';
  @override
  String get sheetOpenTemplate => 'Öppna mallen';
  @override
  String get manuscriptColumns => 'Kolumner';
  @override
  String get manuscriptList => 'Lista';
  @override
  String get manuscriptOrder => 'Sortera efter';
  @override
  String get manuscriptGroup => 'Gruppera efter';
  @override
  String get manuscriptNoGroup => 'Inga grupper';
  @override
  String get manuscriptChapter => 'Kapitel';
  @override
  String get manuscriptWords => 'Ord';
  @override
  String get manuscriptAddChapter => 'Lägg till ett kapitel';
  @override
  String get manuscriptChapterHint => 'Kapitlets titel';
  @override
  String get manuscriptDeleteChapter => 'Ta bort kapitel';
  @override
  String get manuscriptTakeOut => 'Ta ut ur boken';
  @override
  String get manuscriptNotPlaced => 'Inte placerade';
  @override
  String get manuscriptNotPlacedAbout =>
      'Projektets anteckningar som inget kapitel nämner';
  @override
  String get showManuscriptTooltip => 'Visa manuskriptet';
  @override
  String get whiteboardFromProject => 'Från projektet';
  @override
  String get whiteboardOnlyAbsent => 'Bara det som inte finns här';
  @override
  String get whiteboardTurnInto => 'Gör om till';
  @override
  String get whiteboardPlainNote => 'Vanlig anteckning';
  @override
  String get whiteboardLayOutScenes => 'Lägg ut efter kapitel';
  @override
  String get overviewLast => 'Fortsätt här';
  @override
  String get overviewChecks => 'Att reda ut';
  @override
  String get overviewCustomise => 'Anpassa';
  @override
  String get overviewAddPanel => 'Lägg till en panel';
  @override
  String get overviewFromNotes => 'Från projektets anteckningar';
  @override
  String get overviewFromScratch => 'Från början';
  @override
  String get overviewOwnView => 'En egen vy';
  @override
  String get overviewOwnText => 'En text';
  @override
  String get overviewPresent => 'Finns redan';
  @override
  String get overviewStandard => 'Tillbaka till standarden';
  @override
  String get overviewHalf => 'Halva bredden';
  @override
  String get overviewFull => 'Hela bredden';
  @override
  String get viewEdit => 'Redigera vy';
  @override
  String get viewInsert => 'Vy över anteckningarna';
  @override
  String get viewHow => 'Hur de visas';
  @override
  String get viewParts => 'Färdiga delar';
  @override
  String get viewCounts => 'Antal';
  @override
  String get viewHintTable =>
      'En rad för varje anteckning, en kolumn för varje egenskap';
  @override
  String get viewHintCards =>
      'Ett kort för varje anteckning, med dess bild om den har en';
  @override
  String get viewHintColumns =>
      'En tavla: ett kort som flyttas till en annan kolumn ändrar sin '
      'anteckning';
  @override
  String get viewHintCounts => 'Hur många anteckningar som har varje värde';
  @override
  String get viewHintProgress => 'De skrivna orden, mot målet';
  @override
  String get viewHintProjects => 'Projekten som är en del av det';
  @override
  String get viewHintChapters => 'Kapitlen, med sina ord';
  @override
  String get viewHintTimeline => 'Det som händer, i den ordning det händer';
  @override
  String get viewHintChecks => 'Det som återstår att reda ut';
  @override
  String get viewWhich => 'Vilka anteckningar';
  @override
  String get viewWhichHint =>
      'En sort eller flera; utan val, anteckningar av alla sorter';
  @override
  String get viewAddCondition => 'Lägg till ett villkor';
  @override
  String get viewIs => 'är';
  @override
  String get viewIsNot => 'är inte';
  @override
  String get viewHas => 'finns';
  @override
  String get viewLacks => 'saknas';
  @override
  String get viewRest => 'Andra ord att söka efter';
  @override
  String get viewRestHint =>
      'Som i sökrutan: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Var det ska sökas';
  @override
  String get viewHere => 'Det här projektet';
  @override
  String get viewEverywhere => 'Hela biblioteket';
  @override
  String get viewSees => 'Vad som visas av varje anteckning';
  @override
  String get viewSeesHint => 'I den här ordningen; dra för att flytta';
  @override
  String get viewOrder => 'Gruppera och ordna';
  @override
  String get viewNoGroup => 'Inga grupper';
  @override
  String get viewNoSort => 'Som sökningen hittar dem';
  @override
  String get viewMost => 'Högst';
  @override
  String get viewGroupHint =>
      'En rubrik, kolumn eller ett antal för varje värde';
  @override
  String get viewShowText => 'Visa texten i anteckningen';
  @override
  String get viewFix => 'Rätta med redigeraren';
  @override
  String get formatPanelNoView =>
      'Utanför ett bibliotek finns inga anteckningar att visa';
  @override
  String get viewNoProject => 'Den här anteckningen är inte i något projekt.';
  @override
  String get projectTypesTitle => 'Projekttyper';
  @override
  String get projectTypesAbout =>
      'Anteckningar som redan är skrivna skrivs inte om: en egenskap som tas '
      'bort här finns kvar i dem.';
  @override
  String get projectOverview => 'Översikt';
  @override
  String get typeOverviewAbout =>
      'Varje nytt projekt av den här typen börjar med de här panelerna. '
      'Projekten som redan finns förblir som de är.';
  @override
  String get typeOverviewNotesOf => 'Med anteckningarna från';
  @override
  String get kindNewAbout =>
      'En sorts anteckning har egna egenskaper, som en scen har sin status. '
      'Dem lägger du till efteråt.';
  @override
  String get kindOne => 'En heter';
  @override
  String get kindOneHint => 'Namnet på knappen som skapar en.';
  @override
  String get kindMany => 'Flera heter';
  @override
  String get kindManyHint => 'Namnet på deras mapp och deras panel.';
  @override
  String get kindInOverview => 'Visa dem i översikten';
  @override
  String get kindInOverviewHint => 'En panel i nya projekt av den här typen.';
  @override
  String get kindInProjects => 'Även i projekten du redan har';
  @override
  String get kindInProjectsHint => 'Panelen hamnar sist i deras översikt.';
  @override
  String get fieldNameHint => 'Det du läser på anteckningens blad.';
  @override
  String get fieldTextHint => 'Några ord, som du skriver dem.';
  @override
  String get fieldNumberHint => 'Ett tal, att jämföra och sortera efter.';
  @override
  String get fieldDateHint => 'En dag i kalendern.';
  @override
  String get fieldStoryDateHint =>
      'En dag i berättelsen, i dess egen kalender.';
  @override
  String get fieldBooleanHint => 'Ja eller nej, med en ruta att bocka i.';
  @override
  String get fieldPictureHint => 'En bild ur biblioteket, visad på bladet.';
  @override
  String get fieldFileHint => 'En fil ur biblioteket, öppnad från bladet.';
  @override
  String get fieldChoiceHint =>
      'För en status, en roll, en prioritet: värden som alltid är lika, att '
      'räkna och sätta i kolumner.';
  @override
  String get fieldLinkHint => 'En annan anteckning, ett tryck bort.';
  @override
  String get fieldLinksHint => 'Flera anteckningar, var och en ett tryck bort.';
  @override
  String get fieldChoicesHint =>
      'Kolumner och räkningar följer den här ordningen.';
  @override
  String get fieldChoiceAdd => 'Lägg till ett värde';
  @override
  String get fieldListHint => 'Bredvid titeln, i listan över anteckningar.';
  @override
  String get fieldTimelineHint =>
      'På kortet för sin dag: det behövs ett datum.';
  @override
  String get fieldWhiteboardHint =>
      'Under titeln, när anteckningen är på en tavla.';
  @override
  String get fieldSheetHint => 'På anteckningens blad syns den alltid.';
  @override
  String get fieldExample => 'Så ser det ut i anteckningen';
  @override
  String get fieldWritten => 'Så är det skrivet i anteckningen';
  @override
  String get typeIntro => 'Vad är en projekttyp?';
  @override
  String get typeIntroOverview => 'Panelerna ett nytt projekt öppnas med.';
  @override
  String get typeIntroKinds => 'Sorters anteckningar';
  @override
  String get typeIntroKindsHint => 'Scener, figurer, platser: de du behöver.';
  @override
  String get typeIntroFieldsHint =>
      'Vad du skriver ner om var och en, och var det syns.';
  @override
  String get guideOpen => 'Öppna guiden';
  @override
  String get projectKindAdd => 'Lägg till ett slags anteckning';
  @override
  String get projectTypeNews => 'Nytt i appens typ';
  @override
  String get projectTypeNewsAbout =>
      'Den här typen är en kopia. Det ikryssade läggs till, och inget annat '
      'ändras.';
  @override
  String get fieldStoryDate => 'datum i berättelsen';
  @override
  String get fieldPicture => 'bild';
  @override
  String get fieldFile => 'fil';
  @override
  String get fileFromDevice => 'Från den här enheten…';
  @override
  String get fieldChoice => 'val';
  @override
  String get fieldLink => 'länk till en anteckning';
  @override
  String get fieldLinks => 'länkar till anteckningar';
  @override
  String get fieldChoices => 'Värden, ett per rad';
  @override
  String get fieldLinkAny => 'Valfri anteckning';
  @override
  String get fieldShownIn => 'Visas också i';
  @override
  String get fieldRenameNotes => 'Byta namn på den i anteckningarna också?';
  @override
  String get projectPartOf => 'Del av';
  @override
  String get overviewMisplaced =>
      'Del av sig självt, eller av ett projekt som inte finns';
  @override
  String get overviewLoose => 'Anteckningar utanför kapitlen';
  @override
  String get overviewAlone => 'Karaktärer utan scen';
  @override
  String get manuscriptSceneTitles => 'Anteckningarnas titlar';
  @override
  String get manuscriptGone => 'Anteckningar som inte finns kvar';
  @override
  String get storyRealCalendar => 'Verklig kalender';
  @override
  String get storyNewCalendar => 'Ny kalender';
  @override
  String get storyMainCalendar => 'Huvudkalender';
  @override
  String get storyMakeMain => 'Gör den till huvudkalender';
  @override
  String get storyOtherCalendar =>
      'Ett sätt att läsa och skriva ett datum: anteckningarna behåller '
      'huvudkalenderns.';
  @override
  String get storyMonths => 'Månader';
  @override
  String get storyAddMonth => 'Lägg till en månad';
  @override
  String get storyMonthBroken => 'Antal dagar saknas';
  @override
  String get storyDays => 'Dagar';
  @override
  String get storyLeapDays => 'Skottdagar';
  @override
  String get storyLeapEvery => 'Vart hur många år';
  @override
  String get storyWeek => 'Veckodagar';
  @override
  String get storyEra => 'Efter året';
  @override
  String get storyEraBefore => 'Före det första året';
  @override
  String get storyFirstDay => 'Dess första dag infaller';
  @override
  String get storySharedDay => 'Ange en gemensam dag';
  @override
  String get storySameDays => 'Samma dagar i båda';
  @override
  String get storyTime => 'Tid';
  @override
  String get storyOutside => 'Datum som kalendern inte har';
  @override
  String get storyDatesMoved => 'Dessa datum skulle betyda en annan dag';
  @override
  String get storyDatesLeave => 'Låt datumen vara';
  @override
  String get storyDatesMove => 'Flytta datumen';
  @override
  String get timelineTitle => 'Tidslinje';
  @override
  String get timelineChronology => 'Kronologi';
  @override
  String get timelinePlot => 'Intrig';
  @override
  String get timelineCompact => 'Kompakt';
  @override
  String get timelineToScale => 'Skalenlig';
  @override
  String get timelineOutOfOrder => 'Berättad i annan ordning';
  @override
  String get timelineNoDate => 'Utan datum';
  @override
  String get timelineAbout =>
      'Ge en anteckning ett datum så finns den här, i den ordning saker sker.';
  @override
  String get timelineChanged =>
      'Inte utfört: anteckningen har ändrats. Försök igen.';
  @override
  String get timelineBoth => 'Kronologi och intrig';
  @override
  String get timelinePresent => 'Närvarande';
  @override
  String get timelineTwice => 'I två scener samtidigt';
  @override
  String get timelineSetTime => 'Ange en tid';
  @override
  String get timelineRows => 'Rader…';
  @override
  String get timelineAllRows => 'Alla';
  @override
  String get novelUntil => 'Till';
  @override
  String get novelWhen => 'När';
  @override
  String get novelPov => 'Perspektiv';
  @override
  String get novelStatus => 'Status';
  @override
  String get novelPortrait => 'Porträtt';
  @override
  String get novelRole => 'Roll';
  @override
  String get novelAge => 'Ålder';
  @override
  String get novelBorn => 'Född';
  @override
  String get novelHome => 'Bor i';
  @override
  String get novelWants => 'Vill';
  @override
  String get novelFears => 'Fruktar';
  @override
  String get novelTies => 'Band';
  @override
  String get novelPicture => 'Bild';
  @override
  String get novelIdea => 'Idé';
  @override
  String get novelDraft => 'Utkast';
  @override
  String get novelRevision => 'Bearbetning';
  @override
  String get novelDone => 'Klar';
  @override
  String get novelProtagonist => 'Protagonist';
  @override
  String get novelAlly => 'Bundsförvant';
  @override
  String get novelAntagonist => 'Antagonist';
  @override
  String get novelSpeaks => 'Sätt att tala';
  @override
  String get novelChanges => 'Vad som förändras';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” behöver sina inställningar under sig, till exempel label: Namn';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'okänd fälttyp “$name”; typerna är: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'okänd inställning “$name”; ett fält har: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: behöver en lista, till exempel [a, b]';
  @override
  String get newWhiteboardHere => 'Ny whiteboard här';
  @override
  String get newWhiteboardTitle => 'Ny whiteboard';
  @override
  String get newWhiteboardDefault => 'Min whiteboard';
  @override
  String get whiteboardChangedSize => 'Storlek ändrad';
  @override
  String get whiteboardChangedText => 'Text ändrad';
  @override
  String get whiteboardChangedColor => 'Färg ändrad';
  @override
  String get whiteboardChangedName => 'Namn ändrat';
  @override
  String get whiteboardChangedFile => 'En annan fil';
  @override
  String get whiteboardChangedPart => 'En annan del av filen';
  @override
  String get whiteboardChangedAddress => 'En annan adress';
  @override
  String get whiteboardChangedBackground => 'Bakgrund ändrad';
  @override
  String get whiteboardChangedKind => 'En annan sorts kort';
  @override
  String get whiteboardChangedOther => 'Andra detaljer ändrade';
  @override
  String get whiteboardChangedLabel => 'Etikett ändrad';
  @override
  String get whiteboardChangedCards => 'Mellan andra kort';
  @override
  String get whiteboardChangedEnds => 'Sidor eller ändar ändrade';
  @override
  String get whiteboardEmpty => 'Denna whiteboard är tom.';
  @override
  String get whiteboardUnreadable => 'Denna whiteboard kunde inte läsas.';
  @override
  String whiteboardKeptTwice(String name) =>
      '”$name”: en text ändrades på två ställen. Båda är kvar, sida vid sida.';
  @override
  String get whiteboardChangedOnDisk =>
      'Ett annat program ändrade denna whiteboard. Den versionen finns kvar i '
      'historiken.';
  @override
  String get whiteboardSaveFailed =>
      'Denna whiteboard kunde inte sparas. Niman försöker igen.';
  @override
  String get whiteboardGone =>
      'Denna whiteboard finns inte längre på disken. Innehållet är kvar här.';
  @override
  String get whiteboardSaveAgain => 'Spara igen';
  @override
  String get whiteboardAddText => 'Lägg till textkort';
  @override
  String get whiteboardFit => 'Anpassa till skärmen';
  @override
  String get whiteboardCards => 'Kort';
  @override
  String get whiteboardArrows => 'Pilar';
  @override
  String get whiteboardTurnUndoNotice =>
      'Kortet är text igen; anteckningen är kvar i biblioteket.';
  @override
  String get whiteboardIdTwice =>
      'Inte ändrat: ett annat kort eller en annan pil i filen har samma id.';
  @override
  String get whiteboardOutsideGroups => 'Utanför grupperna';
  @override
  String get whiteboardNoteMissing => 'Anteckningen hittades inte';
  @override
  String get whiteboardLookFor => 'Leta upp den';
  @override
  String whiteboardInGroup(String group) => 'I $group';
  @override
  String whiteboardArrowTo(String names) => 'Pil till $names';
  @override
  String whiteboardArrowFrom(String names) => 'Pil från $names';
  @override
  String whiteboardArrowBoth(String names) => 'Pil åt båda hållen med $names';
  @override
  String whiteboardArrowLine(String names) => 'Linje till $names';
  @override
  String get whiteboardConnectCard => 'Koppla till ett annat kort';
  @override
  String get whiteboardMoveToGroup => 'Flytta till en annan grupp';
  @override
  String get whiteboardAddToGroup => 'Lägg till ett kort här';
  @override
  String get whiteboardAddHere => 'Lägg till mitt på skärmen';
  @override
  String get whiteboardAddLibraryNote => 'Anteckning eller fil i biblioteket';
  @override
  String get whiteboardAddSystemFile => 'Bild eller fil';
  @override
  String get whiteboardAddFromLibrary => 'Lägg till en anteckning eller fil';
  @override
  String get whiteboardFindFile => 'Sök anteckningar och filer';
  @override
  String get whiteboardAlreadyHere => 'Finns redan på denna whiteboard';
  @override
  String get whiteboardEditText => 'Redigera texten';
  @override
  String get whiteboardFileMissing => 'Filen hittades inte';
  @override
  String get whiteboardKindText => 'Text';
  @override
  String get whiteboardKindNote => 'Anteckning';
  @override
  String get whiteboardKindPicture => 'Bild';
  @override
  String get whiteboardKindBook => 'Bok';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Serie';
  @override
  String get whiteboardKindAudio => 'Ljud';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Whiteboard';
  @override
  String get whiteboardKindFile => 'Fil';
  @override
  String get whiteboardKindPage => 'Webbsida';
  @override
  String get whiteboardKindGroup => 'Grupp';
  @override
  String get whiteboardKindOther => 'Kort';
  @override
  String get whiteboardEmptyText => 'Tom text';
  @override
  String get whiteboardUnnamedGroup => 'Grupp utan namn';
  @override
  String get whiteboardOpenAddressTitle => 'Öppna med en annan app?';
  @override
  String get whiteboardOpenAddressBody =>
      'Den här adressen är ingen webbsida. En annan app öppnar den:';
  @override
  String get whiteboardConnectPrompt => 'Tryck på kortet den leder till';
  @override
  String get whiteboardAddCard => 'Lägg till';
  @override
  String get whiteboardGroupName => 'Gruppens namn';
  @override
  String get whiteboardArrowLabel => 'Pilens etikett';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Pil från ”$from” till ”$to”';
  @override
  String get whiteboardArrowHeadStart => 'Spets i början';
  @override
  String get whiteboardArrowHeadEnd => 'Spets i slutet';
  @override
  String get whiteboardConnect => 'Koppla';
  @override
  String whiteboardConnectFrom(String name) => 'Från ”$name”';
  @override
  String get whiteboardBringToFront => 'Placera överst';
  @override
  String get whiteboardSendToBack => 'Placera underst';
  @override
  String get whiteboardTurnIntoNote => 'Gör om till en anteckning';
  @override
  String get whiteboardCopyCards => 'Kopiera korten';
  @override
  String get whiteboardPaste => 'Klistra in';
  @override
  String get whiteboardColorCyan => 'Cyan';
  @override
  String get whiteboardChooseText => 'Välj text';
  @override
  String whiteboardTextsTwice(int count) =>
      'Texter som sparats två gånger: $count';
  @override
  String whiteboardChosen(int count) => 'Valda: $count';
  @override
  String get whiteboardFirstText => 'Första texten';
  @override
  String get whiteboardSecondText => 'Andra texten';
  @override
  String get whiteboardMergedAlready => 'Redan sammanfogat';
  @override
  String get whiteboardFromElsewhere => 'Från annat håll';
  @override
  String get whiteboardExportPdf => 'Exportera som PDF';
  @override
  String get whiteboardZoomTo100 => 'Zooma till 100 %';
  @override
  String get whiteboardNameNewNote => 'Anteckningens namn';
  @override
  String get whiteboardWebAddress => 'Sidans adress';
  @override
  String get whiteboardSelectionLabel => 'Det som är markerat';
  @override
  String get kanbanColumnTodo => 'Att göra';
  @override
  String get kanbanColumnDoing => 'Pågår';
  @override
  String get kanbanColumnDone => 'Klart';
  @override
  String get showKanbanTooltip => 'Visa tavlan';
  @override
  String get kanbanAddCard => 'Lägg till ett kort';
  @override
  String get kanbanAddColumn => 'Lägg till en kolumn';
  @override
  String get kanbanCardHint => 'Kortets titel';
  @override
  String get kanbanColumnHint => 'Kolumnens namn';
  @override
  String get kanbanCardActions => 'Kortåtgärder';
  @override
  String get kanbanColumnActions => 'Kolumnåtgärder';
  @override
  String get kanbanDeleteColumn => 'Ta bort kolumn';
  @override
  String get kanbanMoveLeft => 'Flytta åt vänster';
  @override
  String get kanbanMoveRight => 'Flytta åt höger';
  @override
  String get kanbanMoveUp => 'Flytta upp';
  @override
  String get kanbanMoveDown => 'Flytta ned';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Kort $position av $total, kolumn $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Flyttat till $column, plats $position av $total';
  @override
  String get kanbanMoveTo => 'Flytta till…';
  @override
  String get kanbanLongPressHint =>
      'Tryck länge på ett kort för att flytta det';
  @override
  String get kanbanEmptyColumn => 'Inga kort i den här kolumnen';
  @override
  String get kanbanEditCard => 'Redigera kort';
  @override
  String get kanbanSetLimit => 'Ange kortgräns…';
  @override
  String get kanbanClearLimit => 'Ta bort gränsen';
  @override
  String get kanbanLimitHint => 'Högsta antal kort i kolumnen';
  @override
  String get kanbanCollapseColumn => 'Fäll ihop kolumn';
  @override
  String get kanbanExpandColumn => 'Fäll ut kolumn';
  @override
  String get kanbanUnsorted => 'Utan kolumn';
  @override
  String get kanbanQueryNoColumns =>
      'Lägg till en lista columns: i frontmatter för att ange tavlans '
      'kolumner.';
  @override
  String kanbanQueryEmpty(String tag) =>
      'Ingen anteckning har ännu etiketten #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Öppna $path';
  @override
  String get tasksForNoteTitle => 'Uppgifter för den här anteckningen';
  @override
  String get tasksForNoteEmpty =>
      'Ingen uppgift länkar till den här anteckningen';
  @override
  String get tasksForNoteNew => 'Ny uppgift';
  @override
  String get tasksForNoteNewHere => 'Ny uppgift för den här anteckningen';
  @override
  String get moveToTasks => 'Flytta till uppgifter';
  @override
  String get moveToTasksConfirm => 'Flytta';
  @override
  String get movedToTasksOne => 'Flyttad till uppgifter';
  @override
  String movedToTasks(int n) => 'Flyttade $n till uppgifter';
  @override
  String get moveToTasksHasSubItems => 'Har underpunkter — flytta dem först';
  @override
  String get moveToTasksNeedsItem =>
      'Placera markören på en punkt med kryssruta';
  @override
  String get moveToTasksSubtitle =>
      'Gör punkter med kryssruta till uppgifter '
      'och tar bort dem från anteckningen';
  @override
  String get todoBlockTitle => 'Uppgifter';
  @override
  String get todoBlockLinkedHere => 'länkade hit';
  @override
  String todoBlockLinkedTo(String note) => 'länkade till $note';
  @override
  String todoBlockProject(String name) => 'projekt $name';
  @override
  String todoBlockContext(String name) => 'kontext $name';
  @override
  String todoBlockTag(String name) => 'tagg $name';
  @override
  String viewNot(String what) => 'inte $what';
  @override
  String viewWith(String what) => 'med $what';
  @override
  String viewWithout(String what) => 'utan $what';
  @override
  String get todoBlockDueOverdue => 'försenade';
  @override
  String get todoBlockDueToday => 'förfaller i dag';
  @override
  String todoBlockDueWithin(int days) => 'förfaller inom $days dagar';
  @override
  String todoBlockDueOn(String date) => 'förfaller $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'förfaller från $from till $to';
  @override
  String todoBlockPriority(String range) => 'prioritet $range';
  @override
  String get todoBlockDoneOnly => 'klara';
  @override
  String get todoBlockOpenAndDone => 'öppna och klara';
  @override
  String get todoBlockSortPriority => 'efter prioritet';
  @override
  String get todoBlockSortFile => 'i filens ordning';
  @override
  String todoBlockUnknownKey(String key) => 'Okänd nyckel $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Okänd nyckel $key — menade du $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Kan inte läsa “$value” för $key. Förväntat: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key behöver ett värde';
  @override
  String get todoBlockNoColon => 'Förväntat “nyckel: värde”';
  @override
  String todoBlockRepeatedKey(String key) => '$key anges två gånger';
  @override
  String todoBlockLine(int n) => 'Rad $n i blocket';
  @override
  String todoBlockNoNote(String name) => 'Ingen anteckning matchar $name';
  @override
  String todoBlockSeveralNotes(String name) =>
      'Flera anteckningar matchar $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'varje dag' : 'med $n dagars mellanrum';
  @override
  String recurWeeks(int n) =>
      n == 1 ? 'varje vecka' : 'med $n veckors mellanrum';
  @override
  String recurMonths(int n) =>
      n == 1 ? 'varje månad' : 'med $n månaders mellanrum';
  @override
  String recurYears(int n) => n == 1 ? 'varje år' : 'med $n års mellanrum';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'varje vardag' : 'med $n vardagars mellanrum';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule på $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1:a', '2:a', '3:e', '4:e', 'sista'][i];
    return '$rule, $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule, från förfallodatum';
  @override
  String get todoRepeat => 'Upprepa';
  @override
  String get todoRepeatNever => 'Aldrig';
  @override
  String get todoRepeatCustom => 'Anpassad…';
  @override
  String get recurEvery => 'Var';
  @override
  String get recurUnitDays => 'Dagar';
  @override
  String get recurUnitWeeks => 'Veckor';
  @override
  String get recurUnitMonths => 'Månader';
  @override
  String get recurUnitYears => 'År';
  @override
  String get recurFromDueDate => 'Från förfallodatum';
  @override
  String get recurFromCompletion => 'Från slutförande';

  @override
  String get settingsSectionDictionaries => 'Ordböcker';

  @override
  String get dictionariesIntro =>
      'Betydelser slås upp i ordböcker som finns på den här enheten, en per '
      'språk. Ett uppslag går aldrig ut på nätet.';

  @override
  String get dictionariesInstalled => 'Installerade';

  @override
  String get dictionariesDownload => 'Ladda ned en ordbok';

  @override
  String get dictionariesSearchHint => 'Sök efter ett språk';

  @override
  String get dictionariesNoneInstalled => 'Ingen ordbok är installerad än.';

  @override
  String get dictionariesUnavailable =>
      'Inga ordböcker finns att ladda ned än.';

  @override
  String get dictionariesNoMatch => 'Inget språk matchar sökningen.';

  @override
  String get dictionariesAllInstalled =>
      'Alla tillgängliga ordböcker är installerade.';

  @override
  String dictionaryDefinitions(String language) => 'Definitioner: $language';

  @override
  String dictionaryServes(String languages) => 'För $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Ta bort ordboken för $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Det frigör $size. Du kan ladda ned den igen.';

  @override
  String get dictionaryUnpacking => 'Packar upp…';

  @override
  String dictionaryIndexing(int percent) => 'Bygger indexet… $percent %';

  @override
  String dictionaryUnusable(String reason) => 'Kan inte användas: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Det gick inte att ta bort ordboken för $language: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Språk för en PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'En PDF anger inte vilket språk den är på: bibliotekets första '
      'stavningsspråk används tills du ändrar det i betydelsepanelen. Valet '
      'sparas för den filen.';

  @override
  String get dictionaryNotice =>
      'Ordböckerna ligger i appens datamapp, inte i biblioteket: de synkas '
      'inte och är inte anteckningar. En ordboks index byggs upp igen av sig '
      'självt om det tas bort.';

  @override
  String get dictionaryLicense =>
      'Texter från Wiktionary, CC BY-SA 4.0 och GFDL, utvunna med wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Det gick inte att bygga indexet: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Slå upp';

  @override
  String get lookUpSelectWord => 'Markera ett ord för att slå upp det';

  @override
  String get lookUpCopy => 'Kopiera definitionen';

  @override
  String get lookUpAnnotate => 'Anteckna med definitionen';

  @override
  String get lookUpLanguageTitle => 'Slå upp i';

  @override
  String get lookUpBack => 'Tillbaka till föregående uppslag';

  @override
  String lookUpFromForm(String form) => 'Från ”$form”';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Från ”$form”, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags av ”$lemma”';

  @override
  String lookUpFormOfPlain(String lemma) => 'Form av ”$lemma”';

  @override
  String get lookUpForms => 'Former';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Skrivs även ”$spelling”';

  @override
  String get lookUpDefinitionEnglish => 'Definition på engelska';

  @override
  String get lookUpDidYouMean => 'Menade du';

  @override
  String get lookUpNearby => 'Närliggande ord';

  @override
  String lookUpNoDefinition(String language) => '$language · ingen definition';

  @override
  String lookUpNotFound(String language) =>
      'Ordbok för $language: ingen post för detta, och ingen form att härleda '
      'det från.';

  @override
  String lookUpNoPack(String language) =>
      'Det finns ingen ordbok för $language på den här enheten.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Ladda ner $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'eller byt språk';

  @override
  String lookUpNoPackOffered(String language) =>
      'Ingen ordbok för $language finns ännu att ladda ner.';

  @override
  String lookUpUnavailable(String language) =>
      'Ordboken för $language kan inte användas.';

  @override
  String get lookUpOpenSettings => 'Öppna ordböckerna i Inställningar';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'substantiv',
    'name': 'egennamn',
    'verb': 'verb',
    'adj': 'adjektiv',
    'adv': 'adverb',
    'pron': 'pronomen',
    'det': 'determinativ',
    'prep': 'preposition',
    'postp': 'postposition',
    'conj': 'konjunktion',
    'intj': 'interjektion',
    'num': 'räkneord',
    'article': 'artikel',
    'particle': 'partikel',
    'prefix': 'prefix',
    'suffix': 'suffix',
    'phrase': 'fras',
    'proverb': 'ordspråk',
    'abbrev': 'förkortning',
    'contraction': 'sammandragning',
    'masculine': 'maskulinum',
    'feminine': 'femininum',
    'neuter': 'neutrum',
    'common': 'utrum',
    'singular': 'singular',
    'plural': 'plural',
    'dual': 'dual',
    'first-person': 'första person',
    'second-person': 'andra person',
    'third-person': 'tredje person',
    'present': 'presens',
    'past': 'dåtid',
    'future': 'framtid',
    'imperfect': 'imperfekt',
    'preterite': 'preteritum',
    'participle': 'particip',
    'infinitive': 'infinitiv',
    'gerund': 'gerundium',
    'indicative': 'indikativ',
    'subjunctive': 'konjunktiv',
    'conditional': 'konditionalis',
    'imperative': 'imperativ',
    'comparative': 'komparativ',
    'superlative': 'superlativ',
    'diminutive': 'diminutiv',
    'nominative': 'nominativ',
    'accusative': 'ackusativ',
    'genitive': 'genitiv',
    'dative': 'dativ',
    'definite': 'bestämd',
    'indefinite': 'obestämd',
    'active': 'aktiv',
    'passive': 'passiv',
    'alternative': 'alternativ form',
  };

  @override
  String get shortcutReaderSection => 'Läsa böcker och PDF-filer';

  @override
  String get diagramBuilderTitleFlowchart => 'Nytt flödesschema';
  @override
  String get diagramBuilderTitleSequence => 'Nytt sekvensdiagram';
  @override
  String get diagramBuilderTitlePie => 'Nytt cirkeldiagram';
  @override
  String get diagramBuilderTitleMindMap => 'Ny tankekarta';
  @override
  String get diagramBuilderEditTitleMindMap => 'Redigera tankekarta';
  @override
  String diagramBuilderSummaryMindMap(int topics) =>
      'Tankekarta. Ämnen: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Lägg till ett ämne under det här';
  @override
  String get diagramBuilderAddTopicBeside =>
      'Lägg till ett ämne bredvid det här';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Ta bort det här ämnet?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Om du tar bort det tas också ämnena under det bort: $count.';
  @override
  String get diagramBuilderShapePlain => 'Ingen kontur';
  @override
  String get diagramBuilderShapeCloud => 'Moln';
  @override
  String get diagramBuilderShapeBang => 'Explosion';
  @override
  String get diagramBuilderTitleGantt => 'Nytt Gantt-schema';
  @override
  String get diagramBuilderEditTitleGantt => 'Redigera Gantt-schema';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Gantt-schema. Uppgifter: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Lägg till en uppgift för att se schemat.';
  @override
  String get diagramBuilderAddTask => 'Uppgift';
  @override
  String get diagramBuilderAddTaskAfter => 'Lägg till en uppgift efter den här';
  @override
  String get diagramBuilderTaskStarts => 'Börjar';
  @override
  String get diagramBuilderTaskEnds => 'Slutar';
  @override
  String get diagramBuilderTaskPrevious => 'När den förra slutar';
  @override
  String get diagramBuilderTaskOnDate => 'På ett datum';
  @override
  String diagramBuilderTaskUntil(String name) => 'Till början av: $name';
  @override
  String get diagramBuilderTaskLasts => 'Varar';
  @override
  String get diagramBuilderTaskHours => 'Timmar';
  @override
  String get diagramBuilderTaskMinutes => 'Minuter';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Skriv det som $format';
  @override
  String get diagramBuilderTaskProgress => 'Framsteg';
  @override
  String get diagramBuilderTaskPlanned => 'Planerad';
  @override
  String get diagramBuilderTaskActive => 'Pågår';
  @override
  String get diagramBuilderTaskDone => 'Klar';
  @override
  String get diagramBuilderTaskCritical => 'Kritisk';
  @override
  String get diagramBuilderTaskMilestone => 'Milstolpe';
  @override
  String get diagramBuilderDaysOff => 'Lediga dagar';
  @override
  String get diagramBuilderDayOff => 'Datum';
  @override
  String get diagramBuilderAxisFormat => 'Datum på axeln';
  @override
  String get diagramBuilderTitleTimeline => 'Ny tidslinje';
  @override
  String get diagramBuilderEditTitleTimeline => 'Redigera tidslinje';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Tidslinje. Perioder: $periods. Händelser: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Lägg till en period för att se tidslinjen.';
  @override
  String get diagramBuilderAddPeriod => 'Period';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Ta bort den här perioden?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Om du tar bort den tas också dess händelser bort: $count.';
  @override
  String get diagramBuilderTitleState => 'Nytt tillståndsdiagram';
  @override
  String get diagramBuilderEditTitleState => 'Redigera tillståndsdiagram';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Tillståndsdiagram. Tillstånd: $states. Pilar: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Lägg till ett tillstånd för att se diagrammet.';
  @override
  String diagramBuilderStatesTab(int count) => 'Tillstånd $count';
  @override
  String get diagramBuilderAddState => 'Tillstånd';
  @override
  String get diagramBuilderAddStateAfter =>
      'Lägg till ett tillstånd efter det här';
  @override
  String get diagramBuilderAddStateBeside =>
      'Lägg till ett tillstånd bredvid det här';
  @override
  String get diagramBuilderShapeStart => 'Start';
  @override
  String get diagramBuilderShapeEnd => 'Slut';
  @override
  String get diagramBuilderShapeFork => 'Delning eller sammanslagning';
  @override
  String get diagramBuilderNoStates =>
      'Inga tillstånd än. Lägg till ett nedan.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Inga pilar än. Förbind två tillstånd med Pil.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Ta bort det här tillståndet?';
  @override
  String diagramBuilderGroupStates(int count) => 'Tillstånd i gruppen: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Inga grupper än. En grupp är ett tillstånd som innehåller andra.';
  @override
  String diagramBuilderNoteOn(String name) => 'Anteckning om: $name';
  @override
  String get diagramBuilderClose => 'Stäng';
  @override
  String get diagramBuilderInsert => 'Infoga';
  @override
  String get diagramBuilderDiscardTitle => 'Kasta det här diagrammet?';
  @override
  String get diagramBuilderDiscardBody =>
      'Det du har gjort här finns inte i anteckningen än.';
  @override
  String get diagramBuilderDiscard => 'Kasta';
  @override
  String get diagramBuilderKeepEditing => 'Fortsätt redigera';
  @override
  String get diagramBuilderPreviewCaption =>
      'Ritat av Niman, så som det visas i anteckningen';
  @override
  String get diagramBuilderMermaidText => 'Mermaid-text';
  @override
  String get diagramBuilderFit => 'Anpassa till vyn';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Flödesschema. Steg: $steps. Pilar: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sekvensdiagram. Deltagare: $participants. Meddelanden och anteckningar: '
      '$items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Cirkeldiagram. Segment: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Lägg till ett steg för att se flödesschemat.';
  @override
  String get diagramBuilderEmptySequence =>
      'Lägg till en deltagare för att se diagrammet.';
  @override
  String get diagramBuilderEmptyPie =>
      'Lägg till ett segment med ett värde över noll för att se diagrammet.';
  @override
  String get diagramBuilderCannotDraw => 'Det här går inte att rita än.';
  @override
  String get diagramBuilderMore => 'Fler åtgärder';
  @override
  String get diagramBuilderDragHandle => 'Dra för att ändra ordning';
  @override
  String get diagramBuilderLabel => 'Etikett';
  @override
  String get diagramBuilderText => 'Text';
  @override
  String get diagramBuilderFrom => 'Från';
  @override
  String get diagramBuilderTo => 'Till';
  @override
  String get diagramBuilderTitle => 'Titel';
  @override
  String get diagramBuilderShowValues => 'Visa värden';
  @override
  String get diagramBuilderSlices => 'Segment';
  @override
  String diagramBuilderTotal(String total) => '$total totalt';
  @override
  String get diagramBuilderAddSlice => 'Segment';
  @override
  String get diagramBuilderValue => 'Värde';
  @override
  String get diagramBuilderValueDown => 'Minska värdet';
  @override
  String get diagramBuilderValueUp => 'Öka värdet';
  @override
  String get diagramBuilderValueInvalid => 'Ange ett tal över noll';
  @override
  String get diagramBuilderDirection => 'Riktning';
  @override
  String get diagramBuilderDirectionDown => 'Ner';
  @override
  String get diagramBuilderDirectionRight => 'Höger';
  @override
  String get diagramBuilderDirectionUp => 'Upp';
  @override
  String get diagramBuilderDirectionLeft => 'Vänster';
  @override
  String diagramBuilderStepsTab(int count) => 'Steg $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Pilar $count';
  @override
  String get diagramBuilderAddStep => 'Steg';
  @override
  String get diagramBuilderAddChoice => 'Val';
  @override
  String get diagramBuilderAddArrow => 'Pil';
  @override
  String get diagramBuilderShape => 'Form';
  @override
  String get diagramBuilderShapeBox => 'Ruta';
  @override
  String get diagramBuilderShapeRounded => 'Rundad ruta';
  @override
  String get diagramBuilderShapePill => 'Pill';
  @override
  String get diagramBuilderShapeChoice => 'Val';
  @override
  String get diagramBuilderShapeCircle => 'Cirkel';
  @override
  String get diagramBuilderNoSteps => 'Inga steg än. Lägg till ett nedan.';
  @override
  String get diagramBuilderNoArrows =>
      'Inga pilar än. Förbind två steg med Pil.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Ta bort det här steget?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Om du tar bort det tas också pilarna som rör det bort: $arrows.';
  @override
  String get diagramBuilderEdit => 'Redigera';
  @override
  String get diagramBuilderNewArrow => 'Ny pil';
  @override
  String get diagramBuilderEditArrow => 'Redigera pil';
  @override
  String get diagramBuilderSwap => 'Byt Från och Till';
  @override
  String get diagramBuilderLine => 'Linje';
  @override
  String get diagramBuilderLineSolid => 'Hel';
  @override
  String get diagramBuilderLineDotted => 'Prickad';
  @override
  String get diagramBuilderLineThick => 'Tjock';
  @override
  String get diagramBuilderLineHidden => 'Dold';
  @override
  String get diagramBuilderEnds => 'Ändar';
  @override
  String get diagramBuilderEndsArrow => 'Pil';
  @override
  String get diagramBuilderEndsBoth => 'Åt båda håll';
  @override
  String get diagramBuilderEndsNone => 'Ingen';
  @override
  String get diagramBuilderEndsCircle => 'Cirkel';
  @override
  String get diagramBuilderEndsCross => 'Kryss';
  @override
  String get diagramBuilderArrowAdd => 'Lägg till pil';
  @override
  String get diagramBuilderArrowSave => 'Spara';
  @override
  String get diagramBuilderAddAfter => 'Lägg till ett steg efter det här';
  @override
  String get diagramBuilderAddBeside => 'Lägg till ett steg bredvid det här';

  @override
  String get diagramBuilderDrawingTab => 'Ritning';

  @override
  String get diagramBuilderListTab => 'Lista';

  @override
  String get diagramBuilderDragToConnect => 'Dra för att koppla';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Lägg till en deltagare efter den här';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Dubbel cirkel';
  @override
  String get diagramBuilderShapeSubroutine => 'Delprocess';
  @override
  String get diagramBuilderShapeDatabase => 'Databas';
  @override
  String get diagramBuilderShapeHexagon => 'Sexhörning';
  @override
  String get diagramBuilderShapeFlag => 'Flagga';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Parallellogram lutat åt höger';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Parallellogram lutat åt vänster';
  @override
  String get diagramBuilderShapeTrapezoid => 'Parallelltrapets';
  @override
  String get diagramBuilderShapeTrapezoidAlt =>
      'Upp och nedvänd parallelltrapets';
  @override
  String get diagramBuilderColour => 'Färg';
  @override
  String get diagramBuilderColourNone => 'Ingen';
  @override
  String get diagramBuilderColourGrey => 'Grå';
  @override
  String get diagramBuilderColourRed => 'Röd';
  @override
  String get diagramBuilderColourOrange => 'Orange';
  @override
  String get diagramBuilderColourYellow => 'Gul';
  @override
  String get diagramBuilderColourGreen => 'Grön';
  @override
  String get diagramBuilderColourTeal => 'Blågrön';
  @override
  String get diagramBuilderColourBlue => 'Blå';
  @override
  String get diagramBuilderColourPurple => 'Lila';
  @override
  String get diagramBuilderColourOther => 'Annan…';
  @override
  String get diagramBuilderColourCustom => 'Anpassad';
  @override
  String diagramBuilderColourClass(String name) => 'Klass: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grupper $count';
  @override
  String get diagramBuilderGroup => 'Grupp';
  @override
  String get diagramBuilderGroupNone => 'Ingen grupp';
  @override
  String get diagramBuilderGroupNew => 'Ny grupp';
  @override
  String diagramBuilderGroupSteps(int count) => 'Steg i gruppen: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Inga grupper än. En grupp är en ram med titel runt några steg.';
  @override
  String get diagramBuilderDirectionAsChart => 'Samma som schemat';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Ta bort den här gruppen?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Innehållet blir kvar. Pilarna som rör gruppen tas också bort: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Ta bort några pilar?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'En pil kan inte röra en tom grupp eller koppla en grupp till det som '
      'finns i den. Pilar som tas bort: $arrows.';
  @override
  String get diagramBuilderKept => 'Behålls som det är skrivet';
  @override
  String diagramBuilderKeptAfter(String name) => 'Efter: $name';
  @override
  String get diagramBuilderKeptAtStart => 'I början';
  @override
  String get diagramBuilderBlock => 'Block';
  @override
  String get diagramBuilderBlockAlt => 'Alternativ';
  @override
  String get diagramBuilderBlockOpt => 'Valfritt';
  @override
  String get diagramBuilderBlockLoop => 'Loop';
  @override
  String get diagramBuilderBlockPar => 'Parallellt';
  @override
  String get diagramBuilderBlockCritical => 'Kritiskt';
  @override
  String get diagramBuilderBlockBreak => 'Avbrott';
  @override
  String get diagramBuilderBlockRect => 'Färgad bakgrund';
  @override
  String get diagramBuilderBlockSection => 'Avsnitt';
  @override
  String get diagramBuilderBlockAddSection => 'Lägg till ett avsnitt';
  @override
  String diagramBuilderBlockEnd(String block) => 'Slut på block: $block';
  @override
  String get diagramBuilderBlockWrap => 'Lägg i ett block';
  @override
  String get diagramBuilderActivationStart => 'Blir aktiv';
  @override
  String get diagramBuilderActivationEnd => 'Inte längre aktiv';
  @override
  String get diagramBuilderActivity => 'Aktivitet';
  @override
  String get diagramBuilderActivityNone => 'Ingen ändring';
  @override
  String get diagramBuilderActivityReceiver => 'Mottagaren blir aktiv';
  @override
  String get diagramBuilderActivitySender => 'Avsändaren är inte längre aktiv';
  @override
  String get diagramBuilderActivityStray =>
      'Den var inte aktiv här, så andra Mermaid-appar godtar inte det här '
      'diagrammet.';
  @override
  String get diagramBuilderNumbering => 'Meddelandenummer';
  @override
  String get diagramBuilderNumberingOn => 'Visas härifrån';
  @override
  String get diagramBuilderNumberingOff => 'Döljs härifrån';
  @override
  String get diagramBuilderNumberingStart => 'Första numret';
  @override
  String get diagramBuilderNumberingStep => 'Öka med';
  @override
  String get diagramBuilderBox => 'Ram';
  @override
  String get diagramBuilderBoxNone => 'Ingen ram';
  @override
  String get diagramBuilderBoxNew => 'Ny ram';
  @override
  String get diagramBuilderParticipants => 'Vilka som deltar';
  @override
  String get diagramBuilderParticipant => 'Deltagare';
  @override
  String get diagramBuilderActor => 'Aktör';
  @override
  String get diagramBuilderName => 'Namn';
  @override
  String get diagramBuilderMoveLeft => 'Flytta åt vänster';
  @override
  String get diagramBuilderMoveRight => 'Flytta åt höger';
  @override
  String get diagramBuilderRemoveParticipantTitle =>
      'Ta bort den här deltagaren?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Om du tar bort den tas också meddelandena och anteckningarna som nämner '
      'den bort: $count.';
  @override
  String get diagramBuilderRemove => 'Ta bort';
  @override
  String get diagramBuilderMessages => 'Meddelanden, i ordning';
  @override
  String get diagramBuilderNoMessages => 'Inga meddelanden än.';
  @override
  String get diagramBuilderAddMessage => 'Meddelande';
  @override
  String get diagramBuilderAddNote => 'Anteckning';
  @override
  String get diagramBuilderReply => 'Svar';
  @override
  String get diagramBuilderMessageKind => 'Pilstil';
  @override
  String get diagramBuilderMsgRequest => 'Förfrågan';
  @override
  String get diagramBuilderMsgLine => 'Linje';
  @override
  String get diagramBuilderMsgDashedLine => 'Streckad linje';
  @override
  String get diagramBuilderMsgCross => 'Kryss';
  @override
  String get diagramBuilderMsgDashedCross => 'Streckat kryss';
  @override
  String get diagramBuilderMsgAsync => 'Asynkron';
  @override
  String get diagramBuilderMsgDashedAsync => 'Streckad asynkron';
  @override
  String get diagramBuilderNotePlacement => 'Var';
  @override
  String get diagramBuilderNoteLeft => 'Till vänster om';
  @override
  String get diagramBuilderNoteRight => 'Till höger om';
  @override
  String get diagramBuilderNoteOver => 'Över';
  @override
  String get diagramBuilderNoteAcross => 'Över till';
  @override
  String get diagramBuilderNoteAcrossNone => 'Bara en';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Redigera flödesschema';
  @override
  String get diagramBuilderEditTitleSequence => 'Redigera sekvensdiagram';
  @override
  String get diagramBuilderEditTitlePie => 'Redigera cirkeldiagram';
  @override
  String get diagramBuilderSave => 'Spara';
  @override
  String get diagramEdit => 'Redigera diagram';
  @override
  String get diagramEditAsText => 'Redigera som text';
  @override
  String get diagramSaveImage => 'Spara som bild';
  @override
  String get diagramRefusedTitle => 'Det här diagrammet kan inte redigeras här';
  @override
  String diagramRefusedLine(int line, String reason) => 'Rad $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Det här diagrammet har för många rader för att redigeras bekvämt här. '
      'Redigera det som text.';
  @override
  String get diagramRefusedNested =>
      'Det här diagrammet ligger i ett citat eller en lista, dit den visuella '
      'redigeraren inte når. Redigera det som text.';
  @override
  String get diagramChangedTitle => 'Diagrammet har ändrats';
  @override
  String get diagramChangedBody =>
      'Diagrammet i anteckningen är inte det du öppnade: det har ändrats under '
      'tiden. Om du sparar skriver du över den ändringen.';
  @override
  String get diagramChangedAddBelow =>
      'Lägg till nedanför som ett nytt diagram';
  @override
  String get diagramIssueComment =>
      'Det innehåller en kommentar (en rad som börjar med %%).';
  @override
  String get diagramIssueDirective => 'Det innehåller ett %%{ }%%-direktiv.';
  @override
  String get diagramIssueFrontMatter =>
      'Det innehåller ett front matter-block (---).';
  @override
  String get diagramIssueStyling =>
      'Det innehåller en stilrad som den visuella redigeraren inte kan koppla '
      'till det den formaterar (class eller linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Det innehåller en subgraph som den visuella redigeraren inte kan '
      'behålla: en med ett namn som redan används, en tom med en pil till sig '
      'eller en riktning utanför alla subgraph.';
  @override
  String get diagramIssueBlock =>
      'Det innehåller ett else, and, option eller end som inte hör till sitt '
      'block.';
  @override
  String get diagramIssueGroup =>
      'Det innehåller en box som är tom eller som rymmer mer än deltagare '
      'sida vid sida.';
  @override
  String get diagramIssueLifeline =>
      'En deltagare skapas eller förstörs längs vägen (create eller destroy).';
  @override
  String get diagramIssueMetadata =>
      'Det innehåller tillgänglighetstext som den visuella redigeraren inte '
      'behåller.';
  @override
  String get diagramIssueEdge =>
      'En pil är skriven i en stil som den visuella redigeraren inte erbjuder.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Något är definierat två gånger, på två olika sätt.';
  @override
  String get diagramIssueMessageArrow =>
      'Ett meddelande använder en pil som den visuella redigeraren inte '
      'erbjuder.';
  @override
  String get diagramIssueNotePlacement =>
      'En anteckning sitter på deltagare på ett sätt som den visuella '
      'redigeraren inte erbjuder.';
  @override
  String get diagramIssueIdentifier => 'Ett id kan inte behållas som det är.';
  @override
  String get diagramIssueValue =>
      'Ett segment har ett värde som inte är över noll.';
  @override
  String get diagramIssueUnknownStatement =>
      'Den visuella redigeraren känner inte igen den här satsen.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid kan inte läsa den här raden.';
  @override
  String get diagramIssueWrongKind =>
      'Det finns inget formulär för den här sortens diagram.';
  @override
  String get diagramIssueNotEquivalent =>
      'Den visuella redigeraren kunde inte skriva tillbaka diagrammet exakt '
      'som det är ritat.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Kräver markören i ett cirkeldiagram, flödesschema eller sekvensdiagram';
  @override
  String get commandNeedReadsAloud => 'Kräver en enhet som kan läsa upp';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Sida $page av $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Sidorna $first–$last av $pages · $percent %';
  @override
  String get comicLookTitle => 'Seriernas utseende';
  @override
  String get comicMoreTooltip => 'Mer för den här serien';
  @override
  String get comicProgressHint => 'Tryck eller dra för att gå till en sida';
  @override
  String get comicAppliesTo => 'Gäller för';
  @override
  String get comicScopeThis => 'Den här serien';
  @override
  String get comicScopeLibrary => 'Alla serier i det här biblioteket';
  @override
  String get comicScopeDevice => 'Alla serier som öppnats utifrån';
  @override
  String comicScopeThisHint(String name) =>
      '$name: de här valen gäller bara här.';
  @override
  String get comicScopeLibraryHint =>
      'Utgångspunkten för varje serie i det här biblioteket.';
  @override
  String get comicScopeDeviceHint =>
      'Utgångspunkten för varje serie som öppnas utanför ett bibliotek, på den '
      'här enheten.';
  @override
  String get comicModeTitle => 'Läsning';
  @override
  String get comicModePages => 'En sida i taget';
  @override
  String get comicModeStream => 'Kontinuerligt flöde';
  @override
  String get comicWidthTitle => 'Sidornas bredd';
  @override
  String get comicWidthAutomatic => 'Automatisk';
  @override
  String get comicWidthCustom => 'Anpassad';
  @override
  String get comicWidthWindow => 'Hela fönstret';
  @override
  String get comicWidthHint => 'På en smalare skärm fyller sidorna den.';
  @override
  String get comicAxisTitle => 'Sidorna bläddras';
  @override
  String get comicAxisHorizontal => 'Vågrätt';
  @override
  String get comicAxisVertical => 'Lodrätt';
  @override
  String get comicDirectionTitle => 'Riktning';
  @override
  String get comicDirectionLtr => 'Från vänster till höger';
  @override
  String get comicDirectionRtl => 'Från höger till vänster';
  @override
  String get comicSpreadsTitle => 'Uppslag med två sidor';
  @override
  String get comicSpreadsNever => 'Aldrig';
  @override
  String get comicSpreadsWide => 'På bred skärm';
  @override
  String get comicSpreadsAlways => 'Alltid';
  @override
  String get comicCoverAloneTitle => 'Omslaget för sig';
  @override
  String get comicCoverAloneHint =>
      'Flyttar paren en sida om uppslagen inte stämmer.';
  @override
  String get comicRecognisedManga => 'Identifierad som manga utifrån ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Identifierad som webtoon';
  @override
  String get comicRecognisedStrips => 'Sidorna är långa remsor';
  @override
  String get comicUseLibraryLook => 'Använd bibliotekets utseende';
  @override
  String get comicUseDeviceLook =>
      'Använd utseendet för serier som öppnats utifrån';
  @override
  String get comicLookSubtitle => 'Sidor eller flöde, riktning, tema';
  @override
  String comicPageLabel(int page) => 'Sida $page';
  @override
  String get comicCopyAreaLink => 'Kopiera länk till det här området';
  @override
  String get annotationPictureHint =>
      'Bilden hamnar i anteckningen, sparad i '
      'bilagemappen, med länken tillbaka hit.';
  @override
  String get annotationPictureFailed =>
      'Ingen bild kunde skapas för den här anteckningen.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Kataloger';
  @override
  String get shelfYourLibrary => 'ditt bibliotek';
  @override
  String get featureOffCatalogs => 'Av: bara bibliotekets egna böcker';
  @override
  String get shelfAddCatalog => 'Lägg till katalog';
  @override
  String get shelfNoCatalogs =>
      'Inga kataloger ännu. Lägg till en för att bläddra bland dess böcker.';
  @override
  String get catalogEdit => 'Redigera';
  @override
  String get catalogEditTitle => 'Redigera katalog';
  @override
  String get catalogRemove => 'Ta bort';
  @override
  String catalogRemoveTitle(String name) => 'Ta bort ”$name”?';
  @override
  String get catalogRemoveBody =>
      'Katalogen tas bort från biblioteket på alla enheter, och dess lösenord '
      'från den här. Redan nedladdade böcker finns kvar.';
  @override
  String get catalogAddressLabel => 'Katalogens adress';
  @override
  String get catalogName => 'Namn';
  @override
  String get catalogPasswordNote =>
      'Lösenordet stannar på den här enheten, i systemets säkra lagring. '
      'Katalogens namn, adress och användare följer med biblioteket: andra '
      'enheter frågar bara efter lösenordet.';
  @override
  String get catalogTry => 'Prova';
  @override
  String get catalogAdd => 'Lägg till';
  @override
  String get catalogPlainWarning =>
      'Adressen är http://: lösenordet och böckerna skickas okrypterat. Det '
      'går bra i ett hemmanätverk eller över VPN.';
  @override
  String catalogFound(String title) => 'OPDS-katalog ”$title”.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS-katalog ”$title”. Den begär användare och lösenord.';
  @override
  String get catalogNeedsCredentials =>
      'Katalogen begär användare och lösenord.';
  @override
  String get catalogCredentialsRefused =>
      'Katalogen godtog inte den här användaren och det här lösenordet.';
  @override
  String get catalogNotOpds => 'Adressen svarar, men inte med en OPDS-katalog.';
  @override
  String get catalogNotFound => 'Det finns ingenting på den här adressen.';
  @override
  String get catalogUnreachable => 'Katalogen gick inte att nå.';
  @override
  String get catalogAddressEmpty => 'Skriv katalogens adress.';
  @override
  String get catalogAddressScheme =>
      'Adressen måste börja med http:// eller https://.';
  @override
  String get catalogAddressCredentials =>
      'Skriv inte användare och lösenord i adressen: de har egna fält.';
  @override
  String get catalogAddressInvalid => 'Det här är inte en webbadress.';
  @override
  String catalogPasswordTitle(String name) => 'Lösenord för ”$name”';
  @override
  String catalogPasswordPrompt(String user) =>
      'Den här enheten har inget lösenord för $user än. Det stannar här, i '
      'systemets säkra lagring.';
  @override
  String get catalogEnterPassword => 'Ange lösenord';
  @override
  String get catalogBack => 'Tillbaka';
  @override
  String get catalogSearchHint => 'Sök i katalogen';
  @override
  String get catalogEmpty => 'Inget här.';
  @override
  String get catalogMoreFailed => 'Nästa sida kunde inte laddas.';
  @override
  String get catalogStateDrm => 'Skyddad av DRM: Niman kan inte öppna den';
  @override
  String get catalogStateNoFormat => 'Inget format som Niman kan öppna';
  @override
  String catalogDownloading(String percent) => 'Laddar ned $percent %';
  @override
  String get catalogDownloadingUnknown => 'Laddar ned…';
  @override
  String get catalogFormats => 'Format';
  @override
  String get catalogFormatNoOpen => 'öppnas inte i Niman';
  @override
  String catalogFromCatalog(String name) => 'Från katalogen $name';
  @override
  String get catalogDownloadIntoLibrary => 'Ladda ned till biblioteket';
  @override
  String get tabShelf => 'Böcker';
  @override
  String get shelfInLibrary => 'I biblioteket';
  @override
  String shelfFromCatalog(String name) => 'från $name';
  @override
  String get shelfFromACatalog => 'från en katalog';
  @override
  String get shelfReading => 'Läser nu';
  @override
  String get shelfAll => 'Alla';
  @override
  String get shelfFound => 'Hittade';
  @override
  String get shelfUnread => 'Olästa';
  @override
  String get shelfRead => 'Lästa';
  @override
  String get shelfComics => 'Serier';
  @override
  String get shelfKind => 'Format';
  @override
  String get shelfState => 'Lässtatus';
  @override
  String get shelfRating => 'Betyg';
  @override
  String get shelfRatingAny => 'Vilket betyg som helst';
  @override
  String get shelfRated => 'Betygsatta';
  @override
  String get shelfUnrated => 'Utan betyg';
  @override
  String shelfStarsAtLeast(int stars) => '$stars stjärnor eller fler';
  @override
  String shelfStars(int stars) => '$stars av 5 stjärnor';

  @override
  String shelfChapters(int count) => '$count kap.';
  @override
  String get shelfWithReview => 'Med recension';
  @override
  String get shelfWithHighlights => 'Med markeringar';
  @override
  String get shelfOrigin => 'Ursprung';
  @override
  String get shelfOriginAny => 'Valfritt ursprung';
  @override
  String get shelfInFolderOnly => 'Bara i mappen';
  @override
  String get shelfAuthor => 'Författare';
  @override
  String get shelfAuthorAny => 'Valfri författare';
  @override
  String get shelfSeries => 'Serie';
  @override
  String get shelfSeriesAny => 'Valfri serie';
  @override
  String get shelfFindName => 'Hitta ett namn';
  @override
  String get shelfYourRating => 'Ditt betyg';
  @override
  String get shelfRatingHint =>
      'Tryck på den valda stjärnan igen för att ta bort den';
  @override
  String get shelfReview => 'Recension';
  @override
  String get shelfReviewHint => 'Vad tyckte du om den?';
  @override
  String get shelfReviewWhere =>
      'Sparas överst i bokens anteckning med kommentarer';
  @override
  String shelfReadOn(String date) => 'Läst den $date';
  @override
  String get shelfMarkRead => 'Markera som läst';
  @override
  String get shelfMarkUnread => 'Markera som oläst';
  @override
  String get shelfReadAgain => 'Läs igen från början';
  @override
  String get shelfBookDetails => 'Om boken';
  @override
  String get shelfVerdictFailed => 'Bokens anteckning kunde inte skrivas';
  @override
  String get shelfSaveCopy => 'Spara en kopia…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Misslyckades för $failed av $total böcker';
  @override
  String get shelfTrashOff =>
      'Papperskorgen är avstängd: en bok som tas bort här skulle inte gå att '
      'få tillbaka';
  @override
  String get shelfOpenPlace => 'Öppna stället';
  @override
  String get shelfSearch => 'Sök i böckerna';
  @override
  String get shelfSearchHint => 'Titel eller författare';
  @override
  String get shelfSort => 'Sortera efter';
  @override
  String get shelfSortLastRead => 'Senast läst';
  @override
  String get shelfSortUnread => 'Olästa först';
  @override
  String get shelfSortTitle => 'Titel';
  @override
  String get shelfSortAdded => 'Datum tillagd';
  @override
  String get shelfSortChapters => 'Kapitel';
  @override
  String get shelfFilters => 'Filter';
  @override
  String get shelfClearFilters => 'Rensa filter';
  @override
  String get shelfNoBooks =>
      'Inga böcker än. Bibliotekets EPUB-filer, PDF-filer och serier visas '
      'här.';
  @override
  String get shelfNoMatch => 'Ingen bok matchar de här filtren.';
  @override
  String get shelfLoadFailed => 'Böckerna kunde inte läsas.';
  @override
  String get catalogStorageFull => 'Det finns inget utrymme kvar på enheten.';
  @override
  String get catalogStorageFailed =>
      'Det går inte att skriva till bibliotekets mapp.';
  @override
  String get catalogDownloadNotBook => 'Katalogen skickade ingen bok.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '”$title” laddades inte ned. $reason';
  @override
  String get booksFolderDefault => 'Böcker';
  @override
  String get unknownAuthorFolder => 'Okänd författare';
  @override
  String get catalogDownloadFolderTitle => 'Mapp för nedladdade böcker';
  @override
  String get catalogDownloadFolderHint =>
      'Böckerna hamnar här, en mapp per författare.';
  @override
  String get catalogReadOnline => 'Läs online';
  @override
  String get catalogPageNotPicture => 'Katalogen skickade ingen bild.';
  @override
  String get catalogPagesNotListed =>
      'Katalogen skickade ingen lista över sidorna i den här serien.';
  @override
  String get catalogPublicTitle => 'Offentliga kataloger';
  @override
  String get catalogPublicAdded => 'Tillagd';
  @override
  String get catalogPublicGutenberg =>
      'Gratis böcker i det fria, på många språk';
  @override
  String get catalogPublicTextos => 'Gratis litterära klassiker på spanska';
  @override
  String get catalogPublicWolneLektury =>
      'Gratis polsk litteratur och skolläsning';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Format';
  @override
  String get convertHow => 'Hur';
  @override
  String get convertWhere => 'Var';
  @override
  String get convertHowBooks => 'Hur, för böckerna';
  @override
  String get convertHowFile => 'En fil per anteckning';
  @override
  String get convertHowFileDetail => 'Undermappar behålls som de är';
  @override
  String get convertHowBook => 'En bok';
  @override
  String get convertHowBookDetail => 'Varje anteckning är ett kapitel';
  @override
  String get convertHowZip => 'Allt i en zip-fil';
  @override
  String get convertHowZipDetail => 'En fil att skicka';
  @override
  String get convertHowOnePdf => 'En PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Varje anteckning på en ny sida, innehållet först';
  @override
  String get convertReasonPdfTooLarge =>
      'Anteckningarna är för stora för en PDF. Gör en zip.';
  @override
  String get convertPerChapterBooks => 'En mapp för varje bok';
  @override
  String get convertWhereOutsideFiles => 'I en ny mapp, på en plats du väljer';
  @override
  String get convertWhereOutsideMixed =>
      'Bara anteckningarnas filer; böcker och sidor blir anteckningar i '
      'biblioteket';
  @override
  String convertWhereLibraryAt(String folder) =>
      'I $folder · tryck för att ändra';
  @override
  String get convertWhereBeside => 'Bredvid originalen';
  @override
  String get convertWhereBesideDetail => 'Varje resultat intill sin fil';
  @override
  String convertLeftOut(String names) =>
      'Inget att konvertera, utelämnat: $names';
  @override
  String convertKindNotes(int n) => 'Anteckningar: $n';
  @override
  String convertKindBooks(int n) => 'Böcker: $n';
  @override
  String convertKindPages(int n) => 'Webbsidor: $n';
  @override
  String get convertOriginalsStay => 'Originalen ligger kvar där de är.';
  @override
  String get convertCounting => 'Räknar anteckningarna…';
  @override
  String get convertNoNotes => 'Det finns ingen anteckning att konvertera här.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Filen kunde inte läsas.';
  @override
  String get convertReasonPrint => 'Sidan kunde inte skrivas ut.';
  @override
  String get convertReasonOther => 'Något gick fel med den här filen.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Stoppa';
  @override
  String get convertStopping => 'Stoppar…';
  @override
  String get convertPaused => 'Pausad medan appen är i bakgrunden';
  @override
  String get convertPreparing => 'Förbereder…';
  @override
  String get convertBusy => 'En annan konvertering pågår redan.';
  @override
  String get convertReportDone => 'Konverteringen är klar';
  @override
  String get convertReportProblems => 'Vissa filer konverterades inte';
  @override
  String get convertReportStopped => 'Konverteringen stoppades';
  @override
  String get convertReportNone => 'Inget konverterades';
  @override
  String convertReportConverted(int n) => 'Konverterade: $n';
  @override
  String convertReportIn(String place) => 'I $place';
  @override
  String convertReportFailed(int n) => 'Inte konverterade: $n';
  @override
  String convertReportNotReached(int n) => 'Ej påbörjade: $n';
  @override
  String get convertReportDiskFull =>
      'Disken är full, så resten konverterades inte.';
  @override
  String get convertReportNoEngine =>
      'PDF-skrivaren är borta, så resten konverterades inte.';
  @override
  String get convertClose => 'Stäng';
  @override
  String get convertNeedsLibrary =>
      'Öppna ett bibliotek för att konvertera filer.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Konverteringen misslyckades: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Konvertera…';
  @override
  String get convertLibraryCommand => 'Konvertera bibliotek…';
  @override
  String get convertBookCommand => 'Konvertera en bok…';
  @override
  String get convertPageCommand => 'Konvertera en webbsida…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Bilagor';
  @override
  String get attachmentsManage => 'Hantera bilagor';
  @override
  String get attachmentsManageSubtitle =>
      'Alla bibliotekets filer, med storlek och anteckningarna som använder '
      'dem';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count fil, $size' : '$count filer, $size';
  @override
  String get attachmentsNone => 'Inga bilagor än';
  @override
  String get attachmentsImages => 'Bilder';
  @override
  String get attachmentsAudio => 'Ljud';
  @override
  String get attachmentsDocuments => 'Dokument';
  @override
  String get attachmentsOther => 'Övrigt';
  @override
  String get attachmentsUnused => 'Oanvända';
  @override
  String get attachmentsDuplicates => 'Dubbletter';
  @override
  String attachmentUsedIn(int notes) => notes == 1
      ? 'Används i $notes anteckning'
      : 'Används i $notes anteckningar';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes anteckning' : '$notes anteckningar';
  @override
  String get attachmentNotUsed => 'Används inte';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      count == 1 ? '$count oanvänd fil, $size' : '$count oanvända filer, $size';
  @override
  String get attachmentsUnusedNone => 'Alla filer används';
  @override
  String get attachmentsUnusedWait =>
      'Biblioteket läses fortfarande. Oanvända filer visas när det är klart.';
  @override
  String get attachmentsUnusedBooks =>
      'Böcker, PDF-filer och serier visas aldrig här.';
  @override
  String get attachmentNoUse => 'Ingen användning hittades';
  @override
  String get attachmentsCheckFirst => 'Kontrollera först';
  @override
  String get attachmentsCheckFirstHint =>
      'Ingen länk leder hit, men namnet står i texten i en anteckning.';
  @override
  String attachmentNamedIn(String note) => 'Nämnd i $note';
  @override
  String get attachmentNamedInTrash => 'Nämnd i en anteckning i papperskorgen';
  @override
  String attachmentsTrashed(int count) => 'Flyttade till papperskorgen: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Radera $count fil för gott ($size)?'
      : 'Radera $count filer för gott ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Papperskorgen är avstängd i det här biblioteket, så de går inte att '
      'få tillbaka. Äldre versioner av anteckningarna kontrolleras inte: '
      'någon kan fortfarande nämna dem.';
  @override
  String attachmentsKept(int count) =>
      'Behållna, eftersom något använder dem: $count';
  @override
  String get attachmentsNotSaved =>
      'En öppen anteckning kunde inte sparas, så inget flyttades.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups grupp, $size att spara'
      : '$groups grupper, $size att spara';
  @override
  String get attachmentsDuplicatesHint =>
      'Filer av samma storlek läses och jämförs.';
  @override
  String get attachmentsDuplicatesFind => 'Hitta dubbletter';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Läser filer: $done av $total';
  @override
  String get attachmentsDuplicatesNone => 'Ingen fil finns två gånger';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count identiska filer, $size vardera';
  @override
  String get attachmentKeepOne => 'Behåll en';
  @override
  String get attachmentsKeepOneHint =>
      'Anteckningarna som använder de andra kopiorna pekas om till den du '
      'behåller, och kopiorna hamnar i papperskorgen.';
  @override
  String get attachmentsStayTitle => 'Några kopior blir kvar';
  @override
  String get attachmentUsedElsewhere => 'Används utanför anteckningarna';
  @override
  String get attachmentNameUnsure => 'Det går inte att söka efter namnet';
  @override
  String get attachmentsUnusedUnread =>
      'Alla filer kunde inte läsas, så det går inte att säga vilka som är '
      'oanvända. Inget flyttades.';
  @override
  String attachmentFrees(String size) => 'Frigör $size';
  @override
  String get attachmentStayLink => 'En länk till filen kunde inte ändras';
  @override
  String get attachmentStayNamed => 'En text innehåller fortfarande namnet';
  @override
  String get attachmentStayChanged => 'Det är inte längre samma fil';
  @override
  String get attachmentStayFile => 'Filen kunde inte flyttas';
  @override
  String attachmentsUndoLeft(int count) => 'Kunde inte återställas: $count';
  @override
  String attachmentsUnread(int count) => 'Kunde inte läsas: $count';

  @override
  String get renameRulesTitle => 'Byt namn med regler';

  @override
  String get renameRulesHint => 'Reglerna tillämpas uppifrån och ned.';

  @override
  String get renameRulesRecipe => 'Recept';

  @override
  String get renameRulesRecipeDateFirst => 'Datum först';

  @override
  String get renameRulesRecipeNumbered => 'Numrerade i ordning';

  @override
  String get renameRulesRecipeAuthorFirst => 'Författare först';

  @override
  String get renameRulesRecipeNone => 'Inga regler';

  @override
  String get renameRulesRecipeSave => 'Spara som recept';

  @override
  String get renameRulesRecipeDelete => 'Ta bort receptet';

  @override
  String get renameRulesRuleClean => 'Städa';

  @override
  String get renameRulesRuleDate => 'Datum';

  @override
  String get renameRulesRuleCase => 'Versaler';

  @override
  String get renameRulesRuleNumber => 'Numrering';

  @override
  String get renameRulesCleanUnderscores => 'Understreck till mellanslag';

  @override
  String get renameRulesCleanSpaces => 'Överflödiga mellanslag';

  @override
  String get renameRulesCleanCopies => 'Kopiornas ”(1)”';

  @override
  String get renameRulesCleanAccents => 'Accenter';

  @override
  String get renameRulesDateFormat => 'Skriv det så här';

  @override
  String get renameRulesDateNone => 'Ta bort det';

  @override
  String get renameRulesPlace => 'Var';

  @override
  String get renameRulesPlaceStart => 'I början';

  @override
  String get renameRulesPlaceEnd => 'I slutet';

  @override
  String get renameRulesPlaceStay => 'Där det står';

  @override
  String get renameRulesCaseSentence => 'Första bokstaven stor';

  @override
  String get renameRulesCaseTitle => 'Varje Ord Med Stor';

  @override
  String get renameRulesCaseLower => 'allt med små';

  @override
  String get renameRulesCaseUpper => 'ALLT MED STORA';

  @override
  String get renameRulesFindBroken => 'Uttrycket är inte klart: regeln väntar.';

  @override
  String get renameRulesTooSlow => 'Uttrycket tar för lång tid: ändra det.';

  @override
  String get renameRulesNumberFrom => 'Börja på';

  @override
  String get renameRulesNumberDigits => 'Siffror';

  @override
  String get renameRulesTwins => 'Om två filer skulle få samma namn';

  @override
  String get renameRulesTwinsNumber => 'Lägg till 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Behåll det gamla namnet';

  @override
  String get renameRulesTwinNumbered => 'Namnet upptaget: numrerat';

  @override
  String get renameRulesTwinLeft => 'Namnet upptaget: oförändrat';

  @override
  String renameRulesLinksFollow(int count) => 'Länkar som följer med: $count';

  @override
  String get renameRulesNothing => 'Inget namn ändras';

  @override
  String renameRulesDone(int count) => 'Omdöpta: $count';

  @override
  String get renameRulesUndoAll => 'Ångra allt';

  @override
  String get renameRulesUndone => 'Namnen är som förut.';

  @override
  String get renameRulesRules => 'Regler';

  @override
  String get renameRulesExample => 'Från ett exempel';

  @override
  String get renameRulesExampleHint =>
      'Skriv ett namn som du vill ha det: Niman hittar reglerna som ger '
      'det.';

  @override
  String get renameRulesExampleAnother => 'Ett exempel till';

  @override
  String get renameRulesExampleFound => 'Regler som hittades';

  @override
  String get renameRulesExampleNone =>
      'Ingen regel ger det här namnet: det gäller bara den här filen.';

  @override
  String get renameRulesExampleEdit => 'Redigera reglerna';

  @override
  String get renameRulesEmpty =>
      'Ingen regel: välj ett recept eller lägg till en.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman-server';
  @override
  String get srvPreview =>
      'Niman-servern är ny: den fungerar, men provas fortfarande ut. Dina '
      'filer finns som alltid kvar på varje enhet; ha en säkerhetskopia av '
      'dem.';
  @override
  String get srvAddress => 'Adress eller länk';
  @override
  String get srvAddressAbout =>
      'Adressen till din egen server, eller en länk du har fått: en inbjudan, '
      'eller en som skapats på en annan av dina enheter.';
  @override
  String get srvContinue => 'Fortsätt';
  @override
  String get srvSetupAbout =>
      'Den här servern är ny. När den startade visade den en '
      'installationskod: den som skriver in koden äger servern.';
  @override
  String get srvSetupCode => 'Installationskod';
  @override
  String get srvYourName => 'Ditt namn, som andra ser det';
  @override
  String get srvRecoverAbout =>
      'Den här servern används redan. För att komma in med den här enheten '
      'skapar du en länk på en annan av dina enheter (Synkronisering, ”Dina '
      'enheter”, ”Lägg till en enhet”) eller skriver in din återställningskod '
      'här.';
  @override
  String srvInvited(String from, String title) =>
      '$from delar ”$title” med dig';
  @override
  String get srvJoinMerges =>
      'Det som finns i det här biblioteket och det som finns på servern blir '
      'ett. Inget raderas: där en fil skiljer sig väljer du.';
  @override
  String get srvChooseLibrary => 'Vilket bibliotek';
  @override
  String get srvNewLibrary => 'Det här biblioteket, nytt på servern';
  @override
  String srvCopiedLibrary(String path) =>
      'En kopia av biblioteket som det var: $path';
  @override
  String get srvRecoveryTitle => 'Återställningskod';
  @override
  String get srvRecoveryBody =>
      'Dina anteckningar är krypterade och servern kan inte öppna dem. Om du '
      'förlorar alla dina enheter är den här koden den enda vägen tillbaka. '
      'Skriv den på papper; den som har den kan läsa allt.';
  @override
  String get srvRecoveryKept => 'Jag har skrivit ner den';
  @override
  String get srvRecoveryAbout =>
      'Den enda vägen tillbaka om du förlorar alla dina enheter';
  @override
  String get srvRecoveryMissing =>
      'Inte nedskriven än: utan den förlorar du det som finns på servern om '
      'du förlorar dina enheter';
  @override
  String get srvLinkQr => 'Länken som QR-kod';
  @override
  String get srvRoleOwner => 'Ägare';
  @override
  String get srvRoleOwnerAbout =>
      'Läser, skriver och bestämmer vilka fler som är med';
  @override
  String get srvRoleEditor => 'Får skriva';
  @override
  String get srvRoleEditorAbout => 'Läser och ändrar allt';
  @override
  String get srvRoleReader => 'Får läsa';
  @override
  String get srvRoleReaderAbout => 'Läser, och kan inte ändra något';
  @override
  String get srvPeople => 'Personer';
  @override
  String srvYou(String name) => '$name (du)';
  @override
  String get srvThroughLibrary => 'från biblioteket';
  @override
  String get srvInvite => 'Bjud in någon';
  @override
  String get srvInviteAbout => 'En länk för en person, giltig i tre dagar';
  @override
  String get srvInviteRole => 'Vad får personen göra?';
  @override
  String srvInviteTitle(String title) => 'Inbjudan till ”$title”';
  @override
  String get srvInviteBody =>
      'Skicka länken till en person: den fungerar en gång, inom tre dagar. '
      'Personen klistrar in den i Niman, under Synkronisering, Niman-server.';
  @override
  String get srvChangeRole => 'Ändra vad personen får göra';
  @override
  String srvRemovePersonTitle(String name) => 'Ta bort $name?';
  @override
  String get srvRemovePersonBody =>
      'Från och med nu tar personen inte emot något nytt. Det som redan finns '
      'på enheterna blir kvar där.';
  @override
  String get srvLeave => 'Lämna det här biblioteket';
  @override
  String get srvLeaveAbout =>
      'Det slutar synkronisera med den här enheten. Dina filer här blir kvar.';
  @override
  String get srvDevices => 'Dina enheter';
  @override
  String get srvDevicesAbout =>
      'Lägg till en till, eller ta bort en du har förlorat';
  @override
  String get srvThisDevice => 'Den här enheten';
  @override
  String get srvUnnamedDevice => 'En enhet utan namn';
  @override
  String srvSeen(String when) => 'Senast här: $when';
  @override
  String get srvAddDevice => 'Lägg till en enhet';
  @override
  String get srvAddDeviceAbout =>
      'En länk för en annan av dina enheter, giltig i en halvtimme';
  @override
  String get srvAddDeviceBody =>
      'Öppna Niman på den andra enheten, under Synkronisering, Niman-server, '
      'och klistra in länken eller rikta kameran mot den. Den ger tillgång '
      'till allt du har på servern: skicka den inte till någon.';
  @override
  String get srvRemoveDevice => 'Ta bort den här enheten';
  @override
  String get srvRemoveDeviceBody =>
      'Den kan inte längre synkronisera, och dina nycklar byts. Du får en ny '
      'återställningskod: den gamla slutar fungera.';
  @override
  String get srvConnected => 'Ansluten';
  @override
  String get srvNotConnected => 'Inte ansluten';
  @override
  String get srvSharedFolder => 'Delad mapp';
  @override
  String get srvSharedNote => 'Delad anteckning';
  @override
  String get srvShareAction => 'Dela…';
  @override
  String get srvShare => 'Dela';
  @override
  String srvShareTitle(String name) => 'Dela ”$name”?';
  @override
  String get srvShareFolderBody =>
      'Den stannar där den är i ditt bibliotek, med allt i den. Sedan bjuder '
      'du in personer, var och en för att läsa eller skriva.';
  @override
  String get srvShareNoteBody =>
      'Den stannar där den är i ditt bibliotek, och bilderna den visar följer '
      'med. Sedan bjuder du in personer, var och en för att läsa eller skriva.';
  @override
  String get srvUnshare => 'Sluta dela';
  @override
  String get srvUnshareAbout =>
      'Alla andra förlorar åtkomsten; det de redan har på sina enheter blir '
      'kvar där. I ditt bibliotek ändras inget.';
  @override
  String get srvPage => 'Serverns sida';
  @override
  String get srvPageAbout =>
      'Serverns status, statistik och inställningar, i webbläsaren';
  @override
  String get srvLiveTitle => 'Skriv tillsammans live';
  @override
  String get srvLiveAbout =>
      'När en anteckning är öppen på två ställen ser var och en den andras '
      'bokstäver och markör';
  @override
  String srvLiveWith(String names) => 'Här nu: $names';
  @override
  String get srvReadOnly => 'Du kan läsa den här anteckningen, inte ändra den';
  @override
  String get srvPlainTitle => 'Läsbar kopia på servern';
  @override
  String get srvPlainAbout =>
      'Servern skriver också filerna i en mapp, att öppna och '
      'säkerhetskopiera. Den som sköter servern kan läsa dem.';
  @override
  String get srvPlainOff =>
      'Mappen raderas från servern, och biblioteket får en ny nyckel.';
  @override
  String get srvVersions => 'På servern';
  @override
  String get srvVersionsAbout => 'Versioner från alla enheter';
  @override
  String get srvDeleted => 'Raderat på servern';
  @override
  String get srvDeletedAbout =>
      'Filer som raderats från någon enhet, att hämta tillbaka';
  @override
  String srvRestored(String path) => 'Återställd: $path';
  @override
  String get srvEraseBody =>
      'Filen och alla dess versioner raderas från servern, och ingen kan '
      'hämta tillbaka dem.';
  @override
  String get srvNothing => 'Inget här';
  @override
  String get srvErrorOffline => 'Servern svarar inte.';
  @override
  String get srvErrorNoAccount =>
      'Servern känner inte till den här enheten, eller gör det inte längre.';
  @override
  String get srvErrorLinkGone =>
      'Länken har redan använts eller är för gammal. Be om en ny.';
  @override
  String get srvErrorWrongCode =>
      'Koden gäller inte, eller gäller inte längre.';
  @override
  String get srvErrorWrongRecovery =>
      'Det här är inte en återställningskod för den här servern.';
  @override
  String get srvErrorAlreadySetUp => 'Den här servern har redan en ägare.';
  @override
  String get srvErrorAlreadyIn => 'Du är redan med.';
  @override
  String get srvErrorLastOwner =>
      'Det måste finnas minst en ägare. Gör först någon annan till ägare.';
  @override
  String get srvErrorCreating =>
      'På den här servern får bara ägaren lägga till bibliotek. Be om en '
      'inbjudan.';
  @override
  String get srvErrorFull => 'Biblioteket har inget utrymme kvar på servern.';
  @override
  String get srvErrorSharedAlready =>
      'Något i det är redan delat. Sluta dela det först.';
  @override
  String get srvErrorRights => 'Det får du inte göra här.';
  @override
  String get srvErrorVersion =>
      'Appens och serverns versioner ligger för långt ifrån varandra. '
      'Uppdatera den äldre.';
  @override
  String get srvErrorNotAServer =>
      'Det finns ingen Niman-server på den här adressen.';
  @override
  String srvErrorOther(String why) => 'Det gick inte: $why';
  @override
  String get sealTitle => 'Kryptering på den här enheten';
  @override
  String get sealAbout =>
      'Filerna i det här biblioteket är krypterade på den här enheten, och '
      'bara Niman öppnar dem, med ett lösenord.';
  @override
  String get sealAboutOthers =>
      'Andra program kan inte längre öppna dem här, och namnen på filer och '
      'mappar går fortfarande att läsa. Dina andra enheter och servern ändras '
      'inte.';
  @override
  String get sealAboutForget =>
      'Utan lösenordet kan ingen öppna de här filerna igen. Skriv ner det.';
  @override
  String get sealAboutLess =>
      'Widgetar visar inget från det här biblioteket, och påminnelser säger '
      'inte vad de gäller.';
  @override
  String get sealAgain => 'Lösenordet igen';
  @override
  String get sealDiffer => 'De två lösenorden är inte lika.';
  @override
  String get sealShort => 'Använd minst 8 tecken.';
  @override
  String get sealWrong => 'Det är inte lösenordet.';
  @override
  String get sealKeep => 'Öppna utan att fråga på den här enheten';
  @override
  String get sealKeepAbout =>
      'Systemet förvarar nyckeln. Den som kan använda den här enheten kan '
      'öppna biblioteket.';
  @override
  String get sealStart => 'Kryptera biblioteket';
  @override
  String get sealWorking => 'Krypterar filerna';
  @override
  String get sealOpening => 'Tar bort krypteringen';
  @override
  String get sealWait =>
      'Låt Niman vara öppet. Om det avbryts går inget förlorat: det '
      'fortsätter nästa gång biblioteket öppnas.';
  @override
  String sealProgress(String done, String all) => '$done av $all filer';
  @override
  String get sealDone => 'Biblioteket är krypterat.';
  @override
  String get sealUndone => 'Biblioteket är inte längre krypterat.';
  @override
  String sealLeft(String files) =>
      'De här filerna kunde inte ändras och är som de var: $files';
  @override
  String sealAsk(String name) => '”$name” är krypterat';
  @override
  String get sealOthers => 'Andra bibliotek';
  @override
  String get sealLock => 'Lås nu';
  @override
  String get sealLockAbout =>
      'Stänger biblioteket, och frågar efter lösenordet nästa gång';
  @override
  String get sealChange => 'Byt lösenord';
  @override
  String get sealNew => 'Nytt lösenord';
  @override
  String get sealChanged => 'Lösenordet har bytts.';
  @override
  String get sealStop => 'Ta bort krypteringen';
  @override
  String get sealStopAbout =>
      'Den som kan använda den här enheten kan läsa filerna igen.';
  @override
  String get sealReminder => 'En påminnelse';
  @override
  String get sealReminderAbout => 'Öppna Niman för att läsa den.';
  @override
  String get sealCopied =>
      'Det här är en läsbar kopia: det du ändrar i den kommer inte tillbaka '
      'till biblioteket.';
  @override
  String srvOutside(String files) =>
      'Dess anteckningar visar filer som inte finns i den: $files. De du '
      'delar den med skulle inte se dem.';
  @override
  String get srvBringIn => 'Flytta in dem och dela';
  @override
  String get srvShareWithout => 'Dela utan dem';
  @override
  String srvMoveIn(String folder) =>
      '”$folder” är delad: alla i den ser det du flyttar dit.';
  @override
  String srvMoveOut(String folder) =>
      '”$folder” är delad: det du flyttar ut ur den försvinner för dem du '
      'delar den med.';
  // End of the sync server.
}
