// The Danish strings.
//
// One class per locale file; see `base.dart` for the contract and
// `strings.dart` for the facade the app calls.
// ignore_for_file: public_member_api_docs, unnecessary_library_directive
library;

import 'package:niman/src/holidays/holiday.dart';
import 'package:niman/src/ui/strings/base.dart';

final class DanishStrings extends Strings {
  const new();

  @override
  List<String> get monthNames => const [
    'januar',
    'februar',
    'marts',
    'april',
    'maj',
    'juni',
    'juli',
    'august',
    'september',
    'oktober',
    'november',
    'december',
  ];
  @override
  List<String> get monthNamesShort => const [
    'jan',
    'feb',
    'mar',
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
    'mandag',
    'tirsdag',
    'onsdag',
    'torsdag',
    'fredag',
    'lørdag',
    'søndag',
  ];
  @override
  List<String> get weekdayNamesShort => const [
    'man',
    'tir',
    'ons',
    'tor',
    'fre',
    'lør',
    'søn',
  ];

  // Settings: editor toggles.
  @override
  String get trashTitle => 'Affald';
  @override
  String get trashOpenTitle => 'Åbn affaldet';
  @override
  String get trashUseTitle => 'Brug affaldet';
  @override
  String get trashSubtitle => 'Når det er slået fra, er sletning permanent';
  @override
  String get trashAutoEmptyTitle => 'Tøm affald automatisk';
  @override
  String get trashAutoEmptySubtitle =>
      'Ældre sletninger forsvinder for altid, når biblioteket åbnes';
  @override
  String trashAutoEmptyValue(int days) => days == 0
      ? 'Aldrig'
      : days == 1
      ? '1 dag'
      : '$days dage';
  @override
  String get debugLogsTitle => 'Fejlfinding-logs';
  @override
  String get debugLogsSubtitle =>
      'Logg appens begivenheder i en buffer i hukommelsen';
  @override
  String get lineNumbersTitle => 'Linjenumre';
  @override
  String get lineNumbersSubtitle =>
      'Vis kolonnen med linjenumre i notateditoren';
  @override
  String get readableLineLengthTitle => 'Læsevenlig linjelængde';
  @override
  String get readableLineLengthSubtitle =>
      'Hold notens tekst i en centreret kolonne i stedet for hele vinduets '
      'bredde';
  @override
  String get noteColumnWidthTitle => 'Kolonnebredde';
  @override
  String get noteColumnWidthSubtitle =>
      'Hvor bred notens kolonne er; 100% er standard';
  @override
  String get keyboardOnOpenTitle => 'Tastatur ved åbning';
  @override
  String get keyboardOnOpenSubtitle =>
      'Viser tastaturet, så snart en note åbnes. Når det er slået fra: ved '
      'første tryk.';
  @override
  String get editorKindSource => 'Markdown-kilde';
  @override
  String get editorKindWysiwyg => 'WYSIWYG';
  @override
  String get editorKindSourceSubtitle =>
      'Teksten med dens symboler, f.eks. # og **';
  @override
  String get editorKindWysiwygSubtitle => 'Formateret tekst, redigeres direkte';
  @override
  String get editorKindLastOn => 'Mindst én editor skal være slået til';
  @override
  String get settingsFolderToCreate => 'oprettes';
  @override
  String get settingsFolderOnUse =>
      'En mappe, der mangler, oprettes, første gang der er brug for den.';
  @override
  String get settingsFolderIsFile => 'Der findes en fil med dette navn';
  @override
  String get settingsFolderUnreadable => 'Kan ikke læses';
  @override
  String get settingsSearchHint => 'Søg i indstillinger';
  @override
  String settingsSearchResults(int count) =>
      count == 1 ? '1 indstilling fundet' : '$count indstillinger fundet';
  @override
  String get settingsSearchNothing =>
      'Ingen indstilling hedder sådan. Prøv et kortere ord, eller åbn:';
  @override
  String get settingsSearchFeaturesHint => 'Alt det, du kan slå til';
  @override
  String get settingsWordsThemes =>
      'mørk, lys, mørkt tema, nattilstand, farver';
  @override
  String get settingsWordsTextSize =>
      'stor tekst, lille tekst, zoom, forstørre, større bogstaver';
  @override
  String get settingsWordsSpelling =>
      'stavning, retskrivning, tastefejl, fejl, rød understregning';
  @override
  String get settingsWordsSync =>
      'sikkerhedskopi, backup, sky, adgangskode, konto, andre enheder';
  @override
  String get settingsWordsShortcuts =>
      'taster, tastekombinationer, genvejstaster, tastatur';
  @override
  String get settingsWordsFolders => 'sti, placering, hvor filer gemmes';
  @override
  String get settingsWordsClock => 'ur, tid';
  @override
  String get settingsWordsTray => 'minimere, baggrund, ikon, lukkeknap';
  @override
  String get settingsWordsFeatures =>
      'forvalg, slå til, slå fra, skjule, forenkle';
  @override
  String get settingsWordsAbout =>
      'om, version, information, hjælp, rapportér et problem';
  @override
  String get settingsWordsProperties => 'metadata, sidehoved, felter';
  @override
  String get settingsWordsOcr => 'scanne, foto, tekst fra billeder';
  @override
  String get settingsWordsTranscription =>
      'stemme, diktering, tale til tekst, optagelse';
  @override
  String get settingsWordsTrash =>
      'gendanne, slettede noter, gamle versioner, fortryde';
  @override
  String get settingsWordsReminders => 'notifikationer, advarsler, alarm';
  @override
  String get settingsWordsNavigation =>
      'nederste bjælke, faner, menu, startside';
  @override
  String get settingsWordsStudy =>
      'flashcards, spredt gentagelse, kortsæt, repetere';
  @override
  String get settingsWordsIndex =>
      'reparere, manglende noter, søgningen finder intet';
  @override
  String get settingsWordsDictionaries =>
      'betydning, definition, slå op, ordforråd';
  @override
  String get settingsToggleOn => 'Til';
  @override
  String get settingsToggleOff => 'Fra';
  @override
  String settingTurnOnFirst(String setting) => 'Slå »$setting« til først';
  @override
  String get switchToWysiwygTooltip => 'Skift til WYSIWYG-editoren';
  @override
  String get switchToSourceTooltip => 'Skift til Markdown-kilden';
  @override
  String get switchToSourceLabel => 'Kilde';
  @override
  String get switchToWysiwygLabel => 'WYSIWYG';
  @override
  // Settings: the section headings the list is grouped under.
  @override
  String get settingsSectionAppearance => 'Udseende og læsning';
  @override
  String get settingsSectionEditor => 'Editor';
  @override
  String get settingsEditorLook => 'Editorens udseende';
  @override
  String get settingsEditorTidy => 'Oprydning i Markdown';
  @override
  String get settingsSectionReminders => 'Påmindelser';
  @override
  String get keyboardShortcutsTitle => 'Genveje';

  // Settings home (issue #104): the groups the areas sit under.
  @override
  String get settingsGroupApp => 'App';
  @override
  String settingsGroupLibrary(String name) => 'Bibliotek $name';
  @override
  String get settingsGroupLibraryHint => 'gælder kun for dette bibliotek';
  @override
  String get settingsGroupAppHint => 'gælder for alle biblioteker';
  @override
  String get settingsAreaGeneral => 'Generelt';
  @override
  String settingsGeneralHint({required bool tray}) =>
      tray ? 'Sprog, meddelelsesområde, opdateringer' : 'Sprog, opdateringer';
  @override
  String get settingsAreaHelp => 'Hjælp og info';
  @override
  String get settingsHelpHint =>
      'Kommandoer, Markdown-snydeark, ændringslog, diagnostik';
  @override
  String get settingsAppearanceHint => 'Tekst, bøger, tegneserier';
  @override
  String get settingsSectionDiagnostics => 'Diagnostik';
  @override
  String get settingsAreaJournal => 'Dagbog og kalender';
  @override
  String get settingsJournalHint => 'Indlæg, begivenheder, påmindelser';
  @override
  String get settingsAreaIndex => 'Indeks og søgning';
  @override
  String get settingsIndexHint => 'PDF-filer og bøger, reparation af indekset';
  @override
  String get settingsSectionSearchMisses =>
      'Hvis søgningen ikke finder en note';
  @override
  String get reindexSubtitle =>
      'Læser noterne fra disken igen. Prøv det her først.';
  @override
  String get rebuildIndexSubtitle => 'Starter helt forfra. Noterne røres ikke.';
  @override
  String get settingsAreaTransfer => 'Import, konvertering, eksport';
  @override
  String get settingsSectionImport => 'Import';
  @override
  String get settingsSectionConvert => 'Konvertering';
  @override
  String get settingsSectionCalendars => 'Kalendere';
  @override
  String get settingsScopeDevice => 'kun på denne enhed';
  @override
  String get settingsScopeLibrary => 'for dette bibliotek, på alle enheder';

  // Settings home rows.
  @override
  String get settingsAreaFolders => 'Mapper og stier';
  @override
  String get settingsAreaTrashHistory => 'Affald og historik';
  @override
  String get settingsAreaKeyboardDisabled =>
      'Kræver et tilsluttet fysisk tastatur';
  @override
  String get settingsSectionUpdates => 'Opdateringer';
  @override
  String get autoUpdateTitle => 'Automatiske opdateringer';
  @override
  String get autoUpdateSubtitle =>
      'Tjek GitHub Releases ved start og hver 6. time';
  @override
  String get checkForUpdatesTitle => 'Søg efter opdateringer';
  @override
  String updateAvailableMessage(Object version) =>
      'Niman $version er tilgængelig';
  @override
  String get updateUpToDate => 'Niman er opdateret';
  @override
  String get updateNoneFound => 'Ingen ny version fundet endnu';
  @override
  String get updateCheckFailed => 'Kunne ikke søge efter opdateringer';
  @override
  String get updateInstallerStarted => 'Installationsprogrammet er startet';
  @override
  String updateDownloading(Object percent) => 'Henter… $percent %';
  @override
  String get updateLater => 'Senere';
  @override
  String get updateInstallPermissionTitle =>
      'Tillad installation af opdateringen';
  @override
  String get updateInstallPermissionBody =>
      'Android spørger én gang, før Niman kan installere sine egne '
      'opdateringer. Slå "Tillad fra denne kilde" til for Niman, og kom '
      'tilbage: installationen fortsætter.';
  @override
  String get updateOpenSettings => 'Åbn indstillinger';
  @override
  String get updateInstallerFailed =>
      'Installationsprogrammet kunne ikke åbnes';
  @override
  String get updateInstallPermissionMissing =>
      'Opdateringen kan ikke installeres, før Niman har tilladelse '
      'til at installere apps. Den downloadede fil er gemt: Download '
      'installerer den uden at hente den igen.';
  @override
  String get updateReleasePage => 'Udgivelsesside';
  @override
  String get updateTestingBuild =>
      'Testversioner opdaterer ikke sig selv: installer den næste manuelt.';
  @override
  String get updateFromAppStore => 'App Store holder Niman opdateret.';
  @override
  String get updateFromReleasePage =>
      'På en computer opdaterer Niman ikke sig selv: hent den nye '
      'version fra GitHub, og installer den, som du installerede denne.';
  @override
  String get settingsSpellCheckTitle => 'Stavekontrol';
  @override
  String get settingsSpellCheckSubtitle =>
      'Understreg fejlstavede ord, mens du skriver.';
  @override
  String get spellCheckDictionaryTitle => 'Ordliste';
  @override
  String get spellCheckDictionarySystem => 'Systemstandard';
  @override
  String get spellCheckDictionaryChoiceTitle => 'Vælg ordlister';
  @override
  String get spellCheckDictionaryChoiceSubtitle =>
      'Vælg alle de sprog, biblioteket er skrevet på. Et ord består, når '
      'en af de valgte ordlister kender det; uden valg afgør '
      'systemsproget.';
  @override
  String get spellCheckNoDictionaries =>
      'Ingen ordlister fundet på dette system.';

  // Spelling review (T-PP-09).
  @override
  String get spellCheckTooltip => 'Stavekontrol';
  @override
  String get spellCheckTitle => 'Stavning';
  @override
  String get spellCheckEmpty => 'Ingen stavefejl.';
  @override
  String get spellLanguageLabel => 'Notens sprog';
  @override
  String get spellLanguageAuto => 'Bibliotekets sprog';
  @override
  String get spellLanguageMissing =>
      'Ingen ordbog til dette sprog: noten kontrolleres ikke.';
  @override
  String get spellCheckUnavailable =>
      'hunspell er ikke installeret på dette system.';
  @override
  String get spellCheckNoSuggestions => 'Ingen forslag';
  @override
  String spellCheckCount(int count) => '$count at gennemgå';
  @override
  String spellCheckLine(int line) => 'linje $line';
  @override
  String get addWordToDictionary => 'Tilføj til ordbog';
  @override
  String get spellCheckIgnore => 'Ignorer';

  @override
  String indentWidthValue(int spaces) => '$spaces mellemrum';

  // Settings: theme (T-M6-05).
  @override
  String get themeBrightnessTitle => 'Lysstyrke';
  @override
  String get themeBrightnessSubtitle =>
      'Lys, mørk eller det enheden er sat til';
  @override
  String get themeBrightnessSystem => 'System';
  @override
  String get themeBrightnessDay => 'Lys';
  @override
  String get themeBrightnessNight => 'Mørk';
  @override
  String get themeTitle => 'Tema';
  @override
  String get themePaletteSystem => 'System';
  // Settings: the themes page (issue #269).
  @override
  String get settingsSectionThemes => 'Temaer';
  @override
  String get themesInUse => 'I brug';
  // Settings: making, renaming, deleting (issue #269).
  @override
  String get themeNewTitle => 'Nyt tema';
  @override
  String get themeNewName => 'Navn';
  @override
  String get themeNewStartFrom => 'Start fra';
  @override
  String get themeNewRandom => 'Tilfældige farver';
  @override
  String get themeNameTaken => 'Der findes allerede et tema med det navn';
  @override
  String themeDeleteBody(String name) =>
      'Slet „$name“? Farverne forsvinder for altid.';
  @override
  String get themeDuplicate => 'Dupliker';
  @override
  String get themeMenuTooltip => 'Temahandlinger';
  // Settings: the theme editor (issue #269).
  @override
  String get themeEdit => 'Rediger';
  @override
  String get themeEditorTitle => 'Rediger tema';
  @override
  String get themeEditorChrome => 'Grænseflade';
  @override
  String get themeEditorMarkdown => 'Markdown';
  @override
  String get themeEditorTaskLists => 'Opgavelister (todo.txt)';
  @override
  String get themeEditorCalendar => 'Kalender';
  @override
  String get calendarNewEvent => 'Ny begivenhed';
  @override
  String get calendarAdd => 'Tilføj';
  @override
  String get calendarEndOptional => 'Slut valgfrit';
  @override
  String get calendarRemindMe => 'Påmind mig';
  @override
  String calendarRemindBefore(int minutes) => '$minutes min før';
  @override
  String get calendarLinePreview => 'Linjen, som den skrives';
  @override
  String get calendarAddEvent => 'Tilføj begivenhed';
  @override
  String get calendarOpenInFile => 'Åbn i calendar.txt';
  @override
  String calendarReminderAt(String time) => 'Påmindelse kl. $time';
  @override
  String get calendarEndsNever => 'Slutter aldrig';
  @override
  String calendarEndsOn(String date) => 'Slutter den $date';
  @override
  String get calendarSkipAction => 'Spring over';
  @override
  String get calendarScopeEditTitle => 'Rediger tilbagevendende begivenhed';
  @override
  String get calendarScopeDeleteTitle => 'Slet tilbagevendende begivenhed';
  @override
  String get calendarScopeThis => 'Denne begivenhed';
  @override
  String get calendarScopeFollowing => 'Denne og følgende begivenheder';
  @override
  String get calendarScopeAll => 'Alle begivenheder';
  @override
  String get calendarEventDay => 'Dag';
  @override
  String get journalCalendarTitle => 'Kalender';
  @override
  String get journalCalendarNewTabTitle => 'Åbn indlæg i en ny fane';
  @override
  String get journalCalendarNewTabSubtitle =>
      'Et indlæg åbnet fra kalenderen får sin egen fane i stedet for at '
      'tage den åbne notes plads. På en telefon forbliver alle noter '
      'åbne i forvejen.';
  @override
  String get journalEventTimesTitle => 'Begivenhedstider';
  @override
  String get journalEventTimesSubtitle =>
      'Som skrevet i filen, eller som et ur i din tidszone';
  @override
  String get journalEventTimesWritten => 'Som skrevet';
  @override
  String get journalEventTimesClock => 'Ur';
  @override
  String get themeEditorRolesHint =>
      'Hver farve hedder det, den eksporterede fil kalder den';
  @override
  String get themeEditorDiscardTitle => 'Kassér ændringer';
  @override
  String get themeEditorDiscardBody => 'De farver, du flyttede, gemmes ikke';
  @override
  String get themeEditorDiscard => 'Kassér';
  @override
  String get themeEditorBadColor => 'Brug #RRGGBB';
  // Settings: moving a theme in and out (issue #269).
  @override
  String get themeExport => 'Eksportér';
  @override
  String themeExportDone(String where) => 'Temaet er eksporteret til $where';
  @override
  String themeFileFailed(String error) => 'Temaet kunne ikke flyttes: $error';
  @override
  String get themeImport => 'Importér';
  @override
  String get themeImportInvalid => 'Den fil er ikke et Niman-tema';
  @override
  String themeImportVersion(int version) =>
      'Dette tema er fra en nyere Niman (version $version)';
  @override
  String themeImportBadRole(String role) =>
      'Filen giver ingen farve til „$role“';

  // Settings: text size (T-M6-12).
  @override
  String get uiTextScaleTitle => 'Grænsefladetekstets størrelse';
  @override
  String get uiTextScaleSubtitle =>
      'Træet, fanerne og dialogboksene; oven på systemindstillingen';
  @override
  String get noteTextScaleTitle => 'Notetekstets størrelse';
  @override
  String get noteTextScaleSubtitle =>
      'Editoren og forhåndsvisningen, som altid er enige';
  @override
  String get sourceFontTitle => 'Skrifttypen i kildekodeeditoren';
  @override
  String get sourceFontSubtitle =>
      'Skrifttypen i kildekodepanelet; forhåndsvisningen beholder notens egen';
  @override
  String get sourceFontMonospace => 'Fastbredde';
  @override
  String get sourceFontSansSerif => 'Uden seriffer';
  @override
  String get sourceFontSerif => 'Med seriffer';
  @override
  String get epubLookTitle => 'Bøgernes udseende';
  @override
  String get epubLookSubtitle =>
      'Tema, skrifttype og tekststørrelse for EPUB-bøger, adskilt fra noterne';
  @override
  String get epubSameAsApp => 'Som appen';
  @override
  String get epubFontTitle => 'Skrifttype';
  @override
  String get epubFontSerif => 'Serif';
  @override
  String get epubFontSans => 'Sans serif';
  @override
  String get epubFontMono => 'Monospace';
  @override
  String get epubTextSizeTitle => 'Tekststørrelse';
  @override
  String get epubScopeThis => 'Denne bog';
  @override
  String get epubScopeAll => 'Alle bøger';
  @override
  String get epubScopeThisHint => 'Det, du ændrer her, gælder kun denne bog';
  @override
  String get epubScopeAllHint => 'For bøger uden egne valg';
  @override
  String get epubUseSharedLook => 'Brug værdierne for alle bøger';
  @override
  String get epubThemeForAll => 'Denne fane gælder alle bøger';
  @override
  String get epubTwoPagesTitle => 'To sider på en bred skærm';
  @override
  String get epubHyphenateTitle => 'Orddeling';
  @override
  String get epubHyphenateMissing => 'Findes ikke for denne bogs sprog';
  @override
  String get epubIndentTitle => 'Indrykning af første linje';
  @override
  String get epubWeightTitle => 'Tekstens tykkelse';
  @override
  String get epubWeightOnlyLiterata => 'Kun med Literata';
  @override
  String get epubTabText => 'Tekst';
  @override
  String get epubTabParagraphs => 'Afsnit';
  @override
  String get epubTabPage => 'Side';
  @override
  String get epubLetterSpacingTitle => 'Afstand mellem bogstaver';
  @override
  String get epubWordSpacingTitle => 'Afstand mellem ord';
  @override
  String get epubLineSpacingTitle => 'Linjeafstand';
  @override
  String get epubParagraphSpacingTitle => 'Afstand mellem afsnit';
  @override
  String get epubMarginTitle => 'Margener';
  @override
  String get epubColumnAsNotes => 'Som noterne';
  @override
  String get epubJustifyTitle => 'Lige margener';
  @override
  String get epubSpacingNone => 'Ingen';
  @override
  String get epubResetTab => 'Nulstil denne fane';
  @override
  String get epubColumnFull => 'Teksten fylder allerede skærmen';

  // Books: reading progress (#1275).
  @override
  String epubProgressBook(int percent, int chapter, int chapters) =>
      '$percent % af bogen · kapitel $chapter af $chapters';
  @override
  String epubProgressTime(String chapter, String book) =>
      'Kapitel ≈ $chapter · Bog ≈ $book';
  @override
  String readingTimeValue(int hours, int minutes) =>
      hours == 0 ? '$minutes min' : '$hours t $minutes min';
  @override
  String get epubProgressShowBook => 'Vis fremskridt i bogen';
  @override
  String get epubProgressShowTime => 'Vis resterende tid';
  @override
  String get epubProgressShowChapter => 'Vis fremskridt i kapitlet';
  @override
  String get epubMoreTooltip => 'Mere til denne bog';

  @override
  String get epubEditAction => 'Rediger tekst';

  @override
  String get epubEditFromHere => 'Rediger herfra';

  @override
  String get epubEditPreviousChapter => 'Forrige kapitel';

  @override
  String get epubEditNextChapter => 'Næste kapitel';

  @override
  String get epubEditChecking => 'Tjekker, om denne bog kan redigeres…';

  @override
  String get epubEditNeedsLibrary =>
      'Føj bogen til biblioteket for at redigere den.';

  @override
  String get epubEditProtected =>
      'Denne bog er beskyttet (DRM): den kan ikke redigeres.';

  @override
  String get epubEditSigned =>
      'Denne bog er signeret af udgiveren: en ændring ville bryde signaturen.';

  @override
  String get epubEditUnsupportedZip =>
      'Denne bogs fil er bygget på en måde, så den ikke kan skrives om '
      'sikkert.';

  @override
  String get epubEditNotABook => 'Denne fil er ikke en EPUB-bog.';

  @override
  String get epubEditUnreadable =>
      'Denne bog kunne ikke læses for at blive tjekket.';

  @override
  String epubEditLocked(String reason) => 'Skrivebeskyttet: $reason';

  @override
  String epubEditChapterLocked(String reason) =>
      'Dette kapitel kan ikke redigeres: $reason';

  @override
  String epubEditChanged(int count) =>
      count == 0 ? 'Ingen ændringer' : '$count afsnit ændret';

  @override
  String get epubEditDraftKept => 'Kladde gemt på denne enhed';

  @override
  String epubEditStrip(int count) => '$count afsnit at gemme';

  @override
  String get epubEditStripMerged =>
      'Bogen blev ændret, efter du skrev disse ændringer. De er anvendt igen, '
      'hvor teksten er den samme.';

  @override
  String get epubEditContinue => 'Fortsæt redigering';

  @override
  String get epubEditDiscard => 'Kassér';

  @override
  String get epubEditDiscardTitle => 'Kassér ændringerne?';

  @override
  String get epubEditDiscardBody =>
      'Ændringerne i denne bog, som ikke er gemt, går tabt. Det kan ikke '
      'fortrydes.';

  @override
  String epubEditUnplacedBanner(int count) =>
      '$count af dine afsnit kunne ikke placeres i den ændrede bog';

  @override
  String get epubEditShow => 'Vis';

  @override
  String get epubEditUnplacedTitle => 'Afsnit, der ikke kunne placeres';

  @override
  String get epubEditUnplacedBody =>
      'Bogen blev ændret, efter du skrev dem. De bevares her, indtil du '
      'sætter dem, hvor de hører hjemme, eller afviser dem.';

  @override
  String get epubEditCopy => 'Kopiér';

  @override
  String get epubEditDismiss => 'Afvis';

  @override
  String get epubEditBookChanged =>
      'Bogen er ændret på disken, siden den blev åbnet. Den læses igen.';

  @override
  String get epubEditLoadFailed =>
      'Dette kapitel kunne ikke åbnes til redigering.';

  @override
  String epubEditEditorLabel(String chapter) => 'Redigerer $chapter';

  @override
  String get epubEditLineBreak => 'Linjeskift i afsnittet';

  @override
  String get epubEditNewParagraph => 'Nyt afsnit';

  @override
  String get epubEditLeaveTitle => 'Forlad med ændringer, der ikke er gemt?';

  @override
  String get epubEditLeaveBody =>
      'Dine ændringer er endnu ikke gemt i bogen. Behold dem som en kladde på '
      'denne enhed for at fortsætte senere, eller kassér dem: det kan ikke '
      'fortrydes.';

  @override
  String get epubEditLeaveKeep => 'Behold kladden og forlad';

  @override
  String get epubEditPreviousChange => 'Forrige ændring';

  @override
  String get epubEditNextChange => 'Næste ændring';

  @override
  String get epubEditNoChangeToShow =>
      'Der er intet at vise i teksten: de resterende ændringer er afsnit, du '
      'har fjernet.';

  @override
  String get epubEditReadTooltip =>
      'Tilbage til læsning. Dine ændringer bliver som en kladde på denne '
      'enhed.';

  @override
  String get epubEditSaveTooltip =>
      'Gennemse ændringerne, og gem dem så i bogen';

  @override
  String get epubEditCancelTooltip =>
      'Forlad editoren. Hvis der er ændringer, vælger du, hvad der sker med '
      'dem.';

  @override
  String get epubReplaceTitle => 'Erstat i bogen';

  @override
  String epubReplaceFound(int hits, int chapters) =>
      '${hits == 1 ? '1 resultat' : '$hits resultater'} i '
      '${chapters == 1 ? '1 kapitel' : '$chapters kapitler'}';

  @override
  String epubReplaceChosen(int count) => '$count valgt';

  @override
  String get epubReplaceChooseAll => 'Vælg alle resultater';

  @override
  String get epubReplaceScope =>
      'Der søges i overskrifter, afsnit, listepunkter, citater og fodnoter; '
      'ikke i tabeller og kode.';

  @override
  String epubReplaceButton(int count) =>
      count == 1 ? 'Erstat det valgte' : 'Erstat de $count valgte';

  @override
  String epubReplaceRow(String before, String after) =>
      '“$before” bliver til “$after”';

  @override
  String epubReplaceDone(int count) => 'Erstattet: $count.';

  @override
  String epubReplaceLeft(int count) => 'Ikke erstattet: $count';

  @override
  String get epubReplaceWhyLocked => 'i tekst, der ikke kan redigeres';

  @override
  String get epubReplaceWhyChanged => 'teksten er ændret i mellemtiden';

  @override
  String get epubReplaceWhyEmpties =>
      'der ville ikke være noget tilbage af afsnittet';

  @override
  String get epubReplaceWhyLink => 'et link ville stå uden tekst';

  @override
  String get epubReplaceWhyUnwritable => 'ordene kan ikke skrives dér';

  @override
  String get epubReplaceWhyUnopened => 'kapitlet kunne ikke åbnes';

  @override
  String get epubLockBytes =>
      'dens tekst kan ikke skrives tilbage byte for byte';

  @override
  String get epubLockNotXml => 'kapitlet er ikke velformet';

  @override
  String get epubLockNoBody => 'kapitlet har ingen brødtekst';

  @override
  String get epubLockNotTraced => 'dens plads i bogen kunne ikke findes';

  @override
  String get epubLockSeveralElements => 'den består af flere elementer i bogen';

  @override
  String get epubLockMergedCells => 'en tabel med flettede celler';

  @override
  String get epubLockNestedTable => 'en tabel i en tabel';

  @override
  String get epubLockUnevenRows =>
      'en tabel, hvis rækker har forskelligt antal celler';

  @override
  String get epubLockSvg => 'en vektortegning';

  @override
  String get epubLockFormula => 'en formel';

  @override
  String get epubLockForeign =>
      'den indeholder et element, som teksten ikke kan beholde';

  @override
  String get epubLockMissingPicture => 'et billede, som bogen ikke har';

  @override
  String get epubLockCode => 'kode';

  @override
  String get epubLockTerm => 'et begreb i en definitionsliste';

  @override
  String get epubLockCallout => 'en fremhævet boks eller et diagram';

  @override
  String get epubLockTextAfterList => 'ord efter en indlejret liste';

  @override
  String get epubLockFrontMatter => 'frontmatter';

  @override
  String get epubLockHtmlBlock => 'en HTML-blok';

  @override
  String get epubLockLinkDefinition => 'en linkdefinition';

  @override
  String get epubLockColumns => 'kolonner';

  @override
  String get epubLockAppBlock => 'en blok, som en bog ikke kan rumme';

  @override
  String get epubLockContents => 'bogens indholdsfortegnelse';

  @override
  String epubFailNotStorable(String what) =>
      'En bog kan ikke gemme dette: $what.';

  @override
  String get epubFailNoteAdded =>
      'En fodnote kan ikke tilføjes: et kapitels fodnoter hører til bogen.';

  @override
  String get epubFailNoteStillCited =>
      'En fodnotes tekst blev fjernet, mens kapitlet stadig henviser til den.';

  @override
  String get epubFailDanglingNote =>
      'Der er en henvisning til en fodnote, som ikke findes.';

  @override
  String get epubFailTableColumns =>
      'En tabels kolonner kan ikke tilføjes eller fjernes.';

  @override
  String get epubFailTableAlignment =>
      'En tabels kolonner kan ikke få en justering.';

  @override
  String get epubFailTaskBox =>
      'Et afkrydsningsfelt kan ikke føjes til et listepunkt eller fjernes fra '
      'det.';

  @override
  String get epubFailKindChange =>
      'En blok kan ikke gøres til denne slags blok.';

  @override
  String get epubFailNoPlace => 'Der er ingen plads i kapitlet til denne blok.';

  @override
  String get epubFailFormatting =>
      'Formateringen af dette afsnit kan ikke ændres.';

  @override
  String get epubFailRunsMerge =>
      'Hvis det fjernes, vil teksten på begge sider løbe sammen i ét afsnit.';

  @override
  String get epubFailItemShape =>
      'Et listepunkt eller en fodnote kan kun rumme én blok.';

  @override
  String get epubFailEmptyChapter => 'Kapitlet ville stå uden tekst.';

  @override
  String get epubFailUnreadable => 'En blok i bogen kunne ikke læses sikkert.';

  @override
  String get epubFailMismatch =>
      'Kapitlet ville ikke kunne læses tilbage, som det blev skrevet.';

  @override
  String get epubFailMalformed => 'Kapitlet ville ikke være velformet.';

  @override
  String get epubEditElsewhere => 'Denne bog redigeres et andet sted.';

  @override
  String epubReviewTitleIn(int count, String book) => count == 1
      ? '1 afsnit ændret i “$book”'
      : '$count afsnit ændret i “$book”';

  @override
  String get epubReviewWorking => 'Læser dine ændringer…';

  @override
  String get epubReviewKindChanged => 'Ændret';

  @override
  String get epubReviewKindReformatted => 'Formatering ændret';

  @override
  String get epubReviewKindAdded => 'Tilføjet';

  @override
  String get epubReviewKindRemoved => 'Fjernet';

  @override
  String get epubReviewKindMoved => 'Flyttet';

  @override
  String get epubReviewBefore => 'Før';

  @override
  String get epubReviewAfter => 'Efter';

  @override
  String get epubReviewUndo => 'Fortryd denne ændring';

  @override
  String epubReviewHintFollow(int count) => count == 1
      ? '1 markering i dine noter opdateres'
      : '$count markeringer i dine noter opdateres';

  @override
  String epubReviewHintLost(int count) => count == 1
      ? '1 markering bliver i sin note, uden plads tilbage i bogen'
      : '$count markeringer bliver i deres noter, uden plads tilbage i bogen';

  @override
  String epubReviewHighlights(int count) => count == 1
      ? '1 fremhævning følger teksten'
      : '$count fremhævninger følger teksten';

  @override
  String epubReviewAnnotations(int count) => count == 1
      ? '1 annotering følger teksten'
      : '$count annoteringer følger teksten';

  @override
  String epubReviewBookmarks(int count) => count == 1
      ? '1 bogmærke følger teksten'
      : '$count bogmærker følger teksten';

  @override
  String epubReviewLinks(int count) => count == 1
      ? '1 link til denne bog opdateres'
      : '$count links til denne bog opdateres';

  @override
  String epubReviewLost(int count) => count == 1
      ? '1 passage har ikke længere plads i bogen. Dens fremhævning bliver i '
            'noten.'
      : '$count passager har ikke længere plads i bogen. Deres fremhævninger '
            'bliver i noterne.';

  @override
  String epubReviewLostItem(String note, String quote) => '$note: “$quote”';

  @override
  String epubReviewQuotesKept(int count) => count == 1
      ? '1 citat, du har ændret i dine noter, bliver stående, som det er.'
      : '$count citater, du har ændret i dine noter, bliver stående, som de '
            'er.';

  @override
  String epubReviewUnread(int count) => count == 1
      ? '1 note kunne ikke læses. Den prøves igen, når du gemmer.'
      : '$count noter kunne ikke læses. De prøves igen, når du gemmer.';

  @override
  String get epubReviewTrash =>
      'Bogen, som den var, kommer i affaldet, hvor du kan gendanne den.';

  @override
  String epubReviewSyncSize(String size) =>
      'Synkroniseringen sender hele filen igen ($size).';

  @override
  String get epubReviewNoTrash =>
      'Affaldet er slået fra: der er ingen vej tilbage til bogen, som den var.';

  @override
  String get epubReviewNoTrashConfirm => 'Gem uden vej tilbage';

  @override
  String get epubReviewCannot => 'Dette afsnit kan ikke skrives';

  @override
  String get epubReviewGoTo => 'Gå til afsnittet';

  @override
  String get epubReviewSave => 'Gem i bogen';

  @override
  String get epubReviewDiscardAll => 'Kassér alle';

  @override
  String get epubReviewKeepWriting => 'Fortsæt med at skrive';

  @override
  String get epubCoverMenu => 'Angiv forside…';

  @override
  String get epubCoverTitle => 'Angiv forside';

  @override
  String get epubCoverCurrent => 'Nuværende forside';

  @override
  String get epubCoverNew => 'Ny forside';

  @override
  String get epubCoverChoose => 'Vælg et billede…';

  @override
  String get epubCoverFromLibrary => 'Fra biblioteket…';

  @override
  String get epubCoverPaste => 'Indsæt et billede';

  @override
  String get epubCoverLink => 'Adresse på et billede';

  @override
  String get epubCoverClipboardEmpty =>
      'Der er ikke noget billede i udklipsholderen.';

  @override
  String get epubCoverNotAPicture =>
      'Dette er ikke et billede, Niman kan læse.';

  @override
  String get epubCoverTooLarge => 'Billedet er for stort.';

  @override
  String get epubRewriteUnsaved =>
      'Bogen er ved at blive redigeret eller har ændringer, der ikke er '
      'gemt. Gem eller kassér dem, og prøv så igen.';

  @override
  String get epubRewriteChangedOnDisk =>
      'Bogen blev ændret på disken i mellemtiden, og intet blev skrevet. Prøv '
      'igen.';

  @override
  String get epubCoverSet => 'Forsiden er angivet.';

  @override
  String get epubCoverSetTrash =>
      'Forsiden er angivet. Bogen, som den var, ligger i papirkurven.';

  @override
  String get epubDetailsMenu => 'Rediger detaljer…';

  @override
  String get epubDetailsTitle => 'Rediger detaljer';

  @override
  String get epubDetailsTitleMissing => 'En bog skal have en titel.';

  @override
  String get epubDetailsAddAuthor => 'Tilføj forfatter';

  @override
  String get epubDetailsSortedAs => 'Sorteres som';

  @override
  String get epubDetailsNumber => 'Nummer';

  @override
  String get epubDetailsNumberWrong =>
      'Skriv et tal, for eksempel 3 eller 2.5.';

  @override
  String get epubDetailsYear => 'År';

  @override
  String get epubDetailsYearWrong => 'Skriv året med cifre, for eksempel 1923.';

  @override
  String get epubDetailsPublisher => 'Forlag';

  @override
  String get epubDetailsLanguageWrong =>
      'Skriv en sprogkode, for eksempel da, en eller pt-BR.';

  @override
  String epubDetailsIdentifier(String id) => 'Identifikator: $id';

  @override
  String get epubDetailsSubjects => 'Emner';

  @override
  String get epubDetailsAddSubject => 'Tilføj et emne';

  @override
  String get epubDetailsDescriptionNote =>
      'Beskrivelsen har formatering, som går tabt, hvis du ændrer den.';

  @override
  String get epubDetailsSavedTrash =>
      'Gemt i bogen. Bogen, som den var, ligger i papirkurven.';

  @override
  String get epubContentsDamaged =>
      'Bogens indholdsfortegnelse ligger i en fil med fejl og kan ikke '
      'redigeres.';

  @override
  String get epubContentsEdit => 'Rediger indholdet';

  @override
  String get epubContentsNone => 'Denne bog har ingen indholdsfortegnelse.';

  @override
  String get epubContentsAddHere => 'Tilføj et punkt her';

  @override
  String get epubContentsFind => 'Find overskrifterne i teksten';

  @override
  String get epubContentsNoHeadings =>
      'Teksten har ingen overskrifter, der ikke allerede er i indholdet.';

  @override
  String get epubContentsNote =>
      'At fjerne et punkt fjerner ikke kapitlet: teksten, fremhævningerne og '
      'linkene bliver, hvor de er.';

  @override
  String get epubContentsNotShown =>
      'Vises ikke under læsning: det har ingen titel eller intet at åbne.';

  @override
  String get epubContentsFromText => 'Fra teksten';

  @override
  String get epubContentsDiffers =>
      'Bogen har to indholdsfortegnelser, til nyere og til ældre læsere, og '
      'de siger ikke det samme. Når de er gemt, gør de.';

  @override
  String get epubContentsOnlyStart =>
      'Intet i dette kapitel kan mærkes, så punktet åbner ved dets '
      'begyndelse.';

  @override
  String get epubContentsEmpty =>
      'En indholdsfortegnelse skal have mindst ét punkt.';

  @override
  String epubContentsLevel(int level) => 'Niveau $level';

  @override
  String get shelfDescriptionMore => 'Vis mere';

  @override
  String get shelfDescriptionLess => 'Vis mindre';

  @override
  String get epubReviewUnplacedNote => 'Ikke placeret: det bliver i din kladde';

  @override
  String get epubReviewEmpty => 'Der er intet at gemme.';

  @override
  String get epubReviewBroken => 'Ændringerne kunne ikke gennemgås.';

  @override
  String get epubReviewBrokenChanged =>
      'Bogen er ændret på disken. Gå tilbage til editoren: bogen læses igen.';

  @override
  String get epubSaving => 'Gemmer…';

  @override
  String get epubSaved => 'Gemt i bogen.';

  @override
  String get epubSaveChanged =>
      'Bogen blev ændret på disken, mens du skrev. Dine ændringer er anvendt '
      'på den nye tekst: gennemse dem, og gem igen.';

  @override
  String get epubSaveUnverified =>
      'Den nye bog stemte ikke med den gamle, så intet er ændret.';

  @override
  String get epubSaveRefused =>
      'Denne bog kan ikke redigeres længere, så intet er ændret.';

  @override
  String get epubSaveUnwritable =>
      'Bogen kunne ikke skrives: der er ingen plads eller ingen tilladelse. '
      'Intet er ændret.';

  @override
  String get epubSaveStale =>
      'Teksten ændrede sig, mens ændringerne blev kontrolleret. Gennemse dem, '
      'og gem igen.';

  @override
  String epubSavedNotesFailed(int count) => count == 1
      ? 'Bogen er gemt, men 1 note kunne ikke opdateres.'
      : 'Bogen er gemt, men $count noter kunne ikke opdateres.';

  @override
  String get epubSaveTryAgain => 'Prøv igen';

  @override
  String get epubSaveUnexpected =>
      'Bogen kunne ikke gemmes. Intet er ændret; detaljerne står i loggen.';

  @override
  String get epubShowControlsHint => 'Vis betjeningen';
  @override
  String get epubStatusClockTitle => 'Klokkeslæt i fuld skærm';
  @override
  String get epubStatusBatteryTitle => 'Batteri i fuld skærm';
  @override
  String get epubStatusSubtitle => 'Mens du læser en bog i fuld skærm';

  // Books: read aloud (#1276).
  @override
  String get readAloud => 'Læs højt';
  @override
  String get readAloudFromHere => 'Læs højt herfra';
  @override
  String get readAloudStop => 'Stop oplæsningen';
  @override
  String get readAloudPrevious => 'Forrige afsnit';
  @override
  String get readAloudNext => 'Næste afsnit';
  @override
  String get readAloudPause => 'Pause';
  @override
  String get readAloudResume => 'Fortsæt';
  @override
  String readAloudSpeed(String speed) => 'Hastighed $speed';
  @override
  String get readAloudSpeedTitle => 'Hastighed';
  @override
  String get readAloudVoice => 'Stemme';
  @override
  String get readAloudVoiceTitle => 'Stemme og hastighed';
  @override
  String readAloudVoiceNumber(int n) => 'Stemme $n';
  @override
  String get readAloudDefault => 'Standardstemme';
  @override
  String get readAloudLanguage => 'Sprog';
  @override
  String get readAloudFromBook => 'fra bogen';
  @override
  String get readAloudOnDevice => 'på enheden';
  @override
  String get readAloudNeedsNetwork => 'kræver netværk';
  @override
  String readAloudListen(String voice) => 'Lyt til $voice';
  @override
  String get readAloudSettings => 'Indstillinger for tekst til tale';
  @override
  String get readAloudBackToVoice => 'Tilbage til stemmen';
  @override
  String readAloudWhere(String chapter, int paragraph, int paragraphs) =>
      '$chapter · afsnit $paragraph af $paragraphs';
  @override
  String get readAloudPaused => 'På pause';
  @override
  String get readAloudDeviceVoice => 'enhedens stemme';
  @override
  String readAloudNoVoiceTitle(String language) => 'Ingen stemme på $language';
  @override
  String readAloudNoVoiceBody(String language) =>
      'Denne bog er på $language, men enheden har ingen stemme til det. Du kan '
      'installere en i systemets indstillinger for tekst til tale eller få den '
      'læst op med standardstemmen.';
  @override
  String get readAloudUseDefault => 'Brug standardstemmen';
  @override
  String get readAloudInstallVoice => 'Installer en stemme';
  @override
  String get readAloudSample => 'Sådan læser denne stemme.';
  @override
  String get readAloudChannel => 'Oplæsning';

  // Settings: preview mode.
  // Settings: editor formatting.
  @override
  String get linkTypeTitle => 'Linkformat';
  @override
  String get linkTypeSubtitle => 'Hvad linkknappen i editoren indsætter';
  @override
  String get linkTypeWikilink => 'Wikilink';
  @override
  String get linkTypeMarkdown => 'Markdown';
  @override
  String get linkUpdateTitle => 'Opdater links efter omdøbning eller flytning';
  @override
  String get linkUpdateSubtitle =>
      'Hvad der sker med links til en note eller mappe, der omdøbes eller '
      'flyttes';
  @override
  String get linkUpdateAutomatic => 'Automatisk';
  @override
  String get linkUpdateAsk => 'Spørg hver gang';
  @override
  String get linkUpdateNever => 'Aldrig';
  @override
  String get linkUpdateAskTitle => 'Opdater links?';
  @override
  String linkUpdateAskBody(int notes) =>
      'Noter, der linker til det flyttede: $notes. Opdater deres links?';
  @override
  String get linkUpdateConfirm => 'Opdater';
  @override
  String get linkUpdateKeep => 'Lad dem være';
  @override
  String get newItemLocationTitle => 'Nye noter og mapper placeres i';
  @override
  String get newItemLocationRoot => 'Bibliotekets rodmappe';
  @override
  String get newItemLocationOpenNote => 'Mappen med den åbne note';
  @override
  String get indentWidthTitle => 'Indrykningens bredde';
  @override
  String get indentWidthSubtitle =>
      'Mellemrum, der tilføjes pr. indrykningsniveau i editoren';

  // Settings: language (T-L10N-04).
  @override
  String get languageTitle => 'Sprog';
  @override
  String get languageSubtitle => 'Sproget på appens egen tekst';
  @override
  String get languageSystem => 'System';
  @override
  String get weekStartTitle => 'Ugens første dag';
  @override
  String get weekStartSubtitle =>
      'Hvor kalenderne starter ugen. Systemets som standard; en dag valgt her '
      'gælder på alle bibliotekets enheder.';
  @override
  String get weekStartSystem => 'System';

  // List note kind (T-TK-02).
  @override
  String get listAddHint => 'Tilføj et element';
  @override
  String get listAddTooltip => 'Tilføj et element';
  @override
  String get listEmpty => 'Ingen elementer endnu';
  @override
  String get listDragHandleLabel => 'Omordn element';
  @override
  String get shoppingListName => 'Indkøbsliste';
  @override
  String get checklistName => 'Tjekliste';
  @override
  String get shoppingQuantityLabel => 'Antal';

  // Audio note kind (issue #56).
  @override
  String get audioEmpty => 'Ingen optagelser endnu';
  @override
  String get audioRecord => 'Optag';
  @override
  String get audioStop => 'Stop';
  @override
  String get audioPlay => 'Afspil';
  @override
  String get audioDelete => 'Slet optagelse';
  @override
  String get audioImport => 'Importér en lydfil';
  @override
  String get audioRecording => 'Optager…';
  @override
  String get audioPermissionDenied =>
      'Adgang til mikrofonen nægtet — den er nødvendig for at optage.';
  @override
  String get newAudioNoteTitle => 'Ny stemmenote';
  @override
  String get newAudioNoteDefault => 'Min optagelse';
  @override
  String get showAudioTooltip => 'Vis optagelser';
  @override
  String get audioMessageHint => 'Skriv en note…';
  @override
  String get audioSend => 'Send';
  @override
  String get audioRename => 'Omdøb optagelse';
  @override
  String get audioDescriptionHint => 'Beskriv denne optagelse…';
  @override
  String get audioEditDescription => 'Rediger beskrivelse';
  @override
  String get audioCopyDescription => 'Kopiér beskrivelse';
  @override
  String get audioDescriptionCopied => 'Beskrivelse kopieret';
  @override
  String get audioDeleteNote => 'Slet note';
  @override
  String get audioEditNote => 'Rediger note';
  @override
  String get audioPause => 'Pause';
  @override
  String get audioSpeed => 'Afspilningshastighed';
  @override
  String get audioEditTitle => 'Rediger titel';
  @override
  String get audioTitleHint => 'Giv optagelsen en titel…';
  @override
  String audioUntitled(int n) => 'Optagelse $n';
  @override
  String get audioMoreActions => 'Flere handlinger';
  @override
  String get audioDiscardRecording => 'Kassér optagelse';
  @override
  String get audioPauseRecording => 'Sæt optagelsen på pause';
  @override
  String get audioResumeRecording => 'Genoptag optagelsen';
  @override
  String get audioRecordingPaused => 'På pause';
  @override
  String get audioSavingRecording => 'Gemmer…';

  @override
  String get audioSlideUpToLock => 'Skub op for at låse';
  @override
  String get audioPlayFailed => 'Lyden kunne ikke afspilles';

  // Launcher quick actions (T-SC-02), in the order they are published.
  @override
  String get shortcutQuickNote => 'Kviknote';
  @override
  String get trayOpen => 'Åbn Niman';
  @override
  String get trayQuit => 'Afslut';
  @override
  String get closeToTrayTitle => 'Luk til bakken';
  @override
  String get closeToTraySubtitle =>
      'Vinduets × skjuler Niman og lader det køre, så påmindelser stadig '
      'kommer. Afslut fra ikonets menu.';
  @override
  String get shortcutNewTodo => 'Ny opgave';
  @override
  String get shortcutNewNote => 'Ny note';
  @override
  String get shortcutNewList => 'Ny liste';
  @override
  String get shortcutNewAudio => 'Ny stemmenote';
  @override
  String get shortcutToggleSidebar => 'Vis eller skjul filtræet';
  @override
  String get shortcutCloseTab => 'Luk den aktuelle note';
  @override
  String get shortcutReopenTab => 'Genåbn lukket fane';
  @override
  String get shortcutNextTab => 'Næste åbne note';
  @override
  String get shortcutPreviousTab => 'Forrige åbne note';
  @override
  String get shortcutNoteBack => 'Tilbage';
  @override
  String get shortcutNoteForward => 'Frem';
  @override
  String get shortcutEditorSection => 'I editoren';
  @override
  String get shortcutFormatSection => 'Formatering';
  @override
  String get shortcutCursorSection => 'Markør og markering';
  @override
  String get cursorWordLeft => 'Ord til venstre';
  @override
  String get cursorWordRight => 'Ord til højre';
  @override
  String get cursorRowStart => 'Starten af rækken';
  @override
  String get cursorRowEnd => 'Slutningen af rækken';
  @override
  String get cursorLineStart => 'Starten af linjen';
  @override
  String get cursorLineEnd => 'Slutningen af linjen';
  @override
  String get cursorNoteStart => 'Starten af noten';
  @override
  String get cursorNoteEnd => 'Slutningen af noten';
  @override
  String get cursorParagraphUp => 'Forrige afsnit';
  @override
  String get cursorParagraphDown => 'Næste afsnit';
  @override
  String get cursorPageUp => 'Side op';
  @override
  String get cursorPageDown => 'Side ned';
  @override
  String get cursorDeleteWordBefore => 'Slet ordet før';
  @override
  String get cursorDeleteWordAfter => 'Slet ordet efter';
  @override
  String get cursorDeleteToLineStart => 'Slet til starten af linjen';
  @override
  String get cursorDeleteToLineEnd => 'Slet til slutningen af linjen';
  @override
  String cursorSelect(String what) => 'Markér: $what';
  @override
  String get shortcutFind => 'Find';
  @override
  String get shortcutReplace => 'Find og erstat';
  @override
  String get shortcutSavingNote =>
      'Retninger gemmes automatisk, så der er ingen genvej til at gemme.';

  // Editor status bar.
  @override
  String get noteStatusLoading => 'Indlæser…';
  @override
  String get noteStatusSaving => 'Gemmer…';
  @override
  String get noteStatusUnsaved => 'Ikke gemt';
  @override
  String get noteStatusSaved => 'Gemt';
  @override
  String get noteStatusError => 'Fejl';
  @override
  String get noteStatusSaveFailed => 'Ikke gemt · prøv igen';
  @override
  String get noteSaveFailedSnack =>
      'Noten kunne ikke gemmes. Niman prøver igen.';
  @override
  String get noteStatusGone => 'Ikke på disken · gem igen';
  @override
  String get noteGoneSnack =>
      'Denne note findes ikke længere på disken. Teksten er bevaret her '
      '– tryk på status for at gemme den igen.';
  @override
  String noteHeldSaveFailed(String name) =>
      'Kunne ikke gemme "$name". Teksten er bevaret i hukommelsen.';
  @override
  String get noteChangedOnDisk =>
      'Et andet program har ændret noten. Den version er gemt i historikken.';
  @override
  String get noteNotText =>
      'Denne fil er ikke en tekstnote, så Niman kan ikke vise den her.';
  @override
  String get noteReadAsWindows1252 =>
      'Denne fil er ikke i UTF-8, så den blev læst som Windows-1252. Ved '
      'gemning skrives den som UTF-8.';
  @override
  String get noteLoadFailed => 'Noten kunne ikke åbnes.';
  @override
  String get noteLoadMissing => 'Notens fil findes ikke længere på disken.';
  @override
  String get noteLoadDenied => 'Niman har ikke tilladelse til at læse noten.';
  @override
  String get noteLoadLocked =>
      'Et andet program bruger noten. Prøv igen om et øjeblik.';
  @override
  String wordCount(int count) => '$count ord';
  @override
  String wordGoalTooltip(int count, int goal) => 'Ordmål: $count / $goal';
  @override
  String get outlineTooltip => 'Oversigt';
  @override
  String get outlineNoHeadings => 'Ingen overskrifter';
  @override
  String get outlineNoTitle => '(ingen titel)';

  // Editor toolbar: one name per button.
  @override
  String get toolbarBold => 'Fed';
  @override
  String get toolbarItalic => 'Kursiv';
  @override
  String get toolbarStrikethrough => 'Gennemstregning';

  @override
  String get toolbarHighlight => 'Fremhævning';
  @override
  String get toolbarSuperscript => 'Hævet';
  @override
  String get toolbarUnderline => 'Understregning';
  @override
  String get toolbarLink => 'Link';
  @override
  String get toolbarCode => 'Kodeblok';
  @override
  String get toolbarImage => 'Indsæt billede';
  @override
  String get toolbarTable => 'Tabel';

  @override
  String get toolbarColumns => 'Kolonner';

  @override
  String get columnsLeft => 'Venstre kolonne';

  @override
  String get columnsRight => 'Højre kolonne';
  @override
  String get tableRow => 'Række';
  @override
  String get tableColumn => 'Kolonne';
  @override
  String get tableAddRowAbove => 'Indsæt række over';
  @override
  String get tableAddRowBelow => 'Indsæt række under';
  @override
  String get tableMoveRowUp => 'Flyt række op';
  @override
  String get tableMoveRowDown => 'Flyt række ned';
  @override
  String get tableDuplicateRow => 'Dupliker række';
  @override
  String get tableDeleteRow => 'Slet række';
  @override
  String get tableAddColumnLeft => 'Indsæt kolonne til venstre';
  @override
  String get tableAddColumnRight => 'Indsæt kolonne til højre';
  @override
  String get tableMoveColumnLeft => 'Flyt kolonne til venstre';
  @override
  String get tableMoveColumnRight => 'Flyt kolonne til højre';
  @override
  String get tableAlignLeft => 'Venstrejuster';
  @override
  String get tableAlignCenter => 'Centrer';
  @override
  String get tableAlignRight => 'Højrejuster';
  @override
  String get tableDuplicateColumn => 'Dupliker kolonne';
  @override
  String get tableDeleteColumn => 'Slet kolonne';
  @override
  String get tableSortAscending => 'Sorter efter kolonne (A → Z)';
  @override
  String get tableSortDescending => 'Sorter efter kolonne (Z → A)';
  @override
  String get tableAddRow => 'Tilføj række';
  @override
  String get tableAddColumn => 'Tilføj kolonne';
  @override
  String get cheatsheetTitle => 'Markdown-snydeark';
  @override
  String get cheatsheetCopy => 'Kopiér';
  @override
  String get cheatsheetCopied => 'Kopieret';
  @override
  String get copyCode => 'Kopiér kode';
  @override
  String get codeCopied => 'Kode kopieret';
  @override
  String get cheatsheetInsert => 'Indsæt i noten';
  @override
  String get cheatHeadings => 'Overskrifter';
  @override
  String get cheatEmphasis => 'Fed, kursiv, gennemstreget';
  @override
  String get cheatHtmlFormats => 'Understreget, hævet, sænket';
  @override
  String get cheatLists => 'Lister';
  @override
  String get cheatChecklists => 'Tjeklister';
  @override
  String get cheatQuotes => 'Citater';

  @override
  String get cheatCallouts => 'Fremhævede blokke';
  @override
  String get cheatLinks => 'Links';
  @override
  String get cheatWikilinks => 'Links til noter';
  @override
  String get cheatEmbeds => 'Billeder og indlejringer';
  @override
  String get cheatTags => 'Tags';
  @override
  String get cheatInlineCode => 'Kode i en sætning';
  @override
  String get cheatCodeBlocks => 'Kodeblokke';
  @override
  String get cheatMath => 'Matematik';
  @override
  String get cheatTables => 'Tabeller';

  @override
  String get cheatColumns => 'Kolonner';
  @override
  String get cheatFootnotes => 'Fodnoter';
  @override
  String get cheatRule => 'Vandret linje';
  @override
  String get cheatFrontmatter => 'Frontmatter';
  @override
  String get cheatEpubMetadata => 'EPUB-metadata';
  @override
  String get cheatTemplates => 'Skabelonpladsholdere';
  @override
  String get menuAddLink => 'Tilføj link';
  @override
  String get menuAddExternalLink => 'Tilføj eksternt link';
  @override
  String get menuOpenLink => 'Åbn link';
  @override
  String get menuCopyLink => 'Kopiér link';
  @override
  String get menuFormat => 'Format';
  @override
  String get menuParagraph => 'Afsnit';
  @override
  String get menuInsert => 'Indsæt';
  @override
  String get menuBody => 'Brødtekst';
  @override
  String get formatSubscript => 'Sænket';
  @override
  String get formatInlineCode => 'Kode';
  @override
  String get insertFootnote => 'Fodnote';
  @override
  String get insertCallout => 'Fremhævet blok';
  @override
  String get insertRule => 'Vandret linje';
  @override
  String get insertCodeBlock => 'Kodeblok';
  @override
  String get insertMathBlock => 'Matematikblok';
  @override
  String get menuHeadingWord => 'Overskrift';
  @override
  String get toolbarHeading => 'Overskrift';
  @override
  String get toolbarList => 'Liste';
  @override
  String get toolbarOrderedList => 'Nummereret liste';
  @override
  String get toolbarChecklist => 'Tjekliste';
  @override
  String get toolbarQuote => 'Citat';
  @override
  String get toolbarIndent => 'Indryk';
  @override
  String get toolbarOutdent => 'Udryk';

  // Editor tools (#136): the Tools button, the sheet it opens, and
  // the list count that is the first tool in it.
  @override
  String get toolbarTools => 'Værktøjer';
  @override
  String get formatPanelOpen => 'Formateringspanel';
  @override
  String get toolbarInlineMath => 'Formel i teksten';
  @override
  String get toolbarEmbedNote => 'Indlejr en note';
  @override
  String get formatPanelBack => 'Tilbage til tastaturet';
  @override
  String get formatPanelBody => 'Tekst';
  @override
  String get formatPanelImage => 'Billede';
  @override
  String get formatPanelNoImage =>
      'Uden for et bibliotek er der ikke noget sted at kopiere billedet til';
  @override
  String get editorToolsTitle => 'Editorværktøjer';
  @override
  String get toolCountListTitle => 'Tæl en liste';
  @override
  String get toolCountListSubtitle =>
      'Lægger sammen, hvad rækkerne nævner, som en tjekliste';
  @override
  String get toolCountListNeedsList => 'Denne note har ingen liste at tælle';
  @override
  String get tallySourceLabel => 'Liste';
  @override
  String get tallyCutLabel => 'Læs hver række som';
  @override
  String get tallyCutDash => 'Navn - værdier';
  @override
  String get tallyCutColon => 'Navn: værdier';
  @override
  String get tallyCutCommas => 'Værdier adskilt af komma';
  @override
  String get tallyCutWhole => 'Hele rækken som én værdi';
  @override
  String get tallySortLabel => 'Rækkefølge';
  @override
  String get tallySortCount => 'Flest først';
  @override
  String get tallySortAlphabetical => 'Alfabetisk';
  @override
  String get tallySortFirstSeen => 'Som anført';
  @override
  String get tallyInsert => 'Indsæt';
  @override
  String get tallyUpdate => 'Opdater';
  @override
  String get tallyNothingToCount => 'Her er intet at tælle';
  @override
  String get headingDialogTitle => 'Overskriftsniveau';

  // Toolbar settings (T-TB-05).
  @override
  String get toolbarSettingsTitle => 'Editorværktøjslinje';
  @override
  String get toolbarSettingsHint =>
      'Træk for at omordne; øjet viser eller skjuler en knap.';
  @override
  String get toolbarShowButton => 'Vis';
  @override
  String get toolbarHideButton => 'Skjul';
  @override
  String get toolbarResetOrder => 'Gendan standard';

  // Preview switch (phone mode).
  @override
  String get showPreviewTooltip => 'Vis forhåndsvisning';
  @override
  String get showEditorTooltip => 'Vis editor';
  @override
  String get noteModeEdit => 'Rediger';
  @override
  String get noteModeRead => 'Læs';
  // Raw-HTML table fallback.

  // Search (T-M3-05).
  @override
  String get searchHint => 'Søg i noter';
  @override
  String get searchModeWords => 'Ord';
  @override
  String get searchModeContains => 'Indeholder';
  @override
  String get searchEmptyHint =>
      'Skriv for at søge i biblioteket. Tilføj filtre som #tag, in:mappe eller '
      'status:draft; knappen ? viser syntaksen';
  @override
  String get searchTooShortHint => 'Skriv mindst 2 tegn';
  @override
  String get searchBooksTitle => 'Søg i PDF-filer og bøger';
  @override
  String get searchBooksSubtitle =>
      'Læser teksten i bibliotekets PDF-filer og EPUB-bøger i '
      'baggrunden, så søgningen kan finde den. Det tager minutter til '
      'timer, og ordene gemmes kun i en fil på denne enhed.';
  @override
  String searchBooksProgress(int done, int total) =>
      'Læste bøger: $done / $total';
  @override
  String searchBooksUnreadable(int count) => 'Kunne ikke læses: $count';
  @override
  String get searchBooksNone =>
      'Ingen PDF-filer eller EPUB-bøger i biblioteket';
  @override
  String get searchNoMatches => 'Ingen resultater';
  @override
  String get searchLoadMore => 'Vis mere';
  @override
  String get searchFiltersTooltip => 'Filtre';
  @override
  String get searchFilterTag => 'Tag';
  @override
  String get searchFilterFolder => 'Mappe';
  @override
  String get searchFilterModifiedSince => 'Ændret siden';
  @override
  String get searchFilterModifiedBefore => 'Ændret før';
  @override
  String get searchFilterCreatedSince => 'Oprettet siden';
  @override
  String get searchFilterCreatedBefore => 'Oprettet før';
  @override
  String get searchFilterHasLinks => 'Har links';
  @override
  String get searchFilterHasTasks => 'Har åbne opgaver';
  @override
  String get searchFilterType => 'Notetype';
  @override
  String get searchFilterLinksTo => 'Linker til';
  @override
  String get searchOrderRelevance => 'Relevans';
  @override
  String get searchHelpTitle => 'Søgesyntaks';
  @override
  String get searchHelpWords =>
      'Begge ord; det sidste også som begyndelsen på et ord';
  @override
  String get searchHelpPhrase => 'Den præcise frase';
  @override
  String get searchHelpNot => 'Uden ordet';
  @override
  String get searchHelpOr => 'Det ene eller det andet (OR med stort)';
  @override
  String get searchHelpTag => 'Har tagget';
  @override
  String get searchHelpField => 'Frontmatter-felt (status = draft virker også)';
  @override
  String get searchHelpFolder => 'I mappen';
  @override
  String get searchHelpDates =>
      'Ændret eller oprettet: et år, en måned eller en dag, med > < >= <=';
  @override
  String get searchHelpCompare =>
      'noter efter tallet eller datoen i en egenskab, også 18..30';
  @override
  String get searchHelpSort =>
      'i en egenskabs rækkefølge; med minus de største først';
  @override
  String get searchHelpLinks => 'Har et link til en anden note';
  @override
  String get searchHelpType => 'Noter af den type';
  @override
  String get searchHelpLinksTo => 'Noter der linker til noten';
  @override
  String get searchHelpNotes =>
      'OR forbinder to ord eller to filtre; mellem et ord og et filter er det '
      'bare ordet OR.';
  @override
  String get searchInFolderAction => 'Søg i denne mappe';
  @override
  String get searchRecentTitle => 'Seneste søgninger';
  @override
  String get searchSavedTitle => 'Gemte søgninger';
  @override
  String get searchRemoveRecent => 'Fjern fra seneste søgninger';
  @override
  String get searchSaveQuery => 'Gem denne søgning';
  @override
  String get searchUnsaveQuery => 'Fjern fra gemte søgninger';
  @override
  String get searchSavedMoveToTop => 'Flyt til toppen';
  @override
  String get searchStop => 'Stop';
  @override
  String searchScanning(int scanned, int total) =>
      'Søger… $scanned af $total noter';
  @override
  String searchShowingFirst(int shown, int total) =>
      'De første $shown af $total';
  @override
  String searchTasksAndEvents(int count) => 'Opgaver og begivenheder · $count';
  @override
  String searchInBooks(int count) => 'I bøger · $count';
  @override
  String searchBookPage(String page) => 'Side $page';
  @override
  String searchNotes(int count) => 'Noter · $count';
  @override
  String searchMatches(int count) => count == 1 ? '1 match' : '$count matches';
  @override
  String searchMatchesAtLeast(int count) => '$count+ matches';
  @override
  String get searchMatchesFurther => 'Matches længere nede';
  @override
  String get searchLookingInIndex => 'Søger i indeksets ord…';
  @override
  String get searchInsideWords =>
      'Ingen hele ord fundet — viser forekomster inde i ord';
  @override
  String get searchNoWholeWords => 'Ingen hele ord fundet';
  @override
  String get searchInsideWordsScan => 'Søg inde i ord (læser alle noter)';
  @override
  String searchDidYouMean(String text) => 'Mente du $text?';
  @override
  String searchGoal(String scope) => 'Mål: $scope';

  // Replace (T-M3-10).
  @override
  String get replaceTooltip => 'Erstat…';
  @override
  String get replaceInNoteAction => 'Erstat i denne note…';
  @override
  String get replaceInThisNote => 'Erstat i denne note';
  @override
  String get replaceWithLabel => 'Erstat med';
  @override
  String get replaceCaseSensitive => 'Store/små bogstaver';
  @override
  String get replaceWholeWordsHint =>
      'kun præcise helt-ord-matchninger erstattes';
  @override
  String get replaceConfirm => 'Erstat';
  @override
  String get replaceCancel => 'Luk';
  @override
  String get replaceUnavailable => 'Erstatning er ikke tilgængelig lige nu';

  // Replace in Contains mode and with a regular expression (#1463).
  @override
  String get replaceContainsHint =>
      'hver forekomst af teksten erstattes, også inde i ord';
  @override
  String get replaceRegexHint =>
      r'udtrykket læses linje for linje; $1 indsætter en gruppe';
  @override
  String replaceRegexInvalid(String message) =>
      'Ikke et gyldigt udtryk: $message';

  @override
  String get replaceRegexEmpty =>
      'Udtrykket kan matche ingen tekst og ville erstatte overalt: lad det '
      'matche noget tekst';
  @override
  String replaceScopeCapped(int count) =>
      'i de første $count fundne noter: forhåndsvisningen stopper der, '
      'erstatningen når hver note';
  // Editor find & replace.
  @override
  String get findInNoteTooltip => 'Find i note';
  @override
  String get editorFindHint => 'Find';
  @override
  String get editorReplaceHint => 'Erstat';
  @override
  String get editorFindCaseTooltip => 'Store/små bogstaver';
  @override
  String get editorFindWholeWordTooltip => 'Hele ord';
  @override
  String get editorFindRegexTooltip => 'Regulært udtryk';
  @override
  String get editorFindInSelectionTooltip => 'I markeringen';
  @override
  String get editorFindPreserveCaseTooltip => 'Bevar store/små bogstaver';
  @override
  String get editorFindInvalidPattern => 'Ugyldigt mønster';
  @override
  String get editorFindPreviousTooltip => 'Forrige match';
  @override
  String get editorFindNextTooltip => 'Næste match';
  @override
  String get editorFindCloseTooltip => 'Luk søgning';
  @override
  String get readerFindListTooltip => 'Alle fund';
  @override
  String get readerContentsFilter => 'Filtrér titler';
  @override
  String get editorFindReplaceModeTooltip => 'Erstatningstilstand';
  @override
  String get editorReplaceOneTooltip => 'Erstat denne match';
  @override
  String get editorReplaceAllTooltip => 'Erstat alle matcher';

  // Tags (T-M3-06).
  @override
  String get openTagsTooltip => 'Tags';
  @override
  String get tagsTitle => 'Tags';
  @override
  String get tagsEmpty =>
      'Ingen tags endnu — tilføj en #tag eller tags i frontmatter';
  @override
  String get tagsBackTooltip => 'Tilbage til søgning';
  @override
  String get tagsNotesEmpty => 'Ingen noter med denne tag';
  @override
  String tagsNotesCapped(int limit) =>
      'Kun de første $limit vises — søg taggen for at indsnævre';

  // Renaming and merging a tag (#1459).
  @override
  String get tagRenameTitle => 'Omdøb tag';
  @override
  String get tagRenameField => 'Nyt navn';
  @override
  String tagRenameCount(int notes) => '$notes note(r) omskrives';
  @override
  String tagRenameMerge(String tag) =>
      '#$tag findes allerede: de to tags slås sammen';
  @override
  String get tagRenameMergeAction => 'Slå sammen';
  @override
  String get tagRenameInvalid =>
      'Et tag består af bogstaver, cifre, _ og -, med / mellem delene';
  @override
  String tagRenameDone(String tag, int notes) =>
      'Omdøbt til #$tag i $notes note(r)';
  @override
  String tagRenameFailed(int failed) => ' ($failed kunne ikke skrives)';

  // Following a renamed heading in the links to it (#1460).
  @override
  String headingLinksOffer(String from, String to, int notes) =>
      'Overskriften "$from" hedder nu "$to": opdatér linkene i $notes note(r)?';
  @override
  String headingLinksOfferMany(int headings, int notes) =>
      '$headings overskrifter er omdøbt: opdatér linkene i $notes note(r)?';
  @override
  String get headingLinksUpdate => 'Opdatér links';
  @override
  String headingLinksDone(int notes) => 'Links opdateret i $notes note(r)';

  // Unlinked mentions of a note (#1461).
  @override
  String get unlinkedMentionsTitle => 'Omtaler uden link';
  @override
  String get unlinkedMentionsEmpty => 'Ingen anden note nævner denne uden link';
  @override
  String get unlinkedMentionsLink => 'Link';

  // Link navigation (T-M3-07).
  @override
  String get unresolvedLinkTitle => 'Linket blev ikke fundet';
  @override
  String get headingNotFoundTitle => 'Overskriften blev ikke fundet';
  @override
  String get blockNotFoundTitle => 'Blokken blev ikke fundet';
  @override
  String get ambiguousLinkTitle => 'Flere noter matcher';
  @override
  String get linksToNoteTitle => 'Links til denne note';
  @override
  String get linksToNoteEmpty => 'Ingen note linker hertil endnu';
  @override
  String get linksToNoteEmbed => 'indlejret';
  @override
  String get linksToNoteFurther => 'Nævnt længere nede';
  @override
  String linksUpdating(int done, int total) =>
      'Opdaterer links: $done af $total';
  @override
  String get openLinkFailed => 'Kunne ikke åbne linket';

  // Dead-link note creation (issue #78).
  @override
  String get missingNoteDialogTitle => 'Noten findes ikke';
  @override
  String missingNoteDialogBody(String path) => 'Opret „$path“?';

  // Task lists (T-TD-04).
  @override
  String get todoDone => 'Færdig';

  // Filter row + sheet (T-TDM-03).
  @override
  String get todoAllDates => 'Alle datoer';
  @override
  String get todoFilter => 'Filtrer';
  @override
  String get todoNoTokens => 'Ingen token i denne liste';
  @override
  String get todoEmptyOpen => 'Ingen åbne opgaver endnu';
  @override
  String get todoEmptyFiltered => 'Ingen opgaver matcher';
  @override
  String get todoTitle => 'At gøre';
  @override
  String get todoAddTooltip => 'Tilføj opgave';

  // The todo.txt format help (T-TD-08).
  @override
  String get todoHelpTitle => 'todo.txt-formatet';
  @override
  String get todoHelpTooltip => 'Formatinfo';
  @override
  String get todoHelpIntro =>
      'Dine opgaver er én almindelig tekstfil, én opgave pr. linje. Niman '
      'skriver syntaksen for dig, men intet er skjult: du kan redigere '
      'filen i enhver editor, og Niman læser den igen.';
  @override
  String get todoHelpFilesTitle => 'De to filer';
  @override
  String get todoHelpFilesBody =>
      'Åbne opgaver ligger i todo.txt i roden af biblioteket. Fuldfør '
      'én, og linjen flyttes til done.txt, så todo.txt holdes kort. Hvis '
      'en fuldført linje havner tilbage i todo.txt, arkiverer Niman den '
      'næste gang, den læser filerne.';
  @override
  String get todoHelpLineTitle => 'En linjes anatomi';
  @override
  String get todoHelpLineBody =>
      'Alt før beskrivelsen er valgfrit og skal komme i denne '
      'rækkefølge:';
  @override
  String get todoHelpDoneBody =>
      'Markerer opgaven som færdig. Niman tilføjer den, når du afkrydter '
      'afkrydsningsfeltet.';
  @override
  String get todoHelpPriority => '(A) til (Z)';
  @override
  String get todoHelpPriorityBody =>
      'Prioritet. A er den højeste. Vises som badge i listen.';
  @override
  String get todoHelpDatesBody =>
      'Fuldførelsesdato, derefter opretningstidspunkt. Med kun én dato er '
      'det opretningstidspunktet, medmindre linjen starter med x.';
  @override
  String get todoHelpTokensTitle => 'Projekter, kontekster og tags';
  @override
  String get todoHelpTokensBody =>
      'Overalt i beskrivelsen bliver et ord med ét af disse præfikser en '
      'chip, du kan filtrere på. Intet er foruddefineret: en token '
      'eksisterer, så snart du skriver den.';
  @override
  String get todoHelpProjectBody =>
      'Hvad opgaven er en del af, for eksempel +køkken eller +afhandling.';
  @override
  String get todoHelpContextBody =>
      'Hvor eller hvordan du gør den, for eksempel @hjemme eller '
      '@samtaler.';
  @override
  String get todoHelpHashtagBody =>
      'Et frit label, til alt det andre to ikke dækker.';
  @override
  String get todoHelpTagsTitle => 'Datoer og påmindelser';
  @override
  String get todoHelpTagsBody =>
      'Disse er nøgle:værdi-tags. Niman skriver dem fra '
      'opgaveboksen og læser dem, hvor de ender på linjen.';
  @override
  String get todoHelpDueBody =>
      'Fristen. Driver det farvede badge og datofiltrene.';
  @override
  String get todoHelpRemBody =>
      'Når en besked skal sendes, i din lokale tid. Den udløses med '
      'slukket skærm og lukket app.';
  @override
  String get todoHelpRemDesktop =>
      'På desktop skal Niman køre, når tiden kommer: påmindelsen vises, '
      'mens appen er åben, og intet udløses, når den er lukket.';
  @override
  String get todoHelpOtherBody =>
      'Bevaret nøjagtigt, som skrevet, så tags fra andre todo.txt-app '
      'overlever en tur rundt. Niman reagerer ikke på dem, rec: included: '
      'en gentagende opgave gentages endnu ikke.';
  @override
  String get todoHelpEditTitle => 'Redigering uden for Niman';
  @override
  String get todoHelpEditBody =>
      'En opgave, du ikke har rørt, skrives tilbage byte for byte, '
      'mærkelige mellemrum medregnet. Rediger en linje, og Niman omskriver '
      'netop den linje i sin kanoniske form og efterlader resten af filen.';

  // Task dialog (T-TD-06).
  @override
  String get todoAddTitle => 'Tilføj opgave';
  @override
  String get todoEditTitle => 'Rediger opgave';
  @override
  String get todoDescriptionHint => 'Beskrivelse';
  @override
  String get todoCancel => 'Annuller';
  @override
  String get todoSave => 'Gem';
  @override
  String get todoEditAction => 'Rediger';
  @override
  String get todoDeleteAction => 'Slet';
  @override
  String get todoSetDue => 'Sæt forfald';
  @override
  String get todoDueTomorrow => 'I morgen';
  @override
  String get todoDueNextWeek => 'Om en uge';
  @override
  String get todoPickDate => 'Vælg en dato…';
  @override
  String get todoQuickAddHint => 'Tilføj en opgave — +projekt @kontekst due:';

  // Task filters (T-TD-05).
  @override
  String get todoDueOverdue => 'Udløbet';
  @override
  String get todoDueToday => 'I dag';
  @override
  String get todoDueNext7 => 'Næste 7 dage';
  @override
  String get todoDueNoDate => 'Ingen dato';
  @override
  String get todoSectionLater => 'Senere';
  @override
  String todoSectionPriority(String letter) => 'Prioritet $letter';
  @override
  String get todoSectionNoPriority => 'Ingen prioritet';
  @override
  String get todoClearFilters => 'Ryd';
  @override
  String todoFilteredCount(int shown, int total) => '$shown af $total';
  @override
  String todoFilterActive(int count) => 'Filtrer · $count';
  @override
  String todoDoneOn(String date) => 'Færdig $date';
  @override
  String get todoRowDue => 'Frist';
  @override
  String get todoRowDueToday => 'Frist i dag';
  @override
  String get todoSortTooltip => 'Sortér';
  @override
  String get todoSortDue => 'Fristdato';
  @override
  String get todoSortPriority => 'Prioritet';
  @override
  String get todoSortCreation => 'Opretningstidspunkt';

  // Task dialog pickers (T-TD-06).
  @override
  String get todoNoPriorityShort => 'Ingen';
  @override
  String get todoMorePriorities => 'Flere…';
  @override
  String get todoPriorityTitle => 'Prioritet';
  @override
  String get todoNoDueDate => 'Ingen frist';
  @override
  String get todoNoReminder => 'Ingen påmindelse';
  @override
  String get todoAddProject => '+ Projekt';
  @override
  String get todoAddContext => '@ Kontekst';
  @override
  String get todoAddHashtag => '# Tag';
  @override
  String get todoColumnProjects => 'Projekter';
  @override
  String get todoColumnContexts => 'Kontekster';
  @override
  String get todoColumnTags => 'Tags';

  // Task reminders (T-TD-07).
  @override
  String get todoReminderChannel => 'Opgavepåmindelser';
  @override
  String get todoReminderChannelDescription =>
      'Planlagte varsel for opgaver med påmindelsestid.';
  @override
  String get todoReminderBody => 'Todo-påmindelse';
  @override
  String get todoReminderFallbackTitle => 'Opgavepåmindelse';
  @override
  String get todoReminderBlocked =>
      'Varsler er slukket, så påmindelser vises ikke.';
  @override
  String get todoReminderBattery =>
      'Batterioptimering er slået til for Niman. Systemet kan sætte appen '
      'i dvale og droppe ventende påmindelser.';
  @override
  String get todoReminderInexact =>
      'Denne enhed tillader ikke eksakte alarmer, så en påmindelse kan '
      'ankomme flere minutter sent med slukket skærm.';
  @override
  String get reminderShowTokensTitle => 'Tags i påmindelsesvarsler';
  @override
  String get reminderShowTokensSubtitle =>
      'Beholder +projekt, @kontekst og #tag i notifikationen. Når det er '
      'slået fra: kun opgavens tekst.';
  @override
  String get todoReminderFixAction => 'Åbn indstillinger';
  @override
  String get todoReminderDismissAction => 'Afvis';
  @override
  String get todoReminderDue => 'Frist';

  // Actions and buttons shared by the dialogs (T-L10N-06).
  @override
  String get actionOk => 'OK';
  @override
  String get actionCancel => 'Annuller';
  @override
  String get actionDownload => 'Download';
  @override
  String get actionCreate => 'Opret';
  @override
  String get actionNew => 'Ny';
  @override
  String get actionSave => 'Gem';
  @override
  String get actionClear => 'Ryd';
  @override
  String get actionChoose => 'Vælg';
  @override
  String get actionDelete => 'Slet';
  @override
  String get actionRename => 'Omdøb';
  @override
  String get renameNameInvalid =>
      'Navnet indeholder et tegn, som filsystemet afviser.';
  @override
  String renameNameTaken(String name) => 'Mappen har allerede “$name”.';
  @override
  String get actionMove => 'Flyt';
  @override
  String get actionDuplicate => 'Dupliker';
  @override
  String get saveAndClose => 'Gem og luk';
  @override
  String get closeUnsavedTitle => 'Ugemte ændringer';
  @override
  String closeUnsavedBody(List<String> names) {
    if (names.length == 1) {
      return '“${names.first}” har ændringer, der ikke er gemt endnu. '
          'Gem dem, før du lukker?';
    }
    return '${names.length} noter har ændringer, der ikke er gemt endnu. '
        'Gem dem, før du lukker?';
  }

  @override
  String get closeSaveFailed => 'Kunne ikke gemme; stadig åben.';
  @override
  String get actionRestore => 'Gendan';
  @override
  String get actionEmpty => 'Ryd';

  // The shell: app bar, tabs and tree actions.
  @override
  String get hideSidebarTooltip => 'Skjul sidepanelet';
  @override
  String get showSidebarTooltip => 'Vis sidepanelet';
  @override
  String get windowMinimizeTooltip => 'Minimer';
  @override
  String get windowMaximizeTooltip => 'Maksimer';
  @override
  String get windowRestoreTooltip => 'Gendan';
  @override
  String get windowCloseTooltip => 'Luk';
  @override
  String get tabFiles => 'Noter';
  @override
  String get tabSearch => 'Søg';
  @override
  String get tabSettings => 'Indstillinger';
  @override
  String get quickNoteTitle => 'Kviknote';
  @override
  String get treeEmpty => 'Ingen noter endnu';
  @override
  String get railHidePlace => 'Skjul fra bjælken';
  @override
  String get emptyLibraryTitle => 'Der er endnu ikke noget her';
  @override
  String get emptyLibraryBody =>
      'Hver note er en Markdown-fil i den mappe, du valgte.';
  @override
  String get emptyLibraryWrite => 'Skriv den første note';
  @override
  String get emptyLibraryWriteHint => 'Giv den et navn og begynd at skrive';
  @override
  String get emptyLibraryImportFolderHint => 'Også en Obsidian-vault';
  @override
  String get emptyLibraryImportNotion => 'Importér fra Notion';
  @override
  String get emptyLibraryImportNotionHint => 'Fra den eksporterede fil';
  @override
  String get selectANote => 'Vælg en note';
  @override
  String get showListTooltip => 'Vis liste';
  @override
  String get editRawTooltip => 'Rediger rå';

  @override
  String get sortLastModified => 'Senest ændret';

  @override
  String get sortDateCreated => 'Oprettelsesdato';

  @override
  String get sortSize => 'Størrelse';

  @override
  String get sortAscending => 'Stigende';

  @override
  String get sortDescending => 'Faldende';
  @override
  String get viewList => 'Liste';
  @override
  String get viewGrid => 'Gitter';
  @override
  String get viewGroup => 'Visning';
  @override
  String get folderUpTooltip => 'Op (Alt+Op)';
  @override
  String get breadcrumbMoreTooltip => 'Flere mapper';
  @override
  String get libraryCrumb => 'Bibliotek';
  @override
  String folderEmpty(String name) => 'Intet i $name endnu';
  @override
  String get folderEmptyHint =>
      'Tryk på + for at oprette en note eller mappe her.';
  @override
  String get newNoteTitle => 'Ny note';
  @override
  String get newItemTooltip => 'Ny';
  @override
  String get closeMenuTooltip => 'Luk';
  @override
  String get shellActionFailed => 'Handlingen kunne ikke fuldføres';
  @override
  String get newFolderTitle => 'Ny mappe';
  @override
  String get newNoteSameFolder => 'Ny note i samme mappe';
  @override
  String get newFromTemplateSameFolder => 'Ny fra skabelon i samme mappe';
  @override
  String trashOriginalPath(String path) => 'lå i $path';
  @override
  String get trashOriginalRoot => 'var i bibliotekets rod';
  @override
  String trashItemCount(int count) =>
      count == 1 ? '1 element' : '$count elementer';
  @override
  String get newNoteHere => 'Ny note her';
  @override
  String get newAudioNoteHere => 'Ny stemmenote her';
  @override
  String get newSlidesHere => 'Ny præsentation her';
  @override
  String get newFlashcardsHere => 'Nye flashcards her';
  @override
  String get newFolderHere => 'Ny mappe her';
  @override
  String get newListNoteTitle => 'Ny listenote';
  @override
  String get newListNoteDefault => 'Min liste';
  @override
  String get setAsQuickNote => 'Sæt som kviknote';
  @override
  String get currentQuickNote => 'Aktuel kviknote';
  @override
  String pinnedSectionCount(int count) => 'Fastgjort · $count';
  @override
  String get templateFolderTitle => 'Skabelonmappe';
  @override
  String get newFromTemplateTitle => 'Ny fra skabelon';
  @override
  String get newFromTemplateHere => 'Ny fra skabelon her';
  @override
  String get templateOpenFailed => 'Skabelonen kunne ikke åbnes';
  @override
  String get templateFormTitle => 'Udfyld skabelonen';
  @override
  String get templateFormBacklink => 'Linket fra';
  @override
  String get templateFormNoNote => 'Ingen note';
  @override
  String get templateFormPickNote => 'Vælg noten';

  // The template placeholder reference (T-TPL-08).
  @override
  String get templateHelpTitle => 'Skabelon-pladsholdere';
  @override
  String get templateHelpSubtitle =>
      'Dato, titel og de øvrige værdier at udfylde';
  @override
  String get quickNoteSubtitle => 'Den note fanen Hurtig note åbner';
  @override
  String get listFolderSubtitle => 'De nye opgavelister';
  @override
  String get templateFolderSubtitle => 'Kilden til „Ny fra skabelon“';
  @override
  String get attachmentsFolderSubtitle => 'Billeder og lyd indsat i en note';
  @override
  String get templateHelpIntro =>
      'En skabelon er en almindelig note med huller i. At oprette en note '
      'fra den kopierer teksten og fylder hullerne.';
  @override
  String get templateHelpUnknown =>
      'En pladsholder Niman ikke kender beholdes nøjagtigt, som skrevet, '
      'så en stavefejl ses i noten i stedet for at stille spise en linje.';
  @override
  String get templateHelpValuesTitle => 'Værdier';
  @override
  String get templateHelpTitleBody => 'Det navn, noten oprettes med.';
  @override
  String get templateHelpDateBody =>
      'I dag, og klokken nu. Begge tager et format: {{date:DD/MM/YYYY}}.';
  @override
  String get templateHelpNowBody => 'Dato og klokke sammen.';
  @override
  String get templateHelpUuidBody =>
      'En ny identifikator, en anden ved hver forekomst.';
  @override
  String get templateHelpCounterBody =>
      'Et tal, der tæller op pr. navn, bevarer over genstarter: den første '
      'note skriver 1, den næste 2. Samme navn i én note skriver samme '
      'tal; kombinér med |pad:3.';
  @override
  String get templateHelpCursorBody =>
      'Sætter markøren her, når noten oprettes; markøren skrives ikke '
      'selv. Første markør vinder, ingen filtre, kun nye noter — og '
      'tastaturet åbnes også med autofokus fra.';
  @override
  String get templateHelpDatesTitle => 'At skrive en dato';
  @override
  String get templateHelpDatesBody =>
      'Disse står for dele af datoen i et format. Alt andet er '
      'bogstaveligt, og tekst i enkelte anførselstegn er også '
      'bogstaveligt. Måned- og ugedagsnavn følger appens sprog.';
  @override
  String get templateHelpYear => 'året: 2026, 26';
  @override
  String get templateHelpMonth => 'måneden: 03, 3, marts, mar';
  @override
  String get templateHelpDay => 'dagen: 09, 9, mandag, man';
  @override
  String get templateHelpTime => 'timer, minutter, sekunder';
  @override
  String get templateHelpWeek => 'ISO-ugen og kvartalet: 11, 11, 1';
  @override
  String get templateHelpFiltersTitle => 'Filtre';
  @override
  String get templateHelpFiltersBody =>
      'En værdi kan efterfølges af filtre, anvendt fra venstre mod højre.';
  @override
  String get templateHelpCaseBody =>
      'Store bogstaver, små bogstaver, og den første bogstav i hvert ord '
      '— et ord, du selv har versalforset, efterlades.';
  @override
  String get templateHelpSlugBody =>
      'Linkformen af teksten, til at bygge et wikilink.';
  @override
  String get templateHelpPadBody =>
      'Klip enderne; udfyld med nuller til en bredde; brug et alternativ, '
      'når værdien er tom.';
  @override
  String get templateHelpShiftBody =>
      'Flyt en dato med dage, uger, måneder eller år — næste uges '
      'forelæsning, sidste måneds fil.';
  @override
  String get templateHelpSnapBody =>
      'Placér en dato i starten eller slutningen af ugen, måneden eller '
      'året.';
  @override
  String get templateHelpAskTitle => 'At spørge dig noget';
  @override
  String get templateHelpAskBody =>
      'En formular vises, inden noten oprettes, én boks pr. spørgsmål — og '
      'én til backlink, når skabelonen vil have en. Den samme etiket to '
      'gange er ét spørgsmål, og svaret fylder alle forekomster — mappen '
      'og filnavnet medregnet.';
  @override
  String get templateHelpAskFieldBody =>
      'En boks at skrive i; teksten efter det andet kolontegn er, den '
      'starter med.';
  @override
  String get templateHelpChoiceBody =>
      'Et valg fra en liste, adskilt med komma.';
  @override
  String get templateHelpWhereTitle => 'Hvor noten havner';
  @override
  String get templateHelpWhereBody =>
      'Disse er ikke tekst: de er instruktioner, og de lever i en niman: '
      'blok i skabelonens egen frontmatter. Blokken føres ud og fjernes '
      'derefter, så den vises aldrig i noten. Værdierne kan indeholde '
      'pladsholdere.';
  @override
  String get templateHelpFolderBody =>
      'Mappen, noten oprettes i, oprettes, hvis den ikke findes. Uden den '
      'havner noten, hvor du var.';
  @override
  String get templateHelpFilenameBody =>
      'Hvad noten hedder. En skabelon, der siger dette, spurges ikke om '
      'et navn.';
  @override
  String get templateHelpAppendBody =>
      'Tilføj til noten, hvis den allerede er der, i stedet for at lave '
      'en anden. Det er det, der forvandler en måned af møder til én fil.';
  @override
  String get templateHelpOpenBody =>
      'Hvad der sker, når noten findes: editoren (standard), '
      'forhåndsvisningen, eller intet — noten arkiveres, og du bliver, '
      'hvor du var.';
  @override
  String get templateHelpAroundTitle => 'Hvor den kom fra';
  @override
  String get templateHelpParentBody =>
      'En note, du vælger i formularen, der foreslår den på skærmen; skriv '
      '[[{{parent}}]] for et link tilbage.';
  @override
  String get templateHelpFolderValueBody => 'Mappen, noten havnede i.';
  @override
  String get templateHelpProjectBody =>
      'Mappen for det projekt, noten laves i; tom uden for et projekt.';
  @override
  String get templateHelpClipboardBody =>
      'Hvad der ligger på udklippet, og editorvalget, når noten startedes '
      'fra en.';
  @override
  String get templateHelpIncludeTitle => 'At genbruge et stykke';
  @override
  String get templateHelpIncludeBody =>
      'Indsætter en anden skabelon, så ti skabeloner kan dele én '
      'tjekliste. Den søges først i skabelonmappen, og .md kan forlades. '
      'Dens egne spørgsmål deltager i samme formular.';
  @override
  String get templateHelpExampleTitle => 'Alt sammen';

  // What an {{include:…}} that could not be pasted leaves behind (T-TPL-06).
  @override
  String includeMissing(String path) => '⚠ ingen skabelon “$path”';
  @override
  String includeCycle(String path) => '⚠ “$path” inkluderer sig selv';
  @override
  String includeTooDeep(String path) => '⚠ “$path” er for dybt nystet';
  @override
  String get frontmatterTitle => 'Egenskaber';
  @override
  String get frontmatterPanelTitle => 'Egenskabspanel';
  @override
  String get frontmatterPanelSubtitle =>
      'Viser notens egenskaber over den. Lukket, indtil du åbner det.';

  @override
  String get frontmatterPanelInSourceTitle => 'Egenskabspanel i kildetilstand';
  @override
  String get frontmatterPanelInSourceSubtitle =>
      'Vis det også over kildeteksten, hvor frontmatter-blokken '
      'allerede ses.';

  @override
  String get convertHtmlOnPasteTitle => 'Konvertér HTML ved indsættelse';

  @override
  String get convertHtmlOnPasteSubtitle =>
      'Tekst kopieret fra en webside indsættes som Markdown. Kommandoen '
      '»Indsæt som Markdown« indsætter så ren tekst.';
  @override
  String get smartTypographyTitle => 'Smart typografi';
  @override
  String get smartTypographySubtitle =>
      'Når du skriver, bliver lige citationstegn typografiske efter '
      'notens sprog, -- en bindestreg (en), --- en tankestreg (em) '
      'og ... tre prikker. Aldrig i kode, formler eller egenskaber.';
  @override
  String get frontmatterShowRaw => 'Rå YAML';
  @override
  String get frontmatterShowFields => 'Felter';
  @override
  String get frontmatterAddField => 'Tilføj en egenskab';
  @override
  String get frontmatterNewField => 'Ny egenskab';
  @override
  String get frontmatterEditField => 'Rediger egenskab';
  @override
  String get frontmatterKeyLabel => 'Nøgle';
  @override
  String get frontmatterValueLabel => 'Værdi';
  @override
  String get frontmatterTypeLabel => 'Type';
  @override
  String get frontmatterListHint => 'Adskil elementer med kommaer';
  @override
  String get frontmatterRemoveField => 'Fjern egenskab';
  @override
  String get frontmatterNoFields => 'Ingen egenskaber';
  @override
  String get frontmatterKeyUnavailable =>
      'Denne egenskab findes allerede og kan ikke redigeres her.';
  @override
  String get frontmatterTypeText => 'tekst';
  @override
  String get frontmatterTypeNumber => 'tal';
  @override
  String get frontmatterTypeDate => 'dato';
  @override
  String get frontmatterTypeBoolean => 'boolsk';
  @override
  String get frontmatterTypeList => 'liste';
  @override
  String frontmatterInvalid(String reason) =>
      'Frontmatter blev ikke læst: $reason';
  @override
  String templateFrontmatterInvalid(String template, String reason) =>
      'Frontmatter for “$template” blev ikke læst, så mappen og filnavnet '
      'gjorde intet: $reason';
  @override
  String get templatePickerTitle => 'Vælg en skabelon';
  @override
  String templatePickerEmpty(String folder) =>
      'Ingen skabeloner endnu. Læg en note i $folder/, og den bliver én.';

  // Tree actions.
  @override
  String get actionPin => 'Fastgør';
  @override
  String get actionUnpin => 'Løs';
  @override
  String get pinToWidget => 'Fastgør til startskærmswidget';
  @override
  String get pinnedForWidget =>
      'Fastgjort: placer nu Notits-widgeten på startskærmen';
  @override
  String get pinWidgetUnavailable =>
      'Startskærmswidgets er tilgængelige på Android';

  @override
  String get widgetOffTodo => 'At gøre er slået fra i dette bibliotek';
  @override
  String get widgetOffStudy => 'Studér er slået fra i dette bibliotek';
  @override
  String get widgetOffWidgets =>
      'Startskærmswidgets er slået fra i dette bibliotek';
  @override
  String get widgetOpenFeatures => 'Åbn funktioner';

  // Handing a note's file to the OS (issue #76).
  @override
  String get openInFileManager => 'Vis i filhåndtering';
  @override
  String get openInDefaultApp => 'Åbn i standardappen';
  @override
  String get newTab => 'Ny fane';
  @override
  String get launcherRecent => 'Seneste noter';
  @override
  String get openNotesTooltip => 'Åbne noter';
  @override
  String get closeTabTooltip => 'Luk';
  @override
  String get openInNewTab => 'Åbn i ny fane';
  @override
  String get splitRight => 'Opdel til højre';
  @override
  String get splitDown => 'Opdel nedad';
  @override
  String get moveToOtherPane => 'Flyt til den anden rude';
  @override
  String get openBeside => 'Åbn ved siden af';
  @override
  String get actionOpen => 'Åbn';
  @override
  String get revealInTree => 'Vis i træet';
  @override
  String get closeAllNotes => 'Luk alle';
  @override
  String get tabCloseOthers => 'Luk de andre';
  @override
  String get tabCloseToRight => 'Luk til højre';
  @override
  String get copyPathAction => 'Kopiér sti';
  @override
  String get copyAsWikilinkAction => 'Kopiér som wikilink';
  @override
  String get sidePanelTooltip => 'Vis eller skjul sidepanelet';
  @override
  String get historyAllVersions => 'Alle versioner';
  @override
  String get commandPaletteTitle => 'Kommandopalet';
  @override
  String get goToNoteTitle => 'Gå til note';
  @override
  String get paletteGroupNote => 'Note';
  @override
  String get paletteGroupEditor => 'Editor';
  @override
  String get paletteGroupView => 'Visning';
  @override
  String get paletteGroupLibrary => 'Bibliotek';
  @override
  String get paletteGroupGoTo => 'Gå til';
  @override
  String get appMenuTooltip => 'Menu';
  @override
  String get appMenuHelp => 'Hjælp';
  @override
  String get macMenuWindow => 'Vindue';
  @override
  String get paletteGroupJournal => 'Dagbog';
  @override
  String get journalToday => 'Dagens indlæg';
  @override
  String get journalPrevious => 'Forrige indlæg';
  @override
  String get journalNext => 'Næste indlæg';
  @override
  String get commandNeedJournalEntry => 'Kræver et åbent dagbogsindlæg';
  @override
  String journalCreateAsk(String day) =>
      'Der er endnu intet indlæg for $day. Opret det?';
  @override
  String journalTemplateMissing(String path) =>
      'Dagbogsskabelonen $path kunne ikke læses: indlægget blev oprettet uden.';
  @override
  String get journalIntro =>
      'Én note om dagen, lavet ud fra en skabelon første gang du åbner dagen. '
      'Disse indstillinger følger med biblioteket.';
  @override
  String get journalFolderTitle => 'Dagbogsmappe';
  @override
  String get journalFolderSubtitle => 'Hvor indlæggene lægges';
  @override
  String get journalEntryNameTitle => 'Indlæggets navn';
  @override
  String get journalEntryNameSubtitle =>
      'YYYY, MM eller M, DD eller D for datoen; / laver en mappe; tekst i '
      "'citationstegn' bliver som den er";
  @override
  String journalEntryNamePreview(String path) => 'Dagens indlæg: $path';
  @override
  String get journalEntryNameInvalid =>
      'Kræver YYYY, en måned (MM eller M) og en dag (DD eller D), og intet et '
      'filnavn ikke kan indeholde';
  @override
  String get journalTemplateTitle => 'Skabelon';
  @override
  String get journalTemplateSubtitle => 'Hvad et nyt indlæg begynder med';
  @override
  String get journalTemplateNone => 'Ingen: en overskrift med datoen';
  @override
  String get journalDayStartTitle => 'En ny dag begynder kl.';
  @override
  String get journalDayStartSubtitle =>
      'Sent oppe? Kl. 04:00 hører natten stadig til dagen før';
  @override
  String get journalRecent => 'Seneste';
  @override
  String journalStreak(int days) => 'Stime i dage: $days';
  @override
  String get journalOnThisDay => 'På denne dag';
  @override
  String get journalWeeklyReview => 'Ugentlig oversigt';
  @override
  String get journalTasksDone => 'Udførte opgaver';
  @override
  String get journalWeekEmpty => 'Intet i denne uge';
  @override
  String get journalNoEntry => 'Intet indlæg for denne dag';
  @override
  String get journalOpenEntry => 'Åbn';
  @override
  String get journalNewEntry => 'Nyt dagbogsindlæg';
  @override
  String get journalShowCalendar => 'Vis kalenderen';
  @override
  String get journalFabToday => 'Dagens dagbogsindlæg';
  @override
  String get journalEvents => 'Begivenheder';
  @override
  String get journalDayEntry => 'Dagens indlæg';
  @override
  String get journalDayTasks => 'Dagens opgaver';
  @override
  String journalWeek(int week) => 'Uge $week';
  @override
  String journalDueOn(String day) => 'Forfalder $day';
  @override
  String get commandsTitle => 'Kommandoer';
  @override
  String get commandsIntro =>
      'Kommandopaletten tilbyder kun de kommandoer, der kan køre, hvor du er. '
      'Her er dem alle, og hvornår hver enkelt vises.';
  @override
  String get commandsKeysNote =>
      'Her ændres intet. Tasterne er dem, der er sat i »Genveje«, og de '
      'følger enhver ændring der.';
  @override
  String get commandsOpenShortcuts => 'Skift taster i »Genveje«';
  @override
  String get commandsChangeKeyTooltip => 'Skift i »Genveje«';
  @override
  String get commandsSubtitle => 'Hvad kommandopaletten kan køre, og hvornår';
  @override
  String get keyboardShortcutsSubtitle => 'Skift tasterne for hver kommando';
  @override
  String get commandNeedNone => 'Altid tilgængelig';
  @override
  String get commandNeedOpenNote => 'Kræver en åben note';
  @override
  String get commandNeedTextNote => 'Kræver en åben tekstnote';
  @override
  String get commandNeedProseNote => 'Kræver en prosanote';
  @override
  String get commandNeedWideWindow => 'Kun i bredt vindue';
  @override
  String get commandNeedDesktop => 'Kun på computer';
  @override
  String get commandNeedNotInZen => 'Ikke i Zen-tilstand';
  @override
  String get commandNeedZenRoom => 'Computer, med en note åben i en fane';
  @override
  String get commandNeedPreview =>
      'Med forhåndsvisning slået til, på en tekstnote';
  @override
  String get commandNeedTwoEditors => 'Med begge editorer slået til';
  @override
  String get searchBoxLabel => 'Søg eller kør';
  @override
  String get searchCloseTooltip => 'Luk søgningen';
  @override
  String get paletteAll => 'Alle';
  @override
  String get paletteShowAllBeside => 'Vis alle resultater ved siden af';
  @override
  String get paletteShowAll => 'Vis alle resultater';
  @override
  String paletteNewNote(String text) => 'Ny note »$text«';
  @override
  String get paletteFilterFooter => 'tab for at filtrere';
  @override
  String get paletteHint => 'Søg i noter, opgaver og kommandoer';
  @override
  String get paletteNoResults => 'Intet passer';
  @override
  String get paletteCommands => 'Kommandoer';
  @override
  String get paletteNotes => 'Noter';
  @override
  String get paletteFooter =>
      '↑↓ for at flytte · ↵ for at bruge · esc for at lukke';
  @override
  String get paletteFooterTouch =>
      'Tryk for at bruge · nålen holder den øverst';
  @override
  String get palettePinned => 'Fastgjort';
  @override
  String get palettePin => 'Fastgør';
  @override
  String get paletteUnpin => 'Frigør';
  @override
  String get palettePinFooter => 'alt+P for at fastgøre';
  @override
  String get spellCheckScanning => 'Kontrollerer noten…';
  @override
  String get spellCheckAgain => 'Kontrollér igen';
  @override
  String spellCheckCapped(int count) =>
      'De første $count vises: ret nogle, og kontrollér igen for resten';
  @override
  String get dropHint =>
      'Slip Markdown-filer for at åbne dem, eller en mappe for at importere '
      'den';
  @override
  String get dropNothing => 'Skrivebordet afleverede ingen filer ved det slip.';
  @override
  String get importFolderAction => 'Importér';
  @override
  String get notionImportTitle => 'Importer Notion-eksport';
  @override
  String get notionImportFailed => 'Notion-eksporten kunne ikke importeres';
  @override
  String get icsImportTitle => 'Importér begivenheder fra en .ics-fil';
  @override
  String get icsExportTitle => 'Eksportér begivenheder som en .ics-fil';
  @override
  String icsImported(int count) => 'Importerede begivenheder: $count';
  @override
  String icsDuplicates(int count) => 'Allerede i kalenderen: $count';
  @override
  String icsExpanded(int events, int lines) =>
      'Gentagne begivenheder skrevet dag for dag: $events, som $lines '
      'begivenheder';
  @override
  String icsUnsupported(int count) =>
      'Gentagne begivenheder kun på første dag: $count';
  @override
  String icsSkipped(int count) => 'Udeladt: $count';
  @override
  String get icsImportFailed => 'Filen kunne ikke importeres';
  @override
  String icsExported(int count) => 'Eksporterede begivenheder: $count';
  @override
  String get icsExportAll => 'Alle begivenheder';
  @override
  String get icsExportRange => 'Vælg et tidsrum…';
  @override
  String get icsExportQuestion => 'Hvilke begivenheder skal eksporteres?';
  @override
  String dropRejected(String names) =>
      'Her åbnes kun Markdown-filer, EPUB-bøger og mapper: $names';
  @override
  String importFolderTitle(String name) => 'Importér “$name”?';
  @override
  String importFolderBody(int count) =>
      'Dens Markdown-filer ($count) kopieres til en ny mappe i biblioteket. '
      'Mappen, du slap, forbliver som den er.';
  @override
  String importFolderDone(String folder) => 'Importeret til $folder';
  @override
  String importFolderEmpty(String name) => 'Ingen Markdown-filer i $name';
  @override
  String get importFolderSettingsTitle => 'Importér en mappe';
  @override
  String importFolderBodyPages(int notes, int pages) =>
      'Dens Markdown-filer ($notes) kopieres, og websiderne ($pages) '
      'konverteres til noter, i en ny mappe i biblioteket. Den oprindelige '
      'mappe forbliver som den er.';
  @override
  String get importFolderTooLarge => 'Denne mappe er for stor til at importere';
  @override
  String get importFolderFailed => 'Mappen kunne ikke importeres';
  @override
  String get importFolderReading => 'Læser mappen…';
  @override
  String importFolderSkipped(String folder, int count) =>
      'Importeret til $folder (udeladte filer: $count)';
  @override
  String get epubConvertCommand => 'Konvertér EPUB til Markdown…';
  @override
  String get epubConvertSettingsTitle => 'Konvertér en EPUB til Markdown';
  @override
  String get epubConvertReading => 'Læser bogen…';
  @override
  String get convertPerChapter => 'Én note pr. kapitel';
  @override
  String convertPerChapterDetail(int notes, int folders) =>
      'Noter: $notes · mapper: $folders';
  @override
  String get convertOneNote => 'Én note';
  @override
  String get convertOneNoteDetail => 'Hele bogen i en enkelt note';
  @override
  String get convertInto => 'Til';
  @override
  String get convertTargetNote => 'Markdown-note';
  @override
  String get convertStart => 'Konvertér';
  @override
  String convertProgress(int done, int total) => 'Skriver $done af $total';
  @override
  String convertDone(String made, int notes, int pictures) =>
      'Konverteret til $made (noter: $notes, billeder: $pictures)';
  @override
  String get epubConvertProtected =>
      'Denne bog er beskyttet (DRM): teksten kan ikke konverteres';
  @override
  String epubConvertNotABook(String name) => '“$name” er ikke en læsbar EPUB';
  @override
  String get epubConvertTooLarge => 'Denne bog er for stor til at konvertere';
  @override
  String get addBookToLibrary => 'Føj til biblioteket';
  @override
  String addBookFailed(String name) => 'Kunne ikke føje $name til biblioteket';
  @override
  String get convertChapterName => 'Kapitel {n}';
  @override
  String get convertOpening => 'Forsats';
  @override
  String get convertContents => 'Indhold';
  @override
  String get epubConvertPickTitle => 'Vælg en EPUB at konvertere';
  @override
  String get htmlConvertCommand => 'Konvertér HTML til Markdown…';
  @override
  String get htmlConvertSettingsTitle => 'Konvertér en HTML-fil til Markdown';
  @override
  String get htmlConvertPickTitle => 'Vælg en HTML-fil at konvertere';
  @override
  String get htmlConvertReading => 'Læser siden…';
  @override
  String htmlConvertMany(int count) => 'HTML-filer: $count';
  @override
  String htmlConvertUnreadable(String name) => '“$name” kunne ikke læses';
  @override
  String get htmlConvertTooLarge => 'Denne side er for stor til at konvertere';
  @override
  String get htmlConvertCharset =>
      'Tegnkodningen på denne side understøttes ikke';
  @override
  String get htmlDropTitle => 'Hvad skal der ske med den droppede HTML-fil?';
  @override
  String get htmlDropConvertDetail => 'Lav en note af siden, med billeder';
  @override
  String get htmlDropAttach => 'Vedhæft';
  @override
  String get htmlDropAttachDetail =>
      'Behold filen ved den åbne note, som den er';
  @override
  String get htmlDropBoth => 'Vedhæft og konvertér';
  @override
  String get htmlDropBothDetail =>
      'Behold filen ved den åbne note, og lav en note af siden';
  @override
  String get htmlDropNeedsNote =>
      'Vedhæftning kræver en åben note i biblioteket';
  @override
  String get openFileTitle => 'Åbn fil';
  @override
  String get outsideFileNote =>
      'Uden for biblioteker: gemmes hvor den ligger, ikke indekseret, ingen '
      'historik, links følges ikke';
  @override
  String get typewriterOn => 'Slå skrivemaskinetilstand til';
  @override
  String get typewriterOff => 'Slå skrivemaskinetilstand fra';
  @override
  String get typewriterTitle => 'Skrivemaskinetilstand';
  @override
  String get formatNoteTitle => 'Ryd op i Markdown';
  @override
  String get formatNoteDone => 'Noten blev ryddet op.';
  @override
  String get exportTitle => 'Eksportér';

  // Where an export goes: outside the app or into the library.
  @override
  String get exportDestinationOutside => 'Uden for appen';
  @override
  String get exportDestinationOutsideDetail =>
      'Gemmes, hvor du vælger, med systemets dialog';
  @override
  String get exportDestinationLibrary => 'I biblioteket';
  @override
  String get exportDestinationLibraryDetail =>
      'Skrives i en mappe i dette bibliotek';
  @override
  String exportDestinationWhat(String format, String name) =>
      'Eksportér “$name” som $format';

  // Settings: export (#1285).
  @override
  String get settingsSectionExport => 'Eksport';
  @override
  String get pdfPaperTitle => 'PDF-papir';
  @override
  String get pdfPaperSubtitle =>
      'Det ark en eksporteret PDF udskrives på, for alle biblioteker';
  @override
  String get exportFormatMarkdown => 'Markdown';
  @override
  String get exportFormatHtml => 'HTML';
  @override
  String exportDone(String place) => 'Eksporteret til $place';
  @override
  String exportFailed(Object error) => 'Eksport mislykkedes: $error';
  @override
  String get exportSelectionName => 'Markering';
  @override
  String get exportLibraryTitle => 'Eksportér bibliotek…';
  @override
  String get exportNoteTitle => 'Eksportér note…';
  @override
  String get exportNoteOpenOne => 'Åbn en note for at eksportere den';
  @override
  String get exportFormatPdf => 'PDF';

  @override
  String get exportFormatEpub => 'EPUB';

  @override
  String get exportEpubNoMetadataTitle => 'Bog uden metadata';
  @override
  String get exportEpubNoIndex =>
      'Denne mappe har ingen index.md i roden. Bogen får mappens navn '
      'og ingen forfatter, forside eller serie.';
  @override
  String get exportEpubNoFrontmatter =>
      'index.md har ingen frontmatter. Bogen får mappens navn og ingen '
      'forfatter, forside eller serie.';
  @override
  String get exportAnyway => 'Eksportér alligevel';
  @override
  String get exportPdfPicture =>
      "PDF'en er et billede af siderne; installér en browser for "
      'markérbar tekst.';

  @override
  String exportPdfEngineFailed(Object reason) =>
      'PDF-motoren fejlede ($reason): noten blev tegnet som et '
      'billede.';

  @override
  String get exportPdfNoEngineTitle => 'PDF som billede';

  @override
  String get exportPdfNoEngine =>
      'Der blev ikke fundet nogen browser på denne maskine. Noten '
      'tegnes som et billede af siderne: teksten kan ikke markeres '
      'eller søges, og en lang note tager længere tid.';
  @override
  String get lintFixAll => 'Ret alt';
  @override
  String get lintTooLong =>
      'Denne note er for lang til at blive kontrolleret her.';
  @override
  String get formatNoteAlreadyTidy => 'Noten var allerede ryddelig.';
  @override
  String get lintRulesTitle => 'Markdown-regler';
  @override
  String get lintRulesSubtitle =>
      'Hvad oprydningen ordner: tomme linjer i lister, afkrydsningsfelter, '
      'mellemrum efter markøren og kodeblokke.';
  @override
  String get lintRulesReset => 'Nulstil til standard';
  @override
  String lintRulesValue(int on, int all) =>
      on >= all ? 'Alle $all' : '$on af $all';
  @override
  String get lintRuleTightLists => 'Stramme lister';
  @override
  String get lintRuleTaskMarker => 'Afkrydsningsfelter';
  @override
  String get lintRuleListSpacing => 'Afstand i lister';
  @override
  String get lintRuleClosingFence => 'Lukning af kodeblok';
  @override
  String get lintRuleFenceLanguage => 'Sprog i kodeblok';
  @override
  String get lintRuleJoinWrappedItems => 'Saml ombrudte listepunkter';
  @override
  String get lintRuleJoinParagraphLines => 'Saml ombrudte afsnit';
  @override
  String get lintRuleSplitParagraphLines => 'Del linjer op i afsnit';
  @override
  String get lintRuleHardBreaksAsParagraphs =>
      'Gør tvungne linjeskift til afsnit';
  @override
  String get tidyOnCloseTitle => 'Ryd op i Markdown ved lukning';
  @override
  String get tidyOnCloseSubtitle =>
      'Når du lukker en note, du har redigeret, bliver dens Markdown ryddet '
      'op som med kommandoen „Ryd op i Markdown“. Noter over 4 MB '
      'forbliver, som de er.';
  @override
  String get typewriterSubtitle =>
      'Hold linjen, du skriver på, midt i editoren';
  @override
  String get zenMode => 'Zen-tilstand';
  @override
  String get zoomIn => 'Zoom ind';
  @override
  String get zoomOut => 'Zoom ud';
  @override
  String get zoomReset => 'Nulstil zoom';
  @override
  String get zenModeEnter => 'Gå i zen-tilstand';
  @override
  String get zenModeLeave => 'Forlad zen-tilstand';
  @override
  String get keySpace => 'Mellemrum';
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
  String get keyArrowUp => 'Op';
  @override
  String get keyArrowDown => 'Ned';
  @override
  String get keyArrowLeft => 'Venstre';
  @override
  String get keyArrowRight => 'Højre';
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
  String get shortcutNone => 'Ingen genvej';
  @override
  String get shortcutRestoreDefaults => 'Gendan standard';
  @override
  String get shortcutRestoreDefaultsConfirm =>
      'Sæt alle genveje tilbage, som Niman leverer dem?';
  @override
  String get shortcutRevert => 'Tilbage til standard';
  @override
  String get shortcutClear => 'Fjern genvejen';
  @override
  String get shortcutCapturePrompt =>
      'Tryk på tasterne. Esc og Tab optages også: Annuller er vejen ud.';
  @override
  String get shortcutCaptureNeedsModifier =>
      'Tilføj Ctrl, Alt eller Meta: en tast alene er til at skrive.';
  @override
  String get shortcutMove => 'Flyt den';
  @override
  String get shortcutUseAnyway => 'Brug alligevel';
  @override
  String get shortcutUndo => 'Fortryd';
  @override
  String get shortcutRedo => 'Gentag';
  @override
  String shortcutCaptureTitle(String command) => 'Taster til $command';
  @override
  String shortcutConflict(String keys, String other) =>
      '$keys er allerede $other. Flyt den hertil? $other får ingen genvej.';
  @override
  String shortcutTakesEditorKey(String keys, String what) =>
      '$keys er også $what i tekstfelter og editoren. Dér tager din kommando '
      'den.';
  @override
  String shortcutCursorTakesEditorKey(String keys, String what) =>
      '$keys er også $what i tekstfelter og editoren. Dér tager denne '
      'markørtast den.';
  @override
  String get openFileMissing => 'Denne notes fil findes ikke på disken';
  @override
  String get openFileFailed => 'Noten kunne ikke åbnes uden for Niman';
  @override
  String get attachmentUnreadable => 'Denne fil kunne ikke vises.';
  @override
  String get attachmentMissing => 'Denne fil findes ikke på disken.';
  @override
  String get attachmentOpenFailed => 'Filen kunne ikke åbnes uden for Niman.';
  @override
  String get pictureEditAction => 'Roter og beskær';
  @override
  String get pictureRotateLeft => 'Roter til venstre';
  @override
  String get pictureRotateRight => 'Roter til højre';
  @override
  String get pictureSaveCopy => 'Gem som kopi';
  @override
  String get pictureReplace => 'Erstat originalen';
  @override
  String pictureSaved(String name) => 'Gemt som $name';
  @override
  String get pictureReplaced =>
      'Erstattet. Det gamle billede ligger i papirkurven.';
  @override
  String get pictureEditFailed => 'Billedet kunne ikke gemmes.';
  @override
  String get copyPlaceLink => 'Kopiér link til dette sted';
  @override
  String get placeLinkCopied => 'Link kopieret';
  @override
  String pdfPageLabel(String name, int page) => '$name, s. $page';
  @override
  String get annotationsFolderTitle => 'Mappe til annoteringer';
  @override
  String get annotationsFolderSubtitle =>
      'Noter, der annoterer en PDF eller en bog';
  @override
  String get captureFolderTitle => 'Mappe til webudklip';
  @override
  String get captureFolderSubtitle => 'Websider og citater gemt som nye noter';

  // Settings: export folder (#1286).
  @override
  String get exportOpensInTitle => 'Eksportmappe';
  @override
  String get exportOpensInSubtitle => 'Hvor gemmedialogen for en eksport åbner';
  @override
  String get exportOpensInSystem => 'Hvor systemet åbner den';
  @override
  String get exportOpensInLibrary => 'Dette biblioteks mappe';
  @override
  String get annotationNoteSuffix => 'Annotering';
  @override
  String get annotateAction => 'Annotér';
  @override
  String get annotationCommentHint => 'Din kommentar';
  @override
  String get annotationSaved => 'Annotering gemt';
  @override
  String get annotationOpenNote => 'Åbn note';
  @override
  String get annotationFailed => 'Annoteringen kunne ikke gemmes';

  @override
  String get bookmarks => 'Bogmærker';

  @override
  String get bookmark => 'Bogmærke';

  @override
  String get bookmarkAdd => 'Sæt et bogmærke her';

  @override
  String get bookmarkRemove => 'Fjern bogmærket';

  @override
  String get bookmarkRemoved => 'Bogmærket er fjernet';

  @override
  String get bookmarkFailed => 'Bogmærket kunne ikke gemmes';

  @override
  String get bookmarkNeedsLibrary =>
      'Føj til biblioteket for at gemme bogmærker.';

  // Reading in incognito.
  @override
  String get incognitoRead => 'Læs i inkognitotilstand';

  @override
  String get incognitoStop => 'Slå inkognitotilstand fra';

  @override
  String get incognitoOn => 'Inkognito: læsestedet gemmes ikke';

  @override
  String get incognitoTurnOff => 'Slå fra';

  @override
  String get incognitoAsk =>
      'Vil du gå tilbage til det gemte sted eller fortsætte herfra? Hvis du '
      'fortsætter, bliver dette det gemte sted.';

  @override
  String get incognitoGoBack => 'Gå tilbage til det gemte sted';

  @override
  String get incognitoGoOn => 'Fortsæt herfra';

  @override
  String get bookmarksFilter => 'Filtrér bogmærker';

  @override
  String get bookmarksEmpty =>
      'Ingen bogmærker endnu. Bogmærkeknappen gemmer det sted, du læser.';

  @override
  String get bookmarkRename => 'Omdøb bogmærket';

  @override
  String get movedToTrash => 'Flyttet til affald';
  @override
  String get movedMessage => 'Flyttet';
  @override
  String treeMarkedCount(int count) => 'Valgt: $count';
  @override
  String get holidaysTitle => 'Højtider';
  @override
  String get holidaysShownTitle => 'Højtidspynt';
  @override
  String get holidaysShownSubtitle =>
      'En tegning på Hjem på højtidsdage, aldrig i noterne';
  @override
  String get holidaysMotionTitle => 'Animation';
  @override
  String get holidaysMotionSubtitle => 'Én gang om dagen, under tre sekunder';
  @override
  String get holidaysDaysTitle => 'Dage';
  @override
  String get holidaysDaysSubtitle =>
      'Til at begynde med dem, der hører til dit sprog, vælg én ad gangen';
  @override
  String holidaysDaysValue(int on, int all) => '$on af $all';
  @override
  String get holidaysForEveryone => 'For alle';
  @override
  String get holidaysForLanguage => 'For dit sprog';
  @override
  String get holidaysOthers => 'Andre';
  @override
  String holidayName(Holiday holiday) => switch (holiday) {
    Holiday.newYear => 'Nytår',
    Holiday.valentine => 'Valentinsdag',
    Holiday.easter => 'Påske',
    Holiday.bookDay => 'Verdens bogdag',
    Holiday.halloween => 'Halloween',
    Holiday.christmas => 'Jul',
    Holiday.epiphany => 'Helligtrekonger',
    Holiday.lunarNewYear => 'Månenytår',
    Holiday.carnival => 'Karneval',
    Holiday.firstMarch => 'Første marts (Mărțișor)',
    Holiday.midsummer => 'Sankthans',
    Holiday.diwali => 'Diwali',
    Holiday.saintNicholas => 'Sankt Nikolaus',
  };
  @override
  String get treeBoxesTitle => 'Afkrydsningsfelter altid synlige';
  @override
  String get treeBoxesSubtitle =>
      'Et afkrydsningsfelt for enden af hver række i fillisten markerer den '
      'med et klik; at åbne en note bevarer markeringerne. Kun på computeren.';
  @override
  String get selectRowAction => 'Vælg';
  @override
  String get selectAllInFolderAction => 'Vælg alle filer i mappen';
  @override
  String get deselectInFolderAction => 'Fravælg filerne i mappen';
  @override
  String get selectionCloseTooltip => 'Fravælg alle';
  @override
  String get deletedMessage => 'Slettet';
  @override
  String deleteForeverConfirm(String name) => '$name slettes permanent';

  @override
  String deleteNotesToo(int count) => count == 1
      ? 'Slet også noten om det'
      : 'Slet også de $count noter om det';

  @override
  String get deleteFileOnly => 'Slet kun filen';
  @override
  String get chooseDestination => 'Vælg destination';
  @override
  String get libraryRoot => 'Bibliotekets rod';
  @override
  String moveTitle(String name) => 'Flyt $name';
  @override
  String headingLevelLabel(int level) => 'Overskrift $level';

  // Quick note tab and picker.
  @override
  String get quickNoteEmpty =>
      'Ingen kviknote endnu. Vælg en eksisterende note eller opret en '
      'ny — kviknoten åbnes her.';
  @override
  String get quickNoteChooseAction => 'Vælg en note…';
  @override
  String get quickNoteCreateAction => 'Opret en ny note…';
  @override
  String get quickNoteNewTitle => 'Ny kviknote';
  @override
  String get quickNotePickerTitle => 'Vælg kviknote';

  // Folder picker (T-TK-07).
  @override
  String get folderPickerNewFolder => 'Ny mappe';
  @override
  String get folderPickerEmpty => 'Ingen mapper endnu';
  @override
  String get folderPickerFilter => 'Filtrér mapper';
  @override
  String get listFolderTitle => 'Listemappe';
  @override
  String get attachmentsFolderTitle => 'Mappe til vedhæftninger';

  // Trash (M1).
  @override
  String get trashEmpty => 'Affaldet er tomt';
  @override
  String get trashFilterHint => 'Filtrér efter navn';
  @override
  String get trashNoMatches => 'Ingen resultater';
  @override
  String get trashEmptyAction => 'Ryd affald';
  @override
  String get trashEmptyConfirm =>
      'Dette sletter alt i affaldsmappen permanent, inklusive elementer '
      'Niman ikke lagde dertil.';
  @override
  String trashDeleteConfirm(String name) =>
      '$name slettes permanent (ingen gendannelse)';
  @override
  String get trashDeletePermanently => 'Slet permanent';
  @override
  String get trashActionFailed => 'Noten kunne ikke gendannes eller slettes';
  @override
  String get trashEmptyFailed => 'Affaldet kunne ikke tømmes';

  // The open/create library screen.
  @override
  String get openLibraryIntro =>
      'Åbn en mappe med Markdown-noter som bibliotek';
  @override
  String get openLibraryExisting => 'Åbn eksisterende';
  @override
  String get openLibraryCreate => 'Opret ny';
  @override
  String get openLibraryCreateTitle => 'Opret nyt bibliotek';
  @override
  String get openLibraryFolderName => 'Mappenavn';
  @override
  String get openLibraryChooseFolder => 'Vælg biblioteksmappen';
  @override
  String get openLibraryNoneInDocuments =>
      'Intet bibliotek her endnu: opret et.';
  @override
  String get openLibraryChooseParent => 'Vælg mappen, biblioteket oprettes i';
  @override
  String get openLibraryUnsupported =>
      'Den mappe understøttes ikke. Vælg en mappe på enhedens lagring.';
  @override
  String get indexingTitle => 'Indekserer…';
  @override
  String get indexingPartial =>
      'Indekseringen kører stadig: resultaterne kan være ufuldstændige.';
  @override
  String indexingCount(int done, int total) => '$done af $total noter';

  // The known-library list on the home screen (T-ML-05, T-ML-07).
  @override
  String get knownLibrariesTitle => 'Dine biblioteker';
  @override
  String get libraryUnreachable => 'Unåelig';
  @override
  String get libraryOpenedToday => 'Åbnet i dag';
  @override
  String get libraryOpenedYesterday => 'Åbnet i går';
  @override
  String libraryOpenedDaysAgo(int days) => 'Åbnet for $days dage siden';
  @override
  String libraryOpenedOn(DateTime when) {
    final d = when.day.toString().padLeft(2, '0');
    final m = when.month.toString().padLeft(2, '0');
    return 'Åbnet ${when.year}-$m-$d';
  }

  @override
  String get libraryOpenNow => 'Åben nu';
  @override
  String get switchLibraryTitle => 'Skift bibliotek';
  @override
  String get libraryForget => 'Glem';
  @override
  String libraryForgetTitle(String name) => 'Glemme “$name”?';
  @override
  String get libraryForgetExplained =>
      'Den forsvinder fra denne liste. Mappen, noter og '
      'biblioteksindstillinger i den røres ikke, og at åbne den igen '
      'bringer den tilbage.';

  @override
  String get libraryForgetOpenExplained =>
      'Dette bibliotek er åbent nu: det lukkes først og forsvinder derefter '
      'fra listen. Mappen, noterne og bibliotekets indstillinger i den '
      'røres ikke, og en ny åbning bringer det tilbage.';

  // Android storage access.
  @override
  String get storageAccessAction => 'Giv filadgang';
  @override
  String get storageAccessNeeded =>
      'Niman kan ikke læse dine noter uden “Adgang til alle filer”. Giv '
      'den for at åbne et bibliotek.';
  @override
  String get storageAccessExplained =>
      'Niman læser dine noter som almindelige filer, så Android skal give '
      'den adgang til alle filer. Intet uploades, og kun den '
      'biblioteksmappe, du vælger, læses.';
  @override
  String folderAccessDenied(Object error) =>
      'Systemet gav ikke adgang til mappen: $error';
  @override
  String folderPickFailed(Object error) => 'Kunne ikke vælge en mappe: $error';

  // Settings screen rows and messages.
  @override
  String get libraryPathTitle => 'Bibliotekssti';
  @override
  String get reindexTitle => 'Indeksér om nu';
  @override
  String get reindexDone => 'Omindexering fuldført';
  @override
  String get reindexFailed => 'Biblioteket kunne ikke læses igen';
  @override
  String get closeLibraryTitle => 'Luk biblioteket';
  @override
  String get exportLogTitle => 'Eksportér fejlfinding-log';
  @override
  String get exportLogSubtitle =>
      'Gem de loggede begivenheder til en fil, du vælger';
  @override
  String get exportLogEmpty => 'Fejlfinding-logbufferen er tom';
  @override
  String get quickNoteUnset => 'Ikke sat endnu';
  @override
  String exportLogDone(Object target) =>
      'Fejlfinding-log eksporteret til $target';
  @override
  String exportLogFailed(Object error) => 'Eksport mislykkedes: $error';

  // Replace results (T-M3-10).
  @override
  String replaceNoMatch(String term) =>
      'Ingen præcis helt-ord-match på “$term” blev fundet';
  @override
  String replaceDone(int occurrences, String term, int notes) =>
      'Erstattet $occurrences forekomster af “$term” i $notes noter';
  @override
  String replaceSkipped(int skipped) => ' ($skipped åbne noter sprunget over)';
  @override
  String replacePreviewEmpty(String term, String? only) =>
      'Ingen præcis helt-ord-match på “$term” '
      '${only == null ? 'blev fundet' : 'fundet i $only'}';
  @override
  String get replaceScopeWholeLibrary => 'hele biblioteket';
  @override
  String replaceScopeNote(String note) => 'i $note';
  @override
  String replaceScopeNotes(int count) =>
      count == 1 ? 'i 1 note' : 'i $count noter';
  @override
  String replaceWriteFailed(int count) => count == 1
      ? ' (1 note kunne ikke skrives)'
      : ' ($count noter kunne ikke skrives)';

  // About (issue #80).
  @override
  String get versionTitle => 'Version';
  @override
  String get changelogTitle => 'Ændringslog';
  @override
  String get changelogEmpty => 'Ingen ændringslogposter tilgængelige';
  @override
  String get changelogProjectsNotice =>
      'Projekter er under kraftig udvikling: måden, de fungerer på, kan stadig '
      'ændre sig i kommende opdateringer.';

  @override
  String changelogWhatsNew(String version) => 'Ny i version $version';

  // Note history (issues #13, #55, #67).
  @override
  String get noteHistoryTitle => 'Historik';
  @override
  String get noteMenuTooltip => 'Notehandlinger';
  @override
  String get historyCurrentVersion => 'Aktuel version';
  @override
  String get historyCurrentSubtitle => 'Noten, som den er nu';
  @override
  String get historyToday => 'I dag';
  @override
  String get historyYesterday => 'I går';
  @override
  String get historyReasonSession => 'før redigering';
  @override
  String get historyReasonInterval => 'under redigering';
  @override
  String get historyReasonRestore => 'før gendannelse';
  @override
  String get historyReasonSync => 'før synk';
  @override
  String get historyReasonReplace => 'før erstatning';
  @override
  String get historyReasonExternal => 'ændret uden for Niman';
  @override
  String get historyReasonUnknown => 'genfundet';
  @override
  String get historySyncBase => 'synkbase';
  @override
  String get historyEmpty =>
      'Ingen versioner endnu. Niman gemmer en, når du begynder at redigere '
      'noten, og derefter højst én med få minutters mellemrum, mens du '
      'skriver.';
  @override
  String historyKept(int kept, int limit) => '$kept af $limit versioner gemt';
  @override
  String get historyBaseKept => 'Synkbasen bevares ud over grænsen.';
  @override
  String get historyOff =>
      'Historik er slået fra for dette bibliotek '
      '(Indstillinger, Affald og historik).';
  @override
  String get historyKeepAction => 'Behold denne version…';
  @override
  String get historyKeepTitle => 'Behold versionen som';
  @override
  String historyKeptDone(String name) => 'Beholdt som "$name"';
  @override
  String get historyReasonKept => 'beholdt manuelt';
  @override
  String get historyKeptRelease => 'Behold ikke længere';
  @override
  String get historyCompareTooltip => 'Sammenlign to versioner';
  @override
  String get historyCompareAction => 'Sammenlign';
  @override
  String get historyComparePick => 'Vælg to versioner, der skal sammenlignes';
  @override
  String get historyCompareVersionsSubtitle =>
      'Hvad der er ændret fra den ældre til den nyere version';
  @override
  String get historyLoadFailed => 'Kunne ikke læse historikken';
  @override
  String get historyCompareSubtitle => 'Sammenlignet med den aktuelle version';
  @override
  String get historyTabChanges => 'Ændringer';
  @override
  String get historyTabVersion => 'Version';
  @override
  String get historyNoChanges => 'Samme tekst som den aktuelle version.';
  @override
  String get historyRestoreAction => 'Gendan denne version';
  @override
  String historyRestoreConfirmTitle(String when) =>
      'Gendan versionen fra $when?';
  @override
  String get historyRestoreConfirmBody =>
      'Den aktuelle tekst gemmes først i historikken, så du altid kan gå '
      'tilbage.';
  @override
  String get historyRestoreConfirm => 'Gendan';
  @override
  String historyRestored(String when) => 'Versionen fra $when er gendannet';
  @override
  String get historyRestoreFailed => 'Kunne ikke gendanne versionen';
  @override
  String get actionUndo => 'Fortryd';
  @override
  String diffLineRange(int start, int end) => 'Linjer $start–$end';
  @override
  String diffLineSingle(int line) => 'Linje $line';
  @override
  String diffUnchanged(int count) =>
      count == 1 ? '1 uændret linje' : '$count uændrede linjer';
  @override
  String get historyTakeHunk => 'Gendan her';
  @override
  String historyRestoreSelectedAction(int count) =>
      count == 1 ? 'Gendan 1 ændring' : 'Gendan $count ændringer';
  @override
  String get historyRestoreSelectedConfirmBody =>
      'De valgte ændringer vender tilbage til denne versions tekst. Noten som '
      'den er nu gemmes først som en version, så du kan fortryde det.';
  @override
  String get historyNoteChangedReloaded =>
      'Noten blev ændret, mens du var her — sammenligningen er opdateret.';
  @override
  String get historyVersionsTitle => 'Versioner, der gemmes';
  @override
  String get historyVersionsSubtitle => 'For hver note';
  @override
  String historyVersionsValue(int count) => count == 0 ? 'Ingen' : '$count';
  @override
  String get historyIntervalTitle => 'Ny version højst hver';
  @override
  String get historyIntervalSubtitle =>
      'Mens du skriver; når du begynder at redigere en note, gemmes der '
      'altid én';
  @override
  String get historyIntervalOff => 'Der gemmes ingen versioner';
  @override
  String historyIntervalValue(int minutes) => '$minutes min';
  @override
  String get settingsSectionTranscription => 'Transskription';
  @override
  String get transcriptionModelTitle => 'Model';
  @override
  String get transcriptionModelNone => 'Ingen';
  @override
  String get transcriptionLanguageTitle => 'Sprog';
  @override
  String get transcriptionLanguageSubtitle =>
      'Sproget, der tales i dine optagelser. Det er mere præcist at angive '
      'det end at lade det genkende.';
  @override
  String transcriptionLanguageApp(String language) => 'Som appen ($language)';
  @override
  String get transcriptionLanguageDetect => 'Genkend automatisk';
  @override
  String get transcriptionModelsTitle => 'Transskriptionsmodeller';
  @override
  String transcriptionModelsUsed(String size) => '$size brugt';
  @override
  String get transcriptionModelsInstalled => 'Downloadet';
  @override
  String get transcriptionModelsDownloading => 'Downloader';
  @override
  String get transcriptionModelsAvailable => 'Tilgængelige';
  @override
  String get transcriptionModelsFooter =>
      'Modellerne ligger i appens lager på denne enhed. De kopieres ikke til '
      'biblioteket og synkroniseres ikke.';
  @override
  String get transcriptionModelDefault => 'Standard';
  @override
  String get transcriptionModelSlow => 'Langsom';
  @override
  String get transcriptionModelHintTiny => 'Hurtigst, mindst præcis';
  @override
  String get transcriptionModelHintBase =>
      'God balance mellem hastighed og præcision';
  @override
  String get transcriptionModelHintSmall => 'Mere præcis, cirka 3× langsommere';
  @override
  String get transcriptionModelHintMedium =>
      'Meget præcis, langsom på en telefon';
  @override
  String get transcriptionModelHintLarge =>
      'Mest præcis, kræver meget hukommelse';
  @override
  String transcriptionModelDeleteTitle(String model) => 'Slet modellen $model?';
  @override
  String transcriptionModelDeleteBody(String size) =>
      'Det frigør $size. Du kan downloade modellen igen senere.';
  @override
  String get downloadFailed =>
      'Download mislykkedes. Tjek forbindelsen, og prøv igen.';
  @override
  String get actionRetry => 'Prøv igen';
  @override
  String get decimalSeparator => ',';
  @override
  String get downloadRetrying => 'Forbindelsen blev afbrudt, prøver igen…';
  @override
  String downloadPaused(String progress) => 'Sat på pause ved $progress';
  @override
  String get actionResume => 'Genoptag';
  @override
  String get audioTranscribe => 'Transskriber';
  @override
  String get audioTrim => 'Beskær';
  @override
  String get audioTrimWavOnly => 'Kun WAV-klip kan beskæres';
  @override
  String get audioTrimFailed => 'Klippet kunne ikke beskæres.';
  @override
  String get audioTrimReplaced =>
      'Erstattet. Det gamle klip ligger i papirkurven.';
  @override
  String get audioTranscriptNote => 'Gem transskriptionen som en note';
  @override
  String audioTranscriptNoteExists(String name) =>
      '$name findes allerede. Skal den erstattes?';
  @override
  String get audioTranscriptNoteFailed => 'Noten kunne ikke gemmes.';
  @override
  String get audioTranscribeUnsupported => 'Kun WAV-optagelser på denne enhed';
  @override
  String get transcriptionQueued => 'I kø';
  @override
  String get transcriptionPreparing => 'Forbereder lyden…';
  @override
  String transcriptionRunning(int percent) => 'Transskriberer… $percent %';
  @override
  String transcriptionWaitingForModel(String model, int percent) =>
      'Downloader $model · $percent %';
  @override
  String get transcriptionSaved => 'Transskriptionen er føjet til beskrivelsen';
  @override
  String get transcriptionNoSpeech =>
      'Der blev ikke genkendt tale i denne optagelse';
  @override
  String get transcriptionFailed => 'Transskriptionen mislykkedes';
  @override
  String get transcriptionPickModelTitle => 'Vælg en model';
  @override
  String get transcriptionPickModelBody =>
      'Transskriptionen sker på denne enhed, og optagelsen uploades aldrig. '
      'Modellen downloades kun én gang.';
  @override
  String get transcriptionPickModelAction => 'Download og transskriber';
  @override
  String get transcriptionModelRecommended => 'Anbefalet';
  @override
  String get transcriptionExistingTitle =>
      'Optagelsen har allerede en beskrivelse';
  @override
  String get transcriptionExistingBody =>
      'Erstat den med transskriptionen, eller tilføj transskriptionen '
      'nedenunder?';
  @override
  String get transcriptionAppend => 'Tilføj nedenunder';
  @override
  String get transcriptionReplace => 'Erstat';
  @override
  String get settingsSectionSync => 'Synkronisering';
  @override
  String get syncNotConfigured => 'Ikke sat op for dette bibliotek';
  @override
  String get syncNeverSynced => 'Aldrig synkroniseret';
  @override
  String syncLastSynced(String when) => 'Synkroniseret $when';
  @override
  String get syncRunning => 'Synkroniserer…';
  @override
  String syncScreenSubtitle(String library) => 'Bibliotek $library';
  @override
  String get syncUrlLabel => 'Mappens adresse';
  @override
  String get syncUrlRequired => 'Indtast serverens adresse';
  @override
  String get syncUrlHint =>
      'Mappen skal findes. Kopiér adressen, som serveren viser '
      'den.';
  @override
  String get syncBackendWebdav => 'WebDAV-server';
  @override
  String get syncBackendFolder => 'Lokal mappe';
  @override
  String get syncFolderLabel => 'Mappe';
  @override
  String get syncFolderChoose => 'Vælg en mappe…';
  @override
  String get syncFolderHint =>
      'En mappe på denne enhed, som et andet værktøj holder synkroniseret — '
      'Syncthing, Dropbox, OneDrive, Google Drive. Biblioteket synkroniseres '
      'med den som med en server.';
  @override
  String get syncFolderRequired => 'Vælg først en mappe';
  @override
  String get syncHttpWarning =>
      'Ukrypteret forbindelse: fint over en VPN eller på dit '
      'lokale netværk.';
  @override
  String get syncUserLabel => 'Bruger';
  @override
  String get syncUserHint =>
      'Lad feltet stå tomt, hvis serveren ikke beder om login.';
  @override
  String get syncPasswordLabel => 'Adgangskode';
  @override
  String get syncPasswordHint =>
      'Gemmes i denne enheds nøglering, aldrig i bibliotekets '
      'filer.';
  @override
  String get syncPasswordKeepHint =>
      'Lad feltet stå tomt for at beholde den gemte adgangskode.';
  @override
  String get syncShowPassword => 'Vis adgangskode';
  @override
  String get syncHidePassword => 'Skjul adgangskode';
  @override
  String get syncTestAction => 'Test forbindelsen';
  @override
  String get syncTesting => 'Tester…';
  @override
  String get syncRetargetWarning =>
      'Med en ny adresse eller bruger starter næste '
      'synkronisering forfra som en første synkronisering.';
  @override
  String get syncTestOk => 'Forbindelsen virker';
  @override
  String get syncModeFull => 'Fuld tilstand';
  @override
  String get syncModeCompatible => 'Kompatibel tilstand';
  @override
  String syncTestOkSubtitle(String mode, int ms) => '$mode · $ms ms';
  @override
  String get syncCapBasic => 'Læse, skrive og slette';
  @override
  String get syncCapEtags => 'Filfingeraftryk (ETags)';
  @override
  String get syncCapNoEtags => 'Ingen filfingeraftryk (ETags)';
  @override
  String get syncCapNoEtagsDetail =>
      'Sammenligner størrelse og dato; henter igen ved tvivl';
  @override
  String get syncCapGuarded => 'Beskyttede skrivninger';
  @override
  String get syncCapUnguarded => 'Ubeskyttede skrivninger';
  @override
  String get syncCapUnguardedDetail =>
      'Tjekker filen på serveren lige før der skrives';
  @override
  String get syncCapMove => 'Omdøber uden at uploade igen';
  @override
  String get syncCapNoMove => 'Ingen omdøbning på serveren';
  @override
  String get syncCapNoMoveDetail =>
      'En omdøbning bliver til en sletning og en ny upload';
  @override
  String get syncCompatibleNote =>
      'I kompatibel tilstand virker synkroniseringen på samme '
      'måde, bare med lidt flere forespørgsler.';
  @override
  String get syncTestInvalidUrl => 'Ikke en gyldig adresse';
  @override
  String get syncTestInvalidUrlHint =>
      'Skriv en http://- eller https://-adresse uden bruger '
      'eller adgangskode i.';
  @override
  String get syncTestOffline => 'Serveren kan ikke nås';
  @override
  String get syncTestOfflineHint =>
      'Er VPN slået til? En 10.x- eller 192.168.x-adresse virker '
      'kun fra samme netværk.';
  @override
  String get syncTestAuth => 'Bruger eller adgangskode afvist';
  @override
  String get syncTestAuthHint => 'Tjek dem, og test igen.';
  @override
  String get syncTestNotFound => 'Mappen findes ikke';
  @override
  String get syncTestNotFoundHint =>
      'Opret den på serveren, eller ret adressen.';
  @override
  String get syncTestUnsupported => 'Ikke en WebDAV-mappe';
  @override
  String get syncTestUnsupportedHint => 'Serveren svarer, men ikke som WebDAV.';
  @override
  String get syncTestFailed => 'Testen virkede ikke';
  @override
  String get syncSaveFailed =>
      'Indstillingerne blev ikke gemt: adgangskoden kunne ikke gemmes her.';
  @override
  String get syncTestCertificate => 'Certifikatet er ikke betroet';
  @override
  String get syncTestCertificateHint =>
      'Certifikatet kan ikke bekræftes. Stol kun på det, hvis dets '
      'fingeraftryk svarer til det, serveren viser.';
  @override
  String get syncCertTrustTitle => 'Stol på dette certifikat?';
  @override
  String syncCertTrustBody(String host, String fingerprint) =>
      'Certifikatet til $host kan ikke '
      'bekræftes.\n\nSHA-256-fingeraftryk:\n$fingerprint\n\nStol kun på '
      'det, hvis det er det certifikat, du forventer. Niman accepterer '
      'kun dette ene certifikat til denne destination og ingen andre.';
  @override
  String get syncCertTrustAction => 'Stol på dette certifikat';
  @override
  String get syncCertTrustedTitle => 'Certifikatet er betroet';
  @override
  String syncCertTrustedSubtitle(String fingerprint) => 'SHA-256 $fingerprint';
  @override
  String get syncCertForgetTitle => 'Glem dette certifikat?';
  @override
  String get syncCertForgetBody =>
      'Denne destination prøves igen mod enhedens certifikatlager, og et '
      'selvsigneret certifikat skal bekræftes endnu en gang. Intet andet '
      'ændres.';
  @override
  String get syncCertForgetAction => 'Glem';
  @override
  String get syncNowAction => 'Synkronisér nu';
  @override
  String get syncSectionServer => 'Server';
  @override
  String get syncServerRow => 'Adresse, bruger og adgangskode';
  @override
  String get syncRetestTitle => 'Test serveren igen';
  @override
  String syncProbedAgo(String when) => 'Seneste test: $when';
  @override
  String get syncDisconnectTitle => 'Afbryd dette bibliotek';
  @override
  String get syncDisconnectSubtitle => 'Filerne bliver her og på serveren';
  @override
  String get syncDisconnectConfirmTitle => 'Afbryd synkronisering?';
  @override
  String get syncDisconnectConfirmBody =>
      'Dette bibliotek holder op med at synkronisere på denne '
      'enhed. Ingen filer slettes, hverken her eller på '
      'serveren. Hvis du forbinder det igen, starter den første '
      'synkronisering forfra.';
  @override
  String get syncDisconnectConfirm => 'Afbryd';
  @override
  String get syncFirstTitle => 'Første synkronisering';
  @override
  String get syncFirstIntro =>
      'Jeg har sammenlignet biblioteket med mappen på serveren:';
  @override
  String get syncFirstUpload => 'Skal uploades';
  @override
  String get syncFirstDownload => 'Skal downloades';
  @override
  String get syncFirstBoth => 'På begge sider';
  @override
  String get syncFirstBothHint =>
      'Ens: ingen overførsel. Forskellige: skal løses';
  @override
  String get syncFirstNoDelete =>
      'Den første synkronisering sletter intet, hverken her '
      'eller på serveren.';
  @override
  String get syncStartAction => 'Start';
  @override
  String syncMassTrashTitle(int count) => 'Flyt $count filer til affald?';
  @override
  String syncMassTrashBody(int count, int total) =>
      '$count af de $total synkroniserede filer mangler på '
      'serveren. Det skyldes som regel en forkert adresse, en '
      'NAS-disk, der ikke er monteret, eller en mappe, der er '
      'tømt ved en fejl.';
  @override
  String get syncMassTrashHint =>
      'Hvis du virkelig har slettet dem på en anden enhed, så '
      'bekræft: her havner de i affald.';
  @override
  String get syncMassTrashConfirm => 'Flyt til affald';
  @override
  String syncMassDeleteTitle(int count) => 'Slet $count filer fra serveren?';
  @override
  String syncMassDeleteBody(int count, int total) =>
      '$count af de $total synkroniserede filer mangler her. '
      'Hvis du ikke har slettet dem, så annuller og tjek '
      'biblioteksmappen.';
  @override
  String get syncMassDeleteConfirm => 'Slet fra serveren';
  @override
  String get syncStageConnecting => 'Forbinder til serveren…';
  @override
  String get syncStageComparing => 'Sammenligner med serveren…';
  @override
  String syncStageApplying(int done, int total) =>
      'Synkroniserer · $done af $total';
  @override
  String get syncStatusWarnings => 'Synkroniseret med advarsler';
  @override
  String syncConflictsHeader(int count) => 'Ændret her og på serveren · $count';
  @override
  String get syncConflictHint => 'Ingen af versionerne blev rørt';
  @override
  String get syncResolveAction => 'Løs';
  @override
  String syncFailuresHeader(int count) => 'Ikke synkroniseret · $count';
  @override
  String get syncFailuresHint => 'Forsøges igen ved næste synkronisering';
  @override
  String get syncAbortAuth => 'Serveren afviste adgangskoden';
  @override
  String get syncAbortMissingPassword => 'Ingen gemt adgangskode';
  @override
  String get syncAbortOffline => 'Serveren kan ikke nås';
  @override
  String get syncAbortRemoteMissing => 'Mappen på serveren er væk';
  @override
  String get syncAbortUnsupported => 'Serveren virker ikke længere som WebDAV';
  @override
  String get syncAbortFailed => 'Synkroniseringen virkede ikke';
  @override
  String get syncAbortNotConfirmed => 'Synkronisering annulleret';
  @override
  String get syncAbortNothingTouched =>
      'Ingen filer blev rørt. Dine ændringer bliver her til '
      'næste vellykkede synkronisering.';
  @override
  String syncLastSuccess(String when) =>
      'Seneste vellykkede synkronisering: $when';
  @override
  String get syncNoSuccessYet => 'Ingen vellykket synkronisering endnu';
  @override
  String get syncUpdatePasswordAction => 'Opdater adgangskode';
  @override
  String get syncRetryAction => 'Prøv igen';
  @override
  String get syncOpenSettingsAction => 'Indstillinger';
  @override
  String syncTrashedSnack(int count) => count == 1
      ? 'Synkroniseret · 1 fil slettet et andet sted ligger i '
            'affald'
      : 'Synkroniseret · $count filer slettet et andet sted ligger '
            'i affald';
  @override
  String syncConflictsSnack(int count) => count == 1
      ? 'Synkroniseret · 1 konflikt at løse'
      : 'Synkroniseret · $count konflikter at løse';
  @override
  String get syncShowAction => 'Vis';
  @override
  String get syncConflictTitle => 'Løs konflikt';
  @override
  String get syncConflictBinary =>
      'Ikke en tekstfil: vælg, hvilken kopi du vil beholde.';
  @override
  String get syncConflictKeepNote =>
      'Den kopi, du ikke beholder, bliver i notens historik.';
  @override
  String get syncKeepLocal => 'Behold denne enheds';
  @override
  String get syncKeepRemote => 'Behold serverens';
  @override
  String get syncConflictLoadFailed => 'Kunne ikke læse begge versioner';
  @override
  String get syncResolveFailed => 'Kunne ikke løse konflikten';
  @override
  String get syncResolved => 'Konflikt løst';
  @override
  String get syncConflictMoved =>
      'En af versionerne er ændret i mellemtiden: konflikten er læst igen, '
      'vælg igen.';
  @override
  String get syncSectionWhen => 'Hvornår der synkroniseres';
  @override
  String get syncAutoTitle => 'Automatisk';
  @override
  String get syncAutoSubtitle =>
      'Efter ændringer, ved åbning og med faste mellemrum';
  @override
  String get syncIntervalTitle => 'Interval for servertjek';
  @override
  String get syncIntervalSubtitle => 'Kun mens appen er åben';
  @override
  String get syncIntervalDialogBody =>
      'For at se ændringer fra andre enheder, mens appen er åben. Med '
      '»Aldrig« kun efter ændringer og ved åbning.';
  @override
  String syncIntervalMinutes(int count) =>
      count == 1 ? '1 minut' : '$count minutter';
  @override
  String get syncIntervalNever => 'Aldrig';
  @override
  String get syncWifiOnlyTitle => 'Kun Wi-Fi';
  @override
  String get syncWifiOnlySubtitle =>
      'På mobildata synkroniseres der kun manuelt';
  @override
  String syncPendingChanges(int count) =>
      count == 1 ? '1 ændring venter' : '$count ændringer venter';
  @override
  String syncRetryIn(String wait) => 'nyt forsøg om $wait';
  @override
  String syncWaitSeconds(int seconds) => '$seconds s';
  @override
  String syncWaitMinutes(int minutes) => '$minutes min';
  @override
  String get syncWaitingForWifi => 'Venter på Wi-Fi';
  @override
  String get syncWaitingForNetwork => 'Venter på forbindelse';
  @override
  String get syncMobileDataHint => '»Synkronisér nu« bruger stadig mobildata.';
  @override
  String get syncQueueKeptHint =>
      'Ændringerne bliver her, også hvis du lukker appen, og sendes af sig '
      'selv, når serveren svarer.';
  @override
  String get syncAutoPaused => 'Automatisk synkronisering sat på pause';
  @override
  String get syncPausedAuthHint =>
      'Den genoptages, når du opdaterer adgangskoden eller synkroniserer '
      'manuelt.';
  @override
  String get syncPausedServerHint =>
      'Den genoptages, når du retter adressen eller synkroniserer manuelt.';
  @override
  String get syncPausedConfirmHint =>
      '»Synkronisér nu« viser, hvad der ville blive fjernet, og spørger '
      'først.';
  @override
  String get syncNeedsConfirmation => 'Venter på din bekræftelse';
  @override
  String get syncMergeIntro =>
      'Ændringer, der ikke overlapper, er allerede flettet; vælg, hvad du vil '
      'beholde, hvor de overlapper.';
  @override
  String get syncMergeClean =>
      'De to versioner flettes af sig selv: intet overlapper.';
  @override
  String get syncMergeNoBase =>
      'Der er ingen fælles version at flette ud fra: hvor de to kopier er '
      'forskellige, vælger du.';
  @override
  String syncMergeOverlap(int index, int total) => 'Overlap $index af $total';
  @override
  String get syncMergeFromLocal => 'Fra denne enhed';
  @override
  String get syncMergeFromRemote => 'Fra serveren';
  @override
  String get syncMergeRemovedLines => 'Linjer fjernet';
  @override
  String get syncMergeAbsentLines => 'Ikke i denne kopi';
  @override
  String get syncMergeKeepLocal => 'Mine';
  @override
  String get syncMergeKeepRemote => 'Serverens';
  @override
  String get syncMergeKeepBoth => 'Begge';
  @override
  String get syncMergeSave => 'Gem fletningen';
  @override
  String get syncMergeKeepWhole => 'Eller behold én hel kopi';

  // The welcome deck and the guided tour (#308).

  @override
  String get welcomeSkip => 'Spring over';
  @override
  String get welcomeNext => 'Næste';
  @override
  String get welcomeBack => 'Tilbage';
  @override
  String get welcomeStart => 'Begynd at skrive';
  @override
  String get welcomeClose => 'Luk';
  @override
  String get welcomeNotesTitle => 'Dine noter er filer';
  @override
  String get welcomeNotesBody =>
      'En note er en .md-fil i mapper, du vælger. Ingen konto og intet '
      'eget format: De er dine også uden Niman og synkroniseres med din '
      'egen server.';
  @override
  String get welcomeModesTitle => 'Skriv, som du vil';
  @override
  String get welcomeModesBody =>
      'Se noten formateret, mens du skriver, eller skriv dens Markdown. '
      'Med [[ linker du til en anden note; formler og diagrammer tegner '
      'sig selv.';
  @override
  String get welcomeKindsTitle => 'En note kan være mere';
  @override
  String get welcomeKindsBody =>
      'En indkøbsliste, en tavle, en bunke flashcards, en præsentation. '
      'Kun visningen ændrer sig: Filen er stadig en note.';
  @override
  String get welcomeWorkTitle => 'Tag fat på noget stort';
  @override
  String get welcomeWorkBody =>
      'Et projekt holder sammen på en roman, et kursus, et speciale '
      'eller et stykke software. På et whiteboard lægger du noter og '
      'billeder ud og forbinder dem med pile.';
  @override
  String get welcomeReadTitle => 'Læs og studér';
  @override
  String get welcomeReadBody =>
      "PDF'er, bøger og tegneserier åbner, hvor du slap. Det, du "
      'fremhæver, havner i en note og kan blive til flashcards.';
  @override
  String get welcomeDaysTitle => 'Hold styr på dine dage';
  @override
  String get welcomeDaysBody =>
      'Opgaver med frister og påmindelser, en note om dagen i dagbogen, '
      'begivenheder i kalenderen. Hjem samler det, du skal bruge i dag.';
  @override
  String get welcomeQuestionTitle => 'Har du skrevet Markdown før?';
  @override
  String get welcomeQuestionNote =>
      'Det bestemmer kun, hvordan appen starter. Du kan tænde eller '
      'slukke enhver editor i Indstillinger → Editor når som helst.';
  @override
  String get welcomeAnswerNone => 'Aldrig';
  @override
  String get welcomeAnswerNoneHint =>
      'Live-editoren, og Markdown-kilden tilbydes ikke, før du '
      'tænder den.';
  @override
  String get welcomeAnswerSome => 'Lidt';
  @override
  String get welcomeAnswerSomeHint =>
      'Live-editoren åbner noter; Markdown-kilden er en kontakt '
      'væk.';
  @override
  String get welcomeAnswerFluent => 'Hele tiden';
  @override
  String get welcomeAnswerFluentHint => 'Markdown-kilden, som appen kommer.';
  @override
  String get welcomeTourOffer => 'Vis mig rundt i appen';
  @override
  String get welcomeTourOfferNote =>
      'Rundturen starter, når dit første bibliotek er åbent, og '
      'peger på de rigtige kontroller.';
  @override
  String get welcomeDeckCommand => 'Hvad Niman kan';
  @override
  String get welcomeTourCommand => 'Tag rundturen';
  @override
  String get tourDone => 'Færdig';
  @override
  String get tourOfferTitle => 'Skal jeg vise dig rundt?';
  @override
  String get tourOfferBody =>
      'Et par trin gennem appen, der peger på de rigtige '
      'kontroller. Du kan stoppe ved et hvilket som helst trin og '
      'fortsætte senere fra kommandopaletten.';
  @override
  String get tourOfferYes => 'Vis mig';
  @override
  String get tourOfferNo => 'Ikke nu';
  @override
  String get tourTreeTitle => 'Dit bibliotek';
  @override
  String get tourTreeBody =>
      'Det er den mappe, du valgte, mappe for mappe. Alt, du gør '
      'ved en fil uden for Niman, dukker op her, i det øjeblik den '
      'lander.';
  @override
  String get tourCreateTitle => 'Lav en note';
  @override
  String get tourCreateBody =>
      'Noter, lister, stemmenoter, skabeloner, mapper og kviknoten '
      'starter alle her.';
  @override
  String get tourNoteTitle => 'En note ad gangen';
  @override
  String get tourNoteBody =>
      'Noten på skærmen; dem, du åbnede, bliver i faner ovenover, '
      'og et andet panel kan åbne ved siden af i et bredt vindue.';
  @override
  String get tourModesTitle => 'Tre måder at skrive';
  @override
  String get tourModesBody =>
      'Skriv Markdown-kilden, skriv den, som den læses, eller læs '
      'den — denne kontakt er per note, og biblioteksindstillingen '
      'bestemmer, hvad der åbnes.';
  @override
  String get tourToolbarTitle => 'Værktøjslinjen';
  @override
  String get tourToolbarBody =>
      'Formatering på den linje, du er i, og de samme handlinger '
      'ved højreklik. Hver konstruktion, Niman læser, står i '
      'snydearket.';
  @override
  String get tourCheatsheetTitle => 'Hver konstruktion, skrevet ved siden af';
  @override
  String get tourCheatsheetBody =>
      'Dette er snydearket. Hvert eksempel kan kopieres, og Indsæt '
      'lægger det i noten, du har åben.';
  @override
  String get tourCheatsheetOpen => 'Åbn det';
  @override
  String get tourDockTitle => 'Disposition, tags, historik';
  @override
  String get tourDockBody =>
      'Notens disposition, dens tags og dens tidligere versioner, '
      'ved siden af. På en telefon åbner notemenuen de samme tre.';
  @override
  String get tourLibraryTitle => 'Biblioteksmenuen';
  @override
  String get tourLibraryBody =>
      'Dit bibliotek står med sit navn øverst i bjælken. Dets menu åbner '
      'et andet bibliotek, viser synkroniseringen, importerer en mappe og '
      'lukker dette.';
  @override
  String get tourPlacesBody =>
      'Hjem, Noter, At gøre, Dagbog, Bøger, Studér, Projekter og '
      'Statistik, hver med sit navn. Et højreklik på et sted åbner dets '
      'menu: åbn det ved siden af dine noter, eller skjul det fra '
      'bjælken.';
  @override
  String get tourBarBody =>
      'De fire steder du bruger mest; Indstillinger → Navigation vælger '
      'dem. De andre ligger under Mere.';
  @override
  String get tourColumnTitle => 'En kolonne for hvert sted';
  @override
  String get tourColumnBody =>
      'Ved siden af noterne har hvert sted sin egen kolonne: træet i '
      'Noter, visningerne i At gøre, måneden i Dagbog, hylderne i Bøger, '
      'bunkerne i Studér. Et tryk på det sted, du er på, viser eller '
      'skjuler den.';
  @override
  String get tourSearchBody =>
      'Noter, opgaver, kommandoer og indstillinger i én søgning: skriv '
      'for at springe til en af dem eller køre den.';
  @override
  String get tourCreatePhoneBody =>
      'Plusset åbner arket Ny: en note, en opgave, en begivenhed, dagens '
      'dagbogsindlæg og resten. Holdt nede laver det det, stedet er til.';
  @override
  String get tourMoreBody =>
      'De steder bjælken lader ude, så biblioteket — skift, '
      'synkronisering, import, affald — og Indstillinger.';
  @override
  String get tourNotePhoneBody =>
      'Noten på skærmen. De noter, du har åbnet, bliver åbne: tallet i '
      'dens bjælke åbner listen.';
  @override
  String welcomePageOf(int page, int of) => '$page af $of';

  // Cascading a checklist tick (#326).

  @override
  String get cascadeChecklistTitle => 'Sæt flueben i indlejrede felter';
  @override
  String get cascadeChecklistSubtitle =>
      'Et flueben i et felt sætter også dem, der er indlejret '
      'under. At fjerne det lader dem være.';
  @override
  String get linkPreviewTitle => 'Vis forhåndsvisning af links';
  @override
  String get linkPreviewSubtitle =>
      'Hold musen over et link i læsevisningen, eller hold Ctrl (⌘ på Mac) '
      'nede over et i editoren, for at se noten, det peger på, i et lille '
      'kort. På en berøringsskærm: tryk og hold på et link i læsevisningen.';
  @override
  String get linkPreviewOpen => 'Åbn';

  // Rebuilding the index file (#368).

  @override
  String get rebuildIndexTitle => 'Genopbyg indeks';

  // What the template checker says in the editor (T-TPL-09).

  @override
  String templateHintDidYouMean(String fix) => 'Mente du $fix?';
  @override
  String get templateHintNoFix =>
      'Ingen rettelse foreslået — teksten står som skrevet.';
  @override
  String get templateHintFixAction => 'Ret';
  @override
  String get templateHintDismissAction => 'Afvis';
  @override
  String templateProblems(int count) => count == 1
      ? '1 problem i denne skabelon'
      : '$count problemer i denne skabelon';
  // The wikilink panel (#475) and the two book forms it offers after `#`.

  @override
  String wikilinkHeadingsIn(String named) => 'Overskrifter i $named';
  @override
  String wikilinkBlocksIn(String named) => 'Blokke i $named';
  @override
  String get wikilinkHeadingsEverywhere => 'Overskrifter i hele biblioteket';
  @override
  String get wikilinkBlocksEverywhere => 'Blokke i hele biblioteket';
  @override
  String wikilinkPlacesIn(String named) => 'Steder i $named';
  @override
  String get wikilinkThisNote => 'denne note';
  @override
  String wikilinkNoMatchHeading(String query) =>
      'Ingen overskrift matcher “$query”.';
  @override
  String wikilinkNoMatchBlock(String query) => 'Ingen blok matcher “$query”.';
  @override
  String wikilinkNoMatchNote(String query) => 'Ingen noter matcher “$query”.';
  @override
  String wikilinkNoMatchFile(String query) => 'Ingen fil matcher “$query”.';
  @override
  String get wikilinkNoHeading =>
      'denne note har ingen overskrift med det navn';
  @override
  String get wikilinkNoBlock => 'denne note har ingen blok med det id';
  @override
  String get wikilinkNoHeadingAnywhere =>
      'ingen note i biblioteket har en sådan overskrift';
  @override
  String get wikilinkNoBlockAnywhere =>
      'ingen note i biblioteket har en blok med det id';
  @override
  String get wikilinkNoNote => 'intet i biblioteket har det navn eller alias';
  @override
  String wikilinkAlias(String alias) => 'alias $alias';
  @override
  String get wikilinkBookNote =>
      'En side vælges, den navngives ikke fra en liste: skriv dens nummer.';
  @override
  String get wikilinkFooterMove => 'flyt';
  @override
  String get wikilinkFooterOr => 'eller';
  @override
  String get wikilinkFooterInsert => 'indsæt';
  @override
  String get wikilinkFooterClose => 'luk';
  @override
  String get suggesterPageHint => 'skriv et tal';
  @override
  String get suggesterChapterHint => 'navngiv en fil i bogen';

  // What the template checker found, as the hint writes it (T-TPL-09).

  @override
  String get templateProblemUnclosedBraces =>
      'åbnede krøllparenteser uden slutning: intet lukker denne pladsholder';
  @override
  String get templateProblemEmptyPlaceholder =>
      'tom pladsholder: intet navn mellem krøllparenteserne';
  @override
  String templateProblemUnknownPlaceholder(String name) =>
      'ukendt pladsholder “$name”';
  @override
  String templateProblemAskNoLabel(String name) =>
      '“$name” har ingen etiket: den spørger om intet, og pladsholderen står '
      'tilbage';
  @override
  String templateProblemCounterNoName(String name) =>
      '“$name” har intet navn: den tæller intet, og pladsholderen står tilbage';
  @override
  String templateProblemCursorFilters(String name) =>
      '“$name” tager ingen filtre: markøren placeres ikke, og pladsholderen '
      'står tilbage';
  @override
  String get templateProblemUnclosedQuote =>
      'uafsluttet citationstegn i datoformatet: alt efter læses som almindelig '
      'tekst';
  @override
  String templateProblemUnknownDateToken(String token) =>
      'ukendt datotoken “$token”';
  @override
  String get templateProblemEmptyFilter => 'tomt filter: intet navn efter “|”';
  @override
  String templateProblemDateMove(String filter, String formats) =>
      '“$filter” flytter en dato: kun $formats tager en forskydning, og kun '
      'før '
      'ethvert andet filter';
  @override
  String templateProblemNotADateMove(String filter) =>
      '“$filter” er ikke en datoforskydning: en forskydning er et antal og en '
      'enhed, som “+7d” eller “-1w”';
  @override
  String templateProblemSnapUnit(String filter, String units, String unit) =>
      '“$filter” sætter til $units, ikke “$unit”';
  @override
  String templateProblemPadWidth(String filter, String argument) =>
      '“$filter” skal have et tal til bredden, og “$argument” er ikke et';
  @override
  String templateProblemUnknownFilter(String name) => 'ukendt filter “$name”';
  @override
  String get diagramTitle => 'Diagram';

  @override
  String get fullScreen => 'Fuld skærm';
  @override
  String get commandInsertDiagram => 'Indsæt diagram…';

  @override
  String get toolbarDiagram => 'Diagram';

  @override
  String diagramAllKinds(int count) => 'Alle $count typer';

  @override
  String get diagramCommonKinds => 'Almindelige typer';

  @override
  String diagramOpensBuilder(String kind) => '$kind, åbner byggeren';

  @override
  String diagramInsertsStarter(String kind) => '$kind, indsætter en skabelon';

  @override
  String get diagramKindFlowchart => 'Rutediagram';

  @override
  String get diagramHintFlowchart => 'Trin og valg';

  @override
  String get diagramKindSequence => 'Sekvens';

  @override
  String get diagramHintSequence => 'Beskeder efter tur';

  @override
  String get diagramKindPie => 'Cirkel';

  @override
  String get diagramHintPie => 'Andele af en helhed';

  @override
  String get diagramKindGantt => 'Gantt';

  @override
  String get diagramHintGantt => 'Opgaver på datoer';

  @override
  String get diagramKindMindMap => 'Mindmap';

  @override
  String get diagramHintMindMap => 'Idéer omkring en rod';

  @override
  String get diagramKindTimeline => 'Tidslinje';

  @override
  String get diagramHintTimeline => 'Hændelser i rækkefølge';

  @override
  String get diagramKindClass => 'Klasse';

  @override
  String get diagramHintClass => 'Typer og relationer';

  @override
  String get diagramKindState => 'Tilstand';

  @override
  String get diagramHintState => 'Tilstande og skift';

  @override
  String get diagramKindEr => 'Entitet-relation';

  @override
  String get diagramHintEr => 'Entiteter og relationer';

  @override
  String get diagramKindC4 => 'C4';

  @override
  String get diagramHintC4 => 'Personer og systemer';

  @override
  String get diagramKindRequirement => 'Krav';

  @override
  String get diagramHintRequirement => 'Behov og opfyldelse';

  @override
  String get diagramKindJourney => 'Brugerrejse';

  @override
  String get diagramHintJourney => 'Hvordan en opgave gik';

  @override
  String get diagramKindGitGraph => 'Git-graf';

  @override
  String get diagramHintGitGraph => 'Grene og commits';

  @override
  String get diagramKindKanban => 'Kanban';

  @override
  String get diagramHintKanban => 'Kort i kolonner';

  @override
  String get diagramKindQuadrant => 'Kvadrant';

  @override
  String get diagramHintQuadrant => 'Punkter på to akser';

  @override
  String get diagramKindXyChart => 'XY-diagram';

  @override
  String get diagramHintXyChart => 'Søjler og linjer';

  @override
  String get diagramKindSankey => 'Sankey';

  @override
  String get diagramHintSankey => 'Strømme mellem noder';

  @override
  String get diagramKindBlock => 'Blok';

  @override
  String get diagramHintBlock => 'Blokke i et gitter';

  @override
  String get diagramKindPacket => 'Pakke';

  @override
  String get diagramHintPacket => 'Felter efter bits';

  @override
  String get diagramKindRadar => 'Radar';

  @override
  String get diagramHintRadar => 'Kurver over akser';

  @override
  String get diagramKindTreemap => 'Treemap';

  @override
  String get diagramHintTreemap => 'Et træ som arealer';

  @override
  String get diagramKindArchitecture => 'Arkitektur';

  @override
  String get diagramHintArchitecture => 'Tjenester og forbindelser';

  @override
  String get commandExpandSelection => 'Udvid markering';

  @override
  String get commandShrinkSelection => 'Formindsk markering';

  @override
  String get commandGoToHeading => 'Gå til overskrift';

  @override
  String get commandGoToLine => 'Gå til linje';

  @override
  String get commandNextHeading => 'Næste overskrift';

  @override
  String get commandPreviousHeading => 'Forrige overskrift';

  @override
  String get commandToggleFold => 'Fold sammen eller ud';

  @override
  String get commandFoldAll => 'Fold alle sammen';

  @override
  String get commandUnfoldAll => 'Fold alle ud';

  @override
  String goToLineHint(int line, int lines) =>
      'Linje $line af $lines. Skriv et linjenummer eller linje:kolonne.';

  @override
  String get commandInsertTemplate => 'Indsæt skabelon';
  @override
  String get commandInsertColumns => 'Indsæt kolonner';

  @override
  String get commandInsertEisenhower => 'Indsæt Eisenhower-matrix';

  @override
  String get eisenhowerMatrix => 'Eisenhower-matrix';

  @override
  String get commandInsertMindMap => 'Indsæt mindmap';

  @override
  String get commandConvertListToMindMap => 'Konverter liste til mindmap';
  @override
  String get commandMoveLineUp => 'Flyt linje op';
  @override
  String get commandMoveLineDown => 'Flyt linje ned';
  @override
  String get commandDuplicateLineUp => 'Duplikér linje opad';
  @override
  String get commandDuplicateLineDown => 'Duplikér linje nedad';
  @override
  String get commandDeleteLine => 'Slet linje';
  @override
  String get commandInsertLineBelow => 'Indsæt linje nedenunder';
  @override
  String get commandInsertLineAbove => 'Indsæt linje ovenover';
  @override
  String get commandSelectLine => 'Markér linje';

  @override
  String get commandFormatTable => 'Formatér tabel';
  @override
  String get commandGoToMatchingBracket => 'Gå til tilsvarende parentes';
  @override
  String get commandToggleComment => 'Skift kommentar';
  @override
  String get commandJoinLines => 'Saml linjer';
  @override
  String get commandUpperCase => 'Konvertér til store bogstaver';
  @override
  String get commandLowerCase => 'Konvertér til små bogstaver';
  @override
  String get commandTitleCase => 'Konvertér til titelformat';
  @override
  String get commandSortLinesAscending => 'Sortér linjer stigende';
  @override
  String get commandSortLinesDescending => 'Sortér linjer faldende';
  @override
  String get toolMindMapSubtitle =>
      'Erstatter listen ved markøren med et mindmap';

  @override
  String get toolMindMapNeedsList => 'Markøren er ikke i en liste';

  @override
  String get toolEisenhowerSubtitle =>
      'Et gitter af hastende og vigtige opgaver';

  @override
  String get eisenhowerUrgent => 'Haster';

  @override
  String get eisenhowerNotUrgent => 'Haster ikke';

  @override
  String get eisenhowerImportant => 'Vigtig';

  @override
  String get eisenhowerNotImportant => 'Ikke vigtig';

  @override
  String get toolNeedsEditor => 'Noten er ikke åben i editoren';

  @override
  String ocrEngineName(String version) => 'Tesseract $version';

  @override
  String get settingsSectionTextRecognition => 'Tekstgenkendelse';

  @override
  String get ocrIntro =>
      'Læser teksten i scannede PDF’er og billeder ind i en note '
      'ved siden af dem. Alt kører på denne enhed: motoren og hvert '
      'sprog downloades én gang, første gang de skal bruges.';

  @override
  String get ocrEngineTitle => 'Motor';

  @override
  String get ocrEngineSystem => 'Systembibliotek';

  @override
  String get ocrEngineBundled => 'Indbygget i appen';

  @override
  String get ocrEngineUnavailable => 'Ingen motor til denne enhed';

  @override
  String get ocrEngineDeleteTitle => 'Slet motoren?';

  @override
  String get ocrQualityTitle => 'Kvalitet';

  @override
  String get ocrQualityFast => 'Hurtig';

  @override
  String get ocrQualityBest => 'Bedst';

  @override
  String get ocrQualityHint =>
      'Hurtig: 1–4 MB pr. sprog, kvik på alle enheder. Bedst: 10–15 '
      'MB pr. sprog, bedre til svære scanninger, to til tre gange '
      'langsommere. Hver kvalitet har sine egne sprog.';

  @override
  String get ocrLanguageTitle => 'Standardsprog';

  @override
  String get ocrAlsoTitle => 'Andet sprog';

  @override
  String get ocrAlsoSubtitle => 'Til sider, der blander to sprog';

  @override
  String get ocrAlsoNone => 'Intet';

  @override
  String ocrOnDevice(String size) => 'På denne enhed · $size';

  @override
  String get ocrOtherLanguages => 'Andre sprog';

  @override
  String ocrSearchLanguages(int count) => 'Søg blandt $count sprog';

  @override
  String get ocrLanguageDefault => 'Standard';

  @override
  String ocrLanguageDeleteTitle(String language) => 'Slet $language?';

  @override
  String ocrDeleteBody(String size) =>
      'Det frigør $size. Filen downloades igen, når '
      'tekstgenkendelsen skal bruge den.';

  @override
  String get ocrRecognizeAction => 'Genkend tekst';

  @override
  String get ocrPagesTitle => 'Sider';

  @override
  String ocrPagesAll(int count) => 'Alle $count';

  @override
  String ocrPagesThis(int page) => 'Denne side ($page)';

  @override
  String get ocrPagesFrom => 'Fra';

  @override
  String get ocrPagesTo => 'til';

  @override
  String get ocrSavedAs => 'Gemmes som';

  @override
  String get ocrSavedAsHint =>
      'En note ved siden af filen, ét afsnit pr. side. Søgningen '
      'finder den som alle noter.';

  @override
  String get ocrPdfHasText =>
      'Denne PDF indeholder allerede tekst: den behøver måske ikke at '
      'blive genkendt.';

  @override
  String ocrNeedsDownload(String size) => 'Først en download på $size';

  @override
  String get ocrNeedsDownloadHint =>
      'Kun én gang: derefter virker det offline.';

  @override
  String get ocrDownloadAndRecognize => 'Download og genkend';

  @override
  String ocrRecognizing(int page, int total) => 'Genkender s. $page af $total';

  @override
  String get ocrPreparing => 'Downloader det, tekstgenkendelsen skal bruge…';

  @override
  String ocrRecognized(int words) => 'Tekst genkendt · $words ord';

  @override
  String get ocrOpenText => 'Åbn teksten';

  @override
  String get ocrFailed => 'Tekstgenkendelsen mislykkedes';

  @override
  String get commandNeedOcrFile => 'Kræver en PDF eller et billede på skærmen';

  @override
  String get ocrTextTitle => 'Tekst';

  @override
  String get ocrScanTitle => 'Scanning';

  @override
  String get ocrOpenAsNote => 'Åbn som note';

  @override
  String get ocrShowText => 'Vis teksten';

  @override
  String get ocrHideText => 'Skjul teksten';

  @override
  String get ocrCopyText => 'Kopiér';
  @override
  String get ocrAreaTitle => 'Genkendt tekst';
  @override
  String get ocrAreaAction => 'Tekst fra et område';
  @override
  String get ocrAreaNothing => 'Ingen tekst fundet.';

  @override
  String ocrLostPlaces(int page, int lines) =>
      's. $page: $lines linjer har mistet deres plads på '
      'scanningen. Noter der gælder hele siden.';

  @override
  String ocrRecognizeAgain(int page) => 'Genkend s. $page igen';

  @override
  String get captureWebPage => 'Gem webside';

  @override
  String get capturePageField => 'Side';

  @override
  String get captureFromClipboard => 'Hentet fra udklipsholderen.';

  @override
  String get captureInvalidUrl =>
      'En webadresse begynder med http:// eller https://.';

  @override
  String get captureRead => 'Læs';

  @override
  String get captureDownloading => 'Henter…';

  @override
  String captureDownloaded(String size) => 'Hentet · $size';

  @override
  String captureFewWords(int words) => 'Kun $words ord fundet';

  @override
  String get captureRunningBrowser => 'Siden køres i en browser…';

  @override
  String get captureBrowserPrivacy =>
      'Browseren kører skjult med sin egen profil, som slettes bagefter: din '
      'browser og dens logins røres ikke.';

  @override
  String get captureReadInBrowser =>
      'Læst efter at siden blev kørt i en browser';

  @override
  String get captureNoArticle =>
      'Ingen artikel fundet: noten beholder titlen, beskrivelsen og linket.';

  @override
  String get captureTitleField => 'Titel';

  @override
  String get captureFolderField => 'Mappe';

  @override
  String get captureAddTag => 'Tilføj et tag';

  @override
  String get capturePreview => 'Forhåndsvisning';

  @override
  String captureWordsMinutes(int words, int minutes) =>
      '$words ord · $minutes min';

  @override
  String captureDownloadPictures(int count, String folder) =>
      'Hent de $count billeder til $folder/';

  @override
  String get captureRemoved => 'Fjernet';

  @override
  String captureRemovedCode(int scripts, int styles) =>
      '$scripts scripts og $styles stilarter';

  @override
  String get captureRemovedMenu => 'Navigationsmenuen';

  @override
  String get captureRemovedBanner => 'Et cookiebanner';

  @override
  String captureRemovedAround(int words) => 'Resten af siden · $words ord';

  @override
  String get captureSaveNote => 'Gem note';

  @override
  String get captureSaving => 'Gemmer…';

  @override
  String captureUnreadableNotice(String url) =>
      'Niman kunne ikke læse denne side: den viser kun sin tekst efter et '
      'login eller et script, der ikke kunne køres. [Åbn linket](<$url>) for '
      'at læse den.';

  @override
  String get captureFailScheme => 'Kun http- og https-sider kan gemmes.';

  @override
  String get captureFailRedirects => 'Siden omdirigerer for mange gange.';

  @override
  String get captureFailTimeout => 'Siden svarede ikke i tide.';

  @override
  String get captureFailTooLarge => 'Siden er større end 10 MB.';

  @override
  String get captureFailNotHtml =>
      'Det er ikke en webside: en fil, en PDF eller et billede.';

  @override
  String captureFailStatus(String code) =>
      'Webstedet svarede med en fejl ($code).';

  @override
  String get captureFailNetwork => 'Siden kunne ikke nås: tjek forbindelsen.';

  @override
  String get captureDropHint => 'Slip for at gemme denne side';

  @override
  String get captureDropDetail => 'Gem-vinduet åbner med den.';

  @override
  String get captureSaveToNiman => 'Gem i Niman';

  @override
  String get captureBackgroundHint =>
      'Du vender tilbage til browseren; en notifikation siger til, når noten '
      'er klar.';

  @override
  String get captureAppendToNote => 'Føj til note';

  @override
  String get captureAppend => 'Tilføj';

  @override
  String captureReadingHost(String host) => 'Læser $host…';

  @override
  String captureSavedTitle(String title) => 'Gemt: $title';

  @override
  String captureSavedBody(String folder, int words, int images) =>
      '$folder · $words ord · $images billeder';

  @override
  String get captureSavedUnreadable => 'Gemt uden artiklen';

  @override
  String captureUnreadableBody(String host) =>
      '$host kunne ikke læses: titel, beskrivelse og link er gemt';

  @override
  String captureQuoteAdded(String note) => 'Citat føjet til $note';

  @override
  String captureQuoteFrom(String title) => 'fra $title';

  @override
  String captureFailedTitle(String host) => '$host kunne ikke gemmes';

  @override
  String get captureShowFolder => 'Vis mappe';

  @override
  String get captureOpen => 'Åbn';

  @override
  String get captureQuote => 'Citat';

  @override
  String captureNewNoteIn(String folder) => 'Ny note i $folder';

  @override
  String captureDownloadPicturesTo(String folder) =>
      'Hent billederne til $folder/';

  @override
  String get highlightAction => 'Fremhæv';

  @override
  String get highlightMark => 'Fremhævning';
  @override
  String get gatherHighlightsAction => 'Saml markeringer';
  @override
  String get gatherHighlightsEmpty =>
      'Intet er markeret eller kommenteret endnu.';
  @override
  String get gatherHighlightsKeep => 'Behold i anmærkningsnoten';
  @override
  String get gatherHighlightsKept => 'Gemt i anmærkningsnoten.';
  @override
  String get gatherHighlightsHeading => 'Markeringer';

  @override
  String get highlightRemove => 'Fjern fremhævning';

  @override
  String get highlightFailed => 'Fremhævningen kunne ikke gemmes';

  @override
  String get highlightYellow => 'Gul';

  @override
  String get highlightGreen => 'Grøn';

  @override
  String get highlightBlue => 'Blå';

  @override
  String get highlightPink => 'Lyserød';

  @override
  String get selectionListen => 'Lyt';

  @override
  String get highlightInYellow => 'Fremhæv med gult';

  @override
  String get highlightInGreen => 'Fremhæv med grønt';

  @override
  String get highlightInBlue => 'Fremhæv med blåt';

  @override
  String get highlightInPink => 'Fremhæv med lyserødt';

  @override
  String get otherApps => 'Andre apps';

  @override
  String otherAppsCount(int count) => count == 1
      ? 'Oversættere, assistenter, søgning: 1 app'
      : 'Oversættere, assistenter, søgning: $count apps';

  @override
  String get otherAppsPinned => 'Fastgjorte';

  @override
  String get otherAppsAll => 'Alle';

  @override
  String get otherAppsPinHint =>
      'Nålen sætter en app på det første ark, over »Andre apps«.';

  @override
  String otherAppsFailed(String app) => '$app kunne ikke tage imod teksten';

  @override
  String get otherAppsBack => 'Tilbage til Mere';

  @override
  String get highlightCopy => 'Kopiér';

  @override
  String get pasteAsMarkdown => 'Indsæt som Markdown';

  @override
  String get pastedAsTable => 'Indsat som tabel';

  @override
  String get pastedAsLink => 'Indsat som link';

  @override
  String get pasteAsText => 'Indsæt som tekst';

  @override
  String attachFailed(String name) => 'Kunne ikke vedhæfte $name';

  @override
  String get pastedAsMarkdown => 'Indsat som Markdown';

  @override
  String pastedAsMarkdownWithLink(String host) =>
      'Indsat som Markdown · med link til $host';

  @override
  String get settingsAreaNavigation => 'Navigation';

  @override
  String get navigationIntro =>
      'Træk et sted derhen, hvor du vil have det; et skjult bliver i '
      'kommandopaletten. På en computer viser kolonnen til venstre alle '
      'undtagen de skjulte, i denne rækkefølge.';

  @override
  String get navigationScopeLibrary => 'Dette bibliotek';

  @override
  String get navigationScopeDevice => 'Kun på denne enhed';

  @override
  String get tabMore => 'Mere';
  @override
  String get navigationPhoneBar => 'Telefonens bjælke';
  @override
  String get navigationSectionBar => 'I bjælken';
  @override
  String get navigationSectionMore => 'Under Mere';
  @override
  String get navigationSectionHidden => 'Skjult';
  @override
  String get navigationNothingHidden => 'Intet er skjult';
  @override
  String get navigationMoveToBar => 'Flyt til bjælken';
  @override
  String get navigationMoveUnderMore => 'Flyt under Mere';
  @override
  String get navigationBarFull =>
      'Bjælken har plads til fire steder: tag først et ud';
  @override
  String get navigationLastInBar => 'Ét sted bliver altid i bjælken';
  @override
  String navigationNotInBar(String place) => '$place kan ikke stå i bjælken';
  @override
  String backToPlace(String place) => 'tilbage til $place';
  @override
  String get morePlaces => 'Steder';
  @override
  String get moreImportConvert => 'Importér og konvertér';
  @override
  String moreSyncConflicts(int count) =>
      count == 1 ? '1 konflikt' : '$count konflikter';
  @override
  String get navigationAlwaysShown => 'Altid vist';
  @override
  String get featuresTitle => 'Funktioner';
  @override
  String get featureOffInFeatures => 'Slået fra i Funktioner';
  @override
  String get featureOffInLibrary => 'Slået fra i dette bibliotek';
  @override
  String featureOffInLibraryNamed(String feature) =>
      '$feature er slået fra i dette bibliotek';
  @override
  String get featureNameSearch => 'Søgning';
  @override
  String get featureNameQuickNote => 'Kviknote';
  @override
  String get featureNameTemplates => 'Skabeloner';
  @override
  String get featureNameCapture => 'Gem websider';
  @override
  String get featureNameTodo => 'At gøre og påmindelser';
  @override
  String get featureNameJournal => 'Dagbog';
  @override
  String get featureNameCalendar => 'Kalender';
  @override
  String get featureNameLists => 'Lister';
  @override
  String get featureNameShopping => 'Indkøbslister';
  @override
  String get featureNameAudio => 'Stemmenoter';
  @override
  String get featureNameTranscription => 'Transskription';
  @override
  String get featureNameSlides => 'Præsentationer';
  @override
  String get featureNameFlashcards => 'Flashcards og studie';
  @override
  String get featureNameReaders => 'PDF-, EPUB- og tegneserielæsere';
  @override
  String get featureNameAnnotations => 'Annotationer';
  @override
  String get featureNameOcr => 'Tekstgenkendelse';
  @override
  String get featureNameHome => 'Hjem';
  @override
  String get featureNameWidgets => 'Startskærmswidgets';
  @override
  String get featuresDescription =>
      'Hvad dette bibliotek bruger. At slå noget fra sletter intet i dine '
      'filer.';
  @override
  String get featuresPresetLabel => 'Forvalg';
  @override
  String get featurePresetEverything => 'Alt';
  @override
  String get featurePresetWriting => 'Skrivning';
  @override
  String get featurePresetNotesOnly => 'Kun noter';
  @override
  String get featurePresetTasks => 'Opgaver og dagbog';
  @override
  String get featurePresetCustom => 'Tilpasset';
  @override
  String get featurePresetEverythingHint => 'hele appen';
  @override
  String get featurePresetWritingHint => 'noter, søgning, skabeloner, læsere';
  @override
  String get featurePresetNotesOnlyHint => 'noter, søgning, links';
  @override
  String get featurePresetTasksHint => 'at gøre, dagbog, kalender, Hjem';
  @override
  String get featuresSectionFinding => 'Find og skriv';
  @override
  String get featuresSectionPlanning => 'Planlægning';
  @override
  String get featuresSectionKinds => 'Notetyper';
  @override
  String get featuresSectionReading => 'Læsning';
  @override
  String get featuresSectionAround => 'Rundt om appen';
  @override
  String featureNeeds(String feature) => 'Kræver $feature';
  @override
  String get featureAboutSearch => 'Finder ord i alle dine noter';
  @override
  String get featureAboutQuickNote => 'Én note, der altid er ved hånden';
  @override
  String get featureAboutTemplates =>
      'Nye noter, der allerede er udfyldt fra start';
  @override
  String get featureAboutCapture => 'Gemmer websider og citater som noter';
  @override
  String get featureAboutTodo =>
      'Ting, du skal gøre, i todo.txt med påmindelser';
  @override
  String get featureAboutJournal => 'Én note om dagen';
  @override
  String get featureAboutCalendar =>
      'Begivenheder i calendar.txt med påmindelser';
  @override
  String get featureAboutLists => 'Noter med punkter, du kan krydse af';
  @override
  String get featureAboutShopping => 'Hvad du skal købe, og hvor meget';
  @override
  String get featureAboutAudio => 'Lydoptagelser gemt i en note';
  @override
  String get featureAboutTranscription => 'Laver stemmeoptagelser om til tekst';
  @override
  String get featureAboutSlides => 'Noter vist som en præsentation';
  @override
  String get featureAboutFlashcards =>
      'Kort med spørgsmål og svar til at lære udenad';
  @override
  String get featureAboutKanban =>
      'Kort, der flytter fra kolonne til kolonne, efterhånden som arbejdet '
      'skrider frem';
  @override
  String get featureAboutReaders =>
      'Åbner PDF’er, bøger og tegneserier i Niman';
  @override
  String get featureAboutAnnotations =>
      'Fremhævninger og kommentarer til det, du læser';
  @override
  String get featureAboutCatalogs =>
      'Finder og henter bøger fra onlinekataloger';
  @override
  String get featureAboutOcr => 'Læser teksten i billeder og scanninger';
  @override
  String get featureAboutHome => 'En startside med de felter, du vælger';
  @override
  String get featureAboutWidgets =>
      'Dine opgaver og noter på telefonens startskærm';
  @override
  String get featureOffSearch => 'Fra: ingen søgeskærm eller søgekommandoer';
  @override
  String get featureOffQuickNote => 'Fra: delt tekst går til Importér i stedet';
  @override
  String get featureOffTemplates =>
      'Fra: nye noter og dagbogsindlæg starter med standardindholdet';
  @override
  String get featureOffCapture =>
      'Fra: ingen sidefangst; links forbliver almindelige links';
  @override
  String get featureOffTodo =>
      'Fra: todo.txt forbliver en almindelig fil; ingen påmindelser';
  @override
  String get featureOffJournal => 'Fra: indlæg forbliver almindelige noter';
  @override
  String get featureOffCalendar =>
      'Fra: calendar.txt forbliver en almindelig fil; ingen påmindelser om '
      'begivenheder';
  @override
  String get featureOffKind => 'Fra: de åbner som almindelige noter';
  @override
  String get featureOffTranscription =>
      'Fra: ingen transskriptionshandling; lydnoter kan stadig optages og '
      'afspilles';
  @override
  String get featureOffReaders => 'Fra: de åbner i systemets app';
  @override
  String get featureOffAnnotations =>
      'Fra: ingen markeringer eller tegn; de noter, der allerede er lavet, '
      'bliver';
  @override
  String get featureOffOcr =>
      'Fra: ingen scanning; den tekst, der allerede er læst, bliver';
  @override
  String get featureOffHome => 'Fra: ingen Hjem-skærm eller felter';
  @override
  String get featureOffWidgets => 'Fra: widgets viser, at dette er slået fra';
  @override
  String get featuresIntroTitle => 'Vælg, hvad dette bibliotek bruger';
  @override
  String get featuresIntroBody =>
      'Niman lader dig nu vælge, hvad dette bibliotek bruger. Alt er slået '
      'til; slå fra, hvad du ikke har brug for. Du kan ændre det senere i '
      'Indstillinger → Funktioner.';
  @override
  String get featuresIntroDone => 'Færdig';
  @override
  String get featuresCreatedTitle => 'Hvad skal dette bibliotek bruges til?';
  @override
  String get featuresCreatedBody =>
      'Vælg en start. Den indstiller kun kontakterne nedenfor; du kan skifte '
      'hver af dem, nu eller senere i Indstillinger → Funktioner.';
  @override
  String get featuresShowIntroTitle => 'Vis denne introduktion igen';
  @override
  String get featuresShowIntroBody =>
      'Kortet, der forklarer denne skærm. Det ændrer ingen kontakt.';
  @override
  String get featuresShowIntroAction => 'Vis';
  @override
  String featuresRemindersCancelled(int count) =>
      count == 1 ? '1 påmindelse annulleret' : '$count påmindelser annulleret';
  @override
  String get navigationStart => 'Åbner på';
  @override
  String navigationStartHidden(String hidden, String start) =>
      '$hidden er skjult: appen åbner på $start.';

  @override
  String get newSlidesTitle => 'Ny præsentation';

  @override
  String get newSlidesDefault => 'Min præsentation';

  @override
  String get showSlidesTooltip => 'Vis dias';

  @override
  String get slidesPresent => 'Præsentér';

  @override
  String get slidesPresenterView => 'Præsentationsvisning';

  @override
  String get slidesMarkdownPreview => 'Markdown-forhåndsvisning';

  @override
  String get slidesExportPdf => 'Eksportér dias som PDF';

  @override
  String get slidesSpeakerNotes => 'Talernoter';

  @override
  String get slidesOverview => 'Oversigt';

  @override
  String get slidesNotes => 'Noter';

  @override
  String get slidesExit => 'Afslut';

  @override
  String get slidesPrevious => 'Forrige';

  @override
  String get slidesNext => 'Næste';

  @override
  String get slidesNow => 'Nu';

  @override
  String get slidesElapsed => 'Forløbet';

  @override
  String get slidesSlideOnly => 'Kun dias';

  @override
  String get slidesPause => 'Pause';

  @override
  String get slidesRestart => 'Start forfra';

  @override
  String get slidesSwipeToExit => 'Stryg ned for at afslutte';

  @override
  String get slidesMarkdown => 'Markdown';

  @override
  String get commandNeedSlidesNote => 'Kræver en åben præsentation';

  @override
  String get slidesTemplateSecond => 'Andet dias';

  @override
  String get slidesTemplatePoint => 'Et punkt';

  @override
  String get slidesTemplateNote => 'hvad du skal sige her — kun du ser det.';

  @override
  String get tabHome => 'Hjem';

  @override
  String get homeTileActions => 'Handlinger';

  @override
  String get homeTileJournalToday => 'Dagens dagbog';

  @override
  String get homeTileTasksDue => 'Opgaver med frist';

  @override
  String get homeTileRecent => 'Senest ændret';
  @override
  String get homeTileContinueReading => 'Fortsæt med at læse';

  @override
  String get homeTilePinned => 'Fastgjort';

  @override
  String get homeTileJournalCalendar => 'Dagbogskalender';

  @override
  String get homeTileTopTags => 'Mest brugte tags';

  @override
  String get homeTileRandomNote => 'Tilfældig note';

  @override
  String get homeTileSearch => 'Gemt søgning';

  @override
  String get homeJournalEmpty => 'Intet skrevet i dag endnu.';

  @override
  String get homeJournalWrite => 'Skriv dagens indlæg';

  @override
  String get homeTasksEmpty => 'Ingen åbne opgaver.';
  @override
  String get homeTileEventsToday => 'Dagens begivenheder';
  @override
  String get homeEventsEmpty => 'Ingen begivenheder i dag';

  @override
  String get homeNotesEmpty => 'Ingen noter endnu.';
  @override
  String get homeReadingEmpty =>
      'Ingen bog, tegneserie eller PDF er begyndt endnu.';

  @override
  String get homePinnedEmpty => 'Fastgør en note, så vises den her.';

  @override
  String get homeTagsEmpty => 'Ingen tags endnu.';

  @override
  String get homeSearchEmpty => 'Intet matcher.';

  @override
  String get homeSearchNoQuery => 'Ingen søgning endnu.';

  @override
  String get homeRandomAnother => 'En anden';

  @override
  String get homeEdit => 'Rediger hjem';

  @override
  String get homeEditDone => 'Færdig';

  @override
  String get homeReset => 'Nulstil';

  @override
  String get homeResetTitle => 'Nulstil hjem?';

  @override
  String get homeResetBody => 'Alle felter går tilbage til standardhjem.';

  @override
  String get homeUseLibraryTitle => 'Brug bibliotekets hjem?';

  @override
  String get homeUseLibraryBody =>
      'Denne enheds eget hjem kasseres, og bibliotekets vises her igen.';

  @override
  String get homeUseLibraryConfirm => 'Kassér';

  @override
  String get homeAddTiles => 'Tilføj felter';

  @override
  String get homeHiddenTiles => 'Skjult';

  @override
  String get homeTileOnHome => 'På hjem';

  @override
  String get homeTileHide => 'Skjul';

  @override
  String get homeTileShow => 'Vis';

  @override
  String get homeTileMove => 'Flyt og tilpas størrelse';

  @override
  String get homeMoveLeft => 'Flyt til venstre';

  @override
  String get homeMoveRight => 'Flyt til højre';

  @override
  String get homeMoveUp => 'Flyt op';

  @override
  String get homeMoveDown => 'Flyt ned';

  @override
  String get homeWider => 'Bredere';

  @override
  String get homeNarrower => 'Smallere';

  @override
  String get homeTaller => 'Højere';

  @override
  String get homeShorter => 'Lavere';

  @override
  String get homeTileSettings => 'Feltindstillinger';

  @override
  String get homeSearchName => 'Navn';

  @override
  String get homeSearchQuery => 'Søgning';

  @override
  String get homeSearchQueryHint => 'Ord, eller nøgle = værdi';

  @override
  String get homeGridHint =>
      'Træk et felt for at flytte det, og dets hjørne for at ændre '
      'størrelsen.';

  @override
  String get homeColumnHint =>
      'Hold på et felt, og træk for at flytte det. Træk i hjørnet for at '
      'ændre størrelsen.';

  @override
  String get homeActionAdd => 'Tilføj handling';

  @override
  String get homeActionAsk => 'Spørg';

  @override
  String get homeActionAskHint => 'Spørges når knappen trykkes';

  @override
  String get homeActionCaptureFolder => 'Mappen til gemte sider';

  @override
  String get homeActionDefaultFolder => 'Hvor nye noter placeres';

  @override
  String get homeActionContext => 'Kontekst';

  @override
  String get homeActionEdit => 'Rediger handling';

  @override
  String get homeActionFieldAdd => 'Tilføj felt';

  @override
  String get homeActionFieldKey => 'Frontmatter-nøgle';

  @override
  String get homeActionFields => 'Felter';

  @override
  String get homeActionFixed => 'Fast';

  @override
  String get homeActionFixedHint => 'Tekst eller {{date}}';

  @override
  String get homeActionFolder => 'Mappe';

  @override
  String get homeActionIcon => 'Ikon';

  @override
  String get homeActionKind => 'Gør';

  @override
  String get homeActionKindOpenNote => 'Åbn en note';

  @override
  String get homeActionLabel => 'Etiket';

  @override
  String get homeActionNoNote => 'Ingen note valgt';

  @override
  String get homeActionNote => 'Note';

  @override
  String get homeActionNoTemplate => 'Ingen: en tom note';

  @override
  String get homeActionNoteName => 'Navn';

  @override
  String get homeActionOpenAfter => 'Åbn efter oprettelse';

  @override
  String get homeActionProject => 'Projekt';

  @override
  String get homeActionTemplate => 'Skabelon';

  @override
  String homeActionMissing(String path) =>
      '$path er ikke længere i biblioteket';

  @override
  String get flashcardsName => 'Flashcards';
  @override
  String get newFlashcardsTitle => 'Nye flashcards';
  @override
  String get newFlashcardsDefault => 'Mine flashcards';
  @override
  String get showFlashcardsTooltip => 'Vis flashcards';
  @override
  String get flashcardsNoCategory => 'Ingen kategori';
  @override
  String flashcardsDueCount(int count) => '$count til repetition';
  @override
  String flashcardsNewCount(int count) => '$count nye';
  @override
  String flashcardsCardCount(int count) =>
      count == 1 ? '1 kort' : '$count kort';
  @override
  String flashcardsStudyCount(int count) => 'Studér $count';
  @override
  String flashcardsStudyCards(int count) =>
      count == 1 ? 'Studér 1 kort' : 'Studér $count kort';
  @override
  String get flashcardsStudyDeck => 'Studér dette kortspil';
  @override
  String get flashcardsAddCard => 'Tilføj kort';
  @override
  String get flashcardsQuestion => 'Spørgsmål';
  @override
  String get flashcardsAnswer => 'Svar';
  @override
  String get flashcardsNextColumn => 'Næste';
  @override
  String get flashcardsDue => 'Til repetition';
  @override
  String get flashcardsNew => 'Nyt';
  @override
  String flashcardsInDays(int count) =>
      count == 1 ? 'om 1 dag' : 'om $count dage';
  @override
  String flashcardsInMonths(int count) =>
      count == 1 ? 'om 1 måned' : 'om $count måneder';
  @override
  String flashcardsInYears(int count) =>
      count == 1 ? 'om 1 år' : 'om $count år';
  @override
  String get flashcardsRepeated => 'Gentaget';
  @override
  String get flashcardsRepeatedTip =>
      'Dette spørgsmål forekommer mere end én gang i kortspillet';
  @override
  String get flashcardsEmpty => 'Ingen kort endnu';
  @override
  String get flashcardsEditCard => 'Rediger kort';
  @override
  String get highlightCardsAction => 'Lav et kort';
  @override
  String get highlightCardsCommand =>
      'Lav kort af fremhævningerne i denne bog…';
  @override
  String get highlightCardsTitle => 'Kort af fremhævninger';
  @override
  String get highlightCardsCategory => 'Kortspillets kategori';
  @override
  String get highlightCardsExisting => 'Et eksisterende kortspil…';
  @override
  String highlightCardsDone(int made, int already, String deck) =>
      'Kort lavet: $made · fandtes allerede: $already · $deck';
  @override
  String get highlightCardsNotDeck => 'Den note er ikke et kortspil';
  @override
  String get highlightCardsNone => 'Ingen fremhævninger at lave kort af';
  @override
  String get flashcardsSuspend => 'Sæt kortet på pause';
  @override
  String get flashcardsResume => 'Genoptag kortet';
  @override
  String get flashcardsBury => 'Udskyd til i morgen';
  @override
  String get flashcardsSuspended => 'På pause';
  @override
  String get flashcardsBuried => 'Udskudt';
  @override
  String get flashcardsLeech => 'Svært';
  @override
  String get flashcardsSentence => 'Sætning';
  @override
  String get flashcardsEditNote =>
      'Fremskridtet bevares, så længe spørgsmålet er det samme. Niman '
      'omskriver dette kort i noten.';
  @override
  String flashcardsKindRows(int count) =>
      count == 1 ? '1 tabelrække' : '$count tabelrækker';
  @override
  String flashcardsKindLines(int count) =>
      count == 1 ? '1 ::-linje' : '$count ::-linjer';
  @override
  String flashcardsKindClozes(int count) =>
      count == 1 ? '1 hulsætning' : '$count hulsætninger';
  @override
  String get flashcardsEditMarkdown => 'Rediger som Markdown';
  @override
  String get flashcardsColumnsTitle => 'Spørgsmåls- og svarkolonner';
  @override
  String get flashcardsQuestionColumn => 'Spørgsmålskolonne';
  @override
  String get flashcardsAnswerColumn => 'Svarkolonne';
  @override
  String get flashcardsColumnsNone =>
      'Ingen tabel i denne note har mere end to kolonner.';
  @override
  String get flashcardsResetAction => 'Nulstil repetitionen af dette kortspil';
  @override
  String get flashcardsResetTitle => 'Nulstil repetitionen?';
  @override
  String get flashcardsResetBody =>
      'Hvert kort i kortspillet bliver nyt igen. Noten ændres ikke.';
  @override
  String get flashcardsResetConfirm => 'Nulstil';
  @override
  String get commandNeedFlashcardNote => 'Kræver en åben flashcard-note';

  @override
  String get flashcardsCardsLabel => 'Kort';
  @override
  String get flashcardsShowAnswer => 'Vis svar';
  @override
  String get flashcardsGradeAgain => 'Igen';
  @override
  String get flashcardsGradeHard => 'Svært';
  @override
  String get flashcardsGradeGood => 'Godt';
  @override
  String get flashcardsGradeEasy => 'Let';
  @override
  String get flashcardsToday => 'i dag';
  @override
  String get flashcardsTomorrow => 'i morgen';
  @override
  String flashcardsReviewTitle(String deck) => 'Studér · $deck';
  @override
  String flashcardsAgainCount(int count) => '$count igen';
  @override
  String get flashcardsDoneToday => 'Færdig for i dag';
  @override
  String flashcardsReviewedCount(int count) => '$count repeteret';
  @override
  String flashcardsMinutes(int count) => '$count min';
  @override
  String flashcardsNextOn(String when) => 'Næste: $when';
  @override
  String get flashcardsNothingScheduled => 'Ingen kort planlagt';
  @override
  String get flashcardsNextDeck => 'Næste kortspil';
  @override
  String get flashcardsBackToDeck => 'Tilbage til kortspillet';
  @override
  String get flashcardsEndReview => 'Afslut repetition';
  @override
  String get tabStudy => 'Studér';
  @override
  String get studyEmpty => 'Ingen kortspil endnu';
  @override
  String get studyEmptyHint => 'En note med type: flashcard er et kortspil.';
  @override
  String get studyStatsTitle => 'Statistik';
  @override
  String get studyStatsForecast => 'Til repetition de næste 14 dage';
  @override
  String get studyStatsReviewed => 'Kort sidst repeteret de seneste 14 dage';
  @override
  String studyStatsRetention(int percent) => 'Husket: $percent%';
  @override
  String studyStatsStreak(int days) => 'Stime i dage: $days';
  @override
  String get studyStatsToday => 'I dag';
  @override
  String get statisticsWeek => 'Uge';
  @override
  String get statisticsMonth => 'Måned';
  @override
  String get statisticsYear => 'År';
  @override
  String get statisticsTasks => 'Opgaver udført';
  @override
  String get statisticsJournal => 'Dagbogsdage';
  @override
  String get statisticsBooks => 'Bøger læst færdig';
  @override
  String get statisticsReading => 'Læsetid';
  @override
  String get statisticsStudy => 'Studietid';
  @override
  String get statisticsCards => 'Kort repeteret';
  @override
  String get statisticsWords => 'Ord skrevet';
  @override
  String get statisticsNotes => 'Noter oprettet';
  @override
  String statisticsSince(String date) => 'siden $date';
  @override
  String statisticsHours(int hours) => '$hours t';
  @override
  String get statisticsFromFiles =>
      'Opgaver, dagbogsdage og færdiglæste bøger tælles ud fra dine '
      'filer, så langt tilbage som de går.';
  @override
  String get statisticsFromRecord =>
      'De andre tal tælles fra den dag, registreringen blev slået til.';
  @override
  String get statisticsNothing => 'Intet denne dag';
  @override
  String statisticsActiveDays(int days) => 'Aktive dage: $days';
  @override
  String get statisticsLess => 'Mindre';
  @override
  String get statisticsMore => 'Mere';
  @override
  String get statisticsRecorded => 'Hvad der registreres';
  @override
  String get statisticsAskTitle => 'Registrér din aktivitet i dette bibliotek?';
  @override
  String get statisticsAskBody =>
      'Niman tæller allerede opgaver, dagbogsdage og færdiglæste bøger '
      'ud fra dine filer. Dette kan først tælles fra nu af:';
  @override
  String get statisticsReadingHint =>
      'Minutter om dagen, i bøger, PDF’er og tegneserier';
  @override
  String get statisticsStudyHint => 'Minutter og kort om dagen';
  @override
  String get statisticsWordsHint =>
      'Skrevne ord og oprettede noter om dagen, for alle noter';
  @override
  String get statisticsAskPrivacy =>
      'Kun daglige totaler gemmes, i bibliotekets egen mappe: ingen '
      'titler, ingen tekst. De synkroniseres med biblioteket. I et '
      'delt bibliotek er de alles tilsammen, uden navne.';
  @override
  String get statisticsRecord => 'Registrér';
  @override
  String get statisticsPrevious => 'Forrige periode';
  @override
  String get statisticsNext => 'Næste periode';
  @override
  String get homeTileActivity => 'Aktivitet';
  @override
  String get statisticsThisWeek => 'Denne uge';
  @override
  String get studyStatsRecorded => 'Kort repeteret de seneste 14 dage';
  @override
  String get statisticsGoals => 'Mål';
  @override
  String get statisticsGoalsHint =>
      'Vises på siden Statistik og på feltet Aktivitet. Ingen notifikationer';
  @override
  String get statisticsGoalBooks => 'Bøger på et år';
  @override
  String get statisticsGoalMinutes => 'Minutters læsning om dagen';
  @override
  String statisticsBooksIn(String year) => 'Bøger i $year';
  @override
  String get statisticsReadToday => 'Læst i dag';
  @override
  String statisticsOf(String done, String goal) => '$done af $goal';
  @override
  String get statisticsGoalNeedsReading => 'Kræver, at læsetid registreres';
  @override
  String get featureAboutStatistics =>
      'Udførte opgaver, dagbogsdage, færdiglæste bøger samt den tid og '
      'de ord, du lader den tælle';
  @override
  String get featureOffStatistics =>
      'Fra: ingen side, og intet registreres. Det registrerede bliver';
  @override
  String get settingsWordsStatistics =>
      'aktivitet, sporing, læsetid, ord, privatliv';
  @override
  String get settingsNewCardsPerDay => 'Nye kort pr. dag';
  @override
  String get settingsNewCardsPerDayHint =>
      'Pr. kortspil. 0 viser ingen nye kort.';
  @override
  String get settingsSuspendLeeches => 'Sæt svære kort på pause';
  @override
  String settingsSuspendLeechesHint(int lapses) =>
      'Et kort, du har glemt $lapses gange, dukker ikke længere op.';
  @override
  String get settingsStudyStartOver => 'Start forfra';
  @override
  String get settingsResetAllReviews => 'Nulstil alle repetitioner';
  @override
  String get resetAllReviewsTitle => 'Nulstil alle repetitioner?';
  @override
  String get resetAllReviewsBody =>
      'Hvert kort i hvert kortspil bliver nyt igen. Ingen note ændres.';
  @override
  String get makeFlashcardsTitle => 'Lav flashcards';
  @override
  String get makeFlashcardsDeck => 'Kortspil';
  @override
  String get makeFlashcardsDeckHint =>
      'Kategorier adskilt af /. Tom: Ingen kategori.';
  @override
  String get makeFlashcardsWrites => 'Skrives i frontmatter';
  @override
  String makeFlashcardsAction(int count) =>
      count == 1 ? 'Lav 1 kort' : 'Lav $count kort';
  @override
  String get makeFlashcardsNone =>
      'Denne note har ingen tabel, :: linje eller fremhævning at lave kort af.';
  @override
  String get commandNeedPlainNote => 'Kræver en åben note uden type';
  @override
  String get commandNeedEditorOpen => 'Kræver en note åbnet i editoren';
  @override
  String get studyNothingToday => 'Intet at studere i dag';
  @override
  String get featureNameKanban => 'Kanban-tavler';
  @override
  String get newKanbanHere => 'Ny kanban-tavle her';
  @override
  String get newKanbanTitle => 'Ny kanban-tavle';
  @override
  String get newKanbanDefault => 'Min tavle';
  @override
  String get featureNameWhiteboards => 'Whiteboards';
  @override
  String get featureAboutWhiteboards => 'En fri flade af kort og pile';
  @override
  String get featureNameProjects => 'Projekter';
  @override
  String get featureAboutProjects =>
      'Romaner og andet arbejde med egne slags noter';
  @override
  String get novelType => 'Roman';
  @override
  String get novelManuscript => 'Manuskript';
  @override
  String get novelScenes => 'Scener';
  @override
  String get novelCharacters => 'Figurer';
  @override
  String get novelWorld => 'Verden';
  @override
  String get novelScene => 'Scene';
  @override
  String get novelCharacter => 'Figur';
  @override
  String get novelPlace => 'Sted';
  @override
  String get novelEvent => 'Begivenhed';
  @override
  String get newProjectTitle => 'Nyt projekt';
  @override
  String get projectMakeFolder => 'Gør denne mappe til et projekt';
  @override
  String get projectFolderTaken => 'Der er allerede noget med det navn her';
  @override
  String get projectTypeEmpty => 'Tomt';
  @override
  String get projectTypeEmptyAbout => 'En projektnote og intet andet';
  @override
  String get projectTypeNovelAbout =>
      'Scener, personer, steder, begivenheder og et manuskript';
  @override
  String get courseType => 'Kursus';
  @override
  String get projectTypeCourseAbout =>
      'Lektioner, opgaver, emner og materialer';
  @override
  String get researchType => 'Forskning';
  @override
  String get projectTypeResearchAbout =>
      'Spørgsmål, kilder, eksperimenter og udkast';
  @override
  String get thesisType => 'Speciale';
  @override
  String get projectTypeThesisAbout =>
      'Spørgsmål, kilder, eksperimenter og et manuskript';
  @override
  String get softwareType => 'Software';
  @override
  String get projectTypeSoftwareAbout =>
      'Beslutninger, versioner, arbejde og problemer';
  @override
  String get softwareBody => 'Hvad programmet gør, og for hvem.';
  @override
  String get softwareDecision => 'Beslutning';
  @override
  String get softwareDecisions => 'Beslutninger';
  @override
  String get softwareVersions => 'Versioner';
  @override
  String get softwareWork => 'Opgave';
  @override
  String get softwareWorks => 'Arbejde';
  @override
  String get softwareProblem => 'Problem';
  @override
  String get softwareProblems => 'Problemer';
  @override
  String get softwareTaken => 'Truffet den';
  @override
  String get softwareWhy => 'Hvorfor';
  @override
  String get softwareProposed => 'Foreslået';
  @override
  String get softwareInForce => 'Gældende';
  @override
  String get softwareSuperseded => 'Forældet';
  @override
  String get softwareReplaces => 'Erstatter';
  @override
  String get softwareReleaseDay => 'Udgivelsesdag';
  @override
  String get softwarePlanned => 'Planlagt';
  @override
  String get softwareReleased => 'Udgivet';
  @override
  String get softwareSeverity => 'Alvor';
  @override
  String get softwareSevere => 'Alvorligt';
  @override
  String get softwareMedium => 'Middel';
  @override
  String get softwareMinor => 'Let';
  @override
  String get softwareOpen => 'Åbent';
  @override
  String get softwareSolved => 'Løst';
  @override
  String get softwareRejected => 'Fravalgte alternativer';
  @override
  String get softwareNews => 'Nyheder';
  @override
  String get softwareRepeat => 'Sådan gentages det';
  @override
  String get softwareCause => 'Årsag';
  @override
  String get softwareOpenProblems => 'Åbne problemer';
  @override
  String get softwareDecided => 'Gældende beslutninger';
  @override
  String get softwareUnexplained => 'Beslutninger uden et hvorfor';
  @override
  String get researchBody => 'Hvad du vil finde ud af, og hvorfor.';
  @override
  String get researchQuestions => 'Alle spørgsmål';
  @override
  String get researchSource => 'Kilde';
  @override
  String get researchSources => 'Kilder';
  @override
  String get researchExperiment => 'Eksperiment';
  @override
  String get researchExperiments => 'Eksperimenter';
  @override
  String get researchDraft => 'Udkast';
  @override
  String get researchDrafts => 'Alle udkast';
  @override
  String get researchOpen => 'Åbent';
  @override
  String get researchPartly => 'Delvist';
  @override
  String get researchSettled => 'Afklaret';
  @override
  String get researchAnswer => 'Svar indtil nu';
  @override
  String get researchAgainst => 'Modsiger';
  @override
  String get researchToRead => 'Skal læses';
  @override
  String get researchRead => 'Læst';
  @override
  String get researchStart => 'Start';
  @override
  String get researchEnd => 'Slut';
  @override
  String get researchToPrepare => 'Skal forberedes';
  @override
  String get researchConcluded => 'Afsluttet';
  @override
  String get researchResult => 'Resultat';
  @override
  String get researchCited => 'Citerede kilder';
  @override
  String get researchToWrite => 'Skal skrives';
  @override
  String get researchWriting => 'Skrives';
  @override
  String get researchRevising => 'Revideres';
  @override
  String get researchFinished => 'Færdigt';
  @override
  String get researchMethod => 'Metode';
  @override
  String get researchObservations => 'Observationer';
  @override
  String get researchUnderWay => 'Igangværende eksperimenter';
  @override
  String get researchOpposing => 'Modstridende kilder';
  @override
  String get researchUnasked => 'Eksperimenter uden spørgsmål';
  @override
  String get courseBody => 'Hvad kurset handler om.';
  @override
  String get courseProgress => 'Fremskridt';
  @override
  String get courseNext => 'Næste opgaver';
  @override
  String get courseReview => 'Skal repeteres';
  @override
  String get courseLesson => 'Lektion';
  @override
  String get courseLessons => 'Lektioner';
  @override
  String get courseAssignment => 'Opgave';
  @override
  String get courseAssignments => 'Opgaver';
  @override
  String get courseTopic => 'Emne';
  @override
  String get courseTopics => 'Emner';
  @override
  String get courseMaterial => 'Materiale';
  @override
  String get courseMaterials => 'Materialer';
  @override
  String get courseDue => 'Frist';
  @override
  String get courseToAttend => 'Skal følges';
  @override
  String get courseAttended => 'Fulgt';
  @override
  String get courseReviewed => 'Repeteret';
  @override
  String get courseDoing => 'I gang';
  @override
  String get courseHandedIn => 'Afleveret';
  @override
  String get courseGrade => 'Karakter';
  @override
  String get courseUnderstood => 'Forstået';
  @override
  String get courseNo => 'Nej';
  @override
  String get coursePartly => 'Delvist';
  @override
  String get courseYes => 'Ja';
  @override
  String get courseNeeds => 'Kræver først';
  @override
  String get projectTypeOwnAbout => 'Fra dine egne skabeloner';
  @override
  String get projectWillCreate => 'Dette oprettes';
  @override
  String projectWordsOf(int words, int goal) => '$words af $goal ord';
  @override
  String get projectsEmpty => 'Ingen projekter endnu';
  @override
  String get projectsEmptyHint =>
      'Et projekt holder noterne til ét arbejde samlet: en roman med dens '
      'scener, personer og steder';
  @override
  String get projectsFolderTitle => 'Mappe til projekter';
  @override
  String get projectsFolderSubtitle => 'Nye projekter';
  @override
  String sheetNoTemplate(String kind) =>
      'Projekttypen har ingen skabelon til “$kind”';
  @override
  String get sheetBrokenTemplate =>
      'Felterne for denne slags note kan ikke læses fra skabelonen';
  @override
  String get sheetOpenTemplate => 'Åbn skabelonen';
  @override
  String get manuscriptColumns => 'Kolonner';
  @override
  String get manuscriptList => 'Liste';
  @override
  String get manuscriptOrder => 'Sortér efter';
  @override
  String get manuscriptGroup => 'Gruppér efter';
  @override
  String get manuscriptNoGroup => 'Ingen grupper';
  @override
  String get manuscriptChapter => 'Kapitel';
  @override
  String get manuscriptWords => 'Ord';
  @override
  String get manuscriptAddChapter => 'Tilføj et kapitel';
  @override
  String get manuscriptChapterHint => 'Kapitlets titel';
  @override
  String get manuscriptDeleteChapter => 'Slet kapitel';
  @override
  String get manuscriptTakeOut => 'Tag ud af bogen';
  @override
  String get manuscriptNotPlaced => 'Ikke placeret';
  @override
  String get manuscriptNotPlacedAbout =>
      'Noter i projektet, som intet kapitel nævner';
  @override
  String get showManuscriptTooltip => 'Vis manuskriptet';
  @override
  String get whiteboardFromProject => 'Fra projektet';
  @override
  String get whiteboardOnlyAbsent => 'Kun det, der ikke er her';
  @override
  String get whiteboardTurnInto => 'Lav om til';
  @override
  String get whiteboardPlainNote => 'Almindelig note';
  @override
  String get whiteboardLayOutScenes => 'Læg ud efter kapitel';
  @override
  String get overviewLast => 'Fortsæt herfra';
  @override
  String get overviewChecks => 'Skal ordnes';
  @override
  String get overviewCustomise => 'Tilpas';
  @override
  String get overviewAddPanel => 'Tilføj et panel';
  @override
  String get overviewFromNotes => 'Fra projektets noter';
  @override
  String get overviewFromScratch => 'Fra bunden';
  @override
  String get overviewOwnView => 'Din egen visning';
  @override
  String get overviewOwnText => 'En tekst';
  @override
  String get overviewPresent => 'Er der allerede';
  @override
  String get overviewStandard => 'Tilbage til standarden';
  @override
  String get overviewHalf => 'Halv bredde';
  @override
  String get overviewFull => 'Hele bredden';
  @override
  String get viewEdit => 'Rediger visning';
  @override
  String get viewInsert => 'Visning af noterne';
  @override
  String get viewHow => 'Hvordan de vises';
  @override
  String get viewParts => 'Færdige dele';
  @override
  String get viewCounts => 'Antal';
  @override
  String get viewHintTable =>
      'En række for hver note, en kolonne for hver egenskab';
  @override
  String get viewHintCards =>
      'Et kort for hver note, med dens billede, hvis den har et';
  @override
  String get viewHintColumns =>
      'En tavle: et kort flyttet til en anden kolonne ændrer sin note';
  @override
  String get viewHintCounts => 'Hvor mange noter der har hver værdi';
  @override
  String get viewHintProgress => 'De skrevne ord i forhold til målet';
  @override
  String get viewHintProjects => 'De projekter, der er en del af det';
  @override
  String get viewHintChapters => 'Kapitlerne med deres ord';
  @override
  String get viewHintTimeline => 'Hvad der sker, i den rækkefølge det sker';
  @override
  String get viewHintChecks => 'Hvad der mangler at blive ordnet';
  @override
  String get viewWhich => 'Hvilke noter';
  @override
  String get viewWhichHint =>
      'En type eller flere; uden valg, noter af alle typer';
  @override
  String get viewAddCondition => 'Tilføj en betingelse';
  @override
  String get viewIs => 'er';
  @override
  String get viewIsNot => 'er ikke';
  @override
  String get viewHas => 'findes';
  @override
  String get viewLacks => 'mangler';
  @override
  String get viewRest => 'Andre ord at søge efter';
  @override
  String get viewRestHint =>
      'Som i søgefeltet: #tag, modified:2026-11, rating:>=4';
  @override
  String get viewWhere => 'Hvor der søges';
  @override
  String get viewHere => 'Dette projekt';
  @override
  String get viewEverywhere => 'Hele biblioteket';
  @override
  String get viewSees => 'Hvad der vises af hver note';
  @override
  String get viewSeesHint => 'I denne rækkefølge; træk for at flytte';
  @override
  String get viewOrder => 'Gruppér og sortér';
  @override
  String get viewNoGroup => 'Ingen grupper';
  @override
  String get viewNoSort => 'Som søgningen finder dem';
  @override
  String get viewMost => 'Højst';
  @override
  String get viewGroupHint =>
      'Én overskrift, kolonne eller optælling for hver værdi';
  @override
  String get viewShowText => 'Vis teksten i noten';
  @override
  String get viewFix => 'Ret med editoren';
  @override
  String get formatPanelNoView =>
      'Uden for et bibliotek er der ingen noter at vise';
  @override
  String get viewNoProject => 'Denne note er ikke i et projekt.';
  @override
  String get projectTypesTitle => 'Projekttyper';
  @override
  String get projectTypesAbout =>
      'Noter, der allerede er skrevet, bliver ikke omskrevet: en egenskab '
      'fjernet her bliver i dem.';
  @override
  String get projectOverview => 'Oversigt';
  @override
  String get typeOverviewAbout =>
      'Hvert nyt projekt af denne type begynder med disse paneler. De '
      'projekter, der allerede findes, forbliver, som de er.';
  @override
  String get typeOverviewNotesOf => 'Med noterne fra';
  @override
  String get kindNewAbout =>
      'En slags note har sine egne egenskaber, som en scene har sin status. '
      'Dem tilføjer du bagefter.';
  @override
  String get kindOne => 'Én hedder';
  @override
  String get kindOneHint => 'Navnet på knappen, der opretter en.';
  @override
  String get kindMany => 'Flere hedder';
  @override
  String get kindManyHint => 'Navnet på deres mappe og deres panel.';
  @override
  String get kindInOverview => 'Vis dem i oversigten';
  @override
  String get kindInOverviewHint => 'Et panel i nye projekter af denne type.';
  @override
  String get kindInProjects => 'Også i de projekter, du allerede har';
  @override
  String get kindInProjectsHint => 'Panelet kommer sidst i deres oversigt.';
  @override
  String get fieldNameHint => 'Det, du læser på notens ark.';
  @override
  String get fieldTextHint => 'Et par ord, som du skriver dem.';
  @override
  String get fieldNumberHint => 'Et tal, til at sammenligne og sortere.';
  @override
  String get fieldDateHint => 'En dag i kalenderen.';
  @override
  String get fieldStoryDateHint => 'En dag i historien, i dens egen kalender.';
  @override
  String get fieldBooleanHint => 'Ja eller nej, med et felt til at afkrydse.';
  @override
  String get fieldPictureHint => 'Et billede fra biblioteket, vist på arket.';
  @override
  String get fieldFileHint => 'En fil fra biblioteket, der åbnes fra arket.';
  @override
  String get fieldChoiceHint =>
      'Til en status, en rolle, en prioritet: værdier, der altid er de samme, '
      'til at tælle og sætte i kolonner.';
  @override
  String get fieldLinkHint => 'En anden note, ét tryk væk.';
  @override
  String get fieldLinksHint => 'Flere noter, hver ét tryk væk.';
  @override
  String get fieldChoicesHint =>
      'Kolonner og optællinger følger denne rækkefølge.';
  @override
  String get fieldChoiceAdd => 'Tilføj en værdi';
  @override
  String get fieldListHint => 'Ved siden af titlen, i listen over noter.';
  @override
  String get fieldTimelineHint => 'På kortet for sin dag: det kræver en dato.';
  @override
  String get fieldWhiteboardHint => 'Under titlen, når noten er på en tavle.';
  @override
  String get fieldSheetHint => 'På notens ark vises den altid.';
  @override
  String get fieldExample => 'Sådan ser det ud i noten';
  @override
  String get fieldWritten => 'Sådan står det i noten';
  @override
  String get typeIntro => 'Hvad er en projekttype?';
  @override
  String get typeIntroOverview => 'De paneler, et nyt projekt åbner med.';
  @override
  String get typeIntroKinds => 'Slags noter';
  @override
  String get typeIntroKindsHint =>
      'Scener, figurer, steder: dem du har brug for.';
  @override
  String get typeIntroFieldsHint =>
      'Det, du skriver ned om hver, og hvor det vises.';
  @override
  String get guideOpen => 'Åbn vejledningen';
  @override
  String get projectKindAdd => 'Tilføj en slags note';
  @override
  String get projectTypeNews => 'Nyt i appens type';
  @override
  String get projectTypeNewsAbout =>
      'Denne type er en kopi. Det afkrydsede føjes til, og intet andet ændres.';
  @override
  String get fieldStoryDate => 'dato i historien';
  @override
  String get fieldPicture => 'billede';
  @override
  String get fieldFile => 'fil';
  @override
  String get fileFromDevice => 'Fra denne enhed…';
  @override
  String get fieldChoice => 'valg';
  @override
  String get fieldLink => 'link til en note';
  @override
  String get fieldLinks => 'links til noter';
  @override
  String get fieldChoices => 'Værdier, én pr. linje';
  @override
  String get fieldLinkAny => 'Enhver note';
  @override
  String get fieldShownIn => 'Vises også i';
  @override
  String get fieldRenameNotes => 'Omdøb den også i noterne?';
  @override
  String get projectPartOf => 'Del af';
  @override
  String get overviewMisplaced =>
      'Del af sig selv eller af et projekt, der ikke findes';
  @override
  String get overviewLoose => 'Noter uden for kapitlerne';
  @override
  String get overviewAlone => 'Figurer uden scene';
  @override
  String get manuscriptSceneTitles => 'Notetitler';
  @override
  String get manuscriptGone => 'Noter, der ikke findes mere';
  @override
  String get storyRealCalendar => 'Rigtig kalender';
  @override
  String get storyNewCalendar => 'Ny kalender';
  @override
  String get storyMainCalendar => 'Hovedkalender';
  @override
  String get storyMakeMain => 'Gør den til hovedkalender';
  @override
  String get storyOtherCalendar =>
      'En måde at læse og skrive en dato på: noterne beholder '
      'hovedkalenderens.';
  @override
  String get storyMonths => 'Måneder';
  @override
  String get storyAddMonth => 'Tilføj en måned';
  @override
  String get storyMonthBroken => 'Antal dage mangler';
  @override
  String get storyDays => 'Dage';
  @override
  String get storyLeapDays => 'Skuddage';
  @override
  String get storyLeapEvery => 'Hvert hvor mange år';
  @override
  String get storyWeek => 'Ugedage';
  @override
  String get storyEra => 'Efter året';
  @override
  String get storyEraBefore => 'Før det første år';
  @override
  String get storyFirstDay => 'Dens første dag falder på';
  @override
  String get storySharedDay => 'Angiv en fælles dag';
  @override
  String get storySameDays => 'De samme dage i begge';
  @override
  String get storyTime => 'Tid';
  @override
  String get storyOutside => 'Datoer, som kalenderen ikke har';
  @override
  String get storyDatesMoved => 'Disse datoer ville betyde en anden dag';
  @override
  String get storyDatesLeave => 'Lad datoerne være';
  @override
  String get storyDatesMove => 'Flyt datoerne';
  @override
  String get timelineTitle => 'Tidslinje';
  @override
  String get timelineChronology => 'Kronologi';
  @override
  String get timelinePlot => 'Plot';
  @override
  String get timelineCompact => 'Kompakt';
  @override
  String get timelineToScale => 'I skala';
  @override
  String get timelineOutOfOrder => 'Fortalt uden for rækkefølgen';
  @override
  String get timelineNoDate => 'Uden dato';
  @override
  String get timelineAbout =>
      'Giv en note en dato, så er den her i den rækkefølge, tingene sker.';
  @override
  String get timelineChanged => 'Ikke udført: noten er ændret. Prøv igen.';
  @override
  String get timelineBoth => 'Kronologi og plot';
  @override
  String get timelinePresent => 'Til stede';
  @override
  String get timelineTwice => 'I to scener på én gang';
  @override
  String get timelineSetTime => 'Angiv et tidspunkt';
  @override
  String get timelineRows => 'Rækker…';
  @override
  String get timelineAllRows => 'Alle';
  @override
  String get novelUntil => 'Indtil';
  @override
  String get novelWhen => 'Hvornår';
  @override
  String get novelPov => 'Synsvinkel';
  @override
  String get novelStatus => 'Status';
  @override
  String get novelPortrait => 'Portræt';
  @override
  String get novelRole => 'Rolle';
  @override
  String get novelAge => 'Alder';
  @override
  String get novelBorn => 'Født';
  @override
  String get novelHome => 'Bor i';
  @override
  String get novelWants => 'Vil';
  @override
  String get novelFears => 'Frygter';
  @override
  String get novelTies => 'Bånd';
  @override
  String get novelPicture => 'Billede';
  @override
  String get novelIdea => 'Idé';
  @override
  String get novelDraft => 'Kladde';
  @override
  String get novelRevision => 'Revision';
  @override
  String get novelDone => 'Færdig';
  @override
  String get novelProtagonist => 'Protagonist';
  @override
  String get novelAlly => 'Allieret';
  @override
  String get novelAntagonist => 'Antagonist';
  @override
  String get novelSpeaks => 'Måde at tale på';
  @override
  String get novelChanges => 'Hvad ændrer sig';
  @override
  String templateProblemFieldEmpty(String name) =>
      '“$name” skal have sine indstillinger under sig, f.eks. label: Navn';
  @override
  String templateProblemFieldKind(String name, String kinds) =>
      'ukendt felttype “$name”; typerne er: $kinds';
  @override
  String templateProblemFieldSetting(String name, String settings) =>
      'ukendt indstilling “$name”; et felt har: $settings';
  @override
  String get templateProblemFieldChoice =>
      'choice: skal have en liste, f.eks. [a, b]';
  @override
  String get newWhiteboardHere => 'Ny whiteboard her';
  @override
  String get newWhiteboardTitle => 'Ny whiteboard';
  @override
  String get newWhiteboardDefault => 'Min whiteboard';
  @override
  String get whiteboardChangedSize => 'Størrelse ændret';
  @override
  String get whiteboardChangedText => 'Tekst ændret';
  @override
  String get whiteboardChangedColor => 'Farve ændret';
  @override
  String get whiteboardChangedName => 'Omdøbt';
  @override
  String get whiteboardChangedFile => 'En anden fil';
  @override
  String get whiteboardChangedPart => 'En anden del af filen';
  @override
  String get whiteboardChangedAddress => 'En anden adresse';
  @override
  String get whiteboardChangedBackground => 'Baggrund ændret';
  @override
  String get whiteboardChangedKind => 'En anden slags kort';
  @override
  String get whiteboardChangedOther => 'Andre detaljer ændret';
  @override
  String get whiteboardChangedLabel => 'Etiket ændret';
  @override
  String get whiteboardChangedCards => 'Mellem andre kort';
  @override
  String get whiteboardChangedEnds => 'Sider eller ender ændret';
  @override
  String get whiteboardEmpty => 'Denne whiteboard er tom.';
  @override
  String get whiteboardUnreadable => 'Denne whiteboard kunne ikke læses.';
  @override
  String whiteboardKeptTwice(String name) =>
      '„$name“: en tekst blev ændret to steder. Begge er bevaret, side om '
      'side.';
  @override
  String get whiteboardChangedOnDisk =>
      'Et andet program ændrede denne whiteboard. Den version er gemt i '
      'historikken.';
  @override
  String get whiteboardSaveFailed =>
      'Denne whiteboard kunne ikke gemmes. Niman prøver igen.';
  @override
  String get whiteboardGone =>
      'Denne whiteboard er ikke længere på disken. Indholdet bevares her.';
  @override
  String get whiteboardSaveAgain => 'Gem igen';
  @override
  String get whiteboardAddText => 'Tilføj tekstkort';
  @override
  String get whiteboardFit => 'Tilpas til skærmen';
  @override
  String get whiteboardCards => 'Kort';
  @override
  String get whiteboardArrows => 'Pile';
  @override
  String get whiteboardTurnUndoNotice =>
      'Kortet er tekst igen; noten bliver i biblioteket.';
  @override
  String get whiteboardIdTwice =>
      'Ikke ændret: et andet kort eller en anden pil i filen har samme id.';
  @override
  String get whiteboardOutsideGroups => 'Uden for grupperne';
  @override
  String get whiteboardNoteMissing => 'Noten blev ikke fundet';
  @override
  String get whiteboardLookFor => 'Find den';
  @override
  String whiteboardInGroup(String group) => 'I $group';
  @override
  String whiteboardArrowTo(String names) => 'Pil til $names';
  @override
  String whiteboardArrowFrom(String names) => 'Pil fra $names';
  @override
  String whiteboardArrowBoth(String names) => 'Pil begge veje med $names';
  @override
  String whiteboardArrowLine(String names) => 'Linje til $names';
  @override
  String get whiteboardConnectCard => 'Forbind med et andet kort';
  @override
  String get whiteboardMoveToGroup => 'Flyt til en anden gruppe';
  @override
  String get whiteboardAddToGroup => 'Tilføj et kort her';
  @override
  String get whiteboardAddHere => 'Tilføj midt på skærmen';
  @override
  String get whiteboardAddLibraryNote => 'Note eller fil fra biblioteket';
  @override
  String get whiteboardAddSystemFile => 'Billede eller fil';
  @override
  String get whiteboardAddFromLibrary => 'Tilføj en note eller en fil';
  @override
  String get whiteboardFindFile => 'Søg i noter og filer';
  @override
  String get whiteboardAlreadyHere => 'Allerede på denne whiteboard';
  @override
  String get whiteboardEditText => 'Rediger teksten';
  @override
  String get whiteboardFileMissing => 'Filen blev ikke fundet';
  @override
  String get whiteboardKindText => 'Tekst';
  @override
  String get whiteboardKindNote => 'Note';
  @override
  String get whiteboardKindPicture => 'Billede';
  @override
  String get whiteboardKindBook => 'Bog';
  @override
  String get whiteboardKindPdf => 'PDF';
  @override
  String get whiteboardKindComic => 'Tegneserie';
  @override
  String get whiteboardKindAudio => 'Lyd';
  @override
  String get whiteboardKindVideo => 'Video';
  @override
  String get whiteboardKindWhiteboard => 'Whiteboard';
  @override
  String get whiteboardKindFile => 'Fil';
  @override
  String get whiteboardKindPage => 'Webside';
  @override
  String get whiteboardKindGroup => 'Gruppe';
  @override
  String get whiteboardKindOther => 'Kort';
  @override
  String get whiteboardEmptyText => 'Tom tekst';
  @override
  String get whiteboardUnnamedGroup => 'Gruppe uden navn';
  @override
  String get whiteboardOpenAddressTitle => 'Åbn med en anden app?';
  @override
  String get whiteboardOpenAddressBody =>
      'Denne adresse er ikke en webside. En anden app åbner den:';
  @override
  String get whiteboardConnectPrompt => 'Tryk på det kort, den fører til';
  @override
  String get whiteboardAddCard => 'Tilføj';
  @override
  String get whiteboardGroupName => 'Gruppens navn';
  @override
  String get whiteboardArrowLabel => 'Pilens etiket';
  @override
  String whiteboardArrowFromTo(String from, String to) =>
      'Pil fra „$from“ til „$to“';
  @override
  String get whiteboardArrowHeadStart => 'Spids i starten';
  @override
  String get whiteboardArrowHeadEnd => 'Spids i slutningen';
  @override
  String get whiteboardConnect => 'Forbind';
  @override
  String whiteboardConnectFrom(String name) => 'Fra „$name“';
  @override
  String get whiteboardBringToFront => 'Placer forrest';
  @override
  String get whiteboardSendToBack => 'Placer bagest';
  @override
  String get whiteboardTurnIntoNote => 'Lav om til en note';
  @override
  String get whiteboardCopyCards => 'Kopiér kortene';
  @override
  String get whiteboardPaste => 'Indsæt';
  @override
  String get whiteboardColorCyan => 'Cyan';
  @override
  String get whiteboardChooseText => 'Vælg teksten';
  @override
  String whiteboardTextsTwice(int count) => 'Tekster bevaret to gange: $count';
  @override
  String whiteboardChosen(int count) => 'Valgt: $count';
  @override
  String get whiteboardFirstText => 'Første tekst';
  @override
  String get whiteboardSecondText => 'Anden tekst';
  @override
  String get whiteboardMergedAlready => 'Allerede flettet';
  @override
  String get whiteboardFromElsewhere => 'Andetstedsfra';
  @override
  String get whiteboardExportPdf => 'Eksportér som PDF';
  @override
  String get whiteboardZoomTo100 => 'Zoom til 100 %';
  @override
  String get whiteboardNameNewNote => 'Notens navn';
  @override
  String get whiteboardWebAddress => 'Sidens adresse';
  @override
  String get whiteboardSelectionLabel => 'Det valgte';
  @override
  String get kanbanColumnTodo => 'Skal gøres';
  @override
  String get kanbanColumnDoing => 'I gang';
  @override
  String get kanbanColumnDone => 'Færdig';
  @override
  String get showKanbanTooltip => 'Vis tavlen';
  @override
  String get kanbanAddCard => 'Tilføj et kort';
  @override
  String get kanbanAddColumn => 'Tilføj en kolonne';
  @override
  String get kanbanCardHint => 'Kortets titel';
  @override
  String get kanbanColumnHint => 'Kolonnens navn';
  @override
  String get kanbanCardActions => 'Korthandlinger';
  @override
  String get kanbanColumnActions => 'Kolonnehandlinger';
  @override
  String get kanbanDeleteColumn => 'Slet kolonne';
  @override
  String get kanbanMoveLeft => 'Flyt til venstre';
  @override
  String get kanbanMoveRight => 'Flyt til højre';
  @override
  String get kanbanMoveUp => 'Flyt op';
  @override
  String get kanbanMoveDown => 'Flyt ned';
  @override
  String kanbanCardLabel(int position, int total, String column) =>
      'Kort $position af $total, kolonne $column';
  @override
  String kanbanMovedTo(String column, int position, int total) =>
      'Flyttet til $column, plads $position af $total';
  @override
  String get kanbanMoveTo => 'Flyt til…';
  @override
  String get kanbanLongPressHint => 'Tryk længe på et kort for at flytte det';
  @override
  String get kanbanEmptyColumn => 'Ingen kort i denne kolonne';
  @override
  String get kanbanEditCard => 'Rediger kort';
  @override
  String get kanbanSetLimit => 'Angiv kortgrænse…';
  @override
  String get kanbanClearLimit => 'Fjern grænsen';
  @override
  String get kanbanLimitHint => 'Højeste antal kort i kolonnen';
  @override
  String get kanbanCollapseColumn => 'Skjul kolonne';
  @override
  String get kanbanExpandColumn => 'Vis kolonne';
  @override
  String get kanbanUnsorted => 'Uden kolonne';
  @override
  String get kanbanQueryNoColumns =>
      'Tilføj en liste columns: i frontmatter for at angive tavlens kolonner.';
  @override
  String kanbanQueryEmpty(String tag) => 'Ingen note har endnu mærket #$tag';
  @override
  String taskLinkOpenTooltip(String path) => 'Åbn $path';
  @override
  String get tasksForNoteTitle => 'Opgaver til denne note';
  @override
  String get tasksForNoteEmpty => 'Ingen opgave linker til denne note';
  @override
  String get tasksForNoteNew => 'Ny opgave';
  @override
  String get tasksForNoteNewHere => 'Ny opgave til denne note';
  @override
  String get moveToTasks => 'Flyt til opgaver';
  @override
  String get moveToTasksConfirm => 'Flyt';
  @override
  String get movedToTasksOne => 'Flyttet til opgaver';
  @override
  String movedToTasks(int n) => 'Flyttede $n til opgaver';
  @override
  String get moveToTasksHasSubItems => 'Har underpunkter — flyt dem først';
  @override
  String get moveToTasksNeedsItem =>
      'Sæt markøren på et punkt med afkrydsningsfelt';
  @override
  String get moveToTasksSubtitle =>
      'Gør afkrydsningspunkter til opgaver og fjerner dem fra noten';
  @override
  String get todoBlockTitle => 'Opgaver';
  @override
  String get todoBlockLinkedHere => 'knyttet hertil';
  @override
  String todoBlockLinkedTo(String note) => 'knyttet til $note';
  @override
  String todoBlockProject(String name) => 'projekt $name';
  @override
  String todoBlockContext(String name) => 'kontekst $name';
  @override
  String todoBlockTag(String name) => 'tag $name';
  @override
  String viewNot(String what) => 'ikke $what';
  @override
  String viewWith(String what) => 'med $what';
  @override
  String viewWithout(String what) => 'uden $what';
  @override
  String get todoBlockDueOverdue => 'forfaldne';
  @override
  String get todoBlockDueToday => 'forfalder i dag';
  @override
  String todoBlockDueWithin(int days) => 'forfalder inden for $days dage';
  @override
  String todoBlockDueOn(String date) => 'forfalder $date';
  @override
  String todoBlockDueBetween(String from, String to) =>
      'forfalder fra $from til $to';
  @override
  String todoBlockPriority(String range) => 'prioritet $range';
  @override
  String get todoBlockDoneOnly => 'udførte';
  @override
  String get todoBlockOpenAndDone => 'åbne og udførte';
  @override
  String get todoBlockSortPriority => 'efter prioritet';
  @override
  String get todoBlockSortFile => 'i filens rækkefølge';
  @override
  String todoBlockUnknownKey(String key) => 'Ukendt nøgle $key';
  @override
  String todoBlockUnknownKeySuggest(String key, String suggestion) =>
      'Ukendt nøgle $key — mente du $suggestion?';
  @override
  String todoBlockBadValue(String key, String value, String expected) =>
      'Kan ikke læse “$value” for $key. Forventet: $expected';
  @override
  String todoBlockMissingValue(String key) => '$key mangler en værdi';
  @override
  String get todoBlockNoColon => 'Forventet “nøgle: værdi”';
  @override
  String todoBlockRepeatedKey(String key) => '$key er angivet to gange';
  @override
  String todoBlockLine(int n) => 'Linje $n i blokken';
  @override
  String todoBlockNoNote(String name) => 'Ingen note passer til $name';
  @override
  String todoBlockSeveralNotes(String name) => 'Flere noter passer til $name';

  // Recurring tasks (#1189): a rule in words, and the Repeat row.
  @override
  String recurDays(int n) => n == 1 ? 'hver dag' : 'hver $n. dag';
  @override
  String recurWeeks(int n) => n == 1 ? 'hver uge' : 'hver $n. uge';
  @override
  String recurMonths(int n) => n == 1 ? 'hver måned' : 'hver $n. måned';
  @override
  String recurYears(int n) => n == 1 ? 'hvert år' : 'hvert $n. år';
  @override
  String recurBusinessDays(int n) =>
      n == 1 ? 'hver hverdag' : 'hver $n. hverdag';
  @override
  String recurOnWeekdays(String rule, String days) => '$rule på $days';
  @override
  String recurNthWeekday(String rule, int nth, int weekday) {
    final i = nth == -1 ? 4 : nth - 1;
    final ord = const ['1.', '2.', '3.', '4.', 'sidste'][i];
    return '$rule på den $ord ${weekdayNames[weekday - 1]}';
  }

  @override
  String recurFromDue(String rule) => '$rule fra forfaldsdatoen';
  @override
  String get todoRepeat => 'Gentag';
  @override
  String get todoRepeatNever => 'Aldrig';
  @override
  String get todoRepeatCustom => 'Tilpasset…';
  @override
  String get recurEvery => 'Hver';
  @override
  String get recurUnitDays => 'Dage';
  @override
  String get recurUnitWeeks => 'Uger';
  @override
  String get recurUnitMonths => 'Måneder';
  @override
  String get recurUnitYears => 'År';
  @override
  String get recurFromDueDate => 'Fra forfaldsdatoen';
  @override
  String get recurFromCompletion => 'Fra afslutning';

  @override
  String get settingsSectionDictionaries => 'Ordbøger';

  @override
  String get dictionariesIntro =>
      'Betydninger slås op i ordbøger, der ligger på denne enhed, én pr. '
      'sprog. Et opslag går aldrig online.';

  @override
  String get dictionariesInstalled => 'Installeret';

  @override
  String get dictionariesDownload => 'Download en ordbog';

  @override
  String get dictionariesSearchHint => 'Søg efter et sprog';

  @override
  String get dictionariesNoneInstalled => 'Ingen ordbog er installeret endnu.';

  @override
  String get dictionariesUnavailable =>
      'Der er endnu ingen ordbøger at downloade.';

  @override
  String get dictionariesNoMatch => 'Intet sprog matcher din søgning.';

  @override
  String get dictionariesAllInstalled =>
      'Alle tilgængelige ordbøger er installeret.';

  @override
  String dictionaryDefinitions(String language) => 'Definitioner: $language';

  @override
  String dictionaryServes(String languages) => 'Til $languages';

  @override
  String dictionaryDeleteTitle(String language) =>
      'Slet ordbogen for $language?';

  @override
  String dictionaryDeleteBody(String size) =>
      'Det frigør $size. Du kan downloade den igen.';

  @override
  String get dictionaryUnpacking => 'Pakker ud…';

  @override
  String dictionaryIndexing(int percent) => 'Opbygger indekset… $percent %';

  @override
  String dictionaryUnusable(String reason) => 'Kan ikke bruges: $reason';

  @override
  String dictionaryRemoveFailed(String language, String reason) =>
      'Ordbogen for $language kunne ikke slettes: $reason';

  @override
  String get dictionaryPdfLanguageTitle => 'Sproget i en PDF';

  @override
  String get dictionaryPdfLanguageNote =>
      'En PDF oplyser ikke, hvilket sprog den er på: bibliotekets første '
      'stavesprog bruges, indtil du ændrer det i betydningspanelet. Valget '
      'huskes for den fil.';

  @override
  String get dictionaryNotice =>
      'Ordbøgerne ligger i appens datamappe, ikke i biblioteket: de '
      'synkroniseres ikke og er ikke noter. En ordbogs indeks genopbygger '
      'sig selv, hvis det slettes.';

  @override
  String get dictionaryLicense =>
      'Tekster fra Wiktionary, CC BY-SA 4.0 og GFDL, udtrukket med '
      'wiktextract.';

  @override
  String dictionaryIndexFailed(String reason) =>
      'Indekset kunne ikke opbygges: $reason';

  // Look up (#1383).
  @override
  String get lookUpAction => 'Slå op';

  @override
  String get lookUpSelectWord => 'Markér et ord for at slå det op';

  @override
  String get lookUpCopy => 'Kopiér definitionen';

  @override
  String get lookUpAnnotate => 'Annotér med definitionen';

  @override
  String get lookUpLanguageTitle => 'Slå op i';

  @override
  String get lookUpBack => 'Tilbage til det forrige opslag';

  @override
  String lookUpFromForm(String form) => 'Fra »$form«';

  @override
  String lookUpFromFormTags(String form, String tags) => 'Fra »$form«, $tags';

  @override
  String lookUpFormOf(String tags, String lemma) => '$tags af »$lemma«';

  @override
  String lookUpFormOfPlain(String lemma) => 'Form af »$lemma«';

  @override
  String get lookUpForms => 'Former';

  @override
  String lookUpAlsoSpelled(String spelling) => 'Skrives også »$spelling«';

  @override
  String get lookUpDefinitionEnglish => 'Definition på engelsk';

  @override
  String get lookUpDidYouMean => 'Mente du';

  @override
  String get lookUpNearby => 'Nærliggende opslag';

  @override
  String lookUpNoDefinition(String language) => '$language · ingen definition';

  @override
  String lookUpNotFound(String language) =>
      'Ordbog: $language — ingen opslag på dette, og heller ingen form at '
      'udlede det fra.';

  @override
  String lookUpNoPack(String language) =>
      'Der er ingen ordbog på denne enhed: $language.';

  @override
  String lookUpDownloadPack(String language, String size) =>
      'Download: $language · $size';

  @override
  String get lookUpOrChangeLanguage => 'eller skift sprog';

  @override
  String lookUpNoPackOffered(String language) =>
      'Ordbog: $language — kan endnu ikke downloades.';

  @override
  String lookUpUnavailable(String language) =>
      'Ordbog: $language — kan ikke bruges.';

  @override
  String get lookUpOpenSettings => 'Åbn ordbøgerne i Indstillinger';

  @override
  Map<String, String> get lookUpGrammar => const {
    'noun': 'substantiv',
    'name': 'egennavn',
    'verb': 'verbum',
    'adj': 'adjektiv',
    'adv': 'adverbium',
    'pron': 'pronomen',
    'det': 'determinativ',
    'prep': 'præposition',
    'postp': 'postposition',
    'conj': 'konjunktion',
    'intj': 'interjektion',
    'num': 'numerale',
    'article': 'artikel',
    'particle': 'partikel',
    'prefix': 'præfiks',
    'suffix': 'suffiks',
    'phrase': 'frase',
    'proverb': 'ordsprog',
    'abbrev': 'forkortelse',
    'contraction': 'kontraktion',
    'masculine': 'hankøn',
    'feminine': 'hunkøn',
    'neuter': 'intetkøn',
    'common': 'fælleskøn',
    'singular': 'ental',
    'plural': 'flertal',
    'dual': 'dual',
    'first-person': 'første person',
    'second-person': 'anden person',
    'third-person': 'tredje person',
    'present': 'nutid',
    'past': 'datid',
    'future': 'fremtid',
    'imperfect': 'imperfektum',
    'preterite': 'præteritum',
    'participle': 'participium',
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
    'accusative': 'akkusativ',
    'genitive': 'genitiv',
    'dative': 'dativ',
    'definite': 'bestemt',
    'indefinite': 'ubestemt',
    'active': 'aktiv',
    'passive': 'passiv',
    'alternative': 'alternativ form',
  };

  @override
  String get shortcutReaderSection => "Læsning af bøger og PDF'er";

  @override
  String get diagramBuilderTitleFlowchart => 'Nyt rutediagram';
  @override
  String get diagramBuilderTitleSequence => 'Nyt sekvensdiagram';
  @override
  String get diagramBuilderTitlePie => 'Nyt cirkeldiagram';
  @override
  String get diagramBuilderTitleMindMap => 'Nyt mindmap';
  @override
  String get diagramBuilderEditTitleMindMap => 'Rediger mindmap';
  @override
  String diagramBuilderSummaryMindMap(int topics) => 'Mindmap. Emner: $topics.';
  @override
  String get diagramBuilderAddTopicUnder => 'Tilføj et emne under dette';
  @override
  String get diagramBuilderAddTopicBeside =>
      'Tilføj et emne ved siden af dette';
  @override
  String get diagramBuilderDeleteTopicTitle => 'Slet dette emne?';
  @override
  String diagramBuilderDeleteTopicBody(int count) =>
      'Når du sletter det, slettes også emnerne under det: $count.';
  @override
  String get diagramBuilderShapePlain => 'Ingen kontur';
  @override
  String get diagramBuilderShapeCloud => 'Sky';
  @override
  String get diagramBuilderShapeBang => 'Eksplosion';
  @override
  String get diagramBuilderTitleGantt => 'Nyt Gantt-diagram';
  @override
  String get diagramBuilderEditTitleGantt => 'Rediger Gantt-diagram';
  @override
  String diagramBuilderSummaryGantt(int tasks) =>
      'Gantt-diagram. Opgaver: $tasks.';
  @override
  String get diagramBuilderEmptyGantt =>
      'Tilføj en opgave for at se diagrammet.';
  @override
  String get diagramBuilderAddTask => 'Opgave';
  @override
  String get diagramBuilderAddTaskAfter => 'Tilføj en opgave efter denne';
  @override
  String get diagramBuilderTaskStarts => 'Starter';
  @override
  String get diagramBuilderTaskEnds => 'Slutter';
  @override
  String get diagramBuilderTaskPrevious => 'Når den forrige slutter';
  @override
  String get diagramBuilderTaskOnDate => 'På en dato';
  @override
  String diagramBuilderTaskUntil(String name) => 'Indtil start af: $name';
  @override
  String get diagramBuilderTaskLasts => 'Varer';
  @override
  String get diagramBuilderTaskHours => 'Timer';
  @override
  String get diagramBuilderTaskMinutes => 'Minutter';
  @override
  String diagramBuilderTaskDateInvalid(String format) =>
      'Skriv den som $format';
  @override
  String get diagramBuilderTaskProgress => 'Status';
  @override
  String get diagramBuilderTaskPlanned => 'Planlagt';
  @override
  String get diagramBuilderTaskActive => 'I gang';
  @override
  String get diagramBuilderTaskDone => 'Færdig';
  @override
  String get diagramBuilderTaskCritical => 'Kritisk';
  @override
  String get diagramBuilderTaskMilestone => 'Milepæl';
  @override
  String get diagramBuilderDaysOff => 'Fridage';
  @override
  String get diagramBuilderDayOff => 'Dato';
  @override
  String get diagramBuilderAxisFormat => 'Datoer på aksen';
  @override
  String get diagramBuilderTitleTimeline => 'Ny tidslinje';
  @override
  String get diagramBuilderEditTitleTimeline => 'Rediger tidslinje';
  @override
  String diagramBuilderSummaryTimeline(int periods, int events) =>
      'Tidslinje. Perioder: $periods. Begivenheder: $events.';
  @override
  String get diagramBuilderEmptyTimeline =>
      'Tilføj en periode for at se tidslinjen.';
  @override
  String get diagramBuilderAddPeriod => 'Periode';
  @override
  String get diagramBuilderDeletePeriodTitle => 'Slet denne periode?';
  @override
  String diagramBuilderDeletePeriodBody(int count) =>
      'Når du sletter den, slettes også dens begivenheder: $count.';
  @override
  String get diagramBuilderTitleState => 'Nyt tilstandsdiagram';
  @override
  String get diagramBuilderEditTitleState => 'Rediger tilstandsdiagram';
  @override
  String diagramBuilderSummaryState(int states, int arrows) =>
      'Tilstandsdiagram. Tilstande: $states. Pile: $arrows.';
  @override
  String get diagramBuilderEmptyState =>
      'Tilføj en tilstand for at se diagrammet.';
  @override
  String diagramBuilderStatesTab(int count) => 'Tilstande $count';
  @override
  String get diagramBuilderAddState => 'Tilstand';
  @override
  String get diagramBuilderAddStateAfter => 'Tilføj en tilstand efter denne';
  @override
  String get diagramBuilderAddStateBeside =>
      'Tilføj en tilstand ved siden af denne';
  @override
  String get diagramBuilderShapeStart => 'Start';
  @override
  String get diagramBuilderShapeEnd => 'Slut';
  @override
  String get diagramBuilderShapeFork => 'Deling eller samling';
  @override
  String get diagramBuilderNoStates =>
      'Ingen tilstande endnu. Tilføj en nedenfor.';
  @override
  String get diagramBuilderNoStateArrows =>
      'Ingen pile endnu. Forbind to tilstande med Pil.';
  @override
  String get diagramBuilderDeleteStateTitle => 'Slet denne tilstand?';
  @override
  String diagramBuilderGroupStates(int count) => 'Tilstande i den: $count';
  @override
  String get diagramBuilderNoStateGroups =>
      'Ingen grupper endnu. En gruppe er en tilstand, der rummer andre.';
  @override
  String diagramBuilderNoteOn(String name) => 'Note til: $name';
  @override
  String get diagramBuilderClose => 'Luk';
  @override
  String get diagramBuilderInsert => 'Indsæt';
  @override
  String get diagramBuilderDiscardTitle => 'Kassér dette diagram?';
  @override
  String get diagramBuilderDiscardBody =>
      'Det, du har lavet her, er endnu ikke i noten.';
  @override
  String get diagramBuilderDiscard => 'Kassér';
  @override
  String get diagramBuilderKeepEditing => 'Fortsæt redigering';
  @override
  String get diagramBuilderPreviewCaption =>
      'Tegnet af Niman, som det vil se ud i noten';
  @override
  String get diagramBuilderMermaidText => 'Mermaid-tekst';
  @override
  String get diagramBuilderFit => 'Tilpas til visning';
  @override
  String diagramBuilderSummaryFlowchart(int steps, int arrows) =>
      'Rutediagram. Trin: $steps. Pile: $arrows.';
  @override
  String diagramBuilderSummarySequence(int participants, int items) =>
      'Sekvensdiagram. Deltagere: $participants. Beskeder og noter: $items.';
  @override
  String diagramBuilderSummaryPie(int slices) =>
      'Cirkeldiagram. Stykker: $slices.';
  @override
  String get diagramBuilderEmptyFlowchart =>
      'Tilføj et trin for at se rutediagrammet.';
  @override
  String get diagramBuilderEmptySequence =>
      'Tilføj en deltager for at se diagrammet.';
  @override
  String get diagramBuilderEmptyPie =>
      'Tilføj et stykke med en værdi over nul for at se diagrammet.';
  @override
  String get diagramBuilderCannotDraw => 'Det kan ikke tegnes endnu.';
  @override
  String get diagramBuilderMore => 'Flere handlinger';
  @override
  String get diagramBuilderDragHandle => 'Træk for at ændre rækkefølgen';
  @override
  String get diagramBuilderLabel => 'Etiket';
  @override
  String get diagramBuilderText => 'Tekst';
  @override
  String get diagramBuilderFrom => 'Fra';
  @override
  String get diagramBuilderTo => 'Til';
  @override
  String get diagramBuilderTitle => 'Titel';
  @override
  String get diagramBuilderShowValues => 'Vis værdier';
  @override
  String get diagramBuilderSlices => 'Stykker';
  @override
  String diagramBuilderTotal(String total) => '$total i alt';
  @override
  String get diagramBuilderAddSlice => 'Stykke';
  @override
  String get diagramBuilderValue => 'Værdi';
  @override
  String get diagramBuilderValueDown => 'Sænk værdien';
  @override
  String get diagramBuilderValueUp => 'Øg værdien';
  @override
  String get diagramBuilderValueInvalid => 'Indtast et tal over nul';
  @override
  String get diagramBuilderDirection => 'Retning';
  @override
  String get diagramBuilderDirectionDown => 'Ned';
  @override
  String get diagramBuilderDirectionRight => 'Til højre';
  @override
  String get diagramBuilderDirectionUp => 'Op';
  @override
  String get diagramBuilderDirectionLeft => 'Til venstre';
  @override
  String diagramBuilderStepsTab(int count) => 'Trin $count';
  @override
  String diagramBuilderArrowsTab(int count) => 'Pile $count';
  @override
  String get diagramBuilderAddStep => 'Trin';
  @override
  String get diagramBuilderAddChoice => 'Valg';
  @override
  String get diagramBuilderAddArrow => 'Pil';
  @override
  String get diagramBuilderShape => 'Form';
  @override
  String get diagramBuilderShapeBox => 'Boks';
  @override
  String get diagramBuilderShapeRounded => 'Afrundet boks';
  @override
  String get diagramBuilderShapePill => 'Pille';
  @override
  String get diagramBuilderShapeChoice => 'Valg';
  @override
  String get diagramBuilderShapeCircle => 'Cirkel';
  @override
  String get diagramBuilderNoSteps => 'Ingen trin endnu. Tilføj et nedenfor.';
  @override
  String get diagramBuilderNoArrows =>
      'Ingen pile endnu. Forbind to trin med Pil.';
  @override
  String get diagramBuilderDeleteStepTitle => 'Slet dette trin?';
  @override
  String diagramBuilderDeleteStepBody(int arrows) =>
      'Når du sletter det, slettes også de pile, der rører det: $arrows.';
  @override
  String get diagramBuilderEdit => 'Rediger';
  @override
  String get diagramBuilderNewArrow => 'Ny pil';
  @override
  String get diagramBuilderEditArrow => 'Rediger pil';
  @override
  String get diagramBuilderSwap => 'Byt om på fra og til';
  @override
  String get diagramBuilderLine => 'Linje';
  @override
  String get diagramBuilderLineSolid => 'Fuld';
  @override
  String get diagramBuilderLineDotted => 'Prikket';
  @override
  String get diagramBuilderLineThick => 'Tyk';
  @override
  String get diagramBuilderLineHidden => 'Skjult';
  @override
  String get diagramBuilderEnds => 'Ender';
  @override
  String get diagramBuilderEndsArrow => 'Pil';
  @override
  String get diagramBuilderEndsBoth => 'Begge veje';
  @override
  String get diagramBuilderEndsNone => 'Ingen';
  @override
  String get diagramBuilderEndsCircle => 'Cirkel';
  @override
  String get diagramBuilderEndsCross => 'Kryds';
  @override
  String get diagramBuilderArrowAdd => 'Tilføj pil';
  @override
  String get diagramBuilderArrowSave => 'Gem';
  @override
  String get diagramBuilderAddAfter => 'Tilføj et trin efter dette';
  @override
  String get diagramBuilderAddBeside => 'Tilføj et trin ved siden af dette';

  @override
  String get diagramBuilderDrawingTab => 'Tegning';

  @override
  String get diagramBuilderListTab => 'Liste';

  @override
  String get diagramBuilderDragToConnect => 'Træk for at forbinde';

  @override
  String get diagramBuilderAddParticipantAfter =>
      'Tilføj en deltager efter denne';
  @override
  String get diagramBuilderShapeDoubleCircle => 'Dobbelt cirkel';
  @override
  String get diagramBuilderShapeSubroutine => 'Underproces';
  @override
  String get diagramBuilderShapeDatabase => 'Database';
  @override
  String get diagramBuilderShapeHexagon => 'Sekskant';
  @override
  String get diagramBuilderShapeFlag => 'Flag';
  @override
  String get diagramBuilderShapeParallelogram =>
      'Parallelogram, hælder til højre';
  @override
  String get diagramBuilderShapeParallelogramAlt =>
      'Parallelogram, hælder til venstre';
  @override
  String get diagramBuilderShapeTrapezoid => 'Trapez';
  @override
  String get diagramBuilderShapeTrapezoidAlt => 'Omvendt trapez';
  @override
  String get diagramBuilderColour => 'Farve';
  @override
  String get diagramBuilderColourNone => 'Ingen';
  @override
  String get diagramBuilderColourGrey => 'Grå';
  @override
  String get diagramBuilderColourRed => 'Rød';
  @override
  String get diagramBuilderColourOrange => 'Orange';
  @override
  String get diagramBuilderColourYellow => 'Gul';
  @override
  String get diagramBuilderColourGreen => 'Grøn';
  @override
  String get diagramBuilderColourTeal => 'Blågrøn';
  @override
  String get diagramBuilderColourBlue => 'Blå';
  @override
  String get diagramBuilderColourPurple => 'Lilla';
  @override
  String get diagramBuilderColourOther => 'Anden…';
  @override
  String get diagramBuilderColourCustom => 'Tilpasset';
  @override
  String diagramBuilderColourClass(String name) => 'Klasse: $name';
  @override
  String diagramBuilderGroupsTab(int count) => 'Grupper $count';
  @override
  String get diagramBuilderGroup => 'Gruppe';
  @override
  String get diagramBuilderGroupNone => 'Ingen gruppe';
  @override
  String get diagramBuilderGroupNew => 'Ny gruppe';
  @override
  String diagramBuilderGroupSteps(int count) => 'Trin i den: $count';
  @override
  String get diagramBuilderNoGroups =>
      'Ingen grupper endnu. En gruppe er en ramme med titel omkring nogle '
      'trin.';
  @override
  String get diagramBuilderDirectionAsChart => 'Samme som diagrammet';
  @override
  String get diagramBuilderRemoveGroupTitle => 'Fjern denne gruppe?';
  @override
  String diagramBuilderRemoveGroupBody(int arrows) =>
      'Indholdet bliver. De pile, der rører gruppen, fjernes også: $arrows.';
  @override
  String get diagramBuilderEmptyGroupTitle => 'Slet nogle pile?';
  @override
  String diagramBuilderEmptyGroupBody(int arrows) =>
      'En pil kan ikke røre en tom gruppe eller forbinde en gruppe med det, '
      'der er i den. Pile, der slettes: $arrows.';
  @override
  String get diagramBuilderKept => 'Beholdt som skrevet';
  @override
  String diagramBuilderKeptAfter(String name) => 'Efter: $name';
  @override
  String get diagramBuilderKeptAtStart => 'I starten';
  @override
  String get diagramBuilderBlock => 'Blok';
  @override
  String get diagramBuilderBlockAlt => 'Alternativer';
  @override
  String get diagramBuilderBlockOpt => 'Valgfri';
  @override
  String get diagramBuilderBlockLoop => 'Løkke';
  @override
  String get diagramBuilderBlockPar => 'Parallelt';
  @override
  String get diagramBuilderBlockCritical => 'Kritisk';
  @override
  String get diagramBuilderBlockBreak => 'Afbrydelse';
  @override
  String get diagramBuilderBlockRect => 'Farvet baggrund';
  @override
  String get diagramBuilderBlockSection => 'Afsnit';
  @override
  String get diagramBuilderBlockAddSection => 'Tilføj et afsnit';
  @override
  String diagramBuilderBlockEnd(String block) => 'Slut på blok: $block';
  @override
  String get diagramBuilderBlockWrap => 'Læg i en blok';
  @override
  String get diagramBuilderActivationStart => 'Bliver aktiv';
  @override
  String get diagramBuilderActivationEnd => 'Ikke længere aktiv';
  @override
  String get diagramBuilderActivity => 'Aktivitet';
  @override
  String get diagramBuilderActivityNone => 'Ingen ændring';
  @override
  String get diagramBuilderActivityReceiver => 'Modtageren bliver aktiv';
  @override
  String get diagramBuilderActivitySender => 'Afsenderen er ikke længere aktiv';
  @override
  String get diagramBuilderActivityStray =>
      'Den var ikke aktiv her, så andre Mermaid-apps afviser dette diagram.';
  @override
  String get diagramBuilderNumbering => 'Beskednumre';
  @override
  String get diagramBuilderNumberingOn => 'Vist herfra';
  @override
  String get diagramBuilderNumberingOff => 'Skjult herfra';
  @override
  String get diagramBuilderNumberingStart => 'Første nummer';
  @override
  String get diagramBuilderNumberingStep => 'Tæl med';
  @override
  String get diagramBuilderBox => 'Ramme';
  @override
  String get diagramBuilderBoxNone => 'Ingen ramme';
  @override
  String get diagramBuilderBoxNew => 'Ny ramme';
  @override
  String get diagramBuilderParticipants => 'Hvem deltager';
  @override
  String get diagramBuilderParticipant => 'Deltager';
  @override
  String get diagramBuilderActor => 'Aktør';
  @override
  String get diagramBuilderName => 'Navn';
  @override
  String get diagramBuilderMoveLeft => 'Flyt til venstre';
  @override
  String get diagramBuilderMoveRight => 'Flyt til højre';
  @override
  String get diagramBuilderRemoveParticipantTitle => 'Fjern denne deltager?';
  @override
  String diagramBuilderRemoveParticipantBody(int count) =>
      'Når du fjerner den, fjernes også de beskeder og noter, der nævner den: '
      '$count.';
  @override
  String get diagramBuilderRemove => 'Fjern';
  @override
  String get diagramBuilderMessages => 'Beskeder, i rækkefølge';
  @override
  String get diagramBuilderNoMessages => 'Ingen beskeder endnu.';
  @override
  String get diagramBuilderAddMessage => 'Besked';
  @override
  String get diagramBuilderAddNote => 'Note';
  @override
  String get diagramBuilderReply => 'Svar';
  @override
  String get diagramBuilderMessageKind => 'Pilestil';
  @override
  String get diagramBuilderMsgRequest => 'Anmodning';
  @override
  String get diagramBuilderMsgLine => 'Linje';
  @override
  String get diagramBuilderMsgDashedLine => 'Stiplet linje';
  @override
  String get diagramBuilderMsgCross => 'Kryds';
  @override
  String get diagramBuilderMsgDashedCross => 'Stiplet kryds';
  @override
  String get diagramBuilderMsgAsync => 'Asynkron';
  @override
  String get diagramBuilderMsgDashedAsync => 'Stiplet asynkron';
  @override
  String get diagramBuilderNotePlacement => 'Hvor';
  @override
  String get diagramBuilderNoteLeft => 'Til venstre for';
  @override
  String get diagramBuilderNoteRight => 'Til højre for';
  @override
  String get diagramBuilderNoteOver => 'Over';
  @override
  String get diagramBuilderNoteAcross => 'Hen til';
  @override
  String get diagramBuilderNoteAcrossNone => 'Kun én';

  @override
  String get diagramBuilderEditTitleFlowchart => 'Rediger rutediagram';
  @override
  String get diagramBuilderEditTitleSequence => 'Rediger sekvensdiagram';
  @override
  String get diagramBuilderEditTitlePie => 'Rediger cirkeldiagram';
  @override
  String get diagramBuilderSave => 'Gem';
  @override
  String get diagramEdit => 'Rediger diagram';
  @override
  String get diagramEditAsText => 'Rediger som tekst';
  @override
  String get diagramSaveImage => 'Gem som billede';
  @override
  String get diagramRefusedTitle => 'Dette diagram kan ikke redigeres her';
  @override
  String diagramRefusedLine(int line, String reason) => 'Linje $line: $reason';
  @override
  String get diagramRefusedTooLarge =>
      'Dette diagram har for mange rækker til at redigere komfortabelt her. '
      'Rediger det som tekst.';
  @override
  String get diagramRefusedNested =>
      'Dette diagram ligger i et citat eller en liste, hvor editoren ikke kan '
      'nå det. Rediger det som tekst.';
  @override
  String get diagramChangedTitle => 'Diagrammet er ændret';
  @override
  String get diagramChangedBody =>
      'Diagrammet i noten er ikke det, du åbnede: det er blevet ændret i '
      'mellemtiden. Hvis du gemmer, overskrives den ændring.';
  @override
  String get diagramChangedAddBelow => 'Tilføj nedenfor som nyt diagram';
  @override
  String get diagramIssueComment =>
      'Det har en kommentar (en linje, der starter med %%).';
  @override
  String get diagramIssueDirective => 'Det har et %%{ }%%-direktiv.';
  @override
  String get diagramIssueFrontMatter => 'Det har en front matter-blok (---).';
  @override
  String get diagramIssueStyling =>
      'Det har en stillinje, som editoren ikke kan knytte til det, den '
      'formaterer (class eller linkStyle).';
  @override
  String get diagramIssueSubgraph =>
      'Det har en subgraph, som editoren ikke kan beholde: en med et navn, '
      'der allerede er brugt, en tom med en pil til sig eller en retning uden '
      'for enhver subgraph.';
  @override
  String get diagramIssueBlock =>
      'Det har en else, and, option eller end, der ikke passer til sin blok.';
  @override
  String get diagramIssueGroup =>
      'Det har en box, der er tom, eller som rummer andet end deltagere side '
      'om side.';
  @override
  String get diagramIssueLifeline =>
      'En deltager oprettes eller fjernes undervejs (create eller destroy).';
  @override
  String get diagramIssueMetadata =>
      'Det har tilgængelighedstekst, som editoren ikke beholder.';
  @override
  String get diagramIssueEdge =>
      'En pil er skrevet i en stil, som editoren ikke tilbyder.';
  @override
  String get diagramIssueRepeatedDefinition =>
      'Noget er defineret to gange på to forskellige måder.';
  @override
  String get diagramIssueMessageArrow =>
      'En besked bruger en pil, som editoren ikke tilbyder.';
  @override
  String get diagramIssueNotePlacement =>
      'En note sidder på deltagere på en måde, som editoren ikke tilbyder.';
  @override
  String get diagramIssueIdentifier => 'Et id kan ikke beholdes, som det er.';
  @override
  String get diagramIssueValue =>
      'Et stykke har en værdi, der ikke er over nul.';
  @override
  String get diagramIssueUnknownStatement =>
      'Editoren kender ikke denne sætning.';
  @override
  String get diagramIssueSyntaxError => 'Mermaid kan ikke læse denne linje.';
  @override
  String get diagramIssueWrongKind =>
      'Der er ingen formular til denne slags diagram.';
  @override
  String get diagramIssueNotEquivalent =>
      'Editoren kunne ikke skrive dette diagram tilbage præcis, som det er '
      'tegnet.';
  @override
  String get commandNeedDiagramAtCaret =>
      'Kræver markøren i et cirkeldiagram, rutediagram eller sekvensdiagram';
  @override
  String get commandNeedReadsAloud => 'Kræver en enhed, der kan læse højt';

  // Comics (#1420).
  @override
  String comicPageOf(int page, int pages, int percent) =>
      'Side $page af $pages · $percent %';
  @override
  String comicPagesOf(int first, int last, int pages, int percent) =>
      'Side $first–$last af $pages · $percent %';
  @override
  String get comicLookTitle => 'Tegneseriernes udseende';
  @override
  String get comicMoreTooltip => 'Mere til denne tegneserie';
  @override
  String get comicProgressHint => 'Tryk eller træk for at gå til en side';
  @override
  String get comicAppliesTo => 'Gælder for';
  @override
  String get comicScopeThis => 'Denne tegneserie';
  @override
  String get comicScopeLibrary => 'Alle tegneserier i dette bibliotek';
  @override
  String get comicScopeDevice => 'Alle tegneserier åbnet udefra';
  @override
  String comicScopeThisHint(String name) => '$name: disse valg gælder kun her.';
  @override
  String get comicScopeLibraryHint =>
      'Udgangspunktet for hver tegneserie i dette bibliotek.';
  @override
  String get comicScopeDeviceHint =>
      'Udgangspunktet for hver tegneserie, der åbnes uden for et bibliotek, på '
      'denne enhed.';
  @override
  String get comicModeTitle => 'Læsning';
  @override
  String get comicModePages => 'Én side ad gangen';
  @override
  String get comicModeStream => 'Kontinuerlig strøm';
  @override
  String get comicWidthTitle => 'Sidernes bredde';
  @override
  String get comicWidthAutomatic => 'Automatisk';
  @override
  String get comicWidthCustom => 'Tilpasset';
  @override
  String get comicWidthWindow => 'Hele vinduet';
  @override
  String get comicWidthHint => 'På en smallere skærm fylder siderne den ud.';
  @override
  String get comicAxisTitle => 'Siderne vendes';
  @override
  String get comicAxisHorizontal => 'Vandret';
  @override
  String get comicAxisVertical => 'Lodret';
  @override
  String get comicDirectionTitle => 'Retning';
  @override
  String get comicDirectionLtr => 'Fra venstre mod højre';
  @override
  String get comicDirectionRtl => 'Fra højre mod venstre';
  @override
  String get comicSpreadsTitle => 'Opslag med to sider';
  @override
  String get comicSpreadsNever => 'Aldrig';
  @override
  String get comicSpreadsWide => 'På bred skærm';
  @override
  String get comicSpreadsAlways => 'Altid';
  @override
  String get comicCoverAloneTitle => 'Forsiden alene';
  @override
  String get comicCoverAloneHint =>
      'Flytter parrene én side, hvis dobbeltsiderne ikke passer sammen.';
  @override
  String get comicRecognisedManga => 'Genkendt som manga ud fra ComicInfo';
  @override
  String get comicRecognisedWebtoon => 'Genkendt som webtoon';
  @override
  String get comicRecognisedStrips => 'Siderne er lange strimler';
  @override
  String get comicUseLibraryLook => 'Brug bibliotekets udseende';
  @override
  String get comicUseDeviceLook =>
      'Brug udseendet for tegneserier åbnet udefra';
  @override
  String get comicLookSubtitle => 'Sider eller strøm, retning, tema';
  @override
  String comicPageLabel(int page) => 'Side $page';
  @override
  String get comicCopyAreaLink => 'Kopiér link til dette område';
  @override
  String get annotationPictureHint =>
      'Billedet kommer i noten, gemt i mappen til '
      'vedhæftninger, med linket tilbage hertil.';
  @override
  String get annotationPictureFailed =>
      'Der kunne ikke laves et billede til denne annotering.';

  // Shelf and catalogs (#1523).
  @override
  String get shelfCatalogs => 'Kataloger';
  @override
  String get shelfYourLibrary => 'dit bibliotek';
  @override
  String get featureOffCatalogs => 'Fra: kun bibliotekets egne bøger';
  @override
  String get shelfAddCatalog => 'Tilføj katalog';
  @override
  String get shelfNoCatalogs =>
      'Ingen kataloger endnu. Tilføj et for at gennemse dets bøger.';
  @override
  String get catalogEdit => 'Rediger';
  @override
  String get catalogEditTitle => 'Rediger katalog';
  @override
  String get catalogRemove => 'Fjern';
  @override
  String catalogRemoveTitle(String name) => 'Fjern “$name”?';
  @override
  String get catalogRemoveBody =>
      'Kataloget fjernes fra biblioteket på alle enheder, og dets adgangskode '
      'fra denne. Bøger, der allerede er hentet, bliver.';
  @override
  String get catalogAddressLabel => 'Katalogets adresse';
  @override
  String get catalogName => 'Navn';
  @override
  String get catalogPasswordNote =>
      'Adgangskoden bliver på denne enhed, i systemets sikre lager. '
      'Katalogets navn, adresse og bruger følger med biblioteket: andre '
      'enheder spørger kun om adgangskoden.';
  @override
  String get catalogTry => 'Prøv';
  @override
  String get catalogAdd => 'Tilføj';
  @override
  String get catalogPlainWarning =>
      'Adressen er http://: adgangskoden og bøgerne sendes ukrypteret. Det er '
      'i orden på et hjemmenetværk eller via VPN.';
  @override
  String catalogFound(String title) => 'OPDS-katalog “$title”.';
  @override
  String catalogFoundAccount(String title) =>
      'OPDS-katalog “$title”. Det kræver bruger og adgangskode.';
  @override
  String get catalogNeedsCredentials =>
      'Kataloget kræver bruger og adgangskode.';
  @override
  String get catalogCredentialsRefused =>
      'Kataloget accepterede ikke denne bruger og adgangskode.';
  @override
  String get catalogNotOpds => 'Adressen svarer, men ikke med et OPDS-katalog.';
  @override
  String get catalogNotFound => 'Der er intet på denne adresse.';
  @override
  String get catalogUnreachable => 'Kataloget kunne ikke nås.';
  @override
  String get catalogAddressEmpty => 'Skriv katalogets adresse.';
  @override
  String get catalogAddressScheme =>
      'Adressen skal begynde med http:// eller https://.';
  @override
  String get catalogAddressCredentials =>
      'Skriv ikke bruger og adgangskode i adressen: de har deres egne felter.';
  @override
  String get catalogAddressInvalid => 'Det er ikke en webadresse.';
  @override
  String catalogPasswordTitle(String name) => 'Adgangskode til “$name”';
  @override
  String catalogPasswordPrompt(String user) =>
      'Denne enhed har endnu ingen adgangskode til $user. Den bliver her, i '
      'systemets sikre lager.';
  @override
  String get catalogEnterPassword => 'Indtast adgangskode';
  @override
  String get catalogBack => 'Tilbage';
  @override
  String get catalogSearchHint => 'Søg i kataloget';
  @override
  String get catalogEmpty => 'Der er intet her.';
  @override
  String get catalogMoreFailed => 'Næste side kunne ikke indlæses.';
  @override
  String get catalogStateDrm => 'Beskyttet af DRM: Niman kan ikke åbne den';
  @override
  String get catalogStateNoFormat => 'Intet format, som Niman kan åbne';
  @override
  String catalogDownloading(String percent) => 'Henter $percent %';
  @override
  String get catalogDownloadingUnknown => 'Henter…';
  @override
  String get catalogFormats => 'Format';
  @override
  String get catalogFormatNoOpen => 'åbnes ikke i Niman';
  @override
  String catalogFromCatalog(String name) => 'Fra kataloget $name';
  @override
  String get catalogDownloadIntoLibrary => 'Hent til biblioteket';
  @override
  String get tabShelf => 'Bøger';
  @override
  String get shelfInLibrary => 'I biblioteket';
  @override
  String shelfFromCatalog(String name) => 'fra $name';
  @override
  String get shelfFromACatalog => 'fra et katalog';
  @override
  String get shelfReading => 'I gang med at læse';
  @override
  String get shelfAll => 'Alle';
  @override
  String get shelfFound => 'Fundet';
  @override
  String get shelfUnread => 'Ulæste';
  @override
  String get shelfRead => 'Læste';
  @override
  String get shelfComics => 'Tegneserier';
  @override
  String get shelfKind => 'Format';
  @override
  String get shelfState => 'Læsestatus';
  @override
  String get shelfRating => 'Vurdering';
  @override
  String get shelfRatingAny => 'Enhver vurdering';
  @override
  String get shelfRated => 'Med vurdering';
  @override
  String get shelfUnrated => 'Uden vurdering';
  @override
  String shelfStarsAtLeast(int stars) => '$stars stjerner eller flere';
  @override
  String shelfStars(int stars) => '$stars af 5 stjerner';

  @override
  String shelfChapters(int count) => '$count kap.';
  @override
  String get shelfWithReview => 'Med anmeldelse';
  @override
  String get shelfWithHighlights => 'Med fremhævninger';
  @override
  String get shelfOrigin => 'Oprindelse';
  @override
  String get shelfOriginAny => 'Enhver oprindelse';
  @override
  String get shelfInFolderOnly => 'Kun i mappen';
  @override
  String get shelfAuthor => 'Forfatter';
  @override
  String get shelfAuthorAny => 'Enhver forfatter';
  @override
  String get shelfSeries => 'Serie';
  @override
  String get shelfSeriesAny => 'Enhver serie';
  @override
  String get shelfFindName => 'Find et navn';
  @override
  String get shelfYourRating => 'Din bedømmelse';
  @override
  String get shelfRatingHint =>
      'Tryk på den valgte stjerne igen for at fjerne den';
  @override
  String get shelfReview => 'Anmeldelse';
  @override
  String get shelfReviewHint => 'Hvad synes du om den?';
  @override
  String get shelfReviewWhere => 'Gemmes øverst i bogens annotationsnote';
  @override
  String shelfReadOn(String date) => 'Læst den $date';
  @override
  String get shelfMarkRead => 'Markér som læst';
  @override
  String get shelfMarkUnread => 'Markér som ulæst';
  @override
  String get shelfReadAgain => 'Læs igen fra begyndelsen';
  @override
  String get shelfBookDetails => 'Om bogen';
  @override
  String get shelfVerdictFailed => 'Bogens note kunne ikke skrives';
  @override
  String get shelfSaveCopy => 'Gem en kopi…';
  @override
  String shelfBatchFailed(int failed, int total) =>
      'Mislykkedes for $failed af $total bøger';
  @override
  String get shelfTrashOff =>
      'Affaldet er slået fra: en bog slettet her kunne ikke hentes tilbage';
  @override
  String get shelfOpenPlace => 'Åbn stedet';
  @override
  String get shelfSearch => 'Søg i bøgerne';
  @override
  String get shelfSearchHint => 'Titel eller forfatter';
  @override
  String get shelfSort => 'Sortér efter';
  @override
  String get shelfSortLastRead => 'Sidst læst';
  @override
  String get shelfSortUnread => 'Ulæste først';
  @override
  String get shelfSortTitle => 'Titel';
  @override
  String get shelfSortAdded => 'Dato for tilføjelse';
  @override
  String get shelfSortChapters => 'Kapitler';
  @override
  String get shelfFilters => 'Filtre';
  @override
  String get shelfClearFilters => 'Ryd filtre';
  @override
  String get shelfNoBooks =>
      'Der er ingen bøger endnu. Bibliotekets EPUB-filer, PDF-filer og '
      'tegneserier vises her.';
  @override
  String get shelfNoMatch => 'Ingen bøger matcher disse filtre.';
  @override
  String get shelfLoadFailed => 'Bøgerne kunne ikke læses.';
  @override
  String get catalogStorageFull => 'Der er ikke mere plads på enheden.';
  @override
  String get catalogStorageFailed => 'Bibliotekets mappe kan ikke skrives til.';
  @override
  String get catalogDownloadNotBook => 'Kataloget sendte ikke en bog.';
  @override
  String catalogDownloadFailed(String title, String reason) =>
      '“$title” blev ikke hentet. $reason';
  @override
  String get booksFolderDefault => 'Bøger';
  @override
  String get unknownAuthorFolder => 'Ukendt forfatter';
  @override
  String get catalogDownloadFolderTitle => 'Mappe til hentede bøger';
  @override
  String get catalogDownloadFolderHint =>
      'Bøgerne lægges her, i en mappe for hver forfatter.';
  @override
  String get catalogReadOnline => 'Læs online';
  @override
  String get catalogPageNotPicture => 'Kataloget sendte ikke et billede.';
  @override
  String get catalogPagesNotListed =>
      'Kataloget sendte ikke en liste over denne tegneseries sider.';
  @override
  String get catalogPublicTitle => 'Offentlige kataloger';
  @override
  String get catalogPublicAdded => 'Tilføjet';
  @override
  String get catalogPublicGutenberg =>
      'Gratis bøger i det offentlige domæne, på mange sprog';
  @override
  String get catalogPublicTextos => 'Gratis litterære klassikere på spansk';
  @override
  String get catalogPublicWolneLektury =>
      'Gratis polsk litteratur og skolelæsning';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertFormat => 'Format';
  @override
  String get convertHow => 'Hvordan';
  @override
  String get convertWhere => 'Hvor';
  @override
  String get convertHowBooks => 'Hvordan, for bøgerne';
  @override
  String get convertHowFile => 'Én fil pr. note';
  @override
  String get convertHowFileDetail => 'Undermapper bevares';
  @override
  String get convertHowBook => 'Én bog';
  @override
  String get convertHowBookDetail => 'Hver note er et kapitel';
  @override
  String get convertHowZip => 'Alt i én zip-fil';
  @override
  String get convertHowZipDetail => 'Én fil at sende';
  @override
  String get convertHowOnePdf => 'Én PDF';
  @override
  String get convertHowOnePdfDetail =>
      'Hver note på en ny side, først en indholdsfortegnelse';
  @override
  String get convertReasonPdfTooLarge =>
      'Noterne er for store til én PDF. Lav en zip.';
  @override
  String get convertPerChapterBooks => 'En mappe til hver bog';
  @override
  String get convertWhereOutsideFiles => 'I en ny mappe, et sted du vælger';
  @override
  String get convertWhereOutsideMixed =>
      'Kun noternes filer; bøger og sider bliver til noter i biblioteket';
  @override
  String convertWhereLibraryAt(String folder) =>
      'I $folder · tryk for at ændre';
  @override
  String get convertWhereBeside => 'Ved siden af originalerne';
  @override
  String get convertWhereBesideDetail => 'Hvert resultat ved siden af sin fil';
  @override
  String convertLeftOut(String names) => 'Intet at konvertere, udeladt: $names';
  @override
  String convertKindNotes(int n) => 'Noter: $n';
  @override
  String convertKindBooks(int n) => 'Bøger: $n';
  @override
  String convertKindPages(int n) => 'Websider: $n';
  @override
  String get convertOriginalsStay => 'Originalerne bliver, hvor de er.';
  @override
  String get convertCounting => 'Tæller noterne…';
  @override
  String get convertNoNotes => 'Her er ingen note at konvertere.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertReasonUnreadable => 'Filen kunne ikke læses.';
  @override
  String get convertReasonPrint => 'Siden kunne ikke udskrives.';
  @override
  String get convertReasonOther => 'Noget gik galt med denne fil.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertStop => 'Stop';
  @override
  String get convertStopping => 'Stopper…';
  @override
  String get convertPaused => 'På pause, mens appen er i baggrunden';
  @override
  String get convertPreparing => 'Forbereder…';
  @override
  String get convertBusy => 'En anden konvertering kører allerede.';
  @override
  String get convertReportDone => 'Konvertering færdig';
  @override
  String get convertReportProblems => 'Nogle filer blev ikke konverteret';
  @override
  String get convertReportStopped => 'Konvertering stoppet';
  @override
  String get convertReportNone => 'Intet blev konverteret';
  @override
  String convertReportConverted(int n) => 'Konverteret: $n';
  @override
  String convertReportIn(String place) => 'I $place';
  @override
  String convertReportFailed(int n) => 'Ikke konverteret: $n';
  @override
  String convertReportNotReached(int n) => 'Ikke nået: $n';
  @override
  String get convertReportDiskFull =>
      'Disken er fuld, så resten blev ikke konverteret.';
  @override
  String get convertReportNoEngine =>
      'PDF-printeren er væk, så resten blev ikke konverteret.';
  @override
  String get convertClose => 'Luk';
  @override
  String get convertNeedsLibrary => 'Åbn et bibliotek for at konvertere filer.';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String convertFailed(Object error) => 'Konvertering mislykkedes: $error';

  // Convert: its dialog, its run and its report (#1548).
  @override
  String get convertCommand => 'Konvertér…';
  @override
  String get convertLibraryCommand => 'Konvertér bibliotek…';
  @override
  String get convertBookCommand => 'Konvertér en bog…';
  @override
  String get convertPageCommand => 'Konvertér en webside…';

  // The attachment manager (#1580).
  @override
  String get attachmentsTitle => 'Vedhæftninger';
  @override
  String get attachmentsManage => 'Administrer vedhæftninger';
  @override
  String get attachmentsManageSubtitle =>
      'Alle bibliotekets filer med størrelse og de noter, der bruger dem';
  @override
  String attachmentsSummary(int count, String size) =>
      count == 1 ? '$count fil, $size' : '$count filer, $size';
  @override
  String get attachmentsNone => 'Ingen vedhæftninger endnu';
  @override
  String get attachmentsImages => 'Billeder';
  @override
  String get attachmentsAudio => 'Lyd';
  @override
  String get attachmentsDocuments => 'Dokumenter';
  @override
  String get attachmentsOther => 'Andet';
  @override
  String get attachmentsUnused => 'Ubrugte';
  @override
  String get attachmentsDuplicates => 'Dubletter';
  @override
  String attachmentUsedIn(int notes) =>
      notes == 1 ? 'Brugt i $notes note' : 'Brugt i $notes noter';
  @override
  String attachmentNotes(int notes) =>
      notes == 1 ? '$notes note' : '$notes noter';
  @override
  String get attachmentNotUsed => 'Ikke brugt';
  @override
  String attachmentsUnusedSummary(int count, String size) =>
      count == 1 ? '$count ubrugt fil, $size' : '$count ubrugte filer, $size';
  @override
  String get attachmentsUnusedNone => 'Alle filer er i brug';
  @override
  String get attachmentsUnusedWait =>
      'Biblioteket læses stadig. Ubrugte filer vises, når det er færdigt.';
  @override
  String get attachmentsUnusedBooks =>
      'Bøger, PDF-filer og tegneserier vises aldrig her.';
  @override
  String get attachmentNoUse => 'Ingen brug fundet';
  @override
  String get attachmentsCheckFirst => 'Tjek først';
  @override
  String get attachmentsCheckFirstHint =>
      'Intet link peger hertil, men navnet står i teksten i en note.';
  @override
  String attachmentNamedIn(String note) => 'Nævnt i $note';
  @override
  String get attachmentNamedInTrash => 'Nævnt i en note i affald';
  @override
  String attachmentsTrashed(int count) => 'Flyttet til affald: $count';
  @override
  String attachmentsDeleteTitle(int count, String size) => count == 1
      ? 'Slet $count fil for altid ($size)?'
      : 'Slet $count filer for altid ($size)?';
  @override
  String get attachmentsDeleteBody =>
      'Affaldet er slået fra i dette bibliotek, så de kan ikke hentes '
      'tilbage. Ældre versioner af noterne bliver ikke tjekket: en af dem '
      'kan stadig nævne dem.';
  @override
  String attachmentsKept(int count) =>
      'Beholdt, fordi noget bruger dem: $count';
  @override
  String get attachmentsNotSaved =>
      'En åben note kunne ikke gemmes, så intet blev flyttet.';
  @override
  String attachmentsDuplicatesSummary(int groups, String size) => groups == 1
      ? '$groups gruppe, $size at spare'
      : '$groups grupper, $size at spare';
  @override
  String get attachmentsDuplicatesHint =>
      'Filer af samme størrelse læses og sammenlignes.';
  @override
  String get attachmentsDuplicatesFind => 'Find dubletter';
  @override
  String attachmentsDuplicatesReading(int done, int total) =>
      'Læser filer: $done af $total';
  @override
  String get attachmentsDuplicatesNone => 'Ingen fil findes to gange';
  @override
  String attachmentIdentical(int count, String size) =>
      '$count identiske filer, $size hver';
  @override
  String get attachmentKeepOne => 'Behold én';
  @override
  String get attachmentsKeepOneHint =>
      'De noter, der bruger de andre kopier, peger fremover på den, du '
      'beholder, og kopierne flyttes til affald.';
  @override
  String get attachmentsStayTitle => 'Nogle kopier bliver';
  @override
  String get attachmentUsedElsewhere => 'Brugt uden for noterne';
  @override
  String get attachmentNameUnsure => 'Navnet kan ikke søges frem';
  @override
  String get attachmentsUnusedUnread =>
      'Ikke alle filer kunne læses, så det kan ikke afgøres, hvilke der er '
      'ubrugte. Intet blev flyttet.';
  @override
  String attachmentFrees(String size) => 'Frigør $size';
  @override
  String get attachmentStayLink => 'Et link til filen kunne ikke ændres';
  @override
  String get attachmentStayNamed => 'En tekst indeholder stadig navnet';
  @override
  String get attachmentStayChanged => 'Det er ikke længere den samme fil';
  @override
  String get attachmentStayFile => 'Filen kunne ikke flyttes';
  @override
  String attachmentsUndoLeft(int count) => 'Kunne ikke gendannes: $count';
  @override
  String attachmentsUnread(int count) => 'Kunne ikke læses: $count';

  @override
  String get renameRulesTitle => 'Omdøb med regler';

  @override
  String get renameRulesHint => 'Reglerne anvendes oppefra og ned.';

  @override
  String get renameRulesRecipe => 'Opskrift';

  @override
  String get renameRulesRecipeDateFirst => 'Dato først';

  @override
  String get renameRulesRecipeNumbered => 'Nummereret i rækkefølge';

  @override
  String get renameRulesRecipeAuthorFirst => 'Forfatter først';

  @override
  String get renameRulesRecipeNone => 'Ingen regler';

  @override
  String get renameRulesRecipeSave => 'Gem som opskrift';

  @override
  String get renameRulesRecipeDelete => 'Slet opskriften';

  @override
  String get renameRulesRuleClean => 'Ryd op';

  @override
  String get renameRulesRuleDate => 'Dato';

  @override
  String get renameRulesRuleCase => 'Store bogstaver';

  @override
  String get renameRulesRuleNumber => 'Nummerering';

  @override
  String get renameRulesCleanUnderscores => 'Understreger til mellemrum';

  @override
  String get renameRulesCleanSpaces => 'Overflødige mellemrum';

  @override
  String get renameRulesCleanCopies => 'Kopiers “(1)”';

  @override
  String get renameRulesCleanAccents => 'Accenter';

  @override
  String get renameRulesDateFormat => 'Skriv den sådan';

  @override
  String get renameRulesDateNone => 'Fjern den';

  @override
  String get renameRulesPlace => 'Hvor';

  @override
  String get renameRulesPlaceStart => 'I begyndelsen';

  @override
  String get renameRulesPlaceEnd => 'Til sidst';

  @override
  String get renameRulesPlaceStay => 'Hvor den er';

  @override
  String get renameRulesCaseSentence => 'Første bogstav stort';

  @override
  String get renameRulesCaseTitle => 'Hvert Ord Med Stort';

  @override
  String get renameRulesCaseLower => 'alt med småt';

  @override
  String get renameRulesCaseUpper => 'ALT MED STORT';

  @override
  String get renameRulesFindBroken =>
      'Udtrykket er ikke færdigt: reglen venter.';

  @override
  String get renameRulesTooSlow => 'Udtrykket tager for lang tid: ret det.';

  @override
  String get renameRulesNumberFrom => 'Start fra';

  @override
  String get renameRulesNumberDigits => 'Cifre';

  @override
  String get renameRulesTwins => 'Hvis to filer ville få samme navn';

  @override
  String get renameRulesTwinsNumber => 'Tilføj 2, 3…';

  @override
  String get renameRulesTwinsLeave => 'Behold det gamle navn';

  @override
  String get renameRulesTwinNumbered => 'Navn optaget: nummereret';

  @override
  String get renameRulesTwinLeft => 'Navn optaget: uændret';

  @override
  String renameRulesLinksFollow(int count) => 'Links, der følger med: $count';

  @override
  String get renameRulesNothing => 'Ingen navne ændres';

  @override
  String renameRulesDone(int count) => 'Omdøbt: $count';

  @override
  String get renameRulesUndoAll => 'Fortryd alt';

  @override
  String get renameRulesUndone => 'Navnene er som før.';

  @override
  String get renameRulesRules => 'Regler';

  @override
  String get renameRulesExample => 'Ud fra et eksempel';

  @override
  String get renameRulesExampleHint =>
      'Skriv et navn, som du vil have det: Niman finder reglerne, der '
      'giver det.';

  @override
  String get renameRulesExampleAnother => 'Et eksempel mere';

  @override
  String get renameRulesExampleFound => 'Fundne regler';

  @override
  String get renameRulesExampleNone =>
      'Ingen regel giver dette navn: det gælder kun denne fil.';

  @override
  String get renameRulesExampleEdit => 'Rediger reglerne';

  @override
  String get renameRulesEmpty =>
      'Ingen regel: vælg en opskrift, eller tilføj en.';

  // The sync server and the encryption on the device.
  @override
  String get srvBackend => 'Niman-server';
  @override
  String get srvPreview =>
      'Niman-serveren er ny: Den virker, men er stadig under afprøvning. Dine '
      'filer bliver som altid på hver enhed; gem en sikkerhedskopi af dem.';
  @override
  String get srvAddress => 'Adresse eller link';
  @override
  String get srvAddressAbout =>
      'Adressen på din egen server eller et link, du har fået: en invitation '
      'eller et, der er lavet på en anden af dine enheder.';
  @override
  String get srvContinue => 'Fortsæt';
  @override
  String get srvSetupAbout =>
      'Denne server er ny. Da den startede, viste den en opsætningskode: Den, '
      'der indtaster koden, ejer serveren.';
  @override
  String get srvSetupCode => 'Opsætningskode';
  @override
  String get srvYourName => 'Dit navn, som andre ser det';
  @override
  String get srvRecoverAbout =>
      'Denne server er allerede i brug. For at komme ind med denne enhed skal '
      'du lave et link på en anden af dine enheder (Synkronisering, “Dine '
      'enheder”, “Tilføj en enhed”) eller indtaste din gendannelseskode her.';
  @override
  String srvInvited(String from, String title) =>
      '$from deler “$title” med dig';
  @override
  String get srvJoinMerges =>
      'Det, der er i dette bibliotek, og det, der er på serveren, bliver til '
      'ét. Intet slettes: Hvor en fil er forskellig, vælger du.';
  @override
  String get srvChooseLibrary => 'Hvilket bibliotek';
  @override
  String get srvNewLibrary => 'Dette bibliotek, nyt på serveren';
  @override
  String srvCopiedLibrary(String path) =>
      'En kopi af biblioteket, som det var: $path';
  @override
  String get srvRecoveryTitle => 'Gendannelseskode';
  @override
  String get srvRecoveryBody =>
      'Dine noter er krypterede, og serveren kan ikke åbne dem. Hvis du '
      'mister alle dine enheder, er denne kode den eneste vej tilbage. Skriv '
      'den på papir; den, der har koden, kan læse alt.';
  @override
  String get srvRecoveryKept => 'Jeg har skrevet den ned';
  @override
  String get srvRecoveryAbout =>
      'Den eneste vej tilbage, hvis du mister alle dine enheder';
  @override
  String get srvRecoveryMissing =>
      'Ikke skrevet ned endnu: Uden den mister du det, der er på serveren, '
      'hvis du mister dine enheder';
  @override
  String get srvLinkQr => 'Linket som QR-kode';
  @override
  String get srvRoleOwner => 'Ejer';
  @override
  String get srvRoleOwnerAbout =>
      'Læser, skriver og bestemmer, hvem der ellers er med';
  @override
  String get srvRoleEditor => 'Kan skrive';
  @override
  String get srvRoleEditorAbout => 'Læser og ændrer alt';
  @override
  String get srvRoleReader => 'Kan læse';
  @override
  String get srvRoleReaderAbout => 'Læser og kan ikke ændre noget';
  @override
  String get srvPeople => 'Personer';
  @override
  String srvYou(String name) => '$name (dig)';
  @override
  String get srvThroughLibrary => 'fra biblioteket';
  @override
  String get srvInvite => 'Inviter nogen';
  @override
  String get srvInviteAbout => 'Et link til én person, gyldigt i tre dage';
  @override
  String get srvInviteRole => 'Hvad må personen?';
  @override
  String srvInviteTitle(String title) => 'Invitation til “$title”';
  @override
  String get srvInviteBody =>
      'Send dette link til én person: Det virker én gang inden for tre dage. '
      'Personen indsætter det i Niman under Synkronisering, Niman-server.';
  @override
  String get srvChangeRole => 'Skift, hvad personen må';
  @override
  String srvRemovePersonTitle(String name) => 'Fjern $name?';
  @override
  String get srvRemovePersonBody =>
      'Fra nu af modtager personen intet nyt. Det, der allerede er på '
      'personens enheder, bliver der.';
  @override
  String get srvLeave => 'Forlad dette bibliotek';
  @override
  String get srvLeaveAbout =>
      'Det synkroniseres ikke længere med denne enhed. Dine filer her bliver.';
  @override
  String get srvDevices => 'Dine enheder';
  @override
  String get srvDevicesAbout => 'Tilføj en til, eller fjern en, du har mistet';
  @override
  String get srvThisDevice => 'Denne enhed';
  @override
  String get srvUnnamedDevice => 'En enhed uden navn';
  @override
  String srvSeen(String when) => 'Sidst her: $when';
  @override
  String get srvAddDevice => 'Tilføj en enhed';
  @override
  String get srvAddDeviceAbout =>
      'Et link til en anden af dine enheder, gyldigt i en halv time';
  @override
  String get srvAddDeviceBody =>
      'Åbn Niman på den anden enhed under Synkronisering, Niman-server, og '
      'indsæt dette link, eller ret kameraet mod det. Det giver adgang til '
      'alt, hvad du har på serveren: Send det ikke til nogen.';
  @override
  String get srvRemoveDevice => 'Fjern denne enhed';
  @override
  String get srvRemoveDeviceBody =>
      'Den kan ikke længere synkronisere, og dine nøgler skiftes. Du får en '
      'ny gendannelseskode: Den gamle holder op med at virke.';
  @override
  String get srvConnected => 'Forbundet';
  @override
  String get srvNotConnected => 'Ikke forbundet';
  @override
  String get srvSharedFolder => 'Delt mappe';
  @override
  String get srvSharedNote => 'Delt note';
  @override
  String get srvShareAction => 'Del…';
  @override
  String get srvShare => 'Del';
  @override
  String srvShareTitle(String name) => 'Del “$name”?';
  @override
  String get srvShareFolderBody =>
      'Den bliver, hvor den er i dit bibliotek, med alt indeni. Derefter '
      'inviterer du personer, hver til at læse eller til at skrive.';
  @override
  String get srvShareNoteBody =>
      'Den bliver, hvor den er i dit bibliotek, og de billeder, den viser, '
      'følger med. Derefter inviterer du personer, hver til at læse eller til '
      'at skrive.';
  @override
  String get srvUnshare => 'Stop deling';
  @override
  String get srvUnshareAbout =>
      'Alle andre mister adgangen; det, de allerede har på deres enheder, '
      'bliver der. I dit bibliotek ændres intet.';
  @override
  String get srvPage => 'Serverens side';
  @override
  String get srvPageAbout =>
      'Serverens status, statistik og indstillinger i browseren';
  @override
  String get srvLiveTitle => 'Skriv sammen live';
  @override
  String get srvLiveAbout =>
      'Når en note er åben to steder, ser hver den andens bogstaver og markør';
  @override
  String srvLiveWith(String names) => 'Her nu: $names';
  @override
  String get srvReadOnly => 'Du kan læse denne note, men ikke ændre den';
  @override
  String get srvPlainTitle => 'Læsbar kopi på serveren';
  @override
  String get srvPlainAbout =>
      'Serveren skriver også filerne i en mappe, så de kan åbnes og '
      'sikkerhedskopieres. Den, der driver serveren, kan læse dem.';
  @override
  String get srvPlainOff =>
      'Mappen slettes fra serveren, og biblioteket får en ny nøgle.';
  @override
  String get srvVersions => 'På serveren';
  @override
  String get srvVersionsAbout => 'Versioner fra alle enheder';
  @override
  String get srvDeleted => 'Slettet på serveren';
  @override
  String get srvDeletedAbout =>
      'Filer slettet fra en hvilken som helst enhed, klar til at hente tilbage';
  @override
  String srvRestored(String path) => 'Gendannet: $path';
  @override
  String get srvEraseBody =>
      'Filen og alle dens versioner slettes fra serveren, og ingen kan hente '
      'dem tilbage.';
  @override
  String get srvNothing => 'Intet her';
  @override
  String get srvErrorOffline => 'Serveren svarer ikke.';
  @override
  String get srvErrorNoAccount =>
      'Serveren kender ikke denne enhed eller gør det ikke længere.';
  @override
  String get srvErrorLinkGone =>
      'Dette link er allerede brugt eller for gammelt. Bed om et nyt.';
  @override
  String get srvErrorWrongCode =>
      'Denne kode er ikke gyldig eller er det ikke længere.';
  @override
  String get srvErrorWrongRecovery =>
      'Dette er ikke en gendannelseskode til denne server.';
  @override
  String get srvErrorAlreadySetUp => 'Denne server har allerede en ejer.';
  @override
  String get srvErrorAlreadyIn => 'Du er allerede med.';
  @override
  String get srvErrorLastOwner =>
      'Der skal være mindst én ejer. Gør først en anden til ejer.';
  @override
  String get srvErrorCreating =>
      'På denne server må kun ejeren tilføje biblioteker. Bed om en '
      'invitation.';
  @override
  String get srvErrorFull => 'Biblioteket har ikke mere plads på serveren.';
  @override
  String get srvErrorSharedAlready =>
      'Noget i det er allerede delt. Stop delingen af det først.';
  @override
  String get srvErrorRights => 'Det må du ikke her.';
  @override
  String get srvErrorVersion =>
      'Appens og serverens versioner er for langt fra hinanden. Opdater den '
      'ældste.';
  @override
  String get srvErrorNotAServer =>
      'Der er ingen Niman-server på denne adresse.';
  @override
  String srvErrorOther(String why) => 'Det lykkedes ikke: $why';
  @override
  String get sealTitle => 'Kryptering på denne enhed';
  @override
  String get sealAbout =>
      'Filerne i dette bibliotek er krypteret på denne enhed, og kun Niman '
      'åbner dem med en adgangskode.';
  @override
  String get sealAboutOthers =>
      'Andre programmer kan ikke længere åbne dem her, og navnene på filer og '
      'mapper kan stadig læses. Dine andre enheder og serveren ændres ikke.';
  @override
  String get sealAboutForget =>
      'Uden adgangskoden kan ingen åbne disse filer igen. Skriv den ned.';
  @override
  String get sealAboutLess =>
      'Widgets viser intet fra dette bibliotek, og påmindelser siger ikke, '
      'hvad de handler om.';
  @override
  String get sealAgain => 'Adgangskoden igen';
  @override
  String get sealDiffer => 'De to adgangskoder er ikke ens.';
  @override
  String get sealShort => 'Brug mindst 8 tegn.';
  @override
  String get sealWrong => 'Det er ikke adgangskoden.';
  @override
  String get sealKeep => 'Åbn uden at spørge på denne enhed';
  @override
  String get sealKeepAbout =>
      'Systemet gemmer nøglen. Den, der kan bruge denne enhed, kan åbne '
      'biblioteket.';
  @override
  String get sealStart => 'Krypter biblioteket';
  @override
  String get sealWorking => 'Krypterer filerne';
  @override
  String get sealOpening => 'Fjerner krypteringen';
  @override
  String get sealWait =>
      'Lad Niman være åben. Hvis det afbrydes, går intet tabt: Det '
      'fortsætter, næste gang biblioteket åbnes.';
  @override
  String sealProgress(String done, String all) => '$done af $all filer';
  @override
  String get sealDone => 'Biblioteket er krypteret.';
  @override
  String get sealUndone => 'Biblioteket er ikke længere krypteret.';
  @override
  String sealLeft(String files) =>
      'Disse filer kunne ikke ændres og er, som de var: $files';
  @override
  String sealAsk(String name) => '“$name” er krypteret';
  @override
  String get sealOthers => 'Andre biblioteker';
  @override
  String get sealLock => 'Lås nu';
  @override
  String get sealLockAbout =>
      'Lukker biblioteket og beder om adgangskoden næste gang';
  @override
  String get sealChange => 'Skift adgangskoden';
  @override
  String get sealNew => 'Ny adgangskode';
  @override
  String get sealChanged => 'Adgangskoden er skiftet.';
  @override
  String get sealStop => 'Fjern krypteringen';
  @override
  String get sealStopAbout =>
      'Den, der kan bruge denne enhed, kan læse filerne igen.';
  @override
  String get sealReminder => 'En påmindelse';
  @override
  String get sealReminderAbout => 'Åbn Niman for at læse den.';
  @override
  String get sealCopied =>
      'Dette er en læsbar kopi: Det, du ændrer i den, kommer ikke tilbage til '
      'biblioteket.';
  @override
  String srvOutside(String files) =>
      'Dens noter viser filer, der ikke er i den: $files. Dem, du deler den '
      'med, ville ikke se dem.';
  @override
  String get srvBringIn => 'Flyt dem ind i den, og del';
  @override
  String get srvShareWithout => 'Del uden dem';
  @override
  String srvMoveIn(String folder) =>
      '“$folder” er delt: alle i den vil se det, du flytter dertil.';
  @override
  String srvMoveOut(String folder) =>
      '“$folder” er delt: det, du flytter ud af den, forsvinder for dem, du '
      'deler den med.';
  // End of the sync server.
}
